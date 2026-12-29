# treesitter-lint

A linter that finds code by its syntax, with rules in the format of
[Semgrep](https://semgrep.dev). It runs on the MoonBit port of
[Tree-sitter](https://github.com/moonbit-community/treesitter) and supports 28
languages: OCaml, MoonBit, Python, JavaScript, TypeScript, Ruby, PHP, Lua, Go,
Rust, C, C++, Java, C#, Zig, Scala, Haskell, Julia, Bash, Verilog, HTML, CSS,
JSON, YAML, TOML, Make, Markdown, and ERB/EJS (`embedded_template`). The
examples below are in OCaml; [MoonBit](#moonbit) has a section of its own.

Syntactic `mode: search` works across all 28 languages (no type checking, no
typed metavariables, and no cross-file name resolution). Intraprocedural
`mode: taint` is supported for MoonBit (`pattern-sources`, `pattern-sinks`,
`pattern-sanitizers`, `pattern-propagators`, `exact`, `by-side-effect`,
`label`, and `requires`), tracking flow across `let`/`mut` reassignments,
`guard` early exits, `..` cascades, `match`/struct destructuring, loops,
`try`/`catch`/`noraise`, and `defer`.

Try it in the browser: <https://moonbit-community.github.io/treesitter/>.
`moon run tools/lint/demo.mbtx -- DIRECTORY` builds that page from [demo](demo), and every push
to `main` publishes it. Its colors are from
[codemirror.mbt](https://github.com/bobzhang/codemirror.mbt).

## Command line

```sh
moon build --target native --release lint/cmd/treesitter-lint
```

The [sgrep](../sgrep) package is the same program, for `moonx` and
`moon run --release --target wasm sgrep -- scan ...`. On WebAssembly it takes
about 2.6 times as long as one process does natively.

```sh
treesitter-lint scan --config rules/ src/          # rule files, or directories of them
treesitter-lint scan -l ocaml -e 'List.length $X = 0' src/
treesitter-lint scan -l moonbit -e '$X.length() == 0' src/
treesitter-lint scan --config rules/ --json --output report.json src/
treesitter-lint scan --config rules/ --exclude '*_test.ml' --exclude /bench .
treesitter-lint scan --config rules/ --autofix src/
treesitter-lint test rules/                        # rules against annotated files
```

| Status | `scan` | `test` |
| --- | --- | --- |
| 0 | no findings | every rule passed, or has no test |
| 1 | findings | a rule failed |
| 2 | the result is incomplete: bad command line, invalid rule, unreadable file, or a rule that took too many steps | invalid rule or unreadable file |

A file with syntax errors is checked except around the errors, with a warning;
`--strict` turns this into status 2. In directories, only files in a language
that has a rule are checked, and hidden directories, `_build`, `_opam` and
`node_modules` are left out, as is what ignore files list (see
[below](#which-files-are-checked)). Files over `--max-target-bytes` (1,000,000)
are skipped and listed, as are files given by name in a language without rules.

`--autofix` applies fixes that do not overlap; run it again for nested ones.
Code next to a syntax error is never rewritten.

Several files are checked at a time, each in a process of its own: as many as
there are processors, or fewer when there are few files. `--jobs` (`-j`) sets
the number; `--jobs 1` uses one process only. The results and their order are
always the same. There is one process with `--autofix`, unless `--dryrun` is
given.

The JSON has the layout of Semgrep's: `results` (with `check_id`, `path`,
`start`, `end` and `extra`), `errors` and `paths`, plus `skipped_rules`, the
ids of rules for other languages. Code longer than 2,000 bytes is cut in
`extra.lines` and `abstract_content`; the offsets are always complete. Lines
and columns count from 1, columns in Unicode code points; `offset` is in bytes.

### Which files are checked

In the directories to scan, these leave out files and directories:

- `.gitignore` files, unless `--no-git-ignore` is given, and `.semgrepignore`
  files. Both have the syntax of `.gitignore`, with `!` to take something back.
  They apply to the directory they are in, a `.semgrepignore` after the
  `.gitignore` next to it. `:include FILE` in a `.semgrepignore` adds the
  patterns of another file.
- `--exclude PATTERN`, any number of times, whatever the ignore files say.

The root of the project is the closest directory with a `.git`, or without one
the directory to scan (for a file, the directory it is in). Each path given has
one root: a repository inside it, such as a submodule, does not start another.
The ignore files from there down to the directory to
scan count too, and a directory to scan can be ignored itself. A file given by
name is checked even when an ignore file lists it, but not when `--exclude` does.

The patterns of `--exclude` and of the `paths` of rules are relative to the
root of the project. `*.ml` and `foo/bar` match in any directory, `/foo/bar`
only at the root, and a directory stands for everything in it.

## Rules

```yaml
rules:
  - id: append-singleton
    message: Use `::` instead of `@` with one element
    severity: INFO
    languages: [ocaml]
    pattern: "[$X] @ $L"
    fix: "$X :: $L"
```

`id`, `message`, `severity` and `languages` are required on every rule, along
with either a search formula (`pattern`, `patterns`, `pattern-either`, or
`pattern-regex`, with optional `mode: search` and `fix`) or `mode: taint`
(with `pattern-sources` and `pattern-sinks`, plus optional
`pattern-sanitizers` and `pattern-propagators`; currently supported for
MoonBit). `metadata` and `paths` are optional on both modes.

`paths` limits a rule to some files, with [patterns](#which-files-are-checked)
under `include`, `exclude` or both; `exclude` wins. `treesitter-lint test` runs
rules whatever their `paths`.

```yaml
    paths:
      include: [/src]
      exclude: ["/src/ppx/**", "*_gen.ml"]
```

| Operator | Meaning |
| --- | --- |
| `pattern` | code that matches the pattern (supports `<... P ...>` deep sub-expression matching) |
| `pattern-either` | one of several operators |
| `pattern-regex` | regular expression matching file text (multiline mode) |
| `patterns` | all of several operators, with equal metavariables; the smaller range is kept |
| `pattern-inside` | under `patterns` or `pattern-either`: the code is inside a match |
| `pattern-not` | under `patterns`: removes code that also matches this |
| `pattern-not-inside` | under `patterns`: removes code inside a match |
| `pattern-not-regex` | under `patterns`: removes matches whose text matches the regular expression |
| `metavariable-regex` | under `patterns`: the code of a metavariable matches, from its start |
| `metavariable-comparison` | under `patterns`: evaluates numeric, string, boolean, list, or `re.match`/`re.search` comparisons over metavariables (with optional `base` and `strip`, and constant propagation) |
| `metavariable-pattern` | under `patterns`: matches a formula against a metavariable's code, optionally in another `language` (or `language: generic` for regex-only) |
| `focus-metavariable` | under `patterns`: narrows the finding to one metavariable, a union list `[$X, $Y]`, or the intersection of multiple `focus-metavariable` entries |
| `fix-regex` | on a rule: regex replacement (`regex`, `replacement`, optional `count`) with numbered capture backreferences `\1` / `\g<1>` |

Any other key is an error with its line and column, and so are invalid
patterns and regular expressions: a rule is never run without one of its
conditions. The other rules of the file still run. Rules for other languages
only are not looked into. In particular `metavariable-type` and `options` are
not supported, and `mode: taint` is rejected on languages without a flow
adapter (currently only MoonBit supports `mode: taint`).

The matcher also performs intraprocedural import/alias resolution (e.g.
`import subprocess as sp`, `from os.path import join as j`,
`import { exec as run } from "child_process"`, `import h "crypto/md5"`,
`use std::mem::transmute as t`, `module H = Hashtbl`, `open Hashtbl`,
`import javax.crypto.Cipher`) and scoped single-assignment constant propagation.

A ` nosemgrep` (or ` nosem`) comment on the line where the code starts, or alone
on the line before, suppresses findings. `nosemgrep: id-1, id-2` does so for
these rules only.

## Patterns

A pattern is code. Layout, comments and parentheses do not matter, and

| Pattern | Matches |
| --- | --- |
| `$X` | an expression, pattern, type, name, ...; the same code everywhere in the rule |
| `$_` | the same, without having to be equal |
| `$X.f` | the field of a record, or a member of the module `$X` |
| `...` | any number of arguments, elements, statements, ... |
| `$...ARGS` | the same, recorded |
| `"..."` | any string |
| `"=~/regex/"` | a string whose content matches, anywhere in it; flags `i` and `m` |
| `"$X"` | a string, recording its content |

### Arguments

| Pattern | Matches | Does not match |
| --- | --- | --- |
| `f $X` | `f a`, `f ?opt a` | `f a b`, `f ~l:1 a`, `f` |
| `f ... $X` | `f a`, `f a b`, `f ~l:1 a` | |
| `f ~l:$V $X` | `f ~l:1 a`, `f a ~l:1` | `f a` |

The positional arguments have to be as many as in the pattern: neither partial
application nor extra arguments match, unless the pattern has `...`. Labelled
arguments match by name in any order, `~l` and `?l` being different. One that is missing from the pattern
prevents a match, but an optional one (`?opt`) does not. `$X` never stands for a
labelled argument. `a |> f` and `f @@ a` are not `f a`. `C $X` does not match
`C (a, b)`, which has two arguments.

### What a pattern can leave out

- `if a then b` matches with an `else` too.
- The cases of `match`, `try` and `function` match in any order, and there can
  be more of them.
- `let x = e` matches `let rec`, and with a type annotation or attributes.
  Attributes of other definitions do not matter either, unless the pattern has
  some.
- `(e : t)` and `(e :> t)` match what `e` does, so `ignore ($F ...)` matches
  `ignore (f x : int)`. A metavariable stands for all of `(e : t)`, and a
  pattern that has a type matches only code with one.
- Numbers are compared by value (`0x10` is `16`), but not across types (`16L`).
- `a; b` matches anywhere in a longer sequence.
- `let $X = $E in`, `if $C`, `try $E` and `| $P -> $E` are accepted although
  they are not complete.

### Limits

Matching `...` can take many steps. A rule that takes more than `--max-steps`
(20,000,000) on a file is abandoned there and reported as an error. A
pattern can have 1,000 syntax nodes, and four metavariables before a `.`.

## MoonBit

A rule for MoonBit has `languages: [moonbit]` (or `mbt`). What is said above
holds, with the syntax of MoonBit:

```yaml
rules:
  - id: length-compared-with-zero
    message: Use `is_empty`
    severity: INFO
    languages: [moonbit]
    pattern: $X.length() == 0
    fix: $X.is_empty()
  - id: ignored-error
    message: This handler hides every error
    severity: ERROR
    languages: [moonbit]
    pattern: "$E catch { _ => () }"
```

A pattern is read as statements in a block, or else as definitions. So
`let $X = $E` and `fn $F(...) { ... }` match both local and top-level ones.

| Pattern | Matches |
| --- | --- |
| `f($X)`, `$X.f(...)`, `$T::f(...)` | calls of a function, of a method with a dot, and of `T::f` |
| `$X.$F(...)`, `@$P.f(...)` | any method, any package; `$F` and `$P` are the names without `.` and `@` |
| `f(l=$V, ...)` | `f(a, l=1)` and `f(l~)`, which is `f(l=l)` |
| `match $X { A => $Y; ... }` | a `match` with this case, anywhere in it, and maybe others |
| `struct $S { ...; $F : Int; ... }` | a structure with such a field |
| `"..."`, `"$X"` | `"..."` and lines of `#\|`, but not `b"..."`, `re"..."` or strings with `\{...}` |

- What a pattern does not have is ignored: visibility, attributes, `async`, type
  parameters, result and error types, `mut` of `let`, `derive`, `else`,
  `noraise`, `nobreak`, the names of tests and loop labels. `fn $F(...) -> $T`,
  without a body, matches definitions and the declarations of `.mbti` files.
- `if $C`, `while $C`, `for $X in $Y`, `match $X`, `fn $F(...)`, `struct $S` and
  `Some($P) => $E` are accepted although they are not complete. `$P => $E` and
  `_ => $E` are functions, not cases.
- `fn $F(...) { ... }` does not match `impl T for S with f(...) { ... }`; that is
  `impl $T for $S with $F(...) { ... }`.
- `f(a, b)`, `a |> f(b)`, `a.f(b)` and `T::f(a, b)` are different code, and so
  are `x => x` and `fn(x) { x }`.
- `Some($X)` is an expression. It matches `Some(x)` in a `match` only within a
  pattern that has the `match`, or as `Some($X) => ...`.
- `...` in the code, for what is still to be written, only matches `$X`.
- There cannot be metavariables in `\{...}` in a string.
- In a case, `$C($X)` is a constructor with an argument. For the patterns of bytes
  write the name, as in `[u16le($X), ..]`.
- `var x = 1` and `let mut x = 1` are different code. An attribute of a constructor
  without arguments is not ignored: `enum $E { A }` does not match
  `enum E { #deprecated A }`.

## Differences from Semgrep

- `open M`, module aliases and `M.(...)` are not resolved: `open Printf` hides
  `sprintf` from the pattern `Printf.sprintf`.
- Names being defined do not match: the pattern `open_in` does not match
  `let open_in = ...`.
- Constants and constructors also match in patterns of the code (`| [] ->`).
- `let x = e in x` is found where Semgrep does not see it. As in
  Semgrep, `rec` is ignored, so this includes `let rec f ... in f`.
- After a nested `let ... in`, what follows belongs to its body: `a; ...; b` does
  not match across it.
- The arguments `$...ARGS` stands for have to be next to each other:
  `f ~x:$X $...ARGS` does not match `f a ~x:1 b`, but `f ~x:$X ...` does.
- `...` alone on a line needs `;;` before it when it stands for definitions: a new
  line does not end an expression.
- `try $E` reports the whole `try`, with its cases.
- Function parameters match as they are written: `~x` is not `~(x : int)`.
- Code in optional parameter defaults, `else begin ... end` and some other
  places is searched, where Semgrep 1.136 misses it.
- Metavariables in the content of attributes and `{%ext|...|}` strings are an
  error.
- A metavariable right after `\#open` or `for%module` is taken for a module, as
  after `open` and `module`.
- Without a `.semgrepignore`, tests and vendored code are not left out: there is
  no default list. Files that Git tracks although a `.gitignore` lists them are
  left out.
- `borrow_`, `exclave_`, `global_`, `kind_`, `local_` and `stack_` are keywords of
  OxCaml. A file with syntax errors is read again with these words as names, and
  the reading with fewer errors is used.
- Columns are in code points, and a rule over its budget gives status 2.

## Testing rules

`treesitter-lint test` checks each `rules.yaml` against the files next to it with
the same name and the extension of a known language, such as `rules.ml` or
`rules.mbt`. `ruleid: some-rule` in a comment says that the rule reports the next
line, and `ok: some-rule` that it does not; what is reported without annotation is
a failure. `todoruleid` and `todook` mark known mistakes of a rule, which do
not count. A `ruleid` for a rule that is not in the file is an error.

`moon run tools/lint/semgrep_rules.mbtx` runs the OCaml rules of
[semgrep-rules](https://github.com/semgrep/semgrep-rules) against their own
tests. Their licence does not allow a copy in this repository, so the
script fetches them.

## Library

```mbt check
///|
test {
  let file = @rules.load(
    (
      #|rules:
      #|  - id: empty-list
      #|    message: Compare `$L` with `[]`
      #|    severity: WARNING
      #|    languages: [ocaml]
      #|    pattern: List.length $L = 0
      #|    fix: $L = []
    ),
    [@ocaml.ocaml],
  )
  assert_true(file.errors.is_empty())
  guard @ocaml.ocaml.grammar_for_path("a.ml") is Some(grammar) else {
    fail("no grammar")
  }
  let code = b"let empty l = List.length l = 0\n"
  guard @lint.SyntaxTree::parse(@ocaml.ocaml, grammar, code) is Some(tree) else {
    fail("not parsed")
  }
  let report = @lint.check_file(tree, file.rules)
  inspect(report.findings[0].message, content="Compare `l` with `[]`")
  let (fixed, _) = @lint.apply_fixes(tree.source, report.findings)
  assert_eq(fixed, b"let empty l = l = []\n")
}
```

The language-agnostic engine and YAML rule loader live in the separate
`treesitter-lint-core` module (`treesitter-lint-core` and
`treesitter-lint-core/rules`, with zero grammar dependencies). This module
(`treesitter-lint`) provides one package per language (`treesitter-lint/ocaml`,
`treesitter-lint/moonbit`, `treesitter-lint/python`, `treesitter-lint/rust`,
...), the shared `languages` registry at the root package, and
`treesitter-lint/cli`. Only `treesitter-lint/cli` is limited to native and
`wasm`. A language is a value of `@lint.Language`: its grammars, and which nodes
are calls, sequences, strings and so on.

## License

MIT
