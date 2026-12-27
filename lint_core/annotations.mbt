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
/// What an annotation follows, whatever the language, as in Semgrep.
let comment_starts : ReadOnlyArray[String] = [
  "(*", "//", "/*", "#", "--", "<!--", "<%#",
]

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
    let mut from = 0
    while line.clamped_view(start=from).find(entry.0) is Some(found) {
      let at = from + found
      from = at + entry.0.length()
      // Only at the start of a comment: `~ok:x` is code.
      let before = line.clamped_view(end=at).trim_end(chars=" \t")
      if !comment_starts.iter().any(start => before.has_suffix(start)) {
        continue
      }
      for id in line.clamped_view(start=from).split(",") {
        let text = id.trim()
        // Without what follows, such as the end of the comment.
        let id = text
          .iter()
          .take_while(c => {
            c is ('a'..<='z' | 'A'..<='Z' | '0'..<='9' | '.' | '_' | '-')
          })
          .map(c => c.to_string())
          .join("")
        if id.is_empty() {
          break
        }
        result.push((entry.1, id))
        if id.length() < text.length() {
          break
        }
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
  // At the end of the file they are about a line that does not exist.
  for entry in waiting {
    result.push({
      kind: entry.0,
      rule_id: entry.1,
      line: source.line_count() + 1,
    })
  }
  result
}

///|
/// Whether the annotation is about the rule. The path of the rule file can be a
/// part of either id.
pub fn Annotation::is_about(self : Annotation, rule_id : String) -> Bool {
  self.rule_id == rule_id ||
  self.rule_id.has_suffix("." + rule_id) ||
  rule_id.has_suffix("." + self.rule_id)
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
  let about = annotations.filter(a => a.is_about(rule_id))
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
