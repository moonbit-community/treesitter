///|
test "mbtx split preserves comments aliases and body line numbers" {
  let input =
    #|----
    #|// grammar
    #|import {
    #|  "moonbit-community/treesitter/grammar" @g, // }
    #|}
    #|----
    #|
    #|fn main {
    #|}
    #|
  let (imports, body) = @mbtx.prepare(input)
  assert_true(imports.contains("@g"))
  assert_true(imports.contains("// grammar"))
  assert_eq(body.split("\n").count(), input.split("\n").count())
  assert_true(body.has_suffix("\nfn main {\n}\n"))
}

///|
test "mbtx rejects import block outside frontmatter" {
  let input =
    #|import {
    #|  "moonbit-community/treesitter/grammar",
    #|}
    #|fn main {}
    #|
  let res = Some(@mbtx.prepare(input)) catch { _ => None }
  assert_true(res is None)
}

///|
test "mbtx rejects unterminated frontmatter" {
  let input =
    #|----
    #|import {
    #|  "moonbit-community/treesitter/grammar",
    #|}
    #|fn main {}
    #|
  let res = Some(@mbtx.prepare(input)) catch { _ => None }
  assert_true(res is None)
}
