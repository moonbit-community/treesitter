# Faithful port: conventions

This module is a structural port of Tree-sitter 0.28.0 (pinned at
`4a412a01a0147d0f50bf7e749572fa632d1ab203`). The differential oracle expects
the pinned upstream checkout at `.repos/ts-pinned` next to the repository's
git directory, with its CLI built at `target/release/tree-sitter` (cargo
1.97.1); `tools/oracle/oracle_setup.sh` sets it up.

Packages:

- `language`: `Language`, a field-for-field mirror of C `TSLanguage`.
  The generated C lex functions are represented by `LexProgram`, whose
  interpretation must equal the C that `render.rs` emits.
  `Language::to_compact`/`from_compact` (and their base64 forms) are the
  compact binary encoding embedded by the grammar modules.
- `generate`: port of `crates/generate`.
- `serde_json`: the subset of serde_json 1.0.154 / serde's derive
  semantics that `grammar.json` and `tree-sitter.json` reading need
  (streaming deserializer, error texts with positions, recursion limit,
  `IgnoredAny`, Rust `Debug` escaping and zmij float formatting).
- `runtime`: port of `lib/src` (parser, lexer, stack, subtree, tree, node,
  tree cursor, changed ranges).
- `query`: port of `lib/src/query.c`.
- `scanners`: ports of the C external scanners of the fixture, test and
  additional grammars, registered by grammar name in `registry.mbt`.
- `regex_syntax`: port of the subset of `regex-syntax 0.8.11` that the
  generator uses (AST parser, HIR translator, smart constructors, Unicode).
- `regex`: an `is_match` equivalent of `regex::bytes::Regex` (used for
  `#match?` predicates) over `regex_syntax`'s HIR. Differential oracle:
  tools/oracle/regex_corpus.py, tools/oracle/regex_harness, regex/probe and
  tools/oracle/regex_compare.py.
- `highlight`, `tags`: ports of `crates/highlight/src/highlight.rs`
  and `crates/tags/src/tags.rs` on top of `api` (the C APIs are not
  ported). `usize::MAX` is `Int::max_value()`, `Range<usize>` is an
  `(Int, Int)` pair and a cancellation flag is a `Ref[Int]`.
- `query_testing`: the CLI's assertion-based query testing
  (`query_testing.rs`, `test_highlight.rs`, `test_tags.rs`); grapheme
  columns use bstr's own grapheme DFA (`grapheme_dfa.mbt`).
  `query_testing/probe` prints highlight/tags/query-testing results in
  the format of a Rust harness over the pinned `tree-sitter-highlight` and
  `tree-sitter-tags` crates, for differential checks.
- `fixtures`: test helpers (upstream's `helpers/fixtures.rs`) for the
  test packages of the three packages above (native and WebAssembly).
- `cli` (+ `cli/commands`, `cli/support`, `cli/init`, `cli/glob` = glob
  0.3.4),
  `loader`, `config`, `cmd/treesitter`: port of
  `crates/cli`, `crates/loader` and `crates/config`. The command line is
  parsed by `moonbit-community/clap` (the subset of clap_builder 4.6.7 the CLI uses, with
  identical help, usage and error texts) and shell completions come from
  `moonbit-community/clap/complete` (clap_complete 4.6.11 + clap_complete_nushell 4.6.2).
  Differential oracle: `bash tools/oracle/diff_cli.sh [sections]` runs both
  CLIs on copies of the fixture and test grammars and compares stdout,
  stderr, exit codes and written files (report in `_build/cli_diff`).
  MoonBit-specific behaviour (documented in cli/main.mbt and
  loader/loader.mbt):
  - there are no compiled parser libraries: `generate` also writes the
    portable tables to `src/language.json`; the loader uses that file, or
    generates the tables from `src/grammar.json` and caches them as
    `<TREE_SITTER_LIBDIR or ~/.cache/tree-sitter/lib>/<name>.language.json`;
    `--lib-path` names such a language file;
  - `build` writes a MoonBit module (`pub fn language() -> @language.Language
    raise`) with the tables instead of a dynamic library (`--wasm` is
    rejected);
  - grammars may be `grammar.mbtx` MoonBit programs (run with `moon run`;
    used by `generate` when there is no `grammar.js`); `grammar.js` runs
    with node/bun/deno as upstream (QuickJS `--js-runtime native` is not
    available);
  - external scanners: C scanners of the fixture grammars use their ports in
    `scanners`; a grammar's `src/scanner.mbtx` (defining
    `pub fn scanner() -> @runtime.ExternalScanner`) is compiled into a cached
    driver binary (`~/.cache/tree-sitter/moonbit-drivers/`) and the command
    is re-run through it, because MoonBit cannot load code dynamically;
  - `playground` (needs a Wasm parser), Ctrl-C cancellation and dialoguer's
    terminal UI in `init` (replaced by line prompts) are not available;
    clap output is never colored.
- the root package: port of the Rust binding `lib/binding_rust/lib.rs`, the
  public API. Tests that need fixture languages live in the
  `tests` package (native and WebAssembly); expected outputs of the adapted tests come from
  tools/oracle/api_harness (the upstream binding).
- `grammars/<name>`: one module per grammar repository of
  `grammars/grammars.json` (members of the `moon.work` workspace), generated
  by `tools/grammars/update.sh` with this port's generator; their API
  mirrors each grammar's `bindings/rust/lib.rs`, and
  `tools/oracle/compare_modules.py` checks their tables against upstream's
  `parser.c`.

## Rules

1. **One MoonBit file per upstream file**, same base name
   (`build_tables/item.rs` → `generate/item.mbt`). Start each file with
   `// Port of tree-sitter crates/generate/src/<path>.`. Keep upstream's
   function names, structure and comments. Port upstream `#[cfg(test)]` tests
   into `<name>_test.mbt` (or `_wbtest.mbt` when private items are needed).
2. **Output must be identical**, including every numbering that leaks into
   tables (state ids, symbol order, `StrId` intern order). Port loops in the
   same order. Never iterate a MoonBit `Map` where upstream iterates a sorted
   or ordered structure unless the insertion order is provably the same.
   - `IndexMap`/`IndexSet` → MoonBit `Map` (insertion ordered). Watch
     `swap_remove` vs `shift_remove`: MoonBit `Map::remove` preserves order
     (= `shift_remove`); emulate `swap_remove` explicitly.
   - `BTreeMap`/`BTreeSet` → `@sorted_map`/`@sorted_set` or sorted arrays.
   - `HashMap`/`FxHashMap`/`HashSet` → `Map` only for lookups. If upstream
     iterates one in a way that can influence output, stop and report it.
   - Rust `sort`, `sort_by`, `sort_by_key` are **stable**. For a natural-order
     sort use core's `arr.mut_view().stable_sort()`; with a comparator or key
     use `stable_sort_by`/`stable_sort_by_key` (util.mbt). MoonBit's `Array::sort*` are unstable. Rust `sort_unstable*` with possible ties
     between distinguishable elements must be flagged in a comment and
     reported.
   - `Vec::dedup` → `dedup` (util.mbt); `Vec::swap_remove` → `swap_remove`.
3. Rust value types (`Copy` structs) become immutable MoonBit structs; update
   with `{ ..x, field: v }`. Beware aliasing when upstream clones a `Vec` or a
   struct containing one: call `.copy()`.
4. Errors: define a `suberror` per upstream error enum and implement `Show`
   so `to_string()` reproduces upstream's `Display` text **exactly**
   (`expected_error.txt` fixtures compare it).
5. Foundation files (`strpool`, `bitvec`, `symbols`, `rules`, `grammars`,
   `nfa`, `tables`, `dedup`, `util`, `interfaces`) are shared. Prefer adding
   methods in your own files; if a foundation change is unavoidable, keep it
   minimal and mention it in your report. Implement the `declare`d contracts
   in `interfaces.mbt` by moving the declaration into your file as a real
   definition with the same signature.
6. Validate with `moon check`, `moon test generate` (and your package),
   and the differential oracle: `sh tools/oracle/ref_generate.sh` writes
   upstream outputs for every test and fixture grammar to `_build/ref/<name>`.
   For intermediate structures, copy the upstream crate to a scratch
   directory and add debug prints there; never modify the pinned checkout.
7. Run `moon fmt` on your files before finishing. Commit with focused
   messages.
