// Lightweight Tree-sitter corpus test parser and runner with no CLI or
// external module dependencies, used by grammar modules (`grammars/*/tests`).

///|
#derive(Eq, Debug)
pub(all) enum TestExpectation {
  Pass
  Error
  Skip
}

///|
#derive(Eq, Debug)
pub(all) struct TestAttributes {
  fail_fast : Bool
  expectation : TestExpectation
  cst : Bool
  languages : Array[String]
}

///|
#derive(Eq, Debug)
pub(all) enum TestEntry {
  Group(name~ : String, children~ : Array[TestEntry], file_path~ : String?)
  Example(
    name~ : String,
    input~ : Bytes,
    output~ : String,
    has_fields~ : Bool,
    attributes~ : TestAttributes,
    file_name~ : String?,
  )
}

///|
pub(all) struct FlattenedTest {
  name : String
  input : Bytes
  output : String
  languages : Array[String]
  expectation : TestExpectation
  has_fields : Bool
  cst : Bool
}

///|
fn parse_delimiter_line(line : StringView, c : Char) -> (Int32, StringView)? {
  let mut delim_len = 0
  while delim_len < line.length() && line[delim_len].to_int() == c.to_int() {
    delim_len += 1
  }
  if delim_len < 3 {
    return None
  }
  let suffix = line[delim_len:].trim_end(chars="\r\n")
  Some((delim_len, suffix))
}

///|
fn rust_lines(s : StringView) -> Array[StringView] {
  let result = []
  let mut start = 0
  for i in 0..<s.length() {
    if s[i] == '\n' {
      let end = if i > start && s[i - 1] == '\r' { i - 1 } else { i }
      result.push(s[start:end])
      start = i + 1
    }
  }
  if start < s.length() {
    result.push(s[start:])
  }
  result
}

///|
fn split_inclusive_newline(s : StringView) -> Array[StringView] {
  let result = []
  let mut start = 0
  for i in 0..<s.length() {
    if s[i] == '\n' {
      result.push(s[start:i + 1])
      start = i + 1
    }
  }
  if start < s.length() {
    result.push(s[start:])
  }
  result
}

///|
fn utf8_len(s : StringView) -> Int32 {
  let mut n = 0
  for c in s {
    let code = c.to_int()
    n += if code < 0x80 {
      1
    } else if code < 0x800 {
      2
    } else if code < 0x10000 {
      3
    } else {
      4
    }
  }
  n
}

///|
fn compare_bytes(a : String, b : String) -> Int32 {
  a.to_array().lexical_compare(b.to_array())
}

///|
fn file_name_of(path : String) -> String {
  match path.rev_after("/") {
    Some(name) => name.to_owned()
    None => path
  }
}

///|
fn file_stem(path : String) -> String {
  let name = path.rev_after("/").unwrap_or(path[:])
  match name.rev_find(".") {
    Some(i) if i > 0 => name[:i].to_owned()
    _ => name.to_owned()
  }
}

///|
async fn is_dir(path : String) -> Bool {
  if !@fs.exists(path) {
    return false
  }
  @fs.kind(path, follow_symlink=true) == Directory
}

///|
fn split_first(s : StringView, sep : StringView) -> StringView {
  s.before(sep).unwrap_or(s)
}

///|
fn strip_wrapped(
  s : StringView,
  prefix : StringView,
  suffix : StringView,
) -> StringView? {
  s.strip_prefix(prefix).bind(rest => rest.strip_suffix(suffix))
}

///|
fn suffix_matches(first_suffix : String?, suffix : StringView) -> Bool {
  match first_suffix {
    None => suffix.is_empty()
    Some(fs) => !suffix.is_empty() && suffix.equal_to_string(fs)
  }
}

///|
fn normalize_sexp_output(raw : StringView) -> (String, Bool) {
  let result : Array[Char] = []
  let mut prev_was_space = false
  for line in rust_lines(raw) {
    if line.trim_start().has_prefix(";") {
      continue
    }
    for ch in line {
      if ch.is_whitespace() {
        if !prev_was_space && !result.is_empty() {
          result.push(' ')
          prev_was_space = true
        }
      } else {
        if ch == ')' && prev_was_space {
          ignore(result.pop())
        }
        result.push(ch)
        prev_was_space = false
      }
    }
    if !result.is_empty() && !prev_was_space {
      result.push(' ')
      prev_was_space = true
    }
  }
  let result = String::from_array(result).trim_end().to_owned()
  let has_fields = result.contains(": (")
  (result, has_fields)
}

///|
pub fn strip_sexp_fields(sexp : String) -> String {
  let result = StringBuilder()
  let mut remaining = sexp[:]
  while remaining =~ (re" [0-9A-Za-z_]+: \(", before~, after~) {
    result.write_view(before)
    result.write_string(" (")
    remaining = after
  }
  result.write_view(remaining)
  result.to_string()
}

///|
fn escape_invisible(c : Char) -> String? {
  match c {
    '\n' => Some("\\n")
    '\r' => Some("\\r")
    '\t' => Some("\\t")
    '\u{0}' => Some("\\0")
    '\\' => Some("\\\\")
    '\u{b}' => Some("\\v")
    '\u{c}' => Some("\\f")
    _ => None
  }
}

///|
fn escape_delimiter(c : Char) -> String? {
  match c {
    '`' => Some("\\`")
    '"' => Some("\\\"")
    _ => None
  }
}

///|
fn ilog10_or_zero(n : Int32) -> Int32 {
  let mut n = n
  let mut result = 0
  while n >= 10 {
    n /= 10
    result += 1
  }
  result
}

///|
fn write_cst_node_text(out : StringBuilder, text : StringView) -> Unit {
  for c in text {
    match escape_invisible(c) {
      Some(esc) => out.write_string(esc)
      None =>
        match escape_delimiter(c) {
          Some(esc) => out.write_string(esc)
          None => out.write_char(c)
        }
    }
  }
}

///|
fn write_cst_node_range(
  out : StringBuilder,
  total_width : Int32,
  range : @treesitter.Range,
) -> Unit {
  let start = range.start_point
  let end = range.end_point
  let remaining_width = (row : Int32, col : Int32) => {
    let w = total_width - ilog10_or_zero(row) - ilog10_or_zero(col)
    if w < 1 {
      1
    } else {
      w
    }
  }
  let remaining_width_start = remaining_width(start.row, start.column)
  let remaining_width_end = remaining_width(end.row, end.column)
  out.write_string(
    "\{start.row}:\{start.column}\{" ".repeat(remaining_width_start)}- \{end.row}:\{end.column}\{" ".repeat(remaining_width_end)}",
  )
}

///|
fn write_node_text(
  out : StringBuilder,
  cursor : @treesitter.TreeCursor,
  is_named : Bool,
  source : String,
  text_info : (Int32, Int32),
) -> Unit {
  let (total_width, indent_level) = text_info
  let quote = if is_named { '`' } else { '"' }
  if !is_named {
    out.write_char(quote)
    write_cst_node_text(out, source)
    out.write_char(quote)
  } else {
    let multiline = source.contains("\n")
    let range = cursor.node().range()
    for i, line in split_inclusive_newline(source) {
      let start_point = { ..range.start_point, row: range.start_point.row + i, }
      let end_point : @treesitter.Point = {
        row: start_point.row,
        column: utf8_len(line) + (if i == 0 { start_point.column } else { 0 }),
      }
      let node_range = { ..range, start_point, end_point, }
      if multiline {
        out.write_char('\n')
        write_cst_node_range(out, total_width, node_range)
        for _ in 0..<=indent_level {
          out.write_string("  ")
        }
      } else {
        out.write_char(' ')
      }
      out.write_char(quote)
      write_cst_node_text(out, line)
      out.write_char(quote)
    }
  }
}

///|
fn cst_render_node(
  cursor : @treesitter.TreeCursor,
  source_code : Bytes,
  out : StringBuilder,
  total_width : Int32,
  indent_level : Int32,
  in_error : Bool,
) -> Unit {
  let node = cursor.node()
  let is_named = node.is_named()
  write_cst_node_range(out, total_width, node.range())
  out.write_string("  ".repeat(indent_level))
  out.write_string(if in_error && !node.has_error() { " " } else { "" })
  if is_named {
    if cursor.field_name() is Some(field_name) {
      out.write_string("\{field_name}: ")
    }
    if node.has_error() || node.is_error() {
      out.write_string("•")
    }
    out.write_string(node.kind())
    if node.child_count() == 0 {
      write_node_text(
        out,
        cursor,
        is_named,
        @utf8.decode_lossy(source_code[node.start_byte():node.end_byte()]),
        (total_width, indent_level),
      )
    }
  } else if node.is_missing() {
    out.write_string("MISSING: ")
    out.write_string("\"\{node.kind()}\"")
  } else {
    write_node_text(
      out,
      cursor,
      is_named,
      node.kind(),
      (total_width, indent_level),
    )
  }
  out.write_char('\n')
}

///|
fn render_test_cst(input : Bytes, tree : @treesitter.Tree) -> String {
  let rendered_cst = StringBuilder()
  let cursor = tree.walk()
  let lossy_source_code = @utf8.decode_lossy(input)
  let mut total_width = 0
  let mut any_line = false
  for row, line in rust_lines(lossy_source_code) {
    let width = ilog10_or_zero(row) + ilog10_or_zero(utf8_len(line)) + 1
    if !any_line || width > total_width {
      total_width = width
    }
    any_line = true
  }
  if !any_line {
    total_width = 1
  }
  let mut indent_level = 1
  let mut did_visit_children = false
  let mut in_error = false
  for ;; {
    if did_visit_children {
      if cursor.goto_next_sibling() {
        did_visit_children = false
      } else if cursor.goto_parent() {
        did_visit_children = true
        indent_level -= 1
        if !cursor.node().has_error() {
          in_error = false
        }
      } else {
        break
      }
    } else {
      cst_render_node(
        cursor, input, rendered_cst, total_width, indent_level, in_error,
      )
      if cursor.goto_first_child() {
        did_visit_children = false
        indent_level += 1
        if cursor.node().has_error() {
          in_error = true
        }
      } else {
        did_visit_children = true
      }
    }
  }
  rendered_cst.to_string().trim().to_owned()
}

///|
/// Render a parsed tree in the output format expected by a corpus test.
pub fn render_test_output(
  input : Bytes,
  tree : @treesitter.Tree,
  cst : Bool,
  include_fields : Bool,
) -> String {
  if cst {
    render_test_cst(input, tree)
  } else {
    let out = tree.root_node().to_sexp()
    if include_fields {
      out
    } else {
      strip_sexp_fields(out)
    }
  }
}

///|
priv struct PendingTest {
  name : String
  attributes : TestAttributes
  body_start_line : Int32
}

///|
fn parse_header(
  lines : Array[StringView],
  first_suffix : String?,
  start_line : Int32,
) -> (PendingTest, Int32)? {
  guard parse_delimiter_line(lines[start_line], '=') is Some((_, suffix)) else {
    return None
  }
  if !suffix_matches(first_suffix, suffix) {
    return None
  }
  let test_name = StringBuilder()
  let mut seen_marker = false
  let mut seen_skip = false
  let mut seen_error = false
  let mut fail_fast = false
  let mut cst = false
  let languages : Array[String] = []
  let mut line_num = start_line + 1
  while line_num < lines.length() {
    if parse_delimiter_line(lines[line_num], '=') is Some((_, closing_suffix)) &&
      suffix_matches(first_suffix, closing_suffix) {
      break
    }
    let trimmed = lines[line_num].trim()
    if trimmed.is_empty() && !seen_marker {
      return None
    }
    match split_first(trimmed, "(") {
      ":skip" => {
        seen_marker = true
        seen_skip = true
      }
      ":platform" => seen_marker = true
      ":fail-fast" => {
        seen_marker = true
        fail_fast = true
      }
      ":error" => {
        seen_marker = true
        seen_error = true
      }
      ":language" =>
        if strip_wrapped(trimmed, ":language(", ")") is Some(lang) {
          seen_marker = true
          languages.push(lang.to_owned())
        }
      ":cst" => {
        seen_marker = true
        cst = true
      }
      _ if !seen_marker => test_name.write_view(lines[line_num])
      _ => ()
    }
    line_num += 1
  }
  if line_num >= lines.length() {
    return None
  }
  let expectation : TestExpectation = match (seen_skip, seen_error) {
    (true, _) => Skip
    (false, true) => Error
    (false, false) => Pass
  }
  if languages.is_empty() {
    languages.push("")
  }
  Some(
    (
      {
        name: test_name.to_string().trim_end().to_owned(),
        attributes: { fail_fast, expectation, cst, languages, },
        body_start_line: line_num + 1,
      },
      line_num + 1,
    ),
  )
}

///|
fn build_test_entry(
  body_lines : ArrayView[StringView],
  first_suffix : String?,
  pending : PendingTest,
  file_path : String?,
) -> TestEntry? {
  let mut best_divider : Int32? = None
  let mut best_total_len = 0
  for j, line in body_lines {
    if parse_delimiter_line(line, '-') is Some((delim_len, suffix)) &&
      suffix_matches(first_suffix, suffix) {
      let total_len = delim_len + utf8_len(suffix)
      if total_len >= best_total_len {
        best_divider = Some(j)
        best_total_len = total_len
      }
    }
  }
  guard best_divider is Some(divider_line) else { return None }
  let input_text = StringBuilder()
  for line in body_lines[:divider_line] {
    input_text.write_view(line)
  }
  let input_str = input_text.to_string()
  let input_view = input_str.strip_suffix("\n").unwrap_or(input_str[:])
  let input_view = input_view.strip_suffix("\r").unwrap_or(input_view)
  let input = @utf8.encode(input_view)
  let output_str = StringBuilder()
  for line in body_lines[divider_line + 1:] {
    output_str.write_view(line)
  }
  let output_str = output_str.to_string()
  let (output, has_fields) = if pending.attributes.cst {
    (output_str.trim().to_owned(), false)
  } else {
    normalize_sexp_output(output_str)
  }
  Some(
    Example(
      name=pending.name,
      input~,
      output~,
      has_fields~,
      attributes=pending.attributes,
      file_name=file_path.map(file_name_of),
    ),
  )
}

///|
fn parse_test_content(
  name : String,
  content : String,
  file_path : String?,
) -> TestEntry {
  let children = []
  let lines = split_inclusive_newline(content)
  let mut first_suffix : String? = None
  for line in lines {
    if parse_delimiter_line(line, '=') is Some((_, suffix)) &&
      !suffix.is_empty() {
      first_suffix = Some(suffix.to_owned())
      break
    }
  }
  let mut line_num = 0
  let mut prev_test : PendingTest? = None
  while line_num < lines.length() {
    guard parse_header(lines, first_suffix, line_num)
      is Some((pending, body_start_line)) else {
      line_num += 1
      continue
    }
    let opening_line = line_num
    line_num = body_start_line
    if prev_test is Some(prev) &&
      build_test_entry(
        lines[prev.body_start_line:opening_line],
        first_suffix,
        prev,
        file_path,
      )
      is Some(entry) {
      children.push(entry)
    }
    prev_test = Some(pending)
  }
  if prev_test is Some(prev) &&
    build_test_entry(
      lines[prev.body_start_line:],
      first_suffix,
      prev,
      file_path,
    )
    is Some(entry) {
    children.push(entry)
  }
  Group(name~, children~, file_path~)
}

///|
/// Parse the corpus file, or the directory of corpus files, at `path`.
pub async fn parse_tests(path : String) -> TestEntry {
  let name = file_stem(path)
  if is_dir(path) {
    let children = []
    for entry in @fs.readdir(path) {
      if !entry.has_prefix(".") {
        children.push(entry)
      }
    }
    children.sort_by(compare_bytes)
    let children = [ for child in children => parse_tests("\{path}/\{child}") ]
    Group(name~, children~, file_path=None)
  } else {
    let content = @fs.read_text(path)
    parse_test_content(name, content, Some(path))
  }
}

///|
/// Flatten a tree of test entries into a list, prefixing each name with the
/// names of the groups containing it (the root's excepted).
pub fn flatten_tests(entry : TestEntry) -> Array[FlattenedTest] {
  fn helper(
    entry : TestEntry,
    is_root : Bool,
    prefix : String,
    result : Array[FlattenedTest],
  ) -> Unit {
    match entry {
      Example(name~, input~, output~, has_fields~, attributes~, ..) => {
        let name = if !prefix.is_empty() { "\{prefix} - \{name}" } else { name }
        result.push({
          name,
          input,
          output,
          languages: attributes.languages,
          expectation: attributes.expectation,
          has_fields,
          cst: attributes.cst,
        })
      }
      Group(name~, children~, ..) => {
        let name = if !is_root && !prefix.is_empty() {
          "\{prefix} - \{name}"
        } else {
          name
        }
        for child in children {
          helper(child, false, name, result)
        }
      }
    }
  }

  let result = []
  helper(entry, true, "", result)
  result
}

///|
/// Parse the test's input from scratch and, when `check_output` is set,
/// compare the tree with the expected output.
pub fn FlattenedTest::check_initial_parse(
  self : FlattenedTest,
  language : @treesitter.Language,
  display_name : String,
  check_output : Bool,
) -> Bool raise {
  let parser = @treesitter.Parser()
  parser.set_language(language)
  guard parser.parse(self.input) is Some(tree) else {
    println("Failed to parse \{display_name}")
    return false
  }
  if !check_output {
    return true
  }
  let actual_output = render_test_output(
    self.input,
    tree,
    self.cst,
    self.has_fields,
  )
  if actual_output == self.output {
    true
  } else {
    println("Incorrect initial parse for \{display_name}")
    println("expected: \{self.output}")
    println("actual:   \{actual_output}")
    false
  }
}
