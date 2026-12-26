///|
/// JSON, as seen by the linter.
///
/// Files are parsed with `tree-sitter-json`; patterns are parsed with
/// `tree-sitter-javascript` (whose `object`, `pair`, `array`, `string`,
/// `number`, `true`, `false` and `null` nodes match `tree-sitter-json`) so
/// bare metavariables `$X` and ellipses `...` work in every value and key
/// position.
pub let json : @lint.Language = {
  name: "json",
  aliases: [],
  grammars: [("json", @tree_sitter_json.language)],
  pattern_grammar: @tree_sitter_javascript.language,
  wrappers: ["document", "program", "expression_statement"],
  parentheses: ["parenthesized_expression"],
  separators: [","],
  token_prefixes: Map([]),
  atoms: ["number"],
  renamed_kinds: {
    // `-1` is a `number` in JSON, but a `unary_expression` in JavaScript.
    "unary_expression": "number",
  },
  kind_classes: Map([]),
  string_content,
  canonical_text: (_, text) => text,
  optional_children: Map([]),
  optional_fields: Map([]),
  nonempty_ellipsis: [],
  unordered_children: { "object": "pair" },
  sequences: ["document"],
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
  foreign_kinds: [
    "arrow_function", "assignment_expression", "augmented_assignment_expression",
    "await_expression", "binary_expression", "call_expression", "class_declaration",
    "export_statement", "for_statement", "function_declaration", "function_expression",
    "if_statement", "import_statement", "labeled_statement", "lexical_declaration",
    "member_expression", "method_definition", "new_expression", "regex", "return_statement",
    "sequence_expression", "shorthand_property_identifier", "spread_element", "statement_block",
    "subscript_expression", "template_string", "ternary_expression", "update_expression",
    "variable_declaration", "while_statement",
  ],
  fixed_names: [],
  contexts: [
    // Arrays, strings, numbers, booleans, null.
    { before: "", after: "", prefix: "", suffix: "", select: Whole, },
    // Objects `{ ... }`, which at top level in JS would be blocks.
    { before: "{", after: "", prefix: "(\n", suffix: "\n)", select: Whole, },
    // A single key-value pair: `"Effect": "Allow"` or `$K: $V`.
    {
      before: "",
      after: "",
      prefix: "({\n",
      suffix: "\n})",
      select: Kind("pair"),
    },
  ],
}

///|
/// The content of `"..."`.
fn string_content(kind : String, text : BytesView) -> (Int32, Int32)? {
  let length = text.length()
  match kind {
    "string" if length >= 2 && text[0] == b'"' && text[length - 1] == b'"' =>
      Some((1, length - 1))
    _ => None
  }
}

///|
fn is_name_char(c : UInt16) -> Bool {
  c is ('a'..<='z' | 'A'..<='Z' | '0'..<='9' | '_' | 0x80..<=0xFFFF)
}

///|
/// Strings, comments and words in JSON pattern text.
fn literal_at(text : String, start : Int32) -> @lint.Literal? {
  match text.clamped_view(start~) {
    ['"', ..] => {
      let mut i = start + 1
      while i < text.length() {
        if text[i] == '\\' {
          i += 2
        } else if text[i] == '"' {
          return Some(
            StringLiteral(
              end=i + 1,
              content_start=start + 1,
              content_end=i,
              simple=true,
            ),
          )
        } else {
          i += 1
        }
      }
      Some(
        StringLiteral(
          end=text.length(),
          content_start=start + 1,
          content_end=text.length(),
          simple=false,
        ),
      )
    }
    ['/', '/', .. rest] =>
      Some(
        Opaque(
          match rest.find("\n") {
            Some(length) => start + length + 2
            None => text.length()
          },
        ),
      )
    ['/', '*', .. rest] =>
      Some(
        Opaque(
          match rest.find("*/") {
            Some(length) => start + length + 4
            None => text.length()
          },
        ),
      )
    [c, ..] if is_name_char(c.to_int().to_uint16()) => {
      let mut end = start + 1
      while end < text.length() && is_name_char(text[end]) {
        end += 1
      }
      Some(Opaque(end))
    }
    _ => None
  }
}

///|
priv enum Container {
  Object
  Array
}

///|
/// `...` directly inside `{ ... }` (not as a pair value) stands for omitted pairs.
fn ellipsis_items(text : String) -> Array[@lint.EllipsisItem] {
  let result = []
  let stack : Array[Container] = []
  let mut after_colon = false
  let mut i = 0
  while i < text.length() {
    if literal_at(text, i) is Some(Opaque(end) | StringLiteral(end~, ..)) &&
      end > i {
      let word = text.clamped_view(start=i, end~)
      if !word.has_prefix("//") && !word.has_prefix("/*") {
        after_colon = false
      }
      i = end
      continue
    }
    match text[i] {
      '{' => {
        stack.push(Object)
        after_colon = false
      }
      '[' => {
        stack.push(Array)
        after_colon = false
      }
      '}' | ']' => {
        ignore(stack.pop())
        after_colon = false
      }
      ':' => after_colon = true
      ',' => after_colon = false
      ' ' | '\t' | '\r' | '\n' => ()
      _ =>
        if text.clamped_view(start=i).has_prefix("...") {
          if stack.last() is Some(Object) && !after_colon {
            result.push(@lint.EllipsisItem::{
              offset: i,
              before: "\"",
              after: "\": null",
            })
          }
          after_colon = false
          i += 3
          continue
        } else {
          after_colon = false
        }
    }
    i += 1
  }
  result
}
