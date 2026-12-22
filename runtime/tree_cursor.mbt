// Port of tree-sitter lib/src/tree_cursor.h and lib/src/tree_cursor.c.

///|
#valtype
pub(all) struct TreeCursorEntry {
  subtree : SubtreeSlot
  position : Length
  child_index : Int32
  structural_child_index : Int32
  descendant_index : UInt32
}

///|
/// What a cursor remembers about a stack entry, so that visiting the nodes
/// below a long chain of hidden nodes does not climb the chain for each. None of
/// it changes while a cursor is on a tree: `Tree::edit` only moves and resizes
/// nodes, and the parser only modifies nodes that no tree owns yet.
#valtype
priv struct TreeCursorNote {
  /// Whether the entry is visible, on its own or by an alias.
  visible : Bool
  /// The index of the closest entry, from this one upwards, that is visible,
  /// extra, a supertype or has a field of its own. The entries before it say
  /// nothing about the nodes below them.
  anchor : Int32
}

///|
pub struct TreeCursor {
  priv mut tree : Tree?
  priv mut stack : Array[TreeCursorEntry]
  /// Parallel to `stack`.
  priv mut notes : Array[TreeCursorNote]
  priv mut root_alias_symbol : Int32
}

///|
#derive(Eq, Debug)
pub(all) enum TreeCursorStep {
  StepNone
  StepHidden
  StepVisible
}

///|
/// Iterates over the children of a node. `next` and `previous` only record
/// the child they visit, so that no stack entry is built for the children that
/// are passed over; `entry` builds that of a child that may be wanted.
priv struct CursorChildIterator {
  /// Empty when there is nothing to iterate over.
  children : Array[Subtree]
  /// The address of the parent, for `SubtreeSlot::owner`.
  owner : Int32
  tree : Tree?
  mut position : Length
  mut child_index : Int32
  mut structural_child_index : Int32
  mut descendant_index : UInt32
  alias_sequence : Int32?
  // The child visited last.
  mut child : Subtree
  mut visible : Bool
  mut child_position : Length
  mut child_structural_index : Int32
  mut child_descendant_index : UInt32
}

///|
fn TreeCursor::language(self : TreeCursor) -> @language.Language {
  self.tree.unwrap().language
}

///|
fn TreeCursor::is_entry_visible(self : TreeCursor, index : Int32) -> Bool {
  self.notes[index].visible
}

///|
/// The field that `production_id` gives to its child at
/// `structural_child_index`, or -1 if it gives none.
fn own_field_id(
  language : @language.Language,
  production_id : Int32,
  structural_child_index : Int32,
) -> Int32 {
  let (field_map, field_map_end) = language.field_map(production_id)
  for m in field_map..<field_map_end {
    let map = language.field_map_entries[m]
    if !map.inherited && map.child_index == structural_child_index {
      return map.field_id
    }
  }
  -1
}

///|
fn TreeCursor::iterate_children(self : TreeCursor) -> CursorChildIterator {
  let index = self.stack.length() - 1
  let last_entry = self.stack[index]
  let mut descendant_index = last_entry.descendant_index
  if self.is_entry_visible(index) {
    descendant_index += 1
  }
  self.iterate_children_from(
    last_entry,
    last_entry.position,
    0,
    0,
    descendant_index,
  )
}

///|
/// Iterate over the children of `parent`, starting at the child described by
/// the other arguments.
fn TreeCursor::iterate_children_from(
  self : TreeCursor,
  parent : TreeCursorEntry,
  position : Length,
  child_index : Int32,
  structural_child_index : Int32,
  descendant_index : UInt32,
) -> CursorChildIterator {
  let subtree = parent.subtree.get()
  let (children, owner, alias_sequence) = match subtree.heap {
    Some(data) if !data.children.is_empty() =>
      (
        data.children,
        data.address,
        self.language().alias_sequence(data.production_id),
      )
    _ => (empty_children, 0, None)
  }
  {
    children,
    owner,
    tree: self.tree,
    position,
    child_index,
    structural_child_index,
    descendant_index,
    alias_sequence,
    child: Subtree::null(),
    visible: false,
    child_position: position,
    child_structural_index: 0,
    child_descendant_index: 0,
  }
}

///|
/// `ts_tree_cursor_child_iterator_next`: visit the next child. Returns
/// whether there was one.
fn CursorChildIterator::next(self : CursorChildIterator) -> Bool {
  let children = self.children
  if self.child_index >= children.length() {
    return false
  }
  let child = children[self.child_index]
  self.child = child
  self.child_position = self.position
  self.child_structural_index = self.structural_child_index
  self.child_descendant_index = self.descendant_index
  let mut visible = child.visible()
  if !child.extra() {
    if self.alias_sequence is Some(offset) &&
      self.tree.unwrap().language.alias_sequence_value(
        offset + self.structural_child_index,
      ) !=
      0 {
      visible = true
    }
    self.structural_child_index += 1
  }
  self.visible = visible
  self.descendant_index += child.visible_descendant_count()
  if visible {
    self.descendant_index += 1
  }
  self.position = length_add(self.position, child.size())
  self.child_index += 1
  if self.child_index < children.length() {
    self.position = length_add(
      self.position,
      children[self.child_index].padding(),
    )
  }
  true
}

///|
/// The stack entry of the child visited last by `next`.
fn CursorChildIterator::next_entry(
  self : CursorChildIterator,
) -> TreeCursorEntry {
  self.entry(self.child_index - 1)
}

///|
fn CursorChildIterator::entry(
  self : CursorChildIterator,
  child_index : Int32,
) -> TreeCursorEntry {
  {
    subtree: { array: self.children, index: child_index, owner: self.owner, },
    position: self.child_position,
    child_index,
    structural_child_index: self.child_structural_index,
    descendant_index: self.child_descendant_index,
  }
}

///|
/// Return a position that, when `b` is added to it, yields `a`. This can
/// only be computed if `b` has zero rows. Otherwise, this function returns
/// `length_undefined`, and the caller needs to recompute the position some
/// other way.
fn length_backtrack(a : Length, b : Length) -> Length {
  if length_is_undefined(a) || b.extent.row != 0 {
    return length_undefined
  }
  {
    bytes: a.bytes - b.bytes,
    extent: { row: a.extent.row, column: a.extent.column - b.extent.column, },
  }
}

///|
/// `ts_tree_cursor_child_iterator_previous`: visit the previous child.
/// Returns whether there was one.
fn CursorChildIterator::previous(self : CursorChildIterator) -> Bool {
  // This is mostly a reverse `next` taking into account unsigned underflow.
  // Upstream compares `(int8_t)child_index == -1`, so the index is truncated
  // to 8 bits here too.
  let children = self.children
  if children.is_empty() || (self.child_index & 0xFF) == 0xFF {
    return false
  }
  let child = children[self.child_index]
  self.child = child
  self.child_position = self.position
  self.child_structural_index = self.structural_child_index
  self.child_descendant_index = 0
  let mut visible = child.visible()
  self.position = length_backtrack(self.position, child.padding())
  self.child_index -= 1
  if !child.extra() && self.alias_sequence is Some(offset) {
    if self.tree.unwrap().language.alias_sequence_value(
        offset + self.structural_child_index,
      ) !=
      0 {
      visible = true
    }
    if self.structural_child_index > 0 {
      self.structural_child_index -= 1
    }
  }
  self.visible = visible
  // unsigned can underflow so compare it to child_count
  if self.child_index >= 0 && self.child_index < children.length() {
    self.position = length_backtrack(
      self.position,
      children[self.child_index].size(),
    )
  }
  true
}

///|
/// The stack entry of the child visited last by `previous`.
fn CursorChildIterator::previous_entry(
  self : CursorChildIterator,
) -> TreeCursorEntry {
  self.entry(self.child_index + 1)
}

///|
/// `ts_tree_cursor_new`.
pub fn TreeCursor::new(node : Node) -> TreeCursor {
  let cursor = { tree: None, stack: [], notes: [], root_alias_symbol: 0, }
  cursor.init(node)
  cursor
}

///|
/// `ts_tree_cursor_reset`.
pub fn TreeCursor::reset(self : TreeCursor, node : Node) -> Unit {
  self.init(node)
}

///|
/// `ts_tree_cursor_init`.
fn TreeCursor::init(self : TreeCursor, node : Node) -> Unit {
  self.tree = node.tree
  self.root_alias_symbol = node.alias
  self.stack = [
    {
      subtree: node.id.unwrap(),
      position: { bytes: node.start_byte(), extent: node.start_point(), },
      child_index: 0,
      structural_child_index: 0,
      descendant_index: 0,
    },
  ]
  self.notes = [{ visible: true, anchor: 0, }]
}

///|
/// Push an entry, given whether it is visible, on its own or by an alias.
fn TreeCursor::push(
  self : TreeCursor,
  entry : TreeCursorEntry,
  visible : Bool,
) -> Unit {
  let index = self.stack.length()
  let mut anchor = index
  let subtree = entry.subtree.get()
  if !visible && !subtree.extra() {
    let language = self.language()
    if !language.symbol_metadata_of(subtree.symbol()).supertype &&
      own_field_id(
        language,
        self.stack[index - 1].subtree.get().ptr().production_id,
        entry.structural_child_index,
      ) <
      0 {
      anchor = self.notes[index - 1].anchor
    }
  }
  self.stack.push(entry)
  self.notes.push({ visible, anchor, })
}

///|
fn TreeCursor::truncate(self : TreeCursor, size : Int32) -> Unit {
  self.stack.truncate(size)
  self.notes.truncate(size)
}

///|
pub fn TreeCursor::goto_first_child_internal(
  self : TreeCursor,
) -> TreeCursorStep {
  let iterator = self.iterate_children()
  while iterator.next() {
    if iterator.visible {
      self.push(iterator.next_entry(), iterator.visible)
      return StepVisible
    }
    if iterator.child.visible_child_count() > 0 {
      self.push(iterator.next_entry(), iterator.visible)
      return StepHidden
    }
  }
  StepNone
}

///|
/// `ts_tree_cursor_goto_first_child`.
pub fn TreeCursor::goto_first_child(self : TreeCursor) -> Bool {
  for ;; {
    match self.goto_first_child_internal() {
      StepHidden => continue
      StepVisible => return true
      StepNone => return false
    }
  }
}

///|
pub fn TreeCursor::goto_last_child_internal(
  self : TreeCursor,
) -> TreeCursorStep {
  let iterator = self.iterate_children()
  let mut last_entry : TreeCursorEntry? = None
  let mut last_step = StepNone
  while iterator.next() {
    if iterator.visible {
      last_entry = Some(iterator.next_entry())
      last_step = StepVisible
    } else if iterator.child.visible_child_count() > 0 {
      last_entry = Some(iterator.next_entry())
      last_step = StepHidden
    }
  }
  if last_entry is Some(entry) {
    self.push(entry, last_step == StepVisible)
    return last_step
  }
  StepNone
}

///|
/// `ts_tree_cursor_goto_last_child`.
pub fn TreeCursor::goto_last_child(self : TreeCursor) -> Bool {
  for ;; {
    match self.goto_last_child_internal() {
      StepHidden => continue
      StepVisible => return true
      StepNone => return false
    }
  }
}

///|
fn TreeCursor::goto_first_child_for_byte_and_point(
  self : TreeCursor,
  goal_byte : UInt32,
  goal_point : Point,
) -> Int64 {
  let initial_size = self.stack.length()
  let mut visible_child_index : UInt32 = 0
  let mut did_descend = true
  while did_descend {
    did_descend = false
    let iterator = self.iterate_children()
    while iterator.next() {
      let subtree = iterator.child
      let visible = iterator.visible
      let entry_end = length_add(iterator.child_position, subtree.size())
      let at_goal = entry_end.bytes > goal_byte &&
        point_gt(entry_end.extent, goal_point)
      let visible_child_count = subtree.visible_child_count()
      if at_goal {
        if visible {
          self.push(iterator.next_entry(), iterator.visible)
          return visible_child_index.to_int64()
        }
        if visible_child_count > 0 {
          self.push(iterator.next_entry(), iterator.visible)
          did_descend = true
          break
        }
      } else if visible {
        visible_child_index += 1
      } else {
        visible_child_index += visible_child_count
      }
    }
  }
  self.truncate(initial_size)
  -1
}

///|
/// `ts_tree_cursor_goto_first_child_for_byte`.
pub fn TreeCursor::goto_first_child_for_byte(
  self : TreeCursor,
  goal_byte : UInt32,
) -> Int64 {
  self.goto_first_child_for_byte_and_point(goal_byte, point_zero)
}

///|
/// `ts_tree_cursor_goto_first_child_for_point`.
pub fn TreeCursor::goto_first_child_for_point(
  self : TreeCursor,
  goal_point : Point,
) -> Int64 {
  self.goto_first_child_for_byte_and_point(0, goal_point)
}

///|
fn TreeCursor::goto_sibling_internal(
  self : TreeCursor,
  forward : Bool,
) -> TreeCursorStep {
  let stack = self.stack
  let initial_size = stack.length()
  // Upstream pops entries as it ascends and restores `stack.size` on failure.
  // Here they are only removed once a sibling is found.
  let mut size = initial_size
  while size > 1 {
    size -= 1
    let entry = stack[size]
    let iterator = self.iterate_children_from(
      stack[size - 1],
      entry.position,
      entry.child_index,
      entry.structural_child_index,
      entry.descendant_index,
    )
    let visited = if forward { iterator.next() } else { iterator.previous() }
    if visited && iterator.visible && size + 1 < initial_size {
      break
    }
    while (if forward { iterator.next() } else { iterator.previous() }) {
      let step = if iterator.visible {
        StepVisible
      } else if iterator.child.visible_child_count() > 0 {
        StepHidden
      } else {
        continue
      }
      self.truncate(size)
      let entry = if forward {
        iterator.next_entry()
      } else {
        iterator.previous_entry()
      }
      self.push(entry, iterator.visible)
      return step
    }
  }
  StepNone
}

///|
pub fn TreeCursor::goto_next_sibling_internal(
  self : TreeCursor,
) -> TreeCursorStep {
  self.goto_sibling_internal(true)
}

///|
/// `ts_tree_cursor_goto_next_sibling`.
pub fn TreeCursor::goto_next_sibling(self : TreeCursor) -> Bool {
  match self.goto_next_sibling_internal() {
    StepHidden => {
      ignore(self.goto_first_child())
      true
    }
    StepVisible => true
    StepNone => false
  }
}

///|
pub fn TreeCursor::goto_previous_sibling_internal(
  self : TreeCursor,
) -> TreeCursorStep {
  // Since subtracting across row loses column information, we may have to
  // restore it.
  let step = self.goto_sibling_internal(false)
  if step == StepNone {
    return step
  }
  // If length is already valid, there's no need to recompute it.
  let last = self.stack[self.stack.length() - 1]
  if !length_is_undefined(last.position) {
    return step
  }
  // Restore position from the parent node.
  let parent = self.stack[self.stack.length() - 2]
  let mut position = parent.position
  let child_index = last.child_index
  let children = parent.subtree.get().children()
  if child_index > 0 {
    // Skip first child padding since its position should match the position
    // of the parent.
    position = length_add(position, children[0].size())
    for i in 1..<child_index {
      position = length_add(position, children[i].total_size())
    }
    position = length_add(position, children[child_index].padding())
  }
  self.stack[self.stack.length() - 1] = { ..last, position, }
  step
}

///|
/// `ts_tree_cursor_goto_previous_sibling`.
pub fn TreeCursor::goto_previous_sibling(self : TreeCursor) -> Bool {
  match self.goto_previous_sibling_internal() {
    StepHidden => {
      ignore(self.goto_last_child())
      true
    }
    StepVisible => true
    StepNone => false
  }
}

///|
/// `ts_tree_cursor_goto_parent`.
pub fn TreeCursor::goto_parent(self : TreeCursor) -> Bool {
  let mut i = self.stack.length() - 2
  while i >= 0 {
    i = self.notes[i].anchor
    if self.is_entry_visible(i) {
      self.truncate(i + 1)
      return true
    }
    i -= 1
  }
  false
}

///|
/// `ts_tree_cursor_goto_descendant`.
pub fn TreeCursor::goto_descendant(
  self : TreeCursor,
  goal_descendant_index : UInt32,
) -> Unit {
  // Ascend to the lowest ancestor that contains the goal node.
  for ;; {
    let i = self.stack.length() - 1
    let entry = self.stack[i]
    let next_descendant_index = entry.descendant_index +
      (if self.is_entry_visible(i) { 1 } else { 0 }) +
      entry.subtree.get().visible_descendant_count()
    if entry.descendant_index <= goal_descendant_index &&
      next_descendant_index > goal_descendant_index {
      break
    } else if self.stack.length() <= 1 {
      return
    } else {
      self.truncate(i)
    }
  }
  // Descend to the goal node.
  let mut did_descend = true
  while did_descend {
    did_descend = false
    let iterator = self.iterate_children()
    if iterator.descendant_index > goal_descendant_index {
      return
    }
    while iterator.next() {
      if iterator.descendant_index > goal_descendant_index {
        self.push(iterator.next_entry(), iterator.visible)
        if iterator.visible &&
          iterator.child_descendant_index == goal_descendant_index {
          return
        } else {
          did_descend = true
          break
        }
      }
    }
  }
}

///|
/// `ts_tree_cursor_current_descendant_index`.
pub fn TreeCursor::current_descendant_index(self : TreeCursor) -> UInt32 {
  self.stack[self.stack.length() - 1].descendant_index
}

///|
/// `ts_tree_cursor_current_node`.
pub fn TreeCursor::current_node(self : TreeCursor) -> Node {
  let last_entry = self.stack[self.stack.length() - 1]
  let is_extra = last_entry.subtree.get().extra()
  let mut alias_symbol = if is_extra { 0 } else { self.root_alias_symbol }
  if self.stack.length() > 1 && !is_extra {
    let parent_entry = self.stack[self.stack.length() - 2]
    alias_symbol = self
      .language()
      .alias_at(
        parent_entry.subtree.get().ptr().production_id,
        last_entry.structural_child_index,
      )
  }
  Node::new(
    self.tree,
    Some(last_entry.subtree),
    last_entry.position,
    alias_symbol,
  )
}

///|
pub fn TreeCursor::current_subtree(self : TreeCursor) -> Subtree {
  self.stack[self.stack.length() - 1].subtree.get()
}

///|
/// The cursor's own stack, which callers must not modify.
pub fn TreeCursor::entries(self : TreeCursor) -> Array[TreeCursorEntry] {
  self.stack
}

///|
/// The result of `ts_tree_cursor_current_status`.
pub(all) struct CursorStatus {
  field_id : Int32
  has_later_siblings : Bool
  has_later_named_siblings : Bool
  can_have_later_siblings_with_this_field : Bool
  supertypes : Array[Int32]
}

///|
/// `ts_tree_cursor_current_status`: facts about the current node that are
/// needed when executing tree queries. `can_have_later_siblings_with_this_field`
/// is never false when a later sibling has the current node's field, but can
/// be true when none does.
pub fn TreeCursor::current_status(
  self : TreeCursor,
  max_supertypes : Int32,
) -> CursorStatus {
  let language = self.language()
  let mut field_id = 0
  let supertypes = []
  let mut has_later_siblings = false
  let mut has_later_named_siblings = false
  let mut can_have_later_siblings_with_this_field = false
  // A later sibling with no field of its own may inherit one further up.
  let mut later_sibling_without_field = false
  // Walk up the tree, visiting the current node and its invisible ancestors,
  // because fields can refer to nodes through invisible *wrapper* nodes.
  let mut i = self.stack.length() - 1
  while i > 0 {
    let entry = self.stack[i]
    let parent_entry = self.stack[i - 1]
    let parent_subtree = parent_entry.subtree.get()
    let entry_subtree = entry.subtree.get()
    let alias_sequence = language.alias_sequence(
      parent_subtree.ptr().production_id,
    )
    let subtree_symbol = (subtree : Subtree, structural_child_index : Int32) => {
      match alias_sequence {
        Some(offset) if !subtree.extra() &&
          language.alias_sequence_value(offset + structural_child_index) != 0 =>
          language.alias_sequence_value(offset + structural_child_index)
        _ => subtree.symbol()
      }
    }
    // Stop walking up when a visible ancestor is found.
    let entry_symbol = subtree_symbol(
      entry_subtree,
      entry.structural_child_index,
    )
    let entry_metadata = language.symbol_metadata_of(entry_symbol)
    if i != self.stack.length() - 1 && entry_metadata.visible {
      break
    }
    // Record any supertypes
    if entry_metadata.supertype && supertypes.length() < max_supertypes {
      supertypes.push(entry_symbol)
    }
    let (field_map, field_map_end) = language.field_map(
      parent_subtree.ptr().production_id,
    )
    let mut find_later_sibling_without_field = false
    if !entry_subtree.extra() {
      // Look for a field name associated with this entry.
      let mut entry_field_id = 0
      for m in field_map..<field_map_end {
        let map = language.field_map_entries[m]
        if !map.inherited && map.child_index == entry.structural_child_index {
          entry_field_id = map.field_id
          break
        }
      }
      if entry_field_id != 0 {
        if field_id == 0 {
          field_id = entry_field_id
          // A field found on this entry may also belong to any later sibling
          // found below. Those were scanned before the field was known, so
          // assume they do.
          if has_later_siblings {
            can_have_later_siblings_with_this_field = true
          }
        } else if later_sibling_without_field && entry_field_id == field_id {
          can_have_later_siblings_with_this_field = true
        }
        later_sibling_without_field = false
      }
      // Determine if the current node can have later siblings with the same
      // field name.
      if field_id != 0 {
        for m in field_map..<field_map_end {
          let map = language.field_map_entries[m]
          if map.field_id == field_id &&
            map.child_index > entry.structural_child_index {
            can_have_later_siblings_with_this_field = true
            break
          }
        }
      }
      // A fieldless later sibling may inherit a field from its hidden parent.
      find_later_sibling_without_field = field_id != 0 &&
        !can_have_later_siblings_with_this_field &&
        !later_sibling_without_field &&
        !self.is_entry_visible(i - 1)
    }
    // Determine if the current node has later siblings. A later *anonymous*
    // sibling settles `has_later_siblings` but says nothing about later
    // *named* siblings. When needed, also look for one with no field of its
    // own.
    if !has_later_named_siblings || find_later_sibling_without_field {
      let sibling_count = parent_subtree.child_count()
      let mut structural_child_index = entry.structural_child_index
      if !entry_subtree.extra() {
        structural_child_index += 1
      }
      for j in (entry.child_index + 1)..<sibling_count {
        let sibling = parent_subtree.children()[j]
        let sibling_metadata = language.symbol_metadata_of(
          subtree_symbol(sibling, structural_child_index),
        )
        let mut is_visible = sibling_metadata.visible
        let mut is_named = sibling_metadata.named
        if !is_visible && sibling.visible_child_count() > 0 {
          is_visible = true
          is_named = sibling.ptr().named_child_count > 0
        }
        if is_visible {
          has_later_siblings = true
          if is_named {
            has_later_named_siblings = true
          }
          if find_later_sibling_without_field {
            let mut has_field = false
            if !sibling.extra() {
              for m in field_map..<field_map_end {
                let map = language.field_map_entries[m]
                if !map.inherited && map.child_index == structural_child_index {
                  has_field = true
                  break
                }
              }
            }
            if !has_field {
              later_sibling_without_field = true
              find_later_sibling_without_field = false
            }
          }
        }
        if has_later_named_siblings && !find_later_sibling_without_field {
          break
        }
        if !sibling.extra() {
          structural_child_index += 1
        }
      }
    }
    i -= 1
    // Once later siblings are settled, only supertypes and fields matter.
    if has_later_named_siblings &&
      (field_id == 0 || can_have_later_siblings_with_this_field) {
      i = self.notes[i].anchor
    }
  }
  {
    field_id,
    has_later_siblings,
    has_later_named_siblings,
    can_have_later_siblings_with_this_field,
    supertypes,
  }
}

///|
/// `ts_tree_cursor_current_depth`.
pub fn TreeCursor::current_depth(self : TreeCursor) -> UInt32 {
  let mut depth : UInt32 = 0
  for i in 1..<self.stack.length() {
    if self.is_entry_visible(i) {
      depth += 1
    }
  }
  depth
}

///|
/// `ts_tree_cursor_parent_node`.
pub fn TreeCursor::parent_node(self : TreeCursor) -> Node {
  let mut i = self.stack.length() - 2
  while i >= 0 {
    i = self.notes[i].anchor
    let entry = self.stack[i]
    let mut is_visible = true
    let mut alias_symbol = 0
    if i > 0 {
      let parent_entry = self.stack[i - 1]
      alias_symbol = self
        .language()
        .alias_at(
          parent_entry.subtree.get().ptr().production_id,
          entry.structural_child_index,
        )
      is_visible = alias_symbol != 0 || entry.subtree.get().visible()
    }
    if is_visible {
      return Node::new(
        self.tree,
        Some(entry.subtree),
        entry.position,
        alias_symbol,
      )
    }
    i -= 1
  }
  Node::new(None, None, length_zero(), 0)
}

///|
/// `ts_tree_cursor_current_field_id`.
pub fn TreeCursor::current_field_id(self : TreeCursor) -> Int32 {
  let language = self.language()
  // Walk up the tree, visiting the current node and its invisible ancestors.
  let last = self.stack.length() - 1
  let mut i = last
  while i > 0 {
    let entry = self.stack[i]
    // Stop walking up when another visible node is found.
    if i != last && self.is_entry_visible(i) {
      break
    }
    if entry.subtree.get().extra() {
      break
    }
    let field_id = own_field_id(
      language,
      self.stack[i - 1].subtree.get().ptr().production_id,
      entry.structural_child_index,
    )
    if field_id >= 0 {
      return field_id
    }
    i = self.notes[i - 1].anchor
  }
  0
}

///|
/// `ts_tree_cursor_current_field_name`.
pub fn TreeCursor::current_field_name(self : TreeCursor) -> String? {
  let id = self.current_field_id()
  if id != 0 {
    // `field_names[id]` is a C string.
    self.language().field_name_for_id(id)
  } else {
    None
  }
}

///|
/// `ts_tree_cursor_copy`.
pub fn TreeCursor::copy(self : TreeCursor) -> TreeCursor {
  {
    tree: self.tree,
    stack: self.stack.copy(),
    notes: self.notes.copy(),
    root_alias_symbol: self.root_alias_symbol,
  }
}

///|
/// `ts_tree_cursor_reset_to`.
pub fn TreeCursor::reset_to(self : TreeCursor, src : TreeCursor) -> Unit {
  self.tree = src.tree
  self.root_alias_symbol = src.root_alias_symbol
  self.stack = src.stack.copy()
  self.notes = src.notes.copy()
}

///|
pub fn TreeCursor::tree(self : TreeCursor) -> Tree? {
  self.tree
}
