///|
test "php heredoc guard uses unsigned arithmetic" {
  // `word_size` wraps modulo 2^32.
  inspect(php_word_size(536870912), content="2147483648")
  inspect(php_word_size(1073741824), content="0")
  inspect(php_heredoc_overflows(1, php_word_size(536870912)), content="true")
  // A wrapped word size of 0 passes the guard (and nothing is copied).
  inspect(php_heredoc_overflows(1, php_word_size(1073741824)), content="false")
  inspect(php_heredoc_overflows(1, php_word_size(254)), content="false")
  inspect(php_heredoc_overflows(1, php_word_size(255)), content="true")
}
