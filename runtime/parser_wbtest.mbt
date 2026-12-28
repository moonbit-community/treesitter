///|
/// tree-sitter's `extra_non_terminals` test grammar: `module` is
/// `a b c d`, and `comment`s (non-terminal extras) may appear anywhere.
/// Pre-compiled from its `grammar.json` into the compact base64 format so
/// `runtime` has no test dependency on the parser generator.
let extra_non_terminals_tables : String =
  #|AZEDDg8JAAcACAIBAAQSDAABBQEHAwADAwUDAwAHEwABOwMHAQICAQgDAgUGAwkBAAMDCgQLAQMEAwoEDQEEBQMKBA8BAAYC
  #|CgcBEQEABgAWAAALEwAAAAEIAQECBwEASgUBAgQBAQAKMwUBAQIGAQEGBwQAAAEBBggBAAAJA2VuZAFhAWIBYwFkDXBhcmVu
  #|X2NvbW1lbnQMbGluZQQMCAZtb2R1bGUHAw4PAAAACQIBAQEBAwMDAwkABAAFAQAEAAgFDQAIAEH//wMAAAoCAwAHCAEDUAAI
  #|AgNeAAgEA8IBAAgFA8QBAAgGA8YBAAgHA8gBAAkABRIEJgAAAAIICANSAAgBA8IBGQDRAQUJA14AAQBmDAEAAAECAAABAwAA
  #|AQDLAQUFAAABBgAgBAQAABQCcAAFhgEUE2V4dHJhX25vbl90ZXJtaW5hbHMFlgEA

///|
fn extra_non_terminals_parser() -> Parser raise {
  let language = @language.Language::from_compact_base64(
    extra_non_terminals_tables,
  )
  let parser = Parser()
  assert_true(parser.set_language(Some(language)))
  parser
}

///|
/// `"a" + "(x)" × n + "bcd" + "(y)" × n`.
fn extra_non_terminals_source(n : Int32) -> Bytes {
  b"a" + b"(x)".repeat(n) + b"bcd" + b"(y)".repeat(n)
}

///|
/// The slots of `array` past its length. Native arrays keep whatever those
/// slots last held, so they must not refer to subtrees of a finished parse;
/// the other backends do not retain anything there.
/// `upto` bounds the slots read to those known to have been written.
#cfg(target="native")
fn[T] spare_slots(array : Array[T], upto? : Int32) -> Array[T] {
  let end = upto.unwrap_or(array.capacity())
  Array::makei(end - array.length(), i => array.unsafe_get(array.length() + i))
}

///|
#cfg(not(target="native"))
fn[T] spare_slots(array : Array[T], upto? : Int32) -> Array[T] {
  ignore(array)
  ignore(upto)
  []
}

///|
/// No scratch state of an idle parser refers to a tree or to the input.
fn assert_parser_scratch_released(parser : Parser) -> Unit raise {
  assert_true(physical_equal(parser.lexer.input, no_input))
  assert_true(parser.lexer.string_source is None)
  assert_true(!parser.lexer.has_chunk)
  assert_eq(parser.lexer.chunk.length(), 0)
  assert_eq(parser.stack.slices.length(), 0)
  for slice in spare_slots(parser.stack.slices) {
    assert_true(physical_equal(slice.subtrees, no_subtrees))
  }
  assert_eq(parser.stack.iterators.length(), 0)
  assert_eq(parser.reusable_node.stack.length(), 0)
  for entry in spare_slots(parser.reusable_node.stack) {
    assert_true(physical_equal(entry, reusable_stack_entry_none))
  }
  for
    array in [
      parser.trailing_extras,
      parser.trailing_extras2,
      parser.balance_stack,
    ] {
    assert_eq(array.length(), 0)
    for subtree in spare_slots(array) {
      assert_true(subtree.is_null())
    }
  }
}

///|
/// `ts_parser__accept` replaces the root with its children in one splice
/// (it was quadratic in the number of trailing extras).
test "accept splices the root's children once" {
  let parser = extra_non_terminals_parser()
  let n = 3000
  let tree = parser.parse_string(None, extra_non_terminals_source(n)).unwrap()
  let root = tree.root()
  let language = parser.language.unwrap()
  let names = root
    .children()
    .map(child => language.symbol_name(child.symbol()).unwrap_or("?"))
  // a, n comments, b, c, d, n comments and the EOF token.
  assert_eq(names.length(), 2 * n + 5)
  assert_eq(names[0], "a")
  assert_eq(names[n + 1], "b")
  assert_eq(names[n + 2], "c")
  assert_eq(names[n + 3], "d")
  assert_eq(names[2 * n + 4], "end")
  for i in 0..<n {
    assert_eq(names[1 + i], "comment")
    assert_eq(names[n + 4 + i], "comment")
  }
  assert_eq(root.ptr().ref_count, 1)
  for child in root.children() {
    if child.heap is Some(d) {
      assert_eq(d.ref_count, 1)
    }
  }
}

///|
/// An idle parser keeps neither the previous tree nor the input callback
/// (and so the source it captures) alive: after a parse, after a cancelled
/// parse (input only), and after `reset`.
test "an idle parser drops its scratch references" {
  let parser = extra_non_terminals_parser()
  let source = extra_non_terminals_source(200)
  let tree = parser.parse_string(None, source).unwrap()
  assert_parser_scratch_released(parser)
  // Reparse with the old tree, which fills the reusable node stack.
  let tree2 = parser.parse_string(Some(tree), source).unwrap()
  assert_parser_scratch_released(parser)
  ignore(tree2)
  // A cancelled parse keeps its stack for resumption but not its input.
  let result = parser.parse_with_options(
    None,
    {
      read: (byte, _) => source[byte.reinterpret_as_int():],
      encoding: UTF8,
      decode: None,
    },
    { progress_callback: Some(_ => true), },
  )
  assert_true(result is None)
  assert_true(parser.has_outstanding_parse())
  assert_true(physical_equal(parser.lexer.input, no_input))
  assert_true(!parser.lexer.has_chunk)
  parser.reset()
  assert_parser_scratch_released(parser)
  ignore(parser.parse_string(None, source).unwrap())
  ignore(parser.set_language(None))
  assert_parser_scratch_released(parser)
}

///|
test "parse_string_view releases its string source after completion and cancellation" {
  let parser = extra_non_terminals_parser()
  let source = "a" + "(x)".repeat(100) + "bcd" + "(y)".repeat(100)
  let tree = parser.parse_string_view(None, source).unwrap()
  assert_true(tree.encoding() is UTF16LE)
  assert_parser_scratch_released(parser)
  let tree2 = parser.parse_string_view(Some(tree), source).unwrap()
  assert_true(tree2.encoding() is UTF16LE)
  assert_parser_scratch_released(parser)
  let cancelled = parser.parse_string_view(None, source, parse_options={
    progress_callback: Some(_ => true),
  })
  assert_true(cancelled is None)
  assert_true(parser.has_outstanding_parse())
  assert_true(physical_equal(parser.lexer.input, no_input))
  assert_true(parser.lexer.string_source is None)
  assert_true(!parser.lexer.has_chunk)
  parser.reset()
  assert_parser_scratch_released(parser)
}

///|
/// `ts_subtree_release` resets each slot of its global stack as it pops it,
/// so a released tree is not kept reachable from the stack's buffer.
test "subtree release leaves no references in its stack" {
  let parser = extra_non_terminals_parser()
  let tree = parser.parse_string(None, extra_non_terminals_source(50)).unwrap()
  let root = tree.root()
  let heap_children = root.children().count_if(child => child.heap is Some(_))
  assert_true(heap_children >= 100)
  root.release()
  assert_eq(release_stack.length(), 0)
  // The root's heap children were all pushed at once, into slots
  // 0..heap_children.
  let slots = spare_slots(release_stack, upto=heap_children)
  for slot in slots {
    assert_true(slot.is_null())
  }
}
