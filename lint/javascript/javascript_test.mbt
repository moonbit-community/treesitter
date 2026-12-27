///|
fn parse(code : String, path~ : String = "a.js") -> @lint.SyntaxTree {
  let grammar = @javascript.javascript.grammar_for_path(path).unwrap()
  @lint.SyntaxTree::parse(@javascript.javascript, grammar, @utf8.encode(code)).unwrap()
}

///|
fn rule(pattern : String, fix? : String) -> @lint.Rule raise {
  {
    id: "test",
    message: "",
    severity: Error,
    language: @javascript.javascript,
    body: Search(
      Pattern(@lint.Pattern::compile(@javascript.javascript, pattern)),
    ),
    fix,
    fix_regex: None,
    metadata: Json::null(),
    paths: @lint.PathFilter::all(),
  }
}

///|
fn matches(
  pattern : String,
  code : String,
  path~ : String = "a.js",
) -> Array[String] raise {
  let tree = parse(code, path~)
  assert_eq(tree.errors.length(), 0)
  let report = @lint.check_file(tree, [rule(pattern)])
  assert_eq(report.abandoned.length(), 0)
  report.findings.map(f => tree.source.text(f.start, f.end))
}

///|
#callsite(autofill(loc))
fn check(
  pattern : String,
  code : String,
  expected : Array[String],
  path~ : String = "a.js",
  loc~ : SourceLoc,
) -> Unit raise {
  @debug.assert_eq(matches(pattern, code, path~), expected, loc~)
}

///|
fn fixed(pattern : String, fix : String, code : String) -> String raise {
  let tree = parse(code)
  let report = @lint.check_file(tree, [rule(pattern, fix~)])
  @utf8.decode_lossy(@lint.apply_fixes(tree.source, report.findings).0)
}

///|
fn pattern_error(pattern : String) -> (String, Int32) {
  try @lint.Pattern::compile(@javascript.javascript, pattern) catch {
    PatternError(message~, offset~) => (message, offset)
  } noraise {
    _ => ("no error", -1)
  }
}

///|
test "language metadata and extensions" {
  assert_true(@javascript.javascript.is_named("javascript"))
  assert_true(@javascript.javascript.is_named("js"))
  assert_true(@javascript.javascript.is_named("JSX"))
  assert_true(!@javascript.javascript.is_named("typescript"))
  assert_true(@javascript.javascript.grammar_for_path("app.js") is Some(_))
  assert_true(@javascript.javascript.grammar_for_path("mod.mjs") is Some(_))
  assert_true(@javascript.javascript.grammar_for_path("lib.cjs") is Some(_))
  assert_true(@javascript.javascript.grammar_for_path("App.jsx") is Some(_))
  assert_true(@javascript.javascript.grammar_for_path("app.ts") is None)
}

///|
test "metavariables and expressions" {
  check("$X === $X", "a.b === a.b; a === b; (x) === x;", [
    "a.b === a.b", "(x) === x",
  ])
  check("$_ == $_", "a == b; a === b;", ["a == b"])
  check("$F(1)", "foo(1); obj.bar(1); foo(2);", ["foo(1)", "obj.bar(1)"])
  check("$X.$M($Y)", "a.b(1); a.b(1, 2); c(1);", ["a.b(1)"])
  check("$F($X.$F)", "foo(obj.foo); foo(obj.bar);", ["foo(obj.foo)"])
  // jQuery `$` and lowercase `$scope` are preserved while `$X` is a metavariable.
  check("$($X)", "$('.btn'); $('#id'); other('.btn');", [
    "$('.btn')", "$('#id')",
  ])
  check("$scope.$M($X)", "$scope.apply(a); $other.apply(a);", [
    "$scope.apply(a)",
  ])
}

///|
test "strings and literals" {
  check("f(\"a\")", "f(\"a\"); f('a'); f(`a`); f(\"b\");", [
    "f(\"a\")", "f('a')", "f(`a`)",
  ])
  check("f(\"...\")", "f(\"a\"); f('b'); f(`c`); f(`d ${x}`); f(y);", [
    "f(\"a\")", "f('b')", "f(`c`)",
  ])
  check("f('...')", "f(\"a\"); f('b'); f(y);", ["f(\"a\")", "f('b')"])
  check("f(\"=~/^http:\\/\\//\")", "f('http://a.test'); f('https://a.test');", [
    "f('http://a.test')",
  ])
  check("f(\"$S\", \"$S\")", "f('x', \"x\"); f('x', 'y');", ["f('x', \"x\")"])
  // Code inside template literals is still matched.
  check("eval($X)", "const s = `hello ${eval(user)}`;", ["eval(user)"])
  // Numbers match by value.
  check("f(16)", "f(16); f(0x10); f(1_6); f(16n); f(17);", [
    "f(16)", "f(0x10)", "f(1_6)",
  ])
  check("f(16n)", "f(16n); f(16);", ["f(16n)"])
}

///|
test "ellipsis and spread" {
  let code = "f(); f(1); f(1, 2); f(1, 2, 3); g(1);"
  check("f(...)", code, ["f()", "f(1)", "f(1, 2)", "f(1, 2, 3)"])
  check("f(1, ...)", code, ["f(1)", "f(1, 2)", "f(1, 2, 3)"])
  check("f(..., 3)", code, ["f(1, 2, 3)"])
  check("f($...ARGS, 3)", code, ["f(1, 2, 3)"])
  check("[..., $X, ...]", "const a = []; const b = [1, 2];", ["[1, 2]"])
  check("[...$X]", "const a = [...arr]; const b = [arr];", ["[...arr]"])
  check(
    "f({ ..., origin: \"*\", ... })",
    "f({ credentials: true, origin: '*' }); f({ origin: 'https://a.test' });",
    ["f({ credentials: true, origin: '*' })"],
  )
}

///|
test "statements, control flow, and definitions" {
  let seq =
    #|const f = open(p);
    #|read(f);
    #|write(f);
    #|close(f);
  check("const $X = open($_); ...; close($X);", seq, [
    "const f = open(p);\nread(f);\nwrite(f);\nclose(f)",
  ])
  check("if ($C) { $A; }", "if (ok) { run(); } else { stop(); }", [
    "if (ok) { run(); } else { stop(); }",
  ])
  check("if ($C)", "if (a) { b(); } if (c) { d(); } else { e(); }", [
    "if (a) { b(); }", "if (c) { d(); } else { e(); }",
  ])
  check(
    "switch ($X) { case 1: break; }",
    "switch (n) { case 0: break; case 1: break; }",
    ["switch (n) { case 0: break; case 1: break; }"],
  )
  check("switch ($X)", "switch (n) { case 0: break; }", [
    "switch (n) { case 0: break; }",
  ])
  check(
    "function $F(...) { ... }",
    "function a(x) { return x; }\nasync function b() {}\nconst c = function d(y) { return y; };",
    [
      "function a(x) { return x; }", "async function b() {}", "function d(y) { return y; }",
    ],
  )
  check(
    "async function $F(...) { ... }",
    "function a() {}\nasync function b() {}",
    ["async function b() {}"],
  )
  check(
    "class $C { ... }",
    "class A { m() {} }\nclass B extends A { x = 1; }",
    ["class A { m() {} }", "class B extends A { x = 1; }"],
  )
  check("return $X", "function f() { return 1; return; }", ["return 1;"])
  check("await $X", "async function f() { await fetch(u); }", ["await fetch(u)"])
}

///|
test "jsx and autofix" {
  check(
    "<div dangerouslySetInnerHTML={{ __html: $X }} />",
    "const el = <div dangerouslySetInnerHTML={{ __html: raw }} />;",
    ["<div dangerouslySetInnerHTML={{ __html: raw }} />"],
    path="App.jsx",
  )
  assert_eq(
    fixed(
      "$C ? true : false", "Boolean($C)", "const ok = a > 0 ? true : false;",
    ),
    "const ok = Boolean(a > 0);",
  )
  assert_eq(
    fixed("old($...ARGS)", "modern($...ARGS)", "old(1, 2, 3);"),
    "modern(1, 2, 3);",
  )
}

///|
test "semgrep-style rules and annotations" {
  let yaml =
    #|rules:
    #|  - id: no-eval
    #|    message: Avoid eval with dynamic input
    #|    severity: ERROR
    #|    languages: [javascript]
    #|    patterns:
    #|      - pattern: eval($X)
    #|      - pattern-not: eval("...")
    #|  - id: useless-ternary
    #|    message: Redundant ternary expression
    #|    severity: WARNING
    #|    languages: [javascript]
    #|    pattern: "$C ? true : false"
    #|    fix: Boolean($C)
  let loaded = @rules.load(yaml, [@javascript.javascript])
  assert_eq(loaded.errors.length(), 0)
  assert_eq(loaded.rules.length(), 2)
  let code =
    #|// ruleid: no-eval
    #|eval(userInput);
    #|// ok: no-eval
    #|eval("1 + 1");
    #|// ruleid: useless-ternary
    #|const flag = x > 0 ? true : false;
    #|// ok: useless-ternary
    #|const label = x > 0 ? "yes" : "no";
  let tree = parse(code)
  let report = @lint.check_file(tree, loaded.rules)
  let ann = @lint.annotations(tree.source)
  for r in loaded.rules {
    assert_eq(
      @lint.compare_annotations(r.id, ann, tree.source, report.findings).length(),
      0,
    )
  }
}

///|
test "rules suite" {
  let yaml =
    #|rules:
    #|  - id: dynamic-eval
    #|    message: Avoid calling `eval` on non-constant input
    #|    severity: ERROR
    #|    languages: [javascript]
    #|    patterns:
    #|      - pattern: eval($X)
    #|      - pattern-not: eval("...")
    #|  - id: unsafe-innerhtml
    #|    message: Assigning dynamic data to `innerHTML` risks XSS
    #|    severity: ERROR
    #|    languages: [javascript]
    #|    patterns:
    #|      - pattern: $EL.innerHTML = $VAL
    #|      - pattern-not: $EL.innerHTML = "..."
    #|  - id: duplicate-comparison
    #|    message: Comparing `$X` with itself is likely a bug
    #|    severity: WARNING
    #|    languages: [javascript]
    #|    pattern-either:
    #|      - pattern: $X === $X
    #|      - pattern: $X !== $X
    #|      - pattern: $X == $X
    #|      - pattern: $X != $X
    #|  - id: redundant-ternary
    #|    message: Simplify ternary returning boolean literals
    #|    severity: INFO
    #|    languages: [javascript]
    #|    pattern: "$C ? true : false"
    #|    fix: Boolean($C)
    #|  - id: weak-crypto-hash
    #|    message: Prefer SHA-256 over MD5 or SHA-1 for cryptographic hashing
    #|    severity: WARNING
    #|    languages: [javascript]
    #|    pattern-either:
    #|      - pattern: crypto.createHash("md5")
    #|      - pattern: crypto.createHash("sha1")
    #|    fix: crypto.createHash("sha256")
  let code =
    #|function handle(req, el) {
    #|  // ruleid: dynamic-eval
    #|  eval(req.body.expr);
    #|  // ok: dynamic-eval
    #|  eval("2 + 2");
    #|
    #|  // ruleid: unsafe-innerhtml
    #|  el.innerHTML = req.query.msg;
    #|  // ok: unsafe-innerhtml
    #|  el.innerHTML = "<span>ok</span>";
    #|
    #|  // ruleid: duplicate-comparison
    #|  if (req.id === req.id) {
    #|    return;
    #|  }
    #|  // ok: duplicate-comparison
    #|  if (req.id === req.expectedId) {
    #|    return;
    #|  }
    #|
    #|  // ruleid: redundant-ternary
    #|  const active = req.count > 0 ? true : false;
    #|  // ok: redundant-ternary
    #|  const label = req.count > 0 ? "some" : "none";
    #|
    #|  // ruleid: weak-crypto-hash
    #|  const h1 = crypto.createHash("md5");
    #|  // ok: weak-crypto-hash
    #|  const h2 = crypto.createHash("sha256");
    #|  return [active, label, h1, h2];
    #|}
  let loaded = @rules.load(yaml, [@javascript.javascript])
  assert_eq(loaded.errors.length(), 0)
  assert_eq(loaded.rules.length(), 5)
  let tree = parse(code)
  assert_eq(tree.errors.length(), 0)
  let report = @lint.check_file(tree, loaded.rules)
  assert_eq(report.abandoned.length(), 0)
  let ann = @lint.annotations(tree.source)
  for r in loaded.rules {
    assert_eq(
      @lint.compare_annotations(r.id, ann, tree.source, report.findings).length(),
      0,
    )
  }
}

///|
test "invalid patterns" {
  assert_true(
    pattern_error("f($X").0 is "the pattern is not valid javascript code",
  )
  assert_true(pattern_error("").0 is "the pattern is empty")
  assert_true(pattern_error("// comment").0 is "the pattern is empty")
  assert_true(pattern_error("...").0 is "a pattern cannot be just an ellipsis")
  assert_true(
    pattern_error("f($Foo)").0
    is "invalid metavariable: the name must match [A-Z_][A-Z_0-9]*",
  )
  assert_true(
    pattern_error("a$X").0 is "a metavariable or `...` is used inside a token",
  )
}
