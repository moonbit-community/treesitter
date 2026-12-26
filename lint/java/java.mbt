///|
/// Java, as seen by the linter.
pub let java : @lint.Language = {
  name: "java",
  aliases: [],
  grammars: [("java", @tree_sitter_java.language)],
  pattern_grammar: @tree_sitter_java.language,
  wrappers: ["program", "expression_statement"],
  parentheses: ["parenthesized_expression"],
  separators: [",", ";"],
  token_prefixes: Map([]),
  atoms: ["character_literal"],
  renamed_kinds: {
    "switch_rule": "switch_block_statement_group",
    "local_variable_declaration": "field_declaration",
  },
  kind_classes: {
    "type_identifier": "identifier",
    "binary_integer_literal": "integer_literal",
    "decimal_integer_literal": "integer_literal",
    "hex_integer_literal": "integer_literal",
    "octal_integer_literal": "integer_literal",
    "decimal_floating_point_literal": "floating_point_literal",
    "hex_floating_point_literal": "floating_point_literal",
  },
  string_content,
  canonical_text,
  optional_children: {
    "if_statement": ["else"],
    "class_declaration": [
      "modifiers", "type_parameters", "superclass", "super_interfaces", "permits",
    ],
    "interface_declaration": [
      "modifiers", "type_parameters", "extends_interfaces", "permits",
    ],
    "enum_declaration": ["modifiers", "super_interfaces"],
    "record_declaration": ["modifiers", "type_parameters", "super_interfaces"],
    "method_declaration": [
      "modifiers", "type_parameters", "throws", "annotation", "marker_annotation",
      "block",
    ],
    "constructor_declaration": ["modifiers", "type_parameters", "throws"],
    "field_declaration": ["modifiers"],
    "local_variable_declaration": ["modifiers"],
    "formal_parameter": ["modifiers"],
    "enhanced_for_statement": ["modifiers"],
    "method_invocation": ["type_arguments"],
    "object_creation_expression": ["type_arguments"],
    "try_statement": ["finally_clause"],
    "try_with_resources_statement": ["finally_clause"],
  },
  optional_fields: {
    "if_statement": ["alternative"],
    "method_declaration": ["body"],
  },
  nonempty_ellipsis: [],
  unordered_children: { "switch_block": "switch_block_statement_group" },
  sequences: [
    "program", "block", "class_body", "interface_body", "constructor_body", "switch_block_statement_group",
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
      prefix: "void __() {\ntry {} ",
      suffix: "\n}",
      select: Kind("catch_clause"),
    },
    // Statements and blocks.
    {
      before: "",
      after: "",
      prefix: "void __() {\n",
      suffix: "\n}",
      select: Body("method_declaration"),
    },
    // Incomplete control-flow headers: `if ($C)`, `while ($C)`, `for (...)`.
    {
      before: "if",
      after: "",
      prefix: "void __() {\n",
      suffix: " { ... }\n}",
      select: Body("method_declaration"),
    },
    {
      before: "while",
      after: "",
      prefix: "void __() {\n",
      suffix: " { ... }\n}",
      select: Body("method_declaration"),
    },
    {
      before: "for",
      after: "",
      prefix: "void __() {\n",
      suffix: " { ... }\n}",
      select: Body("method_declaration"),
    },
    // Expressions and statements without trailing `;`.
    {
      before: "",
      after: "",
      prefix: "void __() {\n",
      suffix: ";\n}",
      select: Body("method_declaration"),
    },
    // Top-level declarations (class, interface, enum, record, import, package).
    { before: "", after: "", prefix: "", suffix: "", select: Whole, },
    // Class members (methods, fields, constructors).
    {
      before: "",
      after: "",
      prefix: "class __ {\n",
      suffix: "\n}",
      select: Body("class_declaration"),
    },
    // Incomplete headers inside a method: `if ($C)`, `while ($C)`, `for (...)`.
    {
      before: "",
      after: "",
      prefix: "void __() {\n",
      suffix: " { ... }\n}",
      select: Body("method_declaration"),
    },
    // Incomplete top-level declaration headers: `class $C`, `interface $I`.
    { before: "", after: "", prefix: "", suffix: " { ... }", select: Whole, },
    // Incomplete method header: `public void $M(...)`.
    {
      before: "",
      after: "",
      prefix: "class __ {\n",
      suffix: " { ... }\n}",
      select: Body("class_declaration"),
    },
    // Switch case group or rule.
    {
      before: "",
      after: "",
      prefix: "void __() {\nswitch (__) {\n",
      suffix: "\n}\n}",
      select: Kind("switch_block_statement_group"),
    },
  ],
}

///|
/// The content of `"..."` and `"""..."""` string literals.
fn string_content(kind : String, text : BytesView) -> (Int32, Int32)? {
  let length = text.length()
  match kind {
    "string_literal" if length >= 6 &&
      text.has_prefix(b"\"\"\"") &&
      text.has_suffix(b"\"\"\"") => Some((3, length - 3))
    "string_literal" if length >= 2 &&
      text[0] == b'"' &&
      text[length - 1] == b'"' => Some((1, length - 1))
    _ => None
  }
}

///|
fn canonical_text(kind : String, text : String) -> String {
  match kind {
    "binary_integer_literal"
    | "decimal_integer_literal"
    | "hex_integer_literal"
    | "octal_integer_literal"
    | "decimal_floating_point_literal"
    | "hex_floating_point_literal" => @lint.canonical_number(text)
    _ => text
  }
}

///|
fn is_name_char(c : UInt16) -> Bool {
  c is ('a'..<='z' | 'A'..<='Z' | '0'..<='9' | '_' | 0x80..<=0xFFFF)
}

///|
/// Strings, text blocks, comments, char literals and identifiers in pattern text.
fn literal_at(text : String, start : Int32) -> @lint.Literal? {
  fn line_end() -> Int32 {
    match text.clamped_view(start~).find("\n") {
      Some(length) => start + length
      None => text.length()
    }
  }

  match text.clamped_view(start~) {
    ['"', '"', '"', .. rest] =>
      match rest.find("\"\"\"") {
        Some(length) =>
          Some(
            StringLiteral(
              end=start + 3 + length + 3,
              content_start=start + 3,
              content_end=start + 3 + length,
              simple=false,
            ),
          )
        None => Some(Opaque(text.length()))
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
  Members
  Exprs
}

///|
/// The `...` among statements and class/interface members.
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
        "class" | "interface" | "record" => next = Members
        "enum" => next = Exprs
        "if"
        | "else"
        | "while"
        | "for"
        | "do"
        | "switch"
        | "try"
        | "catch"
        | "finally"
        | "synchronized" => next = Statements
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
              if after is ([] | ['\n' | '}' | '/', ..]) {
                Some(("", ";"))
              } else {
                None
              }
            Members =>
              if after is [';', ..] {
                Some(("", " _"))
              } else if after is ([] | ['\n' | '}' | '/', ..]) {
                Some(("", " _;"))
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
