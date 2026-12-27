///|
fn parse(code : String) -> @lint.SyntaxTree {
  let grammar = @embedded_template.embedded_template
    .grammar_for_path("index.erb")
    .unwrap()
  @lint.SyntaxTree::parse(
    @embedded_template.embedded_template,
    grammar,
    @utf8.encode(code),
  ).unwrap()
}

///|
fn rule(pattern : String, fix? : String) -> @lint.Rule raise {
  {
    id: "test",
    message: "",
    severity: Error,
    language: @embedded_template.embedded_template,
    body: Search(
      Pattern(
        @lint.Pattern::compile(@embedded_template.embedded_template, pattern),
      ),
    ),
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
  try
    @lint.Pattern::compile(@embedded_template.embedded_template, pattern)
  catch {
    PatternError(message~, offset~) => (message, offset)
  } noraise {
    _ => ("no error", -1)
  }
}

///|
test "extensions aliases and directives" {
  assert_true(
    @embedded_template.embedded_template.grammar_for_path("view.ejs") is Some(_),
  )
  assert_true(@embedded_template.embedded_template.is_named("erb"))
  assert_true(@embedded_template.embedded_template.is_named("ejs"))
  assert_true(
    @embedded_template.embedded_template.is_named("embedded-template"),
  )
  let tmpl =
    #|<h1><%= user.name %></h1>
    #|<div><%- rawHtml %></div>
    #|<p><%== rawRuby %></p>
    #|<% if admin %>
    #|  <span>ok</span>
    #|<% end %>
  check("<%= $X %>", tmpl, ["<%= user.name %>"])
  check("<%- $X %>", tmpl, ["<%- rawHtml %>"])
  check("<%== $X %>", tmpl, ["<%== rawRuby %>"])
  check("<% $_ %>", tmpl, ["<% if admin %>", "<% end %>"])
  check("<% if admin %>...<% end %>", tmpl, [
    "<% if admin %>\n  <span>ok</span>\n<% end %>",
  ])
}

///|
test "strings metavariables and comments" {
  let tmpl =
    #|<%= "http://insecure.example" %>
    #|<%= 'https://secure.example' %>
    #|<%= user_name %>
    #|<%# TODO: remove debug %>
  check("<%= \"=~/^http:\\/\\//\" %>", tmpl, [
    "<%= \"http://insecure.example\" %>",
  ])
  check("<%= \"...\" %>", tmpl, [
    "<%= \"http://insecure.example\" %>", "<%= 'https://secure.example' %>",
  ])
  check("<%= \"$S\" %>", "<%= \"hello\" %>", ["<%= \"hello\" %>"])
  check("<%# $NOTE %>", tmpl, ["<%# TODO: remove debug %>"])
  check("<%= $X %>...<%= $X %>", "<%= a %> middle <%= a %>", [
    "<%= a %> middle <%= a %>",
  ])
}

///|
test "autofix" {
  assert_eq(
    fixed("<%- $X %>", "<%= $X %>", "<p><%- user.bio %></p>"),
    "<p><%=  user.bio  %></p>",
  )
}

///|
test "xss security rules" {
  let tmpl =
    #|<div><%= raw(params[:q]) %></div>
    #|<div><%= params[:bio].html_safe %></div>
    #|<div><%= params[:safe] %></div>
    #|<div><%- req.query.name %></div>
  let erb_raw : @lint.Rule = {
    id: "erb-unescaped-raw",
    message: "Avoid raw/html_safe output in ERB templates",
    severity: Error,
    language: @embedded_template.embedded_template,
    body: Search(
      All(
        positive=[
          Pattern(
            @lint.Pattern::compile(
              @embedded_template.embedded_template, "<%= $EXPR %>",
            ),
          ),
        ],
        negative=[],
        negative_regexes=[],
        comparisons=[],
        metavariable_patterns=[],
        focus=[],
        conditions=[
          @lint.MetavariableRegex::new("$EXPR", ".*\\b(raw|html_safe)\\b").unwrap(),
        ],
      ),
    ),
    fix: None,
    fix_regex: None,
    metadata: Json::null(),
    paths: @lint.PathFilter::all(),
  }
  let tree = parse(tmpl)
  let report = @lint.check_file(tree, [erb_raw])
  @debug.assert_eq(report.findings.map(f => tree.source.text(f.start, f.end)), [
    "<%= raw(params[:q]) %>", "<%= params[:bio].html_safe %>",
  ])
}

///|
test "invalid patterns" {
  assert_true(pattern_error("").0 is "the pattern is empty")
  assert_true(pattern_error("...").0 is "a pattern cannot be just an ellipsis")
  assert_true(
    pattern_error("<%= $x %>").0
    is "invalid metavariable: the name must match [A-Z_][A-Z_0-9]*",
  )
}

///|
test "yaml rule suite" {
  let yaml =
    #|rules:
    #|  - id: erb-unescaped-output
    #|    message: Avoid unescaped template output to prevent XSS
    #|    severity: ERROR
    #|    languages: [embedded_template]
    #|    pattern-either:
    #|      - pattern: "<%- $EXPR %>"
    #|      - pattern: "<%== $EXPR %>"
    #|    fix: "<%= $EXPR %>"
    #|  - id: erb-raw-or-html-safe
    #|    message: Avoid raw() and .html_safe on dynamic template values
    #|    severity: ERROR
    #|    languages: [embedded_template]
    #|    patterns:
    #|      - pattern: "<%= $EXPR %>"
    #|      - metavariable-regex:
    #|          metavariable: $EXPR
    #|          regex: '.*\b(raw|html_safe)\b'
    #|  - id: erb-plaintext-http-output
    #|    message: Prefer HTTPS over plaintext HTTP URLs
    #|    severity: WARNING
    #|    languages: [embedded_template]
    #|    pattern: '<%= "=~/^http:\/\//" %>'
  let target =
    #|<%# ruleid: erb-unescaped-output %>
    #|<div><%- user.bio %></div>
    #|<%# ruleid: erb-unescaped-output %>
    #|<div><%== user.bio %></div>
    #|<%# ok: erb-unescaped-output %>
    #|<div><%= user.bio %></div>
    #|
    #|<%# ruleid: erb-raw-or-html-safe %>
    #|<p><%= raw(params[:q]) %></p>
    #|<%# ruleid: erb-raw-or-html-safe %>
    #|<p><%= params[:bio].html_safe %></p>
    #|<%# ok: erb-raw-or-html-safe %>
    #|<p><%= params[:safe] %></p>
    #|
    #|<%# ruleid: erb-plaintext-http-output %>
    #|<a href="<%= "http://example.com" %>">link</a>
    #|<%# ok: erb-plaintext-http-output %>
    #|<a href="<%= "https://example.com" %>">link</a>
  let loaded = @rules.load(yaml, [@embedded_template.embedded_template])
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
