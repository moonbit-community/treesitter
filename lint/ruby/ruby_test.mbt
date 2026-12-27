///|
fn parse(code : String, path~ : String = "a.rb") -> @lint.SyntaxTree {
  let grammar = @ruby.ruby.grammar_for_path(path).unwrap()
  @lint.SyntaxTree::parse(@ruby.ruby, grammar, @utf8.encode(code)).unwrap()
}

///|
fn rule(pattern : String, fix? : String) -> @lint.Rule raise {
  {
    id: "test",
    message: "",
    severity: Error,
    language: @ruby.ruby,
    body: Search(Pattern(@lint.Pattern::compile(@ruby.ruby, pattern))),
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
  path~ : String = "a.rb",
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
  path~ : String = "a.rb",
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
  try @lint.Pattern::compile(@ruby.ruby, pattern) catch {
    PatternError(message~, offset~) => (message, offset)
  } noraise {
    _ => ("no error", -1)
  }
}

///|
test "language metadata and extensions" {
  assert_true(@ruby.ruby.is_named("ruby"))
  assert_true(@ruby.ruby.is_named("RB"))
  assert_true(!@ruby.ruby.is_named("python"))
  assert_true(@ruby.ruby.grammar_for_path("app.rb") is Some(_))
  assert_true(@ruby.ruby.grammar_for_path("app.py") is None)
}

///|
test "metavariables and expressions" {
  check("$X == $X", "a.b == a.b\na == b\n(x) == x\n", ["a.b == a.b", "(x) == x"])
  check("$X.empty?", "arr.empty?\narr.any?\n", ["arr.empty?"])
  check("$X.$M($Y)", "a.b(1)\na.b(1, 2)\nc(1)\n", ["a.b(1)"])
  check("YAML.load($X)", "YAML.load(raw)\nYAML.safe_load(raw)\n", [
    "YAML.load(raw)",
  ])
  // Lowercase globals like `$stdout` stay literal while `$X` is a metavariable.
  check("$stdout.puts($X)", "$stdout.puts(msg)\n$stderr.puts(msg)\n", [
    "$stdout.puts(msg)",
  ])
}

///|
test "strings and literals" {
  check("f(\"a\")", "f(\"a\")\nf('a')\nf(\"b\")\n", ["f(\"a\")", "f('a')"])
  check("f(\"...\")", "f(\"a\")\nf('b')\nf(\"hi #{name}\")\nf(x)\n", [
    "f(\"a\")", "f('b')",
  ])
  check("f(\"=~/^https?:\\/\\//\")", "f('https://a.test')\nf('/rel')\n", [
    "f('https://a.test')",
  ])
  check("f(\"$S\", \"$S\")", "f('a', \"a\")\nf('a', 'b')\n", ["f('a', \"a\")"])
  // Code inside string interpolation is still matched.
  check("eval($X)", "s = \"val=#{eval(code)}\"\n", ["eval(code)"])
  // Numbers match by value.
  check("f(16)", "f(16)\nf(0x10)\nf(1_6)\nf(17)\n", [
    "f(16)", "f(0x10)", "f(1_6)",
  ])
}

///|
test "keyword arguments, hashes, and ellipsis" {
  let code =
    #|YAML.load(raw, safe: true)
    #|YAML.load(raw, aliases: true, safe: true)
    #|YAML.load(raw, safe: false)
  check("YAML.load($X, safe: true, ...)", code, [
    "YAML.load(raw, safe: true)", "YAML.load(raw, aliases: true, safe: true)",
  ])
  check("f($...ARGS, 3)", "f(1, 2, 3)\nf(1, 2)\n", ["f(1, 2, 3)"])
  check("[..., $X, ...]", "a = []\nb = [1, 2]\n", ["[1, 2]"])
  check(
    "{ ..., verify: false, ... }",
    "c1 = { timeout: 5, verify: false }\nc2 = { verify: true }\n",
    ["{ timeout: 5, verify: false }"],
  )
}

///|
test "statements, control flow, and definitions" {
  let seq =
    #|f = open(p)
    #|read(f)
    #|close(f)
  check("$X = open($_)\n...\nclose($X)", seq, [seq])
  check("def $F($X)\n  ...\nend", "def a(x)\n  x + 1\nend\ndef b\n  2\nend\n", [
    "def a(x)\n  x + 1\nend",
  ])
  check(
    "class $C\n  ...\nend",
    "class A\n  def m; end\nend\nclass B < A\n  def n; end\nend\n",
    ["class A\n  def m; end\nend", "class B < A\n  def n; end\nend"],
  )
  check("if $C\n  $A\nend", "if ok\n  run\nelse\n  stop\nend\n", [
    "if ok\n  run\nelse\n  stop\nend",
  ])
  check(
    "case $X\nwhen 2\n  b\nend",
    "case n\nwhen 1\n  a\nwhen 2\n  b\nend\n",
    ["case n\nwhen 1\n  a\nwhen 2\n  b\nend"],
  )
}

///|
test "autofix and semgrep-style rules" {
  assert_eq(
    fixed("YAML.load($...ARGS)", "YAML.safe_load($...ARGS)", "YAML.load(raw)\n"),
    "YAML.safe_load(raw)\n",
  )
  let yaml =
    #|rules:
    #|  - id: unsafe-yaml-load
    #|    message: Use YAML.safe_load instead of YAML.load
    #|    severity: ERROR
    #|    languages: [ruby]
    #|    patterns:
    #|      - pattern: YAML.load($...ARGS)
    #|      - pattern-not: YAML.load("...", ...)
    #|    fix: YAML.safe_load($...ARGS)
    #|  - id: ssl-verify-none
    #|    message: Disabling TLS verification is insecure
    #|    severity: ERROR
    #|    languages: [ruby]
    #|    pattern: $HTTP.verify_mode = OpenSSL::SSL::VERIFY_NONE
  let loaded = @rules.load(yaml, [@ruby.ruby])
  assert_eq(loaded.errors.length(), 0)
  assert_eq(loaded.rules.length(), 2)
  let code =
    #|# ruleid: unsafe-yaml-load
    #|YAML.load(user_input)
    #|# ok: unsafe-yaml-load
    #|YAML.load("a: 1")
    #|# ruleid: ssl-verify-none
    #|http.verify_mode = OpenSSL::SSL::VERIFY_NONE
    #|# ok: ssl-verify-none
    #|http.verify_mode = OpenSSL::SSL::VERIFY_PEER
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
    #|  - id: unsafe-yaml-load
    #|    message: Prefer `YAML.safe_load` over `YAML.load` to avoid arbitrary object instantiation
    #|    severity: ERROR
    #|    languages: [ruby]
    #|    patterns:
    #|      - pattern: YAML.load($...ARGS)
    #|      - pattern-not: YAML.load("...", ...)
    #|    fix: YAML.safe_load($...ARGS)
    #|  - id: unsafe-marshal-load
    #|    message: Deserializing untrusted data with `Marshal.load` can execute arbitrary code
    #|    severity: ERROR
    #|    languages: [ruby]
    #|    patterns:
    #|      - pattern: Marshal.load($DATA)
    #|      - pattern-not: Marshal.load("...")
    #|  - id: dynamic-eval
    #|    message: Avoid passing dynamic input to `eval`
    #|    severity: ERROR
    #|    languages: [ruby]
    #|    patterns:
    #|      - pattern: eval($CODE)
    #|      - pattern-not: eval("...")
    #|  - id: ssl-verify-none
    #|    message: Disabling SSL certificate verification exposes connections to MITM attacks
    #|    severity: ERROR
    #|    languages: [ruby]
    #|    pattern: $CLIENT.verify_mode = OpenSSL::SSL::VERIFY_NONE
    #|  - id: redundant-length-zero
    #|    message: Use `empty?` instead of comparing `length` to zero
    #|    severity: INFO
    #|    languages: [ruby]
    #|    pattern: $X.length == 0
    #|    fix: $X.empty?
  let code =
    #|def process(payload, http, items)
    #|  # ruleid: unsafe-yaml-load
    #|  cfg = YAML.load(payload)
    #|  # ok: unsafe-yaml-load
    #|  static_cfg = YAML.load("key: value")
    #|
    #|  # ruleid: unsafe-marshal-load
    #|  obj = Marshal.load(payload)
    #|  # ok: unsafe-marshal-load
    #|  ok_obj = JSON.parse(payload)
    #|
    #|  # ruleid: dynamic-eval
    #|  eval(payload)
    #|  # ok: dynamic-eval
    #|  eval("1 + 1")
    #|
    #|  # ruleid: ssl-verify-none
    #|  http.verify_mode = OpenSSL::SSL::VERIFY_NONE
    #|  # ok: ssl-verify-none
    #|  http.verify_mode = OpenSSL::SSL::VERIFY_PEER
    #|
    #|  # ruleid: redundant-length-zero
    #|  if items.length == 0
    #|    return nil
    #|  end
    #|  # ok: redundant-length-zero
    #|  if items.empty?
    #|    return nil
    #|  end
    #|
    #|  [cfg, static_cfg, obj, ok_obj]
    #|end
  let loaded = @rules.load(yaml, [@ruby.ruby])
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
  assert_true(pattern_error("f($X").0 is "the pattern is not valid ruby code")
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
