// The normalized syntax tree patterns are matched against. It is an array of
// nodes in preorder, so that walking a subtree, comparing two of them and
// testing for containment need no recursion: the depth of the source never
// matters.

///|
priv struct SyntaxNode {
  /// The kind, after `Language::kind_classes`. Tokens have their text.
  kind : String
  /// The kind of the outermost node this one was reduced from, which tells
  /// `open_in` used as an expression from `open_in` being defined.
  outer_kind : String
  /// Only known where `Language::optional_fields` may name it.
  field : String
  /// The canonical text of a leaf.
  text : String?
  named : Bool
  /// An `ERROR` or missing node: matches nothing.
  error : Bool
  /// Has such a node as a child.
  broken : Bool
  start : Int32
  end : Int32
  /// The range with the parentheses around the node.
  outer_start : Int32
  outer_end : Int32
  /// The content of a string literal.
  content : (Int32, Int32)?
  children : Array[Int32]
  /// The last node of the subtree.
  mut last : Int32
  mut hash : Int32
}

///|
/// The syntax tree of a file or pattern, in the form patterns are matched on.
pub struct SyntaxTree {
  source : Source
  priv nodes : Array[SyntaxNode]
  priv by_outer_kind : Map[String, Array[Int32]]
  priv texts : Map[String, Unit]
  /// Maps an identifier/reference node index to the canonical literal node
  /// index of its propagated constant value (within the same file).
  priv constants : Map[Int32, Int32]
  /// Preorder-sorted indices of keys in `constants`.
  priv const_ref_indices : Array[Int32]
  /// Maps an identifier/reference node index to its resolved qualified import
  /// path segments (e.g. `sp` -> `["subprocess"]`).
  priv alias_refs : Map[Int32, Array[String]]
  /// Preorder-sorted indices of keys in `alias_refs`.
  priv alias_ref_indices : Array[Int32]
  /// Maps an identifier/reference node index to a shared persistent list of
  /// open module prefixes in scope.
  priv open_refs : Map[Int32, OpenEnv]
  /// Preorder-sorted indices of keys in `open_refs`.
  priv open_ref_indices : Array[Int32]
  /// The byte ranges that could not be parsed.
  errors : Array[(Int32, Int32)]
}

///|
/// A node of the tree-sitter tree.
priv struct RawNode {
  kind : String
  field : String
  named : Bool
  extra : Bool
  error : Bool
  missing : Bool
  start : Int32
  end : Int32
  children : Array[Int32]
}

///|
/// Copy a tree-sitter tree, without recursion.
fn raw_nodes(language : Language, tree : @treesitter.Tree) -> Array[RawNode] {
  let raw : Array[RawNode] = []
  let ancestors : Array[Int32] = []
  let cursor = tree.walk()
  while true {
    let node = cursor.node()
    let index = raw.length()
    let kind = node.kind()
    // Asking for the field takes time in proportion to the number of hidden
    // ancestors, which is large in long lists: do it only where it matters.
    let mut field = ""
    if ancestors.last() is Some(parent) {
      raw[parent].children.push(index)
      if language.optional_fields.contains(raw[parent].kind) {
        field = cursor.field_name().unwrap_or("")
      }
    }
    raw.push({
      kind: language.renamed_kinds.get_or_default(kind, kind),
      field,
      named: node.is_named(),
      extra: node.is_extra() && !node.is_error(),
      error: node.is_error(),
      missing: node.is_missing(),
      start: node.start_byte(),
      end: node.end_byte(),
      children: [],
    })
    if cursor.goto_first_child() {
      ancestors.push(index)
      continue
    }
    while !cursor.goto_next_sibling() {
      if !cursor.goto_parent() {
        return raw
      }
      ignore(ancestors.pop())
    }
  }
  raw
}

///|
/// The part of `start..end` that is not white space.
fn trimmed_range(bytes : Bytes, start : Int32, end : Int32) -> (Int32, Int32)? {
  fn is_space(byte : Byte) {
    byte is (b' ' | b'\t' | b'\r' | b'\n' | b'\x0c')
  }

  let mut start = start
  let mut end = end
  while start < end && is_space(bytes[start]) {
    start += 1
  }
  while end > start && is_space(bytes[end - 1]) {
    end -= 1
  }
  if start < end {
    Some((start, end))
  } else {
    None
  }
}

///|
/// Something still to be added to the normalized tree.
priv struct Pending {
  /// The index of the raw node, or -1 for text no raw node covers.
  raw : Int32
  parent : Int32
  start : Int32
  end : Int32
}

///|
/// Parse `bytes` and normalize its tree. `None` when the parser gives up.
pub fn SyntaxTree::parse(
  language : Language,
  grammar : @treesitter.Language,
  bytes : Bytes,
) -> SyntaxTree? {
  SyntaxTree::parse_with_options(language, grammar, bytes, analyze=true)
}

///|
fn SyntaxTree::parse_pattern(
  language : Language,
  grammar : @treesitter.Language,
  bytes : Bytes,
) -> SyntaxTree? {
  SyntaxTree::parse_with_options(language, grammar, bytes, analyze=false)
}

///|
fn SyntaxTree::parse_with_options(
  language : Language,
  grammar : @treesitter.Language,
  bytes : Bytes,
  analyze~ : Bool,
) -> SyntaxTree? {
  let parser = @treesitter.Parser()
  parser.set_language(grammar) catch {
    _ => return None
  }
  let source = Source(bytes)
  fn parse(text : Bytes) -> SyntaxTree? {
    guard parser.parse(text) is Some(tree) else { return None }
    Some(
      SyntaxTree::normalize(
        language,
        raw_nodes(language, tree),
        source,
        analyze~,
      ),
    )
  }

  guard parse(bytes) is Some(tree) else { return None }
  if !tree.errors.is_empty() &&
    without_soft_keywords(bytes, language.soft_keywords) is Some(text) &&
    parse(text) is Some(other) &&
    other.error_size() < tree.error_size() {
    return Some(other)
  }
  Some(tree)
}

///|
/// How much of the file could not be parsed: the number of errors, then bytes.
fn SyntaxTree::error_size(self : SyntaxTree) -> (Int32, Int32) {
  let mut size = 0
  for error in self.errors {
    size += error.1 - error.0
  }
  (self.errors.length(), size)
}

///|
/// The text to parse to read `keywords` as names: each is replaced by a name of
/// the same length, so that every offset stays. `None` when there is none.
fn without_soft_keywords(bytes : Bytes, keywords : Array[String]) -> Bytes? {
  fn is_name_byte(i : Int32) {
    i >= 0 &&
    i < bytes.length() &&
    bytes[i]
    is (b'a'..<=b'z'
    | b'A'..<=b'Z'
    | b'0'..<=b'9'
    | b'_'
    | b'\''
    | b'\x80'..<=b'\xff')
  }

  // Each with a last letter that makes a name the text does not have. Any other
  // name could be the end of a quoted string, as in `{name|...|name}`.
  let keywords = keywords.filter_map(word => {
    let word = @utf8.encode(word)
    let stem = word[:word.length() - 1]
    for last in b"xyzabcdefghijklmnopqrstuvw" {
      if bytes.find([..stem, last]) is None {
        break Some((word, last))
      }
    } nobreak {
      None
    }
  })
  let mut result = None
  for i in 0..<bytes.length() {
    // A quote before the word is that of a type variable.
    if !is_name_byte(i) || (is_name_byte(i - 1) && bytes[i - 1] != b'\'') {
      continue
    }
    for keyword in keywords {
      let (word, last) = keyword
      let end = i + word.length()
      if !is_name_byte(end) && bytes[i:].has_prefix(word) {
        let text = match result {
          Some(text) => text
          None => {
            let text = FixedArray::from_iter(bytes.iter())
            result = Some(text)
            text
          }
        }
        text[end - 1] = last
      }
    }
  }
  result.map(text => Bytes::from_array(text))
}

///|
fn SyntaxTree::normalize(
  language : Language,
  raw : Array[RawNode],
  source : Source,
  analyze~ : Bool,
) -> SyntaxTree {
  let bytes = source.bytes
  let nodes : Array[SyntaxNode] = []
  let errors = []
  for node in raw {
    if node.error || node.missing {
      // Nested error nodes add nothing to the outermost one.
      if !(errors.last() is Some((_, end)) &&
        node.end <= end &&
        node.start < end) {
        errors.push((node.start, node.end))
      }
    }
  }
  fn is_separator(node : RawNode) {
    !node.named && !node.missing && language.separators.contains(node.kind)
  }

  let pending : Array[Pending] = [
    { raw: 0, parent: -1, start: 0, end: bytes.length(), },
  ]
  while pending.pop() is Some(item) {
    let index = nodes.length()
    if item.parent >= 0 {
      nodes[item.parent].children.push(index)
    }
    if item.raw < 0 {
      nodes.push({
        kind: "#text",
        outer_kind: "#text",
        field: "",
        text: Some(source.text(item.start, item.end)),
        named: false,
        error: false,
        broken: false,
        start: item.start,
        end: item.end,
        outer_start: item.start,
        outer_end: item.end,
        content: None,
        children: [],
        last: index,
        hash: 0,
      })
      continue
    }
    let mut node = raw[item.raw]
    let field = node.field
    let mut outer_kind = ""
    let mut outer_range = None
    let mut children = []
    let mut content = None
    // Go down through the nodes that only wrap another one.
    while true {
      content = if node.error ||
        node.missing ||
        !node.named ||
        node.children.iter().any(i => raw[i].missing) {
        None
      } else {
        (language.string_content)(node.kind, bytes[node.start:node.end])
      }
      if content is Some(_) || language.atoms.contains(node.kind) {
        children = []
        break
      }
      children = node.children.filter(i => {
        !raw[i].extra && !is_separator(raw[i])
      })
      if node.error || node.missing {
        break
      }
      let only = if children.length() == 1 {
        Some(raw[children[0]])
      } else {
        None
      }
      if only is Some(child) &&
        child.named &&
        !child.error &&
        !child.missing &&
        (
          language.wrappers.contains(node.kind) ||
          // `a;` is `a`.
          language.sequences.contains(node.kind)
        ) {
        node = child
        continue
      }
      if language.parentheses.contains(node.kind) && children.length() == 3 {
        let first = raw[children[0]]
        let inner = raw[children[1]]
        let last = raw[children[2]]
        if !first.named &&
          !last.named &&
          !last.missing &&
          inner.named &&
          !inner.error {
          if outer_range is None {
            outer_range = Some((node.start, node.end))
          }
          outer_kind = ""
          node = inner
          continue
        }
      }
      if only is Some(child) &&
        child.named &&
        !child.error &&
        !child.missing &&
        child.end == node.end &&
        (
          child.start == node.start ||
          // `| A` is `A`.
          node.children
          .iter()
          .take_while(i => raw[i].start < child.start)
          .all(i => raw[i].extra || is_separator(raw[i]))
        ) {
        if outer_kind == "" {
          outer_kind = node.kind
        }
        node = child
        continue
      }
      break
    }
    if outer_kind == "" {
      outer_kind = node.kind
    }
    let failed = node.error || node.missing
    let prefix = match language.token_prefixes.get(node.kind) {
      Some(prefix) if !failed &&
        source.text(node.start, node.end).has_prefix(prefix) => prefix
      _ => ""
    }
    let start = node.start + prefix.length()
    // Comments and directives after the code are not part of it.
    let mut end = node.end
    for i in node.children.length()>..0 {
      let child = raw[node.children[i]]
      if !child.extra {
        if i + 1 < node.children.length() && child.end < end {
          end = child.end
        }
        break
      }
    }
    let leaf = children.is_empty() ||
      (
        node.named &&
        !failed &&
        children.length() == 1 &&
        children.iter().all(i => !raw[i].named && !raw[i].missing)
      )
    let text = if failed {
      None
    } else if content is Some((start, end)) {
      Some(source.text(node.start + start, node.start + end))
    } else if !node.named {
      Some(node.kind)
    } else if leaf {
      let text = if children.is_empty() {
        source.text(start, node.end)
      } else {
        // Tokens only: the space and comments between them do not count.
        children.map(i => raw[i].kind).join(" ")
      }
      Some((language.canonical_text)(node.kind, text))
    } else {
      None
    }
    let (outer_start, outer_end) = outer_range.unwrap_or((start, end))
    nodes.push({
      kind: language.kind_classes.get_or_default(node.kind, node.kind),
      outer_kind,
      field,
      text,
      named: node.named,
      error: failed,
      broken: children.iter().any(i => raw[i].error || raw[i].missing),
      start,
      end,
      outer_start,
      outer_end,
      content: content.map(c => (node.start + c.0, node.start + c.1)),
      children: [],
      last: index,
      hash: 0,
    })
    if leaf && !failed {
      continue
    }
    // The children in order, with the text that none of them covers.
    let next : Array[Pending] = []
    let mut position = node.start
    for i in node.children {
      let child = raw[i]
      if !failed &&
        child.start > position &&
        trimmed_range(bytes, position, child.start) is Some((start, end)) {
        next.push({ raw: -1, parent: index, start, end, })
      }
      if child.end > position {
        position = child.end
      }
      if !child.extra && !is_separator(child) {
        next.push({ raw: i, parent: index, start: 0, end: 0, })
      }
    }
    if !failed &&
      node.end > position &&
      trimmed_range(bytes, position, node.end) is Some((start, end)) {
      next.push({ raw: -1, parent: index, start, end, })
    }
    // The stack gives back the last one first.
    for i in next.length()>..0 {
      pending.push(next[i])
    }
  }
  let by_outer_kind : Map[String, Array[Int32]] = Map([])
  let texts : Map[String, Unit] = Map([])
  for i, node in nodes {
    match by_outer_kind.get(node.outer_kind) {
      Some(indices) => indices.push(i)
      None => by_outer_kind[node.outer_kind] = [i]
    }
    if node.text is Some(text) {
      texts[text] = ()
    }
  }
  for i in nodes.length()>..0 {
    let node = nodes[i]
    let mut hash = node.kind.hash() * 31 + node.text.hash()
    for child in node.children {
      hash = hash * 1000003 + nodes[child].hash
    }
    node.hash = hash
    if node.children.last() is Some(child) {
      node.last = nodes[child].last
    }
  }
  let (constants, alias_refs, open_refs) = if analyze {
    analyze_semantics(language, source, nodes, texts)
  } else {
    (Map([]), Map([]), Map([]))
  }
  let const_ref_indices = constants.keys().collect()
  const_ref_indices.sort()
  let alias_ref_indices = alias_refs.keys().collect()
  alias_ref_indices.sort()
  let open_ref_indices = open_refs.keys().collect()
  open_ref_indices.sort()
  {
    source,
    nodes,
    by_outer_kind,
    texts,
    constants,
    const_ref_indices,
    alias_refs,
    alias_ref_indices,
    open_refs,
    open_ref_indices,
    errors,
  }
}

///|
/// Whether two subtrees are the same code, ignoring layout, comments and
/// parentheses. `step` is called for every node compared.
fn[E : Error] SyntaxTree::same_code(
  self : SyntaxTree,
  a : Int32,
  b : Int32,
  step : () -> Unit raise E,
) -> Bool raise E {
  if a == b {
    return true
  }
  let nodes = self.nodes
  if nodes[a].hash != nodes[b].hash || nodes[a].last - a != nodes[b].last - b {
    return false
  }
  for i in 0..<=(nodes[a].last - a) {
    step()
    let x = nodes[a + i]
    let y = nodes[b + i]
    // In preorder, the kinds and numbers of children determine the tree.
    if x.error ||
      y.error ||
      x.kind != y.kind ||
      x.text != y.text ||
      x.children.length() != y.children.length() {
      return false
    }
  }
  true
}
