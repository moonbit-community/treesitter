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
/// A compiled regular expression for `pattern-regex` or `pattern-not-regex`.
pub struct PatternRegex {
  source : String
  priv regex : @regex.Regex
}

///|
/// Compile a `pattern-regex` or `pattern-not-regex` regular expression.
/// Compiled in UTF-8 + multiline (`(?m)`) mode so matches never split UTF-8
/// characters and `^`/`$` match line boundaries. Named capture groups are
/// rejected explicitly since regex capture bindings are not supported.
pub fn PatternRegex::new(source : String) -> Result[PatternRegex, String] {
  let regex = compile_utf8_regex(source, multiline=true) catch {
    InvalidRegex(message) => return Err(message)
  }
  if regex.has_named_capture() {
    return Err("named capture groups in `pattern-regex` are not supported")
  }
  Ok({ source, regex, })
}

///|
priv enum FixSegment {
  Literal(String)
  Group(Int32)
}

///|
/// A regex-based autofix (`fix-regex`).
pub struct FixRegex {
  regex : String
  replacement : String
  /// Maximum number of matches to replace (`0` means replace all).
  count : Int32
  priv compiled : @regex.Regex
  priv segments : Array[FixSegment]
  priv uses_captures : Bool
}

///|
fn parse_fix_replacement(
  replacement : String,
  capture_count : Int32,
) -> Result[(Array[FixSegment], Bool), String] {
  let segments : Array[FixSegment] = []
  let lit = StringBuilder()
  let mut uses_captures = false
  let len = replacement.length()
  let mut i = 0
  fn flush() {
    let s = lit.to_string()
    if !s.is_empty() {
      segments.push(Literal(s))
      lit.reset()
    }
  }

  while i < len {
    let c = replacement[i]
    if c == '\\' {
      if i + 1 >= len {
        return Err("trailing backslash in `fix-regex` replacement")
      }
      let next = replacement[i + 1]
      match next {
        '\\' => {
          lit.write_char('\\')
          i += 2
        }
        'n' => {
          lit.write_char('\n')
          i += 2
        }
        'r' => {
          lit.write_char('\r')
          i += 2
        }
        't' => {
          lit.write_char('\t')
          i += 2
        }
        'g' if i + 2 < len && replacement[i + 2] == '<' => {
          let mut j = i + 3
          while j < len && replacement[j] != '>' {
            j += 1
          }
          if j >= len {
            return Err(
              "unclosed `\\g<...>` reference in `fix-regex` replacement",
            )
          }
          let inner = replacement.clamped_view(start=i + 3, end=j).to_owned()
          if inner.is_empty() || !inner.iter().all(ch => ch is ('0'..<='9')) {
            return Err(
              "unsupported group reference `\\g<\{inner}>` in `fix-regex` replacement: only numbered groups are supported",
            )
          }
          let group = @string.parse_int(inner) catch {
            _ =>
              return Err(
                "invalid capture group `\\g<\{inner}>` in `fix-regex` replacement",
              )
          }
          if group < 0 || group > capture_count {
            return Err(
              "invalid capture group `\\g<\{group}>` in `fix-regex` replacement (pattern has \{capture_count} capturing groups)",
            )
          }
          flush()
          segments.push(Group(group))
          if group > 0 {
            uses_captures = true
          }
          i = j + 1
        }
        '0'..<='9' => {
          let mut j = i + 1
          while j < len && replacement[j] is ('0'..<='9') {
            j += 1
          }
          let digits = replacement.clamped_view(start=i + 1, end=j).to_owned()
          if digits.length() > 1 && digits[0] == '0' {
            return Err(
              "invalid capture group `\\\{digits}` in `fix-regex` replacement (use `\\g<N>` for unambiguous group references)",
            )
          }
          let group = @string.parse_int(digits) catch {
            _ =>
              return Err(
                "invalid capture group `\\\{digits}` in `fix-regex` replacement",
              )
          }
          if group < 0 || group > capture_count {
            return Err(
              "invalid capture group `\\\{digits}` in `fix-regex` replacement (pattern has \{capture_count} capturing groups)",
            )
          }
          flush()
          segments.push(Group(group))
          if group > 0 {
            uses_captures = true
          }
          i = j
        }
        _ => {
          lit.write_char('\\')
          lit.write_char(Int32::unsafe_to_char(next.to_int()))
          i += 2
        }
      }
      continue
    }
    lit.write_char(Int32::unsafe_to_char(c.to_int()))
    i += 1
  }
  flush()
  Ok((segments, uses_captures))
}

///|
/// Compile a `fix-regex` specification.
pub fn FixRegex::new(
  regex : String,
  replacement : String,
  count~ : Int32 = 0,
) -> Result[FixRegex, String] {
  if count < 0 {
    return Err("`count` in `fix-regex` cannot be negative")
  }
  let compiled = compile_utf8_regex(regex, multiline=true) catch {
    InvalidRegex(message) => return Err(message)
  }
  match parse_fix_replacement(replacement, compiled.capture_count()) {
    Ok((segments, uses_captures)) =>
      Ok({ regex, replacement, count, compiled, segments, uses_captures, })
    Err(msg) => Err(msg)
  }
}

///|
fn FixRegex::apply(
  self : FixRegex,
  slice : BytesView,
  budget : Budget,
) -> String? raise BudgetExceeded {
  let out = StringBuilder()
  let len = slice.length()
  let max_output = 2_000_000
  let mut out_bytes = 0
  fn reserve(n : Int32) -> Unit raise BudgetExceeded {
    if n <= 0 {
      return
    }
    budget.charge(1 + n / 4)
    out_bytes += n
    if out_bytes > max_output {
      raise BudgetExceeded
    }
  }

  let mut pos = 0
  let mut last_copied = 0
  let mut replaced = 0
  while pos <= len && (self.count == 0 || replaced < self.count) {
    budget.step()
    let remaining : Ref[Int32] = { val: budget.steps, }
    let (m_start, m_end, groups) : (Int32, Int32, Array[(Int32, Int32)?]?) = if self.uses_captures {
      match self.compiled.captures_at_bounded(slice, pos, remaining) {
        Ok(Some(gs)) => {
          budget.steps = remaining.val
          match gs.get(0) {
            Some(Some((s, e))) => (s, e, Some(gs))
            _ => break
          }
        }
        Ok(None) => {
          budget.steps = remaining.val
          break
        }
        Err(_) => {
          budget.steps = -1
          raise BudgetExceeded
        }
      }
    } else {
      match self.compiled.find_at_bounded(slice, pos, remaining) {
        Ok(Some((s, e))) => {
          budget.steps = remaining.val
          (s, e, None)
        }
        Ok(None) => {
          budget.steps = remaining.val
          break
        }
        Err(_) => {
          budget.steps = -1
          raise BudgetExceeded
        }
      }
    }
    if m_start > last_copied {
      reserve(m_start - last_copied)
      out.write_string(@utf8.decode_lossy(slice[last_copied:m_start]))
    }
    budget.charge(1 + self.segments.length())
    for seg in self.segments {
      match seg {
        Literal(s) => {
          reserve(s.length())
          out.write_string(s)
        }
        Group(0) => {
          reserve(m_end - m_start)
          out.write_string(@utf8.decode_lossy(slice[m_start:m_end]))
        }
        Group(g) =>
          if groups is Some(gs) && gs.get(g) is Some(Some((gs_start, gs_end))) {
            reserve(gs_end - gs_start)
            out.write_string(@utf8.decode_lossy(slice[gs_start:gs_end]))
          }
      }
    }
    replaced += 1
    last_copied = m_end
    if m_end > m_start {
      pos = m_end
    } else if m_end >= len {
      break
    } else {
      let b = slice[m_end].to_int()
      let step = if b >= 0xF0 {
        4
      } else if b >= 0xE0 {
        3
      } else if b >= 0xC0 {
        2
      } else {
        1
      }
      pos = if m_end + step <= len { m_end + step } else { len }
    }
  }
  if replaced == 0 {
    return None
  }
  if last_copied < len {
    reserve(len - last_copied)
    out.write_string(@utf8.decode_lossy(slice[last_copied:len]))
  }
  Some(out.to_string())
}

///|
/// The condition of `metavariable-pattern`: matches `formula` against the code
/// bound to `metavariable`, optionally re-parsed in `language`.
pub(all) struct MetavariablePattern {
  metavariable : String
  language : Language?
  language_name : String?
  formula : Formula
}

///|
/// What a rule looks for.
pub(all) enum Formula {
  /// `pattern`
  Pattern(Pattern)
  /// `pattern-inside`, or `pattern-not-inside` when negated.
  Inside(Pattern)
  /// `pattern-regex`
  Regex(PatternRegex)
  /// `pattern-either`
  Either(Array[Formula])
  /// `patterns`
  All(
    positive~ : Array[Formula],
    negative~ : Array[Formula],
    negative_regexes~ : Array[PatternRegex],
    conditions~ : Array[MetavariableRegex],
    comparisons~ : Array[MetavariableComparison],
    metavariable_patterns~ : Array[MetavariablePattern],
    focus~ : Array[Array[String]],
  )
}

///|
/// A rule compiled for one language.
pub(all) struct Rule {
  id : String
  message : String
  severity : Severity
  language : Language
  body : RuleBody
  /// The replacement for the matched code.
  fix : String?
  /// Regex-based replacement for the matched code.
  fix_regex : FixRegex?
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
  /// Full outer match span before `focus-metavariable` narrowed `start..end`.
  /// Preserved across `apply_focus` so taint `by-side-effect` and propagators
  /// know both the enclosing call/guard anchor and the focused target span.
  match_start : Int32
  match_end : Int32
  bindings : Map[String, Binding]
  /// Comes from `pattern-inside`.
  inside : Bool
  /// Embedded syntax-error spans (in the current tree's byte coordinates)
  /// carried only by ranges produced from reparsed trees that had errors.
  errors : Array[(Int32, Int32)]
  /// True when `focus-metavariable` narrowed the range to a propagated
  /// constant reference or synthetic alias span, making direct text replacement
  /// unsafe (e.g. `f(S)` rewritten to `f(new)` for `pattern: f("$X")`).
  fix_unsafe : Bool
}

///|
priv struct Evaluation {
  language : Language
  tree : SyntaxTree
  budget : Budget
  /// The metavariables something outside their pattern depends on.
  used : Map[String, Unit]
  /// Cached full-file pattern match indexes keyed by `(pattern.text, inside)`,
  /// avoiding quadratic rescans inside `metavariable-pattern` evaluations.
  pattern_cache : Map[(String, Bool), RangeIndex]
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
      Regex(_) => ()
      Either(formulas) => formulas.each(visit)
      All(
        positive~,
        negative~,
        negative_regexes=_,
        conditions~,
        comparisons~,
        metavariable_patterns~,
        focus~,
      ) => {
        positive.each(visit)
        negative.each(visit)
        for condition in conditions {
          // Once in the pattern, and once here.
          count(condition.metavariable)
        }
        for comp in comparisons {
          comp.metavariables.each(count)
        }
        for mp in metavariable_patterns {
          count(mp.metavariable)
          visit(mp.formula)
        }
        for group in focus {
          for name in group {
            count(name)
          }
        }
      }
    }
  }

  match self.body {
    Search(formula) => visit(formula)
    Taint(spec) => {
      for s in spec.sources {
        visit(s.formula)
      }
      for s in spec.sinks {
        visit(s.formula)
      }
      for s in spec.sanitizers {
        visit(s.formula)
      }
      for p in spec.propagators {
        visit(p.formula)
        count(p.from)
        count(p.to)
      }
    }
  }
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
  let index = RangeIndex(ys)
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
        let errors = if x.errors.is_empty() {
          y.errors
        } else if y.errors.is_empty() {
          x.errors
        } else {
          [..x.errors, ..y.errors]
        }
        result.push({
          ..smaller,
          bindings,
          errors,
          fix_unsafe: x.fix_unsafe || y.fix_unsafe,
        })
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
  let seen : Map[
    (Int32, Int32, Bool, Array[(String, Int32, Int32, Int32)]),
    Unit,
  ] = Map([])
  ranges.filter(range => {
    let bindings = []
    for name, binding in range.bindings {
      if self.used.contains(name) {
        let tag = match binding.bound {
          Node(_) | Nodes(_) => 0
          Content(_, _) => 1
          AliasIdent(_, _) => 2
          Embedded(synthetic~, ..) => if synthetic { 4 } else { 3 }
        }
        bindings.push((name, binding.start, binding.end, tag))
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
/// Whether `formula` uses only regular expressions and boolean combinators
/// (no syntactic `Pattern` or `Inside`).
pub fn Formula::is_regex_only(self : Formula) -> Bool {
  match self {
    Pattern(_) | Inside(_) => false
    Regex(_) => true
    Either(formulas) => formulas.iter().all(f => f.is_regex_only())
    All(
      positive~,
      negative~,
      negative_regexes=_,
      conditions=_,
      comparisons=_,
      metavariable_patterns~,
      focus=_,
    ) =>
      positive.iter().all(f => f.is_regex_only()) &&
      negative.iter().all(f => f.is_regex_only()) &&
      metavariable_patterns.iter().all(mp => mp.formula.is_regex_only())
  }
}

///|
fn Evaluation::regex_matches(
  self : Evaluation,
  pr : PatternRegex,
  bytes : BytesView,
  base : Int32,
) -> Array[Range] raise BudgetExceeded {
  let result = []
  let mut pos = 0
  let len = bytes.length()
  while pos <= len {
    self.budget.step()
    let remaining : Ref[Int32] = { val: self.budget.steps, }
    let found = match pr.regex.find_at_bounded(bytes, pos, remaining) {
      Ok(m) => {
        self.budget.steps = remaining.val
        m
      }
      Err(_) => {
        self.budget.steps = -1
        raise BudgetExceeded
      }
    }
    guard found is Some((start, end)) else { break }
    result.push({
      start: base + start,
      end: base + end,
      match_start: base + start,
      match_end: base + end,
      bindings: Map([]),
      inside: false,
      errors: [],
      fix_unsafe: false,
    })
    if end > start {
      pos = end
    } else if end >= len {
      break
    } else {
      let b = bytes[end].to_int()
      let step = if b >= 0xF0 {
        4
      } else if b >= 0xE0 {
        3
      } else if b >= 0xC0 {
        2
      } else {
        1
      }
      pos = if end + step <= len { end + step } else { len }
    }
  }
  result
}

///|
/// Budget-bounded regex existence check for `pattern-not-regex`.
fn Evaluation::regex_is_match(
  self : Evaluation,
  pr : PatternRegex,
  slice : BytesView,
) -> Bool raise BudgetExceeded {
  self.budget.step()
  let remaining : Ref[Int32] = { val: self.budget.steps, }
  match pr.regex.find_at_bounded(slice, 0, remaining) {
    Ok(found) => {
      self.budget.steps = remaining.val
      found is Some(_)
    }
    Err(_) => {
      self.budget.steps = -1
      raise BudgetExceeded
    }
  }
}

///|
/// Unquoted string content if `binding` is a string literal node, else its full
/// source byte span.
fn Evaluation::binding_content_range(
  self : Evaluation,
  binding : Binding,
) -> (Int32, Int32) {
  match binding.bound {
    Node(idx) | Content(_, idx) =>
      match self.tree.nodes[idx].content {
        Some((start, end)) => (start, end)
        None => (binding.start, binding.end)
      }
    _ => (binding.start, binding.end)
  }
}

///|
fn Evaluation::apply_focus(
  self : Evaluation,
  ranges : Array[Range],
  focus : Array[Array[String]],
) -> Array[Range] {
  let mut current = ranges
  for group in focus {
    let next = []
    for range in current {
      for name in group {
        guard range.bindings.get(name) is Some(binding) else { continue }
        if binding.bound is Embedded(offsets~, ..) && offsets.is_parent() {
          continue
        }
        let propagated_content = match binding.bound {
          Content(_, idx) =>
            self.tree.nodes[idx].content != Some((binding.start, binding.end))
          AliasIdent(_, _) => true
          Embedded(synthetic~, ..) => synthetic
          _ => false
        }
        let focused = {
          ..range,
          start: binding.start,
          end: binding.end,
          inside: false,
          fix_unsafe: range.fix_unsafe || propagated_content,
        }
        if focused.is_in(range) {
          next.push(focused)
        } else if range.is_in(focused) {
          next.push({
            ..range,
            fix_unsafe: range.fix_unsafe || propagated_content,
          })
        }
      }
    }
    current = self.distinct(next)
    if current.is_empty() {
      return []
    }
  }
  current
}

///|
/// Evaluate a regex-only formula against an arbitrary byte buffer (such as the
/// decoded string content of an embedded capture).
fn Evaluation::eval_regex_bytes(
  self : Evaluation,
  formula : Formula,
  bytes : BytesView,
) -> Array[Range] raise BudgetExceeded {
  match formula {
    Regex(pr) => self.regex_matches(pr, bytes, 0)
    Either(formulas) => {
      let result = []
      for f in formulas {
        result.append(self.eval_regex_bytes(f, bytes))
      }
      self.distinct(result)
    }
    All(positive~, negative~, negative_regexes~, ..) => {
      let mut ranges = if positive.is_empty() {
        [
          {
            start: 0,
            end: bytes.length(),
            match_start: 0,
            match_end: bytes.length(),
            bindings: Map([]),
            inside: false,
            errors: [],
            fix_unsafe: false,
          },
        ]
      } else {
        let mut acc = self.eval_regex_bytes(positive[0], bytes)
        for i in 1..<positive.length() {
          if acc.is_empty() {
            return []
          }
          acc = self.intersect(acc, self.eval_regex_bytes(positive[i], bytes))
        }
        acc
      }
      for nf in negative {
        if ranges.is_empty() {
          return []
        }
        let excluded = RangeIndex(self.eval_regex_bytes(nf, bytes))
        let kept = []
        for r in ranges {
          if !self.is_excluded(r, excluded) {
            kept.push(r)
          }
        }
        ranges = kept
      }
      if !negative_regexes.is_empty() {
        let kept = []
        for r in ranges {
          let slice = bytes[r.start:r.end]
          let mut excluded = false
          for nr in negative_regexes {
            if self.regex_is_match(nr, slice) {
              excluded = true
              break
            }
          }
          if !excluded {
            kept.push(r)
          }
        }
        ranges = kept
      }
      ranges
    }
    _ => []
  }
}

///|
/// Restrict `ranges` to those compatible with `seed` and attach `seed`'s
/// bindings to each surviving range. Local bindings are kept during nested
/// evaluation so nested `focus-metavariable` and `metavariable-pattern` use
/// local positions; outer capture locations are restored when `apply_metavariable_pattern`
/// merges surviving results back into the outer range.
fn Evaluation::with_seed(
  self : Evaluation,
  ranges : Array[Range],
  seed : Map[String, Binding]?,
) -> Array[Range] raise BudgetExceeded {
  guard seed is Some(outer) else { return ranges }
  if outer.is_empty() {
    return ranges
  }
  let result = []
  for r in ranges {
    let mut ok = true
    for name, binding in r.bindings {
      if outer.get(name) is Some(outer_binding) &&
        !self.tree.same_binding(binding, outer_binding, self.budget) {
        ok = false
        break
      }
    }
    if !ok {
      continue
    }
    let bindings = r.bindings.copy()
    for name, outer_binding in outer {
      if !bindings.contains(name) {
        bindings[name] = outer_binding
      }
    }
    result.push({ ..r, bindings, })
  }
  result
}

///|
/// Unescape standard backslash sequences (`\"`, `\'`, `\\`, `\n`, `\r`, `\t`)
/// in a quoted string literal slice so embedded code (such as JSON or HTML in a
/// string literal) can be parsed cleanly by a target language grammar.
/// Returns the decoded bytes together with a mapping from each decoded byte
/// index (including the sentinel `decoded.length()`) to its offset in `bytes`.
fn unescape_string_bytes(bytes : BytesView) -> (Bytes, Array[Int32]) {
  let out : Array[Byte] = []
  let offsets : Array[Int32] = []
  let mut i = 0
  let len = bytes.length()
  while i < len {
    if bytes[i] == b'\\' && i + 1 < len {
      match bytes[i + 1] {
        b'"' => {
          offsets.push(i)
          out.push(b'"')
          i += 2
          continue
        }
        b'\'' => {
          offsets.push(i)
          out.push(b'\'')
          i += 2
          continue
        }
        b'\\' => {
          offsets.push(i)
          out.push(b'\\')
          i += 2
          continue
        }
        b'n' => {
          offsets.push(i)
          out.push(b'\n')
          i += 2
          continue
        }
        b'r' => {
          offsets.push(i)
          out.push(b'\r')
          i += 2
          continue
        }
        b't' => {
          offsets.push(i)
          out.push(b'\t')
          i += 2
          continue
        }
        _ => ()
      }
    }
    offsets.push(i)
    out.push(bytes[i])
    i += 1
  }
  offsets.push(len)
  (Bytes::from_array(out), offsets)
}

///|
fn Evaluation::apply_metavariable_patterns(
  self : Evaluation,
  ranges : Array[Range],
  mps : Array[MetavariablePattern],
) -> Array[Range] raise BudgetExceeded {
  if ranges.is_empty() || mps.is_empty() {
    return ranges
  }
  if mps.length() == 1 {
    return self.apply_metavariable_pattern(ranges, mps[0])
  }
  // Schedule pending `metavariable-pattern` conditions per range so branch-
  // specific bindings from `pattern-either` resolve cleanly regardless of
  // condition order.
  let all_indices = Array::makei(mps.length(), i => i)
  let mut items : Array[(Range, Array[Int32])] = ranges.map(r => {
    (r, all_indices)
  })
  let done : Array[Range] = []
  while !items.is_empty() {
    let buckets : Map[Int32, Array[(Range, Array[Int32])]] = Map([])
    let order : Array[Int32] = []
    for item in items {
      let (range, pending) = item
      if pending.is_empty() {
        done.push(range)
        continue
      }
      let mut chosen : Int32? = None
      for idx in pending {
        if range.bindings.contains(mps[idx].metavariable) {
          chosen = Some(idx)
          break
        }
      }
      if chosen is Some(idx) {
        let rest = pending.filter(i => i != idx)
        match buckets.get(idx) {
          Some(list) => list.push((range, rest))
          None => {
            buckets[idx] = [(range, rest)]
            order.push(idx)
          }
        }
      }
    }
    let next_items : Array[(Range, Array[Int32])] = []
    for idx in order {
      guard buckets.get(idx) is Some(list) else { continue }
      let mp = mps[idx]
      for entry in list {
        let (range, rest) = entry
        for updated in self.apply_metavariable_pattern([range], mp) {
          if rest.is_empty() {
            done.push(updated)
          } else {
            next_items.push((updated, rest))
          }
        }
      }
    }
    items = next_items
  }
  self.distinct(done)
}

///|
/// Whether string literals delimited by `quote` in `lang_name` interpret
/// standard backslash escapes (`\n`, `\r`, `\t`, `\"`, `\'`, `\\`).
fn supports_backslash_escapes(lang_name : String, quote : Byte) -> Bool {
  match quote {
    b'"' =>
      !(lang_name
      is ("html" | "markdown" | "make" | "embedded_template" | "bash"))
    b'\'' =>
      lang_name is ("javascript" | "typescript" | "python" | "lua" | "css")
    b'`' => lang_name is ("javascript" | "typescript")
    _ => false
  }
}

///|
/// Whether the string literal syntax node at `idx` in `tree` interprets
/// standard backslash escapes according to `language`'s literal syntax.
fn string_node_interprets_escapes(
  language : Language,
  tree : SyntaxTree,
  idx : Int32,
) -> Bool {
  let node = tree.nodes[idx]
  guard node.content is Some((content_start, _)) else { return false }
  if node.kind.contains("raw") ||
    node.outer_kind.contains("raw") ||
    node.kind.contains("verbatim") ||
    node.outer_kind.contains("verbatim") ||
    node.kind.contains("multiline_string") {
    return false
  }
  let bytes = tree.source.bytes
  if content_start <= node.start {
    return false
  }
  let first = bytes[node.start]
  // Check raw/verbatim prefixes before the opening quote (`r"..."`, `r#"..."#`,
  // `br#"..."#`, `rf"..."`, `@"..."`, `{|...|}`).
  if first == b'{' || first == b'@' {
    return false
  }
  let mut quote : Byte? = None
  for i in node.start..<content_start {
    let b = bytes[i]
    if b is (b'"' | b'\'' | b'`') {
      quote = Some(b)
      break
    }
    if b is (b'r' | b'R') {
      return false
    }
  }
  match quote {
    Some(q) => supports_backslash_escapes(language.name, q)
    None => false
  }
}

///|
fn Evaluation::apply_metavariable_pattern(
  self : Evaluation,
  ranges : Array[Range],
  mp : MetavariablePattern,
) -> Array[Range] raise BudgetExceeded {
  if ranges.is_empty() {
    return []
  }
  // Regex-only metavariable-pattern (e.g. `language: generic` or bare regexes).
  if mp.language is None && mp.formula.is_regex_only() {
    let kept = []
    for range in ranges {
      guard range.bindings.get(mp.metavariable) is Some(binding) else {
        continue
      }
      let matched = match binding.bound {
        Embedded(bytes~, content~, ..) => {
          let target_bytes = match content {
            Some((decoded, _, _)) => decoded
            None => bytes
          }
          !self.eval_regex_bytes(mp.formula, target_bytes).is_empty()
        }
        Content(text, idx) =>
          match self.tree.nodes[idx].content {
            Some((base, end)) =>
              !self
              .formula_in_scope(mp.formula, base, end, None, None)
              .is_empty()
            None =>
              !self.eval_regex_bytes(mp.formula, @utf8.encode(text)).is_empty()
          }
        AliasIdent(text, _) =>
          !self.eval_regex_bytes(mp.formula, @utf8.encode(text)).is_empty()
        _ => {
          let (base, end) = self.binding_content_range(binding)
          !self.formula_in_scope(mp.formula, base, end, None, None).is_empty()
        }
      }
      if matched {
        kept.push(range)
      }
    }
    return kept
  }
  // Helper for re-parsing a metavariable slice (cross-language, or same-language
  // string content metavariable).
  fn run_reparsed(
    target_lang : Language,
    range : Range,
    binding : Binding,
    out : Array[Range],
  ) -> Unit raise BudgetExceeded {
    let (raw, raw_base, raw_offsets, should_unescape) : (
      BytesView,
      Int32,
      OffsetMap,
      Bool,
    ) = match binding.bound {
      Embedded(bytes~, text_base~, offsets~, content~, ..) =>
        match content {
          Some((decoded, content_base, escaped)) =>
            (decoded, content_base, offsets, escaped)
          None => (bytes, text_base, offsets, false)
        }
      Node(idx) => {
        let (b, e) = self.binding_content_range(binding)
        let escaped = string_node_interprets_escapes(
          self.language,
          self.tree,
          idx,
        )
        (self.tree.source.bytes[b:e], b, Identity, escaped)
      }
      Content(text, idx) =>
        match self.tree.nodes[idx].content {
          Some((b, e)) => {
            let escaped = string_node_interprets_escapes(
              self.language,
              self.tree,
              idx,
            )
            (self.tree.source.bytes[b:e], b, Identity, escaped)
          }
          None => {
            let resolved = @utf8.encode(text)
            let map = Array::makei(resolved.length() + 1, i => {
              if i == 0 {
                binding.start
              } else {
                binding.end
              }
            })
            (resolved[:], 0, Step(map, Identity), false)
          }
        }
      AliasIdent(text, _) => {
        let resolved = @utf8.encode(text)
        let map = Array::makei(resolved.length() + 1, i => {
          if i == 0 {
            binding.start
          } else {
            binding.end
          }
        })
        (resolved[:], 0, Step(map, Identity), false)
      }
      Nodes(_) => {
        let (b, e) = self.binding_content_range(binding)
        (self.tree.source.bytes[b:e], b, Identity, false)
      }
    }
    self.budget.charge(1 + raw.length() / 16)
    let grammar = match mp.language_name {
      Some(name) => {
        let lower = name.to_lower()
        match target_lang.grammars.search_by(g => g.0.to_lower() == lower) {
          Some(i) => (target_lang.grammars[i].1)()
          None =>
            match target_lang.grammars.get(0) {
              Some((_, g)) => g()
              None => (target_lang.pattern_grammar)()
            }
        }
      }
      None =>
        match target_lang.grammars.get(0) {
          Some((_, g)) => g()
          None => (target_lang.pattern_grammar)()
        }
    }
    let slice = raw.to_owned()
    let has_backslash = raw.iter().any(b => b == b'\\')
    let (sub_tree, local_offsets) : (SyntaxTree, Array[Int32]?) = if should_unescape &&
      has_backslash {
      let (decoded, offsets) = unescape_string_bytes(raw)
      match SyntaxTree::parse(target_lang, grammar, decoded) {
        Some(tree) if tree.errors.is_empty() => (tree, Some(offsets))
        decoded_res =>
          match SyntaxTree::parse(target_lang, grammar, slice) {
            Some(tree) if tree.errors.is_empty() => (tree, None)
            raw_res =>
              match decoded_res {
                Some(tree) => (tree, Some(offsets))
                None =>
                  match raw_res {
                    Some(tree) => (tree, None)
                    None => return
                  }
              }
          }
      }
    } else {
      match SyntaxTree::parse(target_lang, grammar, slice) {
        Some(tree) => (tree, None)
        None => return
      }
    }
    // Build one mapping table from `sub_tree` byte offsets to `self.tree` byte
    // coordinates (`O(|sub_tree|)` once per reparse), keeping every nested
    // evaluation strictly in its own tree's coordinates while composing maps
    // in O(1) via `OffsetMap::Step`.
    let sub_len = sub_tree.source.bytes.length()
    self.budget.charge(1 + sub_len / 16)
    let from_parent_frame = raw_offsets.is_parent()
    let sub_to_parent = Array::makei(sub_len + 1, pos => {
      let raw_pos = match local_offsets {
        Some(offsets) => offsets[pos]
        None => pos
      }
      raw_offsets.at(raw_base + raw_pos)
    })
    let sub_map : OffsetMap = if from_parent_frame {
      Parent(Step(sub_to_parent, Identity))
    } else {
      Step(sub_to_parent, Identity)
    }
    let sub_eval : Evaluation = {
      language: target_lang,
      tree: sub_tree,
      budget: self.budget,
      used: self.used,
      pattern_cache: Map([]),
    }
    // Propagate outer bindings into `sub_eval` so nested exclusions and shared
    // metavariables respect outer bindings. Tag their coordinates with `Parent`
    // so any sub-captures derived from them preserve their exact enclosing-tree
    // byte offsets instead of being re-indexed through `sub_to_parent`.
    let outer_seed : Map[String, Binding] = Map([])
    for name, outer_binding in range.bindings {
      let (
        seed_bytes,
        seed_base,
        seed_offsets,
        seed_content,
        seed_synthetic,
        seed_const,
      ) = match outer_binding.bound {
        Embedded(
          bytes~,
          text_base~,
          offsets~,
          content~,
          synthetic~,
          propagated_const~,
        ) =>
          (
            bytes,
            text_base,
            Parent(offsets),
            content,
            synthetic,
            propagated_const,
          )
        Node(idx) => {
          let bytes = self.tree.source.bytes[outer_binding.start:outer_binding.end]
          let c = match self.tree.nodes[idx].content {
            Some((c_start, c_end)) => {
              let escaped = string_node_interprets_escapes(
                self.language,
                self.tree,
                idx,
              )
              Some((self.tree.source.bytes[c_start:c_end], c_start, escaped))
            }
            None => None
          }
          let prop_const = match self.tree.constants.get(idx) {
            Some(val_idx) => {
              let vn = self.tree.nodes[val_idx]
              let vraw = self.tree.source.bytes[vn.start:vn.end]
              let vc = match vn.content {
                Some((cs, ce)) =>
                  Some(
                    (
                      self.tree.source.bytes[cs:ce],
                      string_node_interprets_escapes(
                        self.language,
                        self.tree,
                        val_idx,
                      ),
                    ),
                  )
                None => None
              }
              Some((vraw, vc))
            }
            None => None
          }
          (bytes, outer_binding.start, Parent(Identity), c, false, prop_const)
        }
        Content(text, idx) =>
          match self.tree.nodes[idx].content {
            Some((cs, ce)) => {
              let bytes = self.tree.source.bytes[cs:ce]
              let escaped = string_node_interprets_escapes(
                self.language,
                self.tree,
                idx,
              )
              let is_prop = cs != outer_binding.start || ce != outer_binding.end
              (
                bytes,
                cs,
                Parent(Identity),
                Some((bytes, cs, escaped)),
                is_prop,
                None,
              )
            }
            None => {
              let bytes = @utf8.encode(text)[:]
              (
                bytes,
                outer_binding.start,
                Parent(Identity),
                Some((bytes, outer_binding.start, false)),
                true,
                None,
              )
            }
          }
        AliasIdent(text, _) =>
          (
            @utf8.encode(text)[:],
            outer_binding.start,
            Parent(Identity),
            None,
            true,
            None,
          )
        Nodes(_) =>
          (
            self.tree.source.bytes[outer_binding.start:outer_binding.end],
            outer_binding.start,
            Parent(Identity),
            None,
            false,
            None,
          )
      }
      outer_seed[name] = {
        bound: Embedded(
          bytes=seed_bytes,
          text_base=seed_base,
          offsets=seed_offsets,
          content=seed_content,
          synthetic=seed_synthetic,
          propagated_const=seed_const,
        ),
        start: outer_binding.start,
        end: outer_binding.end,
        outer_start: outer_binding.outer_start,
        outer_end: outer_binding.outer_end,
      }
    }
    let sub_ranges = sub_eval.formula_in_scope(
      mp.formula,
      0,
      sub_len,
      None,
      Some(outer_seed),
    )
    let mapped_tree_errors = if sub_ranges.is_empty() ||
      sub_tree.errors.is_empty() ||
      from_parent_frame {
      []
    } else {
      sub_tree.errors.map(err => (sub_to_parent[err.0], sub_to_parent[err.1]))
    }
    for sub in sub_ranges {
      let bindings = range.bindings.copy()
      for name, sub_binding in sub.bindings {
        if !bindings.contains(name) {
          self.budget.step()
          match sub_binding.bound {
            Embedded(
              bytes~,
              text_base~,
              offsets~,
              content~,
              synthetic~,
              propagated_const~,
            ) =>
              if offsets.is_parent() {
                bindings[name] = {
                  ..sub_binding,
                  bound: Embedded(
                    bytes~,
                    text_base~,
                    offsets=offsets.wrap_parent(sub_to_parent),
                    content~,
                    synthetic~,
                    propagated_const~,
                  ),
                }
              } else {
                let lifted_offsets = if from_parent_frame {
                  Parent(Step(sub_to_parent, offsets))
                } else {
                  Step(sub_to_parent, offsets)
                }
                bindings[name] = {
                  bound: Embedded(
                    bytes~,
                    text_base~,
                    offsets=lifted_offsets,
                    content~,
                    synthetic~,
                    propagated_const~,
                  ),
                  start: sub_to_parent[sub_binding.start],
                  end: sub_to_parent[sub_binding.end],
                  outer_start: sub_to_parent[sub_binding.outer_start],
                  outer_end: sub_to_parent[sub_binding.outer_end],
                }
              }
            Node(idx) => {
              let bytes = sub_tree.source.bytes[sub_binding.start:sub_binding.end]
              let c = match sub_tree.nodes[idx].content {
                Some((c_start, c_end)) => {
                  let escaped = string_node_interprets_escapes(
                    target_lang, sub_tree, idx,
                  )
                  Some((sub_tree.source.bytes[c_start:c_end], c_start, escaped))
                }
                None => None
              }
              let prop_const = match sub_tree.constants.get(idx) {
                Some(val_idx) => {
                  let vn = sub_tree.nodes[val_idx]
                  let vraw = sub_tree.source.bytes[vn.start:vn.end]
                  let vc = match vn.content {
                    Some((cs, ce)) =>
                      Some(
                        (
                          sub_tree.source.bytes[cs:ce],
                          string_node_interprets_escapes(
                            target_lang, sub_tree, val_idx,
                          ),
                        ),
                      )
                    None => None
                  }
                  Some((vraw, vc))
                }
                None => None
              }
              bindings[name] = {
                bound: Embedded(
                  bytes~,
                  text_base=sub_binding.start,
                  offsets=sub_map,
                  content=c,
                  synthetic=false,
                  propagated_const=prop_const,
                ),
                start: sub_to_parent[sub_binding.start],
                end: sub_to_parent[sub_binding.end],
                outer_start: sub_to_parent[sub_binding.outer_start],
                outer_end: sub_to_parent[sub_binding.outer_end],
              }
            }
            Content(text, idx) => {
              let (bytes, base, escaped, is_prop) = match
                sub_tree.nodes[idx].content {
                Some((cs, ce)) =>
                  (
                    sub_tree.source.bytes[cs:ce],
                    cs,
                    string_node_interprets_escapes(target_lang, sub_tree, idx),
                    cs != sub_binding.start || ce != sub_binding.end,
                  )
                None => (@utf8.encode(text)[:], sub_binding.start, false, true)
              }
              bindings[name] = {
                bound: Embedded(
                  bytes~,
                  text_base=base,
                  offsets=sub_map,
                  content=Some((bytes, base, escaped)),
                  synthetic=is_prop,
                  propagated_const=None,
                ),
                start: sub_to_parent[sub_binding.start],
                end: sub_to_parent[sub_binding.end],
                outer_start: sub_to_parent[sub_binding.outer_start],
                outer_end: sub_to_parent[sub_binding.outer_end],
              }
            }
            AliasIdent(text, _) => {
              let bytes = @utf8.encode(text)
              let p_start = sub_to_parent[sub_binding.start]
              let p_end = sub_to_parent[sub_binding.end]
              let synthetic_map = Array::makei(bytes.length() + 1, i => {
                if i == 0 {
                  p_start
                } else {
                  p_end
                }
              })
              let lifted_offsets : OffsetMap = if from_parent_frame {
                Parent(Step(synthetic_map, Identity))
              } else {
                Step(synthetic_map, Identity)
              }
              bindings[name] = {
                bound: Embedded(
                  bytes=bytes[:],
                  text_base=0,
                  offsets=lifted_offsets,
                  content=None,
                  synthetic=true,
                  propagated_const=None,
                ),
                start: p_start,
                end: p_end,
                outer_start: sub_to_parent[sub_binding.outer_start],
                outer_end: sub_to_parent[sub_binding.outer_end],
              }
            }
            Nodes(_) => {
              let bytes = sub_tree.source.bytes[sub_binding.start:sub_binding.end]
              bindings[name] = {
                bound: Embedded(
                  bytes~,
                  text_base=sub_binding.start,
                  offsets=sub_map,
                  content=None,
                  synthetic=false,
                  propagated_const=None,
                ),
                start: sub_to_parent[sub_binding.start],
                end: sub_to_parent[sub_binding.end],
                outer_start: sub_to_parent[sub_binding.outer_start],
                outer_end: sub_to_parent[sub_binding.outer_end],
              }
            }
          }
        }
      }
      let errors = if range.errors.is_empty() &&
        mapped_tree_errors.is_empty() &&
        sub.errors.is_empty() {
        []
      } else {
        let combined = [..range.errors, ..mapped_tree_errors]
        for err in sub.errors {
          if from_parent_frame {
            combined.push(err)
          } else {
            combined.push((sub_to_parent[err.0], sub_to_parent[err.1]))
          }
        }
        combined
      }
      out.push({ ..range, bindings, errors, })
    }
  }

  fn merge_same_tree(range : Range, sub : Range, out : Array[Range]) -> Unit {
    let bindings = range.bindings.copy()
    for name, sub_binding in sub.bindings {
      if !bindings.contains(name) {
        bindings[name] = sub_binding
      }
    }
    let errors = if range.errors.is_empty() {
      sub.errors
    } else if sub.errors.is_empty() {
      range.errors
    } else {
      [..range.errors, ..sub.errors]
    }
    out.push({ ..range, bindings, errors, })
  }

  if mp.language is Some(target_lang) {
    // Reuse the host tree for explicit same-language AST nodes unless a
    // secondary dialect grammar (such as `tsx` or `mli`) was explicitly
    // requested.
    let requests_secondary_grammar = match mp.language_name {
      Some(name) => {
        let lower = name.to_lower()
        match target_lang.grammars.search_by(g => g.0.to_lower() == lower) {
          Some(i) => i > 0
          None => false
        }
      }
      None => false
    }
    let can_reuse_host = target_lang.name == self.language.name &&
      !requests_secondary_grammar
    let result = []
    for range in ranges {
      guard range.bindings.get(mp.metavariable) is Some(binding) else {
        continue
      }
      if can_reuse_host &&
        !(binding.bound is (Content(_, _) | AliasIdent(_, _) | Embedded(..))) &&
        self.binding_content_range(binding) == (binding.start, binding.end) {
        let sub_ranges = self.formula_in_scope(
          mp.formula,
          binding.start,
          binding.end,
          Some((binding.start, binding.end)),
          Some(range.bindings),
        )
        for sub in sub_ranges {
          merge_same_tree(range, sub, result)
        }
      } else {
        run_reparsed(target_lang, range, binding, result)
      }
    }
    return self.distinct(result)
  }

  // Same-language syntactic metavariable-pattern: evaluate the nested formula
  // strictly within each binding's byte scope (using cached leaf pattern
  // indexes so repeated evaluations are O(log N) instead of rescanning the
  // whole file).
  let result = []
  for range in ranges {
    guard range.bindings.get(mp.metavariable) is Some(binding) else { continue }
    if binding.bound is (Content(_, _) | AliasIdent(_, _) | Embedded(..)) {
      run_reparsed(self.language, range, binding, result)
      continue
    }
    let content_scope = self.binding_content_range(binding)
    let sub_ranges = self.formula_in_scope(
      mp.formula,
      binding.start,
      binding.end,
      Some(content_scope),
      Some(range.bindings),
    )
    for sub in sub_ranges {
      merge_same_tree(range, sub, result)
    }
  }
  self.distinct(result)
}

///|
fn Evaluation::formula(
  self : Evaluation,
  formula : Formula,
) -> Array[Range] raise BudgetExceeded {
  self.formula_in_scope(formula, 0, self.tree.source.bytes.length(), None, None)
}

///|
fn Evaluation::formula_in_scope(
  self : Evaluation,
  formula : Formula,
  scope_start : Int32,
  scope_end : Int32,
  regex_scope : (Int32, Int32)?,
  seed : Map[String, Binding]?,
) -> Array[Range] raise BudgetExceeded {
  match formula {
    Pattern(pattern) =>
      self.with_seed(
        self.pattern_in_scope(pattern, false, scope_start, scope_end),
        seed,
      )
    Inside(pattern) =>
      self.with_seed(
        self.pattern_in_scope(pattern, true, scope_start, scope_end),
        seed,
      )
    Regex(pr) => {
      let (rs, re) = regex_scope.unwrap_or((scope_start, scope_end))
      self.with_seed(
        self.regex_matches(pr, self.tree.source.bytes[rs:re], rs),
        seed,
      )
    }
    Either(formulas) => {
      let result = []
      for formula in formulas {
        result.append(
          self.formula_in_scope(
            formula, scope_start, scope_end, regex_scope, seed,
          ),
        )
      }
      self.distinct(result)
    }
    All(
      positive~,
      negative~,
      negative_regexes~,
      conditions~,
      comparisons~,
      metavariable_patterns~,
      focus~,
    ) => {
      let mut ranges = if !positive.is_empty() {
        // `pattern-inside` comes last, whatever the order in the rule.
        let plain = []
        let mixed = []
        let inside = []
        for f in positive {
          let found = self.formula_in_scope(
            f, scope_start, scope_end, regex_scope, seed,
          )
          if found.is_empty() {
            return []
          }
          if found.iter().all(range => range.inside) {
            inside.push(found)
          } else if found.iter().any(range => range.inside) {
            mixed.push(found)
          } else {
            plain.push(found)
          }
        }
        let all = [..plain, ..mixed, ..inside]
        let mut acc = all[0]
        for i in 1..<all.length() {
          if acc.is_empty() {
            return []
          }
          acc = self.intersect(acc, all[i])
        }
        acc
      } else {
        // Only possible inside `metavariable-pattern` with negative-only rules.
        [
          {
            start: scope_start,
            end: scope_end,
            match_start: scope_start,
            match_end: scope_end,
            bindings: match seed {
              Some(s) => s.copy()
              None => Map([])
            },
            inside: false,
            errors: [],
            fix_unsafe: false,
          },
        ]
      }
      for formula in negative {
        if ranges.is_empty() {
          return []
        }
        let excluded = RangeIndex(
          self.formula_in_scope(
            formula, scope_start, scope_end, regex_scope, seed,
          ),
        )
        let kept = []
        for range in ranges {
          if !self.is_excluded(range, excluded) {
            kept.push(range)
          }
        }
        ranges = kept
      }
      if !negative_regexes.is_empty() {
        let (rs, re) = regex_scope.unwrap_or((scope_start, scope_end))
        let kept = []
        for range in ranges {
          let slice = if range.start == scope_start && range.end == scope_end {
            self.tree.source.bytes[rs:re]
          } else {
            self.tree.source.bytes[range.start:range.end]
          }
          let mut excluded = false
          for nr in negative_regexes {
            if self.regex_is_match(nr, slice) {
              excluded = true
              break
            }
          }
          if !excluded {
            kept.push(range)
          }
        }
        ranges = kept
      }
      if !metavariable_patterns.is_empty() {
        ranges = self.apply_metavariable_patterns(ranges, metavariable_patterns)
      }
      if !conditions.is_empty() {
        let kept = []
        for range in ranges {
          let mut ok = true
          for condition in conditions {
            if !self.satisfies(range, condition) {
              ok = false
              break
            }
          }
          if ok {
            kept.push(range)
          }
        }
        ranges = kept
      }
      if !comparisons.is_empty() {
        let kept = []
        for range in ranges {
          let mut ok = true
          for comp in comparisons {
            if !self.satisfies_comparison(range, comp) {
              ok = false
              break
            }
          }
          if ok {
            kept.push(range)
          }
        }
        ranges = kept
      }
      if !focus.is_empty() {
        ranges = self.apply_focus(ranges, focus)
      }
      ranges
    }
  }
}

///|
fn Evaluation::pattern_in_scope(
  self : Evaluation,
  pattern : Pattern,
  inside : Bool,
  scope_start : Int32,
  scope_end : Int32,
) -> Array[Range] raise BudgetExceeded {
  let full_file = scope_start == 0 &&
    scope_end == self.tree.source.bytes.length()
  let key = (pattern.text, inside)
  let index = match self.pattern_cache.get(key) {
    Some(idx) => idx
    None => {
      let idx = RangeIndex(self.pattern(pattern, inside))
      self.pattern_cache[key] = idx
      idx
    }
  }
  if full_file {
    return index.ranges
  }
  let scope : Range = {
    start: scope_start,
    end: scope_end,
    match_start: scope_start,
    match_end: scope_end,
    bindings: Map([]),
    inside: false,
    errors: [],
    fix_unsafe: false,
  }
  let result = []
  for i in index.inside(scope, self.budget) {
    result.push(index.ranges[i])
  }
  result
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
    match_start: found.start,
    match_end: found.end,
    bindings: found.bindings,
    inside,
    errors: [],
    fix_unsafe: false,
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
) -> Bool raise BudgetExceeded {
  guard range.bindings.get(condition.metavariable) is Some(binding) else {
    return false
  }
  self.budget.step()
  let slice = match binding.bound {
    Embedded(bytes~, ..) => bytes
    Content(text, idx) =>
      match self.tree.nodes[idx].content {
        Some((cs, ce)) => self.tree.source.bytes[cs:ce]
        None => @utf8.encode(text)[:]
      }
    AliasIdent(text, _) => @utf8.encode(text)[:]
    _ => self.tree.source.bytes[binding.start:binding.end]
  }
  let remaining : Ref[Int32] = { val: self.budget.steps, }
  match condition.regex.find_at_bounded(slice, 0, remaining) {
    Ok(found) => {
      self.budget.steps = remaining.val
      found is Some((0, _))
    }
    Err(_) => {
      self.budget.steps = -1
      raise BudgetExceeded
    }
  }
}

///|
/// Replace the metavariables of `text`. Those without a binding stay.
fn interpolate(
  text : String,
  value : (String) -> String? raise BudgetExceeded,
) -> String raise BudgetExceeded {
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
    pattern_cache: Map([]),
  }
  let ranges = match self.body {
    Search(formula) => evaluation.formula(formula)
    Taint(spec) => evaluation.taint(spec)
  }
  let source = tree.source
  let suppressions = Suppressions(source)
  let seen : Map[(Int32, Int32, String), Unit] = Map([])
  let findings = []
  for range in ranges {
    let message = interpolate(self.message, name => {
      range.bindings
      .get(name)
      .map(b => {
        match b.bound {
          Content(text, idx) =>
            match tree.nodes[idx].content {
              Some((cs, ce)) =>
                source.excerpt(cs, ce, max_bytes=max_message_code)
              None => text
            }
          AliasIdent(text, _) => {
            let truncated = if text.length() > max_message_code {
              text.clamped_view(end=max_message_code).to_owned() + "..."
            } else {
              text
            }
            budget.charge(1 + truncated.length() / 16)
            truncated
          }
          _ => source.excerpt(b.start, b.end, max_bytes=max_message_code)
        }
      })
    })
    if seen.contains((range.start, range.end, message)) {
      continue
    }
    seen[(range.start, range.end, message)] = ()
    // Rewriting code the parser did not understand is not safe.
    fn is_intact(start : Int32, end : Int32) {
      !tree.errors.iter().any(e => e.0 <= end && start <= e.1) &&
      !range.errors.iter().any(e => e.0 <= end && start <= e.1)
    }

    let fix = if range.fix_unsafe {
      None
    } else {
      match (self.fix, self.fix_regex) {
        // Parentheses are kept: `$X` may end up next to another operator.
        (Some(fix), _) if is_intact(range.start, range.end) => {
          let mut intact = true
          let max_fix_output = 2_000_000
          let mut out_bytes = fix.length()
          budget.charge(1 + fix.length() / 4)
          if out_bytes > max_fix_output {
            raise BudgetExceeded
          }
          let text = interpolate(fix, name => {
            match range.bindings.get(name) {
              None => None
              Some(b) => {
                let piece = match b.bound {
                  Content(text, idx) => {
                    let node = tree.nodes[idx]
                    intact = intact &&
                      is_intact(node.outer_start, node.outer_end)
                    match node.content {
                      Some((cs, ce)) => {
                        let n = ce - cs
                        budget.charge(1 + n / 4)
                        out_bytes += n
                        if out_bytes > max_fix_output {
                          raise BudgetExceeded
                        }
                        source.text(cs, ce)
                      }
                      None => {
                        budget.charge(1 + text.length() / 4)
                        out_bytes += text.length()
                        if out_bytes > max_fix_output {
                          raise BudgetExceeded
                        }
                        text
                      }
                    }
                  }
                  AliasIdent(text, idx) => {
                    let node = tree.nodes[idx]
                    intact = intact &&
                      is_intact(node.outer_start, node.outer_end)
                    budget.charge(1 + text.length() / 4)
                    out_bytes += text.length()
                    if out_bytes > max_fix_output {
                      raise BudgetExceeded
                    }
                    text
                  }
                  _ => {
                    intact = intact && is_intact(b.outer_start, b.outer_end)
                    let n = b.outer_end - b.outer_start
                    budget.charge(1 + n / 4)
                    out_bytes += n
                    if out_bytes > max_fix_output {
                      raise BudgetExceeded
                    }
                    source.text(b.outer_start, b.outer_end)
                  }
                }
                Some(piece)
              }
            }
          })
          if intact {
            Some(text)
          } else {
            None
          }
        }
        (_, Some(fix_regex)) if is_intact(range.start, range.end) =>
          fix_regex.apply(source.bytes[range.start:range.end], budget)
        _ => None
      }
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
