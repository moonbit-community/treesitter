///|
fn tags_test_lang() -> @treesitter.Language {
  let stmt : @grammar.Rule = Symbol("_stmt")
  let grammar = @grammar.Grammar(
    name="tags_demo",
    extras=[@grammar.pattern("[ \\t\\r\\n]+")],
  ) <| [
    ("program", Repeat(stmt)),
    (
      "_stmt",
      Choice([
        Symbol("comment"),
        Symbol("fn_def"),
        Symbol("let_stmt"),
        Symbol("block"),
        Symbol("call_stmt"),
        Symbol("ignore_stmt"),
      ]),
    ),
    (
      "fn_def",
      Seq([
        Literal("fn"),
        Field("name", Symbol("ident")),
        Literal("("),
        Literal(")"),
        Symbol("block"),
      ]),
    ),
    (
      "let_stmt",
      Seq([
        Literal("let"),
        Field("name", Symbol("ident")),
        Literal("="),
        Symbol("expr"),
        Literal(";"),
      ]),
    ),
    ("block", Seq([Literal("{"), Repeat(stmt), Literal("}")])),
    ("call_stmt", Seq([Symbol("call_expr"), Literal(";")])),
    (
      "ignore_stmt",
      Seq([Literal("ignore"), Field("name", Symbol("ident")), Literal(";")]),
    ),
    (
      "call_expr",
      Choice([
        Seq([
          Symbol("string"),
          Literal("."),
          Field("name", Symbol("ident")),
          Literal("("),
          Literal(")"),
        ]),
        Seq([Field("name", Symbol("ident")), Literal("("), Literal(")")]),
        Seq([Field("name", Symbol("multi_name")), Literal("("), Literal(")")]),
      ]),
    ),
    ("expr", Choice([Symbol("call_expr"), Symbol("ident"), Symbol("string")])),
    ("comment", @grammar.pattern("//[^\\n]*")),
    ("string", @grammar.pattern("\"[^\"\\n]*\"")),
    ("multi_name", @grammar.pattern("`[^`]+`")),
    ("ident", @grammar.pattern("[a-zA-Z_\\p{L}][a-zA-Z0-9_\\p{L}]*")),
  ]
  try! @generate.compile(grammar)
}

///|
fn tags_test_config() -> @tags.TagsConfiguration {
  let tags_query =
    #|((comment)* @doc
    #| .
    #| (fn_def name: (ident) @name) @definition.function
    #| (#strip! @doc "^//\\s*")
    #| (#select-adjacent! @doc @definition.function))
    #|
    #|((call_expr name: (ident) @name) @reference.call
    #| (#is-not? local))
    #|
    #|(call_expr name: (multi_name) @name) @reference.call
    #|
    #|(ignore_stmt name: (ident) @ignore)
  let locals_query =
    #|(block) @local.scope
    #|(let_stmt name: (ident) @local.definition)
  try! TagsConfiguration(tags_test_lang(), tags_query, locals_query)
}

///|
/// Assert that `generate_tags_string` matches `generate_tags` (UTF-8) on every
/// non-ignored tag's sliced text, line preview, docs, UTF-16 column range,
/// rows, definition flag, and syntax type id.
fn assert_tags_match_utf8(
  ctx : @tags.TagsContext,
  config : @tags.TagsConfiguration,
  source : StringView,
) -> Array[@tags.StringTag] raise {
  let utf8_bytes = @utf8.encode(source)
  let (byte_iter, byte_err) = ctx.generate_tags(config, utf8_bytes)
  let byte_tags : Array[@tags.Tag] = []
  for item in byte_iter.iter() {
    match item {
      Ok(tag) => if tag.range.0 != 0x7FFFFFFF { byte_tags.push(tag) }
      Err(e) => fail("unexpected byte tag error: \{e}")
    }
  }

  let (str_iter, str_err) = ctx.generate_tags_string(config, source)
  let str_tags : Array[@tags.StringTag] = []
  for item in str_iter {
    match item {
      Ok(tag) => str_tags.push(tag)
      Err(e) => fail("unexpected string tag error: \{e}")
    }
  }

  assert_eq(str_err, byte_err)
  assert_eq(str_tags.length(), byte_tags.length())
  for i in 0..<str_tags.length() {
    let st = str_tags[i]
    let bt = byte_tags[i]
    assert_eq(st.is_definition, bt.is_definition)
    assert_eq(st.syntax_type_id, bt.syntax_type_id)
    assert_eq(st.docs, bt.docs)
    assert_eq(st.span.0.row, bt.span.0.row)
    assert_eq(st.span.1.row, bt.span.1.row)
    assert_eq(st.utf16_column_range(), bt.utf16_column_range)
    assert_eq(
      source.exact_view(start=st.range.0, end=st.range.1).to_owned(),
      @utf8.decode(utf8_bytes[bt.range.0:bt.range.1]),
    )
    assert_eq(
      source.exact_view(start=st.name_range.0, end=st.name_range.1).to_owned(),
      @utf8.decode(utf8_bytes[bt.name_range.0:bt.name_range.1]),
    )
    assert_eq(
      source.exact_view(start=st.line_range.0, end=st.line_range.1).to_owned(),
      @utf8.decode(utf8_bytes[bt.line_range.0:bt.line_range.1]),
    )
  }
  str_tags
}

///|
test "generate_tags_string matches UTF-8 for Unicode emoji columns, BOM, docs, #strip!, and locals" {
  let ctx = @tags.TagsContext()
  let config = tags_test_config()

  // Exact upstream Unicode column fixture: "\"❤️❤️❤️\".hello_α_ω();"
  // Each '❤️' is U+2764 + U+FE0F = 2 UTF-16 code units -> 3 * 2 = 6;
  // '"' (1) + 6 + '"' (1) + '.' (1) = 9; "hello_α_ω" is 9 UTF-16 units -> (9, 18).
  let heart_src = "\"\u{2764}\u{FE0F}\u{2764}\u{FE0F}\u{2764}\u{FE0F}\".hello_α_ω();"
  let heart_tags = assert_tags_match_utf8(ctx, config, heart_src[:])
  assert_eq(heart_tags.length(), 1)
  assert_eq(
    heart_tags[0].span,
    ({ row: 0, column: 9, }, { row: 0, column: 18, }),
  )
  assert_eq(heart_tags[0].utf16_column_range(), (9, 18))
  assert_eq(
    heart_src[heart_tags[0].name_range.0:heart_tags[0].name_range.1],
    "hello_α_ω",
  )

  // Rich document: BOM, non-adjacent + adjacent Unicode docs, empty-after-strip doc,
  // local shadowing, and multiple tags on the same line (exercising row line cache).
  let doc = "\u{FEFF}// detached comment\n\n// 文档 😀 第一行\n// 文档 第二行\nfn 函数α() {\n  let 局部 = \"ok\";\n  局部();\n  外部_a(); 外部_b();\n}\n//   \nfn empty_doc() {}\nfn no_doc() {}\n"
  let tags = assert_tags_match_utf8(ctx, config, doc[:])
  let names = tags.map(t => {
    doc.exact_view(start=t.name_range.0, end=t.name_range.1).to_owned()
  })
  // `局部()` must be filtered out because of `(#is-not? local)`
  assert_eq(names, ["函数α", "外部_a", "外部_b", "empty_doc", "no_doc"])
  assert_eq(tags[0].docs, Some("文档 😀 第一行\n文档 第二行"))
  assert_eq(tags[3].docs, Some(""))
  assert_eq(tags[4].docs, None)
}

///|
test "generate_tags_string works on nonzero-offset StringView slices and multiline names" {
  let ctx = @tags.TagsContext()
  let config = tags_test_config()
  let inner = "  😀; `multi😀\nline_名`();\n"
  let padded = "PREFIX😀中" + inner + "SUFFIX🚀"
  let view = padded[9:9 + inner.length()]
  let tags = assert_tags_match_utf8(ctx, config, view)
  assert_eq(tags.length(), 1)
  let tag = tags[0]
  assert_eq(tag.span.0.row, 0)
  assert_eq(tag.span.1.row, 1)
  // For multiline names, `utf16_column_range().1` exceeds `span.1.column`
  assert_true(tag.utf16_column_range().1 > tag.span.1.column)
  assert_eq(
    tag.utf16_column_range(),
    (
      tag.span.0.column,
      tag.span.0.column + (tag.name_range.1 - tag.name_range.0),
    ),
  )
}

///|
test "generate_tags_string preserves 180 UTF-8-byte line preview budget with CJK and emoji" {
  let ctx = @tags.TagsContext()
  let config = tags_test_config()
  // Build a line longer than 180 UTF-8 bytes with CJK (3 bytes) and emoji (4 bytes)
  let long_line = "  fn f() {} // " + "中😀".repeat(40) + "\n"
  let tags = assert_tags_match_utf8(ctx, config, long_line[:])
  assert_eq(tags.length(), 1)
  let preview = long_line.exact_view(
    start=tags[0].line_range.0,
    end=tags[0].line_range.1,
  )
  assert_true(@utf8.encode(preview).length() <= 180)
  assert_true(@utf8.encode(preview).length() >= 176)
}

///|
test "generate_tags_string filters trailing @ignore sentinel and clears stale included_ranges" {
  let lang = tags_test_lang()
  let config = tags_test_config()

  // 1. Trailing @ignore must never leak sentinel tag in generate_tags_string
  let src = "foo(); ignore bar;"
  let ctx = @tags.TagsContext()
  let (str_iter, has_err) = ctx.generate_tags_string(config, src[:])
  assert_false(has_err)
  let tags = str_iter.collect().map(r => r.unwrap())
  assert_eq(tags.length(), 1)
  assert_eq(src[tags[0].name_range.0:tags[0].name_range.1], "foo")

  // 2. Reused parser with stale included_ranges covering only a tiny prefix
  let parser = @treesitter.Parser(lang)
  parser.set_included_ranges([
    {
      start_byte: 0,
      end_byte: 4,
      start_point: Point(0, 0),
      end_point: Point(0, 4),
    },
  ])
  let reused_ctx = @tags.TagsContext(parser~)
  let full_src = "alpha(); beta();"
  let (reused_iter, reused_err) = reused_ctx.generate_tags_string(
    config,
    full_src[:],
  )
  assert_false(reused_err)
  let reused_names = reused_iter
    .collect()
    .map(r => {
      let t = r.unwrap()
      full_src[t.name_range.0:t.name_range.1].to_owned()
    })
  assert_eq(reused_names, ["alpha", "beta"])
}

///|
test "generate_tags_string handles empty input, cancellation, and context reuse" {
  let ctx = @tags.TagsContext()
  let config = tags_test_config()

  // Empty input
  let (empty_iter, empty_err) = ctx.generate_tags_string(config, ""[:])
  assert_false(empty_err)
  assert_eq(empty_iter.collect(), [])

  // Parse-time cancellation
  let big = "foo();\n".repeat(200)
  let cancel = Ref(1)
  let cancelled_parse = try {
    ignore(ctx.generate_tags_string(config, big[:], cancellation_flag=cancel))
    false
  } catch {
    Cancelled => true
    _ => false
  }
  assert_true(cancelled_parse)

  // Mid-iteration cancellation
  cancel.val = 0
  let (iter, _) = ctx.generate_tags_string(
    config,
    big[:],
    cancellation_flag=cancel,
  )
  let mut saw_mid_cancel = false
  let mut count = 0
  for item in iter {
    match item {
      Err(Cancelled) => {
        saw_mid_cancel = true
        break
      }
      Err(e) => fail("unexpected error: \{e}")
      Ok(_) => {
        count += 1
        if count == 5 {
          cancel.val = 1
        }
      }
    }
  }
  assert_true(saw_mid_cancel)

  // Context reuse after cancellation
  cancel.val = 0
  ignore(assert_tags_match_utf8(ctx, config, "fn ok() { run(); }"[:]))
}

///|
test "overlapping tag iterators from the same TagsContext stay isolated" {
  let ctx = @tags.TagsContext()
  let config = tags_test_config()
  let src_a = "alpha(); gamma();"
  let src_b = b"bar(); baz();"
  let src_c = "😀(); delta();"

  // Obtain three live iterators from the same context before consuming any of them.
  let (iter_a, _) = ctx.generate_tags_string(config, src_a[:])
  let (iter_b, _) = ctx.generate_tags(config, src_b)
  let (iter_c, _) = ctx.generate_tags_string(config, src_c[:])

  let names_a = iter_a
    .collect()
    .map(r => {
      let t = r.unwrap()
      src_a[t.name_range.0:t.name_range.1].to_owned()
    })
  let names_b = iter_b
    .iter()
    .collect()
    .map(r => {
      let t = r.unwrap()
      @utf8.decode(src_b[t.name_range.0:t.name_range.1])
    })
  let names_c = iter_c
    .collect()
    .map(r => {
      let t = r.unwrap()
      src_c[t.name_range.0:t.name_range.1].to_owned()
    })

  assert_eq(names_a, ["alpha", "gamma"])
  assert_eq(names_b, ["bar", "baz"])
  assert_eq(names_c, ["delta"])

  // Exhausted iterators must remain fused (returning None) even after their
  // cursor has been returned to the pool and reused by a subsequent call.
  let (iter_d, _) = ctx.generate_tags(config, b"reused();")
  assert_eq(iter_a.next(), None)
  assert_eq(iter_b.next(), None)
  assert_eq(iter_c.next(), None)
  let names_d = iter_d
    .iter()
    .collect()
    .map(r => {
      let t = r.unwrap()
      @utf8.decode(b"reused();"[t.name_range.0:t.name_range.1])
    })
  assert_eq(names_d, ["reused"])

  // Legacy byte path with stale included ranges extending past EOF must not abort
  // when a `#is-not? local` capture's range ends past `source.length()`.
  let stale_lang = try! @generate.compile(
    Grammar(name="stale_oob", extras=[]) <| [
      ("root", Symbol("ident")),
      ("ident", @grammar.pattern("[a-z]+")),
    ],
  )
  let stale_cfg = try! @tags.TagsConfiguration(
    stale_lang, "((ident) @name @reference.call (#is-not? local))", "",
  )
  let stale_parser = @treesitter.Parser(stale_lang)
  stale_parser.set_included_ranges([
    {
      start_byte: 0,
      end_byte: 3,
      start_point: Point(0, 0),
      end_point: Point(0, 3),
    },
    {
      start_byte: 6,
      end_byte: 8,
      start_point: Point(0, 6),
      end_point: Point(0, 8),
    },
  ])
  let stale_ctx = @tags.TagsContext(parser=stale_parser)
  let (stale_iter, _) = stale_ctx.generate_tags(stale_cfg, b"foo")
  let stale_tags = stale_iter.iter().collect().map(r => r.unwrap())
  assert_eq(stale_tags.length(), 1)
  assert_true(stale_tags[0].name_range.1 > 3)
}
