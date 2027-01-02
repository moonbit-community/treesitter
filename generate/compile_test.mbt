///|
fn dummy_scanner() -> @runtime.ExternalScanner {
  {
    scan: (_, _) => false,
    serialize: _ => 0,
    deserialize: _ => (),
    destroy: () => (),
  }
}

///|
fn arith_grammar() -> @grammar.Grammar {
  let expr : @grammar.Rule = Symbol("expr")
  Grammar(name="arith", extras=[@grammar.pattern("\\s+")]) <| [
    (
      "expr",
      Choice <| [
        Symbol("number"),
        Literal("(") + expr + Literal(")"),
        @grammar.prec_left(
          value=1,
          Field("left", expr) +
          Field("op", Literal("+") | Literal("-")) +
          Field("right", expr),
        ),
        @grammar.prec_left(
          value=2,
          Field("left", expr) +
          Field("op", Literal("*") | Literal("/")) +
          Field("right", expr),
        ),
      ],
    ),
    ("number", @grammar.pattern("[0-9]+")),
  ]
}

///|
test "compile matches compile_json and generate_from_grammar_json identically" {
  let grammar = arith_grammar()
  let json = Json(grammar).stringify()
  let direct = @generate.compile(grammar)
  let via_json = @generate.compile_json(json)
  let full = @generate.generate_from_grammar_json(json)

  assert_eq(direct.raw(), via_json.raw())
  assert_eq(direct.raw(), full.language)
  assert_eq(direct.to_compact_base64(), via_json.to_compact_base64())
  assert_eq(direct.to_compact_base64(), full.language.to_compact_base64())

  let parser = @treesitter.Parser(direct)
  guard parser.parse_string("1 + 2 * (3 + 4)") is Some(tree) else {
    fail("parse failed")
  }
  inspect(
    tree.root_node().to_sexp(),
    content="(expr left: (expr (number)) right: (expr left: (expr (number)) right: (expr (expr left: (expr (number)) right: (expr (number))))))",
  )
}

///|
test "compile preserves exact tables and diagnostics across rich grammar features" {
  let grammar = @grammar.Grammar(
    name="rich",
    extras=[@grammar.pattern("\\s+", flags="u")],
    externals=[Symbol("indent")],
    conflicts=[["stmt", "expr"]],
    precedences=[[Literal("high"), Literal("low")]],
    inline_rules=["_helper"],
    supertypes=["atom"],
    word="ident",
    reserved={ "kw": [Literal("let")], "empty_ctx": [] },
    [
      ("program", Repeat(Symbol("stmt"))),
      (
        "stmt",
        Choice([
          Seq([
            Literal("let"),
            Field("name", Symbol("ident")),
            Literal("="),
            Field("value", Symbol("expr")),
            Literal(";"),
          ]),
          Seq([Symbol("expr"), Literal(";")]),
          Seq([Symbol("_helper"), Eof]),
        ]),
      ),
      ("_helper", Alias(Symbol("ident"), "aliased_ident", named=true)),
      (
        "atom",
        Choice([
          Symbol("ident"),
          Symbol("num"),
          Symbol("ci_word"),
          Symbol("tok_pair"),
          Symbol("imm_tok"),
          Symbol("nums"),
        ]),
      ),
      (
        "expr",
        Choice([
          Symbol("atom"),
          Prec(Name("high"), Seq([Symbol("ident"), Literal("!")])),
          PrecRight(Name("low"), Seq([Symbol("ident"), Literal("?")])),
          PrecDynamic(2, Seq([Symbol("ident"), Literal("~")])),
          Seq([Literal("$"), Reserved("kw", Symbol("ident"))]),
          Choice([Literal("true")]),
        ]),
      ),
      ("nums", Seq([Literal("["), Repeat1(Symbol("num")), Literal("]")])),
      ("ident", @grammar.pattern("[a-z_][a-z0-9_]*")),
      ("num", @grammar.pattern("[0-9]+", flags="v")),
      ("ci_word", @grammar.pattern("foo", flags="ig")),
      ("tok_pair", Token(Seq([Literal("@"), @grammar.pattern("[a-z]+")]))),
      (
        "imm_tok",
        ImmediateToken(Seq([Literal("#"), @grammar.pattern("[0-9]+")])),
      ),
    ],
  )
  let json = Json(grammar).stringify()
  let d_direct = []
  let d_json = []
  let d_full = []
  let direct = @generate.compile(
    grammar,
    external_scanner=dummy_scanner,
    diagnostics=d_direct,
  )
  let via_json = @generate.compile_json(
    json,
    external_scanner=dummy_scanner,
    diagnostics=d_json,
  )
  let full = @generate.generate_from_grammar_json(json, diagnostics=d_full)

  assert_eq(direct.raw(), via_json.raw())
  assert_eq(direct.raw(), full.language)
  assert_eq(d_direct, d_json)
  assert_eq(d_direct, d_full)
  assert_true(
    d_direct.any(d => d is UnsupportedRegexFlag(flag='g', pattern="foo")),
  )
}

///|
test "compile twice does not mutate caller Grammar" {
  let grammar = arith_grammar()
  let snapshot = Json(grammar).stringify()
  let first = @generate.compile(grammar)
  let second = @generate.compile(grammar)
  assert_eq(Json(grammar).stringify(), snapshot)
  assert_eq(first.raw(), second.raw())
}

///|
test "compile supports ABI 14, ABI 15, semantic version, and external scanners" {
  let grammar = @grammar.Grammar(name="quoted", externals=[Symbol("tok")], [
    ("document", Symbol("tok")),
  ])
  let lang14 = @generate.compile(
    grammar,
    abi_version=14,
    semantic_version=(1, 2, 3),
  )
  assert_eq(lang14.abi_version(), 14)
  assert_false(lang14.is_parseable())

  let lang15 = @generate.compile(
    grammar,
    abi_version=15,
    semantic_version=(1, 2, 3),
    external_scanner=dummy_scanner,
  )
  assert_eq(lang15.abi_version(), 15)
  assert_eq(
    lang15.metadata(),
    Some({ major_version: 1, minor_version: 2, patch_version: 3, }),
  )
  assert_true(lang15.is_parseable())
}

///|
test "compile returns typed Validation error for invalid DSL" {
  let invalid = @grammar.Grammar(name="broken", [("start", Symbol("missing"))])
  try ignore(@generate.compile(invalid)) catch {
    Validation(InvalidGrammar(msg)) as err => {
      assert_eq(msg, "rules.start: unknown rule 'missing'")
      assert_eq(Show::to_string(err), msg)
    }
    other => fail("expected Validation error, got \{other}")
  } noraise {
    _ => fail("expected Validation error")
  }

  let bad_prec = @grammar.Grammar(name="bad_prec", precedences=[[Blank]], [
    ("root", Literal("a")),
  ])
  try ignore(@generate.compile(bad_prec)) catch {
    Validation(InvalidGrammar(msg)) =>
      assert_eq(msg, "precedence entries must be strings or symbols")
    other => fail("expected Validation error for bad precedence, got \{other}")
  } noraise {
    _ => fail("expected Validation error")
  }
}

///|
test "compile rejects token symbol references, supertype cycles, bad ABI, and invalid JSON" {
  // 1. Symbol inside Token(...)
  let bad_token = @grammar.Grammar(name="bad_tok", [
    ("root", Token(Symbol("item"))),
    ("item", Literal("a")),
  ])
  let tok_err = try {
    ignore(@generate.compile(bad_token))
    None
  } catch {
    Generation(message~, detail~) => Some((message, detail))
    other => fail("unexpected error: \{other}")
  }
  guard tok_err is Some((msg, Some(_))) else {
    fail("expected Generation error with detail for token(symbol)")
  }
  assert_true(msg.contains("item"))

  // 2. Supertype cycle must still be rejected when skipping node-types.json
  // Direct self-recursion passes `validate_indirect_recursion` and single-step
  // supertype validation, so `validate_supertype_cycles` must catch it.
  let cycle = @grammar.Grammar(name="cycle", supertypes=["a"], [
    ("root", Symbol("a")),
    ("a", Choice([Symbol("a"), Symbol("x")])),
    ("x", Literal("x")),
  ])
  try ignore(@generate.compile(cycle)) catch {
    Generation(message~, detail=Some(_)) =>
      assert_true(
        message.contains("Dependency cycle detected in node types"),
        msg=message,
      )
    other => fail("unexpected error: \{other}")
  } noraise {
    _ => fail("expected SuperTypeCycleError, but compile succeeded")
  }

  // 3. Unsupported ABI version
  let abi_err = try {
    ignore(@generate.compile(arith_grammar(), abi_version=13))
    false
  } catch {
    Generation(message~, detail=Some(_)) => message.contains("ABI version")
    _ => false
  }
  assert_true(abi_err)

  // 4. Invalid JSON in compile_json
  let json_err = try {
    ignore(@generate.compile_json("{not json"))
    false
  } catch {
    Generation(..) => true
    _ => false
  }
  assert_true(json_err)

  // 5. Empty rules object in compile_json must raise CompileError, not abort
  try
    ignore(@generate.compile_json("{\"name\":\"empty\",\"rules\":{}}"))
  catch {
    Generation(message~, detail=None) =>
      assert_eq(message, "Grammar must have a start rule")
    other => fail("unexpected error for empty JSON grammar: \{other}")
  } noraise {
    _ => fail("expected CompileError for empty JSON grammar")
  }

  // 6. Non-terminal rule in reserved word set must raise CompileError, not abort
  let bad_reserved = @grammar.Grammar(
    name="bad_reserved",
    reserved={ "kw": [Symbol("keyword")] },
    [
      ("root", Reserved("kw", Symbol("ident"))),
      ("keyword", Choice([Literal("if"), Literal("else")])),
      ("ident", @grammar.pattern("[a-z]+")),
    ],
  )
  try ignore(@generate.compile(bad_reserved)) catch {
    Generation(message~, detail=Some(_)) =>
      assert_true(message.contains("keyword"), msg=message)
    other => fail("unexpected error for nonterminal reserved word: \{other}")
  } noraise {
    _ => fail("expected CompileError for nonterminal reserved word")
  }
  try ignore(@generate.compile_json(Json(bad_reserved).stringify())) catch {
    Generation(message~, detail=Some(_)) =>
      assert_true(message.contains("keyword"), msg=message)
    other =>
      fail("unexpected JSON error for nonterminal reserved word: \{other}")
  } noraise {
    _ => fail("expected CompileError for JSON nonterminal reserved word")
  }

  // 7. External-only supertype in compile_json must raise CompileError, not abort
  let ext_supertype_json =
    #|{"name":"ext_sup","rules":{"root":{"type":"SYMBOL","name":"ext"}},"externals":[{"type":"SYMBOL","name":"ext"}],"supertypes":["ext"]}
  try ignore(@generate.compile_json(ext_supertype_json)) catch {
    Generation(message~, detail=Some(_)) =>
      assert_true(message.contains("ext"), msg=message)
    other => fail("unexpected error for external-only supertype: \{other}")
  } noraise {
    _ => fail("expected CompileError for external-only supertype")
  }

  // 7b. External-only symbol in BOTH supertypes and inline must preserve
  // upstream diagnostic + error ordering (SupertypeInlined, then inline error).
  let ext_inlined_supertype_json =
    #|{"name":"ext_sup_inline","rules":{"root":{"type":"SYMBOL","name":"ext"}},"externals":[{"type":"SYMBOL","name":"ext"}],"supertypes":["ext"],"inline":["ext"]}
  let ext_diags = []
  try
    ignore(
      @generate.compile_json(ext_inlined_supertype_json, diagnostics=ext_diags),
    )
  catch {
    Generation(message~, detail=Some(_)) => {
      assert_true(message.contains("cannot be inlined"), msg=message)
      assert_true(ext_diags.any(d => d is SupertypeInlined(name="ext")))
    }
    other =>
      fail("unexpected error for external-only inlined supertype: \{other}")
  } noraise {
    _ => fail("expected inline error for external-only inlined supertype")
  }

  // 8. Error precedence: empty-matching reserved nonterminal still reports
  // FlattenGrammarError::EmptyString rather than preempting with NonTokenReservedWord
  let empty_reserved = @grammar.Grammar(
    name="empty_reserved",
    reserved={ "kw": [Symbol("keyword")] },
    [
      ("root", Reserved("kw", Symbol("keyword"))),
      ("keyword", Choice([Literal("if"), Blank])),
    ],
  )
  try ignore(@generate.compile(empty_reserved)) catch {
    Generation(message~, detail=Some(_)) =>
      assert_true(message.contains("matches the empty string"), msg=message)
    other => fail("unexpected error for empty reserved nonterminal: \{other}")
  } noraise {
    _ => fail("expected empty-string error")
  }

  // 9. Deeply nested typed rules fail with CompileError instead of overflowing the stack
  let mut deep : @grammar.Rule = Literal("x")
  for _ in 0..<5000 {
    deep = Prec(Integer(1), deep)
  }
  let deep_grammar = @grammar.Grammar(name="deep", [("root", deep)])
  try ignore(@generate.compile(deep_grammar)) catch {
    Validation(InvalidGrammar(msg)) =>
      assert_true(msg.contains("nesting limit"), msg~)
    other => fail("unexpected error for deeply nested rule: \{other}")
  } noraise {
    _ => fail("expected nesting limit error for deeply nested rule")
  }
}
