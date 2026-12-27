///|
fn parse(code : String, path~ : String = "a.php") -> @lint.SyntaxTree {
  let grammar = @php.php.grammar_for_path(path).unwrap()
  @lint.SyntaxTree::parse(@php.php, grammar, @utf8.encode(code)).unwrap()
}

///|
fn rule(pattern : String, fix? : String) -> @lint.Rule raise {
  {
    id: "test",
    message: "",
    severity: Error,
    language: @php.php,
    body: Search(Pattern(@lint.Pattern::compile(@php.php, pattern))),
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
  path~ : String = "a.php",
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
  loc~ : SourceLoc,
) -> Unit raise {
  @debug.assert_eq(matches(pattern, "<?php\n\{code}\n"), expected, loc~)
}

///|
fn fixed(pattern : String, fix : String, code : String) -> String raise {
  let tree = parse(code)
  let report = @lint.check_file(tree, [rule(pattern, fix~)])
  @utf8.decode_lossy(@lint.apply_fixes(tree.source, report.findings).0)
}

///|
fn pattern_error(pattern : String) -> (String, Int32) {
  try @lint.Pattern::compile(@php.php, pattern) catch {
    PatternError(message~, offset~) => (message, offset)
  } noraise {
    _ => ("no error", -1)
  }
}

///|
test "language metadata and extensions" {
  assert_true(@php.php.is_named("php"))
  assert_true(@php.php.is_named("PHP"))
  assert_true(!@php.php.is_named("python"))
  assert_true(@php.php.grammar_for_path("index.php") is Some(_))
  assert_true(@php.php.grammar_for_path("index.html") is None)
}

///|
test "metavariables, variables, and superglobals" {
  check("$X == $X", "$a == $a; $a == $b; ($x) == $x;", [
    "$a == $a", "($x) == $x",
  ])
  check("$F(1)", "foo(1); bar(1); foo(2);", ["foo(1)", "bar(1)"])
  check("$X->$M($Y)", "$db->query($sql); $db->query($sql, $p);", [
    "$db->query($sql)",
  ])
  // Lowercase `$this` and superglobals like `$_GET` stay literal while `$X` is a metavariable.
  check("$this->query($X)", "$this->query($sql); $other->query($sql);", [
    "$this->query($sql)",
  ])
  check("$_GET[$K]", "$_GET['id']; $_POST['id']; $arr['id'];", ["$_GET['id']"])
  // `$$X` matches any PHP variable name in assignment and expression positions.
  check("$$X = $Y;", "$a = 1; $b = $a;", ["$a = 1", "$b = $a"])
}

///|
test "strings and literals" {
  check("f(\"a\")", "f(\"a\"); f('a'); f(\"b\");", ["f(\"a\")", "f('a')"])
  check("f(\"...\")", "f(\"a\"); f('b'); f(\"hi $name\"); f($x);", [
    "f(\"a\")", "f('b')",
  ])
  check("f('...')", "f(\"a\"); f('b'); f($x);", ["f(\"a\")", "f('b')"])
  check("f(\"=~/^https?:\\/\\//\")", "f('http://a.test'); f('/rel');", [
    "f('http://a.test')",
  ])
  check("f(\"$S\", \"$S\")", "f('x', \"x\"); f('x', 'y');", ["f('x', \"x\")"])
  // Numbers match by value.
  check("f(16)", "f(16); f(0x10); f(1_6); f(17);", [
    "f(16)", "f(0x10)", "f(1_6)",
  ])
}

///|
test "ellipsis and named arguments" {
  let code = "f(); f(1); f(1, 2); f(1, 2, 3); g(1);"
  check("f(...)", code, ["f()", "f(1)", "f(1, 2)", "f(1, 2, 3)"])
  check("f(1, ...)", code, ["f(1)", "f(1, 2)", "f(1, 2, 3)"])
  check("f($...ARGS, 3)", code, ["f(1, 2, 3)"])
  check("f(a: 1, b: 2)", "f(b: 2, a: 1); f(a: 1, b: 3);", ["f(b: 2, a: 1)"])
  check(
    "curl_setopt(..., CURLOPT_SSL_VERIFYPEER, false)",
    "curl_setopt($ch, CURLOPT_SSL_VERIFYPEER, false); curl_setopt($ch, CURLOPT_SSL_VERIFYPEER, true);",
    ["curl_setopt($ch, CURLOPT_SSL_VERIFYPEER, false)"],
  )
}

///|
test "statements, control flow, and definitions" {
  let seq =
    #|$f = fopen($p, 'r');
    #|fread($f, 10);
    #|fclose($f);
  check("$$X = fopen($_ , $_);\n...\nfclose($$X);", seq, [
    "$f = fopen($p, 'r');\nfread($f, 10);\nfclose($f)",
  ])
  check("if ($C) { $A; }", "if ($ok) { run(); } else { stop(); }", [
    "if ($ok) { run(); } else { stop(); }",
  ])
  check(
    "function $F(...) { ... }",
    "function a() { return 1; }\nfunction b(int $x, string $y = ''): void { echo $x; }",
    [
      "function a() { return 1; }", "function b(int $x, string $y = ''): void { echo $x; }",
    ],
  )
  check(
    "switch ($X) { case 1: break; }",
    "switch ($n) { case 0: break; case 1: break; }",
    ["switch ($n) { case 0: break; case 1: break; }"],
  )
}

///|
test "autofix and semgrep-style rules" {
  assert_eq(
    fixed("md5($X)", "hash('sha256', $X)", "<?php\n$h = md5($pw);\n"),
    "<?php\n$h = hash('sha256', $pw);\n",
  )
  let yaml =
    #|rules:
    #|  - id: dynamic-eval
    #|    message: Avoid eval with dynamic input
    #|    severity: ERROR
    #|    languages: [php]
    #|    patterns:
    #|      - pattern: eval($X)
    #|      - pattern-not: eval("...")
    #|  - id: weak-md5
    #|    message: Avoid MD5 hashing
    #|    severity: WARNING
    #|    languages: [php]
    #|    pattern: md5($X)
    #|    fix: hash('sha256', $X)
  let loaded = @rules.load(yaml, [@php.php])
  assert_eq(loaded.errors.length(), 0)
  assert_eq(loaded.rules.length(), 2)
  let code =
    #|<?php
    #|// ruleid: dynamic-eval
    #|eval($userCode);
    #|// ok: dynamic-eval
    #|eval("echo 1;");
    #|// ruleid: weak-md5
    #|$h = md5($password);
    #|// ok: weak-md5
    #|$s = hash('sha256', $password);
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
    #|    message: Avoid calling `eval` with dynamic input
    #|    severity: ERROR
    #|    languages: [php]
    #|    patterns:
    #|      - pattern: eval($X)
    #|      - pattern-not: eval("...")
    #|  - id: unsafe-unserialize
    #|    message: Calling `unserialize` on untrusted data risks remote code execution
    #|    severity: ERROR
    #|    languages: [php]
    #|    patterns:
    #|      - pattern: unserialize($DATA, ...)
    #|      - pattern-not: unserialize("...", ...)
    #|  - id: curl-no-ssl-verify
    #|    message: Disabling `CURLOPT_SSL_VERIFYPEER` weakens TLS security
    #|    severity: ERROR
    #|    languages: [php]
    #|    pattern-either:
    #|      - pattern: curl_setopt(..., CURLOPT_SSL_VERIFYPEER, false)
    #|      - pattern: curl_setopt(..., CURLOPT_SSL_VERIFYPEER, 0)
    #|  - id: weak-hash-md5
    #|    message: Replace MD5 with SHA-256
    #|    severity: WARNING
    #|    languages: [php]
    #|    pattern: md5($X)
    #|    fix: hash('sha256', $X)
    #|  - id: echoed-superglobal
    #|    message: Echoing request superglobals directly risks XSS
    #|    severity: ERROR
    #|    languages: [php]
    #|    pattern-either:
    #|      - pattern: echo $_GET[$K]
    #|      - pattern: echo $_POST[$K]
    #|      - pattern: echo $_REQUEST[$K]
  let code =
    #|<?php
    #|function handle($ch, $raw, $secret) {
    #|    // ruleid: dynamic-eval
    #|    eval($raw);
    #|    // ok: dynamic-eval
    #|    eval("return 1;");
    #|
    #|    // ruleid: unsafe-unserialize
    #|    $obj = unserialize($raw);
    #|    // ok: unsafe-unserialize
    #|    $safe = json_decode($raw, true);
    #|
    #|    // ruleid: curl-no-ssl-verify
    #|    curl_setopt($ch, CURLOPT_SSL_VERIFYPEER, false);
    #|    // ok: curl-no-ssl-verify
    #|    curl_setopt($ch, CURLOPT_SSL_VERIFYPEER, true);
    #|
    #|    // ruleid: weak-hash-md5
    #|    $digest = md5($secret);
    #|    // ok: weak-hash-md5
    #|    $strong = hash('sha256', $secret);
    #|
    #|    // ruleid: echoed-superglobal
    #|    echo $_GET['name'];
    #|    // ok: echoed-superglobal
    #|    echo htmlspecialchars($_GET['name']);
    #|
    #|    return [$obj, $safe, $digest, $strong];
    #|}
  let loaded = @rules.load(yaml, [@php.php])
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
  assert_true(pattern_error("f($X").0 is "the pattern is not valid php code")
  assert_true(pattern_error("").0 is "the pattern is empty")
  assert_true(pattern_error("...").0 is "a pattern cannot be just an ellipsis")
  assert_true(
    pattern_error("f($Foo)").0
    is "invalid metavariable: the name must match [A-Z_][A-Z_0-9]*",
  )
  assert_true(
    pattern_error("a$X").0 is "a metavariable or `...` is used inside a token",
  )
}
