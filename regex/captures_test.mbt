///|
test "captures_at_bounded extracts numbered capture groups and respects budget" {
  let r = @regex.Regex("(.*)\\)", utf8=true)
  assert_eq(r.capture_count(), 1)
  let budget : Ref[Int32] = { val: 10000, }
  let hay = b"set_cookie(k, v)"
  let m = r.captures_at_bounded(hay[:], 0, budget)
  guard m is Ok(Some([Some((0, 16)), Some((0, 15))])) else {
    fail("unexpected captures")
  }

  let r2 = @regex.Regex("<%=(.*?)%>", utf8=true)
  assert_eq(r2.capture_count(), 1)
  let hay2 = b"a <%= x %> b <%= y %>"
  let m1 = r2.captures_at_bounded(hay2[:], 0, budget)
  guard m1 is Ok(Some([Some((2, 10)), Some((5, 8))])) else {
    fail("unexpected first lazy capture")
  }
  let m2 = r2.captures_at_bounded(hay2[:], 10, budget)
  guard m2 is Ok(Some([Some((13, 21)), Some((16, 19))])) else {
    fail("unexpected second lazy capture")
  }

  // Optional unmatched capture group returns None.
  let r3 = @regex.Regex("(a)?(b)", utf8=true)
  assert_eq(r3.capture_count(), 2)
  let m3 = r3.captures_at_bounded(b"b"[:], 0, budget)
  guard m3 is Ok(Some([Some((0, 1)), None, Some((0, 1))])) else {
    fail("unexpected optional capture")
  }

  // Exhausted budget returns Err(()).
  let tiny : Ref[Int32] = { val: 2, }
  assert_true(r.captures_at_bounded(hay[:], 0, tiny) is Err(_))

  // Capture-slot initialization is charged against budget even when a leading
  // assertion fails at every position.
  let many_groups = @regex.Regex(
    "\\b" + Array::make(80, "(a)?").join("") + "z",
    utf8=true,
  )
  let slot_budget : Ref[Int32] = { val: 200, }
  let spaces = Bytes::make(200, b' ')
  assert_true(
    many_groups.captures_at_bounded(spaces[:], 0, slot_budget) is Err(_),
  )
}
