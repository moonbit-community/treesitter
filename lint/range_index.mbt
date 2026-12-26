// Finding the ranges around or inside another one, without a look at them all.

///|
/// A list of ranges, by where they start.
///
/// The sorted ranges are read as a balanced search tree: the root of the part
/// from `low` to `high` is in its middle, and what is before and after that
/// are the subtrees.
priv struct RangeIndex {
  ranges : Array[Range]
  /// Positions in `ranges`, sorted by the start of the range.
  order : Array[Int32]
  /// For each place in `order`, the last end in the subtree it is the root of.
  last_ends : Array[Int32]
  /// All of them come from `pattern-inside`.
  all_inside : Bool
}

///|
fn RangeIndex::RangeIndex(ranges : Array[Range]) -> RangeIndex {
  let order = Array::makei(ranges.length(), i => i)
  order.sort_by((a, b) => ranges[a].start.compare(ranges[b].start))
  let last_ends = Array::make(ranges.length(), 0)
  fn fill(low : Int32, high : Int32) -> Int32 {
    guard low < high else { return -1 }
    let middle = low + (high - low) / 2
    let last = @cmp.maximum(
      ranges[order[middle]].end,
      @cmp.maximum(fill(low, middle), fill(middle + 1, high)),
    )
    last_ends[middle] = last
    last
  }

  ignore(fill(0, ranges.length()))
  {
    ranges,
    order,
    last_ends,
    all_inside: ranges.iter().all(range => range.inside),
  }
}

///|
/// Whether `accept` takes one of the ranges that `range` is in, equal ones
/// included. It gets their positions, until it takes one. Each range looked at
/// is a step.
fn RangeIndex::any_around(
  self : RangeIndex,
  range : Range,
  budget : Budget,
  accept : (Int32) -> Bool raise BudgetExceeded,
) -> Bool raise BudgetExceeded {
  fn visit(low : Int32, high : Int32) -> Bool raise BudgetExceeded {
    guard low < high else { return false }
    let middle = low + (high - low) / 2
    guard self.last_ends[middle] >= range.end else { return false }
    budget.step()
    if visit(low, middle) {
      return true
    }
    let position = self.order[middle]
    let other = self.ranges[position]
    // Those after it do not start earlier.
    guard other.start <= range.start else { return false }
    (range.is_in(other) && accept(position)) || visit(middle + 1, high)
  }

  visit(0, self.order.length())
}

///|
/// The positions of the ranges that `range` is in, or that are in it, in
/// order. Those in it are left out when none can take its place, as all come
/// from `pattern-inside` and it does not.
fn RangeIndex::nested(
  self : RangeIndex,
  range : Range,
  budget : Budget,
) -> Array[Int32] raise BudgetExceeded {
  let found = []
  ignore(
    self.any_around(range, budget, position => {
      found.push(position)
      false
    }),
  )
  if range.inside || !self.all_inside {
    // The first one that does not start before the range.
    let mut low = 0
    let mut high = self.order.length()
    while low < high {
      let middle = low + (high - low) / 2
      if self.ranges[self.order[middle]].start < range.start {
        low = middle + 1
      } else {
        high = middle
      }
    }
    for i in low..<self.order.length() {
      let other = self.ranges[self.order[i]]
      if other.start > range.end {
        break
      }
      if range.is_in(other) {
        // Found above.
        continue
      }
      budget.step()
      if other.is_in(range) {
        found.push(self.order[i])
      }
    }
  }
  found.sort()
  found
}

///|
/// The positions of the ranges that are inside `scope` (equal ones included),
/// in order.
fn RangeIndex::inside(
  self : RangeIndex,
  scope : Range,
  budget : Budget,
) -> Array[Int32] raise BudgetExceeded {
  let found = []
  let mut low = 0
  let mut high = self.order.length()
  while low < high {
    let middle = low + (high - low) / 2
    if self.ranges[self.order[middle]].start < scope.start {
      low = middle + 1
    } else {
      high = middle
    }
  }
  for i in low..<self.order.length() {
    let position = self.order[i]
    let other = self.ranges[position]
    if other.start > scope.end {
      break
    }
    budget.step()
    if other.is_in(scope) {
      found.push(position)
    }
  }
  found.sort()
  found
}
