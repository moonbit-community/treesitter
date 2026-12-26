///|
/// Haskell, as seen by the linter.
pub let haskell : @lint.Language = {
  name: "haskell",
  aliases: ["hs"],
  grammars: [("hs", @tree_sitter_haskell.language)],
  pattern_grammar: @tree_sitter_haskell.language,
  wrappers: ["haskell", "declarations", "imports", "exp", "literal", "special"],
  parentheses: ["parens"],
  separators: [",", ";"],
  token_prefixes: Map([]),
  atoms: ["char", "float", "integer", "unit", "empty_list", "unboxed_unit"],
  renamed_kinds: { "empty_list": "list" },
  kind_classes: { "field_name": "variable" },
  string_content,
  canonical_text,
  optional_children: {
    "import": ["qualified", "as", "hiding"],
    "function": ["where"],
    "bind": ["where"],
    "class": ["where"],
    "instance": ["where"],
  },
  optional_fields: {
    "function": ["binds"],
    "bind": ["binds"],
    "data_type": ["context", "deriving", "kind", "forall"],
    "newtype": ["context", "deriving", "kind", "forall"],
    "class": ["context", "fundeps", "declarations"],
    "instance": ["context", "forall", "declarations"],
    "import": ["alias", "names", "package"],
  },
  nonempty_ellipsis: [],
  unordered_children: { "alternatives": "alternative" },
  sequences: [
    "haskell", "declarations", "imports", "do", "local_binds", "class_declarations",
    "instance_declarations",
  ],
  calls: {
    calls: Map([]),
    labeled_arguments: [],
    label: "",
    optional_marker: "",
    constructors: [],
    tuple: "tuple",
  },
  type_constraints: [],
  soft_keywords: [],
  literal_at,
  ellipsis_items: _ => [],
  capitalized_after: [
    "import", "qualified", "module", "data", "newtype", "type", "class", "instance",
    "deriving",
  ],
  dotted_modules: true,
  foreign_kinds: [],
  fixed_names: [],
  contexts: [
    // `import` is a soft keyword in expression position; parse imports at top level first.
    { before: "import", after: "", prefix: "", suffix: "", select: Whole, },
    // Expressions: `zz_ = <expr>` where `bind` has `[variable, match("=", expr)]`.
    {
      before: "",
      after: "",
      prefix: "zz_ = ",
      suffix: "",
      select: Body("bind"),
    },
    // Top-level declarations, imports, signatures, bindings, data types.
    { before: "", after: "", prefix: "", suffix: "", select: Whole, },
    // `do` statements: `x <- f; g x`.
    {
      before: "",
      after: "",
      prefix: "zz_ = do {\n",
      suffix: "\n}",
      select: Kind("do"),
    },
    // Incomplete `if $C`.
    {
      before: "if",
      after: "",
      prefix: "zz_ = ",
      suffix: " then ... else ...",
      select: Body("bind"),
    },
    // `case` branch: `$P -> $E`.
    {
      before: "",
      after: "",
      prefix: "zz_ = case () of { ",
      suffix: " }",
      select: Kind("alternative"),
    },
  ],
}

///|
/// The content of `"..."`.
fn string_content(kind : String, text : BytesView) -> (Int32, Int32)? {
  let length = text.length()
  match kind {
    "string" if length >= 2 && text[0] == b'"' && text[length - 1] == b'"' =>
      Some((1, length - 1))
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
fn is_symbol(c : UInt16) -> Bool {
  c
  is ('!'
  | '#'
  | '$'
  | '%'
  | '&'
  | '*'
  | '+'
  | '.'
  | '/'
  | '<'
  | '='
  | '>'
  | '?'
  | '@'
  | '\\'
  | '^'
  | '|'
  | '-'
  | '~'
  | ':')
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

  fn line_end() -> Int32 {
    match text.clamped_view(start~).find("\n") {
      Some(length) => start + length
      None => text.length()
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
  // Line comment `--` (only if all consecutive `-` are followed by non-symbol).
  if c == '-' && at(start + 1) == '-' {
    let mut i = start + 2
    while at(i) == '-' {
      i += 1
    }
    if i >= text.length() || !is_symbol(at(i)) {
      return Some(Opaque(line_end()))
    }
    return None
  }
  // Nested block comment `{- ... -}`.
  if c == '{' && at(start + 1) == '-' {
    return Some(Opaque(block_comment_end(text, start)))
  }
  if c == '\'' {
    if at(start + 1) == '\\' {
      let mut i = start + 2
      while i < text.length() && i < start + 12 && at(i) != '\n' {
        if at(i) == '\'' {
          return Some(Opaque(i + 1))
        }
        i += 1
      }
      return None
    }
    if at(start + 2) == '\'' && !(at(start + 1) is ('\'' | '\n' | '\r')) {
      return Some(Opaque(start + 3))
    }
    if at(start + 1) is (0xD800..<=0xDBFF) && at(start + 3) == '\'' {
      return Some(Opaque(start + 4))
    }
    return None
  }
  if c is ('a'..<='z' | 'A'..<='Z' | '_' | '0'..<='9' | 0x80..<=0xFFFF) {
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
fn block_comment_end(text : String, start : Int32) -> Int32 {
  let mut depth = 0
  let mut i = start
  while i < text.length() {
    let next = text.clamped_view(start=i, end=i + 2)
    if next == "{-" {
      depth += 1
      i += 2
    } else if next == "-}" {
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
