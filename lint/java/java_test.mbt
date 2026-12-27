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
  let grammar = @java.java.grammar_for_path("A.java").unwrap()
  @lint.SyntaxTree::parse(@java.java, grammar, @utf8.encode(code)).unwrap()
}

///|
fn rule(pattern : String, fix? : String) -> @lint.Rule raise {
  {
    id: "test",
    message: "",
    severity: Error,
    language: @java.java,
    body: Search(Pattern(@lint.Pattern::compile(@java.java, pattern))),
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
    matches(pattern, "class A {\nvoid body() {\n\{code}\n}\n}"),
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
  try @lint.Pattern::compile(@java.java, pattern) catch {
    PatternError(message~, offset~) => (message, offset)
  } noraise {
    _ => ("no error", -1)
  }
}

///|
test "metavariables and expressions" {
  assert_true(@java.java.is_named("java"))
  check("$X == $X", "boolean r = a.b == a.b; boolean s = a == b;", [
    "a.b == a.b",
  ])
  check("$X == $X", "boolean r = p(1) == (p( /* c */ 1));", [
    "p(1) == (p( /* c */ 1))",
  ])
  check("$_ == $_", "boolean r = a == b;", ["a == b"])
  check("p($X, $X)", "p(1, 1); p(1, 2); p(g(a), g(a));", [
    "p(1, 1)", "p(g(a), g(a))",
  ])
  check("$X.$M(1)", "a.b(1); c(1);", ["a.b(1)"])
  check("new $T(...)", "Object o = new ArrayList(10);", ["new ArrayList(10)"])
}

///|
test "literals" {
  check("p(\"a\")", "p(\"a\"); p(\"b\");", ["p(\"a\")"])
  check("p(\"...\")", "p(\"a\"); p(\"\"); p(\"\"\"\nhello\n\"\"\"); p(a);", [
    "p(\"a\")", "p(\"\")", "p(\"\"\"\nhello\n\"\"\")",
  ])
  check("p(\"=~/^ab+$/\")", "p(\"abb\"); p(\"xabb\");", ["p(\"abb\")"])
  check("p(\"$S\", \"$S\")", "p(\"a\", \"a\"); p(\"a\", \"b\");", [
    "p(\"a\", \"a\")",
  ])
  // Numbers match by value across decimal, hex, binary and underscores.
  check("p(16)", "p(16); p(0x10); p(0b10000); p(1_6); p(16L); p(17);", [
    "p(16)", "p(0x10)", "p(0b10000)", "p(1_6)",
  ])
  check("p(16L)", "p(16L); p(16);", ["p(16L)"])
  check("p('a', $X)", "p('a', 1); p('b', 1);", ["p('a', 1)"])
}

///|
test "ellipsis and calls" {
  let code = "p(); p(1); p(1, 2); p(1, 2, 3); g(1);"
  check("p(...)", code, ["p()", "p(1)", "p(1, 2)", "p(1, 2, 3)"])
  check("p(1, ...)", code, ["p(1)", "p(1, 2)", "p(1, 2, 3)"])
  check("p(..., 3)", code, ["p(1, 2, 3)"])
  check("p($...ARGS, 3)", code, ["p(1, 2, 3)"])
}

///|
test "statements, conditionals and switch" {
  let code =
    #|Stream s = open(1);
    #|use(s);
    #|s.close();
  check("Stream $S = open($_);\n...\n$S.close();", code, [
    "Stream s = open(1);\nuse(s);\ns.close()",
  ])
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
    "for (String $X : $C) { ... }",
    "for (final String item : list) { use(item); }",
    ["for (final String item : list) { use(item); }"],
  )
  // Unordered switch statement groups and Java 14+ switch rules.
  let sw =
    #|switch (x) {
    #|  case 1:
    #|    a();
    #|    break;
    #|  case 2:
    #|    b();
    #|    break;
    #|}
  check("switch ($X) { case 2: b(); break; case 1: a(); break; }", sw, [sw])
  check("switch ($X) { case 1: a(); break; }", sw, [sw])
  check("switch ($X) { case 1: b(); break; }", sw, [])
  let sw_expr = "int y = switch (x) { case 1 -> 10; case 2 -> 20; default -> 0; };"
  check("switch ($X) { case 2 -> 20; case 1 -> 10; }", sw_expr, [
    "switch (x) { case 1 -> 10; case 2 -> 20; default -> 0; }",
  ])
}

///|
test "definitions and optional modifiers" {
  let code =
    #|public final class Service extends Base implements Runnable {
    #|  private final int port = 8080;
    #|  @Override
    #|  public synchronized void run() throws Exception {
    #|    work();
    #|  }
    #|}
  check_file("class $C { ... }", code, [code])
  check_file("class $C", code, [code])
  check_file("void run() { ... }", code, [
    "@Override\n  public synchronized void run() throws Exception {\n    work();\n  }",
  ])
  check_file("int $F = 8080;", code, ["private final int port = 8080;"])
}

///|
test "autofix" {
  assert_eq(
    fixed(
      "$X.size() == 0", "$X.isEmpty()", "class A { boolean f(List x) { return x.size() == 0; } }",
    ),
    "class A { boolean f(List x) { return x.isEmpty(); } }",
  )
  assert_eq(
    fixed(
      "$X == \"$S\"", "$X.equals(\"$S\")", "class A { boolean f(String s) { return s == \"admin\"; } }",
    ),
    "class A { boolean f(String s) { return s.equals(\"admin\"); } }",
  )
  assert_eq(
    fixed(
      "old($...ARGS)", "modern($...ARGS)", "class A { void f() { old(1, 2); } }",
    ),
    "class A { void f() { modern(1, 2); } }",
  )
}

///|
test "semgrep rules suite" {
  let yaml =
    #|rules:
    #|  - id: weak-digest-algorithm
    #|    message: Weak digest
    #|    severity: ERROR
    #|    languages: [java]
    #|    pattern-either:
    #|      - pattern: MessageDigest.getInstance("=~/^(?i)(md5|sha-?1)$/")
    #|      - pattern: java.security.MessageDigest.getInstance("=~/^(?i)(md5|sha-?1)$/")
    #|  - id: insecure-random
    #|    message: Insecure RNG
    #|    severity: WARNING
    #|    languages: [java]
    #|    pattern-either:
    #|      - pattern: new Random(...)
    #|      - pattern: new java.util.Random(...)
    #|      - pattern: Math.random()
    #|  - id: runtime-exec
    #|    message: Runtime exec
    #|    severity: ERROR
    #|    languages: [java]
    #|    pattern: Runtime.getRuntime().exec(...)
    #|  - id: string-reference-equality
    #|    message: Use .equals
    #|    severity: WARNING
    #|    languages: [java]
    #|    pattern-either:
    #|      - pattern: $X == "$S"
    #|      - pattern: '"$S" == $X'
    #|    fix: $X.equals("$S")
    #|  - id: size-equals-zero
    #|    message: Use .isEmpty()
    #|    severity: INFO
    #|    languages: [java]
    #|    pattern-either:
    #|      - pattern: $X.size() == 0
    #|      - pattern: 0 == $X.size()
    #|    fix: $X.isEmpty()
    #|  - id: empty-catch-block
    #|    message: Empty catch
    #|    severity: WARNING
    #|    languages: [java]
    #|    pattern: "catch ($T $E) {}"
  let code =
    #|public class Demo {
    #|  void run(String s, List<String> items) throws Exception {
    #|    // ruleid: weak-digest-algorithm
    #|    MessageDigest.getInstance("MD5");
    #|    // ruleid: weak-digest-algorithm
    #|    MessageDigest.getInstance("SHA-1");
    #|    // ok: weak-digest-algorithm
    #|    MessageDigest.getInstance("SHA-256");
    #|    // ruleid: insecure-random
    #|    Random r = new Random();
    #|    // ruleid: insecure-random
    #|    double d = Math.random();
    #|    // ok: insecure-random
    #|    SecureRandom sr = new SecureRandom();
    #|    // ruleid: runtime-exec
    #|    Runtime.getRuntime().exec(s);
    #|    // ruleid: string-reference-equality
    #|    boolean a = s == "admin";
    #|    // ok: string-reference-equality
    #|    boolean b = s.equals("admin");
    #|    // ruleid: size-equals-zero
    #|    boolean c = items.size() == 0;
    #|    // ok: size-equals-zero
    #|    boolean e = items.isEmpty();
    #|    try {
    #|      s.length();
    #|    // ruleid: empty-catch-block
    #|    } catch (Exception ex) {}
    #|    try {
    #|      s.length();
    #|    // ok: empty-catch-block
    #|    } catch (Exception ex) {
    #|      ex.printStackTrace();
    #|    }
    #|  }
    #|}
  let loaded = @rules.load(yaml, [@java.java])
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
  assert_true(pattern_error("p($X").0 is "the pattern is not valid java code")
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
