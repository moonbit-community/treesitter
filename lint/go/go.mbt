///|
/// Go, as seen by the linter.
pub let go : @lint.Language = {
  name: "go",
  aliases: ["golang"],
  grammars: [("go", @tree_sitter_go.language)],
  pattern_grammar: @tree_sitter_go.language,
  wrappers: [
    "source_file", "expression_statement", "literal_element", "expression_list",
  ],
  parentheses: ["parenthesized_expression", "parenthesized_type"],
  separators: [",", ";"],
  token_prefixes: Map([]),
  atoms: ["rune_literal", "float_literal", "imaginary_literal"],
  renamed_kinds: Map([]),
  kind_classes: {
    "field_identifier": "identifier",
    "package_identifier": "identifier",
    "type_identifier": "identifier",
  },
  string_content,
  canonical_text,
  optional_children: {
    "if_statement": ["else"],
    "function_declaration": ["type_parameter_list", "block"],
    "method_declaration": ["block"],
    "type_spec": ["type_parameter_list"],
    "type_alias": ["type_parameter_list"],
    "field_declaration": ["interpreted_string_literal", "raw_string_literal"],
    "call_expression": ["type_arguments"],
    "expression_switch_statement": ["default_case"],
    "type_switch_statement": ["default_case"],
    "select_statement": ["default_case"],
  },
  optional_fields: {
    "if_statement": ["alternative", "initializer"],
    "function_declaration": ["result", "type_parameters", "body"],
    "method_declaration": ["result", "body"],
    "func_literal": ["result"],
    "var_spec": ["type"],
    "const_spec": ["type"],
    "expression_switch_statement": ["initializer"],
    "type_switch_statement": ["initializer"],
    "field_declaration": ["tag"],
  },
  nonempty_ellipsis: [],
  unordered_children: {
    "expression_switch_statement": "expression_case",
    "type_switch_statement": "type_case",
    "select_statement": "communication_case",
  },
  sequences: ["source_file", "block", "statement_list"],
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
      prefix: "func _() {\n",
      suffix: "\n}",
      select: Body("function_declaration"),
    },
    // Top-level declarations.
    { before: "", after: "", prefix: "", suffix: "", select: Whole, },
    // Incomplete headers: `if $C`, `for $X`, `switch $X`.
    {
      before: "",
      after: "",
      prefix: "func _() {\n",
      suffix: " { ... }\n}",
      select: Body("function_declaration"),
    },
    // Top-level incomplete headers: `func $F(...)`, `func ($R $T) $M(...)`.
    { before: "", after: "", prefix: "", suffix: " { ... }", select: Whole, },
    // Case clauses: `case $V: ...` or `default: ...`.
    {
      before: "",
      after: "",
      prefix: "func _() {\nswitch {\n",
      suffix: "\n}\n}",
      select: Kind("expression_case"),
    },
    {
      before: "",
      after: "",
      prefix: "func _() {\nswitch {\n",
      suffix: "\n}\n}",
      select: Kind("default_case"),
    },
    // Keyed struct/map elements: `InsecureSkipVerify: true`.
    {
      before: "",
      after: "",
      prefix: "func _() {\n_ = T{\n",
      suffix: "\n}\n}",
      select: Kind("keyed_element"),
    },
  ],
}

///|
/// The content of `"..."` and `` `...` `` string literals.
fn string_content(kind : String, text : BytesView) -> (Int32, Int32)? {
  let length = text.length()
  match kind {
    "interpreted_string_literal" if length >= 2 &&
      text[0] == b'"' &&
      text[length - 1] == b'"' => Some((1, length - 1))
    "raw_string_literal" if length >= 2 &&
      text[0] == b'`' &&
      text[length - 1] == b'`' => Some((1, length - 1))
    _ => None
  }
}

///|
fn canonical_text(kind : String, text : String) -> String {
  match kind {
    "int_literal" | "float_literal" => @lint.canonical_number(text)
    _ => text
  }
}

///|
fn is_name_char(c : UInt16) -> Bool {
  c is ('a'..<='z' | 'A'..<='Z' | '0'..<='9' | '_' | 0x80..<=0xFFFF)
}

///|
/// Strings, comments, runes and identifiers in pattern text.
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
    ['`', .. rest] =>
      match rest.find("`") {
        Some(length) => {
          let end = start + 1 + length + 1
          Some(
            StringLiteral(
              end~,
              content_start=start + 1,
              content_end=end - 1,
              simple=false,
            ),
          )
        }
        None => Some(Opaque(text.length()))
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
  Names
  Fields
  Methods
}

///|
/// The `...` among struct fields and interface methods.
fn ellipsis_items(text : String) -> Array[@lint.EllipsisItem] {
  let result = []
  let around : Array[(Items, Items)] = []
  let mut inside = Names
  let mut next = Names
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
        "struct" => next = Fields
        "interface" => next = Methods
        "func" | "if" | "else" | "for" | "switch" | "select" => next = Names
        _ => ()
      }
      starts = false
      i = end
      continue
    }
    match text[i] {
      '{' => {
        around.push((inside, Names))
        inside = next
        next = Names
        starts = true
      }
      '(' | '[' => {
        around.push((inside, next))
        inside = Names
        next = Names
        starts = false
      }
      '}' | ')' | ']' => {
        let (outer, following) = around.pop().unwrap_or((Names, Names))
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
            Names => None
            Fields => Some(("", " int"))
            Methods => Some(("", "()"))
          }
          if starts &&
            after is ([] | ['\n' | ';' | '}' | '/', ..]) &&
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
