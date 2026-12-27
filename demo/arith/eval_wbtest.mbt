///|
test "arith precedence and associativity" {
  inspect(parse_and_eval("1 + 2 * (3 + 4)").1, content="15")
  inspect(parse_and_eval("10 - 3 - 2").1, content="5")
  inspect(parse_and_eval("(20 / 4) * (2 + 3)").1, content="25")
}
