///|
fn glob(pattern : String, path : String) -> Bool raise {
  match @lint.PathGlob::new(pattern) {
    Ok(glob) => glob.matches(path)
    Err(message) => fail(message)
  }
}

///|
test "rule globs match in any directory" {
  assert_true(glob("*.ml", "a.ml"))
  assert_true(glob("*.ml", "src/deep/a.ml"))
  assert_false(glob("*.ml", "a.mli"))
  assert_true(glob("foo/bar", "foo/bar"))
  assert_true(glob("foo/bar", "x/foo/bar/y.ml"))
  assert_false(glob("foo/bar", "xfoo/bar"))
  assert_false(glob("foo/bar", "foo/barx"))
  assert_true(glob("test/", "a/test/b.ml"))
  assert_true(glob("**/runtime_gc*.ml", "runtime_gc1.ml"))
  assert_true(glob("**/runtime_gc*.ml", "a/b/runtime_gc_x.ml"))
}

///|
test "rule globs with a leading slash match at the root" {
  assert_true(glob("/ppx/**", "ppx/a/b.ml"))
  assert_false(glob("/ppx/**", "src/ppx/a.ml"))
  assert_true(glob("/src/*.ml", "src/a.ml"))
  assert_false(glob("/src/*.ml", "src/a/b.ml"))
  assert_true(glob("/src/**/test/*.ml", "src/test/a.ml"))
  assert_true(glob("/src/**/test/*.ml", "src/a/b/test/a.ml"))
  // As in Git, more than two stars are two.
  assert_true(glob("/src/***/a.ml", "src/a/b/a.ml"))
  assert_true(glob("/src/a**b.ml", "src/axb.ml"))
  assert_false(glob("/src/a**b.ml", "src/a/b.ml"))
  assert_true(glob("./src", "src/a.ml"))
  assert_false(glob("./src", "lib/src/a.ml"))
}

///|
test "special characters of globs" {
  assert_true(glob("a?.ml", "ab.ml"))
  assert_true(glob("a?.ml", "aé.ml"))
  assert_false(glob("/a?b", "a/b"))
  assert_true(glob("[a-c]x.ml", "bx.ml"))
  assert_false(glob("[!a-c]x.ml", "bx.ml"))
  assert_true(glob("[!a-c]x.ml", "dx.ml"))
  // Never a slash, not even in the middle of a range.
  assert_false(glob("/a[.-0]b.ml", "a/b.ml"))
  assert_false(glob("/a[/]b.ml", "a/b.ml"))
  assert_false(glob("/a[!x]b.ml", "a/b.ml"))
  assert_true(glob("/a[.-0]b.ml", "a.b.ml"))
  // Characters that would mean something else in a regular expression.
  assert_true(glob("<a>", "<a>"))
  assert_false(glob("<a>", "a"))
  assert_true(glob("[<>]", ">"))
  assert_true(glob("a&&b~~c--d#e{1}", "a&&b~~c--d#e{1}"))
  for c in ["+", "-", "a"] {
    assert_true(glob("[#--a]", c))
    assert_true(glob("[%--a]", c))
  }
  assert_true(glob("[a&&b]", "&"))
  assert_true(glob("[+z-a]", "+"))
  assert_false(glob("[+z-a]", "b"))
  assert_true(glob("a[!z-a]b", "axb"))
  assert_false(glob("a[!z-a]b", "a/b"))
  assert_false(glob("a[!z-a]b", "azb"))
  assert_true(glob("a[z-a]b", "azb"))
  assert_false(glob("a[z-a]b", "aab"))
  assert_true(glob("a[[:digit:]_].ml", "a1.ml"))
  assert_true(glob("a[[:digit:]_].ml", "a_.ml"))
  assert_false(glob("a[[:digit:]_].ml", "ab.ml"))
  assert_true(glob("a[![:digit:]].ml", "ab.ml"))
  assert_false(glob("/a[[:punct:]]b", "a/b"))
  assert_true(glob("[]-]", "-"))
  assert_true(glob("[]-]", "]"))
  assert_true(glob("a.b+(c)", "a.b+(c)"))
  assert_false(glob("a.b", "axb"))
  assert_true(glob("\\*.ml", "*.ml"))
  assert_false(glob("\\*.ml", "a.ml"))
  assert_true(glob("a[b", "a[b"))
  assert_true(glob("[[:digit:]][[:xdigit:]]", "1f"))
  // Linear, not quadratic.
  for part in ["[", "[:", "[a"] {
    let text = part.repeat(20000)
    ignore(@lint.IgnoreRules::new().add("", "\{text}\n[\{text}"))
  }
  assert_true(@lint.PathGlob::new("/") is Err(_))
}

///|
test "exclude wins over include" {
  fn globs(patterns : Array[String]) {
    patterns.map(p => @lint.PathGlob::new(p).unwrap())
  }

  let filter : @lint.PathFilter = {
    include_: globs(["/src"]),
    exclude: globs(["*_gen.ml"]),
  }
  assert_true(filter.accepts("src/a.ml"))
  assert_false(filter.accepts("src/a_gen.ml"))
  assert_false(filter.accepts("lib/a.ml"))
  assert_true(@lint.PathFilter::all().accepts("lib/a.ml"))
}

///|
test "ignore files" {
  let rules = @lint.IgnoreRules::new().add(
    "", "# comment\n\nvendor/\r\n*_test\n/bench\nsrc/gen\n**/test/\n*.log  \n!keep.log\n\\#x\n\\!y\ndoc/**\n",
  )
  fn file(path : String) {
    rules.ignores(path, is_directory=false)
  }

  fn directory(path : String) {
    rules.ignores(path, is_directory=true)
  }

  assert_true(directory("vendor"))
  assert_true(directory("a/vendor"))
  // Only directories.
  assert_false(file("vendor"))
  assert_true(directory("a/b_test"))
  assert_true(directory("bench"))
  assert_false(directory("a/bench"))
  // A slash in the middle ties it to the root, unlike in rules.
  assert_true(directory("src/gen"))
  assert_false(directory("a/src/gen"))
  assert_true(directory("test"))
  assert_true(directory("a/b/test"))
  assert_true(file("a/b.log"))
  assert_false(file("a/keep.log"))
  assert_true(file("#x"))
  assert_true(file("!y"))
  assert_false(file("comment"))
  assert_false(directory("doc"))
  assert_true(file("doc/a.ml"))
}

///|
test "ignore files in inner directories" {
  let rules = @lint.IgnoreRules::new()
    .add("", "*.ml\n")
    .add("a/b", "!x.ml\n/c.mli\n")
  assert_true(rules.ignores("a/x.ml", is_directory=false))
  assert_false(rules.ignores("a/b/x.ml", is_directory=false))
  assert_false(rules.ignores("a/b/d/x.ml", is_directory=false))
  assert_true(rules.ignores("a/b/c.mli", is_directory=false))
  assert_false(rules.ignores("a/b/d/c.mli", is_directory=false))
  assert_false(rules.ignores("c.mli", is_directory=false))
}
