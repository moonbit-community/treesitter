///|
fn load(text : String) -> @rules.RuleFile {
  @rules.load(text, [@ocaml.ocaml])
}

///|
/// A rule file with one rule; `body` has its lines but the usual ones.
fn one_rule(body : String) -> String {
  let lines = body.split("\n").map(line => "    \{line}\n").join("")
  "rules:\n  - id: r\n    message: found $X\n    severity: WARNING\n    languages: [ocaml]\n\{lines}"
}

///|
/// What the rule with these lines finds in `code`.
fn run(
  body : String,
  code : String,
) -> (@lint.Source, Array[@lint.Finding]) raise {
  let file = load(one_rule(body))
  @debug.assert_eq(file.errors, [])
  let grammar = @ocaml.ocaml.grammar_for_path("a.ml").unwrap()
  let tree = @lint.SyntaxTree::parse(@ocaml.ocaml, grammar, @utf8.encode(code)).unwrap()
  let report = @lint.check_file(tree, file.rules)
  assert_eq(report.abandoned.length(), 0)
  (tree.source, report.findings)
}

///|
#callsite(autofill(loc))
fn check(
  body : String,
  code : String,
  expected : Array[String],
  loc~ : SourceLoc,
) -> Unit raise {
  let (source, findings) = run(body, code)
  @debug.assert_eq(
    findings.map(f => source.text(f.start, f.end)),
    expected,
    loc~,
  )
}

///|
/// The errors of a rule file, one per line.
fn errors(text : String) -> String {
  load(text).errors
  .map(e => {
    let id = e.rule_id.unwrap_or("-")
    "\{e.location.line}:\{e.location.column} [\{id}] \{e.message}"
  })
  .join("\n")
}

///|
test "pattern-either" {
  check(
    (
      #|pattern-either:
      #|  - pattern: f $X
      #|  - pattern: |
      #|      g $X
    ),
    "let _ = f 1; g 2; h 3",
    ["f 1", "g 2"],
  )
}

///|
test "pattern-not removes the same range, pattern-not-inside what is inside" {
  let code = "let _ = f 1; f 2; g (f 3); g (f 1)"
  check(
    (
      #|patterns:
      #|  - pattern: f $X
      #|  - pattern-not: f 1
    ),
    code,
    ["f 2", "f 3"],
  )
  check(
    (
      #|patterns:
      #|  - pattern-not-inside: g $_
      #|  - pattern: f $X
    ),
    code,
    ["f 1", "f 2"],
  )
  // The metavariables of a negated pattern have to agree.
  check(
    (
      #|patterns:
      #|  - pattern: h $X $Y
      #|  - pattern-not: h $X $X
    ),
    "let _ = h 1 1; h 1 2",
    ["h 1 2"],
  )
}

///|
test "pattern-inside keeps the range of the pattern" {
  check(
    (
      #|patterns:
      #|  - pattern-inside: g $_ ...
      #|  - pattern: f $X
    ),
    "let _ = f 1; g (f 2)",
    ["f 2"],
  )
  // Metavariables are shared.
  check(
    (
      #|patterns:
      #|  - pattern: close $X
      #|  - pattern-inside: let $X = $_ in $_
    ),
    "let _ = let a = 1 in (close a; close b)",
    ["close a"],
  )
}

///|
test "metavariable-regex is anchored at the start" {
  check(
    (
      #|patterns:
      #|  - pattern: f $X
      #|  - metavariable-regex:
      #|      metavariable: $X
      #|      regex: ab?
    ),
    "let _ = f a; f abc; f ba",
    ["f a", "f abc"],
  )
}

///|
test "messages and fixes" {
  let (source, findings) = run(
    (
      #|pattern: f $X $Y
      #|fix: g $Y ($X) $Z
    ),
    "let _ = f 1 (a + b); f (f 2 3) 4",
  )
  @debug.assert_eq(findings.map(f => f.message), [
    "found 1", "found f 2 3", "found 2",
  ])
  @debug.assert_eq(findings.map(f => f.fix.unwrap()), [
    "g (a + b) (1) $Z", "g 4 ((f 2 3)) $Z", "g 3 (2) $Z",
  ])
  // Overlapping fixes are left for another run.
  let (fixed, count) = @lint.apply_fixes(source, findings)
  assert_eq(count, 2)
  assert_eq(
    @utf8.decode_lossy(fixed),
    "let _ = g (a + b) (1) $Z; g 4 ((f 2 3)) $Z",
  )
}

///|
test "a metavariable is replaced once" {
  let (_, findings) = run(
    (
      #|pattern: f $X $Y
      #|fix: $Y $X
    ),
    "let _ = f \"$Y\" b",
  )
  @debug.assert_eq(findings.map(f => f.fix), [Some("b \"$Y\"")])
}

///|
test "code next to a syntax error is not rewritten" {
  let (_, findings) = run(
    (
      #|pattern: let $X = $E
      #|fix: removed
    ),
    "let a = 1\nlet b = 1 + ) 2\n",
  )
  assert_true(findings[0].fix is Some(_))
  assert_true(findings.iter().drop(1).all(f => f.fix is None))
}

///|
test "nosemgrep" {
  let code =
    #|let _ = f 1 (* nosemgrep *)
    #|let _ = f 2 (* nosemgrep: other *)
    #|let _ = f 3 (* nosem: other, r *)
    #|(* nosemgrep: path.to.r *)
    #|let _ = f 4
    #|let _ = f 5
    #|let _ = f 6 (* nosemgrepped *)
  let (source, findings) = run("pattern: f $X", code)
  @debug.assert_eq(
    findings.filter(f => !f.ignored).map(f => source.text(f.start, f.end)),
    ["f 2", "f 5", "f 6"],
  )
  // Suppressed code is not fixed either.
  let (_, findings) = run("pattern: f $X\nfix: g", code)
  let (_, count) = @lint.apply_fixes(source, findings)
  assert_eq(count, 3)
}

///|
test "annotations" {
  let source = @lint.Source::new(
    @utf8.encode(
      (
        #|(* ruleid: r *)
        #|let _ = f 1
        #|(* ok: r *)
        #|(* ruleid: other *)
        #|let _ = f 2
        #|(* todoruleid: r *)
        #|let _ = g 3
        #|(* ruleid: r *)
        #|let _ = g 4
      ),
    ),
  )
  let grammar = @ocaml.ocaml.grammar_for_path("a.ml").unwrap()
  let tree = @lint.SyntaxTree::parse(@ocaml.ocaml, grammar, source.bytes).unwrap()
  let rules = load(one_rule("pattern: f $X")).rules
  let findings = @lint.check_file(tree, rules).findings
  let annotations = @lint.annotations(source)
  @debug.assert_eq(
    @lint.compare_annotations("r", annotations, source, findings).map(m => {
      (m.line, m.unexpected)
    }),
    [(5, true), (9, false)],
  )
}

///|
test "rules for other languages are skipped, whatever they use" {
  let file = load(
    (
      #|rules:
      #|  - id: python-rule
      #|    languages: [python]
      #|    pattern-sources: []
      #|  - id: ocaml-rule
      #|    languages: [python, ocaml]
      #|    message: m
      #|    severity: ERROR
      #|    metadata: {cwe: [1, "2"], nested: {a: true}}
      #|    pattern: f
    ),
  )
  @debug.assert_eq(file.errors, [])
  @debug.assert_eq(file.skipped, ["python-rule"])
  @debug.assert_eq(file.rules.map(r => r.id), ["ocaml-rule"])
  inspect(
    file.rules[0].metadata.stringify(),
    content=(
      #|{"cwe":[1,"2"],"nested":{"a":true}}
    ),
  )
}

///|
test "invalid rule files" {
  let files = [
    "",
    "a: [",
    "rules: 1",
    "other: 1",
    "rules:\n  - 1",
    "rules:\n  - id: a b",
    "rules:\n  - id: a\n    languages: [ocaml]\n    severity: ERROR\n    pattern: x",
    "rules:\n  - id: a\n    languages: [ocaml]\n    message: m\n    severity: BAD\n    pattern: x",
    one_rule(""),
    one_rule("pattern: x\npattern: y"),
    one_rule("pattern: x\npatterns: []"),
    one_rule("pattern: x\npatern: y"),
    one_rule("mode: taint\npattern: x"),
    one_rule("pattern-regex: x"),
    one_rule("pattern-either: []"),
    one_rule("pattern-not: x"),
    one_rule("patterns:\n  - pattern-not: x"),
    one_rule("patterns:\n  - pattern: x\n  - focus-metavariable: $X"),
    one_rule("patterns:\n  - pattern: x\n    pattern-not: y"),
    one_rule("pattern-either:\n  - pattern: x\n  - pattern-not: y"),
    one_rule(
      "patterns:\n  - pattern: x\n  - metavariable-regex:\n      metavariable: $X\n      regex: a",
    ),
    one_rule(
      "patterns:\n  - pattern: $X\n  - metavariable-regex:\n      metavariable: $X\n      regex: (",
    ),
    one_rule("pattern: |\n  f\n  (("),
  ]
  inspect(
    files.map(errors).join("\n--\n"),
    content=(
      #|1:1 [-] the file is empty
      #|--
      #|2:1 [-] invalid YAML: while parsing a node, did not find expected node content
      #|--
      #|1:8 [-] `rules` must be a list
      #|--
      #|1:1 [-] unknown key `other` next to `rules`
      #|--
      #|2:5 [-] a rule must be a mapping
      #|--
      #|2:9 [-] invalid rule id `a b`: only letters, digits, `.`, `_` and `-` are allowed
      #|--
      #|2:7 [a] missing key `message`
      #|--
      #|5:15 [a] unknown severity `BAD`: expected INFO, WARNING, ERROR, LOW, MEDIUM, HIGH or CRITICAL
      #|--
      #|2:7 [r] missing one of `pattern`, `patterns` and `pattern-either`
      #|--
      #|7:5 [-] duplicate key `pattern`
      #|--
      #|7:5 [r] only one of `pattern`, `patterns` and `pattern-either` is allowed in a rule
      #|--
      #|7:5 [r] unknown key `patern`
      #|--
      #|6:5 [r] `mode: taint` is not supported: only syntactic search is
      #|--
      #|6:5 [r] `pattern-regex` is not supported
      #|--
      #|6:5 [r] `pattern-either` is empty
      #|--
      #|6:5 [r] `pattern-not` is only allowed under `patterns`
      #|--
      #|6:5 [r] `patterns` needs at least one of `pattern`, `pattern-inside`, `pattern-either` and `patterns`
      #|--
      #|8:9 [r] `focus-metavariable` is not supported
      #|--
      #|8:9 [r] an item of `patterns` must have one key; is a `-` missing before `pattern-not`?
      #|--
      #|8:9 [r] `pattern-not` is only allowed directly under `patterns`
      #|--
      #|8:9 [r] `metavariable-regex` is about `$X`, which no pattern next to it binds
      #|--
      #|10:18 [r] invalid or unsupported regular expression `(`: regex parse error:
      #|    (
      #|    ^
      #|error: unclosed group
      #|--
      #|8:7 [r] invalid pattern: the pattern is not valid ocaml code, in `((`
    ),
  )
}

///|
test "a bad rule does not stop the others" {
  let file = load(
    (
      #|rules:
      #|  - id: a
      #|    languages: [ocaml]
      #|    message: m
      #|    severity: ERROR
      #|    pattern: "(("
      #|  - id: b
      #|    languages: [ocaml]
      #|    message: m
      #|    severity: ERROR
      #|    pattern: x
      #|  - id: b
      #|    languages: [ocaml]
      #|    message: m
      #|    severity: ERROR
      #|    pattern: x
    ),
  )
  @debug.assert_eq(file.rules.map(r => r.id), ["b"])
  @debug.assert_eq(file.errors.map(e => (e.rule_id, e.location.line)), [
    (Some("a"), 6),
    (Some("b"), 12),
  ])
}

///|
test "pattern-either can mix pattern and pattern-inside" {
  check(
    (
      #|patterns:
      #|  - pattern-either:
      #|      - pattern: marker ()
      #|      - pattern-inside: middle $_
      #|  - pattern: outer $_
      #|  - pattern: inner ()
    ),
    "let _ = marker ()\nlet _ = outer (middle (inner ()))",
    ["inner ()"],
  )
}

///|
test "nested contexts do not multiply the work" {
  let inside = "  - pattern-inside: fun $_ -> $_\n".repeat(6)
  check(
    "patterns:\n\{inside}  - pattern: target ()",
    "let _ = " + "fun a -> ".repeat(30) + "target ()",
    ["target ()"],
  )
}

///|
test "a fix does not copy code with a syntax error" {
  let (_, findings) = run(
    (
      #|patterns:
      #|  - pattern-inside: let $D = $E in $_
      #|  - pattern: unwrap $X
      #|fix: value $X $E
    ),
    "let _ = let d = (1 + ) in\n  g ();\n  unwrap o",
  )
  assert_eq(findings.length(), 1)
  assert_true(findings[0].fix is None)
}

///|
test "rule files cannot exhaust the loader" {
  let bomb = StringBuilder()
  bomb.write_string("pattern-either:\n  - &a0\n    pattern: x\n")
  for i in 1..<31 {
    bomb.write_string(
      "  - &a\{i}\n    pattern-either: [*a\{i - 1}, *a\{i - 1}]\n",
    )
  }
  assert_true(errors(one_rule(bomb.to_string())).contains("too many patterns"))
  let deep = "[".repeat(150) + "]".repeat(150)
  assert_true(
    errors(one_rule("pattern: x\nmetadata: {a: \{deep}}")).contains(
      "nested too deeply",
    ),
  )
}

///|
test "metadata has valid numbers" {
  let file = load(one_rule("pattern: x\nmetadata: {a: 079, b: 1., c: -1.5e3}"))
  inspect(
    file.rules[0].metadata.stringify(),
    content=(
      #|{"a":"079","b":"1.","c":-1.5e3}
    ),
  )
}

///|
test "forms of annotations" {
  let source = @lint.Source::new(
    b"(* ruleid: a*) (* todoruleid: b *) (* ok: c, d *)\nx\n(* ruleid: e *)",
  )
  @debug.assert_eq(@lint.annotations(source).map(a => (a.rule_id, a.line)), [
    ("a", 2),
    ("c", 2),
    ("d", 2),
    ("b", 2),
    ("e", 4),
  ])
}

///|
test "negations and conditions count as operators" {
  let bomb = StringBuilder()
  bomb.write_string("pattern-either:\n  - &a0\n    patterns:\n")
  bomb.write_string("      - pattern: x\n")
  for _ in 0..<200 {
    bomb.write_string("      - pattern-not: y\n")
  }
  for i in 1..<13 {
    bomb.write_string(
      "  - &a\{i}\n    pattern-either: [*a\{i - 1}, *a\{i - 1}]\n",
    )
  }
  assert_true(errors(one_rule(bomb.to_string())).contains("too many patterns"))
}

///|
test "the line of an error in a literal block" {
  let text = errors(one_rule("pattern: |\n\n  let x = 1\n  let (("))
  assert_true(text.has_prefix("9:7 [r] invalid pattern"))
}

///|
test "a fix does not depend on longer names" {
  let (_, findings) = run(
    (
      #|patterns:
      #|  - pattern-inside: f $X $XY ...
      #|  - pattern: target
      #|fix: $XY
    ),
    "let _ = f (1 + ) 42 target",
  )
  assert_eq(findings.length(), 1)
  assert_eq(findings[0].fix, Some("42"))
}

///|
test "annotations are at the start of comments" {
  let source = @lint.Source::new(
    @utf8.encode(
      "(* ruleid: a *)\nlet x = fold ~ok:bad \"ruleid: b\"\nlet y = 1\n",
    ),
  )
  @debug.assert_eq(@lint.annotations(source).map(a => (a.rule_id, a.line)), [
    ("a", 2),
  ])
}

///|
test "fixes keep parentheses, wherever the metavariable is bound first" {
  for
    body in [
      "patterns:\n  - pattern: ($X, $Y)\n  - pattern: f $X\nfix: g $X", "patterns:\n  - pattern: f $X\n  - pattern: ($X, $Y)\nfix: g $X",
      "pattern: ($X, f $X)\nfix: g $X",
    ] {
    let (_, findings) = run(body, "let _ = (1 + 2, f (1 + 2))")
    assert_eq(findings.map(f => f.fix), [Some("g (1 + 2)")])
  }
}

///|
test "fixes do not add parentheses to names" {
  for
    entry in [
      (
        "pattern: \"{ $F = $F }\"\nfix: \"{ $F }\"", "let f x = { x = (x) }", "{ x }",
      ),
      (
        "pattern: fun $X -> f $X\nfix: fun $X -> g $X", "let h = fun x -> f begin x end",
        "fun x -> g x",
      ),
      ("pattern: ($X, f $X)\nfix: g $X", "let _ = (-1, f (-1))", "g (-1)"),
      ("pattern: f $X\nfix: g $X", "let _ = f (x)", "g x"),
      ("pattern: get $X\nfix: \"!$X\"", "let _ = get (r.count)", "!(r.count)"),
      ("pattern: get $X\nfix: \"!$X\"", "let _ = get (M.count)", "!M.count"),
      ("pattern: get $X\nfix: \"!$X\"", "let _ = get (M.r.x)", "!(M.r.x)"),
      ("pattern: f $X\nfix: g $X", "let _ = f (h x)", "g (h x)"),
      ("pattern: f $X ~x:$X\nfix: g ~$X", "let y = f (x) ~x:x", "g ~x"),
      (
        "pattern: module $A = Make($M)\nfix: let () = $M.init ()", "module A = Make(MyMod)",
        "let () = MyMod.init ()",
      ),
    ] {
    let (_, findings) = run(entry.0, entry.1)
    assert_eq(findings.map(f => f.fix), [Some(entry.2)])
  }
}

///|
test "paths" {
  let file = load(
    one_rule(
      (
        #|pattern: f $X
        #|paths:
        #|  include:
        #|    - /src
        #|  exclude:
        #|    - "*_gen.ml"
        #|    - /src/ppx/**
      ),
    ),
  )
  @debug.assert_eq(file.errors, [])
  let paths = file.rules[0].paths
  assert_true(paths.accepts("src/a.ml"))
  assert_false(paths.accepts("lib/a.ml"))
  assert_false(paths.accepts("src/a_gen.ml"))
  assert_false(paths.accepts("src/ppx/a/b.ml"))
  assert_true(load(one_rule("pattern: f $X")).rules[0].paths.accepts("a.ml"))
}

///|
test "invalid paths" {
  inspect(
    errors(one_rule("pattern: f $X\npaths:\n  only: [a]")),
    content="8:7 [r] unknown key `only` in `paths`",
  )
  inspect(
    errors(one_rule("pattern: f $X\npaths:\n  exclude: a")),
    content="8:16 [r] `exclude` must be a list",
  )
  inspect(
    errors(one_rule("pattern: f $X\npaths:\n  exclude: ['/']")),
    content="8:17 [r] the path pattern `/` is empty",
  )
}

///|
test "pattern-not and code with a type" {
  check(
    (
      #|patterns:
      #|  - pattern: ignore $E
      #|  - pattern-not: ignore ($FUN ...)
    ),
    "let _ = ignore (f x : int); ignore (f x); ignore (x : int)",
    ["ignore (x : int)"],
  )
}
