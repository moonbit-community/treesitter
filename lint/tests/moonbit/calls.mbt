///|
pub fn[T] Stack::pop(self : Stack[T]) -> T raise {
  match self.items {
    // ruleid: abort-in-function
    [] => abort("empty")
    [.., last] => last
  }
}

///|
test "abort" {
  // ok: abort-in-function
  abort("in a test")
}

///|
fn check(tree : Tree, rules : Array[Rule], max_steps : Int) -> Unit {
  // ruleid: unlimited-run
  ignore(@lint.check_file(tree, rules))
  // ok: unlimited-run
  ignore(@lint.check_file(tree, rules, max_steps=1000))
  // ok: unlimited-run
  ignore(@lint.check_file(tree, rules, max_steps~))
  // ok: unlimited-run
  ignore(@other.check_file(tree, rules))
}

///|
fn Counter::reset(self : Counter, count : Int) -> Unit {
  // ruleid: update-with-itself
  self.count = self.count
  // ok: update-with-itself
  self.count = count
}

///|
async fn read(path : String) -> String {
  // ruleid: file-not-closed
  let file = @fs.open(path, mode=ReadOnly)
  let text = file.read_all()
  file.close()
  text
}

///|
async fn read_safely(path : String) -> String {
  // ok: file-not-closed
  let file = @fs.open(path, mode=ReadOnly)
  defer file.close()
  file.read_all()
}
