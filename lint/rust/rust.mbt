///|
/// Rust, as seen by the linter.
pub let rust : @lint.Language = {
  name: "rust",
  aliases: ["rs"],
  grammars: [("rs", @tree_sitter_rust.language)],
  pattern_grammar: @tree_sitter_rust.language,
  wrappers: ["source_file", "expression_statement"],
  parentheses: ["parenthesized_expression"],
  separators: [",", ";"],
  token_prefixes: Map([]),
  atoms: ["char_literal", "float_literal"],
  renamed_kinds: Map([]),
  kind_classes: {
    "field_identifier": "identifier",
    "shorthand_field_identifier": "identifier",
    "type_identifier": "identifier",
  },
  string_content,
  canonical_text,
  optional_children: {
    "function_item": [
      "visibility_modifier", "function_modifiers", "type_parameters", "->", "where_clause",
      "block",
    ],
    "function_signature_item": [
      "visibility_modifier", "function_modifiers", "type_parameters", "->", "where_clause",
    ],
    "struct_item": ["visibility_modifier", "type_parameters", "where_clause"],
    "enum_item": ["visibility_modifier", "type_parameters", "where_clause"],
    "trait_item": [
      "visibility_modifier", "type_parameters", "trait_bounds", "where_clause",
    ],
    "impl_item": ["type_parameters", "where_clause", "unsafe"],
    "const_item": ["visibility_modifier"],
    "static_item": ["visibility_modifier", "mutable_specifier"],
    "type_item": ["visibility_modifier", "type_parameters", "where_clause"],
    "field_declaration": ["visibility_modifier"],
    "let_declaration": ["mutable_specifier", ":"],
    "if_expression": ["else_clause"],
    "for_expression": ["label", ":"],
    "while_expression": ["label", ":"],
    "loop_expression": ["label", ":"],
    "closure_expression": ["move", "async", "static", "->"],
    "match_arm": ["attribute_item"],
    "use_declaration": ["visibility_modifier"],
    "mod_item": ["visibility_modifier"],
  },
  optional_fields: {
    "function_item": ["return_type", "body"],
    "function_signature_item": ["return_type"],
    "let_declaration": ["type"],
    "closure_expression": ["return_type"],
  },
  nonempty_ellipsis: [],
  unordered_children: { "match_block": "match_arm" },
  sequences: ["source_file", "block", "declaration_list"],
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
    // Statements and expressions.
    {
      before: "",
      after: "",
      prefix: "fn _() {\n",
      suffix: "\n}",
      select: Body("function_item"),
    },
    // Top-level items.
    { before: "", after: "", prefix: "", suffix: "", select: Whole, },
    // Incomplete headers inside a block: `if $C`, `match $X`, `while $C`.
    {
      before: "",
      after: "",
      prefix: "fn _() {\n",
      suffix: " { ... }\n}",
      select: Body("function_item"),
    },
    // Top-level incomplete headers: `fn $F(...)`, `struct $S`, `enum $E`, `impl $T`.
    { before: "", after: "", prefix: "", suffix: " { ... }", select: Whole, },
    // Match arm: `$P => $E`.
    {
      before: "",
      after: "",
      prefix: "fn _() {\nmatch _ {\n",
      suffix: "\n}\n}",
      select: Kind("match_arm"),
    },
  ],
}

///|
/// The content of `"..."` and `r"..."` / `r#"..."#` string literals.
/// Byte and C string literals (`b"..."`, `c"..."`, `br"..."`) are excluded.
fn string_content(kind : String, text : BytesView) -> (Int32, Int32)? {
  let length = text.length()
  match kind {
    "string_literal" if length >= 2 &&
      text[0] == b'"' &&
      text[length - 1] == b'"' => Some((1, length - 1))
    "raw_string_literal" if length >= 3 && text[0] == b'r' => {
      let mut hashes = 0
      while 1 + hashes < length && text[1 + hashes] == b'#' {
        hashes += 1
      }
      let start = 1 + hashes
      let end = length - hashes
      if start + 1 < end && text[start] == b'"' && text[end - 1] == b'"' {
        Some((start + 1, end - 1))
      } else {
        None
      }
    }
    _ => None
  }
}

///|
fn canonical_text(kind : String, text : String) -> String {
  match kind {
    "integer_literal" | "float_literal" => @lint.canonical_number(text)
    _ => text
  }
}

///|
fn is_name_char(c : UInt16) -> Bool {
  c is ('a'..<='z' | 'A'..<='Z' | '0'..<='9' | '_' | 0x80..<=0xFFFF)
}

///|
/// Strings, raw strings, comments, char literals and identifiers in pattern text.
fn literal_at(text : String, start : Int32) -> @lint.Literal? {
  fn line_end() -> Int32 {
    match text.clamped_view(start~).find("\n") {
      Some(length) => start + length
      None => text.length()
    }
  }

  match text.clamped_view(start~) {
    ['"', ..] => {
      let (end, closed) = string_end(text, start)
      Some(
        StringLiteral(
          end~,
          content_start=start + 1,
          content_end=if closed { end - 1 } else { end },
          simple=closed,
        ),
      )
    }
    ['/', '/', ..] => Some(Opaque(line_end()))
    ['/', '*', ..] => Some(Opaque(block_comment_end(text, start)))
    ['\'', ..] => character_end(text, start).map(end => Opaque(end))
    [c, ..] if is_name_char(c.to_int().to_uint16()) => {
      let mut end = start + 1
      while end < text.length() && is_name_char(text[end]) {
        end += 1
      }
      let word = text.clamped_view(start~, end~)
      // Raw strings `r"..."`, `r#"..."#`, byte/C strings `b"..."`, `br#"..."#`, `c"..."`, `cr#"..."#`, `b'x'`.
      if word is ("r" | "br" | "cr") &&
        raw_string_end(text, end) is Some((raw_end, content_start, content_end)) {
        if word == "r" {
          return Some(
            StringLiteral(
              end=raw_end,
              content_start~,
              content_end~,
              simple=false,
            ),
          )
        } else {
          return Some(Opaque(raw_end))
        }
      }
      match text.clamped_view(start=end) {
        ['"', ..] if word is ("b" | "c") =>
          Some(Opaque(string_end(text, end).0))
        ['\'', ..] if word == "b" =>
          Some(Opaque(character_end(text, end).unwrap_or(end)))
        ['#', ..] if word == "r" => {
          // Raw identifier `r#type`.
          let mut id_end = end + 1
          while id_end < text.length() && is_name_char(text[id_end]) {
            id_end += 1
          }
          Some(Opaque(id_end))
        }
        _ => Some(Opaque(end))
      }
    }
    _ => None
  }
}

///|
fn string_end(text : String, start : Int32) -> (Int32, Bool) {
  let mut i = start + 1
  while i < text.length() {
    let c = text[i]
    if c == '\\' {
      i += 2
    } else if c == '"' {
      return (i + 1, true)
    } else {
      i += 1
    }
  }
  (text.length(), false)
}

///|
/// Match `###"..."###` starting at `start` (the first `#` or `"`).
fn raw_string_end(text : String, start : Int32) -> (Int32, Int32, Int32)? {
  let mut hashes = 0
  let mut i = start
  while i < text.length() && text[i] == '#' {
    hashes += 1
    i += 1
  }
  if i >= text.length() || text[i] != '"' {
    return None
  }
  let content_start = i + 1
  let close = "\"" + "#".repeat(hashes)
  match text.clamped_view(start=content_start).find(close) {
    Some(length) =>
      Some(
        (
          content_start + length + close.length(),
          content_start,
          content_start + length,
        ),
      )
    None => Some((text.length(), content_start, text.length()))
  }
}

///|
/// Rust block comments nest: `/* /* ... */ */`.
fn block_comment_end(text : String, start : Int32) -> Int32 {
  let mut depth = 0
  let mut i = start
  while i < text.length() {
    let next = text.clamped_view(start=i, end=i + 2)
    if next == "/*" {
      depth += 1
      i += 2
    } else if next == "*/" {
      depth -= 1
      i += 2
      if depth == 0 {
        return i
      }
    } else {
      i += 1
    }
  }
  text.length()
}

///|
/// The end of `'x'`, `'\n'`, `'\u{10FFFF}'` at `start`, returning `None` for
/// lifetimes such as `'a`.
fn character_end(text : String, start : Int32) -> Int32? {
  let mut i = start + 1
  if i >= text.length() || text[i] == '\n' || text[i] == '\'' {
    return None
  }
  if text[i] == '\\' {
    i += 2
    while i < text.length() && i < start + 14 && text[i] != '\n' {
      if text[i] == '\'' {
        return Some(i + 1)
      }
      i += 1
    }
    return None
  }
  // Single Unicode scalar value (1 or 2 UTF-16 code units).
  let next = if text[i] is (0xD800..<=0xDBFF) { i + 2 } else { i + 1 }
  if next < text.length() && text[next] == '\'' {
    Some(next + 1)
  } else {
    None
  }
}

///|
priv enum Items {
  Statements
  Cases
  Fields
  Variants
  Exprs
}

///|
/// The `...` among statements, match arms, struct fields and enum variants.
fn ellipsis_items(text : String) -> Array[@lint.EllipsisItem] {
  let result = []
  let around : Array[(Items, Items)] = []
  let mut inside = Statements
  let mut next = Statements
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
        "match" => next = Cases
        "struct" | "union" => next = Fields
        "enum" => next = Variants
        "fn" | "if" | "else" | "while" | "for" | "loop" | "unsafe" | "async" =>
          next = Statements
        _ => ()
      }
      starts = false
      i = end
      continue
    }
    match text[i] {
      '{' => {
        around.push((inside, Statements))
        inside = next
        next = Statements
        starts = true
      }
      '(' | '[' => {
        around.push((inside, next))
        inside = Exprs
        next = Statements
        starts = false
      }
      '}' | ')' | ']' => {
        let (outer, following) = around
          .pop()
          .unwrap_or((Statements, Statements))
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
            Statements =>
              // Add `;` when `...` is on its own line in a statement sequence
              // so `a();\n...\nb();` parses as statements.
              if after is ['\n', ..] {
                Some(("", ";"))
              } else {
                None
              }
            Cases => Some(("", " => ()"))
            Fields =>
              if after is [',', ..] {
                Some(("", ": ()"))
              } else {
                Some(("", ": (),"))
              }
            Variants => if after is [',', ..] { None } else { Some(("", ",")) }
            Exprs => None
          }
          if starts &&
            after is ([] | ['\n' | ';' | ',' | '}' | '/', ..]) &&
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
