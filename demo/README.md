# One-step `.mbtx` Grammar Demo (`arith`)

This demo shows how to author a Tree-sitter grammar in a single `.mbtx` script
using the `<|` trailing-application style and emit a standalone `.mbt` table
file directly — with no Node, no C compiler, and no intermediate JSON files on
disk.

## Files

- `gen_arith.mbtx` — standalone `.mbtx` generator script (imports
  `moonbit-community/treesitter` and `moonbit-community/treesitter-cli` directly
  from Mooncakes) that writes `arith/arith_tables.mbt`.
- `arith/` — minimal runnable MoonBit project that depends **only** on
  `moonbit-community/treesitter@0.2.0` (no generator dependency) and parses &
  evaluates arithmetic expressions.

## Run

1. Regenerate `arith/arith_tables.mbt` in one step:

   ```sh
   moon run demo/gen_arith.mbtx
   ```

2. Run and test the generated parser:

   ```sh
   cd demo/arith
   moon run .
   moon test
   ```
