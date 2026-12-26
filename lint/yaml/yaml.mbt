///|
/// YAML, as seen by the linter.
pub let yaml : @lint.Language = {
  name: "yaml",
  aliases: ["yml"],
  grammars: [
    ("yaml", @tree_sitter_yaml.language),
    ("yml", @tree_sitter_yaml.language),
  ],
  pattern_grammar: @tree_sitter_yaml.language,
  wrappers: [
    "stream", "document", "block_node", "flow_node", "plain_scalar", "block_mapping",
    "block_sequence",
  ],
  parentheses: [],
  separators: [",", "-", "---"],
  token_prefixes: Map([]),
  atoms: ["block_scalar", "timestamp_scalar"],
  renamed_kinds: { "flow_pair": "block_mapping_pair" },
  kind_classes: {
    "double_quote_scalar": "string_scalar",
    "single_quote_scalar": "string_scalar",
  },
  string_content,
  canonical_text,
  optional_children: Map([]),
  optional_fields: Map([]),
  nonempty_ellipsis: [],
  unordered_children: {
    "block_mapping": "block_mapping_pair",
    "flow_mapping": "block_mapping_pair",
  },
  sequences: ["stream", "block_sequence", "flow_sequence"],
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
      before: "",
      after: "",
      prefix: "{\n",
      suffix: "\n}",
      select: Kind("block_mapping_pair"),
    },
  ],
}

///|
/// The content of double-quoted, single-quoted and plain string scalars.
fn string_content(kind : String, text : BytesView) -> (Int32, Int32)? {
  let length = text.length()
  match kind {
    "double_quote_scalar" if length >= 2 &&
      text[0] == b'"' &&
      text[length - 1] == b'"' => Some((1, length - 1))
    "single_quote_scalar" if length >= 2 &&
      text[0] == b'\'' &&
      text[length - 1] == b'\'' => Some((1, length - 1))
    "string_scalar" => Some((0, length))
    _ => None
  }
}

///|
fn canonical_text(kind : String, text : String) -> String {
  match kind {
    "integer_scalar" | "float_scalar" => @lint.canonical_number(text)
    "boolean_scalar" =>
      match text {
        "true" | "True" | "TRUE" => "true"
        "false" | "False" | "FALSE" => "false"
        _ => text
      }
    "null_scalar" =>
      match text {
        "~" | "null" | "Null" | "NULL" => "null"
        _ => text
      }
    _ => text
  }
}

///|
fn is_name_char(c : UInt16) -> Bool {
  c is ('a'..<='z' | 'A'..<='Z' | '0'..<='9' | '_' | 0x80..<=0xFFFF)
}

///|
/// Strings, comments and words in YAML pattern text.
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
    ['\'', ..] => {
      let mut i = start + 1
      while i < text.length() {
        if text[i] == '\'' {
          if i + 1 < text.length() && text[i + 1] == '\'' {
            i += 2
          } else {
            return Some(
              StringLiteral(
                end=i + 1,
                content_start=start + 1,
                content_end=i,
                simple=true,
              ),
            )
          }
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
    ['#', .. rest] if start == 0 ||
      text[start - 1] is (' ' | '\t' | '\n' | '\r') =>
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
priv enum FlowKind {
  Mapping
  Sequence
}

///|
/// Whether the pattern has a block mapping pair at indentation `indent`.
fn has_mapping_pair_at(text : String, indent : Int32) -> Bool {
  for line in text.split("\n") {
    let trimmed = line.trim_start(chars=" ")
    let line_indent = line.length() - trimmed.length()
    if line_indent != indent || trimmed.is_empty() || trimmed.has_prefix("#") {
      continue
    }
    // Exclude sequence items `- ...` and bare `...` lines.
    if trimmed.has_prefix("- ") || trimmed == "-" || trimmed.has_prefix("...") {
      continue
    }
    if trimmed.contains(": ") || trimmed.has_suffix(":") {
      return true
    }
  }
  false
}

///|
/// `...` in a block or flow mapping stands for omitted key-value pairs.
fn ellipsis_items(text : String) -> Array[@lint.EllipsisItem] {
  let result = []
  let flow : Array[FlowKind] = []
  let mut after_colon = false
  let mut line_start = 0
  let mut i = 0
  while i < text.length() {
    if literal_at(text, i) is Some(Opaque(end) | StringLiteral(end~, ..)) &&
      end > i {
      if text[i] != '#' {
        after_colon = false
      }
      i = end
      continue
    }
    match text[i] {
      '\n' => {
        line_start = i + 1
        if flow.is_empty() {
          after_colon = false
        }
      }
      '{' => {
        flow.push(Mapping)
        after_colon = false
      }
      '[' => {
        flow.push(Sequence)
        after_colon = false
      }
      '}' | ']' => {
        ignore(flow.pop())
        after_colon = false
      }
      ':' => after_colon = true
      ',' => after_colon = false
      ' ' | '\t' | '\r' => ()
      _ =>
        if text.clamped_view(start=i).has_prefix("...") {
          if flow.last() is Some(Mapping) && !after_colon {
            result.push(@lint.EllipsisItem::{
              offset: i,
              before: "",
              after: ": null",
            })
          } else if flow.is_empty() {
            let before = text.clamped_view(start=line_start, end=i)
            let after = text.clamped_view(start=i + 3).trim_start(chars=" \t\r")
            let only_spaces = before.iter().all(c => c == ' ')
            if only_spaces &&
              after is ([] | ['\n' | '#', ..]) &&
              has_mapping_pair_at(text, i - line_start) {
              result.push({ offset: i, before: "", after: ": null", })
            }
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
