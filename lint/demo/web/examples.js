export const code = `(* Edit this code, or paste your own. *)

let is_empty items = List.length items = 0

let first_or_zero = function
  | [] -> 0
  | x :: _ -> x

let prepend x rest = [x] @ rest

let same a = a.name = a.name

let read_all path =
  let channel = open_in path in
  try
    let line = input_line channel in
    close_in channel;
    Printf.printf "read %s\\n" line;
    Some line
  with _ -> None

let cache = Hashtbl.create 16
let safe_cache = Hashtbl.create ~random:true 16

let check flag =
  if flag = true then print_endline "déjà vu"
  else if List.length [1; 2] = 0 then exit 2
  else ()

let quiet flag = if flag = true then 1 else 0 (* nosemgrep *)
`;

export const patterns = [
  { name: 'Length compared with zero', text: 'List.length $X = 0' },
  { name: 'Both sides are the same', text: '$X = $X' },
  { name: 'Any arguments', text: 'Hashtbl.create ...' },
  { name: 'A labelled argument', text: 'Hashtbl.create ~random:$R ...' },
  { name: 'Statements in between', text: 'close_in $C; ...; Some $R' },
  { name: 'A handler for everything', text: 'try $E with _ -> $R' },
  { name: 'Any string', text: 'print_endline "..."' },
  { name: 'Strings matching a regex', text: 'Printf.printf "=~/%s/" ...' },
  { name: 'Functions', text: 'let $F ... = $BODY' },
];

export const rules = [
  {
    name: 'Simplifications, with fixes',
    text: `rules:
  - id: empty-list
    message: Compare \`$L\` with \`[]\`; List.length walks all of it
    severity: WARNING
    languages: [ocaml]
    pattern: List.length $L = 0
    fix: $L = []

  - id: append-singleton
    message: Use \`::\` instead of \`@\` with one element
    severity: INFO
    languages: [ocaml]
    pattern: "[$X] @ $L"
    fix: "$X :: $L"

  - id: compare-with-true
    message: "\`$E\` is a boolean already"
    severity: INFO
    languages: [ocaml]
    pattern: $E = true
    fix: $E
`,
  },
  {
    name: 'Combined conditions',
    text: `rules:
  - id: hashtbl-create-unrandomized
    message: This table keeps insertion patterns predictable; pass \`~random:true\`
    severity: WARNING
    languages: [ocaml]
    patterns:
      - pattern: Hashtbl.create ...
      - pattern-not: Hashtbl.create ~random:$R ...

  - id: exit-in-function
    message: "\`$F\` ends the process"
    severity: ERROR
    languages: [ocaml]
    patterns:
      - pattern: exit $CODE
      - pattern-inside: let $F ... = $_
      - pattern-not-inside: let main ... = $_
      - metavariable-regex:
          metavariable: $CODE
          regex: "[1-9]"
`,
  },
  {
    name: 'A rule with mistakes',
    text: `rules:
  - id: unsupported-operator
    message: Operators that are not supported are errors, never ignored
    severity: ERROR
    languages: [ocaml]
    pattern-regex: List.*

  - id: bad-pattern
    message: So are patterns that are not OCaml
    severity: ERROR
    languages: [ocaml]
    pattern: List.length (
`,
  },
];
