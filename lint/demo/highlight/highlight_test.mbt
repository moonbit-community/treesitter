///|
fn tokens(language : String, text : String) -> Array[(String, String)] raise {
  let tokens : Array[(Int32, Int32, String)] = @json.from_json(
    @json.parse(@highlight.highlight(language, text)),
  )
  tokens.map(token => {
    (text.clamped_view(start=token.0, end=token.1).to_owned(), token.2)
  })
}

///|
test "the languages of the page" {
  @debug.assert_eq(tokens("other", "let x = 1"), [])
  let moonbit = tokens("moonbit", "// 🎉\nlet x = \"é\"\n\nfn f() { 12 }")
  assert_true(moonbit.contains(("// 🎉", "comment")))
  assert_true(moonbit.contains(("let", "keyword")))
  assert_true(moonbit.contains(("\"é\"", "string")))
  assert_true(moonbit.contains(("12", "number")))
  let ocaml = tokens("ocaml", "(* a\n b *)\nlet x = 12")
  assert_true(ocaml.contains((" b *)", "comment")))
  assert_true(ocaml.contains(("let", "keyword")))
  assert_true(ocaml.contains(("12", "number")))
  let yaml = tokens("yaml", "rules:\n  - id: a # b")
  assert_true(yaml.contains(("# b", "comment")))
  let py = tokens("python", "def f(x):\n    return 1")
  assert_true(py.contains(("def", "keyword")))
  assert_true(py.contains(("1", "number")))
  let rs = tokens("rust", "fn main() { let x = 42; }")
  assert_true(rs.contains(("fn", "keyword")))
  assert_true(rs.contains(("42", "number")))
  let go = tokens("go", "func main() { return }")
  assert_true(go.contains(("func", "keyword")))
  let js = tokens("javascript", "const x = 'hi'")
  assert_true(js.contains(("const", "keyword")))
  assert_true(js.contains(("'hi'", "string")))
}
