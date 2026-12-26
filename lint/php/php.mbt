///|
/// PHP, as seen by the linter.
pub let php : @lint.Language = {
  name: "php",
  aliases: [],
  grammars: [("php", @tree_sitter_php.language_php)],
  pattern_grammar: @tree_sitter_php.language_php_only,
  wrappers: ["program", "expression_statement", "argument"],
  parentheses: ["parenthesized_expression"],
  separators: [",", ";"],
  token_prefixes: Map([]),
  atoms: [],
  renamed_kinds: Map([]),
  kind_classes: { "encapsed_string": "string" },
  string_content,
  canonical_text,
  optional_children: {
    "if_statement": ["else_if_clause", "else_clause"],
    "try_statement": ["catch_clause", "finally_clause"],
    "function_definition": ["attribute_list", "reference_modifier", ":"],
    "method_declaration": [
      "attribute_list", "visibility_modifier", "static_modifier", "abstract_modifier",
      "final_modifier", "readonly_modifier", "reference_modifier", ":",
    ],
    "class_declaration": [
      "attribute_list", "abstract_modifier", "final_modifier", "readonly_modifier",
      "base_clause", "class_interface_clause",
    ],
    "simple_parameter": ["attribute_list", "reference_modifier", "="],
  },
  optional_fields: {
    "function_definition": ["return_type"],
    "method_declaration": ["return_type", "body"],
    "anonymous_function": [
      "return_type", "static_modifier", "reference_modifier", "attributes",
    ],
    "arrow_function": [
      "return_type", "static_modifier", "reference_modifier", "attributes",
    ],
    "simple_parameter": ["type", "default_value"],
  },
  nonempty_ellipsis: [],
  unordered_children: {
    "switch_block": "case_statement",
    "match_block": "match_conditional_expression",
  },
  sequences: ["program", "compound_statement", "colon_block"],
  calls: {
    // The opening `(` precedes the arguments.
    calls: { "arguments": 1 },
    labeled_arguments: ["argument"],
    label: "name",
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
    // Statements, declarations, and `<?php ...` files.
    { before: "", after: "", prefix: "", suffix: "", select: Whole, },
    // Expressions and statements written without a trailing semicolon.
    { before: "", after: "", prefix: "", suffix: ";", select: Whole, },
    // Header-only `switch ($X)`.
    { before: "switch", after: "", prefix: "", suffix: " {}", select: Whole, },
    // Header-only blocks: `if ($C)`, `while ($C)`, `function $F(...)`, `class $C`.
    { before: "", after: "", prefix: "", suffix: " { ... }", select: Whole, },
    // Class methods: `public function $F(...) { ... }`.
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
      select: Kind("case_statement"),
    },
  ],
}

///|
let superglobals : ReadOnlyArray[String] = [
  "$_GET", "$_POST", "$_REQUEST", "$_SERVER", "$_COOKIE", "$_FILES", "$_SESSION",
  "$_ENV", "$GLOBALS",
]

///|
/// The content of `'...'` and uninterpolated `"..."` strings.
fn string_content(kind : String, text : BytesView) -> (Int32, Int32)? {
  let length = text.length()
  if length < 2 {
    return None
  }
  match kind {
    "string" if (text[0] == b'\'' && text[length - 1] == b'\'') ||
      (text[0] == b'"' && text[length - 1] == b'"') => Some((1, length - 1))
    "encapsed_string" if text[0] == b'"' &&
      text[length - 1] == b'"' &&
      text.find(b"$") is None => Some((1, length - 1))
    _ => None
  }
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
/// Strings, comments, PHP superglobals, lowercase PHP variables, and bare
/// identifiers in pattern text. `$X`, `$_`, `$FOO_1`, `$...ARGS`, and `$$X`
/// are left for metavariable lexing.
fn literal_at(text : String, start : Int32) -> @lint.Literal? {
  fn line_end() -> Int32 {
    match text.clamped_view(start~).find("\n") {
      Some(length) => start + length
      None => text.length()
    }
  }

  let c = text[start]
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
  if c == '"' {
    let (end, simple) = double_string_end(text, start)
    let content_end = if end - 1 > start { end - 1 } else { end }
    let content = text.clamped_view(start=start + 1, end=content_end)
    let is_meta_string = content.length() > 1 &&
      content[0] == '$' &&
      content[1] is ('A'..<='Z' | '_') &&
      content
      .clamped_view(start=2)
      .iter()
      .all(ch => ch is ('A'..<='Z' | '0'..<='9' | '_'))
    return Some(
      StringLiteral(
        end~,
        content_start=start + 1,
        content_end~,
        simple=simple ||
          (end > start + 1 && text[end - 1] == '"' && is_meta_string),
      ),
    )
  }
  match text.clamped_view(start~) {
    ['/', '/', ..] => return Some(Opaque(line_end()))
    ['#', '[', ..] => ()
    ['#', ..] => return Some(Opaque(line_end()))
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
  if c == '$' && start + 1 < text.length() {
    let next = text[start + 1]
    if next is ('a'..<='z') {
      let mut end = start + 2
      while end < text.length() && is_ident_char(text[end]) {
        end += 1
      }
      return Some(Opaque(end))
    }
    if next is ('A'..<='Z' | '_') {
      let mut end = start + 2
      while end < text.length() && is_ident_char(text[end]) {
        end += 1
      }
      let word = text.clamped_view(start~, end~).to_owned()
      if superglobals.contains(word) {
        return Some(Opaque(end))
      }
    }
    return None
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
    match text[i] {
      '\\' => i += 2
      '$' => {
        simple = false
        i += 1
      }
      '"' => return (i + 1, simple)
      _ => i += 1
    }
  }
  (text.length(), false)
}

///|
priv enum Items {
  Names
  Params
  ClassMembers
}

///|
/// The `...` inside PHP parameter lists (`function $F(...)`), class bodies
/// (`class $C { ... }`), and statement positions without trailing `;`.
fn ellipsis_items(text : String) -> Array[@lint.EllipsisItem] {
  let result = []
  let around : Array[(Items, Items)] = []
  let mut inside = Names
  let mut next_brace = Names
  let mut next_paren = Names
  let mut starts = true
  let mut i = 0
  while i < text.length() {
    if literal_at(text, i) is Some(Opaque(end) | StringLiteral(end~, ..)) &&
      end > i {
      let word = text.clamped_view(start=i, end~)
      if word.has_prefix("//") ||
        word.has_prefix("/*") ||
        (word.has_prefix("#") && !word.has_prefix("#[")) {
        i = end
        continue
      }
      match word {
        "class" | "trait" => {
          next_brace = ClassMembers
          next_paren = Names
        }
        "function" | "fn" => {
          next_brace = Names
          next_paren = Params
        }
        "if"
        | "else"
        | "elseif"
        | "while"
        | "for"
        | "foreach"
        | "do"
        | "try"
        | "catch"
        | "finally"
        | "switch"
        | "match" => {
          next_brace = Names
          next_paren = Names
        }
        _ => ()
      }
      starts = false
      i = end
      continue
    }
    match text[i] {
      '{' => {
        around.push((inside, Names))
        inside = next_brace
        next_brace = Names
        next_paren = Names
        starts = true
      }
      '(' => {
        around.push((inside, next_brace))
        inside = next_paren
        next_brace = Names
        next_paren = Names
        starts = false
      }
      '[' => {
        around.push((inside, next_brace))
        inside = Names
        next_brace = Names
        next_paren = Names
        starts = false
      }
      '}' | ')' | ']' => {
        let (outer, following) = around.pop().unwrap_or((Names, Names))
        inside = outer
        next_brace = following
        next_paren = Names
        starts = false
      }
      ';' | '\n' => starts = true
      ' ' | '\t' | '\r' => ()
      _ =>
        if text.clamped_view(start=i).has_prefix("...") {
          let after = text.clamped_view(start=i + 3).trim_start(chars=" \t\r")
          match inside {
            Params =>
              if after is ([] | [',' | ')' | '\n' | '/', ..]) {
                result.push(@lint.EllipsisItem::{
                  offset: i,
                  before: "",
                  after: " $_a",
                })
              }
            ClassMembers =>
              if starts && after is ([] | ['\n' | ';' | '}' | '/', ..]) {
                result.push({ offset: i, before: "", after: " $_a;", })
              }
            Names =>
              if starts &&
                around.iter().all(p => p.0 is Names) &&
                after is ['\n' | '}' | '/', ..] {
                result.push({ offset: i, before: "", after: ";", })
              }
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
