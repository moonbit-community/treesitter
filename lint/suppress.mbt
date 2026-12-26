// `nosemgrep` comments, recognized in the text of the lines as Semgrep does.

///|
/// The rule ids after `nosem` or `nosemgrep` in a line: `None` when the word is
/// not there, and an empty list when it applies to every rule.
fn suppressed_ids(line : String, alone : Bool) -> Array[String]? {
  let lower = line.to_lower()
  let mut from = 0
  while lower.clamped_view(start=from).find("nosem") is Some(found) {
    let start = from + found
    from = start + 5
    if alone {
      // Nothing but punctuation before it.
      let before = lower.clamped_view(end=start)
      if before.iter().any(c => c is ('a'..<='z' | '0'..<='9')) {
        return None
      }
    } else if start == 0 || line[start - 1] != ' ' {
      continue
    }
    let mut end = start + 5
    if lower.clamped_view(start=end, end=end + 4) == "grep" {
      end += 4
    }
    if end < line.length() && is_word(line[end]) {
      continue
    }
    if end < line.length() && line[end] is (':' | '=') {
      let ids = []
      for id in line.clamped_view(start=end + 1).split(",") {
        // What follows the id, such as the end of the comment, is not part
        // of it.
        let id = id.trim().split(" ").next().unwrap_or("").trim(chars="\"")
        if !id.is_empty() {
          ids.push(id.to_owned())
        }
      }
      return Some(if ids.is_empty() { ["?"] } else { ids })
    }
    return Some([])
  }
  None
}

///|
/// The suppressions of a file, looked for in a line when it has a finding.
priv struct Suppressions {
  source : Source
  lines : Map[Int32, (Array[String]?, Array[String]?)]
}

///|
fn Suppressions::Suppressions(source : Source) -> Suppressions {
  { source, lines: Map([]), }
}

///|
/// Whether a comment on the line where the code starts, or alone on the line
/// before, suppresses the rule.
fn Suppressions::apply_to(
  self : Suppressions,
  rule_id : String,
  start : Int32,
) -> Bool {
  let line = self.source.position(start).line
  let (here, before) = match self.lines.get(line) {
    Some(found) => found
    None => {
      let found = (
        suppressed_ids(self.source.line(line), false),
        suppressed_ids(self.source.line(line - 1), true),
      )
      self.lines[line] = found
      found
    }
  }
  if here is None && before is None {
    return false
  }
  let ids = [..here.unwrap_or([]), ..before.unwrap_or([])]
  // Rule ids can be written with or without the path of the rule file.
  ids.is_empty() ||
  ids
  .iter()
  .any(id => {
    id == rule_id ||
    rule_id.has_suffix("." + id) ||
    id.has_suffix("." + rule_id)
  })
}
