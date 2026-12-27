///|
/// The code that `pattern` matches in `code`, in order.
fn matches(pattern : String, code : String) -> Array[String] raise {
  let tree = parse(code)
  assert_eq(tree.errors.length(), 0)
  let report = @lint.check_file(tree, [rule(pattern)])
  assert_eq(report.abandoned.length(), 0)
  report.findings.map(f => tree.source.text(f.start, f.end))
}

///|
fn parse(code : String) -> @lint.SyntaxTree {
  let grammar = @bash.bash.grammar_for_path("a.sh").unwrap()
  @lint.SyntaxTree::parse(@bash.bash, grammar, @utf8.encode(code)).unwrap()
}

///|
fn rule(pattern : String, fix? : String) -> @lint.Rule raise {
  {
    id: "test",
    message: "",
    severity: Error,
    language: @bash.bash,
    body: Search(Pattern(@lint.Pattern::compile(@bash.bash, pattern))),
    fix,
    fix_regex: None,
    metadata: Json::null(),
    paths: @lint.PathFilter::all(),
  }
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
  try @lint.Pattern::compile(@bash.bash, pattern) catch {
    PatternError(message~, offset~) => (message, offset)
  } noraise {
    _ => ("no error", -1)
  }
}

///|
test "language metadata" {
  assert_true(@bash.bash.is_named("bash"))
  assert_true(@bash.bash.is_named("sh"))
  assert_true(@bash.bash.is_named("shell"))
  assert_false(@bash.bash.is_named("python"))
  assert_true(@bash.bash.grammar_for_path("deploy.sh") is Some(_))
  assert_true(@bash.bash.grammar_for_path("deploy.bash") is Some(_))
  assert_true(@bash.bash.grammar_for_path("deploy.zsh") is None)
}

///|
test "commands, metavariables and shell variables" {
  // `$X` matches shell variables, quoted variables, command substitutions, and words.
  check("eval $X", "eval $cmd\neval \"$cmd\"\neval $(get_cmd)\neval echo", [
    "eval $cmd", "eval \"$cmd\"", "eval $(get_cmd)", "eval echo",
  ])
  check("rm -rf $X", "rm -rf $DIR\nrm -rf \"/tmp/a\"\nrm -r $DIR", [
    "rm -rf $DIR", "rm -rf \"/tmp/a\"",
  ])
  check("cp $X $X", "cp a a\ncp a b\ncp $f $f", ["cp a a", "cp $f $f"])
  check("cp $_ $_", "cp a b", ["cp a b"])
  check("$CMD --version", "git --version\nnode --version\necho hi", [
    "git --version", "node --version",
  ])
  check("IFS=$X", "IFS=\",\"\nIFS=:\nPATH=/usr/bin", ["IFS=\",\"", "IFS=:"])
}

///|
test "pipelines and ellipses" {
  let code =
    #|curl -fsSL https://example.com/install.sh | bash
    #|curl https://example.com/a.sh | bash -s -- --yes
    #|curl https://example.com/a.sh -o a.sh
    #|wget -qO- https://example.com/a.sh | sh
  check("curl ... | bash", code, [
    "curl -fsSL https://example.com/install.sh | bash",
  ])
  check("curl ... | bash ...", code, [
    "curl https://example.com/a.sh | bash -s -- --yes",
  ])
  check("echo ...", "echo a\necho a b c\nprintf a", ["echo a", "echo a b c"])
  check("echo $...ARGS end", "echo a b end\necho end\necho a b", [
    "echo a b end", "echo end",
  ])
  check("cat $FILE | $CMD ...", "cat foo.txt | grep bar\ngrep bar < foo.txt", [
    "cat foo.txt | grep bar",
  ])
  // Command substitutions with `$(...)` work cleanly in patterns.
  check("eval $(curl ...)", "eval $(curl -s https://example.com)\neval ok", [
    "eval $(curl -s https://example.com)",
  ])
}

///|
test "strings and literals" {
  // `"..."` matches static double-quoted and single-quoted strings, not expanded ones.
  check(
    "echo \"...\"",
    "echo \"hello\"\necho 'world'\necho \"$user\"\necho plain",
    ["echo \"hello\"", "echo 'world'"],
  )
  check("echo \"=~/^http:\\/\\//\"", "echo \"http://a\"\necho \"https://a\"", [
    "echo \"http://a\"",
  ])
  check(
    "cmp \"$S\" \"$S\"",
    "cmp \"a\" \"a\"\ncmp \"a\" \"b\"\ncmp 'a' \"a\"",
    ["cmp \"a\" \"a\"", "cmp 'a' \"a\""],
  )
  // Single-quoted `'$X'` in a pattern is literal, not a metavariable.
  check("echo '$X'", "echo '$X'\necho 'foo'", ["echo '$X'"])
  // Arithmetic numbers.
  check("(( $X == 16 ))", "(( a == 16 ))\n(( a == 0x10 ))\n(( a == 17 ))", [
    "(( a == 16 ))", "(( a == 0x10 ))",
  ])
}

///|
test "statements, control flow and functions" {
  let code =
    #|tmp=$(mktemp)
    #|echo hi > "$tmp"
    #|cat "$tmp"
    #|rm "$tmp"
  check("$X=$(mktemp)\n...\nrm $Y", code, [
    "tmp=$(mktemp)\necho hi > \"$tmp\"\ncat \"$tmp\"\nrm \"$tmp\"",
  ])
  let ctrl =
    #|if test -f a; then
    #|  echo found
    #|else
    #|  echo missing
    #|fi
    #|
    #|for f in *.txt; do
    #|  echo "$f"
    #|done
    #|
    #|while read -r line; do
    #|  echo "$line"
    #|done
  check("if test -f $F; then\n  echo found\nfi", ctrl, [
    "if test -f a; then\n  echo found\nelse\n  echo missing\nfi",
  ])
  check("for $X in ...", ctrl, ["for f in *.txt; do\n  echo \"$f\"\ndone"])
  check("while read -r $X", ctrl, [
    "while read -r line; do\n  echo \"$line\"\ndone",
  ])
  // Case items match in any order.
  let cs =
    #|case "$1" in
    #|  start) run ;;
    #|  stop) halt ;;
    #|esac
  check("case $X in\n  stop) halt ;;\nesac", cs, [cs])
  // Optional `function` keyword.
  let fns =
    #|function greet() {
    #|  echo hi
    #|}
    #|bye() {
    #|  echo bye
    #|}
  check("$F() { ...; }", fns, [
    "function greet() {\n  echo hi\n}", "bye() {\n  echo bye\n}",
  ])
}

///|
test "autofix" {
  assert_eq(
    fixed(
      "cat $FILE | grep $PAT", "grep $PAT < $FILE", "cat data.txt | grep foo",
    ),
    "grep foo < data.txt",
  )
  assert_eq(
    fixed("old $...ARGS", "fresh $...ARGS", "old -a -b c"),
    "fresh -a -b c",
  )
}

///|
test "semgrep-inspired rules" {
  let yaml =
    #|rules:
    #|  - id: curl-pipe-shell
    #|    message: Avoid piping downloaded content directly into a shell
    #|    severity: ERROR
    #|    languages: [bash]
    #|    pattern-either:
    #|      - pattern: curl ... | bash
    #|      - pattern: curl ... | bash ...
    #|      - pattern: curl ... | sh
    #|      - pattern: curl ... | sh ...
    #|  - id: dynamic-eval
    #|    message: Avoid passing dynamic values to `eval`
    #|    severity: ERROR
    #|    languages: [bash]
    #|    patterns:
    #|      - pattern: eval $X
    #|      - pattern-not: eval "..."
    #|  - id: dangerous-rm-rf
    #|    message: Avoid `rm -rf` with a dynamic target path
    #|    severity: WARNING
    #|    languages: [bash]
    #|    patterns:
    #|      - pattern: rm -rf $X
    #|      - pattern-not: rm -rf "..."
    #|  - id: global-ifs-assignment
    #|    message: Avoid modifying global `IFS`; scope it to a single command instead
    #|    severity: WARNING
    #|    languages: [bash]
    #|    pattern: IFS=$X
    #|  - id: useless-cat-pipe
    #|    message: Avoid piping a single file from `cat`; use input redirection instead
    #|    severity: INFO
    #|    languages: [bash]
    #|    pattern: cat $FILE | $CMD ...
  let code =
    #|#!/usr/bin/env bash
    #|
    #|# ruleid: curl-pipe-shell
    #|curl -fsSL https://example.com/install.sh | bash
    #|
    #|# ok: curl-pipe-shell
    #|curl -fsSL https://example.com/install.sh -o install.sh
    #|
    #|# ruleid: dynamic-eval
    #|eval "$USER_CMD"
    #|
    #|# ruleid: dynamic-eval
    #|eval $USER_CMD
    #|
    #|# ok: dynamic-eval
    #|eval "echo hello"
    #|
    #|# ruleid: dangerous-rm-rf
    #|rm -rf $BUILD_DIR
    #|
    #|# ok: dangerous-rm-rf
    #|rm -rf "/tmp/safe-build"
    #|
    #|# ruleid: global-ifs-assignment
    #|IFS=","
    #|
    #|# ruleid: useless-cat-pipe
    #|cat data.txt | grep pattern
    #|
    #|# ok: useless-cat-pipe
    #|grep pattern < data.txt
  let file = @rules.load(yaml, [@bash.bash])
  @debug.assert_eq(file.errors, [])
  assert_eq(file.rules.length(), 5)
  let tree = parse(code)
  assert_eq(tree.errors.length(), 0)
  let report = @lint.check_file(tree, file.rules)
  assert_eq(report.abandoned.length(), 0)
  let ann = @lint.annotations(tree.source)
  for r in file.rules {
    @debug.assert_eq(
      @lint.compare_annotations(r.id, ann, tree.source, report.findings).length(),
      0,
    )
  }
}

///|
test "invalid patterns" {
  assert_true(pattern_error("if (").0 is "the pattern is not valid bash code")
  assert_true(pattern_error("").0 is "the pattern is empty")
  assert_true(pattern_error("...").0 is "a pattern cannot be just an ellipsis")
  assert_true(
    pattern_error("echo $x").0
    is "invalid metavariable: the name must match [A-Z_][A-Z_0-9]*",
  )
  assert_true(
    pattern_error("a$X").0 is "a metavariable or `...` is used inside a token",
  )
}
