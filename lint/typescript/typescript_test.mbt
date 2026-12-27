///|
fn parse(code : String, path~ : String = "a.ts") -> @lint.SyntaxTree {
  let grammar = @typescript.typescript.grammar_for_path(path).unwrap()
  @lint.SyntaxTree::parse(@typescript.typescript, grammar, @utf8.encode(code)).unwrap()
}

///|
fn rule(pattern : String, fix? : String) -> @lint.Rule raise {
  {
    id: "test",
    message: "",
    severity: Error,
    language: @typescript.typescript,
    body: Search(
      Pattern(@lint.Pattern::compile(@typescript.typescript, pattern)),
    ),
    fix,
    fix_regex: None,
    metadata: Json::null(),
    paths: @lint.PathFilter::all(),
  }
}

///|
fn matches(
  pattern : String,
  code : String,
  path~ : String = "a.ts",
) -> Array[String] raise {
  let tree = parse(code, path~)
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
  path~ : String = "a.ts",
  loc~ : SourceLoc,
) -> Unit raise {
  @debug.assert_eq(matches(pattern, code, path~), expected, loc~)
}

///|
fn fixed(pattern : String, fix : String, code : String) -> String raise {
  let tree = parse(code)
  let report = @lint.check_file(tree, [rule(pattern, fix~)])
  @utf8.decode_lossy(@lint.apply_fixes(tree.source, report.findings).0)
}

///|
fn pattern_error(pattern : String) -> (String, Int32) {
  try @lint.Pattern::compile(@typescript.typescript, pattern) catch {
    PatternError(message~, offset~) => (message, offset)
  } noraise {
    _ => ("no error", -1)
  }
}

///|
test "language metadata and extensions" {
  assert_true(@typescript.typescript.is_named("typescript"))
  assert_true(@typescript.typescript.is_named("ts"))
  assert_true(@typescript.typescript.is_named("TSX"))
  assert_true(!@typescript.typescript.is_named("javascript"))
  assert_true(@typescript.typescript.grammar_for_path("app.ts") is Some(_))
  assert_true(@typescript.typescript.grammar_for_path("mod.mts") is Some(_))
  assert_true(@typescript.typescript.grammar_for_path("lib.cts") is Some(_))
  assert_true(@typescript.typescript.grammar_for_path("App.tsx") is Some(_))
  assert_true(@typescript.typescript.grammar_for_path("app.js") is None)
}

///|
test "metavariables and typescript types" {
  check("$X === $X", "const ok: boolean = a === a; const no = a === b;", [
    "a === a",
  ])
  // Type annotations on variables, calls, and parameters are optional unless specified.
  check("const $X = $Y", "const a: number = 1; const b = 2;", [
    "const a: number = 1;", "const b = 2;",
  ])
  check("fetch($URL)", "fetch<User>(url); fetch(other);", [
    "fetch<User>(url)", "fetch(other)",
  ])
  check(
    "function $F($X) { ... }",
    "function id<T>(x: T): T { return x; }\nasync function run(y: string): Promise<void> {}",
    [
      "function id<T>(x: T): T { return x; }", "async function run(y: string): Promise<void> {}",
    ],
  )
  // Type assertions (`as`, `satisfies`, `!`) are transparent to expression patterns,
  // while explicit `$X as any` matches assertions directly.
  check("eval($X)", "eval(raw as string); eval(raw!);", [
    "eval(raw as string)", "eval(raw!)",
  ])
  check("$X as any", "const a = x as any; const b = x as string;", ["x as any"])
}

///|
test "strings, literals, and ellipsis" {
  check("f(\"...\")", "f(\"a\"); f('b'); f(`c`); f(`d ${x}`); f(y);", [
    "f(\"a\")", "f('b')", "f(`c`)",
  ])
  check("f(\"=~/^https?:\\/\\//\")", "f('https://example.com'); f('/local');", [
    "f('https://example.com')",
  ])
  check("f(\"$S\", \"$S\")", "f('k', \"k\"); f('k', 'v');", ["f('k', \"k\")"])
  check("f(16)", "f(16); f(0x10); f(1_6); f(17);", [
    "f(16)", "f(0x10)", "f(1_6)",
  ])
  check("f($...ARGS, 3)", "f(1, 2, 3); f(1, 2);", ["f(1, 2, 3)"])
  check("[...$X]", "const xs: number[] = [...ys];", ["[...ys]"])
}

///|
test "interfaces, classes, switch, and tsx" {
  check(
    "interface $I { ... }",
    "interface User<T> extends Base { id: T; name: string; }",
    ["interface User<T> extends Base { id: T; name: string; }"],
  )
  check(
    "class $C { ... }",
    "class Service<T> implements Runner { private run(): void {} }",
    ["class Service<T> implements Runner { private run(): void {} }"],
  )
  check(
    "switch ($X) { case \"a\": break; }",
    "switch (k) { case 'b': break; case 'a': break; }",
    ["switch (k) { case 'b': break; case 'a': break; }"],
  )
  check("switch ($X)", "switch (k) { case 'a': break; }", [
    "switch (k) { case 'a': break; }",
  ])
  check(
    "<div dangerouslySetInnerHTML={{ __html: $X }} />",
    "const View = ({ html }: { html: string }) => <div dangerouslySetInnerHTML={{ __html: html }} />;",
    ["<div dangerouslySetInnerHTML={{ __html: html }} />"],
    path="View.tsx",
  )
  assert_eq(
    fixed("$C ? $A : $A", "$A", "const v: number = ok ? x : x;"),
    "const v: number = x;",
  )
}

///|
test "semgrep-style rules and annotations" {
  let yaml =
    #|rules:
    #|  - id: avoid-as-any
    #|    message: Avoid casting to `any`
    #|    severity: WARNING
    #|    languages: [typescript]
    #|    pattern: $X as any
    #|  - id: useless-ternary
    #|    message: Both branches of ternary return `$A`
    #|    severity: ERROR
    #|    languages: [typescript]
    #|    pattern: "$C ? $A : $A"
    #|    fix: $A
  let loaded = @rules.load(yaml, [@typescript.typescript])
  assert_eq(loaded.errors.length(), 0)
  assert_eq(loaded.rules.length(), 2)
  let code =
    #|// ruleid: avoid-as-any
    #|const a = input as any;
    #|// ok: avoid-as-any
    #|const b = input as unknown;
    #|// ruleid: useless-ternary
    #|const c = flag ? a : a;
    #|// ok: useless-ternary
    #|const d = flag ? a : b;
  let tree = parse(code)
  let report = @lint.check_file(tree, loaded.rules)
  let ann = @lint.annotations(tree.source)
  for r in loaded.rules {
    assert_eq(
      @lint.compare_annotations(r.id, ann, tree.source, report.findings).length(),
      0,
    )
  }
}

///|
test "rules suite" {
  let yaml =
    #|rules:
    #|  - id: avoid-as-any
    #|    message: Casting `$X` to `any` disables type checking
    #|    severity: WARNING
    #|    languages: [typescript]
    #|    pattern: $X as any
    #|  - id: identical-ternary-branches
    #|    message: Both branches of this ternary evaluate to `$VAL`
    #|    severity: ERROR
    #|    languages: [typescript]
    #|    pattern: "$COND ? $VAL : $VAL"
    #|    fix: $VAL
    #|  - id: bypass-angular-sanitizer
    #|    message: Bypassing Angular DOM sanitization risks XSS
    #|    severity: ERROR
    #|    languages: [typescript]
    #|    pattern-either:
    #|      - pattern: $S.bypassSecurityTrustHtml($X)
    #|      - pattern: $S.bypassSecurityTrustScript($X)
    #|      - pattern: $S.bypassSecurityTrustUrl($X)
    #|  - id: jwt-in-localstorage
    #|    message: Storing tokens in `localStorage` exposes them to XSS
    #|    severity: WARNING
    #|    languages: [typescript]
    #|    pattern: localStorage.setItem("=~/token|jwt|auth/i", $VAL)
    #|  - id: redundant-boolean-ternary
    #|    message: Simplify boolean ternary
    #|    severity: INFO
    #|    languages: [typescript]
    #|    pattern: "$C ? true : false"
    #|    fix: Boolean($C)
  let code =
    #|function demo(raw: unknown, sanitizer: any, flag: boolean): string {
    #|  // ruleid: avoid-as-any
    #|  const unsafeVal = raw as any;
    #|  // ok: avoid-as-any
    #|  const safeVal = raw as string;
    #|
    #|  // ruleid: identical-ternary-branches
    #|  const same = flag ? safeVal : safeVal;
    #|  // ok: identical-ternary-branches
    #|  const diff = flag ? safeVal : "fallback";
    #|
    #|  // ruleid: bypass-angular-sanitizer
    #|  sanitizer.bypassSecurityTrustHtml(safeVal);
    #|  // ok: bypass-angular-sanitizer
    #|  sanitizer.sanitize(1, safeVal);
    #|
    #|  // ruleid: jwt-in-localstorage
    #|  localStorage.setItem("authToken", safeVal);
    #|  // ok: jwt-in-localstorage
    #|  localStorage.setItem("theme", "dark");
    #|
    #|  // ruleid: redundant-boolean-ternary
    #|  const ok = safeVal.length > 0 ? true : false;
    #|  // ok: redundant-boolean-ternary
    #|  const mode = safeVal.length > 0 ? "full" : "empty";
    #|
    #|  return `${unsafeVal}${same}${diff}${ok}${mode}`;
    #|}
  let loaded = @rules.load(yaml, [@typescript.typescript])
  assert_eq(loaded.errors.length(), 0)
  assert_eq(loaded.rules.length(), 5)
  let tree = parse(code)
  assert_eq(tree.errors.length(), 0)
  let report = @lint.check_file(tree, loaded.rules)
  assert_eq(report.abandoned.length(), 0)
  let ann = @lint.annotations(tree.source)
  for r in loaded.rules {
    assert_eq(
      @lint.compare_annotations(r.id, ann, tree.source, report.findings).length(),
      0,
    )
  }
}

///|
test "invalid patterns" {
  assert_true(
    pattern_error("f($X").0 is "the pattern is not valid typescript code",
  )
  assert_true(pattern_error("").0 is "the pattern is empty")
  assert_true(pattern_error("...").0 is "a pattern cannot be just an ellipsis")
  assert_true(
    pattern_error("f($Bad)").0
    is "invalid metavariable: the name must match [A-Z_][A-Z_0-9]*",
  )
  assert_true(
    pattern_error("a$X").0 is "a metavariable or `...` is used inside a token",
  )
}
