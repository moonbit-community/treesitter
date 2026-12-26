///|
/// Make, as seen by the linter.
pub let make : @lint.Language = {
  name: "make",
  aliases: ["makefile"],
  grammars: [
    ("mk", @tree_sitter_make.language),
    ("Makefile", @tree_sitter_make.language),
    ("GNUmakefile", @tree_sitter_make.language),
  ],
  pattern_grammar: @tree_sitter_make.language,
  wrappers: ["makefile", "text", "shell_text", "recipe_line"],
  parentheses: [],
  separators: [","],
  token_prefixes: Map([]),
  atoms: ["automatic_variable"],
  renamed_kinds: Map([]),
  kind_classes: Map([]),
  string_content,
  canonical_text,
  optional_children: {
    "rule": ["recipe"],
    "recipe_line": ["@", "-", "+"],
    "conditional": ["else_directive", "elsif_directive"],
  },
  optional_fields: { "rule": ["normal", "order_only"] },
  nonempty_ellipsis: [],
  unordered_children: Map([]),
  sequences: ["makefile", "recipe"],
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
    { before: "", after: "", prefix: "", suffix: "\n", select: Whole, },
    {
      before: "",
      after: "",
      prefix: "X = ",
      suffix: "\n",
      select: Kind("variable_reference"),
    },
    {
      before: "",
      after: "",
      prefix: "X = ",
      suffix: "\n",
      select: Kind("substitution_reference"),
    },
    {
      before: "",
      after: "",
      prefix: "a:\n\t",
      suffix: "\n",
      select: Kind("shell_text"),
    },
  ],
}

///|
/// The content of `"..."` or `'...'`, including a single quoted string used as
/// the value of a variable assignment (`text`).
fn string_content(kind : String, text : BytesView) -> (Int32, Int32)? {
  let length = text.length()
  match kind {
    "string" if length >= 2 &&
      (
        (text[0] == b'"' && text[length - 1] == b'"') ||
        (text[0] == b'\'' && text[length - 1] == b'\'')
      ) => Some((1, length - 1))
    "text" => {
      let mut start = 0
      let mut end = length
      while start < end && text[start] is (b' ' | b'\t' | b'\r' | b'\n') {
        start += 1
      }
      while end > start && text[end - 1] is (b' ' | b'\t' | b'\r' | b'\n') {
        end -= 1
      }
      if end - start < 2 {
        return None
      }
      let quote = text[start]
      if !(quote is (b'"' | b'\'')) || text[end - 1] != quote {
        return None
      }
      let mut i = start + 1
      while i < end - 1 {
        if text[i] == b'\\' {
          i += 2
          if i >= end {
            return None
          }
        } else if text[i] == quote {
          return None
        } else {
          i += 1
        }
      }
      Some((start + 1, end - 1))
    }
    _ => None
  }
}

///|
fn canonical_text(kind : String, text : String) -> String {
  match kind {
    "text" | "shell_text" | "shell_command" => text.trim().to_owned()
    _ => text
  }
}

///|
fn is_name_char(c : UInt16) -> Bool {
  c is ('a'..<='z' | 'A'..<='Z' | '0'..<='9' | '_' | 0x80..<=0xFFFF)
}

///|
/// Strings, comments and words in Makefile pattern text.
fn literal_at(text : String, start : Int32) -> @lint.Literal? {
  match text.clamped_view(start~) {
    ['"' | '\'' as quote, ..] => {
      let quote = quote.to_int().to_uint16()
      let mut i = start + 1
      let mut simple = true
      while i < text.length() {
        if text[i] == '\\' {
          i += 2
        } else if text[i] == '$' &&
          i + 1 < text.length() &&
          text[i + 1] is ('(' | '{') {
          simple = false
          i += 2
        } else if text[i] == quote {
          return Some(
            StringLiteral(
              end=i + 1,
              content_start=start + 1,
              content_end=i,
              simple~,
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
    ['#', .. rest] =>
      Some(
        Opaque(
          match rest.find("\n") {
            Some(length) => start + length + 1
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
/// `...` alone on a top-level line stands for omitted Makefile items.
fn ellipsis_items(text : String) -> Array[@lint.EllipsisItem] {
  let result = []
  let mut line_start = 0
  let mut i = 0
  while i < text.length() {
    if literal_at(text, i) is Some(Opaque(end) | StringLiteral(end~, ..)) &&
      end > i {
      i = end
      continue
    }
    if text[i] == '\n' {
      line_start = i + 1
      i += 1
      continue
    }
    if text.clamped_view(start=i).has_prefix("...") {
      let before = text.clamped_view(start=line_start, end=i)
      let after = text.clamped_view(start=i + 3).trim_start(chars=" \t\r")
      if before.is_empty() && after is ([] | ['\n' | '#', ..]) {
        result.push(@lint.EllipsisItem::{
          offset: i,
          before: "",
          after: " = 0",
        })
      }
      i += 3
      continue
    }
    i += 1
  }
  result
}
