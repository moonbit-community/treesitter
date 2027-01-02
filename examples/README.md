# Examples

Pure-MoonBit Tree-sitter examples — no Node, no C compiler, and no intermediate
JSON files on disk.

| Example | Workflow | Best for | Run |
| --- | --- | --- | --- |
| [arith_inline.mbtx](arith_inline.mbtx) | **Inline (unstaged)**: define grammar, generate tables in memory via `@lazy.Lazy`, parse & evaluate in one file | Small DSLs, configs, scripts, prototypes (< ~100 LR states) | `moonx examples/arith_inline.mbtx` |
| [gen_arith.mbtx](gen_arith.mbtx) → [arith/](arith) | **Staged (pre-generated)**: generate compact tables once into a `.mbt` file; runtime depends only on `moonbit-community/treesitter` | Full languages, fast cold start, minimal Wasm/native bundle | `moonx examples/gen_arith.mbtx` then `cd examples/arith && moon run .` |
| [arithmetic/](arithmetic), [json/](json), [quoted/](quoted) | **Tree-sitter CLI**: `grammar.mbtx` + `tree-sitter.json` + corpus tests, queries, and MoonBit external scanner (`quoted/src/scanner.mbtx`) | Standard Tree-sitter grammar repos compatible with `treesitter` CLI | `treesitter generate grammar.mbtx && treesitter test` |

## 1. Inline: generate & parse in one file

[arith_inline.mbtx](arith_inline.mbtx) defines an arithmetic grammar with
`@grammar.Grammar`, compiles its LR tables lazily on first use, and parses +
evaluates expressions directly with zero-copy `parse_string` / `string_text`:

```sh
moonx examples/arith_inline.mbtx
```

## 2. Staged: pre-generate compact tables

[gen_arith.mbtx](gen_arith.mbtx) compiles the same grammar and writes compact
base64 tables to [arith/arith_tables.mbt](arith/arith_tables.mbt). The
standalone [arith/](arith) module depends only on
`moonbit-community/treesitter@0.5.0` (no generator dependency at runtime):

```sh
moonx examples/gen_arith.mbtx
cd examples/arith
moon run .
moon test
```

## 3. Tree-sitter CLI grammars

Each directory is a standard Tree-sitter grammar layout authored in `.mbtx`:

- [arithmetic/](arithmetic) — minimal `grammar.mbtx` with `test/corpus`.
- [json/](json) — JSON `grammar.mbtx` with `highlights.scm`, `tags.scm`, and `sample.json`.
- [quoted/](quoted) — external tokens handled by a pure-MoonBit scanner in [quoted/src/scanner.mbtx](quoted/src/scanner.mbtx).

```sh
cd examples/quoted
treesitter generate grammar.mbtx
treesitter test
treesitter parse sample.quoted
```
