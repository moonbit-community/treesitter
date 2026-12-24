///|
/// MoonBit, as seen by the linter.
pub let moonbit : @lint.Language = {
  name: "moonbit",
  aliases: ["mbt"],
  grammars: [
    ("mbt", @tree_sitter_moonbit.language),
    ("mbti", @tree_sitter_moonbit.language),
    ("mbtx", @tree_sitter_moonbit.language),
  ],
  pattern_grammar: @tree_sitter_moonbit.language,
  wrappers: [
    "structure", "argument", "atomic_expression", "atomic_pattern", "literal",
  ],
  parentheses: [
    "parenthesized_expression", "parenthesized_pattern", "parenthesized_type",
  ],
  // `try f() catch { ... }` is `f() catch { ... }`.
  separators: [",", ";", "try"],
  token_prefixes: {
    "accessor": ".",
    "dot_lowercase_identifier": ".",
    "dot_uppercase_identifier": ".",
    "dot_dot_identifier": "..",
    "package_identifier": "@",
  },
  // Their parts are tokens without a name or text without meaning.
  atoms: [
    "accessor", "byte_literal", "bytes_literal", "char_literal", "dot_dot_identifier",
    "float_literal", "regex_literal",
  ],
  renamed_kinds: {
    // The same at the top level and in a block.
    "value_definition": "let_expression",
    "let_mut_expression": "let_expression",
    "named_lambda_expression": "function_definition",
    "named_matrix_expression": "function_definition",
  },
  kind_classes: {
    "accessor": "lowercase_identifier",
    "dot_lowercase_identifier": "lowercase_identifier",
    "dot_uppercase_identifier": "uppercase_identifier",
    "dot_dot_identifier": "lowercase_identifier",
  },
  string_content,
  canonical_text,
  optional_children: {
    "let_expression": ["attributes", "visibility", "mut", "type_annotation"],
    "const_definition": ["attributes", "pub", "type_annotation"],
    "function_definition": [
      "attributes", "declare", "visibility", "async", "type_parameters", "->", "return_type",
      "error_annotation", "where_clause",
      // A pattern without a body also matches definitions.
       "block_expression",
    ],
    "anonymous_lambda_expression": [
      "async", "->", "return_type", "error_annotation",
    ],
    "anonymous_matrix_lambda_expression": ["async"],
    "impl_definition": [
      "attributes", "visibility", "type_parameters", "fn", "->", "return_type", "error_annotation",
    ],
    "impl_declaration": ["attributes", "visibility", "type_parameters"],
    "test_definition": ["attributes", "async", "string_literal", "parameters"],
    "struct_definition": [
      "attributes", "visibility", "type_parameters", "derive_directive",
    ],
    "tuple_struct_definition": [
      "attributes", "visibility", "type_parameters", "derive_directive",
    ],
    "struct_field_declaration": ["attributes", "visibility", "mutability"],
    "enum_constructor": ["attributes"],
    "enumview_definition": ["attributes", "visibility", "type_parameters"],
    "enum_definition": [
      "attributes", "visibility", "type_parameters", "derive_directive",
    ],
    "error_type_definition": ["attributes", "visibility", "derive_directive"],
    "type_definition": [
      "attributes", "visibility", "type_parameters", "derive_directive",
    ],
    "type_alias_definition": ["attributes", "visibility"],
    "trait_definition": ["attributes", "visibility"],
    "trait_method_declaration": ["attributes", "async", "error_annotation"],
    "using_declaration": ["attributes", "visibility"],
    "if_expression": ["else_clause"],
    "guard_expression": ["guard_else_expression"],
    "guard_let_expression": ["guard_let_else_expression"],
    "while_expression": ["loop_label", "else_clause", "nobreak_clause"],
    "loop_expression": ["loop_label"],
    "for_expression": [
      "loop_label", "else_clause", "nobreak_clause", "where_clause",
    ],
    "for_in_expression": [
      "loop_label", "else_clause", "nobreak_clause", "where_clause",
    ],
    "try_catch_clause": ["noraise_clause"],
  },
  optional_fields: Map([]),
  nonempty_ellipsis: [],
  unordered_children: {
    "match_expression": "case_clause",
    "try_catch_clause": "case_clause",
    "noraise_clause": "case_clause",
    "guard_let_else_expression": "case_clause",
    "loop_expression": "matrix_case_clause",
    "anonymous_matrix_lambda_expression": "matrix_case_clause",
    "lexmatch_expression": "lexmatch_case_clause",
    "lexscan_expression": "lexscan_case_clause",
  },
  sequences: ["structure", "block_expression"],
  calls: {
    // The parenthesis is before the arguments, too.
    calls: {
      "arguments": 1,
      "dot_apply_expression": 3,
      "dot_dot_apply_expression": 3,
    },
    // `x=1`, `x?=1`, `x~` and `x?`.
    labeled_arguments: [
      "labelled_argument", "optional_argument", "label", "optional_label",
    ],
    label: "lowercase_identifier",
    optional_marker: "optional_label",
    constructors: [],
    tuple: "tuple_expression",
  },
  type_constraints: ["constraint_expression"],
  soft_keywords: [],
  literal_at,
  ellipsis_items,
  capitalized_after: ["const"],
  dotted_modules: false,
  // Of `moon.pkg` files. `f(x: 1)` is not a call in a program.
  foreign_kinds: ["package_statement"],
  // In a pattern, `$C($X)` is a constructor and not `u16le(x)`.
  fixed_names: ["bitstring_constructor"],
  contexts: [
    // Statements and expressions. At the top level, `f()` would be read as a
    // part of a `moon.pkg` file.
    {
      before: "",
      after: "",
      prefix: "test {\n",
      suffix: "\n}",
      select: Body("test_definition"),
    },
    // Definitions.
    { before: "", after: "", prefix: "", suffix: "", select: Whole, },
    // if $C
    // fn $F(...)
    // match $X
    {
      before: "",
      after: "",
      prefix: "test {\n",
      suffix: " { ... }\n}",
      select: Body("test_definition"),
    },
    // pub fn $F(...)
    { before: "", after: "", prefix: "", suffix: " { ... }", select: Whole, },
    // Some($P) => $E
    {
      before: "",
      after: "",
      prefix: "test {\nmatch _ {\n",
      suffix: "\n}\n}",
      select: Kind("case_clause"),
    },
  ],
}

///|
/// The content of `"..."` and of a multi-line string without interpolation.
fn string_content(kind : String, text : BytesView) -> (Int32, Int32)? {
  let length = text.length()
  match kind {
    "string_literal" if length >= 2 => Some((1, length - 1))
    "multiline_string_literal" if text.has_prefix(b"#|") &&
      text.find(b"$|") is None => Some((2, length))
    _ => None
  }
}

///|
fn canonical_text(kind : String, text : String) -> String {
  match kind {
    "integer_literal" | "double_literal" | "float_literal" =>
      @lint.canonical_number(text)
    _ => text
  }
}

///|
fn is_name_char(c : UInt16) -> Bool {
  c is ('a'..<='z' | 'A'..<='Z' | '0'..<='9' | '_' | 0x80..<=0xFFFF)
}

///|
/// Strings, comments, characters and identifiers in pattern text.
fn literal_at(text : String, start : Int32) -> @lint.Literal? {
  fn line_end() -> Int32 {
    match text.clamped_view(start~).find("\n") {
      Some(length) => start + length
      None => text.length()
    }
  }

  match text.clamped_view(start~) {
    ['"', ..] => {
      let (end, simple) = string_end(text, start)
      Some(
        StringLiteral(
          end~,
          content_start=start + 1,
          content_end=if end - 1 > start { end - 1 } else { end },
          simple~,
        ),
      )
    }
    // Comments, and the lines of multi-line strings.
    ['/', '/', ..] | ['#' | '$', '|', ..] => Some(Opaque(line_end()))
    ['/', '*', .. rest] =>
      Some(
        Opaque(
          match rest.find("*/") {
            Some(length) => start + length + 4
            None => text.length()
          },
        ),
      )
    ['\'', ..] => character_end(text, start).map(end => Opaque(end))
    [c, ..] if is_name_char(c.to_int().to_uint16()) => {
      let mut end = start + 1
      while end < text.length() && is_name_char(text[end]) {
        end += 1
      }
      let word = text.clamped_view(start~, end~)
      // `b"..."`, `re"..."` and `b'x'`.
      match text.clamped_view(start=end) {
        ['"', ..] if word is ("b" | "re" | "reb") =>
          Some(Opaque(string_end(text, end).0))
        ['\'', ..] if word == "b" =>
          Some(Opaque(character_end(text, end).unwrap_or(end)))
        _ => Some(Opaque(end))
      }
    }
    _ => None
  }
}

///|
/// The end of the string literal at `start`, and whether it is closed and has
/// no interpolation.
fn string_end(text : String, start : Int32) -> (Int32, Bool) {
  let mut simple = true
  let mut i = start + 1
  while i < text.length() {
    match text.clamped_view(start=i) {
      ['\\', '{', ..] => {
        // The code can have strings and braces.
        simple = false
        i += 2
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
      ['\\', ..] => i += 2
      ['"', ..] => return (i + 1, simple)
      _ => i += 1
    }
  }
  (text.length(), false)
}

///|
/// The end of `'x'` or `'\n'` at `start`.
fn character_end(text : String, start : Int32) -> Int32? {
  let mut i = start + 1
  if i < text.length() && text[i] == '\\' {
    i += 1
  }
  i += 1
  // The longest is `'\u{10FFFF}'`, and one may have two units.
  while i < text.length() && i < start + 12 && text[i] != '\n' {
    if text[i] == '\'' {
      return Some(i + 1)
    }
    i += 1
  }
  None
}

///|
/// What is in some braces.
priv enum Items {
  /// Statements or fields, for which a name can stand.
  Names
  /// The cases of `match` and the like.
  Cases
  Fields
  Constructors
  Methods
}

///|
/// The `...` among cases, fields, constructors and methods.
fn ellipsis_items(text : String) -> Array[@lint.EllipsisItem] {
  let result = []
  // Around the current place: what the braces have, and what the next ones will
  // have according to the keyword before them.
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
        "match" | "catch" | "noraise" | "loop" | "lexmatch" | "lexscan" =>
          next = Cases
        // `fn { ... }`, unlike `fn f() { ... }`.
        "fn" =>
          next = if text.clamped_view(start=end).trim_start() is ['{', ..] {
            Cases
          } else {
            Names
          }
        "struct" => next = Fields
        "enum" | "enumview" | "extenum" | "suberror" => next = Constructors
        "trait" => next = Methods
        "if" | "else" | "while" | "for" | "nobreak" | "test" | "impl" =>
          next = Names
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
            Cases => Some(("", " => _"))
            Fields => Some(("", " : Int"))
            Constructors => Some(("M", ""))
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
