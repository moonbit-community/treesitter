// Lossless raw CST snapshot and per-language flow adapter registration.
//
// `FlowTree` preserves raw node kinds (before `Language::renamed_kinds`),
// original child order, anonymous tokens (such as `;` and `..`), optional
// field names for configured parents, and bidirectional raw <-> normalized
// mappings without disturbing syntactic search matching.

///|
priv struct FlowRawNode {
  raw_kind : String
  field : String?
  named : Bool
  extra : Bool
  error : Bool
  missing : Bool
  start : Int32
  end : Int32
  children : Array[Int32]
}

///|
/// A read-only lossless CST view of a parsed file for flow lowering.
pub struct FlowTree {
  source : Source
  priv nodes : Array[FlowRawNode]
  /// Maps each raw CST node index to its normalized `SyntaxTree` node index,
  /// or `-1` when the raw node has no normalized counterpart.
  priv raw_to_normalized : Array[Int32]
  /// Maps each normalized `SyntaxTree` node index to its originating raw CST
  /// node index, or `-1` for synthetic `#text` nodes.
  priv normalized_to_raw : Array[Int32]
}

///|
pub fn FlowTree::length(self : FlowTree) -> Int32 {
  self.nodes.length()
}

///|
pub fn FlowTree::kind(self : FlowTree, id : Int32) -> String {
  self.nodes[id].raw_kind
}

///|
pub fn FlowTree::text(self : FlowTree, id : Int32) -> String {
  let node = self.nodes[id]
  self.source.text(node.start, node.end)
}

///|
pub fn FlowTree::start(self : FlowTree, id : Int32) -> Int32 {
  self.nodes[id].start
}

///|
pub fn FlowTree::end(self : FlowTree, id : Int32) -> Int32 {
  self.nodes[id].end
}

///|
pub fn FlowTree::origin(self : FlowTree, id : Int32) -> Origin {
  let node = self.nodes[id]
  { raw: id, start: node.start, end: node.end, }
}

///|
pub fn FlowTree::children(self : FlowTree, id : Int32) -> Array[Int32] {
  self.nodes[id].children
}

///|
pub fn FlowTree::named_children(self : FlowTree, id : Int32) -> Array[Int32] {
  self.nodes[id].children.filter(c => {
    let n = self.nodes[c]
    n.named && !n.extra
  })
}

///|
pub fn FlowTree::non_extra_children(
  self : FlowTree,
  id : Int32,
) -> Array[Int32] {
  self.nodes[id].children.filter(c => !self.nodes[c].extra)
}

///|
pub fn FlowTree::field(self : FlowTree, id : Int32, name : String) -> Int32? {
  for child in self.nodes[id].children {
    if self.nodes[child].field == Some(name) {
      return Some(child)
    }
  }
  None
}

///|
pub fn FlowTree::fields(
  self : FlowTree,
  id : Int32,
  name : String,
) -> Array[Int32] {
  self.nodes[id].children.filter(child => self.nodes[child].field == Some(name))
}

///|
pub fn FlowTree::is_named(self : FlowTree, id : Int32) -> Bool {
  self.nodes[id].named
}

///|
pub fn FlowTree::is_extra(self : FlowTree, id : Int32) -> Bool {
  self.nodes[id].extra
}

///|
pub fn FlowTree::is_error(self : FlowTree, id : Int32) -> Bool {
  self.nodes[id].error
}

///|
pub fn FlowTree::is_missing(self : FlowTree, id : Int32) -> Bool {
  self.nodes[id].missing
}

///|
pub fn FlowTree::normalized(self : FlowTree, id : Int32) -> Int32? {
  let mapped = self.raw_to_normalized[id]
  if mapped >= 0 {
    Some(mapped)
  } else {
    None
  }
}

///|
pub fn FlowTree::raw_of_normalized(self : FlowTree, norm_id : Int32) -> Int32? {
  if norm_id < 0 || norm_id >= self.normalized_to_raw.length() {
    return None
  }
  let mapped = self.normalized_to_raw[norm_id]
  if mapped >= 0 {
    Some(mapped)
  } else {
    None
  }
}

///|
/// Per-language adapter that lowers a `FlowTree` into language-agnostic
/// `FlowProgram` procedures for intraprocedural CFG and taint analysis.
pub(all) struct FlowAdapter {
  /// Raw parent kinds for which Tree-sitter field names should be collected
  /// during parsing (empty for field-less grammars like MoonBit).
  field_parents : Map[String, Unit]
  /// Lower the file's `FlowTree` into procedures via `FlowBuilder`.
  lower : (FlowTree, FlowBuilder) -> Unit
}

///|
let flow_adapters : Map[String, FlowAdapter] = Map([])

///|
/// Register a `FlowAdapter` for a language by its canonical `Language::name`.
pub fn register_flow_adapter(
  language_name : String,
  adapter : FlowAdapter,
) -> Unit {
  flow_adapters[language_name] = adapter
}

///|
/// Whether this language has a registered `FlowAdapter` and supports
/// `mode: taint`.
pub fn Language::supports_taint(self : Language) -> Bool {
  flow_adapters.contains(self.name)
}

///|
fn flow_adapter_for(language : Language) -> FlowAdapter? {
  flow_adapters.get(language.name)
}
