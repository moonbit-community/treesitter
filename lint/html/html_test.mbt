///|
fn parse(code : String) -> @lint.SyntaxTree {
  let grammar = @html.html.grammar_for_path("index.html").unwrap()
  @lint.SyntaxTree::parse(@html.html, grammar, @utf8.encode(code)).unwrap()
}

///|
fn rule(pattern : String, fix? : String) -> @lint.Rule raise {
  {
    id: "test",
    message: "",
    severity: Error,
    language: @html.html,
    body: Search(Pattern(@lint.Pattern::compile(@html.html, pattern))),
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
  try @lint.Pattern::compile(@html.html, pattern) catch {
    PatternError(message~, offset~) => (message, offset)
  } noraise {
    _ => ("no error", -1)
  }
}

///|
test "elements and tags" {
  let doc = "<div><a href=\"https://example.com\">click</a><p>hi</p></div>"
  check("<p>hi</p>", doc, ["<p>hi</p>"])
  check("<p>$TEXT</p>", doc, ["<p>hi</p>"])
  check("<a href=\"$URL\">...</a>", doc, [
    "<a href=\"https://example.com\">click</a>",
  ])
  // Case-insensitive tag and attribute names.
  check(
    "<script src=\"$URL\">...</script>",
    "<SCRIPT SRC=\"app.js\"></SCRIPT>",
    ["<SCRIPT SRC=\"app.js\"></SCRIPT>"],
  )
  // Void / self-closing tags and `.htm` extension.
  assert_true(@html.html.grammar_for_path("page.htm") is Some(_))
  check("<img src=\"$SRC\" />", "<img alt=\"x\" src=\"a.png\" />", [
    "<img alt=\"x\" src=\"a.png\" />",
  ])
  check("<img src=\"$SRC\">", "<img alt=\"x\" src=\"a.png\">", [
    "<img alt=\"x\" src=\"a.png\">",
  ])
}

///|
test "unordered attributes and ellipses" {
  let doc = "<a class=\"btn\" target=\"_blank\" href=\"https://example.com\" rel=\"noopener\">Go</a>"
  check("<a href=\"$U\" target=\"_blank\">...</a>", doc, [doc])
  check("<a target=\"_blank\" ...>...</a>", doc, [doc])
  check("<a target=\"_blank\">", doc, [
    "<a class=\"btn\" target=\"_blank\" href=\"https://example.com\" rel=\"noopener\">",
  ])
  // Boolean attributes not in the pattern are ignored.
  let script = "<script async defer src=\"https://cdn.example.com/app.js\"></script>"
  check("<script src=\"$SRC\">...</script>", script, [script])
  check("<script async src=\"$SRC\">...</script>", script, [])
  // Sibling elements inside an element sequence.
  check(
    "<h1>$A</h1>\n<p>$B</p>",
    "<main><h1>Title</h1><p>Body</p><p>More</p></main>",
    ["<h1>Title</h1><p>Body</p>"],
  )
}

///|
test "string patterns and metavariables" {
  let doc =
    #|<a href="http://insecure.example.com">one</a>
    #|<a href='http://single.example.com'>two</a>
    #|<a href="https://secure.example.com">three</a>
  check("<a href=\"=~/^http:\\/\\//\">...</a>", doc, [
    "<a href=\"http://insecure.example.com\">one</a>", "<a href='http://single.example.com'>two</a>",
  ])
  check("<a href=\"...\">...</a>", doc, [
    "<a href=\"http://insecure.example.com\">one</a>", "<a href='http://single.example.com'>two</a>",
    "<a href=\"https://secure.example.com\">three</a>",
  ])
  check(
    "<div id=\"$ID\">$X</div>",
    "<div id=\"a\">1</div><span id=\"b\">2</span>",
    ["<div id=\"a\">1</div>"],
  )
  check(
    "<a data-a=\"$X\" data-b=\"$X\">...</a>",
    "<a data-a=\"1\" data-b=\"1\">x</a><a data-a=\"1\" data-b=\"2\">y</a>",
    ["<a data-a=\"1\" data-b=\"1\">x</a>"],
  )
  check(
    "<input type=\"$_\" name=\"$_\">",
    "<input type=\"text\" name=\"user\">",
    ["<input type=\"text\" name=\"user\">"],
  )
}

///|
test "autofix" {
  assert_eq(
    fixed(
      "<a href=\"$URL\" target=\"_blank\">$BODY</a>", "<a href=\"$URL\" target=\"_blank\" rel=\"noopener noreferrer\">$BODY</a>",
      "<a target=\"_blank\" href=\"https://example.com\">Open</a>",
    ),
    "<a href=\"https://example.com\" target=\"_blank\" rel=\"noopener noreferrer\">Open</a>",
  )
}

///|
test "security rules" {
  // Missing rel="noopener" on target="_blank".
  let noopener_rule : @lint.Rule = {
    id: "missing-noopener",
    message: "Add rel=\"noopener noreferrer\" to target=\"_blank\" links",
    severity: Warning,
    language: @html.html,
    body: Search(
      All(
        positive=[
          Pattern(
            @lint.Pattern::compile(@html.html, "<a target=\"_blank\">...</a>"),
          ),
        ],
        negative=[
          Pattern(
            @lint.Pattern::compile(
              @html.html, "<a rel=\"=~/noopener/\">...</a>",
            ),
          ),
        ],
        negative_regexes=[],
        comparisons=[],
        metavariable_patterns=[],
        focus=[],
        conditions=[],
      ),
    ),
    fix: None,
    fix_regex: None,
    metadata: Json::null(),
    paths: @lint.PathFilter::all(),
  }
  let doc =
    #|<a href="https://a.example" target="_blank">unsafe</a>
    #|<a href="https://b.example" target="_blank" rel="noopener noreferrer">safe</a>
  let tree = parse(doc)
  let report = @lint.check_file(tree, [noopener_rule])
  @debug.assert_eq(report.findings.map(f => tree.source.text(f.start, f.end)), [
    "<a href=\"https://a.example\" target=\"_blank\">unsafe</a>",
  ])

  // External script without integrity attribute.
  let sri_rule : @lint.Rule = {
    id: "missing-sri",
    message: "External script missing integrity attribute",
    severity: Warning,
    language: @html.html,
    body: Search(
      All(
        positive=[
          Pattern(
            @lint.Pattern::compile(
              @html.html, "<script src=\"=~/^https?:\\/\\//\">...</script>",
            ),
          ),
        ],
        negative=[
          Pattern(
            @lint.Pattern::compile(
              @html.html, "<script integrity=\"...\">...</script>",
            ),
          ),
        ],
        negative_regexes=[],
        comparisons=[],
        metavariable_patterns=[],
        focus=[],
        conditions=[],
      ),
    ),
    fix: None,
    fix_regex: None,
    metadata: Json::null(),
    paths: @lint.PathFilter::all(),
  }
  let scripts =
    #|<script src="https://cdn.example/lib.js"></script>
    #|<script src="https://cdn.example/lib.js" integrity="sha384-abc"></script>
    #|<script src="/local.js"></script>
  let script_tree = parse(scripts)
  let script_report = @lint.check_file(script_tree, [sri_rule])
  @debug.assert_eq(
    script_report.findings.map(f => script_tree.source.text(f.start, f.end)),
    ["<script src=\"https://cdn.example/lib.js\"></script>"],
  )
}

///|
test "invalid patterns" {
  assert_true(pattern_error("").0 is "the pattern is empty")
  assert_true(pattern_error("...").0 is "a pattern cannot be just an ellipsis")
  assert_true(
    pattern_error("<p> $x</p>").0
    is "invalid metavariable: the name must match [A-Z_][A-Z_0-9]*",
  )
}

///|
test "yaml rule suite" {
  let yaml =
    #|rules:
    #|  - id: html-plaintext-http-link
    #|    message: Prefer HTTPS over plaintext HTTP in links
    #|    severity: WARNING
    #|    languages: [html]
    #|    pattern: '<a href="=~/^http:\/\//">...</a>'
    #|  - id: html-target-blank-noopener
    #|    message: Add rel="noopener noreferrer" to links opening a new tab
    #|    severity: WARNING
    #|    languages: [html]
    #|    patterns:
    #|      - pattern: '<a target="_blank">...</a>'
    #|      - pattern-not: '<a rel="=~/noopener/">...</a>'
    #|  - id: html-script-missing-sri
    #|    message: External scripts should declare a subresource integrity attribute
    #|    severity: WARNING
    #|    languages: [html]
    #|    patterns:
    #|      - pattern: '<script src="=~/^https?:\/\//">...</script>'
    #|      - pattern-not: '<script integrity="...">...</script>'
  let target =
    #|<!DOCTYPE html>
    #|<html>
    #|<body>
    #|  <!-- ruleid: html-plaintext-http-link -->
    #|  <a href="http://example.com/docs">Docs</a>
    #|  <!-- ok: html-plaintext-http-link -->
    #|  <a href="https://example.com/docs">Docs</a>
    #|
    #|  <!-- ruleid: html-target-blank-noopener -->
    #|  <a href="https://example.com" target="_blank">External</a>
    #|  <!-- ok: html-target-blank-noopener -->
    #|  <a href="https://example.com" target="_blank" rel="noopener noreferrer">Safe</a>
    #|
    #|  <!-- ruleid: html-script-missing-sri -->
    #|  <script src="https://cdn.example.com/app.js"></script>
    #|  <!-- ok: html-script-missing-sri -->
    #|  <script src="https://cdn.example.com/app.js" integrity="sha384-abc"></script>
    #|  <!-- ok: html-script-missing-sri -->
    #|  <script src="/static/app.js"></script>
    #|</body>
    #|</html>
  let loaded = @rules.load(yaml, [@html.html])
  assert_eq(loaded.errors.length(), 0)
  assert_eq(loaded.rules.length(), 3)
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
