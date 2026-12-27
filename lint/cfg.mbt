// Language-agnostic CFG builder: lowers a `FlowProc` (Structured IR) into
// basic blocks with explicit control-flow edges, continuation guards,
// short-circuit evaluation, labelled loops, `try/catch/noraise`, and LIFO
// `defer`/`errdefer` cleanup paths.

///|
priv struct CfgCallArg {
  value : Int32
  place : Place?
  origin : Origin
}

///|
priv struct CfgCallInfo {
  receiver : Int32?
  receiver_place : Place?
  receiver_origin : Origin?
  args : Array[CfgCallArg]
  result : CallResult
  origin : Origin
}

///|
priv enum CfgInst {
  Const(Int32, Origin)
  Load(Int32, Place, Origin)
  Store(Place, Int32, Origin)
  CompoundStore(Place, Int32, Origin)
  Project(Int32, Int32, Projection, Origin)
  Aggregate(Int32, Array[(Projection, Int32)], Origin)
  StructUpdate(Int32, Int32, Array[(String, Int32)], Origin)
  Compute(Int32, Array[Int32], Origin)
  Call(Int32, CfgCallInfo)
  BindParam(Int32, Origin)
  /// Whole-binding anchor (`let $X = $VAL`) preserving the complete binding
  /// statement span for exact sources, sanitizers, propagators, and sinks.
  BindAnchor(Int32, Int32, Origin)
  /// Sink check for explicit `return <expr>` or `raise <expr>` statements.
  CheckSink(Int32, Origin)
  /// Anchor emitted on the continuation (success) edge of a `guard` statement
  /// so `by-side-effect` sources/sanitizers on `guard cond($X) else { ... }`
  /// apply only on the surviving path.
  GuardPass(Origin)
}

///|
priv enum CfgTerm {
  Jump(Int32)
  Branch(Int32, Int32)
  Return
  Raise
  Stop
}

///|
priv struct BasicBlock {
  id : Int32
  insts : Array[CfgInst]
  mut term : CfgTerm
  preds : Array[Int32]
}

///|
priv struct Cfg {
  entry : Int32
  blocks : Array[BasicBlock]
  /// Source byte span -> `Place` index built during lowering so `GuardPass`
  /// and `Call` side-effect / propagator targets resolve across basic blocks.
  places_by_span : Map[(Int32, Int32), Place]
  /// Source byte span -> SSA value ID index for cross-block propagator operand
  /// lookup.
  values_by_span : Map[(Int32, Int32), Int32]
  /// SSA temporary value IDs live at the exit of each basic block.
  live_out_values : Array[Array[Int32]]
}

///|
priv struct DeferEntry {
  expr : Int32
  on_error_only : Bool
}

///|
priv struct LoopContext {
  label : String?
  break_target : Int32
  /// Target for bare `continue` (runs loop step before header).
  continue_target : Int32
  /// Target for `continue v1, v2` with explicit binder updates (jumps directly
  /// to loop header after storing `matrix_locals`).
  explicit_continue_target : Int32
  result_slot : Int32?
  /// Loop-carried binder local slots updated by `continue e1, e2`.
  matrix_locals : Array[Int32]
  /// Number of cleanup scopes active outside this loop.
  cleanup_depth : Int32
}

///|
priv struct TryContext {
  catch_target : Int32
  error_slot : Int32
  cleanup_depth : Int32
}

///|
priv struct CfgBuilder {
  proc : FlowProc
  budget : Budget
  blocks : Array[BasicBlock]
  mut current : Int32
  mut terminated : Bool
  mut next_value : Int32
  mut next_local : Int32
  loops : Array[LoopContext]
  tries : Array[TryContext]
  /// Per-block stack of registered `defer` / `errdefer` expressions.
  cleanups : Array[Array[DeferEntry]]
  mut building_cleanup : Bool
  places_by_span : Map[(Int32, Int32), Place]
}

///|
fn CfgBuilder::record_place(
  self : CfgBuilder,
  origin : Origin,
  place : Place,
) -> Unit {
  if origin.start < origin.end {
    self.places_by_span[(origin.start, origin.end)] = place
  }
}

///|
fn CfgBuilder::new_block(self : CfgBuilder) -> Int32 raise BudgetExceeded {
  self.budget.step()
  let id = self.blocks.length()
  self.blocks.push({ id, insts: [], term: Stop, preds: [], })
  id
}

///|
fn CfgBuilder::new_value(self : CfgBuilder) -> Int32 {
  let id = self.next_value
  self.next_value += 1
  id
}

///|
fn CfgBuilder::new_temp_local(self : CfgBuilder) -> Int32 {
  let id = self.next_local
  self.next_local += 1
  id
}

///|
fn CfgBuilder::switch_to(self : CfgBuilder, block : Int32) -> Unit {
  self.current = block
  self.terminated = false
}

///|
fn CfgBuilder::emit(self : CfgBuilder, inst : CfgInst) -> Unit {
  if !self.terminated {
    self.blocks[self.current].insts.push(inst)
  }
}

///|
fn CfgBuilder::terminate(self : CfgBuilder, term : CfgTerm) -> Unit {
  if !self.terminated {
    self.blocks[self.current].term = term
    self.terminated = true
  }
}

///|
fn CfgBuilder::has_any_cleanup(self : CfgBuilder) -> Bool {
  self.cleanups.iter().any(entries => !entries.is_empty())
}

///|
fn FlowPattern::is_irrefutable(self : FlowPattern) -> Bool {
  match self {
    Wildcard | Bind(_, _) => true
    As(inner, _, _) => inner.is_irrefutable()
    Tuple(items) => items.iter().all(FlowPattern::is_irrefutable)
    Struct(fields) => fields.iter().all(f => f.1.is_irrefutable())
    Or(alts) => alts.iter().any(FlowPattern::is_irrefutable)
    _ => false
  }
}

///|
fn CfgBuilder::emit_cleanups_down_to(
  self : CfgBuilder,
  target_depth : Int32,
  is_error : Bool,
) -> Unit raise BudgetExceeded {
  if self.building_cleanup || self.terminated {
    return
  }
  self.building_cleanup = true
  for d in self.cleanups.length()>..target_depth {
    let entries = self.cleanups[d]
    for i in entries.length()>..0 {
      if self.terminated {
        break
      }
      let entry = entries[i]
      if !entry.on_error_only || is_error {
        ignore(self.lower_expr(entry.expr))
      }
    }
  }
  self.building_cleanup = false
}

///|
/// Emit bindings for a `FlowPattern` destructuring `src` value.
fn CfgBuilder::lower_pattern(
  self : CfgBuilder,
  pat : FlowPattern,
  src : Int32,
) -> Unit raise BudgetExceeded {
  self.budget.step()
  match pat {
    Wildcard | Refutable => ()
    Bind(local_id, origin) => {
      let place = Place::local_var(local_id)
      self.record_place(origin, place)
      self.emit(Store(place, src, origin))
    }
    As(inner, local_id, origin) => {
      let place = Place::local_var(local_id)
      self.record_place(origin, place)
      self.emit(Store(place, src, origin))
      self.lower_pattern(inner, src)
    }
    Tuple(items) =>
      for i, item in items {
        let proj = self.new_value()
        self.emit(Project(proj, src, TupleItem(i), Origin::empty()))
        self.lower_pattern(item, proj)
      }
    Struct(fields) =>
      for entry in fields {
        let (name, sub_pat) = entry
        let proj = self.new_value()
        self.emit(Project(proj, src, Field(name), Origin::empty()))
        self.lower_pattern(sub_pat, proj)
      }
    Array(prefix~, rest~, suffix~) => {
      for i, item in prefix {
        let proj = self.new_value()
        self.emit(Project(proj, src, Index(i), Origin::empty()))
        self.lower_pattern(item, proj)
      }
      if rest is Some((local_id, origin)) {
        let proj = self.new_value()
        self.emit(
          Project(proj, src, Rest(prefix.length(), suffix.length()), origin),
        )
        let place = Place::local_var(local_id)
        self.record_place(origin, place)
        self.emit(Store(place, proj, origin))
      }
      for i, item in suffix {
        let proj = self.new_value()
        self.emit(
          Project(proj, src, IndexFromEnd(suffix.length() - i), Origin::empty()),
        )
        self.lower_pattern(item, proj)
      }
    }
    Constructor(name~, args~) => {
      let variant_val = self.new_value()
      self.emit(Project(variant_val, src, Variant(name), Origin::empty()))
      for i, entry in args {
        let (label, sub_pat) = entry
        let proj = self.new_value()
        let step = match label {
          Some(l) => Field(l)
          None => Payload(i)
        }
        self.emit(Project(proj, variant_val, step, Origin::empty()))
        self.lower_pattern(sub_pat, proj)
      }
    }
    Or(alts) =>
      match alts {
        [] => ()
        [single] => self.lower_pattern(single, src)
        _ => {
          // Join parallel alternative paths so bindings from `A(x) | B(x)`
          // merge rather than overwriting sequentially.
          let start = self.current
          let join = self.new_block()
          let mut cur = start
          for i, alt in alts {
            let alt_bb = self.new_block()
            let next_bb = if i + 1 < alts.length() {
              self.new_block()
            } else {
              alt_bb
            }
            self.switch_to(cur)
            if i + 1 < alts.length() {
              self.terminate(Branch(alt_bb, next_bb))
            } else {
              self.terminate(Jump(alt_bb))
            }
            self.switch_to(alt_bb)
            self.lower_pattern(alt, src)
            self.terminate(Jump(join))
            cur = next_bb
          }
          self.switch_to(join)
        }
      }
  }
}

///|
fn CfgBuilder::lower_sequence(
  self : CfgBuilder,
  stmts : Array[Int32],
  idx : Int32,
  tail : Int32?,
  origin : Origin,
) -> Int32 raise BudgetExceeded {
  if self.terminated {
    let v = self.new_value()
    return v
  }
  let mut i = idx
  while i < stmts.length() {
    if self.terminated {
      break
    }
    self.budget.step()
    let stmt = self.proc.stmts[stmts[i]]
    match stmt {
      Guard(cond~, else_expr~, origin=g_origin) => {
        ignore(self.lower_expr(cond))
        if self.terminated {
          break
        }
        let pass_bb = self.new_block()
        let fail_bb = self.new_block()
        let merge_bb = self.new_block()
        let result_slot = self.new_temp_local()
        let mut merge_reachable = false
        self.terminate(Branch(pass_bb, fail_bb))
        // Success path: isolate any `defer`/`errdefer` registered after the
        // guard so the failure path never executes them.
        self.switch_to(pass_bb)
        let pass_cleanup_depth = self.cleanups.length()
        self.cleanups.push([])
        self.emit(GuardPass(g_origin))
        let pass_val = self.lower_sequence(stmts, i + 1, tail, origin)
        if !self.terminated {
          self.emit_cleanups_down_to(pass_cleanup_depth, false)
          if !self.terminated {
            self.emit(Store(Place::local_var(result_slot), pass_val, origin))
            self.terminate(Jump(merge_bb))
            merge_reachable = true
          }
        }
        ignore(self.cleanups.pop())
        // Failure path: execute `else` block (never falls through to rest!).
        self.switch_to(fail_bb)
        match else_expr {
          Some(e) => {
            let fail_val = self.lower_expr(e)
            if !self.terminated {
              self.emit(
                Store(Place::local_var(result_slot), fail_val, g_origin),
              )
              self.terminate(Jump(merge_bb))
              merge_reachable = true
            }
          }
          None => self.terminate(Stop)
        }
        if merge_reachable {
          self.switch_to(merge_bb)
          let res = self.new_value()
          self.emit(Load(res, Place::local_var(result_slot), origin))
          return res
        } else {
          self.terminated = true
          return self.new_value()
        }
      }
      GuardLet(pattern~, scrutinee~, else_arms~, origin=g_origin) => {
        let scrut_val = self.lower_expr(scrutinee)
        if self.terminated {
          break
        }
        let pass_bb = self.new_block()
        let fail_bb = self.new_block()
        let merge_bb = self.new_block()
        let result_slot = self.new_temp_local()
        let mut merge_reachable = false
        self.terminate(Branch(pass_bb, fail_bb))
        // Success path: bind pattern and run rest of block with isolated defers.
        self.switch_to(pass_bb)
        let pass_cleanup_depth = self.cleanups.length()
        self.cleanups.push([])
        self.lower_pattern(pattern, scrut_val)
        self.emit(GuardPass(g_origin))
        let pass_val = self.lower_sequence(stmts, i + 1, tail, origin)
        if !self.terminated {
          self.emit_cleanups_down_to(pass_cleanup_depth, false)
          if !self.terminated {
            self.emit(Store(Place::local_var(result_slot), pass_val, origin))
            self.terminate(Jump(merge_bb))
            merge_reachable = true
          }
        }
        ignore(self.cleanups.pop())
        // Failure path: dispatch else arms (never falls through to rest!).
        self.switch_to(fail_bb)
        if else_arms.is_empty() {
          self.terminate(Stop)
        } else {
          let fail_val = self.lower_arms(scrut_val, else_arms, g_origin)
          if !self.terminated {
            self.emit(Store(Place::local_var(result_slot), fail_val, g_origin))
            self.terminate(Jump(merge_bb))
            merge_reachable = true
          }
        }
        if merge_reachable {
          self.switch_to(merge_bb)
          let res = self.new_value()
          self.emit(Load(res, Place::local_var(result_slot), origin))
          return res
        } else {
          self.terminated = true
          return self.new_value()
        }
      }
      Bind(pat, rhs, b_origin) => {
        let v = self.lower_expr(rhs)
        if !self.terminated {
          let bound = if b_origin.start < b_origin.end {
            let anchored = self.new_value()
            self.emit(BindAnchor(anchored, v, b_origin))
            anchored
          } else {
            v
          }
          self.lower_pattern(pat, bound)
        }
      }
      Store(place, rhs, s_origin) => {
        let v = self.lower_expr(rhs)
        if !self.terminated {
          self.emit(Store(place, v, s_origin))
        }
      }
      CompoundStore(place, rhs, s_origin) => {
        let v = self.lower_expr(rhs)
        if !self.terminated {
          self.emit(CompoundStore(place, v, s_origin))
        }
      }
      Eval(expr_id, _) => ignore(self.lower_expr(expr_id))
      Defer(expr~, on_error_only~, ..) =>
        if self.cleanups.last() is Some(scope_defers) {
          scope_defers.push({ expr, on_error_only, })
        }
      Return(opt_expr, r_origin) => {
        if opt_expr is Some(e) {
          let v = self.lower_expr(e)
          if !self.terminated {
            self.emit(CheckSink(v, r_origin))
          }
        }
        self.emit_cleanups_down_to(0, false)
        self.terminate(Return)
      }
      Raise(expr_id, r_origin) => {
        let err_val = self.lower_expr(expr_id)
        if !self.terminated {
          self.emit_raise(err_val, r_origin)
        }
      }
      Break(label~, values~, origin=b_origin) => {
        let vals = []
        for e in values {
          vals.push(self.lower_expr(e))
        }
        if !self.terminated {
          match self.find_loop(label) {
            Some(lp) => {
              if lp.result_slot is Some(slot) && vals.get(0) is Some(v) {
                self.emit(Store(Place::local_var(slot), v, b_origin))
              }
              self.emit_cleanups_down_to(lp.cleanup_depth, false)
              self.terminate(Jump(lp.break_target))
            }
            None => self.terminate(Stop)
          }
        }
      }
      Continue(label~, values~, origin=c_origin) => {
        let vals = []
        for e in values {
          vals.push(self.lower_expr(e))
        }
        if !self.terminated {
          match self.find_loop(label) {
            Some(lp) =>
              // Evaluate continuation arguments first, run current-iteration
              // defers with the current bindings, and ONLY THEN commit the
              // next-iteration binder values (`continue a, b`).
              if !vals.is_empty() && !lp.matrix_locals.is_empty() {
                self.emit_cleanups_down_to(lp.cleanup_depth, false)
                if !self.terminated {
                  for j, local_id in lp.matrix_locals {
                    if vals.get(j) is Some(v) {
                      self.emit(Store(Place::local_var(local_id), v, c_origin))
                    }
                  }
                  self.terminate(Jump(lp.explicit_continue_target))
                }
              } else {
                self.emit_cleanups_down_to(lp.cleanup_depth, false)
                self.terminate(Jump(lp.continue_target))
              }
            None => self.terminate(Stop)
          }
        }
      }
    }
    i += 1
  }
  match tail {
    Some(e) =>
      if !self.terminated {
        self.lower_expr(e)
      } else {
        self.new_value()
      }
    None => {
      let v = self.new_value()
      if !self.terminated {
        self.emit(Const(v, origin))
      }
      v
    }
  }
}

///|
fn CfgBuilder::find_loop(self : CfgBuilder, label : String?) -> LoopContext? {
  for i in self.loops.length()>..0 {
    let lp = self.loops[i]
    if label is None || lp.label == label {
      return Some(lp)
    }
  }
  None
}

///|
fn CfgBuilder::emit_raise(
  self : CfgBuilder,
  err_val : Int32,
  origin : Origin,
) -> Unit raise BudgetExceeded {
  if origin.start < origin.end {
    self.emit(CheckSink(err_val, origin))
  }
  match self.tries.last() {
    Some(tr) => {
      self.emit(Store(Place::local_var(tr.error_slot), err_val, origin))
      self.emit_cleanups_down_to(tr.cleanup_depth, true)
      self.terminate(Jump(tr.catch_target))
    }
    None => {
      self.emit_cleanups_down_to(0, true)
      self.terminate(Raise)
    }
  }
}

///|
fn CfgBuilder::lower_arms(
  self : CfgBuilder,
  scrut_val : Int32,
  arms : Array[FlowArm],
  origin : Origin,
) -> Int32 raise BudgetExceeded {
  if arms.is_empty() {
    let v = self.new_value()
    self.emit(Const(v, origin))
    return v
  }
  let result_slot = self.new_temp_local()
  let join_bb = self.new_block()
  let mut join_reachable = false
  for i, arm in arms {
    if self.terminated {
      break
    }
    let body_bb = self.new_block()
    let is_last = i + 1 == arms.length()
    let exhaustive = arm.guard_expr is None && arm.pattern.is_irrefutable()
    // An unmatched final arm in an exhaustive `match` / `catch` cannot fall
    // through with the pre-match state; it terminates (panic / re-raise).
    let next_bb = if !is_last {
      self.new_block()
    } else {
      let fail_bb = self.new_block()
      self.blocks[fail_bb].term = Stop
      fail_bb
    }
    if exhaustive {
      self.terminate(Jump(body_bb))
    } else {
      self.terminate(Branch(body_bb, next_bb))
    }
    self.switch_to(body_bb)
    self.lower_pattern(arm.pattern, scrut_val)
    if arm.guard_expr is Some(g) && !self.terminated {
      ignore(self.lower_expr(g))
      if !self.terminated {
        let g_pass = self.new_block()
        self.terminate(Branch(g_pass, next_bb))
        self.switch_to(g_pass)
      }
    }
    if !self.terminated {
      let arm_val = self.lower_expr(arm.body)
      if !self.terminated {
        self.emit(Store(Place::local_var(result_slot), arm_val, arm.origin))
        self.terminate(Jump(join_bb))
        join_reachable = true
      }
    }
    if exhaustive {
      break
    }
    if !is_last {
      self.switch_to(next_bb)
    }
  }
  if join_reachable {
    self.switch_to(join_bb)
    let res = self.new_value()
    self.emit(Load(res, Place::local_var(result_slot), origin))
    res
  } else {
    self.terminated = true
    self.new_value()
  }
}

///|
fn CfgBuilder::lower_expr(
  self : CfgBuilder,
  expr_id : Int32,
) -> Int32 raise BudgetExceeded {
  self.budget.step()
  if self.terminated {
    return self.new_value()
  }
  let expr = self.proc.exprs[expr_id]
  match expr {
    Literal(origin) => {
      let v = self.new_value()
      self.emit(Const(v, origin))
      v
    }
    Read(place, origin) => {
      let v = self.new_value()
      self.record_place(origin, place)
      self.emit(Load(v, place, origin))
      v
    }
    Project(base_id, proj, origin) => {
      let base_val = self.lower_expr(base_id)
      let v = self.new_value()
      self.emit(Project(v, base_val, proj, origin))
      v
    }
    Aggregate(fields, origin) => {
      let lowered : Array[(Projection, Int32)] = []
      for entry in fields {
        lowered.push((entry.0, self.lower_expr(entry.1)))
      }
      let v = self.new_value()
      self.emit(Aggregate(v, lowered, origin))
      v
    }
    StructUpdate(base~, fields~, origin~) => {
      let base_val = self.lower_expr(base)
      let lowered : Array[(String, Int32)] = []
      for entry in fields {
        lowered.push((entry.0, self.lower_expr(entry.1)))
      }
      let v = self.new_value()
      self.emit(StructUpdate(v, base_val, lowered, origin))
      v
    }
    Compute(args, origin) => {
      let vals = []
      for a in args {
        vals.push(self.lower_expr(a))
      }
      let v = self.new_value()
      self.emit(Compute(v, vals, origin))
      v
    }
    ShortCircuit(is_and~, lhs~, rhs~, origin~) => {
      let lhs_val = self.lower_expr(lhs)
      if self.terminated {
        return lhs_val
      }
      let rhs_bb = self.new_block()
      let skip_bb = self.new_block()
      let join_bb = self.new_block()
      let slot = self.new_temp_local()
      if is_and {
        self.terminate(Branch(rhs_bb, skip_bb))
      } else {
        self.terminate(Branch(skip_bb, rhs_bb))
      }
      self.switch_to(skip_bb)
      self.emit(Store(Place::local_var(slot), lhs_val, origin))
      self.terminate(Jump(join_bb))
      self.switch_to(rhs_bb)
      let rhs_val = self.lower_expr(rhs)
      if !self.terminated {
        self.emit(Store(Place::local_var(slot), rhs_val, origin))
        self.terminate(Jump(join_bb))
      }
      self.switch_to(join_bb)
      let res = self.new_value()
      self.emit(Load(res, Place::local_var(slot), origin))
      res
    }
    Call(info) => {
      let receiver_origin = match info.receiver {
        Some(r) => Some(self.proc.exprs[r].origin())
        None => None
      }
      let receiver = match info.receiver {
        Some(r) => Some(self.lower_expr(r))
        None => None
      }
      if info.receiver_place is Some(rp) && receiver_origin is Some(ro) {
        self.record_place(ro, rp)
      }
      if info.callee is Some(c) {
        ignore(self.lower_expr(c))
      }
      let args : Array[CfgCallArg] = []
      for a in info.arguments {
        if a.place is Some(p) {
          self.record_place(a.origin, p)
        }
        args.push({
          value: self.lower_expr(a.value),
          place: a.place,
          origin: a.origin,
        })
      }
      let dst = self.new_value()
      self.emit(
        Call(dst, {
          receiver,
          receiver_place: info.receiver_place,
          receiver_origin,
          args,
          result: info.result,
          origin: info.origin,
        }),
      )
      // A potentially raising call has an exceptional edge to either the
      // enclosing `try/catch` handler or procedure error exit (running
      // `defer`/`errdefer` cleanups when any are registered).
      if info.may_raise && !self.terminated {
        if self.tries.last() is Some(tr) {
          let normal_bb = self.new_block()
          let unwind_bb = self.new_block()
          self.terminate(Branch(normal_bb, unwind_bb))
          self.switch_to(unwind_bb)
          self.emit(Store(Place::local_var(tr.error_slot), dst, info.origin))
          self.emit_cleanups_down_to(tr.cleanup_depth, true)
          self.terminate(Jump(tr.catch_target))
          self.switch_to(normal_bb)
        } else if self.has_any_cleanup() {
          let normal_bb = self.new_block()
          let unwind_bb = self.new_block()
          self.terminate(Branch(normal_bb, unwind_bb))
          self.switch_to(unwind_bb)
          self.emit_cleanups_down_to(0, true)
          self.terminate(Raise)
          self.switch_to(normal_bb)
        }
      }
      dst
    }
    Block(stmts, tail, origin) => {
      let depth = self.cleanups.length()
      self.cleanups.push([])
      let res = self.lower_sequence(stmts, 0, tail, origin)
      if !self.terminated {
        self.emit_cleanups_down_to(depth, false)
      }
      ignore(self.cleanups.pop())
      res
    }
    If(cond~, then_expr~, else_expr~, origin~) => {
      let cond_val = self.lower_expr(cond)
      if self.terminated {
        return cond_val
      }
      let then_bb = self.new_block()
      let else_bb = self.new_block()
      let join_bb = self.new_block()
      let slot = self.new_temp_local()
      self.terminate(Branch(then_bb, else_bb))
      self.switch_to(then_bb)
      let then_val = self.lower_expr(then_expr)
      if !self.terminated {
        self.emit(Store(Place::local_var(slot), then_val, origin))
        self.terminate(Jump(join_bb))
      }
      self.switch_to(else_bb)
      match else_expr {
        Some(e) => {
          let else_val = self.lower_expr(e)
          if !self.terminated {
            self.emit(Store(Place::local_var(slot), else_val, origin))
            self.terminate(Jump(join_bb))
          }
        }
        None => {
          let unit_val = self.new_value()
          self.emit(Const(unit_val, origin))
          self.emit(Store(Place::local_var(slot), unit_val, origin))
          self.terminate(Jump(join_bb))
        }
      }
      self.switch_to(join_bb)
      let res = self.new_value()
      self.emit(Load(res, Place::local_var(slot), origin))
      res
    }
    Match(scrutinee~, arms~, origin~) => {
      let scrut_val = self.lower_expr(scrutinee)
      if self.terminated {
        return scrut_val
      }
      self.lower_arms(scrut_val, arms, origin)
    }
    WhileLoop(cond~, body~, after_loop~, label~, origin~) => {
      let header_bb = self.new_block()
      let body_bb = self.new_block()
      let after_bb = self.new_block()
      let exit_bb = self.new_block()
      let slot = self.new_temp_local()
      self.terminate(Jump(header_bb))
      self.switch_to(header_bb)
      ignore(self.lower_expr(cond))
      if !self.terminated {
        self.terminate(Branch(body_bb, after_bb))
      }
      self.loops.push({
        label,
        break_target: exit_bb,
        continue_target: header_bb,
        explicit_continue_target: header_bb,
        result_slot: Some(slot),
        matrix_locals: [],
        cleanup_depth: self.cleanups.length(),
      })
      self.switch_to(body_bb)
      ignore(self.lower_expr(body))
      if !self.terminated {
        self.terminate(Jump(header_bb))
      }
      ignore(self.loops.pop())
      self.switch_to(after_bb)
      match after_loop {
        Some(nb) => {
          let nb_val = self.lower_expr(nb)
          if !self.terminated {
            self.emit(Store(Place::local_var(slot), nb_val, origin))
            self.terminate(Jump(exit_bb))
          }
        }
        None => {
          let unit_val = self.new_value()
          self.emit(Const(unit_val, origin))
          self.emit(Store(Place::local_var(slot), unit_val, origin))
          self.terminate(Jump(exit_bb))
        }
      }
      self.switch_to(exit_bb)
      let res = self.new_value()
      self.emit(Load(res, Place::local_var(slot), origin))
      res
    }
    ForLoop(init~, cond~, step~, binders~, body~, after_loop~, label~, origin~) => {
      ignore(self.lower_sequence(init, 0, None, origin))
      if self.terminated {
        return self.new_value()
      }
      let header_bb = self.new_block()
      let body_bb = self.new_block()
      let step_bb = self.new_block()
      let after_bb = self.new_block()
      let exit_bb = self.new_block()
      let slot = self.new_temp_local()
      self.terminate(Jump(header_bb))
      self.switch_to(header_bb)
      match cond {
        Some(c) => {
          ignore(self.lower_expr(c))
          if !self.terminated {
            self.terminate(Branch(body_bb, after_bb))
          }
        }
        None => self.terminate(Jump(body_bb))
      }
      self.loops.push({
        label,
        break_target: exit_bb,
        continue_target: step_bb,
        explicit_continue_target: header_bb,
        result_slot: Some(slot),
        matrix_locals: binders,
        cleanup_depth: self.cleanups.length(),
      })
      self.switch_to(body_bb)
      ignore(self.lower_expr(body))
      if !self.terminated {
        self.terminate(Jump(step_bb))
      }
      ignore(self.loops.pop())
      self.switch_to(step_bb)
      ignore(self.lower_sequence(step, 0, None, origin))
      if !self.terminated {
        self.terminate(Jump(header_bb))
      }
      self.switch_to(after_bb)
      match after_loop {
        Some(nb) => {
          let nb_val = self.lower_expr(nb)
          if !self.terminated {
            self.emit(Store(Place::local_var(slot), nb_val, origin))
            self.terminate(Jump(exit_bb))
          }
        }
        None => {
          let unit_val = self.new_value()
          self.emit(Const(unit_val, origin))
          self.emit(Store(Place::local_var(slot), unit_val, origin))
          self.terminate(Jump(exit_bb))
        }
      }
      self.switch_to(exit_bb)
      let res = self.new_value()
      self.emit(Load(res, Place::local_var(slot), origin))
      res
    }
    ForInLoop(
      patterns~,
      iter~,
      init~,
      step~,
      binders~,
      body~,
      after_loop~,
      label~,
      origin~,
    ) => {
      let iter_val = self.lower_expr(iter)
      if self.terminated {
        return iter_val
      }
      let iter_slot = self.new_temp_local()
      self.emit(Store(Place::local_var(iter_slot), iter_val, origin))
      ignore(self.lower_sequence(init, 0, None, origin))
      if self.terminated {
        return self.new_value()
      }
      let header_bb = self.new_block()
      let body_bb = self.new_block()
      let step_bb = self.new_block()
      let after_bb = self.new_block()
      let exit_bb = self.new_block()
      let slot = self.new_temp_local()
      self.terminate(Jump(header_bb))
      self.switch_to(header_bb)
      self.terminate(Branch(body_bb, after_bb))
      self.loops.push({
        label,
        break_target: exit_bb,
        continue_target: step_bb,
        explicit_continue_target: header_bb,
        result_slot: Some(slot),
        matrix_locals: binders,
        cleanup_depth: self.cleanups.length(),
      })
      self.switch_to(body_bb)
      let loaded_iter = self.new_value()
      self.emit(Load(loaded_iter, Place::local_var(iter_slot), origin))
      let elem_val = self.new_value()
      self.emit(Project(elem_val, loaded_iter, AnyIndex, origin))
      match patterns {
        [] => ()
        [single] => self.lower_pattern(single, elem_val)
        _ => {
          // Indexed `for i, item in xs` binds the index to a clean constant
          // and the value binder to the projected array element.
          let last = patterns.length() - 1
          for idx in 0..<last {
            let idx_val = self.new_value()
            self.emit(Const(idx_val, Origin::empty()))
            self.lower_pattern(patterns[idx], idx_val)
          }
          self.lower_pattern(patterns[last], elem_val)
        }
      }
      if !self.terminated {
        ignore(self.lower_expr(body))
      }
      if !self.terminated {
        self.terminate(Jump(step_bb))
      }
      ignore(self.loops.pop())
      self.switch_to(step_bb)
      ignore(self.lower_sequence(step, 0, None, origin))
      if !self.terminated {
        self.terminate(Jump(header_bb))
      }
      self.switch_to(after_bb)
      match after_loop {
        Some(nb) => {
          let nb_val = self.lower_expr(nb)
          if !self.terminated {
            self.emit(Store(Place::local_var(slot), nb_val, origin))
            self.terminate(Jump(exit_bb))
          }
        }
        None => {
          let unit_val = self.new_value()
          self.emit(Const(unit_val, origin))
          self.emit(Store(Place::local_var(slot), unit_val, origin))
          self.terminate(Jump(exit_bb))
        }
      }
      self.switch_to(exit_bb)
      let res = self.new_value()
      self.emit(Load(res, Place::local_var(slot), origin))
      res
    }
    MatrixLoop(inits~, arms~, label~, origin~) => {
      let matrix_locals = []
      for entry in inits {
        let (local_id, init_expr) = entry
        let v = self.lower_expr(init_expr)
        if !self.terminated {
          self.emit(Store(Place::local_var(local_id), v, origin))
        }
        matrix_locals.push(local_id)
      }
      if self.terminated {
        return self.new_value()
      }
      let header_bb = self.new_block()
      let exit_bb = self.new_block()
      let slot = self.new_temp_local()
      self.terminate(Jump(header_bb))
      self.loops.push({
        label,
        break_target: exit_bb,
        continue_target: header_bb,
        explicit_continue_target: header_bb,
        result_slot: Some(slot),
        matrix_locals,
        cleanup_depth: self.cleanups.length(),
      })
      self.switch_to(header_bb)
      let cur_vals = []
      for local_id in matrix_locals {
        let v = self.new_value()
        self.emit(Load(v, Place::local_var(local_id), origin))
        cur_vals.push(v)
      }
      for i, arm in arms {
        if self.terminated {
          break
        }
        let body_bb = self.new_block()
        let is_last = i + 1 == arms.length()
        let exhaustive = arm.guard_expr is None &&
          arm.patterns.iter().all(FlowPattern::is_irrefutable)
        let next_bb = if !is_last { self.new_block() } else { exit_bb }
        if exhaustive {
          self.terminate(Jump(body_bb))
        } else {
          self.terminate(Branch(body_bb, next_bb))
        }
        self.switch_to(body_bb)
        for j, pat in arm.patterns {
          if cur_vals.get(j) is Some(v) {
            self.lower_pattern(pat, v)
          }
        }
        if arm.guard_expr is Some(g) && !self.terminated {
          ignore(self.lower_expr(g))
          if !self.terminated {
            let g_pass = self.new_block()
            self.terminate(Branch(g_pass, next_bb))
            self.switch_to(g_pass)
          }
        }
        if !self.terminated {
          // Normal arm completion exits the `loop` with the arm's value.
          let arm_val = self.lower_expr(arm.body)
          if !self.terminated {
            self.emit(Store(Place::local_var(slot), arm_val, arm.origin))
            self.terminate(Jump(exit_bb))
          }
        }
        if exhaustive {
          break
        }
        if !is_last {
          self.switch_to(next_bb)
        }
      }
      ignore(self.loops.pop())
      self.switch_to(exit_bb)
      let res = self.new_value()
      self.emit(Load(res, Place::local_var(slot), origin))
      res
    }
    Try(body~, catch_arms~, noraise_arms~, origin~) => {
      let catch_bb = self.new_block()
      let noraise_bb = self.new_block()
      let join_bb = self.new_block()
      let error_slot = self.new_temp_local()
      let result_slot = self.new_temp_local()
      self.tries.push({
        catch_target: catch_bb,
        error_slot,
        cleanup_depth: self.cleanups.length(),
      })
      let body_val = self.lower_expr(body)
      ignore(self.tries.pop())
      if !self.terminated {
        self.emit(Store(Place::local_var(result_slot), body_val, origin))
        self.terminate(Jump(noraise_bb))
      }
      // `noraise` only runs on the normal (non-exceptional) path.
      self.switch_to(noraise_bb)
      if !noraise_arms.is_empty() {
        let ok_val = self.new_value()
        self.emit(Load(ok_val, Place::local_var(result_slot), origin))
        let nr_val = self.lower_arms(ok_val, noraise_arms, origin)
        if !self.terminated {
          self.emit(Store(Place::local_var(result_slot), nr_val, origin))
          self.terminate(Jump(join_bb))
        }
      } else {
        self.terminate(Jump(join_bb))
      }
      // `catch` receives the raised error payload.
      self.switch_to(catch_bb)
      let err_val = self.new_value()
      self.emit(Load(err_val, Place::local_var(error_slot), origin))
      let catch_val = self.lower_arms(err_val, catch_arms, origin)
      if !self.terminated {
        self.emit(Store(Place::local_var(result_slot), catch_val, origin))
        self.terminate(Jump(join_bb))
      }
      self.switch_to(join_bb)
      let res = self.new_value()
      self.emit(Load(res, Place::local_var(result_slot), origin))
      res
    }
    Closure(_, origin) => {
      let v = self.new_value()
      self.emit(Const(v, origin))
      v
    }
  }
}

///|
fn Cfg::build(
  proc : FlowProc,
  propagators_by_site : Map[(Int32, Int32), Array[PropagatorMatch]],
  budget : Budget,
) -> Cfg raise BudgetExceeded {
  let builder : CfgBuilder = {
    proc,
    budget,
    blocks: [],
    current: 0,
    terminated: false,
    next_value: 0,
    next_local: proc.locals.length(),
    loops: [],
    tries: [],
    cleanups: [[]],
    building_cleanup: false,
    places_by_span: Map([]),
  }
  let entry = builder.new_block()
  builder.switch_to(entry)
  for param in proc.params {
    builder.record_place(param.origin, Place::local_var(param.local_id))
    builder.emit(BindParam(param.local_id, param.origin))
    if param.default_expr is Some(def_e) && !builder.terminated {
      let def_bb = builder.new_block()
      let after_bb = builder.new_block()
      builder.terminate(Branch(def_bb, after_bb))
      builder.switch_to(def_bb)
      let def_val = builder.lower_expr(def_e)
      if !builder.terminated {
        builder.emit(
          Store(Place::local_var(param.local_id), def_val, param.origin),
        )
        builder.terminate(Jump(after_bb))
      }
      builder.switch_to(after_bb)
    }
  }
  ignore(builder.lower_expr(proc.body))
  if !builder.terminated {
    builder.emit_cleanups_down_to(0, false)
    builder.terminate(Return)
  }
  // Populate predecessor lists for every reachable edge.
  for block in builder.blocks {
    match block.term {
      Jump(target) => builder.blocks[target].preds.push(block.id)
      Branch(t, f) => {
        builder.blocks[t].preds.push(block.id)
        if f != t {
          builder.blocks[f].preds.push(block.id)
        }
      }
      Return | Raise | Stop => ()
    }
  }
  let values_by_span : Map[(Int32, Int32), Int32] = Map([])
  for block in builder.blocks {
    for inst in block.insts {
      match inst {
        Const(dst, o)
        | Load(dst, _, o)
        | BindAnchor(dst, _, o)
        | Project(dst, _, _, o)
        | Aggregate(dst, _, o)
        | StructUpdate(dst, _, _, o)
        | Compute(dst, _, o) =>
          if o.start < o.end {
            values_by_span[(o.start, o.end)] = dst
          }
        Call(dst, info) =>
          if info.origin.start < info.origin.end {
            values_by_span[(info.origin.start, info.origin.end)] = dst
          }
        Store(_, _, _)
        | CompoundStore(_, _, _)
        | CheckSink(_, _)
        | BindParam(_, _)
        | GuardPass(_) => ()
      }
    }
  }
  let live_out_values = compute_live_out_values(
    builder.blocks,
    values_by_span,
    propagators_by_site,
    budget,
  )
  {
    entry,
    blocks: builder.blocks,
    places_by_span: builder.places_by_span,
    values_by_span,
    live_out_values,
  }
}

///|
/// Backward liveness analysis over SSA temporary value IDs so dataflow states
/// drop dead temporaries at every block boundary while retaining any SSA values
/// needed by cross-block `pattern-propagators`.
fn compute_live_out_values(
  blocks : Array[BasicBlock],
  values_by_span : Map[(Int32, Int32), Int32],
  propagators_by_site : Map[(Int32, Int32), Array[PropagatorMatch]],
  budget : Budget,
) -> Array[Array[Int32]] raise BudgetExceeded {
  let n = blocks.length()
  let used_in : Array[Map[Int32, Unit]] = Array::makei(n, _ => Map([]))
  let def_in : Array[Map[Int32, Unit]] = Array::makei(n, _ => Map([]))
  for bid, block in blocks {
    let uses = used_in[bid]
    let defs = def_in[bid]
    fn use_val(v : Int32) {
      if !defs.contains(v) {
        uses[v] = ()
      }
    }

    fn use_site_propagators(o : Origin) {
      if o.start < o.end &&
        propagators_by_site.get((o.start, o.end)) is Some(props) {
        for prop in props {
          if values_by_span.get(prop.from_span) is Some(v) {
            use_val(v)
          }
        }
      }
    }

    for inst in block.insts {
      budget.step()
      match inst {
        Const(dst, _) | Load(dst, _, _) => defs[dst] = ()
        Store(_, src, o) | CompoundStore(_, src, o) => {
          use_val(src)
          use_site_propagators(o)
        }
        CheckSink(src, _) => use_val(src)
        BindAnchor(dst, src, o) | Project(dst, src, _, o) => {
          use_val(src)
          use_site_propagators(o)
          defs[dst] = ()
        }
        Aggregate(dst, fields, o) => {
          for f in fields {
            use_val(f.1)
          }
          use_site_propagators(o)
          defs[dst] = ()
        }
        StructUpdate(dst, base, fields, o) => {
          use_val(base)
          for f in fields {
            use_val(f.1)
          }
          use_site_propagators(o)
          defs[dst] = ()
        }
        Compute(dst, args, o) => {
          for a in args {
            use_val(a)
          }
          use_site_propagators(o)
          defs[dst] = ()
        }
        Call(dst, info) => {
          if info.receiver is Some(r) {
            use_val(r)
          }
          for a in info.args {
            use_val(a.value)
          }
          use_site_propagators(info.origin)
          defs[dst] = ()
        }
        BindParam(_, _) | GuardPass(_) => ()
      }
    }
  }
  let live_in : Array[Map[Int32, Unit]] = Array::makei(n, i => used_in[i].copy())
  let live_out : Array[Map[Int32, Unit]] = Array::makei(n, _ => Map([]))
  let in_queue = Array::make(n, true)
  let queue = Array::makei(n, i => n - 1 - i)
  let mut head = 0
  while head < queue.length() {
    budget.step()
    let bid = queue[head]
    head += 1
    in_queue[bid] = false
    let block = blocks[bid]
    let out_set = live_out[bid]
    let in_set = live_in[bid]
    let defs = def_in[bid]
    let mut changed = false
    fn absorb_succ(s : Int32) -> Unit raise BudgetExceeded {
      for v, _ in live_in[s] {
        budget.step()
        if !out_set.contains(v) {
          out_set[v] = ()
        }
        if !defs.contains(v) && !in_set.contains(v) {
          in_set[v] = ()
          changed = true
        }
      }
    }

    match block.term {
      Jump(t) => absorb_succ(t)
      Branch(t, f) => {
        absorb_succ(t)
        if f != t {
          absorb_succ(f)
        }
      }
      Return | Raise | Stop => ()
    }
    if changed {
      for p in block.preds {
        if !in_queue[p] {
          queue.push(p)
          in_queue[p] = true
        }
      }
    }
  }
  Array::makei(n, i => {
    let arr : Array[Int32] = []
    for v, _ in live_out[i] {
      arr.push(v)
    }
    arr
  })
}
