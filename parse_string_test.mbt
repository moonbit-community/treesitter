// Tests for zero-copy UTF-16LE `Parser::parse_string`, `Node::string_text`,
// and `TextProvider` for `String` / `StringView`.

///|
/// Compact tables for tree-sitter-json (same tables as `grammars/json`).
let json_test_tables : String =
  #|AdgODw8ZAA8AIAcCAgSvAWAAAQoBAQEGCwwDCgUABwMJAQsCDQACAQ8DAB4AAgAIAQgACAECAg8MHQIBAwMbDAMCEQATAxYB
  #|GQIcAAIBAAcbBwMHAwkAHwAINwEVAhsDBCEACQEBAgQJBAMKIwAJAQECBAkUA+gCAgMBDiULAAECAwUGBwoLDA0AEAEnDBAB
  #|KQgQFwcDAQ4HAQEJAQULAQcdARAIAxETFA0EBCsBKww8AS0VPAEcDTwBLww8ATEIECkFAwEOCwEHMwEDFAESHwEUBDUBBzkB
  #|DhIBFTcCCAkEOQEOOwEHEwEVPQMNAT8BDQFBAA0MAwEORAECRgEDFgEXAAwJSAECSgEGGAEYAxkETAEDGQIZBAsBBxsCXQAC
  #|JgROAQYaAiYEUAECUwUmBFUBAlgBGQAApQEEUwICAwAHAVoDBwRYAgIGAAcDXAEAAAYJXgEEGQAiIiI2AQIFIBwcHBoCABIQ
  #|EBAOYAAAAAEIAQEDAAEBBg8ADA8BAhABAQIEAQECEQEBAggAFgEBABYHBhYCAAABAgEGAgQQBAgBBAQIAREECAkIAQECCQEB
  #|BhQALgQBBhQDAQYBEQINARACSgETAg0BEQMbAQQCFAACDQETAQ0MAgcAAQIFAQECEgABABcKAgYBAQITAAEGFQKFAQAABh4E
  #|EwEBAhcBAQILAQECCgEBAg4BAQIMAQECDwECBhcAIAMXAQEBCAQBAgYYAA8DCgEBAQgEAQEGEgDxAVwBBwEBAg0ZA2VuZAF7
  #|ASwBfQE6AVsBXQEiDnN0cmluZ19jb250ZW50D2VzY2FwZV9zZXF1ZW5jZQZudW1iZXIEdHJ1ZQVmYWxzZQRudWxsB2NvbW1l
  #|bnQIZG9jdQAIGgZfdmFsdWUGb2JqZWN0BHBhaXIFYXJyYXkGAl8CD18KZwEQBDgJX3JlcGVhdDEOAjkABA4BDQE8AAQNBwMA
  #|A2tleQUBYg0CAAAAAgIBAAIEGQIBAgABAwMAAQYABAUAAAAAGQAEABEABQEACAAgFR0AFgAAAM0DAAECACAARywCFQ4iHCwX
  #|LQcvAzAjOhlbGlwSXRtmCG4RdA57Fn0YAgkUBRIEJgAIJANiCAAABgkCAxQACBwDRAAIHQNeAAgSA7gBAAggAiMBIQDwAQIA
  #|AwIeBgMDXgAJAgEYDAAAAggFA1QACCsDXgEgAQQADAEqAD8BBQEyAQICEQAEDAkTA1oACCYDYAkADAMjA2AEfQUBCAsDwgDY
  #|AQUBCCcDygIIASgECAMPA9gCCAEpBAgBDAQIAxAD5AIIAwoD5gIIAwkD6gIIAQ0BCBMJIiIvIlwiYiJmIm4iciJ0InUiAR0A
  #|AIMBAwIVDQqgAgAVngIAAVEAAPoCAADMBQAAnwYAALQGCQUAAAEGAAABBwBPBAADCB8A6AEBIQD6AQkhCAAAFAAwAHQCGAEe
  #|BRgBHwgYAQICGAAJEwEDAvsCBiAHEgAEAgD3AgYIAAASBCoCHAEBCFgTCQAAAQoAAgglA1wACAYFigEAQAAQAQMJEAUIJANg
  #|CQEmAAQQASUCEAACgAIOAQsAAAEMAAABDQAAAQ4BAwQBCCsEAGMAAQAAHaMFBQRqc29uAJoCAhARHCoNAAcHEwwNChEUCwAY
  #|CA==

///|
fn json_test_language() -> @treesitter.Language raise {
  Language(@language.Language::from_compact_base64(json_test_tables))
}

///|
fn string_to_u16_le_bytes(s : StringView) -> Bytes {
  Bytes::makei(s.length() * 2, i => {
    let u = s[i / 2].to_int()
    (if i % 2 == 0 { u & 0xFF } else { u >> 8 }).to_byte()
  })
}

///|
fn parse_utf16_le_reference(
  parser : @treesitter.Parser,
  bytes : Bytes,
) -> @treesitter.Tree? {
  parser.parse_custom_encoding(
    chunk => {
      let (len, cp) = @runtime.decode_utf16_le(chunk)
      (cp, len.reinterpret_as_int())
    },
    (byte, _) => if byte < bytes.length() { bytes[byte:] } else { b""[:] },
  )
}

///|
fn assert_trees_equal(a : @treesitter.Node, b : @treesitter.Node) -> Unit raise {
  assert_eq(a.kind(), b.kind())
  assert_eq(a.start_byte(), b.start_byte())
  assert_eq(a.end_byte(), b.end_byte())
  assert_eq(a.start_position(), b.start_position())
  assert_eq(a.end_position(), b.end_position())
  assert_eq(a.child_count(), b.child_count())
  for i in 0..<a.child_count() {
    assert_trees_equal(a.child(i).unwrap(), b.child(i).unwrap())
  }
}

///|
test "parse_string matches parse_utf16_le across ASCII, CJK, emoji, BOM, and slices" {
  let lang = json_test_language()
  let parser = @treesitter.Parser()
  parser.set_language(lang)
  let samples : Array[StringView] = [
    "{\"a\": 1, \"b\": [true, false, null]}",
    "{\"键\": \"你好世界\", \"emoji\": \"🚀🔥😀\", \"mix\": \"a😀中b\"}",
    "\u{FEFF}{\"bom\": 42}",
    "prefix: {\"sliced\": \"café ☕\"}"[8:],
    "{\"lines\": [\n  \"第一行\",\n  \"🚀 line 2\"\n]}",
  ]
  for sample in samples {
    let expected = parse_utf16_le_reference(
      parser,
      string_to_u16_le_bytes(sample),
    ).unwrap()
    let actual = parser.parse_string(sample).unwrap()
    assert_trees_equal(actual.root_node(), expected.root_node())
    assert_eq(actual.root_node().to_sexp(), expected.root_node().to_sexp())
  }
}

///|
test "parse_string matches parse_utf16_le on unpaired surrogates" {
  let lang = json_test_language()
  let parser = @treesitter.Parser()
  parser.set_language(lang)
  // Construct `"a<0xD800>b<0xDC00>c"` as UTF-16LE bytes -> unchecked String.
  let units : Array[UInt16] = [
    0x22, // "
     0x61, // a
     0xD800, // unpaired high surrogate
     0x62, // b
     0xDC00, // unpaired low surrogate
     0x63, // c
     0x22, // "
  ]
  let raw_bytes = Bytes::makei(units.length() * 2, i => {
    let u = units[i / 2].to_int()
    (if i % 2 == 0 { u & 0xFF } else { u >> 8 }).to_byte()
  })
  let s = raw_bytes.to_unchecked_string()
  let expected = parse_utf16_le_reference(parser, raw_bytes).unwrap()
  let actual = parser.parse_string(s).unwrap()
  assert_trees_equal(actual.root_node(), expected.root_node())
  let str_node = actual.root_node().named_child(0).unwrap()
  assert_eq(str_node.string_text(s), s[:])
}

///|
test "parse_string matches parse_utf16_le with included ranges" {
  let lang = json_test_language()
  let parser = @treesitter.Parser()
  parser.set_language(lang)
  let source = "xx{\"ok\": [1, 2]}yy"
  // Included range slicing out `{"ok": [1, 2]}` (units 2..16 -> bytes 4..32).
  let ranges : Array[@treesitter.Range] = [
    {
      start_byte: 4,
      end_byte: 32,
      start_point: Point(0, 4),
      end_point: Point(0, 32),
    },
  ]
  parser.set_included_ranges(ranges)
  let expected = parse_utf16_le_reference(
    parser,
    string_to_u16_le_bytes(source),
  ).unwrap()
  let actual = parser.parse_string(source).unwrap()
  assert_trees_equal(actual.root_node(), expected.root_node())
  assert_eq(actual.root_node().string_text(source), "{\"ok\": [1, 2]}")
}

///|
test "Node::string_text and QueryCursor TextProvider work on String and StringView" {
  let lang = json_test_language()
  let parser = @treesitter.Parser()
  parser.set_language(lang)
  let full = "skip: {\"greeting\": \"你好🚀\", \"count\": 42}"
  let view = full[6:]
  let tree = parser.parse_string(view).unwrap()
  let root = tree.root_node()
  assert_eq(root.string_text(view), view)

  // Query with `#eq?` and `#match?` predicates on StringView and String.
  let query = @treesitter.Query(
    lang,
    (
      #|(pair
      #|  key: (string (string_content) @k)
      #|  value: (string (string_content) @v)
      #|  (#eq? @k "greeting")
      #|  (#match? @v "你好"))
    ),
  )
  let cursor = @treesitter.QueryCursor()
  let captures : Array[StringView] = []
  let matches = cursor.matches(query, root, view)
  while matches.next() is Some(m) {
    for c in m.captures() {
      captures.push(c.node.string_text(view))
    }
  }
  assert_eq(captures, ["greeting", "你好🚀"])

  // Also check `String` (owned) directly as `TextProvider`.
  let owned = view.to_owned()
  let tree2 = parser.parse_string(owned).unwrap()
  let mut count = 0
  let matches2 = cursor.matches(query, tree2.root_node(), owned)
  while matches2.next() is Some(_) {
    count += 1
  }
  assert_eq(count, 1)
}

///|
test "parse_string supports incremental Tree::edit" {
  let lang = json_test_language()
  let parser = @treesitter.Parser()
  parser.set_language(lang)
  let old_src = "{\"a\": \"你好\", \"b\": 1}"
  let new_src = "{\"a\": \"你好\", \"b\": 200}"
  let tree = parser.parse_string(old_src).unwrap()
  // Unit 17 is `'1'` (byte 34..36), replaced by `"200"` (bytes 34..40).
  tree.edit({
    start_byte: 34,
    old_end_byte: 36,
    new_end_byte: 40,
    start_position: Point(0, 34),
    old_end_position: Point(0, 36),
    new_end_position: Point(0, 40),
  })
  let edited = parser.parse_string(new_src, old_tree=tree).unwrap()
  let fresh = parser.parse_string(new_src).unwrap()
  assert_trees_equal(edited.root_node(), fresh.root_node())
  assert_eq(edited.root_node().string_text(new_src), new_src[:])
}

///|
test "parse_string does not reuse incompatible UTF-8 old_tree" {
  let lang = json_test_language()
  let parser = @treesitter.Parser()
  parser.set_language(lang)
  let utf8_tree = parser.parse(b"1234").unwrap()
  assert_eq(utf8_tree.root_node().end_byte(), 4)
  let str_tree = parser.parse_string("1234", old_tree=utf8_tree).unwrap()
  assert_eq(str_tree.root_node().end_byte(), 8)
  assert_eq(str_tree.root_node().string_text("1234"), "1234")
}

///|
test "parse_string resets instead of resuming a cancelled UTF-8 parse" {
  let lang = json_test_language()
  let parser = @treesitter.Parser()
  parser.set_language(lang)
  let big_utf8 = b"[" + b"1,".repeat(500) + b"1]"
  let cancelled = parser.parse_with_options(
    (byte, _) => if byte < big_utf8.length() { big_utf8[byte:] } else { b""[:] },
    options=ParseOptions(progress_callback=_ => Break),
  )
  assert_true(cancelled is None)
  let src = "{\"ok\": 1234}"
  let tree = parser.parse_string(src).unwrap()
  assert_eq(tree.root_node().end_byte(), src.length() * 2)
  assert_eq(tree.root_node().string_text(src), src[:])
}

///|
test "cross-encoding parse resets even if cancelled while only extras were consumed" {
  let lang = json_test_language()
  let parser = @treesitter.Parser()
  parser.set_language(lang)
  // Leading hidden comments keep the parser in state 1 with zero visible nodes
  // (`has_outstanding_parse() == false`), so `outstanding_encoding` alone must
  // trigger reset when switching from UTF-16LE back to UTF-8.
  let src = "/*c*/".repeat(120) + "1234"
  let cancelled = parser.parse_string(
    src,
    options=ParseOptions(progress_callback=_ => Break),
  )
  assert_true(cancelled is None)
  let utf8 = @utf8.encode(src)
  let tree = parser.parse(utf8).unwrap()
  assert_eq(tree.root_node().end_byte(), utf8.length())
  assert_eq(
    tree.root_node().to_sexp(),
    "(document " + "(comment) ".repeat(120) + "(number))",
  )
}

///|
test "panic Node::string_text rejects UTF-8 tree" {
  let lang = json_test_language()
  let parser = @treesitter.Parser()
  parser.set_language(lang)
  let tree = parser.parse(b"{\"a\": 1}").unwrap()
  ignore(tree.root_node().string_text("{\"a\": 1}"))
}
