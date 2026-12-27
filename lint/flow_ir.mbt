// Shared language-agnostic Structured IR for intraprocedural CFG construction
// and dataflow taint analysis.
//
// Each language's `FlowAdapter` lowers its CST into procedures (`FlowProc`)
// built from these small, orthogonal expression and statement forms.

///|
/// Source location and raw CST anchor of an IR node.
#derive(Eq, Debug)
pub(all) struct Origin {
  raw : Int32
  start : Int32
  end : Int32
}

///|
pub fn Origin::empty() -> Origin {
  { raw: -1, start: 0, end: 0, }
}

///|
/// One step of a field/element/variant projection path.
#derive(Eq, Hash, Debug)
pub(all) enum Projection {
  Field(String)
  TupleItem(Int32)
  Index(Int32)
  IndexFromEnd(Int32)
  Key(String)
  AnyIndex
  Variant(String)
  Payload(Int32)
  Rest(Int32, Int32)
}

///|
/// A lexical storage location rooted at a `LocalId` with a finite projection
/// path (e.g. `user.email`, `items[0]`, `pair.1`).
#derive(Eq, Hash, Debug)
pub(all) struct Place {
  root : Int32
  path : Array[Projection]
}

///|
pub fn Place::local_var(root : Int32) -> Place {
  { root, path: [], }
}

///|
pub fn Place::project(self : Place, proj : Projection) -> Place {
  { root: self.root, path: [..self.path, proj], }
}

///|
/// Language-agnostic destructuring pattern IR.
#derive(Debug)
pub(all) enum FlowPattern {
  Wildcard
  /// Refutable constant/range/non-binding pattern (e.g. `0`, `"a"`, `1..=5`).
  Refutable
  Bind(Int32, Origin)
  As(FlowPattern, Int32, Origin)
  Tuple(Array[FlowPattern])
  Struct(Array[(String, FlowPattern)])
  Array(
    prefix~ : Array[FlowPattern],
    rest~ : (Int32, Origin)?,
    suffix~ : Array[FlowPattern],
  )
  Constructor(name~ : String, args~ : Array[(String?, FlowPattern)])
  Or(Array[FlowPattern])
}

///|
/// Whether a call evaluates to its return value or returns its receiver
/// (as in MoonBit's `x..push(y)` cascade operator).
#derive(Eq, Debug)
pub(all) enum CallResult {
  ReturnValue
  ReceiverValue
}

///|
#derive(Debug)
pub(all) struct CallArg {
  value : Int32
  label : String?
  place : Place?
  origin : Origin
}

///|
#derive(Debug)
pub(all) struct CallInfo {
  callee : Int32?
  receiver : Int32?
  receiver_place : Place?
  arguments : Array[CallArg]
  result : CallResult
  may_raise : Bool
  origin : Origin
}

///|
#derive(Debug)
pub(all) struct FlowArm {
  pattern : FlowPattern
  guard_expr : Int32?
  body : Int32
  origin : Origin
}

///|
#derive(Debug)
pub(all) struct MatrixArm {
  patterns : Array[FlowPattern]
  guard_expr : Int32?
  body : Int32
  origin : Origin
}

///|
/// Structured IR expression (arena-allocated by `FlowBuilder`).
#derive(Debug)
pub(all) enum FlowExpr {
  Literal(Origin)
  Read(Place, Origin)
  Project(Int32, Projection, Origin)
  Aggregate(Array[(Projection, Int32)], Origin)
  StructUpdate(
    base~ : Int32,
    fields~ : Array[(String, Int32)],
    origin~ : Origin,
  )
  Compute(Array[Int32], Origin)
  ShortCircuit(is_and~ : Bool, lhs~ : Int32, rhs~ : Int32, origin~ : Origin)
  Call(CallInfo)
  Block(Array[Int32], Int32?, Origin)
  If(cond~ : Int32, then_expr~ : Int32, else_expr~ : Int32?, origin~ : Origin)
  Match(scrutinee~ : Int32, arms~ : Array[FlowArm], origin~ : Origin)
  WhileLoop(
    cond~ : Int32,
    body~ : Int32,
    after_loop~ : Int32?,
    label~ : String?,
    origin~ : Origin,
  )
  ForLoop(
    init~ : Array[Int32],
    cond~ : Int32?,
    step~ : Array[Int32],
    binders~ : Array[Int32],
    body~ : Int32,
    after_loop~ : Int32?,
    label~ : String?,
    origin~ : Origin,
  )
  ForInLoop(
    patterns~ : Array[FlowPattern],
    iter~ : Int32,
    init~ : Array[Int32],
    step~ : Array[Int32],
    binders~ : Array[Int32],
    body~ : Int32,
    after_loop~ : Int32?,
    label~ : String?,
    origin~ : Origin,
  )
  MatrixLoop(
    inits~ : Array[(Int32, Int32)],
    arms~ : Array[MatrixArm],
    label~ : String?,
    origin~ : Origin,
  )
  Try(
    body~ : Int32,
    catch_arms~ : Array[FlowArm],
    noraise_arms~ : Array[FlowArm],
    origin~ : Origin,
  )
  Closure(Int32, Origin)
}

///|
pub fn FlowExpr::origin(self : FlowExpr) -> Origin {
  match self {
    Literal(o)
    | Read(_, o)
    | Project(_, _, o)
    | Aggregate(_, o)
    | StructUpdate(origin=o, ..)
    | Compute(_, o)
    | ShortCircuit(origin=o, ..)
    | Call({ origin: o, .. })
    | Block(_, _, o)
    | If(origin=o, ..)
    | Match(origin=o, ..)
    | WhileLoop(origin=o, ..)
    | ForLoop(origin=o, ..)
    | ForInLoop(origin=o, ..)
    | MatrixLoop(origin=o, ..)
    | Try(origin=o, ..)
    | Closure(_, o) => o
  }
}

///|
/// Structured IR statement (arena-allocated by `FlowBuilder`).
#derive(Debug)
pub(all) enum FlowStmt {
  Bind(FlowPattern, Int32, Origin)
  Store(Place, Int32, Origin)
  CompoundStore(Place, Int32, Origin)
  Eval(Int32, Origin)
  Guard(cond~ : Int32, else_expr~ : Int32?, origin~ : Origin)
  GuardLet(
    pattern~ : FlowPattern,
    scrutinee~ : Int32,
    else_arms~ : Array[FlowArm],
    origin~ : Origin,
  )
  Defer(expr~ : Int32, on_error_only~ : Bool, origin~ : Origin)
  Return(Int32?, Origin)
  Raise(Int32, Origin)
  Break(label~ : String?, values~ : Array[Int32], origin~ : Origin)
  Continue(label~ : String?, values~ : Array[Int32], origin~ : Origin)
}

///|
/// A procedure parameter, with an optional default-value initializer expression.
pub(all) struct FlowParam {
  local_id : Int32
  origin : Origin
  default_expr : Int32?
}

///|
/// A single lowered procedure (function, method, test block, closure, or
/// module initialization).
pub struct FlowProc {
  name : String
  origin : Origin
  params : Array[FlowParam]
  body : Int32
  locals : Array[String]
  exprs : Array[FlowExpr]
  stmts : Array[FlowStmt]
}

///|
/// All procedures lowered from one source file.
pub struct FlowProgram {
  procs : Array[FlowProc]
}

///|
priv struct ProcBuild {
  name : String
  origin : Origin
  params : Array[FlowParam]
  locals : Array[String]
  exprs : Array[FlowExpr]
  stmts : Array[FlowStmt]
  scopes : Array[Map[String, Int32]]
}

///|
/// Builder passed to `FlowAdapter::lower` to construct procedures, scopes,
/// expressions, and statements.
struct FlowBuilder {
  procs : Array[FlowProc]
  stack : Array[ProcBuild]
  budget : Budget?
  mut abandoned : Bool
}

///|
pub fn FlowBuilder::FlowBuilder() -> FlowBuilder {
  { procs: [], stack: [], budget: None, abandoned: false, }
}

///|
fn FlowBuilder::with_budget(budget : Budget) -> FlowBuilder {
  { procs: [], stack: [], budget: Some(budget), abandoned: false, }
}

///|
/// Mark lowering as incomplete/abandoned (e.g. when recursion depth exceeds
/// safety limits) so callers report the rule as abandoned instead of clean.
pub fn FlowBuilder::abandon(self : FlowBuilder) -> Unit {
  self.abandoned = true
}

///|
/// Charge one lowering step against the active analysis budget. Returns `false`
/// once the budget is exhausted so adapters stop lowering promptly.
pub fn FlowBuilder::step(self : FlowBuilder) -> Bool {
  if self.abandoned {
    return false
  }
  match self.budget {
    Some(b) =>
      try {
        b.step()
        true
      } catch {
        BudgetExceeded => {
          self.abandoned = true
          false
        }
      }
    None => true
  }
}

///|
pub fn FlowBuilder::finish(self : FlowBuilder) -> FlowProgram {
  { procs: self.procs, }
}

///|
/// Begin lowering a new procedure and push its root lexical scope.
pub fn FlowBuilder::begin_proc(
  self : FlowBuilder,
  name : String,
  origin : Origin,
) -> Unit {
  self.stack.push({
    name,
    origin,
    params: [],
    locals: [],
    exprs: [],
    stmts: [],
    scopes: [Map([])],
  })
}

///|
/// Finish the current procedure with its body expression ID and return its
/// `ProcId`.
pub fn FlowBuilder::end_proc(self : FlowBuilder, body : Int32) -> Int32 {
  guard self.stack.pop() is Some(cur) else { return -1 }
  let id = self.procs.length()
  self.procs.push({
    name: cur.name,
    origin: cur.origin,
    params: cur.params,
    body,
    locals: cur.locals,
    exprs: cur.exprs,
    stmts: cur.stmts,
  })
  id
}

///|
fn FlowBuilder::cur(self : FlowBuilder) -> ProcBuild {
  self.stack[self.stack.length() - 1]
}

///|
pub fn FlowBuilder::push_scope(self : FlowBuilder) -> Unit {
  self.cur().scopes.push(Map([]))
}

///|
pub fn FlowBuilder::pop_scope(self : FlowBuilder) -> Unit {
  ignore(self.cur().scopes.pop())
}

///|
/// Declare a new lexical local variable in the innermost scope and return its
/// unique `LocalId`.
pub fn FlowBuilder::declare_local(self : FlowBuilder, name : String) -> Int32 {
  let cur = self.cur()
  let id = cur.locals.length()
  cur.locals.push(name)
  if cur.scopes.last() is Some(scope) {
    scope[name] = id
  }
  id
}

///|
/// Declare a procedure parameter in the current procedure's root scope.
pub fn FlowBuilder::declare_param(
  self : FlowBuilder,
  name : String,
  origin : Origin,
  default_expr? : Int32,
) -> Int32 {
  let id = self.declare_local(name)
  self.cur().params.push({ local_id: id, origin, default_expr, })
  id
}

///|
/// Look up `name` in the current procedure's lexical scope chain (innermost
/// first).
pub fn FlowBuilder::resolve_local(self : FlowBuilder, name : String) -> Int32? {
  let scopes = self.cur().scopes
  for i in scopes.length()>..0 {
    if scopes[i].get(name) is Some(id) {
      return Some(id)
    }
  }
  None
}

///|
pub fn FlowBuilder::expr(self : FlowBuilder, e : FlowExpr) -> Int32 {
  let cur = self.cur()
  let id = cur.exprs.length()
  cur.exprs.push(e)
  id
}

///|
pub fn FlowBuilder::stmt(self : FlowBuilder, s : FlowStmt) -> Int32 {
  let cur = self.cur()
  let id = cur.stmts.length()
  cur.stmts.push(s)
  id
}

///|
pub fn FlowBuilder::expr_of(self : FlowBuilder, id : Int32) -> FlowExpr {
  self.cur().exprs[id]
}

///|
/// Build a `FlowProgram` from a `SyntaxTree` if its language has a registered
/// `FlowAdapter`.
pub fn SyntaxTree::flow_program(
  self : SyntaxTree,
  language : Language,
) -> FlowProgram? {
  guard self.flow_tree is Some(flow_tree) else { return None }
  guard flow_adapter_for(language) is Some(adapter) else { return None }
  let builder = FlowBuilder()
  (adapter.lower)(flow_tree, builder)
  Some(builder.finish())
}

///|
/// Budget-bounded lowering used by the taint solver so deeply nested or huge
/// files respect `--max-steps`.
fn SyntaxTree::flow_program_bounded(
  self : SyntaxTree,
  language : Language,
  budget : Budget,
) -> FlowProgram? raise BudgetExceeded {
  guard self.flow_tree is Some(flow_tree) else { return None }
  guard flow_adapter_for(language) is Some(adapter) else { return None }
  let builder = FlowBuilder::with_budget(budget)
  (adapter.lower)(flow_tree, builder)
  if builder.abandoned {
    raise BudgetExceeded
  }
  Some(builder.finish())
}
