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
    #|    fix-regex: x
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

///|
test "a file of another language" {
  let result = @json.parse(@demo.search("a.txt", "let x = 1", "1"))
  guard result
    is {
      "errors": [{ "message": _, .. }],
      "findings": [],
      "total": Number(0, ..),
      "syntaxErrors": [],
      "fixes": Number(0, ..),
      ..
    } else {
    fail(result.stringify())
  }
}

///|
test "the file name chooses the language" {
  let result = @json.parse(
    @demo.search("a.mbt", "let x = f(1, l=2)", "f($X, l=$L)"),
  )
  guard result
    is { "errors": [], "findings": [{ "from": Number(8, ..), .. }], .. } else {
    fail(result.stringify())
  }
  // Rules for another language are not run.
  let rules =
    #|rules:
    #|  - id: other
    #|    message: m
    #|    severity: INFO
    #|    languages: [ocaml]
    #|    pattern: "1"
  let result = @json.parse(@demo.lint("a.mbt", "let x = 1", rules))
  guard result is { "errors": [{ "rule": "other", .. }], "findings": [], .. } else {
    fail(result.stringify())
  }
}

///|
test "new languages work in the demo" {
  let py = @json.parse(
    @demo.search("a.py", "def f(x):\n    return eval(x)\n", "eval($X)"),
  )
  guard py is { "errors": [], "total": Number(1, ..), .. } else {
    fail(py.stringify())
  }
  let rs = @json.parse(
    @demo.search("a.rs", "fn f(x: Option<i32>) { x.unwrap(); }", "$X.unwrap()"),
  )
  guard rs is { "errors": [], "total": Number(1, ..), .. } else {
    fail(rs.stringify())
  }
  let go = @json.parse(
    @demo.search(
      "a.go", "package main\nfunc f() { fmt.Println(1) }", "fmt.Println(...)",
    ),
  )
  guard go is { "errors": [], "total": Number(1, ..), .. } else {
    fail(go.stringify())
  }
  let js = @json.parse(
    @demo.search("a.js", "if (a == b) { eval(c); }", "$X == $Y"),
  )
  guard js is { "errors": [], "total": Number(1, ..), .. } else {
    fail(js.stringify())
  }
}

///|
test "cross-language metavariable-pattern works in the demo" {
  let rules =
    #|rules:
    #|  - id: embedded-json
    #|    message: insecure TLS in embedded JSON
    #|    severity: ERROR
    #|    languages: [ocaml]
    #|    patterns:
    #|      - pattern: parse_cfg $RAW
    #|      - metavariable-pattern:
    #|          metavariable: $RAW
    #|          language: json
    #|          pattern: '"rejectUnauthorized": $VAL'
    #|      - focus-metavariable: $VAL
    #|    fix: "true"
  let result = @json.parse(
    @demo.lint(
      "a.ml", "let _ = parse_cfg \"{\\\"rejectUnauthorized\\\": false}\"", rules,
    ),
  )
  guard result
    is {
      "errors": [],
      "total": Number(1, ..),
      "fixed": String(
        "let _ = parse_cfg \"{\\\"rejectUnauthorized\\\": true}\"",
      ),
      ..
    } else {
    fail(result.stringify())
  }
}
