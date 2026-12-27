// Port of tree-sitter-moonbit src/scanner.c (commit 6cf40c4)
// tree-sitter-moonbit is distributed under the Apache License 2.0 (see NOTICE).

///|
/// `enum TokenType`.
const MOONBIT_SCANNER_RESET : Int32 = 0

///|
const MOONBIT_AUTOMATIC_SEMICOLON : Int32 = 1

///|
const MOONBIT_SEMICOLON : Int32 = 2

///|
const MOONBIT_MULTILINE_STRING_SEPARATOR : Int32 = 3

///|
const MOONBIT_MULTILINE_INTERPOLATION_SEPARATOR : Int32 = 4

///|
const MOONBIT_FLOAT_LITERAL : Int32 = 5

///|
const MOONBIT_FOR_KEYWORD : Int32 = 6

///|
const MOONBIT_MULTILINE_LANGUAGE_DIRECTIVE_START : Int32 = 7

///|
const MOONBIT_MULTILINE_LANGUAGE_CONTINUATION : Int32 = 8

///|
const MOONBIT_ERROR_SENTINEL : Int32 = 9

///|
/// `struct ScannerState`.
priv struct MoonbitScanner {
  mut remove_semi : Bool
  mut multiline_string : Bool
  mut multiline_language_active : Bool
}

///|
fn MoonbitScanner::reset(self : MoonbitScanner) -> Unit {
  self.remove_semi = false
  self.multiline_string = false
  self.multiline_language_active = false
}

///|
fn moonbit_scanner() -> @runtime.ExternalScanner {
  let scanner : MoonbitScanner = {
    remove_semi: false,
    multiline_string: false,
    multiline_language_active: false,
  }
  {
    scan: (lexer, valid_symbols) => scanner.scan(lexer, valid_symbols),
    // The C scanner copies the struct: three `bool`s of one byte each.
    serialize: buffer => {
      buffer[0] = if scanner.remove_semi { 1 } else { 0 }
      buffer[1] = if scanner.multiline_string { 1 } else { 0 }
      buffer[2] = if scanner.multiline_language_active { 1 } else { 0 }
      3
    },
    deserialize: buffer => {
      scanner.reset()
      if buffer.length() == 3 {
        scanner.remove_semi = buffer[0] != 0
        scanner.multiline_string = buffer[1] != 0
        scanner.multiline_language_active = buffer[2] != 0
      }
    },
    destroy: () => (),
  }
}

///|
/// `is_horizontal_space`.
fn moonbit_is_horizontal_space(c : Int32) -> Bool {
  c == ' ' || c == '\t'
}

///|
fn moonbit_advance_horizontal_spaces(lexer : @runtime.Lexer) -> Unit {
  while moonbit_is_horizontal_space(lexer.lookahead) {
    lexer.advance(false)
  }
}

///|
/// Advance over `expected`; false at the first character that differs.
fn moonbit_advance_text(lexer : @runtime.Lexer, expected : String) -> Bool {
  for c in expected {
    if lexer.lookahead != c.to_int() {
      return false
    }
    lexer.advance(false)
  }
  true
}

///|
/// `is_language_name_start`.
fn moonbit_is_language_name_start(c : Int32) -> Bool {
  @ctype.iswalnum(c) || c == '_'
}

///|
/// `scan_language_directive_after_slashes`. Expects `lexer.lookahead` to be
/// the second `/` of `//`. Verifies `//\s*language\s*=\s*<lang>\s*\r?\n[ \t]*#|`
/// (excluding `///`, blank lines, or trailing tokens on the directive line).
fn moonbit_scan_language_directive_after_slashes(
  lexer : @runtime.Lexer,
  mark_before_lang : Bool,
) -> Bool {
  if lexer.lookahead != '/' {
    return false
  }
  lexer.advance(false)
  if lexer.lookahead == '/' {
    return false
  }
  moonbit_advance_horizontal_spaces(lexer)
  if !moonbit_advance_text(lexer, "language") {
    return false
  }
  moonbit_advance_horizontal_spaces(lexer)
  if lexer.lookahead != '=' {
    return false
  }
  lexer.advance(false)
  moonbit_advance_horizontal_spaces(lexer)
  if mark_before_lang {
    lexer.mark_end()
  }
  if !moonbit_is_language_name_start(lexer.lookahead) {
    return false
  }
  lexer.advance(false)
  while moonbit_is_language_name_start(lexer.lookahead) ||
        lexer.lookahead == '-' {
    lexer.advance(false)
  }
  moonbit_advance_horizontal_spaces(lexer)
  if lexer.lookahead == '\r' {
    lexer.advance(false)
  }
  if lexer.lookahead != '\n' {
    return false
  }
  lexer.advance(false)
  moonbit_advance_horizontal_spaces(lexer)
  if lexer.lookahead != '#' {
    return false
  }
  lexer.advance(false)
  lexer.lookahead == '|'
}

///|
/// `skip_spaces`: whether it skipped a line break (`*at_line_start = true`).
fn moonbit_skip_spaces(
  lexer : @runtime.Lexer,
  valid_symbols : ArrayView[Bool],
) -> Bool {
  let mut line_break = false
  if !valid_symbols[MOONBIT_AUTOMATIC_SEMICOLON] {
    while @ctype.iswspace(lexer.lookahead) && !lexer.eof() {
      if lexer.lookahead == '\n' || lexer.lookahead == '\r' {
        line_break = true
      }
      lexer.advance(true)
    }
  } else {
    while @ctype.iswblank(lexer.lookahead) && !lexer.eof() {
      lexer.advance(true)
    }
  }
  line_break
}

///|
fn moonbit_advance_digits(lexer : @runtime.Lexer) -> Unit {
  while @ctype.iswdigit(lexer.lookahead) || lexer.lookahead == '_' {
    lexer.advance(false)
  }
}

///|
fn moonbit_advance_hex_digits(lexer : @runtime.Lexer) -> Unit {
  while @ctype.iswxdigit(lexer.lookahead) || lexer.lookahead == '_' {
    lexer.advance(false)
  }
}

///|
/// `scan_decimal_float_literal_fractional_part`: true for `FLOAT_LITERAL_OK`,
/// false for `FLOAT_LITERAL_ERR`.
fn moonbit_scan_fractional_part(lexer : @runtime.Lexer) -> Bool {
  if lexer.lookahead == '.' {
    return false
  }
  moonbit_advance_digits(lexer)
  if lexer.lookahead == 'e' || lexer.lookahead == 'E' {
    lexer.advance(false)
    if lexer.lookahead == '+' || lexer.lookahead == '-' {
      lexer.advance(false)
    }
    moonbit_advance_digits(lexer)
  }
  true
}

///|
/// `scan_decimal_float_literal`.
fn moonbit_scan_decimal_float_literal(lexer : @runtime.Lexer) -> Bool {
  moonbit_advance_digits(lexer)
  if lexer.lookahead != '.' {
    return false
  }
  lexer.advance(false)
  moonbit_scan_fractional_part(lexer)
}

///|
/// `scan_float_literal` from its first digit (the caller handles the spaces
/// before it and `FLOAT_LITERAL_NOT`).
fn moonbit_scan_float_literal(lexer : @runtime.Lexer) -> Bool {
  let zero = lexer.lookahead == '0'
  lexer.advance(false)
  if !zero {
    return moonbit_scan_decimal_float_literal(lexer)
  }
  if lexer.lookahead == '.' {
    lexer.advance(false)
    return moonbit_scan_fractional_part(lexer)
  }
  if @ctype.iswdigit(lexer.lookahead) {
    lexer.advance(false)
    return moonbit_scan_decimal_float_literal(lexer)
  }
  if lexer.lookahead != 'x' && lexer.lookahead != 'X' {
    return false
  }
  lexer.advance(false)
  moonbit_advance_hex_digits(lexer)
  if lexer.lookahead != '.' {
    return false
  }
  lexer.advance(false)
  if lexer.lookahead == '.' {
    return false
  }
  moonbit_advance_hex_digits(lexer)
  if lexer.lookahead == 'p' || lexer.lookahead == 'P' {
    lexer.advance(false)
    if lexer.lookahead == '+' || lexer.lookahead == '-' {
      lexer.advance(false)
    }
    moonbit_advance_digits(lexer)
  }
  true
}

///|
/// `enum AsiResult`.
priv enum MoonbitAsi {
  Remove
  Insert
  Skip
}

///|
/// `is_identifier_continue`: whether `c` continues a name, so that `for1` is
/// not the keyword `for`. Names may contain CJK characters and emoji, which
/// `iswalnum` does not all cover.
fn moonbit_is_identifier_continue(c : Int32) -> Bool {
  @ctype.iswalnum(c) || c == '_' || (c > 0xa0 && !@ctype.iswspace(c))
}

///|
/// `test_symbol_end`.
fn moonbit_at_symbol_end(lexer : @runtime.Lexer) -> Bool {
  !moonbit_is_identifier_continue(lexer.lookahead)
}

///|
/// `test_symbol`.
fn moonbit_test_symbol(lexer : @runtime.Lexer, expected : String) -> Bool {
  moonbit_advance_text(lexer, expected) && moonbit_at_symbol_end(lexer)
}

///|
/// `asi_symbol`: a line starting with the keyword `expected` continues the
/// previous one.
fn moonbit_asi_symbol(lexer : @runtime.Lexer, expected : String) -> MoonbitAsi {
  if moonbit_test_symbol(lexer, expected) {
    Remove
  } else {
    Insert
  }
}

///|
/// `can_insert_semi`: whether the next line, from `lexer.lookahead`, starts a
/// new statement.
fn MoonbitScanner::can_insert_semi(
  self : MoonbitScanner,
  lexer : @runtime.Lexer,
) -> MoonbitAsi {
  if self.multiline_string && (lexer.lookahead == '#' || lexer.lookahead == '$') {
    lexer.advance(false)
    if lexer.lookahead == '|' {
      return Remove
    }
  }
  match lexer.lookahead {
    '+' | '-' | '*' | '%' => {
      lexer.advance(false)
      if lexer.lookahead == '=' {
        Remove
      } else {
        Insert
      }
    }
    '/' => {
      lexer.advance(false)
      match lexer.lookahead {
        '/' =>
          if moonbit_scan_language_directive_after_slashes(lexer, false) {
            Insert
          } else {
            Skip
          }
        '=' => Remove
        _ => Insert
      }
    }
    '|' => {
      lexer.advance(false)
      // `||` starts a statement; `|>` and `|` do not.
      if lexer.lookahead == '|' {
        Insert
      } else {
        Remove
      }
    }
    '<' => {
      lexer.advance(false)
      match lexer.lookahead {
        '+' | '?' | '|' => Remove
        _ => Insert
      }
    }
    '.' => {
      lexer.advance(false)
      if lexer.lookahead != '.' {
        return Remove
      }
      lexer.advance(false)
      if lexer.lookahead != '.' {
        return Remove
      }
      lexer.advance(false)
      Insert
    }
    '!' => {
      // `!` starts a statement, also in `!(a || b)`. The removed error call
      // syntax `f!(args)` has to be on one line.
      lexer.advance(false)
      if lexer.lookahead == '=' {
        Remove
      } else {
        Insert
      }
    }
    ':' | ',' | ')' | ']' | ';' | '=' | '?' => Remove
    'a' => moonbit_asi_symbol(lexer, "as")
    'i' => {
      lexer.advance(false)
      if lexer.lookahead != 's' && lexer.lookahead != 'n' {
        return Insert
      }
      lexer.advance(false)
      if moonbit_at_symbol_end(lexer) {
        Remove
      } else {
        Insert
      }
    }
    'e' => moonbit_asi_symbol(lexer, "else")
    'c' => moonbit_asi_symbol(lexer, "catch")
    'd' => moonbit_asi_symbol(lexer, "derive")
    'w' => {
      lexer.advance(false)
      match lexer.lookahead {
        'h' => moonbit_asi_symbol(lexer, "here")
        'i' => moonbit_asi_symbol(lexer, "ith")
        _ => Insert
      }
    }
    'n' => {
      lexer.advance(false)
      if lexer.lookahead != 'o' {
        return Insert
      }
      lexer.advance(false)
      match lexer.lookahead {
        'b' => moonbit_asi_symbol(lexer, "break")
        'c' => moonbit_asi_symbol(lexer, "cancel")
        'r' => moonbit_asi_symbol(lexer, "raise")
        _ => Insert
      }
    }
    _ => Insert
  }
}

///|
/// `finish_automatic_semicolon`.
fn MoonbitScanner::finish_automatic_semicolon(
  self : MoonbitScanner,
  lexer : @runtime.Lexer,
  asi : MoonbitAsi,
) -> Bool {
  if asi is Skip {
    return false
  }
  let remove = self.remove_semi || asi is Remove
  if self.remove_semi || self.multiline_string {
    self.reset()
    if remove {
      lexer.result_symbol = MOONBIT_SCANNER_RESET
      return true
    }
  }
  !remove
}

///|
/// The line break after a line of a multi-line string that has a language
/// directive (`MULTILINE_LANGUAGE_CONTINUATION` in
/// `tree_sitter_moonbit_external_scanner_scan`).
fn MoonbitScanner::scan_language_continuation(
  self : MoonbitScanner,
  lexer : @runtime.Lexer,
  valid_symbols : ArrayView[Bool],
) -> Bool {
  if lexer.lookahead == '\r' {
    lexer.advance(false)
  }
  if lexer.lookahead != '\n' {
    return false
  }
  lexer.advance(false)
  lexer.mark_end()
  moonbit_advance_horizontal_spaces(lexer)
  let mut saw_hash = false
  if lexer.lookahead == '#' {
    lexer.advance(false)
    if lexer.lookahead == '|' {
      lexer.result_symbol = MOONBIT_MULTILINE_LANGUAGE_CONTINUATION
      self.multiline_string = true
      return true
    }
    saw_hash = true
  }
  self.multiline_language_active = false
  if valid_symbols[MOONBIT_AUTOMATIC_SEMICOLON] {
    let asi : MoonbitAsi = if saw_hash {
      Insert
    } else {
      while @ctype.iswspace(lexer.lookahead) && !lexer.eof() {
        lexer.advance(false)
      }
      self.can_insert_semi(lexer)
    }
    if !(asi is Skip) {
      lexer.result_symbol = MOONBIT_AUTOMATIC_SEMICOLON
      return self.finish_automatic_semicolon(lexer, asi)
    }
  }
  if valid_symbols[MOONBIT_SCANNER_RESET] {
    lexer.result_symbol = MOONBIT_SCANNER_RESET
    return true
  }
  false
}

///|
/// `tree_sitter_moonbit_external_scanner_scan`.
fn MoonbitScanner::scan(
  self : MoonbitScanner,
  lexer : @runtime.Lexer,
  valid_symbols : ArrayView[Bool],
) -> Bool {
  if lexer.eof() || valid_symbols[MOONBIT_ERROR_SENTINEL] {
    return false
  }
  let mut at_line_start = lexer.get_column() == 0
  if valid_symbols[MOONBIT_MULTILINE_LANGUAGE_CONTINUATION] &&
    self.multiline_language_active &&
    (lexer.lookahead == '\n' || lexer.lookahead == '\r') {
    return self.scan_language_continuation(lexer, valid_symbols)
  }
  if valid_symbols[MOONBIT_FLOAT_LITERAL] {
    if moonbit_skip_spaces(lexer, valid_symbols) {
      at_line_start = true
    }
    // An integer is left to the internal lexer. End the token here, before the
    // digits, to be able to reset the state first.
    lexer.mark_end()
    if @ctype.iswdigit(lexer.lookahead) {
      if !moonbit_scan_float_literal(lexer) {
        // Without the reset, the newline after `; 1` would not end the
        // statement.
        if valid_symbols[MOONBIT_SCANNER_RESET] && self.remove_semi {
          self.reset()
          lexer.result_symbol = MOONBIT_SCANNER_RESET
          return true
        }
        return false
      }
      lexer.mark_end()
      lexer.result_symbol = MOONBIT_FLOAT_LITERAL
      return true
    }
  }
  if valid_symbols[MOONBIT_MULTILINE_STRING_SEPARATOR] ||
    valid_symbols[MOONBIT_MULTILINE_INTERPOLATION_SEPARATOR] ||
    valid_symbols[MOONBIT_FOR_KEYWORD] {
    // Looking for `#|`, `$|` and `for` can go past the `#` of an attribute or
    // the `f` of a name. End the token here, so that a SCANNER_RESET does not
    // contain them.
    if moonbit_skip_spaces(lexer, valid_symbols) {
      at_line_start = true
    }
    lexer.mark_end()
  }
  if valid_symbols[MOONBIT_MULTILINE_STRING_SEPARATOR] ||
    valid_symbols[MOONBIT_MULTILINE_INTERPOLATION_SEPARATOR] {
    let separator = if valid_symbols[MOONBIT_MULTILINE_STRING_SEPARATOR] &&
      lexer.lookahead == '#' {
      Some(MOONBIT_MULTILINE_STRING_SEPARATOR)
    } else if valid_symbols[MOONBIT_MULTILINE_INTERPOLATION_SEPARATOR] &&
      lexer.lookahead == '$' {
      Some(MOONBIT_MULTILINE_INTERPOLATION_SEPARATOR)
    } else {
      None
    }
    if separator is Some(symbol) {
      lexer.advance(false)
      if lexer.lookahead == '|' {
        lexer.advance(false)
        lexer.result_symbol = symbol
        lexer.mark_end()
        self.multiline_string = true
        self.remove_semi = false
        return true
      }
    }
  }
  if valid_symbols[MOONBIT_FOR_KEYWORD] {
    if moonbit_test_symbol(lexer, "for") {
      lexer.result_symbol = MOONBIT_FOR_KEYWORD
      lexer.mark_end()
      self.remove_semi = true
      return true
    }
  }
  if valid_symbols[MOONBIT_SEMICOLON] {
    if moonbit_skip_spaces(lexer, valid_symbols) {
      at_line_start = true
    }
    if lexer.lookahead == ';' {
      lexer.advance(false)
      lexer.result_symbol = MOONBIT_SEMICOLON
      lexer.mark_end()
      self.remove_semi = true
      return true
    }
  }
  if valid_symbols[MOONBIT_AUTOMATIC_SEMICOLON] {
    while @ctype.iswblank(lexer.lookahead) {
      lexer.advance(true)
    }
    if lexer.lookahead == '\r' {
      lexer.advance(false)
    }
    if lexer.lookahead != '\n' {
      return false
    }
    lexer.advance(false)
    lexer.result_symbol = MOONBIT_AUTOMATIC_SEMICOLON
    lexer.mark_end()
    while @ctype.iswspace(lexer.lookahead) && !lexer.eof() {
      lexer.advance(false)
    }
    return self.finish_automatic_semicolon(lexer, self.can_insert_semi(lexer))
  }
  if valid_symbols[MOONBIT_MULTILINE_LANGUAGE_DIRECTIVE_START] {
    if moonbit_skip_spaces(lexer, valid_symbols) {
      at_line_start = true
    }
    if at_line_start && lexer.lookahead == '/' {
      lexer.mark_end()
      lexer.advance(false)
      if moonbit_scan_language_directive_after_slashes(lexer, true) {
        lexer.result_symbol = MOONBIT_MULTILINE_LANGUAGE_DIRECTIVE_START
        self.remove_semi = false
        self.multiline_language_active = true
        return true
      }
      if valid_symbols[MOONBIT_SCANNER_RESET] && self.remove_semi {
        lexer.result_symbol = MOONBIT_SCANNER_RESET
        self.reset()
        return true
      }
      return false
    }
  }
  if valid_symbols[MOONBIT_SCANNER_RESET] && self.remove_semi {
    lexer.result_symbol = MOONBIT_SCANNER_RESET
    self.reset()
    return true
  }
  false
}
