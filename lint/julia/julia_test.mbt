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
  let grammar = @julia.julia.grammar_for_path("a.jl").unwrap()
  @lint.SyntaxTree::parse(@julia.julia, grammar, @utf8.encode(code)).unwrap()
}

///|
fn rule(pattern : String, fix? : String) -> @lint.Rule raise {
  {
    id: "test",
    message: "",
    severity: Error,
    language: @julia.julia,
    body: Search(Pattern(@lint.Pattern::compile(@julia.julia, pattern))),
    fix,
    fix_regex: None,
    metadata: Json::null(),
    paths: @lint.PathFilter::all(),
  }
}

///|
#callsite(autofill(loc))
fn check(
  pattern : String,
  code : String,
  expected : Array[String],
  loc~ : SourceLoc,
) -> Unit raise {
  @debug.assert_eq(matches(pattern, code), expected, loc~)
}

///|
fn fixed(pattern : String, fix : String, code : String) -> String raise {
  let tree = parse(code)
  let report = @lint.check_file(tree, [rule(pattern, fix~)])
  @utf8.decode_lossy(@lint.apply_fixes(tree.source, report.findings).0)
}

///|
fn pattern_error(pattern : String) -> (String, Int32) {
  try @lint.Pattern::compile(@julia.julia, pattern) catch {
    PatternError(message~, offset~) => (message, offset)
  } noraise {
    _ => ("no error", -1)
  }
}

///|
test "language metadata" {
  assert_true(@julia.julia.is_named("julia"))
  assert_true(@julia.julia.is_named("jl"))
  assert_false(@julia.julia.is_named("python"))
  assert_true(@julia.julia.grammar_for_path("script.jl") is Some(_))
  assert_true(@julia.julia.grammar_for_path("script.py") is None)
}

///|
test "metavariables and expressions" {
  check("$X == $X", "a.b == a.b; a == b", ["a.b == a.b"])
  // Layout, comments and parentheses do not matter.
  check("$X == $X", "p(1) == (p( #= c =# 1))", ["p(1) == (p( #= c =# 1))"])
  check("$_ == $_", "a == b", ["a == b"])
  check("p($X, $X)", "p(1, 1); p(1, 2); p(g(a), g(a))", [
    "p(1, 1)", "p(g(a), g(a))",
  ])
  check("$F(1)", "g(1); Mod.h(1); j(2)", ["g(1)", "Mod.h(1)"])
  check("$X.name", "r.name; r.other", ["r.name"])
  check("push!($XS, $V)", "push!(items, 1); pop!(items)", ["push!(items, 1)"])
  // Broadcast calls and adjoints.
  check("sin.($X)", "sin.(xs); sin(xs)", ["sin.(xs)"])
  check("$X'", "A' + B", ["A'"])
}

///|
test "literals" {
  check("p(\"a\")", "p(\"a\"); p(\"b\")", ["p(\"a\")"])
  check("p(\"...\")", "p(\"a\"); p(\"\"); p(\"\"\"multi\"\"\"); p(a)", [
    "p(\"a\")", "p(\"\")", "p(\"\"\"multi\"\"\")",
  ])
  check("p(\"=~/^https?:\\/\\//\")", "p(\"http://a\"); p(\"ftp://a\")", [
    "p(\"http://a\")",
  ])
  check("p(\"$S\", \"$S\")", "p(\"a\", \"a\"); p(\"a\", \"b\")", [
    "p(\"a\", \"a\")",
  ])
  // Interpolated strings are not plain strings, and expressions inside match.
  check("p(\"...\")", "p(\"hello $name\")", [])
  check("g($X)", "p(\"a $(g(1)) b\")", ["g(1)"])
  // Numbers match by value.
  check("p(10)", "p(10); p(0xA); p(1_0); p(11)", ["p(10)", "p(0xA)", "p(1_0)"])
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
  // Keyword arguments match in any order.
  let kw = "p(a, x=1, y=2); p(a, y=2, x=1); p(a, x=1)"
  check("p($A, x=1, y=$Y)", kw, ["p(a, x=1, y=2)", "p(a, y=2, x=1)"])
  check("[..., $X, ...]", "[]; [1, 2]", ["[1, 2]"])
  check("[...]", "[]; [1, 2]", ["[]", "[1, 2]"])
}

///|
test "statements and sequences" {
  let code =
    #|f = open("a.txt")
    #|read(f)
    #|log(f)
    #|close(f)
    #|done()
  check("$X = open(...)\n...\nclose($X)", code, [
    "f = open(\"a.txt\")\nread(f)\nlog(f)\nclose(f)",
  ])
  check("read($X)\nlog($X)", code, ["read(f)\nlog(f)"])
}

///|
test "control flow and definitions" {
  let code =
    #|if a
    #|    b()
    #|elseif c
    #|    d()
    #|else
    #|    e()
    #|end
    #|
    #|for x in xs
    #|    work(x)
    #|end
    #|
    #|while ok
    #|    step()
    #|end
    #|
    #|try
    #|    risky()
    #|catch err
    #|    handle(err)
    #|finally
    #|    cleanup()
    #|end
  check("if $C", code, ["if a\n    b()\nelseif c\n    d()\nelse\n    e()\nend"])
  check("for $X in $XS", code, ["for x in xs\n    work(x)\nend"])
  check("while $C", code, ["while ok\n    step()\nend"])
  check("try\n  risky()\ncatch\n  ...\nend", code, [
    "try\n    risky()\ncatch err\n    handle(err)\nfinally\n    cleanup()\nend",
  ])
  let defs =
    #|mutable struct Point
    #|    x::Float64
    #|    y::Float64
    #|end
    #|
    #|function add(a::Int, b::Int)
    #|    return a + b
    #|end
  check("struct $S", defs, [
    "mutable struct Point\n    x::Float64\n    y::Float64\nend",
  ])
  check("function $F($A, $B)", defs, [
    "function add(a::Int, b::Int)\n    return a + b\nend",
  ])
  // Type annotations are ignored when matching untyped patterns.
  check("p($X)", "p(a::Int)", ["p(a::Int)"])
}

///|
test "autofix" {
  assert_eq(
    fixed(
      "length($X) == 0", "isempty($X)", "if length(xs) == 0\n    return\nend",
    ),
    "if isempty(xs)\n    return\nend",
  )
  assert_eq(
    fixed("$C ? true : false", "$C", "v = cond ? true : false"),
    "v = cond",
  )
  assert_eq(
    fixed("old($...ARGS)", "fresh($...ARGS)", "old(1, 2, 3)"),
    "fresh(1, 2, 3)",
  )
}

///|
test "semgrep-inspired rules" {
  let yaml =
    #|rules:
    #|  - id: length-equals-zero
    #|    message: Use `isempty` instead of comparing `length` with 0
    #|    severity: INFO
    #|    languages: [julia]
    #|    pattern-either:
    #|      - pattern: length($X) == 0
    #|      - pattern: 0 == length($X)
    #|    fix: isempty($X)
    #|  - id: dynamic-eval
    #|    message: Avoid calling `eval` at runtime
    #|    severity: ERROR
    #|    languages: [julia]
    #|    pattern: eval($X)
    #|  - id: redundant-ternary-bool
    #|    message: Redundant ternary returning boolean literals
    #|    severity: INFO
    #|    languages: [julia]
    #|    pattern: "$C ? true : false"
    #|    fix: $C
    #|  - id: self-equality
    #|    message: Comparing a value with itself is redundant
    #|    severity: WARNING
    #|    languages: [julia]
    #|    pattern: $X == $X
    #|  - id: insecure-http-url
    #|    message: Use HTTPS instead of plain HTTP URLs
    #|    severity: WARNING
    #|    languages: [julia]
    #|    pattern: download("=~/^http:\/\//", ...)
  let code =
    #|function check_empty(xs)
    #|    # ruleid: length-equals-zero
    #|    a = length(xs) == 0
    #|    # ok: length-equals-zero
    #|    b = isempty(xs)
    #|    return a || b
    #|end
    #|
    #|function run_expr(expr)
    #|    # ruleid: dynamic-eval
    #|    eval(expr)
    #|end
    #|
    #|function flag(cond)
    #|    # ruleid: redundant-ternary-bool
    #|    x = cond ? true : false
    #|    # ok: redundant-ternary-bool
    #|    y = cond ? 1 : 0
    #|    return (x, y)
    #|end
    #|
    #|function compare_vals(a, b)
    #|    # ruleid: self-equality
    #|    same = a == a
    #|    # ok: self-equality
    #|    diff = a == b
    #|    return same && diff
    #|end
    #|
    #|function fetch()
    #|    # ruleid: insecure-http-url
    #|    download("http://example.com/data.csv", "out.csv")
    #|    # ok: insecure-http-url
    #|    download("https://example.com/data.csv", "out.csv")
    #|end
  let file = @rules.load(yaml, [@julia.julia])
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
  assert_true(pattern_error("p($X").0 is "the pattern is not valid julia code")
  assert_true(pattern_error("").0 is "the pattern is empty")
  assert_true(pattern_error("...").0 is "a pattern cannot be just an ellipsis")
  assert_true(
    pattern_error("p($x)").0
    is "invalid metavariable: the name must match [A-Z_][A-Z_0-9]*",
  )
  assert_true(
    pattern_error("a$X").0 is "a metavariable or `...` is used inside a token",
  )
}
