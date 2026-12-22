// YAML documents with the position of every node, for error messages.

///|
/// A position in a rule file, counted from 1.
#derive(Eq, Debug)
pub(all) struct Location {
  line : Int32
  column : Int32
}

///|
priv enum Value {
  /// A scalar, and its style.
  Scalar(String, @yaml.TScalarStyle)
  Sequence(Array[Node])
  Mapping(Array[(Node, Node)])
}

///|
priv struct Node {
  value : Value
  location : Location
}

///|
/// An open collection.
priv struct Frame {
  value : Value
  location : Location
  anchor : Int32
  mut key : Node?
}

///|
priv struct Builder {
  documents : Array[Node]
  stack : Array[Frame]
  anchors : Map[Int32, Node]
  mut error : (String, Location)?
}

///|
fn Builder::add(self : Builder, node : Node, anchor : Int32) -> Unit {
  if anchor > 0 {
    self.anchors[anchor] = node
  }
  match self.stack.last() {
    None => self.documents.push(node)
    Some({ value: Sequence(items), .. }) => items.push(node)
    Some({ value: Mapping(entries), .. } as frame) =>
      match frame.key {
        None => frame.key = Some(node)
        Some(key) => {
          if key.value is Scalar(name, _) &&
            entries
            .iter()
            .any(e => e.0.value is Scalar(other, _) && other == name) &&
            self.error is None {
            self.error = Some(("duplicate key `\{name}`", key.location))
          }
          entries.push((key, node))
          frame.key = None
        }
      }
    Some(_) => ()
  }
}

///|
impl @yaml.MarkedEventReceiver for Builder with fn on_event(self, event, mark) {
  let location = { line: mark.line, column: mark.col + 1, }
  match event {
    Scalar(value~, style~, id~, ..) =>
      self.add({ value: Scalar(value, style), location, }, id)
    SequenceStart(id~, ..) =>
      self.stack.push({ value: Sequence([]), location, anchor: id, key: None, })
    MappingStart(id~, ..) =>
      self.stack.push({ value: Mapping([]), location, anchor: id, key: None, })
    SequenceEnd | MappingEnd =>
      if self.stack.pop() is Some(frame) {
        self.add(
          { value: frame.value, location: frame.location, },
          frame.anchor,
        )
      }
    Alias(id~) =>
      match self.anchors.get(id) {
        Some(node) => self.add(node, 0)
        None =>
          if self.error is None {
            self.error = Some(("unknown alias", location))
          }
      }
    _ => ()
  }
}

///|
priv suberror LoadError {
  LoadError(String, Location)
}

///|
/// The documents of a YAML text.
fn parse_yaml(text : String) -> Array[Node] raise LoadError {
  let builder = { documents: [], stack: [], anchors: Map([]), error: None, }
  @yaml.Parser(text).load(builder, true) catch {
    YamlError(mark~, info~) =>
      raise LoadError("invalid YAML: \{info}", {
        line: mark.line,
        column: mark.col + 1,
      })
  }
  if builder.error is Some((message, location)) {
    raise LoadError(message, location)
  }
  builder.documents
}

///|
/// The most nodes the metadata of a rule can have, aliases expanded.
let max_metadata_nodes = 100000

///|
/// How deep it can be nested.
let max_metadata_depth = 100

///|
/// Whether a plain scalar is a number in JSON too, unlike `079` or `1.`.
fn is_json_number(text : String) -> Bool {
  text =~ re"^-?(0|[1-9][0-9]*)([.][0-9]+)?([eE][+\-]?[0-9]+)?$"
}

///|
/// Convert a node to JSON, giving plain scalars their type.
fn Node::to_json_value(
  self : Node,
  count : Ref[Int32],
  depth : Int32,
) -> Json raise LoadError {
  if depth > max_metadata_depth {
    raise LoadError("`metadata` is nested too deeply", self.location)
  }
  count.val += 1
  if count.val > max_metadata_nodes {
    raise LoadError("`metadata` is too large", self.location)
  }
  match self.value {
    Scalar(text, Plain) =>
      match text {
        "" | "~" | "null" | "Null" | "NULL" => Json::null()
        "true" | "True" | "TRUE" => Json::boolean(true)
        "false" | "False" | "FALSE" => Json::boolean(false)
        _ =>
          if is_json_number(text) {
            let number = @string.parse_double(text) catch {
              _ => return Json::string(text)
            }
            Json::number(number, repr=text)
          } else {
            Json::string(text)
          }
      }
    Scalar(text, _) => Json::string(text)
    Sequence(items) =>
      Json::array(items.map(i => i.to_json_value(count, depth + 1)))
    Mapping(entries) => {
      let object : Map[String, Json] = Map([])
      for entry in entries {
        object[entry.0.text("a key")] = entry.1.to_json_value(count, depth + 1)
      }
      Json::object(object)
    }
  }
}

///|
/// The text of a scalar.
fn Node::text(self : Node, what : String) -> String raise LoadError {
  match self.value {
    Scalar(text, _) => text
    _ => raise LoadError("\{what} must be a string", self.location)
  }
}

///|
fn Node::items(self : Node, what : String) -> Array[Node] raise LoadError {
  match self.value {
    Sequence(items) => items
    _ => raise LoadError("\{what} must be a list", self.location)
  }
}

///|
fn Node::entries(
  self : Node,
  what : String,
) -> Array[(String, Node, Location)] raise LoadError {
  match self.value {
    Mapping(entries) => entries.map(e => (e.0.text("a key"), e.1, e.0.location))
    _ => raise LoadError("\{what} must be a mapping", self.location)
  }
}
