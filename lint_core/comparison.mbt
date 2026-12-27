// `metavariable-comparison`: parses and evaluates Python-like comparison
// expressions over bound metavariables (numeric, string, boolean, list, and
// regex checks), validated strictly at rule load time.

///|
priv enum CompVal {
  CInt(@bigint.BigInt)
  CFloat(Double)
  CBool(Bool)
  CStr(String)
  CList(Array[CompVal])
}

///|
priv enum CompOp {
  Eq
  Ne
  Lt
  Le
  Gt
  Ge
  In
  NotIn
}

///|
priv enum BinOp {
  Add
  Sub
  Mul
  Div
  FloorDiv
  Mod
  BitOr
  BitXor
  BitAnd
  Shl
  Shr
}

///|
priv enum UnOp {
  Neg
  Pos
  BitNot
}

///|
priv enum CompExpr {
  Lit(CompVal)
  Var(String)
  ListLit(Array[CompExpr])
  Not(CompExpr)
  And(CompExpr, CompExpr)
  Or(CompExpr, CompExpr)
  Compare(CompExpr, Array[(CompOp, CompExpr)])
  Bin(BinOp, CompExpr, CompExpr)
  Un(UnOp, CompExpr)
  CallInt(CompExpr, CompExpr?)
  CallFloat(CompExpr)
  CallStr(CompExpr)
  CallLen(CompExpr)
  CallReMatch(@regex.Regex, CompExpr)
  CallReSearch(@regex.Regex, CompExpr)
}

///|
/// The condition of `metavariable-comparison`.
pub struct MetavariableComparison {
  metavariable : String?
  comparison : String
  base : Int32?
  strip : Bool
  priv expr : CompExpr
  /// All metavariables referenced by `metavariable` and `comparison`.
  metavariables : Array[String]
}

///|
priv enum CompToken {
  TInt(@bigint.BigInt)
  TFloat(Double)
  TStr(String)
  TBool(Bool)
  TVar(String)
  TIdent(String)
  TLParen
  TRParen
  TLBracket
  TRBracket
  TComma
  TDot
  TEq
  TNe
  TLt
  TLe
  TGt
  TGe
  TPlus
  TMinus
  TStar
  TSlash
  TFloorDiv
  TPercent
  TBitOr
  TBitXor
  TBitAnd
  TTilde
  TShl
  TShr
  TAnd
  TOr
  TNot
  TIn
  TEof
}

///|
priv suberror CompParseError {
  CompParseError(String)
}

///|
let max_comparison_tokens = 500

///|
let max_comparison_depth = 64

///|
let max_comparison_digits = 1000

///|
fn parse_bigint_radix(digits : StringView, radix : Int32) -> @bigint.BigInt? {
  if digits.is_empty() || digits.length() > max_comparison_digits {
    return None
  }
  let mut value = 0N
  let base = @bigint.BigInt::from_int(radix)
  for c in digits {
    let d = match c {
      '0'..<='9' => c.to_int() - '0'.to_int()
      'a'..<='f' => c.to_int() - 'a'.to_int() + 10
      'A'..<='F' => c.to_int() - 'A'.to_int() + 10
      _ => return None
    }
    if d >= radix {
      return None
    }
    value = value * base + @bigint.BigInt::from_int(d)
  }
  Some(value)
}

///|
fn parse_int_literal(raw : String, forced_base : Int32?) -> @bigint.BigInt? {
  let trimmed = raw.trim().to_owned()
  if trimmed.is_empty() ||
    trimmed.has_prefix("_") ||
    trimmed.has_suffix("_") ||
    trimmed.has_prefix("+_") ||
    trimmed.has_prefix("-_") {
    return None
  }
  let s = trimmed.replace_all(old="_", new="")
  if s.is_empty() {
    return None
  }
  let (neg, body) = match s {
    ['-', .. rest] => (true, rest)
    ['+', .. rest] => (false, rest)
    _ => (false, s[:])
  }
  if body.is_empty() {
    return None
  }
  // Strip common integer literal type suffixes (`u`, `l`, `u32`, `i64`, `usize`, etc.).
  let (radix, rest) = match forced_base {
    Some(16) =>
      match body {
        ['0', 'x' | 'X', .. r] => (16, r)
        _ => (16, body)
      }
    Some(8) =>
      match body {
        ['0', 'o' | 'O', .. r] => (8, r)
        _ => (8, body)
      }
    Some(2) =>
      match body {
        ['0', 'b' | 'B', .. r] => (2, r)
        _ => (2, body)
      }
    Some(10) => (10, body)
    Some(_) => return None
    None =>
      match body {
        ['0', 'x' | 'X', .. r] => (16, r)
        ['0', 'o' | 'O', .. r] => (8, r)
        ['0', 'b' | 'B', .. r] => (2, r)
        _ => (10, body)
      }
  }
  let mut end = 0
  for c in rest {
    let ok = match c {
      '0'..<='9' => c.to_int() - '0'.to_int() < radix
      'a'..<='f' => radix == 16
      'A'..<='F' => radix == 16
      _ => false
    }
    if !ok {
      break
    }
    end += 1
  }
  if end == 0 {
    return None
  }
  let suffix = rest.clamped_view(start=end).to_owned().to_lower()
  if !suffix.is_empty() &&
    !(suffix
    is ("u"
    | "l"
    | "ll"
    | "ul"
    | "ull"
    | "lu"
    | "llu"
    | "u8"
    | "u16"
    | "u32"
    | "u64"
    | "u128"
    | "usize"
    | "i8"
    | "i16"
    | "i32"
    | "i64"
    | "i128"
    | "isize")) {
    return None
  }
  match parse_bigint_radix(rest.clamped_view(end~), radix) {
    Some(v) => Some(if neg { -v } else { v })
    None => None
  }
}

///|
fn parse_float_literal(raw : String) -> Double? {
  let trimmed = raw.trim().to_owned()
  if trimmed.is_empty() ||
    trimmed.has_prefix("_") ||
    trimmed.has_suffix("_") ||
    trimmed.has_prefix("+_") ||
    trimmed.has_prefix("-_") {
    return None
  }
  let s = trimmed.replace_all(old="_", new="")
  if s.is_empty() || s.length() > max_comparison_digits {
    return None
  }
  // Reject non-finite strings like "nan" / "inf" from bare identifier text.
  let has_digit = s.iter().any(c => c is ('0'..<='9'))
  if !has_digit {
    return None
  }
  let stripped = if s.has_suffix("f") ||
    s.has_suffix("F") ||
    s.has_suffix("d") ||
    s.has_suffix("D") {
    s.clamped_view(end=s.length() - 1).to_owned()
  } else {
    s
  }
  let v = @string.parse_double(stripped) catch { _ => return None }
  if v.is_nan() || v.is_inf() {
    None
  } else {
    Some(v)
  }
}

///|
fn lex_comparison(text : String) -> Array[CompToken] raise CompParseError {
  let tokens : Array[CompToken] = []
  let len = text.length()
  let mut i = 0
  while i < len {
    if tokens.length() > max_comparison_tokens {
      raise CompParseError("comparison expression is too large")
    }
    let c = text[i]
    if c is (' ' | '\t' | '\r' | '\n') {
      i += 1
      continue
    }
    if c == '(' {
      tokens.push(TLParen)
      i += 1
      continue
    }
    if c == ')' {
      tokens.push(TRParen)
      i += 1
      continue
    }
    if c == '[' {
      tokens.push(TLBracket)
      i += 1
      continue
    }
    if c == ']' {
      tokens.push(TRBracket)
      i += 1
      continue
    }
    if c == ',' {
      tokens.push(TComma)
      i += 1
      continue
    }
    if c == '.' {
      tokens.push(TDot)
      i += 1
      continue
    }
    if c == '+' {
      tokens.push(TPlus)
      i += 1
      continue
    }
    if c == '-' {
      tokens.push(TMinus)
      i += 1
      continue
    }
    if c == '*' {
      tokens.push(TStar)
      i += 1
      continue
    }
    if c == '%' {
      tokens.push(TPercent)
      i += 1
      continue
    }
    if c == '|' {
      tokens.push(TBitOr)
      i += 1
      continue
    }
    if c == '^' {
      tokens.push(TBitXor)
      i += 1
      continue
    }
    if c == '&' {
      tokens.push(TBitAnd)
      i += 1
      continue
    }
    if c == '~' {
      tokens.push(TTilde)
      i += 1
      continue
    }
    if c == '/' {
      if i + 1 < len && text[i + 1] == '/' {
        tokens.push(TFloorDiv)
        i += 2
      } else {
        tokens.push(TSlash)
        i += 1
      }
      continue
    }
    if c == '=' && i + 1 < len && text[i + 1] == '=' {
      tokens.push(TEq)
      i += 2
      continue
    }
    if c == '!' && i + 1 < len && text[i + 1] == '=' {
      tokens.push(TNe)
      i += 2
      continue
    }
    if c == '<' {
      if i + 1 < len && text[i + 1] == '=' {
        tokens.push(TLe)
        i += 2
      } else if i + 1 < len && text[i + 1] == '<' {
        tokens.push(TShl)
        i += 2
      } else {
        tokens.push(TLt)
        i += 1
      }
      continue
    }
    if c == '>' {
      if i + 1 < len && text[i + 1] == '=' {
        tokens.push(TGe)
        i += 2
      } else if i + 1 < len && text[i + 1] == '>' {
        tokens.push(TShr)
        i += 2
      } else {
        tokens.push(TGt)
        i += 1
      }
      continue
    }
    // String literal `"..."` or `'...'` (with optional `r` raw prefix).
    if c is ('"' | '\'') ||
      ((c == 'r' || c == 'R') && i + 1 < len && text[i + 1] is ('"' | '\'')) {
      let is_raw = c == 'r' || c == 'R'
      if is_raw {
        i += 1
      }
      let quote = text[i]
      i += 1
      let start_inner = i
      let mut end_inner = i
      let mut closed = false
      while i < len {
        let ch = text[i]
        if ch == quote {
          end_inner = i
          i += 1
          closed = true
          break
        }
        if ch == '\\' && i + 1 < len {
          i += 2
          continue
        }
        i += 1
      }
      if !closed {
        raise CompParseError("unterminated string literal in comparison")
      }
      let raw_inner = text
        .clamped_view(start=start_inner, end=end_inner)
        .to_owned()
      tokens.push(
        TStr(
          if is_raw {
            raw_inner
          } else {
            unescape_comparison_string(raw_inner)
          },
        ),
      )
      continue
    }
    // Metavariable `$NAME` or `$...NAME`.
    if c == '$' {
      let ellipsis = text.clamped_view(start=i + 1, end=i + 4) == "..."
      let start = if ellipsis { i + 4 } else { i + 1 }
      let end = metavariable_end(text, start)
      if end == start {
        raise CompParseError("invalid metavariable in comparison")
      }
      tokens.push(TVar(text.clamped_view(start=i, end~).to_owned()))
      i = end
      continue
    }
    // Number literal (int or float).
    if c is ('0'..<='9') {
      let start = i
      if c == '0' &&
        i + 1 < len &&
        text[i + 1] is ('x' | 'X' | 'o' | 'O' | 'b' | 'B') {
        i += 2
        while i < len && text[i] is ('0'..<='9' | 'a'..<='f' | 'A'..<='F' | '_') {
          i += 1
        }
        let lit = text.clamped_view(start~, end=i).to_owned()
        match parse_int_literal(lit, None) {
          Some(v) => tokens.push(TInt(v))
          None =>
            raise CompParseError(
              "invalid integer literal `\{lit}` in comparison",
            )
        }
        continue
      }
      let mut is_float = false
      while i < len && text[i] is ('0'..<='9' | '_') {
        i += 1
      }
      if i < len && text[i] == '.' && i + 1 < len && text[i + 1] is ('0'..<='9') {
        is_float = true
        i += 1
        while i < len && text[i] is ('0'..<='9' | '_') {
          i += 1
        }
      }
      if i < len && text[i] is ('e' | 'E') {
        is_float = true
        i += 1
        if i < len && text[i] is ('+' | '-') {
          i += 1
        }
        while i < len && text[i] is ('0'..<='9' | '_') {
          i += 1
        }
      }
      let lit = text.clamped_view(start~, end=i).to_owned()
      if is_float {
        match parse_float_literal(lit) {
          Some(v) => tokens.push(TFloat(v))
          None =>
            raise CompParseError("invalid float literal `\{lit}` in comparison")
        }
      } else {
        match parse_int_literal(lit, None) {
          Some(v) => tokens.push(TInt(v))
          None =>
            raise CompParseError(
              "invalid integer literal `\{lit}` in comparison",
            )
        }
      }
      continue
    }
    // Keyword or identifier.
    if c is ('a'..<='z' | 'A'..<='Z' | '_') {
      let start = i
      while i < len && is_word(text[i]) {
        i += 1
      }
      let word = text.clamped_view(start~, end=i).to_owned()
      match word {
        "and" => tokens.push(TAnd)
        "or" => tokens.push(TOr)
        "not" => tokens.push(TNot)
        "in" => tokens.push(TIn)
        "True" | "true" => tokens.push(TBool(true))
        "False" | "false" => tokens.push(TBool(false))
        _ => tokens.push(TIdent(word))
      }
      continue
    }
    raise CompParseError(
      "unexpected character `\{Int::unsafe_to_char(c.to_int())}` in comparison",
    )
  }
  tokens.push(TEof)
  tokens
}

///|
priv struct CompParser {
  tokens : Array[CompToken]
  mut pos : Int32
  metavariables : Array[String]
}

///|
fn CompParser::peek(self : CompParser) -> CompToken {
  self.tokens.get(self.pos).unwrap_or(TEof)
}

///|
fn CompParser::next(self : CompParser) -> CompToken {
  let tok = self.peek()
  if self.pos < self.tokens.length() - 1 {
    self.pos += 1
  }
  tok
}

///|
fn CompParser::expect(
  self : CompParser,
  expected : String,
  pred : (CompToken) -> Bool,
) -> Unit raise CompParseError {
  if pred(self.peek()) {
    ignore(self.next())
  } else {
    raise CompParseError("expected `\{expected}` in comparison")
  }
}

///|
fn CompParser::parse_or(
  self : CompParser,
  depth : Int32,
) -> CompExpr raise CompParseError {
  if depth > max_comparison_depth {
    raise CompParseError("comparison expression is nested too deeply")
  }
  let mut left = self.parse_and(depth)
  while self.peek() is TOr {
    ignore(self.next())
    left = Or(left, self.parse_and(depth))
  }
  left
}

///|
fn CompParser::parse_and(
  self : CompParser,
  depth : Int32,
) -> CompExpr raise CompParseError {
  let mut left = self.parse_not(depth)
  while self.peek() is TAnd {
    ignore(self.next())
    left = And(left, self.parse_not(depth))
  }
  left
}

///|
fn CompParser::parse_not(
  self : CompParser,
  depth : Int32,
) -> CompExpr raise CompParseError {
  if depth > max_comparison_depth {
    raise CompParseError("comparison expression is nested too deeply")
  }
  if self.peek() is TNot {
    ignore(self.next())
    return Not(self.parse_not(depth + 1))
  }
  self.parse_comparison(depth)
}

///|
fn CompParser::parse_comparison(
  self : CompParser,
  depth : Int32,
) -> CompExpr raise CompParseError {
  let first = self.parse_bitor(depth)
  let ops : Array[(CompOp, CompExpr)] = []
  while true {
    let op : CompOp? = match self.peek() {
      TEq => {
        ignore(self.next())
        Some(Eq)
      }
      TNe => {
        ignore(self.next())
        Some(Ne)
      }
      TLt => {
        ignore(self.next())
        Some(Lt)
      }
      TLe => {
        ignore(self.next())
        Some(Le)
      }
      TGt => {
        ignore(self.next())
        Some(Gt)
      }
      TGe => {
        ignore(self.next())
        Some(Ge)
      }
      TIn => {
        ignore(self.next())
        Some(In)
      }
      TNot if self.tokens.get(self.pos + 1) is Some(TIn) => {
        ignore(self.next())
        ignore(self.next())
        Some(NotIn)
      }
      _ => None
    }
    match op {
      Some(o) => ops.push((o, self.parse_bitor(depth)))
      None => break
    }
  }
  if ops.is_empty() {
    first
  } else {
    Compare(first, ops)
  }
}

///|
fn CompParser::parse_bitor(
  self : CompParser,
  depth : Int32,
) -> CompExpr raise CompParseError {
  let mut left = self.parse_bitxor(depth)
  while self.peek() is TBitOr {
    ignore(self.next())
    left = Bin(BitOr, left, self.parse_bitxor(depth))
  }
  left
}

///|
fn CompParser::parse_bitxor(
  self : CompParser,
  depth : Int32,
) -> CompExpr raise CompParseError {
  let mut left = self.parse_bitand(depth)
  while self.peek() is TBitXor {
    ignore(self.next())
    left = Bin(BitXor, left, self.parse_bitand(depth))
  }
  left
}

///|
fn CompParser::parse_bitand(
  self : CompParser,
  depth : Int32,
) -> CompExpr raise CompParseError {
  let mut left = self.parse_shift(depth)
  while self.peek() is TBitAnd {
    ignore(self.next())
    left = Bin(BitAnd, left, self.parse_shift(depth))
  }
  left
}

///|
fn CompParser::parse_shift(
  self : CompParser,
  depth : Int32,
) -> CompExpr raise CompParseError {
  let mut left = self.parse_add(depth)
  while true {
    match self.peek() {
      TShl => {
        ignore(self.next())
        left = Bin(Shl, left, self.parse_add(depth))
      }
      TShr => {
        ignore(self.next())
        left = Bin(Shr, left, self.parse_add(depth))
      }
      _ => break
    }
  }
  left
}

///|
fn CompParser::parse_add(
  self : CompParser,
  depth : Int32,
) -> CompExpr raise CompParseError {
  let mut left = self.parse_mul(depth)
  while true {
    match self.peek() {
      TPlus => {
        ignore(self.next())
        left = Bin(Add, left, self.parse_mul(depth))
      }
      TMinus => {
        ignore(self.next())
        left = Bin(Sub, left, self.parse_mul(depth))
      }
      _ => break
    }
  }
  left
}

///|
fn CompParser::parse_mul(
  self : CompParser,
  depth : Int32,
) -> CompExpr raise CompParseError {
  let mut left = self.parse_unary(depth)
  while true {
    match self.peek() {
      TStar => {
        ignore(self.next())
        left = Bin(Mul, left, self.parse_unary(depth))
      }
      TSlash => {
        ignore(self.next())
        left = Bin(Div, left, self.parse_unary(depth))
      }
      TFloorDiv => {
        ignore(self.next())
        left = Bin(FloorDiv, left, self.parse_unary(depth))
      }
      TPercent => {
        ignore(self.next())
        left = Bin(Mod, left, self.parse_unary(depth))
      }
      _ => break
    }
  }
  left
}

///|
fn CompParser::parse_unary(
  self : CompParser,
  depth : Int32,
) -> CompExpr raise CompParseError {
  if depth > max_comparison_depth {
    raise CompParseError("comparison expression is nested too deeply")
  }
  match self.peek() {
    TMinus => {
      ignore(self.next())
      Un(Neg, self.parse_unary(depth + 1))
    }
    TPlus => {
      ignore(self.next())
      Un(Pos, self.parse_unary(depth + 1))
    }
    TTilde => {
      ignore(self.next())
      Un(BitNot, self.parse_unary(depth + 1))
    }
    _ => self.parse_atom(depth)
  }
}

///|
fn CompParser::parse_args(
  self : CompParser,
  depth : Int32,
) -> Array[CompExpr] raise CompParseError {
  self.expect("(", t => t is TLParen)
  let args : Array[CompExpr] = []
  if !(self.peek() is TRParen) {
    args.push(self.parse_or(depth + 1))
    while self.peek() is TComma {
      ignore(self.next())
      if self.peek() is TRParen {
        break
      }
      args.push(self.parse_or(depth + 1))
    }
  }
  self.expect(")", t => t is TRParen)
  args
}

///|
fn CompParser::parse_atom(
  self : CompParser,
  depth : Int32,
) -> CompExpr raise CompParseError {
  if depth > max_comparison_depth {
    raise CompParseError("comparison expression is nested too deeply")
  }
  match self.next() {
    TInt(v) => Lit(CInt(v))
    TFloat(v) => Lit(CFloat(v))
    TStr(s) => Lit(CStr(s))
    TBool(b) => Lit(CBool(b))
    TVar(name) => {
      if !self.metavariables.contains(name) {
        self.metavariables.push(name)
      }
      Var(name)
    }
    TLParen => {
      let inner = self.parse_or(depth + 1)
      self.expect(")", t => t is TRParen)
      inner
    }
    TLBracket => {
      let items : Array[CompExpr] = []
      if !(self.peek() is TRBracket) {
        items.push(self.parse_or(depth + 1))
        while self.peek() is TComma {
          ignore(self.next())
          if self.peek() is TRBracket {
            break
          }
          items.push(self.parse_or(depth + 1))
        }
      }
      self.expect("]", t => t is TRBracket)
      ListLit(items)
    }
    TIdent("int") =>
      match self.parse_args(depth + 1) {
        [x] => CallInt(x, None)
        [x, base] => CallInt(x, Some(base))
        _ => raise CompParseError("`int(...)` expects 1 or 2 arguments")
      }
    TIdent("float") =>
      match self.parse_args(depth + 1) {
        [x] => CallFloat(x)
        _ => raise CompParseError("`float(...)` expects 1 argument")
      }
    TIdent("str") =>
      match self.parse_args(depth + 1) {
        [x] => CallStr(x)
        _ => raise CompParseError("`str(...)` expects 1 argument")
      }
    TIdent("len") =>
      match self.parse_args(depth + 1) {
        [x] => CallLen(x)
        _ => raise CompParseError("`len(...)` expects 1 argument")
      }
    TIdent("re") if self.peek() is TDot => {
      ignore(self.next())
      let method_name = match self.next() {
        TIdent(m) => m
        _ => raise CompParseError("expected method name after `re.`")
      }
      match method_name {
        "match" | "search" =>
          match self.parse_args(depth + 1) {
            [Lit(CStr(pattern)), arg] => {
              let regex = compile_utf8_regex(pattern) catch {
                InvalidRegex(msg) => raise CompParseError(msg)
              }
              if method_name == "match" {
                CallReMatch(regex, arg)
              } else {
                CallReSearch(regex, arg)
              }
            }
            _ =>
              raise CompParseError(
                "`re.\{method_name}` expects a string literal pattern and a target expression",
              )
          }
        other =>
          raise CompParseError(
            "unsupported function `re.\{other}` in `metavariable-comparison`",
          )
      }
    }
    TIdent(name) =>
      raise CompParseError(
        "unsupported identifier `\{name}` in `metavariable-comparison`",
      )
    _ => raise CompParseError("unexpected token in `metavariable-comparison`")
  }
}

///|
/// Compile a `metavariable-comparison` condition.
pub fn MetavariableComparison::new(
  comparison : String,
  metavariable? : String,
  base? : Int32,
  strip~ : Bool = false,
) -> Result[MetavariableComparison, String] {
  if base is Some(b) && !(b is (2 | 8 | 10 | 16)) {
    return Err(
      "unsupported `base` `\{b}` in `metavariable-comparison`: expected 2, 8, 10, or 16",
    )
  }
  let tokens = lex_comparison(comparison) catch {
    CompParseError(msg) => return Err(msg)
  }
  let expr_metavariables : Array[String] = []
  let parser : CompParser = {
    tokens,
    pos: 0,
    metavariables: expr_metavariables,
  }
  let expr = parser.parse_or(0) catch { CompParseError(msg) => return Err(msg) }
  if !(parser.peek() is TEof) {
    return Err("unexpected trailing tokens in `metavariable-comparison`")
  }
  if expr_metavariables.is_empty() {
    return Err(
      "`metavariable-comparison` must reference at least one metavariable",
    )
  }
  let metavariables = expr_metavariables.copy()
  if metavariable is Some(name) && !metavariables.contains(name) {
    metavariables.push(name)
  }
  Ok({ metavariable, comparison, base, strip, expr, metavariables, })
}

///|
fn strip_matching_quotes(s : String) -> String {
  let trimmed = s.trim().to_owned()
  let len = trimmed.length()
  if len >= 2 &&
    (
      (trimmed[0] == '"' && trimmed[len - 1] == '"') ||
      (trimmed[0] == '\'' && trimmed[len - 1] == '\'') ||
      (trimmed[0] == '`' && trimmed[len - 1] == '`')
    ) {
    trimmed.clamped_view(start=1, end=len - 1).to_owned()
  } else {
    trimmed
  }
}

///|

///|
fn is_scalar_literal_node(nodes : Array[SyntaxNode], idx : Int32) -> Bool {
  let node = nodes[idx]
  if node.error || node.broken {
    return false
  }
  if node.content is Some(_) {
    return true
  }
  if node.children.is_empty() && node.text is Some(t) {
    if is_number_or_bool_kind(node.kind) ||
      t is ("true" | "false" | "True" | "False") {
      return true
    }
    // YAML plain scalars can represent numbers or booleans without a dedicated
    // numeric node kind; require a leading digit or sign+digit so bare
    // identifiers (e.g. `dead` under `base: 16`) are not coerced.
    if node.kind == "plain_scalar" {
      let trimmed = t.trim().to_owned()
      return match trimmed {
        ['0'..<='9', ..] | ['+' | '-', '0'..<='9', ..] => true
        _ => false
      }
    }
    return false
  }
  if node.kind
    is ("unary_operator"
    | "unary_expression"
    | "sign_expression"
    | "negative_expression") &&
    node.children.length() == 2 {
    let op = nodes[node.children[0]]
    let operand = nodes[node.children[1]]
    if op.text is Some("-" | "+") &&
      operand.children.is_empty() &&
      operand.text is Some(_) &&
      is_number_or_bool_kind(operand.kind) {
      return true
    }
  }
  false
}

///|
fn looks_like_embedded_literal(raw : String) -> Bool {
  let t = raw.trim().to_owned()
  if t is ("true" | "false" | "True" | "False") {
    return true
  }
  match t {
    ['0'..<='9', ..] | ['+' | '-', '0'..<='9', ..] | ['.', '0'..<='9', ..] =>
      true
    _ => false
  }
}

///|

///|
fn hex_digit_val(ch : UInt16) -> Int32? {
  match ch {
    '0'..<='9' => Some(ch.to_int() - '0'.to_int())
    'a'..<='f' => Some(ch.to_int() - 'a'.to_int() + 10)
    'A'..<='F' => Some(ch.to_int() - 'A'.to_int() + 10)
    _ => None
  }
}

///|
fn parse_fixed_hex(s : String, start : Int32, count : Int32) -> Int32? {
  if start + count > s.length() {
    return None
  }
  let mut val = 0
  for k in 0..<count {
    guard hex_digit_val(s[start + k]) is Some(d) else { return None }
    val = (val << 4) | d
  }
  Some(val)
}

///|
/// Decode standard string literal escape sequences (`\"`, `\'`, `\\`, `\n`,
/// `\r`, `\t`, `\0`, `\a`, `\b`, `\f`, `\v`, `\xHH`, `\uHHHH` with surrogate
/// pairs, `\u{H...}`, and `\UHHHHHHHH`).
fn unescape_comparison_string(s : String) -> String {
  let buf = StringBuilder()
  let len = s.length()
  let mut i = 0
  while i < len {
    let ch = s[i]
    if ch == '\\' && i + 1 < len {
      let next = s[i + 1]
      match next {
        '"' => {
          buf.write_char('"')
          i += 2
          continue
        }
        '\'' => {
          buf.write_char('\'')
          i += 2
          continue
        }
        '\\' => {
          buf.write_char('\\')
          i += 2
          continue
        }
        'n' => {
          buf.write_char('\n')
          i += 2
          continue
        }
        'r' => {
          buf.write_char('\r')
          i += 2
          continue
        }
        't' => {
          buf.write_char('\t')
          i += 2
          continue
        }
        '0' => {
          buf.write_char('\u{00}')
          i += 2
          continue
        }
        'a' => {
          buf.write_char('\u{07}')
          i += 2
          continue
        }
        'b' => {
          buf.write_char('\b')
          i += 2
          continue
        }
        'f' => {
          buf.write_char('\u{0c}')
          i += 2
          continue
        }
        'v' => {
          buf.write_char('\u{0b}')
          i += 2
          continue
        }
        'x' =>
          if parse_fixed_hex(s, i + 2, 2) is Some(cp) {
            buf.write_char(Int32::unsafe_to_char(cp))
            i += 4
            continue
          }
        'u' =>
          if i + 2 < len && s[i + 2] == '{' {
            let mut j = i + 3
            let mut cp = 0
            let mut ok = false
            while j < len && s[j] != '}' && j - (i + 3) <= 6 {
              match hex_digit_val(s[j]) {
                Some(d) => {
                  cp = (cp << 4) | d
                  ok = true
                  j += 1
                }
                None => {
                  ok = false
                  break
                }
              }
            }
            if ok &&
              j < len &&
              s[j] == '}' &&
              cp >= 0 &&
              cp <= 0x10FFFF &&
              !(cp >= 0xD800 && cp <= 0xDFFF) {
              buf.write_char(Int32::unsafe_to_char(cp))
              i = j + 1
              continue
            }
          } else if parse_fixed_hex(s, i + 2, 4) is Some(cp) {
            // Handle UTF-16 surrogate pairs (`\uD800..\uDBFF\uDC00..\uDFFF`).
            if cp >= 0xD800 &&
              cp <= 0xDBFF &&
              i + 12 <= len &&
              s[i + 6] == '\\' &&
              s[i + 7] == 'u' &&
              parse_fixed_hex(s, i + 8, 4) is Some(low) &&
              low >= 0xDC00 &&
              low <= 0xDFFF {
              let full = 0x10000 + ((cp - 0xD800) << 10) + (low - 0xDC00)
              buf.write_char(Int32::unsafe_to_char(full))
              i += 12
              continue
            }
            if !(cp >= 0xD800 && cp <= 0xDFFF) {
              buf.write_char(Int32::unsafe_to_char(cp))
              i += 6
              continue
            }
          }
        'U' =>
          if parse_fixed_hex(s, i + 2, 8) is Some(cp) &&
            cp >= 0 &&
            cp <= 0x10FFFF &&
            !(cp >= 0xD800 && cp <= 0xDFFF) {
            buf.write_char(Int32::unsafe_to_char(cp))
            i += 10
            continue
          }
        _ => ()
      }
      buf.write_char('\\')
      buf.write_char(Int32::unsafe_to_char(next.to_int()))
      i += 2
      continue
    }
    buf.write_char(Int32::unsafe_to_char(ch.to_int()))
    i += 1
  }
  buf.to_string()
}

///|
fn Evaluation::decode_string_content(
  self : Evaluation,
  bytes : BytesView,
  interpret_escapes : Bool,
) -> String raise BudgetExceeded {
  self.budget.charge(1 + bytes.length() / 16)
  let raw = @utf8.decode_lossy(bytes)
  if interpret_escapes && raw.contains("\\") {
    unescape_comparison_string(raw)
  } else {
    raw
  }
}

///|
fn Evaluation::binding_comparison_value(
  self : Evaluation,
  binding : Binding,
  base : Int32?,
  strip : Bool,
) -> CompVal raise BudgetExceeded {
  // Resolve constant propagation for identifier references when available.
  let effective_node : Int32? = match binding.bound {
    Node(idx) =>
      match self.tree.constants.get(idx) {
        Some(val_idx) => Some(val_idx)
        None => Some(idx)
      }
    _ => None
  }
  let (raw_text, unquoted_content, is_literal) : (String, String?, Bool) = match
    (binding.bound, effective_node) {
    (Embedded(bytes~, content~, propagated_const~, ..), _) =>
      match propagated_const {
        Some((pbytes, pcontent)) => {
          self.budget.charge(1 + pbytes.length() / 16)
          let t = @utf8.decode_lossy(pbytes)
          let c = match pcontent {
            Some((cbytes, escaped)) =>
              Some(self.decode_string_content(cbytes, escaped))
            None => None
          }
          (t, c, c is Some(_) || looks_like_embedded_literal(t))
        }
        None => {
          self.budget.charge(1 + bytes.length() / 16)
          let t = @utf8.decode_lossy(bytes)
          let c = match content {
            Some((cbytes, _, escaped)) =>
              Some(self.decode_string_content(cbytes, escaped))
            None => None
          }
          (t, c, c is Some(_) || looks_like_embedded_literal(t))
        }
      }
    (Content(text, idx), _) =>
      match self.tree.nodes[idx].content {
        Some((cs, ce)) => {
          let escaped = string_node_interprets_escapes(
            self.language,
            self.tree,
            idx,
          )
          let c = self.decode_string_content(
            self.tree.source.bytes[cs:ce],
            escaped,
          )
          (c, Some(c), true)
        }
        None => {
          self.budget.charge(1 + text.length() / 16)
          (text, Some(text), true)
        }
      }
    (AliasIdent(text, _), _) => {
      self.budget.charge(1 + text.length() / 16)
      (text, None, false)
    }
    (_, Some(idx)) => {
      let node = self.tree.nodes[idx]
      match node.content {
        Some((cs, ce)) => {
          let escaped = string_node_interprets_escapes(
            self.language,
            self.tree,
            idx,
          )
          let c = self.decode_string_content(
            self.tree.source.bytes[cs:ce],
            escaped,
          )
          (c, Some(c), true)
        }
        None => {
          self.budget.charge(1 + (node.end - node.start) / 16)
          // For unary signed numeric literals (e.g. `- 3`), combine the sign
          // and operand directly so whitespace between them does not prevent
          // numeric parsing.
          let is_lit = is_scalar_literal_node(self.tree.nodes, idx)
          let t = if is_lit &&
            node.kind
            is ("unary_operator"
            | "unary_expression"
            | "sign_expression"
            | "negative_expression") &&
            node.children.length() == 2 {
            let op = self.tree.nodes[node.children[0]]
            let operand = self.tree.nodes[node.children[1]]
            let sign = if op.text == Some("-") { "-" } else { "" }
            sign +
            self.tree.source.text(operand.start, operand.end).trim().to_owned()
          } else {
            self.tree.source.text(node.start, node.end)
          }
          (t, None, is_lit)
        }
      }
    }
    _ => {
      self.budget.charge(1 + (binding.end - binding.start) / 16)
      let t = self.tree.source.text(binding.start, binding.end)
      (t, None, false)
    }
  }
  // If `strip: true`, operate on unquoted string content when available.
  let text = if strip {
    match unquoted_content {
      Some(c) => c.trim().to_owned()
      None => strip_matching_quotes(raw_text)
    }
  } else if unquoted_content is Some(c) {
    // A string literal without `strip: true`: represent as `CStr(unquoted)`
    // (so `str($X)` and `re.match(..., $X)` see the unquoted string content,
    // while numeric comparisons require `strip: true` or `int($X)`).
    return CStr(c)
  } else {
    raw_text.trim().to_owned()
  }
  // Only coerce literal nodes (or resolved constant literals, or stripped
  // strings) into booleans/numbers; unresolved identifiers like `a` or `dead`
  // stay strings even when `base: 16` is configured.
  if !is_literal {
    return CStr(text)
  }
  if text is ("true" | "True") {
    return CBool(true)
  }
  if text is ("false" | "False") {
    return CBool(false)
  }
  if parse_int_literal(text, base) is Some(n) {
    return CInt(n)
  }
  if base is None && parse_float_literal(text) is Some(f) {
    return CFloat(f)
  }
  CStr(text)
}

///|
/// Exact comparison between an arbitrary-precision `BigInt` and an IEEE 754
/// `Double` without rounding the integer to 53 bits. Returns `None` for `NaN`.
fn cmp_bigint_double(n : @bigint.BigInt, f : Double) -> Int32? {
  if f.is_nan() {
    return None
  }
  if f.is_inf() {
    return Some(if f > 0.0 { -1 } else { 1 })
  }
  let bits = f.reinterpret_as_uint64()
  let neg = bits >> 63 != 0UL
  let exp_bits = ((bits >> 52) & 0x7FFUL).to_int()
  let frac_bits = bits & 0xFFFFFFFFFFFFFUL
  if exp_bits == 0 && frac_bits == 0UL {
    return Some(n.compare(0N))
  }
  let (unbiased_exp, mantissa) = if exp_bits == 0 {
    (-1022, frac_bits)
  } else {
    (exp_bits - 1023, (1UL << 52) | frac_bits)
  }
  let shift = unbiased_exp - 52
  if shift >= 0 {
    let mag = @bigint.BigInt::from_uint64(mantissa) << shift
    let f_int = if neg { -mag } else { mag }
    return Some(n.compare(f_int))
  }
  let rshift = -shift
  let (int_part, has_frac) = if rshift >= 64 {
    (0UL, true)
  } else {
    let q = mantissa >> rshift
    let rem_mask = (1UL << rshift) - 1UL
    (q, (mantissa & rem_mask) != 0UL)
  }
  let mag_int = @bigint.BigInt::from_uint64(int_part)
  if !has_frac {
    let f_int = if neg { -mag_int } else { mag_int }
    return Some(n.compare(f_int))
  }
  if !neg {
    // `mag_int < f < mag_int + 1`
    Some(if n <= mag_int { -1 } else { 1 })
  } else {
    // `-(mag_int + 1) < f < -mag_int`
    Some(if n >= -mag_int { 1 } else { -1 })
  }
}

///|
fn bigint_to_double(v : @bigint.BigInt) -> Double? {
  let s = v.to_string()
  if s.length() > 309 {
    return None
  }
  let d = @string.parse_double(s) catch { _ => return None }
  if d.is_nan() || d.is_inf() {
    None
  } else {
    Some(d)
  }
}

///|
fn comp_val_eq(a : CompVal, b : CompVal) -> Bool {
  match (a, b) {
    (CInt(x), CInt(y)) => x == y
    (CFloat(x), CFloat(y)) => x == y
    (CInt(x), CFloat(y)) => cmp_bigint_double(x, y) == Some(0)
    (CFloat(x), CInt(y)) => cmp_bigint_double(y, x) == Some(0)
    (CBool(x), CBool(y)) => x == y
    (CBool(x), CInt(y)) => (if x { 1N } else { 0N }) == y
    (CInt(x), CBool(y)) => x == (if y { 1N } else { 0N })
    (CStr(x), CStr(y)) => x == y
    (CList(xs), CList(ys)) => {
      if xs.length() != ys.length() {
        return false
      }
      for i in 0..<xs.length() {
        if !comp_val_eq(xs[i], ys[i]) {
          return false
        }
      }
      true
    }
    _ => false
  }
}

///|
fn comp_val_cmp(a : CompVal, b : CompVal) -> Int32? {
  match (a, b) {
    (CInt(x), CInt(y)) => Some(x.compare(y))
    (CFloat(x), CFloat(y)) =>
      if x.is_nan() || y.is_nan() {
        None
      } else {
        Some(x.compare(y))
      }
    (CInt(x), CFloat(y)) => cmp_bigint_double(x, y)
    (CFloat(x), CInt(y)) => cmp_bigint_double(y, x).map(c => -c)
    (CStr(x), CStr(y)) => Some(x.compare(y))
    (CBool(x), CBool(y)) =>
      Some((if x { 1 } else { 0 }).compare(if y { 1 } else { 0 }))
    (CBool(x), CInt(y)) => Some((if x { 1N } else { 0N }).compare(y))
    (CInt(x), CBool(y)) => Some(x.compare(if y { 1N } else { 0N }))
    _ => None
  }
}

///|
fn comp_val_truthy(v : CompVal) -> Bool {
  match v {
    CBool(b) => b
    CInt(n) => n != 0N
    CFloat(f) => f != 0.0
    CStr(s) => !s.is_empty()
    CList(xs) => !xs.is_empty()
  }
}

///|
fn comp_val_to_str(v : CompVal) -> String {
  match v {
    CStr(s) => s
    CInt(n) => n.to_string()
    CFloat(f) => f.to_string()
    CBool(b) => if b { "True" } else { "False" }
    CList(xs) => "[" + xs.map(comp_val_to_str).join(", ") + "]"
  }
}

///|
fn Evaluation::eval_comp_expr(
  self : Evaluation,
  expr : CompExpr,
  range : Range,
  comp : MetavariableComparison,
) -> CompVal? raise BudgetExceeded {
  self.budget.step()
  match expr {
    Lit(v) => Some(v)
    Var(name) => {
      guard range.bindings.get(name) is Some(binding) else { return None }
      let is_target = match comp.metavariable {
        Some(target) => target == name
        None => true
      }
      let base = if is_target { comp.base } else { None }
      let strip = if is_target { comp.strip } else { false }
      Some(self.binding_comparison_value(binding, base, strip))
    }
    ListLit(items) => {
      let vals = []
      for item in items {
        guard self.eval_comp_expr(item, range, comp) is Some(v) else {
          return None
        }
        vals.push(v)
      }
      Some(CList(vals))
    }
    Not(inner) =>
      self
      .eval_comp_expr(inner, range, comp)
      .map(v => CBool(!comp_val_truthy(v)))
    And(lhs, rhs) => {
      guard self.eval_comp_expr(lhs, range, comp) is Some(lv) else {
        return None
      }
      if !comp_val_truthy(lv) {
        Some(CBool(false))
      } else {
        self
        .eval_comp_expr(rhs, range, comp)
        .map(rv => CBool(comp_val_truthy(rv)))
      }
    }
    Or(lhs, rhs) => {
      guard self.eval_comp_expr(lhs, range, comp) is Some(lv) else {
        return None
      }
      if comp_val_truthy(lv) {
        Some(CBool(true))
      } else {
        self
        .eval_comp_expr(rhs, range, comp)
        .map(rv => CBool(comp_val_truthy(rv)))
      }
    }
    Compare(first, rest) => {
      guard self.eval_comp_expr(first, range, comp) is Some(first_val) else {
        return None
      }
      let mut cur = first_val
      for step in rest {
        guard self.eval_comp_expr(step.1, range, comp) is Some(next) else {
          return None
        }
        let ok = match step.0 {
          Eq => comp_val_eq(cur, next)
          Ne => !comp_val_eq(cur, next)
          Lt =>
            match comp_val_cmp(cur, next) {
              Some(c) => c < 0
              None => return None
            }
          Le =>
            match comp_val_cmp(cur, next) {
              Some(c) => c <= 0
              None => return None
            }
          Gt =>
            match comp_val_cmp(cur, next) {
              Some(c) => c > 0
              None => return None
            }
          Ge =>
            match comp_val_cmp(cur, next) {
              Some(c) => c >= 0
              None => return None
            }
          In | NotIn => {
            let found = match (cur, next) {
              (val, CList(xs)) => xs.iter().any(elem => comp_val_eq(val, elem))
              (CStr(sub), CStr(hay)) => {
                self.budget.charge(1 + hay.length() / 16)
                hay.contains(sub)
              }
              _ => return None
            }
            if step.0 is In {
              found
            } else {
              !found
            }
          }
        }
        if !ok {
          return Some(CBool(false))
        }
        cur = next
      }
      Some(CBool(true))
    }
    Un(op, inner) => {
      guard self.eval_comp_expr(inner, range, comp) is Some(v) else {
        return None
      }
      match (op, v) {
        (Neg, CInt(n)) => Some(CInt(-n))
        (Neg, CFloat(f)) => Some(CFloat(-f))
        (Pos, CInt(n)) => Some(CInt(n))
        (Pos, CFloat(f)) => Some(CFloat(f))
        (BitNot, CInt(n)) => Some(CInt(-n - 1N))
        _ => None
      }
    }
    Bin(op, lhs, rhs) => {
      guard self.eval_comp_expr(lhs, range, comp) is Some(lv) else {
        return None
      }
      guard self.eval_comp_expr(rhs, range, comp) is Some(rv) else {
        return None
      }
      match (op, lv, rv) {
        (Add, CInt(a), CInt(b)) =>
          if a.bit_length() > 4096 || b.bit_length() > 4096 {
            None
          } else {
            Some(CInt(a + b))
          }
        (Sub, CInt(a), CInt(b)) =>
          if a.bit_length() > 4096 || b.bit_length() > 4096 {
            None
          } else {
            Some(CInt(a - b))
          }
        (Mul, CInt(a), CInt(b)) =>
          if a.bit_length() + b.bit_length() > 4096 {
            None
          } else {
            Some(CInt(a * b))
          }
        (FloorDiv, CInt(a), CInt(b)) =>
          if b == 0N {
            None
          } else {
            // Python floor division rounds toward -infinity.
            let q = a / b
            let r = a % b
            if r != 0N && (a < 0N) != (b < 0N) {
              Some(CInt(q - 1N))
            } else {
              Some(CInt(q))
            }
          }
        (Mod, CInt(a), CInt(b)) =>
          if b == 0N {
            None
          } else {
            let r = a % b
            if r != 0N && (r < 0N) != (b < 0N) {
              Some(CInt(r + b))
            } else {
              Some(CInt(r))
            }
          }
        (Div, CInt(a), CInt(b)) =>
          if b == 0N {
            None
          } else {
            match (bigint_to_double(a), bigint_to_double(b)) {
              (Some(da), Some(db)) => Some(CFloat(da / db))
              _ => None
            }
          }
        (Add, CStr(a), CStr(b)) =>
          if a.length() + b.length() > 10000 {
            None
          } else {
            Some(CStr(a + b))
          }
        (BitOr, CInt(a), CInt(b)) => Some(CInt(a | b))
        (BitXor, CInt(a), CInt(b)) => Some(CInt(a ^ b))
        (BitAnd, CInt(a), CInt(b)) => Some(CInt(a & b))
        (Shl, CInt(a), CInt(b)) =>
          if b < 0N || b > 4096N || a.bit_length() + b.to_int() > 4096 {
            None
          } else {
            Some(CInt(a << b.to_int()))
          }
        (Shr, CInt(a), CInt(b)) =>
          if b < 0N || b > 4096N {
            None
          } else {
            Some(CInt(a >> b.to_int()))
          }
        (Add | Sub | Mul | Div | FloorDiv | Mod, _, _) => {
          let fa = match lv {
            CFloat(f) => Some(f)
            CInt(n) => bigint_to_double(n)
            _ => None
          }
          let fb = match rv {
            CFloat(f) => Some(f)
            CInt(n) => bigint_to_double(n)
            _ => None
          }
          match (fa, fb) {
            (Some(a), Some(b)) =>
              match op {
                Add => Some(CFloat(a + b))
                Sub => Some(CFloat(a - b))
                Mul => Some(CFloat(a * b))
                Div => if b == 0.0 { None } else { Some(CFloat(a / b)) }
                FloorDiv =>
                  if b == 0.0 {
                    None
                  } else {
                    Some(CFloat((a / b).floor()))
                  }
                Mod =>
                  if b == 0.0 {
                    None
                  } else {
                    let r = a % b
                    let rem = if r != 0.0 && (r < 0.0) != (b < 0.0) {
                      r + b
                    } else {
                      r
                    }
                    Some(CFloat(if rem == 0.0 { 0.0 } else { rem }))
                  }
                _ => None
              }
            _ => None
          }
        }
        _ => None
      }
    }
    CallInt(arg, base_arg) => {
      let forced_base : Int32? = match base_arg {
        Some(b_expr) =>
          match self.eval_comp_expr(b_expr, range, comp) {
            Some(CInt(n)) if n == 2N || n == 8N || n == 10N || n == 16N =>
              Some(n.to_int())
            _ => return None
          }
        None => None
      }
      guard self.eval_comp_expr(arg, range, comp) is Some(v) else {
        return None
      }
      match v {
        CInt(n) => Some(CInt(n))
        CBool(b) => Some(CInt(if b { 1N } else { 0N }))
        CFloat(f) =>
          if forced_base is Some(_) || f.abs() > 9.0e18 {
            None
          } else {
            parse_int_literal(f.trunc().to_int64().to_string(), Some(10)).map(n => {
              CInt(n)
            })
          }
        CStr(s) =>
          parse_int_literal(strip_matching_quotes(s), forced_base).map(n => {
            CInt(n)
          })
        CList(_) => None
      }
    }
    CallFloat(arg) => {
      guard self.eval_comp_expr(arg, range, comp) is Some(v) else {
        return None
      }
      match v {
        CFloat(f) => Some(CFloat(f))
        CInt(n) => bigint_to_double(n).map(f => CFloat(f))
        CBool(b) => Some(CFloat(if b { 1.0 } else { 0.0 }))
        CStr(s) =>
          parse_float_literal(strip_matching_quotes(s)).map(f => CFloat(f))
        CList(_) => None
      }
    }
    CallStr(arg) =>
      self.eval_comp_expr(arg, range, comp).map(v => CStr(comp_val_to_str(v)))
    CallLen(arg) =>
      match self.eval_comp_expr(arg, range, comp) {
        Some(CStr(s)) => Some(CInt(@bigint.BigInt::from_int(s.char_length())))
        Some(CList(xs)) => Some(CInt(@bigint.BigInt::from_int(xs.length())))
        _ => None
      }
    CallReMatch(regex, arg) => {
      guard self.eval_comp_expr(arg, range, comp) is Some(v) else {
        return None
      }
      let bytes = @utf8.encode(comp_val_to_str(v))
      let remaining : Ref[Int32] = { val: self.budget.steps, }
      match regex.find_at_bounded(bytes[:], 0, remaining) {
        Ok(found) => {
          self.budget.steps = remaining.val
          Some(CBool(found is Some((0, _))))
        }
        Err(_) => {
          self.budget.steps = -1
          raise BudgetExceeded
        }
      }
    }
    CallReSearch(regex, arg) => {
      guard self.eval_comp_expr(arg, range, comp) is Some(v) else {
        return None
      }
      let bytes = @utf8.encode(comp_val_to_str(v))
      let remaining : Ref[Int32] = { val: self.budget.steps, }
      match regex.find_at_bounded(bytes[:], 0, remaining) {
        Ok(found) => {
          self.budget.steps = remaining.val
          Some(CBool(found is Some(_)))
        }
        Err(_) => {
          self.budget.steps = -1
          raise BudgetExceeded
        }
      }
    }
  }
}

///|
fn Evaluation::satisfies_comparison(
  self : Evaluation,
  range : Range,
  comp : MetavariableComparison,
) -> Bool raise BudgetExceeded {
  match self.eval_comp_expr(comp.expr, range, comp) {
    Some(v) => comp_val_truthy(v)
    None => false
  }
}
