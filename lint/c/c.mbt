///|
/// C, as seen by the linter.
pub let c : @lint.Language = {
  name: "c",
  aliases: [],
  grammars: [("c", @tree_sitter_c.language), ("h", @tree_sitter_c.language)],
  pattern_grammar: @tree_sitter_c.language,
  wrappers: ["translation_unit", "expression_statement"],
  parentheses: [
    "parenthesized_expression", "parenthesized_declarator", "abstract_parenthesized_declarator",
  ],
  separators: [",", ";", "\n"],
  token_prefixes: Map([]),
  atoms: ["char_literal"],
  renamed_kinds: Map([]),
  kind_classes: {
    "field_identifier": "identifier",
    "type_identifier": "identifier",
    "statement_identifier": "identifier",
  },
  string_content,
  canonical_text,
  optional_children: {
    "if_statement": ["else_clause"],
    "function_definition": [
      "storage_class_specifier", "type_qualifier", "attribute_specifier", "attribute_declaration",
      "compound_statement",
    ],
    "declaration": [
      "storage_class_specifier", "type_qualifier", "attribute_specifier", "attribute_declaration",
    ],
    "field_declaration": [
      "type_qualifier", "attribute_specifier", "attribute_declaration", "bitfield_clause",
    ],
    "parameter_declaration": ["type_qualifier", "storage_class_specifier"],
    "struct_specifier": ["attribute_specifier"],
    "union_specifier": ["attribute_specifier"],
    "enum_specifier": ["attribute_specifier"],
  },
  optional_fields: Map([]),
  nonempty_ellipsis: [],
  unordered_children: { "compound_statement": "case_statement" },
  sequences: ["translation_unit", "compound_statement", "case_statement"],
  calls: {
    calls: Map([]),
    labeled_arguments: [],
    label: "",
    optional_marker: "",
    constructors: [],
    tuple: "",
  },
  type_constraints: [],
  soft_keywords: [],
  literal_at,
  ellipsis_items,
  capitalized_after: [],
  dotted_modules: false,
  foreign_kinds: [],
  fixed_names: [],
  contexts: [
    // Statements and blocks: `free($X);`, `if ($C) { ... }`.
    {
      before: "",
      after: "",
      prefix: "void _() {\n",
      suffix: "\n}",
      select: Body("function_definition"),
    },
    // Incomplete control-flow headers: `if ($C)`, `while ($C)`, `for (...)`, `switch ($X)`.
    {
      before: "if",
      after: "",
      prefix: "void _() {\n",
      suffix: " { ... }\n}",
      select: Body("function_definition"),
    },
    {
      before: "while",
      after: "",
      prefix: "void _() {\n",
      suffix: " { ... }\n}",
      select: Body("function_definition"),
    },
    {
      before: "for",
      after: "",
      prefix: "void _() {\n",
      suffix: " { ... }\n}",
      select: Body("function_definition"),
    },
    {
      before: "switch",
      after: "",
      prefix: "void _() {\n",
      suffix: " { ... }\n}",
      select: Body("function_definition"),
    },
    // Expressions and statements without trailing `;`: `gets($X)`, `$X == $X`.
    {
      before: "",
      after: "",
      prefix: "void _() {\n",
      suffix: ";\n}",
      select: Body("function_definition"),
    },
    // Top-level definitions and declarations.
    { before: "", after: "", prefix: "", suffix: "", select: Whole, },
    // Incomplete headers inside a block: `if ($C)`, `while ($C)`, `for (...)`.
    {
      before: "",
      after: "",
      prefix: "void _() {\n",
      suffix: " { ... }\n}",
      select: Body("function_definition"),
    },
    // Top-level incomplete function header: `int $F(...)`.
    { before: "", after: "", prefix: "", suffix: " { ... }", select: Whole, },
    // Case statement: `case $V: ...`.
    {
      before: "",
      after: "",
      prefix: "void _() {\nswitch (_) {\n",
      suffix: "\n}\n}",
      select: Kind("case_statement"),
    },
  ],
}

///|
/// The content of `"..."` string literals (excluding prefixed wide/UTF strings).
fn string_content(kind : String, text : BytesView) -> (Int32, Int32)? {
  let length = text.length()
  match kind {
    "string_literal" if length >= 2 &&
      text[0] == b'"' &&
      text[length - 1] == b'"' => Some((1, length - 1))
    _ => None
  }
}

///|
fn canonical_text(kind : String, text : String) -> String {
  match kind {
    "number_literal" => @lint.canonical_number(text)
    _ => text
  }
}

///|
fn is_name_char(c : UInt16) -> Bool {
  c is ('a'..<='z' | 'A'..<='Z' | '0'..<='9' | '_' | 0x80..<=0xFFFF)
}

///|
/// Strings, comments, character literals and identifiers in pattern text.
fn literal_at(text : String, start : Int32) -> @lint.Literal? {
  fn line_end() -> Int32 {
    match text.clamped_view(start~).find("\n") {
      Some(length) => start + length
      None => text.length()
    }
  }

  match text.clamped_view(start~) {
    ['"', ..] => {
      let (end, closed) = quoted_end(text, start, '"')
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
    ['/', '*', .. rest] =>
      Some(
        Opaque(
          match rest.find("*/") {
            Some(length) => start + length + 4
            None => text.length()
          },
        ),
      )
    ['\'', ..] => {
      let (end, _) = quoted_end(text, start, '\'')
      Some(Opaque(end))
    }
    [c, ..] if is_name_char(c.to_int().to_uint16()) => {
      let mut end = start + 1
      while end < text.length() && is_name_char(text[end]) {
        end += 1
      }
      let word = text.clamped_view(start~, end~)
      match text.clamped_view(start=end) {
        ['"', ..] if word is ("L" | "u" | "U" | "u8") =>
          Some(Opaque(quoted_end(text, end, '"').0))
        ['\'', ..] if word is ("L" | "u" | "U" | "u8") =>
          Some(Opaque(quoted_end(text, end, '\'').0))
        _ => Some(Opaque(end))
      }
    }
    _ => None
  }
}

///|
fn quoted_end(text : String, start : Int32, quote : UInt16) -> (Int32, Bool) {
  let mut i = start + 1
  while i < text.length() {
    let c = text[i]
    if c == '\\' {
      i += 2
    } else if c == quote {
      return (i + 1, true)
    } else {
      i += 1
    }
  }
  (text.length(), false)
}

///|
priv enum Items {
  Statements
  Fields
  Exprs
}

///|
/// The `...` among statements and struct/union fields.
fn ellipsis_items(text : String) -> Array[@lint.EllipsisItem] {
  let result = []
  let around : Array[(Items, Items)] = []
  let mut inside = Statements
  let mut next = Statements
  let mut starts = true
  let mut i = 0
  while i < text.length() {
    if literal_at(text, i) is Some(Opaque(end) | StringLiteral(end~, ..)) &&
      end > i {
      let word = text.clamped_view(start=i, end~)
      if word.has_prefix("//") || word.has_prefix("/*") {
        i = end
        continue
      }
      match word {
        "struct" | "union" => next = Fields
        "enum" => next = Exprs
        "if" | "else" | "while" | "for" | "do" | "switch" => next = Statements
        _ => ()
      }
      starts = false
      i = end
      continue
    }
    match text[i] {
      '=' => {
        // `int a[] = { 1, ... };` is an initializer list, not statements.
        next = Exprs
        starts = false
      }
      '{' => {
        around.push((inside, Statements))
        inside = next
        next = Statements
        starts = true
      }
      '(' | '[' => {
        around.push((inside, next))
        inside = Exprs
        next = Statements
        starts = false
      }
      '}' | ')' | ']' => {
        let (outer, following) = around
          .pop()
          .unwrap_or((Statements, Statements))
        inside = outer
        next = following
        starts = false
      }
      ';' | '\n' | ':' => starts = true
      ' ' | '\t' | '\r' => ()
      _ =>
        if text.clamped_view(start=i).has_prefix("...") {
          let after = text.clamped_view(start=i + 3).trim_start(chars=" \t\r")
          let form = match inside {
            Statements =>
              if after is ([] | ['\n' | '}' | '/', ..]) {
                Some(("", ";"))
              } else {
                None
              }
            Fields =>
              if after is [';', ..] {
                Some(("", " _"))
              } else if after is ([] | ['\n' | '}' | '/', ..]) {
                Some(("", " _;"))
              } else {
                None
              }
            Exprs => None
          }
          if starts && form is Some((before, after)) {
            result.push(@lint.EllipsisItem::{ offset: i, before, after, })
          }
          starts = false
          i += 3
          continue
        } else {
          starts = false
        }
    }
    i += 1
  }
  result
}
