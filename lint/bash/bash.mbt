///|
/// Bash, as seen by the linter.
pub let bash : @lint.Language = {
  name: "bash",
  aliases: ["sh", "shell"],
  grammars: [
    ("sh", @tree_sitter_bash.language),
    ("bash", @tree_sitter_bash.language),
  ],
  pattern_grammar: @tree_sitter_bash.language,
  wrappers: ["program", "command_name"],
  parentheses: ["parenthesized_expression"],
  separators: [";"],
  token_prefixes: Map([]),
  atoms: ["number", "ansi_c_string"],
  renamed_kinds: { "raw_string": "string" },
  kind_classes: Map([]),
  string_content,
  canonical_text,
  optional_children: {
    "if_statement": ["elif_clause", "else_clause"],
    "function_definition": ["function"],
  },
  optional_fields: Map([]),
  nonempty_ellipsis: [],
  unordered_children: { "case_statement": "case_item" },
  sequences: [
    "program", "compound_statement", "do_group", "subshell", "elif_clause", "else_clause",
    "case_item",
  ],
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
    // Commands, pipelines, assignments, control structures, functions.
    { before: "", after: "", prefix: "", suffix: "", select: Whole, },
    // Incomplete `if $COND`.
    {
      before: "if",
      after: "",
      prefix: "",
      suffix: "; then ...; fi",
      select: Whole,
    },
    // Incomplete `if $COND; then ...`.
    { before: "if", after: "", prefix: "", suffix: "\nfi", select: Whole, },
    // Incomplete `for $X in ...`.
    {
      before: "for",
      after: "",
      prefix: "",
      suffix: "; do ...; done",
      select: Whole,
    },
    // Incomplete `while $COND`.
    {
      before: "while",
      after: "",
      prefix: "",
      suffix: "; do ...; done",
      select: Whole,
    },
    // Incomplete `case $X in`.
    { before: "case", after: "", prefix: "", suffix: "\nesac", select: Whole, },
  ],
}

///|
/// Whether a double-quoted string contains unescaped `$` or backtick expansion.
fn has_expansion(bytes : BytesView) -> Bool {
  let mut i = 0
  while i < bytes.length() {
    if bytes[i] == b'\\' {
      i += 2
      continue
    }
    if bytes[i] is (b'$' | b'`') {
      return true
    }
    i += 1
  }
  false
}

///|
/// The content of `"..."` (without expansion) and `'...'`.
fn string_content(kind : String, text : BytesView) -> (Int32, Int32)? {
  let length = text.length()
  match kind {
    "string" if length >= 2 && text[0] == b'\'' && text[length - 1] == b'\'' =>
      Some((1, length - 1))
    "string" if length >= 2 && text[0] == b'"' && text[length - 1] == b'"' =>
      if has_expansion(text[1:length - 1]) {
        None
      } else {
        Some((1, length - 1))
      }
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
fn is_name_char(c : UInt16) -> Bool {
  c is ('a'..<='z' | 'A'..<='Z' | '0'..<='9' | '_' | 0x80..<=0xFFFF)
}

///|
/// Strings, comments, ANSI-C strings and identifiers in pattern text.
fn literal_at(text : String, start : Int32) -> @lint.Literal? {
  fn line_end() -> Int32 {
    match text.clamped_view(start~).find("\n") {
      Some(length) => start + length
      None => text.length()
    }
  }

  match text.clamped_view(start~) {
    ['"', ..] => {
      let (end, closed) = double_string_end(text, start)
      Some(
        StringLiteral(
          end~,
          content_start=start + 1,
          content_end=if closed { end - 1 } else { end },
          simple=closed,
        ),
      )
    }
    ['\'', .. rest] => {
      let end = match rest.find("'") {
        Some(length) => start + length + 2
        None => text.length()
      }
      Some(
        StringLiteral(
          end~,
          content_start=start + 1,
          content_end=if end - 1 > start { end - 1 } else { end },
          simple=false,
        ),
      )
    }
    ['$', '\'', ..] => Some(Opaque(ansi_c_string_end(text, start)))
    ['#', ..] =>
      // `#` starts a comment at the start of a word, not inside `${#var}`.
      if start == 0 || text[start - 1] is (' ' | '\t' | '\n' | '\r' | ';') {
        Some(Opaque(line_end()))
      } else {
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

///|
fn double_string_end(text : String, start : Int32) -> (Int32, Bool) {
  let mut i = start + 1
  while i < text.length() {
    match text[i] {
      '\\' => i += 2
      '"' => return (i + 1, true)
      _ => i += 1
    }
  }
  (text.length(), false)
}

///|
fn ansi_c_string_end(text : String, start : Int32) -> Int32 {
  let mut i = start + 2
  while i < text.length() {
    match text[i] {
      '\\' => i += 2
      '\'' => return i + 1
      _ => i += 1
    }
  }
  text.length()
}
