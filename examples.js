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

(* TODO: tighten TLS settings before release *)
let tls_config = parse_config "{\\"rejectUnauthorized\\": false}"
`;

const ocamlPatterns = [
  { name: 'Length compared with zero', text: 'List.length $X = 0' },
  { name: 'Both sides are the same', text: '$X = $X' },
  { name: 'Any arguments', text: 'Hashtbl.create ...' },
  { name: 'A labelled argument', text: 'Hashtbl.create ~random:$R ...' },
  { name: 'Statements in between', text: 'close_in $C; ...; Some $R' },
  { name: 'Deep sub-expression', text: 'if <... List.length $X = 0 ...> then $Y' },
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
    name: 'Semgrep operators (deep, focus, regex, embedded JSON)',
    text: `rules:
  - id: embedded-json-tls
    message: Do not disable TLS verification in embedded JSON config
    severity: ERROR
    languages: [ocaml]
    patterns:
      - pattern: parse_config $RAW
      - metavariable-pattern:
          metavariable: $RAW
          language: json
          pattern: '"rejectUnauthorized": $VAL'
      - metavariable-pattern:
          metavariable: $VAL
          language: generic
          pattern-regex: "^false$"
      - focus-metavariable: $VAL
    fix: "true"

  - id: deep-empty-check
    message: Deep expression \`<... ...>\` found a length check on \`$X\` inside an \`if\`
    severity: WARNING
    languages: [ocaml]
    patterns:
      - pattern: if <... List.length $X = 0 ...> then $Y
      - focus-metavariable: $X

  - id: untracked-todo
    message: Track TODO comments with an issue number
    severity: INFO
    languages: [ocaml]
    patterns:
      - pattern-regex: "TODO:[^\\\\n*]*"
      - pattern-not-regex: "#[0-9]+"
`,
  },
  {
    name: 'A rule with mistakes',
    text: `rules:
  - id: unsupported-operator
    message: Operators that are not supported are errors, never ignored
    severity: ERROR
    languages: [ocaml]
    options:
      symbolic_propagation: true
    pattern: List.length $X = 0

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
fn handle_request(raw_secret : String) -> Unit {
  let token = read_secret()
  let buf = StringBuilder()
  buf..write_string("user:")..write_string(token)
  publish(buf.to_string())
  guard is_safe(token) else { return }
  publish(token)
  ignore(raw_secret)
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
  { name: 'Deep sub-expression', text: 'if <... $X == true ...> { ... }' },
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
    name: 'Semgrep operators (deep, focus, metavariable-pattern)',
    text: `rules:
  - id: focus-abort-message
    message: Replace \`abort($MSG)\` with a typed error
    severity: WARNING
    languages: [moonbit]
    patterns:
      - pattern: abort($MSG)
      - focus-metavariable: $MSG

  - id: deep-bool-comparison
    message: Deep expression \`<... ...>\` found redundant \`$E == true\`
    severity: INFO
    languages: [moonbit]
    pattern: if <... $E == true ...> { ... }

  - id: checked-method-body
    message: Method \`$F\` uses \`abort\` inside its body
    severity: ERROR
    languages: [moonbit]
    patterns:
      - pattern: fn $T::$F(...) -> $R { $...BODY }
      - metavariable-pattern:
          metavariable: $...BODY
          pattern: abort(...)
      - focus-metavariable: $F
`,
  },
  {
    name: 'Taint analysis (mode: taint)',
    text: `rules:
  - id: secret-to-publish
    mode: taint
    message: Unvalidated secret flows into \`publish\`
    severity: ERROR
    languages: [moonbit]
    pattern-sources:
      - pattern: read_secret()
    pattern-sanitizers:
      - by-side-effect: true
        patterns:
          - pattern: |
              guard is_safe($X) else { ... }
          - focus-metavariable: $X
    pattern-propagators:
      - pattern: $BUF..write_string($DATA)
        from: $DATA
        to: $BUF
    pattern-sinks:
      - pattern: publish(...)
`,
  },
  {
    name: 'A rule with mistakes',
    text: `rules:
  - id: unsupported-operator
    message: Operators that are not supported are errors, never ignored
    severity: ERROR
    languages: [moonbit]
    options:
      symbolic_propagation: true
    pattern: $X.length() == 0

  - id: bad-pattern
    message: So are patterns that are not MoonBit
    severity: ERROR
    languages: [moonbit]
    pattern: "run(retries: 3)"
`,
  },
];

const pythonCode = `# Edit this code, or paste your own.
import subprocess as sp
import yaml

KEY_SIZE = 1024

def run_user_cmd(cmd):
    sp.run(cmd, shell=True)
    sp.run(["ls", "-la"])

def load_config(raw):
    data = yaml.load(raw)
    if data == None:
        return {}
    return data

def create_key(response, sid):
    response.set_cookie("sid", sid)
    return rsa.generate_private_key(key_size=KEY_SIZE)

def eval_expr(user_input):
    result = eval(user_input)
    if result == result:
        return result
    return None
`;

const pythonPatterns = [
  { name: 'shell=True in subprocess (with import alias)', text: 'subprocess.$FN(..., shell=True)' },
  { name: 'eval call', text: 'eval($X)' },
  { name: 'Compare with None using ==', text: '$X == None' },
  { name: 'Self-comparison', text: '$X == $X' },
  { name: 'Unsafe yaml.load', text: 'yaml.load($X)' },
];

const pythonRules = [
  {
    name: 'Security & bug checks, with fixes',
    text: `rules:
  - id: subprocess-shell-true
    message: Avoid \`shell=True\` in \`subprocess.$FN\`; pass an argument list instead
    severity: ERROR
    languages: [python]
    pattern: subprocess.$FN(..., shell=True)

  - id: unsafe-eval
    message: Avoid \`eval\` on untrusted input \`$X\`
    severity: ERROR
    languages: [python]
    pattern: eval($X)

  - id: compare-none-eq
    message: Use \`is None\` instead of \`== None\`
    severity: WARNING
    languages: [python]
    pattern: $X == None
    fix: $X is None

  - id: yaml-unsafe-load
    message: Use \`yaml.safe_load\` instead of \`yaml.load\` without a Loader
    severity: ERROR
    languages: [python]
    patterns:
      - pattern: yaml.load($X)
      - pattern-not: yaml.load($X, Loader=$L)
    fix: yaml.safe_load($X)
`,
  },
  {
    name: 'Semgrep parity (comparison, fix-regex, aliases, constants)',
    text: `rules:
  - id: weak-rsa-key-size
    message: RSA key size \`$BITS\` is below 2048 bits (resolved via constant propagation)
    severity: ERROR
    languages: [python]
    patterns:
      - pattern: rsa.generate_private_key(key_size=$BITS)
      - metavariable-comparison:
          metavariable: $BITS
          comparison: $BITS < 2048
      - focus-metavariable: $BITS

  - id: cookie-missing-samesite
    message: Set \`samesite='Lax'\` on cookies (fixed via \`fix-regex\` capture group)
    severity: WARNING
    languages: [python]
    patterns:
      - pattern: $RESP.set_cookie(...)
      - pattern-not: $RESP.set_cookie(..., samesite=$S)
    fix-regex:
      regex: "(.*)\\\\)"
      replacement: "\\\\1, samesite='Lax')"

  - id: aliased-subprocess-shell
    message: Import alias \`sp\` resolved to \`subprocess\`
    severity: ERROR
    languages: [python]
    pattern: subprocess.$FN(..., shell=True)
`,
  },
];

const javascriptCode = `// Edit this code, or paste your own.
function renderProfile(el, user) {
  el.innerHTML = user.bio;
  if (user.role == "admin") {
    return eval(user.script);
  }
  const same = user.id === user.id;
  const tls = JSON.parse('{"rejectUnauthorized": false}');
  console.log("rendered", same, tls);
}
`;

const javascriptPatterns = [
  { name: 'DOM innerHTML assignment', text: '$EL.innerHTML = $VAL' },
  { name: 'eval call', text: 'eval($X)' },
  { name: 'Loose equality', text: '$A == $B' },
  { name: 'Deep expression in if', text: 'if (<... $A == $B ...>) { ... }' },
  { name: 'Self-comparison', text: '$X === $X' },
];

const javascriptRules = [
  {
    name: 'Security & best practices, with fixes',
    text: `rules:
  - id: innerhtml-xss
    message: Assigning to \`$EL.innerHTML\` can introduce XSS; use \`textContent\`
    severity: WARNING
    languages: [javascript]
    pattern: $EL.innerHTML = $VAL
    fix: $EL.textContent = $VAL

  - id: eval-usage
    message: Avoid dynamic code execution with \`eval\`
    severity: ERROR
    languages: [javascript]
    pattern: eval($X)

  - id: loose-equality
    message: Prefer strict equality \`===\` over \`==\`
    severity: INFO
    languages: [javascript]
    pattern: $A == $B
    fix: $A === $B
`,
  },
  {
    name: 'Semgrep operators (embedded JSON, focus, deep)',
    text: `rules:
  - id: js-embedded-json-tls
    message: Do not disable TLS certificate verification inside JSON config
    severity: ERROR
    languages: [javascript]
    patterns:
      - pattern: JSON.parse($RAW)
      - metavariable-pattern:
          metavariable: $RAW
          language: json
          pattern: '"rejectUnauthorized": $VAL'
      - metavariable-pattern:
          metavariable: $VAL
          language: generic
          pattern-regex: "^false$"
      - focus-metavariable: $VAL
    fix: "true"

  - id: js-deep-loose-eq
    message: Avoid loose equality \`$A == $B\` inside conditions
    severity: WARNING
    languages: [javascript]
    patterns:
      - pattern: if (<... $A == $B ...>) { ... }
      - focus-metavariable: $A

  - id: js-focus-eval-arg
    message: Untrusted input \`$ARG\` passed to \`eval\`
    severity: ERROR
    languages: [javascript]
    patterns:
      - pattern: eval($ARG)
      - focus-metavariable: $ARG
`,
  },
];

const typescriptCode = `// Edit this code, or paste your own.
function parsePayload(raw: string, el: HTMLElement): unknown {
  const data = JSON.parse(raw) as any;
  el.innerHTML = data.message;
  if (data.debug == true) {
    return eval(data.expr);
  }
  return data;
}
`;

const typescriptPatterns = [
  { name: 'Cast to any', text: '$X as any' },
  { name: 'DOM innerHTML assignment', text: '$EL.innerHTML = $VAL' },
  { name: 'eval call', text: 'eval($X)' },
];

const typescriptRules = [
  {
    name: 'Type safety & security, with fixes',
    text: `rules:
  - id: no-as-any
    message: Avoid casting \`$X\` to \`any\`; prefer \`unknown\` and narrow it
    severity: WARNING
    languages: [typescript]
    pattern: $X as any
    fix: $X as unknown

  - id: ts-innerhtml
    message: Assigning to \`$EL.innerHTML\` risks XSS
    severity: WARNING
    languages: [typescript]
    pattern: $EL.innerHTML = $VAL
    fix: $EL.textContent = $VAL

  - id: ts-eval
    message: Avoid \`eval\` in TypeScript
    severity: ERROR
    languages: [typescript]
    pattern: eval($X)
`,
  },
];

const goCode = `package main

import (
	"crypto/md5"
	"crypto/tls"
	"fmt"
	"net/http"
)

func fetch(url string) {
	cfg := &tls.Config{InsecureSkipVerify: true}
	h := md5.New()
	fmt.Println(cfg, h)
	http.ListenAndServe(":8080", nil)
	if url == url {
		return
	}
}
`;

const goPatterns = [
  { name: 'TLS verification disabled', text: 'tls.Config{..., InsecureSkipVerify: true, ...}' },
  { name: 'Weak MD5 hash', text: 'md5.New()' },
  { name: 'Plaintext HTTP server', text: 'http.ListenAndServe(...)' },
  { name: 'Self-comparison', text: '$X == $X' },
];

const goRules = [
  {
    name: 'Security & correctness',
    text: `rules:
  - id: go-insecure-tls
    message: Do not disable TLS certificate verification
    severity: ERROR
    languages: [go]
    pattern: "tls.Config{..., InsecureSkipVerify: true, ...}"

  - id: go-weak-md5
    message: MD5 is cryptographically broken; use SHA-256
    severity: WARNING
    languages: [go]
    pattern: md5.New()

  - id: go-http-plaintext
    message: Prefer \`http.ListenAndServeTLS\` over plaintext HTTP
    severity: INFO
    languages: [go]
    pattern: http.ListenAndServe(...)

  - id: go-self-compare
    message: Comparing \`$X\` with itself is always true
    severity: WARNING
    languages: [go]
    pattern: $X == $X
`,
  },
];

const rustCode = `fn load_port(raw: Option<&str>) -> u16 {
    let text = raw.unwrap();
    let port: u16 = text.parse().unwrap();
    if port == port {
        println!("port = {}", port);
    }
    unsafe {
        std::mem::transmute::<u16, u16>(port)
    }
}
`;

const rustPatterns = [
  { name: '.unwrap() call', text: '$X.unwrap()' },
  { name: 'unsafe block', text: 'unsafe { ... }' },
  { name: 'Self-comparison', text: '$X == $X' },
  { name: 'println! macro', text: 'println!(...)' },
];

const rustRules = [
  {
    name: 'Safety & reliability',
    text: `rules:
  - id: rust-unwrap
    message: Avoid \`.unwrap()\` on \`$X\`; propagate the error or handle \`None\`
    severity: WARNING
    languages: [rust]
    pattern: $X.unwrap()

  - id: rust-unsafe-block
    message: Audit \`unsafe\` block for memory safety invariants
    severity: INFO
    languages: [rust]
    pattern: "unsafe { ... }"

  - id: rust-self-compare
    message: Comparing \`$X\` with itself is redundant
    severity: WARNING
    languages: [rust]
    pattern: $X == $X
`,
  },
];

const cCode = `#include <stdio.h>
#include <string.h>
#include <stdlib.h>

void handle(char *dst, const char *src, char *buf) {
    strcpy(dst, src);
    sprintf(buf, "%s", src);
    system(src);
    if (dst == dst) {
        return;
    }
}
`;

const cPatterns = [
  { name: 'Unbounded strcpy', text: 'strcpy($DST, $SRC)' },
  { name: 'Unbounded sprintf', text: 'sprintf($BUF, ...)' },
  { name: 'Shell execution via system', text: 'system($CMD)' },
  { name: 'Self-comparison', text: '$X == $X' },
];

const cRules = [
  {
    name: 'Memory & command safety',
    text: `rules:
  - id: c-strcpy
    message: "\`strcpy\` does not check buffer bounds; use \`snprintf\` or \`strlcpy\`"
    severity: ERROR
    languages: [c]
    pattern: strcpy($DST, $SRC)

  - id: c-sprintf
    message: "\`sprintf\` can overflow \`$BUF\`; use \`snprintf\`"
    severity: ERROR
    languages: [c]
    pattern: sprintf($BUF, ...)

  - id: c-system
    message: Avoid \`system($CMD)\` due to shell injection risk
    severity: WARNING
    languages: [c]
    pattern: system($CMD)
`,
  },
];

const cppCode = `#include <cstring>
#include <cstdlib>

void copy_data(char *dst, const char *src, int x) {
    std::strcpy(dst, src);
    int *p = (int *)std::malloc(sizeof(int));
    if (x == x) {
        std::free(p);
    }
}
`;

const cppPatterns = [
  { name: 'std::strcpy call', text: 'std::strcpy($DST, $SRC)' },
  { name: 'Raw std::malloc', text: 'std::malloc($N)' },
  { name: 'Self-comparison', text: '$X == $X' },
];

const cppRules = [
  {
    name: 'Modern C++ safety',
    text: `rules:
  - id: cpp-strcpy
    message: Avoid \`std::strcpy\`; use \`std::string\` or bounded copies
    severity: ERROR
    languages: [cpp]
    pattern: std::strcpy($DST, $SRC)

  - id: cpp-malloc
    message: Prefer RAII containers or smart pointers over \`std::malloc\`
    severity: WARNING
    languages: [cpp]
    pattern: std::malloc($N)

  - id: cpp-self-compare
    message: Comparing \`$X\` with itself is redundant
    severity: WARNING
    languages: [cpp]
    pattern: $X == $X
`,
  },
];

const javaCode = `import java.security.MessageDigest;

class Auth {
    void run(String cmd, String a) throws Exception {
        Runtime.getRuntime().exec(cmd);
        MessageDigest.getInstance("MD5");
        if (a == "admin") {
            System.out.println("ok");
        }
    }
}
`;

const javaPatterns = [
  { name: 'Runtime.exec command injection', text: 'Runtime.getRuntime().exec($CMD)' },
  { name: 'Weak MD5 digest', text: 'MessageDigest.getInstance("MD5")' },
  { name: 'String compared with ==', text: '$X == "..."' },
];

const javaRules = [
  {
    name: 'Security & bugs',
    text: `rules:
  - id: java-runtime-exec
    message: Avoid \`Runtime.getRuntime().exec\`; use \`ProcessBuilder\` with an argument array
    severity: ERROR
    languages: [java]
    pattern: Runtime.getRuntime().exec($CMD)

  - id: java-weak-md5
    message: MD5 is weak; use SHA-256 instead
    severity: WARNING
    languages: [java]
    pattern: MessageDigest.getInstance("MD5")
    fix: MessageDigest.getInstance("SHA-256")

  - id: java-string-eq
    message: Compare strings with \`.equals()\` rather than \`==\`
    severity: WARNING
    languages: [java]
    pattern: '$X == "..."'
`,
  },
];

const csharpCode = `using System;
using System.Diagnostics;
using System.Security.Cryptography;

class Service {
    void Run(string input, bool flag) {
        Process.Start(input);
        var hash = MD5.Create();
        if (flag == true) {
            Console.WriteLine(hash);
        }
    }
}
`;

const csharpPatterns = [
  { name: 'Process.Start call', text: 'Process.Start(...)' },
  { name: 'Weak MD5 hash', text: 'MD5.Create()' },
  { name: 'Redundant == true', text: '$X == true' },
];

const csharpRules = [
  {
    name: 'Security & simplifications, with fixes',
    text: `rules:
  - id: csharp-weak-md5
    message: MD5 is broken; use \`SHA256.Create()\`
    severity: WARNING
    languages: [csharp]
    pattern: MD5.Create()
    fix: SHA256.Create()

  - id: csharp-process-start
    message: Validate arguments passed to \`Process.Start\`
    severity: WARNING
    languages: [csharp]
    pattern: Process.Start(...)

  - id: csharp-compare-true
    message: "\`$X\` is already a boolean"
    severity: INFO
    languages: [csharp]
    pattern: $X == true
    fix: $X
`,
  },
];

const rubyCode = `# Edit this code, or paste your own.
require "yaml"

def run(user_input)
  eval(user_input)
  system(user_input)
  YAML.load(user_input)
end
`;

const rubyPatterns = [
  { name: 'eval call', text: 'eval($X)' },
  { name: 'system call', text: 'system($X)' },
  { name: 'Unsafe YAML.load', text: 'YAML.load($X)' },
];

const rubyRules = [
  {
    name: 'Security checks, with fixes',
    text: `rules:
  - id: ruby-eval
    message: Avoid \`eval\` on untrusted input
    severity: ERROR
    languages: [ruby]
    pattern: eval($X)

  - id: ruby-system
    message: Avoid passing raw strings to \`system\`
    severity: WARNING
    languages: [ruby]
    pattern: system($X)

  - id: ruby-yaml-load
    message: Use \`YAML.safe_load\` instead of \`YAML.load\`
    severity: ERROR
    languages: [ruby]
    pattern: YAML.load($X)
    fix: YAML.safe_load($X)
`,
  },
];

const phpCode = `<?php
function handle($name) {
    $cmd = $_GET["cmd"];
    eval($cmd);
    $hash = md5($name);
    if ($hash == $hash) {
        echo $hash;
    }
}
`;

const phpPatterns = [
  { name: 'eval call', text: 'eval($X)' },
  { name: 'Weak md5 hash', text: 'md5($X)' },
  { name: 'Direct $_GET access', text: '$_GET[$K]' },
];

const phpRules = [
  {
    name: 'Security checks',
    text: `rules:
  - id: php-eval
    message: Avoid dynamic execution with \`eval\`
    severity: ERROR
    languages: [php]
    pattern: eval($X)

  - id: php-weak-md5
    message: MD5 is weak; use \`hash("sha256", $X)\` or \`password_hash\`
    severity: WARNING
    languages: [php]
    pattern: md5($X)

  - id: php-superglobal-get
    message: Sanitize values read from \`$_GET\`
    severity: INFO
    languages: [php]
    pattern: $_GET[$K]
`,
  },
];

const scalaCode = `object App {
  def check(opt: Option[String], cmd: String): String = {
    val value = opt.get
    Runtime.getRuntime.exec(cmd)
    if (value == value) value else ""
  }
}
`;

const scalaPatterns = [
  { name: 'Unsafe .get on Option', text: '$X.get' },
  { name: 'Runtime.exec call', text: 'Runtime.getRuntime.exec($CMD)' },
  { name: 'Self-comparison', text: '$X == $X' },
];

const scalaRules = [
  {
    name: 'Safety & correctness',
    text: `rules:
  - id: scala-option-get
    message: Avoid \`.get\` on \`$X\`; prefer pattern matching or \`.getOrElse\`
    severity: WARNING
    languages: [scala]
    pattern: $X.get

  - id: scala-runtime-exec
    message: Avoid \`Runtime.getRuntime.exec\`
    severity: ERROR
    languages: [scala]
    pattern: Runtime.getRuntime.exec($CMD)

  - id: scala-self-compare
    message: Comparing \`$X\` with itself is always true
    severity: WARNING
    languages: [scala]
    pattern: $X == $X
`,
  },
];

const haskellCode = `module Main where

import System.IO.Unsafe (unsafePerformIO)

firstItem :: [Int] -> Int
firstItem xs = if length xs == 0 then 0 else head xs

badGlobal :: Int
badGlobal = unsafePerformIO (pure 42)
`;

const haskellPatterns = [
  { name: 'Partial head function', text: 'head $XS' },
  { name: 'length xs == 0', text: 'length $XS == 0' },
  { name: 'unsafePerformIO', text: 'unsafePerformIO $X' },
];

const haskellRules = [
  {
    name: 'Partial & unsafe functions, with fixes',
    text: `rules:
  - id: hs-length-zero
    message: Use \`null $XS\` instead of \`length $XS == 0\`
    severity: INFO
    languages: [haskell]
    pattern: length $XS == 0
    fix: null $XS

  - id: hs-partial-head
    message: "\`head\` throws on empty lists; pattern match instead"
    severity: WARNING
    languages: [haskell]
    pattern: head $XS

  - id: hs-unsafe-perform-io
    message: Avoid \`unsafePerformIO\`
    severity: ERROR
    languages: [haskell]
    pattern: unsafePerformIO $X
`,
  },
];

const juliaCode = `function process(expr, xs)
    val = eval(expr)
    if length(xs) == 0
        return val
    end
    return xs[1]
end
`;

const juliaPatterns = [
  { name: 'eval call', text: 'eval($X)' },
  { name: 'length(xs) == 0', text: 'length($XS) == 0' },
];

const juliaRules = [
  {
    name: 'Simplifications & safety, with fixes',
    text: `rules:
  - id: julia-eval
    message: Avoid \`eval\` inside functions
    severity: WARNING
    languages: [julia]
    pattern: eval($X)

  - id: julia-isempty
    message: Use \`isempty($XS)\` instead of \`length($XS) == 0\`
    severity: INFO
    languages: [julia]
    pattern: length($XS) == 0
    fix: isempty($XS)
`,
  },
];

const luaCode = `-- Edit this code, or paste your own.
local function run(cmd, code)
  os.execute(cmd)
  local f = loadstring(code)
  if cmd == cmd then
    return f()
  end
end
`;

const luaPatterns = [
  { name: 'os.execute call', text: 'os.execute($CMD)' },
  { name: 'loadstring call', text: 'loadstring($CODE)' },
  { name: 'Self-comparison', text: '$X == $X' },
];

const luaRules = [
  {
    name: 'Security & correctness',
    text: `rules:
  - id: lua-os-execute
    message: Validate input passed to \`os.execute\`
    severity: WARNING
    languages: [lua]
    pattern: os.execute($CMD)

  - id: lua-loadstring
    message: Avoid executing untrusted code via \`loadstring\`
    severity: ERROR
    languages: [lua]
    pattern: loadstring($CODE)

  - id: lua-self-compare
    message: Comparing \`$X\` with itself is redundant
    severity: WARNING
    languages: [lua]
    pattern: $X == $X
`,
  },
];

const zigCode = `const std = @import("std");

pub fn risky(x: i32, y: i32) i32 {
    if (x == x) {
        return @intCast(y);
    }
    @panic("boom");
}
`;

const zigPatterns = [
  { name: '@panic call', text: '@panic($MSG)' },
  { name: '@intCast call', text: '@intCast($X)' },
  { name: 'Self-comparison', text: '$X == $X' },
];

const zigRules = [
  {
    name: 'Safety checks',
    text: `rules:
  - id: zig-panic
    message: Return an error instead of calling \`@panic\`
    severity: WARNING
    languages: [zig]
    pattern: "@panic($MSG)"

  - id: zig-self-compare
    message: Comparing \`$X\` with itself is always true
    severity: WARNING
    languages: [zig]
    pattern: $X == $X
`,
  },
];

const bashCode = `#!/usr/bin/env bash
set -euo pipefail

install_tool() {
  curl -sSL https://example.com/install.sh | bash
  eval "$USER_CMD"
  rm -rf "$TARGET_DIR"
}
`;

const bashPatterns = [
  { name: 'Pipe curl to bash', text: 'curl ... | bash' },
  { name: 'eval on dynamic command', text: 'eval $X' },
  { name: 'rm -rf call', text: 'rm -rf $X' },
];

const bashRules = [
  {
    name: 'Shell security checks',
    text: `rules:
  - id: bash-curl-pipe-bash
    message: Do not pipe remote scripts directly into \`bash\`
    severity: ERROR
    languages: [bash]
    pattern: curl ... | bash

  - id: bash-eval
    message: Avoid \`eval\` on dynamic variables
    severity: ERROR
    languages: [bash]
    patterns:
      - pattern: eval $X
      - pattern-not: eval "..."

  - id: bash-rm-rf
    message: Double-check variable quoting before \`rm -rf $X\`
    severity: WARNING
    languages: [bash]
    pattern: rm -rf $X
`,
  },
];

const verilogCode = `module counter(input logic clk, input logic rst, output logic [7:0] q);
  always_ff @(posedge clk) begin
    if (rst)
      q = 8'd0;
    else
      q <= q + 8'd1;
    $display("q=%0d", q);
  end
endmodule
`;

const verilogPatterns = [
  { name: 'Blocking assignment inside always_ff', text: '$LHS = $RHS;' },
  { name: 'Debug $display call', text: '$display(...);' },
];

const verilogRules = [
  {
    name: 'RTL lint checks',
    text: `rules:
  - id: sv-blocking-in-always-ff
    message: Use non-blocking \`<=\` instead of blocking \`=\` inside \`always_ff\`
    severity: ERROR
    languages: [verilog]
    patterns:
      - pattern: "$LHS = $RHS;"
      - pattern-inside: "always_ff @(...) begin ... end"

  - id: sv-display
    message: Remove simulation \`$display\` from synthesizable RTL
    severity: INFO
    languages: [verilog]
    pattern: "$display(...);"
`,
  },
];

const htmlCode = `<!DOCTYPE html>
<html>
  <head>
    <script src="https://cdn.example.com/app.js"></script>
  </head>
  <body>
    <a href="http://example.com" target="_blank">Open</a>
    <a href="https://example.com" target="_blank" rel="noopener noreferrer">Safe</a>
  </body>
</html>
`;

const htmlPatterns = [
  { name: 'Plaintext HTTP link', text: '<a href="=~/^http:\\/\\//">...</a>' },
  { name: 'target="_blank" link', text: '<a target="_blank">...</a>' },
  { name: 'External script tag', text: '<script src="=~/^https?:\\/\\//">...</script>' },
];

const htmlRules = [
  {
    name: 'Web security checks',
    text: `rules:
  - id: html-http-link
    message: Prefer HTTPS over plaintext HTTP URLs
    severity: WARNING
    languages: [html]
    pattern: '<a href="=~/^http:\\/\\//">...</a>'

  - id: html-target-blank-noopener
    message: Add \`rel="noopener noreferrer"\` when using \`target="_blank"\`
    severity: WARNING
    languages: [html]
    patterns:
      - pattern: '<a target="_blank">...</a>'
      - pattern-not: '<a rel="=~/noopener/">...</a>'

  - id: html-script-sri
    message: External script tag should include an \`integrity\` attribute
    severity: INFO
    languages: [html]
    patterns:
      - pattern: '<script src="=~/^https?:\\/\\//">...</script>'
      - pattern-not: '<script integrity="...">...</script>'
`,
  },
];

const cssCode = `@import url("http://fonts.example.com/font.css");

.banner {
  background: url("http://cdn.example.com/bg.png");
  color: #333 !important;
}
`;

const cssPatterns = [
  { name: 'Plaintext HTTP url()', text: 'url("=~/^http:\\/\\//")' },
  { name: '!important override', text: '$PROP: $VAL !important;' },
];

const cssRules = [
  {
    name: 'CSS hygiene & HTTPS',
    text: `rules:
  - id: css-http-url
    message: Load assets over HTTPS instead of plaintext HTTP
    severity: WARNING
    languages: [css]
    pattern: 'url("=~/^http:\\/\\//")'

  - id: css-important
    message: Avoid \`!important\` where specificity can be refactored
    severity: INFO
    languages: [css]
    pattern: "$PROP: $VAL !important;"
`,
  },
];

const jsonCode = `{
  "service": "api",
  "endpoint": "http://internal.example.com",
  "tls": {
    "rejectUnauthorized": false
  },
  "cors": {
    "allowOrigin": "*"
  }
}
`;

const jsonPatterns = [
  { name: 'Disabled TLS verification', text: '"rejectUnauthorized": false' },
  { name: 'Wildcard CORS origin', text: '"allowOrigin": "*"' },
  { name: 'Plaintext HTTP URL', text: '$K: "=~/^http:\\/\\//"' },
];

const jsonRules = [
  {
    name: 'Configuration security checks, with fixes',
    text: `rules:
  - id: json-insecure-tls
    message: Keep TLS verification enabled
    severity: ERROR
    languages: [json]
    pattern: '"rejectUnauthorized": false'
    fix: '"rejectUnauthorized": true'

  - id: json-wildcard-cors
    message: Avoid wildcard \`*\` in CORS \`allowOrigin\`
    severity: WARNING
    languages: [json]
    pattern: '"allowOrigin": "*"'

  - id: json-http-url
    message: Use HTTPS for \`$K\`
    severity: WARNING
    languages: [json]
    pattern: '$K: "=~/^http:\\/\\//"'
`,
  },
];

const yamlCode = `apiVersion: v1
kind: Pod
spec:
  hostNetwork: true
  containers:
    - name: web
      image: nginx:latest
      securityContext:
        privileged: true
    - name: api
      image: myapp:1.4.2
      securityContext:
        privileged: false
`;

const yamlPatterns = [
  { name: 'Privileged container', text: 'privileged: true' },
  { name: 'Unpinned :latest image', text: 'image: "=~/.*:latest$/"' },
  { name: 'hostNetwork enabled', text: 'hostNetwork: true' },
];

const yamlRules = [
  {
    name: 'Kubernetes security checks, with fixes',
    text: `rules:
  - id: yaml-privileged
    message: Containers should not run in privileged mode
    severity: ERROR
    languages: [yaml]
    patterns:
      - pattern-inside: |
          securityContext:
            ...
      - pattern: "privileged: true"
    fix: "privileged: false"

  - id: yaml-latest-image
    message: Pin container image tags instead of \`:latest\`
    severity: WARNING
    languages: [yaml]
    pattern: 'image: "=~/.*:latest$/"'

  - id: yaml-host-network
    message: Avoid sharing the host network namespace
    severity: WARNING
    languages: [yaml]
    pattern: "hostNetwork: true"
`,
  },
];

const tomlCode = `[package]
name = "demo"
version = "0.1.0"

[dependencies]
serde = "*"
internal = { git = "http://git.example.com/internal.git" }

[profile.release]
debug = true
`;

const tomlPatterns = [
  { name: 'Wildcard version dependency', text: '$DEP = "*"' },
  { name: 'Plaintext HTTP git URL', text: 'git = "=~/^http:\\/\\//"' },
  { name: 'Release debug enabled', text: 'debug = true' },
];

const tomlRules = [
  {
    name: 'Cargo.toml hygiene, with fixes',
    text: `rules:
  - id: toml-wildcard-dep
    message: Pin a version requirement for \`$DEP\` instead of \`*\`
    severity: WARNING
    languages: [toml]
    pattern: '$DEP = "*"'

  - id: toml-http-git
    message: Use HTTPS or SSH for git dependencies
    severity: ERROR
    languages: [toml]
    pattern: 'git = "=~/^http:\\/\\//"'

  - id: toml-release-debug
    message: Disable debug info in \`[profile.release]\`
    severity: INFO
    languages: [toml]
    patterns:
      - pattern-inside: |
          [profile.release]
          ...
      - pattern: debug = true
    fix: debug = false
`,
  },
];

const makeCode = `API_URL = "http://example.com/release.tar.gz"
SETUP = $(shell curl -sSL https://example.com/install.sh | sh)

install:
\t$(eval $(call SETUP))
`;

const makePatterns = [
  { name: '$(eval ...) call', text: '$(eval $X)' },
  { name: '$(shell ...) call', text: '$(shell $CMD)' },
  { name: 'HTTP URL variable', text: '$VAR = "=~/^http:\\/\\//"' },
];

const makeRules = [
  {
    name: 'Makefile safety checks',
    text: `rules:
  - id: make-eval
    message: Audit dynamic \`$(eval ...)\` expansion
    severity: WARNING
    languages: [make]
    pattern: "$(eval $X)"

  - id: make-shell-curl-sh
    message: Avoid piping remote scripts into a shell inside \`$(shell ...)\`
    severity: ERROR
    languages: [make]
    patterns:
      - pattern: "$(shell $CMD)"
      - metavariable-regex:
          metavariable: $CMD
          regex: '.*curl.*\\|\\s*(ba)?sh'

  - id: make-http-url
    message: Use HTTPS for \`$VAR\`
    severity: WARNING
    languages: [make]
    pattern: '$VAR = "=~/^http:\\/\\//"'
`,
  },
];

const markdownCode = `# Setup

\`\`\`
curl -sSL https://example.com/install.sh | sh
\`\`\`

See [docs][docs].

[docs]: http://example.com/docs
`;

const markdownPatterns = [
  { name: 'Fenced code block without language', text: '```\n$CODE\n```' },
  { name: 'Link reference definition', text: '[docs]: $URL' },
];

const markdownRules = [
  {
    name: 'Documentation checks',
    text: `rules:
  - id: md-missing-code-language
    message: Specify a language on fenced code blocks
    severity: INFO
    languages: [markdown]
    pattern: |
      \`\`\`
      $CODE
      \`\`\`

  - id: md-http-link-ref
    message: Prefer HTTPS in reference link
    severity: WARNING
    languages: [markdown]
    patterns:
      - pattern: "[docs]: $URL"
      - metavariable-regex:
          metavariable: $URL
          regex: '^http://'
`,
  },
];

const embeddedTemplateCode = `<%# Edit this ERB/EJS template, or paste your own. %>
<div class="greeting">
  <h1><%== user.bio %></h1>
  <p><%= raw(user.comment) %></p>
  <span><%= user.name %></span>
</div>
`;

const embeddedTemplatePatterns = [
  { name: 'Unescaped <%== output', text: '<%== $X %>' },
  { name: 'Template output expression', text: '<%= $X %>' },
];

const embeddedTemplateRules = [
  {
    name: 'Template XSS checks, with fixes',
    text: `rules:
  - id: erb-unescaped-output
    message: Unescaped output \`<%== $X %>\` can introduce XSS; use \`<%= $X %>\`
    severity: ERROR
    languages: [embedded_template]
    pattern: "<%== $X %>"
    fix: "<%= $X %>"

  - id: erb-raw-helper
    message: Avoid \`raw(...)\` on untrusted template values
    severity: WARNING
    languages: [embedded_template]
    patterns:
      - pattern: "<%= $EXPR %>"
      - metavariable-regex:
          metavariable: $EXPR
          regex: '.*\\b(raw|html_safe)\\b'
`,
  },
];

export const featuredLanguages = [
  'ocaml',
  'moonbit',
  'python',
  'javascript',
  'typescript',
  'go',
  'rust',
];

export const languages = {
  ocaml: {
    name: 'OCaml',
    group: 'Featured',
    file: 'playground.ml',
    code: ocamlCode,
    examples: { pattern: ocamlPatterns, rules: ocamlRules },
  },
  moonbit: {
    name: 'MoonBit',
    group: 'Featured',
    file: 'playground.mbt',
    code: moonbitCode,
    examples: { pattern: moonbitPatterns, rules: moonbitRules },
  },
  python: {
    name: 'Python',
    group: 'Web & Scripting',
    file: 'playground.py',
    code: pythonCode,
    examples: { pattern: pythonPatterns, rules: pythonRules },
  },
  javascript: {
    name: 'JavaScript',
    group: 'Web & Scripting',
    file: 'playground.js',
    code: javascriptCode,
    examples: { pattern: javascriptPatterns, rules: javascriptRules },
  },
  typescript: {
    name: 'TypeScript',
    group: 'Web & Scripting',
    file: 'playground.ts',
    code: typescriptCode,
    examples: { pattern: typescriptPatterns, rules: typescriptRules },
  },
  ruby: {
    name: 'Ruby',
    group: 'Web & Scripting',
    file: 'playground.rb',
    code: rubyCode,
    examples: { pattern: rubyPatterns, rules: rubyRules },
  },
  php: {
    name: 'PHP',
    group: 'Web & Scripting',
    file: 'playground.php',
    code: phpCode,
    examples: { pattern: phpPatterns, rules: phpRules },
  },
  lua: {
    name: 'Lua',
    group: 'Web & Scripting',
    file: 'playground.lua',
    code: luaCode,
    examples: { pattern: luaPatterns, rules: luaRules },
  },
  go: {
    name: 'Go',
    group: 'Systems & JVM',
    file: 'playground.go',
    code: goCode,
    examples: { pattern: goPatterns, rules: goRules },
  },
  rust: {
    name: 'Rust',
    group: 'Systems & JVM',
    file: 'playground.rs',
    code: rustCode,
    examples: { pattern: rustPatterns, rules: rustRules },
  },
  c: {
    name: 'C',
    group: 'Systems & JVM',
    file: 'playground.c',
    code: cCode,
    examples: { pattern: cPatterns, rules: cRules },
  },
  cpp: {
    name: 'C++',
    group: 'Systems & JVM',
    file: 'playground.cpp',
    code: cppCode,
    examples: { pattern: cppPatterns, rules: cppRules },
  },
  java: {
    name: 'Java',
    group: 'Systems & JVM',
    file: 'playground.java',
    code: javaCode,
    examples: { pattern: javaPatterns, rules: javaRules },
  },
  csharp: {
    name: 'C#',
    group: 'Systems & JVM',
    file: 'playground.cs',
    code: csharpCode,
    examples: { pattern: csharpPatterns, rules: csharpRules },
  },
  zig: {
    name: 'Zig',
    group: 'Systems & JVM',
    file: 'playground.zig',
    code: zigCode,
    examples: { pattern: zigPatterns, rules: zigRules },
  },
  scala: {
    name: 'Scala',
    group: 'Functional, Shell & HDL',
    file: 'playground.scala',
    code: scalaCode,
    examples: { pattern: scalaPatterns, rules: scalaRules },
  },
  haskell: {
    name: 'Haskell',
    group: 'Functional, Shell & HDL',
    file: 'playground.hs',
    code: haskellCode,
    examples: { pattern: haskellPatterns, rules: haskellRules },
  },
  julia: {
    name: 'Julia',
    group: 'Functional, Shell & HDL',
    file: 'playground.jl',
    code: juliaCode,
    examples: { pattern: juliaPatterns, rules: juliaRules },
  },
  bash: {
    name: 'Bash',
    group: 'Functional, Shell & HDL',
    file: 'playground.sh',
    code: bashCode,
    examples: { pattern: bashPatterns, rules: bashRules },
  },
  verilog: {
    name: 'Verilog',
    group: 'Functional, Shell & HDL',
    file: 'playground.sv',
    code: verilogCode,
    examples: { pattern: verilogPatterns, rules: verilogRules },
  },
  html: {
    name: 'HTML',
    group: 'Markup, Config & Build',
    file: 'playground.html',
    code: htmlCode,
    examples: { pattern: htmlPatterns, rules: htmlRules },
  },
  css: {
    name: 'CSS',
    group: 'Markup, Config & Build',
    file: 'playground.css',
    code: cssCode,
    examples: { pattern: cssPatterns, rules: cssRules },
  },
  json: {
    name: 'JSON',
    group: 'Markup, Config & Build',
    file: 'playground.json',
    code: jsonCode,
    examples: { pattern: jsonPatterns, rules: jsonRules },
  },
  yaml: {
    name: 'YAML',
    group: 'Markup, Config & Build',
    file: 'playground.yml',
    code: yamlCode,
    examples: { pattern: yamlPatterns, rules: yamlRules },
  },
  toml: {
    name: 'TOML',
    group: 'Markup, Config & Build',
    file: 'playground.toml',
    code: tomlCode,
    examples: { pattern: tomlPatterns, rules: tomlRules },
  },
  make: {
    name: 'Make',
    group: 'Markup, Config & Build',
    file: 'Makefile',
    code: makeCode,
    examples: { pattern: makePatterns, rules: makeRules },
  },
  markdown: {
    name: 'Markdown',
    group: 'Markup, Config & Build',
    file: 'playground.md',
    code: markdownCode,
    examples: { pattern: markdownPatterns, rules: markdownRules },
  },
  embedded_template: {
    name: 'ERB / EJS',
    group: 'Markup, Config & Build',
    file: 'playground.erb',
    code: embeddedTemplateCode,
    examples: { pattern: embeddedTemplatePatterns, rules: embeddedTemplateRules },
  },
};
