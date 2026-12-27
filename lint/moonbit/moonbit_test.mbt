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
  let grammar = @moonbit.moonbit.grammar_for_path("a.mbt").unwrap()
  @lint.SyntaxTree::parse(@moonbit.moonbit, grammar, @utf8.encode(code)).unwrap()
}

///|
fn rule(pattern : String, fix? : String) -> @lint.Rule raise {
  {
    id: "test",
    message: "",
    severity: Error,
    language: @moonbit.moonbit,
    body: Search(Pattern(@lint.Pattern::compile(@moonbit.moonbit, pattern))),
    fix,
    fix_regex: None,
    metadata: Json::null(),
    paths: @lint.PathFilter::all(),
  }
}

///|
/// What `pattern` matches in a file.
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
/// What `pattern` matches in the body of a function.
#callsite(autofill(loc))
fn check(
  pattern : String,
  code : String,
  expected : Array[String],
  loc~ : SourceLoc,
) -> Unit raise {
  @debug.assert_eq(
    matches(pattern, "fn body() -> Unit {\n\{code}\n}"),
    expected,
    loc~,
  )
}

///|
/// The code after applying the fix once.
fn fixed(pattern : String, fix : String, code : String) -> String raise {
  let tree = parse(code)
  let report = @lint.check_file(tree, [rule(pattern, fix~)])
  @utf8.decode_lossy(@lint.apply_fixes(tree.source, report.findings).0)
}

///|
/// The message for an invalid pattern and where it points to.
fn pattern_error(pattern : String) -> (String, Int32) {
  try @lint.Pattern::compile(@moonbit.moonbit, pattern) catch {
    PatternError(message~, offset~) => (message, offset)
  } noraise {
    _ => ("no error", -1)
  }
}

///|
test "metavariables" {
  check("$X == $X", "(a.b == a.b, a == b)", ["a.b == a.b"])
  // Layout, comments and parentheses do not matter.
  check("$X == $X", "p(1) == (p( // c\n 1))", ["p(1) == (p( // c\n 1))"])
  check("$_ == $_", "a == b", ["a == b"])
  check("p($X, $X)", "p(1, 1); p(1, 2); p(g(a), g(a),)", [
    "p(1, 1)", "p(g(a), g(a),)",
  ])
  check("$F(1)", "g(1); @m.h(1); C(1); T::i(1); j(2)", [
    "g(1)", "@m.h(1)", "C(1)", "T::i(1)",
  ])
  check("$X.name", "(r.name, r.other, r.name())", ["r.name"])
}

///|
test "names after a dot, an at sign and a colon" {
  check("$X.$F()", "a.b(); a..c().d(); a.b", ["a.b()", "a..c().d()"])
  check("$X..$F()", "a.b(); a..c().d()", ["a..c()"])
  // The same name, whatever is before it.
  check("$F($X.$F)", "p(x.p); p(x.g)", ["p(x.p)"])
  check("@$P.read($X)", "@fs.read(a); @a/b.read(a); read(a)", [
    "@fs.read(a)", "@a/b.read(a)",
  ])
  check("@fs.$F(...)", "@fs.read(a); @a.read(a)", ["@fs.read(a)"])
  check("$T::new()", "A::new(); @p.B::new(); B::old()", [
    "A::new()", "@p.B::new()",
  ])
  check("$X.0", "a.0; a.1", ["a.0"])
  check("a.$X", "a.0; a.1; b.0", ["a.0", "a.1"])
  assert_eq(
    fixed("@$P.old($X.$F)", "@$P.new($F, $X)", "test {\n  @a.old(x.y)\n}"),
    "test {\n  @a.new(y, x)\n}",
  )
}

///|
test "literals" {
  check("p(\"a\")", "p(\"a\"); p(\"b\")", ["p(\"a\")"])
  check("p(\"...\")", "p(\"a\"); p(\"\"); p(\n#|x\n#|y\n); p(a)", [
    "p(\"a\")", "p(\"\")", "p(\n#|x\n#|y\n)",
  ])
  check("p(\"=~/^ab+$/\")", "p(\"abb\"); p(\"xabb\")", ["p(\"abb\")"])
  check("p(\"$S\", \"$S\")", "p(\"a\", \"a\"); p(\"a\", \"b\")", [
    "p(\"a\", \"a\")",
  ])
  // Bytes, regular expressions and interpolated strings are something else.
  check("p(\"...\")", "p(b\"a\"); p(re\"a\"); p(\"\\{a}\")", [])
  check("p(b\"a\")", "p(b\"a\"); p(b\"b\"); p(\"a\")", ["p(b\"a\")"])
  // Code in interpolated strings is code.
  check("g($X)", "p(\"a \\{g(1)} b\")", ["g(1)"])
  check("\"a \\{p(\"}\")}\"", "\"a \\{p(\"}\")}\"", ["\"a \\{p(\"}\")}\""])
  // Numbers match by value.
  check("p(10)", "p(10); p(0xA); p(1_0); p(10L); p(11)", [
    "p(10)", "p(0xA)", "p(1_0)",
  ])
  check("p(10L)", "p(10L); p(10)", ["p(10L)"])
  check("p(1.5)", "p(1.5); p(1.6)", ["p(1.5)"])
  check("p('$', '\\'', $X)", "p('$', '\\'', 1); p('a', '\\'', 1)", [
    "p('$', '\\'', 1)",
  ])
  check("p(\"$x...\")", "p(\"$x...\"); p(\"$xab\")", ["p(\"$x...\")"])
  check("p(-1)", "p(-1); p(1)", ["p(-1)"])
}

///|
test "multi-line strings in patterns" {
  // `$|` starts a line with interpolation, and is no metavariable.
  let text = "p(\n  $|a \\{b} $X ...\n)"
  check(text, "\{text}; p(1)", [text])
  check("p(\n#|$X ...\n)", "p(\n#|$X ...\n); p(\n#|a\n)", ["p(\n#|$X ...\n)"])
}

///|
test "ellipsis" {
  let code = "p(); p(1); p(1, 2); p(1, 2, 3); g(1)"
  check("p(...)", code, ["p()", "p(1)", "p(1, 2)", "p(1, 2, 3)"])
  check("p()", code, ["p()"])
  check("p(1, ...)", code, ["p(1)", "p(1, 2)", "p(1, 2, 3)"])
  check("p(..., 3)", code, ["p(1, 2, 3)"])
  check("p(..., 2, ...)", code, ["p(1, 2)", "p(1, 2, 3)"])
  check("p($...ARGS, 3)", code, ["p(1, 2, 3)"])
  // On lines of their own.
  check("p(\n1,\n...\n)", code, ["p(1)", "p(1, 2)", "p(1, 2, 3)"])
  check("[..., $X, ...]", "([], [1, 2])", ["[1, 2]"])
  check("[...]", "([], [1, 2])", ["[]", "[1, 2]"])
  check("(..., 2)", "((1, 2), (1, 3), (0, 1, 2))", ["(1, 2)", "(0, 1, 2)"])
  // `...` is also an expression of MoonBit.
  check("p($X)", "p(1); if a { ... }", ["p(1)"])
}

///|
test "arguments" {
  let code = "p(a); p(a, b); p(a, l=1); p(l=1, a); p(a, o?=1); p(a, l~); p"
  check("p($X)", code, ["p(a)", "p(a, o?=1)"])
  check("p($X, l=1)", code, ["p(a, l=1)", "p(l=1, a)"])
  check("p($X, l=$L)", code, ["p(a, l=1)", "p(l=1, a)", "p(a, l~)"])
  check("p($X, $L=1)", code, ["p(a, l=1)", "p(l=1, a)"])
  check("p(l=$L, ...)", code, ["p(a, l=1)", "p(l=1, a)", "p(a, l~)"])
  check("p($X, o?=$L)", code, ["p(a, o?=1)"])
  // `l~` is `l=l`, and `o?` is `o?=o`.
  let short = "p(l~); p(l=l); p(l=m); p(l?); p(l?=l)"
  check("p(l~)", short, ["p(l~)", "p(l=l)"])
  check("p(l=l)", short, ["p(l~)", "p(l=l)"])
  check("p(l?)", short, ["p(l?)", "p(l?=l)"])
  assert_eq(
    fixed("p($...ARGS)", "g($...ARGS)", "test {\n  p(); p(1, l=2)\n}"),
    "test {\n  g(); g(1, l=2)\n}",
  )
}

///|
test "methods" {
  let code = "a.p(1); a.p(1, l=2); a.b.p(l=2, 1); a.g(1); a..p(1); p(a, 1)"
  check("$X.p($Y)", code, ["a.p(1)"])
  check("$X.p(l=$L, $Y)", code, ["a.p(1, l=2)", "a.b.p(l=2, 1)"])
  check("$X.p(...)", code, ["a.p(1)", "a.p(1, l=2)", "a.b.p(l=2, 1)"])
  check("$X..p(...)", code, ["a..p(1)"])
  check("$X.map($F).map($G)", "a.map(p)\n  .map(g)", ["a.map(p)\n  .map(g)"])
}

///|
test "statements" {
  let code =
    #|let a = open(1)
    #|p(a)
    #|g(a)
    #|close(a)
    #|h()
  check("let $X = open($_); ...; close($X)", code, [
    "let a = open(1)\np(a)\ng(a)\nclose(a)",
  ])
  check("p($X)\n...\nclose($X)", code, ["p(a)\ng(a)\nclose(a)"])
  check("p($X)\ng($X)", code, ["p(a)\ng(a)"])
  check("g($X)\nf($X)", code, [])
  check("close($X)\n...", code, ["close(a)\nh()"])
  check("{ a; ... }", "if c { a; b } else { b }", ["{ a; b }"])
  check("$X = $X + 1", "a = a + 1; b.c = b.c + 1; a = b + 1", [
    "a = a + 1", "b.c = b.c + 1",
  ])
  check("return", "return; return 1", ["return"])
  check("return $X", "return; return 1", ["return 1"])
  check("defer $X", "defer p()", ["defer p()"])
}

///|
test "let" {
  let code = "let a = 1; let mut b = 1; let c : Int = 1; let d = 2"
  check("let $X = 1", code, ["let a = 1", "let mut b = 1", "let c : Int = 1"])
  check("let mut $X = $_", code, ["let mut b = 1"])
  check("let $X : $T = $_", code, ["let c : Int = 1"])
  check("let (a, $X) = $_", "let (a, b) = c", ["let (a, b) = c"])
  // The same at the top level.
  check_file("let $X = 1", "pub let a : Int = 1\nlet b = 2", [
    "pub let a : Int = 1",
  ])
  check_file("const $X = 1", "const A = 1\npub const B : Int = 1", [
    "const A = 1", "pub const B : Int = 1",
  ])
}

///|
test "conditionals and loops" {
  let code = "if a { b }; if a { b } else { c }; if a { b; c }"
  check("if a { b }", code, ["if a { b }", "if a { b } else { c }"])
  check("if a { b } else { $E }", code, ["if a { b } else { c }"])
  check("if $C", code, ["if a { b }", "if a { b } else { c }", "if a { b; c }"])
  check("if $C { $X } else { $X }", "if a { p(x) } else { p(x) }", [
    "if a { p(x) } else { p(x) }",
  ])
  let loops =
    #|while a { b }
    #|l~: while a { b } nobreak { c }
    #|for x in y { b }
    #|for i = 0; i < 1; i = i + 1 { b }
  check("while $C { ... }", loops, [
    "while a { b }", "l~: while a { b } nobreak { c }",
  ])
  check("for $X in $Y", loops, ["for x in y { b }"])
  check("for $I = 0; $I < $N; $I = $I + 1 { ... }", loops, [
    "for i = 0; i < 1; i = i + 1 { b }",
  ])
  check("guard $X is $P", "guard a is Some(b) else { c }; guard a", [
    "guard a is Some(b) else { c }",
  ])
}

///|
test "cases match in any order" {
  let code = "match x { A => 1; B(y) if y => 2; _ => 3 }"
  check("match $X { _ => 3; A => 1 }", code, [code])
  check("match $X { ... }", code, [code])
  check("match $X {\n  ...\n  A => $Y\n  ...\n}", code, [code])
  check("match $X", code, [code])
  check("match $X { A => 2 }", code, [])
  check("match $X { $C($Y) if $Y => ... }", code, [code])
  // One case.
  check("B($X) if $X => $Y", code, ["B(y) if y => 2"])
  check("p(...) catch { _ => () }", "p(1) catch { A => 1; _ => () }", [
    "p(1) catch { A => 1; _ => () }",
  ])
  check("try $E catch { ... }", "p(1) catch { _ => () } noraise { x => x }", [
    "p(1) catch { _ => () } noraise { x => x }",
  ])
  check("$E catch { ... } noraise { ... }", "p() catch { _ => () }", [])
  check("p(fn { A => $X; ... })", "p(fn { B => 2; A => 1 })", [
    "p(fn { B => 2; A => 1 })",
  ])
}

///|
test "patterns of bytes" {
  let code = "match x { [u16le(k), ..] => 1; Some(v) => 2 }"
  check("match $X { [u16le($Y), ..] => 1; ... }", code, [code])
  check("match $X { [u16be($Y), ..] => 1; ... }", code, [])
  // `$C` is a constructor.
  check("match $X { $C($Y) => 2; ... }", code, [code])
  check("match $X { $C($Y) => 1; ... }", code, [])
}

///|
test "after a semicolon" {
  check("foo($X)", "a(); foo(1); f(2)", ["foo(1)"])
  check("f($X)", "a(); f(1)\na();\nf(2)", ["f(1)", "f(2)"])
}

///|
test "MoonBit 1.0" {
  check("try? $X", "let a = try? f(); let b = try! f()", ["try? f()"])
  check("$L~: { ... }", "out~: { break out~ 1 }", ["out~: { break out~ 1 }"])
  check("not($X)", "not(a); !b", ["not(a)"])
  let code = "enumview V {\n  A(Int)\n  B\n} for T with view(self) { A(1) }"
  @debug.assert_eq(
    matches("enumview $V { ...; B; ... } for T with $F(self) { ... }", code),
    [code],
  )
}

///|
test "functions" {
  let code =
    #|///|
    #|fn a() { 1 }
    #|
    #|///|
    #|pub fn[T] A::b(self : A, x~ : T) -> Int raise { 2 }
    #|
    #|///|
    #|async fn c(x : Int) -> Unit { fn d(x) { x }; 3 }
  let first = "fn a() { 1 }"
  let second = "pub fn[T] A::b(self : A, x~ : T) -> Int raise { 2 }"
  let third = "async fn c(x : Int) -> Unit { fn d(x) { x }; 3 }"
  let inner = "fn d(x) { x }"
  // Without a type, visibility and `async`, these do not matter.
  check_file("fn $F(...) { ... }", code, [first, second, third, inner])
  check_file("fn $F(...)", code, [first, second, third, inner])
  check_file("fn $F($X : $T) { ... }", code, [third])
  check_file("fn $F(...) -> Unit", code, [third])
  check_file("fn $T::$F(self : $T, ...) { ... }", code, [second])
  check_file("pub fn $F(...)", code, [second])
  check_file("async fn $F(...) { ...; 3 }", code, [third])
  check("fn($X) { $X }", "p(fn(x) { x }); p(fn(x) { y })", ["fn(x) { x }"])
  check("$X => $X", "p(x => x); p(x => y)", ["x => x"])
  check("($X, $Y) => $X", "p((x, y) => x)", ["(x, y) => x"])
}

///|
test "definitions" {
  let code =
    #|pub(all) struct S {
    #|  mut a : Int
    #|  b : String
    #|} derive(Eq)
    #|
    #|enum E {
    #|  A
    #|  B(Int)
    #|}
    #|
    #|trait T {
    #|  p(Self) -> Int
    #|}
    #|
    #|impl T for E with p(self) {
    #|  1
    #|}
    #|
    #|test "name" {
    #|  p(1)
    #|}
  let count = pattern => matches(pattern, code).length()
  assert_eq(count("struct $S { ... }"), 1)
  assert_eq(count("struct $S"), 1)
  assert_eq(count("struct $S { ...; $F : String }"), 1)
  assert_eq(count("struct $S { $F : Int; ... }"), 1)
  assert_eq(count("struct $S { $F : String; ... }"), 0)
  assert_eq(count("enum $E { ... }"), 1)
  assert_eq(count("enum $E {\n  ...\n  B($T)\n}"), 1)
  assert_eq(count("trait $T { ... }"), 1)
  assert_eq(count("impl $T for $S with $F(...) { ... }"), 1)
  check_file(
    "impl $T for $S with $F(...) { ... }",
    "impl T for E with fn f(self) { 1 }",
    ["impl T for E with fn f(self) { 1 }"],
  )
  assert_eq(count("test { ... }"), 1)
  assert_eq(count("test \"name\" { ... }"), 1)
  assert_eq(count("test \"other\" { ... }"), 0)
}

///|
test "records" {
  check("{ x: $X, ... }", "({ x: 1, y: 2 }, { y: 2, x: 1 })", ["{ x: 1, y: 2 }"])
  check("{ ..., x: $X, ... }", "({ x: 1, y: 2 }, { y: 2, x: 1 })", [
    "{ x: 1, y: 2 }", "{ y: 2, x: 1 }",
  ])
  check("P::{ ... }", "P::{ x: 1, y }", ["P::{ x: 1, y }"])
  check("{ ..$X, ... }", "{ ..a, x: 1 }", ["{ ..a, x: 1 }"])
}

///|
test "type annotations of expressions are ignored" {
  check("p(g($X))", "p((g(1) : Int))", ["p((g(1) : Int))"])
  check("($E : Int)", "p((g(1) : Int)); p(1)", ["(g(1) : Int)"])
}

///|
test "interfaces" {
  let grammar = @moonbit.moonbit.grammar_for_path("pkg.generated.mbti").unwrap()
  let code = b"package \"a/b\"\n\npub fn p(Int, l~ : Int) -> Int raise\n\npub fn T::g(Self) -> Unit\n"
  let tree = @lint.SyntaxTree::parse(@moonbit.moonbit, grammar, code).unwrap()
  assert_eq(tree.errors.length(), 0)
  let report = @lint.check_file(tree, [rule("fn $F(...) -> Unit")])
  @debug.assert_eq(report.findings.map(f => tree.source.text(f.start, f.end)), [
    "pub fn T::g(Self) -> Unit",
  ])
}

///|
test "invalid patterns" {
  @debug.assert_eq(
    pattern_error("p($X"),
    ("the pattern is not valid moonbit code", 4),
  )
  @debug.assert_eq(
    pattern_error("p(x: 1)"),
    ("the pattern is not valid moonbit code", 2),
  )
  // Not two blocks of the text around the pattern.
  assert_true(
    pattern_error("a }\ntest { b").0 is "the pattern is not valid moonbit code",
  )
  assert_true(
    pattern_error("A => 1 } }\ntest { match _ { B => 2").0
    is "the pattern is not valid moonbit code",
  )
  assert_true(pattern_error("").0 is "the pattern is empty")
  assert_true(pattern_error("// p").0 is "the pattern is empty")
  assert_true(pattern_error("...").0 is "a pattern cannot be just an ellipsis")
  assert_true(
    pattern_error("...; $...X").0 is "a pattern cannot be just an ellipsis",
  )
  assert_true(
    pattern_error("p($x)").0
    is "invalid metavariable: the name must match [A-Z_][A-Z_0-9]*",
  )
  assert_true(
    pattern_error("a$X").0 is "a metavariable or `...` is used inside a token",
  )
}
