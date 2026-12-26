///|
/// Zig, as seen by the linter.
pub let zig : @lint.Language = {
  name: "zig",
  aliases: [],
  grammars: [("zig", @tree_sitter_zig.language)],
  pattern_grammar: @tree_sitter_zig.language,
  wrappers: ["source_file", "expression_statement"],
  parentheses: ["parenthesized_expression"],
  separators: [",", ";"],
  token_prefixes: { "builtin_identifier": "@" },
  atoms: ["character"],
  renamed_kinds: Map([]),
  kind_classes: { "builtin_identifier": "identifier" },
  string_content,
  canonical_text,
  optional_children: {
    "function_declaration": [
      "pub", "export", "extern", "inline", "noinline", "string", "calling_convention",
      "byte_alignment", "link_section", "address_space", "block",
    ],
    "variable_declaration": [
      "pub", "export", "extern", "threadlocal", "comptime", ":", "byte_alignment",
      "link_section", "address_space", "string",
    ],
    "if_statement": ["else_clause", "payload"],
    "while_statement": ["else_clause", "payload", "block_label"],
    "for_statement": ["else_clause", "payload", "block_label"],
    "switch_expression": ["block_label"],
    "block_expression": ["block_label"],
    "test_declaration": ["string", "identifier"],
    "errdefer_statement": ["payload"],
  },
  optional_fields: {
    "variable_declaration": ["type"],
    "function_declaration": ["body"],
  },
  nonempty_ellipsis: [],
  unordered_children: { "switch_expression": "switch_case" },
  sequences: ["source_file", "block"],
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
    // Statements and blocks.
    {
      before: "",
      after: "",
      prefix: "fn _() void {\n",
      suffix: "\n}",
      select: Body("function_declaration"),
    },
    // Incomplete control-flow headers: `if ($C)`, `while ($C)`, `for ($X)`.
    {
      before: "if",
      after: "",
      prefix: "fn _() void {\n",
      suffix: " { ... }\n}",
      select: Body("function_declaration"),
    },
    {
      before: "while",
      after: "",
      prefix: "fn _() void {\n",
      suffix: " { ... }\n}",
      select: Body("function_declaration"),
    },
    {
      before: "for",
      after: "",
      prefix: "fn _() void {\n",
      suffix: " { ... }\n}",
      select: Body("function_declaration"),
    },
    // `if` expressions without trailing `;`: `if ($C) $A else $B`.
    {
      before: "if",
      after: "",
      prefix: "fn _() void {\n_ = ",
      suffix: ";\n}",
      select: Kind("if_expression"),
    },
    // Expressions and statements without trailing `;`.
    {
      before: "",
      after: "",
      prefix: "fn _() void {\n",
      suffix: ";\n}",
      select: Body("function_declaration"),
    },
    // Top-level declarations.
    { before: "", after: "", prefix: "", suffix: "", select: Whole, },
    // Top-level variable declarations without trailing `;`.
    { before: "", after: "", prefix: "", suffix: ";", select: Whole, },
    // Incomplete headers inside a function: `if ($C)`, `while ($C)`, `switch ($X)`.
    {
      before: "",
      after: "",
      prefix: "fn _() void {\n",
      suffix: " { ... }\n}",
      select: Body("function_declaration"),
    },
    // Top-level incomplete headers: `fn $F(...) $T`, `test "..."`.
    { before: "", after: "", prefix: "", suffix: " { ... }", select: Whole, },
    // Switch case: `$P => $E`.
    {
      before: "",
      after: "",
      prefix: "fn _() void {\n_ = switch (_) {\n",
      suffix: ",\n};\n}",
      select: Kind("switch_case"),
    },
    {
      before: "",
      after: "",
      prefix: "fn _() void {\n_ = switch (_) {\n",
      suffix: "\n};\n}",
      select: Kind("switch_case"),
    },
  ],
}

///|
/// The content of `"..."` and `\\...` multiline string literals.
fn string_content(kind : String, text : BytesView) -> (Int32, Int32)? {
  let length = text.length()
  match kind {
    "string" if length >= 2 && text[0] == b'"' && text[length - 1] == b'"' =>
      Some((1, length - 1))
    "multiline_string" if text.has_prefix(b"\\\\") => Some((2, length))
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
/// Strings, multiline strings, comments, char literals and identifiers.
fn literal_at(text : String, start : Int32) -> @lint.Literal? {
  fn line_end() -> Int32 {
    match text.clamped_view(start~).find("\n") {
      Some(length) => start + length
      None => text.length()
    }
  }

  match text.clamped_view(start~) {
    ['"', ..] => {
      let (end, closed) = quoted_end(text, start, '"')
      Some(
        StringLiteral(
          end~,
          content_start=start + 1,
          content_end=if closed { end - 1 } else { end },
          simple=closed,
        ),
      )
    }
    ['\\', '\\', ..] | ['/', '/', ..] => Some(Opaque(line_end()))
    ['@', '"', ..] => Some(Opaque(quoted_end(text, start + 1, '"').0))
    ['\'', ..] => Some(Opaque(quoted_end(text, start, '\'').0))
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
priv enum Items {
  Statements
  Cases
  Fields
  Exprs
}

///|
/// The `...` among statements, switch cases, and struct/enum/union fields.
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
      if word.has_prefix("//") {
        i = end
        continue
      }
      match word {
        "switch" => next = Cases
        "struct" | "enum" | "union" => next = Fields
        "fn"
        | "if"
        | "else"
        | "while"
        | "for"
        | "test"
        | "defer"
        | "errdefer"
        | "comptime" => next = Statements
        _ => ()
      }
      starts = false
      i = end
      continue
    }
    match text[i] {
      '.' if i + 1 < text.length() && text[i + 1] == '{' => {
        next = Exprs
        starts = false
      }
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
              if after is ([] | ['\n' | '}' | '/', ..]) {
                Some(("", ";"))
              } else {
                None
              }
            Cases =>
              if after is ([] | ['\n' | ',' | '}' | '/', ..]) {
                Some(("", " => {}"))
              } else {
                None
              }
            Fields =>
              if after is [',', ..] {
                Some(("", ": u8"))
              } else if after is ([] | ['\n' | ';' | '}' | '/', ..]) {
                Some(("", ": u8,"))
              } else {
                None
              }
            Exprs => None
          }
          if starts && form is Some((before, after)) {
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
