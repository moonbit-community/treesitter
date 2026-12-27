///|
/// The code that `pattern` matches in `code`, in order.
fn matches(pattern : String, code : String) -> Array[String] raise {
  let tree = parse(code)
  let report = @lint.check_file(tree, [rule(pattern)])
  assert_eq(report.abandoned.length(), 0)
  report.findings.map(f => tree.source.text(f.start, f.end))
}

///|
fn parse(code : String) -> @lint.SyntaxTree {
  let grammar = @ocaml.ocaml.grammar_for_path("a.ml").unwrap()
  @lint.SyntaxTree::parse(@ocaml.ocaml, grammar, @utf8.encode(code)).unwrap()
}

///|
fn rule(pattern : String) -> @lint.Rule raise {
  {
    id: "test",
    message: "",
    severity: Error,
    language: @ocaml.ocaml,
    body: Search(Pattern(@lint.Pattern::compile(@ocaml.ocaml, pattern))),
    fix: None,
    fix_regex: None,
    metadata: Json::null(),
    paths: @lint.PathFilter::all(),
  }
}

///|
#callsite(autofill(loc))
fn check(
  pattern : String,
  code : String,
  expected : Array[String],
  loc~ : SourceLoc,
) -> Unit raise {
  @debug.assert_eq(matches(pattern, code), expected, loc~)
}

///|
/// The message for an invalid pattern.
fn pattern_error(pattern : String) -> String {
  try @lint.Pattern::compile(@ocaml.ocaml, pattern) catch {
    PatternError(message~, ..) => message
  } noraise {
    _ => "no error"
  }
}

///|
test "metavariables" {
  check("$X = $X", "let _ = (a.b = a.b, a = b)", ["a.b = a.b"])
  // Layout, comments and parentheses do not matter.
  check("$X = $X", "let _ = f (g 1) = (f (* c *) (g\n1))", [
    "f (g 1) = (f (* c *) (g\n1))",
  ])
  check("$_ = $_", "let _ = a = b", ["a = b"])
  // Each occurrence is bound to the whole operand.
  check("f $X $X", "let _ = f 1 1; f 1 2; f (a b) (a b)", [
    "f 1 1", "f (a b) (a b)",
  ])
  check("$F 1", "let _ = g 1; M.h 1; i 2", ["g 1", "M.h 1"])
  check("$X.name", "let _ = r.name, r.other", ["r.name"])
}

///|
test "module metavariables" {
  check("$M.length $X", "let _ = List.length l; String.length s", [
    "List.length l", "String.length s",
  ])
  check("open $M", "open Printf\nopen A.B", ["open Printf", "open A.B"])
}

///|
test "literals" {
  check("f \"a\"", "let _ = f \"a\"; f \"b\"", ["f \"a\""])
  check("f \"...\"", "let _ = f \"a\"; f \"\"; f {|x|}; f a", [
    "f \"a\"", "f \"\"", "f {|x|}",
  ])
  check("f \"=~/^ab+$/\"", "let _ = f \"abb\"; f \"xabb\"", ["f \"abb\""])
  // Not anchored, unlike `metavariable-regex`.
  check("f \"=~/b/i\"", "let _ = f \"aBc\"; f \"ac\"", ["f \"aBc\""])
  check("f \"$S\" \"$S\"", "let _ = f \"a\" \"a\"; f \"a\" \"b\"", [
    "f \"a\" \"a\"",
  ])
  // Numbers match by value.
  check("f 10", "let _ = f 10; f 0xA; f 1_0; f 10l; f 11", [
    "f 10", "f 0xA", "f 1_0",
  ])
  // Metavariables and `...` in comments, characters and strings are not
  // special.
  check("f '$'", "let _ = f '$'; f 'a'", ["f '$'"])
  check("f \"a...\"", "let _ = f \"a...\"; f \"ab\"", ["f \"a...\""])
}

///|
test "ellipsis" {
  let code = "let _ = f; f 1; f 1 2; f 1 2 3; g 1"
  check("f ...", code, ["f 1", "f 1 2", "f 1 2 3"])
  check("f 1 ...", code, ["f 1", "f 1 2", "f 1 2 3"])
  check("f ... 3", code, ["f 1 2 3"])
  check("f ... 2 ...", code, ["f 1 2", "f 1 2 3"])
  check("[...; $X; ...]", "let _ = [], [1; 2]", ["[1; 2]"])
  check("[...]", "let _ = [], [1; 2]", ["[]", "[1; 2]"])
  check("(..., 2)", "let _ = (1, 2), (1, 3), (0, 1, 2)", ["1, 2", "0, 1, 2"])
  check("f $...ARGS 3", code, ["f 1 2 3"])
  check("$F ($...A) ", "let _ = f 1", ["f 1"])
}

///|
test "calls take the arguments of the pattern, no more and no less" {
  // `hashtable-dos` in semgrep-rules relies on this.
  let code = "let _ = f a; f a b; f ~l:1 a; f ?o a; f a ~l:1; f"
  check("f $X", code, ["f a", "f ?o a"])
  check("f ~l:1 $X", code, ["f ~l:1 a", "f a ~l:1"])
  check("f ~l:$L $X", code, ["f ~l:1 a", "f a ~l:1"])
  check("f ... a ...", code, ["f a", "f a b", "f ~l:1 a", "f ?o a", "f a ~l:1"])
  check("f a", "let _ = a |> f; f @@ a", [])
  // `~x` is `~x:x`.
  check("f ~x:x", "let _ = f ~x; f ~x:x; f ~x:y", ["f ~x", "f ~x:x"])
  check("f ~x", "let _ = f ~x; f ~x:x; f ~x:y", ["f ~x", "f ~x:x"])
}

///|
test "constructors" {
  let code = "let _ = C 1; C (1, 2); D; `T 1"
  check("C $X", code, ["C 1"])
  check("C ($X, $Y)", code, ["C (1, 2)"])
  check("C ...", code, ["C 1", "C (1, 2)"])
  check("`T $X", code, ["`T 1"])
}

///|
test "conditionals" {
  let code = "let _ = (if a then b), (if a then b else c)"
  check("if a then b", code, ["if a then b", "if a then b else c"])
  check("if a then b else $E", code, ["if a then b else c"])
  check("if $E then $X else $X", "let _ = if a then (f x) else begin f x end", [
    "if a then (f x) else begin f x end",
  ])
}

///|
test "cases match in any order" {
  let code = "let _ = try f x with A -> 1 | B -> 2"
  check("try $E with B -> 2", code, ["try f x with A -> 1 | B -> 2"])
  check("try $E with ... -> 1", code, ["try f x with A -> 1 | B -> 2"])
  check("try $E with _ -> $X", code, [])
  check(
    "match $X with | None -> $A | Some $Y -> $B",
    "let _ = match o with Some v -> v | None -> 0",
    ["match o with Some v -> v | None -> 0"],
  )
}

///|
test "tokens can be written in several ways" {
  check(
    "f ()",
    "let _ = f (); f ( ); f begin end; f (* c *) ( (* c *) ); f a",
    ["f ()", "f ( )", "f begin end", "f (* c *) ( (* c *) )"],
  )
  check("f []", "let _ = f []; f [ ]; f [a]", ["f []", "f [ ]"])
  check("f [||]", "let _ = f [||]; f [| |]; f [|a|]", ["f [||]", "f [| |]"])
  check("[|...|]", "let _ = [||], [|a|]", ["[||]", "[|a|]"])
}

///|
test "definitions" {
  check("let $X = 1 in", "let _ = let a = 1 in b", ["let a = 1 in b"])
  check("let $F ... = $E", "let f x = 1\nlet a = 2\nlet rec g x y = 3", [
    "let f x = 1", "let rec g x y = 3",
  ])
  check("let $X = $E in $X", "let _ = let a = 1 in a\nlet _ = let a = 1 in b", [
    "let a = 1 in a",
  ])
  check("let x = 1", "let x : int = 1", ["let x : int = 1"])
}

///|
test "sequences" {
  let code = "let _ = a (); b (); c (); d ()"
  check("b (); c ()", code, ["b (); c ()"])
  check("a (); ...; d ()", code, ["a (); b (); c (); d ()"])
  check("d (); ...; a ()", code, [])
  check("a (); $X", code, ["a (); b ()"])
}

///|
test "interfaces use their own grammar" {
  assert_true(@ocaml.ocaml.grammar_for_path("dir/a.mli") is Some(_))
  assert_true(@ocaml.ocaml.grammar_for_path("a.ml.txt") is None)
  assert_true(@ocaml.ocaml.is_named("OCaml"))
  assert_false(@ocaml.ocaml.is_named("python"))
}

///|
test "invalid patterns" {
  @debug.debug_inspect(
    ["", "f (", "let", "f \"a", "... 1", "f \"=~/(/\""].map(pattern_error),
    content=(
      #|[
      #|  "the pattern is empty",
      #|  "the pattern is not valid ocaml code",
      #|  "the pattern is not valid ocaml code",
      #|  "the pattern is not valid ocaml code",
      #|  "`...` is applied like a function here; separate it from what follows, for example with `;`",
      #|  "invalid or unsupported regular expression `(`: regex parse error:\n    (\n    ^\nerror: unclosed group",
      #|]
    ),
  )
}

///|
test "code with syntax errors is skipped, not the rest" {
  let code = "let a = f 1\nlet b = 1 + ) 2\nlet c = f 3\n"
  let found = matches("f $X", code)
  assert_true(found.contains("f 1"))
  assert_true(found.contains("f 3"))
  assert_true(parse(code).errors.length() > 0)
  for code in ["", "(", "\"", "(*", "let x = ", "\u0000", "{|", "match"] {
    ignore(matches("$X", code))
  }
  // Invalid UTF-8.
  let grammar = @ocaml.ocaml.grammar_for_path("a.ml").unwrap()
  let tree = @lint.SyntaxTree::parse(
    @ocaml.ocaml, grammar, b"let a = \"\xff\xc3\" = f 1",
  ).unwrap()
  assert_eq(@lint.check_file(tree, [rule("f 1")]).findings.length(), 1)
}

///|
test "positions count characters" {
  let tree = parse("(* 注释 *)\nlet é = \"𝒳é\" ^ f 1\r\nlet _ = f 1")
  let findings = @lint.check_file(tree, [rule("f 1")]).findings
  @debug.assert_eq(findings.map(f => tree.source.position(f.start)), [
    { line: 2, column: 16, },
    { line: 3, column: 9, },
  ])
  assert_eq(tree.source.line(2), "let é = \"𝒳é\" ^ f 1")
}

///|
test "positions on a line longer than the index step" {
  let prefix = "let _ = \"" + "é".repeat(3000) + "\" ^ "
  let tree = parse(prefix + "f 1")
  guard @lint.check_file(tree, [rule("f 1")]).findings is [finding] else {
    fail("expected one finding")
  }
  @debug.assert_eq(tree.source.position(finding.start), {
    line: 1,
    column: 3014,
  })
  assert_eq(tree.source.excerpt(9, 6000, max_bytes=4), "éé...")
  assert_eq(tree.source.excerpt(9, 6000, max_bytes=5), "éé...")
}

///|
test "the budget bounds the work" {
  let list = "let _ = f " + "a ".repeat(2000) + "\nlet b = 1"
  let report = @lint.check_file(
    parse(list),
    [rule("f ... $X ... $X ... $Y ... b"), rule("f ...")],
    max_steps=100_000,
  )
  assert_eq(report.abandoned.length(), 1)
  assert_eq(report.findings.length(), 1)
}

///|
test "deep nesting and long lists" {
  let n = 3000
  let deep = "let _ = " + "f (".repeat(n) + "1" + ")".repeat(n)
  assert_eq(matches("f $X", deep).length(), n)
  let long = "let _ = [" + "a; ".repeat(n) + "b]"
  assert_eq(matches("[...; b; ...]", long).length(), 1)
  assert_eq(matches("[...; $X; ...]", long).length(), 1)
}

///|
test "labelled and optional arguments differ" {
  let code = "let _ = f ?x:o; f ~x:1"
  check("f ~x:$V", code, ["f ~x:1"])
  check("f ?x:$V", code, ["f ?x:o"])
}

///|
test "`...` in a sequence can stand for nothing" {
  check("a (); ...; b ()", "let _ = a (); b ()", ["a (); b ()"])
  check("a (); ...; b ()", "let _ = a (); b (); c (); b ()", [
    "a (); b ()", "a (); b (); c (); b ()",
  ])
  check("...; a (); ...", "let _ = b (); a (); a ()", ["b (); a (); a ()"])
}

///|
test "both kinds of strings" {
  check("\"a\"", "let _ = {|a|}, {x|a|x}, \"a\", \"b\"", [
    "{|a|}", "{x|a|x}", "\"a\"",
  ])
  check("s = \"$\"", "let _ = s = \"a\"; s = \"$\"", ["s = \"$\""])
  check("f \"=~/^A$/im\"", "let _ = f \"a\"", ["f \"a\""])
}

///|
test "a metavariable is not a whole file" {
  check("$X", "", [])
  check("$X", "(* comment *)\n", [])
}

///|
test "comments in patterns" {
  check("(* '\"' *) f $X", "let _ = f 1", ["f 1"])
  check("(* {| *) $x |} *) f $X", "let _ = f 1", ["f 1"])
}

///|
test "capitalized metavariables" {
  check("type t = $C of '$A", "type t = Foo of 'a", ["type t = Foo of 'a"])
  check(
    "match $E with $C $R -> $R.field",
    "let _ = match x with Box r -> r.field",
    ["match x with Box r -> r.field"],
  )
  check("let $F $X ... = $E", "let f x = 1\nlet g x y = 2\nlet h = 3", [
    "let f x = 1", "let g x y = 2",
  ])
}

///|
test "no part of a pattern is left out" {
  assert_not_eq(pattern_error("| A -> 1 | B -> 2"), "no error")
  assert_not_eq(pattern_error("int -> string"), "no error")
  assert_not_eq(pattern_error("$...F x"), "no error")
  check("| A -> $X", "let _ = match x with A -> 1 | B -> 2", ["A -> 1"])
}

///|
test "long numbers" {
  let number = "9".repeat(100_000)
  check("f 9", "let _ = f 9, f \{number}, f \{number}.0", ["f 9"])
  check("f 1.5", "let _ = f 1.5, f 1_.5, f 1.50", ["f 1.5", "f 1_.5"])
}

///|
test "labelled arguments without a colon" {
  check("f ~x:$X", "let y = f ~x", ["f ~x"])
  check("f ?x:$X", "let y = f ?x", ["f ?x"])
  check("f ~x:1", "let y = f ~x", [])
}

///|
test "a file with one item" {
  check("...\nopen Unsafe", "open Unsafe", ["open Unsafe"])
  check("open Unsafe;;\n...", "(* c *) open Unsafe", ["open Unsafe"])
  check("open Unsafe;;\n...", "open Safe", [])
  check("open Unsafe\nopen $M", "open Unsafe", [])
  check("open Unsafe;;\n...", "", [])
}

///|
test "one match for each range" {
  let tree = parse("let _ = a (); a ()")
  let pattern = @lint.Pattern::compile(@ocaml.ocaml, "...; a (); ...")
  let rule = { ..rule("x"), body: Search(Pattern(pattern)), }
  assert_eq(@lint.check_file(tree, [rule]).findings.length(), 1)
}

///|
test "quotes in comments and extensions" {
  check("(* x' '\"' *)\nf $X", "let _ = f 42", ["f 42"])
  check("f {%re|(*|} $X", "let _ = f {%re|(*|} 1", ["f {%re|(*|} 1"])
  check(
    "f {%a.b id|\"|} $1|id} \"...\"",
    "let _ = f {%a.b id|\"|} $1|id} \"s\"",
    ["f {%a.b id|\"|} $1|id} \"s\""],
  )
}

///|
test "only the metavariables that have to be are capitalized" {
  check(
    "match $E with | $C ($X) -> $F $Y",
    "let _ = match opt with | Some x -> f (x, 1)",
    ["match opt with | Some x -> f (x, 1)"],
  )
  check(
    "match $E with | $C ($X) -> r.$FIELD",
    "let _ = match opt with | Some x -> r.a",
    ["match opt with | Some x -> r.a"],
  )
  check(
    "match $E with | $C ($X) -> 1 | $D ($Y) -> 2",
    "let _ = match e with | A x -> 1 | B y -> 2",
    ["match e with | A x -> 1 | B y -> 2"],
  )
}

///|
test "an unclosed string is not a string" {
  check("\"$S\"", "let s = \"hello\\\"", [])
}

///|
test "where a pattern is invalid" {
  fn offset(pattern : String) -> Int32 {
    try @lint.Pattern::compile(@ocaml.ocaml, pattern) catch {
      PatternError(offset~, ..) => offset
    } noraise {
      _ => -1
    }
  }

  assert_eq(offset("\"=~/abcdef/\" + )"), 13)
  assert_eq(offset("open $M )"), 8)
}

///|
test "labelled arguments with a type" {
  let code = "let _ = f ~(x : int); f ~(x : string); f ~x; f ~x:1"
  check("f ~(x : int)", code, ["f ~(x : int)"])
  check("f ~(x : $T)", code, ["f ~(x : int)", "f ~(x : string)"])
  check("f ~x:$V", code, ["f ~x", "f ~x:1"])
}

///|
test "characters in patterns" {
  check("(* '\\' *) f 'x' $X", "let _ = f 'x' 42", ["f 'x' 42"])
  check(
    "f '\\'' '\\\\' '\\065' '\\x41' '\\o101' $X",
    "let _ = f '\\'' '\\\\' '\\065' '\\x41' '\\o101' 1",
    ["f '\\'' '\\\\' '\\065' '\\x41' '\\o101' 1"],
  )
  check("$M.été", "let _ = Mod.été, r.été", ["Mod.été", "r.été"])
}

///|
test "numbers and units are not looked for as they are written" {
  check("x land 255", "let _ = x land 0xff", ["x land 0xff"])
  check("f ()", "let _ = f begin end", ["f begin end"])
}

///|
test "recorded arguments" {
  check("f ~x:$X $...ARGS", "let _ = f ~x a; f a ~x:1; f ~x:1 ~y:2 a; f a", [
    "f ~x a", "f a ~x:1", "f ~x:1 ~y:2 a",
  ])
  check("f ~x:$X $...ARGS", "let _ = f a ~x:1 b", [])
  check("f $X $...ARGS", "let _ = f ~x:1 a; f a ~x:1", ["f a ~x:1"])
  check("f $_ $...ARGS", "let _ = f ~x:1 a; f ~x:1; f a ~x:1", ["f a ~x:1"])
}

///|
test "`...` on a line of its own" {
  assert_true(
    pattern_error("let $X = foo ()\n...\nlet $Y = bar $X").contains(
      "write `;;`",
    ),
  )
  check(
    "let $X = foo ()\n;;\n...\nlet $Y = bar $X",
    "let a = foo ()\nlet u = 0\nlet b = bar a",
    ["let a = foo ()\nlet u = 0\nlet b = bar a"],
  )
  check("f 1\n  ...\n  3", "let _ = f 1 2 3", ["f 1 2 3"])
}

///|
test "names and quotes in patterns" {
  check("f é' '\"' $X", "let _ = f é' '\"' 1", ["f é' '\"' 1"])
  check("(* '''\"' *) f $X", "let _ = f 1", ["f 1"])
  check("(* 1'\"' *) f $X", "let _ = f 1", ["f 1"])
  check("f 1'\"' $X", "let _ = f 1 '\"' 2", ["f 1 '\"' 2"])
}

///|
test "capitalized metavariables among many" {
  check(
    "let $F ($C ($A, $B)) = $E1 + $E2",
    "let add (Pair (x, y)) = x + y\nlet Box (Pair (x, y)) = x + y",
    ["let add (Pair (x, y)) = x + y"],
  )
  check(
    "match $X with | $C $A -> f $P $Q $R $S $T $U",
    "let _ = match e with | A x -> f 1 2 3 4 5 6",
    ["match e with | A x -> f 1 2 3 4 5 6"],
  )
  check("open État\n;;\n$R.x", "open État\n;;\nr.x", ["open État\n;;\nr.x"])
}

///|
test "attributes of definitions" {
  check("type $T = int", "type t = int [@@deriving show]\ntype u = int", [
    "type t = int [@@deriving show]", "type u = int",
  ])
  check(
    "type t = int [@@deriving show]",
    "type t = int [@@deriving show]\ntype t = int",
    ["type t = int [@@deriving show]"],
  )
  check("external $F : $T = \"a\"", "external f : int = \"a\" [@@noalloc]", [
    "external f : int = \"a\" [@@noalloc]",
  ])
  check(
    "module $M = struct let x = 1 end",
    "module A = struct let x = 1 end [@@a]",
    ["module A = struct let x = 1 end [@@a]"],
  )
  check("open $M", "open A [@@a]", ["open A [@@a]"])
  check("exception $E", "exception A [@@deprecated]", [
    "exception A [@@deprecated]",
  ])
}

///|
test "large invalid patterns are rejected at once" {
  let pattern = StringBuilder()
  pattern.write_string("$A.a $B.a $C.a $D.a")
  for i in 0..<1000 {
    pattern.write_string(" $X\{i}")
  }
  pattern.write_string(" (")
  assert_true(pattern_error(pattern.to_string()).contains("not valid"))
  assert_true(pattern_error("f $état").contains("invalid metavariable"))
  assert_true(pattern_error("f $RÉ").contains("invalid metavariable"))
}

///|
test "`open` and `include` in signatures" {
  let code = "module type S = sig open Unix include Map.S include Foo end\nopen Unix\ninclude Bar"
  check("open Unix", code, ["open Unix", "open Unix"])
  check("open $M", code, ["open Unix", "open Unix"])
  check("include Map.S", code, ["include Map.S"])
  check("include $M", code, ["include Map.S", "include Foo", "include Bar"])
  check("open $M", "module type S = sig open A [@@a] end", ["open A [@@a]"])
}

///|
test "capitals in a pattern that needs a context" {
  check(
    "| $C $X -> $M1.a $M2.b $M3.c $M4.d $P $Q $R $S",
    "let f = function | A x -> B.a c.b D.c e.d 1 2 3 4",
    ["A x -> B.a c.b D.c e.d 1 2 3 4"],
  )
}

///|
test "a `|` before the only constructor" {
  let code = "type t = Foo of int\ntype t = (* c *) | Foo of int\ntype t = Foo\ntype t =\n  | Foo"
  check("type t = Foo of int", code, [
    "type t = Foo of int", "type t = (* c *) | Foo of int",
  ])
  check("type $T = | $C of $U", code, [
    "type t = Foo of int", "type t = (* c *) | Foo of int",
  ])
  check("type t = Foo", code, ["type t = Foo", "type t =\n  | Foo"])
}

///|
test "a file that is one sequence" {
  let tree = parse("a (); b ()")
  let pattern = @lint.Pattern::compile(@ocaml.ocaml, "$X ;; ...")
  let rule = { ..rule("x"), body: Search(Pattern(pattern)), }
  @debug.assert_eq(
    @lint.check_file(tree, [rule]).findings.map(f => (f.start, f.end)),
    [(0, 10), (6, 10)],
  )
}

///|
test "every `$_` is on its own" {
  check("($_.a, $_.b)", "let _ = (M.a, r.b), (r.a, M.b)", [
    "M.a, r.b", "r.a, M.b",
  ])
  check("type $_ = $_ of $_", "type t = A of int", ["type t = A of int"])
  check("f $_.a $_.b $_.c $_.d $_.e", "let _ = f r.a r.b r.c r.d r.e", [
    "f r.a r.b r.c r.d r.e",
  ])
}

///|
test "indented `...` on a line of its own" {
  assert_true(
    pattern_error(
      "module $M = struct\n  let $X = $E1\n  ...\n  let $Y = $E2\nend",
    ).contains("write `;;`"),
  )
  check(
    "module $M = struct\n  let $X = $E1\n  ;;\n  ...\n  let $Y = $E2\nend",
    "module A = struct let a = 1 let b = 2 let c = 3 end",
    ["module A = struct let a = 1 let b = 2 let c = 3 end"],
  )
  check("let $X =\n  f\n    1\n    ...\n    3", "let x = f 1 2 3", [
    "let x = f 1 2 3",
  ])
}

///|
test "a `;` after a single expression" {
  check(
    "if $C then work $X",
    "let _ = if c then begin work x; end\nlet _ = if c then (work y;)\nlet _ = if c then work z",
    ["if c then begin work x; end", "if c then (work y;)", "if c then work z"],
  )
  check("if c then (work $X;)", "let _ = if c then work x", ["if c then work x"])
  check(
    "for $I = $A to $B do work $I done",
    "let r n = for i = 0 to n do work i; done",
    ["for i = 0 to n do work i; done"],
  )
  check("f (work 1)", "let _ = f (work 1;)", ["f (work 1;)"])
  check("work $X", "let _ = (work x;)\nlet f () = work y;", ["work x", "work y"])
  check("a (); b ()", "let _ = (a (); b ();)", ["a (); b ()"])
}

///|
test "metavariables and `...` right after a name or a number" {
  for
    pattern in [
      "open M$X", "open A$X", "f M...", "val f : 'M$X -> unit", "let x = 0...10",
      "let x = 0$X", "f $X...", "f $X$Y",
    ] {
    assert_true(pattern_error(pattern).contains("inside a token"))
  }
}

///|
test "code with a type" {
  // `(e : t)` is `e`, wherever the pattern has code there.
  check("ignore (f $X)", "let _ = ignore (f x : int); ignore (f x)", [
    "ignore (f x : int)", "ignore (f x)",
  ])
  check("ignore ($F ...)", "let _ = ignore (g 1 2 : int); ignore (x : int)", [
    "ignore (g 1 2 : int)",
  ])
  check("f \"...\"", "let _ = f (\"a\" : string)", ["f (\"a\" : string)"])
  check("f a", "let _ = f ((a : t) : u); (f : t -> u) a", [
    "f ((a : t) : u)", "(f : t -> u) a",
  ])
  check("let x = f $X", "let x = (f 1 : int)", ["let x = (f 1 : int)"])
  // One match, not one for each reading.
  check("f $X", "let _ = (f x : int)", ["f x"])
  check("\"...\"", "let s = (\"a\" : string)", ["\"a\""])
  check("\"$S\"", "let s = (\"a\" : string)", ["\"a\""])
  check("ignore $X", "let _ = ignore (f x : int)", ["ignore (f x : int)"])
  // A pattern with a type needs one in the code.
  check("(f $X : int)", "let _ = (f 1 : int), (f 2 : t), f 3", ["(f 1 : int)"])
  check("ignore (f $X)", "let _ = ignore (f x :> t)", ["ignore (f x :> t)"])
}

///|
test "a type in a labelled argument" {
  for pattern in ["f ~x", "f ~x:x", "f ~$X"] {
    assert_eq(matches(pattern, "let _ = f ~x:(x : int)").length(), 1)
    assert_eq(matches(pattern, "let _ = f ~x:(y : int)").length(), 0)
  }
}

///|
test "deeply nested types" {
  let depth = 20000
  let code = "let _ = f \{"(".repeat(depth)}1\{" : t)".repeat(depth)}"
  assert_eq(matches("f 1", code).length(), 1)
}

///|
test "a metavariable for code with a type has all of it" {
  let tree = parse("let _ = g (f x : int)")
  let report = @lint.check_file(tree, [rule("g $X")])
  let capture = report.findings[0].captures[0]
  assert_eq(tree.source.text(capture.start, capture.end), "(f x : int)")
}

///|
test "OxCaml keywords as names" {
  for word in ["borrow_", "exclave_", "global_", "kind_", "local_", "stack_"] {
    let code = "let f \{word} = g \{word}\nlet h ~\{word} = r.\{word}\n"
    @debug.assert_eq(parse(code).errors, [])
    check("g $X", code, ["g \{word}"])
    check("g \{word}", code, ["g \{word}"])
    check("$X.\{word}", code, ["r.\{word}"])
  }
  // The code is reported as it is written, and names that only contain such a
  // word stay the same.
  check(
    "$X = $X",
    "let f kind_ kindx = kind_ = kindx, kind_ = kind_, my_kind_ = my_kind_",
    ["kind_ = kind_", "my_kind_ = my_kind_"],
  )
  check("g \"...\"", "let f kind_ = g \"kind_\", g {kind_|a|kind_}", [
    "g \"kind_\"", "g {kind_|a|kind_}",
  ])
  // The end of a quoted string stays where it is.
  let code = "let f kind_ = {kindx|a|kind_} ;; let b = g 1 ;; let s = {kindx|b|kindx}"
  @debug.assert_eq(parse(code).errors, [])
  check("g $X", code, [])
  // Other errors stay.
  let tree = parse("let f kind_ = g kind_\nlet = = 1\n")
  assert_eq(tree.errors.length(), 1)
}

///|
test "OxCaml keywords as keywords" {
  let code = "let f x = let local_ y = g x in exclave_ (g y)"
  @debug.assert_eq(parse(code).errors, [])
  check("g $X", code, ["g x", "g y"])
  check("exclave_ $X", code, ["exclave_ (g y)"])
}
