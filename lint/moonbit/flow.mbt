// MoonBit CST -> Structured IR lowering for intraprocedural CFG and taint
// analysis. Uses `FlowTree` (lossless raw CST before `renamed_kinds` /
// separator stripping) since `tree-sitter-moonbit` omits field names on its
// core statement and expression productions.

///|
fn init {
  @lint.register_flow_adapter("moonbit", {
    field_parents: Map([]),
    lower: lower_moonbit,
  })
}

///|
let max_lower_depth = 256

///|
priv struct MoonbitLower {
  tree : @lint.FlowTree
  builder : @lint.FlowBuilder
  mut depth : Int32
}

///|
fn lower_moonbit(tree : @lint.FlowTree, builder : @lint.FlowBuilder) -> Unit {
  if tree.length() == 0 {
    return
  }
  let ctx : MoonbitLower = { tree, builder, depth: 0, }
  ctx.lower_file(0)
}

///|
/// Normalize constructor names so qualified and unqualified spellings
/// (`Option::Some` vs `Some`, `@pkg.T::C` vs `C`) match identically.
fn normalize_ctor_name(raw : String) -> String {
  let trimmed = raw.trim().to_owned()
  match trimmed.rev_find("::") {
    Some(idx) => trimmed.clamped_view(start=idx + 2).to_owned()
    None => trimmed
  }
}

///|
/// Return the underlying identifier's `Origin` for a forwarded argument
/// (`data~` / `data?`), excluding the trailing `~`/`~~`/`?` suffix so exact
/// focused sinks/sources on `f(data=$X)` align with `f(data~)`.
fn MoonbitLower::forwarded_arg_origin(
  self : MoonbitLower,
  node : Int32,
  name : String,
) -> @lint.Origin {
  let mut cur = node
  for _ in 0..<3 {
    let mut next = -1
    for c in self.tree.named_children(cur) {
      match self.tree.kind(c) {
        "lowercase_identifier" => return self.tree.origin(c)
        "label" | "optional_label" => {
          next = c
          break
        }
        _ => ()
      }
    }
    if next < 0 {
      break
    }
    cur = next
  }
  let o = self.tree.origin(node)
  let name_len = name.length()
  let end = if o.start + name_len <= o.end { o.start + name_len } else { o.end }
  { raw: o.raw, start: o.start, end, }
}

///|
fn MoonbitLower::unwrap_expr(self : MoonbitLower, id : Int32) -> Int32 {
  let mut cur = id
  while true {
    match self.tree.kind(cur) {
      "atomic_expression"
      | "literal"
      | "parenthesized_expression"
      | "constraint_expression"
      | "argument" => {
        let named = self.tree.named_children(cur)
        if named.get(0) is Some(first) &&
          self.tree.kind(first) != "type_annotation" {
          cur = first
          continue
        }
        break
      }
      _ => break
    }
  }
  cur
}

///|
fn MoonbitLower::unwrap_pattern(self : MoonbitLower, id : Int32) -> Int32 {
  let mut cur = id
  while true {
    match self.tree.kind(cur) {
      "atomic_pattern" | "parenthesized_pattern" | "constraint_pattern" => {
        let named = self.tree.named_children(cur)
        if named.get(0) is Some(first) &&
          self.tree.kind(first) != "type_annotation" {
          cur = first
          continue
        }
        break
      }
      _ => break
    }
  }
  cur
}

///|
fn MoonbitLower::lower_file(self : MoonbitLower, root : Int32) -> Unit {
  let top_values : Array[Int32] = []
  for child in self.tree.named_children(root) {
    match self.tree.kind(child) {
      "function_definition" | "impl_definition" | "test_definition" =>
        self.lower_top_proc(child)
      "value_definition" => top_values.push(child)
      _ => ()
    }
  }
  if !top_values.is_empty() {
    self.builder.begin_proc("<module>", self.tree.origin(root))
    let stmts : Array[Int32] = []
    for val_def in top_values {
      if self.lower_value_definition(val_def) is Some(s) {
        stmts.push(s)
      }
    }
    let body = self.builder.expr(Block(stmts, None, self.tree.origin(root)))
    ignore(self.builder.end_proc(body))
  }
}

///|
fn MoonbitLower::lower_top_proc(self : MoonbitLower, node : Int32) -> Unit {
  let named = self.tree.named_children(node)
  // Find the body `block_expression` (signatures / extern declarations have none).
  let mut body_node : Int32? = None
  let mut params_node : Int32? = None
  let mut proc_name = self.tree.kind(node)
  for c in named {
    match self.tree.kind(c) {
      "function_identifier" => proc_name = self.tree.text(c)
      "parameters" => params_node = Some(c)
      "block_expression" => body_node = Some(c)
      _ => ()
    }
  }
  guard body_node is Some(body_id) else { return }
  self.builder.begin_proc(proc_name, self.tree.origin(node))
  if params_node is Some(p_id) {
    self.declare_parameters(p_id)
  }
  let body_expr = self.lower_block(body_id)
  ignore(self.builder.end_proc(body_expr))
}

///|
fn MoonbitLower::declare_parameters(
  self : MoonbitLower,
  params_id : Int32,
) -> Unit {
  for param in self.tree.named_children(params_id) {
    let inner = if self.tree.kind(param) == "parameter" {
      match self.tree.named_children(param).get(0) {
        Some(c) => c
        None => continue
      }
    } else {
      param
    }
    match self.tree.kind(inner) {
      "positional_parameter" =>
        for c in self.tree.named_children(inner) {
          if self.tree.kind(c) == "lowercase_identifier" {
            ignore(
              self.builder.declare_param(self.tree.text(c), self.tree.origin(c)),
            )
            break
          }
        }
      "labelled_parameter" | "optional_parameter" =>
        for c in self.tree.named_children(inner) {
          match self.tree.kind(c) {
            "label" | "optional_label" | "lowercase_identifier" => {
              let raw = self.tree.text(c)
              let name = raw.trim_end(chars="~?").to_owned()
              if !name.is_empty() {
                ignore(
                  self.builder.declare_param(
                    name,
                    self.forwarded_arg_origin(c, name),
                  ),
                )
              }
              break
            }
            _ => ()
          }
        }
      "optional_parameter_with_default" => {
        let raw_children = self.tree.non_extra_children(inner)
        let mut eq_idx = -1
        for i, c in raw_children {
          if !self.tree.is_named(c) && self.tree.kind(c) == "=" {
            eq_idx = i
            break
          }
        }
        let mut def_expr : Int32? = None
        if eq_idx >= 0 {
          for i in (eq_idx + 1)..<raw_children.length() {
            if self.tree.is_named(raw_children[i]) {
              def_expr = Some(self.lower_expr(raw_children[i]))
              break
            }
          }
        }
        for c in self.tree.named_children(inner) {
          match self.tree.kind(c) {
            "label" | "optional_label" | "lowercase_identifier" => {
              let raw = self.tree.text(c)
              let name = raw.trim_end(chars="~?").to_owned()
              if !name.is_empty() {
                match def_expr {
                  Some(de) =>
                    ignore(
                      self.builder.declare_param(
                        name,
                        self.forwarded_arg_origin(c, name),
                        default_expr=de,
                      ),
                    )
                  None =>
                    ignore(
                      self.builder.declare_param(
                        name,
                        self.forwarded_arg_origin(c, name),
                      ),
                    )
                }
              }
              break
            }
            _ => ()
          }
        }
      }
      "lowercase_identifier" =>
        ignore(
          self.builder.declare_param(
            self.tree.text(inner),
            self.tree.origin(inner),
          ),
        )
      _ => ()
    }
  }
}

///|
fn MoonbitLower::lower_value_definition(
  self : MoonbitLower,
  node : Int32,
) -> Int32? {
  let children = self.tree.non_extra_children(node)
  let mut eq_idx = -1
  let mut name_node = -1
  for i, c in children {
    if !self.tree.is_named(c) && self.tree.kind(c) == "=" {
      eq_idx = i
      break
    }
    if self.tree.kind(c) == "lowercase_identifier" && name_node < 0 {
      name_node = c
    }
  }
  if eq_idx < 0 || name_node < 0 {
    return None
  }
  let mut rhs_node = -1
  for i in (eq_idx + 1)..<children.length() {
    if self.tree.is_named(children[i]) {
      rhs_node = children[i]
      break
    }
  }
  if rhs_node < 0 {
    return None
  }
  let rhs = self.lower_expr(rhs_node)
  let local_id = self.builder.declare_local(self.tree.text(name_node))
  Some(
    self.builder.stmt(
      Bind(
        Bind(local_id, self.tree.origin(name_node)),
        rhs,
        self.tree.origin(node),
      ),
    ),
  )
}

///|
fn MoonbitLower::lower_block(self : MoonbitLower, node : Int32) -> Int32 {
  self.builder.push_scope()
  let named = self.tree.named_children(node)
  let stmts : Array[Int32] = []
  let mut tail : Int32? = None
  for i, child in named {
    let is_last = i + 1 == named.length()
    if is_last && !self.is_statement_only(child) {
      tail = Some(self.lower_expr(child))
    } else {
      self.lower_stmt_into(child, stmts)
    }
  }
  self.builder.pop_scope()
  self.builder.expr(Block(stmts, tail, self.tree.origin(node)))
}

///|
fn MoonbitLower::is_statement_only(self : MoonbitLower, node : Int32) -> Bool {
  match self.tree.kind(node) {
    "let_expression"
    | "let_mut_expression"
    | "value_definition"
    | "assign_expression"
    | "guard_expression"
    | "guard_let_expression"
    | "defer_expression"
    | "return_expression"
    | "raise_expression"
    | "break_expression"
    | "continue_expression"
    | "named_lambda_expression"
    | "named_matrix_expression" => true
    _ => false
  }
}

///|
fn MoonbitLower::lower_stmt_into(
  self : MoonbitLower,
  node : Int32,
  out : Array[Int32],
) -> Unit {
  match self.tree.kind(node) {
    "let_expression" => self.lower_let(node, out)
    "let_mut_expression" => self.lower_let_mut(node, out)
    "value_definition" =>
      if self.lower_value_definition(node) is Some(s) {
        out.push(s)
      }
    "assign_expression" => self.lower_assign(node, out)
    "guard_expression" => self.lower_guard(node, out)
    "guard_let_expression" => self.lower_guard_let(node, out)
    "defer_expression" => self.lower_defer(node, out)
    "return_expression" => {
      let val = self.tree
        .named_children(node)
        .get(0)
        .map(c => self.lower_expr(c))
      out.push(self.builder.stmt(Return(val, self.tree.origin(node))))
    }
    "raise_expression" => {
      let val = match self.tree.named_children(node).get(0) {
        Some(c) => self.lower_expr(c)
        None => self.builder.expr(Literal(self.tree.origin(node)))
      }
      out.push(self.builder.stmt(Raise(val, self.tree.origin(node))))
    }
    "break_expression" => {
      let (label, values) = self.lower_jump_args(node)
      out.push(
        self.builder.stmt(Break(label~, values~, origin=self.tree.origin(node))),
      )
    }
    "continue_expression" => {
      let (label, values) = self.lower_jump_args(node)
      out.push(
        self.builder.stmt(
          Continue(label~, values~, origin=self.tree.origin(node)),
        ),
      )
    }
    "named_lambda_expression" | "named_matrix_expression" => {
      let (name_node, closure_expr) = self.lower_named_closure(node)
      if name_node >= 0 {
        let local_id = self.builder.declare_local(self.tree.text(name_node))
        out.push(
          self.builder.stmt(
            Bind(
              Bind(local_id, self.tree.origin(name_node)),
              closure_expr,
              self.tree.origin(node),
            ),
          ),
        )
      }
    }
    _ => {
      let e = self.lower_expr(node)
      out.push(self.builder.stmt(Eval(e, self.tree.origin(node))))
    }
  }
}

///|
fn MoonbitLower::normalize_loop_label(
  self : MoonbitLower,
  node : Int32,
) -> String {
  self.tree.text(node).trim().trim_end(chars=":").trim().to_owned()
}

///|
fn MoonbitLower::lower_jump_args(
  self : MoonbitLower,
  node : Int32,
) -> (String?, Array[Int32]) {
  let mut label : String? = None
  let values : Array[Int32] = []
  for c in self.tree.named_children(node) {
    if self.tree.kind(c) == "label" && label is None {
      label = Some(self.normalize_loop_label(c))
    } else {
      values.push(self.lower_expr(c))
    }
  }
  (label, values)
}

///|
fn MoonbitLower::lower_let(
  self : MoonbitLower,
  node : Int32,
  out : Array[Int32],
) -> Unit {
  let children = self.tree.non_extra_children(node)
  let mut eq_idx = -1
  for i, c in children {
    if !self.tree.is_named(c) && self.tree.kind(c) == "=" {
      eq_idx = i
      break
    }
  }
  if eq_idx < 0 {
    return
  }
  let mut pat_node = -1
  for i in 0..<eq_idx {
    let c = children[i]
    if self.tree.is_named(c) && self.tree.kind(c) != "type_annotation" {
      pat_node = c
      break
    }
  }
  let mut rhs_node = -1
  for i in (eq_idx + 1)..<children.length() {
    if self.tree.is_named(children[i]) {
      rhs_node = children[i]
      break
    }
  }
  if pat_node < 0 || rhs_node < 0 {
    return
  }
  // Evaluate RHS *before* declaring pattern locals so `let x = x` reads outer `x`.
  let rhs = self.lower_expr(rhs_node)
  let pat = self.lower_pattern(pat_node, None)
  out.push(self.builder.stmt(Bind(pat, rhs, self.tree.origin(node))))
}

///|
fn MoonbitLower::lower_let_mut(
  self : MoonbitLower,
  node : Int32,
  out : Array[Int32],
) -> Unit {
  let children = self.tree.non_extra_children(node)
  let mut eq_idx = -1
  let mut name_node = -1
  for i, c in children {
    if !self.tree.is_named(c) && self.tree.kind(c) == "=" {
      eq_idx = i
      break
    }
    if self.tree.kind(c) == "lowercase_identifier" && name_node < 0 {
      name_node = c
    }
  }
  if eq_idx < 0 || name_node < 0 {
    return
  }
  let mut rhs_node = -1
  for i in (eq_idx + 1)..<children.length() {
    if self.tree.is_named(children[i]) {
      rhs_node = children[i]
      break
    }
  }
  if rhs_node < 0 {
    return
  }
  let rhs = self.lower_expr(rhs_node)
  let local_id = self.builder.declare_local(self.tree.text(name_node))
  out.push(
    self.builder.stmt(
      Bind(
        Bind(local_id, self.tree.origin(name_node)),
        rhs,
        self.tree.origin(node),
      ),
    ),
  )
}

///|

///|
/// Evaluate any dynamic index expressions inside an assignment LHS target
/// (`items[get_index(secret)] = val`) before lowering the RHS and emitting the
/// store so sinks or side effects inside LHS index expressions are never dropped.
fn MoonbitLower::emit_lhs_index_evals(
  self : MoonbitLower,
  node : Int32,
  out : Array[Int32],
) -> Unit {
  let cur = self.unwrap_expr(node)
  match self.tree.kind(cur) {
    "left_value" =>
      if self.tree.named_children(cur).get(0) is Some(inner) {
        self.emit_lhs_index_evals(inner, out)
      }
    "access_expression" =>
      if self.tree.named_children(cur).get(0) is Some(base) {
        self.emit_lhs_index_evals(base, out)
      }
    "array_access_expression" => {
      let named = self.tree.named_children(cur)
      if named.get(0) is Some(base) {
        self.emit_lhs_index_evals(base, out)
      }
      if named.get(1) is Some(raw_idx) {
        let idx_node = self.unwrap_expr(raw_idx)
        if self.tree.kind(idx_node) != "integer_literal" {
          let idx_e = self.lower_expr(idx_node)
          out.push(self.builder.stmt(Eval(idx_e, self.tree.origin(idx_node))))
        }
      }
    }
    _ => ()
  }
}

///|
fn MoonbitLower::lower_assign(
  self : MoonbitLower,
  node : Int32,
  out : Array[Int32],
) -> Unit {
  let named = self.tree.named_children(node)
  guard named.length() >= 3 else { return }
  let lhs_node = named[0]
  let op_text = self.tree.text(named[1]).trim().to_owned()
  let rhs_node = named[2]
  match self.try_extract_place(lhs_node) {
    Some(place) => {
      self.emit_lhs_index_evals(lhs_node, out)
      let rhs = self.lower_expr(rhs_node)
      if op_text == "=" {
        out.push(self.builder.stmt(Store(place, rhs, self.tree.origin(node))))
      } else {
        out.push(
          self.builder.stmt(CompoundStore(place, rhs, self.tree.origin(node))),
        )
      }
    }
    None => {
      let lhs_e = self.lower_expr(lhs_node)
      let rhs = self.lower_expr(rhs_node)
      let combined = self.builder.expr(
        Compute([lhs_e, rhs], self.tree.origin(node)),
      )
      out.push(self.builder.stmt(Eval(combined, self.tree.origin(node))))
    }
  }
}

///|
fn MoonbitLower::try_extract_place(
  self : MoonbitLower,
  node : Int32,
) -> @lint.Place? {
  let cur = self.unwrap_expr(node)
  match self.tree.kind(cur) {
    "left_value" =>
      match self.tree.named_children(cur).get(0) {
        Some(inner) => self.try_extract_place(inner)
        None => None
      }
    "qualified_identifier" => {
      let named = self.tree.named_children(cur)
      if named.length() == 1 &&
        self.tree.kind(named[0]) == "lowercase_identifier" {
        self.builder
        .resolve_local(self.tree.text(named[0]))
        .map(id => @lint.Place::local_var(id))
      } else {
        None
      }
    }
    "lowercase_identifier" =>
      self.builder
      .resolve_local(self.tree.text(cur))
      .map(id => @lint.Place::local_var(id))
    "access_expression" => {
      let named = self.tree.named_children(cur)
      guard named.length() >= 2 else { return None }
      guard self.try_extract_place(named[0]) is Some(base) else { return None }
      let acc = self.tree.text(named[1])
      let stripped = acc.strip_prefix(".").unwrap_or(acc).to_owned()
      let proj = match parse_nonneg_int(stripped) {
        Some(i) => @lint.Projection::TupleItem(i)
        None => Field(stripped)
      }
      Some(base.project(proj))
    }
    "array_access_expression" => {
      let is_slice = self.tree
        .non_extra_children(cur)
        .iter()
        .any(c => !self.tree.is_named(c) && self.tree.kind(c) == ":")
      if is_slice {
        return None
      }
      let named = self.tree.named_children(cur)
      guard named.length() >= 2 else { return None }
      guard self.try_extract_place(named[0]) is Some(base) else { return None }
      let idx_node = self.unwrap_expr(named[1])
      let proj = if self.tree.kind(idx_node) == "integer_literal" {
        match parse_nonneg_int(self.tree.text(idx_node)) {
          Some(i) => @lint.Projection::Index(i)
          None => AnyIndex
        }
      } else {
        AnyIndex
      }
      Some(base.project(proj))
    }
    _ => None
  }
}

///|
fn parse_nonneg_int(text : String) -> Int32? {
  if text.is_empty() {
    return None
  }
  let mut acc = 0
  for c in text {
    if c is ('0'..<='9') {
      if acc > 100_000_000 {
        return None
      }
      acc = acc * 10 + (c.to_int() - '0'.to_int())
    } else if c != '_' {
      return None
    }
  }
  Some(acc)
}

///|
fn MoonbitLower::lower_guard(
  self : MoonbitLower,
  node : Int32,
  out : Array[Int32],
) -> Unit {
  let named = self.tree.named_children(node)
  guard named.get(0) is Some(cond_node) else { return }
  // Lower the `else` branch BEFORE `cond` so `guard opt is Some(x) else { ... }`
  // does not leak failed `is`-pattern bindings into the `else` branch.
  let mut else_expr : Int32? = None
  for i in 1..<named.length() {
    let c = named[i]
    if self.tree.kind(c) == "guard_else_expression" {
      if self.tree.named_children(c).get(0) is Some(blk) {
        else_expr = Some(self.lower_expr(blk))
      }
    }
  }
  let cond = self.lower_expr(cond_node)
  out.push(
    self.builder.stmt(Guard(cond~, else_expr~, origin=self.tree.origin(node))),
  )
}

///|
fn MoonbitLower::lower_guard_let(
  self : MoonbitLower,
  node : Int32,
  out : Array[Int32],
) -> Unit {
  let named = self.tree.named_children(node)
  guard named.length() >= 2 else { return }
  let pat_node = named[0]
  let scrut_node = named[1]
  // Lower scrutinee before declaring pattern bindings.
  let scrutinee = self.lower_expr(scrut_node)
  let else_arms : Array[@lint.FlowArm] = []
  for i in 2..<named.length() {
    let c = named[i]
    if self.tree.kind(c) == "guard_let_else_expression" {
      for arm_node in self.tree.named_children(c) {
        if self.tree.kind(arm_node) == "case_clause" {
          if self.lower_case_clause(arm_node) is Some(arm) {
            else_arms.push(arm)
          }
        }
      }
    }
  }
  // Declare pattern locals in the enclosing block scope for continuation stmts.
  let pattern = self.lower_pattern(pat_node, None)
  out.push(
    self.builder.stmt(
      GuardLet(pattern~, scrutinee~, else_arms~, origin=self.tree.origin(node)),
    ),
  )
}

///|
fn MoonbitLower::lower_defer(
  self : MoonbitLower,
  node : Int32,
  out : Array[Int32],
) -> Unit {
  let on_error_only = self.tree.text(node).has_prefix("errdefer")
  guard self.tree.named_children(node).get(0) is Some(expr_node) else { return }
  let expr = self.lower_expr(expr_node)
  out.push(
    self.builder.stmt(
      Defer(expr~, on_error_only~, origin=self.tree.origin(node)),
    ),
  )
}

///|
/// Lower a MoonBit pattern node into `FlowPattern`. When `shared` is provided
/// (for `or_pattern` branches `A(x) | B(x)`), duplicate variable names reuse
/// the same `LocalId`.
fn MoonbitLower::lower_pattern(
  self : MoonbitLower,
  node : Int32,
  shared : Map[String, Int32]?,
) -> @lint.FlowPattern {
  let cur = self.unwrap_pattern(node)
  match self.tree.kind(cur) {
    "any_pattern" => Wildcard
    "lowercase_identifier" => {
      let name = self.tree.text(cur)
      let id = self.declare_pattern_local(name, shared)
      Bind(id, self.tree.origin(cur))
    }
    "qualified_identifier" => {
      let named = self.tree.named_children(cur)
      if named.length() == 1 &&
        self.tree.kind(named[0]) == "lowercase_identifier" {
        let name = self.tree.text(named[0])
        let id = self.declare_pattern_local(name, shared)
        Bind(id, self.tree.origin(named[0]))
      } else {
        Refutable
      }
    }
    "as_pattern" => {
      let named = self.tree.named_children(cur)
      guard named.length() >= 2 else { return Wildcard }
      let inner = self.lower_pattern(named[0], shared)
      let name_node = named[named.length() - 1]
      let id = self.declare_pattern_local(self.tree.text(name_node), shared)
      As(inner, id, self.tree.origin(name_node))
    }
    "tuple_pattern" => {
      let items = self.tree
        .named_children(cur)
        .map(c => self.lower_pattern(c, shared))
      Tuple(items)
    }
    "struct_pattern" => {
      let fields : Array[(String, @lint.FlowPattern)] = []
      for child in self.tree.named_children(cur) {
        let fp = if self.tree.kind(child) == "struct_field_pattern" {
          match self.tree.named_children(child).get(0) {
            Some(inner) => inner
            None => continue
          }
        } else {
          child
        }
        match self.tree.kind(fp) {
          "labeled_pattern" => {
            let parts = self.tree.named_children(fp)
            if parts.length() >= 2 {
              let field_name = self.tree.text(parts[0])
              let sub_pat = self.lower_pattern(parts[1], shared)
              fields.push((field_name, sub_pat))
            }
          }
          "labeled_pattern_pun" => {
            let name_node = match self.tree.named_children(fp).get(0) {
              Some(c) => c
              None => fp
            }
            let name = self.tree.text(name_node)
            let id = self.declare_pattern_local(name, shared)
            fields.push((name, Bind(id, self.tree.origin(name_node))))
          }
          _ => ()
        }
      }
      Struct(fields)
    }
    "array_pattern" => {
      let prefix : Array[@lint.FlowPattern] = []
      let suffix : Array[@lint.FlowPattern] = []
      let mut rest : (Int32, @lint.Origin)? = None
      let mut seen_rest = false
      for child in self.tree.named_children(cur) {
        if self.tree.kind(child) == "array_sub_pattern" {
          let raw_children = self.tree.non_extra_children(child)
          let has_dots = raw_children
            .iter()
            .any(c => !self.tree.is_named(c) && self.tree.kind(c) == "..")
          if has_dots {
            seen_rest = true
            let named = self.tree.named_children(child)
            if named.get(0) is Some(sub) {
              match self.tree.kind(sub) {
                "qualified_identifier" | "lowercase_identifier" => {
                  let name = self.tree.text(sub)
                  let id = self.declare_pattern_local(name, shared)
                  rest = Some((id, self.tree.origin(sub)))
                }
                "as_pattern" => {
                  let parts = self.tree.named_children(sub)
                  if parts.last() is Some(name_node) {
                    let name = self.tree.text(name_node)
                    let id = self.declare_pattern_local(name, shared)
                    rest = Some((id, self.tree.origin(name_node)))
                  }
                }
                _ => ()
              }
            }
            continue
          }
          let inner = match self.tree.named_children(child).get(0) {
            Some(sub) => sub
            None => continue
          }
          let pat = self.lower_pattern(inner, shared)
          if seen_rest {
            suffix.push(pat)
          } else {
            prefix.push(pat)
          }
        } else {
          let pat = self.lower_pattern(child, shared)
          if seen_rest {
            suffix.push(pat)
          } else {
            prefix.push(pat)
          }
        }
      }
      Array(prefix~, rest~, suffix~)
    }
    "constructor_pattern" => {
      let named = self.tree.named_children(cur)
      let mut ctor_name = ""
      let args : Array[(String?, @lint.FlowPattern)] = []
      for child in named {
        match self.tree.kind(child) {
          "constructor_expression" =>
            ctor_name = normalize_ctor_name(self.tree.text(child))
          "type_name" => ()
          "constructor_pattern_argument" => {
            let raw_parts = self.tree.non_extra_children(child)
            let has_eq = raw_parts
              .iter()
              .any(c => !self.tree.is_named(c) && self.tree.kind(c) == "=")
            let sub_named = self.tree.named_children(child)
            if has_eq && sub_named.length() >= 2 {
              let label = self.tree.text(sub_named[0])
              let pat = self.lower_pattern(sub_named[1], shared)
              args.push((Some(label), pat))
            } else if sub_named.length() == 1 &&
              self.tree.kind(sub_named[0]) == "label" {
              let raw_lbl = self.tree.text(sub_named[0])
              let label = raw_lbl.trim_end(chars="~").to_owned()
              let id = self.declare_pattern_local(label, shared)
              args.push((Some(label), Bind(id, self.tree.origin(sub_named[0]))))
            } else if sub_named.get(0) is Some(sub) {
              args.push((None, self.lower_pattern(sub, shared)))
            }
          }
          _ =>
            if ctor_name.is_empty() &&
              self.tree.kind(child) == "uppercase_identifier" {
              ctor_name = self.tree.text(child)
            } else {
              args.push((None, self.lower_pattern(child, shared)))
            }
        }
      }
      Constructor(name=ctor_name, args~)
    }
    "or_pattern" => {
      let branch_shared = match shared {
        Some(s) => s
        None => Map([])
      }
      let alts = self.tree
        .named_children(cur)
        .map(c => self.lower_pattern(c, Some(branch_shared)))
      Or(alts)
    }
    _ => Refutable
  }
}

///|
fn MoonbitLower::declare_pattern_local(
  self : MoonbitLower,
  name : String,
  shared : Map[String, Int32]?,
) -> Int32 {
  match shared {
    Some(map) =>
      match map.get(name) {
        Some(existing) => existing
        None => {
          let id = self.builder.declare_local(name)
          map[name] = id
          id
        }
      }
    None => self.builder.declare_local(name)
  }
}

///|
fn MoonbitLower::lower_case_clause(
  self : MoonbitLower,
  node : Int32,
) -> @lint.FlowArm? {
  let named = self.tree.named_children(node)
  guard named.length() >= 2 else { return None }
  self.builder.push_scope()
  let pat = self.lower_pattern(named[0], None)
  let mut guard_expr : Int32? = None
  let mut body_node = named[named.length() - 1]
  for i in 1..<named.length() {
    let c = named[i]
    if self.tree.kind(c) == "pattern_guard" {
      if self.tree.named_children(c).get(0) is Some(g) {
        guard_expr = Some(self.lower_expr(g))
      }
    } else {
      body_node = c
    }
  }
  let body = self.lower_expr(body_node)
  self.builder.pop_scope()
  Some({ pattern: pat, guard_expr, body, origin: self.tree.origin(node), })
}

///|
fn MoonbitLower::lower_expr(self : MoonbitLower, node : Int32) -> Int32 {
  if self.depth >= max_lower_depth {
    self.builder.abandon()
    return self.builder.expr(Literal(self.tree.origin(node)))
  }
  if !self.builder.step() {
    return self.builder.expr(Literal(self.tree.origin(node)))
  }
  self.depth += 1
  let res = self.lower_expr_inner(node)
  self.depth -= 1
  res
}

///|
fn MoonbitLower::lower_expr_inner(self : MoonbitLower, node : Int32) -> Int32 {
  let cur = self.unwrap_expr(node)
  let origin = self.tree.origin(cur)
  match self.tree.kind(cur) {
    "integer_literal"
    | "float_literal"
    | "boolean_literal"
    | "char_literal"
    | "byte_literal"
    | "bytes_literal"
    | "string_literal"
    | "unit_literal" => self.builder.expr(Literal(origin))
    "multiline_string_literal" => {
      let args : Array[Int32] = []
      for frag in self.tree.named_children(cur) {
        if self.tree.kind(frag) == "multiline_interpolation_fragment" {
          for content in self.tree.named_children(frag) {
            if self.tree.kind(content) == "multiline_interpolation_content" {
              for sub in self.tree.named_children(content) {
                if self.tree.kind(sub) == "interpolator" {
                  if self.tree.named_children(sub).get(0) is Some(inner) {
                    args.push(self.lower_expr(inner))
                  }
                }
              }
            } else if self.tree.kind(content) == "interpolator" {
              if self.tree.named_children(content).get(0) is Some(inner) {
                args.push(self.lower_expr(inner))
              }
            }
          }
        }
      }
      if args.is_empty() {
        self.builder.expr(Literal(origin))
      } else {
        self.builder.expr(Compute(args, origin))
      }
    }
    "qualified_identifier" | "lowercase_identifier" =>
      match self.try_extract_place(cur) {
        Some(place) => self.builder.expr(Read(place, origin))
        None => self.builder.expr(Literal(origin))
      }
    "access_expression" => {
      // Always lower recursively through `Project` so intermediate accesses
      // (e.g. `$X.secret` in `x.secret.data`) and dynamic nested indices
      // (`items[get_index(secret)].secret`) are evaluated for taint events.
      let named = self.tree.named_children(cur)
      guard named.length() >= 2 else {
        return self.builder.expr(Literal(origin))
      }
      let base = self.lower_expr(named[0])
      let acc = self.tree.text(named[1])
      let stripped = acc.strip_prefix(".").unwrap_or(acc).to_owned()
      let proj = match parse_nonneg_int(stripped) {
        Some(i) => @lint.Projection::TupleItem(i)
        None => Field(stripped)
      }
      self.builder.expr(Project(base, proj, origin))
    }
    "array_access_expression" => {
      let named = self.tree.named_children(cur)
      let is_slice = self.tree
        .non_extra_children(cur)
        .iter()
        .any(c => !self.tree.is_named(c) && self.tree.kind(c) == ":")
      if is_slice {
        guard named.get(0) is Some(base_node) else {
          return self.builder.expr(Literal(origin))
        }
        let base = self.lower_expr(base_node)
        let eval_stmts : Array[Int32] = []
        for i in 1..<named.length() {
          let bound_e = self.lower_expr(named[i])
          eval_stmts.push(
            self.builder.stmt(Eval(bound_e, self.tree.origin(named[i]))),
          )
        }
        let elem = self.builder.expr(Project(base, AnyIndex, origin))
        let sliced = self.builder.expr(Aggregate([(AnyIndex, elem)], origin))
        if !eval_stmts.is_empty() {
          self.builder.expr(Block(eval_stmts, Some(sliced), origin))
        } else {
          sliced
        }
      } else {
        guard named.length() >= 2 else {
          return self.builder.expr(Literal(origin))
        }
        let idx_node = self.unwrap_expr(named[1])
        let base = self.lower_expr(named[0])
        let idx_e = self.lower_expr(idx_node)
        let proj = if self.tree.kind(idx_node) == "integer_literal" {
          match parse_nonneg_int(self.tree.text(idx_node)) {
            Some(i) => @lint.Projection::Index(i)
            None => AnyIndex
          }
        } else {
          AnyIndex
        }
        let read_val = self.builder.expr(Project(base, proj, origin))
        // Ensure dynamic index expression is evaluated for any embedded sinks.
        if self.tree.kind(idx_node) != "integer_literal" {
          let eval_idx = self.builder.stmt(
            Eval(idx_e, self.tree.origin(idx_node)),
          )
          self.builder.expr(Block([eval_idx], Some(read_val), origin))
        } else {
          read_val
        }
      }
    }
    "block_expression" => self.lower_block(cur)
    "if_expression" => self.lower_if(cur)
    "match_expression" => self.lower_match(cur)
    "while_expression" => self.lower_while(cur)
    "for_expression" => self.lower_for(cur)
    "for_in_expression" => self.lower_for_in(cur)
    "loop_expression" => self.lower_matrix_loop(cur)
    "try_catch_expression" => self.lower_try_catch(cur)
    "try_expression" =>
      match self.tree.named_children(cur).get(0) {
        Some(inner) =>
          if self.tree.text(cur).has_prefix("try?") {
            let body = self.lower_expr(inner)
            self.builder.push_scope()
            let err_id = self.builder.declare_local("$tryq_err")
            let err_read = self.builder.expr(
              Read(@lint.Place::local_var(err_id), origin),
            )
            let err_payload = self.builder.expr(
              Aggregate([(Payload(0), err_read)], origin),
            )
            let err_wrap = self.builder.expr(
              Aggregate([(Variant("Err"), err_payload)], origin),
            )
            self.builder.pop_scope()
            self.builder.push_scope()
            let ok_id = self.builder.declare_local("$tryq_ok")
            let ok_read = self.builder.expr(
              Read(@lint.Place::local_var(ok_id), origin),
            )
            let ok_payload = self.builder.expr(
              Aggregate([(Payload(0), ok_read)], origin),
            )
            let ok_wrap = self.builder.expr(
              Aggregate([(Variant("Ok"), ok_payload)], origin),
            )
            self.builder.pop_scope()
            self.builder.expr(
              Try(
                body~,
                catch_arms=[
                  {
                    pattern: Bind(err_id, @lint.Origin::empty()),
                    guard_expr: None,
                    body: err_wrap,
                    origin,
                  },
                ],
                noraise_arms=[
                  {
                    pattern: Bind(ok_id, @lint.Origin::empty()),
                    guard_expr: None,
                    body: ok_wrap,
                    origin,
                  },
                ],
                origin~,
              ),
            )
          } else {
            self.lower_expr(inner)
          }
        None => self.builder.expr(Literal(origin))
      }
    "apply_expression" => self.lower_apply(cur)
    "dot_apply_expression" => self.lower_dot_apply(cur, ReturnValue)
    "dot_dot_apply_expression" => self.lower_dot_apply(cur, ReceiverValue)
    "binary_expression" => self.lower_binary(cur)
    "is_expression" => self.lower_is(cur)
    "struct_expression" => self.lower_struct_expr(cur)
    "tuple_expression" => {
      let fields : Array[(@lint.Projection, Int32)] = []
      for i, c in self.tree.named_children(cur) {
        fields.push((TupleItem(i), self.lower_expr(c)))
      }
      self.builder.expr(Aggregate(fields, origin))
    }
    "array_expression" => {
      let fields : Array[(@lint.Projection, Int32)] = []
      let mut idx = 0
      let mut has_spread = false
      let mut next_is_spread = false
      for c in self.tree.non_extra_children(cur) {
        if !self.tree.is_named(c) {
          if self.tree.kind(c) == ".." {
            next_is_spread = true
          }
          continue
        }
        let elem_expr = self.lower_expr(c)
        if next_is_spread {
          let spread_elem = self.builder.expr(
            Project(elem_expr, AnyIndex, self.tree.origin(c)),
          )
          fields.push((AnyIndex, spread_elem))
          has_spread = true
          next_is_spread = false
        } else if has_spread {
          fields.push((AnyIndex, elem_expr))
        } else {
          fields.push((Index(idx), elem_expr))
          idx += 1
        }
      }
      self.builder.expr(Aggregate(fields, origin))
    }
    "string_interpolation" => {
      let args : Array[Int32] = []
      for c in self.tree.named_children(cur) {
        if self.tree.kind(c) == "interpolator" {
          if self.tree.named_children(c).get(0) is Some(inner) {
            args.push(self.lower_expr(inner))
          }
        }
      }
      self.builder.expr(Compute(args, origin))
    }
    "anonymous_lambda_expression"
    | "anonymous_matrix_lambda_expression"
    | "arrow_function_expression"
    | "pipe_arrow_function_expression" => self.lower_anon_closure(cur)
    "named_lambda_expression" | "named_matrix_expression" =>
      self.lower_named_closure(cur).1
    "constructor_expression" =>
      self.builder.expr(
        Aggregate(
          [
            (
              Variant(normalize_ctor_name(self.tree.text(cur))),
              self.builder.expr(Literal(origin)),
            ),
          ],
          origin,
        ),
      )
    "return_expression"
    | "raise_expression"
    | "break_expression"
    | "continue_expression"
    | "let_expression"
    | "let_mut_expression"
    | "assign_expression"
    | "guard_expression"
    | "guard_let_expression"
    | "defer_expression" => {
      let stmts : Array[Int32] = []
      self.lower_stmt_into(cur, stmts)
      self.builder.expr(Block(stmts, None, origin))
    }
    _ => {
      let args = self.tree.named_children(cur).map(c => self.lower_expr(c))
      if args.is_empty() {
        self.builder.expr(Literal(origin))
      } else {
        self.builder.expr(Compute(args, origin))
      }
    }
  }
}

///|
fn MoonbitLower::lower_if(self : MoonbitLower, node : Int32) -> Int32 {
  let named = self.tree.named_children(node)
  guard named.length() >= 2 else {
    return self.builder.expr(Literal(self.tree.origin(node)))
  }
  // Open an extra scope so `if x is Some(v) { ... }` bindings stay scoped to
  // the condition continuation and `then` branch, NOT the `else` branch.
  self.builder.push_scope()
  let cond = self.lower_expr(named[0])
  let then_expr = self.lower_expr(named[1])
  self.builder.pop_scope()
  let else_expr = match named.get(2) {
    Some(ec) if self.tree.kind(ec) == "else_clause" =>
      self.tree.named_children(ec).get(0).map(e => self.lower_expr(e))
    Some(ec) => Some(self.lower_expr(ec))
    None => None
  }
  self.builder.expr(
    If(cond~, then_expr~, else_expr~, origin=self.tree.origin(node)),
  )
}

///|
fn MoonbitLower::lower_match(self : MoonbitLower, node : Int32) -> Int32 {
  let named = self.tree.named_children(node)
  guard named.get(0) is Some(scrut_node) else {
    return self.builder.expr(Literal(self.tree.origin(node)))
  }
  let scrutinee = self.lower_expr(scrut_node)
  let arms : Array[@lint.FlowArm] = []
  for i in 1..<named.length() {
    let c = named[i]
    if self.tree.kind(c) == "case_clause" {
      if self.lower_case_clause(c) is Some(arm) {
        arms.push(arm)
      }
    }
  }
  self.builder.expr(Match(scrutinee~, arms~, origin=self.tree.origin(node)))
}

///|
fn MoonbitLower::lower_while(self : MoonbitLower, node : Int32) -> Int32 {
  let mut label : String? = None
  let mut cond_node = -1
  let mut body_node = -1
  let mut nobreak_node = -1
  for c in self.tree.named_children(node) {
    match self.tree.kind(c) {
      "loop_label" => label = Some(self.normalize_loop_label(c))
      "else_clause" | "nobreak_clause" =>
        if self.tree.named_children(c).get(0) is Some(nb) {
          nobreak_node = nb
        }
      "block_expression" if cond_node >= 0 && body_node < 0 => body_node = c
      _ =>
        if cond_node < 0 {
          cond_node = c
        } else if body_node < 0 {
          body_node = c
        }
    }
  }
  guard cond_node >= 0 && body_node >= 0 else {
    return self.builder.expr(Literal(self.tree.origin(node)))
  }
  self.builder.push_scope()
  let cond = self.lower_expr(cond_node)
  let body = self.lower_expr(body_node)
  self.builder.pop_scope()
  let after_loop = if nobreak_node >= 0 {
    Some(self.lower_expr(nobreak_node))
  } else {
    None
  }
  self.builder.expr(
    WhileLoop(cond~, body~, after_loop~, label~, origin=self.tree.origin(node)),
  )
}

///|
fn MoonbitLower::lower_for(self : MoonbitLower, node : Int32) -> Int32 {
  self.builder.push_scope()
  let children = self.tree.non_extra_children(node)
  let mut label : String? = None
  let mut body_node = -1
  let mut nobreak_node = -1
  let mut section = 0 // 0 = init, 1 = cond, 2 = step
  let init_binders : Array[Int32] = []
  let mut cond_node = -1
  let step_binders : Array[Int32] = []
  for c in children {
    let k = self.tree.kind(c)
    if !self.tree.is_named(c) {
      if k == ";" && body_node < 0 {
        section += 1
      }
      continue
    }
    match k {
      "loop_label" => label = Some(self.normalize_loop_label(c))
      "block_expression" if body_node < 0 => body_node = c
      "else_clause" | "nobreak_clause" =>
        if self.tree.named_children(c).get(0) is Some(nb) {
          nobreak_node = nb
        }
      "where_clause" => ()
      "for_binder" =>
        if section == 0 {
          init_binders.push(c)
        } else {
          step_binders.push(c)
        }
      _ => if section == 1 && cond_node < 0 && body_node < 0 { cond_node = c }
    }
  }
  let init_stmts : Array[Int32] = []
  let binder_ids : Array[Int32] = []
  for b in init_binders {
    let parts = self.tree.named_children(b)
    if parts.length() >= 2 {
      let rhs = self.lower_expr(parts[1])
      let local_id = self.builder.declare_local(self.tree.text(parts[0]))
      binder_ids.push(local_id)
      init_stmts.push(
        self.builder.stmt(
          Bind(
            Bind(local_id, self.tree.origin(parts[0])),
            rhs,
            self.tree.origin(b),
          ),
        ),
      )
    }
  }
  let cond = if cond_node >= 0 {
    Some(self.lower_expr(cond_node))
  } else {
    None
  }
  let body = if body_node >= 0 {
    self.lower_expr(body_node)
  } else {
    self.builder.expr(Literal(self.tree.origin(node)))
  }
  // Simultaneous step update: evaluate all RHS expressions into fresh temps
  // before writing any loop binder so `a = "", b = a` reads the old `a`.
  let step_stmts = self.lower_simultaneous_for_steps(step_binders)
  let after_loop = if nobreak_node >= 0 {
    Some(self.lower_expr(nobreak_node))
  } else {
    None
  }
  self.builder.pop_scope()
  self.builder.expr(
    ForLoop(
      init=init_stmts,
      cond~,
      step=step_stmts,
      binders=binder_ids,
      body~,
      after_loop~,
      label~,
      origin=self.tree.origin(node),
    ),
  )
}

///|
fn MoonbitLower::lower_simultaneous_for_steps(
  self : MoonbitLower,
  step_binders : Array[Int32],
) -> Array[Int32] {
  let step_stmts : Array[Int32] = []
  let step_evals : Array[(Int32, Int32, @lint.Origin)] = []
  for b in step_binders {
    let parts = self.tree.named_children(b)
    if parts.length() >= 2 {
      let rhs = self.lower_expr(parts[1])
      if self.builder.resolve_local(self.tree.text(parts[0])) is Some(lid) {
        step_evals.push((lid, rhs, self.tree.origin(b)))
      }
    }
  }
  if step_evals.length() <= 1 {
    for entry in step_evals {
      step_stmts.push(
        self.builder.stmt(
          Store(@lint.Place::local_var(entry.0), entry.1, entry.2),
        ),
      )
    }
    return step_stmts
  }
  let temps : Array[(Int32, Int32, @lint.Origin)] = []
  for i, entry in step_evals {
    let tmp = self.builder.declare_local("$step_tmp_\{i}")
    step_stmts.push(
      self.builder.stmt(
        Bind(Bind(tmp, @lint.Origin::empty()), entry.1, entry.2),
      ),
    )
    temps.push((entry.0, tmp, entry.2))
  }
  for entry in temps {
    let read_tmp = self.builder.expr(
      Read(@lint.Place::local_var(entry.1), @lint.Origin::empty()),
    )
    step_stmts.push(
      self.builder.stmt(
        Store(@lint.Place::local_var(entry.0), read_tmp, entry.2),
      ),
    )
  }
  step_stmts
}

///|
fn MoonbitLower::lower_for_in(self : MoonbitLower, node : Int32) -> Int32 {
  let children = self.tree.non_extra_children(node)
  let mut label : String? = None
  let mut in_idx = -1
  let mut body_node = -1
  let mut nobreak_node = -1
  for i, c in children {
    let k = self.tree.kind(c)
    if !self.tree.is_named(c) && k == "in" && in_idx < 0 {
      in_idx = i
      continue
    }
    if !self.tree.is_named(c) {
      continue
    }
    match k {
      "loop_label" => label = Some(self.normalize_loop_label(c))
      "block_expression" if body_node < 0 => body_node = c
      "else_clause" | "nobreak_clause" =>
        if self.tree.named_children(c).get(0) is Some(nb) {
          nobreak_node = nb
        }
      _ => ()
    }
  }
  guard in_idx >= 0 && body_node >= 0 else {
    return self.builder.expr(Literal(self.tree.origin(node)))
  }
  let mut iter_idx = -1
  for i in (in_idx + 1)..<children.length() {
    let c = children[i]
    if c == body_node {
      break
    }
    if self.tree.is_named(c) {
      iter_idx = i
      break
    }
  }
  guard iter_idx >= 0 else {
    return self.builder.expr(Literal(self.tree.origin(node)))
  }
  let iter = self.lower_expr(children[iter_idx])
  // Collect optional accumulator `for_binder`s (`for v in xs; acc = init; acc = step { ... }`).
  let acc_init_binders : Array[Int32] = []
  let acc_step_binders : Array[Int32] = []
  let mut semi_count = 0
  for i in (iter_idx + 1)..<children.length() {
    let c = children[i]
    if c == body_node {
      break
    }
    let k = self.tree.kind(c)
    if !self.tree.is_named(c) {
      if k == ";" {
        semi_count += 1
      }
      continue
    }
    if k == "for_binder" {
      if semi_count <= 1 {
        acc_init_binders.push(c)
      } else {
        acc_step_binders.push(c)
      }
    }
  }
  self.builder.push_scope()
  let init_stmts : Array[Int32] = []
  let binder_ids : Array[Int32] = []
  for b in acc_init_binders {
    let parts = self.tree.named_children(b)
    if parts.length() >= 2 {
      let rhs = self.lower_expr(parts[1])
      let local_id = self.builder.declare_local(self.tree.text(parts[0]))
      binder_ids.push(local_id)
      init_stmts.push(
        self.builder.stmt(
          Bind(
            Bind(local_id, self.tree.origin(parts[0])),
            rhs,
            self.tree.origin(b),
          ),
        ),
      )
    }
  }
  let pat_nodes : Array[Int32] = []
  for i in 0..<in_idx {
    let c = children[i]
    if self.tree.is_named(c) && self.tree.kind(c) != "loop_label" {
      pat_nodes.push(c)
    }
  }
  let patterns = pat_nodes.map(p => self.lower_pattern(p, None))
  let body = self.lower_expr(body_node)
  let step_stmts = self.lower_simultaneous_for_steps(acc_step_binders)
  let after_loop = if nobreak_node >= 0 {
    Some(self.lower_expr(nobreak_node))
  } else {
    None
  }
  self.builder.pop_scope()
  self.builder.expr(
    ForInLoop(
      patterns~,
      iter~,
      init=init_stmts,
      step=step_stmts,
      binders=binder_ids,
      body~,
      after_loop~,
      label~,
      origin=self.tree.origin(node),
    ),
  )
}

///|
fn MoonbitLower::lower_matrix_loop(self : MoonbitLower, node : Int32) -> Int32 {
  let mut label : String? = None
  let init_exprs : Array[Int32] = []
  let arm_nodes : Array[Int32] = []
  for c in self.tree.named_children(node) {
    match self.tree.kind(c) {
      "loop_label" => label = Some(self.normalize_loop_label(c))
      "matrix_case_clause" => arm_nodes.push(c)
      _ => init_exprs.push(c)
    }
  }
  self.builder.push_scope()
  let inits : Array[(Int32, Int32)] = []
  for i, e in init_exprs {
    let v = self.lower_expr(e)
    let slot = self.builder.declare_local("$loop_\{i}")
    inits.push((slot, v))
  }
  let arms : Array[@lint.MatrixArm] = []
  for arm_node in arm_nodes {
    let children = self.tree.non_extra_children(arm_node)
    let mut arrow_idx = -1
    for i, c in children {
      if !self.tree.is_named(c) && self.tree.kind(c) == "=>" {
        arrow_idx = i
        break
      }
    }
    if arrow_idx < 0 {
      continue
    }
    self.builder.push_scope()
    let pats : Array[@lint.FlowPattern] = []
    let mut guard_expr : Int32? = None
    for i in 0..<arrow_idx {
      let c = children[i]
      if !self.tree.is_named(c) {
        continue
      }
      if self.tree.kind(c) == "pattern_guard" {
        if self.tree.named_children(c).get(0) is Some(g) {
          guard_expr = Some(self.lower_expr(g))
        }
      } else {
        pats.push(self.lower_pattern(c, None))
      }
    }
    let mut body_expr = self.builder.expr(Literal(self.tree.origin(arm_node)))
    for i in (arrow_idx + 1)..<children.length() {
      if self.tree.is_named(children[i]) {
        body_expr = self.lower_expr(children[i])
        break
      }
    }
    self.builder.pop_scope()
    arms.push({
      patterns: pats,
      guard_expr,
      body: body_expr,
      origin: self.tree.origin(arm_node),
    })
  }
  self.builder.pop_scope()
  self.builder.expr(
    MatrixLoop(inits~, arms~, label~, origin=self.tree.origin(node)),
  )
}

///|
fn MoonbitLower::lower_try_catch(self : MoonbitLower, node : Int32) -> Int32 {
  let named = self.tree.named_children(node)
  guard named.get(0) is Some(body_node) else {
    return self.builder.expr(Literal(self.tree.origin(node)))
  }
  let body = self.lower_expr(body_node)
  let catch_arms : Array[@lint.FlowArm] = []
  let noraise_arms : Array[@lint.FlowArm] = []
  for i in 1..<named.length() {
    let c = named[i]
    match self.tree.kind(c) {
      "try_catch_clause" =>
        for sub in self.tree.named_children(c) {
          match self.tree.kind(sub) {
            "case_clause" =>
              if self.lower_case_clause(sub) is Some(arm) {
                catch_arms.push(arm)
              }
            "noraise_clause" =>
              for nr in self.tree.named_children(sub) {
                if self.tree.kind(nr) == "case_clause" {
                  if self.lower_case_clause(nr) is Some(arm) {
                    noraise_arms.push(arm)
                  }
                }
              }
            _ => ()
          }
        }
      "noraise_clause" | "try_else_clause" =>
        for nr in self.tree.named_children(c) {
          if self.tree.kind(nr) == "case_clause" {
            if self.lower_case_clause(nr) is Some(arm) {
              noraise_arms.push(arm)
            }
          }
        }
      _ => ()
    }
  }
  self.builder.expr(
    Try(body~, catch_arms~, noraise_arms~, origin=self.tree.origin(node)),
  )
}

///|
fn MoonbitLower::lower_arguments(
  self : MoonbitLower,
  args_parent : Int32,
) -> Array[@lint.CallArg] {
  let out : Array[@lint.CallArg] = []
  for child in self.tree.named_children(args_parent) {
    let arg = if self.tree.kind(child) == "argument" {
      match self.tree.named_children(child).get(0) {
        Some(inner) => inner
        None => continue
      }
    } else {
      child
    }
    match self.tree.kind(arg) {
      "labelled_argument" | "optional_argument" => {
        let parts = self.tree.named_children(arg)
        if parts.length() >= 2 {
          let label = self.tree.text(parts[0]).trim_end(chars="~?").to_owned()
          let expr_node = parts[1]
          out.push({
            value: self.lower_expr(expr_node),
            label: Some(label),
            place: self.try_extract_place(expr_node),
            origin: self.tree.origin(expr_node),
          })
        }
      }
      "forwarded_labelled_argument" | "forwarded_optional_argument" => {
        let name = self.tree.text(arg).trim_end(chars="~?").to_owned()
        let arg_origin = self.forwarded_arg_origin(arg, name)
        let place = self.builder
          .resolve_local(name)
          .map(id => @lint.Place::local_var(id))
        let val = match place {
          Some(p) => self.builder.expr(Read(p, arg_origin))
          None => self.builder.expr(Literal(arg_origin))
        }
        out.push({ value: val, label: Some(name), place, origin: arg_origin, })
      }
      _ =>
        out.push({
          value: self.lower_expr(arg),
          label: None,
          place: self.try_extract_place(arg),
          origin: self.tree.origin(arg),
        })
    }
  }
  out
}

///|
fn MoonbitLower::lower_apply(self : MoonbitLower, node : Int32) -> Int32 {
  let named = self.tree.named_children(node)
  guard named.length() >= 2 else {
    return self.builder.expr(Literal(self.tree.origin(node)))
  }
  let callee_node = self.unwrap_expr(named[0])
  let mut args_node = named[named.length() - 1]
  for c in named {
    if self.tree.kind(c) == "arguments" {
      args_node = c
      break
    }
  }
  let arguments = self.lower_arguments(args_node)
  let origin = self.tree.origin(node)
  // Constructor application (`Some(x)`, `DetailError(d)`, `Ok(v)`): preserve
  // `Variant(name)` -> `Payload(i)` / `Field(label)` shape so `match` and
  // `catch` destructuring remain field- and payload-sensitive!
  if self.tree.kind(callee_node) == "constructor_expression" {
    let ctor_name = normalize_ctor_name(self.tree.text(callee_node))
    let payload_fields : Array[(@lint.Projection, Int32)] = []
    for i, a in arguments {
      let step = match a.label {
        Some(l) => @lint.Projection::Field(l)
        None => Payload(i)
      }
      payload_fields.push((step, a.value))
    }
    let inner_agg = self.builder.expr(Aggregate(payload_fields, origin))
    return self.builder.expr(
      Aggregate([(Variant(ctor_name), inner_agg)], origin),
    )
  }
  let callee = self.lower_expr(callee_node)
  self.builder.expr(
    Call({
      callee: Some(callee),
      receiver: None,
      receiver_place: None,
      arguments,
      result: ReturnValue,
      may_raise: true,
      origin,
    }),
  )
}

///|
fn MoonbitLower::lower_dot_apply_args(
  self : MoonbitLower,
  named : Array[Int32],
) -> Array[@lint.CallArg] {
  let arguments : Array[@lint.CallArg] = []
  for i in 2..<named.length() {
    let c = named[i]
    if self.tree.kind(c) == "argument" {
      let inner = match self.tree.named_children(c).get(0) {
        Some(sub) => sub
        None => continue
      }
      match self.tree.kind(inner) {
        "labelled_argument" | "optional_argument" => {
          let parts = self.tree.named_children(inner)
          if parts.length() >= 2 {
            let label = self.tree.text(parts[0]).trim_end(chars="~?").to_owned()
            arguments.push({
              value: self.lower_expr(parts[1]),
              label: Some(label),
              place: self.try_extract_place(parts[1]),
              origin: self.tree.origin(parts[1]),
            })
          }
        }
        "forwarded_labelled_argument" | "forwarded_optional_argument" => {
          let name = self.tree.text(inner).trim_end(chars="~?").to_owned()
          let arg_origin = self.forwarded_arg_origin(inner, name)
          let place = self.builder
            .resolve_local(name)
            .map(id => @lint.Place::local_var(id))
          let val = match place {
            Some(p) => self.builder.expr(Read(p, arg_origin))
            None => self.builder.expr(Literal(arg_origin))
          }
          arguments.push({
            value: val,
            label: Some(name),
            place,
            origin: arg_origin,
          })
        }
        _ =>
          arguments.push({
            value: self.lower_expr(inner),
            label: None,
            place: self.try_extract_place(inner),
            origin: self.tree.origin(inner),
          })
      }
    }
  }
  arguments
}

///|
fn MoonbitLower::lower_dot_apply(
  self : MoonbitLower,
  node : Int32,
  result : @lint.CallResult,
) -> Int32 {
  let named = self.tree.named_children(node)
  guard named.length() >= 2 else {
    return self.builder.expr(Literal(self.tree.origin(node)))
  }
  let recv_node = named[0]
  let receiver = self.lower_expr(recv_node)
  let receiver_place = self.try_extract_place(recv_node)
  let arguments = self.lower_dot_apply_args(named)
  self.builder.expr(
    Call({
      callee: None,
      receiver: Some(receiver),
      receiver_place,
      arguments,
      result,
      may_raise: true,
      origin: self.tree.origin(node),
    }),
  )
}

///|
fn MoonbitLower::lower_binary(self : MoonbitLower, node : Int32) -> Int32 {
  let children = self.tree.non_extra_children(node)
  let named = self.tree.named_children(node)
  guard named.length() >= 2 else {
    return self.builder.expr(Literal(self.tree.origin(node)))
  }
  let mut op = ""
  for c in children {
    if !self.tree.is_named(c) {
      op = self.tree.kind(c)
      break
    }
  }
  let origin = self.tree.origin(node)
  match op {
    "&&" =>
      self.builder.expr(
        ShortCircuit(
          is_and=true,
          lhs=self.lower_expr(named[0]),
          rhs=self.lower_expr(named[1]),
          origin~,
        ),
      )
    "||" =>
      self.builder.expr(
        ShortCircuit(
          is_and=false,
          lhs=self.lower_expr(named[0]),
          rhs=self.lower_expr(named[1]),
          origin~,
        ),
      )
    "|>" => {
      // `lhs |> f(arg1, ...)` or `lhs |> f`: lower as a single call containing
      // both the piped argument and any explicit arguments in evaluation order.
      let lhs_val = self.lower_expr(named[0])
      let lhs_place = self.try_extract_place(named[0])
      let piped_arg : @lint.CallArg = {
        value: lhs_val,
        label: None,
        place: lhs_place,
        origin: self.tree.origin(named[0]),
      }
      let rhs_node = self.unwrap_expr(named[1])
      match self.tree.kind(rhs_node) {
        "apply_expression" => {
          let rhs_named = self.tree.named_children(rhs_node)
          if rhs_named.length() >= 2 {
            let callee_node = self.unwrap_expr(rhs_named[0])
            let mut args_node = rhs_named[rhs_named.length() - 1]
            for c in rhs_named {
              if self.tree.kind(c) == "arguments" {
                args_node = c
                break
              }
            }
            let explicit_args = self.lower_arguments(args_node)
            let arguments = [piped_arg, ..explicit_args]
            if self.tree.kind(callee_node) == "constructor_expression" {
              let ctor_name = normalize_ctor_name(self.tree.text(callee_node))
              let payload_fields : Array[(@lint.Projection, Int32)] = []
              for i, a in arguments {
                let step = match a.label {
                  Some(l) => @lint.Projection::Field(l)
                  None => Payload(i)
                }
                payload_fields.push((step, a.value))
              }
              let inner_agg = self.builder.expr(
                Aggregate(payload_fields, origin),
              )
              return self.builder.expr(
                Aggregate([(Variant(ctor_name), inner_agg)], origin),
              )
            }
            let callee = self.lower_expr(callee_node)
            return self.builder.expr(
              Call({
                callee: Some(callee),
                receiver: None,
                receiver_place: None,
                arguments,
                result: ReturnValue,
                may_raise: true,
                origin,
              }),
            )
          }
        }
        "dot_apply_expression" => {
          let rhs_named = self.tree.named_children(rhs_node)
          if rhs_named.length() >= 2 {
            let recv_node = rhs_named[0]
            let receiver = self.lower_expr(recv_node)
            let receiver_place = self.try_extract_place(recv_node)
            let explicit_args = self.lower_dot_apply_args(rhs_named)
            return self.builder.expr(
              Call({
                callee: None,
                receiver: Some(receiver),
                receiver_place,
                arguments: [piped_arg, ..explicit_args],
                result: ReturnValue,
                may_raise: true,
                origin,
              }),
            )
          }
        }
        _ => ()
      }
      let rhs_val = self.lower_expr(rhs_node)
      self.builder.expr(
        Call({
          callee: Some(rhs_val),
          receiver: None,
          receiver_place: None,
          arguments: [piped_arg],
          result: ReturnValue,
          may_raise: true,
          origin,
        }),
      )
    }
    "<|" => {
      let lhs_node = self.unwrap_expr(named[0])
      let rhs_val = self.lower_expr(named[1])
      let rhs_place = self.try_extract_place(named[1])
      let piped_arg : @lint.CallArg = {
        value: rhs_val,
        label: None,
        place: rhs_place,
        origin: self.tree.origin(named[1]),
      }
      if self.tree.kind(lhs_node) == "apply_expression" {
        let lhs_named = self.tree.named_children(lhs_node)
        if lhs_named.length() >= 2 {
          let callee_node = self.unwrap_expr(lhs_named[0])
          let mut args_node = lhs_named[lhs_named.length() - 1]
          for c in lhs_named {
            if self.tree.kind(c) == "arguments" {
              args_node = c
              break
            }
          }
          let explicit_args = self.lower_arguments(args_node)
          let callee = self.lower_expr(callee_node)
          return self.builder.expr(
            Call({
              callee: Some(callee),
              receiver: None,
              receiver_place: None,
              arguments: [..explicit_args, piped_arg],
              result: ReturnValue,
              may_raise: true,
              origin,
            }),
          )
        }
      }
      let lhs_val = self.lower_expr(lhs_node)
      self.builder.expr(
        Call({
          callee: Some(lhs_val),
          receiver: None,
          receiver_place: None,
          arguments: [piped_arg],
          result: ReturnValue,
          may_raise: true,
          origin,
        }),
      )
    }
    _ => {
      let lhs = self.lower_expr(named[0])
      let rhs = self.lower_expr(named[1])
      self.builder.expr(Compute([lhs, rhs], origin))
    }
  }
}

///|
fn MoonbitLower::lower_is(self : MoonbitLower, node : Int32) -> Int32 {
  let named = self.tree.named_children(node)
  let origin = self.tree.origin(node)
  guard named.length() >= 2 else { return self.builder.expr(Literal(origin)) }
  let scrut = self.lower_expr(named[0])
  // Bind pattern variables in the enclosing scope so `guard v is Some(x)`
  // and `if v is Some(x) && check(x)` expose `x` cleanly.
  let pat = self.lower_pattern(named[1], None)
  let bind_stmt = self.builder.stmt(Bind(pat, scrut, origin))
  let lit = self.builder.expr(Literal(origin))
  self.builder.expr(Block([bind_stmt], Some(lit), origin))
}

///|
fn MoonbitLower::lower_struct_expr(self : MoonbitLower, node : Int32) -> Int32 {
  let children = self.tree.non_extra_children(node)
  let origin = self.tree.origin(node)
  let mut base_node = -1
  let fields : Array[(String, Int32)] = []
  let mut seen_dots = false
  for c in children {
    if !self.tree.is_named(c) {
      if self.tree.kind(c) == ".." {
        seen_dots = true
      }
      continue
    }
    if seen_dots && base_node < 0 {
      base_node = c
      seen_dots = false
      continue
    }
    let fe = if self.tree.kind(c) == "struct_field_expression" {
      match self.tree.named_children(c).get(0) {
        Some(inner) => inner
        None => continue
      }
    } else {
      c
    }
    match self.tree.kind(fe) {
      "labeled_expression" => {
        let parts = self.tree.named_children(fe)
        if parts.length() >= 2 {
          fields.push((self.tree.text(parts[0]), self.lower_expr(parts[1])))
        }
      }
      "labeled_expression_pun" => {
        let id_node = match self.tree.named_children(fe).get(0) {
          Some(sub) => sub
          None => fe
        }
        let name = self.tree.text(id_node)
        let val = match self.builder.resolve_local(name) {
          Some(lid) =>
            self.builder.expr(
              Read(@lint.Place::local_var(lid), self.tree.origin(id_node)),
            )
          None => self.builder.expr(Literal(self.tree.origin(id_node)))
        }
        fields.push((name, val))
      }
      _ => ()
    }
  }
  if base_node >= 0 {
    let base = self.lower_expr(base_node)
    self.builder.expr(StructUpdate(base~, fields~, origin~))
  } else {
    let agg : Array[(@lint.Projection, Int32)] = fields.map(f => {
      (Field(f.0), f.1)
    })
    self.builder.expr(Aggregate(agg, origin))
  }
}

///|

///|
/// Lower `matrix_case_clause*` of a matrix lambda (`fn { p => body; ... }`) or
/// local matrix function (`fn h { p => body; ... }`) into a `Match` over
/// synthetic parameters so every arm is analyzed as an alternative control-flow
/// branch.
fn MoonbitLower::lower_matrix_fn_body(
  self : MoonbitLower,
  arm_nodes : Array[Int32],
  origin : @lint.Origin,
) -> Int32 {
  let mut arity = 1
  if arm_nodes.get(0) is Some(first) {
    let children = self.tree.non_extra_children(first)
    let mut pat_count = 0
    for c in children {
      if !self.tree.is_named(c) && self.tree.kind(c) == "=>" {
        break
      }
      if self.tree.is_named(c) && self.tree.kind(c) != "if_guard" {
        pat_count += 1
      }
    }
    if pat_count > 1 {
      arity = pat_count
    }
  }
  let param_ids : Array[Int32] = []
  for i in 0..<arity {
    param_ids.push(
      self.builder.declare_param("$matrix_arg_\{i}", @lint.Origin::empty()),
    )
  }
  let scrutinee = if param_ids.length() == 1 {
    self.builder.expr(
      Read(@lint.Place::local_var(param_ids[0]), @lint.Origin::empty()),
    )
  } else {
    let items : Array[(@lint.Projection, Int32)] = param_ids.mapi((i, pid) => {
      (
        TupleItem(i),
        self.builder.expr(
          Read(@lint.Place::local_var(pid), @lint.Origin::empty()),
        ),
      )
    })
    self.builder.expr(Aggregate(items, origin))
  }
  let arms : Array[@lint.FlowArm] = []
  for arm_node in arm_nodes {
    let children = self.tree.non_extra_children(arm_node)
    let mut arrow_idx = -1
    for i, c in children {
      if !self.tree.is_named(c) && self.tree.kind(c) == "=>" {
        arrow_idx = i
        break
      }
    }
    if arrow_idx < 0 {
      continue
    }
    self.builder.push_scope()
    let pats : Array[@lint.FlowPattern] = []
    let mut guard_expr : Int32? = None
    for i in 0..<arrow_idx {
      let c = children[i]
      if !self.tree.is_named(c) {
        continue
      }
      if self.tree.kind(c) == "if_guard" {
        if self.tree.named_children(c).get(0) is Some(g) {
          guard_expr = Some(self.lower_expr(g))
        }
      } else {
        pats.push(self.lower_pattern(c, None))
      }
    }
    let mut arm_body = -1
    for i in (arrow_idx + 1)..<children.length() {
      if self.tree.is_named(children[i]) {
        arm_body = self.lower_expr(children[i])
        break
      }
    }
    let body = if arm_body >= 0 {
      arm_body
    } else {
      self.builder.expr(Literal(self.tree.origin(arm_node)))
    }
    let pattern = match pats {
      [] => @lint.FlowPattern::Wildcard
      [single] => single
      many => Tuple(many)
    }
    self.builder.pop_scope()
    arms.push({ pattern, guard_expr, body, origin: self.tree.origin(arm_node), })
  }
  self.builder.expr(Match(scrutinee~, arms~, origin~))
}

///|
fn MoonbitLower::lower_named_closure(
  self : MoonbitLower,
  node : Int32,
) -> (Int32, Int32) {
  let named = self.tree.named_children(node)
  let mut name_node = -1
  let mut params_node = -1
  let mut body_node = -1
  let matrix_arms : Array[Int32] = []
  for c in named {
    match self.tree.kind(c) {
      "lowercase_identifier" if name_node < 0 => name_node = c
      "parameters" => params_node = c
      "block_expression" => body_node = c
      "matrix_case_clause" => matrix_arms.push(c)
      _ => ()
    }
  }
  let name = if name_node >= 0 {
    self.tree.text(name_node)
  } else {
    "<closure>"
  }
  let origin = self.tree.origin(node)
  self.builder.begin_proc(name, origin)
  if params_node >= 0 {
    self.declare_parameters(params_node)
  }
  let body = if !matrix_arms.is_empty() {
    self.lower_matrix_fn_body(matrix_arms, origin)
  } else if body_node >= 0 {
    self.lower_block(body_node)
  } else {
    self.builder.expr(Literal(origin))
  }
  let proc_id = self.builder.end_proc(body)
  (name_node, self.builder.expr(Closure(proc_id, origin)))
}

///|
fn MoonbitLower::lower_anon_closure(self : MoonbitLower, node : Int32) -> Int32 {
  let named = self.tree.named_children(node)
  let origin = self.tree.origin(node)
  self.builder.begin_proc("<lambda>", origin)
  let mut body_node = -1
  let matrix_arms : Array[Int32] = []
  for c in named {
    match self.tree.kind(c) {
      "parameters" => self.declare_parameters(c)
      "matrix_case_clause" => matrix_arms.push(c)
      "lowercase_identifier" if body_node < 0 && matrix_arms.is_empty() =>
        ignore(
          self.builder.declare_param(self.tree.text(c), self.tree.origin(c)),
        )
      "block_expression" => body_node = c
      _ => body_node = c
    }
  }
  let body = if !matrix_arms.is_empty() {
    self.lower_matrix_fn_body(matrix_arms, origin)
  } else if body_node >= 0 {
    self.lower_expr(body_node)
  } else {
    self.builder.expr(Literal(origin))
  }
  let proc_id = self.builder.end_proc(body)
  self.builder.expr(Closure(proc_id, origin))
}
