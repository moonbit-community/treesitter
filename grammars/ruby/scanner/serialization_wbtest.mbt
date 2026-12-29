///|
test "ruby guards use unsigned arithmetic" {
  inspect(ruby_heredoc_overflows(2, 2147483644), content="true")
  inspect(ruby_heredoc_overflows(2, 1019), content="false")
  inspect(ruby_heredoc_overflows(2, 1020), content="true")
  inspect(ruby_literals_overflow(204), content="false")
  inspect(ruby_literals_overflow(205), content="true")
  // 858993460 * 5 wraps to 4.
  inspect(ruby_literals_overflow(858993460), content="false")
}

///|
#panic
test "ruby deserialize assertion" {
  // One heredoc with an empty word, followed by a stray byte: the C scanner
  // fails `assert(size == length)`.
  let scanner : RubyScanner = {
    has_leading_whitespace: false,
    literal_stack: [],
    open_heredocs: [],
  }
  scanner.deserialize(b"\x00\x01\x00\x00\x00\x00x")
}
