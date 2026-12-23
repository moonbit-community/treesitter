///|
test "offsets are those of JavaScript strings" {
  let result = @json.parse(
    @demo.search("a.ml", "let é = \"𝒳\", f 1", "f $X"),
  )
  guard result is { "findings": [{ "from": from, "to": to, .. }], .. } else {
    fail(result.stringify())
  }
  assert_eq(from, 14)
  assert_eq(to, 17)
}

///|
test "rules, fixes and errors" {
  let rules =
    #|rules:
    #|  - id: good
    #|    message: m
    #|    severity: INFO
    #|    languages: [ocaml]
    #|    pattern: f $X
    #|    fix: g $X
    #|  - id: bad
    #|    message: m
    #|    severity: INFO
    #|    languages: [ocaml]
    #|    pattern-regex: x
  let result = @json.parse(@demo.lint("a.ml", "let x = f 1", rules))
  guard result
    is {
      "fixed": String(fixed),
      "errors": [{ "rule": "bad", "line": line, .. }],
      ..
    } else {
    fail(result.stringify())
  }
  assert_eq(fixed, "let x = g 1")
  assert_eq(line, 12)
}
