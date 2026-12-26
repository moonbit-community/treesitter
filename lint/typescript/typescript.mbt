///|
/// TypeScript (including TSX), as seen by the linter.
pub let typescript : @lint.Language = {
  name: "typescript",
  aliases: ["ts", "tsx"],
  grammars: [
    ("ts", @tree_sitter_typescript.language_typescript),
    ("mts", @tree_sitter_typescript.language_typescript),
    ("cts", @tree_sitter_typescript.language_typescript),
    ("tsx", @tree_sitter_typescript.language_tsx),
  ],
  pattern_grammar: @tree_sitter_typescript.language_tsx,
  wrappers: ["program", "expression_statement"],
  parentheses: ["parenthesized_expression", "parenthesized_type"],
  separators: [",", ";"],
  token_prefixes: Map([]),
  atoms: ["regex"],
  renamed_kinds: {
    "function_expression": "function_declaration",
    "generator_function": "generator_function_declaration",
    "class": "class_declaration",
  },
  kind_classes: {
    "property_identifier": "identifier",
    "shorthand_property_identifier": "identifier",
    "shorthand_property_identifier_pattern": "identifier",
    "statement_identifier": "identifier",
    "type_identifier": "identifier",
    "template_string": "string",
  },
  string_content,
  canonical_text,
  optional_children: {
    "if_statement": ["else_clause"],
    "try_statement": ["catch_clause", "finally_clause"],
    "call_expression": ["type_arguments"],
    "new_expression": ["type_arguments"],
    "function_declaration": [
      "async", "type_parameters", "type_annotation", "asserts_annotation", "type_predicate_annotation",
      "statement_block",
    ],
    "generator_function_declaration": [
      "async", "type_parameters", "type_annotation", "statement_block",
    ],
    "arrow_function": [
      "async", "type_parameters", "type_annotation", "asserts_annotation", "type_predicate_annotation",
    ],
    "method_definition": [
      "accessibility_modifier", "override_modifier", "async", "static", "readonly",
      "get", "set", "decorator", "type_parameters", "type_annotation", "asserts_annotation",
      "type_predicate_annotation",
    ],
    "class_declaration": ["decorator", "type_parameters", "class_heritage"],
    "interface_declaration": ["type_parameters", "extends_type_clause"],
    "type_alias_declaration": ["type_parameters"],
    "variable_declarator": ["type_annotation"],
    "required_parameter": [
      "decorator", "accessibility_modifier", "override_modifier", "readonly", "type_annotation",
    ],
    "optional_parameter": [
      "decorator", "accessibility_modifier", "override_modifier", "readonly", "type_annotation",
    ],
    "public_field_definition": [
      "decorator", "accessibility_modifier", "override_modifier", "static", "readonly",
      "type_annotation",
    ],
    "for_in_statement": ["await"],
    "jsx_opening_element": ["type_arguments"],
    "jsx_self_closing_element": ["type_arguments"],
  },
  optional_fields: Map([]),
  nonempty_ellipsis: [],
  unordered_children: { "switch_body": "switch_case" },
  sequences: ["program", "statement_block"],
  calls: {
    calls: Map([]),
    labeled_arguments: [],
    label: "",
    optional_marker: "",
    constructors: [],
    tuple: "",
  },
  type_constraints: [
    "as_expression", "satisfies_expression", "non_null_expression",
  ],
  soft_keywords: [],
  literal_at,
  ellipsis_items,
  capitalized_after: [],
  dotted_modules: false,
  foreign_kinds: [],
  fixed_names: [],
  contexts: [
    // Statements, expressions, `return`, `await`, and statement sequences.
    {
      before: "",
      after: "",
      prefix: "async function _() {\n",
      suffix: "\n}",
      select: Body("function_declaration"),
    },
    // Top-level imports, exports, interfaces, type aliases, enums.
    { before: "", after: "", prefix: "", suffix: "", select: Whole, },
    // Header-only `switch ($X)`.
    {
      before: "switch",
      after: "",
      prefix: "async function _() {\n",
      suffix: " {}\n}",
      select: Body("function_declaration"),
    },
    // Expressions that cannot start a statement without parentheses.
    {
      before: "",
      after: "",
      prefix: "async function _() {\n(\n",
      suffix: "\n);\n}",
      select: Body("function_declaration"),
    },
    // Header-only blocks: `if ($C)`, `while ($C)`, `function $F(...)`.
    {
      before: "",
      after: "",
      prefix: "async function _() {\n",
      suffix: " { ... }\n}",
      select: Body("function_declaration"),
    },
    // Class methods and fields.
    {
      before: "",
      after: "",
      prefix: "class _ {\n",
      suffix: "\n}",
      select: Body("class_declaration"),
    },
    // `case $V: ...`
    {
      before: "case",
      after: "",
      prefix: "switch (_) {\n",
      suffix: "\n}",
      select: Kind("switch_case"),
    },
  ],
}

///|
/// The content of `"..."`, `'...'`, and uninterpolated `` `...` `` strings.
fn string_content(kind : String, text : BytesView) -> (Int32, Int32)? {
  let length = text.length()
  match kind {
    "string" if length >= 2 &&
      (
        (text[0] == b'"' && text[length - 1] == b'"') ||
        (text[0] == b'\'' && text[length - 1] == b'\'')
      ) => Some((1, length - 1))
    "template_string" if length >= 2 &&
      text[0] == b'`' &&
      text[length - 1] == b'`' &&
      text.find(b"${") is None => Some((1, length - 1))
    _ => None
  }
}

///|
fn canonical_text(kind : String, text : String) -> String {
  match kind {
    "number" => @lint.canonical_number(text)
    _ => text
  }
}

///|
fn is_ident_char(c : UInt16) -> Bool {
  c is ('a'..<='z' | 'A'..<='Z' | '0'..<='9' | '_' | 0x80..<=0xFFFF)
}

///|
fn is_ts_ident_start(c : UInt16) -> Bool {
  c is ('a'..<='z' | 'A'..<='Z' | '_' | '$' | 0x80..<=0xFFFF)
}

///|
/// Strings, template literals, comments, spread operators, and non-metavariable
/// identifiers in pattern text.
fn literal_at(text : String, start : Int32) -> @lint.Literal? {
  fn line_end() -> Int32 {
    match text.clamped_view(start~).find("\n") {
      Some(length) => start + length
      None => text.length()
    }
  }

  let c = text[start]
  if c is ('"' | '\'') {
    let (end, closed) = quoted_end(text, start, c)
    return Some(
      StringLiteral(
        end~,
        content_start=start + 1,
        content_end=if closed { end - 1 } else { end },
        simple=closed,
      ),
    )
  }
  if c == '`' {
    let (end, simple) = template_end(text, start)
    return Some(
      StringLiteral(
        end~,
        content_start=start + 1,
        content_end=if end - 1 > start { end - 1 } else { end },
        simple~,
      ),
    )
  }
  match text.clamped_view(start~) {
    ['/', '/', ..] => return Some(Opaque(line_end()))
    ['/', '*', .. rest] =>
      return Some(
        Opaque(
          match rest.find("*/") {
            Some(length) => start + length + 4
            None => text.length()
          },
        ),
      )
    _ => ()
  }
  if c == '.' &&
    text.clamped_view(start~, end=start + 3) == "..." &&
    start + 3 < text.length() &&
    is_ts_ident_start(text[start + 3]) {
    return Some(Opaque(start + 3))
  }
  if c == '$' && start + 1 < text.length() && text[start + 1] is ('a'..<='z') {
    let mut end = start + 2
    while end < text.length() && (is_ident_char(text[end]) || text[end] == '$') {
      end += 1
    }
    return Some(Opaque(end))
  }
  if is_ident_char(c) {
    let mut end = start + 1
    while end < text.length() && is_ident_char(text[end]) {
      end += 1
    }
    return Some(Opaque(end))
  }
  None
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
fn template_end(text : String, start : Int32) -> (Int32, Bool) {
  let mut simple = true
  let mut i = start + 1
  while i < text.length() {
    match text.clamped_view(start=i) {
      ['$', '{', ..] => {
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
      ['`', ..] => return (i + 1, simple)
      _ => i += 1
    }
  }
  (text.length(), false)
}

///|
priv enum Items {
  Names
  ClassMembers
  InterfaceMembers
}

///|
/// The `...` inside `class` and `interface` bodies.
fn ellipsis_items(text : String) -> Array[@lint.EllipsisItem] {
  let result = []
  let around : Array[(Items, Items)] = []
  let mut inside = Names
  let mut next = Names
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
        "class" => next = ClassMembers
        "interface" => next = InterfaceMembers
        "if"
        | "else"
        | "while"
        | "for"
        | "do"
        | "try"
        | "catch"
        | "finally"
        | "function"
        | "switch" => next = Names
        _ => ()
      }
      starts = false
      i = end
      continue
    }
    match text[i] {
      '{' => {
        around.push((inside, Names))
        inside = next
        next = Names
        starts = true
      }
      '(' | '[' => {
        around.push((inside, next))
        inside = Names
        next = Names
        starts = false
      }
      '}' | ')' | ']' => {
        let (outer, following) = around.pop().unwrap_or((Names, Names))
        inside = outer
        next = following
        starts = false
      }
      ';' | '\n' => starts = true
      ' ' | '\t' | '\r' => ()
      _ =>
        if text.clamped_view(start=i).has_prefix("...") {
          let after = text.clamped_view(start=i + 3).trim_start(chars=" \t\r")
          let form = match inside {
            Names => None
            ClassMembers => Some(("", "() {}"))
            InterfaceMembers => Some(("", ": any;"))
          }
          if starts &&
            after is ([] | ['\n' | ';' | '}' | '/', ..]) &&
            form is Some((before, after)) {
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
