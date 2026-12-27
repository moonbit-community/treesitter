///|
/// The code that `pattern` matches in `code`, in order.
fn matches(pattern : String, code : String) -> Array[String] raise {
  let tree = parse(code)
  assert_eq(tree.errors.length(), 0)
  let report = @lint.check_file(tree, [rule(pattern)])
  assert_eq(report.abandoned.length(), 0)
  report.findings.map(f => tree.source.text(f.start, f.end))
}

///|
fn parse(code : String) -> @lint.SyntaxTree {
  let grammar = @verilog.verilog.grammar_for_path("a.sv").unwrap()
  @lint.SyntaxTree::parse(@verilog.verilog, grammar, @utf8.encode(code)).unwrap()
}

///|
fn rule(pattern : String, fix? : String) -> @lint.Rule raise {
  {
    id: "test",
    message: "",
    severity: Error,
    language: @verilog.verilog,
    body: Search(Pattern(@lint.Pattern::compile(@verilog.verilog, pattern))),
    fix,
    fix_regex: None,
    metadata: Json::null(),
    paths: @lint.PathFilter::all(),
  }
}

///|
#callsite(autofill(loc))
fn check_file(
  pattern : String,
  code : String,
  expected : Array[String],
  loc~ : SourceLoc,
) -> Unit raise {
  @debug.assert_eq(matches(pattern, code), expected, loc~)
}

///|
#callsite(autofill(loc))
fn check_block(
  pattern : String,
  code : String,
  expected : Array[String],
  loc~ : SourceLoc,
) -> Unit raise {
  @debug.assert_eq(
    matches(pattern, "module t;\n  initial begin\n\{code}\n  end\nendmodule"),
    expected,
    loc~,
  )
}

///|
fn fixed(pattern : String, fix : String, code : String) -> String raise {
  let tree = parse(code)
  let report = @lint.check_file(tree, [rule(pattern, fix~)])
  @utf8.decode_lossy(@lint.apply_fixes(tree.source, report.findings).0)
}

///|
fn pattern_error(pattern : String) -> (String, Int32) {
  try @lint.Pattern::compile(@verilog.verilog, pattern) catch {
    PatternError(message~, offset~) => (message, offset)
  } noraise {
    _ => ("no error", -1)
  }
}

///|
test "language metadata" {
  assert_true(@verilog.verilog.is_named("verilog"))
  assert_true(@verilog.verilog.is_named("systemverilog"))
  assert_true(@verilog.verilog.is_named("sv"))
  assert_false(@verilog.verilog.is_named("vhdl"))
  assert_true(@verilog.verilog.grammar_for_path("alu.v") is Some(_))
  assert_true(@verilog.verilog.grammar_for_path("alu.sv") is Some(_))
  assert_true(@verilog.verilog.grammar_for_path("defs.vh") is Some(_))
  assert_true(@verilog.verilog.grammar_for_path("defs.svh") is Some(_))
  assert_true(@verilog.verilog.grammar_for_path("alu.vhd") is None)
}

///|
test "metavariables and expressions" {
  check_block("$X == $X", "if (a == a) y = 1;\nif (a == b) y = 0;", ["a == a"])
  // Comments and parentheses do not matter.
  check_block("$X == $X", "y = (a /* c */) == a;", ["(a /* c */) == a"])
  check_block("$_ == $_", "y = a == b;", ["a == b"])
  check_block("$A = $B;", "x = 1;\ny <= 2;", ["x = 1"])
  check_block("$A <= $B;", "x = 1;\ny <= 2;", ["y <= 2"])
  check_block("$A = $A + 1;", "cnt = cnt + 1;\ncnt = other + 1;", [
    "cnt = cnt + 1",
  ])
}

///|
test "system tasks and literals" {
  check_block(
    "$display(...);",
    "$display(\"hi\");\n$display(\"x=%d\", x);\n$write(\"a\");",
    ["$display(\"hi\")", "$display(\"x=%d\", x)"],
  )
  check_block("$display(\"...\");", "$display(\"hello\");\n$display(x);", [
    "$display(\"hello\")",
  ])
  check_block(
    "$display(\"=~/^ERR:/\");",
    "$display(\"ERR: bad\");\n$display(\"OK: good\");",
    ["$display(\"ERR: bad\")"],
  )
  check_block(
    "$display(\"$S\", \"$S\");",
    "$display(\"a\", \"a\");\n$display(\"a\", \"b\");",
    ["$display(\"a\", \"a\")"],
  )
  check_block("$random", "r = $random;\ns = $urandom;", ["$random"])
  check_block("$finish;", "$finish;\n$stop;", ["$finish"])
  // Numbers match by value.
  check_block("x = 100;", "x = 100;\nx = 1_00;\nx = 101;", [
    "x = 100", "x = 1_00",
  ])
}

///|
test "ellipsis and calls" {
  let code = "y = foo(1);\ny = foo(1, 2);\ny = foo(1, 2, 3);\ny = bar(1);"
  check_block("foo(...)", code, ["foo(1)", "foo(1, 2)", "foo(1, 2, 3)"])
  check_block("foo(1, ...)", code, ["foo(1)", "foo(1, 2)", "foo(1, 2, 3)"])
  check_block("foo(..., 3)", code, ["foo(1, 2, 3)"])
  check_block("foo($...ARGS, 3)", code, ["foo(1, 2, 3)"])
}

///|
test "statements, always blocks and case" {
  let code =
    #|module top (input logic clk, input logic d, output logic q, output logic y);
    #|  assign y = d;
    #|  always_ff @(posedge clk) begin
    #|    q <= d;
    #|  end
    #|  always_comb begin
    #|    case (d)
    #|      1'b0: y = 1'b1;
    #|      1'b1: y = 1'b0;
    #|      default: y = 1'b0;
    #|    endcase
    #|  end
    #|endmodule
  check_file("assign $LHS = $RHS;", code, ["assign y = d;"])
  check_file("always_ff @(posedge $CLK) begin\n  ...\nend", code, [
    "always_ff @(posedge clk) begin\n    q <= d;\n  end",
  ])
  // Case items match in any order.
  check_file("case ($X)\n  default: $Y = 1'b0;\nendcase", code, [
    "case (d)\n      1'b0: y = 1'b1;\n      1'b1: y = 1'b0;\n      default: y = 1'b0;\n    endcase",
  ])
  // Statement sequences inside begin..end.
  check_block("a = $X;\n...\nb = $X;", "a = 1;\nc = 2;\nb = 1;\nd = 3;", [
    "a = 1;\nc = 2;\nb = 1",
  ])
}

///|
test "autofix" {
  assert_eq(
    fixed(
      "$random", "$urandom", "module m; initial begin r = $random; end endmodule",
    ),
    "module m; initial begin r = $urandom; end endmodule",
  )
  assert_eq(
    fixed(
      "foo($...ARGS)", "bar($...ARGS)", "module m; initial begin y = foo(a, b); end endmodule",
    ),
    "module m; initial begin y = bar(a, b); end endmodule",
  )
}

///|
test "semgrep-inspired rules" {
  let yaml =
    #|rules:
    #|  - id: non-synthesizable-display
    #|    message: Remove `$display` debug call from synthesizable RTL
    #|    severity: INFO
    #|    languages: [verilog]
    #|    pattern: $display(...);
    #|  - id: blocking-in-always-ff
    #|    message: Use nonblocking assignment `<=` inside `always_ff`
    #|    severity: ERROR
    #|    languages: [verilog]
    #|    patterns:
    #|      - pattern: $LHS = $RHS;
    #|      - pattern-inside: |
    #|          always_ff @(posedge $CLK) begin
    #|            ...
    #|          end
    #|  - id: nonblocking-in-always-comb
    #|    message: Use blocking assignment `=` inside `always_comb`
    #|    severity: ERROR
    #|    languages: [verilog]
    #|    patterns:
    #|      - pattern: $LHS <= $RHS;
    #|      - pattern-inside: |
    #|          always_comb begin
    #|            ...
    #|          end
    #|  - id: legacy-random
    #|    message: Prefer `$urandom` over legacy `$random`
    #|    severity: WARNING
    #|    languages: [verilog]
    #|    pattern: $random
    #|  - id: self-equality
    #|    message: Comparing a signal with itself is always true
    #|    severity: WARNING
    #|    languages: [verilog]
    #|    pattern: $X == $X
  let code =
    #|module demo (
    #|  input  logic clk,
    #|  input  logic a,
    #|  input  logic b,
    #|  output logic q,
    #|  output logic y
    #|);
    #|  logic r;
    #|
    #|  always_ff @(posedge clk) begin
    #|    // ruleid: blocking-in-always-ff
    #|    q = a;
    #|    // ok: blocking-in-always-ff
    #|    r <= b;
    #|  end
    #|
    #|  always_comb begin
    #|    // ruleid: nonblocking-in-always-comb
    #|    y <= a & b;
    #|    // ok: nonblocking-in-always-comb
    #|    y = a | b;
    #|  end
    #|
    #|  initial begin
    #|    // ruleid: non-synthesizable-display
    #|    $display("a=%b", a);
    #|    // ruleid: legacy-random
    #|    r = $random;
    #|    // ok: legacy-random
    #|    r = $urandom;
    #|    // ruleid: self-equality
    #|    if (a == a) y = 1'b1;
    #|    // ok: self-equality
    #|    if (a == b) y = 1'b0;
    #|  end
    #|endmodule
  let file = @rules.load(yaml, [@verilog.verilog])
  @debug.assert_eq(file.errors, [])
  assert_eq(file.rules.length(), 5)
  let tree = parse(code)
  assert_eq(tree.errors.length(), 0)
  let report = @lint.check_file(tree, file.rules)
  assert_eq(report.abandoned.length(), 0)
  let ann = @lint.annotations(tree.source)
  for r in file.rules {
    @debug.assert_eq(
      @lint.compare_annotations(r.id, ann, tree.source, report.findings).length(),
      0,
    )
  }
}

///|
test "invalid patterns" {
  assert_true(
    pattern_error("if (").0 is "the pattern is not valid verilog code",
  )
  assert_true(pattern_error("").0 is "the pattern is empty")
  assert_true(pattern_error("// comment").0 is "the pattern is empty")
  assert_true(pattern_error("...").0 is "a pattern cannot be just an ellipsis")
  assert_true(
    pattern_error("a$X").0 is "a metavariable or `...` is used inside a token",
  )
}
