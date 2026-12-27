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
  let grammar = @rust.rust.grammar_for_path("a.rs").unwrap()
  @lint.SyntaxTree::parse(@rust.rust, grammar, @utf8.encode(code)).unwrap()
}

///|
fn rule(pattern : String, fix? : String) -> @lint.Rule raise {
  {
    id: "test",
    message: "",
    severity: Error,
    language: @rust.rust,
    body: Search(Pattern(@lint.Pattern::compile(@rust.rust, pattern))),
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
  @debug.assert_eq(matches(pattern, "fn body() {\n\{code}\n}"), expected, loc~)
}

///|
fn fixed(pattern : String, fix : String, code : String) -> String raise {
  let tree = parse(code)
  let report = @lint.check_file(tree, [rule(pattern, fix~)])
  @utf8.decode_lossy(@lint.apply_fixes(tree.source, report.findings).0)
}

///|
fn pattern_error(pattern : String) -> (String, Int32) {
  try @lint.Pattern::compile(@rust.rust, pattern) catch {
    PatternError(message~, offset~) => (message, offset)
  } noraise {
    _ => ("no error", -1)
  }
}

///|
test "metavariables and expressions" {
  assert_true(@rust.rust.is_named("rust"))
  assert_true(@rust.rust.is_named("rs"))
  check("$X == $X", "let _ = a.b == a.b; let _ = a == b;", ["a.b == a.b"])
  // Layout, comments (including nested block comments) and parentheses.
  check("$X == $X", "let _ = p(1) == (p( /* outer /* inner */ */ 1));", [
    "p(1) == (p( /* outer /* inner */ */ 1))",
  ])
  check("$_ == $_", "let _ = a == b;", ["a == b"])
  check("p($X, $X)", "p(1, 1); p(1, 2); p(g(a), g(a),);", [
    "p(1, 1)", "p(g(a), g(a),)",
  ])
  check("$X.$F()", "a.b(); a.c; f();", ["a.b()"])
  check("$F($X.$F)", "p(x.p); p(x.g);", ["p(x.p)"])
  check("$M::$F(1)", "std::foo(1); bar(1);", ["std::foo(1)"])
}

///|
test "literals" {
  check("p(\"a\")", "p(\"a\"); p(\"b\");", ["p(\"a\")"])
  check(
    "p(\"...\")",
    "p(\"a\"); p(\"\"); p(r\"raw\"); p(r#\"raw2\"#); p(b\"bytes\"); p(a);",
    ["p(\"a\")", "p(\"\")", "p(r\"raw\")", "p(r#\"raw2\"#)"],
  )
  check("p(\"=~/^ab+$/\")", "p(\"abb\"); p(\"xabb\"); p(r#\"abbb\"#);", [
    "p(\"abb\")", "p(r#\"abbb\"#)",
  ])
  check("p(\"$S\", \"$S\")", "p(\"a\", \"a\"); p(\"a\", \"b\");", [
    "p(\"a\", \"a\")",
  ])
  // Numbers match by value.
  check("p(16)", "p(16); p(0x10); p(1_6); p(16u32); p(17);", [
    "p(16)", "p(0x10)", "p(1_6)",
  ])
  check("p(16u32)", "p(16u32); p(16);", ["p(16u32)"])
  check("p('a', $X)", "p('a', 1); p('b', 1);", ["p('a', 1)"])
  // Lifetimes are not character literals.
  check_file(
    "fn $F<'a>($X: &'a str)",
    "fn f<'a>(s: &'a str) {}\nfn g(s: i32) {}",
    ["fn f<'a>(s: &'a str) {}"],
  )
}

///|
test "ellipsis, calls and macros" {
  let code = "p(); p(1); p(1, 2); p(1, 2, 3); g(1);"
  check("p(...)", code, ["p()", "p(1)", "p(1, 2)", "p(1, 2, 3)"])
  check("p(1, ...)", code, ["p(1)", "p(1, 2)", "p(1, 2, 3)"])
  check("p(..., 3)", code, ["p(1, 2, 3)"])
  check("p(..., 2, ...)", code, ["p(1, 2)", "p(1, 2, 3)"])
  check("p($...ARGS, 3)", code, ["p(1, 2, 3)"])
  check("[..., 2, ...]", "let _ = [1, 2, 3]; let _ = [1, 3];", ["[1, 2, 3]"])
  check(
    "println!(\"=~/^debug/\", ...)",
    "println!(\"debug: {}\", x); println!(\"info: {}\", x);",
    ["println!(\"debug: {}\", x)"],
  )
}

///|
test "statements and let" {
  let code =
    #|let f = open(1);
    #|p(f);
    #|g(f);
    #|close(f);
    #|h();
  check("let $X = open($_);\n...\nclose($X);", code, [
    "let f = open(1);\np(f);\ng(f);\nclose(f)",
  ])
  check("p($X); g($X);", code, ["p(f);\ng(f)"])
  let lets = "let a = 1; let mut b = 1; let c: i32 = 1; let mut d: i32 = 1; let e = 2;"
  check("let $X = 1;", lets, [
    "let a = 1;", "let mut b = 1;", "let c: i32 = 1;", "let mut d: i32 = 1;",
  ])
  check("let mut $X = 1;", lets, ["let mut b = 1;", "let mut d: i32 = 1;"])
  check("unsafe { ... }", "unsafe { foo(); } bar();", ["unsafe { foo(); }"])
}

///|
test "conditionals, loops and match" {
  let ifs = "if a { b(); } if a { b(); } else { c(); }"
  check("if a { b(); }", ifs, ["if a { b(); }", "if a { b(); } else { c(); }"])
  check("if a { b(); } else { $E }", ifs, ["if a { b(); } else { c(); }"])
  check("if $C", ifs, ["if a { b(); }", "if a { b(); } else { c(); }"])
  let loops =
    #|while ok { f(); }
    #|'outer: while ok { g(); }
    #|for x in items { h(x); }
  check("while $C { ... }", loops, [
    "while ok { f(); }", "'outer: while ok { g(); }",
  ])
  check("for $X in $Y { ... }", loops, ["for x in items { h(x); }"])
  // Unordered match arms.
  let m = "match x { Some(y) => y, None => 0 }"
  check("match $X { None => 0, Some($Y) => $Y }", m, [m])
  check("match $X { None => 0 }", m, [m])
  check("match $X { ... }", m, [m])
  check("match $X { None => 1 }", m, [])
  check("Some($Y) => $Y", m, ["Some(y) => y,"])
}

///|
test "definitions and optional parts" {
  let code =
    #|fn a() { 1; }
    #|pub async fn b<T>(x: T) -> i32 where T: Copy { 2 }
    #|pub struct S<T> {
    #|  pub a: T,
    #|  b: String,
    #|}
    #|enum E { A, B(i32) }
    #|impl<T> S<T> {
    #|  pub fn get(&self) -> i32 { 0 }
    #|}
  check_file("fn $F(...) { ... }", code, [
    "fn a() { 1; }", "pub async fn b<T>(x: T) -> i32 where T: Copy { 2 }", "pub fn get(&self) -> i32 { 0 }",
  ])
  check_file("fn $F(...)", code, [
    "fn a() { 1; }", "pub async fn b<T>(x: T) -> i32 where T: Copy { 2 }", "pub fn get(&self) -> i32 { 0 }",
  ])
  check_file("pub fn $F(...)", code, [
    "pub async fn b<T>(x: T) -> i32 where T: Copy { 2 }", "pub fn get(&self) -> i32 { 0 }",
  ])
  check_file("struct $S { ..., b: String }", code, [
    "pub struct S<T> {\n  pub a: T,\n  b: String,\n}",
  ])
  check_file("enum $E { ..., B($T) }", code, ["enum E { A, B(i32) }"])
}

///|
test "autofix" {
  assert_eq(
    fixed(
      "$X.len() == 0", "$X.is_empty()", "fn f(v: Vec<i32>) -> bool { v.len() == 0 }",
    ),
    "fn f(v: Vec<i32>) -> bool { v.is_empty() }",
  )
  assert_eq(
    fixed("old($...ARGS)", "new_fn($...ARGS)", "fn f() { old(1, 2); }"),
    "fn f() { new_fn(1, 2); }",
  )
}

///|
test "semgrep rules suite" {
  let yaml =
    #|rules:
    #|  - id: unsafe-block-audit
    #|    message: unsafe block
    #|    severity: INFO
    #|    languages: [rust]
    #|    pattern: "unsafe { ... }"
    #|  - id: panic-unwrap
    #|    message: avoid unwrap
    #|    severity: WARNING
    #|    languages: [rust]
    #|    pattern: $X.unwrap()
    #|  - id: tls-accept-invalid-certs
    #|    message: invalid TLS
    #|    severity: ERROR
    #|    languages: [rust]
    #|    pattern-either:
    #|      - pattern: $X.danger_accept_invalid_certs(true)
    #|      - pattern: $X.danger_accept_invalid_hostnames(true)
    #|  - id: redundant-bool-if
    #|    message: redundant bool if
    #|    severity: INFO
    #|    languages: [rust]
    #|    pattern: "if $C { true } else { false }"
    #|    fix: $C
    #|  - id: len-equals-zero
    #|    message: use is_empty
    #|    severity: INFO
    #|    languages: [rust]
    #|    pattern-either:
    #|      - pattern: $X.len() == 0
    #|      - pattern: 0 == $X.len()
    #|    fix: $X.is_empty()
    #|  - id: weak-transmute
    #|    message: transmute
    #|    severity: ERROR
    #|    languages: [rust]
    #|    pattern-either:
    #|      - pattern: std::mem::transmute(...)
    #|      - pattern: core::mem::transmute(...)
    #|      - pattern: mem::transmute(...)
  let code =
    #|fn demo(v: Vec<i32>, opt: Option<i32>, ptr: *const i32, flag: bool) -> bool {
    #|  // ruleid: unsafe-block-audit
    #|  let _val = unsafe { *ptr };
    #|  // ruleid: panic-unwrap
    #|  let _x = opt.unwrap();
    #|  // ok: panic-unwrap
    #|  let _y = opt.unwrap_or(0);
    #|  // ruleid: len-equals-zero
    #|  if v.len() == 0 { return false; }
    #|  // ok: len-equals-zero
    #|  if v.is_empty() { return false; }
    #|  // ruleid: redundant-bool-if
    #|  if flag { true } else { false }
    #|}
    #|fn tls_client(b: Builder, x: u32) {
    #|  // ruleid: tls-accept-invalid-certs
    #|  let _a = b.danger_accept_invalid_certs(true);
    #|  // ok: tls-accept-invalid-certs
    #|  let _b = b.danger_accept_invalid_certs(false);
    #|  // ruleid: unsafe-block-audit
    #|  let _c: f32 = unsafe {
    #|    // ruleid: weak-transmute
    #|    std::mem::transmute(x)
    #|  };
    #|  // ok: weak-transmute
    #|  let _d = f32::from_bits(x);
    #|}
  let loaded = @rules.load(yaml, [@rust.rust])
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
  assert_true(pattern_error("p($X").0 is "the pattern is not valid rust code")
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
