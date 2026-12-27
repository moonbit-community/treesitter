///|
fn parse(code : String) -> @lint.SyntaxTree {
  let grammar = @toml.toml.grammar_for_path("Cargo.toml").unwrap()
  @lint.SyntaxTree::parse(@toml.toml, grammar, @utf8.encode(code)).unwrap()
}

///|
fn rule(pattern : String, fix? : String) -> @lint.Rule raise {
  {
    id: "test",
    message: "",
    severity: Error,
    language: @toml.toml,
    body: Search(Pattern(@lint.Pattern::compile(@toml.toml, pattern))),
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
  try @lint.Pattern::compile(@toml.toml, pattern) catch {
    PatternError(message~, offset~) => (message, offset)
  } noraise {
    _ => ("no error", -1)
  }
}

///|
test "tables pairs and numbers" {
  let doc =
    #|[package]
    #|name = "demo"
    #|version = "0.1.0"
    #|port = 0x1F90
    #|debug = true
    #|tags = ["web", "api", "v1"]
  check("debug = true", doc, ["debug = true"])
  check("port = 8080", doc, ["port = 0x1F90"])
  check("tags = [..., \"api\", ...]", doc, ["tags = [\"web\", \"api\", \"v1\"]"])
  // Unordered table keys with and without ellipses.
  check("[package]\ndebug = true\nname = \"demo\"", doc, [doc])
  check("[package]\n...\ndebug = true\n...", doc, [doc])
  // Inline tables match keys in any order.
  let deps =
    #|[dependencies]
    #|foo = { branch = "main", git = "http://git.example/foo.git" }
    #|bar = { version = "1.2.3" }
  check("{ git = \"...\", branch = \"main\" }", deps, [
    "{ branch = \"main\", git = \"http://git.example/foo.git\" }",
  ])
  check("{ git = \"=~/^http:\\/\\//\", ... }", deps, [
    "{ branch = \"main\", git = \"http://git.example/foo.git\" }",
  ])
}

///|
test "metavariables and string patterns" {
  let doc =
    #|url = "http://insecure.example.com"
    #|alt = 'http://literal.example.com'
    #|ok = "https://secure.example.com"
    #|"quoted-key" = "value"
  check("$K = \"=~/^http:\\/\\//\"", doc, [
    "url = \"http://insecure.example.com\"", "alt = 'http://literal.example.com'",
  ])
  check("$_ = \"...\"", doc, [
    "url = \"http://insecure.example.com\"", "alt = 'http://literal.example.com'",
    "ok = \"https://secure.example.com\"", "\"quoted-key\" = \"value\"",
  ])
  check("$K = \"$V\"", "a = \"hello\"\nb = 42", ["a = \"hello\""])
  check("url = ...", doc, ["url = \"http://insecure.example.com\""])
  check("[$SECTION]\ndebug = true", "[server]\ndebug = true\nport = 80", [
    "[server]\ndebug = true\nport = 80",
  ])
}

///|
test "autofix" {
  assert_eq(
    fixed(
      "verify_tls = false", "verify_tls = true", "[client]\nverify_tls = false\n",
    ),
    "[client]\nverify_tls = true\n",
  )
}

///|
test "config security rules" {
  let cargo =
    #|[package]
    #|name = "app"
    #|
    #|[dependencies]
    #|unsafe_dep = { git = "http://example.com/repo.git", branch = "main" }
    #|pinned_dep = { git = "https://example.com/repo.git", rev = "abc123" }
    #|wild_dep = "*"
    #|
    #|[profile.release]
    #|debug = true
  // Wildcard dependency version.
  check("$DEP = \"*\"", cargo, ["wild_dep = \"*\""])
  // Insecure HTTP git URL.
  check("git = \"=~/^http:\\/\\//\"", cargo, [
    "git = \"http://example.com/repo.git\"",
  ])
  // Debug info enabled in release profile.
  let release_debug : @lint.Rule = {
    id: "release-debug-enabled",
    message: "Disable debug info in release profile",
    severity: Warning,
    language: @toml.toml,
    body: Search(
      All(
        positive=[
          Inside(@lint.Pattern::compile(@toml.toml, "[profile.release]\n...")),
          Pattern(@lint.Pattern::compile(@toml.toml, "debug = true")),
        ],
        negative=[],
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
  let tree = parse(cargo)
  let report = @lint.check_file(tree, [release_debug])
  @debug.assert_eq(report.findings.map(f => tree.source.text(f.start, f.end)), [
    "debug = true",
  ])
}

///|
test "invalid patterns" {
  assert_true(pattern_error("").0 is "the pattern is empty")
  assert_true(pattern_error("...").0 is "a pattern cannot be just an ellipsis")
  assert_true(
    pattern_error("[unclosed").0 is "the pattern is not valid toml code",
  )
}

///|
test "yaml rule suite" {
  let yaml =
    #|rules:
    #|  - id: toml-wildcard-dependency
    #|    message: Pin dependency versions instead of using a wildcard
    #|    severity: WARNING
    #|    languages: [toml]
    #|    pattern: '$DEP = "*"'
    #|  - id: toml-http-git-source
    #|    message: Use HTTPS or SSH instead of plaintext HTTP for git dependencies
    #|    severity: WARNING
    #|    languages: [toml]
    #|    pattern: 'git = "=~/^http:\/\//"'
    #|  - id: toml-release-debug-enabled
    #|    message: Disable debug symbols in the release profile
    #|    severity: WARNING
    #|    languages: [toml]
    #|    patterns:
    #|      - pattern-inside: |
    #|          [profile.release]
    #|          ...
    #|      - pattern: "debug = true"
    #|    fix: "debug = false"
  let target =
    #|[package]
    #|name = "demo"
    #|version = "0.1.0"
    #|
    #|[dependencies]
    #|# ruleid: toml-wildcard-dependency
    #|any_pkg = "*"
    #|# ok: toml-wildcard-dependency
    #|pinned_pkg = "1.2.3"
    #|# ruleid: toml-http-git-source
    #|insecure_git = { git = "http://git.example.com/lib.git", branch = "main" }
    #|# ok: toml-http-git-source
    #|secure_git = { git = "https://git.example.com/lib.git", rev = "abc123" }
    #|
    #|[profile.release]
    #|# ruleid: toml-release-debug-enabled
    #|debug = true
    #|
    #|[profile.dev]
    #|# ok: toml-release-debug-enabled
    #|debug = true
  let loaded = @rules.load(yaml, [@toml.toml])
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
