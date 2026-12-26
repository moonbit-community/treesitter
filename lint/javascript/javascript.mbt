///|
/// JavaScript (including JSX), as seen by the linter.
pub let javascript : @lint.Language = {
  name: "javascript",
  aliases: ["js", "jsx"],
  grammars: [
    ("js", @tree_sitter_javascript.language),
    ("mjs", @tree_sitter_javascript.language),
    ("cjs", @tree_sitter_javascript.language),
    ("jsx", @tree_sitter_javascript.language),
  ],
  pattern_grammar: @tree_sitter_javascript.language,
  wrappers: ["program", "expression_statement"],
  parentheses: ["parenthesized_expression"],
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
    "template_string": "string",
  },
  string_content,
  canonical_text,
  optional_children: {
    "if_statement": ["else_clause"],
    "try_statement": ["catch_clause", "finally_clause"],
    "function_declaration": ["async", "statement_block"],
    "generator_function_declaration": ["async", "statement_block"],
    "arrow_function": ["async"],
    "method_definition": ["async", "static", "get", "set", "decorator"],
    "class_declaration": ["decorator", "class_heritage"],
    "field_definition": ["decorator", "static"],
    "for_in_statement": ["await"],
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
  type_constraints: [],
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
    // Top-level imports, exports, and whole-file patterns.
    { before: "", after: "", prefix: "", suffix: "", select: Whole, },
    // Expressions that cannot start a statement without parentheses:
    // `{ a: $X }`, `function() { ... }`, `class { ... }`.
    {
      before: "",
      after: "",
      prefix: "async function _() {\n(\n",
      suffix: "\n);\n}",
      select: Body("function_declaration"),
    },
    // Header-only `switch ($X)`.
    {
      before: "switch",
      after: "",
      prefix: "async function _() {\n",
      suffix: " {}\n}",
      select: Body("function_declaration"),
    },
    // Header-only blocks: `if ($C)`, `while ($C)`, `function $F(...)`, `for (...)`.
    {
      before: "",
      after: "",
      prefix: "async function _() {\n",
      suffix: " { ... }\n}",
      select: Body("function_declaration"),
    },
    // Class methods and fields: `foo($X) { ... }`.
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
fn is_js_ident_start(c : UInt16) -> Bool {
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
  // Spread/rest `...expr` or `...$X` is syntax, not an ellipsis wildcard.
  if c == '.' &&
    text.clamped_view(start~, end=start + 3) == "..." &&
    start + 3 < text.length() &&
    is_js_ident_start(text[start + 3]) {
    return Some(Opaque(start + 3))
  }
  // Lowercase `$foo` identifiers (e.g. `$scope`, `$emit`) are literal JS names,
  // while `$X`, `$_`, `$FOO_1`, `$...ARGS` are left for metavariable lexing.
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
/// The end of a `'...'` or `"..."` string starting at `start`, and whether it
/// is closed.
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
/// The end of a template literal `` `...` `` starting at `start`, and whether
/// it has no `${...}` interpolation.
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
}

///|
/// The `...` inside `class` bodies.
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
