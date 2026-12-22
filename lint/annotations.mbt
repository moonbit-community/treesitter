// The annotations of Semgrep rule tests: comments such as `ruleid: some-rule`
// or `ok: some-rule` about the next line of code.

///|
#derive(Eq, Debug)
pub(all) enum AnnotationKind {
  /// `ruleid`: the rule reports the line.
  Reported
  /// `ok`: it does not.
  NotReported
  /// `todoruleid`: it should, but may not.
  TodoReported
  /// `todook`: it should not, but may.
  TodoNotReported
}

///|
#derive(Debug)
pub(all) struct Annotation {
  kind : AnnotationKind
  rule_id : String
  /// The line it is about, counted from 1.
  line : Int32
}

///|
/// The annotations in a line.
fn line_annotations(line : String) -> Array[(AnnotationKind, String)] {
  let result = []
  for
    entry in [
      ("ruleid:", Reported),
      ("ok:", NotReported),
      ("todoruleid:", TodoReported),
      ("todook:", TodoNotReported),
    ] {
    guard line.find(entry.0) is Some(at) else { continue }
    // `ruleid:` is also the end of `todoruleid:`.
    if at > 0 && is_word(line[at - 1]) {
      continue
    }
    for id in line.clamped_view(start=at + entry.0.length()).split(",") {
      let id = id.trim().split(" ").next().unwrap_or("")
      if !id.is_empty() &&
        id
        .iter()
        .all(c => c is ('a'..<='z' | 'A'..<='Z' | '0'..<='9' | '.' | '_' | '-')) {
        result.push((entry.1, id.to_owned()))
      }
    }
  }
  result
}

///|
/// The annotations of a file. Several in a row are about the same line.
pub fn annotations(source : Source) -> Array[Annotation] {
  let result = []
  let waiting : Array[(AnnotationKind, String)] = []
  for number in 1..<=source.line_count() {
    let found = line_annotations(source.line(number))
    if found.is_empty() {
      for entry in waiting {
        result.push({ kind: entry.0, rule_id: entry.1, line: number, })
      }
      waiting.clear()
    } else {
      waiting.append(found)
    }
  }
  result
}

///|
/// What differs between the annotations about a rule and the lines it reports.
pub(all) struct Mismatch {
  rule_id : String
  line : Int32
  /// Whether the line was reported but should not have been, rather than the
  /// other way around.
  unexpected : Bool
}

///|
/// Compare the findings of a rule with the annotations.
pub fn compare_annotations(
  rule_id : String,
  annotations : Array[Annotation],
  source : Source,
  findings : Array[Finding],
) -> Array[Mismatch] {
  let about = annotations.filter(a => {
    a.rule_id == rule_id || a.rule_id.has_suffix("." + rule_id)
  })
  let reported : Map[Int32, Unit] = Map([])
  for finding in findings {
    if finding.rule.id == rule_id && !finding.ignored {
      reported[source.position(finding.start).line] = ()
    }
  }
  let mismatches = []
  for annotation in about {
    if annotation.kind == Reported && !reported.contains(annotation.line) {
      mismatches.push({ rule_id, line: annotation.line, unexpected: false, })
    }
  }
  for line, _ in reported {
    if !about.iter().any(a => a.line == line && a.kind != NotReported) {
      mismatches.push({ rule_id, line, unexpected: true, })
    }
  }
  mismatches.sort_by((a, b) => a.line.compare(b.line))
  mismatches
}
