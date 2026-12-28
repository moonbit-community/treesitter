///|
fn eval_node(node : @treesitter.Node, source : StringView) -> Int32 raise {
  match node.kind() {
    "number" => @string.parse_int(node.string_text(source))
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
          match op.string_text(source) {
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
pub fn parse_and_eval(input : StringView) -> (String, Int32) raise {
  let parser = @treesitter.Parser()
  parser.set_language(language())
  guard parser.parse_string(input) is Some(tree) else { fail("parse failed") }
  let root = tree.root_node()
  (root.to_sexp(), eval_node(root, input))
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
