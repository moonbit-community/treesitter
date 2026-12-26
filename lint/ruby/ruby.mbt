///|
/// Ruby, as seen by the linter.
pub let ruby : @lint.Language = {
  name: "ruby",
  aliases: ["rb"],
  grammars: [("rb", @tree_sitter_ruby.language)],
  pattern_grammar: @tree_sitter_ruby.language,
  wrappers: ["program"],
  parentheses: ["parenthesized_statements"],
  separators: [",", ";"],
  token_prefixes: Map([]),
  atoms: ["regex", "simple_symbol", "delimited_symbol", "character"],
  renamed_kinds: Map([]),
  kind_classes: { "hash_key_symbol": "identifier" },
  string_content,
  canonical_text,
  optional_children: {
    "if": ["elsif", "else"],
    "unless": ["else"],
    "case": ["else"],
    "begin": ["rescue", "else", "ensure"],
    "method": ["method_parameters", "body_statement"],
    "singleton_method": ["method_parameters", "body_statement"],
    "class": ["superclass", "body_statement"],
    "module": ["body_statement"],
    "rescue": ["exceptions", "exception_variable"],
  },
  optional_fields: Map([]),
  nonempty_ellipsis: [],
  unordered_children: { "case": "when" },
  sequences: ["program", "body_statement", "block_body", "then", "do"],
  calls: {
    calls: { "argument_list": 1 },
    labeled_arguments: ["pair"],
    label: "hash_key_symbol",
    optional_marker: "",
    constructors: [],
    tuple: "",
  },
  type_constraints: [],
  soft_keywords: [],
  literal_at,
  ellipsis_items,
  capitalized_after: ["class", "module"],
  dotted_modules: false,
  foreign_kinds: [],
  fixed_names: [],
  contexts: [
    // Statements, expressions, definitions, and sequences.
    { before: "", after: "", prefix: "", suffix: "", select: Whole, },
    // Header-only blocks: `def $F(...)`, `if $C`, `unless $C`, `class $C`.
    {
      before: "",
      after: "",
      prefix: "",
      suffix: "\n  ...\nend",
      select: Whole,
    },
    // `when $P\n  ...`
    {
      before: "when",
      after: "",
      prefix: "case _\n",
      suffix: "\nend",
      select: Kind("when"),
    },
    // `rescue $E\n  ...`
    {
      before: "rescue",
      after: "",
      prefix: "begin\n  ...\n",
      suffix: "\nend",
      select: Kind("rescue"),
    },
  ],
}

///|
/// The content of `'...'` and uninterpolated `"..."` strings.
fn string_content(kind : String, text : BytesView) -> (Int32, Int32)? {
  guard kind == "string" else { return None }
  let length = text.length()
  if length < 2 {
    return None
  }
  if text[0] == b'\'' && text[length - 1] == b'\'' {
    return Some((1, length - 1))
  }
  if text[0] == b'"' && text[length - 1] == b'"' && text.find(b"#{") is None {
    return Some((1, length - 1))
  }
  None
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
/// Strings, comments, Ruby globals, and identifiers in pattern text.
fn literal_at(text : String, start : Int32) -> @lint.Literal? {
  fn line_end() -> Int32 {
    match text.clamped_view(start~).find("\n") {
      Some(length) => start + length
      None => text.length()
    }
  }

  let c = text[start]
  if c == '"' {
    let (end, simple) = double_string_end(text, start)
    return Some(
      StringLiteral(
        end~,
        content_start=start + 1,
        content_end=if end - 1 > start { end - 1 } else { end },
        simple~,
      ),
    )
  }
  if c == '\'' {
    let (end, closed) = single_string_end(text, start)
    return Some(
      StringLiteral(
        end~,
        content_start=start + 1,
        content_end=if closed { end - 1 } else { end },
        simple=closed,
      ),
    )
  }
  if c == '#' {
    return Some(Opaque(line_end()))
  }
  // Lowercase or digit Ruby globals (`$stdout`, `$0`, `$1`) are literal names,
  // while `$X`, `$_`, `$FOO_1`, `$...ARGS` are metavariables.
  if c == '$' &&
    start + 1 < text.length() &&
    text[start + 1] is ('a'..<='z' | '0'..<='9') {
    let mut end = start + 2
    while end < text.length() && is_ident_char(text[end]) {
      end += 1
    }
    return Some(Opaque(end))
  }
  if is_ident_char(c) {
    let mut end = start + 1
    while end < text.length() && is_ident_char(text[end]) {
      end += 1
    }
    if end < text.length() && text[end] is ('?' | '!') {
      end += 1
    }
    return Some(Opaque(end))
  }
  None
}

///|
fn single_string_end(text : String, start : Int32) -> (Int32, Bool) {
  let mut i = start + 1
  while i < text.length() {
    match text[i] {
      '\\' => i += 2
      '\'' => return (i + 1, true)
      _ => i += 1
    }
  }
  (text.length(), false)
}

///|
fn double_string_end(text : String, start : Int32) -> (Int32, Bool) {
  let mut simple = true
  let mut i = start + 1
  while i < text.length() {
    match text.clamped_view(start=i) {
      ['#', '{', ..] => {
        simple = false
        i += 2
        let mut depth = 1
        while i < text.length() && depth > 0 {
          match literal_at(text, i) {
            Some(Opaque(end) | StringLiteral(end~, ..)) if end > i => {
              i = end
              continue
            }
            _ => ()
          }
          if text[i] == '{' {
            depth += 1
          } else if text[i] == '}' {
            depth -= 1
          }
          i += 1
        }
      }
      ['\\', ..] => i += 2
      ['"', ..] => return (i + 1, simple)
      _ => i += 1
    }
  }
  (text.length(), false)
}

///|
/// Whether the `{` at `open` is a Ruby hash literal (contains `:` or `=>` at
/// depth 0 and does not start with block parameters `|...|`).
fn is_hash_brace(text : String, open : Int32) -> Bool {
  if text.clamped_view(start=open + 1).trim_start(chars=" \t\r\n") is ['|', ..] {
    return false
  }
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
      ':' if depth == 0 =>
        if !(i + 1 < text.length() && text[i + 1] == ':') {
          return true
        }
      '=' if depth == 0 && i + 1 < text.length() && text[i + 1] == '>' =>
        return true
      _ => ()
    }
    i += 1
  }
  false
}

///|
/// The `...` inside Ruby hash literals `{ ..., a: 1, ... }`.
fn ellipsis_items(text : String) -> Array[@lint.EllipsisItem] {
  let result = []
  let stack : Array[Bool] = []
  let mut in_hash = false
  let mut i = 0
  while i < text.length() {
    if literal_at(text, i) is Some(Opaque(end) | StringLiteral(end~, ..)) &&
      end > i {
      i = end
      continue
    }
    match text[i] {
      '{' => {
        stack.push(in_hash)
        in_hash = is_hash_brace(text, i)
      }
      '(' | '[' => {
        stack.push(in_hash)
        in_hash = false
      }
      '}' | ')' | ']' => in_hash = stack.pop().unwrap_or(false)
      _ =>
        if in_hash && text.clamped_view(start=i).has_prefix("...") {
          let after = text.clamped_view(start=i + 3).trim_start(chars=" \t\r\n")
          if after is ([] | [',' | '}' | '#', ..]) {
            result.push(@lint.EllipsisItem::{
              offset: i,
              before: "",
              after: ": nil",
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
