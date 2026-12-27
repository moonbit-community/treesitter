///|
fn parse(code : String, path~ : String = "a.py") -> @lint.SyntaxTree {
  let grammar = @python.python.grammar_for_path(path).unwrap()
  @lint.SyntaxTree::parse(@python.python, grammar, @utf8.encode(code)).unwrap()
}

///|
fn rule(pattern : String, fix? : String) -> @lint.Rule raise {
  {
    id: "test",
    message: "",
    severity: Error,
    language: @python.python,
    body: Search(Pattern(@lint.Pattern::compile(@python.python, pattern))),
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
  path~ : String = "a.py",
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
  path~ : String = "a.py",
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
  try @lint.Pattern::compile(@python.python, pattern) catch {
    PatternError(message~, offset~) => (message, offset)
  } noraise {
    _ => ("no error", -1)
  }
}

///|
test "language metadata and extensions" {
  assert_true(@python.python.is_named("python"))
  assert_true(@python.python.is_named("py"))
  assert_true(@python.python.is_named("PYTHON3"))
  assert_true(!@python.python.is_named("ruby"))
  assert_true(@python.python.grammar_for_path("app.py") is Some(_))
  assert_true(@python.python.grammar_for_path("stub.pyi") is Some(_))
  assert_true(@python.python.grammar_for_path("app.rb") is None)
}

///|
test "metavariables and expressions" {
  check("$X == $X", "a.b == a.b\na == b\n(x) == x\n", ["a.b == a.b", "(x) == x"])
  check("$_ is None", "x is None\nx == None\n", ["x is None"])
  check("$F(1)", "foo(1)\nobj.bar(1)\nfoo(2)\n", ["foo(1)", "obj.bar(1)"])
  check("$X.$M($Y)", "a.b(1)\na.b(1, 2)\nc(1)\n", ["a.b(1)"])
}

///|
test "strings and literals" {
  check("f(\"a\")", "f(\"a\")\nf('a')\nf(\"\"\"a\"\"\")\nf(r'a')\nf(\"b\")\n", [
    "f(\"a\")", "f('a')", "f(\"\"\"a\"\"\")", "f(r'a')",
  ])
  check("f(\"...\")", "f(\"a\")\nf('b')\nf(b\"c\")\nf(f\"{x}\")\nf(y)\n", [
    "f(\"a\")", "f('b')",
  ])
  check("f('...')", "f(\"a\")\nf('b')\nf(y)\n", ["f(\"a\")", "f('b')"])
  check("f(\"=~/^https?:\\/\\//\")", "f('http://a.test')\nf('/path')\n", [
    "f('http://a.test')",
  ])
  check("f(\"$S\", \"$S\")", "f('a', \"a\")\nf('a', 'b')\n", ["f('a', \"a\")"])
  // Numbers match by value.
  check("f(16)", "f(16)\nf(0x10)\nf(1_6)\nf(17)\n", [
    "f(16)", "f(0x10)", "f(1_6)",
  ])
}

///|
test "keyword arguments and ellipsis" {
  let code =
    #|subprocess.run(cmd, shell=True)
    #|subprocess.run(cmd, check=True, shell=True)
    #|subprocess.run(cmd, shell=False)
  check("subprocess.run($CMD, shell=True, ...)", code, [
    "subprocess.run(cmd, shell=True)", "subprocess.run(cmd, check=True, shell=True)",
  ])
  check("f(a=1, b=2)", "f(b=2, a=1)\nf(a=1, b=3)\n", ["f(b=2, a=1)"])
  check("f($...ARGS, 3)", "f(1, 2, 3)\nf(1, 2)\n", ["f(1, 2, 3)"])
  check("[..., $X, ...]", "a = []\nb = [1, 2]\n", ["[1, 2]"])
  check(
    "{..., \"debug\": True, ...}",
    "c1 = {'a': 1, 'debug': True}\nc2 = {'debug': False}\n",
    ["{'a': 1, 'debug': True}"],
  )
}

///|
test "statements, control flow, and definitions" {
  let seq =
    #|f = open(p)
    #|data = f.read()
    #|f.close()
  check("$X = open($_)\n...\n$X.close()", seq, [seq])
  check(
    "def $F($X):\n    ...",
    "def a(x):\n    return x\n\nasync def b(y: int) -> int:\n    return y\n",
    ["def a(x):\n    return x", "async def b(y: int) -> int:\n    return y"],
  )
  check("def $F(...)", "def a():\n    pass\ndef b(x, y):\n    return x + y\n", [
    "def a():\n    pass", "def b(x, y):\n    return x + y",
  ])
  check("class $C", "class A:\n    pass\nclass B(A):\n    x = 1\n", [
    "class A:\n    pass", "class B(A):\n    x = 1",
  ])
  check("if $C:\n    $A", "if ok:\n    run()\nelse:\n    stop()\n", [
    "if ok:\n    run()\nelse:\n    stop()",
  ])
  check("$X = $Y", "a: int = 1\nb = 2\n", ["a: int = 1", "b = 2"])
  check("except:\n    pass", "try:\n    run()\nexcept:\n    pass\n", [
    "except:\n    pass",
  ])
}

///|
test "autofix and semgrep-style rules" {
  assert_eq(
    fixed("$X == None", "$X is None", "if val == None:\n    pass\n"),
    "if val is None:\n    pass\n",
  )
  assert_eq(
    fixed("yaml.load($X)", "yaml.safe_load($X)", "data = yaml.load(raw)\n"),
    "data = yaml.safe_load(raw)\n",
  )
  let yaml =
    #|rules:
    #|  - id: subprocess-shell-true
    #|    message: Avoid shell=True in subprocess calls
    #|    severity: ERROR
    #|    languages: [python]
    #|    pattern: subprocess.run(..., shell=True, ...)
    #|  - id: compare-none-eq
    #|    message: Use `is None` instead of `== None`
    #|    severity: WARNING
    #|    languages: [python]
    #|    pattern: $X == None
    #|    fix: $X is None
  let loaded = @rules.load(yaml, [@python.python])
  assert_eq(loaded.errors.length(), 0)
  assert_eq(loaded.rules.length(), 2)
  let code =
    #|# ruleid: subprocess-shell-true
    #|subprocess.run(cmd, check=True, shell=True)
    #|# ok: subprocess-shell-true
    #|subprocess.run(["ls", "-l"])
    #|# ruleid: compare-none-eq
    #|if result == None:
    #|    pass
    #|# ok: compare-none-eq
    #|if result is None:
    #|    pass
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
    #|  - id: subprocess-shell-true
    #|    message: Passing `shell=True` to subprocess risks command injection
    #|    severity: ERROR
    #|    languages: [python]
    #|    pattern-either:
    #|      - pattern: subprocess.run(..., shell=True, ...)
    #|      - pattern: subprocess.Popen(..., shell=True, ...)
    #|      - pattern: subprocess.call(..., shell=True, ...)
    #|  - id: unsafe-yaml-load
    #|    message: Use `yaml.safe_load` instead of `yaml.load`
    #|    severity: ERROR
    #|    languages: [python]
    #|    patterns:
    #|      - pattern: yaml.load($DATA)
    #|    fix: yaml.safe_load($DATA)
    #|  - id: dynamic-eval
    #|    message: Avoid calling `eval` on non-constant input
    #|    severity: ERROR
    #|    languages: [python]
    #|    patterns:
    #|      - pattern: eval($X)
    #|      - pattern-not: eval("...")
    #|  - id: compare-none-with-eq
    #|    message: Compare with `None` using `is` instead of `==`
    #|    severity: WARNING
    #|    languages: [python]
    #|    pattern: $X == None
    #|    fix: $X is None
    #|  - id: bare-except-pass
    #|    message: Bare `except` with `pass` silently swallows all errors
    #|    severity: WARNING
    #|    languages: [python]
    #|    pattern: |
    #|      except:
    #|          pass
  let code =
    #|import subprocess
    #|import yaml
    #|
    #|
    #|def run_cmd(cmd, raw, value):
    #|    # ruleid: subprocess-shell-true
    #|    subprocess.run(cmd, check=True, shell=True)
    #|    # ok: subprocess-shell-true
    #|    subprocess.run(["echo", cmd], check=True)
    #|
    #|    # ruleid: unsafe-yaml-load
    #|    cfg = yaml.load(raw)
    #|    # ok: unsafe-yaml-load
    #|    safe_cfg = yaml.safe_load(raw)
    #|
    #|    # ruleid: dynamic-eval
    #|    res = eval(raw)
    #|    # ok: dynamic-eval
    #|    const_res = eval("1 + 2")
    #|
    #|    # ruleid: compare-none-with-eq
    #|    if value == None:
    #|        return None
    #|    # ok: compare-none-with-eq
    #|    if value is None:
    #|        return None
    #|
    #|    try:
    #|        return (cfg, safe_cfg, res, const_res)
    #|    # ruleid: bare-except-pass
    #|    except:
    #|        pass
    #|
    #|    try:
    #|        return value
    #|    # ok: bare-except-pass
    #|    except ValueError:
    #|        return None
  let loaded = @rules.load(yaml, [@python.python])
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
  assert_true(pattern_error("f($X").0 is "the pattern is not valid python code")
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
