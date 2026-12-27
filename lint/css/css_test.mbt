///|
fn parse(code : String) -> @lint.SyntaxTree {
  let grammar = @css.css.grammar_for_path("style.css").unwrap()
  @lint.SyntaxTree::parse(@css.css, grammar, @utf8.encode(code)).unwrap()
}

///|
fn rule(pattern : String, fix? : String) -> @lint.Rule raise {
  {
    id: "test",
    message: "",
    severity: Error,
    language: @css.css,
    body: Search(Pattern(@lint.Pattern::compile(@css.css, pattern))),
    fix,
    fix_regex: None,
    metadata: Json::null(),
    paths: @lint.PathFilter::all(),
  }
}

///|
fn matches(pattern : String, code : String) -> Array[String] raise {
  let tree = parse(code)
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
  try @lint.Pattern::compile(@css.css, pattern) catch {
    PatternError(message~, offset~) => (message, offset)
  } noraise {
    _ => ("no error", -1)
  }
}

///|
test "rules and declarations" {
  let sheet =
    #|.btn {
    #|  color: #FFF;
    #|  display: none;
    #|  margin: 0;
    #|}
    #|#main {
    #|  color: #fff;
    #|  outline: none !important;
    #|}
  check("display: none", sheet, ["display: none;"])
  check("color: #fff", sheet, ["color: #FFF;", "color: #fff;"])
  // `!important` is optional unless matched explicitly.
  check("outline: none", sheet, ["outline: none !important;"])
  check("$P: $V !important", sheet, ["outline: none !important;"])
  check("$P: $_", ".a { margin: 0; padding: 4px; }", [
    "margin: 0;", "padding: 4px;",
  ])
  // Unordered declarations inside a rule_set block.
  check(".btn { margin: 0; color: #fff; }", sheet, [
    ".btn {\n  color: #FFF;\n  display: none;\n  margin: 0;\n}",
  ])
  check(".btn {\n  ...\n  display: none;\n  ...\n}", sheet, [
    ".btn {\n  color: #FFF;\n  display: none;\n  margin: 0;\n}",
  ])
}

///|
test "selectors and function values" {
  let sheet =
    #|* { box-sizing: border-box; }
    #|.card > .title { background: url("http://cdn.example/bg.png"); }
    #|.safe { background: url("https://cdn.example/bg.png"); }
    #|@import "http://cdn.example/reset.css";
  check("* { ... }", sheet, ["* { box-sizing: border-box; }"])
  check("url(\"=~/^http:\\/\\//\")", sheet, [
    "url(\"http://cdn.example/bg.png\")",
  ])
  check("url(\"...\")", sheet, [
    "url(\"http://cdn.example/bg.png\")", "url(\"https://cdn.example/bg.png\")",
  ])
  check("url(\"$URL\")", ".a { background: url('a.png'); }", ["url('a.png')"])
  check("@import \"=~/^http:\\/\\//\";", sheet, [
    "@import \"http://cdn.example/reset.css\";",
  ])
  check(".$C > .$D { ... }", sheet, [
    ".card > .title { background: url(\"http://cdn.example/bg.png\"); }",
  ])
}

///|
test "autofix" {
  assert_eq(
    fixed(
      "outline: none;", "outline: 2px solid currentColor;", "a:focus {\n  outline: none;\n}",
    ),
    "a:focus {\n  outline: 2px solid currentColor;\n}",
  )
}

///|
test "security and best-practice rules" {
  let code =
    #|.legacy { width: expression(document.body.clientWidth); }
    #|.modern { width: calc(100% - 2rem); }
  check("expression(...)", code, ["expression(document.body.clientWidth)"])
  check("z-index: 99999", ".modal { z-index: 99999; } .ok { z-index: 10; }", [
    "z-index: 99999;",
  ])
}

///|
test "invalid patterns" {
  assert_true(pattern_error("").0 is "the pattern is empty")
  assert_true(pattern_error("...").0 is "a pattern cannot be just an ellipsis")
  assert_true(
    pattern_error(".a { color: ").0 is "the pattern is not valid css code",
  )
}

///|
test "yaml rule suite" {
  let yaml =
    #|rules:
    #|  - id: css-http-url
    #|    message: Avoid plaintext HTTP URLs in stylesheets
    #|    severity: WARNING
    #|    languages: [css]
    #|    pattern: 'url("=~/^http:\/\//")'
    #|  - id: css-http-import
    #|    message: Avoid importing stylesheets over plaintext HTTP
    #|    severity: WARNING
    #|    languages: [css]
    #|    pattern: '@import "=~/^http:\/\//";'
    #|  - id: css-legacy-expression
    #|    message: Avoid legacy CSS expression() calls
    #|    severity: ERROR
    #|    languages: [css]
    #|    pattern: 'expression(...)'
    #|  - id: css-important-override
    #|    message: Avoid !important declarations when specificity can be fixed
    #|    severity: INFO
    #|    languages: [css]
    #|    pattern: '$PROP: $VAL !important;'
  let target =
    #|/* ruleid: css-http-import */
    #|@import "http://cdn.example.com/reset.css";
    #|/* ok: css-http-import */
    #|@import "https://cdn.example.com/reset.css";
    #|
    #|.banner {
    #|  /* ruleid: css-http-url */
    #|  background-image: url("http://cdn.example.com/bg.png");
    #|  /* ok: css-http-url */
    #|  list-style-image: url("https://cdn.example.com/dot.png");
    #|}
    #|
    #|.legacy {
    #|  /* ruleid: css-legacy-expression */
    #|  width: expression(document.body.clientWidth);
    #|  /* ok: css-legacy-expression */
    #|  max-width: calc(100% - 2rem);
    #|}
    #|
    #|.alert {
    #|  /* ruleid: css-important-override */
    #|  color: red !important;
    #|  /* ok: css-important-override */
    #|  background: white;
    #|}
  let loaded = @rules.load(yaml, [@css.css])
  assert_eq(loaded.errors.length(), 0)
  assert_eq(loaded.rules.length(), 4)
  let tree = parse(target)
  assert_eq(tree.errors.length(), 0)
  let report = @lint.check_file(tree, loaded.rules)
  let ann = @lint.annotations(tree.source)
  for r in loaded.rules {
    let mismatches = @lint.compare_annotations(
      r.id,
      ann,
      tree.source,
      report.findings,
    )
    assert_eq(mismatches.length(), 0)
  }
}
