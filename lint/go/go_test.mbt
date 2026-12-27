///|
fn matches(pattern : String, code : String) -> Array[String] raise {
  let tree = parse(code)
  assert_eq(tree.errors.length(), 0)
  let report = @lint.check_file(tree, [rule(pattern)])
  assert_eq(report.abandoned.length(), 0)
  report.findings.map(f => tree.source.text(f.start, f.end))
}

///|
fn parse(code : String) -> @lint.SyntaxTree {
  let grammar = @go.go.grammar_for_path("a.go").unwrap()
  @lint.SyntaxTree::parse(@go.go, grammar, @utf8.encode(code)).unwrap()
}

///|
fn rule(pattern : String, fix? : String) -> @lint.Rule raise {
  {
    id: "test",
    message: "",
    severity: Error,
    language: @go.go,
    body: Search(Pattern(@lint.Pattern::compile(@go.go, pattern))),
    fix,
    fix_regex: None,
    metadata: Json::null(),
    paths: @lint.PathFilter::all(),
  }
}

///|
#callsite(autofill(loc))
fn check_file(
  pattern : String,
  code : String,
  expected : Array[String],
  loc~ : SourceLoc,
) -> Unit raise {
  @debug.assert_eq(matches(pattern, code), expected, loc~)
}

///|
#callsite(autofill(loc))
fn check(
  pattern : String,
  code : String,
  expected : Array[String],
  loc~ : SourceLoc,
) -> Unit raise {
  @debug.assert_eq(
    matches(pattern, "package p\nfunc body() {\n\{code}\n}"),
    expected,
    loc~,
  )
}

///|
fn fixed(pattern : String, fix : String, code : String) -> String raise {
  let tree = parse(code)
  let report = @lint.check_file(tree, [rule(pattern, fix~)])
  @utf8.decode_lossy(@lint.apply_fixes(tree.source, report.findings).0)
}

///|
fn pattern_error(pattern : String) -> (String, Int32) {
  try @lint.Pattern::compile(@go.go, pattern) catch {
    PatternError(message~, offset~) => (message, offset)
  } noraise {
    _ => ("no error", -1)
  }
}

///|
test "metavariables and expressions" {
  assert_true(@go.go.is_named("go"))
  assert_true(@go.go.is_named("golang"))
  check("$X == $X", "_ = a.b == a.b\n_ = a == b", ["a.b == a.b"])
  // Layout, comments and parentheses do not matter.
  check("$X == $X", "_ = p(1) == (p( /* c */ 1))", ["p(1) == (p( /* c */ 1))"])
  check("$_ == $_", "_ = a == b", ["a == b"])
  check("p($X, $X)", "p(1, 1)\np(1, 2)\np(g(a), g(a))", [
    "p(1, 1)", "p(g(a), g(a))",
  ])
  check("$X.$F()", "a.b()\na.c\nf()", ["a.b()"])
  // Same identifier across expression and field positions.
  check("$F($X.$F)", "p(x.p)\np(x.g)", ["p(x.p)"])
}

///|
test "literals" {
  check("p(\"a\")", "p(\"a\")\np(\"b\")", ["p(\"a\")"])
  check("p(\"...\")", "p(\"a\")\np(\"\")\np(`raw`)\np(a)", [
    "p(\"a\")", "p(\"\")", "p(`raw`)",
  ])
  check("p(\"=~/^ab+$/\")", "p(\"abb\")\np(\"xabb\")\np(`abbb`)", [
    "p(\"abb\")", "p(`abbb`)",
  ])
  check("p(\"$S\", \"$S\")", "p(\"a\", \"a\")\np(\"a\", \"b\")", [
    "p(\"a\", \"a\")",
  ])
  // Numbers match by value.
  check("p(16)", "p(16)\np(0x10)\np(1_6)\np(17)", ["p(16)", "p(0x10)", "p(1_6)"])
  check("p(1.5)", "p(1.5)\np(1.6)", ["p(1.5)"])
  check("p('a', $X)", "p('a', 1)\np('b', 1)", ["p('a', 1)"])
  check("p(-1)", "p(-1)\np(1)", ["p(-1)"])
}

///|
test "ellipsis and calls" {
  let code = "p()\np(1)\np(1, 2)\np(1, 2, 3)\ng(1)"
  check("p(...)", code, ["p()", "p(1)", "p(1, 2)", "p(1, 2, 3)"])
  check("p()", code, ["p()"])
  check("p(1, ...)", code, ["p(1)", "p(1, 2)", "p(1, 2, 3)"])
  check("p(..., 3)", code, ["p(1, 2, 3)"])
  check("p(..., 2, ...)", code, ["p(1, 2)", "p(1, 2, 3)"])
  check("p($...ARGS, 3)", code, ["p(1, 2, 3)"])
  // Composite literals and slices.
  check(
    "tls.Config{..., InsecureSkipVerify: true, ...}",
    "_ = tls.Config{MinVersion: 1, InsecureSkipVerify: true}\n_ = tls.Config{InsecureSkipVerify: false}",
    ["tls.Config{MinVersion: 1, InsecureSkipVerify: true}"],
  )
  check("[]int{..., 2, ...}", "_ = []int{1, 2, 3}\n_ = []int{1, 3}", [
    "[]int{1, 2, 3}",
  ])
}

///|
test "statements and sequences" {
  let code =
    #|f := open(1)
    #|p(f)
    #|g(f)
    #|close(f)
    #|h()
  check("$X := open($_)\n...\nclose($X)", code, [
    "f := open(1)\np(f)\ng(f)\nclose(f)",
  ])
  check("p($X)\ng($X)", code, ["p(f)\ng(f)"])
  check("defer $X.Close()", "defer f.Close()\nf.Close()", ["defer f.Close()"])
  check("go $F(...)", "go work(1, 2)\nwork(1, 2)", ["go work(1, 2)"])
  check("return $X", "return\nreturn 1", ["return 1"])
}

///|
test "conditionals, loops and switch" {
  let ifs = "if a { b() }\nif a { b() } else { c() }\nif x := f(); a { b() }"
  check("if a { b() }", ifs, [
    "if a { b() }", "if a { b() } else { c() }", "if x := f(); a { b() }",
  ])
  check("if a { b() } else { $E }", ifs, ["if a { b() } else { c() }"])
  check("if $C", ifs, [
    "if a { b() }", "if a { b() } else { c() }", "if x := f(); a { b() }",
  ])
  let loops =
    #|for i := 0; i < n; i++ { f(i) }
    #|for k, v := range m { g(k, v) }
    #|for ok { h() }
  check("for $K, $V := range $M { ... }", loops, [
    "for k, v := range m { g(k, v) }",
  ])
  check("for $C { ... }", loops, [
    "for i := 0; i < n; i++ { f(i) }", "for k, v := range m { g(k, v) }", "for ok { h() }",
  ])
  // Unordered switch cases and optional default.
  let sw =
    #|switch x {
    #|case 1:
    #|  a()
    #|case 2:
    #|  b()
    #|default:
    #|  c()
    #|}
  check("switch $X { case 2: b()\ncase 1: a() }", sw, [sw])
  check("switch $X { case 1: a() }", sw, [sw])
  check("switch $X { case 1: b() }", sw, [])
  check("switch $X { default: c() }", sw, [sw])
  check("case 2: $S", sw, ["case 2:\n  b()\n"])
}

///|
test "definitions and optional parts" {
  let code =
    #|package p
    #|
    #|func a() { f() }
    #|
    #|func b[T any](x T) int { return 1 }
    #|
    #|func (s *S) m(x int) error { return nil }
    #|
    #|type S struct {
    #|  A int `json:"a"`
    #|  B string
    #|}
    #|
    #|var x int = 1
    #|var y = 1
  check_file("func $F(...) { ... }", code, [
    "func a() { f() }", "func b[T any](x T) int { return 1 }",
  ])
  check_file("func $F(...)", code, [
    "func a() { f() }", "func b[T any](x T) int { return 1 }",
  ])
  check_file("func ($R $T) $M(...) { ... }", code, [
    "func (s *S) m(x int) error { return nil }",
  ])
  check_file("type $S struct { ...; B string }", code, [
    "type S struct {\n  A int `json:\"a\"`\n  B string\n}",
  ])
  check_file("var $X = 1", code, ["var x int = 1", "var y = 1"])
}

///|
test "autofix" {
  assert_eq(
    fixed(
      "fmt.Sprintf(\"%s\", $X)", "$X", "package p\nfunc f(s string) string {\n  return fmt.Sprintf(\"%s\", s)\n}\n",
    ),
    "package p\nfunc f(s string) string {\n  return s\n}\n",
  )
  assert_eq(
    fixed(
      "old($...ARGS)", "modern($...ARGS)", "package p\nfunc f() { old(1, 2, 3) }\n",
    ),
    "package p\nfunc f() { modern(1, 2, 3) }\n",
  )
}

///|
test "semgrep rules suite" {
  let yaml =
    #|rules:
    #|  - id: tls-skip-verify
    #|    message: Disabling TLS certificate verification
    #|    severity: ERROR
    #|    languages: [go]
    #|    pattern: "tls.Config{..., InsecureSkipVerify: true, ...}"
    #|  - id: weak-hash-md5
    #|    message: MD5 is weak
    #|    severity: WARNING
    #|    languages: [go]
    #|    pattern-either:
    #|      - pattern: md5.New()
    #|      - pattern: md5.Sum(...)
    #|  - id: self-comparison
    #|    message: Comparing `$X` with itself
    #|    severity: WARNING
    #|    languages: [go]
    #|    patterns:
    #|      - pattern-either:
    #|          - pattern: $X == $X
    #|          - pattern: $X != $X
    #|      - pattern-not: 1 == 1
    #|  - id: sprint-redundant
    #|    message: Simplify `fmt.Sprintf`
    #|    severity: INFO
    #|    languages: [go]
    #|    pattern: fmt.Sprintf("%s", $X)
    #|    fix: $X
    #|  - id: exec-shell-command
    #|    message: Shell execution
    #|    severity: ERROR
    #|    languages: [go]
    #|    pattern-either:
    #|      - pattern: exec.Command("sh", "-c", ...)
    #|      - pattern: exec.Command("bash", "-c", ...)
    #|  - id: empty-error-branch
    #|    message: Empty error check
    #|    severity: WARNING
    #|    languages: [go]
    #|    pattern: "if $ERR != nil {}"
  let code =
    #|package sample
    #|func test(data []byte, a, b int, name string, err error) {
    #|  // ruleid: tls-skip-verify
    #|  _ = &tls.Config{MinVersion: 1, InsecureSkipVerify: true}
    #|  // ok: tls-skip-verify
    #|  _ = &tls.Config{MinVersion: 1, InsecureSkipVerify: false}
    #|  // ruleid: weak-hash-md5
    #|  _ = md5.New()
    #|  // ruleid: weak-hash-md5
    #|  _ = md5.Sum(data)
    #|  // ok: weak-hash-md5
    #|  _ = sha256.Sum256(data)
    #|  // ruleid: self-comparison
    #|  _ = a == a
    #|  // ok: self-comparison
    #|  _ = a == b
    #|  // ok: self-comparison
    #|  _ = 1 == 1
    #|  // ruleid: sprint-redundant
    #|  _ = fmt.Sprintf("%s", name)
    #|  // ok: sprint-redundant
    #|  _ = fmt.Sprintf("hi %s", name)
    #|  // ruleid: exec-shell-command
    #|  _ = exec.Command("sh", "-c", name)
    #|  // ok: exec-shell-command
    #|  _ = exec.Command("ls", "-la")
    #|  // ruleid: empty-error-branch
    #|  if err != nil {}
    #|  // ok: empty-error-branch
    #|  if err != nil { println(err) }
    #|}
  let loaded = @rules.load(yaml, [@go.go])
  @debug.assert_eq(loaded.errors, [])
  let tree = parse(code)
  assert_eq(tree.errors.length(), 0)
  let report = @lint.check_file(tree, loaded.rules)
  assert_eq(report.abandoned.length(), 0)
  let anns = @lint.annotations(tree.source)
  for r in loaded.rules {
    let mismatches = @lint.compare_annotations(
      r.id,
      anns,
      tree.source,
      report.findings,
    )
    assert_eq(mismatches.length(), 0)
  }
}

///|
test "invalid patterns" {
  assert_true(pattern_error("p($X").0 is "the pattern is not valid go code")
  assert_true(pattern_error("").0 is "the pattern is empty")
  assert_true(pattern_error("// comment").0 is "the pattern is empty")
  assert_true(pattern_error("...").0 is "a pattern cannot be just an ellipsis")
  assert_true(
    pattern_error("p($x)").0
    is "invalid metavariable: the name must match [A-Z_][A-Z_0-9]*",
  )
  assert_true(
    pattern_error("a$X").0 is "a metavariable or `...` is used inside a token",
  )
}
