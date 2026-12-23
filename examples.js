const ocamlCode = `(* Edit this code, or paste your own. *)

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

const ocamlPatterns = [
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

const ocamlRules = [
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

const moonbitCode = `// Edit this code, or paste your own.

///|
struct Account {
  name : String
  mut balance : Int
}

///|
fn is_empty(items : Array[Int]) -> Bool {
  items.length() == 0
}

///|
fn same(a : Account, b : Account) -> Bool {
  a.name == a.name && a.balance == b.balance
}

///|
fn Account::withdraw(self : Account, amount : Int) -> Unit {
  if self.balance < amount {
    abort("not enough money")
  }
  self.balance = self.balance - amount
}

///|
async fn read_config(path : String) -> String {
  let file = @fs.open(path, mode=ReadOnly)
  let text = file.read_all().text()
  file.close()
  println("read \\{path}")
  text
}

///|
fn describe(account : Account?) -> String {
  match account {
    None => "nobody"
    Some({ name, balance: 0, .. }) => name + " has nothing"
    Some(account) => account.name
  }
}

///|
fn check(flag : Bool, items : Array[Int]) -> Bool {
  let ready = if flag == true { true } else { false }
  run(items, retries=3) catch {
    _ => ()
  }
  run(items)
  ready && items.length() == 0 // nosemgrep
}

///|
test "withdraw" {
  let account = { name: "déjà vu", balance: 10 }
  account.withdraw(4)
  inspect(account.balance, content="6")
}
`;

const moonbitPatterns = [
  { name: 'Length compared with zero', text: '$X.length() == 0' },
  { name: 'Both sides are the same', text: '$X == $X' },
  { name: 'Any method', text: '$X.$METHOD(...)' },
  { name: 'A labelled argument', text: 'run(retries=$N, ...)' },
  { name: 'Anything of a package', text: '@$PACKAGE.$F(...)' },
  { name: 'Statements in between', text: 'let $FILE = @fs.open(...)\n...\n$FILE.close()' },
  { name: 'A handler for everything', text: '$E catch { _ => () }' },
  { name: 'A match with a certain case', text: 'match $X {\n  None => $DEFAULT\n  ...\n}' },
  { name: 'Update of a field', text: '$X.$F = $X.$F - $N' },
  { name: 'Functions with a result', text: 'fn $F(...) -> $T { ... }' },
  { name: 'Structs', text: 'struct $S { ...; mut $FIELD : $T; ... }' },
];

const moonbitRules = [
  {
    name: 'Simplifications, with fixes',
    text: `rules:
  - id: empty-array
    message: Use \`is_empty\`
    severity: INFO
    languages: [moonbit]
    pattern: $X.length() == 0
    fix: $X.is_empty()

  - id: compare-with-true
    message: "\`$E\` is a boolean already"
    severity: INFO
    languages: [moonbit]
    pattern: $E == true
    fix: $E

  - id: condition-as-value
    message: "\`$C\` is the value of this \`if\`"
    severity: INFO
    languages: [moonbit]
    pattern: if $C { true } else { false }
    fix: $C
`,
  },
  {
    name: 'Combined conditions',
    text: `rules:
  - id: abort-in-function
    message: "\`$F\` can end the program; raise an error instead"
    severity: ERROR
    languages: [moonbit]
    patterns:
      - pattern: abort(...)
      - pattern-inside: fn $T::$F(...) { ... }

  - id: file-not-closed
    message: "\`$FILE\` stays open when something fails; use \`defer\`"
    severity: WARNING
    languages: [moonbit]
    patterns:
      - pattern: |
          let $FILE = @fs.open(...)
          ...
          $FILE.close()
      - pattern-not: |
          let $FILE = @fs.open(...)
          defer $_
          ...

  - id: run-without-retries
    message: Pass \`retries\`
    severity: INFO
    languages: [moonbit]
    patterns:
      - pattern: run(...)
      - pattern-not: run(retries=$N, ...)
`,
  },
  {
    name: 'A rule with mistakes',
    text: `rules:
  - id: unsupported-operator
    message: Operators that are not supported are errors, never ignored
    severity: ERROR
    languages: [moonbit]
    pattern-regex: Array.*

  - id: bad-pattern
    message: So are patterns that are not MoonBit
    severity: ERROR
    languages: [moonbit]
    pattern: "run(retries: 3)"
`,
  },
];

export const languages = {
  ocaml: {
    name: 'OCaml',
    file: 'playground.ml',
    code: ocamlCode,
    examples: { pattern: ocamlPatterns, rules: ocamlRules },
  },
  moonbit: {
    name: 'MoonBit',
    file: 'playground.mbt',
    code: moonbitCode,
    examples: { pattern: moonbitPatterns, rules: moonbitRules },
  },
};
