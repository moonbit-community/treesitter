///|
/// TOML, as seen by the linter.
pub let toml : @lint.Language = {
  name: "toml",
  aliases: [],
  grammars: [("toml", @tree_sitter_toml.language)],
  pattern_grammar: @tree_sitter_toml.language,
  wrappers: ["document"],
  parentheses: [],
  separators: [","],
  token_prefixes: Map([]),
  atoms: ["local_date", "local_time", "local_date_time", "offset_date_time"],
  renamed_kinds: Map([]),
  kind_classes: { "quoted_key": "bare_key" },
  string_content,
  canonical_text,
  optional_children: Map([]),
  optional_fields: Map([]),
  nonempty_ellipsis: [],
  unordered_children: {
    "table": "pair",
    "table_array_element": "pair",
    "inline_table": "pair",
  },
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
  foreign_kinds: [],
  fixed_names: [],
  contexts: [
    { before: "", after: "", prefix: "", suffix: "", select: Whole, },
    {
      before: "{",
      after: "",
      prefix: "k = ",
      suffix: "",
      select: Kind("inline_table"),
    },
    {
      before: "[",
      after: "",
      prefix: "k = ",
      suffix: "",
      select: Kind("array"),
    },
  ],
}

///|
/// The content of TOML basic, literal, multi-line strings and quoted keys.
fn string_content(kind : String, text : BytesView) -> (Int32, Int32)? {
  let length = text.length()
  match kind {
    "string" =>
      if length >= 6 &&
        (
          (text.has_prefix(b"\"\"\"") && text.has_suffix(b"\"\"\"")) ||
          (text.has_prefix(b"'''") && text.has_suffix(b"'''"))
        ) {
        Some((3, length - 3))
      } else if length >= 2 &&
        (
          (text[0] == b'"' && text[length - 1] == b'"') ||
          (text[0] == b'\'' && text[length - 1] == b'\'')
        ) {
        Some((1, length - 1))
      } else {
        None
      }
    "quoted_key" if length >= 2 &&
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
    "integer" | "float" => @lint.canonical_number(text)
    _ => text
  }
}

///|
fn is_name_char(c : UInt16) -> Bool {
  c is ('a'..<='z' | 'A'..<='Z' | '0'..<='9' | '_' | 0x80..<=0xFFFF)
}

///|
/// Strings, comments and words in TOML pattern text.
fn literal_at(text : String, start : Int32) -> @lint.Literal? {
  match text.clamped_view(start~) {
    ['"', '"', '"', .. rest] =>
      match rest.find("\"\"\"") {
        Some(length) =>
          Some(
            StringLiteral(
              end=start + length + 6,
              content_start=start + 3,
              content_end=start + length + 3,
              simple=true,
            ),
          )
        None =>
          Some(
            StringLiteral(
              end=text.length(),
              content_start=start + 3,
              content_end=text.length(),
              simple=false,
            ),
          )
      }
    ['\'', '\'', '\'', .. rest] =>
      match rest.find("'''") {
        Some(length) =>
          Some(
            StringLiteral(
              end=start + length + 6,
              content_start=start + 3,
              content_end=start + length + 3,
              simple=true,
            ),
          )
        None =>
          Some(
            StringLiteral(
              end=text.length(),
              content_start=start + 3,
              content_end=text.length(),
              simple=false,
            ),
          )
      }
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
    ['\'', .. rest] =>
      match rest.find("'") {
        Some(length) =>
          Some(
            StringLiteral(
              end=start + length + 2,
              content_start=start + 1,
              content_end=start + length + 1,
              simple=true,
            ),
          )
        None =>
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
priv enum Group {
  TableHeader
  InlineTable
  Array
}

///|
/// `...` in TOML needs a valid value (`"zzlint_..."`) in value/array positions
/// or a valid pair (`zzlint_... = 0`) in table/inline-table positions.
fn ellipsis_items(text : String) -> Array[@lint.EllipsisItem] {
  let result = []
  let stack : Array[Group] = []
  let mut expect_value = false
  let mut line_start = true
  let mut i = 0
  while i < text.length() {
    if literal_at(text, i) is Some(Opaque(end) | StringLiteral(end~, ..)) &&
      end > i {
      if text[i] != '#' {
        expect_value = false
        line_start = false
      }
      i = end
      continue
    }
    match text[i] {
      '\n' => {
        line_start = true
        if stack.is_empty() {
          expect_value = false
        }
      }
      '=' => {
        expect_value = true
        line_start = false
      }
      '{' => {
        stack.push(InlineTable)
        expect_value = false
        line_start = false
      }
      '}' => {
        ignore(stack.pop())
        expect_value = false
        line_start = false
      }
      '[' => {
        if expect_value || stack.last() is Some(Array) {
          stack.push(Array)
          expect_value = true
        } else if line_start {
          stack.push(TableHeader)
          expect_value = false
        } else {
          stack.push(Array)
          expect_value = true
        }
        line_start = false
      }
      ']' => {
        ignore(stack.pop())
        expect_value = false
        line_start = false
      }
      ',' => {
        expect_value = stack.last() is Some(Array)
        line_start = false
      }
      ' ' | '\t' | '\r' => ()
      _ =>
        if text.clamped_view(start=i).has_prefix("...") {
          if expect_value || stack.last() is Some(Array) {
            result.push(@lint.EllipsisItem::{
              offset: i,
              before: "\"",
              after: "\"",
            })
          } else if stack.last() is Some(InlineTable) ||
            (stack.is_empty() && line_start) {
            result.push({ offset: i, before: "", after: " = 0", })
          }
          expect_value = false
          line_start = false
          i += 3
          continue
        } else {
          expect_value = false
          line_start = false
        }
    }
    i += 1
  }
  result
}
