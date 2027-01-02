///|
/// Maximum number of UTF-16 code units representable with finite `Int32`
/// UTF-16LE byte offsets (`0x3FFFFFFF * 2 == 0x7FFFFFFE < 0x7FFFFFFF`).
pub let max_string_units : Int32 = 0x3FFFFFFF

///|
/// Closed source representation shared by `highlight` and `tags`.
///
/// Internal iterators always operate in parser byte coordinates (UTF-8 bytes
/// for `BytesInput`, UTF-16LE bytes for `StringInput`) and convert to public
/// UTF-16 code-unit coordinates only at the string API boundary.
pub(all) enum Source {
  BytesInput(Bytes)
  StringInput(StringView)
}

///|
pub impl @treesitter.TextProvider for Source with fn text(self, node) {
  match self {
    BytesInput(bytes) => @treesitter.TextProvider::text(bytes, node)
    StringInput(text) => @treesitter.TextProvider::text(text, node)
  }
}

///|
/// Source length in parser bytes (`bytes.length()` for byte sources,
/// `text.length() * 2` for UTF-16LE `StringView` sources).
pub fn Source::byte_length(self : Source) -> Int32 {
  match self {
    BytesInput(bytes) => bytes.length()
    StringInput(text) => {
      if text.length() > max_string_units {
        abort(
          "StringView length exceeds maximum supported UTF-16 byte coordinate range",
        )
      }
      text.length() * 2
    }
  }
}

///|
fn exact_bytes_view(bytes : Bytes, start : Int32, end : Int32) -> BytesView {
  if start < 0 || end < start || end > bytes.length() {
    abort(
      "Byte range (\{start}, \{end}) out of bounds for length \{bytes.length()}",
    )
  }
  bytes[start:end]
}

///|
/// Slice a `StringInput` using parser UTF-16LE byte offsets, rejecting odd
/// or out-of-bounds endpoints instead of silently clamping.
pub fn Source::slice_string(
  self : Source,
  start_byte : Int32,
  end_byte : Int32,
) -> StringView {
  guard self is StringInput(text) else {
    abort("Source::slice_string requires StringInput")
  }
  if start_byte < 0 || end_byte < start_byte {
    abort(
      "Invalid UTF-16 byte range (\{start_byte}, \{end_byte}) for length \{text.length()}",
    )
  }
  if (start_byte & 1) != 0 || (end_byte & 1) != 0 {
    abort(
      "Source::slice_string requires even UTF-16 byte offsets, got (\{start_byte}, \{end_byte})",
    )
  }
  let start = start_byte >> 1
  let end = end_byte >> 1
  if end > text.length() {
    abort(
      "UTF-16 range (\{start}, \{end}) out of bounds for length \{text.length()}",
    )
  }
  text.exact_view(start~, end~)
}

///|
/// Zero-copy slice of a [`Source`] for caching validated local names without
/// re-slicing during lookup loops.
#derive(Eq)
pub(all) enum SourceSlice {
  BytesSlice(BytesView)
  StringSlice(StringView)
}

///|
/// Extract a zero-copy [`SourceSlice`] for parser-byte `range`, validating
/// exact bounds (and even non-splitting UTF-16 boundaries for `StringInput`).
pub fn Source::slice(self : Source, range : (Int32, Int32)) -> SourceSlice {
  match self {
    BytesInput(bytes) => BytesSlice(exact_bytes_view(bytes, range.0, range.1))
    StringInput(_) => StringSlice(self.slice_string(range.0, range.1))
  }
}

///|
/// Compare two parser-byte ranges for exact equality without copying.
pub fn Source::equal_ranges(
  self : Source,
  a : (Int32, Int32),
  b : (Int32, Int32),
) -> Bool {
  self.slice(a) == self.slice(b)
}

///|
/// Extract a node's text as an owned `String` (UTF-8 decoded for `BytesInput`,
/// returning `None` on invalid UTF-8; directly owned from `StringView` for
/// `StringInput`).
pub fn Source::node_text(self : Source, node : @treesitter.Node) -> String? {
  match self {
    BytesInput(bytes) =>
      try node.utf8_text(bytes) catch {
        _ => None
      } noraise {
        text => Some(text)
      }
    StringInput(text) => Some(node.string_text(text).to_owned())
  }
}
