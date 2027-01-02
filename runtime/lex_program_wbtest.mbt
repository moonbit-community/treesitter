// Differential white-box tests verifying that `CompiledLexProgram::run`
// reproduces every observable field of `Lexer` produced by `run_lex_program`,
// both before and after `Lexer::finish`.

///|
fn range_cond(
  ranges : Array[(Int32, Int32)],
  is_included~ : Bool = true,
) -> @language.RangeCondition {
  { ranges: ranges.map(r => { start: r.0, end: r.1, }), is_included, }
}

///|
fn cond_ranges(
  ranges : Array[(Int32, Int32)],
  is_included~ : Bool = true,
) -> @language.LexCondition {
  {
    large_set: None,
    asserted: if is_included {
      Some(range_cond(ranges, is_included=true))
    } else {
      None
    },
    negated: if is_included {
      None
    } else {
      Some(range_cond(ranges, is_included=false))
    },
  }
}

///|
fn trans(
  condition : @language.LexCondition,
  state : Int32,
  skip~ : Bool = false,
) -> @language.LexTransition {
  { condition, state, skip, }
}

///|
fn lex_state(
  accept_token~ : Int32? = None,
  eof_advance~ : Int32? = None,
  advance_map~ : Array[(Int32, Int32)] = [],
  transitions~ : Array[@language.LexTransition] = [],
) -> @language.LexStateCode {
  { accept_token, eof_advance, advance_map, transitions, }
}

///|
fn bytes_input(bytes : Bytes, chunk_limit~ : Int32 = 0) -> Input {
  {
    read: (offset, _) => {
      let off = offset.reinterpret_as_int()
      if off < 0 || off >= bytes.length() {
        b""[:]
      } else if chunk_limit > 0 && bytes.length() - off > chunk_limit {
        bytes[off:off + chunk_limit]
      } else {
        bytes[off:]
      }
    },
    encoding: UTF8,
    decode: None,
  }
}

///|
fn assert_lexer_eq(actual : Lexer, expected : Lexer) -> Unit raise {
  assert_eq(actual.result_symbol, expected.result_symbol)
  assert_eq(actual.current_position, expected.current_position)
  assert_eq(actual.token_start_position, expected.token_start_position)
  assert_eq(actual.token_end_position, expected.token_end_position)
  assert_eq(actual.lookahead, expected.lookahead)
  assert_eq(actual.lookahead_size, expected.lookahead_size)
  assert_eq(actual.column_data_value, expected.column_data_value)
  assert_eq(actual.column_data_valid, expected.column_data_valid)
  assert_eq(actual.did_get_column, expected.did_get_column)
  assert_eq(
    actual.current_included_range_index,
    expected.current_included_range_index,
  )
  assert_eq(actual.has_chunk, expected.has_chunk)
  assert_eq(actual.chunk_start, expected.chunk_start)
  assert_eq(actual.chunk_size, expected.chunk_size)
}

///|
/// Run `run_lex_program` and `CompiledLexProgram::run` on identical fresh
/// lexers (both cold and warm ASCII tables), comparing all lexer fields before
/// and after `finish`.
fn assert_lex_parity(
  program : @language.LexProgram,
  start_state : Int32,
  make_lexer : () -> Lexer,
) -> Unit raise {
  let compiled = CompiledLexProgram::compile(program).unwrap()
  for _ in 0..<2 {
    let expected_lexer = make_lexer()
    let actual_lexer = make_lexer()
    let expected_ok = run_lex_program(program, expected_lexer, start_state)
    let actual_ok = compiled.run(actual_lexer, start_state)
    assert_eq(actual_ok, expected_ok)
    assert_lexer_eq(actual_lexer, expected_lexer)
    let expected_end = expected_lexer.finish(0U)
    let actual_end = actual_lexer.finish(0U)
    assert_eq(actual_end, expected_end)
    assert_lexer_eq(actual_lexer, expected_lexer)
  }
}

///|
/// A rich test lexer DFA exercising:
/// - State 0: skips ASCII whitespace (` `, `\t`, `\r`, `\n`), branches via
///   `advance_map` on `a`, `\0`, `0x7F`, `b`, or non-ASCII via `transitions`,
///   and has `eof_advance` to state 5.
/// - State 1: accepts symbol 0 (testing zero symbol), extends `[a-z0-9_]` via
///   state 1, transitions on `-` to state 2 (non-accepting lookahead) and
///   accepts longer match on `>` in state 3 (symbol 7).
/// - State 2: non-accepting (tests longest-match backtrack lookahead).
/// - State 3: accepts symbol 7.
/// - State 4: accepts symbol 3, then skips `' '` to state 4 (skip after accept).
/// - State 5: accepts symbol 9 (EOF token).
/// - State 6: accepts symbol 4 on non-ASCII / Unicode runs (`>= 0x80`).
/// - State 7: fails (consumes `b`, then `c`, no accept).
fn sample_program() -> @language.LexProgram {
  let ws = cond_ranges([(9, 10), (13, 13), (32, 32)])
  let ident = cond_ranges([(48, 57), (65, 90), (95, 95), (97, 122)])
  let non_ascii = cond_ranges([(0x80, 0x10FFFF)])
  {
    states: [
      // 0: start
      lex_state(
        eof_advance=Some(5),
        advance_map=[(97, 1), (0, 1), (127, 1), (98, 7), (120, 4)],
        transitions=[
          trans(ws, 0, skip=true),
          trans(ident, 1),
          trans(non_ascii, 6),
        ],
      ),
      // 1: accept symbol 0, loop ident, '-' -> 2
      lex_state(accept_token=Some(0), advance_map=[(45, 2)], transitions=[
        trans(ident, 1),
      ]),
      // 2: non-accepting after '-', '>' -> 3, '-' -> 2
      lex_state(advance_map=[(62, 3), (45, 2)]),
      // 3: accept symbol 7
      lex_state(accept_token=Some(7)),
      // 4: accept symbol 3, skip spaces -> 4
      lex_state(accept_token=Some(3), transitions=[
        trans(cond_ranges([(32, 32)]), 4, skip=true),
      ]),
      // 5: accept symbol 9 (EOF)
      lex_state(accept_token=Some(9)),
      // 6: accept symbol 4, loop non-ASCII and ASCII digits
      lex_state(accept_token=Some(4), transitions=[
        trans(non_ascii, 6),
        trans(cond_ranges([(48, 57)]), 6),
      ]),
      // 7: failed match path consuming 'b' then 'c'
      lex_state(advance_map=[(99, 7)]),
    ],
    large_character_sets: [],
  }
}

///|
test "compiled lex program parity across UTF-8 tokens, skips, backtrack, NUL, DEL, CRLF, BOM, and chunk sizes" {
  let prog = sample_program()
  let inputs : Array[Bytes] = [
    b"abc123",
    b"   \t\r\n  abc_123---!",
    b"foo->bar",
    b"foo--bar",
    b"x   y",
    b"bccc!",
    b"",
    b"\x00abc",
    b"\x7Fabc",
    b"\xEF\xBB\xBF  abc",
    b"a\xEF\xBB\xBFb",
    b"  \xC3\xA9123\xF0\x9F\x9A\x809",
    b"  \xFF\xFEabc",
    b"a" + b"z".repeat(260) + b"\n",
    b"\r\n\r\nfoo",
    b"   \n",
  ]
  let chunk_limits : Array[Int32] = [0, 1, 2, 3, 4]
  for bytes in inputs {
    for limit in chunk_limits {
      assert_lex_parity(prog, 0, () => {
        let lexer = Lexer()
        lexer.set_input(bytes_input(bytes, chunk_limit=limit))
        lexer.start()
        lexer
      })
    }
  }
}

///|
test "compiled lex program parity on StringView slices, Unicode, surrogates, and virtual chunks" {
  let prog = sample_program()
  let unpaired_bytes = Bytes::makei(12, i => {
    let units : Array[Int32] = [0x61, 0xD800, 0x62, 0xDC00, 0x63, 0x20]
    let u = units[i / 2]
    (if i % 2 == 0 { u & 0xFF } else { u >> 8 }).to_byte()
  })
  let unpaired = unpaired_bytes.to_unchecked_string()
  let samples : Array[StringView] = [
    "abc123"[:],
    "   \t\r\n  foo->bar"[:],
    "foo---!"[:],
    "x   y"[:],
    "bccc!"[:],
    ""[:],
    "\u{0}abc"[:],
    "\u{7F}abc"[:],
    "\u{FEFF}  abc"[:],
    "prefix:  abc123->z"[7:],
    "  你好123🚀9"[:],
    unpaired[:],
    "a" + "z".repeat(260) + "\n",
  ]
  for sample in samples {
    assert_lex_parity(prog, 0, () => {
      let lexer = Lexer()
      lexer.set_string_input(sample)
      lexer.start()
      lexer
    })
  }
  // Simulated small virtual chunk (4 bytes = 2 code units) over a longer StringView.
  let long_view : StringView = "abcdef123"[:]
  assert_lex_parity(prog, 0, () => {
    let lexer = Lexer()
    lexer.set_string_input(long_view)
    lexer.start()
    lexer.chunk_size = 4U
    lexer
  })
  // Odd relative offset inside a StringView virtual chunk falls back safely.
  assert_lex_parity(prog, 0, () => {
    let lexer = Lexer()
    lexer.set_string_input("abcdef"[:])
    lexer.start()
    lexer.current_position = { bytes: 1U, extent: { row: 0U, column: 1U, }, }
    lexer.chunk_start = 0U
    lexer.chunk_size = 12U
    lexer.lookahead = 97
    lexer.lookahead_size = 2U
    lexer
  })
}

///|
test "compiled lex program parity at included-range boundaries and mark_end" {
  let prog = sample_program()
  // Also test a program that accepts immediately in state 0 (last_accept == 0)
  // AND can also advance across ASCII (last_accept > 0).
  let immediate_accept_prog : @language.LexProgram = {
    states: [
      lex_state(accept_token=Some(2), transitions=[
        trans(cond_ranges([(97, 122)]), 1),
      ]),
      lex_state(accept_token=Some(5), transitions=[
        trans(cond_ranges([(97, 122)]), 1),
      ]),
    ],
    large_character_sets: [],
  }
  let bytes = b"0123456789abcdef"
  // Disjoint ranges with distinct supplied points, plus an empty intermediate range.
  let disjoint_ranges : Array[Range] = [
    {
      start_byte: 0U,
      end_byte: 3U,
      start_point: { row: 0U, column: 0U, },
      end_point: { row: 0U, column: 3U, },
    },
    {
      start_byte: 5U,
      end_byte: 5U,
      start_point: { row: 1U, column: 2U, },
      end_point: { row: 1U, column: 2U, },
    },
    {
      start_byte: 10U,
      end_byte: 15U,
      start_point: { row: 4U, column: 0U, },
      end_point: { row: 4U, column: 5U, },
    },
  ]
  // Adjacent ranges sharing byte 3 with different supplied points.
  let adjacent_ranges : Array[Range] = [
    {
      start_byte: 0U,
      end_byte: 3U,
      start_point: { row: 0U, column: 0U, },
      end_point: { row: 0U, column: 3U, },
    },
    {
      start_byte: 3U,
      end_byte: 10U,
      start_point: { row: 2U, column: 1U, },
      end_point: { row: 2U, column: 8U, },
    },
  ]
  for ranges in [disjoint_ranges, adjacent_ranges] {
    for start_pos in [0U, 2U, 3U, 10U] {
      let make_utf8 = () => {
        let lexer = Lexer()
        ignore(lexer.set_included_ranges(ranges))
        lexer.set_input(bytes_input(bytes))
        lexer.reset({
          bytes: start_pos,
          extent: { row: 0U, column: start_pos, },
        })
        lexer.start()
        lexer
      }
      assert_lex_parity(prog, 0, make_utf8)
      assert_lex_parity(immediate_accept_prog, 0, make_utf8)
    }
  }
  // StringView with odd range end byte (5) and disjoint range starting at 10.
  let sv_ranges : Array[Range] = [
    {
      start_byte: 0U,
      end_byte: 5U,
      start_point: { row: 0U, column: 0U, },
      end_point: { row: 0U, column: 5U, },
    },
    {
      start_byte: 10U,
      end_byte: 18U,
      start_point: { row: 3U, column: 0U, },
      end_point: { row: 3U, column: 8U, },
    },
  ]
  let sv : StringView = "ab012cd345ef"[:]
  for start_pos in [0U, 2U, 10U] {
    let make_sv = () => {
      let lexer = Lexer()
      ignore(lexer.set_included_ranges(sv_ranges))
      lexer.set_string_input(sv)
      lexer.reset({ bytes: start_pos, extent: { row: 0U, column: start_pos, }, })
      lexer.start()
      lexer
    }
    assert_lex_parity(prog, 0, make_sv)
    assert_lex_parity(immediate_accept_prog, 0, make_sv)
  }
}

///|
test "compiled lex program parity for column_data validity, logger, and large offsets" {
  let prog = sample_program()
  // Column data valid vs invalid on entry, with and without newline.
  for bytes in [b"  abc123", b"  \nabc123"] {
    for valid in [false, true] {
      assert_lex_parity(prog, 0, () => {
        let lexer = Lexer()
        lexer.set_input(bytes_input(bytes))
        lexer.start()
        lexer.column_data_valid = valid
        lexer.column_data_value = if valid { 7U } else { 0U }
        lexer
      })
    }
  }
  // Logger enabled must produce identical log stream and lexer state.
  let ref_logs : Array[String] = []
  let fast_logs : Array[String] = []
  let compiled = CompiledLexProgram::compile(prog).unwrap()
  let ref_lexer = Lexer()
  ref_lexer.set_logger(Some((_, msg) => ref_logs.push(msg)))
  ref_lexer.set_input(bytes_input(b"  abc->z"))
  ref_lexer.start()
  let fast_lexer = Lexer()
  fast_lexer.set_logger(Some((_, msg) => fast_logs.push(msg)))
  fast_lexer.set_input(bytes_input(b"  abc->z"))
  fast_lexer.start()
  assert_eq(compiled.run(fast_lexer, 0), run_lex_program(prog, ref_lexer, 0))
  assert_lexer_eq(fast_lexer, ref_lexer)
  assert_eq(fast_logs, ref_logs)
  // Enabling the logger from an input callback mid-token must not skip logging
  // on subsequent chunks.
  let mid_ref_logs : Array[String] = []
  let mid_fast_logs : Array[String] = []
  let make_mid_logged = (logs : Array[String]) => {
    let lexer = Lexer()
    lexer.set_input({
      read: (offset, _) => {
        if offset == 0U {
          b"ab"[:]
        } else if offset == 2U {
          lexer.set_logger(Some((_, msg) => logs.push(msg)))
          b"cd!"[:]
        } else {
          b""[:]
        }
      },
      encoding: UTF8,
      decode: None,
    })
    lexer.start()
    lexer
  }
  let mid_ref_lexer = make_mid_logged(mid_ref_logs)
  let mid_fast_lexer = make_mid_logged(mid_fast_logs)
  assert_eq(
    compiled.run(mid_fast_lexer, 0),
    run_lex_program(prog, mid_ref_lexer, 0),
  )
  assert_lexer_eq(mid_fast_lexer, mid_ref_lexer)
  assert_eq(mid_fast_logs, mid_ref_logs)
  assert_true(mid_fast_logs.length() >= 2)
  // Callback-backed chunk near 0x80000000U and near 0xFFFFFFFFU.
  for base in [0x8000_0000U, 0xFFFF_FFF8U] {
    let payload = b"  abc123"
    let end_byte = if base == 0xFFFF_FFF8U { 0xFFFF_FFFFU } else { base + 8U }
    let make_large = () => {
      let lexer = Lexer()
      ignore(
        lexer.set_included_ranges([
          {
            start_byte: base,
            end_byte,
            start_point: { row: 10U, column: 0U, },
            end_point: { row: 10U, column: end_byte - base, },
          },
        ]),
      )
      lexer.set_input({
        read: (offset, _) => {
          if offset < base {
            b""[:]
          } else {
            let rel = (offset - base).reinterpret_as_int()
            if rel >= payload.length() {
              b""[:]
            } else {
              payload[rel:]
            }
          }
        },
        encoding: UTF8,
        decode: None,
      })
      lexer.reset({ bytes: base, extent: { row: 10U, column: 0U, }, })
      lexer.start()
      lexer
    }
    assert_lex_parity(prog, 0, make_large)
  }
}

///|
test "compiled lex program rejects invalid programs and invalid start_state" {
  let valid_prog = sample_program()
  assert_lex_parity(valid_prog, -1, () => {
    let lexer = Lexer()
    lexer.set_input(bytes_input(b"abc"))
    lexer.start()
    lexer
  })
  assert_lex_parity(valid_prog, 99, () => {
    let lexer = Lexer()
    lexer.set_input(bytes_input(b"abc"))
    lexer.start()
    lexer
  })
  // Negative accept_token -> uncompilable.
  let neg_accept : @language.LexProgram = {
    states: [lex_state(accept_token=Some(-1))],
    large_character_sets: [],
  }
  assert_true(CompiledLexProgram::compile(neg_accept) is None)
  // Out-of-bounds target state -> uncompilable.
  let oob_eof : @language.LexProgram = {
    states: [lex_state(eof_advance=Some(1))],
    large_character_sets: [],
  }
  assert_true(CompiledLexProgram::compile(oob_eof) is None)
  let oob_map : @language.LexProgram = {
    states: [lex_state(advance_map=[(97, 2)])],
    large_character_sets: [],
  }
  assert_true(CompiledLexProgram::compile(oob_map) is None)
  let oob_trans : @language.LexProgram = {
    states: [lex_state(transitions=[trans(cond_ranges([(97, 97)]), 1)])],
    large_character_sets: [],
  }
  assert_true(CompiledLexProgram::compile(oob_trans) is None)
  // Referenced empty large character set -> uncompilable, and interpreter
  // fallback must return false without aborting or reading the next set.
  let empty_large_set : @language.LexProgram = {
    states: [
      lex_state(transitions=[
        trans(
          { large_set: Some((0, false)), asserted: None, negated: None, },
          0,
        ),
      ]),
    ],
    large_character_sets: [[], [{ start: 122, end: 122, }]],
  }
  assert_true(CompiledLexProgram::compile(empty_large_set) is None)
  let fallback_lexer = Lexer()
  fallback_lexer.set_input(bytes_input(b"za"))
  fallback_lexer.start()
  assert_false(run_lex_program(empty_large_set, fallback_lexer, 0))
  assert_eq(fallback_lexer.current_position.bytes, 0U)
}
