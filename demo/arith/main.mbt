///|
fn node_text(node : @treesitter.Node, source : Bytes) -> String {
  @utf8.decode_lossy(source[node.start_byte():node.end_byte()])
}

///|
fn eval_node(node : @treesitter.Node, source : Bytes) -> Int32 raise {
  match node.kind() {
    "number" => @string.parse_int(node_text(node, source))
    "expr" =>
      match
        (
          node.child_by_field_name("left"),
          node.child_by_field_name("op"),
          node.child_by_field_name("right"),
        ) {
        (Some(lhs), Some(op), Some(rhs)) => {
          let l = eval_node(lhs, source)
          let r = eval_node(rhs, source)
          match node_text(op, source) {
            "+" => l + r
            "-" => l - r
            "*" => l * r
            "/" => l / r
            other => fail("unknown operator: \{other}")
          }
        }
        _ =>
          match node.named_child(0) {
            Some(child) => eval_node(child, source)
            None => fail("empty expr")
          }
      }
    other => fail("unexpected node: \{other}")
  }
}

///|
pub fn parse_and_eval(input : String) -> (String, Int32) raise {
  let parser = @treesitter.Parser()
  parser.set_language(language())
  let source = @utf8.encode(input)
  guard parser.parse(source) is Some(tree) else { fail("parse failed") }
  let root = tree.root_node()
  (root.to_sexp(), eval_node(root, source))
}

///|
fn main {
  let samples = ["1 + 2 * (3 + 4)", "10 - 3 - 2", "(20 / 4) * (2 + 3)"]
  for sample in samples {
    let (sexp, value) = parse_and_eval(sample)
    println("\{sample} = \{value}")
    println("  CST: \{sexp}")
  }
}
