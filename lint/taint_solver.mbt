// Forward, flow-sensitive, field-sensitive, label-aware intraprocedural taint
// solver running over `Cfg` basic blocks with strict `Budget` enforcement.

///|
let max_projection_depth = 4

///|
let max_fields_per_value = 32

///|
let max_taint_facts = 64

///|
let max_objects_per_value = 8

///|
let max_collapse_objects = 32

///|
#derive(Eq)
priv struct TaintFact {
  source_idx : Int32
  labels : UInt64
}

///|
/// A bounded set of alternative `(source_idx, labels)` facts. Keeping separate
/// alternatives across branches ensures `INPUT and not APPROVED` does not lose
/// the unapproved path at join points.
priv struct TaintSet {
  facts : Array[TaintFact]
}

///|
fn TaintSet::empty() -> TaintSet {
  { facts: [], }
}

///|
fn TaintSet::singleton(source_idx : Int32, labels : UInt64) -> TaintSet {
  { facts: [{ source_idx, labels, }], }
}

///|
fn TaintSet::is_empty(self : TaintSet) -> Bool {
  self.facts.is_empty()
}

///|
fn TaintSet::equals(self : TaintSet, other : TaintSet) -> Bool {
  if self.facts.length() != other.facts.length() {
    return false
  }
  for f in self.facts {
    if !other.facts.contains(f) {
      return false
    }
  }
  true
}

///|
fn TaintSet::union(self : TaintSet, other : TaintSet) -> TaintSet {
  if self.facts.is_empty() {
    return other
  }
  if other.facts.is_empty() {
    return self
  }
  let out = self.facts.copy()
  for f in other.facts {
    if out.contains(f) {
      continue
    }
    if out.length() < max_taint_facts {
      out.push(f)
    } else {
      // Conservatively widen overflow into the last summary slot so no
      // incoming label is ever silently dropped.
      let last = out[out.length() - 1]
      out[out.length() - 1] = {
        source_idx: last.source_idx,
        labels: last.labels | f.labels,
      }
    }
  }
  { facts: out, }
}

///|
/// Combine two taint sets in a single computation (e.g. `a + b`), always
/// preserving all individual facts and a combined-labels summary so multi-arg
/// calls with many distinct labels never lose any label at the fact limit.
fn TaintSet::combine(self : TaintSet, other : TaintSet) -> TaintSet {
  if self.facts.is_empty() {
    return other
  }
  if other.facts.is_empty() {
    return self
  }
  let out = self.union(other).facts
  let mut all_labels = 0UL
  for f in self.facts {
    all_labels = all_labels | f.labels
  }
  for f in other.facts {
    all_labels = all_labels | f.labels
  }
  let combined_all : TaintFact = {
    source_idx: self.facts[0].source_idx,
    labels: all_labels,
  }
  if !out.contains(combined_all) {
    if out.length() < max_taint_facts {
      out.push(combined_all)
    } else {
      let last = out[out.length() - 1]
      out[out.length() - 1] = {
        source_idx: last.source_idx,
        labels: last.labels | all_labels,
      }
    }
  }
  // Reserve headroom for individual facts when adding pairwise combinations.
  let pair_cap = max_taint_facts - 8
  for a in self.facts {
    if out.length() >= pair_cap {
      break
    }
    for b in other.facts {
      if out.length() >= pair_cap {
        break
      }
      let merged : TaintFact = {
        source_idx: a.source_idx,
        labels: a.labels | b.labels,
      }
      if !out.contains(merged) {
        out.push(merged)
      }
    }
  }
  { facts: out, }
}

///|
fn TaintSet::satisfies(
  self : TaintSet,
  requires : LabelExpr?,
  label_bits : Map[String, UInt64],
) -> Bool {
  if self.facts.is_empty() {
    return false
  }
  match requires {
    None => true
    Some(expr) => self.facts.iter().any(f => expr.eval(f.labels, label_bits))
  }
}

///|
/// Abstract taint value carrying whole-object taint, bounded field/element
/// shape, explicit clean field overrides, and local allocation-site object IDs.
priv struct AbsVal {
  direct : TaintSet
  fields : Map[Projection, AbsVal]
  clean_overrides : Map[Projection, Unit]
  objects : Array[Int32]
}

///|
fn AbsVal::empty() -> AbsVal {
  {
    direct: TaintSet::empty(),
    fields: Map([]),
    clean_overrides: Map([]),
    objects: [],
  }
}

///|
fn AbsVal::from_taint(taint : TaintSet) -> AbsVal {
  { direct: taint, fields: Map([]), clean_overrides: Map([]), objects: [], }
}

///|
fn AbsVal::with_object(self : AbsVal, obj_id : Int32) -> AbsVal {
  if self.objects.contains(obj_id) ||
    self.objects.length() >= max_objects_per_value {
    return self
  }
  { ..self, objects: [..self.objects, obj_id], }
}

///|
fn AbsVal::is_pure_ref(self : AbsVal) -> Bool {
  !self.objects.is_empty() &&
  self.direct.is_empty() &&
  self.fields.is_empty() &&
  self.clean_overrides.is_empty()
}

///|
fn AbsVal::copy(self : AbsVal) -> AbsVal {
  let fields : Map[Projection, AbsVal] = Map([])
  for k, v in self.fields {
    fields[k] = v.copy()
  }
  {
    direct: { facts: self.direct.facts.copy(), },
    fields,
    clean_overrides: self.clean_overrides.copy(),
    objects: self.objects.copy(),
  }
}

///|
fn AbsVal::equals(self : AbsVal, other : AbsVal) -> Bool {
  if !self.direct.equals(other.direct) ||
    self.fields.length() != other.fields.length() ||
    self.clean_overrides.length() != other.clean_overrides.length() ||
    self.objects.length() != other.objects.length() {
    return false
  }
  for o in self.objects {
    if !other.objects.contains(o) {
      return false
    }
  }
  for k, _ in self.clean_overrides {
    if !other.clean_overrides.contains(k) {
      return false
    }
  }
  for k, v in self.fields {
    match other.fields.get(k) {
      Some(ov) => if !v.equals(ov) { return false }
      None => return false
    }
  }
  true
}

///|
/// Flatten local fields (without following heap IDs) into one `TaintSet`.
fn AbsVal::collapse_local(self : AbsVal) -> TaintSet {
  let mut acc = self.direct
  for _, sub in self.fields {
    acc = acc.union(sub.collapse_local())
  }
  acc
}

///|
/// Enforce `max_projection_depth` and `max_fields_per_value` bounds on an
/// `AbsVal` so repeated nested aggregate construction (`let b = (a, a)`)
/// stays strictly bounded in size and traversal cost.
fn AbsVal::truncate(self : AbsVal, depth : Int32) -> AbsVal {
  if depth >= max_projection_depth {
    return {
      direct: self.collapse_local(),
      fields: Map([]),
      clean_overrides: Map([]),
      objects: self.objects,
    }
  }
  let mut direct = self.direct
  let fields : Map[Projection, AbsVal] = Map([])
  for k, v in self.fields {
    if fields.length() >= max_fields_per_value {
      direct = direct.union(v.collapse_local())
    } else {
      fields[k] = v.truncate(depth + 1)
    }
  }
  {
    direct,
    fields,
    clean_overrides: self.clean_overrides.copy(),
    objects: self.objects,
  }
}

///|
/// Collapse `val` including any reachable heap objects, widening conservatively
/// instead of silently dropping taint if the traversal cap is reached.
fn collapse_with_heap(val : AbsVal, heap : Map[Int32, AbsVal]) -> TaintSet {
  let visited : Array[Int32] = []
  fn walk(v : AbsVal, depth : Int32) -> TaintSet {
    let mut acc = v.direct
    if depth <= max_projection_depth {
      for _, sub in v.fields {
        acc = acc.union(walk(sub, depth + 1))
      }
    } else {
      acc = acc.union(v.collapse_local())
    }
    for obj_id in v.objects {
      if visited.contains(obj_id) {
        continue
      }
      if visited.length() >= max_collapse_objects {
        // Conservatively absorb local taint of overflow objects without deep recursion.
        if heap.get(obj_id) is Some(hv) {
          acc = acc.union(hv.collapse_local())
        }
        continue
      }
      visited.push(obj_id)
      if heap.get(obj_id) is Some(hv) {
        acc = acc.union(walk(hv, 0))
      }
    }
    acc
  }

  walk(val, 0)
}

///|
/// Join two abstract values at a CFG merge point. When the combined object-ID
/// list exceeds `max_objects_per_value`, overflow objects are widened into the
/// value's `fields`/`direct` summary via `heap` rather than silently discarded.
fn AbsVal::join(
  self : AbsVal,
  other : AbsVal,
  depth : Int32,
  heap : Map[Int32, AbsVal],
) -> AbsVal {
  let mut direct = self.direct.union(other.direct)
  let objects = self.objects.copy()
  let overflow_objs : Array[Int32] = []
  for o in other.objects {
    if !objects.contains(o) {
      if objects.length() < max_objects_per_value {
        objects.push(o)
      } else {
        overflow_objs.push(o)
      }
    }
  }
  // A clean override survives join only if clean on BOTH incoming paths.
  let clean_overrides : Map[Projection, Unit] = Map([])
  for k, _ in self.clean_overrides {
    if other.clean_overrides.contains(k) {
      clean_overrides[k] = ()
    }
  }
  let fields : Map[Projection, AbsVal] = Map([])
  if depth < max_projection_depth {
    for k, v in self.fields {
      let merged = match other.fields.get(k) {
        Some(ov) => v.join(ov, depth + 1, heap)
        None => {
          let effective_other = if other.clean_overrides.contains(k) {
            AbsVal::empty()
          } else {
            AbsVal::from_taint(other.direct)
          }
          v.join(effective_other, depth + 1, heap)
        }
      }
      if fields.length() >= max_fields_per_value {
        direct = direct.union(collapse_with_heap(merged, heap))
      } else {
        fields[k] = merged
      }
    }
    for k, ov in other.fields {
      if !fields.contains(k) {
        let effective_self = if self.clean_overrides.contains(k) {
          AbsVal::empty()
        } else {
          AbsVal::from_taint(self.direct)
        }
        let merged = effective_self.join(ov, depth + 1, heap)
        if fields.length() >= max_fields_per_value {
          direct = direct.union(collapse_with_heap(merged, heap))
        } else {
          fields[k] = merged
        }
      }
    }
  } else {
    let collapsed = collapse_with_heap(self, heap).union(
      collapse_with_heap(other, heap),
    )
    return {
      direct: direct.union(collapsed),
      fields: Map([]),
      clean_overrides: Map([]),
      objects,
    }
  }
  let mut res : AbsVal = { direct, fields, clean_overrides, objects, }
  // Widen any overflow objects into `res` so their fields/taint are preserved.
  for oid in overflow_objs {
    if heap.get(oid) is Some(hv) {
      let summary : AbsVal = { ..hv.truncate(depth), objects: [], }
      res = res.join(summary, depth, heap)
    }
  }
  res
}

///|
/// Project a field/element/variant out of an already-dereferenced abstract value.
fn AbsVal::project(
  self : AbsVal,
  proj : Projection,
  heap : Map[Int32, AbsVal],
) -> AbsVal {
  let inherited = if self.clean_overrides.contains(proj) {
    TaintSet::empty()
  } else {
    self.direct
  }
  match proj {
    AnyIndex => {
      let mut acc = AbsVal::from_taint(inherited)
      for k, v in self.fields {
        match k {
          Index(_) | IndexFromEnd(_) | AnyIndex | Rest(_, _) =>
            acc = acc.join(v, 0, heap)
          _ => ()
        }
      }
      acc
    }
    Rest(prefix_len, suffix_len) => {
      let mut acc = AbsVal::from_taint(inherited)
      let mut max_idx = -1
      for k, _ in self.fields {
        if k is Index(i) && i > max_idx {
          max_idx = i
        }
      }
      let has_open_tail = self.fields.contains(AnyIndex) ||
        self.fields.iter().any(entry => entry.0 is Rest(_, _))
      for k, v in self.fields {
        match k {
          Index(i) =>
            if i >= prefix_len &&
              (has_open_tail || suffix_len == 0 || i <= max_idx - suffix_len) {
              acc = acc.join(v, 0, heap)
            }
          IndexFromEnd(_) | AnyIndex | Rest(_, _) => acc = acc.join(v, 0, heap)
          _ => ()
        }
      }
      acc
    }
    IndexFromEnd(from_end) => {
      let mut acc = match self.fields.get(proj) {
        Some(v) => v.join(AbsVal::from_taint(inherited), 0, heap)
        None => AbsVal::from_taint(inherited)
      }
      let mut max_idx = -1
      for k, _ in self.fields {
        if k is Index(i) && i > max_idx {
          max_idx = i
        }
      }
      if max_idx >= 0 {
        let target = max_idx + 1 - from_end
        if target >= 0 && self.fields.get(Index(target)) is Some(v) {
          acc = acc.join(v, 0, heap)
        }
      }
      for k, v in self.fields {
        if k is (AnyIndex | Rest(_, _)) {
          acc = acc.join(v, 0, heap)
        }
      }
      acc
    }
    Index(_) => {
      let mut acc = match self.fields.get(proj) {
        Some(v) => v.join(AbsVal::from_taint(inherited), 0, heap)
        None => AbsVal::from_taint(inherited)
      }
      for k, v in self.fields {
        if k is (AnyIndex | Rest(_, _)) {
          acc = acc.join(v, 0, heap)
        }
      }
      acc
    }
    _ =>
      match self.fields.get(proj) {
        Some(v) => v.join(AbsVal::from_taint(inherited), 0, heap)
        None => AbsVal::from_taint(inherited)
      }
  }
}

///|
/// Write `val` at `path[idx..]` inside `self`. When `strong` is true, replaces
/// the targeted field (recording a clean override if `val` is clean); when
/// `strong` is false, joins with existing state.
fn AbsVal::write_path(
  self : AbsVal,
  path : Array[Projection],
  idx : Int32,
  val : AbsVal,
  strong : Bool,
  heap : Map[Int32, AbsVal],
) -> AbsVal {
  if idx >= path.length() {
    let next = if strong { val } else { self.join(val, 0, heap) }
    return next.truncate(idx)
  }
  if idx >= max_projection_depth {
    return { ..self, direct: self.direct.union(collapse_with_heap(val, heap)), }
  }
  let step = path[idx]
  let is_weak_step = step is (AnyIndex | Rest(_, _))
  let effective_strong = strong && !is_weak_step
  let next_fields = self.fields.copy()
  let next_clean = self.clean_overrides.copy()
  let existing = self.project(step, heap)
  let updated = existing.write_path(path, idx + 1, val, effective_strong, heap)
  if effective_strong &&
    updated.collapse_local().is_empty() &&
    updated.objects.is_empty() {
    // Keep clean `Index(_)` entries so `IndexFromEnd`/`Rest` preserve exact
    // array length after overwriting a trailing element with a clean value.
    if step is Index(_) {
      next_fields[step] = AbsVal::empty()
    } else {
      next_fields.remove(step)
    }
    if !self.direct.is_empty() {
      next_clean[step] = ()
    }
  } else if next_fields.length() >= max_fields_per_value &&
    !next_fields.contains(step) {
    return {
      ..self,
      direct: self.direct.union(collapse_with_heap(updated, heap)),
    }
  } else {
    next_fields[step] = updated
    // Any strong write on a tainted parent marks the field as overriding the
    // parent's inherited `direct` taint (including clean heap references like
    // `r.secret = public_value()`).
    if effective_strong && !self.direct.is_empty() {
      next_clean[step] = ()
    } else {
      next_clean.remove(step)
    }
  }
  { ..self, fields: next_fields, clean_overrides: next_clean, }
}

///|
/// Dataflow state at a CFG point. Only SSA temporary values live across a block
/// boundary (computed by backward liveness analysis) are retained in `values`
/// at block exit.
priv struct DataflowState {
  locals : Map[Int32, AbsVal]
  values : Map[Int32, AbsVal]
  heap : Map[Int32, AbsVal]
}

///|
fn DataflowState::empty() -> DataflowState {
  { locals: Map([]), values: Map([]), heap: Map([]), }
}

///|
fn DataflowState::copy_budgeted(
  self : DataflowState,
  budget : Budget,
) -> DataflowState raise BudgetExceeded {
  budget.charge(
    1 + self.locals.length() + self.values.length() + self.heap.length(),
  )
  let locals : Map[Int32, AbsVal] = Map([])
  for k, v in self.locals {
    locals[k] = v.copy()
  }
  let values : Map[Int32, AbsVal] = Map([])
  for k, v in self.values {
    values[k] = v.copy()
  }
  let heap : Map[Int32, AbsVal] = Map([])
  for k, v in self.heap {
    heap[k] = v.copy()
  }
  { locals, values, heap, }
}

///|
fn map_absval_equals(a : Map[Int32, AbsVal], b : Map[Int32, AbsVal]) -> Bool {
  if a.length() != b.length() {
    return false
  }
  for k, v in a {
    match b.get(k) {
      Some(ov) => if !v.equals(ov) { return false }
      None => return false
    }
  }
  true
}

///|
fn DataflowState::equals(self : DataflowState, other : DataflowState) -> Bool {
  map_absval_equals(self.locals, other.locals) &&
  map_absval_equals(self.values, other.values) &&
  map_absval_equals(self.heap, other.heap)
}

///|
fn map_absval_join(
  a : Map[Int32, AbsVal],
  b : Map[Int32, AbsVal],
  heap : Map[Int32, AbsVal],
) -> Map[Int32, AbsVal] {
  let out : Map[Int32, AbsVal] = Map([])
  for k, v in a {
    match b.get(k) {
      Some(ov) => out[k] = v.join(ov, 0, heap)
      None => out[k] = v.copy()
    }
  }
  for k, ov in b {
    if !out.contains(k) {
      out[k] = ov.copy()
    }
  }
  out
}

///|
fn DataflowState::join_budgeted(
  self : DataflowState,
  other : DataflowState,
  budget : Budget,
) -> DataflowState raise BudgetExceeded {
  budget.charge(
    1 +
    self.locals.length() +
    other.locals.length() +
    self.values.length() +
    other.values.length() +
    self.heap.length() +
    other.heap.length(),
  )
  let merged_heap = map_absval_join(self.heap, other.heap, self.heap)
  {
    locals: map_absval_join(self.locals, other.locals, merged_heap),
    values: map_absval_join(self.values, other.values, merged_heap),
    heap: merged_heap,
  }
}

///|
/// Restrict `self.values` to only those SSA temporary IDs live at the exit of
/// the current block, preventing quadratic accumulation across sequential CFGs.
fn DataflowState::prune_values(
  self : DataflowState,
  live_out : Array[Int32],
) -> DataflowState {
  if live_out.is_empty() {
    return { ..self, values: Map([]), }
  }
  let kept : Map[Int32, AbsVal] = Map([])
  for v in live_out {
    if self.values.get(v) is Some(av) {
      kept[v] = av
    }
  }
  { ..self, values: kept, }
}

///|
/// Cycle-safe, heap-aware collapse of an `AbsVal` into a flat `TaintSet`.
fn DataflowState::collapse_val(self : DataflowState, val : AbsVal) -> TaintSet {
  collapse_with_heap(val, self.heap)
}

///|
/// Dereference `val` through `self.heap`. Pure heap references (created by
/// `BindParam`, `Aggregate`, `StructUpdate`, and `Call`) delegate completely to
/// `self.heap` so strong updates and sanitizations are immediately visible
/// across every alias.
fn DataflowState::deref_val(self : DataflowState, val : AbsVal) -> AbsVal {
  if val.objects.is_empty() {
    return val
  }
  let mut acc = if val.is_pure_ref() {
    AbsVal::empty()
  } else {
    { ..val, objects: [], }
  }
  let mut has_heap = false
  for obj_id in val.objects {
    if self.heap.get(obj_id) is Some(hv) {
      if !has_heap && val.is_pure_ref() {
        acc = hv.copy()
      } else {
        acc = acc.join(hv, 0, self.heap)
      }
      has_heap = true
    }
  }
  { ..acc, objects: val.objects, }
}

///|
fn DataflowState::read_place(self : DataflowState, place : Place) -> AbsVal {
  let mut cur = match self.locals.get(place.root) {
    Some(v) => v
    None => AbsVal::empty()
  }
  for step in place.path {
    cur = self.deref_val(cur).project(step, self.heap)
  }
  cur
}

///|
/// Write `val` to `place`, resolving object identities along the projection
/// path so nested field writes (`parent.child.secret = ...`) update the owning
/// heap object (`child`) rather than only the root container (`parent`).
fn DataflowState::write_place(
  self : DataflowState,
  place : Place,
  val : AbsVal,
  strong : Bool,
) -> Unit {
  let existing = match self.locals.get(place.root) {
    Some(v) => v
    None => AbsVal::empty()
  }
  if place.path.is_empty() {
    self.locals[place.root] = if strong {
      val
    } else {
      existing.join(val, 0, self.heap)
    }
    return
  }
  let mut cur = existing
  let mut owner_objs = cur.objects
  let mut owner_idx = 0
  for i in 0..<(place.path.length() - 1) {
    let next = self.deref_val(cur).project(place.path[i], self.heap)
    if !next.objects.is_empty() {
      owner_objs = next.objects
      owner_idx = i + 1
    }
    cur = next
  }
  if !owner_objs.is_empty() {
    let heap_strong = strong && owner_objs.length() == 1
    for obj_id in owner_objs {
      let cur_h = self.heap.get(obj_id).unwrap_or(AbsVal::empty())
      self.heap[obj_id] = cur_h.write_path(
        place.path,
        owner_idx,
        val,
        heap_strong,
        self.heap,
      )
    }
  } else {
    self.locals[place.root] = existing.write_path(
      place.path,
      0,
      val,
      strong,
      self.heap,
    )
  }
}

///|
/// Mutate a place (and any aliased heap objects) by side effect (e.g.
/// `by-side-effect` source/sanitizer or `pattern-propagators`). Never copies
/// source object identities into the destination.
fn DataflowState::mutate_place_by_side_effect(
  self : DataflowState,
  place : Place,
  val : AbsVal,
  strong : Bool,
) -> Unit {
  let taint_only = { ..val, objects: [], }
  let target = self.read_place(place)
  if !target.objects.is_empty() {
    let heap_strong = strong && target.objects.length() == 1
    for obj_id in target.objects {
      let cur_h = self.heap.get(obj_id).unwrap_or(AbsVal::empty())
      self.heap[obj_id] = if heap_strong {
        taint_only
      } else {
        cur_h.join(taint_only, 0, self.heap)
      }
    }
    if place.path.is_empty() {
      let cur_local = self.locals.get(place.root).unwrap_or(AbsVal::empty())
      if !cur_local.is_pure_ref() {
        self.locals[place.root] = if strong {
          { ..taint_only, objects: target.objects, }
        } else {
          {
            ..cur_local.join(taint_only, 0, self.heap),
            objects: target.objects,
          }
        }
      }
    } else if !target.is_pure_ref() {
      self.write_place(
        place,
        { ..taint_only, objects: target.objects, },
        strong,
      )
    }
  } else {
    self.write_place(place, taint_only, strong)
  }
}

///|
/// Pre-evaluated match of a taint source / sink / sanitizer / propagator.
priv struct SourceMatch {
  source_idx : Int32
  spec : TaintSource
  label_bit : UInt64
  range : Range
}

///|
priv struct SinkMatch {
  spec : TaintSink
  range : Range
}

///|
priv struct SanitizerMatch {
  spec : TaintSanitizer
  range : Range
}

///|
priv struct PropagatorMatch {
  spec : TaintPropagator
  range : Range
  from_span : (Int32, Int32)
  to_span : (Int32, Int32)
}

///|
/// Per-procedure indexed taint events: exact-span and site-anchored lookups
/// are O(1), while non-exact range checks scan only the current procedure's
/// non-exact entries and charge `budget.step()` per candidate.
priv struct ProcEvents {
  exact_sources : Map[(Int32, Int32), Array[SourceMatch]]
  range_sources : Array[SourceMatch]
  side_effect_sources_by_site : Map[(Int32, Int32), Array[SourceMatch]]
  exact_sinks : Map[(Int32, Int32), Array[SinkMatch]]
  range_sinks : Array[SinkMatch]
  exact_sanitizers : Map[(Int32, Int32), Array[SanitizerMatch]]
  range_sanitizers : Array[SanitizerMatch]
  side_effect_sanitizers_by_site : Map[(Int32, Int32), Array[SanitizerMatch]]
  propagators_by_site : Map[(Int32, Int32), Array[PropagatorMatch]]
  label_bits : Map[String, UInt64]
}

///|
fn[T] push_span_index(
  index : Map[(Int32, Int32), Array[T]],
  key : (Int32, Int32),
  item : T,
) -> Unit {
  match index.get(key) {
    Some(list) => list.push(item)
    None => index[key] = [item]
  }
}

///|
fn spans_overlap(a : (Int32, Int32), b : (Int32, Int32)) -> Bool {
  a.0 <= b.1 && b.0 <= a.1
}

///|
fn build_proc_events(
  p_start : Int32,
  p_end : Int32,
  sources : Array[SourceMatch],
  sinks : Array[SinkMatch],
  sanitizers : Array[SanitizerMatch],
  propagators : Array[PropagatorMatch],
  label_bits : Map[String, UInt64],
) -> ProcEvents {
  let proc_span = (p_start, p_end)
  let exact_sources : Map[(Int32, Int32), Array[SourceMatch]] = Map([])
  let range_sources : Array[SourceMatch] = []
  let side_effect_sources_by_site : Map[(Int32, Int32), Array[SourceMatch]] = Map([],
  )
  for sm in sources {
    let r_span = (sm.range.start, sm.range.end)
    let m_span = (sm.range.match_start, sm.range.match_end)
    if !spans_overlap(r_span, proc_span) && !spans_overlap(m_span, proc_span) {
      continue
    }
    if !(sm.spec.by_side_effect is No) {
      push_span_index(side_effect_sources_by_site, m_span, sm)
    }
    if !(sm.spec.by_side_effect is Only) {
      if sm.spec.exact {
        push_span_index(exact_sources, r_span, sm)
      } else {
        range_sources.push(sm)
      }
    }
  }
  let exact_sinks : Map[(Int32, Int32), Array[SinkMatch]] = Map([])
  let range_sinks : Array[SinkMatch] = []
  for sm in sinks {
    let r_span = (sm.range.start, sm.range.end)
    if !spans_overlap(r_span, proc_span) {
      continue
    }
    if sm.spec.exact {
      push_span_index(exact_sinks, r_span, sm)
    } else {
      range_sinks.push(sm)
    }
  }
  let exact_sanitizers : Map[(Int32, Int32), Array[SanitizerMatch]] = Map([])
  let range_sanitizers : Array[SanitizerMatch] = []
  let side_effect_sanitizers_by_site : Map[
    (Int32, Int32),
    Array[SanitizerMatch],
  ] = Map([])
  for san in sanitizers {
    let r_span = (san.range.start, san.range.end)
    let m_span = (san.range.match_start, san.range.match_end)
    if !spans_overlap(r_span, proc_span) && !spans_overlap(m_span, proc_span) {
      continue
    }
    if !(san.spec.by_side_effect is No) {
      push_span_index(side_effect_sanitizers_by_site, m_span, san)
    }
    if !(san.spec.by_side_effect is Only) {
      if san.spec.exact {
        push_span_index(exact_sanitizers, r_span, san)
      } else {
        range_sanitizers.push(san)
      }
    }
  }
  let propagators_by_site : Map[(Int32, Int32), Array[PropagatorMatch]] = Map([])
  for prop in propagators {
    let m_span = (prop.range.match_start, prop.range.match_end)
    if spans_overlap(m_span, proc_span) {
      push_span_index(propagators_by_site, m_span, prop)
    }
  }
  {
    exact_sources,
    range_sources,
    side_effect_sources_by_site,
    exact_sinks,
    range_sinks,
    exact_sanitizers,
    range_sanitizers,
    side_effect_sanitizers_by_site,
    propagators_by_site,
    label_bits,
  }
}

///|
fn span_equals(a : (Int32, Int32), b : (Int32, Int32)) -> Bool {
  a.0 == b.0 && a.1 == b.1
}

///|
fn span_in(inner : (Int32, Int32), outer : (Int32, Int32)) -> Bool {
  outer.0 <= inner.0 && inner.1 <= outer.1 && inner.0 <= inner.1
}

///|
fn origin_span(o : Origin) -> (Int32, Int32) {
  (o.start, o.end)
}

///|
fn apply_one_source(
  sm : SourceMatch,
  cur : TaintSet,
  label_bits : Map[String, UInt64],
) -> TaintSet {
  match sm.spec.requires {
    None => cur.union(TaintSet::singleton(sm.source_idx, sm.label_bit))
    Some(req) => {
      let next : Array[TaintFact] = []
      for f in cur.facts {
        let updated = if req.eval(f.labels, label_bits) {
          { source_idx: sm.source_idx, labels: f.labels | sm.label_bit, }
        } else {
          f
        }
        if next.length() < max_taint_facts && !next.contains(updated) {
          next.push(updated)
        }
      }
      { facts: next, }
    }
  }
}

///|
/// Apply a single `by-side-effect` source match to `tp`.
fn apply_side_effect_source_to_place(
  state : DataflowState,
  sm : SourceMatch,
  tp : Place,
  label_bits : Map[String, UInt64],
) -> Unit {
  let incoming = state.collapse_val(state.read_place(tp))
  match sm.spec.requires {
    None => {
      let added = TaintSet::singleton(sm.source_idx, sm.label_bit)
      state.mutate_place_by_side_effect(tp, AbsVal::from_taint(added), false)
    }
    Some(req) => {
      let next : Array[TaintFact] = []
      let mut changed = false
      for f in incoming.facts {
        let updated = if req.eval(f.labels, label_bits) {
          changed = true
          { source_idx: sm.source_idx, labels: f.labels | sm.label_bit, }
        } else {
          f
        }
        if next.length() < max_taint_facts && !next.contains(updated) {
          next.push(updated)
        }
      }
      if changed {
        state.mutate_place_by_side_effect(
          tp,
          AbsVal::from_taint({ facts: next, }),
          true,
        )
      }
    }
  }
}

///|
/// Apply all matching non-`Only` sources at `span` to `incoming`.
/// Returns `(result, any_matched)`.
fn ProcEvents::apply_sources(
  self : ProcEvents,
  span : (Int32, Int32),
  incoming : TaintSet,
  budget : Budget,
) -> (TaintSet, Bool) raise BudgetExceeded {
  let mut cur = incoming
  let mut any_matched = false
  if self.exact_sources.get(span) is Some(list) {
    for sm in list {
      budget.step()
      any_matched = true
      cur = apply_one_source(sm, cur, self.label_bits)
    }
  }
  for sm in self.range_sources {
    budget.step()
    if span_in(span, (sm.range.start, sm.range.end)) {
      any_matched = true
      cur = apply_one_source(sm, cur, self.label_bits)
    }
  }
  (cur, any_matched)
}

///|
fn ProcEvents::is_sanitized(
  self : ProcEvents,
  span : (Int32, Int32),
  budget : Budget,
) -> Bool raise BudgetExceeded {
  if self.exact_sanitizers.contains(span) {
    budget.step()
    return true
  }
  for san in self.range_sanitizers {
    budget.step()
    if span_in(span, (san.range.start, san.range.end)) {
      return true
    }
  }
  false
}

///|
fn SinkMatch::is_focused(self : SinkMatch) -> Bool {
  self.range.start != self.range.match_start ||
  self.range.end != self.range.match_end
}

///|
fn ProcEvents::check_sinks(
  self : ProcEvents,
  span : (Int32, Int32),
  taint : TaintSet,
  call_inputs_only : Bool,
  findings : Array[Range],
  budget : Budget,
) -> Unit raise BudgetExceeded {
  if taint.is_empty() {
    return
  }
  if self.exact_sinks.get(span) is Some(list) {
    for sm in list {
      budget.step()
      if call_inputs_only && sm.is_focused() {
        continue
      }
      if taint.satisfies(sm.spec.requires, self.label_bits) {
        findings.push(sm.range)
      }
    }
  }
  for sm in self.range_sinks {
    budget.step()
    if call_inputs_only && sm.is_focused() {
      continue
    }
    if span_in(span, (sm.range.start, sm.range.end)) &&
      taint.satisfies(sm.spec.requires, self.label_bits) {
      findings.push(sm.range)
    }
  }
}

///|
/// Write a newly allocated object at site `dst`. If `dst` already exists in
/// `self.heap` (re-executing inside a loop while a previous instance may still
/// be referenced by a loop-carried variable), weakly join instead of erasing
/// the previous iteration's object.
fn DataflowState::write_alloc(
  self : DataflowState,
  dst : Int32,
  obj_val : AbsVal,
) -> Unit {
  match self.heap.get(dst) {
    Some(prev) => self.heap[dst] = prev.join(obj_val, 0, self.heap)
    None => self.heap[dst] = obj_val
  }
}

///|
/// Apply matched source facts to `val` without breaking pure heap-reference
/// aliasing: when `val` uniquely references one heap object, update that
/// object's `direct` taint in place so subsequent side-effect sanitizers and
/// relabeling remain consistent across aliases.
fn apply_source_to_val(
  state : DataflowState,
  val : AbsVal,
  src : TaintSet,
) -> AbsVal {
  if val.is_pure_ref() && val.objects.length() == 1 {
    let oid = val.objects[0]
    let cur_h = state.heap.get(oid).unwrap_or(AbsVal::empty())
    state.heap[oid] = { ..cur_h, direct: src, }
    val
  } else {
    { ..val, direct: src, }
  }
}

///|
/// Apply `by-side-effect` sources and sanitizers anchored at a non-call
/// statement span (e.g. `let $STATUS = fill_secret($BUF)` focused on `$BUF`).
fn apply_site_side_effects(
  site_span : (Int32, Int32),
  state : DataflowState,
  cfg : Cfg,
  events : ProcEvents,
  budget : Budget,
) -> Unit raise BudgetExceeded {
  if events.side_effect_sources_by_site.get(site_span) is Some(src_list) {
    for sm in src_list {
      budget.step()
      let target_span = (sm.range.start, sm.range.end)
      if cfg.places_by_span.get(target_span) is Some(place) {
        apply_side_effect_source_to_place(state, sm, place, events.label_bits)
      }
    }
  }
  if events.side_effect_sanitizers_by_site.get(site_span) is Some(san_list) {
    for san in san_list {
      budget.step()
      let target_span = (san.range.start, san.range.end)
      if cfg.places_by_span.get(target_span) is Some(place) {
        state.mutate_place_by_side_effect(place, AbsVal::empty(), true)
      }
    }
  }
}

///|
/// Apply propagators anchored at a non-call statement/expression span (such as
/// `let $V = $BUF..write_string($DATA)` or `$X = $Y`). Returns updated value.
fn apply_site_propagators(
  site_span : (Int32, Int32),
  site_val : AbsVal,
  state : DataflowState,
  cfg : Cfg,
  events : ProcEvents,
  values_by_span : Map[(Int32, Int32), AbsVal],
  budget : Budget,
) -> AbsVal raise BudgetExceeded {
  guard events.propagators_by_site.get(site_span) is Some(prop_list) else {
    return site_val
  }
  let mut out_val = site_val
  for prop in prop_list {
    budget.step()
    let from_val = if span_equals(prop.from_span, site_span) {
      Some(out_val)
    } else if values_by_span.get(prop.from_span) is Some(v) {
      Some(v)
    } else if cfg.values_by_span.get(prop.from_span) is Some(vid) &&
      state.values.get(vid) is Some(v) {
      Some(v)
    } else if cfg.places_by_span.get(prop.from_span) is Some(fp) {
      Some(state.read_place(fp))
    } else {
      None
    }
    guard from_val is Some(src_v) else { continue }
    let src_taint = state.collapse_val(src_v)
    if src_taint.is_empty() {
      continue
    }
    let taint_only = AbsVal::from_taint(src_taint)
    match cfg.places_by_span.get(prop.to_span) {
      Some(to_place) if prop.spec.by_side_effect =>
        state.mutate_place_by_side_effect(to_place, taint_only, false)
      _ =>
        if span_equals(prop.to_span, site_span) || !prop.spec.by_side_effect {
          out_val = out_val.join(taint_only, 0, state.heap)
        }
    }
  }
  out_val
}

///|
/// Execute one basic block transfer function. When `collect_findings` is true
/// (final pass after fixpoint convergence), records sink hits into `findings`.
fn transfer_block(
  cfg : Cfg,
  block : BasicBlock,
  in_state : DataflowState,
  events : ProcEvents,
  budget : Budget,
  collect_findings : Bool,
  findings : Array[Range],
) -> DataflowState raise BudgetExceeded {
  let state = in_state.copy_budgeted(budget)
  let values_by_span : Map[(Int32, Int32), AbsVal] = Map([])
  for inst in block.insts {
    budget.step()
    match inst {
      BindParam(local_id, origin) => {
        let span = origin_span(origin)
        let (src_taint, _) = events.apply_sources(
          span,
          TaintSet::empty(),
          budget,
        )
        let init_obj = if !src_taint.is_empty() &&
          !events.is_sanitized(span, budget) {
          AbsVal::from_taint(src_taint)
        } else {
          AbsVal::empty()
        }
        // Give every parameter a unique negative heap object ID so local
        // aliases (`let alias = buf`) share mutations identically to locally
        // allocated objects.
        let param_obj_id = -(local_id + 1)
        state.heap[param_obj_id] = init_obj
        state.locals[local_id] = AbsVal::empty().with_object(param_obj_id)
      }
      Const(dst, origin) => {
        let span = origin_span(origin)
        let (src, matched) = events.apply_sources(
          span,
          TaintSet::empty(),
          budget,
        )
        let mut val = if matched {
          AbsVal::from_taint(src)
        } else {
          AbsVal::empty()
        }
        if events.is_sanitized(span, budget) {
          val = AbsVal::empty()
        }
        if collect_findings {
          events.check_sinks(
            span,
            state.collapse_val(val),
            false,
            findings,
            budget,
          )
        }
        if origin.start < origin.end {
          values_by_span[span] = val
        }
        state.values[dst] = val
      }
      Load(dst, place, origin) => {
        let span = origin_span(origin)
        let mut val = state.read_place(place)
        let (src, matched) = events.apply_sources(
          span,
          state.collapse_val(val),
          budget,
        )
        if matched {
          // Do not mutate the loaded object's heap entry on a read (e.g.
          // reading `raw` inside a non-exact source `approve(raw)` must not
          // retroactively relabel `raw` itself).
          val = { ..val, direct: src, }
        }
        if events.is_sanitized(span, budget) {
          val = AbsVal::empty()
        }
        if collect_findings {
          events.check_sinks(
            span,
            state.collapse_val(val),
            false,
            findings,
            budget,
          )
        }
        if origin.start < origin.end {
          values_by_span[span] = val
        }
        state.values[dst] = val
      }
      BindAnchor(dst, src_val, origin) => {
        let span = origin_span(origin)
        let mut val = state.values.get(src_val).unwrap_or(AbsVal::empty())
        val = apply_site_propagators(
          span, val, state, cfg, events, values_by_span, budget,
        )
        let (src, matched) = events.apply_sources(
          span,
          state.collapse_val(val),
          budget,
        )
        if matched {
          val = apply_source_to_val(state, val, src)
        }
        if events.is_sanitized(span, budget) {
          val = AbsVal::empty()
        }
        apply_site_side_effects(span, state, cfg, events, budget)
        if collect_findings {
          events.check_sinks(
            span,
            state.collapse_val(val),
            false,
            findings,
            budget,
          )
        }
        if origin.start < origin.end {
          values_by_span[span] = val
        }
        state.values[dst] = val
      }
      Store(place, src_val, origin) => {
        let span = origin_span(origin)
        let mut val = state.values.get(src_val).unwrap_or(AbsVal::empty())
        val = apply_site_propagators(
          span, val, state, cfg, events, values_by_span, budget,
        )
        let (src, matched) = events.apply_sources(
          span,
          state.collapse_val(val),
          budget,
        )
        if matched {
          val = apply_source_to_val(state, val, src)
        }
        if events.is_sanitized(span, budget) {
          val = AbsVal::empty()
        }
        state.write_place(place, val, true)
        apply_site_side_effects(span, state, cfg, events, budget)
        if collect_findings {
          events.check_sinks(
            span,
            state.collapse_val(val),
            false,
            findings,
            budget,
          )
        }
      }
      CompoundStore(place, rhs_val, origin) => {
        let span = origin_span(origin)
        let old = state.read_place(place)
        let rhs = state.values.get(rhs_val).unwrap_or(AbsVal::empty())
        let mut acc = state.collapse_val(old).combine(state.collapse_val(rhs))
        let mut combined = apply_site_propagators(
          span,
          AbsVal::from_taint(acc),
          state,
          cfg,
          events,
          values_by_span,
          budget,
        )
        acc = state.collapse_val(combined)
        let (src, matched) = events.apply_sources(span, acc, budget)
        if matched {
          acc = src
        }
        if events.is_sanitized(span, budget) {
          acc = TaintSet::empty()
        }
        combined = AbsVal::from_taint(acc)
        state.write_place(place, combined, true)
        apply_site_side_effects(span, state, cfg, events, budget)
        if collect_findings {
          events.check_sinks(span, acc, false, findings, budget)
        }
      }
      CheckSink(val_id, origin) =>
        if collect_findings {
          let val = state.values.get(val_id).unwrap_or(AbsVal::empty())
          events.check_sinks(
            origin_span(origin),
            state.collapse_val(val),
            false,
            findings,
            budget,
          )
        }
      Project(dst, base_val, proj, origin) => {
        let span = origin_span(origin)
        let base = state.deref_val(
          state.values.get(base_val).unwrap_or(AbsVal::empty()),
        )
        let mut val = base.project(proj, state.heap)
        val = apply_site_propagators(
          span, val, state, cfg, events, values_by_span, budget,
        )
        let (src, matched) = events.apply_sources(
          span,
          state.collapse_val(val),
          budget,
        )
        if matched {
          val = { ..val, direct: src, }
        }
        if events.is_sanitized(span, budget) {
          val = AbsVal::empty()
        }
        if collect_findings {
          events.check_sinks(
            span,
            state.collapse_val(val),
            false,
            findings,
            budget,
          )
        }
        if origin.start < origin.end {
          values_by_span[span] = val
        }
        state.values[dst] = val
      }
      Aggregate(dst, fields, origin) => {
        let span = origin_span(origin)
        let map : Map[Projection, AbsVal] = Map([])
        let mut overflow = TaintSet::empty()
        for entry in fields {
          let fv = state.values.get(entry.1).unwrap_or(AbsVal::empty())
          if map.length() >= max_fields_per_value && !map.contains(entry.0) {
            overflow = overflow.union(state.collapse_val(fv))
          } else {
            let truncated = fv.truncate(1)
            match map.get(entry.0) {
              Some(prev) => map[entry.0] = prev.join(truncated, 1, state.heap)
              None => map[entry.0] = truncated
            }
          }
        }
        let mut obj_val : AbsVal = {
          direct: overflow,
          fields: map,
          clean_overrides: Map([]),
          objects: [],
        }.truncate(0)
        obj_val = apply_site_propagators(
          span, obj_val, state, cfg, events, values_by_span, budget,
        )
        let (src, matched) = events.apply_sources(
          span,
          state.collapse_val(obj_val),
          budget,
        )
        if matched {
          obj_val = { ..obj_val, direct: src, }
        }
        if events.is_sanitized(span, budget) {
          obj_val = AbsVal::empty()
        }
        state.write_alloc(dst, obj_val)
        let val = AbsVal::empty().with_object(dst)
        if collect_findings {
          events.check_sinks(
            span,
            state.collapse_val(val),
            false,
            findings,
            budget,
          )
        }
        if origin.start < origin.end {
          values_by_span[span] = val
        }
        state.values[dst] = val
      }
      StructUpdate(dst, base_val, fields, origin) => {
        let span = origin_span(origin)
        let base_deref = state.deref_val(
          state.values.get(base_val).unwrap_or(AbsVal::empty()),
        )
        let mut obj_val = { ..base_deref.copy(), objects: [], }
        for entry in fields {
          let fv = state.values.get(entry.1).unwrap_or(AbsVal::empty())
          obj_val = obj_val.write_path(
            [Field(entry.0)],
            0,
            fv.truncate(1),
            true,
            state.heap,
          )
        }
        obj_val = obj_val.truncate(0)
        obj_val = apply_site_propagators(
          span, obj_val, state, cfg, events, values_by_span, budget,
        )
        let (src, matched) = events.apply_sources(
          span,
          state.collapse_val(obj_val),
          budget,
        )
        if matched {
          obj_val = { ..obj_val, direct: src, }
        }
        if events.is_sanitized(span, budget) {
          obj_val = AbsVal::empty()
        }
        state.write_alloc(dst, obj_val)
        let val = AbsVal::empty().with_object(dst)
        if collect_findings {
          events.check_sinks(
            span,
            state.collapse_val(val),
            false,
            findings,
            budget,
          )
        }
        if origin.start < origin.end {
          values_by_span[span] = val
        }
        state.values[dst] = val
      }
      Compute(dst, args, origin) => {
        let span = origin_span(origin)
        let mut acc = TaintSet::empty()
        for a in args {
          let av = state.values.get(a).unwrap_or(AbsVal::empty())
          acc = acc.combine(state.collapse_val(av))
        }
        let mut val = apply_site_propagators(
          span,
          AbsVal::from_taint(acc),
          state,
          cfg,
          events,
          values_by_span,
          budget,
        )
        acc = state.collapse_val(val)
        let (src, matched) = events.apply_sources(span, acc, budget)
        if matched {
          acc = src
        }
        if events.is_sanitized(span, budget) {
          acc = TaintSet::empty()
        }
        val = AbsVal::from_taint(acc)
        if collect_findings {
          events.check_sinks(span, acc, false, findings, budget)
        }
        if origin.start < origin.end {
          values_by_span[span] = val
        }
        state.values[dst] = val
      }
      GuardPass(origin) => {
        // Apply `by-side-effect` sources and sanitizers anchored on
        // `guard cond($X) else { ... }` ONLY on this continuation edge!
        let guard_span = origin_span(origin)
        if events.side_effect_sources_by_site.get(guard_span) is Some(src_list) {
          for sm in src_list {
            budget.step()
            let target_span = (sm.range.start, sm.range.end)
            if cfg.places_by_span.get(target_span) is Some(place) {
              apply_side_effect_source_to_place(
                state,
                sm,
                place,
                events.label_bits,
              )
            }
          }
        }
        if events.side_effect_sanitizers_by_site.get(guard_span) is Some(list) {
          for san in list {
            budget.step()
            let target_span = (san.range.start, san.range.end)
            if cfg.places_by_span.get(target_span) is Some(place) {
              state.mutate_place_by_side_effect(place, AbsVal::empty(), true)
            }
          }
        }
      }
      Call(dst, info) => {
        let call_span = origin_span(info.origin)
        // 1. Gather receiver and argument values & spans.
        let recv_val = match info.receiver {
          Some(r) => state.values.get(r).unwrap_or(AbsVal::empty())
          None => AbsVal::empty()
        }
        let mut combined_inputs = state.collapse_val(recv_val)
        for a in info.args {
          let av = state.values.get(a.value).unwrap_or(AbsVal::empty())
          combined_inputs = combined_inputs.combine(state.collapse_val(av))
        }
        let call_sanitized = events.is_sanitized(call_span, budget)
        // 2. Check unfocused call-operation sinks (`publish(...)`) on the
        //    call's inputs (skipping focused sinks that check the call's
        //    post-sanitization result, e.g. `publish(redact(secret))`).
        if collect_findings {
          if !call_sanitized {
            events.check_sinks(
              call_span, combined_inputs, true, findings, budget,
            )
          }
          for a in info.args {
            let av = state.values.get(a.value).unwrap_or(AbsVal::empty())
            events.check_sinks(
              origin_span(a.origin),
              state.collapse_val(av),
              false,
              findings,
              budget,
            )
          }
        }
        // 3. Default call transfer: store call result state in `heap[dst]` and
        //    represent the returned value as a pure heap reference so strong
        //    field overwrites (`r.secret = ""`) and side-effect sanitizers
        //    (`clean(a)`, `clean(rec.secret)`) remain authoritative across aliases.
        let mut ret_obj = if call_sanitized {
          AbsVal::empty()
        } else {
          AbsVal::from_taint(combined_inputs)
        }
        // 4. Apply explicit `pattern-propagators` matched ONLY on this call site!
        let mut recv_after = recv_val
        if events.propagators_by_site.get(call_span) is Some(prop_list) {
          for prop in prop_list {
            budget.step()
            let mut from_val : AbsVal? = None
            for a in info.args {
              if span_equals(prop.from_span, origin_span(a.origin)) {
                from_val = Some(
                  state.values.get(a.value).unwrap_or(AbsVal::empty()),
                )
                break
              }
            }
            if from_val is None &&
              info.receiver_origin is Some(ro) &&
              span_equals(prop.from_span, origin_span(ro)) {
              from_val = Some(recv_val)
            }
            if from_val is None && span_equals(prop.from_span, call_span) {
              from_val = Some(ret_obj)
            }
            if from_val is None && values_by_span.get(prop.from_span) is Some(v) {
              from_val = Some(v)
            }
            if from_val is None &&
              cfg.values_by_span.get(prop.from_span) is Some(vid) &&
              state.values.get(vid) is Some(v) {
              from_val = Some(v)
            }
            if from_val is None &&
              cfg.places_by_span.get(prop.from_span) is Some(fp) {
              from_val = Some(state.read_place(fp))
            }
            guard from_val is Some(src_v) else { continue }
            let src_taint = state.collapse_val(src_v)
            if src_taint.is_empty() {
              continue
            }
            let taint_only = AbsVal::from_taint(src_taint)
            let mut propagated_to_place : Place? = None
            if info.receiver_place is Some(rp) &&
              info.receiver_origin is Some(ro) &&
              span_equals(prop.to_span, origin_span(ro)) {
              propagated_to_place = Some(rp)
            }
            if propagated_to_place is None {
              for a in info.args {
                if span_equals(prop.to_span, origin_span(a.origin)) {
                  propagated_to_place = a.place
                  break
                }
              }
            }
            if propagated_to_place is None {
              propagated_to_place = cfg.places_by_span.get(prop.to_span)
            }
            let targets_receiver = info.receiver_origin is Some(ro) &&
              span_equals(prop.to_span, origin_span(ro))
            match propagated_to_place {
              Some(to_place) if prop.spec.by_side_effect => {
                state.mutate_place_by_side_effect(to_place, taint_only, false)
                if info.receiver_place == Some(to_place) {
                  recv_after = state.read_place(to_place)
                }
              }
              None if prop.spec.by_side_effect && targets_receiver => {
                for obj_id in recv_val.objects {
                  let cur_h = state.heap.get(obj_id).unwrap_or(AbsVal::empty())
                  state.heap[obj_id] = cur_h.join(taint_only, 0, state.heap)
                }
                if !recv_after.is_pure_ref() {
                  recv_after = recv_after.join(taint_only, 0, state.heap)
                }
              }
              _ =>
                if span_equals(prop.to_span, call_span) ||
                  !prop.spec.by_side_effect {
                  ret_obj = ret_obj.join(taint_only, 0, state.heap)
                  if targets_receiver && !recv_after.is_pure_ref() {
                    recv_after = recv_after.join(taint_only, 0, state.heap)
                  }
                }
            }
          }
        }
        // 5. Apply return-value sources / sanitizers.
        let (ret_src, ret_src_matched) = events.apply_sources(
          call_span,
          state.collapse_val(ret_obj),
          budget,
        )
        if ret_src_matched {
          ret_obj = { ..ret_obj, direct: ret_src, }
        }
        if call_sanitized {
          ret_obj = AbsVal::empty()
        }
        // 6. Commit `by-side-effect` sources and sanitizers matched on this call!
        if events.side_effect_sources_by_site.get(call_span) is Some(src_list) {
          for sm in src_list {
            budget.step()
            let target_span = (sm.range.start, sm.range.end)
            let target_place = find_call_target_place(
              info,
              target_span,
              cfg.places_by_span,
            )
            if target_place is Some(tp) {
              apply_side_effect_source_to_place(
                state,
                sm,
                tp,
                events.label_bits,
              )
              if info.receiver_place == Some(tp) {
                recv_after = state.read_place(tp)
              }
            }
          }
        }
        if events.side_effect_sanitizers_by_site.get(call_span)
          is Some(san_list) {
          for san in san_list {
            budget.step()
            let target_span = (san.range.start, san.range.end)
            let target_place = find_call_target_place(
              info,
              target_span,
              cfg.places_by_span,
            )
            if target_place is Some(tp) {
              state.mutate_place_by_side_effect(tp, AbsVal::empty(), true)
              if info.receiver_place == Some(tp) {
                recv_after = state.read_place(tp)
              }
            }
          }
        }
        // 7. Produce final call value (`ReceiverValue` for `x..f(y)` cascades!),
        //    honoring sanitizers on cascade expression results too.
        let final_val = if call_sanitized {
          AbsVal::empty()
        } else {
          match info.result {
            ReturnValue => {
              state.write_alloc(dst, ret_obj)
              AbsVal::empty().with_object(dst)
            }
            ReceiverValue => {
              let updated = match info.receiver_place {
                Some(rp) => state.read_place(rp)
                None => recv_after
              }
              if ret_src_matched {
                { ..updated, direct: ret_src, }
              } else {
                updated
              }
            }
          }
        }
        if collect_findings {
          events.check_sinks(
            call_span,
            state.collapse_val(final_val),
            false,
            findings,
            budget,
          )
        }
        if info.origin.start < info.origin.end {
          values_by_span[call_span] = final_val
        }
        state.values[dst] = final_val
      }
    }
  }
  state.prune_values(cfg.live_out_values[block.id])
}

///|
fn find_call_target_place(
  info : CfgCallInfo,
  target_span : (Int32, Int32),
  places_by_span : Map[(Int32, Int32), Place],
) -> Place? {
  if info.receiver_place is Some(rp) &&
    info.receiver_origin is Some(ro) &&
    span_equals(target_span, origin_span(ro)) {
    return Some(rp)
  }
  for a in info.args {
    if span_equals(target_span, origin_span(a.origin)) {
      return a.place
    }
  }
  places_by_span.get(target_span)
}

///|
/// Solve one procedure's CFG to a fixpoint and emit sink findings.
fn solve_proc_taint(
  cfg : Cfg,
  events : ProcEvents,
  budget : Budget,
  findings : Array[Range],
) -> Unit raise BudgetExceeded {
  let n = cfg.blocks.length()
  if n == 0 {
    return
  }
  let reachable = Array::make(n, false)
  let in_states : Array[DataflowState] = Array::makei(n, _ => {
    DataflowState::empty()
  })
  let out_states : Array[DataflowState] = Array::makei(n, _ => {
    DataflowState::empty()
  })
  let has_out = Array::make(n, false)
  let in_queue = Array::make(n, false)
  let queue : Array[Int32] = [cfg.entry]
  reachable[cfg.entry] = true
  in_queue[cfg.entry] = true
  let mut head = 0
  while head < queue.length() {
    budget.step()
    let bid = queue[head]
    head += 1
    in_queue[bid] = false
    let block = cfg.blocks[bid]
    let mut joined = DataflowState::empty()
    let mut first = true
    for pred in block.preds {
      if has_out[pred] {
        if first {
          joined = out_states[pred].copy_budgeted(budget)
          first = false
        } else {
          joined = joined.join_budgeted(out_states[pred], budget)
        }
      }
    }
    in_states[bid] = joined
    let new_out = transfer_block(
      cfg, block, joined, events, budget, false, findings,
    )
    if !has_out[bid] || !out_states[bid].equals(new_out) {
      out_states[bid] = new_out
      has_out[bid] = true
      match block.term {
        Jump(target) => {
          reachable[target] = true
          if !in_queue[target] {
            queue.push(target)
            in_queue[target] = true
          }
        }
        Branch(t, f) => {
          reachable[t] = true
          if !in_queue[t] {
            queue.push(t)
            in_queue[t] = true
          }
          reachable[f] = true
          if !in_queue[f] {
            queue.push(f)
            in_queue[f] = true
          }
        }
        Return | Raise | Stop => ()
      }
    }
  }
  // Collect findings in one clean final pass over converged reachable blocks.
  for bid in 0..<n {
    if reachable[bid] {
      ignore(
        transfer_block(
          cfg,
          cfg.blocks[bid],
          in_states[bid],
          events,
          budget,
          true,
          findings,
        ),
      )
    }
  }
}

///|
/// Prefix-max sorted interval index for O(log M + K) budgeted range overlap
/// queries per procedure.
priv struct SpanIndex[T] {
  items : Array[(Int32, Int32, T)]
  prefix_max_end : Array[Int32]
}

///|
fn[T] SpanIndex::build(entries : Array[(Int32, Int32, T)]) -> SpanIndex[T] {
  entries.sort_by((a, b) => {
    if a.0 != b.0 {
      a.0.compare(b.0)
    } else {
      a.1.compare(b.1)
    }
  })
  let prefix_max_end = Array::make(entries.length(), 0)
  let mut cur_max = -1
  for i, entry in entries {
    if entry.1 > cur_max {
      cur_max = entry.1
    }
    prefix_max_end[i] = cur_max
  }
  { items: entries, prefix_max_end, }
}

///|
fn[T] SpanIndex::upper_bound_start(self : SpanIndex[T], limit : Int32) -> Int32 {
  let mut lo = 0
  let mut hi = self.items.length()
  while lo < hi {
    let mid = lo + (hi - lo) / 2
    if self.items[mid].0 <= limit {
      lo = mid + 1
    } else {
      hi = mid
    }
  }
  lo
}

///|
fn[T] SpanIndex::has_overlap(
  self : SpanIndex[T],
  p_start : Int32,
  p_end : Int32,
  budget : Budget,
) -> Bool raise BudgetExceeded {
  let hi = self.upper_bound_start(p_end)
  for i in hi>..0 {
    if self.prefix_max_end[i] < p_start {
      break
    }
    budget.step()
    if self.items[i].1 >= p_start {
      return true
    }
  }
  false
}

///|
fn[T] SpanIndex::query_overlapping(
  self : SpanIndex[T],
  p_start : Int32,
  p_end : Int32,
  budget : Budget,
  on_match : (T) -> Unit,
) -> Unit raise BudgetExceeded {
  let hi = self.upper_bound_start(p_end)
  for i in hi>..0 {
    if self.prefix_max_end[i] < p_start {
      break
    }
    budget.step()
    if self.items[i].1 >= p_start {
      on_match(self.items[i].2)
    }
  }
}

///|
fn range_envelope(r : Range) -> (Int32, Int32) {
  let s = if r.start < r.match_start { r.start } else { r.match_start }
  let e = if r.end > r.match_end { r.end } else { r.match_end }
  (s, e)
}

///|
/// Evaluate a `TaintSpec` rule on the file's `SyntaxTree` via its `FlowProgram`.
fn Evaluation::taint(
  self : Evaluation,
  spec : TaintSpec,
) -> Array[Range] raise BudgetExceeded {
  // Match sources and sinks BEFORE lowering flow IR so files with no matches
  // incur zero lowering work.
  let label_bits : Map[String, UInt64] = Map([])
  let mut next_bit = 0
  fn bit_for(label : String) -> UInt64 {
    match label_bits.get(label) {
      Some(b) => b
      None => {
        let b = if next_bit < 64 { 1UL << next_bit } else { 0UL }
        next_bit += 1
        label_bits[label] = b
        b
      }
    }
  }

  let source_entries : Array[(Int32, Int32, SourceMatch)] = []
  for idx, s in spec.sources {
    let label_bit = bit_for(s.label)
    for r in self.formula(s.formula) {
      let (env_s, env_e) = range_envelope(r)
      source_entries.push(
        (env_s, env_e, { source_idx: idx, spec: s, label_bit, range: r, }),
      )
    }
  }
  if source_entries.is_empty() {
    return []
  }
  let sink_entries : Array[(Int32, Int32, SinkMatch)] = []
  for s in spec.sinks {
    for r in self.formula(s.formula) {
      sink_entries.push((r.start, r.end, { spec: s, range: r, }))
    }
  }
  if sink_entries.is_empty() {
    return []
  }
  guard self.tree.flow_program_bounded(self.language, self.budget)
    is Some(program) else {
    return []
  }
  let sanitizer_entries : Array[(Int32, Int32, SanitizerMatch)] = []
  for s in spec.sanitizers {
    for r in self.formula(s.formula) {
      let (env_s, env_e) = range_envelope(r)
      sanitizer_entries.push((env_s, env_e, { spec: s, range: r, }))
    }
  }
  let propagator_entries : Array[(Int32, Int32, PropagatorMatch)] = []
  for p in spec.propagators {
    for r in self.formula(p.formula) {
      guard r.bindings.get(p.from) is Some(fb) else { continue }
      guard r.bindings.get(p.to) is Some(tb) else { continue }
      propagator_entries.push(
        (
          r.match_start,
          r.match_end,
          {
            spec: p,
            range: r,
            from_span: (fb.start, fb.end),
            to_span: (tb.start, tb.end),
          },
        ),
      )
    }
  }
  let source_idx = SpanIndex::build(source_entries)
  let sink_idx = SpanIndex::build(sink_entries)
  let sanitizer_idx = SpanIndex::build(sanitizer_entries)
  let propagator_idx = SpanIndex::build(propagator_entries)
  let findings : Array[Range] = []
  for proc in program.procs {
    self.budget.step()
    let p_start = proc.origin.start
    let p_end = proc.origin.end
    // O(log M + K) budgeted check to skip procedures without sinks.
    if !sink_idx.has_overlap(p_start, p_end, self.budget) {
      continue
    }
    let proc_sources : Array[SourceMatch] = []
    source_idx.query_overlapping(p_start, p_end, self.budget, sm => {
      proc_sources.push(sm)
    })
    let proc_sinks : Array[SinkMatch] = []
    sink_idx.query_overlapping(p_start, p_end, self.budget, sm => {
      proc_sinks.push(sm)
    })
    let proc_sanitizers : Array[SanitizerMatch] = []
    sanitizer_idx.query_overlapping(p_start, p_end, self.budget, san => {
      proc_sanitizers.push(san)
    })
    let proc_propagators : Array[PropagatorMatch] = []
    propagator_idx.query_overlapping(p_start, p_end, self.budget, prop => {
      proc_propagators.push(prop)
    })
    let proc_events = build_proc_events(
      p_start, p_end, proc_sources, proc_sinks, proc_sanitizers, proc_propagators,
      label_bits,
    )
    let cfg = Cfg::build(proc, proc_events.propagators_by_site, self.budget)
    solve_proc_taint(cfg, proc_events, self.budget, findings)
  }
  findings
}
