///|
/// Scala, as seen by the linter.
pub let scala : @lint.Language = {
  name: "scala",
  aliases: [],
  grammars: [
    ("scala", @tree_sitter_scala.language),
    ("sc", @tree_sitter_scala.language),
  ],
  pattern_grammar: @tree_sitter_scala.language,
  wrappers: ["compilation_unit"],
  parentheses: ["parenthesized_expression"],
  separators: [",", ";"],
  token_prefixes: Map([]),
  atoms: [
    "boolean_literal", "character_literal", "floating_point_literal", "integer_literal",
    "null_literal", "unit",
  ],
  renamed_kinds: { "function_declaration": "function_definition" },
  kind_classes: {
    "type_identifier": "identifier",
    "operator_identifier": "identifier",
  },
  string_content,
  canonical_text,
  optional_children: {
    "function_definition": [
      "annotation", "modifiers", "type_parameters", ":", "=", "end_marker",
    ],
    "val_definition": ["annotation", "modifiers", ":", "end_marker"],
    "var_definition": ["annotation", "modifiers", ":", "end_marker"],
    "val_declaration": ["annotation", "modifiers"],
    "var_declaration": ["annotation", "modifiers"],
    "class_definition": [
      "annotation", "modifiers", "access_modifier", "case", "type_parameters", "class_parameters",
      "extends_clause", "derives_clause", "template_body", "end_marker",
    ],
    "trait_definition": [
      "annotation", "modifiers", "access_modifier", "type_parameters", "class_parameters",
      "extends_clause", "derives_clause", "template_body", "end_marker",
    ],
    "object_definition": [
      "annotation", "modifiers", "case", "extends_clause", "derives_clause", "template_body",
      "end_marker",
    ],
    "enum_definition": [
      "annotation", "modifiers", "access_modifier", "type_parameters", "class_parameters",
      "extends_clause", "derives_clause", "enum_body", "end_marker",
    ],
    "if_expression": ["inline_modifier", "else", "end_marker"],
    "try_expression": ["catch_clause", "finally_clause", "end_marker"],
    "case_clause": ["guard"],
    "match_expression": ["inline_modifier", "end_marker"],
    "while_expression": ["end_marker"],
    "for_expression": ["end_marker"],
    "parameter": ["annotation", "modifiers", "="],
    "class_parameter": ["annotation", "modifiers", "="],
  },
  optional_fields: {
    "function_definition": ["return_type", "body"],
    "val_definition": ["type"],
    "var_definition": ["type"],
    "if_expression": ["alternative"],
    "parameter": ["default_value"],
    "class_parameter": ["default_value"],
  },
  nonempty_ellipsis: [],
  unordered_children: {
    "case_block": "case_clause",
    "indented_cases": "case_clause",
  },
  sequences: [
    "compilation_unit", "block", "indented_block", "template_body", "with_template_body",
    "enum_body", "early_defs", "refinement",
  ],
  calls: {
    calls: { "arguments": 1 },
    labeled_arguments: ["assignment_expression"],
    label: "identifier",
    optional_marker: "",
    constructors: [],
    tuple: "tuple_expression",
  },
  type_constraints: ["ascription_expression", "typed_pattern"],
  soft_keywords: [],
  literal_at,
  ellipsis_items: _ => [],
  capitalized_after: [],
  dotted_modules: false,
  foreign_kinds: [],
  fixed_names: [],
  contexts: [
    // Statements and expressions.
    {
      before: "",
      after: "",
      prefix: "def zz_() = {\n",
      suffix: "\n}",
      select: Body("function_definition"),
    },
    // Top-level definitions and imports.
    { before: "", after: "", prefix: "", suffix: "", select: Whole, },
    // Incomplete control flow: `if ($C)`, `while ($C)`, `for (...)`.
    {
      before: "",
      after: "",
      prefix: "def zz_() = {\n",
      suffix: " { ... }\n}",
      select: Body("function_definition"),
    },
    // Incomplete definitions: `class $C`, `object $O`, `trait $T`.
    { before: "", after: "", prefix: "", suffix: " {}", select: Whole, },
    // `case $P => $E`
    {
      before: "case",
      after: "",
      prefix: "def zz_() = _ match {\n",
      suffix: "\n}",
      select: Kind("case_clause"),
    },
  ],
}

///|
/// The content of `"..."` and `"""..."""`.
fn string_content(kind : String, text : BytesView) -> (Int32, Int32)? {
  let length = text.length()
  match kind {
    "string" if length >= 6 &&
      text.has_prefix(b"\"\"\"") &&
      text.has_suffix(b"\"\"\"") => Some((3, length - 3))
    "string" if length >= 2 && text[0] == b'"' && text[length - 1] == b'"' =>
      Some((1, length - 1))
    _ => None
  }
}

///|
fn canonical_text(kind : String, text : String) -> String {
  match kind {
    "integer_literal" | "floating_point_literal" => @lint.canonical_number(text)
    _ => text
  }
}

///|
fn is_name_char(c : UInt16) -> Bool {
  c is ('a'..<='z' | 'A'..<='Z' | '0'..<='9' | '_' | 0x80..<=0xFFFF)
}

///|
/// Strings, comments, characters, backtick identifiers and words in pattern text.
fn literal_at(text : String, start : Int32) -> @lint.Literal? {
  fn line_end() -> Int32 {
    match text.clamped_view(start~).find("\n") {
      Some(length) => start + length
      None => text.length()
    }
  }

  match text.clamped_view(start~) {
    ['"', '"', '"', ..] => {
      let end = triple_string_end(text, start)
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
    ['/', '/', ..] => Some(Opaque(line_end()))
    ['/', '*', ..] => Some(Opaque(block_comment_end(text, start)))
    ['`', .. rest] =>
      Some(
        Opaque(
          match rest.find("`") {
            Some(length) => start + length + 2
            None => text.length()
          },
        ),
      )
    ['\'', ..] => character_end(text, start).map(end => Opaque(end))
    [c, ..] if is_name_char(c.to_int().to_uint16()) => {
      let mut end = start + 1
      while end < text.length() && is_name_char(text[end]) {
        end += 1
      }
      // Interpolated strings like `s"..."`, `raw"""..."""`.
      match text.clamped_view(start=end) {
        ['"', '"', '"', ..] => Some(Opaque(triple_string_end(text, end)))
        ['"', ..] => Some(Opaque(string_end(text, end).0))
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
fn triple_string_end(text : String, start : Int32) -> Int32 {
  let mut i = start + 3
  while i < text.length() {
    if text.clamped_view(start=i).has_prefix("\"\"\"") {
      i += 3
      while i < text.length() && text[i] == '"' {
        i += 1
      }
      return i
    }
    i += 1
  }
  text.length()
}

///|
fn block_comment_end(text : String, start : Int32) -> Int32 {
  let mut depth = 0
  let mut i = start
  while i < text.length() {
    let next = text.clamped_view(start=i, end=i + 2)
    if next == "/*" {
      depth += 1
      i += 2
    } else if next == "*/" {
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
  while i < text.length() && i < start + 10 && text[i] != '\n' {
    if text[i] == '\'' {
      return Some(i + 1)
    }
    i += 1
  }
  None
}
