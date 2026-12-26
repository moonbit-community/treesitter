///|
/// Python, as seen by the linter.
pub let python : @lint.Language = {
  name: "python",
  aliases: ["py", "python3"],
  grammars: [
    ("py", @tree_sitter_python.language),
    ("pyi", @tree_sitter_python.language),
  ],
  pattern_grammar: @tree_sitter_python.language,
  wrappers: ["module", "expression_statement"],
  parentheses: ["parenthesized_expression"],
  separators: [",", ";"],
  token_prefixes: Map([]),
  atoms: [],
  renamed_kinds: Map([]),
  kind_classes: Map([]),
  string_content,
  canonical_text,
  optional_children: {
    "function_definition": ["async", "type_parameters", "->"],
    "class_definition": ["type_parameters", "argument_list"],
    "if_statement": ["elif_clause", "else_clause"],
    "for_statement": ["async", "else_clause"],
    "while_statement": ["else_clause"],
    "with_statement": ["async"],
    "try_statement": [
      "except_clause", "except_group_clause", "else_clause", "finally_clause",
    ],
    "assignment": [":"],
  },
  optional_fields: {
    "function_definition": ["return_type"],
    "assignment": ["type"],
  },
  nonempty_ellipsis: [],
  unordered_children: Map([]),
  sequences: ["module", "block"],
  calls: {
    // The opening `(` precedes the arguments.
    calls: { "argument_list": 1 },
    labeled_arguments: ["keyword_argument"],
    label: "identifier",
    optional_marker: "",
    constructors: [],
    tuple: "tuple",
  },
  type_constraints: ["typed_parameter"],
  soft_keywords: [],
  literal_at,
  ellipsis_items,
  capitalized_after: [],
  dotted_modules: false,
  foreign_kinds: [],
  fixed_names: [],
  contexts: [
    // `except $E:\n    ...`
    {
      before: "except",
      after: "",
      prefix: "try:\n    ...\n",
      suffix: "",
      select: Kind("except_clause"),
    },
    // `except $E:`
    {
      before: "except",
      after: "",
      prefix: "try:\n    ...\n",
      suffix: "\n    ...",
      select: Kind("except_clause"),
    },
    // `except $E`
    {
      before: "except",
      after: "",
      prefix: "try:\n    ...\n",
      suffix: ":\n    ...",
      select: Kind("except_clause"),
    },
    // Statements, expressions, definitions, and multi-statement sequences.
    { before: "", after: "", prefix: "", suffix: "", select: Whole, },
    // Header-only blocks with colon: `if $C:`, `def $F(...):`, `for $X in $Y:`.
    { before: "", after: "", prefix: "", suffix: "\n    ...", select: Whole, },
    // Header-only blocks without colon: `if $C`, `def $F(...)`, `class $C`.
    { before: "", after: "", prefix: "", suffix: ":\n    ...", select: Whole, },
  ],
}

///|
/// The content of ordinary, raw, or triple-quoted Python strings.
/// Byte strings (`b"..."`) and f-strings (`f"..."`) are excluded.
fn string_content(kind : String, text : BytesView) -> (Int32, Int32)? {
  guard kind == "string" else { return None }
  let length = text.length()
  let mut start = 0
  while start < length &&
        text[start] is (b'r' | b'R' | b'u' | b'U' | b'b' | b'B' | b'f' | b'F') {
    if text[start] is (b'b' | b'B' | b'f' | b'F') {
      return None
    }
    start += 1
  }
  if start >= length {
    return None
  }
  let quote = text[start]
  if !(quote is (b'"' | b'\'')) {
    return None
  }
  let triple = start + 2 < length &&
    text[start + 1] == quote &&
    text[start + 2] == quote
  let qlen = if triple { 3 } else { 1 }
  if length < start + qlen * 2 {
    return None
  }
  for i in 0..<qlen {
    if text[length - 1 - i] != quote {
      return None
    }
  }
  Some((start + qlen, length - qlen))
}

///|
fn canonical_text(kind : String, text : String) -> String {
  match kind {
    "integer" | "float" => @lint.canonical_number(text)
    _ => text
  }
}

///|
fn is_ident_char(c : UInt16) -> Bool {
  c is ('a'..<='z' | 'A'..<='Z' | '0'..<='9' | '_' | 0x80..<=0xFFFF)
}

///|
fn is_string_prefix(word : StringView) -> (Bool, Bool) {
  // Returns (is_prefix, is_plain_text_string).
  match word {
    "r" | "R" | "u" | "U" => (true, true)
    "b"
    | "B"
    | "f"
    | "F"
    | "rb"
    | "rB"
    | "Rb"
    | "RB"
    | "br"
    | "bR"
    | "Br"
    | "BR"
    | "rf"
    | "rF"
    | "Rf"
    | "RF"
    | "fr"
    | "fR"
    | "Fr"
    | "FR" => (true, false)
    _ => (false, false)
  }
}

///|
/// Strings, comments, and identifiers in Python pattern text.
fn literal_at(text : String, start : Int32) -> @lint.Literal? {
  fn line_end() -> Int32 {
    match text.clamped_view(start~).find("\n") {
      Some(length) => start + length
      None => text.length()
    }
  }

  let c = text[start]
  if c is ('"' | '\'') {
    return Some(scan_string(text, start, start, c, true))
  }
  if c == '#' {
    return Some(Opaque(line_end()))
  }
  if is_ident_char(c) {
    let mut end = start + 1
    while end < text.length() && is_ident_char(text[end]) {
      end += 1
    }
    let word = text.clamped_view(start~, end~)
    if end < text.length() && text[end] is ('"' | '\'') {
      let (is_prefix, is_plain) = is_string_prefix(word)
      if is_prefix {
        let lit = scan_string(text, start, end, text[end], is_plain)
        return Some(
          if is_plain {
            lit
          } else {
            match lit {
              StringLiteral(end~, ..) | Opaque(end) => Opaque(end)
            }
          },
        )
      }
    }
    return Some(Opaque(end))
  }
  None
}

///|
fn scan_string(
  text : String,
  prefix_start : Int32,
  quote_start : Int32,
  quote : UInt16,
  allow_simple : Bool,
) -> @lint.Literal {
  let triple = quote_start + 2 < text.length() &&
    text[quote_start + 1] == quote &&
    text[quote_start + 2] == quote
  let qlen = if triple { 3 } else { 1 }
  let mut i = quote_start + qlen
  while i < text.length() {
    if text[i] == '\\' {
      i += 2
    } else if text[i] == quote {
      if !triple {
        return StringLiteral(
          end=i + 1,
          content_start=quote_start + 1,
          content_end=i,
          simple=allow_simple && prefix_start == quote_start,
        )
      }
      if i + 2 < text.length() && text[i + 1] == quote && text[i + 2] == quote {
        return StringLiteral(
          end=i + 3,
          content_start=quote_start + 3,
          content_end=i,
          simple=false,
        )
      }
      i += 1
    } else {
      i += 1
    }
  }
  StringLiteral(
    end=text.length(),
    content_start=quote_start + qlen,
    content_end=text.length(),
    simple=false,
  )
}

///|
/// Whether the `{` at `open` is a Python dictionary literal (contains `:` at
/// depth 0 before the matching `}`).
fn is_dict_brace(text : String, open : Int32) -> Bool {
  let mut depth = 0
  let mut i = open + 1
  while i < text.length() {
    if literal_at(text, i) is Some(Opaque(end) | StringLiteral(end~, ..)) &&
      end > i {
      i = end
      continue
    }
    match text[i] {
      '{' | '(' | '[' => depth += 1
      '}' => if depth == 0 { return false } else { depth -= 1 }
      ')' | ']' => if depth > 0 { depth -= 1 }
      ':' => if depth == 0 { return true }
      _ => ()
    }
    i += 1
  }
  false
}

///|
/// The `...` inside Python dictionary literals `{ ..., $K: $V, ... }`.
fn ellipsis_items(text : String) -> Array[@lint.EllipsisItem] {
  let result = []
  let stack : Array[Bool] = []
  let mut in_dict = false
  let mut i = 0
  while i < text.length() {
    if literal_at(text, i) is Some(Opaque(end) | StringLiteral(end~, ..)) &&
      end > i {
      i = end
      continue
    }
    match text[i] {
      '{' => {
        stack.push(in_dict)
        in_dict = is_dict_brace(text, i)
      }
      '(' | '[' => {
        stack.push(in_dict)
        in_dict = false
      }
      '}' | ')' | ']' => in_dict = stack.pop().unwrap_or(false)
      _ =>
        if in_dict && text.clamped_view(start=i).has_prefix("...") {
          let after = text.clamped_view(start=i + 3).trim_start(chars=" \t\r\n")
          if after is ([] | [',' | '}' | '#', ..]) {
            result.push(@lint.EllipsisItem::{
              offset: i,
              before: "",
              after: ": None",
            })
          }
          i += 3
          continue
        }
    }
    i += 1
  }
  result
}
