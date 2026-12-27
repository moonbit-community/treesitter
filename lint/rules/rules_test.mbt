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
  let source = @lint.Source(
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
    one_rule("options: x"),
    one_rule("pattern-either: []"),
    one_rule("pattern-not: x"),
    one_rule("patterns:\n  - pattern-not: x"),
    one_rule("patterns:\n  - pattern: x\n  - metavariable-type: $X"),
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
      #|2:7 [r] missing one of `pattern`, `patterns`, `pattern-either` and `pattern-regex`
      #|--
      #|7:5 [-] duplicate key `pattern`
      #|--
      #|7:5 [r] only one of `pattern`, `patterns`, `pattern-either` and `pattern-regex` is allowed in a rule
      #|--
      #|7:5 [r] unknown key `patern`
      #|--
      #|6:5 [r] `mode: taint` is not supported: only syntactic search is
      #|--
      #|6:5 [r] `options` is not supported
      #|--
      #|6:5 [r] `pattern-either` is empty
      #|--
      #|6:5 [r] `pattern-not` is only allowed under `patterns`
      #|--
      #|6:5 [r] `patterns` needs at least one of `pattern`, `pattern-inside`, `pattern-either`, `patterns` and `pattern-regex`
      #|--
      #|8:9 [r] `metavariable-type` is not supported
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
  let source = @lint.Source(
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
  let source = @lint.Source(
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

///|
test "pattern-regex and pattern-not-regex" {
  // Top-level pattern-regex (multiline `^` matches each line).
  check(
    "pattern-regex: \"^let bad_[a-z]+\"",
    "let good = 1\nlet bad_one = 2\nlet bad_two = 3\n",
    ["let bad_one", "let bad_two"],
  )
  // Combined with pattern-inside.
  check(
    (
      #|patterns:
      #|  - pattern-inside: let $F $X = $_
      #|  - pattern-regex: "TODO:[a-z]+"
    ),
    "let a = \"TODO:outside\"\nlet f x = \"TODO:inside\"",
    ["TODO:inside"],
  )
  // pattern-not-regex filters findings whose text matches.
  check(
    (
      #|patterns:
      #|  - pattern: f $X
      #|  - pattern-not-regex: "safe"
    ),
    "let _ = f \"safe_val\"; f \"bad_val\"",
    ["f \"bad_val\""],
  )
  // Regex-only patterns with pattern-not-regex.
  check(
    (
      #|patterns:
      #|  - pattern-regex: "token_[a-z]+"
      #|  - pattern-not-regex: "test$"
    ),
    "let a = \"token_prod\" and b = \"token_test\"",
    ["token_prod"],
  )
  // Empty-matching regex terminates cleanly.
  check("pattern-regex: \"^\"", "a\nb", ["", ""])
}

///|
test "focus-metavariable single, union, intersection, and fix" {
  // Single focus-metavariable narrows the reported range and autofix target.
  let (source, findings) = run(
    (
      #|patterns:
      #|  - pattern: send $DEST $SECRET
      #|  - focus-metavariable: $SECRET
      #|fix: redact $SECRET
    ),
    "let _ = send host pwd",
  )
  @debug.assert_eq(findings.map(f => source.text(f.start, f.end)), ["pwd"])
  let (fixed, count) = @lint.apply_fixes(source, findings)
  assert_eq(count, 1)
  assert_eq(@utf8.decode_lossy(fixed), "let _ = send host redact pwd")

  // Union list focus-metavariable highlights each listed metavariable.
  check(
    (
      #|patterns:
      #|  - pattern: pair $A $B
      #|  - focus-metavariable:
      #|      - $A
      #|      - $B
    ),
    "let _ = pair left right",
    ["left", "right"],
  )

  // Multiple focus-metavariable entries intersect their ranges.
  check(
    (
      #|patterns:
      #|  - pattern-inside: outer $OUTER
      #|  - focus-metavariable: $OUTER
      #|  - pattern: inner $INNER
      #|  - focus-metavariable: $INNER
    ),
    "let _ = outer (inner target); inner outside",
    ["target"],
  )

  // pattern-regex after focus-metavariable intersects with the focused span.
  check(
    (
      #|patterns:
      #|  - pattern: greet $MSG
      #|  - focus-metavariable: $MSG
      #|  - pattern-regex: "world"
    ),
    "let _ = greet \"hello world\"; greet \"hello there\"",
    ["world"],
  )
}

///|
test "metavariable-pattern same-language, generic regex, and cross-language" {
  // Same-language syntactic metavariable-pattern (including binding $INNER).
  let (source, findings) = run(
    (
      #|patterns:
      #|  - pattern: wrap $BODY
      #|  - metavariable-pattern:
      #|      metavariable: $BODY
      #|      pattern: danger $INNER
      #|  - focus-metavariable: $INNER
    ),
    "let _ = wrap (1 + danger target); wrap (safe other)",
  )
  @debug.assert_eq(findings.map(f => source.text(f.start, f.end)), ["target"])

  // Same-language negative-only metavariable-pattern.
  check(
    (
      #|patterns:
      #|  - pattern: run $ARG
      #|  - metavariable-pattern:
      #|      metavariable: $ARG
      #|      patterns:
      #|        - pattern-not: safe_arg
    ),
    "let _ = run safe_arg; run risky_arg",
    ["run risky_arg"],
  )

  // `language: generic` regex-only metavariable-pattern (including negative-only).
  check(
    (
      #|patterns:
      #|  - pattern: use_action $ACT
      #|  - metavariable-pattern:
      #|      metavariable: $ACT
      #|      language: generic
      #|      patterns:
      #|        - pattern-not-regex: "^actions/"
      #|        - pattern-not-regex: "@[0-9a-f]{40}$"
    ),
    "let _ = use_action \"actions/checkout@v4\"; use_action \"third/act@v1\"; use_action \"third/act@0123456789abcdef0123456789abcdef01234567\"",
    ["use_action \"third/act@v1\""],
  )

  // Cross-language metavariable-pattern: OCaml string parsed as JSON.
  let yaml =
    #|rules:
    #|  - id: embedded-json-tls
    #|    message: insecure TLS in embedded JSON
    #|    severity: ERROR
    #|    languages: [ocaml]
    #|    patterns:
    #|      - pattern: parse_cfg $RAW
    #|      - metavariable-pattern:
    #|          metavariable: $RAW
    #|          language: json
    #|          pattern: '"rejectUnauthorized": false'
  let file = @rules.load(yaml, [@ocaml.ocaml, @lint_json.json])
  @debug.assert_eq(file.errors, [])
  let grammar = @ocaml.ocaml.grammar_for_path("a.ml").unwrap()
  let code = "let _ = parse_cfg \"{\\\"rejectUnauthorized\\\": false}\"; parse_cfg \"{\\\"rejectUnauthorized\\\": true}\""
  let tree = @lint.SyntaxTree::parse(@ocaml.ocaml, grammar, @utf8.encode(code)).unwrap()
  let report = @lint.check_file(tree, file.rules)
  @debug.assert_eq(report.findings.map(f => tree.source.text(f.start, f.end)), [
    "parse_cfg \"{\\\"rejectUnauthorized\\\": false}\"",
  ])
}

///|
test "deep expression operator <... ...>" {
  // Basic deep sub-expression matching.
  check(
    "pattern: if <... check $X ...> then $Y",
    "let _ = if a && (b || check secret) then 1 else 2; if plain then 3 else 4",
    ["if a && (b || check secret) then 1 else 2"],
  )
  // Metavariable unification + backtracking across multiple sub-expressions.
  check(
    "pattern: pair <... get $X ...> $X",
    "let _ = pair (get a + get b) b; pair (get a + get b) c",
    ["pair (get a + get b) b"],
  )
  // Nested <... <... ...> ...>.
  check(
    "pattern: outer <... mid <... leaf $X ...> ...>",
    "let _ = outer (1 + mid (2 + leaf 9)); outer (1 + mid (2 + other 9))",
    ["outer (1 + mid (2 + leaf 9))"],
  )
  // Rust reqwest-style combined `<... ...>` + `metavariable-pattern`.
  let yaml =
    #|rules:
    #|  - id: rust-deep-header
    #|    message: mark $FROM_FUNC header sensitive
    #|    severity: WARNING
    #|    languages: [rust]
    #|    patterns:
    #|      - pattern: let $V = <... HeaderValue::$FROM_FUNC(...) ...>;
    #|      - metavariable-pattern:
    #|          metavariable: $FROM_FUNC
    #|          pattern-either:
    #|            - pattern: from_static
    #|            - pattern: from_str
  let file = @rules.load(yaml, [@rust.rust])
  @debug.assert_eq(file.errors, [])
  let grammar = @rust.rust.grammar_for_path("a.rs").unwrap()
  let code =
    #|fn f() {
    #|    let a = HeaderValue::from_str("tok").unwrap();
    #|    let b = HeaderValue::from_u32(1);
    #|}
  let tree = @lint.SyntaxTree::parse(@rust.rust, grammar, @utf8.encode(code)).unwrap()
  let report = @lint.check_file(tree, file.rules)
  @debug.assert_eq(
    report.findings.map(f => (f.message, tree.source.text(f.start, f.end))),
    [
      (
        "mark from_str header sensitive", "let a = HeaderValue::from_str(\"tok\").unwrap();",
      ),
    ],
  )
}

///|
test "errors for new operators" {
  inspect(
    errors(one_rule("pattern-not-regex: foo")),
    content="6:5 [r] `pattern-not-regex` is only allowed under `patterns`",
  )
  inspect(
    errors(one_rule("focus-metavariable: $X")),
    content="6:5 [r] `focus-metavariable` is only allowed under `patterns`",
  )
  inspect(
    errors(one_rule("patterns:\n  - pattern: f $X\n  - focus-metavariable: $Y")),
    content="8:9 [r] `focus-metavariable` is about `$Y`, which no pattern next to it binds",
  )
  inspect(
    errors(
      one_rule(
        "patterns:\n  - pattern: f $X\n  - metavariable-pattern:\n      metavariable: $X\n      language: generic\n      pattern: g $Y",
      ),
    ),
    content="11:11 [r] `language: generic` only supports `pattern-regex` and `pattern-not-regex`",
  )
  inspect(
    errors(one_rule("pattern: f <... g $X")),
    content="6:14 [r] invalid pattern: unclosed deep expression operator `<... ...>`, in `f <... g $X`",
  )
  inspect(
    errors(one_rule("pattern: f <... ...>")),
    content="6:14 [r] invalid pattern: empty deep expression operator `<... ...>`, in `f <... ...>`",
  )
  // Named capture groups in pattern-regex are explicitly rejected.
  inspect(
    errors(one_rule("pattern-regex: \"(?P<ID>[0-9]+)\"")),
    content="6:20 [r] named capture groups in `pattern-regex` are not supported",
  )
  inspect(
    errors(one_rule("pattern-regex: \"(?<ID>[0-9]+)\"")),
    content="6:20 [r] named capture groups in `pattern-regex` are not supported",
  )
  // Non-UTF-8 byte-splitting regexes are rejected in UTF-8 mode.
  assert_true(
    errors(one_rule("pattern-regex: \"(?-u:\\\\xA9)\"")).contains(
      "invalid or unsupported regular expression",
    ),
  )
  // Cyclic metavariable-pattern dependency is rejected.
  inspect(
    errors(
      one_rule(
        (
          #|patterns:
          #|  - pattern: f $X
          #|  - metavariable-pattern:
          #|      metavariable: $A
          #|      pattern: g $B
          #|  - metavariable-pattern:
          #|      metavariable: $B
          #|      pattern: h $A
        ),
      ),
    ),
    content="8:9 [r] cyclic `metavariable-pattern` dependency involving `$A`",
  )
}

///|
test "regressions: unescaped offsets, scoping, regex ordering, deep items and budget" {
  // 1. Unescaped embedded JSON capture + focus-metavariable + autofix keeps exact source offsets.
  let json_fix_yaml =
    #|rules:
    #|  - id: fix-embedded-json
    #|    message: set rejectUnauthorized to true
    #|    severity: ERROR
    #|    languages: [ocaml]
    #|    patterns:
    #|      - pattern: parse_cfg $RAW
    #|      - metavariable-pattern:
    #|          metavariable: $RAW
    #|          language: json
    #|          pattern: '"rejectUnauthorized": $VAL'
    #|      - metavariable-pattern:
    #|          metavariable: $VAL
    #|          language: generic
    #|          pattern-regex: "^false$"
    #|      - focus-metavariable: $VAL
    #|    fix: "true"
  let file = @rules.load(json_fix_yaml, [@ocaml.ocaml], embedded_languages=[
    @lint_json.json,
  ])
  @debug.assert_eq(file.errors, [])
  let ocaml_grammar = @ocaml.ocaml.grammar_for_path("a.ml").unwrap()
  let code = "let _ = parse_cfg \"{\\\"rejectUnauthorized\\\": false}\""
  let tree = @lint.SyntaxTree::parse(
    @ocaml.ocaml,
    ocaml_grammar,
    @utf8.encode(code),
  ).unwrap()
  let report = @lint.check_file(tree, file.rules)
  @debug.assert_eq(report.findings.map(f => tree.source.text(f.start, f.end)), [
    "false",
  ])
  let (fixed, count) = @lint.apply_fixes(tree.source, report.findings)
  assert_eq(count, 1)
  assert_eq(
    @utf8.decode_lossy(fixed),
    "let _ = parse_cfg \"{\\\"rejectUnauthorized\\\": true}\"",
  )

  // 2. Escaped JSON captured via string metavariable `parse_cfg "$RAW"` (Content binding).
  let content_json_yaml =
    #|rules:
    #|  - id: embedded-json-content
    #|    message: insecure TLS
    #|    severity: ERROR
    #|    languages: [ocaml]
    #|    patterns:
    #|      - pattern: parse_cfg "$RAW"
    #|      - metavariable-pattern:
    #|          metavariable: $RAW
    #|          language: json
    #|          pattern: '"rejectUnauthorized": false'
  let content_file = @rules.load(content_json_yaml, [@ocaml.ocaml], embedded_languages=[
    @lint_json.json,
  ])
  @debug.assert_eq(content_file.errors, [])
  let content_report = @lint.check_file(tree, content_file.rules)
  @debug.assert_eq(
    content_report.findings.map(f => tree.source.text(f.start, f.end)),
    ["parse_cfg \"{\\\"rejectUnauthorized\\\": false}\""],
  )

  // 3. pattern-regex combined with pattern-inside and pattern-not excludes matching ranges.
  check(
    (
      #|patterns:
      #|  - pattern-inside: f $_
      #|  - pattern-regex: "bad"
      #|  - pattern-not: bad
    ),
    "let _ = f bad; f \"bad\"",
    ["bad"],
  )

  // 4. Same-language metavariable-pattern evaluates pattern-inside strictly inside binding scope.
  check(
    (
      #|patterns:
      #|  - pattern: wrap $BODY
      #|  - metavariable-pattern:
      #|      metavariable: $BODY
      #|      patterns:
      #|        - pattern-inside: wrap $_
      #|        - pattern: danger $X
    ),
    "let _ = wrap (danger a); wrap (wrap (danger b))",
    ["wrap (wrap (danger b))"],
  )

  // 5. Explicit trailing newline in pattern-regex is preserved (does not become empty regex).
  check("pattern-regex: \"\\n\"", "a\nb", ["\n"])

  // 6. Out-of-order sibling metavariable-pattern dependencies resolve topologically.
  check(
    (
      #|patterns:
      #|  - pattern: outer $A
      #|  - metavariable-pattern:
      #|      metavariable: $B
      #|      pattern: target
      #|  - metavariable-pattern:
      #|      metavariable: $A
      #|      pattern: inner $B
    ),
    "let _ = outer (inner target); outer (inner other)",
    ["outer (inner target)"],
  )

  // 7. JSON deep expression followed by trailing item ellipsis compiles and matches.
  let json_deep_yaml =
    #|rules:
    #|  - id: json-deep-item
    #|    message: found true
    #|    severity: WARNING
    #|    languages: [json]
    #|    pattern: '{"values": <... true ...>, ...}'
  let json_deep_file = @rules.load(json_deep_yaml, [@lint_json.json])
  @debug.assert_eq(json_deep_file.errors, [])
  let json_grammar = @lint_json.json.grammar_for_path("a.json").unwrap()
  let json_code = "{\"values\": [1, [true]], \"extra\": 2}"
  let json_tree = @lint.SyntaxTree::parse(
    @lint_json.json,
    json_grammar,
    @utf8.encode(json_code),
  ).unwrap()
  let json_report = @lint.check_file(json_tree, json_deep_file.rules)
  @debug.assert_eq(
    json_report.findings.map(f => json_tree.source.text(f.start, f.end)),
    [json_code],
  )

  // 8. Combined node budget across multiple <... ...> subpatterns is enforced.
  let big_inner = Array::make(80, "x").join(" + ")
  let big_deep = Array::make(8, "<... \{big_inner} ...>").join(" + ")
  let budget_err = errors(one_rule("pattern: \"\{big_deep}\""))
  assert_true(budget_err.contains("the pattern is too large"))

  // 9. Extended-mode named regex capture `(?x)( ?P<A>exit)` is rejected.
  inspect(
    errors(one_rule("pattern-regex: \"(?x)( ?P<A>exit)\"")),
    content="6:20 [r] named capture groups in `pattern-regex` are not supported",
  )

  // 10. First focus-metavariable intersects with existing match range (never expands),
  // and direct pattern-regex matches pattern-either([pattern-regex]).
  check(
    (
      #|patterns:
      #|  - pattern: prerr_endline $MSG
      #|  - pattern-either:
      #|      - pattern-regex: "chec"
      #|  - focus-metavariable: $MSG
    ),
    "let _ = prerr_endline \"échec\"",
    ["chec"],
  )
  check(
    (
      #|patterns:
      #|  - pattern: exit $N
      #|  - pattern-regex: "exit"
      #|  - focus-metavariable: $N
    ),
    "let _ = exit 2",
    [],
  )
  check(
    (
      #|patterns:
      #|  - pattern: exit $N
      #|  - pattern-either:
      #|      - pattern-regex: "exit"
      #|  - focus-metavariable: $N
    ),
    "let _ = exit 2",
    [],
  )

  // 11. pattern-not-regex runs BEFORE focus-metavariable narrows the range.
  check(
    (
      #|patterns:
      #|  - pattern: exit $N
      #|  - pattern-not-regex: "^exit 0$"
      #|  - focus-metavariable: $N
    ),
    "let _ = exit 0; exit 1; exit 2",
    ["1", "2"],
  )

  // 12. Outer bindings are preserved when evaluating nested exclusions in metavariable-pattern.
  check(
    (
      #|patterns:
      #|  - pattern: let $F () = $BODY
      #|  - metavariable-pattern:
      #|      metavariable: $BODY
      #|      patterns:
      #|        - pattern: exit $_
      #|        - pattern-not: $F $_
    ),
    "let succeed () = exit 0\nlet exit () = exit 0\n",
    ["let succeed () = exit 0"],
  )

  // 13. Order-independent metavariable-pattern across pattern-either alternative bindings.
  let either_order_a =
    #|patterns:
    #|  - pattern-either:
    #|      - pattern: let $F () = $BODY
    #|      - pattern: let $F $ARG = $BODY
    #|  - metavariable-pattern:
    #|      metavariable: $ARG
    #|      pattern: "0"
    #|  - metavariable-pattern:
    #|      metavariable: $BODY
    #|      pattern: exit $ARG
  let either_order_b =
    #|patterns:
    #|  - pattern-either:
    #|      - pattern: let $F () = $BODY
    #|      - pattern: let $F $ARG = $BODY
    #|  - metavariable-pattern:
    #|      metavariable: $BODY
    #|      pattern: exit $ARG
    #|  - metavariable-pattern:
    #|      metavariable: $ARG
    #|      pattern: "0"
  let either_code = "let a () = exit 0\nlet b () = exit 1\n"
  check(either_order_a, either_code, ["let a () = exit 0"])
  check(either_order_b, either_code, ["let a () = exit 0"])

  // 14. Ordinary quoted strings are decoded before raw parse (comment + `\n` + code).
  let mbt_embedded_yaml =
    #|rules:
    #|  - id: mbt-embedded
    #|    message: found $V
    #|    severity: WARNING
    #|    languages: [moonbit]
    #|    patterns:
    #|      - pattern: tokens("moonbit", $RAW)
    #|      - metavariable-pattern:
    #|          metavariable: $RAW
    #|          language: moonbit
    #|          pattern: let x = $V
  let mbt_file = @rules.load(mbt_embedded_yaml, [@moonbit.moonbit])
  @debug.assert_eq(mbt_file.errors, [])
  let mbt_grammar = @moonbit.moonbit.grammar_for_path("a.mbt").unwrap()
  let mbt_code = "fn f() { let _ = tokens(\"moonbit\", \"// comment\\nlet x = \\\"ok\\\"\\nfn g() { 1 }\") }"
  let mbt_tree = @lint.SyntaxTree::parse(
    @moonbit.moonbit,
    mbt_grammar,
    @utf8.encode(mbt_code),
  ).unwrap()
  let mbt_report = @lint.check_file(mbt_tree, mbt_file.rules)
  @debug.assert_eq(mbt_report.findings.map(f => f.message), ["found \\\"ok\\\""])

  // 15. Embedded string captures retain unquoted content for sibling generic regex.
  let embedded_content_yaml =
    #|rules:
    #|  - id: json-effect-allow
    #|    message: allow effect
    #|    severity: ERROR
    #|    languages: [ocaml]
    #|    patterns:
    #|      - pattern: parse_cfg $RAW
    #|      - metavariable-pattern:
    #|          metavariable: $RAW
    #|          language: json
    #|          pattern: '"Effect": $V'
    #|      - metavariable-pattern:
    #|          metavariable: $V
    #|          language: generic
    #|          pattern-regex: "^Allow$"
  let ec_file = @rules.load(embedded_content_yaml, [@ocaml.ocaml], embedded_languages=[
    @lint_json.json,
  ])
  @debug.assert_eq(ec_file.errors, [])
  let ec_code = "let _ = parse_cfg \"{\\\"Effect\\\": \\\"Allow\\\"}\"; parse_cfg \"{\\\"Effect\\\": \\\"Deny\\\"}\""
  let ec_tree = @lint.SyntaxTree::parse(
    @ocaml.ocaml,
    ocaml_grammar,
    @utf8.encode(ec_code),
  ).unwrap()
  let ec_report = @lint.check_file(ec_tree, ec_file.rules)
  @debug.assert_eq(
    ec_report.findings.map(f => ec_tree.source.text(f.start, f.end)),
    ["parse_cfg \"{\\\"Effect\\\": \\\"Allow\\\"}\""],
  )

  // 16. Language alias `tsx` selects the TSX grammar when reparsing embedded strings.
  let tsx_yaml =
    #|rules:
    #|  - id: embedded-tsx
    #|    message: jsx $V
    #|    severity: ERROR
    #|    languages: [moonbit]
    #|    patterns:
    #|      - pattern: check($RAW)
    #|      - metavariable-pattern:
    #|          metavariable: $RAW
    #|          language: tsx
    #|          pattern: "<div dangerouslySetInnerHTML={{ __html: $V }} />"
  let tsx_file = @rules.load(tsx_yaml, [@moonbit.moonbit], embedded_languages=[
    @typescript.typescript,
  ])
  @debug.assert_eq(tsx_file.errors, [])
  let tsx_code = "fn f() { check(\"const View = ({ html }: { html: string }) => <div dangerouslySetInnerHTML={{ __html: html }} />;\") }"
  let tsx_tree = @lint.SyntaxTree::parse(
    @moonbit.moonbit,
    mbt_grammar,
    @utf8.encode(tsx_code),
  ).unwrap()
  let tsx_report = @lint.check_file(tsx_tree, tsx_file.rules)
  @debug.assert_eq(tsx_report.findings.map(f => f.message), ["jsx html"])

  // 17. Deep sequence traversal and overlapping reparses are charged to Budget.
  let deep_seq_file = load(one_rule("pattern: <... $A; $B ...>"))
  @debug.assert_eq(deep_seq_file.errors, [])
  let long_expr = "let x = " + Array::make(120, "1").join(" + ")
  let long_tree = @lint.SyntaxTree::parse(
    @ocaml.ocaml,
    ocaml_grammar,
    @utf8.encode(long_expr),
  ).unwrap()
  let bounded_report = @lint.check_file(
    long_tree,
    deep_seq_file.rules,
    max_steps=50,
  )
  assert_eq(bounded_report.abandoned.length(), 1)

  let reparse_yaml =
    #|rules:
    #|  - id: reparse-budget
    #|    message: m
    #|    severity: INFO
    #|    languages: [ocaml]
    #|    patterns:
    #|      - pattern: f $X
    #|      - metavariable-pattern:
    #|          metavariable: $X
    #|          language: json
    #|          pattern: "true"
  let reparse_file = @rules.load(reparse_yaml, [@ocaml.ocaml], embedded_languages=[
    @lint_json.json,
  ])
  @debug.assert_eq(reparse_file.errors, [])
  let mut nested = "0"
  for _ in 0..<40 {
    nested = "f (\{nested})"
  }
  let nested_tree = @lint.SyntaxTree::parse(
    @ocaml.ocaml,
    ocaml_grammar,
    @utf8.encode("let _ = " + nested),
  ).unwrap()
  let reparse_report = @lint.check_file(
    nested_tree,
    reparse_file.rules,
    max_steps=100,
  )
  assert_eq(reparse_report.abandoned.length(), 1)

  // 18. Nested embedded parses compose offset maps accurately for focus & autofix.
  let nested_json_yaml =
    #|rules:
    #|  - id: nested-embedded-json
    #|    message: fix nested flag
    #|    severity: ERROR
    #|    languages: [ocaml]
    #|    patterns:
    #|      - pattern: parse_cfg $RAW
    #|      - metavariable-pattern:
    #|          metavariable: $RAW
    #|          language: json
    #|          pattern: '"config": $CFG'
    #|      - metavariable-pattern:
    #|          metavariable: $CFG
    #|          language: json
    #|          pattern: '"flag": $V'
    #|      - focus-metavariable: $V
    #|    fix: "true"
  let nested_json_file = @rules.load(nested_json_yaml, [@ocaml.ocaml], embedded_languages=[
    @lint_json.json,
  ])
  @debug.assert_eq(nested_json_file.errors, [])
  let nested_json_code = "let _ = parse_cfg \"{\\\"config\\\": \\\"{\\\\\\\"flag\\\\\\\":false}\\\"}\""
  let nested_json_tree = @lint.SyntaxTree::parse(
    @ocaml.ocaml,
    ocaml_grammar,
    @utf8.encode(nested_json_code),
  ).unwrap()
  let nested_json_report = @lint.check_file(
    nested_json_tree,
    nested_json_file.rules,
  )
  @debug.assert_eq(
    nested_json_report.findings.map(f => {
      nested_json_tree.source.text(f.start, f.end)
    }),
    ["false"],
  )
  let (nested_fixed, nested_count) = @lint.apply_fixes(
    nested_json_tree.source,
    nested_json_report.findings,
  )
  assert_eq(nested_count, 1)
  assert_eq(
    @utf8.decode_lossy(nested_fixed),
    "let _ = parse_cfg \"{\\\"config\\\": \\\"{\\\\\\\"flag\\\\\\\":true}\\\"}\"",
  )

  // 19. Outer capture location is preserved when nested metavariable-pattern unifies $X.
  let (outer_loc_src, outer_loc_findings) = run(
    (
      #|patterns:
      #|  - pattern: f $X $Y
      #|  - metavariable-pattern:
      #|      metavariable: $Y
      #|      pattern: g $X
      #|  - focus-metavariable: $X
      #|fix: b
    ),
    "let _ = f a (g a)",
  )
  let (outer_fixed, outer_count) = @lint.apply_fixes(
    outer_loc_src, outer_loc_findings,
  )
  assert_eq(outer_count, 1)
  assert_eq(@utf8.decode_lossy(outer_fixed), "let _ = f b (g a)")

  // 20. Shared exclusion bindings across sibling metavariable-patterns are order-independent.
  let excl_order_a =
    #|patterns:
    #|  - pattern: pair $A $B
    #|  - metavariable-pattern:
    #|      metavariable: $B
    #|      patterns:
    #|        - pattern-not: h $X
    #|  - metavariable-pattern:
    #|      metavariable: $A
    #|      pattern: g $X
  let excl_order_b =
    #|patterns:
    #|  - pattern: pair $A $B
    #|  - metavariable-pattern:
    #|      metavariable: $A
    #|      pattern: g $X
    #|  - metavariable-pattern:
    #|      metavariable: $B
    #|      patterns:
    #|        - pattern-not: h $X
  let excl_code = "let _ = pair (g a) (h b); pair (g a) (h a)"
  check(excl_order_a, excl_code, ["pair (g a) (h b)"])
  check(excl_order_b, excl_code, ["pair (g a) (h b)"])

  // 21. Mixed metavariable-pattern keeps unquoted regex scope consistent with regex-only.
  check(
    (
      #|patterns:
      #|  - pattern: f $X
      #|  - metavariable-pattern:
      #|      metavariable: $X
      #|      pattern-either:
      #|        - pattern-regex: "^bad$"
      #|        - pattern: other
    ),
    "let _ = f \"bad\"; f \"good\"",
    ["f \"bad\""],
  )

  // 22. YAML single-quoted strings do NOT interpret `\n` escapes when reparsed as JS.
  let yaml_sq_rules =
    #|rules:
    #|  - id: yaml-sq-js
    #|    message: danger
    #|    severity: ERROR
    #|    languages: [yaml]
    #|    patterns:
    #|      - pattern: 'script: "$RAW"'
    #|      - metavariable-pattern:
    #|          metavariable: $RAW
    #|          language: javascript
    #|          pattern: danger()
  let yaml_sq_file = @rules.load(yaml_sq_rules, [@lint_yaml.yaml], embedded_languages=[
    @javascript.javascript,
  ])
  @debug.assert_eq(yaml_sq_file.errors, [])
  let yaml_grammar = @lint_yaml.yaml.grammar_for_path("a.yaml").unwrap()
  let yaml_sq_tree = @lint.SyntaxTree::parse(
    @lint_yaml.yaml,
    yaml_grammar,
    @utf8.encode("script: '// ignored\\ndanger()'"),
  ).unwrap()
  let yaml_sq_report = @lint.check_file(yaml_sq_tree, yaml_sq_file.rules)
  assert_eq(yaml_sq_report.findings.length(), 0)

  // 23. Embedded syntax errors suppress unsafe autofixes touching the error.
  let broken_json_yaml =
    #|rules:
    #|  - id: broken-embedded-json
    #|    message: fix flag
    #|    severity: ERROR
    #|    languages: [ocaml]
    #|    patterns:
    #|      - pattern: parse_cfg $RAW
    #|      - metavariable-pattern:
    #|          metavariable: $RAW
    #|          language: json
    #|          pattern: '"flag": $V'
    #|      - focus-metavariable: $V
    #|    fix: "true"
  let broken_json_file = @rules.load(broken_json_yaml, [@ocaml.ocaml], embedded_languages=[
    @lint_json.json,
  ])
  @debug.assert_eq(broken_json_file.errors, [])
  let broken_json_tree = @lint.SyntaxTree::parse(
    @ocaml.ocaml,
    ocaml_grammar,
    @utf8.encode("let _ = parse_cfg \"{\\\"flag\\\":false\""),
  ).unwrap()
  let broken_json_report = @lint.check_file(
    broken_json_tree,
    broken_json_file.rules,
  )
  assert_eq(broken_json_report.findings.length(), 1)
  assert_eq(broken_json_report.findings[0].fix, None)

  // 24. Explicit same-language `language: ocaml` preserves structural numeric equality.
  check(
    (
      #|patterns:
      #|  - pattern: f $X $Y
      #|  - metavariable-pattern:
      #|      metavariable: $Y
      #|      language: ocaml
      #|      pattern: g $X
    ),
    "let _ = f 16 (g 0x10)",
    ["f 16 (g 0x10)"],
  )

  // 25. Pathological quadratic regex `.*Z|.` is bounded by rule step budget.
  let quad_file = load(one_rule("pattern-regex: \".*Z|.\""))
  @debug.assert_eq(quad_file.errors, [])
  let quad_src = "let x = \"" + Array::make(300, "a").join("") + "\""
  let quad_tree = @lint.SyntaxTree::parse(
    @ocaml.ocaml,
    ocaml_grammar,
    @utf8.encode(quad_src),
  ).unwrap()
  let quad_report = @lint.check_file(quad_tree, quad_file.rules, max_steps=1000)
  assert_eq(quad_report.abandoned.length(), 1)

  // 26. Zero-count named capture `(?P<X>abc){0}let` is rejected before HIR simplification.
  inspect(
    errors(one_rule("pattern-regex: \"(?P<X>abc){0}let\"")),
    content="6:20 [r] named capture groups in `pattern-regex` are not supported",
  )

  // 27. Nested shared metavariable in reparsed metavariable-pattern keeps valid
  // local offsets during sub-evaluation and restores outer capture location.
  let (nested_shared_src, nested_shared_findings) = run(
    (
      #|patterns:
      #|  - pattern: f $X $Y
      #|  - metavariable-pattern:
      #|      metavariable: $Y
      #|      language: ocaml
      #|      patterns:
      #|        - pattern: g $X
      #|        - metavariable-pattern:
      #|            metavariable: $X
      #|            pattern: $Z
      #|  - focus-metavariable: $X
      #|fix: b
    ),
    "let _ = f a \"g a\"",
  )
  let (nested_shared_fixed, nested_shared_count) = @lint.apply_fixes(
    nested_shared_src, nested_shared_findings,
  )
  assert_eq(nested_shared_count, 1)
  assert_eq(@utf8.decode_lossy(nested_shared_fixed), "let _ = f b \"g a\"")

  // 28. Cyclic exclusion dependencies across sibling metavariable-patterns are rejected
  // cleanly regardless of condition order.
  let cyclic_excl_a = one_rule(
    (
      #|patterns:
      #|  - pattern: pair $A $B
      #|  - metavariable-pattern:
      #|      metavariable: $A
      #|      patterns:
      #|        - pattern: g $X $_
      #|        - pattern-not: g first $Y
      #|  - metavariable-pattern:
      #|      metavariable: $B
      #|      patterns:
      #|        - pattern: h $Y $_
      #|        - pattern-not: h second $X
    ),
  )
  let cyclic_excl_b = one_rule(
    (
      #|patterns:
      #|  - pattern: pair $A $B
      #|  - metavariable-pattern:
      #|      metavariable: $B
      #|      patterns:
      #|        - pattern: h $Y $_
      #|        - pattern-not: h second $X
      #|  - metavariable-pattern:
      #|      metavariable: $A
      #|      patterns:
      #|        - pattern: g $X $_
      #|        - pattern-not: g first $Y
    ),
  )
  assert_true(
    errors(cyclic_excl_a).contains("cyclic `metavariable-pattern` dependency"),
  )
  assert_true(
    errors(cyclic_excl_b).contains("cyclic `metavariable-pattern` dependency"),
  )

  // 29. Nested JSON with string-content capture `"config": "$CFG"` preserves escape
  // metadata and host offsets.
  let nested_json_content_yaml =
    #|rules:
    #|  - id: nested-embedded-json-content
    #|    message: fix nested flag
    #|    severity: ERROR
    #|    languages: [ocaml]
    #|    patterns:
    #|      - pattern: parse_cfg $RAW
    #|      - metavariable-pattern:
    #|          metavariable: $RAW
    #|          language: json
    #|          pattern: '"config": "$CFG"'
    #|      - metavariable-pattern:
    #|          metavariable: $CFG
    #|          language: json
    #|          pattern: '"flag": $V'
    #|      - focus-metavariable: $V
    #|    fix: "true"
  let nested_jc_file = @rules.load(nested_json_content_yaml, [@ocaml.ocaml], embedded_languages=[
    @lint_json.json,
  ])
  @debug.assert_eq(nested_jc_file.errors, [])
  let nested_jc_report = @lint.check_file(
    nested_json_tree,
    nested_jc_file.rules,
  )
  let (nested_jc_fixed, nested_jc_count) = @lint.apply_fixes(
    nested_json_tree.source,
    nested_jc_report.findings,
  )
  assert_eq(nested_jc_count, 1)
  assert_eq(
    @utf8.decode_lossy(nested_jc_fixed),
    "let _ = parse_cfg \"{\\\"config\\\": \\\"{\\\\\\\"flag\\\\\\\":true}\\\"}\"",
  )

  // 30. Rust raw string `r#"..."#` captured via `"$RAW"` does NOT decode `\n`,
  // while JavaScript template literal `` `...` `` DOES decode `\n`.
  let rust_raw_rules =
    #|rules:
    #|  - id: rust-raw-js
    #|    message: danger
    #|    severity: ERROR
    #|    languages: [rust]
    #|    patterns:
    #|      - pattern: f("$RAW")
    #|      - metavariable-pattern:
    #|          metavariable: $RAW
    #|          language: javascript
    #|          pattern: danger()
  let rust_raw_file = @rules.load(rust_raw_rules, [@rust.rust], embedded_languages=[
    @javascript.javascript,
  ])
  @debug.assert_eq(rust_raw_file.errors, [])
  let rust_grammar = @rust.rust.grammar_for_path("a.rs").unwrap()
  let rust_raw_tree = @lint.SyntaxTree::parse(
    @rust.rust,
    rust_grammar,
    @utf8.encode("fn main() { f(r#\"// comment\\ndanger()\"#); }"),
  ).unwrap()
  let rust_raw_report = @lint.check_file(rust_raw_tree, rust_raw_file.rules)
  assert_eq(rust_raw_report.findings.length(), 0)

  let js_tpl_rules =
    #|rules:
    #|  - id: js-tpl-js
    #|    message: danger
    #|    severity: ERROR
    #|    languages: [javascript]
    #|    patterns:
    #|      - pattern: f($RAW)
    #|      - metavariable-pattern:
    #|          metavariable: $RAW
    #|          language: javascript
    #|          pattern: danger()
  let js_tpl_file = @rules.load(js_tpl_rules, [@javascript.javascript])
  @debug.assert_eq(js_tpl_file.errors, [])
  let js_grammar = @javascript.javascript.grammar_for_path("a.js").unwrap()
  let js_tpl_tree = @lint.SyntaxTree::parse(
    @javascript.javascript,
    js_grammar,
    @utf8.encode("f(`// comment\\ndanger()`);"),
  ).unwrap()
  let js_tpl_report = @lint.check_file(js_tpl_tree, js_tpl_file.rules)
  assert_eq(js_tpl_report.findings.length(), 1)

  // 31. pattern-not-regex charges rule evaluation budget.
  let neg_rx_file = load(
    one_rule(
      (
        #|patterns:
        #|  - pattern: f $X
        #|  - pattern-not-regex: ".*Z"
      ),
    ),
  )
  @debug.assert_eq(neg_rx_file.errors, [])
  let neg_rx_report = @lint.check_file(
    nested_tree,
    neg_rx_file.rules,
    max_steps=500,
  )
  assert_eq(neg_rx_report.abandoned.length(), 1)

  // 32. Multiline deep-pattern error offset includes trimmed leading whitespace.
  let deep_diag = errors(
    one_rule(
      (
        #|pattern: |
        #|  f <...
        #|    a + $bad
        #|  ...>
      ),
    ),
  )
  assert_true(deep_diag.contains("8:"))
  assert_true(deep_diag.contains("a + $bad"))

  // 33. Epsilon-heavy regex `(?:^a|){1000}Z` charges epsilon transitions to budget.
  let eps_file = load(one_rule("pattern-regex: \"(?:^a|){1000}Z\""))
  @debug.assert_eq(eps_file.errors, [])
  let eps_report = @lint.check_file(long_tree, eps_file.rules, max_steps=10000)
  assert_eq(eps_report.abandoned.length(), 1)

  // 34. Local captures are preserved while evaluating nested focus-metavariable.
  check(
    (
      #|patterns:
      #|  - pattern: let $F $X = $BODY
      #|  - metavariable-pattern:
      #|      metavariable: $BODY
      #|      patterns:
      #|        - pattern: $X = true
      #|        - focus-metavariable: $X
    ),
    "let d x = if (x = true) then 1 else 2",
    ["let d x = if (x = true) then 1 else 2"],
  )

  // 35. Nested embedded focus compares ranges in the same embedded coordinate system.
  let nested_focus_yaml =
    #|rules:
    #|  - id: nested-embedded-focus
    #|    message: found $VAL
    #|    severity: ERROR
    #|    languages: [javascript]
    #|    patterns:
    #|      - pattern: eval($RAW)
    #|      - metavariable-pattern:
    #|          metavariable: $RAW
    #|          language: javascript
    #|          patterns:
    #|            - pattern: $A + $B
    #|            - metavariable-pattern:
    #|                metavariable: $A
    #|                language: json
    #|                pattern: $VAL
    #|            - focus-metavariable: $VAL
  let nf_file = @rules.load(nested_focus_yaml, [@javascript.javascript], embedded_languages=[
    @lint_json.json,
  ])
  @debug.assert_eq(nf_file.errors, [])
  let nf_tree = @lint.SyntaxTree::parse(
    @javascript.javascript,
    js_grammar,
    @utf8.encode("const pad = 12345; eval(\"2 + 2\");"),
  ).unwrap()
  let nf_report = @lint.check_file(nf_tree, nf_file.rules)
  assert_eq(nf_report.findings.length(), 1)

  // 36. Conditional bindings in pattern-either do NOT hide exclusion dependencies.
  let cond_excl_a =
    #|patterns:
    #|  - pattern: let d x = $BODY
    #|  - metavariable-pattern:
    #|      metavariable: $BODY
    #|      pattern-either:
    #|        - patterns:
    #|            - pattern: x = true
    #|            - pattern-not: $X = true
    #|        - pattern: foo $X
    #|  - metavariable-pattern:
    #|      metavariable: $BODY
    #|      pattern: $X = x
  let cond_excl_b =
    #|patterns:
    #|  - pattern: let d x = $BODY
    #|  - metavariable-pattern:
    #|      metavariable: $BODY
    #|      pattern: $X = x
    #|  - metavariable-pattern:
    #|      metavariable: $BODY
    #|      pattern-either:
    #|        - patterns:
    #|            - pattern: x = true
    #|            - pattern-not: $X = true
    #|        - pattern: foo $X
  let cond_excl_code = "let d x = if (x = true) then 1 else if true = x then 2 else 3"
  check(cond_excl_a, cond_excl_code, [cond_excl_code])
  check(cond_excl_b, cond_excl_code, [cond_excl_code])

  // 37. Rejected embedded branch with syntax errors does NOT suppress valid branch's fix.
  let either_err_yaml =
    #|rules:
    #|  - id: either-embedded-error
    #|    message: fix print
    #|    severity: WARNING
    #|    languages: [ocaml]
    #|    pattern-either:
    #|      - pattern: print_endline $X
    #|      - patterns:
    #|          - pattern: print_endline $X
    #|          - metavariable-pattern:
    #|              metavariable: $X
    #|              language: json
    #|              pattern-regex: "none"
    #|          - metavariable-regex:
    #|              metavariable: $X
    #|              regex: "^never$"
    #|    fix: ignore $X
  let ee_file = @rules.load(either_err_yaml, [@ocaml.ocaml], embedded_languages=[
    @lint_json.json,
  ])
  @debug.assert_eq(ee_file.errors, [])
  let ee_tree = @lint.SyntaxTree::parse(
    @ocaml.ocaml,
    ocaml_grammar,
    @utf8.encode("let _ = print_endline \"none\""),
  ).unwrap()
  let ee_report = @lint.check_file(ee_tree, ee_file.rules)
  assert_eq(ee_report.findings.length(), 1)
  assert_eq(ee_report.findings[0].fix, Some("ignore \"none\""))

  // 38. Reparsing an outer-seeded metavariable inside a shorter embedded slice
  // keeps exact host coordinates without panicking.
  let (seed_reparse_src, seed_reparse_findings) = run(
    (
      #|patterns:
      #|  - pattern: f $X $S
      #|  - metavariable-pattern:
      #|      metavariable: $S
      #|      language: ocaml
      #|      patterns:
      #|        - pattern-either:
      #|            - pattern: z
      #|            - pattern: q $X
      #|        - metavariable-pattern:
      #|            metavariable: $X
      #|            pattern: g $A
      #|  - focus-metavariable: $A
      #|fix: fixed
    ),
    "let _ = f (g verylong) \"z\"",
  )
  @debug.assert_eq(
    seed_reparse_findings.map(f => seed_reparse_src.text(f.start, f.end)),
    ["verylong"],
  )
  let (seed_fixed, seed_count) = @lint.apply_fixes(
    seed_reparse_src, seed_reparse_findings,
  )
  assert_eq(seed_count, 1)
  assert_eq(@utf8.decode_lossy(seed_fixed), "let _ = f (g fixed) \"z\"")
}

///|
test "fix-regex with literal, capture groups, count, and validation errors" {
  // Basic literal replacement.
  let (s1, f1) = run(
    (
      #|pattern: f $X
      #|fix-regex:
      #|  regex: "bad"
      #|  replacement: "good"
    ),
    "let _ = f \"bad_bad\"",
  )
  assert_eq(f1.map(f => f.fix), [Some("f \"good_good\"")])
  let (fixed1, n1) = @lint.apply_fixes(s1, f1)
  assert_eq(n1, 1)
  assert_eq(@utf8.decode_lossy(fixed1), "let _ = f \"good_good\"")

  // Count limit replaces only the first match.
  let (_, f2) = run(
    (
      #|pattern: f $X
      #|fix-regex:
      #|  regex: "bad"
      #|  replacement: "good"
      #|  count: 1
    ),
    "let _ = f \"bad_bad\"",
  )
  assert_eq(f2.map(f => f.fix), [Some("f \"good_bad\"")])

  // Numbered capture backreferences `\1` and `\g<1>`.
  let py_rules =
    #|rules:
    #|  - id: cookie-samesite
    #|    message: add samesite
    #|    severity: WARNING
    #|    languages: [python]
    #|    pattern: set_cookie(...)
    #|    fix-regex:
    #|      regex: "(.*)\\)"
    #|      replacement: "\\1, samesite='Lax')"
  let py_file = @rules.load(py_rules, [@python.python])
  @debug.assert_eq(py_file.errors, [])
  let py_grammar = @python.python.grammar_for_path("a.py").unwrap()
  let py_tree = @lint.SyntaxTree::parse(
    @python.python,
    py_grammar,
    @utf8.encode("set_cookie('sid', val)\n"),
  ).unwrap()
  let py_report = @lint.check_file(py_tree, py_file.rules)
  let (py_fixed, py_n) = @lint.apply_fixes(py_tree.source, py_report.findings)
  assert_eq(py_n, 1)
  assert_eq(
    @utf8.decode_lossy(py_fixed),
    "set_cookie('sid', val, samesite='Lax')\n",
  )

  // Validation errors: both fix and fix-regex, invalid group ref, negative count.
  assert_true(
    errors(
      one_rule(
        "pattern: f $X\nfix: g $X\nfix-regex:\n  regex: f\n  replacement: g",
      ),
    ).contains("cannot specify both `fix` and `fix-regex`"),
  )
  assert_true(
    errors(
      one_rule(
        "pattern: f $X\nfix-regex:\n  regex: f\n  replacement: \"\\\\2\"",
      ),
    ).contains("invalid capture group"),
  )
  assert_true(
    errors(
      one_rule(
        "pattern: f $X\nfix-regex:\n  regex: f\n  replacement: g\n  count: -1",
      ),
    ).contains("cannot be negative"),
  )
}

///|
test "metavariable-comparison numeric, base, strip, boolean, list, re.match, multi-var" {
  // Numeric comparison + constant propagation.
  let py_rsa_yaml =
    #|rules:
    #|  - id: weak-rsa
    #|    message: key size $SIZE is too small
    #|    severity: ERROR
    #|    languages: [python]
    #|    patterns:
    #|      - pattern: generate(key_size=$SIZE)
    #|      - metavariable-comparison:
    #|          metavariable: $SIZE
    #|          comparison: $SIZE < 2048
    #|      - focus-metavariable: $SIZE
  let py_rsa_file = @rules.load(py_rsa_yaml, [@python.python])
  @debug.assert_eq(py_rsa_file.errors, [])
  let py_grammar = @python.python.grammar_for_path("a.py").unwrap()
  let py_rsa_code =
    #|WEAK_BITS = 1024
    #|STRONG_BITS = 4096
    #|generate(key_size=WEAK_BITS)
    #|generate(key_size=STRONG_BITS)
    #|generate(key_size=512)
  let py_rsa_tree = @lint.SyntaxTree::parse(
    @python.python,
    py_grammar,
    @utf8.encode(py_rsa_code),
  ).unwrap()
  let py_rsa_report = @lint.check_file(py_rsa_tree, py_rsa_file.rules)
  @debug.assert_eq(
    py_rsa_report.findings.map(f => py_rsa_tree.source.text(f.start, f.end)),
    ["WEAK_BITS", "512"],
  )

  // Octal `base: 8` comparison (Go file permissions).
  let go_perm_yaml =
    #|rules:
    #|  - id: go-perm
    #|    message: permissive mode
    #|    severity: WARNING
    #|    languages: [go]
    #|    patterns:
    #|      - pattern: os.Chmod($F, $PERM)
    #|      - metavariable-comparison:
    #|          metavariable: $PERM
    #|          comparison: $PERM > 0o600
    #|          base: 8
    #|      - focus-metavariable: $PERM
  let go_file = @rules.load(go_perm_yaml, [@go.go])
  @debug.assert_eq(go_file.errors, [])
  let go_grammar = @go.go.grammar_for_path("a.go").unwrap()
  let go_tree = @lint.SyntaxTree::parse(
    @go.go,
    go_grammar,
    @utf8.encode(
      "package main\nfunc f() { os.Chmod(\"a\", 0644); os.Chmod(\"b\", 0600) }\n",
    ),
  ).unwrap()
  let go_report = @lint.check_file(go_tree, go_file.rules)
  @debug.assert_eq(
    go_report.findings.map(f => go_tree.source.text(f.start, f.end)),
    ["0644"],
  )

  // `strip: true` for quoted numbers, chained comparisons, `str(...) in [...]`, `re.match`, and multi-var without `metavariable:`.
  check(
    (
      #|patterns:
      #|  - pattern: parse $N
      #|  - metavariable-comparison:
      #|      metavariable: $N
      #|      comparison: $N > 32767 or $N < -32768
      #|      strip: true
    ),
    "let _ = parse \"40000\"; parse \"100\"; parse \"-50000\"",
    ["parse \"40000\"", "parse \"-50000\""],
  )
  check(
    (
      #|patterns:
      #|  - pattern: enable $ACT
      #|  - metavariable-comparison:
      #|      metavariable: $ACT
      #|      comparison: not str($ACT) in ["health", "*"]
    ),
    "let _ = enable \"health\"; enable \"env\"; enable \"*\"",
    ["enable \"env\""],
  )
  check(
    (
      #|patterns:
      #|  - pattern: cipher $MODE
      #|  - metavariable-comparison:
      #|      metavariable: $MODE
      #|      comparison: re.match(".*-CBC", $MODE)
    ),
    "let _ = cipher \"AES-128-CBC\"; cipher \"AES-256-GCM\"",
    ["cipher \"AES-128-CBC\""],
  )
  check(
    (
      #|patterns:
      #|  - pattern: pair $A $B
      #|  - metavariable-comparison:
      #|      comparison: str($A) == str($B) and $A != 0
    ),
    "let _ = pair foo foo; pair foo bar; pair 0 0",
    ["pair foo foo"],
  )

  // Validation errors for metavariable-comparison.
  assert_true(
    errors(
      one_rule(
        "patterns:\n  - pattern: f $X\n  - metavariable-comparison:\n      metavariable: $X\n      comparison: $X > 1\n      base: 7",
      ),
    ).contains("unsupported `base`"),
  )
  assert_true(
    errors(
      one_rule(
        "patterns:\n  - pattern: f $X\n  - metavariable-comparison:\n      comparison: unknown_fn($X)",
      ),
    ).contains("unsupported identifier `unknown_fn`"),
  )
  assert_true(
    errors(
      one_rule(
        "patterns:\n  - pattern: f $X\n  - metavariable-comparison:\n      comparison: $Y > 0",
      ),
    ).contains("which no pattern next to it binds"),
  )
}

///|
test "import and module alias resolution across Python, JS, Go, Rust, OCaml, Java" {
  // Python: `import subprocess as sp` and `from subprocess import run as r` + shadowing safety.
  let py_alias_yaml =
    #|rules:
    #|  - id: py-shell
    #|    message: shell=True
    #|    severity: ERROR
    #|    languages: [python]
    #|    pattern: subprocess.$FN(..., shell=True)
  let py_alias_file = @rules.load(py_alias_yaml, [@python.python])
  @debug.assert_eq(py_alias_file.errors, [])
  let py_grammar = @python.python.grammar_for_path("a.py").unwrap()
  let py_alias_code =
    #|import subprocess as sp
    #|from subprocess import run as r
    #|sp.Popen(cmd, shell=True)
    #|r(cmd, shell=True)
    #|def shadowed(sp):
    #|    sp.Popen(cmd, shell=True)
  let py_alias_tree = @lint.SyntaxTree::parse(
    @python.python,
    py_grammar,
    @utf8.encode(py_alias_code),
  ).unwrap()
  let py_alias_report = @lint.check_file(py_alias_tree, py_alias_file.rules)
  @debug.assert_eq(
    py_alias_report.findings.map(f => py_alias_tree.source.text(f.start, f.end)),
    ["sp.Popen(cmd, shell=True)", "r(cmd, shell=True)"],
  )

  // JavaScript: ES import alias + CommonJS `require`.
  let js_alias_yaml =
    #|rules:
    #|  - id: js-exec
    #|    message: exec
    #|    severity: ERROR
    #|    languages: [javascript]
    #|    pattern: child_process.exec($CMD)
  let js_alias_file = @rules.load(js_alias_yaml, [@javascript.javascript])
  @debug.assert_eq(js_alias_file.errors, [])
  let js_grammar = @javascript.javascript.grammar_for_path("a.js").unwrap()
  let js_alias_code =
    #|import { exec as run } from "node:child_process";
    #|const cp = require("child_process");
    #|run(userCmd);
    #|cp.exec(otherCmd);
  let js_alias_tree = @lint.SyntaxTree::parse(
    @javascript.javascript,
    js_grammar,
    @utf8.encode(js_alias_code),
  ).unwrap()
  let js_alias_report = @lint.check_file(js_alias_tree, js_alias_file.rules)
  @debug.assert_eq(
    js_alias_report.findings.map(f => js_alias_tree.source.text(f.start, f.end)),
    ["run(userCmd)", "cp.exec(otherCmd)"],
  )

  // Go: `import h "crypto/md5"` -> `h.New()` matches `md5.New()`.
  let go_alias_yaml =
    #|rules:
    #|  - id: go-md5
    #|    message: weak md5
    #|    severity: WARNING
    #|    languages: [go]
    #|    pattern: md5.New()
  let go_alias_file = @rules.load(go_alias_yaml, [@go.go])
  @debug.assert_eq(go_alias_file.errors, [])
  let go_grammar = @go.go.grammar_for_path("a.go").unwrap()
  let go_alias_tree = @lint.SyntaxTree::parse(
    @go.go,
    go_grammar,
    @utf8.encode(
      "package main\nimport h \"crypto/md5\"\nfunc f() { _ = h.New() }\n",
    ),
  ).unwrap()
  let go_alias_report = @lint.check_file(go_alias_tree, go_alias_file.rules)
  @debug.assert_eq(
    go_alias_report.findings.map(f => go_alias_tree.source.text(f.start, f.end)),
    ["h.New()"],
  )

  // Rust: `use std::mem::transmute as t;` matches `std::mem::transmute($X)`.
  let rs_alias_yaml =
    #|rules:
    #|  - id: rs-transmute
    #|    message: transmute
    #|    severity: WARNING
    #|    languages: [rust]
    #|    pattern: std::mem::transmute($X)
  let rs_alias_file = @rules.load(rs_alias_yaml, [@rust.rust])
  @debug.assert_eq(rs_alias_file.errors, [])
  let rs_grammar = @rust.rust.grammar_for_path("a.rs").unwrap()
  let rs_alias_tree = @lint.SyntaxTree::parse(
    @rust.rust,
    rs_grammar,
    @utf8.encode(
      "use std::mem::transmute as t;\nfn f(x: u32) -> i32 { unsafe { t(x) } }\n",
    ),
  ).unwrap()
  let rs_alias_report = @lint.check_file(rs_alias_tree, rs_alias_file.rules)
  @debug.assert_eq(
    rs_alias_report.findings.map(f => rs_alias_tree.source.text(f.start, f.end)),
    ["t(x)"],
  )

  // OCaml: `module H = Hashtbl` and `open Hashtbl`.
  check(
    "pattern: Hashtbl.create $N",
    "module H = Hashtbl\nlet a = H.create 16\nopen Hashtbl\nlet b = create 32\n",
    ["H.create 16", "create 32"],
  )

  // Java: `import javax.crypto.Cipher;` -> `Cipher.getInstance(...)` matches `javax.crypto.Cipher.getInstance(...)`.
  let java_alias_yaml =
    #|rules:
    #|  - id: java-cipher
    #|    message: cipher
    #|    severity: WARNING
    #|    languages: [java]
    #|    pattern: javax.crypto.Cipher.getInstance("AES")
  let java_alias_file = @rules.load(java_alias_yaml, [@java.java])
  @debug.assert_eq(java_alias_file.errors, [])
  let java_grammar = @java.java.grammar_for_path("A.java").unwrap()
  let java_alias_tree = @lint.SyntaxTree::parse(
    @java.java,
    java_grammar,
    @utf8.encode(
      "import javax.crypto.Cipher;\nclass A { void f() { Cipher.getInstance(\"AES\"); } }\n",
    ),
  ).unwrap()
  let java_alias_report = @lint.check_file(
    java_alias_tree,
    java_alias_file.rules,
  )
  @debug.assert_eq(
    java_alias_report.findings.map(f => {
      java_alias_tree.source.text(f.start, f.end)
    }),
    ["Cipher.getInstance(\"AES\")"],
  )
}

///|
test "scoped constant propagation respects mutation, shadowing, and branches" {
  // JS string regex + transitive constant propagation, blocked on reassignment or shadowing.
  let js_const_yaml =
    #|rules:
    #|  - id: http-url
    #|    message: insecure url
    #|    severity: WARNING
    #|    languages: [javascript]
    #|    pattern: fetch("=~/^http:\/\//")
  let js_const_file = @rules.load(js_const_yaml, [@javascript.javascript])
  @debug.assert_eq(js_const_file.errors, [])
  let js_grammar = @javascript.javascript.grammar_for_path("a.js").unwrap()
  let js_const_code =
    #|const BASE = "http://insecure.example.com";
    #|const ALIAS = BASE;
    #|fetch(ALIAS);
    #|let mutable = "http://first.example.com";
    #|mutable = "https://safe.example.com";
    #|fetch(mutable);
    #|function shadowed(BASE) {
    #|  fetch(BASE);
    #|}
    #|if (cond) {
    #|  const SCOPED = "http://branch.example.com";
    #|}
    #|fetch(SCOPED);
  let js_const_tree = @lint.SyntaxTree::parse(
    @javascript.javascript,
    js_grammar,
    @utf8.encode(js_const_code),
  ).unwrap()
  let js_const_report = @lint.check_file(js_const_tree, js_const_file.rules)
  @debug.assert_eq(
    js_const_report.findings.map(f => js_const_tree.source.text(f.start, f.end)),
    ["fetch(ALIAS)"],
  )
}

///|
test "parity-2 semantic, comparison, fix-regex, and budget regressions" {
  fn run_lang(
    lang : @lint.Language,
    path : String,
    yaml : String,
    code : String,
  ) -> (@lint.SyntaxTree, @lint.FileReport) raise {
    let file = @rules.load(yaml, [lang])
    @debug.assert_eq(file.errors, [])
    let grammar = lang.grammar_for_path(path).unwrap()
    let tree = @lint.SyntaxTree::parse(lang, grammar, @utf8.encode(code)).unwrap()
    (tree, @lint.check_file(tree, file.rules))
  }

  // 1. Propagated string metavariable preserves content in fix & metavariable-regex.
  let (prop_tree, prop_rep) = run_lang(
    @python.python,
    "a.py",
    (
      #|rules:
      #|  - id: prop-str-fix
      #|    message: found $S
      #|    severity: WARNING
      #|    languages: [python]
      #|    patterns:
      #|      - pattern: f("$S")
      #|      - metavariable-regex:
      #|          metavariable: $S
      #|          regex: "^abc$"
      #|    fix: g("$S")
    ),
    "N = \"abc\"\nM = \"xyz\"\nf(N)\nf(M)\n",
  )
  @debug.assert_eq(
    prop_rep.findings.map(f => prop_tree.source.text(f.start, f.end)),
    ["f(N)"],
  )
  @debug.assert_eq(prop_rep.findings.map(f => f.message), ["found abc"])
  let (prop_fixed, prop_fix_count) = @lint.apply_fixes(
    prop_tree.source,
    prop_rep.findings,
  )
  assert_eq(prop_fix_count, 1)
  assert_eq(
    @utf8.decode_lossy(prop_fixed),
    "N = \"abc\"\nM = \"xyz\"\ng(\"abc\")\nf(M)\n",
  )

  // 2. Conditional branch reassignment invalidates aliases (Python + JS mutable require),
  // while block-local `const` shadowing in JS preserves the outer alias.
  let (_, py_branch_rep) = run_lang(
    @python.python,
    "a.py",
    (
      #|rules:
      #|  - id: py-tools
      #|    message: tools.run
      #|    severity: WARNING
      #|    languages: [python]
      #|    pattern: tools.run(...)
    ),
    "import tools as t\nif cond:\n    t = other\nt.run(x)\n",
  )
  @debug.assert_eq(py_branch_rep.findings.length(), 0)

  let (js_branch_tree, js_branch_rep) = run_lang(
    @javascript.javascript,
    "a.js",
    (
      #|rules:
      #|  - id: js-exec
      #|    message: exec
      #|    severity: WARNING
      #|    languages: [javascript]
      #|    pattern: child_process.exec(...)
    ),
    (
      #|let cp = require("child_process");
      #|if (cond) {
      #|  cp = safe;
      #|}
      #|cp.exec(a);
      #|const cp2 = require("child_process");
      #|if (cond) {
      #|  const cp2 = safe;
      #|}
      #|cp2.exec(b);
    ),
  )
  @debug.assert_eq(
    js_branch_rep.findings.map(f => js_branch_tree.source.text(f.start, f.end)),
    ["cp2.exec(b)"],
  )

  // 3. Per-lexical-binding mutation tracking: shadowed const in nested function
  // does not disable outer constant propagation.
  let (js_lex_tree, js_lex_rep) = run_lang(
    @javascript.javascript,
    "a.js",
    (
      #|rules:
      #|  - id: const-123
      #|    message: 123
      #|    severity: INFO
      #|    languages: [javascript]
      #|    pattern: f(123)
    ),
    "const N = 123;\nfunction foo() { const N = 456; f(N); }\nf(N);\n",
  )
  @debug.assert_eq(
    js_lex_rep.findings.map(f => js_lex_tree.source.text(f.start, f.end)),
    ["f(N)"],
  )

  // 4. Go declaration + branch reassignment disables constant propagation.
  let (_, go_mut_rep) = run_lang(
    @go.go,
    "a.go",
    (
      #|rules:
      #|  - id: go-one
      #|    message: one
      #|    severity: INFO
      #|    languages: [go]
      #|    pattern: f(1)
    ),
    "package main\nfunc main() {\n\tn := 1\n\tif other {\n\t\tn = 42\n\t}\n\tf(n)\n}\n",
  )
  @debug.assert_eq(go_mut_rep.findings.length(), 0)

  // 5. Python parameter defaults and type annotations do not shadow outer aliases.
  let (py_param_tree, py_param_rep) = run_lang(
    @python.python,
    "a.py",
    (
      #|rules:
      #|  - id: py-param-alias
      #|    message: tools.run
      #|    severity: INFO
      #|    languages: [python]
      #|    pattern: tools.run(...)
    ),
    "import tools as t\ndef f(x: t.Type = t.Default):\n    t.run(x)\n",
  )
  @debug.assert_eq(
    py_param_rep.findings.map(f => py_param_tree.source.text(f.start, f.end)),
    ["t.run(x)"],
  )

  // 6. OCaml function parameter shadows outer constant.
  let (_, ml_param_rep) = run_lang(
    @ocaml.ocaml,
    "a.ml",
    (
      #|rules:
      #|  - id: ml-42
      #|    message: 42
      #|    severity: INFO
      #|    languages: [ocaml]
      #|    pattern: f 42
    ),
    "let n = 42\nlet g n = f n\n",
  )
  @debug.assert_eq(ml_param_rep.findings.length(), 0)

  // 7. Uninitialized declarations and function definitions shadow outer aliases;
  // Python class methods still resolve module-level aliases (not class methods).
  let (_, js_uninit_rep) = run_lang(
    @javascript.javascript,
    "a.js",
    (
      #|rules:
      #|  - id: js-foo-run
      #|    message: foo.run
      #|    severity: INFO
      #|    languages: [javascript]
      #|    pattern: foo.run(...)
    ),
    "import { run as r } from 'foo';\nfunction f() { let r; r(1); }\n",
  )
  @debug.assert_eq(js_uninit_rep.findings.length(), 0)

  let (_, py_def_shadow_rep) = run_lang(
    @python.python,
    "a.py",
    (
      #|rules:
      #|  - id: py-def-shadow
      #|    message: tools.run
      #|    severity: INFO
      #|    languages: [python]
      #|    pattern: tools.run(...)
    ),
    "from tools import run as r\ndef r(): pass\nr()\n",
  )
  @debug.assert_eq(py_def_shadow_rep.findings.length(), 0)

  let (py_cls_tree, py_cls_rep) = run_lang(
    @python.python,
    "a.py",
    (
      #|rules:
      #|  - id: py-cls-method
      #|    message: tools.run
      #|    severity: INFO
      #|    languages: [python]
      #|    pattern: tools.run(...)
    ),
    "from tools import run as r\nclass C:\n    def r(self): pass\n    def test(self): r()\n",
  )
  @debug.assert_eq(
    py_cls_rep.findings.map(f => py_cls_tree.source.text(f.start, f.end)),
    ["r()"],
  )

  // 8. Python `for` loop target persists after loop; comprehensions scope locally.
  let (_, py_for_rep) = run_lang(
    @python.python,
    "a.py",
    (
      #|rules:
      #|  - id: py-for
      #|    message: one
      #|    severity: INFO
      #|    languages: [python]
      #|    pattern: f(1)
    ),
    "N = 1\nfor N in [2]:\n    pass\nf(N)\n",
  )
  @debug.assert_eq(py_for_rep.findings.length(), 0)

  let (py_comp_tree, py_comp_rep) = run_lang(
    @python.python,
    "a.py",
    (
      #|rules:
      #|  - id: py-comp
      #|    message: one
      #|    severity: INFO
      #|    languages: [python]
      #|    pattern: f(1)
    ),
    "N = 1\nxs = [f(N) for N in things]\nf(N)\n",
  )
  @debug.assert_eq(
    py_comp_rep.findings.map(f => py_comp_tree.source.text(f.start, f.end)),
    ["f(N)"],
  )
  assert_eq(py_comp_tree.source.position(py_comp_rep.findings[0].start).line, 3)

  // 9. JS and TS default imports (`import cp from "child_process"`).
  let (js_def_tree, js_def_rep) = run_lang(
    @javascript.javascript,
    "a.js",
    (
      #|rules:
      #|  - id: js-def-import
      #|    message: exec
      #|    severity: WARNING
      #|    languages: [javascript]
      #|    pattern: child_process.exec(...)
    ),
    "import cp from \"child_process\";\ncp.exec(cmd);\n",
  )
  @debug.assert_eq(
    js_def_rep.findings.map(f => js_def_tree.source.text(f.start, f.end)),
    ["cp.exec(cmd)"],
  )

  let (ts_def_tree, ts_def_rep) = run_lang(
    @typescript.typescript,
    "a.ts",
    (
      #|rules:
      #|  - id: ts-def-import
      #|    message: exec
      #|    severity: WARNING
      #|    languages: [typescript]
      #|    pattern: child_process.exec(...)
    ),
    "import cp from \"child_process\";\ncp.exec(cmd);\n",
  )
  @debug.assert_eq(
    ts_def_rep.findings.map(f => ts_def_tree.source.text(f.start, f.end)),
    ["cp.exec(cmd)"],
  )

  // 10. Nested OCaml module alias stays inside its defining structure.
  let (ml_mod_tree, ml_mod_rep) = run_lang(
    @ocaml.ocaml,
    "a.ml",
    (
      #|rules:
      #|  - id: ml-mod-scope
      #|    message: hashtbl
      #|    severity: INFO
      #|    languages: [ocaml]
      #|    pattern: Hashtbl.create $N
    ),
    "module A = struct\n  module H = Hashtbl\n  let a = H.create 3\nend\nlet b = H.create 4\n",
  )
  @debug.assert_eq(
    ml_mod_rep.findings.map(f => ml_mod_tree.source.text(f.start, f.end)),
    ["H.create 3"],
  )

  // 11. Propagated constant references match in deep expressions and metavariable-pattern.
  let (deep_const_tree, deep_const_rep) = run_lang(
    @python.python,
    "a.py",
    (
      #|rules:
      #|  - id: deep-const
      #|    message: deep 1
      #|    severity: INFO
      #|    languages: [python]
      #|    pattern: f(<... 1 ...>)
    ),
    "X = 1\nf(X)\nf(2)\n",
  )
  @debug.assert_eq(
    deep_const_rep.findings.map(f => deep_const_tree.source.text(f.start, f.end)),
    ["f(X)"],
  )

  let (mp_const_tree, mp_const_rep) = run_lang(
    @python.python,
    "a.py",
    (
      #|rules:
      #|  - id: mp-const
      #|    message: mp 1
      #|    severity: INFO
      #|    languages: [python]
      #|    patterns:
      #|      - pattern: f($A)
      #|      - metavariable-pattern:
      #|          metavariable: $A
      #|          pattern: "1"
    ),
    "X = 1\nf(X)\nf(2)\n",
  )
  @debug.assert_eq(
    mp_const_rep.findings.map(f => mp_const_tree.source.text(f.start, f.end)),
    ["f(X)"],
  )

  // 12. Unresolved identifiers are not coerced into numeric literals (even with base: 16 or leading _).
  let (ident_cmp_tree, ident_cmp_rep) = run_lang(
    @python.python,
    "a.py",
    (
      #|rules:
      #|  - id: hex-cmp
      #|    message: hex > 5
      #|    severity: INFO
      #|    languages: [python]
      #|    patterns:
      #|      - pattern: f($X)
      #|      - metavariable-comparison:
      #|          metavariable: $X
      #|          base: 16
      #|          comparison: $X > 5
    ),
    "f(a)\nf(b)\nf(dead)\nf(0x10)\n",
  )
  @debug.assert_eq(
    ident_cmp_rep.findings.map(f => ident_cmp_tree.source.text(f.start, f.end)),
    ["f(0x10)"],
  )

  let (_, underscore_rep) = run_lang(
    @python.python,
    "a.py",
    (
      #|rules:
      #|  - id: underscore-ident
      #|    message: gt 0
      #|    severity: INFO
      #|    languages: [python]
      #|    patterns:
      #|      - pattern: f($X)
      #|      - metavariable-comparison:
      #|          metavariable: $X
      #|          comparison: $X > 0
    ),
    "f(_123)\n",
  )
  @debug.assert_eq(underscore_rep.findings.length(), 0)

  // 13. `strip: true` applies only to the designated `metavariable`.
  let (strip_tree, strip_rep) = run_lang(
    @python.python,
    "a.py",
    (
      #|rules:
      #|  - id: strip-target-only
      #|    message: ok
      #|    severity: INFO
      #|    languages: [python]
      #|    patterns:
      #|      - pattern: f($A, $B)
      #|      - metavariable-comparison:
      #|          metavariable: $A
      #|          strip: true
      #|          comparison: '$A > 10 and $B == "42"'
    ),
    "f(\"20\", \"42\")\nf(\"20\", \"abc\")\n",
  )
  @debug.assert_eq(
    strip_rep.findings.map(f => strip_tree.source.text(f.start, f.end)),
    ["f(\"20\", \"42\")"],
  )

  // 14. Multi-digit fix-regex references validate before replacement.
  let bad_multi = @rules.load(
    (
      #|rules:
      #|  - id: bad-group
      #|    message: bad
      #|    severity: INFO
      #|    languages: [python]
      #|    pattern: f(10)
      #|    fix-regex:
      #|      regex: "(10)"
      #|      replacement: '\10'
    ),
    [@python.python],
  )
  assert_true(!bad_multi.errors.is_empty())

  let (good_multi_tree, good_multi_rep) = run_lang(
    @python.python,
    "a.py",
    (
      #|rules:
      #|  - id: good-group
      #|    message: ok
      #|    severity: INFO
      #|    languages: [python]
      #|    pattern: f(10)
      #|    fix-regex:
      #|      regex: "(10)"
      #|      replacement: '\g<1>0'
    ),
    "f(10)\n",
  )
  let (good_multi_fixed, good_multi_count) = @lint.apply_fixes(
    good_multi_tree.source,
    good_multi_rep.findings,
  )
  assert_eq(good_multi_count, 1)
  assert_eq(@utf8.decode_lossy(good_multi_fixed), "f(100)\n")

  // 15. Mixed BigInt / Double comparisons preserve full integer precision above 2^53.
  let (prec_tree, prec_rep) = run_lang(
    @python.python,
    "a.py",
    (
      #|rules:
      #|  - id: exact-prec
      #|    message: eq
      #|    severity: INFO
      #|    languages: [python]
      #|    patterns:
      #|      - pattern: f($X)
      #|      - metavariable-comparison:
      #|          metavariable: $X
      #|          comparison: $X == 9007199254740992.0
    ),
    "f(9007199254740992)\nf(9007199254740993)\n",
  )
  @debug.assert_eq(
    prec_rep.findings.map(f => prec_tree.source.text(f.start, f.end)),
    ["f(9007199254740992)"],
  )

  // 16. Floating-point modulo follows Python sign semantics.
  let (fmod_tree, fmod_rep) = run_lang(
    @python.python,
    "a.py",
    (
      #|rules:
      #|  - id: fmod-py
      #|    message: odd
      #|    severity: INFO
      #|    languages: [python]
      #|    patterns:
      #|      - pattern: f($X)
      #|      - metavariable-comparison:
      #|          metavariable: $X
      #|          comparison: $X % 2 == 1
    ),
    "f(-3)\nf(-3.0)\nf(-4.0)\n",
  )
  @debug.assert_eq(
    fmod_rep.findings.map(f => fmod_tree.source.text(f.start, f.end)),
    ["f(-3)", "f(-3.0)"],
  )

  // 17. Repeatedly propagated large string in `StringRegex` respects budget.
  let budget_yaml =
    #|rules:
    #|  - id: huge-str-regex
    #|    message: match
    #|    severity: INFO
    #|    languages: [python]
    #|    pattern: f("=~/z/")
  let budget_file = @rules.load(budget_yaml, [@python.python])
  @debug.assert_eq(budget_file.errors, [])
  let huge = String::make(2000, 'a')
  let calls = Array::make(50, "f(S)").join("\n")
  let py_grammar = @python.python.grammar_for_path("a.py").unwrap()
  let budget_tree = @lint.SyntaxTree::parse(
    @python.python,
    py_grammar,
    @utf8.encode("S = \"\{huge}\"\n\{calls}\n"),
  ).unwrap()
  let budget_rep = @lint.check_file(
    budget_tree,
    budget_file.rules,
    max_steps=5000,
  )
  @debug.assert_eq(budget_rep.abandoned.map(r => r.id), ["huge-str-regex"])

  // 18. `fix-regex` output expansion respects budget.
  let expand_yaml =
    #|rules:
    #|  - id: huge-fix-expand
    #|    message: expand
    #|    severity: INFO
    #|    languages: [python]
    #|    pattern: f($X)
    #|    fix-regex:
    #|      regex: "."
    #|      replacement: "xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"
  let expand_file = @rules.load(expand_yaml, [@python.python])
  @debug.assert_eq(expand_file.errors, [])
  let expand_tree = @lint.SyntaxTree::parse(
    @python.python,
    py_grammar,
    @utf8.encode("f(\"\{String::make(500, 'a')}\")\n"),
  ).unwrap()
  let expand_rep = @lint.check_file(
    expand_tree,
    expand_file.rules,
    max_steps=2000,
  )
  @debug.assert_eq(expand_rep.abandoned.map(r => r.id), ["huge-fix-expand"])

  // 19. JS & TS named imports without explicit aliases (`import { readFileSync } from "node:fs"`).
  let (js_named_tree, js_named_rep) = run_lang(
    @javascript.javascript,
    "a.js",
    (
      #|rules:
      #|  - id: js-fs-read
      #|    message: fs read
      #|    severity: INFO
      #|    languages: [javascript]
      #|    pattern: fs.readFileSync(...)
    ),
    "import { readFileSync } from \"node:fs\";\nreadFileSync(p);\n",
  )
  @debug.assert_eq(
    js_named_rep.findings.map(f => js_named_tree.source.text(f.start, f.end)),
    ["readFileSync(p)"],
  )

  let (ts_named_tree, ts_named_rep) = run_lang(
    @typescript.typescript,
    "a.ts",
    (
      #|rules:
      #|  - id: ts-fs-read
      #|    message: fs read
      #|    severity: INFO
      #|    languages: [typescript]
      #|    pattern: fs.readFileSync(...)
    ),
    "import { readFileSync } from \"node:fs\";\nreadFileSync(p);\n",
  )
  @debug.assert_eq(
    ts_named_rep.findings.map(f => ts_named_tree.source.text(f.start, f.end)),
    ["readFileSync(p)"],
  )

  // 20. Mutually exclusive Python `if` / `else` branches do not leak into each other,
  // while still invalidating after the `if` statement.
  let (py_else_tree, py_else_rep) = run_lang(
    @python.python,
    "a.py",
    (
      #|rules:
      #|  - id: py-else-alias
      #|    message: tools.run
      #|    severity: INFO
      #|    languages: [python]
      #|    pattern: tools.run(...)
    ),
    "import tools as t\nif cond:\n    t = other\nelse:\n    t.run(1)\nt.run(2)\n",
  )
  @debug.assert_eq(
    py_else_rep.findings.map(f => py_else_tree.source.text(f.start, f.end)),
    ["t.run(1)"],
  )

  // 21. Python walrus `named_expression` invalidates outer constants and aliases.
  let (_, py_walrus_rep) = run_lang(
    @python.python,
    "a.py",
    (
      #|rules:
      #|  - id: py-walrus
      #|    message: one
      #|    severity: INFO
      #|    languages: [python]
      #|    pattern: f(1)
    ),
    "N = 1\nif (N := 2):\n    pass\nf(N)\n",
  )
  @debug.assert_eq(py_walrus_rep.findings.length(), 0)

  // 22. JS function-scoped `var` invalidates outer `var`, while block-scoped `let` shadows locally.
  let (js_var_tree, js_var_rep) = run_lang(
    @javascript.javascript,
    "a.js",
    (
      #|rules:
      #|  - id: js-var-vs-let
      #|    message: one
      #|    severity: INFO
      #|    languages: [javascript]
      #|    pattern: f(1)
    ),
    "var N = 1;\nif (cond) { var N = 2; }\nf(N);\nlet M = 1;\nif (cond) { let M = 2; }\nf(M);\n",
  )
  @debug.assert_eq(
    js_var_rep.findings.map(f => js_var_tree.source.text(f.start, f.end)),
    ["f(M)"],
  )

  // 23. Single-parameter Python lambda shadows outer alias.
  let (_, py_lambda_rep) = run_lang(
    @python.python,
    "a.py",
    (
      #|rules:
      #|  - id: py-lambda-shadow
      #|    message: tools.run
      #|    severity: INFO
      #|    languages: [python]
      #|    pattern: tools.run(...)
    ),
    "import tools as t\nfn = lambda t: t.run()\n",
  )
  @debug.assert_eq(py_lambda_rep.findings.length(), 0)

  // 24. Shadowed `require` parameter does not resolve as CommonJS import.
  let (_, js_shadow_req_rep) = run_lang(
    @javascript.javascript,
    "a.js",
    (
      #|rules:
      #|  - id: js-req-shadow
      #|    message: exec
      #|    severity: INFO
      #|    languages: [javascript]
      #|    pattern: child_process.exec(...)
    ),
    "function f(require) { const cp = require(\"child_process\"); cp.exec(x); }\n",
  )
  @debug.assert_eq(js_shadow_req_rep.findings.length(), 0)

  // 25. Large propagated string in `metavariable-comparison` charges budget.
  let cmp_budget_yaml =
    #|rules:
    #|  - id: cmp-huge-str
    #|    message: long
    #|    severity: INFO
    #|    languages: [python]
    #|    patterns:
    #|      - pattern: f($X)
    #|      - metavariable-comparison:
    #|          metavariable: $X
    #|          comparison: len($X) > 10
  let cmp_budget_file = @rules.load(cmp_budget_yaml, [@python.python])
  @debug.assert_eq(cmp_budget_file.errors, [])
  let cmp_budget_tree = @lint.SyntaxTree::parse(
    @python.python,
    py_grammar,
    @utf8.encode(
      "S = \"\{String::make(4000, 'a')}\"\n\{Array::make(40, "f(S)").join("\n")}\n",
    ),
  ).unwrap()
  let cmp_budget_rep = @lint.check_file(
    cmp_budget_tree,
    cmp_budget_file.rules,
    max_steps=2000,
  )
  @debug.assert_eq(cmp_budget_rep.abandoned.map(r => r.id), ["cmp-huge-str"])

  // 26. String escape interpretation vs raw literals in `metavariable-comparison`.
  let (esc_tree, esc_rep) = run_lang(
    @python.python,
    "a.py",
    (
      #|rules:
      #|  - id: py-esc-cmp
      #|    message: newline
      #|    severity: INFO
      #|    languages: [python]
      #|    patterns:
      #|      - pattern: f($X)
      #|      - metavariable-comparison:
      #|          metavariable: $X
      #|          comparison: 'len($X) == 1 and $X == "\n"'
    ),
    "NL = \"\\n\"\nRAW = r\"\\n\"\nf(\"\\n\")\nf(NL)\nf(r\"\\n\")\nf(RAW)\n",
  )
  @debug.assert_eq(
    esc_rep.findings.map(f => esc_tree.source.text(f.start, f.end)),
    ["f(\"\\n\")", "f(NL)"],
  )

  // 27. Signed numeric literals with whitespace (`- 3`) compare numerically.
  let (ws_sign_tree, ws_sign_rep) = run_lang(
    @python.python,
    "a.py",
    (
      #|rules:
      #|  - id: py-ws-sign
      #|    message: neg
      #|    severity: INFO
      #|    languages: [python]
      #|    patterns:
      #|      - pattern: f($X)
      #|      - metavariable-comparison:
      #|          metavariable: $X
      #|          comparison: $X < 0
    ),
    "f(- 3)\nf(+ 3)\n",
  )
  @debug.assert_eq(
    ws_sign_rep.findings.map(f => ws_sign_tree.source.text(f.start, f.end)),
    ["f(- 3)"],
  )

  // 28. OCaml open-module expansion charges budget lazily.
  let ocaml_grammar = @ocaml.ocaml.grammar_for_path("a.ml").unwrap()
  let open_budget_yaml =
    #|rules:
    #|  - id: ocaml-open-budget
    #|    message: target
    #|    severity: INFO
    #|    languages: [ocaml]
    #|    pattern: Target.fn $X
  let open_budget_file = @rules.load(open_budget_yaml, [@ocaml.ocaml])
  @debug.assert_eq(open_budget_file.errors, [])
  let opens = "open Target\n" + Array::makei(40, i => "open M\{i}").join("\n")
  let calls_ml = Array::make(40, "let _ = fn 1").join("\n")
  let open_budget_tree = @lint.SyntaxTree::parse(
    @ocaml.ocaml,
    ocaml_grammar,
    @utf8.encode("\{opens}\n\{calls_ml}\n"),
  ).unwrap()
  let open_budget_rep = @lint.check_file(
    open_budget_tree,
    open_budget_file.rules,
    max_steps=500,
  )
  @debug.assert_eq(open_budget_rep.abandoned.map(r => r.id), [
    "ocaml-open-budget",
  ])

  // 29. Resolved alias tail works consistently in syntactic `metavariable-pattern`.
  let (alias_mp_tree, alias_mp_rep) = run_lang(
    @python.python,
    "a.py",
    (
      #|rules:
      #|  - id: alias-tail-mp
      #|    message: matched $FN
      #|    severity: INFO
      #|    languages: [python]
      #|    patterns:
      #|      - pattern: tools.$FN(...)
      #|      - metavariable-pattern:
      #|          metavariable: $FN
      #|          pattern: run
    ),
    "from tools import run as r\nfrom tools import safe as s\nr()\ns()\n",
  )
  @debug.assert_eq(
    alias_mp_rep.findings.map(f => alias_mp_tree.source.text(f.start, f.end)),
    ["r()"],
  )

  // 30. Field/property/method/struct-key names are never constant-propagated.
  let (_, mbt_field_rep) = run_lang(
    @moonbit.moonbit,
    "a.mbt",
    (
      #|rules:
      #|  - id: mbt-one
      #|    message: one
      #|    severity: INFO
      #|    languages: [moonbit]
      #|    pattern: "1"
    ),
    "fn init { let n = 1; f(x.n) }\n",
  )
  // Only the literal `1` itself matches, never the `.n` field access.
  @debug.assert_eq(mbt_field_rep.findings.length(), 1)

  let (_, rs_field_rep) = run_lang(
    @rust.rust,
    "a.rs",
    (
      #|rules:
      #|  - id: rs-one
      #|    message: one
      #|    severity: INFO
      #|    languages: [rust]
      #|    pattern: "1"
    ),
    "fn f(x: S) { let n = 1; g(x.n); let s = S { n: 2 }; }\n",
  )
  @debug.assert_eq(rs_field_rep.findings.length(), 1)

  let (_, ml_field_rep) = run_lang(
    @ocaml.ocaml,
    "a.ml",
    (
      #|rules:
      #|  - id: ml-field-one
      #|    message: one
      #|    severity: INFO
      #|    languages: [ocaml]
      #|    pattern: "1"
    ),
    "let n = 1\nlet _ = f x.n\nlet r = { n = 2 }\n",
  )
  @debug.assert_eq(ml_field_rep.findings.length(), 1)

  let (_, java_method_rep) = run_lang(
    @java.java,
    "A.java",
    (
      #|rules:
      #|  - id: java-method-one
      #|    message: one
      #|    severity: INFO
      #|    languages: [java]
      #|    pattern: "1"
    ),
    "class A { void f(X x) { int n = 1; x.n(); } }\n",
  )
  @debug.assert_eq(java_method_rep.findings.length(), 1)

  let (_, go_key_rep) = run_lang(
    @go.go,
    "a.go",
    (
      #|rules:
      #|  - id: go-key-one
      #|    message: one
      #|    severity: INFO
      #|    languages: [go]
      #|    pattern: "1"
    ),
    "package main\nfunc f() { n := 1; _ = S{n: 2} }\n",
  )
  @debug.assert_eq(go_key_rep.findings.length(), 1)

  // 31. Python `with ... as N:` and `except E as N:` treat `N` as write targets, not reads.
  let (_, py_with_rep) = run_lang(
    @python.python,
    "a.py",
    (
      #|rules:
      #|  - id: py-with-one
      #|    message: one
      #|    severity: INFO
      #|    languages: [python]
      #|    pattern: "1"
    ),
    "N = 1\nwith get() as N:\n    f(N)\n",
  )
  @debug.assert_eq(py_with_rep.findings.length(), 1)

  let (_, py_except_rep) = run_lang(
    @python.python,
    "a.py",
    (
      #|rules:
      #|  - id: py-except-one
      #|    message: one
      #|    severity: INFO
      #|    languages: [python]
      #|    pattern: "1"
    ),
    "N = 1\ntry:\n    pass\nexcept E as N:\n    f(N)\n",
  )
  @debug.assert_eq(py_except_rep.findings.length(), 1)

  // 32. Ordinary `fix` interpolation of huge propagated string charges budget.
  let fix_budget_yaml =
    #|rules:
    #|  - id: huge-plain-fix
    #|    message: fix
    #|    severity: INFO
    #|    languages: [python]
    #|    pattern: f("$S")
    #|    fix: g("$S")
  let fix_budget_file = @rules.load(fix_budget_yaml, [@python.python])
  @debug.assert_eq(fix_budget_file.errors, [])
  let fix_budget_tree = @lint.SyntaxTree::parse(
    @python.python,
    py_grammar,
    @utf8.encode(
      "S = \"\{String::make(2000, 'a')}\"\n\{Array::make(40, "f(S)").join("\n")}\n",
    ),
  ).unwrap()
  let fix_budget_rep = @lint.check_file(
    fix_budget_tree,
    fix_budget_file.rules,
    max_steps=5000,
  )
  @debug.assert_eq(fix_budget_rep.abandoned.map(r => r.id), ["huge-plain-fix"])

  // 33. JS `for (N of ...)` vs `for (let M of ...)` and Go `for _, n := range ns`.
  let (js_for_tree, js_for_rep) = run_lang(
    @javascript.javascript,
    "a.js",
    (
      #|rules:
      #|  - id: js-for-one
      #|    message: one
      #|    severity: INFO
      #|    languages: [javascript]
      #|    pattern: f(1)
    ),
    "let N = 1; for (N of [2]) {} f(N);\nlet M = 1; for (let M of [2]) { f(M); } f(M);\n",
  )
  @debug.assert_eq(
    js_for_rep.findings.map(f => js_for_tree.source.text(f.start, f.end)),
    ["f(M)"],
  )
  assert_eq(js_for_tree.source.position(js_for_rep.findings[0].start).line, 2)
  assert_true(js_for_rep.findings[0].start > 70)

  let (go_range_tree, go_range_rep) = run_lang(
    @go.go,
    "a.go",
    (
      #|rules:
      #|  - id: go-range-one
      #|    message: one
      #|    severity: INFO
      #|    languages: [go]
      #|    pattern: g(1)
    ),
    "package main\nfunc f(ns []int) {\n\tn := 1\n\tfor _, n := range ns {\n\t\tg(n)\n\t}\n\tg(n)\n}\n",
  )
  @debug.assert_eq(
    go_range_rep.findings.map(f => go_range_tree.source.text(f.start, f.end)),
    ["g(n)"],
  )
  assert_eq(
    go_range_tree.source.position(go_range_rep.findings[0].start).line,
    7,
  )

  // 34. Java method return type does not shadow imported class alias.
  let (java_ret_tree, java_ret_rep) = run_lang(
    @java.java,
    "A.java",
    (
      #|rules:
      #|  - id: java-map-of
      #|    message: map
      #|    severity: INFO
      #|    languages: [java]
      #|    pattern: java.util.Map.of()
    ),
    "import java.util.Map;\nclass A { Map myFunc() { return Map.of(); } }\n",
  )
  @debug.assert_eq(
    java_ret_rep.findings.map(f => java_ret_tree.source.text(f.start, f.end)),
    ["Map.of()"],
  )

  // 35. JS unnamed arrow parameter does not count as enclosing mutation.
  let (js_arrow_tree, js_arrow_rep) = run_lang(
    @javascript.javascript,
    "a.js",
    (
      #|rules:
      #|  - id: js-arrow-one
      #|    message: one
      #|    severity: INFO
      #|    languages: [javascript]
      #|    pattern: g(1)
    ),
    "const n = 1; const nested = n => n + 1; g(n);\n",
  )
  @debug.assert_eq(
    js_arrow_rep.findings.map(f => js_arrow_tree.source.text(f.start, f.end)),
    ["g(n)"],
  )

  // 36. OCaml `match_case` pattern shadows outer constant without touching sibling cases or pattern.
  let (ml_match_tree, ml_match_rep) = run_lang(
    @ocaml.ocaml,
    "a.ml",
    (
      #|rules:
      #|  - id: ml-match-one
      #|    message: one
      #|    severity: INFO
      #|    languages: [ocaml]
      #|    pattern: f 1
    ),
    "let n = 1\nlet g x = match x with\n  | Some n -> f n\n  | _ -> f n\n",
  )
  @debug.assert_eq(
    ml_match_rep.findings.map(f => ml_match_tree.source.text(f.start, f.end)),
    ["f n"],
  )
  assert_eq(
    ml_match_tree.source.position(ml_match_rep.findings[0].start).line,
    4,
  )

  // 37. Go `func_literal` parameter shadows outer constant.
  let (_, go_lit_rep) = run_lang(
    @go.go,
    "a.go",
    (
      #|rules:
      #|  - id: go-lit-one
      #|    message: one
      #|    severity: INFO
      #|    languages: [go]
      #|    pattern: g(1)
    ),
    "package main\nfunc main() { n := 1; f := func(n int) { g(n) }; f(2) }\n",
  )
  @debug.assert_eq(go_lit_rep.findings.length(), 0)

  // 38. Python relative import and unaliased dotted import invalidate prior aliases.
  let (_, py_rel_rep) = run_lang(
    @python.python,
    "a.py",
    (
      #|rules:
      #|  - id: py-rel-inval
      #|    message: tools.run
      #|    severity: INFO
      #|    languages: [python]
      #|    pattern: tools.run(...)
    ),
    "import tools as t\nfrom .local import t\nt.run()\n",
  )
  @debug.assert_eq(py_rel_rep.findings.length(), 0)

  let (_, py_dot_rep) = run_lang(
    @python.python,
    "a.py",
    (
      #|rules:
      #|  - id: py-dot-inval
      #|    message: tools.run
      #|    severity: INFO
      #|    languages: [python]
      #|    pattern: tools.run(...)
    ),
    "import tools as t\nimport t.submodule\nt.run()\n",
  )
  @debug.assert_eq(py_dot_rep.findings.length(), 0)

  // 39. Evaluated expression inside assignment LHS is visited (`obj[t.run()] = 0`).
  let (py_lhs_tree, py_lhs_rep) = run_lang(
    @python.python,
    "a.py",
    (
      #|rules:
      #|  - id: py-lhs-call
      #|    message: tools.run
      #|    severity: INFO
      #|    languages: [python]
      #|    pattern: tools.run(...)
    ),
    "import tools as t\nobj[t.run()] = 0\n",
  )
  @debug.assert_eq(
    py_lhs_rep.findings.map(f => py_lhs_tree.source.text(f.start, f.end)),
    ["t.run()"],
  )

  // 40. Resolved alias tail identifier equals explicitly qualified identifier node.
  let (alias_eq_tree, alias_eq_rep) = run_lang(
    @python.python,
    "a.py",
    (
      #|rules:
      #|  - id: alias-ident-eq
      #|    message: pair $X
      #|    severity: INFO
      #|    languages: [python]
      #|    pattern: pair(tools.$X, tools.$X)
    ),
    "from tools import run as r\npair(r, tools.run)\npair(r, tools.other)\n",
  )
  @debug.assert_eq(
    alias_eq_rep.findings.map(f => alias_eq_tree.source.text(f.start, f.end)),
    ["pair(r, tools.run)"],
  )

  // 41. Java normalized `floating_point_literal` works in comparisons and constant propagation.
  let (java_flt_tree, java_flt_rep) = run_lang(
    @java.java,
    "A.java",
    (
      #|rules:
      #|  - id: java-flt-cmp
      #|    message: lt 2
      #|    severity: INFO
      #|    languages: [java]
      #|    patterns:
      #|      - pattern: f($X)
      #|      - metavariable-comparison:
      #|          metavariable: $X
      #|          comparison: $X < 2
    ),
    "class A { void g() { double d = 1.5; f(1.5); f(d); f(3.5); } }\n",
  )
  @debug.assert_eq(
    java_flt_rep.findings.map(f => java_flt_tree.source.text(f.start, f.end)),
    ["f(1.5)", "f(d)"],
  )

  // 42. `metavariable-comparison` requires an actual metavariable reference in the expression.
  let no_mv_comp = @rules.load(
    (
      #|rules:
      #|  - id: no-mv
      #|    message: bad
      #|    severity: INFO
      #|    languages: [python]
      #|    patterns:
      #|      - pattern: f($X)
      #|      - metavariable-comparison:
      #|          metavariable: $X
      #|          comparison: 1 == 1
    ),
    [@python.python],
  )
  assert_true(!no_mv_comp.errors.is_empty())

  // 43. Focused content-only fix on a propagated constant reference is safely suppressed
  // (does not rewrite `f(S)` into `f(new)`), while reporting `S` at the call site.
  let (prop_focus_tree, prop_focus_rep) = run_lang(
    @python.python,
    "a.py",
    (
      #|rules:
      #|  - id: focus-prop-content
      #|    message: old
      #|    severity: INFO
      #|    languages: [python]
      #|    patterns:
      #|      - pattern: f("$X")
      #|      - focus-metavariable: $X
      #|    fix: new
    ),
    "S = \"old\"\nf(S)\nf(\"old\")\n",
  )
  @debug.assert_eq(
    prop_focus_rep.findings.map(f => prop_focus_tree.source.text(f.start, f.end)),
    ["S", "old"],
  )
  let (prop_focus_fixed, prop_focus_count) = @lint.apply_fixes(
    prop_focus_tree.source,
    prop_focus_rep.findings,
  )
  assert_eq(prop_focus_count, 1)
  assert_eq(
    @utf8.decode_lossy(prop_focus_fixed),
    "S = \"old\"\nf(S)\nf(\"new\")\n",
  )

  // 44. Lifted embedded `AliasIdent` preserves exact `r` span (does not overflow into `r()`).
  let emb_alias_yaml =
    #|rules:
    #|  - id: emb-alias-span
    #|    message: found $FN
    #|    severity: INFO
    #|    languages: [ocaml]
    #|    patterns:
    #|      - pattern: run_py $SRC
    #|      - metavariable-pattern:
    #|          metavariable: $SRC
    #|          language: python
    #|          pattern: tools.$FN(...)
    #|      - metavariable-pattern:
    #|          metavariable: $FN
    #|          language: python
    #|          pattern: run
    #|      - focus-metavariable: $FN
  let emb_alias_file = @rules.load(emb_alias_yaml, [@ocaml.ocaml], embedded_languages=[
    @python.python,
  ])
  @debug.assert_eq(emb_alias_file.errors, [])
  let emb_alias_tree = @lint.SyntaxTree::parse(
    @ocaml.ocaml,
    ocaml_grammar,
    @utf8.encode("let _ = run_py \"from tools import run as r\\nr()\"\n"),
  ).unwrap()
  let emb_alias_rep = @lint.check_file(emb_alias_tree, emb_alias_file.rules)
  @debug.assert_eq(
    emb_alias_rep.findings.map(f => emb_alias_tree.source.text(f.start, f.end)),
    ["r"],
  )

  // 45. Resolved alias tail does NOT equal a string literal with matching content.
  let (_, alias_str_rep) = run_lang(
    @python.python,
    "a.py",
    (
      #|rules:
      #|  - id: alias-vs-str
      #|    message: same
      #|    severity: INFO
      #|    languages: [python]
      #|    pattern: pair(tools.$X, $X)
    ),
    "from tools import run as r\npair(r, \"run\")\n",
  )
  @debug.assert_eq(alias_str_rep.findings.length(), 0)

  // 46. Named JS function expression does not shadow enclosing import alias.
  let (js_fexpr_tree, js_fexpr_rep) = run_lang(
    @javascript.javascript,
    "a.js",
    (
      #|rules:
      #|  - id: js-fexpr-alias
      #|    message: tools.run
      #|    severity: INFO
      #|    languages: [javascript]
      #|    pattern: tools.run(...)
    ),
    "import { run as r } from 'tools';\nconst cb = function r() {};\nr();\n",
  )
  @debug.assert_eq(
    js_fexpr_rep.findings.map(f => js_fexpr_tree.source.text(f.start, f.end)),
    ["r()"],
  )

  // 47. Bare identifier body of JS arrow function is visited (`() => N`).
  let (js_arrow_body_tree, js_arrow_body_rep) = run_lang(
    @javascript.javascript,
    "a.js",
    (
      #|rules:
      #|  - id: js-arrow-body-one
      #|    message: one
      #|    severity: INFO
      #|    languages: [javascript]
      #|    pattern: "1"
    ),
    "const N = 1; const get = () => N;\n",
  )
  @debug.assert_eq(
    js_arrow_body_rep.findings.map(f => {
      js_arrow_body_tree.source.text(f.start, f.end)
    }),
    ["1", "N"],
  )

  // 48. CommonJS `require` alias mutated by nested closure is invalidated.
  let (_, js_closure_req_rep) = run_lang(
    @javascript.javascript,
    "a.js",
    (
      #|rules:
      #|  - id: js-closure-req
      #|    message: exec
      #|    severity: INFO
      #|    languages: [javascript]
      #|    pattern: child_process.exec(...)
    ),
    "let cp = require('child_process');\nfunction reset() { cp = other; }\nreset();\ncp.exec(x);\n",
  )
  @debug.assert_eq(js_closure_req_rep.findings.length(), 0)

  // 49. Hex and Unicode escapes (`\x41`, `\u0041`) decode in comparison strings while raw literals stay raw.
  let (hex_esc_tree, hex_esc_rep) = run_lang(
    @python.python,
    "a.py",
    (
      #|rules:
      #|  - id: py-hex-esc
      #|    message: A
      #|    severity: INFO
      #|    languages: [python]
      #|    patterns:
      #|      - pattern: f($X)
      #|      - metavariable-comparison:
      #|          metavariable: $X
      #|          comparison: '$X == "A" and len($X) == 1'
    ),
    "C = \"\\x41\"\nR = r\"\\x41\"\nf(\"\\x41\")\nf(\"\\u0041\")\nf(C)\nf(R)\n",
  )
  @debug.assert_eq(
    hex_esc_rep.findings.map(f => hex_esc_tree.source.text(f.start, f.end)),
    ["f(\"\\x41\")", "f(\"\\u0041\")", "f(C)"],
  )

  // 50. `fix-regex` charges budget for empty-capture replacement segments.
  let empty_seg_repl = Array::make(100, "\\1").join("")
  let empty_seg_yaml =
    $|rules:
    $|  - id: empty-seg-budget
    $|    message: fix
    $|    severity: INFO
    $|    languages: [python]
    $|    pattern: f($X)
    $|    fix-regex:
    $|      regex: "(z)?a"
    $|      replacement: '\{empty_seg_repl}'
  let empty_seg_file = @rules.load(empty_seg_yaml, [@python.python])
  @debug.assert_eq(empty_seg_file.errors, [])
  let empty_seg_tree = @lint.SyntaxTree::parse(
    @python.python,
    py_grammar,
    @utf8.encode("f(\"\{String::make(100, 'a')}\")\n"),
  ).unwrap()
  let empty_seg_rep = @lint.check_file(
    empty_seg_tree,
    empty_seg_file.rules,
    max_steps=5000,
  )
  @debug.assert_eq(empty_seg_rep.abandoned.map(r => r.id), ["empty-seg-budget"])

  // 51. Lifted embedded propagated `Content` suppresses focused autofix.
  let emb_prop_yaml =
    #|rules:
    #|  - id: emb-prop-focus
    #|    message: old
    #|    severity: INFO
    #|    languages: [ocaml]
    #|    patterns:
    #|      - pattern: run_py $SRC
    #|      - metavariable-pattern:
    #|          metavariable: $SRC
    #|          language: python
    #|          pattern: f("$S")
    #|      - focus-metavariable: $S
    #|    fix: new
  let emb_prop_file = @rules.load(emb_prop_yaml, [@ocaml.ocaml], embedded_languages=[
    @python.python,
  ])
  @debug.assert_eq(emb_prop_file.errors, [])
  let emb_prop_tree = @lint.SyntaxTree::parse(
    @ocaml.ocaml,
    ocaml_grammar,
    @utf8.encode("let _ = run_py \"S = 'old'\\nf(S)\\n\"\n"),
  ).unwrap()
  let emb_prop_rep = @lint.check_file(emb_prop_tree, emb_prop_file.rules)
  @debug.assert_eq(
    emb_prop_rep.findings.map(f => emb_prop_tree.source.text(f.start, f.end)),
    ["S"],
  )
  let (_, emb_prop_fix_count) = @lint.apply_fixes(
    emb_prop_tree.source,
    emb_prop_rep.findings,
  )
  assert_eq(emb_prop_fix_count, 0)

  // 52. Resolved import paths do not drop arbitrary leading prefixes.
  let (_, prefix_drop_rep) = run_lang(
    @python.python,
    "a.py",
    (
      #|rules:
      #|  - id: lang-glob
      #|    message: glob
      #|    severity: INFO
      #|    languages: [python]
      #|    pattern: LANG.glob(...)
    ),
    "import diff_runtime as dr\ndr.LANG.glob('*.json')\n",
  )
  @debug.assert_eq(prefix_drop_rep.findings.length(), 0)

  let (full_prefix_tree, full_prefix_rep) = run_lang(
    @python.python,
    "a.py",
    (
      #|rules:
      #|  - id: dr-lang-glob
      #|    message: glob
      #|    severity: INFO
      #|    languages: [python]
      #|    pattern: diff_runtime.LANG.glob(...)
    ),
    "import diff_runtime as dr\ndr.LANG.glob('*.json')\n",
  )
  @debug.assert_eq(
    full_prefix_rep.findings.map(f => {
      full_prefix_tree.source.text(f.start, f.end)
    }),
    ["dr.LANG.glob('*.json')"],
  )

  // 53. Nested alias paths in multi-argument call do not blow up exponentially.
  let exp_args_pat = Array::make(12, "a.b.c").join(", ")
  let exp_args_code = Array::make(12, "p.b.c").join(", ")
  let exp_yaml =
    $|rules:
    $|  - id: no-exp-alias
    $|    message: found $X
    $|    severity: INFO
    $|    languages: [python]
    $|    pattern: f(\{exp_args_pat}, $X)
  let exp_file = @rules.load(exp_yaml, [@python.python])
  @debug.assert_eq(exp_file.errors, [])
  let exp_tree = @lint.SyntaxTree::parse(
    @python.python,
    py_grammar,
    @utf8.encode("import a as p\nf(\{exp_args_code}, 1)\n"),
  ).unwrap()
  let exp_rep = @lint.check_file(exp_tree, exp_file.rules, max_steps=20000)
  @debug.assert_eq(exp_rep.abandoned.length(), 0)
  @debug.assert_eq(exp_rep.findings.length(), 1)

  // 54. `pattern-either` preserves propagated `Content` binding alongside `Node` binding.
  let (either_prop_tree, either_prop_rep) = run_lang(
    @python.python,
    "a.py",
    (
      #|rules:
      #|  - id: either-prop-order
      #|    message: abc
      #|    severity: INFO
      #|    languages: [python]
      #|    patterns:
      #|      - pattern-either:
      #|          - pattern: f($S)
      #|          - pattern: f("$S")
      #|      - metavariable-regex:
      #|          metavariable: $S
      #|          regex: "^abc$"
    ),
    "N = \"abc\"\nf(N)\n",
  )
  @debug.assert_eq(
    either_prop_rep.findings.map(f => {
      either_prop_tree.source.text(f.start, f.end)
    }),
    ["f(N)"],
  )

  // 55. Lifted embedded constant retains propagated value for outer `metavariable-comparison`.
  let emb_cmp_yaml =
    #|rules:
    #|  - id: emb-prop-cmp
    #|    message: matched
    #|    severity: INFO
    #|    languages: [ocaml]
    #|    patterns:
    #|      - pattern: run_py $SRC
    #|      - metavariable-pattern:
    #|          metavariable: $SRC
    #|          language: python
    #|          pattern: f($S)
    #|      - metavariable-comparison:
    #|          metavariable: $S
    #|          comparison: '$S == "abc"'
  let emb_cmp_file = @rules.load(emb_cmp_yaml, [@ocaml.ocaml], embedded_languages=[
    @python.python,
  ])
  @debug.assert_eq(emb_cmp_file.errors, [])
  let emb_cmp_tree = @lint.SyntaxTree::parse(
    @ocaml.ocaml,
    ocaml_grammar,
    @utf8.encode("let _ = run_py \"N = 'abc'\\nf(N)\\n\"\n"),
  ).unwrap()
  let emb_cmp_rep = @lint.check_file(emb_cmp_tree, emb_cmp_file.rules)
  @debug.assert_eq(emb_cmp_rep.findings.length(), 1)

  // 56. Python `global t` write in nested function invalidates preceding `import tools as t`.
  let (_, py_glob_rep) = run_lang(
    @python.python,
    "a.py",
    (
      #|rules:
      #|  - id: py-global-inval
      #|    message: tools.run
      #|    severity: INFO
      #|    languages: [python]
      #|    pattern: tools.run(...)
    ),
    "import tools as t\ndef reset():\n    global t\n    t = other\nreset()\nt.run()\n",
  )
  @debug.assert_eq(py_glob_rep.findings.length(), 0)

  // 57. JS parameter default expression sees earlier parameter (does not resolve outer import).
  let (_, js_def_param_rep) = run_lang(
    @javascript.javascript,
    "a.js",
    (
      #|rules:
      #|  - id: js-param-default-scope
      #|    message: tools.run
      #|    severity: INFO
      #|    languages: [javascript]
      #|    pattern: tools.run(...)
    ),
    "import * as t from 'tools';\nfunction f(t, x = t.run()) {}\n",
  )
  @debug.assert_eq(js_def_param_rep.findings.length(), 0)

  // 58. Ruby methods do not leak local constants into subsequent methods.
  let (_, rb_leak_rep) = run_lang(
    @ruby.ruby,
    "a.rb",
    (
      #|rules:
      #|  - id: rb-one
      #|    message: one
      #|    severity: INFO
      #|    languages: [ruby]
      #|    pattern: f(1)
    ),
    "def a\n  n = 1\nend\ndef b(n)\n  f(n)\nend\n",
  )
  @debug.assert_eq(rb_leak_rep.findings.length(), 0)

  // 59. Deeply parenthesized comparison expression `((((len($S) > 0))))` parses and matches.
  let (parens_tree, parens_rep) = run_lang(
    @python.python,
    "a.py",
    (
      #|rules:
      #|  - id: parens-cmp
      #|    message: non-empty
      #|    severity: INFO
      #|    languages: [python]
      #|    patterns:
      #|      - pattern: f($S)
      #|      - metavariable-comparison:
      #|          metavariable: $S
      #|          comparison: "((((len($S) > 0))))"
    ),
    "f(\"hi\")\nf(\"\")\n",
  )
  @debug.assert_eq(
    parens_rep.findings.map(f => parens_tree.source.text(f.start, f.end)),
    ["f(\"hi\")"],
  )
}
