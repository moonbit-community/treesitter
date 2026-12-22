// Times the runtime through the public API, on source files given as
// arguments. From this directory, for each of native, js and wasm-gc:
//
//   moon run --release --target native . -- 15 all python FILE.py ocaml FILE.ml
//
// Every figure is the median of the rounds, with the minimum and maximum.

///|
let usage : String =
  #|usage: runtime <rounds> <operation> (<language> <file>)...
  #|languages: python, javascript, ocaml
  #|operations: parse, edit, walk, node, field, matches, tags, captures, or all

///|
/// A language with its highlights query, which has a pattern for most nodes, and
/// its tags query, which matches few.
fn language_and_queries(name : String) -> (@ts.Language, String, String)? {
  match name {
    "python" =>
      Some((@python.language(), @python.highlights_query, @python.tags_query))
    "javascript" =>
      Some(
        (
          @javascript.language(),
          @javascript.highlight_query,
          @javascript.tags_query,
        ),
      )
    "ocaml" =>
      Some(
        (@ocaml.language_ocaml(), @ocaml.highlights_query, @ocaml.tags_query),
      )
    _ => None
  }
}

///|
fn measure(label : String, rounds : Int32, f : () -> Int32) -> Unit {
  let times : Array[Double] = []
  // One round to warm up, whose result the others must repeat.
  let expected = f()
  for _ in 0..<rounds {
    let start = @bench.monotonic_clock_start()
    let count = f()
    times.push(@bench.monotonic_clock_end(start) / 1000.0)
    guard count == expected else { abort("\{label}: result changed") }
  }
  times.sort()
  let median = (times[(rounds - 1) / 2] + times[rounds / 2]) / 2.0
  let show = (t : Double) => {
    let hundredths = (t * 100.0).round().to_int()
    let fraction = (hundredths % 100).to_string().pad_start(2, '0')
    "\{hundredths / 100}.\{fraction}".pad_start(9, ' ')
  }
  println(
    "\{label.pad_end(24, ' ')}\{show(median)} ms  [\{show(times[0])},\{show(times[rounds - 1])}]  n=\{expected}",
  )
}

///|
fn point_at(text : Bytes, offset : Int32) -> @ts.Point {
  let mut row = 0
  let mut column = 0
  for i in 0..<offset {
    if text[i] == b'\n' {
      row += 1
      column = 0
    } else {
      column += 1
    }
  }
  { row, column, }
}

///|
/// Visit every node with a cursor, applying `f` to it at each one.
fn walk(tree : @ts.Tree, f : (@ts.TreeCursor) -> Int32) -> Int32 {
  let cursor = tree.walk()
  let mut count = 0
  for ;; {
    count += f(cursor)
    if cursor.goto_first_child() || cursor.goto_next_sibling() {
      continue
    }
    for ;; {
      if !cursor.goto_parent() {
        return count
      }
      if cursor.goto_next_sibling() {
        break
      }
    }
  }
}

///|
/// Insert one space at the start of the lines that hold `edits` evenly spaced
/// offsets, and delete each again, reparsing with the previous tree every time.
fn incremental(parser : @ts.Parser, text : Bytes, edits : Int32) -> () -> Int32 {
  let steps : Array[(Bytes, @ts.InputEdit)] = []
  for k in 0..<edits {
    let mut at = text.length() / (edits + 1) * (k + 1)
    while at > 0 && text[at - 1] != b'\n' {
      at -= 1
    }
    let start = point_at(text, at)
    let after : @ts.Point = { row: start.row, column: start.column + 1, }
    let changed = text[:at].to_owned() + b" " + text[at:].to_owned()
    steps.push(
      (
        changed,
        {
          start_byte: at,
          old_end_byte: at,
          new_end_byte: at + 1,
          start_position: start,
          old_end_position: start,
          new_end_position: after,
        },
      ),
    )
    steps.push(
      (
        text,
        {
          start_byte: at,
          old_end_byte: at + 1,
          new_end_byte: at,
          start_position: start,
          old_end_position: after,
          new_end_position: start,
        },
      ),
    )
  }
  let original = parser.parse(text).unwrap()
  () => {
    let mut tree = original.clone()
    for step in steps {
      tree.edit(step.1)
      tree = parser.parse(step.0, old_tree=tree).unwrap()
    }
    tree.root_node().descendant_count()
  }
}

///|
fn run(
  name : String,
  path : String,
  rounds : Int32,
  only : String,
) -> Unit raise {
  guard language_and_queries(name) is Some((language, highlights, tags)) else {
    println(usage)
    return
  }
  let text = @fs.read_file_to_bytes(path)
  println("\{name} \{path} (\{text.length()} bytes)")
  let parser = @ts.Parser::new()
  parser.set_language(language)
  let tree = parser.parse(text).unwrap()
  let query = @ts.Query::new(language, highlights)
  let tags = @ts.Query::new(language, tags)
  let measure = (operation : String, label : String, f : () -> Int32) => {
    if only == "all" || only == operation {
      measure("  \{label}", rounds, f)
    }
  }
  measure("parse", "parse", () => {
    parser.parse(text).unwrap().root_node().descendant_count()
  })
  if only == "all" || only == "edit" {
    measure("edit", "20 edits + reparses", incremental(parser, text, 10))
  }
  measure("walk", "walk", () => walk(tree, _ => 1))
  measure("node", "walk + node", () => {
    walk(tree, cursor => cursor.node().kind_id() & 1)
  })
  measure("field", "walk + field_name", () => {
    walk(tree, cursor => if cursor.field_name() is Some(_) { 1 } else { 0 })
  })
  measure("matches", "query matches", () => {
    @ts.QueryCursor::new().matches(query, tree.root_node(), text).iter().count()
  })
  measure("tags", "sparse query matches", () => {
    @ts.QueryCursor::new().matches(tags, tree.root_node(), text).iter().count()
  })
  measure("captures", "query captures", () => {
    @ts.QueryCursor::new()
    .captures(query, tree.root_node(), text)
    .iter()
    .count()
  })
}

///|
fn main raise {
  // The program's name and an even number of arguments, after Node's own name
  // when run by it.
  let args = @env.args()
  if args.length() % 2 == 0 {
    ignore(args.remove(0))
  }
  let operations = [
    "parse", "edit", "walk", "node", "field", "matches", "tags", "captures", "all",
  ]
  guard args.length() >= 5 && operations.contains(args[2]) else {
    println(usage)
    return
  }
  let rounds = @string.parse_int(args[1])
  guard rounds > 0 else {
    println(usage)
    return
  }
  for i = 3; i < args.length(); i = i + 2 {
    run(args[i], args[i + 1], rounds, args[2])
  }
}
