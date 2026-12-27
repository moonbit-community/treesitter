///|
/// The code that `pattern` matches in `code`, in order.
fn matches(pattern : String, code : String) -> Array[String] raise {
  let tree = parse(code)
  assert_eq(tree.errors.length(), 0)
  let report = @lint.check_file(tree, [rule(pattern)])
  assert_eq(report.abandoned.length(), 0)
  report.findings.map(f => tree.source.text(f.start, f.end))
}

///|
fn parse(code : String) -> @lint.SyntaxTree {
  let grammar = @haskell.haskell.grammar_for_path("A.hs").unwrap()
  @lint.SyntaxTree::parse(@haskell.haskell, grammar, @utf8.encode(code)).unwrap()
}

///|
fn rule(pattern : String, fix? : String) -> @lint.Rule raise {
  {
    id: "test",
    message: "",
    severity: Error,
    language: @haskell.haskell,
    body: Search(Pattern(@lint.Pattern::compile(@haskell.haskell, pattern))),
    fix,
    fix_regex: None,
    metadata: Json::null(),
    paths: @lint.PathFilter::all(),
  }
}

///|
#callsite(autofill(loc))
fn check_file(
  pattern : String,
  code : String,
  expected : Array[String],
  loc~ : SourceLoc,
) -> Unit raise {
  @debug.assert_eq(matches(pattern, code), expected, loc~)
}

///|
#callsite(autofill(loc))
fn check(
  pattern : String,
  code : String,
  expected : Array[String],
  loc~ : SourceLoc,
) -> Unit raise {
  @debug.assert_eq(matches(pattern, "body = \{code}"), expected, loc~)
}

///|
fn fixed(pattern : String, fix : String, code : String) -> String raise {
  let tree = parse(code)
  let report = @lint.check_file(tree, [rule(pattern, fix~)])
  @utf8.decode_lossy(@lint.apply_fixes(tree.source, report.findings).0)
}

///|
fn pattern_error(pattern : String) -> (String, Int32) {
  try @lint.Pattern::compile(@haskell.haskell, pattern) catch {
    PatternError(message~, offset~) => (message, offset)
  } noraise {
    _ => ("no error", -1)
  }
}

///|
test "language metadata" {
  assert_true(@haskell.haskell.is_named("haskell"))
  assert_true(@haskell.haskell.is_named("hs"))
  assert_false(@haskell.haskell.is_named("ocaml"))
  assert_true(@haskell.haskell.grammar_for_path("Main.hs") is Some(_))
  assert_true(@haskell.haskell.grammar_for_path("Main.ml") is None)
}

///|
test "metavariables and expressions" {
  check("$X == $X", "(a == a, a == b)", ["a == a"])
  // Layout, comments and parentheses do not matter.
  check("$X == $X", "f 1 == (f {- c -} 1)", ["f 1 == (f {- c -} 1)"])
  check("$_ == $_", "a == b", ["a == b"])
  check("f $X $X", "(f 1 1, f 1 2, f (g a) (g a))", ["f 1 1", "f (g a) (g a)"])
  check("$F 1", "(g 1, M.h 1, C 1, j 2)", ["g 1", "M.h 1", "C 1"])
  check("$M.map $F $XS", "(M.map f xs, map f xs)", ["M.map f xs"])
  check("Data.List.$F $G $XS", "(Data.List.map f xs, map f xs)", [
    "Data.List.map f xs",
  ])
  check("map $F (map $G $XS)", "map f (map g xs)", ["map f (map g xs)"])
}

///|
test "literals" {
  check("p \"a\"", "(p \"a\", p \"b\")", ["p \"a\""])
  check("p \"...\"", "(p \"a\", p \"\", p x)", ["p \"a\"", "p \"\""])
  check("p \"=~/^ab+$/\"", "(p \"abb\", p \"xabb\")", ["p \"abb\""])
  check("p \"$S\" \"$S\"", "(p \"a\" \"a\", p \"a\" \"b\")", ["p \"a\" \"a\""])
  // Numbers match by value.
  check("p 10", "(p 10, p 0xA, p 11)", ["p 10", "p 0xA"])
  check("p 1.5", "(p 1.5, p 1.6)", ["p 1.5"])
  check("p '$' '\\'' $X", "(p '$' '\\'' 1, p 'a' '\\'' 1)", ["p '$' '\\'' 1"])
  // Operator `-->` is not a comment `--`.
  check("$X --> $Y", "(a --> b, a + b)", ["a --> b"])
}

///|
test "lists, tuples and ellipses" {
  check("[...]", "([], [1], [1, 2, 3])", ["[]", "[1]", "[1, 2, 3]"])
  check("[1, ...]", "([], [1], [1, 2, 3], [2, 3])", ["[1]", "[1, 2, 3]"])
  check("[..., 3]", "([1, 2, 3], [1, 2])", ["[1, 2, 3]"])
  check("[..., $X, ...]", "([], [1, 2])", ["[1, 2]"])
  check("[$...XS, 3]", "([1, 2, 3], [3])", ["[1, 2, 3]", "[3]"])
  check("(..., 2)", "((1, 2), (0, 1, 2), (1, 3))", ["(1, 2)", "(0, 1, 2)"])
}

///|
test "conditionals, lambdas and case" {
  check(
    "if $C then True else False",
    "(if a then True else False, if a then 1 else 0)",
    ["if a then True else False"],
  )
  check("if $C", "(if a then b else c)", ["if a then b else c"])
  check("\\$X -> $X", "(\\x -> x, \\x -> y)", ["\\x -> x"])
  // Case alternatives match in any order.
  let c = "case x of { Just v -> v; Nothing -> 0 }"
  check("case $X of { Nothing -> 0 }", c, [c])
  check("case $X of { Just $V -> $V }", c, [c])
  check("Just $V -> $V", c, ["Just v -> v"])
}

///|
test "definitions and imports" {
  let code =
    #|import qualified Data.Map as M
    #|import Data.List (nub)
    #|
    #|data Color = Red | Blue deriving (Eq, Show)
    #|
    #|newtype UserId = UserId Int deriving (Eq)
    #|
    #|add :: Int -> Int -> Int
    #|add x y = x + y
    #|  where z = 0
    #|
    #|val = 42
    #|  where k = 1
  check_file("import Data.Map", code, ["import qualified Data.Map as M"])
  check_file("import $M", code, [
    "import qualified Data.Map as M", "import Data.List (nub)",
  ])
  check_file("add $X $Y = $X + $Y", code, ["add x y = x + y\n  where z = 0"])
  check_file("val = 42", code, ["val = 42\n  where k = 1"])
  check_file("data Color = Red | Blue", code, [
    "data Color = Red | Blue deriving (Eq, Show)",
  ])
  check_file("newtype UserId = UserId Int", code, [
    "newtype UserId = UserId Int deriving (Eq)",
  ])
}

///|
test "do notation" {
  let code =
    #|main = do
    #|  line <- getLine
    #|  log line
    #|  putStrLn line
  check_file("putStrLn $X", code, ["putStrLn line"])
  check_file("log $X", code, ["log line"])
}

///|
test "autofix" {
  assert_eq(
    fixed("length $X == 0", "null $X", "f xs = length xs == 0"),
    "f xs = null xs",
  )
  assert_eq(
    fixed("if $C then True else False", "$C", "f c = if c then True else False"),
    "f c = c",
  )
  assert_eq(fixed("[$...XS, 0]", "[$...XS]", "v = [1, 2, 0]"), "v = [1, 2]")
}

///|
test "semgrep-inspired rules" {
  let yaml =
    #|rules:
    #|  - id: length-equals-zero
    #|    message: Use `null` instead of comparing `length` with 0
    #|    severity: INFO
    #|    languages: [haskell]
    #|    pattern-either:
    #|      - pattern: length $X == 0
    #|      - pattern: 0 == length $X
    #|    fix: null $X
    #|  - id: redundant-boolean-if
    #|    message: Conditional returning `True` and `False` can be simplified
    #|    severity: INFO
    #|    languages: [haskell]
    #|    pattern: if $C then True else False
    #|    fix: $C
    #|  - id: unsafe-perform-io
    #|    message: Avoid `unsafePerformIO` as it breaks referential transparency
    #|    severity: ERROR
    #|    languages: [haskell]
    #|    pattern: unsafePerformIO $X
    #|  - id: partial-head
    #|    message: "`head` is partial and throws on empty lists; pattern match instead"
    #|    severity: WARNING
    #|    languages: [haskell]
    #|    pattern: head $X
    #|  - id: self-equality
    #|    message: Comparing an expression with itself is redundant
    #|    severity: WARNING
    #|    languages: [haskell]
    #|    pattern: $X == $X
  let code =
    #|module Demo where
    #|
    #|import System.IO.Unsafe (unsafePerformIO)
    #|
    #|isEmptyBad :: [a] -> Bool
    #|-- ruleid: length-equals-zero
    #|isEmptyBad xs = length xs == 0
    #|
    #|isEmptyGood :: [a] -> Bool
    #|-- ok: length-equals-zero
    #|isEmptyGood xs = null xs
    #|
    #|simplifyBad :: Bool -> Bool
    #|-- ruleid: redundant-boolean-if
    #|simplifyBad c = if c then True else False
    #|
    #|simplifyGood :: Bool -> Int
    #|-- ok: redundant-boolean-if
    #|simplifyGood c = if c then 1 else 0
    #|
    #|unsafeValue :: Int
    #|-- ruleid: unsafe-perform-io
    #|unsafeValue = unsafePerformIO (pure 42)
    #|
    #|firstBad :: [a] -> a
    #|-- ruleid: partial-head
    #|firstBad xs = head xs
    #|
    #|firstGood :: [a] -> Maybe a
    #|-- ok: partial-head
    #|firstGood [] = Nothing
    #|firstGood (x:_) = Just x
    #|
    #|sameCheck :: Eq a => a -> a -> Bool
    #|sameCheck a b =
    #|  -- ruleid: self-equality
    #|  (a == a)
    #|    -- ok: self-equality
    #|    && (a == b)
  let file = @rules.load(yaml, [@haskell.haskell])
  @debug.assert_eq(file.errors, [])
  assert_eq(file.rules.length(), 5)
  let tree = parse(code)
  assert_eq(tree.errors.length(), 0)
  let report = @lint.check_file(tree, file.rules)
  assert_eq(report.abandoned.length(), 0)
  let ann = @lint.annotations(tree.source)
  for r in file.rules {
    @debug.assert_eq(
      @lint.compare_annotations(r.id, ann, tree.source, report.findings).length(),
      0,
    )
  }
}

///|
test "invalid patterns" {
  assert_true(
    pattern_error("f ($X").0 is "the pattern is not valid haskell code",
  )
  assert_true(pattern_error("").0 is "the pattern is empty")
  assert_true(pattern_error("...").0 is "a pattern cannot be just an ellipsis")
  assert_true(
    pattern_error("f $x").0
    is "invalid metavariable: the name must match [A-Z_][A-Z_0-9]*",
  )
  assert_true(
    pattern_error("a$X").0 is "a metavariable or `...` is used inside a token",
  )
}
