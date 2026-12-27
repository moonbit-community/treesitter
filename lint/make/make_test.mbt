///|
fn parse(code : String) -> @lint.SyntaxTree {
  let grammar = @make.make.grammar_for_path("Makefile").unwrap()
  @lint.SyntaxTree::parse(@make.make, grammar, @utf8.encode(code)).unwrap()
}

///|
fn rule(pattern : String, fix? : String) -> @lint.Rule raise {
  {
    id: "test",
    message: "",
    severity: Error,
    language: @make.make,
    body: Search(Pattern(@lint.Pattern::compile(@make.make, pattern))),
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
  try @lint.Pattern::compile(@make.make, pattern) catch {
    PatternError(message~, offset~) => (message, offset)
  } noraise {
    _ => ("no error", -1)
  }
}

///|
test "extensions and exact filenames" {
  assert_true(@make.make.grammar_for_path("Makefile") is Some(_))
  assert_true(@make.make.grammar_for_path("dir/Makefile") is Some(_))
  assert_true(@make.make.grammar_for_path("GNUmakefile") is Some(_))
  assert_true(@make.make.grammar_for_path("rules.mk") is Some(_))
  assert_true(@make.make.grammar_for_path("README.md") is None)
  assert_true(@make.make.is_named("makefile"))
}

///|
test "variables rules and functions" {
  let mk =
    #|CC = gcc
    #|CFLAGS := -Wall -O2
    #|VERSION := $(shell git describe --tags)
    #|
    #|.PHONY: all clean
    #|all: main.o
    #|	$(CC) $(CFLAGS) -o app main.o
    #|clean:
    #|	@rm -f app main.o
  check("$VAR = $VAL", mk, ["CC = gcc\n"])
  check("$VAR := $VAL", mk, [
    "CFLAGS := -Wall -O2\n", "VERSION := $(shell git describe --tags)\n\n",
  ])
  check("$(shell $CMD)", mk, ["$(shell git describe --tags)"])
  check("$($V)", mk, ["$(CC)", "$(CFLAGS)"])
  check(".PHONY: ...", mk, [".PHONY: all clean\n"])
  // Optional prerequisites and recipes on rules.
  check("all:", mk, ["all: main.o\n\t$(CC) $(CFLAGS) -o app main.o\n"])
  // Recipe shell commands match regardless of `@` / `-` / `+` prefixes.
  check("rm -f app main.o", mk, ["rm -f app main.o"])
}

///|
test "metavariables ellipses and strings" {
  let mk =
    #|include common.mk
    #|-include local.mk
    #|MSG = "http://insecure.example/bin"
    #|OK = "https://secure.example/bin"
    #|$(eval $(call make-rule,foo))
  check("include $FILE", mk, ["include common.mk\n"])
  check("$(eval $EXPR)", mk, ["$(eval $(call make-rule,foo))"])
  check("$K = \"=~/^http:\\/\\//\"", mk, [
    "MSG = \"http://insecure.example/bin\"\n",
  ])
  check("$_ = \"...\"", mk, [
    "MSG = \"http://insecure.example/bin\"\n", "OK = \"https://secure.example/bin\"\n",
  ])
  check("include $FILE\n...\n$K = \"=~/^https:/\"", mk, [
    "include common.mk\n-include local.mk\nMSG = \"http://insecure.example/bin\"\nOK = \"https://secure.example/bin\"\n",
  ])
}

///|
test "autofix" {
  assert_eq(fixed("CC = $VAL", "CC := $VAL\n", "CC = gcc\n"), "CC := gcc\n")
}

///|
test "security and build hygiene rules" {
  let mk =
    #|FETCH := $(shell curl -sSL http://example.com/install.sh | sh)
    #|SAFE := $(shell date +%Y)
    #|
    #|install:
    #|	curl -s http://example.com/a | bash
    #|	echo done
  let pipe_to_shell : @lint.Rule = {
    id: "make-shell-pipe-sh",
    message: "Avoid piping remote scripts directly to a shell",
    severity: Error,
    language: @make.make,
    body: Search(
      All(
        positive=[Pattern(@lint.Pattern::compile(@make.make, "$(shell $CMD)"))],
        negative=[],
        negative_regexes=[],
        comparisons=[],
        metavariable_patterns=[],
        focus=[],
        conditions=[
          @lint.MetavariableRegex::new("$CMD", ".*curl.*\\|\\s*(ba)?sh").unwrap(),
        ],
      ),
    ),
    fix: None,
    fix_regex: None,
    metadata: Json::null(),
    paths: @lint.PathFilter::all(),
  }
  let tree = parse(mk)
  assert_eq(tree.errors.length(), 0)
  check("$(shell $CMD)", mk, [
    "$(shell curl -sSL http://example.com/install.sh | sh)", "$(shell date +%Y)",
  ])
  let report = @lint.check_file(tree, [pipe_to_shell])
  @debug.assert_eq(report.findings.map(f => tree.source.text(f.start, f.end)), [
    "$(shell curl -sSL http://example.com/install.sh | sh)",
  ])
}

///|
test "invalid patterns" {
  assert_true(pattern_error("").0 is "the pattern is empty")
  assert_true(pattern_error("...").0 is "a pattern cannot be just an ellipsis")
  assert_true(
    pattern_error("$(shell unclosed").0 is "the pattern is not valid make code",
  )
}

///|
test "yaml rule suite" {
  let yaml =
    #|rules:
    #|  - id: make-shell-pipe-sh
    #|    message: Avoid piping remote scripts directly into a shell
    #|    severity: ERROR
    #|    languages: [make]
    #|    patterns:
    #|      - pattern: "$(shell $CMD)"
    #|      - metavariable-regex:
    #|          metavariable: $CMD
    #|          regex: '.*curl.*\|\s*(ba)?sh'
    #|  - id: make-eval-call
    #|    message: Audit dynamic $(eval ...) calls in Makefiles
    #|    severity: WARNING
    #|    languages: [make]
    #|    pattern: "$(eval $EXPR)"
    #|  - id: make-insecure-http-url
    #|    message: Prefer HTTPS over plaintext HTTP in Makefile variables
    #|    severity: WARNING
    #|    languages: [make]
    #|    pattern: '$VAR = "=~/^http:\/\//"'
  let target =
    #|# ruleid: make-shell-pipe-sh
    #|BOOTSTRAP := $(shell curl -sSL http://example.com/install.sh | sh)
    #|# ok: make-shell-pipe-sh
    #|TODAY := $(shell date +%Y-%m-%d)
    #|
    #|# ruleid: make-insecure-http-url
    #|DOWNLOAD_URL = "http://example.com/archive.tar.gz"
    #|# ok: make-insecure-http-url
    #|SAFE_URL = "https://example.com/archive.tar.gz"
    #|
    #|# ruleid: make-eval-call
    #|$(eval $(call make-target,app))
  let loaded = @rules.load(yaml, [@make.make])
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
