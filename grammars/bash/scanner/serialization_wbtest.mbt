///|
test "bash heredoc guard uses size_t arithmetic" {
  inspect(bash_heredoc_overflows(4, 2147483637), content="true")
  inspect(bash_heredoc_overflows(4, 1012), content="false")
  inspect(bash_heredoc_overflows(4, 1013), content="true")
}
