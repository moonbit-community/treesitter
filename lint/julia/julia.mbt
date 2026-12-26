///|
/// Julia, as seen by the linter.
pub let julia : @lint.Language = {
  name: "julia",
  aliases: ["jl"],
  grammars: [("jl", @tree_sitter_julia.language)],
  pattern_grammar: @tree_sitter_julia.language,
  wrappers: ["source_file"],
  parentheses: ["parenthesized_expression"],
  separators: [",", ";"],
  token_prefixes: Map([]),
  atoms: [
    "boolean_literal", "character_literal", "float_literal", "integer_literal",
  ],
  renamed_kinds: Map([]),
  kind_classes: Map([]),
  string_content,
  canonical_text,
  optional_children: {
    "if_statement": ["elseif_clause", "else_clause"],
    "try_statement": ["catch_clause", "else_clause", "finally_clause"],
    "catch_clause": ["identifier"],
    "struct_definition": ["mutable"],
    "function_definition": ["block"],
  },
  optional_fields: Map([]),
  nonempty_ellipsis: [],
  unordered_children: Map([]),
  sequences: ["source_file", "block", "compound_statement"],
  calls: {
    calls: { "argument_list": 1 },
    labeled_arguments: ["assignment"],
    label: "identifier",
    optional_marker: "",
    constructors: [],
    tuple: "tuple_expression",
  },
  type_constraints: ["typed_expression"],
  soft_keywords: [],
  literal_at,
  ellipsis_items: _ => [],
  capitalized_after: [],
  dotted_modules: false,
  foreign_kinds: [],
  fixed_names: [],
  contexts: [
    // Expressions, statements and full definitions.
    { before: "", after: "", prefix: "", suffix: "", select: Whole, },
    // Incomplete block forms: `if $C`, `while $C`, `for $X in $Y`,
    // `function $F(...)`, `struct $S`, `module $M`.
    {
      before: "",
      after: "",
      prefix: "",
      suffix: "\n  ...\nend",
      select: Whole,
    },
    // Incomplete `try`.
    {
      before: "try",
      after: "",
      prefix: "",
      suffix: "\n  ...\ncatch\n  ...\nend",
      select: Whole,
    },
  ],
}

///|
/// Whether a string literal has no unescaped `$` interpolation.
fn has_unescaped_dollar(bytes : BytesView) -> Bool {
  let mut i = 0
  while i < bytes.length() {
    if bytes[i] == b'\\' {
      i += 2
      continue
    }
    if bytes[i] == b'$' {
      return true
    }
    i += 1
  }
  false
}

///|
/// The content of `"..."` and `"""..."""` without interpolation.
fn string_content(kind : String, text : BytesView) -> (Int32, Int32)? {
  let length = text.length()
  match kind {
    "string_literal" if length >= 6 &&
      text.has_prefix(b"\"\"\"") &&
      text.has_suffix(b"\"\"\"") => {
      let inner = text[3:length - 3]
      if has_unescaped_dollar(inner) {
        None
      } else {
        Some((3, length - 3))
      }
    }
    "string_literal" if length >= 2 &&
      text[0] == b'"' &&
      text[length - 1] == b'"' => {
      let inner = text[1:length - 1]
      if has_unescaped_dollar(inner) {
        None
      } else {
        Some((1, length - 1))
      }
    }
    _ => None
  }
}

///|
fn canonical_text(kind : String, text : String) -> String {
  match kind {
    "integer_literal" | "float_literal" => @lint.canonical_number(text)
    _ => text
  }
}

///|
fn is_name_char(c : UInt16) -> Bool {
  c is ('a'..<='z' | 'A'..<='Z' | '0'..<='9' | '_' | 0x80..<=0xFFFF)
}

///|
/// Strings, comments, characters, command literals and identifiers in pattern text.
fn literal_at(text : String, start : Int32) -> @lint.Literal? {
  fn at(i : Int32) -> UInt16 {
    if i < text.length() {
      text[i]
    } else {
      0
    }
  }

  fn line_end() -> Int32 {
    match text.clamped_view(start~).find("\n") {
      Some(length) => start + length
      None => text.length()
    }
  }

  match text.clamped_view(start~) {
    ['"', '"', '"', ..] => {
      let end = triple_delim_end(text, start, "\"\"\"")
      Some(
        StringLiteral(
          end~,
          content_start=start + 3,
          content_end=if end - 3 >= start + 3 { end - 3 } else { end },
          simple=false,
        ),
      )
    }
    ['"', ..] => {
      let (end, closed) = string_end(text, start)
      Some(
        StringLiteral(
          end~,
          content_start=start + 1,
          content_end=if closed { end - 1 } else { end },
          simple=closed,
        ),
      )
    }
    ['`', '`', '`', ..] => Some(Opaque(triple_delim_end(text, start, "```")))
    ['`', ..] => Some(Opaque(backtick_end(text, start)))
    ['#', '=', ..] => Some(Opaque(block_comment_end(text, start)))
    ['#', ..] => Some(Opaque(line_end()))
    ['\'', ..] => {
      // Adjoint `x'` follows a value; `'a'` is a character literal.
      if start > 0 &&
        (
          is_name_char(at(start - 1)) ||
          at(start - 1) is (')' | ']' | '}' | '\'')
        ) {
        return None
      }
      character_end(text, start).map(end => Opaque(end))
    }
    [c, ..] if is_name_char(c.to_int().to_uint16()) => {
      let mut end = start + 1
      while end < text.length() && is_name_char(text[end]) {
        end += 1
      }
      // `push!` has `!` as part of the identifier.
      while end < text.length() && text[end] == '!' {
        end += 1
      }
      // Prefixed strings/commands like `raw"..."`, `r"..."`, `b"..."`.
      match text.clamped_view(start=end) {
        ['"', '"', '"', ..] =>
          Some(Opaque(triple_delim_end(text, end, "\"\"\"")))
        ['"', ..] => Some(Opaque(string_end(text, end).0))
        ['`', '`', '`', ..] => Some(Opaque(triple_delim_end(text, end, "```")))
        ['`', ..] => Some(Opaque(backtick_end(text, end)))
        _ => Some(Opaque(end))
      }
    }
    _ => None
  }
}

///|
fn string_end(text : String, start : Int32) -> (Int32, Bool) {
  let mut i = start + 1
  while i < text.length() {
    match text[i] {
      '\\' => i += 2
      '"' => return (i + 1, true)
      _ => i += 1
    }
  }
  (text.length(), false)
}

///|
fn triple_delim_end(text : String, start : Int32, delim : String) -> Int32 {
  let mut i = start + 3
  while i < text.length() {
    if text[i] == '\\' {
      i += 2
      continue
    }
    if text.clamped_view(start=i).has_prefix(delim) {
      return i + 3
    }
    i += 1
  }
  text.length()
}

///|
fn backtick_end(text : String, start : Int32) -> Int32 {
  let mut i = start + 1
  while i < text.length() {
    match text[i] {
      '\\' => i += 2
      '`' => return i + 1
      _ => i += 1
    }
  }
  text.length()
}

///|
fn block_comment_end(text : String, start : Int32) -> Int32 {
  let mut depth = 0
  let mut i = start
  while i < text.length() {
    let next = text.clamped_view(start=i, end=i + 2)
    if next == "#=" {
      depth += 1
      i += 2
    } else if next == "=#" {
      depth -= 1
      i += 2
      if depth == 0 {
        return i
      }
    } else {
      i += 1
    }
  }
  text.length()
}

///|
fn character_end(text : String, start : Int32) -> Int32? {
  let mut i = start + 1
  if i < text.length() && text[i] == '\\' {
    i += 1
  }
  i += 1
  while i < text.length() && i < start + 12 && text[i] != '\n' {
    if text[i] == '\'' {
      return Some(i + 1)
    }
    i += 1
  }
  None
}
