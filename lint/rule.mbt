// Rules and their evaluation. The semantics of the operators are Semgrep's:
// every formula evaluates to a list of ranges with bindings, and the operators
// combine these lists.

///|
/// The severity of a finding.
#derive(Eq, Debug)
pub(all) enum Severity {
  Info
  Warning
  Error
  Low
  Medium
  High
  Critical
}

///|
pub impl Show for Severity with fn output(self, logger) {
  logger.write_string(
    match self {
      Info => "INFO"
      Warning => "WARNING"
      Error => "ERROR"
      Low => "LOW"
      Medium => "MEDIUM"
      High => "HIGH"
      Critical => "CRITICAL"
    },
  )
}

///|
/// The condition of `metavariable-regex`.
pub struct MetavariableRegex {
  metavariable : String
  source : String
  priv regex : @regex.Regex
}

///|
/// Compile a `metavariable-regex` condition. The error is the message of an
/// invalid or unsupported regular expression.
pub fn MetavariableRegex::new(
  metavariable : String,
  source : String,
) -> Result[MetavariableRegex, String] {
  Ok({ metavariable, source, regex: compile_regex(source), }) catch {
    InvalidRegex(message) => Err(message)
  }
}

///|
/// What a rule looks for.
pub(all) enum Formula {
  /// `pattern`
  Pattern(Pattern)
  /// `pattern-inside`, or `pattern-not-inside` when negated.
  Inside(Pattern)
  /// `pattern-either`
  Either(Array[Formula])
  /// `patterns`
  All(
    positive~ : Array[Formula],
    negative~ : Array[Formula],
    conditions~ : Array[MetavariableRegex],
  )
}

///|
/// A rule compiled for one language.
pub(all) struct Rule {
  id : String
  message : String
  severity : Severity
  language : Language
  formula : Formula
  /// The replacement for the matched code.
  fix : String?
  metadata : Json
  /// The files the rule is for. `check_file` knows no path, so it is up to its
  /// caller to leave out the rules for other files.
  paths : PathFilter
}

///|
/// What a metavariable stood for in a finding.
pub(all) struct Capture {
  name : String
  start : Int32
  end : Int32
}

///|
/// A place where a rule matched.
pub(all) struct Finding {
  rule : Rule
  start : Int32
  end : Int32
  message : String
  fix : String?
  captures : Array[Capture]
  /// Suppressed by a `nosemgrep` comment.
  ignored : Bool
}

///|
priv struct Range {
  start : Int32
  end : Int32
  bindings : Map[String, Binding]
  /// Comes from `pattern-inside`.
  inside : Bool
}

///|
priv struct Evaluation {
  language : Language
  tree : SyntaxTree
  budget : Budget
  /// The metavariables something outside their pattern depends on.
  used : Map[String, Unit]
}

///|
/// The metavariables that a rule uses more than once, or in its texts.
fn Rule::used_metavariables(self : Rule) -> Map[String, Unit] {
  let counts : Map[String, Int32] = Map([])
  fn count(name : String) {
    counts[name] = counts.get_or_default(name, 0) + 1
  }

  fn visit(formula : Formula) -> Unit {
    match formula {
      Pattern(pattern) | Inside(pattern) => pattern.metavariables.each(count)
      Either(formulas) => formulas.each(visit)
      All(positive~, negative~, conditions~) => {
        positive.each(visit)
        negative.each(visit)
        for condition in conditions {
          // Once in the pattern, and once here.
          count(condition.metavariable)
        }
      }
    }
  }

  visit(self.formula)
  let used : Map[String, Unit] = Map([])
  for name, n in counts {
    if n > 1 ||
      self.message.contains(name) ||
      (self.fix is Some(fix) && fix.contains(name)) {
      used[name] = ()
    }
  }
  used
}

///|
/// Whether the bindings the two ranges share are to the same code.
fn Evaluation::compatible(
  self : Evaluation,
  a : Range,
  b : Range,
) -> Bool raise BudgetExceeded {
  for name, binding in a.bindings {
    if b.bindings.get(name) is Some(other) &&
      !self.tree.same_binding(binding, other, self.budget) {
      return false
    }
  }
  true
}

///|
fn Range::is_in(self : Range, other : Range) -> Bool {
  other.start <= self.start && self.end <= other.end
}

///|
/// The ranges of either list that are in one of the other list, with the
/// bindings of both. A `pattern-inside` range never replaces the range of a
/// `pattern`.
fn Evaluation::intersect(
  self : Evaluation,
  xs : Array[Range],
  ys : Array[Range],
) -> Array[Range] raise BudgetExceeded {
  let result = []
  let index = RangeIndex::new(ys)
  for x in xs {
    for i in index.nested(x, self.budget) {
      let y = ys[i]
      let smaller = if x.is_in(y) && (!x.inside || y.inside) {
        x
      } else if y.is_in(x) && (!y.inside || x.inside) {
        y
      } else {
        continue
      }
      if self.compatible(x, y) {
        // A fix copies the code from inside the range it replaces.
        let (inner, outer) = if y.is_in(x) && !x.is_in(y) {
          (y, x)
        } else {
          (x, y)
        }
        let bindings = inner.bindings.copy()
        for name, binding in outer.bindings {
          if !bindings.contains(name) {
            bindings[name] = binding
          }
        }
        result.push({ ..smaller, bindings, })
      }
    }
  }
  self.distinct(result)
}

///|
/// Without the ranges that differ from another one only in metavariables
/// nothing depends on. Combining lists would multiply them.
fn Evaluation::distinct(
  self : Evaluation,
  ranges : Array[Range],
) -> Array[Range] {
  let seen : Map[(Int32, Int32, Bool, Array[(String, Int32, Int32)]), Unit] = Map([],
  )
  ranges.filter(range => {
    let bindings = []
    for name, binding in range.bindings {
      if self.used.contains(name) {
        bindings.push((name, binding.start, binding.end))
      }
    }
    bindings.sort()
    let key = (range.start, range.end, range.inside, bindings)
    let is_new = !seen.contains(key)
    seen[key] = ()
    is_new
  })
}

///|
fn Evaluation::formula(
  self : Evaluation,
  formula : Formula,
) -> Array[Range] raise BudgetExceeded {
  match formula {
    Pattern(pattern) => self.pattern(pattern, false)
    Inside(pattern) => self.pattern(pattern, true)
    Either(formulas) => {
      let result = []
      for formula in formulas {
        result.append(self.formula(formula))
      }
      self.distinct(result)
    }
    All(positive~, negative~, conditions~) => {
      // `pattern-inside` comes last, whatever the order in the rule.
      let plain = []
      let mixed = []
      let inside = []
      for formula in positive {
        let ranges = self.formula(formula)
        if ranges.is_empty() {
          return []
        }
        if ranges.iter().all(range => range.inside) {
          inside.push(ranges)
        } else if ranges.iter().any(range => range.inside) {
          mixed.push(ranges)
        } else {
          plain.push(ranges)
        }
      }
      let all = [..plain, ..mixed, ..inside]
      guard all.get(0) is Some(first) else { return [] }
      let mut ranges = first
      for i in 1..<all.length() {
        if ranges.is_empty() {
          return []
        }
        ranges = self.intersect(ranges, all[i])
      }
      for formula in negative {
        if ranges.is_empty() {
          return []
        }
        let excluded = RangeIndex::new(self.formula(formula))
        let kept = []
        for range in ranges {
          if !self.is_excluded(range, excluded) {
            kept.push(range)
          }
        }
        ranges = kept
      }
      ranges.filter(range => {
        conditions.iter().all(condition => self.satisfies(range, condition))
      })
    }
  }
}

///|
fn Evaluation::pattern(
  self : Evaluation,
  pattern : Pattern,
  inside : Bool,
) -> Array[Range] raise BudgetExceeded {
  let first_only = !pattern.metavariables
    .iter()
    .any(name => self.used.contains(name))
  pattern
  .matches(self.language, self.tree, self.budget, first_only)
  .map(found => {
    start: found.start,
    end: found.end,
    bindings: found.bindings,
    inside,
  })
}

///|
/// Whether a negated formula removes the range: `pattern-not` when it matches
/// the same range, `pattern-not-inside` when it matches one around it.
fn Evaluation::is_excluded(
  self : Evaluation,
  range : Range,
  excluded : RangeIndex,
) -> Bool raise BudgetExceeded {
  excluded.any_around(range, self.budget, position => {
    let other = excluded.ranges[position]
    (other.inside || other.is_in(range)) && self.compatible(range, other)
  })
}

///|
/// As in Semgrep, the regular expression has to match at the start of the
/// code the metavariable stands for.
fn Evaluation::satisfies(
  self : Evaluation,
  range : Range,
  condition : MetavariableRegex,
) -> Bool {
  guard range.bindings.get(condition.metavariable) is Some(binding) else {
    return false
  }
  let text = self.tree.source.bytes[binding.start:binding.end]
  condition.regex.find(text) is Some((0, _))
}

///|
/// Replace the metavariables of `text`. Those without a binding stay.
fn interpolate(text : String, value : (String) -> String?) -> String {
  let result = StringBuilder()
  let mut copied = 0
  let mut i = 0
  while i < text.length() {
    if text[i] == '$' {
      let start = if text.clamped_view(start=i + 1, end=i + 4) == "..." {
        i + 4
      } else {
        i + 1
      }
      let end = metavariable_end(text, start)
      if end > start &&
        value(text.clamped_view(start=i, end~).to_owned()) is Some(code) {
        result.write_view(text.clamped_view(start=copied, end=i))
        result.write_string(code)
        copied = end
        i = end
        continue
      }
    }
    i += 1
  }
  result.write_view(text.clamped_view(start=copied))
  result.to_string()
}

///|
/// The most code a message shows for a metavariable, in bytes.
let max_message_code = 1000

///|
/// Run a rule on a file.
pub fn Rule::check(
  self : Rule,
  tree : SyntaxTree,
  budget : Budget,
) -> Array[Finding] raise BudgetExceeded {
  let evaluation = {
    language: self.language,
    tree,
    budget,
    used: self.used_metavariables(),
  }
  let ranges = evaluation.formula(self.formula)
  let source = tree.source
  let suppressions = Suppressions::new(source)
  let seen : Map[(Int32, Int32, String), Unit] = Map([])
  let findings = []
  for range in ranges {
    let message = interpolate(self.message, name => {
      range.bindings
      .get(name)
      .map(b => source.excerpt(b.start, b.end, max_bytes=max_message_code))
    })
    if seen.contains((range.start, range.end, message)) {
      continue
    }
    seen[(range.start, range.end, message)] = ()
    // Rewriting code the parser did not understand is not safe.
    fn is_intact(start : Int32, end : Int32) {
      !tree.errors.iter().any(e => e.0 <= end && start <= e.1)
    }

    let fix = match self.fix {
      // Parentheses are kept: `$X` may end up next to another operator.
      Some(fix) if is_intact(range.start, range.end) => {
        let mut intact = true
        let text = interpolate(fix, name => {
          range.bindings
          .get(name)
          .map(b => {
            intact = intact && is_intact(b.outer_start, b.outer_end)
            source.text(b.outer_start, b.outer_end)
          })
        })
        if intact {
          Some(text)
        } else {
          None
        }
      }
      _ => None
    }
    findings.push({
      rule: self,
      start: range.start,
      end: range.end,
      message,
      fix,
      captures: range.bindings
      .to_array()
      .map(entry => { name: entry.0, start: entry.1.start, end: entry.1.end, }),
      ignored: suppressions.apply_to(self.id, range.start),
    })
  }
  findings.sort_by((a, b) => {
    if a.start != b.start {
      a.start.compare(b.start)
    } else {
      a.end.compare(b.end)
    }
  })
  findings
}

///|
/// Apply the fixes of findings to the file. Where two overlap, the one that
/// starts first (then the longer one) is applied; run again for the others.
/// Returns the new content and how many fixes were applied.
pub fn apply_fixes(
  source : Source,
  findings : Array[Finding],
) -> (Bytes, Int32) {
  let edits = findings.filter(f => f.fix is Some(_) && !f.ignored)
  edits.sort_by((a, b) => {
    if a.start != b.start {
      a.start.compare(b.start)
    } else {
      b.end.compare(a.end)
    }
  })
  let chunks : Array[Bytes] = []
  let mut position = 0
  let mut applied = 0
  for edit in edits {
    if edit.start < position || (applied > 0 && edit.end == position) {
      continue
    }
    guard edit.fix is Some(fix) else { continue }
    chunks.push(source.bytes[position:edit.start].to_owned())
    chunks.push(@utf8.encode(fix))
    position = edit.end
    applied += 1
  }
  chunks.push(source.bytes[position:].to_owned())
  (Bytes::from_array(chunks.iter().flat_map(b => b.iter()).collect()), applied)
}
