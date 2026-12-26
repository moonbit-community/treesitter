///|
/// Markdown, as seen by the linter.
pub let markdown : @lint.Language = {
  name: "markdown",
  aliases: ["md"],
  grammars: [
    ("md", @tree_sitter_markdown.language),
    ("markdown", @tree_sitter_markdown.language),
  ],
  pattern_grammar: @tree_sitter_markdown.language,
  wrappers: ["document", "section"],
  parentheses: [],
  separators: [],
  token_prefixes: Map([]),
  atoms: [
    "inline", "code_fence_content", "html_block", "link_destination", "link_label",
    "pipe_table_cell", "language",
  ],
  renamed_kinds: Map([]),
  kind_classes: Map([]),
  string_content,
  canonical_text,
  optional_children: { "link_reference_definition": ["link_title"] },
  optional_fields: Map([]),
  nonempty_ellipsis: [],
  unordered_children: Map([]),
  sequences: ["document", "section", "list", "block_quote", "pipe_table"],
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
  ellipsis_items: _ => [],
  capitalized_after: [],
  dotted_modules: false,
  foreign_kinds: [],
  fixed_names: [],
  contexts: [
    { before: "", after: "", prefix: "", suffix: "", select: Whole, },
    { before: "", after: "", prefix: "", suffix: "\n", select: Whole, },
  ],
}

///|
/// The content of a quoted link title `"..."`, `'...'` or `(...)`.
fn string_content(kind : String, text : BytesView) -> (Int32, Int32)? {
  let length = text.length()
  match kind {
    "link_title" if length >= 2 &&
      (
        (text[0] == b'"' && text[length - 1] == b'"') ||
        (text[0] == b'\'' && text[length - 1] == b'\'') ||
        (text[0] == b'(' && text[length - 1] == b')')
      ) => Some((1, length - 1))
    _ => None
  }
}

///|
fn canonical_text(kind : String, text : String) -> String {
  match kind {
    "inline"
    | "code_fence_content"
    | "html_block"
    | "pipe_table_cell"
    | "language"
    | "link_destination" => text.trim().to_owned()
    _ => text
  }
}

///|
fn is_name_char(c : UInt16) -> Bool {
  c is ('a'..<='z' | 'A'..<='Z' | '0'..<='9' | '_' | 0x80..<=0xFFFF)
}

///|
/// HTML comments, quoted titles and words in Markdown pattern text.
fn literal_at(text : String, start : Int32) -> @lint.Literal? {
  if text.clamped_view(start~).has_prefix("<!--") {
    let end = match text.clamped_view(start=start + 4).find("-->") {
      Some(length) => start + 4 + length + 3
      None => text.length()
    }
    return Some(Opaque(end))
  }
  match text.clamped_view(start~) {
    ['"', ..] => {
      let mut i = start + 1
      while i < text.length() && text[i] != '\n' {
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
      None
    }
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
