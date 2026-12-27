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
  let grammar = @c.c.grammar_for_path("a.c").unwrap()
  @lint.SyntaxTree::parse(@c.c, grammar, @utf8.encode(code)).unwrap()
}

///|
fn rule(pattern : String, fix? : String) -> @lint.Rule raise {
  {
    id: "test",
    message: "",
    severity: Error,
    language: @c.c,
    body: Search(Pattern(@lint.Pattern::compile(@c.c, pattern))),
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
    matches(pattern, "void body() {\n\{code}\n}"),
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
  try @lint.Pattern::compile(@c.c, pattern) catch {
    PatternError(message~, offset~) => (message, offset)
  } noraise {
    _ => ("no error", -1)
  }
}

///|
test "metavariables and expressions" {
  assert_true(@c.c.is_named("c"))
  assert_true(@c.c.grammar_for_path("header.h") is Some(_))
  check("$X == $X", "int r = a.b == a.b; int s = a == b;", ["a.b == a.b"])
  // Layout, comments and parentheses do not matter.
  check("$X == $X", "int r = p(1) == (p( /* c */ 1));", [
    "p(1) == (p( /* c */ 1))",
  ])
  check("$_ == $_", "int r = a == b;", ["a == b"])
  check("p($X, $X)", "p(1, 1); p(1, 2); p(g(a), g(a));", [
    "p(1, 1)", "p(g(a), g(a))",
  ])
  check("$P->$F", "a->x; a.x;", ["a->x"])
  check("$F($X.$F)", "p(x.p); p(x.g);", ["p(x.p)"])
  check("*$P", "int x = *ptr; int y = ptr;", ["*ptr"])
}

///|
test "literals" {
  check("p(\"a\")", "p(\"a\"); p(\"b\");", ["p(\"a\")"])
  check("p(\"...\")", "p(\"a\"); p(\"\"); p(L\"wide\"); p(a);", [
    "p(\"a\")", "p(\"\")",
  ])
  check("p(\"=~/^ab+$/\")", "p(\"abb\"); p(\"xabb\");", ["p(\"abb\")"])
  check("p(\"$S\", \"$S\")", "p(\"a\", \"a\"); p(\"a\", \"b\");", [
    "p(\"a\", \"a\")",
  ])
  // Numbers match by value.
  check("p(16)", "p(16); p(0x10); p(16UL); p(17);", ["p(16)", "p(0x10)"])
  check("p(16UL)", "p(16UL); p(16);", ["p(16UL)"])
  check("p('a', $X)", "p('a', 1); p('b', 1);", ["p('a', 1)"])
  check("p(-1)", "p(-1); p(1);", ["p(-1)"])
}

///|
test "ellipsis and calls" {
  let code = "p(); p(1); p(1, 2); p(1, 2, 3); g(1);"
  check("p(...)", code, ["p()", "p(1)", "p(1, 2)", "p(1, 2, 3)"])
  check("p()", code, ["p()"])
  check("p(1, ...)", code, ["p(1)", "p(1, 2)", "p(1, 2, 3)"])
  check("p(..., 3)", code, ["p(1, 2, 3)"])
  check("p(..., 2, ...)", code, ["p(1, 2)", "p(1, 2, 3)"])
  check("p($...ARGS, 3)", code, ["p(1, 2, 3)"])
  check(
    "int a[] = { ..., 2, ... };",
    "int a[] = { 1, 2, 3 }; int b[] = { 1, 3 };",
    ["int a[] = { 1, 2, 3 };"],
  )
}

///|
test "statements and sequences" {
  let code =
    #|char *p = malloc(16);
    #|use(p);
    #|free(p);
    #|free(p);
  check("free($P);\n...\nfree($P);", code, ["free(p);\nfree(p)"])
  check("char *$P = malloc($N);\n...\nfree($P);", code, [
    "char *p = malloc(16);\nuse(p);\nfree(p)", "char *p = malloc(16);\nuse(p);\nfree(p);\nfree(p)",
  ])
  check("return $X;", "return; return 1;", ["return 1;"])
}

///|
test "conditionals, loops and switch" {
  let ifs = "if (a) { b(); } if (a) { b(); } else { c(); }"
  check("if (a) { b(); }", ifs, [
    "if (a) { b(); }", "if (a) { b(); } else { c(); }",
  ])
  check("if (a) { b(); } else { $E; }", ifs, ["if (a) { b(); } else { c(); }"])
  check("if ($C) { ... }", ifs, [
    "if (a) { b(); }", "if (a) { b(); } else { c(); }",
  ])
  check("if ($C)", ifs, ["if (a) { b(); }", "if (a) { b(); } else { c(); }"])
  check(
    "while ($C) { ... }",
    "while (ok) { f(); } for (int i = 0; i < n; i++) { g(i); }",
    ["while (ok) { f(); }"],
  )
  // Unordered switch cases.
  let sw =
    #|switch (x) {
    #|case 1:
    #|  a();
    #|  break;
    #|case 2:
    #|  b();
    #|  break;
    #|default:
    #|  c();
    #|}
  check("switch ($X) { case 2: b(); break; case 1: a(); break; }", sw, [sw])
  check("switch ($X) { case 1: a(); break; }", sw, [sw])
  check("switch ($X) { case 1: b(); break; }", sw, [])
  check("case 2: b(); break;", sw, ["case 2:\n  b();\n  break;"])
}

///|
test "definitions and optional qualifiers" {
  let code =
    #|int a(int x) { return x; }
    #|static inline int b(const int x) { return x; }
    #|const int k = 1;
    #|int m = 1;
    #|struct S {
    #|  int x;
    #|  char *name;
    #|};
  check_file("int $F(int $X) { ... }", code, [
    "int a(int x) { return x; }", "static inline int b(const int x) { return x; }",
  ])
  check_file("static inline int $F(const int $X) { ... }", code, [
    "static inline int b(const int x) { return x; }",
  ])
  check_file("int $V = 1;", code, ["const int k = 1;", "int m = 1;"])
  check_file("struct $S { ...; char *name; };", code, [
    "struct S {\n  int x;\n  char *name;\n}",
  ])
}

///|
test "autofix" {
  assert_eq(
    fixed("$C ? 1 : 0", "($C)", "int f(int a) { return a > 0 ? 1 : 0; }"),
    "int f(int a) { return (a > 0); }",
  )
  assert_eq(
    fixed("old($...ARGS)", "safe($...ARGS)", "void f() { old(a, b); }"),
    "void f() { safe(a, b); }",
  )
}

///|
test "semgrep rules suite" {
  let yaml =
    #|rules:
    #|  - id: banned-gets
    #|    message: gets is unsafe
    #|    severity: ERROR
    #|    languages: [c]
    #|    pattern: gets($BUF)
    #|  - id: unsafe-strcpy
    #|    message: unsafe copy
    #|    severity: WARNING
    #|    languages: [c]
    #|    pattern-either:
    #|      - pattern: strcpy($DST, $SRC)
    #|      - pattern: strcat($DST, $SRC)
    #|  - id: double-free
    #|    message: double free
    #|    severity: ERROR
    #|    languages: [c]
    #|    patterns:
    #|      - pattern: |
    #|          free($PTR);
    #|          ...
    #|          free($PTR);
    #|      - pattern-not: |
    #|          free($PTR);
    #|          ...
    #|          $PTR = $VAL;
    #|          ...
    #|          free($PTR);
    #|  - id: format-string-printf
    #|    message: format string
    #|    severity: ERROR
    #|    languages: [c]
    #|    patterns:
    #|      - pattern: printf($FMT)
    #|      - pattern-not: printf("...")
    #|  - id: redundant-ternary-bool
    #|    message: redundant ternary
    #|    severity: INFO
    #|    languages: [c]
    #|    pattern: "$C ? 1 : 0"
    #|    fix: ($C)
    #|  - id: self-comparison
    #|    message: self comparison
    #|    severity: WARNING
    #|    languages: [c]
    #|    pattern-either:
    #|      - pattern: $X == $X
    #|      - pattern: $X != $X
  let code =
    #|void demo(char *buf, const char *src, char *p, char *q, int a, int b) {
    #|  // ruleid: banned-gets
    #|  gets(buf);
    #|  // ok: banned-gets
    #|  fgets(buf, 10, stdin);
    #|  // ruleid: unsafe-strcpy
    #|  strcpy(buf, src);
    #|  // ruleid: unsafe-strcpy
    #|  strcat(buf, src);
    #|  // ok: unsafe-strcpy
    #|  strncpy(buf, src, 10);
    #|  // ruleid: double-free
    #|  free(p);
    #|  puts("x");
    #|  free(p);
    #|  // ok: double-free
    #|  free(q);
    #|  q = malloc(16);
    #|  free(q);
    #|  // ruleid: format-string-printf
    #|  printf(src);
    #|  // ok: format-string-printf
    #|  printf("hello");
    #|  // ruleid: self-comparison
    #|  int same = a == a;
    #|  // ok: self-comparison
    #|  int diff = a == b;
    #|  // ruleid: redundant-ternary-bool
    #|  int r = diff ? 1 : 0;
    #|}
  let loaded = @rules.load(yaml, [@c.c])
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
  assert_true(pattern_error("p($X").0 is "the pattern is not valid c code")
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
