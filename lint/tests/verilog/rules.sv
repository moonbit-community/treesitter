module demo (
  input  logic clk,
  input  logic a,
  input  logic b,
  output logic q,
  output logic y
);
  logic r;

  always_ff @(posedge clk) begin
    // ruleid: blocking-in-always-ff
    q = a;
    // ok: blocking-in-always-ff
    r <= b;
  end

  always_comb begin
    // ruleid: nonblocking-in-always-comb
    y <= a & b;
    // ok: nonblocking-in-always-comb
    y = a | b;
  end

  initial begin
    // ruleid: non-synthesizable-display
    $display("a=%b", a);
    // ruleid: legacy-random
    r = $random;
    // ok: legacy-random
    r = $urandom;
    // ruleid: self-equality
    if (a == a) y = 1'b1;
    // ok: self-equality
    if (a == b) y = 1'b0;
  end
endmodule
