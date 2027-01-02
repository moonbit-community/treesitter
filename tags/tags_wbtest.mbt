// Port of the tests of tree-sitter crates/tags/src/tags.rs.

///|
test "get_line" {
  let text = @utf8.encode("abc\ndefg❤hij\nklmno")
  assert_eq(line_range(text, 5, Point(1, 1), 30), (4, 14))
  assert_eq(line_range(text, 5, Point(1, 1), 6), (4, 8))
  assert_eq(line_range(text, 17, Point(2, 2), 30), (15, 20))
  assert_eq(line_range(text, 17, Point(2, 2), 4), (15, 19))
}

///|
test "get_line_trims" {
  let text = b"   foo\nbar\n"
  assert_eq(line_range(text, 0, Point(0, 0), 10), (3, 6))
  let text = b"\t func foo \nbar\n"
  assert_eq(line_range(text, 0, Point(0, 0), 10), (2, 10))
  let r = line_range(text, 0, Point(0, 0), 14)
  assert_eq(r, (2, 10))
  assert_eq(@utf8.decode_lossy(text[r.0:r.1]), "func foo")
  let r = line_range(text, 12, Point(1, 0), 14)
  assert_eq(r, (12, 15))
  assert_eq(@utf8.decode_lossy(text[r.0:r.1]), "bar")
}

///|
test "string_line_range matches UTF-8 line_range across BMP, emoji, and slices" {
  let s = "abc\ndefg❤hij\nklmno"
  // "defg❤hij" -> units 4..12; with 6 UTF-8-byte budget stops before '❤' (3 bytes) -> "defg" (4..8)
  assert_eq(string_line_range(s[:], 5, 1, 30), (4, 12))
  assert_eq(s.exact_view(start=4, end=12), "defg❤hij")
  assert_eq(string_line_range(s[:], 5, 1, 6), (4, 8))
  assert_eq(s.exact_view(start=4, end=8), "defg")
  assert_eq(string_line_range(s[:], 15, 2, 30), (13, 18))
  assert_eq(string_line_range(s[:], 15, 2, 4), (13, 17))

  // 4-byte emoji surrogate pair boundary: never split surrogate pair
  let emoji = "ab😀cd\n"
  // Budget 5: 'a'(1)+'b'(1)=2, '😀' needs 4 -> 4 > 3 -> stops before '😀'
  assert_eq(string_line_range(emoji[:], 0, 0, 5), (0, 2))
  assert_eq(emoji.exact_view(start=0, end=2), "ab")
  // Budget 6: 'a'(1)+'b'(1)+'😀'(4)=6 -> includes full surrogate pair (units 0..4)
  assert_eq(string_line_range(emoji[:], 0, 0, 6), (0, 4))
  assert_eq(emoji.exact_view(start=0, end=4), "ab😀")

  // Trimming leading/trailing ASCII whitespace + CRLF + nonzero StringView slice
  let padded = "XXX\t func foo \r\nbar\nYYY"
  let view = padded[3:20]
  let r = string_line_range(view, 0, 0, 14)
  assert_eq(view.exact_view(start=r.0, end=r.1), "func foo")
}

///|
test "validate_string_len rejects oversized inputs with SourceTooLarge" {
  validate_string_len(max_tags_string_units)
  try validate_string_len(max_tags_string_units + 1) catch {
    SourceTooLarge as err =>
      assert_eq(
        Show::to_string(err),
        "Source exceeds maximum supported length for UTF-16 byte coordinates",
      )
    other => fail("expected SourceTooLarge, got \{other}")
  } noraise {
    _ => fail("expected SourceTooLarge error")
  }
}

///|
test "slice_local_name clamps out-of-bounds BytesInput endpoints" {
  assert_true(
    slice_local_name(BytesInput(b"abc"), (0, 6)) == BytesSlice(b"abc"[:]),
  )
}
