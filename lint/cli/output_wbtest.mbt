///|
test "CRLF long-line regex finding on LF does not panic in text or JSON output" {
  let long_line = "let x = \"" +
    Array::make(250, "a").join("") +
    "\"\r\nlet y = 1\r\n"
  let grammar = @ocaml.ocaml.grammar_for_path("a.ml").unwrap()
  let tree = @lint.SyntaxTree::parse(
    @ocaml.ocaml,
    grammar,
    @utf8.encode(long_line),
  ).unwrap()
  let file = @rules.load(
    (
      #|rules:
      #|  - id: newline
      #|    message: lf
      #|    severity: INFO
      #|    languages: [ocaml]
      #|    pattern-regex: "\n"
    ),
    [@ocaml.ocaml],
  )
  assert_eq(file.errors.length(), 0)
  let report = @lint.check_file(tree, file.rules)
  assert_true(report.findings.length() >= 1)
  let finding = report.findings[0]
  // Should not panic when `finding.start` is the LF after a >200-byte CRLF line.
  ignore(finding_text("a.ml", tree.source, finding))
  ignore(finding_json("a.ml", tree.source, finding))
}
