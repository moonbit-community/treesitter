// Port of tree-sitter crates/tags/src/tags.rs.
//
// The C API (`c_lib.rs`, including the NUL-terminated copies of the syntax
// type names it hands out) is not ported. `regex::Regex` (used for
// `#strip!`) is `@regex.Regex` in UTF-8 mode.

///|
let max_line_len : Int32 = 180

///|
let cancellation_check_interval : Int32 = 100

///|
/// Stands for `usize::MAX`.
let usize_max : Int32 = 0x7FFFFFFF

///|
/// Contains the data needed to compute tags for code written in a
/// particular language.
pub struct TagsConfiguration {
  language : @treesitter.Language
  query : @treesitter.Query
  priv syntax_type_names : Array[String]
  priv capture_map : Map[Int32, NamedCapture]
  priv doc_capture_index : Int32?
  priv name_capture_index : Int32?
  priv ignore_capture_index : Int32?
  priv local_scope_capture_index : Int32?
  priv local_definition_capture_index : Int32?
  priv tags_pattern_index : Int32
  priv pattern_info : Array[PatternInfo]
}

///|
#derive(Eq, Debug)
pub(all) struct NamedCapture {
  syntax_type_id : Int32
  is_definition : Bool
}

///|
struct TagsContext {
  mut parser : @treesitter.Parser?
  mut idle_cursor : @treesitter.QueryCursor?
}

///|
/// A tag. Ranges are `(start, end)` pairs (upstream: `Range<usize>`).
#derive(Eq, Debug)
pub(all) struct Tag {
  range : (Int32, Int32)
  name_range : (Int32, Int32)
  line_range : (Int32, Int32)
  span : (@treesitter.Point, @treesitter.Point)
  utf16_column_range : (Int32, Int32)
  docs : String?
  is_definition : Bool
  syntax_type_id : Int32
}

///|
/// A row and UTF-16 code-unit column position in a `StringView`.
#derive(Eq, Debug)
pub(all) struct StringPoint {
  row : Int32
  column : Int32
}

///|
/// A tag extracted from a well-formed UTF-16 `StringView`.
///
/// `range`, `name_range`, `line_range`, and `span.*.column` are all in
/// UTF-16 code units relative to the input `StringView` so callers can slice
/// `source` directly.
#derive(Eq, Debug)
pub(all) struct StringTag {
  range : (Int32, Int32)
  name_range : (Int32, Int32)
  line_range : (Int32, Int32)
  span : (StringPoint, StringPoint)
  docs : String?
  is_definition : Bool
  syntax_type_id : Int32
}

///|
/// The UTF-16 code-unit column range of the tag's name, matching upstream
/// `Tag::utf16_column_range` (computed from the start column plus the name's
/// full UTF-16 length, which differs from `span.1.column` for multiline names).
pub fn StringTag::utf16_column_range(self : StringTag) -> (Int32, Int32) {
  let start = self.span.0.column
  (start, start + (self.name_range.1 - self.name_range.0))
}

///|
#derive(Eq, Debug)
pub(all) suberror TagsError {
  Query(@treesitter.QueryError)
  Regex(@regex.RegexError)
  Cancelled
  InvalidLanguage(@treesitter.LanguageError)
  InvalidCapture(String)
  SourceTooLarge
}

///|
pub impl Show for TagsError with fn output(self, logger) {
  match self {
    Query(e) => logger.write_string(Show::to_string(e))
    Regex(e) => logger.write_string(Show::to_string(e))
    Cancelled => logger.write_string("Cancelled")
    InvalidLanguage(e) => logger.write_string("Invalid language: \{e}")
    InvalidCapture(name) =>
      logger.write_string(
        "Invalid capture @\{name}. Expected one of: @definition.*, @reference.*, @doc, @name, @local.(scope|definition|reference).",
      )
    SourceTooLarge =>
      logger.write_string(
        "Source exceeds maximum supported length for UTF-16 byte coordinates",
      )
  }
}

///|
priv struct PatternInfo {
  docs_adjacent_capture : Int32?
  local_scope_inherits : Bool
  name_must_be_non_local : Bool
  doc_strip_regex : @regex.Regex?
}

///|
priv struct LocalDef {
  name : @source.SourceSlice
}

///|
priv struct LocalScope {
  inherits : Bool
  range : (Int32, Int32)
  local_defs : Array[LocalDef]
}

///|
/// The iterator of tags returned by [`TagsContext::generate_tags`].
struct TagsIter {
  context : TagsContext
  /// Active `(cursor, matches, tree)` triple, cleared on exhaustion so an
  /// exhausted iterator is fused and drops all references to the tree and
  /// pooled cursor.
  mut active : (
    @treesitter.QueryCursor,
    @treesitter.QueryMatches[@source.Source],
    @treesitter.Tree,
  )?
  source : @source.Source
  mut prev_line_info : LineInfo?
  mut prev_string_line : (Int32, (Int32, Int32))?
  config : TagsConfiguration
  cancellation_flag : Ref[Int32]?
  mut iter_count : Int32
  tag_queue : Array[(Tag, Int32)]
  scopes : Array[LocalScope]
}

///|
priv struct LineInfo {
  utf8_position : @treesitter.Point
  utf8_byte : Int32
  utf16_column : Int32
  line_range : (Int32, Int32)
}

///|
pub fn TagsConfiguration::TagsConfiguration(
  language : @treesitter.Language,
  tags_query : String,
  locals_query : String,
) -> TagsConfiguration raise TagsError {
  let query = @treesitter.Query(language, "\{locals_query}\{tags_query}") catch {
    e => raise Query(e)
  }
  let tags_query_offset = @utf8.encode(locals_query).length()
  let mut tags_pattern_index = 0
  for i in 0..<query.pattern_count() {
    let pattern_offset = query.start_byte_for_pattern(i)
    if pattern_offset < tags_query_offset {
      tags_pattern_index += 1
    }
  }
  let capture_map : Map[Int32, NamedCapture] = Map([])
  let syntax_type_names : Array[String] = []
  let mut doc_capture_index = None
  let mut name_capture_index = None
  let mut ignore_capture_index = None
  let mut local_scope_capture_index = None
  let mut local_definition_capture_index = None
  for i, name in query.capture_names() {
    match name {
      "name" => name_capture_index = Some(i)
      "ignore" => ignore_capture_index = Some(i)
      "doc" => doc_capture_index = Some(i)
      "local.scope" => local_scope_capture_index = Some(i)
      "local.definition" => local_definition_capture_index = Some(i)
      "local.reference" | "" => ()
      _ => {
        let mut is_definition = false
        let kind = if name.has_prefix("definition.") {
          is_definition = true
          trim_start_matches(name, "definition.")
        } else if name.has_prefix("reference.") {
          trim_start_matches(name, "reference.")
        } else {
          raise InvalidCapture(name)
        }
        // `CString::new(kind)` fails when the kind contains a NUL byte.
        if !kind.contains_char('\u{0}') {
          let syntax_type_id = match syntax_type_names.search(kind) {
            Some(id) => id
            None => {
              syntax_type_names.push(kind)
              syntax_type_names.length() - 1
            }
          }
          capture_map[i] = { syntax_type_id, is_definition, }
        }
      }
    }
  }
  let pattern_info : Array[PatternInfo] = []
  for pattern_index in 0..<query.pattern_count() {
    let mut docs_adjacent_capture = None
    let mut local_scope_inherits = true
    let mut name_must_be_non_local = false
    let mut doc_strip_regex = None
    for pair in query.property_predicates(pattern_index) {
      let (property, is_positive) = pair
      if !is_positive && property.key == "local" {
        name_must_be_non_local = true
      }
    }
    for property in query.property_settings(pattern_index) {
      if property.key == "local.scope-inherits" &&
        property.value is Some("false") {
        local_scope_inherits = false
      }
    }
    if doc_capture_index is Some(doc_capture_index) {
      for predicate in query.general_predicates(pattern_index) {
        if predicate.args.get(0) is Some(Capture(first)) &&
          first == doc_capture_index {
          match (predicate.operator, predicate.args.get(1)) {
            ("select-adjacent!", Some(Capture(index))) =>
              docs_adjacent_capture = Some(index)
            ("strip!", Some(String(pattern))) => {
              let regex = @regex.Regex(pattern, utf8=true) catch {
                e => raise Regex(e)
              }
              doc_strip_regex = Some(regex)
            }
            _ => ()
          }
        }
      }
    }
    pattern_info.push({
      docs_adjacent_capture,
      local_scope_inherits,
      name_must_be_non_local,
      doc_strip_regex,
    })
  }
  {
    language,
    query,
    syntax_type_names,
    capture_map,
    doc_capture_index,
    name_capture_index,
    ignore_capture_index,
    local_scope_capture_index,
    local_definition_capture_index,
    tags_pattern_index,
    pattern_info,
  }
}

///|
/// `str::trim_start_matches`: strip every leading repetition of `prefix`.
fn trim_start_matches(s : String, prefix : String) -> String {
  let mut rest = s[:]
  while rest.strip_prefix(prefix) is Some(stripped) {
    rest = stripped
  }
  rest.to_owned()
}

///|
pub fn TagsConfiguration::syntax_type_name(
  self : TagsConfiguration,
  id : Int32,
) -> String {
  self.syntax_type_names[id]
}

///|
pub fn TagsContext::TagsContext(parser? : @treesitter.Parser) -> TagsContext {
  { parser, idle_cursor: None, }
}

///|
fn TagsContext::take_cursor(self : TagsContext) -> @treesitter.QueryCursor {
  match self.idle_cursor {
    Some(cursor) => {
      self.idle_cursor = None
      cursor
    }
    None => QueryCursor()
  }
}

///|
fn TagsIter::release_cursor(self : TagsIter) -> Unit {
  if self.active is Some((cursor, _, _)) {
    self.active = None
    if self.context.idle_cursor is None {
      self.context.idle_cursor = Some(cursor)
    }
  }
}

///|
/// Maximum UTF-16 code units for `generate_tags_string`: bounded by
/// `Int32::max / 3` (`715_827_882`) so both UTF-16LE byte coordinates (`* 2`)
/// and worst-case UTF-8 encoding of any capture (`* 3`, e.g. for `#strip!` or
/// text predicates) fit strictly within signed `Int32`.
let max_tags_string_units : Int32 = 0x7FFFFFFF / 3

///|
fn validate_string_len(len : Int32) -> Unit raise TagsError {
  if len > max_tags_string_units {
    raise SourceTooLarge
  }
}

///|
fn slice_local_name(
  source : @source.Source,
  range : (Int32, Int32),
) -> @source.SourceSlice {
  match source {
    // Preserve existing clamped byte slicing on the legacy byte path (e.g.
    // when a reused parser still has stale included ranges past EOF).
    BytesInput(bytes) => BytesSlice(bytes[range.0:range.1])
    StringInput(_) => source.slice(range)
  }
}

///|
pub fn TagsContext::parser(self : TagsContext) -> @treesitter.Parser? {
  self.parser
}

///|
fn TagsContext::prepare_parser(
  self : TagsContext,
  language : @treesitter.Language,
) -> @treesitter.Parser raise TagsError {
  match self.parser {
    Some(parser) => {
      parser.set_language(language) catch {
        e => raise InvalidLanguage(e)
      }
      parser
    }
    None => {
      let parser = @treesitter.Parser(language) catch {
        e => raise InvalidLanguage(e)
      }
      self.parser = Some(parser)
      parser
    }
  }
}

///|
fn make_parse_options(
  cancellation_flag : Ref[Int32]?,
) -> @treesitter.ParseOptions {
  ParseOptions(progress_callback=_ => {
    if cancellation_flag is Some(cancellation_flag) {
      if cancellation_flag.val != 0 {
        Break
      } else {
        Continue
      }
    } else {
      Continue
    }
  })
}

///|
/// Parse `source` and return an iterator over its tags, and whether the
/// syntax tree contains errors.
pub fn TagsContext::generate_tags(
  self : TagsContext,
  config : TagsConfiguration,
  source : Bytes,
  cancellation_flag? : Ref[Int32],
) -> (TagsIter, Bool) raise TagsError {
  let parser = self.prepare_parser(config.language)
  parser.reset()
  let tree = parser.parse_with_options(
    (i, _) => if i < source.length() { source[i:] } else { b""[:] },
    options=make_parse_options(cancellation_flag),
  )
  guard tree is Some(tree) else { raise Cancelled }
  let input = @source.Source::BytesInput(source)
  let cursor = self.take_cursor()
  let matches = cursor.matches(config.query, tree.root_node(), input)
  (
    {
      context: self,
      active: Some((cursor, matches, tree)),
      source: input,
      config,
      cancellation_flag,
      prev_line_info: None,
      prev_string_line: None,
      tag_queue: [],
      iter_count: 0,
      scopes: [
        { range: (0, source.length()), inherits: false, local_defs: [], },
      ],
    },
    tree.root_node().has_error(),
  )
}

///|
/// Parse a well-formed UTF-16 `StringView` without copying or transcoding the
/// whole document, returning an iterator over its [`StringTag`]s and whether
/// the syntax tree contains errors.
///
/// Clears any stale included ranges on the underlying parser before parsing.
pub fn TagsContext::generate_tags_string(
  self : TagsContext,
  config : TagsConfiguration,
  source : StringView,
  cancellation_flag? : Ref[Int32],
) -> (Iter[Result[StringTag, TagsError]], Bool) raise TagsError {
  validate_string_len(source.length())
  let input = @source.Source::StringInput(source)
  let byte_len = input.byte_length()
  let parser = self.prepare_parser(config.language)
  // `Parser::reset()` does not clear included ranges; ensure a reused parser
  // tags the entire `StringView`.
  parser.set_included_ranges([]) catch {
    _ => ()
  }
  parser.reset()
  let tree = parser.parse_string(
    source,
    options=make_parse_options(cancellation_flag),
  )
  guard tree is Some(tree) else { raise Cancelled }
  let cursor = self.take_cursor()
  let matches = cursor.matches(config.query, tree.root_node(), input)
  let inner : TagsIter = {
    context: self,
    active: Some((cursor, matches, tree)),
    source: input,
    config,
    cancellation_flag,
    prev_line_info: None,
    prev_string_line: None,
    tag_queue: [],
    iter_count: 0,
    scopes: [{ range: (0, byte_len), inherits: false, local_defs: [], }],
  }
  let max_units = source.length()
  let iter = Iter(() => {
    for ;; {
      match inner.next() {
        None => return None
        Some(Err(e)) => return Some(Err(e))
        Some(Ok(tag)) =>
          if tag.is_ignored() {
            continue
          } else {
            return Some(Ok(tag_to_string_tag(tag, max_units)))
          }
      }
    }
  })
  (iter, tree.root_node().has_error())
}

///|
fn byte_to_utf16_unit(byte_offset : Int32, max_units : Int32) -> Int32 {
  if byte_offset < 0 || (byte_offset & 1) != 0 {
    abort("Expected even non-negative UTF-16 byte offset, got \{byte_offset}")
  }
  let unit = byte_offset >> 1
  if unit > max_units {
    abort("UTF-16 unit offset \{unit} out of bounds for length \{max_units}")
  }
  unit
}

///|
fn tag_to_string_tag(tag : Tag, max_units : Int32) -> StringTag {
  {
    range: (
      byte_to_utf16_unit(tag.range.0, max_units),
      byte_to_utf16_unit(tag.range.1, max_units),
    ),
    name_range: (
      byte_to_utf16_unit(tag.name_range.0, max_units),
      byte_to_utf16_unit(tag.name_range.1, max_units),
    ),
    line_range: (
      byte_to_utf16_unit(tag.line_range.0, max_units),
      byte_to_utf16_unit(tag.line_range.1, max_units),
    ),
    span: (
      {
        row: tag.span.0.row,
        column: byte_to_utf16_unit(tag.span.0.column, max_units),
      },
      {
        row: tag.span.1.row,
        column: byte_to_utf16_unit(tag.span.1.column, max_units),
      },
    ),
    docs: tag.docs,
    is_definition: tag.is_definition,
    syntax_type_id: tag.syntax_type_id,
  }
}

///|
/// `regex.replace_all(content, "")`: the bytes of `content` outside of the
/// successive non-overlapping matches.
fn strip_matches(regex : @regex.Regex, content : BytesView) -> String {
  let out = Buffer()
  let mut last = 0
  for m in regex.find_iter(content) {
    out.write_bytesview(content[last:m.0])
    last = m.1
  }
  out.write_bytesview(content[last:])
  @utf8.decode_lossy(out.to_bytes())
}

///|
/// The next tag, `Some(Err(Cancelled))` when tagging was cancelled, and
/// `None` once every tag has been returned.
pub fn TagsIter::next(self : TagsIter) -> Result[Tag, TagsError]? {
  guard self.active is Some((_, matches, tree)) else { return None }
  ignore(tree)
  for ;; {
    // Periodically check for cancellation, returning `Cancelled` error if the
    // cancellation flag was flipped.
    if self.cancellation_flag is Some(cancellation_flag) {
      self.iter_count += 1
      if self.iter_count >= cancellation_check_interval {
        self.iter_count = 0
        if cancellation_flag.val != 0 {
          return Some(Err(Cancelled))
        }
      }
    }

    // If there is a queued tag for an earlier node in the syntax tree, then pop
    // it off of the queue and return it.
    if self.tag_queue.last() is Some(last_entry) &&
      self.tag_queue.length() > 1 &&
      self.tag_queue[0].0.name_range.1 < last_entry.0.name_range.0 {
      let tag = self.tag_queue.remove(0).0
      if tag.is_ignored() {
        continue
      }
      return Some(Ok(tag))
    }

    // If there is another match, then compute its tag and add it to the
    // tag queue.
    if matches.next() is Some(mat) {
      let pattern_info = self.config.pattern_info[mat.pattern_index]
      if mat.pattern_index < self.config.tags_pattern_index {
        for capture in mat.captures() {
          let index = Some(capture.index)
          let range = capture.node.byte_range()
          if index == self.config.local_scope_capture_index {
            self.scopes.push({
              range,
              inherits: pattern_info.local_scope_inherits,
              local_defs: [],
            })
          } else if index == self.config.local_definition_capture_index {
            for i = self.scopes.length() - 1; i >= 0; i = i - 1 {
              let scope = self.scopes[i]
              if scope.range.0 <= range.0 && scope.range.1 >= range.1 {
                scope.local_defs.push({
                  name: slice_local_name(self.source, range),
                })
                break
              }
            }
          }
        }
        continue
      }
      let mut name_node = None
      let doc_nodes = []
      let mut tag_node = None
      let mut syntax_type_id = 0
      let mut is_definition = false
      let mut docs_adjacent_node = None
      let mut is_ignored = false
      for capture in mat.captures() {
        let index = Some(capture.index)
        if index == self.config.ignore_capture_index {
          is_ignored = true
          name_node = Some(capture.node)
        }
        if index ==
          self.config.pattern_info[mat.pattern_index].docs_adjacent_capture {
          docs_adjacent_node = Some(capture.node)
        }
        if index == self.config.name_capture_index {
          name_node = Some(capture.node)
        } else if index == self.config.doc_capture_index {
          doc_nodes.push(capture.node)
        }
        if self.config.capture_map.get(capture.index) is Some(named_capture) {
          tag_node = Some(capture.node)
          syntax_type_id = named_capture.syntax_type_id
          is_definition = named_capture.is_definition
        }
      }
      if name_node is Some(name_node) {
        let name_range = name_node.byte_range()
        let tag = if tag_node is Some(tag_node) {
          if name_node.has_error() {
            continue
          }
          if pattern_info.name_must_be_non_local {
            let mut is_local = false
            let name = slice_local_name(self.source, name_range)
            for i = self.scopes.length() - 1; i >= 0; i = i - 1 {
              let scope = self.scopes[i]
              if scope.range.0 <= name_range.0 && scope.range.1 >= name_range.1 {
                if scope.local_defs.any(d => d.name == name) {
                  is_local = true
                  break
                }
                if !scope.inherits {
                  break
                }
              }
            }
            if is_local {
              continue
            }
          }

          // If needed, filter the doc nodes based on their ranges, selecting
          // only the slice that are adjacent to some specified node.
          let mut docs_start_index = 0
          if docs_adjacent_node is Some(docs_adjacent_node) &&
            !doc_nodes.is_empty() {
            docs_start_index = doc_nodes.length()
            let mut start_row = docs_adjacent_node.start_position().row
            while docs_start_index > 0 {
              let doc_node = doc_nodes[docs_start_index - 1]
              let prev_doc_end_row = doc_node.end_position().row
              if prev_doc_end_row + 1 >= start_row {
                docs_start_index -= 1
                start_row = doc_node.start_position().row
              } else {
                break
              }
            }
          }

          // Generate a doc string from all of the doc nodes, applying any strip
          // regexes.
          let mut docs_builder : StringBuilder? = None
          for doc_node in doc_nodes[docs_start_index:] {
            match self.source {
              BytesInput(bytes) => {
                let (start, end) = doc_node.byte_range()
                let slice = bytes[start:end]
                let decoded = @utf8.decode(slice) catch { _ => continue }
                let content = match pattern_info.doc_strip_regex {
                  None => decoded
                  Some(regex) => strip_matches(regex, slice)
                }
                match docs_builder {
                  None => {
                    let d = StringBuilder()
                    d.write_string(content)
                    docs_builder = Some(d)
                  }
                  Some(d) => {
                    d.write_char('\n')
                    d.write_string(content)
                  }
                }
              }
              StringInput(text) => {
                let doc_view = doc_node.string_text(text)
                match pattern_info.doc_strip_regex {
                  None =>
                    match docs_builder {
                      None => {
                        let d = StringBuilder()
                        d.write_stringview(doc_view)
                        docs_builder = Some(d)
                      }
                      Some(d) => {
                        d.write_char('\n')
                        d.write_stringview(doc_view)
                      }
                    }
                  Some(regex) => {
                    let encoded = @utf8.encode(doc_view)
                    let content = strip_matches(regex, encoded[:])
                    match docs_builder {
                      None => {
                        let d = StringBuilder()
                        d.write_string(content)
                        docs_builder = Some(d)
                      }
                      Some(d) => {
                        d.write_char('\n')
                        d.write_string(content)
                      }
                    }
                  }
                }
              }
            }
          }
          let docs = docs_builder.map(d => d.to_string())
          let rng = tag_node.byte_range()
          let range = (
            @cmp.minimum(rng.0, name_range.0),
            @cmp.maximum(rng.1, name_range.1),
          )
          let span = (name_node.start_position(), name_node.end_position())

          // Compute tag properties that depend on the text of the containing line. If
          // the previous tag occurred on the same line, then
          // reuse results from the previous tag.
          let (line_range, utf16_column_range) = match self.source {
            BytesInput(bytes) => {
              let mut prev_utf16_column = 0
              let mut prev_utf8_byte = name_range.0 - span.0.column
              let line_range = if self.prev_line_info is Some(line_info) &&
                line_info.utf8_position.row == span.0.row {
                if line_info.utf8_position.column <= span.0.column {
                  prev_utf8_byte = line_info.utf8_byte
                  prev_utf16_column = line_info.utf16_column
                }
                line_info.line_range
              } else {
                line_range(bytes, name_range.0, span.0, max_line_len)
              }
              let utf16_start_column = prev_utf16_column +
                utf16_len(bytes[prev_utf8_byte:name_range.0])
              let utf16_end_column = utf16_start_column +
                utf16_len(bytes[name_range.0:name_range.1])
              let utf16_column_range = (utf16_start_column, utf16_end_column)
              self.prev_line_info = Some({
                utf8_position: span.1,
                utf8_byte: name_range.1,
                utf16_column: utf16_end_column,
                line_range,
              })
              (line_range, utf16_column_range)
            }
            StringInput(text) => {
              let line_range_units = if self.prev_string_line
                is Some((prev_row, prev_range)) &&
                prev_row == span.0.row {
                prev_range
              } else {
                let start_unit = byte_to_utf16_unit(name_range.0, text.length())
                let start_col_units = byte_to_utf16_unit(
                  span.0.column,
                  text.length(),
                )
                let lr = string_line_range(
                  text, start_unit, start_col_units, max_line_len,
                )
                self.prev_string_line = Some((span.0.row, lr))
                lr
              }
              // Store as UTF-16LE byte offsets so all internal `Tag` ranges
              // share uniform parser-byte coordinates until conversion.
              ((line_range_units.0 * 2, line_range_units.1 * 2), (0, 0))
            }
          }
          {
            range,
            name_range,
            line_range,
            span,
            utf16_column_range,
            docs,
            is_definition,
            syntax_type_id,
          }
        } else if is_ignored {
          Tag::ignored(name_range)
        } else {
          continue
        }

        // Only create one tag per node. The tag queue is sorted by node position
        // to allow for fast lookup.
        let key = (tag.name_range.1, tag.name_range.0)
        match
          self.tag_queue.binary_search_by(entry => {
            (entry.0.name_range.1, entry.0.name_range.0).compare(key)
          }) {
          Ok(i) => {
            let (_, pattern_index) = self.tag_queue[i]
            if pattern_index > mat.pattern_index {
              self.tag_queue[i] = (tag, mat.pattern_index)
            }
          }
          Err(i) => self.tag_queue.insert(i, (tag, mat.pattern_index))
        }
      }
      // If there are no more matches, then drain the queue.
    } else if !self.tag_queue.is_empty() {
      return Some(Ok(self.tag_queue.remove(0).0))
    } else {
      self.release_cursor()
      return None
    }
  }
}

///|
/// Iterate the remaining tags.
pub fn TagsIter::iter(self : TagsIter) -> Iter[Result[Tag, TagsError]] {
  Iter(() => self.next())
}

///|
fn Tag::ignored(name_range : (Int32, Int32)) -> Tag {
  {
    name_range,
    line_range: (0, 0),
    span: (Point(0, 0), Point(0, 0)),
    utf16_column_range: (0, 0),
    range: (usize_max, usize_max),
    docs: None,
    is_definition: false,
    syntax_type_id: 0,
  }
}

///|
fn Tag::is_ignored(self : Tag) -> Bool {
  self.range.0 == usize_max
}

///|
/// `u8::is_ascii_whitespace`: space, tab, line feed, form feed or carriage
/// return.
fn is_ascii_whitespace(b : Byte) -> Bool {
  b == b' ' || b == b'\t' || b == b'\n' || b == b'\x0c' || b == b'\r'
}

///|
fn line_range(
  text : Bytes,
  start_byte : Int32,
  start_point : @treesitter.Point,
  max_line_len : Int32,
) -> (Int32, Int32) {
  // Trim leading whitespace
  let mut line_start_byte = start_byte - start_point.column
  while line_start_byte < text.length() &&
        is_ascii_whitespace(text[line_start_byte]) {
    line_start_byte += 1
  }
  let max_line_len = @cmp.minimum(max_line_len, text.length() - line_start_byte)
  let text_after_line_start = text[line_start_byte:line_start_byte +
    max_line_len]
  let line_len = match text_after_line_start.find(b"\n"[:]) {
    Some(len) => len
    None =>
      try @hir.from_utf8(text_after_line_start) catch {
        Utf8Error(valid_up_to~, ..) => valid_up_to
      } noraise {
        _ => max_line_len
      }
  }

  // Trim trailing whitespace
  let mut line_end_byte = line_start_byte + line_len
  while line_end_byte > line_start_byte &&
        is_ascii_whitespace(text[line_end_byte - 1]) {
    line_end_byte -= 1
  }
  (line_start_byte, line_end_byte)
}

///|
/// `u8::is_ascii_whitespace` for UTF-16 code units: space, tab, line feed,
/// form feed or carriage return.
fn is_ascii_whitespace_u16(u : UInt16) -> Bool {
  u == 0x20 || u == 0x09 || u == 0x0A || u == 0x0C || u == 0x0D
}

///|
/// Compute the trimmed line range in UTF-16 code units for a well-formed
/// `StringView`, preserving the same 180 UTF-8-byte preview budget as
/// `line_range` without splitting surrogate pairs or transcoding the line.
fn string_line_range(
  text : StringView,
  start_unit : Int32,
  start_column_units : Int32,
  max_utf8_bytes : Int32,
) -> (Int32, Int32) {
  let len = text.length()
  let mut line_start = start_unit - start_column_units
  while line_start < len && is_ascii_whitespace_u16(text[line_start]) {
    line_start += 1
  }
  let mut line_end = line_start
  let mut utf8_budget = max_utf8_bytes
  while line_end < len {
    let u = text[line_end]
    if u == 0x0A {
      break
    }
    let (utf8_w, utf16_w) = if u < 0x80 {
      (1, 1)
    } else if u < 0x800 {
      (2, 1)
    } else if u >= 0xD800 && u <= 0xDBFF && line_end + 1 < len {
      (4, 2)
    } else {
      (3, 1)
    }
    if utf8_w > utf8_budget {
      break
    }
    utf8_budget -= utf8_w
    line_end += utf16_w
  }
  while line_end > line_start && is_ascii_whitespace_u16(text[line_end - 1]) {
    line_end -= 1
  }
  (line_start, line_end)
}

///|
/// The number of UTF-16 code units of the lossily decoded bytes.
fn utf16_len(bytes : BytesView) -> Int32 {
  let chunks = @treesitter.LossyUtf8(bytes)
  let mut len = 0
  while chunks.next() is Some(chunk) {
    // MoonBit strings are UTF-16.
    len += chunk.length()
  }
  len
}
