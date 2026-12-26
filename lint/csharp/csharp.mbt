///|
/// C#, as seen by the linter.
pub let csharp : @lint.Language = {
  name: "csharp",
  aliases: ["c#", "c-sharp", "cs"],
  grammars: [("cs", @tree_sitter_c_sharp.language)],
  pattern_grammar: @tree_sitter_c_sharp.language,
  wrappers: ["compilation_unit", "global_statement", "expression_statement"],
  parentheses: [
    "parenthesized_expression", "parenthesized_pattern", "parenthesized_variable_designation",
  ],
  separators: [",", ";"],
  token_prefixes: Map([]),
  atoms: ["character_literal"],
  renamed_kinds: { "local_function_statement": "method_declaration" },
  kind_classes: Map([]),
  string_content,
  canonical_text,
  optional_children: {
    "if_statement": ["else"],
    "class_declaration": [
      "attribute_list", "modifier", "type_parameter_list", "base_list", "type_parameter_constraints_clause",
      "declaration_list",
    ],
    "struct_declaration": [
      "attribute_list", "modifier", "type_parameter_list", "base_list", "type_parameter_constraints_clause",
      "declaration_list",
    ],
    "interface_declaration": [
      "attribute_list", "modifier", "type_parameter_list", "base_list", "type_parameter_constraints_clause",
      "declaration_list",
    ],
    "record_declaration": [
      "attribute_list", "modifier", "type_parameter_list", "base_list", "type_parameter_constraints_clause",
      "declaration_list",
    ],
    "enum_declaration": ["attribute_list", "modifier", "base_list"],
    "method_declaration": [
      "attribute_list", "modifier", "type_parameter_list", "type_parameter_constraints_clause",
      "block", "arrow_expression_clause",
    ],
    "constructor_declaration": [
      "attribute_list", "modifier", "constructor_initializer",
    ],
    "property_declaration": ["attribute_list", "modifier"],
    "field_declaration": ["attribute_list", "modifier"],
    "local_declaration_statement": ["modifier"],
    "local_function_statement": [
      "modifier", "type_parameter_list", "type_parameter_constraints_clause",
    ],
    "try_statement": ["finally_clause"],
    "lambda_expression": ["modifier"],
  },
  optional_fields: {
    "if_statement": ["alternative"],
    "method_declaration": ["body"],
  },
  nonempty_ellipsis: [],
  unordered_children: {
    "switch_body": "switch_section",
    "switch_expression": "switch_expression_arm",
  },
  sequences: ["compilation_unit", "block", "declaration_list", "switch_section"],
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
    // Catch clause: `catch ($T $E) { ... }`.
    {
      before: "catch",
      after: "",
      prefix: "void _() {\ntry {} ",
      suffix: "\n}",
      select: Kind("catch_clause"),
    },
    // Statements and blocks.
    {
      before: "",
      after: "",
      prefix: "void _() {\n",
      suffix: "\n}",
      select: Body("method_declaration"),
    },
    // Incomplete control-flow headers: `if ($C)`, `while ($C)`, `for (...)`, `foreach (...)`.
    {
      before: "if",
      after: "",
      prefix: "void _() {\n",
      suffix: " { ... }\n}",
      select: Body("method_declaration"),
    },
    {
      before: "while",
      after: "",
      prefix: "void _() {\n",
      suffix: " { ... }\n}",
      select: Body("method_declaration"),
    },
    {
      before: "for",
      after: "",
      prefix: "void _() {\n",
      suffix: " { ... }\n}",
      select: Body("method_declaration"),
    },
    {
      before: "foreach",
      after: "",
      prefix: "void _() {\n",
      suffix: " { ... }\n}",
      select: Body("method_declaration"),
    },
    // Top-level declarations (class, struct, interface, record, enum, namespace, using).
    { before: "", after: "", prefix: "", suffix: "", select: Whole, },
    // Incomplete type headers: `class $C`, `struct $S`, `interface $I`, `record $R`.
    {
      before: "class",
      after: "",
      prefix: "",
      suffix: " { ... }",
      select: Whole,
    },
    {
      before: "struct",
      after: "",
      prefix: "",
      suffix: " { ... }",
      select: Whole,
    },
    {
      before: "interface",
      after: "",
      prefix: "",
      suffix: " { ... }",
      select: Whole,
    },
    {
      before: "record",
      after: "",
      prefix: "",
      suffix: " { ... }",
      select: Whole,
    },
    // Expressions: `object _() => <expr>;`.
    {
      before: "",
      after: "",
      prefix: "object _() =>\n",
      suffix: "\n;",
      select: Body("method_declaration"),
    },
    // Statements without trailing `;`: `return $X`, `a(); b()`.
    {
      before: "",
      after: "",
      prefix: "void _() {\n",
      suffix: ";\n}",
      select: Body("method_declaration"),
    },
    // Class/struct/interface members.
    {
      before: "",
      after: "",
      prefix: "class _ {\n",
      suffix: "\n}",
      select: Body("class_declaration"),
    },
    // Incomplete headers inside a method: `if ($C)`, `while ($C)`, `for (...)`.
    {
      before: "",
      after: "",
      prefix: "void _() {\n",
      suffix: " { ... }\n}",
      select: Body("method_declaration"),
    },
    // Incomplete top-level headers: `class $C`, `namespace $N`.
    { before: "", after: "", prefix: "", suffix: " { ... }", select: Whole, },
    // Incomplete method header: `public void $M(...)`.
    {
      before: "",
      after: "",
      prefix: "class _ {\n",
      suffix: " { ... }\n}",
      select: Body("class_declaration"),
    },
    // Switch section: `case $V: ...`.
    {
      before: "",
      after: "",
      prefix: "void _() {\nswitch (_) {\n",
      suffix: "\n}\n}",
      select: Kind("switch_section"),
    },
    // Switch expression arm: `$P => $E`.
    {
      before: "",
      after: "",
      prefix: "object _() => _ switch {\n",
      suffix: "\n};",
      select: Kind("switch_expression_arm"),
    },
  ],
}

///|
/// The content of `"..."`, `@"..."`, and `"""..."""` string literals.
fn string_content(kind : String, text : BytesView) -> (Int32, Int32)? {
  let length = text.length()
  match kind {
    "string_literal" if length >= 2 &&
      text[0] == b'"' &&
      text[length - 1] == b'"' => Some((1, length - 1))
    "verbatim_string_literal" if length >= 3 &&
      text[0] == b'@' &&
      text[1] == b'"' &&
      text[length - 1] == b'"' => Some((2, length - 1))
    "raw_string_literal" if length >= 6 && text[0] == b'"' => {
      let mut quotes = 0
      while quotes < length && text[quotes] == b'"' {
        quotes += 1
      }
      if quotes >= 3 && length >= quotes * 2 {
        Some((quotes, length - quotes))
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
    "integer_literal" | "real_literal" => @lint.canonical_number(text)
    _ => text
  }
}

///|
fn is_name_char(c : UInt16) -> Bool {
  c is ('a'..<='z' | 'A'..<='Z' | '0'..<='9' | '_' | 0x80..<=0xFFFF)
}

///|
/// Strings, verbatim/raw/interpolated strings, comments, chars and identifiers.
fn literal_at(text : String, start : Int32) -> @lint.Literal? {
  fn line_end() -> Int32 {
    match text.clamped_view(start~).find("\n") {
      Some(length) => start + length
      None => text.length()
    }
  }

  match text.clamped_view(start~) {
    ['"', '"', '"', ..] => {
      let mut quotes = 0
      while start + quotes < text.length() && text[start + quotes] == '"' {
        quotes += 1
      }
      let content_start = start + quotes
      let close = "\"".repeat(quotes)
      match text.clamped_view(start=content_start).find(close) {
        Some(length) =>
          Some(
            StringLiteral(
              end=content_start + length + quotes,
              content_start~,
              content_end=content_start + length,
              simple=false,
            ),
          )
        None => Some(Opaque(text.length()))
      }
    }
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
    ['@', '"', ..] => {
      let (end, closed) = verbatim_end(text, start + 1)
      Some(
        StringLiteral(
          end~,
          content_start=start + 2,
          content_end=if closed { end - 1 } else { end },
          simple=false,
        ),
      )
    }
    ['$', '"', ..] => Some(Opaque(interpolated_end(text, start + 1, false)))
    ['$', '@', '"', ..] | ['@', '$', '"', ..] =>
      Some(Opaque(interpolated_end(text, start + 2, true)))
    ['/', '/', ..] => Some(Opaque(line_end()))
    ['/', '*', .. rest] =>
      Some(
        Opaque(
          match rest.find("*/") {
            Some(length) => start + length + 4
            None => text.length()
          },
        ),
      )
    ['\'', ..] => {
      let (end, _) = quoted_end(text, start, '\'')
      Some(Opaque(end))
    }
    ['@', c, ..] if is_name_char(c.to_int().to_uint16()) => {
      // Verbatim identifier `@class`.
      let mut end = start + 2
      while end < text.length() && is_name_char(text[end]) {
        end += 1
      }
      Some(Opaque(end))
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
/// The end of `@"..."` starting at the opening `"`. `""` is an escaped quote.
fn verbatim_end(text : String, start : Int32) -> (Int32, Bool) {
  let mut i = start + 1
  while i < text.length() {
    if text[i] == '"' {
      if i + 1 < text.length() && text[i + 1] == '"' {
        i += 2
      } else {
        return (i + 1, true)
      }
    } else {
      i += 1
    }
  }
  (text.length(), false)
}

///|
/// The end of an interpolated string starting at the opening `"`.
fn interpolated_end(text : String, start : Int32, verbatim : Bool) -> Int32 {
  let mut i = start + 1
  while i < text.length() {
    let c = text[i]
    if !verbatim && c == '\\' {
      i += 2
    } else if verbatim &&
      c == '"' &&
      i + 1 < text.length() &&
      text[i + 1] == '"' {
      i += 2
    } else if c == '"' {
      return i + 1
    } else if c == '{' {
      if i + 1 < text.length() && text[i + 1] == '{' {
        i += 2
      } else {
        i += 1
        let mut depth = 1
        while i < text.length() && depth > 0 {
          match literal_at(text, i) {
            Some(Opaque(end) | StringLiteral(end~, ..)) if end > i => {
              i = end
              continue
            }
            _ => ()
          }
          if text[i] == '{' {
            depth += 1
          } else if text[i] == '}' {
            depth -= 1
          }
          i += 1
        }
      }
    } else {
      i += 1
    }
  }
  text.length()
}

///|
priv enum Items {
  Statements
  Members
  SwitchExpr
  Exprs
}

///|
/// The `...` among statements, class/struct members, and switch expression arms.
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
        "class" | "struct" | "interface" | "record" => next = Members
        "enum" => next = Exprs
        "switch" =>
          next = if text.clamped_view(start=end).trim_start() is ['{', ..] {
            SwitchExpr
          } else {
            Statements
          }
        "if"
        | "else"
        | "while"
        | "for"
        | "foreach"
        | "do"
        | "try"
        | "catch"
        | "finally"
        | "using"
        | "lock"
        | "fixed"
        | "unsafe"
        | "checked"
        | "unchecked"
        | "namespace" => next = Statements
        _ => ()
      }
      starts = false
      i = end
      continue
    }
    match text[i] {
      '=' => {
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
      ';' | '\n' | ':' => starts = true
      ' ' | '\t' | '\r' => ()
      _ =>
        if text.clamped_view(start=i).has_prefix("...") {
          let after = text.clamped_view(start=i + 3).trim_start(chars=" \t\r")
          let form = match inside {
            Statements =>
              if after is [';', ..] {
                Some(("", "()"))
              } else if after is ([] | ['\n' | '}' | '/', ..]) {
                Some(("", "();"))
              } else {
                None
              }
            Members =>
              if after is ([] | ['\n' | ';' | '}' | '/', ..]) {
                Some(("", " _() {}"))
              } else {
                None
              }
            SwitchExpr =>
              if after is ([] | ['\n' | ',' | '}' | '/', ..]) {
                Some(("", " => _"))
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
