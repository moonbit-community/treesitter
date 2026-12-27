///|
/// Ranges as a tree of syntax has them (nested or apart), some of them moved so
/// that they overlap, some equal and some empty.
fn random_ranges(next : (Int32) -> Int32, inside : Int32) -> Array[Range] {
  let ranges = []
  fn split(start : Int32, end : Int32, depth : Int32) -> Unit {
    let shift = if next(6) == 0 { next(4) } else { 0 }
    for _ in 0..<next(3) {
      ranges.push({
        start: start + shift,
        end: end + shift,
        match_start: start + shift,
        match_end: end + shift,
        bindings: Map([]),
        inside: inside == 2 || (inside == 1 && next(2) == 0),
        errors: [],
        fix_unsafe: false,
      })
    }
    if depth > 0 {
      let middle = start + next(end - start + 1)
      split(start, middle, depth - 1)
      split(middle, end, depth - 1)
    }
  }

  split(0, 60, next(6))
  // Not in the order of the code.
  for i in ranges.length()>..1 {
    ranges.swap(i, next(i + 1))
  }
  ranges
}

///|
/// The index has to find what a look at every range finds, in the same order.
test "the ranges around and inside a range" {
  let mut seed = 7L
  fn next(limit : Int32) -> Int32 {
    seed = seed * 48271L % 2147483647L
    (seed % limit.to_int64()).to_int()
  }

  let budget = Budget(100_000_000)
  let mut around = 0
  let mut nested = 0
  for round in 0..<3000 {
    let ranges = random_ranges(next, round % 3)
    let index = RangeIndex(ranges)
    for range in random_ranges(next, 1) {
      let expected = ranges
        .mapi((i, _) => i)
        .filter(i => range.is_in(ranges[i]))
      let found = []
      assert_false(
        index.any_around(range, budget, i => {
          found.push(i)
          false
        }),
      )
      found.sort()
      assert_eq(found, expected)
      around += found.length()
      // It stops at the first one that is taken.
      let mut calls = 0
      assert_eq(
        index.any_around(range, budget, _ => {
          calls += 1
          true
        }),
        !expected.is_empty(),
      )
      assert_true(calls <= 1)
      // Also after others that are not.
      let mut taken = false
      let mut late = false
      assert_eq(
        index.any_around(range, budget, i => {
          late = late || taken
          taken = i % 3 == 0
          taken
        }),
        expected.iter().any(i => i % 3 == 0),
      )
      assert_false(late)

      // The condition of `Evaluation::intersect`.
      fn useful(i : Int32) {
        let other = ranges[i]
        (range.is_in(other) && (!range.inside || other.inside)) ||
        (other.is_in(range) && (!other.inside || range.inside))
      }

      let found = index.nested(range, budget).filter(useful)
      assert_eq(found, ranges.mapi((i, _) => i).filter(useful))
      nested += found.length()
    }
  }
  // They are not all empty.
  assert_true(around > 10_000 && nested > 10_000)
}

///|
/// A look at every range would take as many steps.
test "steps for equal ranges" {
  let count = 1000
  let ranges = Array::make(count, Range::{
    start: 0,
    end: 100,
    match_start: 0,
    match_end: 100,
    bindings: Map([]),
    inside: false,
    errors: [],
    fix_unsafe: false,
  })
  let budget = Budget(count)
  let found = RangeIndex(ranges).nested(ranges[0], budget)
  assert_eq(found.length(), count)
}

///|
/// Ranges next to each other take a few steps each, however many there are.
test "steps of the index" {
  let count = 10_000
  fn list(inside : Bool, width : Int32) {
    Array::makei(count, i => Range::{
      start: i * 10,
      end: i * 10 + width,
      match_start: i * 10,
      match_end: i * 10 + width,
      bindings: Map([]),
      inside,
      errors: [],
      fix_unsafe: false,
    })
  }

  let budget = Budget(count * 40)
  let outer = RangeIndex(list(true, 8))
  let inner = RangeIndex(list(false, 4))
  for i, range in list(false, 4) {
    assert_eq(outer.nested(range, budget), [i])
    assert_true(outer.any_around(range, budget, _ => true))
  }
  let budget = Budget(count * 40)
  for i, range in list(false, 8) {
    assert_eq(inner.nested(range, budget), [i])
    assert_false(inner.any_around(range, budget, _ => true))
  }
}
