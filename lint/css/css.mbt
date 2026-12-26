///|
/// CSS, as seen by the linter.
pub let css : @lint.Language = {
  name: "css",
  aliases: [],
  grammars: [("css", @tree_sitter_css.language)],
  pattern_grammar: @tree_sitter_css.language,
  wrappers: ["stylesheet"],
  parentheses: ["parenthesized_value", "parenthesized_query"],
  separators: [",", ";"],
  token_prefixes: Map([]),
  atoms: ["color_value", "integer_value", "float_value"],
  renamed_kinds: Map([]),
  kind_classes: Map([]),
  string_content,
  canonical_text,
  optional_children: { "declaration": ["important"] },
  optional_fields: Map([]),
  nonempty_ellipsis: [],
  unordered_children: { "block": "declaration" },
  sequences: ["stylesheet", "block"],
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
    { before: "", after: "", prefix: "", suffix: "", select: Whole, },
    // Declarations: `display: none` or `color: red; display: none`
    {
      before: "",
      after: "",
      prefix: "a {\n",
      suffix: "\n}",
      select: Body("rule_set"),
    },
    // Function calls in values: `url("...")`, `expression(...)`
    {
      before: "",
      after: "",
      prefix: "a { p: ",
      suffix: "; }",
      select: Kind("call_expression"),
    },
  ],
}

///|
/// The content of `"..."` or `'...'`.
fn string_content(kind : String, text : BytesView) -> (Int32, Int32)? {
  let length = text.length()
  match kind {
    "string_value" if length >= 2 &&
      (
        (text[0] == b'"' && text[length - 1] == b'"') ||
        (text[0] == b'\'' && text[length - 1] == b'\'')
      ) => Some((1, length - 1))
    _ => None
  }
}

///|
fn canonical_text(kind : String, text : String) -> String {
  match kind {
    "color_value" => text.to_lower()
    _ => text
  }
}

///|
fn is_name_start(c : UInt16) -> Bool {
  c is ('a'..<='z' | 'A'..<='Z' | '0'..<='9' | '_' | 0x80..<=0xFFFF)
}

///|
fn is_name_cont(c : UInt16) -> Bool {
  is_name_start(c) || c == '-'
}

///|
/// Strings, comments and identifiers in CSS pattern text.
fn literal_at(text : String, start : Int32) -> @lint.Literal? {
  match text.clamped_view(start~) {
    ['"' | '\'' as quote, ..] => {
      let mut i = start + 1
      let quote = quote.to_int().to_uint16()
      while i < text.length() {
        if text[i] == '\\' {
          i += 2
        } else if text[i] == quote {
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
    ['/', '*', .. rest] =>
      Some(
        Opaque(
          match rest.find("*/") {
            Some(length) => start + length + 4
            None => text.length()
          },
        ),
      )
    ['/', '/', .. rest] =>
      Some(
        Opaque(
          match rest.find("\n") {
            Some(length) => start + length + 2
            None => text.length()
          },
        ),
      )
    [c, ..] if is_name_start(c.to_int().to_uint16()) => {
      let mut end = start + 1
      while end < text.length() && is_name_cont(text[end]) {
        end += 1
      }
      Some(Opaque(end))
    }
    _ => None
  }
}

///|
/// `...` inside a declaration block stands for omitted declarations.
fn ellipsis_items(text : String) -> Array[@lint.EllipsisItem] {
  let result = []
  let mut brace_depth = 0
  let mut paren_depth = 0
  let mut starts = true
  let mut i = 0
  while i < text.length() {
    if literal_at(text, i) is Some(Opaque(end) | StringLiteral(end~, ..)) &&
      end > i {
      let word = text.clamped_view(start=i, end~)
      if !word.has_prefix("/*") && !word.has_prefix("//") {
        starts = false
      }
      i = end
      continue
    }
    match text[i] {
      '{' => {
        brace_depth += 1
        starts = true
      }
      '}' => {
        if brace_depth > 0 {
          brace_depth -= 1
        }
        starts = false
      }
      '(' => {
        paren_depth += 1
        starts = false
      }
      ')' => {
        if paren_depth > 0 {
          paren_depth -= 1
        }
        starts = false
      }
      ';' | '\n' => starts = true
      ' ' | '\t' | '\r' => ()
      _ =>
        if text.clamped_view(start=i).has_prefix("...") {
          let after = text.clamped_view(start=i + 3).trim_start(chars=" \t\r")
          if brace_depth > 0 &&
            paren_depth == 0 &&
            starts &&
            after is ([] | ['\n' | ';' | '}' | '/', ..]) {
            result.push(@lint.EllipsisItem::{
              offset: i,
              before: "",
              after: ": a;",
            })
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
