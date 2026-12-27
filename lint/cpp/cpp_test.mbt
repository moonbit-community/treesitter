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
  let grammar = @cpp.cpp.grammar_for_path("a.cpp").unwrap()
  @lint.SyntaxTree::parse(@cpp.cpp, grammar, @utf8.encode(code)).unwrap()
}

///|
fn rule(pattern : String, fix? : String) -> @lint.Rule raise {
  {
    id: "test",
    message: "",
    severity: Error,
    language: @cpp.cpp,
    body: Search(Pattern(@lint.Pattern::compile(@cpp.cpp, pattern))),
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
  try @lint.Pattern::compile(@cpp.cpp, pattern) catch {
    PatternError(message~, offset~) => (message, offset)
  } noraise {
    _ => ("no error", -1)
  }
}

///|
test "metavariables and expressions" {
  assert_true(@cpp.cpp.is_named("cpp"))
  assert_true(@cpp.cpp.is_named("c++"))
  assert_true(@cpp.cpp.is_named("cxx"))
  assert_true(@cpp.cpp.grammar_for_path("a.hpp") is Some(_))
  assert_true(@cpp.cpp.grammar_for_path("a.cc") is Some(_))
  check("$X == $X", "bool r = a.b == a.b; bool s = a == b;", ["a.b == a.b"])
  check("$X == $X", "bool r = p(1) == (p( /* c */ 1));", [
    "p(1) == (p( /* c */ 1))",
  ])
  check("$_ == $_", "bool r = a == b;", ["a == b"])
  check("std::$F($X)", "std::move(a); foo(a);", ["std::move(a)"])
  check("$X->push_back($V)", "v->push_back(1); v.push_back(1);", [
    "v->push_back(1)",
  ])
  check("$F($X.$F)", "p(x.p); p(x.g);", ["p(x.p)"])
  check("new $T(...)", "auto* p = new Widget(1, 2);", ["new Widget(1, 2)"])
}

///|
test "literals" {
  check("p(\"a\")", "p(\"a\"); p(\"b\");", ["p(\"a\")"])
  check(
    "p(\"...\")",
    "p(\"a\"); p(R\"(raw)\"); p(R\"tag(raw2)tag\"); p(L\"wide\"); p(a);",
    ["p(\"a\")", "p(R\"(raw)\")", "p(R\"tag(raw2)tag\")"],
  )
  check("p(\"=~/^ab+$/\")", "p(\"abb\"); p(\"xabb\"); p(R\"(abbb)\");", [
    "p(\"abb\")", "p(R\"(abbb)\")",
  ])
  check("p(\"$S\", \"$S\")", "p(\"a\", \"a\"); p(\"a\", \"b\");", [
    "p(\"a\", \"a\")",
  ])
  check("p(16)", "p(16); p(0x10); p(17);", ["p(16)", "p(0x10)"])
  check("p('a', $X)", "p('a', 1); p('b', 1);", ["p('a', 1)"])
}

///|
test "ellipsis and calls" {
  let code = "p(); p(1); p(1, 2); p(1, 2, 3); g(1);"
  check("p(...)", code, ["p()", "p(1)", "p(1, 2)", "p(1, 2, 3)"])
  check("p(1, ...)", code, ["p(1)", "p(1, 2)", "p(1, 2, 3)"])
  check("p(..., 3)", code, ["p(1, 2, 3)"])
  check("p($...ARGS, 3)", code, ["p(1, 2, 3)"])
  check("std::make_unique<$T>(...)", "auto p = std::make_unique<Foo>(1, 2);", [
    "std::make_unique<Foo>(1, 2)",
  ])
}

///|
test "statements, conditionals and switch" {
  let code =
    #|auto* p = new int(1);
    #|use(p);
    #|delete p;
  check("auto* $P = new $T($_);\n...\ndelete $P;", code, [
    "auto* p = new int(1);\nuse(p);\ndelete p",
  ])
  let ifs = "if (a) { b(); } if (a) { b(); } else { c(); } if (int x = f(); a) { b(); }"
  check("if (a) { b(); }", ifs, [
    "if (a) { b(); }", "if (a) { b(); } else { c(); }", "if (int x = f(); a) { b(); }",
  ])
  check("if ($C) { ... }", ifs, [
    "if (a) { b(); }", "if (a) { b(); } else { c(); }", "if (int x = f(); a) { b(); }",
  ])
  check(
    "for (auto $X : $C) { ... }",
    "for (const auto& item : items) { use(item); }",
    ["for (const auto& item : items) { use(item); }"],
  )
  check(
    "for (auto& $X : $C) { ... }",
    "for (const auto& item : items) { use(item); }",
    ["for (const auto& item : items) { use(item); }"],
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
    #|}
  check("switch ($X) { case 2: b(); break; case 1: a(); break; }", sw, [sw])
  check("switch ($X) { case 1: a(); break; }", sw, [sw])
  check("switch ($X) { case 1: b(); break; }", sw, [])
}

///|
test "definitions and optional parts" {
  let code =
    #|namespace app {
    #|  class Widget : public Base {
    #|    int id;
    #|    std::string name;
    #|  };
    #|  inline int calc(const int x) { return x; }
    #|}
  check_file("class $C { ...; std::string name; }", code, [
    "class Widget : public Base {\n    int id;\n    std::string name;\n  }",
  ])
  check_file("int $F(int $X) { ... }", code, [
    "inline int calc(const int x) { return x; }",
  ])
  check_file("namespace $N { ... }", code, [code])
}

///|
test "autofix" {
  assert_eq(
    fixed(
      "$X.size() == 0", "$X.empty()", "bool f(const std::vector<int>& v) { return v.size() == 0; }",
    ),
    "bool f(const std::vector<int>& v) { return v.empty(); }",
  )
  assert_eq(
    fixed("old($...ARGS)", "modern($...ARGS)", "void f() { old(1, 2); }"),
    "void f() { modern(1, 2); }",
  )
}

///|
test "semgrep rules suite" {
  let yaml =
    #|rules:
    #|  - id: dangerous-system-call
    #|    message: Avoid system()
    #|    severity: ERROR
    #|    languages: [cpp]
    #|    pattern-either:
    #|      - pattern: std::system(...)
    #|      - pattern: system(...)
    #|  - id: raw-new-without-smart-ptr
    #|    message: Prefer smart pointers
    #|    severity: WARNING
    #|    languages: [cpp]
    #|    pattern: new $T(...)
    #|  - id: size-equals-zero
    #|    message: Use .empty()
    #|    severity: INFO
    #|    languages: [cpp]
    #|    pattern-either:
    #|      - pattern: $X.size() == 0
    #|      - pattern: 0 == $X.size()
    #|    fix: $X.empty()
    #|  - id: self-comparison
    #|    message: Self comparison
    #|    severity: WARNING
    #|    languages: [cpp]
    #|    pattern-either:
    #|      - pattern: $X == $X
    #|      - pattern: $X != $X
    #|  - id: empty-catch-block
    #|    message: Empty catch
    #|    severity: WARNING
    #|    languages: [cpp]
    #|    pattern-either:
    #|      - pattern: "catch ($T $E) {}"
    #|      - pattern: "catch ($T& $E) {}"
    #|  - id: unsafe-sprintf
    #|    message: Unsafe sprintf
    #|    severity: ERROR
    #|    languages: [cpp]
    #|    pattern-either:
    #|      - pattern: sprintf(...)
    #|      - pattern: std::sprintf(...)
  let code =
    #|void demo(const char* cmd, char* buf, const std::vector<int>& v, int a, int b) {
    #|  // ruleid: dangerous-system-call
    #|  std::system(cmd);
    #|  // ruleid: raw-new-without-smart-ptr
    #|  auto* p = new int(42);
    #|  delete p;
    #|  // ok: raw-new-without-smart-ptr
    #|  auto q = std::make_unique<int>(42);
    #|  // ruleid: size-equals-zero
    #|  if (v.size() == 0) { return; }
    #|  // ok: size-equals-zero
    #|  if (v.empty()) { return; }
    #|  // ruleid: self-comparison
    #|  bool same = a == a;
    #|  // ok: self-comparison
    #|  bool diff = a == b;
    #|  try {
    #|    throw 1;
    #|  // ruleid: empty-catch-block
    #|  } catch (const std::exception& e) {}
    #|  try {
    #|    throw 1;
    #|  // ok: empty-catch-block
    #|  } catch (const std::exception& e) {
    #|    std::puts("err");
    #|  }
    #|  // ruleid: unsafe-sprintf
    #|  std::sprintf(buf, "%s", cmd);
    #|  // ok: unsafe-sprintf
    #|  std::snprintf(buf, 64, "%s", cmd);
    #|}
  let loaded = @rules.load(yaml, [@cpp.cpp])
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
  assert_true(pattern_error("p($X").0 is "the pattern is not valid cpp code")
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
