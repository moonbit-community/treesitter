// The formats of the results.

///|
fn[T : ToJson] json(value : T) -> Json {
  ToJson::to_json(value)
}

///|
/// The most lines of code shown for a finding.
let max_shown_lines = 10

///|
/// The most code shown for a line, in bytes.
let max_shown_line = 200

///|
/// The most code given for a finding or metavariable in JSON, in bytes. The
/// offsets always are those of the whole code.
let max_json_code = 2_000

///|
/// A line of the code of a finding. A long line is cut to what surrounds the
/// start of the finding.
fn shown_line(
  source : @lint.Source,
  finding : @lint.Finding,
  line : Int32,
) -> String {
  let (start, end) = source.line_range(line)
  if end - start > max_shown_line && finding.start > start + max_shown_line / 2 {
    let from = if finding.start < end { finding.start } else { end }
    "..." + source.excerpt(from, end, max_bytes=max_shown_line)
  } else {
    source.excerpt(start, end, max_bytes=max_shown_line)
  }
}

///|
fn finding_text(
  path : String,
  source : @lint.Source,
  finding : @lint.Finding,
) -> String {
  let text = StringBuilder()
  let start = source.position(finding.start)
  let end = source.position(finding.end)
  let severity = "\{finding.rule.severity}".to_lower()
  let ignored = if finding.ignored { " (suppressed)" } else { "" }
  text.write_string(
    "\{path}:\{start.line}:\{start.column}: \{severity}: \{finding.message.trim()} [\{finding.rule.id}]\{ignored}\n",
  )
  let last = if end.line - start.line >= max_shown_lines {
    start.line + max_shown_lines - 1
  } else {
    end.line
  }
  let width = last.to_string().length()
  for line in start.line..<=last {
    let number = line.to_string().pad_start(width, ' ')
    text.write_string("  \{number} | \{shown_line(source, finding, line)}\n")
  }
  if last < end.line {
    text.write_string("  ... \{end.line - last} more lines\n")
  }
  if finding.fix is Some(fix) {
    text.write_string("  fix: \{fix}\n")
  }
  text.to_string()
}

///|
fn position_json(source : @lint.Source, offset : Int32) -> Json {
  let position = source.position(offset)
  {
    "line": json(position.line),
    "col": json(position.column),
    "offset": json(offset),
  }
}

///|
fn finding_json(
  path : String,
  source : @lint.Source,
  finding : @lint.Finding,
) -> Json {
  let metavariables : Map[String, Json] = Map([])
  for capture in finding.captures {
    metavariables[capture.name] = {
      "start": position_json(source, capture.start),
      "end": position_json(source, capture.end),
      "abstract_content": json(
        source.excerpt(capture.start, capture.end, max_bytes=max_json_code),
      ),
    }
  }
  // The whole lines, unless they are very long.
  let (first, _) = source.line_range(source.position(finding.start).line)
  let (_, last) = source.line_range(source.position(finding.end).line)
  let from = if finding.start - first > max_json_code {
    if finding.start < last {
      finding.start
    } else {
      last
    }
  } else {
    first
  }
  let extra : Map[String, Json] = {
    "message": json(finding.message),
    "severity": json("\{finding.rule.severity}"),
    "metadata": finding.rule.metadata,
    "metavars": Json::object(metavariables),
    "lines": json(source.excerpt(from, last, max_bytes=max_json_code)),
    "is_ignored": json(finding.ignored),
  }
  if finding.fix is Some(fix) {
    extra["fix"] = json(fix)
  }
  {
    "check_id": json(finding.rule.id),
    "path": json(path),
    "start": position_json(source, finding.start),
    "end": position_json(source, finding.end),
    "extra": Json::object(extra),
  }
}

///|
fn Scan::to_json_report(self : Scan) -> Json {
  let errors = self.problems.map(problem => {
    let object : Map[String, Json] = {
      "level": json(if problem.level == "warning" { "warn" } else { "error" }),
      "type": json(problem.kind),
      "message": json(problem.message),
    }
    if problem.path != "" {
      object["path"] = json(problem.path)
    }
    if problem.rule_id is Some(id) {
      object["rule_id"] = json(id)
    }
    if problem.position is Some((line, column)) {
      object["start"] = { "line": json(line), "col": json(column) }
    }
    Json::object(object)
  })
  {
    "version": json(version),
    "results": Json::array(self.findings),
    "errors": Json::array(errors),
    "skipped_rules": json(self.skipped_rules),
    "paths": {
      "scanned": json(self.scanned),
      "skipped": Json::array(
        self.skipped.map(entry => {
          "path": json(entry.0),
          "reason": json(entry.1),
        }),
      ),
    },
  }
}
