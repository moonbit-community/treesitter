// Interpreter for `@language.LexProgram`, the portable form of the lex
// functions that upstream's `render.rs` emits into `parser.c`. Every
// expression below mirrors the C text the generator would have produced (see
// `add_lex_state` and `add_character_range_conditions` in render.rs and the
// lexer macros in lib/src/parser.h), including how a decode error (-1)
// lookahead compares.

///|
/// `set_contains` from lib/src/parser.h.
fn set_contains(
  ranges : Array[@language.CharacterRange],
  lookahead : Int32,
) -> Bool {
  let len = ranges.length()
  if len == 0 {
    return false
  }
  let mut index = 0
  let mut size = len - index
  while size > 1 {
    let half_size = size / 2
    let mid_index = index + half_size
    let range = ranges[mid_index]
    if lookahead >= range.start && lookahead <= range.end {
      return true
    } else if lookahead > range.end {
      index = mid_index
    }
    size -= half_size
  }
  let range = ranges[index]
  lookahead >= range.start && lookahead <= range.end
}

///|
fn range_condition(
  condition : @language.RangeCondition,
  lookahead : Int32,
  eof : Bool,
) -> Bool {
  if condition.is_included {
    for range in condition.ranges {
      let start = range.start
      let end = range.end
      let matched = if start == 0 {
        // `(!eof && lookahead == 0)` or `(!eof && lookahead <= end)`
        !eof && (if end == 0 { lookahead == 0 } else { lookahead <= end })
      } else if end == start {
        lookahead == start
      } else if end == start + 1 {
        lookahead == start || lookahead == end
      } else {
        start <= lookahead && lookahead <= end
      }
      if matched {
        return true
      }
    }
    false
  } else {
    for range in condition.ranges {
      let start = range.start
      let end = range.end
      let holds = if end == start {
        lookahead != start
      } else if end == start + 1 {
        lookahead != start && lookahead != end
      } else if start != 0 {
        lookahead < start || end < lookahead
      } else {
        lookahead > end
      }
      if !holds {
        return false
      }
    }
    true
  }
}

///|
fn lex_condition(
  program : @language.LexProgram,
  condition : @language.LexCondition,
  lookahead : Int32,
  eof : Bool,
) -> Bool {
  let has_positive = condition.large_set is Some(_) ||
    condition.asserted is Some(_)
  let positive = if has_positive {
    let large = match condition.large_set {
      Some((index, check_eof)) =>
        (!check_eof || !eof) &&
        set_contains(program.large_character_sets[index], lookahead)
      None => false
    }
    large ||
    (match condition.asserted {
      Some(asserted) => range_condition(asserted, lookahead, eof)
      None => false
    })
  } else {
    true
  }
  let negative = match condition.negated {
    Some(negated) => range_condition(negated, lookahead, eof)
    None => true
  }
  positive && negative
}

///|
/// Run a generated lex function (`ts_lex`/`ts_lex_keywords`) starting at
/// `state`, exactly as the emitted C would.
pub fn run_lex_program(
  program : @language.LexProgram,
  lexer : Lexer,
  start_state : Int32,
) -> Bool {
  // START_LEXER()
  let mut result = false
  let mut skip = false
  let mut state = start_state
  let mut first = true
  for ;; {
    if !first {
      // next_state:
      lexer.advance(skip)
    }
    first = false
    // start:
    skip = false
    let lookahead = lexer.lookahead
    let eof = lexer.eof()
    guard program.states.get(state) is Some(code) else {
      // default: return false;
      return false
    }
    if code.accept_token is Some(symbol) {
      // ACCEPT_TOKEN(symbol)
      result = true
      lexer.result_symbol = symbol
      lexer.mark_end()
    }
    if code.eof_advance is Some(next) && eof {
      state = next
      continue
    }
    let mut advanced = false
    for entry in code.advance_map {
      if entry.0 == lookahead {
        state = entry.1
        advanced = true
        break
      }
    }
    if advanced {
      continue
    }
    for transition in code.transitions {
      if lex_condition(program, transition.condition, lookahead, eof) {
        if transition.skip {
          skip = true
        }
        state = transition.state
        advanced = true
        break
      }
    }
    if advanced {
      continue
    }
    // END_STATE()
    return result
  }
}

///|
/// `run_lex_program` over a `LexProgram` flattened into integer arrays, so
/// that lexing a character touches no boxed values. `compile` and `run`
/// together are equivalent to `run_lex_program`; the parser compiles each lex
/// function once per language.
priv struct CompiledLexProgram {
  /// Indexed by state: accepted symbol, or `-1` when `ACCEPT_TOKEN` is not
  /// emitted.
  accept : FixedArray[Int32]
  /// Indexed by state: target state for `if (eof) ADVANCE(s)`, or `-1` when
  /// absent.
  eof_advance : FixedArray[Int32]
  /// `advance_map` pairs of state `s` are
  /// `map[2 * map_start[s]:2 * map_start[s + 1]]`, as `(char, state)`.
  map_start : FixedArray[Int32]
  map : FixedArray[Int32]
  /// Transitions of state `s` are `trans_start[s]..<trans_start[s + 1]`;
  /// each takes `transition_width` ints of `trans`: the next state, skip
  /// (0/1), the large set index (-1: none), whether the large set test is
  /// guarded by `!eof` (0/1), and the asserted and negated range condition
  /// indices (-1: none).
  trans_start : FixedArray[Int32]
  trans : FixedArray[Int32]
  /// Ranges of range condition `c` are
  /// `rc_ranges[2 * rc_start[c]:2 * rc_start[c + 1]]`, as `(start, end)`.
  rc_start : FixedArray[Int32]
  rc_included : FixedArray[Bool]
  rc_ranges : FixedArray[Int32]
  /// Ranges of large character set `i` are
  /// `set_ranges[2 * set_start[i]:2 * set_start[i + 1]]`.
  set_start : FixedArray[Int32]
  set_ranges : FixedArray[Int32]
  /// The outcome of `ADVANCE_MAP` and the transitions of state `s` for an
  /// ASCII `lookahead` `c` when not at EOF, at `ascii[s * 128 + c]`:
  /// `2 * next_state + skip`, `ascii_end` for `END_STATE()`, or
  /// `ascii_unknown` until the state is first entered. The conditions have
  /// no side effects, so this caches exactly what evaluating them yields.
  ascii : FixedArray[Int32]
}

///|
let ascii_unknown : Int32 = -1

///|
let ascii_end : Int32 = -2

///|
let transition_width : Int32 = 6

///|

///|
/// Whether `compile` can represent `program`: state count fits `n * 128` in
/// non-negative `Int32`, every accepted symbol is non-negative, every target
/// state is in `0..<n`, and every referenced large character set is valid and
/// non-empty. Tables produced by the generator always qualify; others are run
/// by `run_lex_program`.
fn compilable(program : @language.LexProgram) -> Bool {
  let n = program.states.length()
  if n > 0x00ff_ffff {
    return false
  }
  let valid_state = (state : Int32) => state >= 0 && state < n
  for code in program.states {
    if code.accept_token is Some(symbol) && symbol < 0 {
      return false
    }
    if code.eof_advance is Some(next) && !valid_state(next) {
      return false
    }
    for entry in code.advance_map {
      if !valid_state(entry.1) {
        return false
      }
    }
    for transition in code.transitions {
      if !valid_state(transition.state) {
        return false
      }
      if transition.condition.large_set is Some((index, _)) &&
        (
          index < 0 ||
          index >= program.large_character_sets.length() ||
          program.large_character_sets[index].is_empty()
        ) {
        return false
      }
    }
  }
  true
}

///|
fn CompiledLexProgram::compile(
  program : @language.LexProgram,
) -> CompiledLexProgram? {
  if !compilable(program) {
    return None
  }
  let states = program.states
  let n = states.length()
  let accept = FixedArray::make(n, -1)
  let eof_advance = FixedArray::make(n, -1)
  let map_start = FixedArray::make(n + 1, 0)
  let map : Array[Int32] = []
  let trans_start = FixedArray::make(n + 1, 0)
  let trans : Array[Int32] = []
  let rc_start : Array[Int32] = [0]
  let rc_included : Array[Bool] = []
  let rc_ranges : Array[Int32] = []
  let add_range_condition = (condition : @language.RangeCondition?) => {
    match condition {
      Some(condition) => {
        for range in condition.ranges {
          rc_ranges.push(range.start)
          rc_ranges.push(range.end)
        }
        rc_included.push(condition.is_included)
        rc_start.push(rc_ranges.length() / 2)
        rc_included.length() - 1
      }
      None => -1
    }
  }
  for s, code in states {
    if code.accept_token is Some(symbol) {
      accept[s] = symbol
    }
    if code.eof_advance is Some(next) {
      eof_advance[s] = next
    }
    map_start[s] = map.length() / 2
    for entry in code.advance_map {
      map.push(entry.0)
      map.push(entry.1)
    }
    trans_start[s] = trans.length() / transition_width
    for transition in code.transitions {
      let condition = transition.condition
      trans.push(transition.state)
      trans.push(if transition.skip { 1 } else { 0 })
      match condition.large_set {
        Some((index, check_eof)) => {
          trans.push(index)
          trans.push(if check_eof { 1 } else { 0 })
        }
        None => {
          trans.push(-1)
          trans.push(0)
        }
      }
      trans.push(add_range_condition(condition.asserted))
      trans.push(add_range_condition(condition.negated))
    }
  }
  map_start[n] = map.length() / 2
  trans_start[n] = trans.length() / transition_width
  let set_start : Array[Int32] = [0]
  let set_ranges : Array[Int32] = []
  for set in program.large_character_sets {
    for range in set {
      set_ranges.push(range.start)
      set_ranges.push(range.end)
    }
    set_start.push(set_ranges.length() / 2)
  }
  Some({
    accept,
    eof_advance,
    map_start,
    map: FixedArray::from_array(map),
    trans_start,
    trans: FixedArray::from_array(trans),
    rc_start: FixedArray::from_array(rc_start),
    rc_included: FixedArray::from_array(rc_included),
    rc_ranges: FixedArray::from_array(rc_ranges),
    set_start: FixedArray::from_array(set_start),
    set_ranges: FixedArray::from_array(set_ranges),
    ascii: FixedArray::make(n * 128, ascii_unknown),
  })
}

///|
/// The `ADVANCE_MAP` and transition outcome of `state` for `lookahead`, as
/// encoded in `ascii`.
fn CompiledLexProgram::advance_outcome(
  self : CompiledLexProgram,
  state : Int32,
  lookahead : Int32,
  eof : Bool,
) -> Int32 {
  let map = self.map
  for k in self.map_start[state]..<self.map_start[state + 1] {
    if map[2 * k] == lookahead {
      return 2 * map[2 * k + 1]
    }
  }
  let trans = self.trans
  for k in self.trans_start[state]..<self.trans_start[state + 1] {
    let t = k * transition_width
    if self.lex_condition(t, lookahead, eof) {
      return 2 * trans[t] + trans[t + 1]
    }
  }
  ascii_end
}

///|
/// Fill the `ascii` row of `state`.
fn CompiledLexProgram::fill_ascii(
  self : CompiledLexProgram,
  state : Int32,
) -> Unit {
  for c in 0..<128 {
    self.ascii[state * 128 + c] = self.advance_outcome(state, c, false)
  }
}

///|
/// `set_contains` over large character set `set`.
fn CompiledLexProgram::set_contains(
  self : CompiledLexProgram,
  set : Int32,
  lookahead : Int32,
) -> Bool {
  let ranges = self.set_ranges
  let base = self.set_start[set]
  let len = self.set_start[set + 1] - base
  if len == 0 {
    return false
  }
  let mut index = 0
  let mut size = len - index
  while size > 1 {
    let half_size = size / 2
    let mid_index = index + half_size
    let start = ranges[2 * (base + mid_index)]
    let end = ranges[2 * (base + mid_index) + 1]
    if lookahead >= start && lookahead <= end {
      return true
    } else if lookahead > end {
      index = mid_index
    }
    size -= half_size
  }
  let start = ranges[2 * (base + index)]
  let end = ranges[2 * (base + index) + 1]
  lookahead >= start && lookahead <= end
}

///|
/// `range_condition` for range condition `c`.
fn CompiledLexProgram::range_condition(
  self : CompiledLexProgram,
  c : Int32,
  lookahead : Int32,
  eof : Bool,
) -> Bool {
  let ranges = self.rc_ranges
  let first = self.rc_start[c]
  let last = self.rc_start[c + 1]
  if self.rc_included[c] {
    for k in first..<last {
      let start = ranges[2 * k]
      let end = ranges[2 * k + 1]
      let matched = if start == 0 {
        !eof && (if end == 0 { lookahead == 0 } else { lookahead <= end })
      } else if end == start {
        lookahead == start
      } else if end == start + 1 {
        lookahead == start || lookahead == end
      } else {
        start <= lookahead && lookahead <= end
      }
      if matched {
        return true
      }
    }
    false
  } else {
    for k in first..<last {
      let start = ranges[2 * k]
      let end = ranges[2 * k + 1]
      let holds = if end == start {
        lookahead != start
      } else if end == start + 1 {
        lookahead != start && lookahead != end
      } else if start != 0 {
        lookahead < start || end < lookahead
      } else {
        lookahead > end
      }
      if !holds {
        return false
      }
    }
    true
  }
}

///|
/// `lex_condition` for the transition starting at `trans[t]`.
fn CompiledLexProgram::lex_condition(
  self : CompiledLexProgram,
  t : Int32,
  lookahead : Int32,
  eof : Bool,
) -> Bool {
  let trans = self.trans
  let large_set = trans[t + 2]
  let asserted = trans[t + 4]
  let negated = trans[t + 5]
  let positive = if large_set >= 0 || asserted >= 0 {
    let large = large_set >= 0 &&
      (trans[t + 3] == 0 || !eof) &&
      self.set_contains(large_set, lookahead)
    large || (asserted >= 0 && self.range_condition(asserted, lookahead, eof))
  } else {
    true
  }
  positive && (negated < 0 || self.range_condition(negated, lookahead, eof))
}

///|
/// Reconstruct a `Length` after consuming `count` non-newline ASCII characters
/// of byte width `width` starting from `origin`.
fn ascii_position(origin : Length, count : Int32, width : UInt32) -> Length {
  let delta = count.reinterpret_as_uint() * width
  {
    bytes: origin.bytes + delta,
    extent: { row: origin.extent.row, column: origin.extent.column + delta, },
  }
}

///|
/// `run_lex_program` for a compiled program.
fn CompiledLexProgram::run(
  self : CompiledLexProgram,
  lexer : Lexer,
  start_state : Int32,
) -> Bool {
  // START_LEXER()
  let accept = self.accept
  if start_state < 0 || start_state >= accept.length() {
    // default: return false;
    return false
  }
  let ascii = self.ascii
  let eof_advance = self.eof_advance
  let mut result = false
  let mut state = start_state
  for ;; {
    let mut out = ascii_unknown
    let mut used_fast = false
    if lexer.logger is None && lexer.has_chunk {
      let c0 = lexer.lookahead
      let idx = lexer.current_included_range_index
      if c0 >= 0 &&
        c0 < 128 &&
        c0 != '\n' &&
        idx < lexer.included_ranges.length() {
        let origin = lexer.current_position
        let p = origin.bytes
        let base = lexer.chunk_start
        let size = lexer.chunk_size
        let range_end = lexer.included_ranges[idx].end_byte
        if p >= base && p < range_end && size <= 0xffff_ffffU - base {
          let rel = p - base
          if rel < size {
            if lexer.input.encoding is UTF8 && lexer.lookahead_size == 1U {
              let i0 = rel.reinterpret_as_int()
              let chunk_rem = size - rel - 1U
              let range_rem = range_end - p - 1U
              let last = (if chunk_rem < range_rem {
                chunk_rem
              } else {
                range_rem
              }).reinterpret_as_int()
              let mut c = c0
              let mut k = 0
              let mut last_skip = -1
              let mut last_accept = -1
              let mut symbol = -1
              for ;; {
                let a = accept[state]
                if a >= 0 {
                  symbol = a
                  last_accept = k
                }
                out = ascii[(state << 7) + c]
                if out < 0 || c == '\n' || k == last {
                  break
                }
                let next = lexer.chunk[i0 + k + 1].to_int()
                if next >= 128 {
                  break
                }
                k += 1
                if (out & 1) != 0 {
                  last_skip = k
                }
                state = out >> 1
                c = next
              }
              // Commit while `lexer.current_position` still equals `origin`.
              if last_accept >= 0 {
                result = true
                lexer.result_symbol = symbol
                if last_accept == 0 {
                  lexer.mark_end()
                } else {
                  lexer.token_end_position = ascii_position(
                    origin, last_accept, 1U,
                  )
                }
              }
              if last_skip >= 0 {
                lexer.token_start_position = ascii_position(
                  origin, last_skip, 1U,
                )
              }
              if k != 0 {
                lexer.current_position = ascii_position(origin, k, 1U)
                lexer.lookahead = c
                if lexer.column_data_valid {
                  lexer.column_data_value += k.reinterpret_as_uint()
                }
              }
              used_fast = true
            } else if lexer.string_source is Some(src) &&
              lexer.lookahead_size == 2U &&
              (rel & 1U) == 0U &&
              size - rel >= 2U {
              let i0 = (base >> 1).reinterpret_as_int() +
                (rel >> 1).reinterpret_as_int()
              let chunk_rem = ((size - rel) >> 1) - 1U
              let range_rem = (range_end - p - 1U) >> 1
              let last = (if chunk_rem < range_rem {
                chunk_rem
              } else {
                range_rem
              }).reinterpret_as_int()
              let mut c = c0
              let mut k = 0
              let mut last_skip = -1
              let mut last_accept = -1
              let mut symbol = -1
              for ;; {
                let a = accept[state]
                if a >= 0 {
                  symbol = a
                  last_accept = k
                }
                out = ascii[(state << 7) + c]
                if out < 0 || c == '\n' || k == last {
                  break
                }
                let next = src[i0 + k + 1].to_int()
                if next >= 128 {
                  break
                }
                k += 1
                if (out & 1) != 0 {
                  last_skip = k
                }
                state = out >> 1
                c = next
              }
              // Commit while `lexer.current_position` still equals `origin`.
              if last_accept >= 0 {
                result = true
                lexer.result_symbol = symbol
                if last_accept == 0 {
                  lexer.mark_end()
                } else {
                  lexer.token_end_position = ascii_position(
                    origin, last_accept, 2U,
                  )
                }
              }
              if last_skip >= 0 {
                lexer.token_start_position = ascii_position(
                  origin, last_skip, 2U,
                )
              }
              if k != 0 {
                lexer.current_position = ascii_position(origin, k, 2U)
                lexer.lookahead = c
                if lexer.column_data_valid {
                  lexer.column_data_value += k.reinterpret_as_uint()
                }
              }
              used_fast = true
            }
          }
        }
      }
    }
    if !used_fast {
      let c = lexer.lookahead
      let eof = lexer.eof()
      let a = accept[state]
      if a >= 0 {
        // ACCEPT_TOKEN(symbol)
        result = true
        lexer.result_symbol = a
        lexer.mark_end()
      }
      if eof {
        let next = eof_advance[state]
        if next >= 0 {
          state = next
          lexer.advance(false)
          continue
        }
      }
      // ADVANCE_MAP and the transitions, in order.
      out = if !eof && c >= 0 && c < 128 {
        ascii[(state << 7) + c]
      } else {
        self.advance_outcome(state, c, eof)
      }
    }
    // Acceptance for `state` has already been processed.
    if out == ascii_unknown {
      self.fill_ascii(state)
      out = ascii[(state << 7) + lexer.lookahead]
    }
    if out == ascii_end {
      // END_STATE()
      return result
    }
    state = out >> 1
    lexer.advance((out & 1) != 0)
  }
}
