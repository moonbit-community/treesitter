# treesitter-cli

The `tree-sitter` CLI, parser generator (`generate`), grammar loader (`loader`),
configuration (`config`), and upstream test harness for
[moonbit-community/treesitter](https://github.com/moonbit-community/treesitter).

## Install

```sh
moon install moonbit-community/treesitter-cli/cmd/treesitter@0.1.1
```

Or build from this repository:

```sh
moon build --target native --release treesitter_cli/cmd/treesitter
_build/native/release/build/moonbit-community/treesitter-cli/cmd/treesitter/treesitter.exe --help
```

## Generating a parser in MoonBit

```mbt check
///|
test "generate a grammar, parse and query" {
  let grammar = @grammar.Grammar("words", [
    ("document", Repeat(Symbol("word"))),
    ("word", @grammar.pattern("[a-z]+")),
  ])
  let generated = @generate.generate_from_grammar_json(
    ToJson::to_json(grammar).stringify(),
  )
  let language = @treesitter.Language::Language(generated.language)
  let parser = @treesitter.Parser()
  parser.set_language(language)
  let source = @utf8.encode("hello moonbit")
  guard parser.parse(source) is Some(tree) else { fail("parse failed") }
  inspect(tree.root_node().to_sexp(), content="(document (word) (word))")
}
```

## Packages

- `moonbit-community/treesitter-cli/generate` — Tree-sitter parser generator (`crates/generate`)
- `moonbit-community/treesitter-cli/cli` — CLI implementation (`crates/cli`)
- `moonbit-community/treesitter-cli/cmd/treesitter` — native `treesitter` executable
- `moonbit-community/treesitter-cli/loader` — grammar discovery and `.mbtx` grammar/scanner loader
- `moonbit-community/treesitter-cli/config` — `tree-sitter` configuration (`crates/config`)
- `moonbit-community/treesitter-cli/query_testing` — highlight and tag assertion testing

Grammars with external scanners use a MoonBit `src/scanner.mbtx` (compiled into
a cached driver on demand), or a caller-supplied scanner registry passed to
`@cli.cli_main(..., scanners~)` / `Loader::set_scanners` (as used by the
repository's `oracle/cmd/treesitter` differential harness).

## License

MIT, preserving Tree-sitter and third-party attributions in [LICENSE](LICENSE),
[NOTICE](NOTICE), and [licenses/UNICODE.txt](licenses/UNICODE.txt).
