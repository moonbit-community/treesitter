///|
/// The code that `pattern` matches in `code`, in order.
fn matches(pattern : String, code : String) -> Array[String] raise {
  let tree = parse(code)
  assert_eq(tree.errors.length(), 0)
  let report = @lint.check_file(tree, [rule(pattern)])
  assert_eq(report.abandoned.length(), 0)
  report.findings.map(f => tree.source.text(f.start, f.end))
}

///|
fn parse(code : String) -> @lint.SyntaxTree {
  let grammar = @scala.scala.grammar_for_path("a.scala").unwrap()
  @lint.SyntaxTree::parse(@scala.scala, grammar, @utf8.encode(code)).unwrap()
}

///|
fn rule(pattern : String, fix? : String) -> @lint.Rule raise {
  {
    id: "test",
    message: "",
    severity: Error,
    language: @scala.scala,
    body: Search(Pattern(@lint.Pattern::compile(@scala.scala, pattern))),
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
    matches(pattern, "object Test {\n  def body() = {\n\{code}\n  }\n}"),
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
  try @lint.Pattern::compile(@scala.scala, pattern) catch {
    PatternError(message~, offset~) => (message, offset)
  } noraise {
    _ => ("no error", -1)
  }
}

///|
test "language metadata" {
  assert_true(@scala.scala.is_named("scala"))
  assert_true(@scala.scala.is_named("SCALA"))
  assert_false(@scala.scala.is_named("java"))
  assert_true(@scala.scala.grammar_for_path("Main.scala") is Some(_))
  assert_true(@scala.scala.grammar_for_path("script.sc") is Some(_))
  assert_true(@scala.scala.grammar_for_path("Main.java") is None)
}

///|
test "metavariables" {
  check("$X == $X", "val r = (a.b == a.b, a == b)", ["a.b == a.b"])
  // Layout, comments and parentheses do not matter.
  check("$X == $X", "val r = p(1) == (p( // c\n 1))", ["p(1) == (p( // c\n 1))"])
  check("$_ == $_", "val r = a == b", ["a == b"])
  check("p($X, $X)", "p(1, 1); p(1, 2); p(g(a), g(a))", [
    "p(1, 1)", "p(g(a), g(a))",
  ])
  check("$F(1)", "g(1); obj.h(1); Foo(1); j(2)", ["g(1)", "obj.h(1)", "Foo(1)"])
  check("$X.name", "val r = (u.name, u.other)", ["u.name"])
  check("$X.$F()", "a.b(); a.c().d(); a.b", ["a.b()", "a.c()", "a.c().d()"])
}

///|
test "literals" {
  check("p(\"a\")", "p(\"a\"); p(\"b\")", ["p(\"a\")"])
  check("p(\"...\")", "p(\"a\"); p(\"\"); p(\"\"\"multi\"\"\"); p(a)", [
    "p(\"a\")", "p(\"\")", "p(\"\"\"multi\"\"\")",
  ])
  check("p(\"=~/^ab+$/\")", "p(\"abb\"); p(\"xabb\")", ["p(\"abb\")"])
  check("p(\"$S\", \"$S\")", "p(\"a\", \"a\"); p(\"a\", \"b\")", [
    "p(\"a\", \"a\")",
  ])
  // Interpolated strings are not plain string literals, and expressions inside match.
  check("p(\"...\")", "p(s\"hello $name\")", [])
  check("g($X)", "p(s\"a ${g(1)} b\")", ["g(1)"])
  // Numbers match by value.
  check("p(10)", "p(10); p(0xA); p(1_0); p(10L); p(11)", [
    "p(10)", "p(0xA)", "p(1_0)",
  ])
  check("p(10L)", "p(10L); p(10)", ["p(10L)"])
  check("p(1.5)", "p(1.5); p(1.6)", ["p(1.5)"])
  check("p('$', '\\'', $X)", "p('$', '\\'', 1); p('a', '\\'', 1)", [
    "p('$', '\\'', 1)",
  ])
}

///|
test "ellipsis and calls" {
  let code = "p(); p(1); p(1, 2); p(1, 2, 3); g(1)"
  check("p(...)", code, ["p()", "p(1)", "p(1, 2)", "p(1, 2, 3)"])
  check("p()", code, ["p()"])
  check("p(1, ...)", code, ["p(1)", "p(1, 2)", "p(1, 2, 3)"])
  check("p(..., 3)", code, ["p(1, 2, 3)"])
  check("p(..., 2, ...)", code, ["p(1, 2)", "p(1, 2, 3)"])
  check("p($...ARGS, 3)", code, ["p(1, 2, 3)"])
  // Named arguments match in any order.
  let named = "p(x = 1, y = 2); p(y = 2, x = 1); p(a, x = 1)"
  check("p(x = 1, y = $Y)", named, ["p(x = 1, y = 2)", "p(y = 2, x = 1)"])
  check("p($A, x = 1)", named, ["p(a, x = 1)"])
  check("$X.map($F).map($G)", "xs.map(f).map(g)", ["xs.map(f).map(g)"])
}

///|
test "statements and sequences" {
  let code =
    #|val a = open(1)
    #|useIt(a)
    #|log(a)
    #|close(a)
    #|done()
  check("val $X = open($_)\n...\nclose($X)", code, [
    "val a = open(1)\nuseIt(a)\nlog(a)\nclose(a)",
  ])
  check("useIt($X)\nlog($X)", code, ["useIt(a)\nlog(a)"])
  check("$X = $X + 1", "a = a + 1; b.c = b.c + 1; a = b + 1", [
    "a = a + 1", "b.c = b.c + 1",
  ])
  check("return $X", "return 1; return", ["return 1"])
}

///|
test "definitions and optional children" {
  let code =
    #|@deprecated
    #|private val a: Int = 1
    #|val b = 1
    #|var c: Int = 2
    #|override def foo(x: Int): String = {
    #|  x.toString()
    #|}
    #|def bar(y: Int) = y
    #|sealed case class Point(x: Int, y: Int) extends Base {
    #|  def norm = x + y
    #|}
    #|object Util extends Helper {
    #|  def id(x: Int) = x
    #|}
  check_file("val $X = 1", code, [
    "@deprecated\nprivate val a: Int = 1", "val b = 1",
  ])
  check_file("var $X = 2", code, ["var c: Int = 2"])
  check_file("def $F($X : Int) = ...", code, [
    "override def foo(x: Int): String = {\n  x.toString()\n}", "def bar(y: Int) = y",
    "def id(x: Int) = x",
  ])
  check_file("class $C", code, [
    "sealed case class Point(x: Int, y: Int) extends Base {\n  def norm = x + y\n}",
  ])
  check_file("object $O", code, [
    "object Util extends Helper {\n  def id(x: Int) = x\n}",
  ])
}

///|
test "conditionals, loops, match and try" {
  let conds = "if (a) b; if (a) b else c"
  check("if ($C) $T", conds, ["if (a) b", "if (a) b else c"])
  check("if ($C) $T else $E", conds, ["if (a) b else c"])
  check(
    "if ($C) true else false",
    "if (ok) true else false; if (ok) 1 else 0",
    ["if (ok) true else false"],
  )
  check("while ($C) { ... }", "while (run) { step() }", [
    "while (run) { step() }",
  ])
  // Match cases match in any order.
  let m =
    #|x match {
    #|  case Some(v) if v > 0 => v
    #|  case None => 0
    #|}
  check("$X match { case None => 0 }", m, [m])
  check("$X match { case Some($V) => $V }", m, [m])
  check("case Some($V) => $V", m, ["case Some(v) if v > 0 => v"])
  // Try / catch / finally.
  let t = "try { work() } catch { case _: Exception => () } finally { cleanup() }"
  check("try { ... }", t, [t])
  check("try { ... } catch { case _ => () }", t, [t])
}

///|
test "type ascriptions" {
  check("p(g($X))", "p((g(1): Int))", ["p((g(1): Int))"])
}

///|
test "autofix" {
  assert_eq(
    fixed(
      "if ($C) true else false", "$C", "object A { val x = if (ok) true else false }",
    ),
    "object A { val x = ok }",
  )
  assert_eq(
    fixed(
      "$X.indexOf($Y) > 0", "$X.indexOf($Y) >= 0", "object A { val ok = xs.indexOf(k) > 0 }",
    ),
    "object A { val ok = xs.indexOf(k) >= 0 }",
  )
  assert_eq(
    fixed("old($...ARGS)", "fresh($...ARGS)", "object A { old(1, 2, 3) }"),
    "object A { fresh(1, 2, 3) }",
  )
}

///|
test "semgrep-inspired rules" {
  let yaml =
    #|rules:
    #|  - id: index-of-greater-than-zero
    #|    message: Comparing `indexOf` with `> 0` misses index 0; use `>= 0` or `contains`
    #|    severity: WARNING
    #|    languages: [scala]
    #|    pattern: $X.indexOf($Y) > 0
    #|    fix: $X.indexOf($Y) >= 0
    #|  - id: redundant-boolean-if
    #|    message: Redundant conditional returning boolean literals
    #|    severity: INFO
    #|    languages: [scala]
    #|    pattern: if ($C) true else false
    #|    fix: $C
    #|  - id: predictable-random-import
    #|    message: Avoid `scala.util.Random` for security-sensitive values; use `java.security.SecureRandom`
    #|    severity: WARNING
    #|    languages: [scala]
    #|    pattern: import scala.util.Random
    #|  - id: dynamic-shell-command
    #|    message: Avoid passing dynamic input to a shell process
    #|    severity: ERROR
    #|    languages: [scala]
    #|    patterns:
    #|      - pattern: Seq($SH, "-c", $CMD, ...)
    #|      - pattern-not: Seq($SH, "-c", "...", ...)
    #|      - metavariable-regex:
    #|          metavariable: $SH
    #|          regex: "^\"(sh|bash|zsh)\"$"
    #|  - id: self-equality
    #|    message: Comparing an expression with itself is always true
    #|    severity: WARNING
    #|    languages: [scala]
    #|    pattern: $X == $X
  let code =
    #|// ruleid: predictable-random-import
    #|import scala.util.Random
    #|
    #|// ok: predictable-random-import
    #|import java.security.SecureRandom
    #|
    #|object Example {
    #|  def hasItem(xs: List[String], target: String): Boolean = {
    #|    // ruleid: index-of-greater-than-zero
    #|    val bad = xs.indexOf(target) > 0
    #|    // ok: index-of-greater-than-zero
    #|    val good = xs.indexOf(target) >= 0
    #|    // ruleid: redundant-boolean-if
    #|    if (bad && good) true else false
    #|  }
    #|
    #|  def runCmd(userArg: String): Seq[String] = {
    #|    // ruleid: dynamic-shell-command
    #|    val a = Seq("bash", "-c", userArg)
    #|    // ok: dynamic-shell-command
    #|    val b = Seq("bash", "-c", "echo ok")
    #|    // ok: dynamic-shell-command
    #|    val c = Seq("ls", "-la", userArg)
    #|    a ++ b ++ c
    #|  }
    #|
    #|  def check(x: Int, y: Int): Boolean = {
    #|    // ruleid: self-equality
    #|    val same = x == x
    #|    // ok: self-equality
    #|    val diff = x == y
    #|    same || diff
    #|  }
    #|}
  let file = @rules.load(yaml, [@scala.scala])
  @debug.assert_eq(file.errors, [])
  assert_eq(file.rules.length(), 5)
  let tree = parse(code)
  assert_eq(tree.errors.length(), 0)
  let report = @lint.check_file(tree, file.rules)
  assert_eq(report.abandoned.length(), 0)
  let ann = @lint.annotations(tree.source)
  for r in file.rules {
    @debug.assert_eq(
      @lint.compare_annotations(r.id, ann, tree.source, report.findings).length(),
      0,
    )
  }
}

///|
test "invalid patterns" {
  assert_true(pattern_error("p($X").0 is "the pattern is not valid scala code")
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
