# `.mbtx` Grammar Demos (`arith`)

Two ways to author and run a Tree-sitter grammar in pure MoonBit — no Node,
no C compiler, and no intermediate JSON files on disk.

## 1. Inline / Unstaged (`arith_inline.mbtx`)

Best for small DSLs, config grammars, prototypes, and scripts (< ~100 LR
states, ~15 ms to generate once and cache in memory):

- `arith_inline.mbtx` — a single self-contained file that defines the `arith`
  grammar, compiles its tables lazily in memory via `@lazy.Lazy`, and parses +
  evaluates expressions directly with `parse_string` / `string_text`.

```sh
moonx demo/arith_inline.mbtx
```

## 2. Staged (`gen_arith.mbtx` → `arith/`)

Best for full languages, fast cold starts, and minimal runtime/Wasm bundle size
(no generator dependency at runtime):

- `gen_arith.mbtx` — standalone `.mbtx` generator script that compiles the
  `arith` grammar and writes `arith/arith_tables.mbt`.
- `arith/` — minimal runnable MoonBit project that depends **only** on
  `moonbit-community/treesitter@0.4.0` and loads the pre-generated compact
  tables.

```sh
# 1. Regenerate arith/arith_tables.mbt in one step
moonx demo/gen_arith.mbtx

# 2. Run and test the generated parser
cd demo/arith
moon run .
moon test
```
