// Pike VM with capture group slots for budgeted capture extraction (`fix-regex`).

///|
priv struct CaptureThreads {
  states : Array[Int32]
  slots : Array[FixedArray[Int32]]
  stamps : FixedArray[Int32]
  mut generation : Int32
}

///|
fn CaptureThreads::CaptureThreads(n : Int32) -> CaptureThreads {
  { states: [], slots: [], stamps: FixedArray::make(n, -1), generation: 0, }
}

///|
fn CaptureThreads::clear(self : CaptureThreads) -> Unit {
  self.states.clear()
  self.slots.clear()
  if self.generation == 0x7FFF_FFFF {
    self.stamps.fill(-1)
    self.generation = 0
  } else {
    self.generation += 1
  }
}

///|
priv enum CapWork {
  Visit(Int32)
  Restore(Int32, Int32)
}

///|
priv struct CaptureProgram {
  states : Array[FState]
  start : Int32
  num_slots : Int32
  anchored : Bool
  has_empty : Bool
  mut clist : CaptureThreads
  mut nlist : CaptureThreads
  work : Array[CapWork]
  scratch_slots : FixedArray[Int32]
}

///|
fn compile_capture(hir : @hir.Hir, capture_count : Int32) -> CaptureProgram {
  let compiler : FindCompiler = { nodes: [], with_captures: true, }
  let open0 = compiler.add(BCapture(0))
  let compiled = compiler.c(hir)
  let close0 = compiler.add(BCapture(1))
  let matched = compiler.add(BMatch)
  compiler.patch(open0, compiled.start)
  compiler.patch(compiled.end, close0)
  compiler.patch(close0, matched)
  let states = compiler.nodes.map(node => {
    match node.kind {
      BByte(lo, hi) => FByte(lo, hi, node.next)
      BUnion => FSplit(node.alts)
      BUnionReverse => FSplit(node.alts.rev())
      BEmpty => FSplit([node.next])
      BLook(look) => FLook(look, node.next)
      BCapture(slot) => FCapture(slot, node.next)
      BMatch => FMatch
      BFail => FFail
    }
  })
  let anchored = hir.properties().look_set_prefix().contains(Start)
  let has_empty = match hir.properties().minimum_len() {
    Some(0) => true
    _ => false
  }
  let n = states.length()
  let num_slots = (capture_count + 1) * 2
  {
    states,
    start: open0,
    num_slots,
    anchored,
    has_empty,
    clist: CaptureThreads(n),
    nlist: CaptureThreads(n),
    work: [],
    scratch_slots: FixedArray::make(num_slots, -1),
  }
}

///|
fn CaptureProgram::add_thread_bounded(
  self : CaptureProgram,
  list : CaptureThreads,
  hay : BytesView,
  pos : Int32,
  state : Int32,
  initial_slots : FixedArray[Int32]?,
  budget : Ref[Int32],
) -> Bool {
  budget.val -= 1 + self.num_slots / 4
  if budget.val < 0 {
    return false
  }
  let slots = self.scratch_slots
  match initial_slots {
    Some(src) =>
      for i in 0..<self.num_slots {
        slots[i] = src[i]
      }
    None => slots.fill(-1)
  }
  self.work.clear()
  self.work.push(Visit(state))
  while self.work.pop() is Some(item) {
    budget.val -= 1
    if budget.val < 0 {
      self.work.clear()
      return false
    }
    match item {
      Restore(slot, old) => slots[slot] = old
      Visit(s) => {
        if list.stamps[s] == list.generation {
          continue
        }
        list.stamps[s] = list.generation
        match self.states[s] {
          FSplit(targets) =>
            for i = targets.length() - 1; i >= 0; i = i - 1 {
              self.work.push(Visit(targets[i]))
            }
          FLook(look, next) =>
            if look_matches(look, hay, pos) {
              self.work.push(Visit(next))
            }
          FCapture(slot, next) => {
            if slot >= 0 && slot < self.num_slots {
              self.work.push(Restore(slot, slots[slot]))
              slots[slot] = pos
            }
            self.work.push(Visit(next))
          }
          FFail => ()
          FByte(_) | FMatch => {
            budget.val -= 1 + self.num_slots / 4
            if budget.val < 0 {
              self.work.clear()
              return false
            }
            list.states.push(s)
            list.slots.push(slots.copy())
          }
        }
      }
    }
  }
  true
}

///|
fn CaptureProgram::search_bounded(
  self : CaptureProgram,
  hay : BytesView,
  from : Int32,
  budget : Ref[Int32],
) -> Result[FixedArray[Int32]?, Unit] {
  self.clist.clear()
  self.nlist.clear()
  let mut clist = self.clist
  let mut nlist = self.nlist
  let len = hay.length()
  let mut matched : FixedArray[Int32]? = None
  for pos = from; pos <= len; pos = pos + 1 {
    if matched is None && (!self.anchored || pos == from) {
      if !self.add_thread_bounded(clist, hay, pos, self.start, None, budget) {
        self.clist = clist
        self.nlist = nlist
        return Err(())
      }
    }
    budget.val -= 1 + clist.states.length()
    if budget.val < 0 {
      self.clist = clist
      self.nlist = nlist
      return Err(())
    }
    if clist.states.length() == 0 {
      if matched is Some(_) || self.anchored {
        break
      }
      clist.clear()
      continue
    }
    nlist.clear()
    for i in 0..<clist.states.length() {
      let thread_slots = clist.slots[i]
      match self.states[clist.states[i]] {
        FMatch => {
          matched = Some(thread_slots)
          break
        }
        FByte(lo, hi, next) =>
          if pos < len {
            let b = hay[pos].to_int()
            if b >= lo && b <= hi {
              if !self.add_thread_bounded(
                  nlist,
                  hay,
                  pos + 1,
                  next,
                  Some(thread_slots),
                  budget,
                ) {
                self.clist = clist
                self.nlist = nlist
                return Err(())
              }
            }
          }
        _ => ()
      }
    }
    let tmp = clist
    clist = nlist
    nlist = tmp
  }
  self.clist = clist
  self.nlist = nlist
  Ok(matched)
}

///|
fn Regex::capture_program(self : Regex) -> CaptureProgram {
  match self.capture_program {
    Some(program) => program
    None => {
      let program = compile_capture(self.hir, self.capture_count)
      self.capture_program = Some(program)
      program
    }
  }
}

///|
/// Leftmost-first match with capture group byte spans starting at or after
/// `start`, charging search work against `budget`.
/// Group 0 is the full match; groups `1..=capture_count` are capturing groups.
pub fn Regex::captures_at_bounded(
  self : Regex,
  haystack : BytesView,
  start : Int32,
  budget : Ref[Int32],
) -> Result[Array[(Int32, Int32)?]?, Unit] {
  let len = haystack.length()
  if start < 0 || start > len + 1 {
    abort("invalid span \{start}..\{len} for haystack of length \{len}")
  }
  if start > len {
    return Ok(None)
  }
  let program = self.capture_program()
  let mut from = start
  let mut m = match program.search_bounded(haystack, from, budget) {
    Ok(found) => found
    Err(_) => return Err(())
  }
  if self.utf8 && program.has_empty {
    while m is Some(slots) && !is_char_boundary(haystack, slots[1]) {
      from += 1
      if from > len {
        return Ok(None)
      }
      m = match program.search_bounded(haystack, from, budget) {
        Ok(found) => found
        Err(_) => return Err(())
      }
    }
  }
  match m {
    None => Ok(None)
    Some(slots) => {
      let groups = Array::makei(self.capture_count + 1, g => {
        let s = slots[g * 2]
        let e = slots[g * 2 + 1]
        if s >= 0 && e >= 0 {
          Some((s, e))
        } else {
          None
        }
      })
      Ok(Some(groups))
    }
  }
}
