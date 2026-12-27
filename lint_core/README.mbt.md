# treesitter-lint-core

The language-agnostic engine and YAML rule loader for
[treesitter-lint](../lint), built on the MoonBit port of
[Tree-sitter](https://github.com/moonbit-community/treesitter).

This module has **no grammar dependencies**: supply any `Language` adapter (from
`moonbit-community/treesitter-lint/<lang>` or your own) to parse code, compile
Semgrep rules, and run syntactic (`mode: search`) or intraprocedural taint
(`mode: taint`) checks.

## Packages

- `moonbit-community/treesitter-lint-core` — normalized `SyntaxTree`, pattern
  matcher, `Rule`/`Formula`/`TaintSpec` evaluation, `metavariable-comparison`,
  `fix-regex`, import/alias resolution, scoped constant propagation, CFG/taint
  solver, autofix, and `nosemgrep` suppression.
- `moonbit-community/treesitter-lint-core/rules` — Semgrep YAML rule loader
  (`load` from YAML text).
