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
  let grammar = @csharp.csharp.grammar_for_path("A.cs").unwrap()
  @lint.SyntaxTree::parse(@csharp.csharp, grammar, @utf8.encode(code)).unwrap()
}

///|
fn rule(pattern : String, fix? : String) -> @lint.Rule raise {
  {
    id: "test",
    message: "",
    severity: Error,
    language: @csharp.csharp,
    body: Search(Pattern(@lint.Pattern::compile(@csharp.csharp, pattern))),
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
    matches(pattern, "class A {\nvoid Body() {\n\{code}\n}\n}"),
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
  try @lint.Pattern::compile(@csharp.csharp, pattern) catch {
    PatternError(message~, offset~) => (message, offset)
  } noraise {
    _ => ("no error", -1)
  }
}

///|
test "metavariables and expressions" {
  assert_true(@csharp.csharp.is_named("csharp"))
  assert_true(@csharp.csharp.is_named("c#"))
  assert_true(@csharp.csharp.is_named("c-sharp"))
  assert_true(@csharp.csharp.is_named("cs"))
  check("$X == $X", "var r = a.b == a.b; var s = a == b;", ["a.b == a.b"])
  check("$X == $X", "var r = P(1) == (P( /* c */ 1));", [
    "P(1) == (P( /* c */ 1))",
  ])
  check("$_ == $_", "var r = a == b;", ["a == b"])
  check("P($X, $X)", "P(1, 1); P(1, 2); P(G(a), G(a));", [
    "P(1, 1)", "P(G(a), G(a))",
  ])
  check("$X.$M(1)", "a.Bar(1); Foo(1);", ["a.Bar(1)"])
  check("new $T(...)", "var x = new BinaryFormatter();", [
    "new BinaryFormatter()",
  ])
  check("await $X", "await Task.Delay(10);", ["await Task.Delay(10)"])
}

///|
test "literals" {
  check("P(\"a\")", "P(\"a\"); P(\"b\");", ["P(\"a\")"])
  check(
    "P(\"...\")",
    "P(\"a\"); P(\"\"); P(@\"c:\\path\"); P($\"hi {x}\"); P(a);",
    ["P(\"a\")", "P(\"\")", "P(@\"c:\\path\")"],
  )
  check("P(\"=~/^ab+$/\")", "P(\"abb\"); P(\"xabb\"); P(@\"abbb\");", [
    "P(\"abb\")", "P(@\"abbb\")",
  ])
  check("P(\"$S\", \"$S\")", "P(\"a\", \"a\"); P(\"a\", \"b\");", [
    "P(\"a\", \"a\")",
  ])
  // Code inside interpolated strings is still matched.
  check("G($X)", "P($\"val {G(1)}\");", ["G(1)"])
  // Numbers match by value.
  check("P(16)", "P(16); P(0x10); P(0b10000); P(1_6); P(16L); P(17);", [
    "P(16)", "P(0x10)", "P(0b10000)", "P(1_6)",
  ])
  check("P('a', $X)", "P('a', 1); P('b', 1);", ["P('a', 1)"])
}

///|
test "ellipsis and calls" {
  let code = "P(); P(1); P(1, 2); P(1, 2, 3); G(1);"
  check("P(...)", code, ["P()", "P(1)", "P(1, 2)", "P(1, 2, 3)"])
  check("P(1, ...)", code, ["P(1)", "P(1, 2)", "P(1, 2, 3)"])
  check("P(..., 3)", code, ["P(1, 2, 3)"])
  check("P($...ARGS, 3)", code, ["P(1, 2, 3)"])
}

///|
test "statements, conditionals and switch" {
  let code =
    #|var s = Open(1);
    #|Use(s);
    #|s.Dispose();
  check("var $S = Open($_);\n...\n$S.Dispose();", code, [
    "var s = Open(1);\nUse(s);\ns.Dispose()",
  ])
  let ifs = "if (a) { B(); } if (a) { B(); } else { C(); }"
  check("if (a) { B(); }", ifs, [
    "if (a) { B(); }", "if (a) { B(); } else { C(); }",
  ])
  check("if (a) { B(); } else { $E(); }", ifs, ["if (a) { B(); } else { C(); }"])
  check("if ($C) { ... }", ifs, [
    "if (a) { B(); }", "if (a) { B(); } else { C(); }",
  ])
  check("if ($C)", ifs, ["if (a) { B(); }", "if (a) { B(); } else { C(); }"])
  check(
    "foreach (var $X in $C) { ... }",
    "foreach (var item in items) { Use(item); }",
    ["foreach (var item in items) { Use(item); }"],
  )
  // Unordered switch statements and switch expressions.
  let sw =
    #|switch (x) {
    #|  case 1:
    #|    A();
    #|    break;
    #|  case 2:
    #|    B();
    #|    break;
    #|}
  check("switch ($X) { case 2: B(); break; case 1: A(); break; }", sw, [sw])
  check("switch ($X) { case 1: A(); break; }", sw, [sw])
  check("switch ($X) { case 1: B(); break; }", sw, [])
  let sw_expr = "var y = x switch { 1 => 10, 2 => 20, _ => 0 };"
  check("$X switch { 2 => 20, 1 => 10 }", sw_expr, [
    "x switch { 1 => 10, 2 => 20, _ => 0 }",
  ])
  check("$X switch { ... }", sw_expr, ["x switch { 1 => 10, 2 => 20, _ => 0 }"])
}

///|
test "definitions and optional modifiers" {
  let code =
    #|[Serializable]
    #|public sealed class Service : Base {
    #|  private readonly int port = 8080;
    #|  public async Task Run() { Work(); }
    #|}
  check_file("class $C { ... }", code, [code])
  check_file("class $C", code, [code])
  check_file("Task Run() { ... }", code, ["public async Task Run() { Work(); }"])
}

///|
test "autofix" {
  assert_eq(
    fixed(
      "$X.Count() == 0", "!$X.Any()", "class A { bool F(List<int> xs) => xs.Count() == 0; }",
    ),
    "class A { bool F(List<int> xs) => !xs.Any(); }",
  )
  assert_eq(
    fixed(
      "Old($...ARGS)", "Modern($...ARGS)", "class A { void F() { Old(1, 2); } }",
    ),
    "class A { void F() { Modern(1, 2); } }",
  )
}

///|
test "semgrep rules suite" {
  let yaml =
    #|rules:
    #|  - id: insecure-binary-formatter
    #|    message: BinaryFormatter is unsafe
    #|    severity: ERROR
    #|    languages: [csharp]
    #|    pattern-either:
    #|      - pattern: new BinaryFormatter(...)
    #|      - pattern: new System.Runtime.Serialization.Formatters.Binary.BinaryFormatter(...)
    #|  - id: cipher-mode-ecb
    #|    message: Avoid ECB mode
    #|    severity: ERROR
    #|    languages: [csharp]
    #|    pattern: $X.Mode = CipherMode.ECB
    #|  - id: weak-hash-md5
    #|    message: Weak hash
    #|    severity: WARNING
    #|    languages: [csharp]
    #|    pattern-either:
    #|      - pattern: MD5.Create(...)
    #|      - pattern: SHA1.Create(...)
    #|  - id: self-comparison
    #|    message: Self comparison
    #|    severity: WARNING
    #|    languages: [csharp]
    #|    pattern-either:
    #|      - pattern: $X == $X
    #|      - pattern: $X != $X
    #|  - id: count-equals-zero
    #|    message: Use !Any()
    #|    severity: INFO
    #|    languages: [csharp]
    #|    pattern: $X.Count() == 0
    #|    fix: "!$X.Any()"
    #|  - id: empty-catch-block
    #|    message: Empty catch
    #|    severity: WARNING
    #|    languages: [csharp]
    #|    pattern: "catch ($T $E) {}"
  let code =
    #|public class Demo {
    #|  public void Run(Aes aes, List<int> items, int a, int b) {
    #|    // ruleid: insecure-binary-formatter
    #|    var fmt = new BinaryFormatter();
    #|    // ok: insecure-binary-formatter
    #|    var obj = new object();
    #|    // ruleid: cipher-mode-ecb
    #|    aes.Mode = CipherMode.ECB;
    #|    // ok: cipher-mode-ecb
    #|    aes.Mode = CipherMode.CBC;
    #|    // ruleid: weak-hash-md5
    #|    var h1 = MD5.Create();
    #|    // ruleid: weak-hash-md5
    #|    var h2 = SHA1.Create();
    #|    // ok: weak-hash-md5
    #|    var h3 = SHA256.Create();
    #|    // ruleid: self-comparison
    #|    var same = a == a;
    #|    // ok: self-comparison
    #|    var diff = a == b;
    #|    // ruleid: count-equals-zero
    #|    var empty = items.Count() == 0;
    #|    // ok: count-equals-zero
    #|    var any = !items.Any();
    #|    try {
    #|      Console.WriteLine();
    #|    }
    #|    // ruleid: empty-catch-block
    #|    catch (Exception ex) {}
    #|    try {
    #|      Console.WriteLine();
    #|    }
    #|    // ok: empty-catch-block
    #|    catch (Exception ex) {
    #|      Console.WriteLine(ex);
    #|    }
    #|  }
    #|}
  let loaded = @rules.load(yaml, [@csharp.csharp])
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
    @debug.assert_eq(
      mismatches.map(m => "\{m.rule_id}:\{m.line}:\{m.unexpected}"),
      [],
    )
  }
}

///|
test "invalid patterns" {
  assert_true(pattern_error("P($X").0 is "the pattern is not valid csharp code")
  assert_true(pattern_error("").0 is "the pattern is empty")
  assert_true(pattern_error("// comment").0 is "the pattern is empty")
  assert_true(pattern_error("...").0 is "a pattern cannot be just an ellipsis")
  assert_true(
    pattern_error("P($x)").0
    is "invalid metavariable: the name must match [A-Z_][A-Z_0-9]*",
  )
  assert_true(
    pattern_error("a$X").0 is "a metavariable or `...` is used inside a token",
  )
}
