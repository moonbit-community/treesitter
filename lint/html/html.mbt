///|
/// HTML, as seen by the linter.
pub let html : @lint.Language = {
  name: "html",
  aliases: [],
  grammars: [
    ("html", @tree_sitter_html.language),
    ("htm", @tree_sitter_html.language),
  ],
  pattern_grammar: @tree_sitter_html.language,
  wrappers: ["document"],
  parentheses: [],
  separators: [],
  token_prefixes: Map([]),
  atoms: ["doctype", "entity"],
  renamed_kinds: Map([]),
  kind_classes: Map([]),
  string_content,
  canonical_text,
  optional_children: {
    // Boolean attributes collapse to `attribute_name`; ignore unlisted ones.
    "start_tag": ["attribute_name"],
    "self_closing_tag": ["attribute_name"],
  },
  optional_fields: Map([]),
  nonempty_ellipsis: [],
  unordered_children: {
    "start_tag": "attribute",
    "self_closing_tag": "attribute",
  },
  sequences: ["document", "element"],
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
  contexts: [{ before: "", after: "", prefix: "", suffix: "", select: Whole, }],
}

///|
/// The content of a quoted attribute value `"..."` or `'...'`.
fn string_content(kind : String, text : BytesView) -> (Int32, Int32)? {
  let length = text.length()
  match kind {
    "quoted_attribute_value" if length >= 2 &&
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
    "tag_name" | "attribute_name" if !text.contains("zzlint_") =>
      text.to_lower()
    "text" | "raw_text" => text.trim().to_owned()
    _ => text
  }
}

///|
fn is_name_char(c : UInt16) -> Bool {
  c is ('a'..<='z' | 'A'..<='Z' | '0'..<='9' | '_' | 0x80..<=0xFFFF)
}

///|
/// Whether `offset` is inside a start or self-closing tag `<...>`.
fn in_tag(text : String, offset : Int32) -> Bool {
  let mut inside = false
  let mut i = 0
  while i < offset {
    if !inside {
      if text.clamped_view(start=i).has_prefix("<!--") {
        match text.clamped_view(start=i + 4).find("-->") {
          Some(length) => i = i + 4 + length + 3
          None => return false
        }
        continue
      }
      if text[i] == '<' && i + 1 < text.length() && text[i + 1] != '/' {
        inside = true
      }
    } else if text[i] == '"' || text[i] == '\'' {
      let quote = text[i]
      i += 1
      while i < offset && text[i] != quote {
        i += 1
      }
      if i >= offset {
        return true
      }
    } else if text[i] == '>' {
      inside = false
    }
    i += 1
  }
  inside
}

///|
/// Comments, quoted attribute values and words in HTML pattern text.
fn literal_at(text : String, start : Int32) -> @lint.Literal? {
  if text.clamped_view(start~).has_prefix("<!--") {
    let end = match text.clamped_view(start=start + 4).find("-->") {
      Some(length) => start + 4 + length + 3
      None => text.length()
    }
    return Some(Opaque(end))
  }
  let c = text[start]
  if (c == '"' || c == '\'') && in_tag(text, start) {
    let mut i = start + 1
    while i < text.length() && text[i] != c {
      i += 1
    }
    let closed = i < text.length()
    let end = if closed { i + 1 } else { text.length() }
    return Some(
      StringLiteral(
        end~,
        content_start=start + 1,
        content_end=if closed { i } else { end },
        simple=closed,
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

///|
/// `...` inside a start or self-closing tag stands for omitted attributes.
fn ellipsis_items(text : String) -> Array[@lint.EllipsisItem] {
  let result = []
  let mut inside = false
  let mut i = 0
  while i < text.length() {
    if !inside {
      if text.clamped_view(start=i).has_prefix("<!--") {
        match text.clamped_view(start=i + 4).find("-->") {
          Some(length) => i = i + 4 + length + 3
          None => break
        }
        continue
      }
      if text[i] == '<' && i + 1 < text.length() && text[i + 1] != '/' {
        inside = true
      }
      i += 1
      continue
    }
    let c = text[i]
    if c == '"' || c == '\'' {
      i += 1
      while i < text.length() && text[i] != c {
        i += 1
      }
      if i < text.length() {
        i += 1
      }
      continue
    }
    if c == '>' {
      inside = false
      i += 1
      continue
    }
    if text.clamped_view(start=i).has_prefix("...") {
      result.push(@lint.EllipsisItem::{ offset: i, before: "", after: "=\"\"", })
      i += 3
      continue
    }
    i += 1
  }
  result
}
