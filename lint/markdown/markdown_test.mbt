///|
fn parse(code : String) -> @lint.SyntaxTree {
  let grammar = @markdown.markdown.grammar_for_path("README.md").unwrap()
  @lint.SyntaxTree::parse(@markdown.markdown, grammar, @utf8.encode(code)).unwrap()
}

///|
fn rule(pattern : String, fix? : String) -> @lint.Rule raise {
  {
    id: "test",
    message: "",
    severity: Error,
    language: @markdown.markdown,
    body: Search(Pattern(@lint.Pattern::compile(@markdown.markdown, pattern))),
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
  try @lint.Pattern::compile(@markdown.markdown, pattern) catch {
    PatternError(message~, offset~) => (message, offset)
  } noraise {
    _ => ("no error", -1)
  }
}

///|
test "headings code blocks and lists" {
  assert_true(@markdown.markdown.grammar_for_path("doc.markdown") is Some(_))
  assert_true(@markdown.markdown.is_named("md"))
  let doc =
    #|# Title
    #|
    #|Intro paragraph.
    #|
    #|```bash
    #|echo hi
    #|```
    #|
    #|```
    #|plain code
    #|```
    #|
    #|- [ ] todo item
    #|- [x] done item
    #|
  check("# $TITLE", doc, ["# Title\n"])
  check("```$LANG\n$CODE\n```", doc, ["```bash\necho hi\n```\n"])
  // Fenced code block without a language tag.
  check("```\n$CODE\n```", doc, ["```\nplain code\n```\n"])
  check("- [ ] $TASK", doc, ["- [ ] todo item\n"])
  check("- [x] $_", doc, ["- [x] done item\n"])
}

///|
test "link reference definitions and strings" {
  let doc =
    #|[docs]: http://insecure.example/docs "API Docs"
    #|[home]: https://secure.example/home
    #|
  check("[docs]: $URL", doc, [
    "[docs]: http://insecure.example/docs \"API Docs\"\n",
  ])
  check("[home]: $URL", doc, ["[home]: https://secure.example/home\n"])
  check("[docs]: $URL \"...\"", doc, [
    "[docs]: http://insecure.example/docs \"API Docs\"\n",
  ])
  check("[docs]: $URL \"=~/API/\"", doc, [
    "[docs]: http://insecure.example/docs \"API Docs\"\n",
  ])
}

///|
test "autofix" {
  assert_eq(
    fixed("```\n$CODE\n```", "```text\n$CODE```", "```\nhello\n```\n"),
    "```text\nhello\n```",
  )
}

///|
test "documentation lint rules" {
  let doc =
    #|# Guide
    #|
    #|```sh
    #|curl http://example.com/setup.sh | sh
    #|```
    #|
    #|```sh
    #|echo safe
    #|```
    #|
    #|<script>alert(1)</script>
  let curl_sh : @lint.Rule = {
    id: "md-curl-pipe-sh",
    message: "Avoid documenting curl | sh install commands",
    severity: Warning,
    language: @markdown.markdown,
    body: Search(
      All(
        positive=[
          Pattern(
            @lint.Pattern::compile(@markdown.markdown, "```$LANG\n$CODE\n```"),
          ),
        ],
        negative=[],
        negative_regexes=[],
        comparisons=[],
        metavariable_patterns=[],
        focus=[],
        conditions=[
          @lint.MetavariableRegex::new("$CODE", "curl.*\\|\\s*(ba)?sh").unwrap(),
        ],
      ),
    ),
    fix: None,
    fix_regex: None,
    metadata: Json::null(),
    paths: @lint.PathFilter::all(),
  }
  let tree = parse(doc)
  let report = @lint.check_file(tree, [curl_sh])
  @debug.assert_eq(report.findings.map(f => tree.source.text(f.start, f.end)), [
    "```sh\ncurl http://example.com/setup.sh | sh\n```\n",
  ])
}

///|
test "invalid patterns" {
  assert_true(pattern_error("").0 is "the pattern is empty")
  assert_true(pattern_error("...").0 is "a pattern cannot be just an ellipsis")
}

///|
test "yaml rule suite" {
  let yaml =
    #|rules:
    #|  - id: md-missing-code-language
    #|    message: Specify a language identifier on fenced code blocks
    #|    severity: INFO
    #|    languages: [markdown]
    #|    pattern: |
    #|      ```
    #|      $CODE
    #|      ```
    #|  - id: md-curl-pipe-sh
    #|    message: Avoid documenting curl | sh installation commands
    #|    severity: WARNING
    #|    languages: [markdown]
    #|    patterns:
    #|      - pattern: |
    #|          ```$LANG
    #|          $CODE
    #|          ```
    #|      - metavariable-regex:
    #|          metavariable: $CODE
    #|          regex: '.*curl.*\|\s*(ba)?sh'
    #|  - id: md-http-link-reference
    #|    message: Prefer HTTPS over plaintext HTTP in reference links
    #|    severity: WARNING
    #|    languages: [markdown]
    #|    patterns:
    #|      - pattern: "[docs]: $URL"
    #|      - metavariable-regex:
    #|          metavariable: $URL
    #|          regex: '^http://'
  let target =
    #|# Installation
    #|
    #|<!-- ruleid: md-missing-code-language -->
    #|```
    #|plain block without language
    #|```
    #|
    #|<!-- ok: md-missing-code-language -->
    #|```text
    #|explicit text block
    #|```
    #|
    #|<!-- ruleid: md-curl-pipe-sh -->
    #|```sh
    #|curl -sSL http://example.com/install.sh | sh
    #|```
    #|
    #|<!-- ok: md-curl-pipe-sh -->
    #|```sh
    #|echo "safe command"
    #|```
    #|
    #|<!-- ruleid: md-http-link-reference -->
    #|[docs]: http://example.com/docs "Docs"
    #|<!-- ok: md-http-link-reference -->
    #|[docs]: https://example.com/docs "Docs"
    #|
  let loaded = @rules.load(yaml, [@markdown.markdown])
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
