// Matching a pattern against the nodes of a file. The matcher backtracks over
// the ways `...` can be placed and calls a continuation for each solution.
// It recurses on the pattern only, and every step counts towards a budget.

///|
/// The rule took more steps on the file than allowed.
#derive(Debug)
pub(all) suberror BudgetExceeded {
  BudgetExceeded
}

///|
/// The number of steps left.
struct Budget {
  mut steps : Int32
}

///|
pub fn Budget::Budget(steps : Int32) -> Budget {
  { steps, }
}

///|
fn Budget::step(self : Budget) -> Unit raise BudgetExceeded {
  self.steps -= 1
  if self.steps < 0 {
    raise BudgetExceeded
  }
}

///|
fn Budget::charge(self : Budget, steps : Int32) -> Unit raise BudgetExceeded {
  self.steps -= steps
  if self.steps < 0 {
    raise BudgetExceeded
  }
}

///|

///|
/// A composed byte-offset mapping from an embedded syntax tree's coordinates to
/// its enclosing tree's coordinates. `Parent(inner)` marks coordinates that
/// already live in the parent tree (one frame up, e.g. from an outer binding
/// seeded into a reparsed sub-tree) so lifting up one level unwraps `Parent`
/// instead of re-indexing through the sub-tree's table.
priv enum OffsetMap {
  Identity
  Step(Array[Int32], OffsetMap)
  Parent(OffsetMap)
}

///|
fn OffsetMap::at(self : OffsetMap, pos : Int32) -> Int32 {
  match self {
    Identity => pos
    Parent(inner) => inner.at(pos)
    Step(table, inner) => {
      let p = inner.at(pos)
      if p >= 0 && p < table.length() {
        table[p]
      } else if !table.is_empty() {
        table[table.length() - 1]
      } else {
        0
      }
    }
  }
}

///|
fn OffsetMap::is_parent(self : OffsetMap) -> Bool {
  match self {
    Parent(_) => true
    _ => false
  }
}

///|
fn OffsetMap::wrap_parent(self : OffsetMap, table : Array[Int32]) -> OffsetMap {
  match self {
    Parent(inner) => inner
    _ => Step(table, self)
  }
}

///|
priv enum Bound {
  Node(Int32)
  Nodes(ArrayView[Int32])
  /// String content captured by `"$X"`, carrying the originating string literal
  /// node index so embedded parsing knows the exact host literal syntax.
  Content(String, Int32)
  /// A binding lifted from a re-parsed embedded syntax tree.
  /// `bytes` is a zero-copy slice into the embedded tree's source bytes, and
  /// `(text_base, offsets)` maps byte index `i` of `bytes` to `offsets.at(text_base + i)`
  /// in the enclosing tree's coordinates. When the embedded node was a string
  /// literal (or string-content capture), `content` holds its zero-copy
  /// unquoted bytes, base offset in `offsets`, and escape flag.
  Embedded(
    bytes~ : BytesView,
    text_base~ : Int32,
    offsets~ : OffsetMap,
    content~ : (BytesView, Int32, Bool)?,
  )
}

///|
/// What a metavariable stands for.
pub struct Binding {
  priv bound : Bound
  start : Int32
  end : Int32
  /// The range with the parentheses around the code.
  outer_start : Int32
  outer_end : Int32
}

///|
fn SyntaxTree::binding_bytes(self : SyntaxTree, binding : Binding) -> BytesView {
  match binding.bound {
    Embedded(bytes~, ..) => bytes
    _ => self.source.bytes[binding.start:binding.end]
  }
}

///|
/// Whether two metavariables of the same name are bound to the same code.
fn SyntaxTree::same_binding(
  self : SyntaxTree,
  a : Binding,
  b : Binding,
  budget : Budget,
) -> Bool raise BudgetExceeded {
  match (a.bound, b.bound) {
    (Node(x), Node(y)) => self.same_code(x, y, () => budget.step())
    (Content(x, _), Content(y, _)) => x == y
    (Embedded(bytes=x, ..), Embedded(bytes=y, ..)) => x == y
    (Embedded(bytes=x, ..), _) => x == self.binding_bytes(b)
    (_, Embedded(bytes=y, ..)) => self.binding_bytes(a) == y
    (Nodes(xs), Nodes(ys)) => {
      if xs.length() != ys.length() {
        return false
      }
      for i, x in xs {
        if !self.same_code(x, ys[i], () => budget.step()) {
          return false
        }
      }
      true
    }
    _ => false
  }
}

///|
/// A match of a pattern: the range it covers and what it bound.
priv struct Match {
  start : Int32
  end : Int32
  bindings : Map[String, Binding]
}

///|
priv struct Matcher {
  language : Language
  tree : SyntaxTree
  budget : Budget
  /// The metavariables bound so far, the last one on top.
  bindings : Array[(String, Binding)]
}

///|
/// What to do with a solution; returns whether to stop looking for others.
type Continuation = () -> Bool raise BudgetExceeded

///|
/// Whether the code is a name, maybe in a module. It never needs parentheses,
/// and may be where they are not allowed, as in `fun x -> ...`. A field is not
/// a name: `!(r.x)` is not `!r.x`.
fn Matcher::is_name(self : Matcher, binding : Binding) -> Bool {
  let bytes = self.tree.source.bytes
  let mut segment = binding.start
  for i in binding.start..<binding.end {
    match bytes[i] {
      b'.' => {
        if !(bytes[segment] is (b'A'..<=b'Z')) {
          return false
        }
        segment = i + 1
      }
      b'a'..<=b'z'
      | b'A'..<=b'Z'
      | b'0'..<=b'9'
      | b'_'
      | b'\''
      | b'\x80'..<=b'\xff' => ()
      _ => return false
    }
  }
  true
}

///|
fn Matcher::bind(
  self : Matcher,
  name : String,
  binding : Binding,
  k : Continuation,
) -> Bool raise BudgetExceeded {
  if name == "$_" {
    return k()
  }
  let binding = if binding.outer_start < binding.start && self.is_name(binding) {
    { ..binding, outer_start: binding.start, outer_end: binding.end, }
  } else {
    binding
  }
  for i, entry in self.bindings {
    if entry.0 == name {
      let bound = entry.1
      if !self.tree.same_binding(bound, binding, self.budget) {
        return false
      }
      if bound.outer_start < bound.start || binding.outer_start == binding.start {
        return k()
      }
      // A fix needs the parentheses if one of the places does.
      self.bindings[i] = (
        name,
        {
          ..bound,
          outer_start: binding.outer_start,
          outer_end: binding.outer_end,
        },
      )
      let stop = k()
      self.bindings[i] = entry
      return stop
    }
  }
  self.bindings.push((name, binding))
  let stop = k()
  ignore(self.bindings.pop())
  stop
}

///|
fn Matcher::node(
  self : Matcher,
  pattern : PatternNode,
  index : Int32,
  k : Continuation,
) -> Bool raise BudgetExceeded {
  self.budget.step()
  let mut inner = index
  while self.constrained(pattern, self.tree.nodes[inner]) is Some(next) {
    self.budget.step()
    inner = next
  }
  let index = inner
  let node = self.tree.nodes[index]
  if node.error {
    return false
  }
  match pattern {
    // A labelled argument is not an expression.
    Metavariable(name) =>
      node.named &&
      !self.language.calls.labeled_arguments.contains(node.kind) &&
      self.bind(
        name,
        {
          bound: Node(index),
          start: node.start,
          end: node.end,
          outer_start: node.outer_start,
          outer_end: node.outer_end,
        },
        k,
      )
    KindMetavariable(name, kind) =>
      node.kind == kind && self.node(Metavariable(name), index, k)
    AnyString => node.content is Some(_) && k()
    StringRegex(regex) =>
      node.content is Some((start, end)) &&
      regex.is_match(self.tree.source.bytes[start:end]) &&
      k()
    StringMetavariable(name) =>
      node.content is Some((start, end)) &&
      self.bind(
        name,
        {
          bound: Content(node.text.unwrap_or(""), index),
          start,
          end,
          outer_start: start,
          outer_end: end,
        },
        k,
      )
    // Outside a list, as a list of one.
    Ellipsis => node.named && k()
    EllipsisMetavariable(name) =>
      node.named && self.bind_nodes(name, [index][:], node.start, k)
    Deep(inner) =>
      node.named &&
      !self.language.calls.labeled_arguments.contains(node.kind) &&
      self.deep(inner, index, k)
    Tree(tree) => self.subtree(tree, index, k)
  }
}

///|
/// Match `<... inner ...>` against `index` by finding any match of `inner`
/// anywhere within the subtree `index..=nodes[index].last`.
fn Matcher::deep(
  self : Matcher,
  inner : Pattern,
  index : Int32,
  k : Continuation,
) -> Bool raise BudgetExceeded {
  let nodes = self.tree.nodes
  let last = nodes[index].last
  for r, root in inner.roots {
    if inner.required[r].iter().any(text => !self.tree.texts.contains(text)) {
      continue
    }
    match root {
      One(pat) =>
        match pat {
          Tree(root_tree) => {
            let candidates = self.tree.by_outer_kind.get_or_default(
              root_tree.outer_kind,
              [],
            )
            // Binary search for the first candidate >= index.
            let mut lo = 0
            let mut hi = candidates.length()
            while lo < hi {
              let mid = lo + (hi - lo) / 2
              if candidates[mid] < index {
                lo = mid + 1
              } else {
                hi = mid
              }
            }
            let mut pos = lo
            while pos < candidates.length() && candidates[pos] <= last {
              self.budget.step()
              let sub = candidates[pos]
              pos += 1
              if self.constrained(pat, nodes[sub]) is Some(_) {
                continue
              }
              if self.node(pat, sub, k) {
                return true
              }
            }
          }
          _ =>
            for sub in index..<=last {
              self.budget.step()
              let node = nodes[sub]
              if self.language.wrappers.contains(node.kind) {
                continue
              }
              if self.constrained(pat, node) is Some(_) {
                continue
              }
              if self.node(pat, sub, k) {
                return true
              }
            }
        }
      Window(patterns, whole_file~) => {
        let leading = patterns[0] is Ellipsis
        let trailing = patterns.last() is Some(Ellipsis)
        let core = patterns[if leading {
          1
        } else {
          0
        }:patterns.length() - (if trailing { 1 } else { 0 })].to_owned()
        let shortest = core.iter().filter(p => !p.is_ellipsis()).count()
        let mut stopped = false
        fn on_window(_s : Int32, _e : Int32) -> Bool raise BudgetExceeded {
          if stopped {
            return true
          }
          if k() {
            stopped = true
            true
          } else {
            false
          }
        }

        for sub in index..<=last {
          if stopped {
            return true
          }
          self.budget.step()
          let node = nodes[sub]
          if (node.broken && sub != 0) ||
            node.children.length() < shortest ||
            !self.language.sequences.contains(node.kind) {
            continue
          }
          let children = node.children.filter(i => {
            nodes[i].named || nodes[i].error
          })
          self.windows(
            core,
            children,
            leading,
            trailing,
            false,
            on_window,
            stop_all=true,
          )
        }
        if stopped {
          return true
        }
        if whole_file &&
          shortest <= 1 &&
          nodes[index].named &&
          !nodes[index].error &&
          !self.language.wrappers.contains(nodes[index].kind) &&
          !self.language.sequences.contains(nodes[index].kind) {
          self.windows(
            core,
            [index],
            leading,
            trailing,
            false,
            on_window,
            stop_all=true,
          )
          if stopped {
            return true
          }
        }
      }
    }
  }
  false
}

///|
/// The code without its type, if `node` is `(e : t)` and the pattern is not
/// about types. A metavariable stands for all of it.
fn Matcher::constrained(
  self : Matcher,
  pattern : PatternNode,
  node : SyntaxNode,
) -> Int32? {
  match pattern {
    Tree(tree) if tree.kind != node.kind => ()
    AnyString | StringRegex(_) | StringMetavariable(_) => ()
    _ => return None
  }
  self.without_type(node)
}

///|
/// The code `e` in `(e : t)`.
fn Matcher::without_type(self : Matcher, node : SyntaxNode) -> Int32? {
  if node.broken || !self.language.type_constraints.contains(node.kind) {
    return None
  }
  node.children.iter().find_first(i => self.tree.nodes[i].named)
}

///|
fn Matcher::bind_nodes(
  self : Matcher,
  name : String,
  indices : ArrayView[Int32],
  empty_at : Int32,
  k : Continuation,
) -> Bool raise BudgetExceeded {
  let (start, end) = match (indices.get(0), indices.last()) {
    (Some(first), Some(last)) =>
      (self.tree.nodes[first].outer_start, self.tree.nodes[last].outer_end)
    _ => (empty_at, empty_at)
  }
  self.bind(
    name,
    { bound: Nodes(indices), start, end, outer_start: start, outer_end: end, },
    k,
  )
}

///|
fn Matcher::subtree(
  self : Matcher,
  pattern : PatternTree,
  index : Int32,
  k : Continuation,
) -> Bool raise BudgetExceeded {
  let node = self.tree.nodes[index]
  if node.kind != pattern.kind || node.text != pattern.text || node.broken {
    return false
  }
  if pattern.text is Some(_) {
    return k()
  }
  let nodes = self.tree.nodes
  let mut children = node.children
  if !pattern.ignored.is_empty() || !pattern.ignored_fields.is_empty() {
    children = children.filter(i => {
      let child = nodes[i]
      !pattern.ignored.iter().any(kind => child.was_kind(kind)) &&
      !pattern.ignored_fields.contains(child.field)
    })
  }
  if pattern.arguments is Some(arguments) {
    return self.call(pattern, arguments, children, node.end, k)
  }
  if pattern.unordered_kind is Some(kind) {
    let candidates = children.filter(i => nodes[i].kind == kind)
    children = children.filter(i => nodes[i].kind != kind)
    return self.siblings(pattern.children, children, node.end, () => {
      self.any_order(
        pattern.unordered,
        0,
        candidates,
        Array::make(candidates.length(), false),
        k,
      )
    })
  }
  self.siblings(
    pattern.children,
    children,
    node.end,
    nonempty_ellipsis=pattern.nonempty_ellipsis,
    k,
  )
}

///|
/// Patterns to match against all the nodes of a list, in order.
priv struct Siblings {
  patterns : Array[PatternNode]
  nodes : Array[Int32]
  /// Where the list ends in the file.
  end : Int32
  /// `...` stands for one node at least.
  nonempty_ellipsis : Bool
  /// The index of the last `...`, or -1.
  last_ellipsis : Int32
  /// How many nodes the last `...` and what is before it cover.
  last_end : Int32
  /// The last keyword among these nodes, or -1.
  last_keyword : Int32
}

///|
/// Match `patterns` against all of `nodes`.
fn Matcher::siblings(
  self : Matcher,
  patterns : Array[PatternNode],
  nodes : Array[Int32],
  end : Int32,
  nonempty_ellipsis~ : Bool = false,
  k : Continuation,
) -> Bool raise BudgetExceeded {
  let mut last_ellipsis = patterns.length() - 1
  while last_ellipsis >= 0 && !patterns[last_ellipsis].is_ellipsis() {
    last_ellipsis -= 1
  }
  let last_end = nodes.length() - (patterns.length() - 1 - last_ellipsis)
  let mut last_keyword = -1
  if last_ellipsis >= 0 {
    if last_end < 0 {
      return false
    }
    last_keyword = last_end - 1
    while last_keyword >= 0 && self.tree.nodes[nodes[last_keyword]].named {
      last_keyword -= 1
    }
  } else if patterns.length() != nodes.length() {
    return false
  }
  self.siblings_from(
    {
      patterns,
      nodes,
      end,
      nonempty_ellipsis,
      last_ellipsis,
      last_end,
      last_keyword,
    },
    0,
    0,
    k,
  )
}

///|
/// Match the patterns from the `i`th on against the nodes from the `j`th on.
fn Matcher::siblings_from(
  self : Matcher,
  siblings : Siblings,
  i : Int32,
  j : Int32,
  k : Continuation,
) -> Bool raise BudgetExceeded {
  let { patterns, nodes, .. } = siblings
  if i == patterns.length() {
    return j == nodes.length() && k()
  }
  let pattern = patterns[i]
  if !pattern.is_ellipsis() {
    return j < nodes.length() &&
      self.node(pattern, nodes[j], () => {
        self.siblings_from(siblings, i + 1, j + 1, k)
      })
  }
  // The nodes from `j` until `next`.
  fn skip(next : Int32) -> Bool raise BudgetExceeded {
    self.budget.step()
    let rest = () => self.siblings_from(siblings, i + 1, next, k)
    if pattern is EllipsisMetavariable(name) {
      let at = if next < nodes.length() {
        self.tree.nodes[nodes[next]].outer_start
      } else {
        siblings.end
      }
      self.bind_nodes(name, nodes[j:next], at, rest)
    } else {
      rest()
    }
  }

  let mut next = if siblings.nonempty_ellipsis { j + 1 } else { j }
  if i == siblings.last_ellipsis {
    // What is after the last `...` has a fixed length.
    return next <= siblings.last_end &&
      siblings.last_keyword < j &&
      skip(siblings.last_end)
  }
  if next > nodes.length() || (next > j && !self.tree.nodes[nodes[j]].named) {
    return false
  }
  // Try every number of nodes, but never go past a keyword.
  while !skip(next) {
    if next < nodes.length() && self.tree.nodes[nodes[next]].named {
      next += 1
    } else {
      return false
    }
  }
  true
}

///|
/// Match every one of `patterns[i:]` with a different node.
fn Matcher::any_order(
  self : Matcher,
  patterns : Array[PatternNode],
  i : Int32,
  nodes : Array[Int32],
  used : Array[Bool],
  k : Continuation,
) -> Bool raise BudgetExceeded {
  if i == patterns.length() {
    return k()
  }
  for j, index in nodes {
    self.budget.step()
    if !used[j] {
      used[j] = true
      let stop = self.node(patterns[i], index, () => {
        self.any_order(patterns, i + 1, nodes, used, k)
      })
      used[j] = false
      if stop {
        return true
      }
    }
  }
  false
}

///|
priv struct LabeledArgument {
  index : Int32
  label : Int32
  value : Int32?
  optional : Bool
  typed : Bool
}

///|
/// The labelled argument that a node is, if it is one.
fn SyntaxTree::labeled_argument(
  self : SyntaxTree,
  language : Language,
  index : Int32,
) -> LabeledArgument? {
  let calls = language.calls
  let nodes = self.nodes
  let node = nodes[index]
  guard calls.labeled_arguments.contains(node.kind) && !node.broken else {
    return None
  }
  // The label itself, or the node around it and a mark: `x?`.
  fn label_in(i : Int32) -> Int32? {
    let child = nodes[i]
    if child.kind_is(language, calls.label) {
      Some(i)
    } else if child.kind == calls.optional_marker {
      child.children.get(0)
    } else {
      None
    }
  }

  let children = node.children
  guard children.search_by(i => label_in(i) is Some(_)) is Some(at) &&
    label_in(children[at]) is Some(label) else {
    return None
  }
  // What follows the label: the value of `~x:value`, or the type of
  // `~(x : type)`, which ends with a parenthesis.
  let last = children.length() - (if at > 1 { 2 } else { 1 })
  Some({
    index,
    label,
    value: if at < last && nodes[children[last]].named {
      Some(children[last])
    } else {
      None
    },
    optional: node.kind == calls.optional_marker ||
    nodes[children[0]].kind == calls.optional_marker,
    typed: at > 1,
  })
}

///|
/// Match a call. Labelled arguments match by name, wherever they are; the
/// others match in order and in number.
fn Matcher::call(
  self : Matcher,
  pattern : PatternTree,
  arguments : PatternArguments,
  children : Array[Int32],
  end : Int32,
  k : Continuation,
) -> Bool raise BudgetExceeded {
  let callee = arguments.callee
  if children.length() < callee.length() {
    return false
  }
  let rest = children[callee.length():]
  let nodes = self.tree.nodes
  let positional = []
  let labeled = []
  for index in rest {
    self.budget.step()
    if self.language.calls.labeled_arguments.contains(nodes[index].kind) &&
      nodes[index].broken {
      return false
    }
    match self.tree.labeled_argument(self.language, index) {
      Some(argument) => labeled.push(argument)
      None => positional.push(index)
    }
  }
  if pattern.is_constructor {
    // `C $X` has one argument, `C (1, 2)` has two.
    if arguments.positional is [Metavariable(_)] &&
      positional is [argument] &&
      nodes[argument].kind == self.language.calls.tuple {
      return false
    }
  }
  if labeled.length() < arguments.labeled.length() {
    return false
  }
  let before = children[:callee.length()].to_owned()
  self.siblings(callee, before, end, () => {
    let used = Array::make(labeled.length(), false)
    self.labels(arguments, 0, labeled, used, () => {
      if !arguments.records_rest {
        return self.siblings(arguments.positional, positional, end, k)
      }
      // `$...ARGS` also stands for the labelled arguments that are left.
      let left = rest.filter(index => {
        !labeled
        .iter()
        .zip(used.iter())
        .any(entry => entry.0.index == index && entry.1)
      })
      self.siblings(arguments.positional, left, end, () => {
        self.are_contiguous(arguments.positional) && k()
      })
    })
  })
}

///|
/// Whether what each `$...ARGS` of a call stands for can be copied: it cannot
/// leave out an argument in the middle.
fn Matcher::are_contiguous(
  self : Matcher,
  positional : Array[PatternNode],
) -> Bool {
  let nodes = self.tree.nodes
  for pattern in positional {
    guard pattern is EllipsisMetavariable(name) else { continue }
    for entry in self.bindings {
      if entry.0 == name && entry.1.bound is Nodes(indices) {
        for i in 1..<indices.length() {
          if indices[i] != nodes[indices[i - 1]].last + 1 {
            return false
          }
        }
      }
    }
  }
  true
}

///|
/// Match the labelled arguments of a call from the `i`th on.
fn Matcher::labels(
  self : Matcher,
  arguments : PatternArguments,
  i : Int32,
  labeled : Array[LabeledArgument],
  used : Array[Bool],
  k : Continuation,
) -> Bool raise BudgetExceeded {
  if i == arguments.labeled.length() {
    if !arguments.has_ellipsis {
      // Optional arguments the pattern does not mention are fine.
      for j, argument in labeled {
        if !used[j] && !argument.optional {
          return false
        }
      }
    }
    return k()
  }
  let pattern = arguments.labeled[i]
  for j, argument in labeled {
    if used[j] {
      continue
    }
    let { label, value, optional, typed, .. } = argument
    // `~x:e` and `?x:e` pass different values; `~(x : t)` has a type instead.
    if optional != pattern.optional || typed != pattern.typed {
      continue
    }
    used[j] = true
    let stop = self.node(pattern.label, label, () => {
      let next = () => self.labels(arguments, i + 1, labeled, used, k)
      match (pattern.value, value) {
        (None, None) => next()
        (Some(pattern), Some(value)) => self.node(pattern, value, next)
        // `~x` is short for `~x:x`.
        (Some(pattern), None) => self.node(pattern, label, next)
        (None, Some(value)) => {
          let mut value = value
          while self.without_type(self.tree.nodes[value]) is Some(inner) {
            self.budget.step()
            value = inner
          }
          self.tree.same_code(label, value, () => self.budget.step()) && next()
        }
      }
    })
    used[j] = false
    if stop {
      return true
    }
  }
  false
}

///|
/// Find the matches of a pattern. With `first_only`, one match is enough for
/// each range: nothing depends on what the metavariables stand for.
fn Pattern::matches(
  self : Pattern,
  language : Language,
  tree : SyntaxTree,
  budget : Budget,
  first_only : Bool,
) -> Array[Match] raise BudgetExceeded {
  let found = []
  let first_only = first_only || self.metavariables.is_empty()
  for r, root in self.roots {
    if self.required[r].iter().any(text => !tree.texts.contains(text)) {
      continue
    }
    let matcher = { language, tree, budget, bindings: [], }
    fn record(start : Int32, end : Int32) -> Bool raise BudgetExceeded {
      budget.step()
      found.push({ start, end, bindings: Map::from_array(matcher.bindings), })
      first_only
    }

    match root {
      One(pattern) => {
        let candidates = match pattern {
          Tree(root) => tree.by_outer_kind.get_or_default(root.outer_kind, [])
          _ => Array::makei(tree.nodes.length(), i => i)
        }
        for index in candidates {
          let node = tree.nodes[index]
          if language.wrappers.contains(node.kind) && !(pattern is Tree(_)) {
            // A whole file, maybe an empty one.
            continue
          }
          if matcher.constrained(pattern, node) is Some(_) {
            // The code in `(e : t)` has its own turn.
            continue
          }
          ignore(
            matcher.node(pattern, index, () => record(node.start, node.end)),
          )
        }
      }
      Window(patterns, whole_file~) => {
        // Ellipses at the ends reach as far as they can.
        let leading = patterns[0] is Ellipsis
        let trailing = patterns.last() is Some(Ellipsis)
        let core = patterns[if leading {
          1
        } else {
          0
        }:patterns.length() - (if trailing { 1 } else { 0 })].to_owned()
        let shortest = core.iter().filter(p => !p.is_ellipsis()).count()
        for index, node in tree.nodes {
          if (node.broken && index != 0) ||
            node.children.length() < shortest ||
            !language.sequences.contains(node.kind) {
            continue
          }
          let children = node.children.filter(i => {
            tree.nodes[i].named || tree.nodes[i].error
          })
          matcher.windows(core, children, leading, trailing, first_only, record)
        }
        // The tree of a file with one item is that item alone.
        if whole_file &&
          shortest <= 1 &&
          tree.nodes.get(0) is Some(node) &&
          node.named &&
          !node.error &&
          !language.wrappers.contains(node.kind) &&
          !language.sequences.contains(node.kind) {
          matcher.windows(core, [0], leading, trailing, first_only, record)
        }
      }
    }
  }
  found
}

///|
/// Match `patterns` against every run of consecutive `children`.
fn Matcher::windows(
  self : Matcher,
  patterns : Array[PatternNode],
  children : Array[Int32],
  leading : Bool,
  trailing : Bool,
  first_only : Bool,
  record : (Int32, Int32) -> Bool raise BudgetExceeded,
  stop_all~ : Bool = false,
) -> Unit raise BudgetExceeded {
  let nodes = self.tree.nodes
  // Where the code without errors around each child starts and ends.
  let starts = Array::make(children.length(), 0)
  let ends = Array::make(children.length(), children.length() - 1)
  for i in 1..<children.length() {
    starts[i] = if nodes[children[i - 1]].error { i } else { starts[i - 1] }
  }
  for i in (children.length() - 1)>..0 {
    ends[i] = if nodes[children[i + 1]].error { i } else { ends[i + 1] }
  }
  let recorded : Map[(Int32, Int32), Unit] = Map([])
  for first in 0..<children.length() {
    let mut halted = false
    fn from(i : Int32, j : Int32) -> Bool raise BudgetExceeded {
      self.budget.step()
      if i == patterns.length() {
        // `...` cannot be the whole pattern, so there is a node.
        if j == first {
          return false
        }
        let end = if trailing { ends[j - 1] } else { j - 1 }
        let start = if leading { starts[first] } else { first }
        if first_only {
          // One match for each range, not for each start.
          if recorded.contains((start, end)) {
            return trailing
          }
          recorded[(start, end)] = ()
        }
        let stop = record(
          nodes[children[start]].outer_start,
          nodes[children[end]].outer_end,
        )
        if stop_all && stop {
          halted = true
          return true
        }
        return first_only && trailing
      }
      match patterns[i] {
        Ellipsis => {
          for next in j..<=children.length() {
            if from(i + 1, next) {
              return true
            }
            if next < children.length() && nodes[children[next]].error {
              return false
            }
          }
          false
        }
        EllipsisMetavariable(name) => {
          for next in j..<=children.length() {
            let at = if j > first {
              nodes[children[j - 1]].outer_end
            } else {
              nodes[children[first]].outer_start
            }
            if self.bind_nodes(name, children[j:next], at, () => {
                from(i + 1, next)
              }) {
              return true
            }
            if next < children.length() && nodes[children[next]].error {
              return false
            }
          }
          false
        }
        pattern =>
          j < children.length() &&
          self.node(pattern, children[j], () => from(i + 1, j + 1))
      }
    }

    ignore(from(0, first))
    if halted {
      return
    }
  }
}
