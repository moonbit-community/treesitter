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
  let grammar = @zig.zig.grammar_for_path("a.zig").unwrap()
  @lint.SyntaxTree::parse(@zig.zig, grammar, @utf8.encode(code)).unwrap()
}

///|
fn rule(pattern : String, fix? : String) -> @lint.Rule raise {
  {
    id: "test",
    message: "",
    severity: Error,
    language: @zig.zig,
    body: Search(Pattern(@lint.Pattern::compile(@zig.zig, pattern))),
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
    matches(pattern, "fn body() void {\n\{code}\n}"),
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
  try @lint.Pattern::compile(@zig.zig, pattern) catch {
    PatternError(message~, offset~) => (message, offset)
  } noraise {
    _ => ("no error", -1)
  }
}

///|
test "metavariables and expressions" {
  assert_true(@zig.zig.is_named("zig"))
  check("$X == $X", "_ = a.b == a.b; _ = a == b;", ["a.b == a.b"])
  check("$X == $X", "_ = p(1) == (p(1));", ["p(1) == (p(1))"])
  check("$_ == $_", "_ = a == b;", ["a == b"])
  check("p($X, $X)", "p(1, 1); p(1, 2); p(g(a), g(a));", [
    "p(1, 1)", "p(g(a), g(a))",
  ])
  check("$X.$M(1)", "a.b(1); c(1);", ["a.b(1)"])
  check("$F($X.$F)", "p(x.p); p(x.g);", ["p(x.p)"])
  // Builtin functions with `@`.
  check("@import(\"...\")", "const std = @import(\"std\");", [
    "@import(\"std\")",
  ])
  check("@$F($X)", "_ = @intCast(a); _ = @ptrCast(b); _ = f(a);", [
    "@intCast(a)", "@ptrCast(b)",
  ])
  check("$E catch unreachable", "_ = f() catch unreachable; _ = try g();", [
    "f() catch unreachable",
  ])
}

///|
test "literals" {
  check("p(\"a\")", "p(\"a\"); p(\"b\");", ["p(\"a\")"])
  check("p(\"...\")", "p(\"a\"); p(\"\"); p(\n\\\\hello\n); p(a);", [
    "p(\"a\")", "p(\"\")", "p(\n\\\\hello\n)",
  ])
  check("p(\"=~/^ab+$/\")", "p(\"abb\"); p(\"xabb\");", ["p(\"abb\")"])
  check("p(\"$S\", \"$S\")", "p(\"a\", \"a\"); p(\"a\", \"b\");", [
    "p(\"a\", \"a\")",
  ])
  // Numbers match by value.
  check("p(16)", "p(16); p(0x10); p(0b10000); p(1_6); p(17);", [
    "p(16)", "p(0x10)", "p(0b10000)", "p(1_6)",
  ])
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
    #|const f = open(1);
    #|use(f);
    #|close(f);
  check("const $F = open($_);\n...\nclose($F);", code, [
    "const f = open(1);\nuse(f);\nclose(f)",
  ])
  check("defer $X.deinit();", "defer list.deinit(); list.deinit();", [
    "defer list.deinit();",
  ])
  check("errdefer $X.deinit();", "errdefer |err| list.deinit();", [
    "errdefer |err| list.deinit();",
  ])
  let ifs = "if (a) { b(); } if (a) { b(); } else { c(); }"
  check("if (a) { b(); }", ifs, [
    "if (a) { b(); }", "if (a) { b(); } else { c(); }",
  ])
  check("if ($C) { ... }", ifs, [
    "if (a) { b(); }", "if (a) { b(); } else { c(); }",
  ])
  check("if ($C)", ifs, ["if (a) { b(); }", "if (a) { b(); } else { c(); }"])
  // Unordered switch cases.
  let sw = "_ = switch (x) { 1 => a(), 2 => b(), else => c() };"
  check("switch ($X) { 2 => b(), 1 => a() }", sw, [
    "switch (x) { 1 => a(), 2 => b(), else => c() }",
  ])
  check("switch ($X) { ... }", sw, [
    "switch (x) { 1 => a(), 2 => b(), else => c() }",
  ])
  check("switch ($X) { 1 => b() }", sw, [])
  check("2 => $E", sw, ["2 => b()"])
}

///|
test "definitions and optional parts" {
  let code =
    #|fn a() void { f(); }
    #|pub inline fn b(x: i32) void { g(x); }
    #|pub const k: i32 = 1;
    #|const m = 1;
    #|const S = struct {
    #|  a: i32,
    #|  b: []const u8,
    #|};
    #|test "smoke" { f(); }
  check_file("fn $F(...) void { ... }", code, [
    "fn a() void { f(); }", "pub inline fn b(x: i32) void { g(x); }",
  ])
  check_file("pub fn $F(...) void", code, [
    "pub inline fn b(x: i32) void { g(x); }",
  ])
  check_file("const $X = 1;", code, ["pub const k: i32 = 1;", "const m = 1;"])
  check_file("const $S = struct { ..., b: []const u8 };", code, [
    "const S = struct {\n  a: i32,\n  b: []const u8,\n};",
  ])
  check_file("test { ... }", code, ["test \"smoke\" { f(); }"])
}

///|
test "autofix" {
  assert_eq(
    fixed(
      "if ($C) true else false", "$C", "fn f(ok: bool) bool { return if (ok) true else false; }",
    ),
    "fn f(ok: bool) bool { return ok; }",
  )
  assert_eq(
    fixed("old($...ARGS)", "modern($...ARGS)", "fn f() void { old(1, 2); }"),
    "fn f() void { modern(1, 2); }",
  )
}

///|
test "semgrep rules suite" {
  let yaml =
    #|rules:
    #|  - id: catch-unreachable
    #|    message: catch unreachable
    #|    severity: ERROR
    #|    languages: [zig]
    #|    pattern: $E catch unreachable
    #|  - id: unsafe-ptr-cast
    #|    message: unsafe ptr cast
    #|    severity: WARNING
    #|    languages: [zig]
    #|    pattern-either:
    #|      - pattern: "@ptrCast(...)"
    #|      - pattern: "@alignCast(...)"
    #|  - id: self-comparison
    #|    message: self comparison
    #|    severity: WARNING
    #|    languages: [zig]
    #|    pattern-either:
    #|      - pattern: $X == $X
    #|      - pattern: $X != $X
    #|  - id: debug-print-leftover
    #|    message: debug print
    #|    severity: INFO
    #|    languages: [zig]
    #|    pattern: std.debug.print(...)
    #|  - id: redundant-bool-if
    #|    message: redundant bool if
    #|    severity: INFO
    #|    languages: [zig]
    #|    pattern: if ($C) true else false
    #|    fix: $C
    #|  - id: orelse-unreachable
    #|    message: orelse unreachable
    #|    severity: WARNING
    #|    languages: [zig]
    #|    pattern: $E orelse unreachable
  let code =
    #|fn demo(opt: ?i32, raw: *anyopaque, a: i32, b: i32, flag: bool) !bool {
    #|  // ruleid: catch-unreachable
    #|  const v1 = mayFail() catch unreachable;
    #|  // ok: catch-unreachable
    #|  const v2 = try mayFail();
    #|  _ = v1 + v2;
    #|  // ruleid: unsafe-ptr-cast
    #|  const p: *u32 = @ptrCast(raw);
    #|  _ = p;
    #|  // ruleid: self-comparison
    #|  const same = a == a;
    #|  // ok: self-comparison
    #|  const diff = a == b;
    #|  _ = same or diff;
    #|  // ruleid: debug-print-leftover
    #|  std.debug.print("value={}\n", .{a});
    #|  // ruleid: orelse-unreachable
    #|  const x = opt orelse unreachable;
    #|  // ok: orelse-unreachable
    #|  const y = opt orelse 0;
    #|  _ = x + y;
    #|  // ruleid: redundant-bool-if
    #|  return if (flag) true else false;
    #|}
  let loaded = @rules.load(yaml, [@zig.zig])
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
  assert_true(pattern_error("p($X").0 is "the pattern is not valid zig code")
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
