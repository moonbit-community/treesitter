///|
fn parse(code : String, path~ : String = "a.lua") -> @lint.SyntaxTree {
  let grammar = @lua.lua.grammar_for_path(path).unwrap()
  @lint.SyntaxTree::parse(@lua.lua, grammar, @utf8.encode(code)).unwrap()
}

///|
fn rule(pattern : String, fix? : String) -> @lint.Rule raise {
  {
    id: "test",
    message: "",
    severity: Error,
    language: @lua.lua,
    body: Search(Pattern(@lint.Pattern::compile(@lua.lua, pattern))),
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
  path~ : String = "a.lua",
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
  path~ : String = "a.lua",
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
  try @lint.Pattern::compile(@lua.lua, pattern) catch {
    PatternError(message~, offset~) => (message, offset)
  } noraise {
    _ => ("no error", -1)
  }
}

///|
test "language metadata and extensions" {
  assert_true(@lua.lua.is_named("lua"))
  assert_true(@lua.lua.is_named("LUA"))
  assert_true(!@lua.lua.is_named("ruby"))
  assert_true(@lua.lua.grammar_for_path("init.lua") is Some(_))
  assert_true(@lua.lua.grammar_for_path("init.py") is None)
}

///|
test "metavariables and expressions" {
  check(
    "$X == $X",
    "local a = x.y == x.y\nlocal b = x == y\nlocal c = (z) == z\n",
    ["x.y == x.y", "(z) == z"],
  )
  check("$F(1)", "foo(1)\nobj.bar(1)\nfoo(2)\n", ["foo(1)", "obj.bar(1)"])
  check("$X:$M($Y)", "a:b(1)\na:b(1, 2)\nc(1)\n", ["a:b(1)"])
  check("os.execute($X)", "os.execute(cmd)\nos.getenv(k)\n", ["os.execute(cmd)"])
}

///|
test "strings and literals" {
  check("f(\"a\")", "f(\"a\")\nf('a')\nf([[a]])\nf(\"b\")\n", [
    "f(\"a\")", "f('a')", "f([[a]])",
  ])
  check("f(\"...\")", "f(\"a\")\nf('b')\nf([=[c]=])\nf(x)\n", [
    "f(\"a\")", "f('b')", "f([=[c]=])",
  ])
  check("f(\"=~/^https?:\\/\\//\")", "f('http://a.test')\nf('/rel')\n", [
    "f('http://a.test')",
  ])
  check("f(\"$S\", \"$S\")", "f('a', \"a\")\nf('a', 'b')\n", ["f('a', \"a\")"])
  // Numbers match by value.
  check("f(16)", "f(16)\nf(0x10)\nf(17)\n", ["f(16)", "f(0x10)"])
}

///|
test "ellipsis and tables" {
  let code = "f()\nf(1)\nf(1, 2)\nf(1, 2, 3)\ng(1)\n"
  check("f(...)", code, ["f()", "f(1)", "f(1, 2)", "f(1, 2, 3)"])
  check("f(1, ...)", code, ["f(1)", "f(1, 2)", "f(1, 2, 3)"])
  check("f($...ARGS, 3)", code, ["f(1, 2, 3)"])
  check(
    "{ ..., debug = true, ... }",
    "local a = { x = 1, debug = true }\nlocal b = { debug = false }\n",
    ["{ x = 1, debug = true }"],
  )
}

///|
test "statements, control flow, and definitions" {
  let seq =
    #|local f = io.open(p, "r")
    #|local data = f:read("*a")
    #|f:close()
  check("local $X = io.open($_, $_)\n...\n$X:close()", seq, [seq])
  check(
    "if $C then\n  $F()\nend",
    "if ok then\n  run()\nelse\n  stop()\nend\n",
    ["if ok then\n  run()\nelse\n  stop()\nend"],
  )
  check("if $C then\n  ...\nend", "if a then\n  x()\n  y()\nend\n", [
    "if a then\n  x()\n  y()\nend",
  ])
  check(
    "function $F(...) ... end",
    "function a(x)\n  return x\nend\nlocal function b()\n  return 1\nend\n",
    ["function a(x)\n  return x\nend", "local function b()\n  return 1\nend"],
  )
  check(
    "local function $F(...) ... end",
    "function a()\n  return 1\nend\nlocal function b()\n  return 2\nend\n",
    ["local function b()\n  return 2\nend"],
  )
  check(
    "for $I = $A, $B do ... end",
    "for i = 1, 10 do\n  print(i)\nend\nfor j = 1, 10, 2 do\n  print(j)\nend\n",
    [
      "for i = 1, 10 do\n  print(i)\nend", "for j = 1, 10, 2 do\n  print(j)\nend",
    ],
  )
}

///|
test "autofix and semgrep-style rules" {
  assert_eq(
    fixed("loadstring($X)", "load($X)", "local f = loadstring(src)\n"),
    "local f = load(src)\n",
  )
  let yaml =
    #|rules:
    #|  - id: dynamic-os-execute
    #|    message: Avoid passing dynamic input to os.execute
    #|    severity: ERROR
    #|    languages: [lua]
    #|    patterns:
    #|      - pattern: os.execute($CMD)
    #|      - pattern-not: os.execute("...")
    #|  - id: deprecated-loadstring
    #|    message: Use `load` instead of deprecated `loadstring`
    #|    severity: WARNING
    #|    languages: [lua]
    #|    pattern: loadstring($X)
    #|    fix: load($X)
  let loaded = @rules.load(yaml, [@lua.lua])
  assert_eq(loaded.errors.length(), 0)
  assert_eq(loaded.rules.length(), 2)
  let code =
    #|-- ruleid: dynamic-os-execute
    #|os.execute(user_cmd)
    #|-- ok: dynamic-os-execute
    #|os.execute("ls")
    #|-- ruleid: deprecated-loadstring
    #|local fn = loadstring(chunk)
    #|-- ok: deprecated-loadstring
    #|local fn2 = load(chunk)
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
    #|  - id: dynamic-os-execute
    #|    message: Avoid passing dynamic commands to `os.execute`
    #|    severity: ERROR
    #|    languages: [lua]
    #|    patterns:
    #|      - pattern: os.execute($CMD)
    #|      - pattern-not: os.execute("...")
    #|  - id: dynamic-io-popen
    #|    message: Avoid passing dynamic commands to `io.popen`
    #|    severity: ERROR
    #|    languages: [lua]
    #|    patterns:
    #|      - pattern: io.popen($CMD, ...)
    #|      - pattern-not: io.popen("...", ...)
    #|  - id: deprecated-loadstring
    #|    message: Use `load` instead of removed `loadstring`
    #|    severity: WARNING
    #|    languages: [lua]
    #|    pattern: loadstring($SRC)
    #|    fix: load($SRC)
    #|  - id: duplicate-comparison
    #|    message: Comparing `$X` with itself is likely a bug
    #|    severity: WARNING
    #|    languages: [lua]
    #|    pattern-either:
    #|      - pattern: $X == $X
    #|      - pattern: $X ~= $X
    #|  - id: debug-setfenv
    #|    message: Avoid mutating environments with `debug.setfenv`
    #|    severity: WARNING
    #|    languages: [lua]
    #|    pattern: debug.setfenv(...)
  let code =
    #|local function run(cmd, src, x, y, fn, env)
    #|  -- ruleid: dynamic-os-execute
    #|  os.execute(cmd)
    #|  -- ok: dynamic-os-execute
    #|  os.execute("date")
    #|
    #|  -- ruleid: dynamic-io-popen
    #|  local p = io.popen(cmd, "r")
    #|  -- ok: dynamic-io-popen
    #|  local p2 = io.popen("uname", "r")
    #|
    #|  -- ruleid: deprecated-loadstring
    #|  local f1 = loadstring(src)
    #|  -- ok: deprecated-loadstring
    #|  local f2 = load(src)
    #|
    #|  -- ruleid: duplicate-comparison
    #|  if x == x then
    #|    return nil
    #|  end
    #|  -- ok: duplicate-comparison
    #|  if x == y then
    #|    return nil
    #|  end
    #|
    #|  -- ruleid: debug-setfenv
    #|  debug.setfenv(fn, env)
    #|  -- ok: debug-setfenv
    #|  debug.traceback()
    #|
    #|  return p, p2, f1, f2
    #|end
  let loaded = @rules.load(yaml, [@lua.lua])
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
  assert_true(pattern_error("f($X").0 is "the pattern is not valid lua code")
  assert_true(pattern_error("").0 is "the pattern is empty")
  assert_true(pattern_error("...").0 is "a pattern cannot be just an ellipsis")
  assert_true(
    pattern_error("f($x)").0
    is "invalid metavariable: the name must match [A-Z_][A-Z_0-9]*",
  )
  assert_true(
    pattern_error("a$X").0 is "a metavariable or `...` is used inside a token",
  )
}
