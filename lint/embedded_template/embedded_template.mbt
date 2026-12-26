///|
/// Embedded templates (ERB / EJS), as seen by the linter.
pub let embedded_template : @lint.Language = {
  name: "embedded_template",
  aliases: ["erb", "ejs", "embedded-template"],
  grammars: [
    ("erb", @tree_sitter_embedded_template.language),
    ("ejs", @tree_sitter_embedded_template.language),
  ],
  pattern_grammar: @tree_sitter_embedded_template.language,
  wrappers: ["template"],
  parentheses: [],
  separators: [],
  token_prefixes: Map([]),
  atoms: [],
  renamed_kinds: Map([]),
  kind_classes: Map([]),
  string_content,
  canonical_text,
  optional_children: Map([]),
  optional_fields: Map([]),
  nonempty_ellipsis: [],
  unordered_children: Map([]),
  sequences: ["template"],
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
  contexts: [{ before: "", after: "", prefix: "", suffix: "", select: Whole, }],
}

///|
/// The content of a single quoted string literal inside a template `code` node.
fn string_content(kind : String, text : BytesView) -> (Int32, Int32)? {
  guard kind == "code" else { return None }
  let mut start = 0
  let mut end = text.length()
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

///|
fn canonical_text(kind : String, text : String) -> String {
  match kind {
    "code" | "comment" | "content" => text.trim().to_owned()
    _ => text
  }
}

///|
fn is_name_char(c : UInt16) -> Bool {
  c is ('a'..<='z' | 'A'..<='Z' | '0'..<='9' | '_' | 0x80..<=0xFFFF)
}

///|
/// Whether `offset` is inside a `<% ... %>` directive tag.
fn in_directive(text : String, offset : Int32) -> Bool {
  let mut inside = false
  let mut i = 0
  while i < offset {
    if !inside {
      if text.clamped_view(start=i).has_prefix("<%") {
        inside = true
        i += 2
        continue
      }
    } else if text.clamped_view(start=i).has_prefix("%>") {
      inside = false
      i += 2
      continue
    }
    i += 1
  }
  inside
}

///|
/// Strings inside directives and words in embedded template pattern text.
fn literal_at(text : String, start : Int32) -> @lint.Literal? {
  let c = text[start]
  if (c == '"' || c == '\'') && in_directive(text, start) {
    let mut i = start + 1
    while i < text.length() {
      if text[i] == '\\' {
        i += 2
      } else if text[i] == c {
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
    return Some(
      StringLiteral(
        end=text.length(),
        content_start=start + 1,
        content_end=text.length(),
        simple=false,
      ),
    )
  }
  if is_name_char(c) {
    let mut end = start + 1
    while end < text.length() && is_name_char(text[end]) {
      end += 1
    }
    return Some(Opaque(end))
  }
  None
}
