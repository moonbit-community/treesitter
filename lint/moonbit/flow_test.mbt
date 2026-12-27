///|
test "moonbit flow lowering covers procedures and constructs" {
  let code =
    #|struct User {
    #|  name : String
    #|  token : String
    #|}
    #|
    #|fn process(user : User, items : Array[String]) -> String raise {
    #|  let mut acc = ""
    #|  guard user.name != "" else { return "empty" }
    #|  let buf = StringBuilder()
    #|  buf..write_string("a")..write_string(user.token)
    #|  defer cleanup(buf)
    #|  for item in items {
    #|    acc = acc + item
    #|  }
    #|  try {
    #|    risky(acc)
    #|  } catch {
    #|    err => handle(err)
    #|  } noraise {
    #|    ok => ok
    #|  }
    #|}
    #|
    #|test "demo" {
    #|  let x = 1
    #|  ignore(x)
    #|}
  let tree = @lint.SyntaxTree::parse(
    @moonbit.moonbit,
    (@moonbit.moonbit.grammars[0].1)(),
    @utf8.encode(code),
  ).unwrap()
  let program = tree.flow_program(@moonbit.moonbit).unwrap()
  let names = program.procs.map(p => p.name)
  assert_eq(names, ["process", "test_definition"])
  assert_eq(program.procs[0].params.length(), 2)
  assert_true(program.procs[0].exprs.length() > 10)
  assert_true(program.procs[0].stmts.length() >= 4)
}

///|
test "moonbit language advertises taint support" {
  assert_true(@moonbit.moonbit.supports_taint())
}
