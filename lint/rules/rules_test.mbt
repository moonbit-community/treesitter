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
    one_rule("fix-regex: x"),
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
      #|6:5 [r] `fix-regex` is not supported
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
