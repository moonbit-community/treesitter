// Public data types for `mode: taint` rules (`TaintSpec`, `LabelExpr`,
// `SideEffect`) and recursive-descent parser for `requires:` label formulas.

///|
/// Whether a taint source or sanitizer mutates its focused target place by side
/// effect.
#derive(Eq, Debug)
pub(all) enum SideEffect {
  No
  Yes
  Only
}

///|
/// Boolean formula over taint labels used in `requires:` clauses.
#derive(Eq, Debug)
pub(all) enum LabelExpr {
  Label(String)
  And(LabelExpr, LabelExpr)
  Or(LabelExpr, LabelExpr)
  Not(LabelExpr)
}

///|
/// A source specification in `pattern-sources`.
pub(all) struct TaintSource {
  formula : Formula
  exact : Bool
  by_side_effect : SideEffect
  label : String
  requires : LabelExpr?
}

///|
/// A sink specification in `pattern-sinks`.
pub(all) struct TaintSink {
  formula : Formula
  exact : Bool
  requires : LabelExpr?
}

///|
/// A sanitizer specification in `pattern-sanitizers`.
pub(all) struct TaintSanitizer {
  formula : Formula
  exact : Bool
  by_side_effect : SideEffect
}

///|
/// A propagator specification in `pattern-propagators`.
pub(all) struct TaintPropagator {
  formula : Formula
  from : String
  to : String
  by_side_effect : Bool
}

///|
/// Compiled specification for a `mode: taint` rule.
pub(all) struct TaintSpec {
  sources : Array[TaintSource]
  sinks : Array[TaintSink]
  sanitizers : Array[TaintSanitizer]
  propagators : Array[TaintPropagator]
}

///|
/// The body of a compiled rule: either syntactic `mode: search` or
/// intraprocedural `mode: taint`.
pub(all) enum RuleBody {
  Search(Formula)
  Taint(TaintSpec)
}

///|
/// Default internal label assigned to sources without an explicit `label:`.
pub let default_taint_label = "__DEFAULT__"

///|
/// Check whether `name` is a valid taint label identifier (`[A-Za-z_][A-Za-z0-9_]*`).
pub fn is_valid_taint_label(name : String) -> Bool {
  if name.is_empty() || name == default_taint_label {
    return false
  }
  for i, c in name {
    let ok = if i == 0 {
      c is ('A'..<='Z' | 'a'..<='z' | '_')
    } else {
      c is ('A'..<='Z' | 'a'..<='z' | '0'..<='9' | '_')
    }
    if !ok {
      return false
    }
  }
  !(name is ("and" | "or" | "not"))
}

///|
priv enum LabelTok {
  Ident(String)
  And
  Or
  Not
  LParen
  RParen
}

///|
let max_label_tokens = 256

///|
let max_label_depth = 32

///|
/// Parse a boolean `requires:` label expression (`A and not (B or C)`).
pub fn LabelExpr::parse(source : String) -> Result[LabelExpr, String] {
  let tokens : Array[LabelTok] = []
  let len = source.length()
  let mut i = 0
  while i < len {
    let c = source[i]
    if c is (' ' | '\t' | '\n' | '\r') {
      i += 1
      continue
    }
    if tokens.length() >= max_label_tokens {
      return Err("`requires` expression is too large")
    }
    if c == '(' {
      tokens.push(LParen)
      i += 1
      continue
    }
    if c == ')' {
      tokens.push(RParen)
      i += 1
      continue
    }
    if c is ('A'..<='Z' | 'a'..<='z' | '_') {
      let start = i
      i += 1
      while i < len && source[i] is ('A'..<='Z' | 'a'..<='z' | '0'..<='9' | '_') {
        i += 1
      }
      let word = source.clamped_view(start~, end=i).to_owned()
      match word {
        "and" => tokens.push(And)
        "or" => tokens.push(Or)
        "not" => tokens.push(Not)
        _ => tokens.push(Ident(word))
      }
      continue
    }
    return Err("unexpected character in `requires` expression `\{source}`")
  }
  if tokens.is_empty() {
    return Err("`requires` expression is empty")
  }
  let pos : Ref[Int32] = { val: 0, }
  match parse_label_or(tokens, pos, source, 0) {
    Ok(expr) =>
      if pos.val == tokens.length() {
        Ok(expr)
      } else {
        Err("unexpected trailing token in `requires` expression `\{source}`")
      }
    Err(msg) => Err(msg)
  }
}

///|
fn parse_label_or(
  tokens : Array[LabelTok],
  pos : Ref[Int32],
  source : String,
  depth : Int32,
) -> Result[LabelExpr, String] {
  if depth > max_label_depth {
    return Err("`requires` expression is nested too deeply")
  }
  let mut left = match parse_label_and(tokens, pos, source, depth + 1) {
    Ok(e) => e
    Err(msg) => return Err(msg)
  }
  while tokens.get(pos.val) is Some(Or) {
    pos.val += 1
    let right = match parse_label_and(tokens, pos, source, depth + 1) {
      Ok(e) => e
      Err(msg) => return Err(msg)
    }
    left = Or(left, right)
  }
  Ok(left)
}

///|
fn parse_label_and(
  tokens : Array[LabelTok],
  pos : Ref[Int32],
  source : String,
  depth : Int32,
) -> Result[LabelExpr, String] {
  if depth > max_label_depth {
    return Err("`requires` expression is nested too deeply")
  }
  let mut left = match parse_label_unary(tokens, pos, source, depth + 1) {
    Ok(e) => e
    Err(msg) => return Err(msg)
  }
  while tokens.get(pos.val) is Some(And) {
    pos.val += 1
    let right = match parse_label_unary(tokens, pos, source, depth + 1) {
      Ok(e) => e
      Err(msg) => return Err(msg)
    }
    left = And(left, right)
  }
  Ok(left)
}

///|
fn parse_label_unary(
  tokens : Array[LabelTok],
  pos : Ref[Int32],
  source : String,
  depth : Int32,
) -> Result[LabelExpr, String] {
  if depth > max_label_depth {
    return Err("`requires` expression is nested too deeply")
  }
  match tokens.get(pos.val) {
    Some(Not) => {
      pos.val += 1
      match parse_label_unary(tokens, pos, source, depth + 1) {
        Ok(e) => Ok(Not(e))
        Err(msg) => Err(msg)
      }
    }
    Some(LParen) => {
      pos.val += 1
      let inner = match parse_label_or(tokens, pos, source, depth + 1) {
        Ok(e) => e
        Err(msg) => return Err(msg)
      }
      guard tokens.get(pos.val) is Some(RParen) else {
        return Err("unclosed `(` in `requires` expression `\{source}`")
      }
      pos.val += 1
      Ok(inner)
    }
    Some(Ident(name)) => {
      pos.val += 1
      Ok(Label(name))
    }
    _ => Err("invalid `requires` expression `\{source}`")
  }
}

///|
/// Collect all label names referenced in `self`.
pub fn LabelExpr::labels(self : LabelExpr) -> Array[String] {
  let out : Array[String] = []
  fn visit(e : LabelExpr) {
    match e {
      Label(name) => if !out.contains(name) { out.push(name) }
      Not(inner) => visit(inner)
      And(a, b) | Or(a, b) => {
        visit(a)
        visit(b)
      }
    }
  }

  visit(self)
  out
}

///|
fn LabelExpr::eval(
  self : LabelExpr,
  mask : UInt64,
  label_bits : Map[String, UInt64],
) -> Bool {
  match self {
    Label(name) =>
      match label_bits.get(name) {
        Some(bit) => (mask & bit) != 0UL
        None => false
      }
    Not(inner) => !inner.eval(mask, label_bits)
    And(a, b) => a.eval(mask, label_bits) && b.eval(mask, label_bits)
    Or(a, b) => a.eval(mask, label_bits) || b.eval(mask, label_bits)
  }
}
