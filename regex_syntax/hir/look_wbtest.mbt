///|
test "Look::as_repr and Look::from_repr are inverses" {
  for bit in 0..<32 {
    let repr = 1U << bit
    match Look::from_repr(repr) {
      Some(look) => assert_eq(look.as_repr(), repr)
      None => assert_true(bit >= 18)
    }
  }
  assert_true(Look::from_repr(0) is None)
  assert_true(Look::from_repr(LOOK_START | LOOK_END) is None)
}
