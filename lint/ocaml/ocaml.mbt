///|
/// OCaml, as seen by the linter.
pub let ocaml : @lint.Language = {
  name: "ocaml",
  aliases: ["ml"],
  grammars: [
    ("ml", @tree_sitter_ocaml.language_ocaml),
    ("mli", @tree_sitter_ocaml.language_ocaml_interface),
  ],
  pattern_grammar: @tree_sitter_ocaml.language_ocaml,
  wrappers: ["expression_item", "compilation_unit"],
  parentheses: [
    "parenthesized_expression", "parenthesized_pattern", "parenthesized_type", "parenthesized_module_expression",
    "parenthesized_module_type", "parenthesized_class_expression",
  ],
  separators: [";", ",", "|", ";;"],
  atoms: ["character", "attribute_payload", "unit"],
  renamed_kinds: {
    "empty_list": "list_expression",
    "quoted_string": "string",
    "extended_module_path": "module_path",
    // The same in a signature.
    "open_module_signature": "open_module",
    "include_module_type": "include_module",
    "module_type_path": "module_path",
    "module_type_name": "module_name",
  },
  kind_classes: {
    "value_name": "value",
    "value_pattern": "value",
    "label_name": "value",
    "field_name": "value",
  },
  string_content,
  canonical_text,
  optional_children: {
    "if_expression": ["else_clause"],
    "value_definition": ["rec"],
    "let_binding": [":", "item_attribute"],
    "type_definition": ["nonrec"],
    // `[@@...]` after any other definition.
    "class_binding": ["item_attribute"],
    "class_initializer": ["item_attribute"],
    "class_type_binding": ["item_attribute"],
    "exception_definition": ["item_attribute"],
    "external": ["item_attribute"],
    "include_module": ["item_attribute"],
    "inheritance_definition": ["item_attribute"],
    "inheritance_specification": ["item_attribute"],
    "instance_variable_definition": ["item_attribute"],
    "instance_variable_specification": ["item_attribute"],
    "item_extension": ["item_attribute"],
    "kind_definition": ["item_attribute"],
    "method_definition": ["item_attribute"],
    "method_specification": ["item_attribute"],
    "module_binding": ["item_attribute"],
    "module_type_definition": ["item_attribute"],
    "open_module": ["item_attribute"],
    "quoted_item_extension": ["item_attribute"],
    "type_binding": ["item_attribute"],
    "type_parameter_constraint": ["item_attribute"],
    "value_specification": ["item_attribute"],
  },
  optional_fields: { "let_binding": ["type"] },
  nonempty_ellipsis: ["let_binding"],
  unordered_children: {
    "try_expression": "match_case",
    "match_expression": "match_case",
    "function_expression": "match_case",
  },
  sequences: [
    "compilation_unit", "structure", "signature", "sequence_expression",
  ],
  calls: {
    call: "application_expression",
    labeled_argument: "labeled_argument",
    label: "label_name",
    optional_marker: "?",
    constructors: ["constructor_path", "constructor_name", "tag"],
    tuple: "tuple_expression",
  },
  type_constraints: ["typed_expression"],
  // Keywords of OxCaml.
  soft_keywords: ["borrow_", "exclave_", "global_", "kind_", "local_", "stack_"],
  literal_at,
  capitalized_after: ["open", "include", "module", "functor"],
  contexts: [
    // let $X = $E in
    { before: "", after: "in", prefix: "", suffix: " ...", select: None, },
    // try $E
    {
      before: "",
      after: "",
      prefix: "",
      suffix: " with ... -> ...",
      select: None,
    },
    // if $C
    { before: "", after: "", prefix: "", suffix: " then ...", select: None, },
    // | $P -> $E
    {
      before: "|",
      after: "",
      prefix: "function ",
      suffix: "",
      select: Some("match_case"),
    },
  ],
}

///|
/// The content of `"..."` and `{id|...|id}`.
fn string_content(kind : String, text : BytesView) -> (Int32, Int32)? {
  let length = text.length()
  match kind {
    "string" if length >= 2 && text[0] == b'"' && text[length - 1] == b'"' =>
      Some((1, length - 1))
    "string" if length >= 2 && text[0] == b'{' => {
      let mut start = 0
      while start < length && text[start] != b'|' {
        start += 1
      }
      let mut end = length - 1
      while end > start && text[end] != b'|' {
        end -= 1
      }
      if start < end {
        Some((start + 1, end))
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
    // `()` and `begin end`.
    "unit" => "()"
    "number" => canonical_number(text)
    _ =>
      // Raw identifiers.
      if text.has_prefix("\\#") {
        text.clamped_view(start=2).to_owned()
      } else {
        text
      }
  }
}

///|
/// Integers in decimal, keeping the suffix that gives their type: `0x10` and
/// `1_6` are `16`, but `16L` is not. Floats only lose their underscores.
fn canonical_number(text : String) -> String {
  let text = text.replace_all(old="_", new="")
  let (radix, digits) = match text {
    ['0', 'x' | 'X', .. rest] => (16, rest)
    ['0', 'o' | 'O', .. rest] => (8, rest)
    ['0', 'b' | 'B', .. rest] => (2, rest)
    ['0', 'u', .. rest] => (10, rest)
    rest => (10, rest)
  }
  let integer = digits.iter().take_while(c => c.is_ascii_hexdigit()).count()
  if (radix == 10 && digits.contains_any(chars=".eE")) || integer > 1000 {
    // Converting takes quadratic time; nobody writes such numbers twice.
    return text
  }
  let mut value = 0N
  let mut count = 0
  for c in digits {
    let digit = match c {
      '0'..<='9' => c.to_int() - '0'.to_int()
      'a'..<='f' => c.to_int() - 'a'.to_int() + 10
      'A'..<='F' => c.to_int() - 'A'.to_int() + 10
      _ => 99
    }
    if digit >= radix {
      break
    }
    value = value * @bigint.BigInt::from_int(radix) +
      @bigint.BigInt::from_int(digit)
    count += 1
  }
  let rest = digits.clamped_view(start=count)
  // `1.5`, `1e3` and `0x1p3` are not integers.
  if count == 0 || rest is ['.' | 'e' | 'E' | 'p' | 'P', ..] {
    text
  } else {
    // The case of a suffix matters: `1l` and `1L`.
    value.to_string() + rest.to_owned()
  }
}

///|
/// Strings, comments, characters and identifiers in pattern text.
fn literal_at(text : String, start : Int32) -> @lint.Literal? {
  fn at(i : Int32) -> UInt16 {
    if i < text.length() {
      text[i]
    } else {
      0
    }
  }

  let c = at(start)
  if c == '"' {
    let (end, closed) = string_end(text, start)
    return Some(
      StringLiteral(
        end~,
        content_start=start + 1,
        content_end=if closed { end - 1 } else { end },
        simple=closed,
      ),
    )
  }
  if c == '{' {
    return quoted_string(text, start)
  }
  if c == '(' && at(start + 1) == '*' {
    return Some(Opaque(comment_end(text, start)))
  }
  if c == '\'' {
    // 'x' is a character; 'a is a type variable.
    if at(start + 1) == '\\' {
      let length = match at(start + 2) {
        '\\' | '"' | '\'' | 'n' | 't' | 'b' | 'r' | ' ' => 1
        '0'..<='9' | 'x' => 3
        'o' => 4
        _ => return None
      }
      let end = start + 2 + length
      if at(end) == '\'' &&
        text
        .clamped_view(start=start + 3, end~)
        .iter()
        .all(c => c is ('0'..<='9' | 'a'..<='f' | 'A'..<='F')) {
        return Some(Opaque(end + 1))
      }
      return None
    }
    if at(start + 2) == '\'' && !(at(start + 1) is ('\'' | '\n' | '\r')) {
      return Some(Opaque(start + 3))
    }
    // Outside the basic plane, a character has two units.
    if at(start + 1) is (0xD800..<=0xDBFF) && at(start + 3) == '\'' {
      return Some(Opaque(start + 4))
    }
    return None
  }
  if c is ('a'..<='z' | 'A'..<='Z' | '_' | '0'..<='9' | 0x80..<=0xFFFF) {
    // `x'` is a name, but `1'a'` is a number and a character.
    let is_number = c is ('0'..<='9')
    let mut end = start + 1
    while at(end)
          is ('a'..<='z' | 'A'..<='Z' | '_' | '0'..<='9' | 0x80..<=0xFFFF) ||
          (at(end) == '\'' && !is_number) {
      end += 1
    }
    return Some(Opaque(end))
  }
  None
}

///|
/// The end of the string literal at `start`, and whether it is closed.
fn string_end(text : String, start : Int32) -> (Int32, Bool) {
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
fn quoted_string(text : String, start : Int32) -> @lint.Literal? {
  let mut i = start + 1
  let mut id_start = i
  // An extension: `{%name|...|}`, `{%%name id|...|id}`.
  if i < text.length() && text[i] == '%' {
    while i < text.length() && text[i] == '%' {
      i += 1
    }
    while i < text.length() &&
          text[i]
          is ('a'..<='z'
          | 'A'..<='Z'
          | '0'..<='9'
          | '_'
          | '.'
          | '\''
          | 0x80..<=0xFFFF) {
      i += 1
    }
    while i < text.length() && text[i] is (' ' | '\t' | '\r' | '\n') {
      i += 1
    }
    id_start = i
  }
  while i < text.length() && text[i] is ('a'..<='z' | '_' | 0x80..<=0xFFFF) {
    i += 1
  }
  if i >= text.length() || text[i] != '|' {
    return None
  }
  let id = text.clamped_view(start=id_start, end=i)
  let close = "|\{id}}"
  guard text.clamped_view(start=i + 1).find(close) is Some(length) else {
    return None
  }
  Some(
    StringLiteral(
      end=i + 1 + length + close.length(),
      content_start=i + 1,
      content_end=i + 1 + length,
      simple=false,
    ),
  )
}

///|
/// Comments nest, and strings and characters in them count as such. The quote
/// in an identifier like `x'` does not start a character.
fn comment_end(text : String, start : Int32) -> Int32 {
  let mut depth = 0
  let mut i = start
  while i < text.length() {
    let next = text.clamped_view(start=i, end=i + 2)
    if next == "(*" {
      depth += 1
      i += 2
    } else if next == "*)" {
      depth -= 1
      i += 2
      if depth == 0 {
        return i
      }
    } else if text[i]
      is ('"' | '\'' | '{' | 'a'..<='z' | 'A'..<='Z' | '_' | 0x80..<=0xFFFF) &&
      literal_at(text, i) is Some(Opaque(end) | StringLiteral(end~, ..)) {
      i = end
    } else {
      i += 1
    }
  }
  text.length()
}
