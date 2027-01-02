///|
fn mini_lang() -> @treesitter.Language {
  let expr : @grammar.Rule = Symbol("expr")
  let stmt : @grammar.Rule = Symbol("stmt")
  let grammar = @grammar.Grammar(name="mini", extras=[@grammar.pattern("\\s+")]) <| [
    ("program", Repeat(stmt)),
    (
      "stmt",
      Choice([
        Symbol("let_stmt"),
        Symbol("block"),
        Symbol("expr_stmt"),
        Symbol("comment"),
      ]),
    ),
    (
      "let_stmt",
      Seq([
        Literal("let"),
        Field("name", Symbol("ident")),
        Literal("="),
        Field("value", expr),
        Literal(";"),
      ]),
    ),
    ("block", Seq([Literal("{"), Repeat(stmt), Literal("}")])),
    ("expr_stmt", Seq([expr, Literal(";")])),
    (
      "expr",
      Choice([
        Symbol("ident"),
        Symbol("number"),
        Symbol("string"),
        @grammar.prec_left(value=1, expr + Literal("+") + expr),
      ]),
    ),
    ("comment", @grammar.pattern("//[^\\n]*")),
    ("string", @grammar.pattern("\"[^\"\\n]*\"")),
    ("ident", @grammar.pattern("[a-zA-Z_\\p{L}][a-zA-Z0-9_\\p{L}]*")),
    ("number", @grammar.pattern("[0-9]+")),
  ]
  try! @generate.compile(grammar)
}

///|
fn host_lang() -> @treesitter.Language {
  let grammar = @grammar.Grammar(name="host", extras=[]) <| [
    (
      "document",
      Repeat(Choice([Symbol("block"), Symbol("comb_chunk"), Symbol("text")])),
    ),
    (
      "block",
      Seq([
        Literal("{{"),
        Field("lang", Symbol("lang_name")),
        Literal(":"),
        Field("body", Symbol("body")),
        Literal("}}"),
      ]),
    ),
    (
      "comb_chunk",
      Seq([Literal("<%"), Field("code", Symbol("comb_body")), Literal("%>")]),
    ),
    ("lang_name", @grammar.pattern("[a-z]+")),
    ("body", @grammar.pattern("[^}]+")),
    ("comb_body", @grammar.pattern("[^%]+")),
    ("text", @grammar.pattern("[^<{]+|<[^%]|\\{[^{]")),
  ]
  try! @generate.compile(grammar)
}

///|
fn mini_config() -> @highlight.HighlightConfiguration {
  let highlights =
    #|"let" @keyword
    #|(comment) @comment
    #|(string) @string
    #|(number) @number
    #|(ident) @variable
    #|((ident) @constant (#is-not? local))
  let locals =
    #|(block) @local.scope
    #|(let_stmt name: (ident) @local.definition value: (_) @local.definition-value)
    #|(ident) @local.reference
  let config = try! @highlight.HighlightConfiguration(
    mini_lang(),
    "mini",
    highlights,
    "",
    locals,
  )
  config.configure([
    "keyword", "comment", "string", "number", "variable", "constant",
  ])
  config
}

///|
fn host_config() -> @highlight.HighlightConfiguration {
  let highlights =
    #|"{{" @punctuation
    #|"}}" @punctuation
    #|"<%" @punctuation
    #|"%>" @punctuation
    #|(lang_name) @keyword
  let injections =
    #|((block lang: (lang_name) @injection.language body: (body) @injection.content))
    #|((comb_chunk code: (comb_body) @injection.content)
    #| (#set! injection.language "mini")
    #| (#set! injection.combined))
  let config = try! @highlight.HighlightConfiguration(
    host_lang(),
    "host",
    highlights,
    injections,
    "",
  )
  config.configure(["keyword", "punctuation"])
  config
}

///|
fn attr_cb(h : @highlight.Highlight, out : Array[Byte]) -> Unit {
  let attr = @utf8.encode("class=\"h\{h.0}\"")
  for b in attr {
    out.push(b)
  }
}

///|
/// Render via UTF-8 `highlight` + `render` and string `highlight_string` +
/// `render_string`, asserting byte-for-byte identical HTML, line offsets,
/// and reconstructed source slices.
fn assert_string_matches_utf8(
  highlighter : @highlight.Highlighter,
  config : @highlight.HighlightConfiguration,
  source : StringView,
  inject : (String) -> @highlight.HighlightConfiguration?,
) -> Unit raise {
  let utf8_bytes = @utf8.encode(source)

  let utf8_events = highlighter
    .highlight(config, utf8_bytes, inject)
    .iter()
    .collect()
  let str_events = highlighter
    .highlight_string(config, source, inject)
    .collect()

  // Verify every string Source event has exact view offsets and concatenates back to `source`.
  let rebuilt = StringBuilder()
  let mut cursor = 0
  let utf8_norm : Array[String] = []
  for ev in utf8_events {
    match ev {
      Ok(HighlightStart(h)) => utf8_norm.push("S(\{h.0})")
      Ok(HighlightEnd) => utf8_norm.push("E")
      Ok(Source(start~, end~)) => {
        let piece = @utf8.decode(utf8_bytes[start:end])
        utf8_norm.push("T(\{piece})")
      }
      Err(e) => fail("unexpected utf8 highlight error: \{e}")
    }
  }
  let str_norm : Array[String] = []
  for ev in str_events {
    match ev {
      Ok(Start(h)) => str_norm.push("S(\{h.0})")
      Ok(End) => str_norm.push("E")
      Ok(Text(start~, text~)) => {
        assert_eq(start, cursor)
        assert_eq(source[start:start + text.length()], text)
        rebuilt.write_stringview(text)
        cursor += text.length()
        str_norm.push("T(\{text})")
      }
      Err(e) => fail("unexpected string highlight error: \{e}")
    }
  }
  assert_eq(cursor, source.length())
  assert_eq(rebuilt.to_string(), source.to_owned())
  assert_eq(str_norm, utf8_norm)

  // Verify HtmlRenderer::render_string matches HtmlRenderer::render byte-for-byte.
  let r_utf8 = @highlight.HtmlRenderer()
  r_utf8.render(utf8_events.iter(), utf8_bytes[:], attr_cb)
  let r_str = @highlight.HtmlRenderer()
  r_str.render_string(str_events.iter(), attr_cb)
  assert_eq(r_str.html, r_utf8.html)
  assert_eq(r_str.line_offsets, r_utf8.line_offsets)
  assert_eq(r_str.lines().collect(), r_utf8.lines().collect())
}

///|
test "highlight_string matches UTF-8 across Unicode, BOM, emoji, combining chars, and locals" {
  let highlighter = @highlight.Highlighter()
  let config = mini_config()
  let unicode_code = "\u{FEFF}// 注释 😀 e\u{0301} \"quote\"\nlet 变量 = \"a😀中<>&'\";\nlet α = 变量 + global_const;\n{\n  let 变量 = 变量 + 1;\n  变量 + α + other_global;\n}\n变量 + 42;\n"
  assert_string_matches_utf8(highlighter, config, unicode_code[:], _ => None)

  // Explicitly assert local vs non-local highlight distinction:
  // "variable" is index 4, "constant" is index 5 in `mini_config()`.
  let renderer = @highlight.HtmlRenderer()
  let events = highlighter.highlight_string(config, unicode_code[:], _ => None)
  renderer.render_string(events, attr_cb)
  let html = renderer.lines().collect().join("")
  assert_true(html.contains("<span class=\"h4\">变量</span>"))
  assert_true(html.contains("<span class=\"h4\">α</span>"))
  assert_true(html.contains("<span class=\"h5\">global_const</span>"))
  assert_true(html.contains("<span class=\"h5\">other_global</span>"))
  assert_false(html.contains("<span class=\"h5\">变量</span>"))
  assert_false(html.contains("<span class=\"h5\">α</span>"))
}

///|
test "highlight_string works on nonzero-offset StringView slices" {
  let highlighter = @highlight.Highlighter()
  let config = mini_config()
  let inner = "let 😀_v = \"中\" + 1;\n"
  let padded = "PREFIX😀中" + inner + "SUFFIX🚀"
  // "PREFIX😀中" has 6 + 2 + 1 = 9 UTF-16 code units
  let view = padded[9:9 + inner.length()]
  assert_eq(view.to_owned(), inner)
  assert_string_matches_utf8(highlighter, config, view, _ => None)
}

///|
test "highlight_string handles empty and trailing unhighlighted text" {
  let highlighter = @highlight.Highlighter()
  let config = mini_config()

  let empty = highlighter.highlight_string(config, ""[:], _ => None).collect()
  assert_eq(empty, [])

  let spaces = highlighter
    .highlight_string(config, "  \n "[:], _ => None)
    .collect()
  assert_eq(spaces, [Ok(Text(start=0, text="  \n "[:]))])

  assert_string_matches_utf8(highlighter, config, "let x = 1;   \n"[:], _ => {
    None
  })
}

///|
test "highlight_string supports dynamic and combined injections with Unicode" {
  let highlighter = @highlight.Highlighter()
  let host = host_config()
  let mini = mini_config()
  let inject = (name : String) => {
    if name == "mini" {
      Some(mini)
    } else if name == "host" {
      Some(host)
    } else {
      None
    }
  }
  let doc = "头😀 {{mini: let x = \"中\" + 1; x;}} 尾<% let y = %>间隔😀<% 2 + y; %>结束"
  assert_string_matches_utf8(highlighter, host, doc[:], inject)
}

///|
test "render_string handles CRLF split across events, lone CR, and reset after error" {
  let cr_hl = @highlight.Highlight(1)
  let renderer = @highlight.HtmlRenderer()
  renderer.set_carriage_return_highlight(Some(cr_hl))

  // 1. CRLF split across two Text events: must NOT emit CR highlight
  let split_crlf : Array[
    Result[@highlight.StringHighlightEvent, @highlight.HighlightError],
  ] = [Ok(Text(start=0, text="a\r"[:])), Ok(Text(start=2, text="\nb"[:]))]
  renderer.render_string(split_crlf.iter(), attr_cb)
  assert_eq(renderer.lines().collect(), ["a\n", "b\n"])

  // 2. Lone CR followed by non-LF across events + lone CR at EOF
  renderer.reset()
  let lone_crs : Array[
    Result[@highlight.StringHighlightEvent, @highlight.HighlightError],
  ] = [
    Ok(Start(Highlight(0))),
    Ok(Text(start=0, text="a😀\r"[:])),
    Ok(Text(start=4, text="b\r"[:])),
    Ok(End),
  ]
  renderer.render_string(lone_crs.iter(), attr_cb)
  assert_eq(renderer.lines().collect(), [
    "<span class=\"h0\">a😀<span class=\"h1\"></span>b<span class=\"h1\"></span></span>\n",
  ])

  // 3. Error after pending CR, followed by reset() and fresh render must not crash or leak CR
  renderer.reset()
  let failing : Array[
    Result[@highlight.StringHighlightEvent, @highlight.HighlightError],
  ] = [Ok(Text(start=0, text="longer text before cr\r"[:])), Err(Cancelled)]
  let saw_cancel = try {
    renderer.render_string(failing.iter(), attr_cb)
    false
  } catch {
    Cancelled => true
    _ => false
  }
  assert_true(saw_cancel)
  renderer.reset()
  let fresh : Array[
    Result[@highlight.StringHighlightEvent, @highlight.HighlightError],
  ] = [Ok(Text(start=0, text="ok"[:]))]
  renderer.render_string(fresh.iter(), attr_cb)
  assert_eq(renderer.lines().collect(), ["ok\n"])

  // 4. Verify HighlightEvent constructors still resolve unambiguously without type annotation
  let byte_ev = @highlight.Source(start=0, end=1)
  let byte_start = @highlight.HighlightStart(Highlight(0))
  let byte_end = @highlight.HighlightEnd
  assert_eq([byte_start, byte_ev, byte_end].length(), 3)
}

///|
test "highlight_string honors cancellation flag and reuses Highlighter cleanly" {
  let highlighter = @highlight.Highlighter()
  let config = mini_config()
  let big = "let x = 1 + 2;\n".repeat(200)

  // 1. Cancel during parsing
  let cancel = Ref(1)
  let cancelled_parse = try {
    ignore(
      highlighter.highlight_string(config, big[:], cancellation_flag=cancel, _ => {
        None
      }),
    )
    false
  } catch {
    Cancelled => true
    _ => false
  }
  assert_true(cancelled_parse)

  // 2. Cancel mid-iteration after parsing succeeds
  cancel.val = 0
  let mut saw_mid_cancel = false
  let mut count = 0
  for
    ev in highlighter.highlight_string(
      config,
      big[:],
      cancellation_flag=cancel,
      _ => None,
    ) {
    match ev {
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

  // 3. Reset flag and reuse same Highlighter across string and UTF-8 calls
  cancel.val = 0
  assert_string_matches_utf8(highlighter, config, "let x = 1 + 2;"[:], _ => None)
}
