# sgrep

Search and lint OCaml and MoonBit code by its syntax, with
[Semgrep](https://semgrep.dev) patterns and rules. It is an independent
program, not made by Semgrep.

```sh
moonx moonbit-community/sgrep scan -l ocaml -e 'List.length $X = 0' src/
moonx moonbit-community/sgrep scan -l moonbit -e '$X.length() == 0' src/
moonx moonbit-community/sgrep scan --config rules/ src/
moonx moonbit-community/sgrep test rules/
```

This is the command line of
[`treesitter-lint`](https://github.com/moonbit-community/treesitter/tree/main/lint),
whose README describes the options and the supported parts of Semgrep's rules.

`moonx` runs WebAssembly. The native program does the same work in less than
half the time:

```sh
moon install moonbit-community/sgrep
sgrep scan --config rules/ src/
```
