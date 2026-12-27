///|
fn moonbit_taint_findings(yaml : String, code : String) -> Array[String] raise {
  let loaded = @rules.load(yaml, [@moonbit.moonbit])
  assert_eq(loaded.errors, [])
  assert_true(!loaded.rules.is_empty())
  let bytes = @utf8.encode(code)
  let tree = @lint.SyntaxTree::parse(
    @moonbit.moonbit,
    (@moonbit.moonbit.grammars[0].1)(),
    bytes,
  ).unwrap()
  let out = @lint.check_file(tree, loaded.rules)
  assert_eq(out.abandoned.map(r => r.id), [])
  out.findings
  .filter(f => !f.ignored)
  .map(f => {
    let line = tree.source.position(f.start).line
    let text = tree.source.text(f.start, f.end)
    "L\{line}: [\{f.rule.id}] \{text}"
  })
}

///|
fn taint_load_errors(yaml : String) -> String raise {
  let loaded = @rules.load(yaml, [@moonbit.moonbit, @ocaml.ocaml])
  assert_true(loaded.rules.is_empty())
  loaded.errors
  .map(e => {
    let id = e.rule_id.unwrap_or("-")
    "\{e.location.line}:\{e.location.column} [\{id}] \{e.message}"
  })
  .join("\n")
}

///|
test "taint YAML loader fails closed on invalid rules" {
  let cases = [
    // Unsupported language
    (
      #|rules:
      #|  - id: bad-lang
      #|    mode: taint
      #|    languages: [ocaml]
      #|    severity: ERROR
      #|    message: m
      #|    pattern-sources:
      #|      - pattern: source ()
      #|    pattern-sinks:
      #|      - pattern: sink $X
    ),
    // Multi-language rule with one unsupported language pushes zero rules
    (
      #|rules:
      #|  - id: mixed-lang
      #|    mode: taint
      #|    languages: [moonbit, ocaml]
      #|    severity: ERROR
      #|    message: m
      #|    pattern-sources:
      #|      - pattern: source()
      #|    pattern-sinks:
      #|      - pattern: sink($X)
    ),
    // Missing pattern-sources
    (
      #|rules:
      #|  - id: no-src
      #|    mode: taint
      #|    languages: [moonbit]
      #|    severity: ERROR
      #|    message: m
      #|    pattern-sinks:
      #|      - pattern: sink($X)
    ),
    // Missing pattern-sinks
    (
      #|rules:
      #|  - id: no-sink
      #|    mode: taint
      #|    languages: [moonbit]
      #|    severity: ERROR
      #|    message: m
      #|    pattern-sources:
      #|      - pattern: source()
    ),
    // Mixing pattern: with mode: taint
    (
      #|rules:
      #|  - id: mix-search
      #|    mode: taint
      #|    languages: [moonbit]
      #|    severity: ERROR
      #|    message: m
      #|    pattern: source()
      #|    pattern-sources:
      #|      - pattern: source()
      #|    pattern-sinks:
      #|      - pattern: sink($X)
    ),
    // pattern-sources under mode: search
    (
      #|rules:
      #|  - id: taint-in-search
      #|    languages: [moonbit]
      #|    severity: ERROR
      #|    message: m
      #|    pattern-sources:
      #|      - pattern: source()
    ),
    // fix rejected on mode: taint
    (
      #|rules:
      #|  - id: no-fix
      #|    mode: taint
      #|    languages: [moonbit]
      #|    severity: ERROR
      #|    message: m
      #|    fix: safe()
      #|    pattern-sources:
      #|      - pattern: source()
      #|    pattern-sinks:
      #|      - pattern: sink($X)
    ),
    // Pure regex source rejected
    (
      #|rules:
      #|  - id: regex-src
      #|    mode: taint
      #|    languages: [moonbit]
      #|    severity: ERROR
      #|    message: m
      #|    pattern-sources:
      #|      - pattern-regex: "secret"
      #|    pattern-sinks:
      #|      - pattern: sink($X)
    ),
    // by-side-effect without focus-metavariable rejected
    (
      #|rules:
      #|  - id: bad-se
      #|    mode: taint
      #|    languages: [moonbit]
      #|    severity: ERROR
      #|    message: m
      #|    pattern-sources:
      #|      - pattern: source()
      #|    pattern-sanitizers:
      #|      - by-side-effect: true
      #|        pattern: check($X)
      #|    pattern-sinks:
      #|      - pattern: sink($X)
    ),
    // Unknown label in requires rejected
    (
      #|rules:
      #|  - id: bad-label
      #|    mode: taint
      #|    languages: [moonbit]
      #|    severity: ERROR
      #|    message: m
      #|    pattern-sources:
      #|      - label: INPUT
      #|        pattern: source()
      #|    pattern-sinks:
      #|      - requires: INPUT and not MISSING
      #|        pattern: sink($X)
    ),
    // Propagator from/to not guaranteed bound across pattern-either
    (
      #|rules:
      #|  - id: bad-prop
      #|    mode: taint
      #|    languages: [moonbit]
      #|    severity: ERROR
      #|    message: m
      #|    pattern-sources:
      #|      - pattern: source()
      #|    pattern-propagators:
      #|      - from: $FROM
      #|        to: $TO
      #|        pattern-either:
      #|          - pattern: $TO.push($FROM)
      #|          - pattern: $TO.clear()
      #|    pattern-sinks:
      #|      - pattern: sink($X)
    ),
    // Unsupported control / at-exit options rejected
    (
      #|rules:
      #|  - id: no-control
      #|    mode: taint
      #|    languages: [moonbit]
      #|    severity: ERROR
      #|    message: m
      #|    pattern-sources:
      #|      - control: true
      #|        pattern: source()
      #|    pattern-sinks:
      #|      - pattern: sink($X)
    ),
  ]
  inspect(
    cases.map(taint_load_errors).join("\n--\n"),
    content=(
      #|3:5 [bad-lang] `mode: taint` is not supported for language `ocaml`
      #|--
      #|3:5 [mixed-lang] `mode: taint` is not supported for language `ocaml`
      #|--
      #|2:7 [no-src] missing key `pattern-sources` in `mode: taint` rule
      #|--
      #|2:7 [no-sink] missing key `pattern-sinks` in `mode: taint` rule
      #|--
      #|7:5 [mix-search] `pattern` is not allowed in `mode: taint` rules; use `pattern-sources` and `pattern-sinks`
      #|--
      #|6:5 [taint-in-search] `pattern-sources` is only allowed under `mode: taint`
      #|--
      #|7:5 [no-fix] `fix` is not supported in `mode: taint` rules
      #|--
      #|8:9 [regex-src] pure regex patterns are not supported in `pattern-sources`
      #|--
      #|10:9 [bad-se] `by-side-effect` in `pattern-sanitizers` requires `focus-metavariable` targeting a single bound metavariable
      #|--
      #|11:19 [bad-label] unknown taint label `MISSING` in `requires`: not declared by any entry in `pattern-sources`
      #|--
      #|10:15 [bad-prop] `from` metavariable `$FROM` is not guaranteed to be bound by the propagator pattern
      #|--
      #|8:9 [no-control] `control` taint sources are not supported
    ),
  )
}

///|
test "taint scenario 1: basic flow, reassignment overwrite, and branches" {
  let yaml =
    #|rules:
    #|  - id: leak
    #|    mode: taint
    #|    languages: [moonbit]
    #|    severity: ERROR
    #|    message: Tainted data reaches sink
    #|    pattern-sources:
    #|      - pattern: read_secret()
    #|    pattern-sanitizers:
    #|      - pattern: redact(...)
    #|    pattern-sinks:
    #|      - pattern: publish(...)
  let code =
    #|fn f(cond : Bool) -> Unit {
    #|  let mut x = read_secret()
    #|  publish(x)
    #|  x = "public"
    #|  publish(x)
    #|  let y = if cond { read_secret() } else { "clean" }
    #|  publish(y)
    #|  let z = redact(read_secret())
    #|  publish(z)
    #|  let w = "prefix: \{read_secret()}"
    #|  publish(w)
    #|  let piped = read_secret() |> format_text
    #|  publish(piped)
    #|}
  inspect(
    moonbit_taint_findings(yaml, code).join("\n"),
    content=(
      #|L3: [leak] publish(x)
      #|L7: [leak] publish(y)
      #|L11: [leak] publish(w)
      #|L13: [leak] publish(piped)
    ),
  )
}

///|
test "taint scenario 2: guard early-exit sanitization" {
  let yaml =
    #|rules:
    #|  - id: guard-leak
    #|    mode: taint
    #|    languages: [moonbit]
    #|    severity: ERROR
    #|    message: Unvalidated secret reaches sink
    #|    pattern-sources:
    #|      - pattern: read_token()
    #|    pattern-sanitizers:
    #|      - by-side-effect: true
    #|        patterns:
    #|          - pattern: |
    #|              guard is_safe($X) else { ... }
    #|          - focus-metavariable: $X
    #|    pattern-sinks:
    #|      - pattern: publish(...)
  let code =
    #|fn check_guard() -> Unit {
    #|  let token = read_token()
    #|  guard is_safe(token) else {
    #|    publish(token)
    #|    return
    #|  }
    #|  publish(token)
    #|}
  inspect(
    moonbit_taint_findings(yaml, code).join("\n"),
    content="L4: [guard-leak] publish(token)",
  )
}

///|
test "taint scenario 3: cascade .. propagator and local alias" {
  let yaml =
    #|rules:
    #|  - id: builder-leak
    #|    mode: taint
    #|    languages: [moonbit]
    #|    severity: ERROR
    #|    message: Secret written into StringBuilder leaks
    #|    pattern-sources:
    #|      - pattern: read_secret()
    #|    pattern-propagators:
    #|      - pattern: $BUF..write_string($DATA)
    #|        from: $DATA
    #|        to: $BUF
    #|    pattern-sinks:
    #|      - pattern: publish(...)
  let code =
    #|fn build() -> Unit {
    #|  let secret = read_secret()
    #|  let buf = StringBuilder()
    #|  let alias_buf = buf
    #|  buf..write_string("prefix:")..write_string(secret)
    #|  publish(alias_buf.to_string())
    #|  let clean = StringBuilder()
    #|  clean..write_string("hello")..write_string("world")
    #|  publish(clean.to_string())
    #|}
  inspect(
    moonbit_taint_findings(yaml, code).join("\n"),
    content="L6: [builder-leak] publish(alias_buf.to_string())",
  )
}

///|
test "taint scenario 4: match and struct destructuring field precision" {
  let yaml =
    #|rules:
    #|  - id: field-leak
    #|    mode: taint
    #|    languages: [moonbit]
    #|    severity: ERROR
    #|    message: Secret field leaks
    #|    pattern-sources:
    #|      - pattern: read_secret()
    #|    pattern-sinks:
    #|      - pattern: publish(...)
  let code =
    #|struct Contact {
    #|  name : String
    #|  secret : String
    #|}
    #|
    #|fn handle() -> Unit {
    #|  let c = Contact::{ name: "alice", secret: read_secret() }
    #|  publish(c.name)
    #|  publish(c.secret)
    #|  let safe_copy = { ..c, secret: "redacted" }
    #|  publish(safe_copy.secret)
    #|  let still_bad = { ..c, name: "bob" }
    #|  publish(still_bad.secret)
    #|  let wrapped = Some(c)
    #|  match wrapped {
    #|    Some({ name, secret }) => {
    #|      publish(name)
    #|      publish(secret)
    #|    }
    #|    None => ()
    #|  }
    #|}
  inspect(
    moonbit_taint_findings(yaml, code).join("\n"),
    content=(
      #|L9: [field-leak] publish(c.secret)
      #|L13: [field-leak] publish(still_bad.secret)
      #|L18: [field-leak] publish(secret)
    ),
  )
}

///|
test "taint scenario 5: loop cross-iteration fixpoint (for, for-in, matrix loop)" {
  let yaml =
    #|rules:
    #|  - id: loop-leak
    #|    mode: taint
    #|    languages: [moonbit]
    #|    severity: ERROR
    #|    message: Taint propagates across loop iterations
    #|    pattern-sources:
    #|      - pattern: read_secret()
    #|    pattern-sinks:
    #|      - pattern: publish(...)
  let code =
    #|fn loops(items : Array[String]) -> Unit {
    #|  let mut a = "clean"
    #|  let mut b = "clean"
    #|  for i = 0; i < 3; i = i + 1 {
    #|    b = a
    #|    a = read_secret()
    #|  }
    #|  publish(b)
    #|  let list = [read_secret(), "ok"]
    #|  let mut joined = ""
    #|  for item in list {
    #|    joined += item
    #|  }
    #|  publish(joined)
    #|  let res = loop (0, "clean") {
    #|    (0, _) => continue (1, read_secret())
    #|    (1, v) => v
    #|    _ => "done"
    #|  }
    #|  publish(res)
    #|}
  inspect(
    moonbit_taint_findings(yaml, code).join("\n"),
    content=(
      #|L8: [loop-leak] publish(b)
      #|L14: [loop-leak] publish(joined)
      #|L20: [loop-leak] publish(res)
    ),
  )
}

///|
test "taint scenario 6: try/catch, noraise, and defer execution order" {
  let yaml =
    #|rules:
    #|  - id: err-leak
    #|    mode: taint
    #|    languages: [moonbit]
    #|    severity: ERROR
    #|    message: Secret escapes through error or defer path
    #|    pattern-sources:
    #|      - pattern: read_secret()
    #|    pattern-sinks:
    #|      - pattern: publish(...)
  let code =
    #|suberror DetailError String
    #|
    #|fn run_try() -> Unit {
    #|  let mut note = "clean"
    #|  defer publish(note)
    #|  try {
    #|    note = read_secret()
    #|    raise DetailError(read_secret())
    #|  } catch {
    #|    DetailError(detail) => publish(detail)
    #|  } noraise {
    #|    ok => publish(ok)
    #|  }
    #|}
  inspect(
    moonbit_taint_findings(yaml, code).join("\n"),
    content=(
      #|L5: [err-leak] publish(note)
      #|L10: [err-leak] publish(detail)
    ),
  )
}

///|
test "taint labels, requires, focus-metavariable, exact, and nosemgrep" {
  let yaml =
    #|rules:
    #|  - id: unapproved-input
    #|    mode: taint
    #|    languages: [moonbit]
    #|    severity: ERROR
    #|    message: Unapproved user input in query
    #|    pattern-sources:
    #|      - label: INPUT
    #|        pattern: read_user_input()
    #|      - label: APPROVED
    #|        requires: INPUT
    #|        pattern: approve(...)
    #|    pattern-sinks:
    #|      - requires: INPUT and not APPROVED
    #|        patterns:
    #|          - pattern: exec_sql($DB, $SQL)
    #|          - focus-metavariable: $SQL
  let code =
    #|fn query(db : Db, flag : Bool) -> Unit {
    #|  let raw = read_user_input()
    #|  // First arg tainted, focused second arg clean -> no finding
    #|  exec_sql(raw, "SELECT 1")
    #|  // Approved on both branches -> clean
    #|  let ok = approve(raw)
    #|  exec_sql(db, ok)
    #|  // Approved only on one branch -> unapproved path still triggers!
    #|  let maybe = if flag { approve(raw) } else { raw }
    #|  exec_sql(db, maybe)
    #|  // Suppressed with nosemgrep
    #|  exec_sql(db, raw) // nosemgrep
    #|}
  inspect(
    moonbit_taint_findings(yaml, code).join("\n"),
    content="L10: [unapproved-input] maybe",
  )
}

///|
test "taint respects max_steps budget" {
  let yaml =
    #|rules:
    #|  - id: budget-check
    #|    mode: taint
    #|    languages: [moonbit]
    #|    severity: ERROR
    #|    message: leak
    #|    pattern-sources:
    #|      - pattern: read_secret()
    #|    pattern-sinks:
    #|      - pattern: publish(...)
  let loaded = @rules.load(yaml, [@moonbit.moonbit])
  assert_eq(loaded.errors, [])
  let code =
    #|fn f() -> Unit {
    #|  let x = read_secret()
    #|  publish(x)
    #|}
  let tree = @lint.SyntaxTree::parse(
    @moonbit.moonbit,
    (@moonbit.moonbit.grammars[0].1)(),
    @utf8.encode(code),
  ).unwrap()
  let out = @lint.check_file(tree, loaded.rules, max_steps=1)
  assert_eq(out.abandoned.map(r => r.id), ["budget-check"])
}

///|
test "taint edge cases: by-side-effect only, exact, array rest, or-pattern, is-pattern" {
  // 1. by-side-effect: only taints the focused arg without tainting return value
  let yaml_se_only =
    #|rules:
    #|  - id: fill-leak
    #|    mode: taint
    #|    languages: [moonbit]
    #|    severity: ERROR
    #|    message: leak
    #|    pattern-sources:
    #|      - by-side-effect: only
    #|        patterns:
    #|          - pattern: fill_secret($BUF)
    #|          - focus-metavariable: $BUF
    #|    pattern-sinks:
    #|      - pattern: publish(...)
  let code_se_only =
    #|fn f() -> Unit {
    #|  let buf = make_buf()
    #|  let status = fill_secret(buf)
    #|  publish(status)
    #|  publish(buf)
    #|}
  inspect(
    moonbit_taint_findings(yaml_se_only, code_se_only).join("\n"),
    content="L5: [fill-leak] publish(buf)",
  )

  // 2. exact: true vs exact: false on sinks
  let yaml_exact =
    #|rules:
    #|  - id: sink-exact
    #|    mode: taint
    #|    languages: [moonbit]
    #|    severity: ERROR
    #|    message: exact
    #|    pattern-sources:
    #|      - pattern: read_secret()
    #|    pattern-sinks:
    #|      - exact: true
    #|        pattern: publish(...)
    #|  - id: sink-nonexact
    #|    mode: taint
    #|    languages: [moonbit]
    #|    severity: ERROR
    #|    message: nonexact
    #|    pattern-sources:
    #|      - pattern: read_secret()
    #|    pattern-sinks:
    #|      - exact: false
    #|        pattern: publish(...)
  let code_exact =
    #|fn g() -> Unit {
    #|  let secret = read_secret()
    #|  publish(if secret == "x" { "a" } else { "b" })
    #|}
  inspect(
    moonbit_taint_findings(yaml_exact, code_exact).join("\n"),
    content="L3: [sink-nonexact] publish(if secret == \"x\" { \"a\" } else { \"b\" })",
  )

  // 3. array_pattern with rest, or_pattern, and `is` expression binding
  let yaml_pats =
    #|rules:
    #|  - id: pat-leak
    #|    mode: taint
    #|    languages: [moonbit]
    #|    severity: ERROR
    #|    message: pat
    #|    pattern-sources:
    #|      - pattern: read_secret()
    #|    pattern-sinks:
    #|      - pattern: publish(...)
  let code_pats =
    #|fn h(flag : Bool) -> Unit {
    #|  let arr = ["clean", read_secret(), "tail"]
    #|  match arr {
    #|    [first, .. rest] => {
    #|      publish(first)
    #|      publish(rest)
    #|    }
    #|    _ => ()
    #|  }
    #|  let pair = if flag { Left(read_secret()) } else { Right("ok") }
    #|  match pair {
    #|    Left(v) | Right(v) => publish(v)
    #|  }
    #|  let opt = Some(read_secret())
    #|  if opt is Some(v) {
    #|    publish(v)
    #|  }
    #|}
  inspect(
    moonbit_taint_findings(yaml_pats, code_pats).join("\n"),
    content=(
      #|L6: [pat-leak] publish(rest)
      #|L12: [pat-leak] publish(v)
      #|L16: [pat-leak] publish(v)
    ),
  )
}

///|
test "taint codex regression: CFG joins, loops, returns, errdefer, match, guard defers" {
  let yaml =
    #|rules:
    #|  - id: leak
    #|    mode: taint
    #|    languages: [moonbit]
    #|    severity: ERROR
    #|    message: leak
    #|    pattern-sources:
    #|      - pattern: read_secret()
    #|    pattern-sinks:
    #|      - pattern: publish(...)
    #|      - pattern: return $X

  // 1. Live temporaries across CFG joins + for-in over literal array
  let code_joins =
    #|fn f(cond : Bool) -> Unit {
    #|  publish(read_secret(), if cond { "a" } else { "b" })
    #|  for x in [read_secret()] {
    #|    publish(x)
    #|  }
    #|}
  inspect(
    moonbit_taint_findings(yaml, code_joins).join("\n"),
    content=(
      #|L2: [leak] publish(read_secret(), if cond { "a" } else { "b" })
      #|L4: [leak] publish(x)
    ),
  )

  // 2. Explicit return sink, errdefer on raising call outside try, guard-isolated defer
  let code_ctrl =
    #|fn ret_secret() -> String {
    #|  return read_secret()
    #|}
    #|
    #|fn errdefer_call() -> Unit raise {
    #|  let secret = read_secret()
    #|  errdefer publish(secret)
    #|  might_fail()
    #|}
    #|
    #|fn guard_defer(cond : Bool) -> Unit {
    #|  let mut x = read_secret()
    #|  guard cond else { return }
    #|  x = ""
    #|  defer publish(x)
    #|}
  inspect(
    moonbit_taint_findings(yaml, code_ctrl).join("\n"),
    content=(
      #|L2: [leak] return read_secret()
      #|L7: [leak] publish(secret)
    ),
  )

  // 3. Exhaustive match arm (no bogus fallthrough), labelled break, simultaneous for-step,
  //    explicit continue values on for-loop, and for-in accumulator binders
  let code_loops =
    #|fn match_and_loops(items : Array[String], flag : Bool) -> Unit {
    #|  let mut m = read_secret()
    #|  match m {
    #|    _ => m = ""
    #|  }
    #|  publish(m)
    #|  let mut x = ""
    #|  outer~: for ;; {
    #|    x = read_secret()
    #|    break outer~
    #|  }
    #|  publish(x)
    #|  for a = read_secret(), b = ""; flag; a = "", b = a {
    #|    publish(b)
    #|  }
    #|  for i = 0, y = ""; i < 3; {
    #|    publish(y)
    #|    continue i + 1, read_secret()
    #|  }
    #|  for v in items; acc = read_secret() {
    #|    publish(acc)
    #|    continue ""
    #|  }
    #|}
  inspect(
    moonbit_taint_findings(yaml, code_loops).join("\n"),
    content=(
      #|L12: [leak] publish(x)
      #|L14: [leak] publish(b)
      #|L17: [leak] publish(y)
      #|L21: [leak] publish(acc)
    ),
  )

  // 4. Exhaustive match returning unconditionally makes trailing sink unreachable
  let code_unreach =
    #|fn unreach() -> Unit {
    #|  let x = read_secret()
    #|  match x {
    #|    _ => return
    #|  }
    #|  publish(x)
    #|}
  inspect(moonbit_taint_findings(yaml, code_unreach).join("\n"), content="")
}

///|
test "taint codex regression: aliases, struct updates, propagators, focused sources/sinks, arrays, is-scope" {
  // 1. Focused binding source (`let $DATA = get_input()`)
  let yaml_bind_src =
    #|rules:
    #|  - id: bind-src
    #|    mode: taint
    #|    languages: [moonbit]
    #|    severity: ERROR
    #|    message: leak
    #|    pattern-sources:
    #|      - patterns:
    #|          - pattern: let $DATA = get_input()
    #|          - focus-metavariable: $DATA
    #|    pattern-sinks:
    #|      - pattern: publish(...)
  let code_bind_src =
    #|fn f() -> Unit {
    #|  let data = get_input()
    #|  publish(data)
    #|}
  inspect(
    moonbit_taint_findings(yaml_bind_src, code_bind_src).join("\n"),
    content="L3: [bind-src] publish(data)",
  )

  // 2. Focused sink + exact sanitizer on inner call (`publish(redact(secret))`)
  let yaml_exact_san =
    #|rules:
    #|  - id: exact-san
    #|    mode: taint
    #|    languages: [moonbit]
    #|    severity: ERROR
    #|    message: leak
    #|    pattern-sources:
    #|      - pattern: read_secret()
    #|    pattern-sanitizers:
    #|      - exact: true
    #|        pattern: redact(...)
    #|    pattern-sinks:
    #|      - patterns:
    #|          - pattern: publish($X)
    #|          - focus-metavariable: $X
  let code_exact_san =
    #|fn f() -> Unit {
    #|  let secret = read_secret()
    #|  publish(redact(secret))
    #|  publish(secret)
    #|}
  inspect(
    moonbit_taint_findings(yaml_exact_san, code_exact_san).join("\n"),
    content="L4: [exact-san] secret",
  )

  // 3. Propagator: no source object aliasing + no re-application on enclosing call
  let yaml_prop =
    #|rules:
    #|  - id: prop-leak
    #|    mode: taint
    #|    languages: [moonbit]
    #|    severity: ERROR
    #|    message: leak
    #|    pattern-sources:
    #|      - pattern: read_secret()
    #|    pattern-sanitizers:
    #|      - by-side-effect: true
    #|        patterns:
    #|          - pattern: |
    #|              guard is_safe($X) else { ... }
    #|          - focus-metavariable: $X
    #|      - by-side-effect: true
    #|        patterns:
    #|          - pattern: clean($X)
    #|          - focus-metavariable: $X
    #|    pattern-propagators:
    #|      - pattern: $BUF..write_string($DATA)
    #|        from: $DATA
    #|        to: $BUF
    #|    pattern-sinks:
    #|      - pattern: publish(...)
  let code_prop =
    #|fn f() -> Unit {
    #|  let buf = StringBuilder()
    #|  buf..write_string(read_secret())
    #|  guard is_safe(buf) else { return }
    #|  publish(buf.to_string())
    #|  let buf2 = StringBuilder()
    #|  consume(buf2..write_string(read_secret()), clean(buf2))
    #|  publish(buf2.to_string())
    #|}
  inspect(moonbit_taint_findings(yaml_prop, code_prop).join("\n"), content="")

  // 4. Heap alias strong clean overwrite, nested object write, fresh StructUpdate identity,
  //    constant array index precision, array slices, LHS dynamic index sink, and is-pattern else scope
  let yaml_heap =
    #|rules:
    #|  - id: heap-leak
    #|    mode: taint
    #|    languages: [moonbit]
    #|    severity: ERROR
    #|    message: leak
    #|    pattern-sources:
    #|      - pattern: read_secret()
    #|    pattern-sinks:
    #|      - pattern: publish(...)
    #|      - pattern: get_index(...)
  let code_heap =
    #|fn f(opt : Option[String], items : Array[String]) -> Unit {
    #|  // Strong clean overwrite visible through alias
    #|  let a = Record::{ secret: read_secret(), label: "a" }
    #|  let b = a
    #|  b.secret = ""
    #|  publish(a.secret)
    #|  // StructUpdate gets fresh object identity
    #|  let c = Record::{ secret: "", label: "c" }
    #|  let d = { ..c, label: "d" }
    #|  d.secret = read_secret()
    #|  publish(c.secret)
    #|  // Nested mutation propagates to owning child heap object
    #|  let child = Record::{ secret: "", label: "ch" }
    #|  let parent = Wrapper::{ child: child }
    #|  parent.child.secret = read_secret()
    #|  publish(child.secret)
    #|  // Constant array indices and array slices
    #|  let xs = [read_secret(), "clean"]
    #|  publish(xs[1])
    #|  publish(xs[0])
    #|  publish(xs[:])
    #|  // Dynamic index expression evaluated on assignment LHS
    #|  items[get_index(read_secret())] = "v"
    #|  // is-pattern shadowing does not leak into else branch
    #|  let x = read_secret()
    #|  if opt is Some(x) {
    #|    publish(x)
    #|  } else {
    #|    publish(x)
    #|  }
    #|}
  inspect(
    moonbit_taint_findings(yaml_heap, code_heap).join("\n"),
    content=(
      #|L16: [heap-leak] publish(child.secret)
      #|L20: [heap-leak] publish(xs[0])
      #|L21: [heap-leak] publish(xs[:])
      #|L23: [heap-leak] get_index(read_secret())
      #|L29: [heap-leak] publish(x)
    ),
  )

  // 5. Exponential nested tuple construction stays bounded and fast
  let code_deep =
    #|fn deep() -> Unit {
    #|  let a = read_secret()
    #|  let b = (a, a)
    #|  let c = (b, b)
    #|  let d = (c, c)
    #|  let e = (d, d)
    #|  let f = (e, e)
    #|  let g = (f, f)
    #|  let h = (g, g)
    #|  let i = (h, h)
    #|  let j = (i, i)
    #|  let k = (j, j)
    #|  let l = (k, k)
    #|  let m = (l, l)
    #|  let n = (m, m)
    #|  let o = (n, n)
    #|  let p = (o, o)
    #|  publish(p)
    #|}
  inspect(
    moonbit_taint_findings(yaml_heap, code_deep).join("\n"),
    content="L18: [heap-leak] publish(p)",
  )
}

///|
test "taint codex round-2 regression: indexed for-in, param aliases, overflow, non-call prop, try?, matrix fn, optional default" {
  // 1. Indexed for-in (`for i, item in xs`), parameter aliases, >8 object overflow,
  //    try?, exhaustive Some/None match, raise outside try, clean field overwrite on call result,
  //    dynamic index inside projected read, multiline interpolation, while-is scope,
  //    qualified Option::Some vs Some, array spread, matrix local fn, optional default param.
  let yaml =
    #|rules:
    #|  - id: leak
    #|    mode: taint
    #|    languages: [moonbit]
    #|    severity: ERROR
    #|    message: leak
    #|    pattern-sources:
    #|      - pattern: read_secret()
    #|    pattern-propagators:
    #|      - pattern: $BUF..write_string($DATA)
    #|        from: $DATA
    #|        to: $BUF
    #|    pattern-sinks:
    #|      - pattern: publish(...)
    #|      - pattern: get_index(...)
    #|      - pattern: raise $X
  let code =
    #|fn indexed_and_param(buf : StringBuilder, items : Array[Box], opt : Option[String]) -> Unit {
    #|  // Indexed for-in preserves element shape without tainting index
    #|  for i, item in [Box::{ secret: read_secret() }] {
    #|    publish(i)
    #|    publish(item.secret)
    #|  }
    #|  // Parameter alias shares propagator mutations
    #|  let alias_buf = buf
    #|  buf..write_string(read_secret())
    #|  publish(alias_buf.to_string())
    #|  // >8 objects in array widens instead of dropping 9th element's taint
    #|  let nine = [
    #|    Box::{ secret: "" }, Box::{ secret: "" }, Box::{ secret: "" },
    #|    Box::{ secret: "" }, Box::{ secret: "" }, Box::{ secret: "" },
    #|    Box::{ secret: "" }, Box::{ secret: "" }, Box::{ secret: read_secret() },
    #|  ]
    #|  for b in nine {
    #|    publish(b.secret)
    #|  }
    #|  // try? catches error into Err and rejoins normal execution
    #|  let res = try? {
    #|    raise DetailError(read_secret())
    #|  }
    #|  match res {
    #|    Err(DetailError(d)) => publish(d)
    #|    Ok(_) => ()
    #|  }
    #|  publish(read_secret())
    #|  // Exhaustive Some/None match does not leak pre-match taint
    #|  let mut m = read_secret()
    #|  match opt {
    #|    Some(_) => m = ""
    #|    None => m = ""
    #|  }
    #|  publish(m)
    #|  // Clean field overwrite on tainted call result
    #|  let r = read_secret()
    #|  r.secret = ""
    #|  publish(r.secret)
    #|  // Dynamic index inside projected read is evaluated
    #|  ignore(items[get_index(read_secret())].secret)
    #|  // Multiline string interpolation
    #|  let s = read_secret()
    #|  let ml =
    #|    $|value = \{s}
    #|  publish(ml)
    #|  // While-is binding stays inside the loop
    #|  let x = read_secret()
    #|  while opt is Some(x) {
    #|    ignore(x)
    #|  }
    #|  publish(x)
    #|  // Qualified Option::Some matches unqualified Some
    #|  match Option::Some(read_secret()) {
    #|    Some(v) => publish(v)
    #|    None => ()
    #|  }
    #|  // Array spread preserves taint for ys[1]
    #|  let src_arr = ["clean", read_secret()]
    #|  let ys = [..src_arr]
    #|  publish(ys[1])
    #|  // Local matrix function arms are lowered
    #|  fn h {
    #|    1 => publish(read_secret())
    #|    _ => ()
    #|  }
    #|  ignore(h)
    #|}
    #|
    #|fn raise_outside() -> Unit raise {
    #|  raise DetailError(read_secret())
    #|}
    #|
    #|fn opt_default(v? : String = read_secret()) -> Unit {
    #|  publish(v)
    #|}
  inspect(
    moonbit_taint_findings(yaml, code).join("\n"),
    content=(
      #|L5: [leak] publish(item.secret)
      #|L10: [leak] publish(alias_buf.to_string())
      #|L18: [leak] publish(b.secret)
      #|L22: [leak] raise DetailError(read_secret())
      #|L25: [leak] publish(d)
      #|L28: [leak] publish(read_secret())
      #|L41: [leak] get_index(read_secret())
      #|L46: [leak] publish(ml)
      #|L52: [leak] publish(x)
      #|L55: [leak] publish(v)
      #|L61: [leak] publish(ys[1])
      #|L64: [leak] publish(read_secret())
      #|L71: [leak] raise DetailError(read_secret())
      #|L75: [leak] publish(v)
    ),
  )

  // 2. Non-call propagator (`let $V = $BUF..write_string($DATA)`), whole-binding sink,
  //    strong alias sanitization (`clean(a)` and `clean(rec.secret)`),
  //    forwarded argument focused sink (`publish(data~)`),
  //    cascade sanitizer (`secret..redact()`), and guard side-effect source (`guard fill($X)`).
  let yaml2 =
    #|rules:
    #|  - id: noncall-prop
    #|    mode: taint
    #|    languages: [moonbit]
    #|    severity: ERROR
    #|    message: prop
    #|    pattern-sources:
    #|      - pattern: read_secret()
    #|      - by-side-effect: only
    #|        patterns:
    #|          - pattern: |
    #|              guard fill_secret($X) else { ... }
    #|          - focus-metavariable: $X
    #|    pattern-sanitizers:
    #|      - pattern: $B..redact()
    #|      - by-side-effect: true
    #|        patterns:
    #|          - pattern: clean($X)
    #|          - focus-metavariable: $X
    #|    pattern-propagators:
    #|      - pattern: let $V = $BUF..write_string($DATA)
    #|        from: $DATA
    #|        to: $BUF
    #|    pattern-sinks:
    #|      - patterns:
    #|          - pattern: send(data=$X)
    #|          - focus-metavariable: $X
    #|      - pattern: publish(...)
  let code2 =
    #|fn extra() -> Unit {
    #|  // Non-call propagator anchored on `let`
    #|  let buf = StringBuilder()
    #|  let v = buf..write_string(read_secret())
    #|  ignore(v)
    #|  publish(buf.to_string())
    #|  // Strong side-effect sanitization visible through alias and struct field
    #|  let a = read_secret()
    #|  let b = a
    #|  clean(a)
    #|  publish(b)
    #|  let rec = Record::{ secret: read_secret() }
    #|  clean(rec.secret)
    #|  publish(rec.secret)
    #|  // Forwarded labelled argument aligns with focused sink `send(data=$X)`
    #|  let data = read_secret()
    #|  send(data~)
    #|  // Cascade result sanitizer (`$B..redact()`)
    #|  let secret = read_secret()
    #|  publish(secret..redact())
    #|  // Guard side-effect source (`guard fill_secret($X) else { ... }`)
    #|  let out = make_buf()
    #|  guard fill_secret(out) else { return }
    #|  publish(out)
    #|}
  inspect(
    moonbit_taint_findings(yaml2, code2).join("\n"),
    content=(
      #|L6: [noncall-prop] publish(buf.to_string())
      #|L17: [noncall-prop] data
      #|L24: [noncall-prop] publish(out)
    ),
  )

  // 3. Whole-binding exact sink (`let $X = $VAL`)
  let yaml_let_sink =
    #|rules:
    #|  - id: let-sink
    #|    mode: taint
    #|    languages: [moonbit]
    #|    severity: ERROR
    #|    message: let
    #|    pattern-sources:
    #|      - pattern: read_secret()
    #|    pattern-sinks:
    #|      - pattern: let $X = $VAL
  let code_let_sink =
    #|fn g() -> Unit {
    #|  let x = read_secret()
    #|  ignore(x)
    #|}
  inspect(
    moonbit_taint_findings(yaml_let_sink, code_let_sink).join("\n"),
    content="L2: [let-sink] let x = read_secret()",
  )
}

///|
test "taint codex round-3 regression: intermediate access, spread join, loop alloc, cross-block prop, continue defer, pipeline, overrides, 8 labels" {
  // 1. Intermediate field access (`$X.secret` in `x.secret.data` & `x.secret[0]`),
  //    spread + trailing clean element (`[..a, "clean"]`), loop-carried alloc (`prev = cur`),
  //    defer before explicit continue, pipeline explicit args (`"public" |> concat(read_secret())`),
  //    dynamic index beneath constant array projection (`items[get_index(read_secret())][0]`),
  //    strong clean heap-ref field override (`r.secret = public_value()`),
  //    and array length preservation after clean write (`a[2] = ""`).
  let yaml =
    #|rules:
    #|  - id: leak
    #|    mode: taint
    #|    languages: [moonbit]
    #|    severity: ERROR
    #|    message: leak
    #|    pattern-sources:
    #|      - pattern: read_secret()
    #|      - pattern: $X.secret
    #|    pattern-sinks:
    #|      - pattern: publish(...)
    #|      - pattern: get_index(...)
  let code =
    #|fn round3(x : Holder, items : Array[Array[String]]) -> Unit {
    #|  // Intermediate field sources in chained projections
    #|  publish(x.secret.data)
    #|  publish(x.secret[0])
    #|  // Spread followed by clean element retains spread taint
    #|  let a = [read_secret()]
    #|  let b = [..a, "clean"]
    #|  publish(b[0])
    #|  // Loop-carried object not overwritten by next-iteration allocation
    #|  let mut prev = Box::{ secret: "" }
    #|  for i = 0; i < 3; i = i + 1 {
    #|    let cur = Box::{ secret: "" }
    #|    publish(prev.secret)
    #|    cur.secret = read_secret()
    #|    prev = cur
    #|  }
    #|  // Defer runs before explicit continue commits next-iteration values
    #|  for i = 0, v = read_secret(); i < 3; {
    #|    defer publish(v)
    #|    continue i + 1, "clean"
    #|  }
    #|  // Pipeline passes both piped value and explicit arguments
    #|  publish("public" |> concat(read_secret()))
    #|  // Dynamic index beneath constant array projection is evaluated
    #|  ignore(items[get_index(read_secret())][0])
    #|  // Strong field write with clean heap-returning call overrides parent taint
    #|  let r = read_secret()
    #|  r.field = public_value()
    #|  publish(r.field)
    #|  // Clean trailing element write preserves array length for IndexFromEnd
    #|  let arr = ["x", read_secret(), ""]
    #|  arr[2] = ""
    #|  match arr {
    #|    [.., last] => publish(last)
    #|    _ => ()
    #|  }
    #|  match arr {
    #|    [.., second, _] => publish(second)
    #|    _ => ()
    #|  }
    #|}
  inspect(
    moonbit_taint_findings(yaml, code).join("\n"),
    content=(
      #|L3: [leak] publish(x.secret.data)
      #|L4: [leak] publish(x.secret[0])
      #|L8: [leak] publish(b[0])
      #|L13: [leak] publish(prev.secret)
      #|L19: [leak] publish(v)
      #|L23: [leak] publish("public" |> concat(read_secret()))
      #|L25: [leak] get_index(read_secret())
      #|L38: [leak] publish(second)
    ),
  )

  // 2. Cross-block propagator with `defer` splitting the block, binding-source
  //    alias consistency after `clean(b)`, and non-call binding `by-side-effect: only`.
  let yaml2 =
    #|rules:
    #|  - id: cross-block
    #|    mode: taint
    #|    languages: [moonbit]
    #|    severity: ERROR
    #|    message: leak
    #|    pattern-sources:
    #|      - pattern: read_secret()
    #|      - patterns:
    #|          - pattern: let $X = make_tainted()
    #|          - focus-metavariable: $X
    #|      - by-side-effect: only
    #|        patterns:
    #|          - pattern: let $STATUS = fill_buf($BUF)
    #|          - focus-metavariable: $BUF
    #|    pattern-sanitizers:
    #|      - by-side-effect: true
    #|        patterns:
    #|          - pattern: clean($X)
    #|          - focus-metavariable: $X
    #|    pattern-propagators:
    #|      - pattern: let $V = $BUF..write_string($DATA)
    #|        from: $DATA
    #|        to: $BUF
    #|    pattern-sinks:
    #|      - pattern: publish(...)
  let code2 =
    #|fn cross_block_cases() -> Unit {
    #|  // Propagator operand survives CFG block split caused by `defer`
    #|  defer log("done")
    #|  let buf = StringBuilder()
    #|  let v = buf..write_string(read_secret())
    #|  ignore(v)
    #|  publish(buf.to_string())
    #|  // Focused binding source remains consistent across aliases after `clean(b)`
    #|  let a = make_tainted()
    #|  let b = a
    #|  clean(b)
    #|  publish(a)
    #|  // Side-effect source anchored on `let` binding
    #|  let out = make_buf()
    #|  let status = fill_buf(out)
    #|  publish(status)
    #|  publish(out)
    #|}
  inspect(
    moonbit_taint_findings(yaml2, code2).join("\n"),
    content=(
      #|L7: [cross-block] publish(buf.to_string())
      #|L17: [cross-block] publish(out)
    ),
  )

  // 3. Eight independently labeled arguments in one call never drop the 8th label
  let yaml_8 =
    #|rules:
    #|  - id: eight-labels
    #|    mode: taint
    #|    languages: [moonbit]
    #|    severity: ERROR
    #|    message: leak
    #|    pattern-sources:
    #|      - label: L1
    #|        pattern: a()
    #|      - label: L2
    #|        pattern: b()
    #|      - label: L3
    #|        pattern: c()
    #|      - label: L4
    #|        pattern: d()
    #|      - label: L5
    #|        pattern: e()
    #|      - label: L6
    #|        pattern: f()
    #|      - label: L7
    #|        pattern: g()
    #|      - label: L8
    #|        pattern: h()
    #|    pattern-sinks:
    #|      - requires: L8
    #|        pattern: publish(...)
  let code_8 =
    #|fn eight() -> Unit {
    #|  publish(a(), b(), c(), d(), e(), f(), g(), h())
    #|}
  inspect(
    moonbit_taint_findings(yaml_8, code_8).join("\n"),
    content="L2: [eight-labels] publish(a(), b(), c(), d(), e(), f(), g(), h())",
  )

  // 4. Reaching lowering recursion depth cap marks rule abandoned (incomplete)
  let sb = StringBuilder()
  sb.write_string("fn deep_expr() -> Unit {\n  publish(read_secret()")
  for _ in 0..<270 {
    sb.write_string(" + \"x\"")
  }
  sb.write_string(")\n}\n")
  let loaded = @rules.load(yaml, [@moonbit.moonbit])
  assert_eq(loaded.errors, [])
  let tree = @lint.SyntaxTree::parse(
    @moonbit.moonbit,
    (@moonbit.moonbit.grammars[0].1)(),
    @utf8.encode(sb.to_string()),
  ).unwrap()
  let out = @lint.check_file(tree, loaded.rules)
  assert_eq(out.abandoned.map(r => r.id), ["leak"])
}
