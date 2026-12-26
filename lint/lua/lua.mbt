///|
/// Lua, as seen by the linter.
pub let lua : @lint.Language = {
  name: "lua",
  aliases: [],
  grammars: [("lua", @tree_sitter_lua.language)],
  pattern_grammar: @tree_sitter_lua.language,
  wrappers: ["chunk", "field", "expression_list", "variable_list"],
  parentheses: ["parenthesized_expression"],
  separators: [",", ";"],
  token_prefixes: Map([]),
  atoms: [],
  renamed_kinds: Map([]),
  kind_classes: Map([]),
  string_content,
  canonical_text,
  optional_children: {
    "if_statement": ["elseif_statement", "else_statement"],
    "function_declaration": ["local", "block"],
    "variable_declaration": ["attribute"],
    "variable_list": ["attribute"],
  },
  optional_fields: { "for_numeric_clause": ["step"] },
  nonempty_ellipsis: [],
  unordered_children: Map([]),
  sequences: ["chunk", "block"],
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
    // Statements, definitions, calls, and statement sequences.
    { before: "", after: "", prefix: "", suffix: "", select: Whole, },
    // Expressions: `$X == $X`, `a + b`, `{ k = $V }`, `function($X) ... end`.
    {
      before: "",
      after: "",
      prefix: "_(\n",
      suffix: "\n)",
      select: Body("function_call"),
    },
    // Header-only blocks: `if $C then`, `while $C do`, `for $I = 1, $N do`, `function $F(...)`.
    {
      before: "",
      after: "",
      prefix: "",
      suffix: "\n  ...\nend",
      select: Whole,
    },
  ],
}

///|
/// The content of `"..."`, `'...'`, and `[[...]]` / `[=[...]=]` strings.
fn string_content(kind : String, text : BytesView) -> (Int32, Int32)? {
  guard kind == "string" else { return None }
  let length = text.length()
  if length < 2 {
    return None
  }
  if (text[0] == b'"' && text[length - 1] == b'"') ||
    (text[0] == b'\'' && text[length - 1] == b'\'') {
    return Some((1, length - 1))
  }
  if text[0] == b'[' {
    let mut eqs = 0
    while 1 + eqs < length && text[1 + eqs] == b'=' {
      eqs += 1
    }
    let open_len = 2 + eqs
    if open_len <= length &&
      text[open_len - 1] == b'[' &&
      length >= open_len * 2 &&
      text[length - 1] == b']' &&
      text[length - open_len] == b']' {
      for i in 0..<eqs {
        if text[length - 2 - i] != b'=' {
          return None
        }
      }
      return Some((open_len, length - open_len))
    }
  }
  None
}

///|
fn canonical_text(kind : String, text : String) -> String {
  match kind {
    "number" => @lint.canonical_number(text)
    _ => text
  }
}

///|
fn is_ident_char(c : UInt16) -> Bool {
  c is ('a'..<='z' | 'A'..<='Z' | '0'..<='9' | '_' | 0x80..<=0xFFFF)
}

///|
/// The end of a Lua long bracket `[[...]]` or `[=[...]=]` starting at `start`,
/// or `None` if `start` does not open one.
fn long_bracket_end(text : String, start : Int32) -> (Int32, Int32)? {
  if start >= text.length() || text[start] != '[' {
    return None
  }
  let mut eqs = 0
  while start + 1 + eqs < text.length() && text[start + 1 + eqs] == '=' {
    eqs += 1
  }
  let open_len = 2 + eqs
  if start + open_len > text.length() || text[start + open_len - 1] != '[' {
    return None
  }
  let close = StringBuilder()
  close.write_char(']')
  for _ in 0..<eqs {
    close.write_char('=')
  }
  close.write_char(']')
  let close_str = close.to_string()
  let content_start = start + open_len
  match text.clamped_view(start=content_start).find(close_str) {
    Some(len) => Some((content_start + len + open_len, open_len))
    None => Some((text.length(), open_len))
  }
}

///|
/// Strings, comments, and identifiers in Lua pattern text.
fn literal_at(text : String, start : Int32) -> @lint.Literal? {
  fn line_end() -> Int32 {
    match text.clamped_view(start~).find("\n") {
      Some(length) => start + length
      None => text.length()
    }
  }

  let c = text[start]
  if c is ('"' | '\'') {
    let (end, closed) = quoted_end(text, start, c)
    return Some(
      StringLiteral(
        end~,
        content_start=start + 1,
        content_end=if closed { end - 1 } else { end },
        simple=closed,
      ),
    )
  }
  if c == '[' && long_bracket_end(text, start) is Some((end, open_len)) {
    let content_start = start + open_len
    let content_end = if end - open_len >= content_start {
      end - open_len
    } else {
      end
    }
    return Some(StringLiteral(end~, content_start~, content_end~, simple=false))
  }
  if c == '-' && start + 1 < text.length() && text[start + 1] == '-' {
    if long_bracket_end(text, start + 2) is Some((end, _)) {
      return Some(Opaque(end))
    }
    return Some(Opaque(line_end()))
  }
  if is_ident_char(c) {
    let mut end = start + 1
    while end < text.length() && is_ident_char(text[end]) {
      end += 1
    }
    return Some(Opaque(end))
  }
  None
}

///|
fn quoted_end(text : String, start : Int32, quote : UInt16) -> (Int32, Bool) {
  let mut i = start + 1
  while i < text.length() {
    let c = text[i]
    if c == '\\' {
      i += 2
    } else if c == quote {
      return (i + 1, true)
    } else {
      i += 1
    }
  }
  (text.length(), false)
}

///|
let stmt_end_words : ReadOnlyArray[String] = ["end", "else", "elseif", "until"]

///|
/// Whether `after` starts with an end-of-statement marker in Lua.
fn at_statement_end(after : StringView) -> Bool {
  if after is ([] | ['\n' | ';', ..]) || after.has_prefix("--") {
    return true
  }
  for word in stmt_end_words {
    if after.has_prefix(word) {
      let rest = after.clamped_view(start=word.length())
      if rest.is_empty() || !is_ident_char(rest[0]) {
        return true
      }
    }
  }
  false
}

///|
/// Statement-level `...` in Lua: Lua does not allow a bare identifier as a
/// statement, so `...` at statement position is turned into `zzlint_N_()`.
fn ellipsis_items(text : String) -> Array[@lint.EllipsisItem] {
  let result = []
  let mut depth = 0
  let mut starts = true
  let mut after_func = false
  let mut i = 0
  while i < text.length() {
    if literal_at(text, i) is Some(Opaque(end) | StringLiteral(end~, ..)) &&
      end > i {
      let word = text.clamped_view(start=i, end~)
      if word.has_prefix("--") {
        i = end
        continue
      }
      match word {
        "then" | "do" | "else" | "repeat" => {
          starts = true
          after_func = false
        }
        "function" => {
          starts = false
          after_func = true
        }
        _ => starts = false
      }
      i = end
      continue
    }
    match text[i] {
      '(' | '[' | '{' => {
        depth += 1
        starts = false
      }
      ')' => {
        if depth > 0 {
          depth -= 1
        }
        if depth == 0 && after_func {
          starts = true
          after_func = false
        } else {
          starts = false
        }
      }
      ']' | '}' => {
        if depth > 0 {
          depth -= 1
        }
        starts = false
      }
      ';' | '\n' => if depth == 0 { starts = true }
      ' ' | '\t' | '\r' => ()
      _ =>
        if depth == 0 && starts && text.clamped_view(start=i).has_prefix("...") {
          let after = text.clamped_view(start=i + 3).trim_start(chars=" \t\r")
          if at_statement_end(after) {
            result.push(@lint.EllipsisItem::{
              offset: i,
              before: "",
              after: "()",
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
