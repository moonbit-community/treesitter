///|
test "Source byte_length, equal_ranges, and slice_string" {
  let bytes_src = Source::BytesInput(b"hello world")
  assert_eq(bytes_src.byte_length(), 11)
  assert_true(bytes_src.equal_ranges((0, 5), (0, 5)))
  assert_false(bytes_src.equal_ranges((0, 5), (6, 11)))

  let full = "xx😀中a😀中yy"
  // Slice out "😀中a😀中" (length 7 UTF-16 code units: 2+1+1+2+1)
  let view = full[2:9]
  let str_src = Source::StringInput(view)
  assert_eq(str_src.byte_length(), 14)
  assert_eq(str_src.slice_string(0, 6), "😀中")
  assert_eq(str_src.slice_string(8, 14), "😀中")
  assert_true(str_src.equal_ranges((0, 6), (8, 14)))
  assert_false(str_src.equal_ranges((0, 6), (6, 8)))
}

///|
#panic
test "Source::slice_string aborts on odd byte offset" {
  let str_src = Source::StringInput("abc"[:])
  ignore(str_src.slice_string(1, 4))
}

///|
#panic
test "Source::slice_string aborts on out of bounds" {
  let str_src = Source::StringInput("abc"[:])
  ignore(str_src.slice_string(0, 8))
}

///|
#panic
test "Source::slice_string aborts on split surrogate pair" {
  let str_src = Source::StringInput("😀"[:])
  ignore(str_src.slice_string(0, 2))
}
