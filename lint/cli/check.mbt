// Checking a file, maybe in a process that helps with that.

///|
#derive(ToJson, @json.FromJson)
priv struct ScanOptions {
  max_bytes : Int32
  max_steps : Int32
  show_ignored : Bool
  fix : Bool
  dry_run : Bool
}

///|
/// What to do with the files.
priv struct Work {
  rules : RuleSet
  /// The pattern to look for instead, and its language.
  pattern : (String, String)?
  json : Bool
  options : ScanOptions
}

///|
/// The rules are sent as their text.
impl ToJson for Work with fn to_json(self) {
  json((self.rules.texts, self.pattern, self.json, self.options))
}

///|
impl @json.FromJson for Work with fn from_json(value, path) {
  let (texts, pattern, json, options) : (
    Array[(String, String)],
    (String, String)?,
    Bool,
    ScanOptions,
  ) = @json.FromJson::from_json(value, path)
  let rules = RuleSet::new()
  // The process that sent them told about the mistakes.
  for entry in texts {
    rules.add(entry.0, entry.1, _ => (), [])
  }
  if pattern is Some((pattern, language)) &&
    pattern_rule(pattern, language) is Ok(rule) {
    rules.rules.push(rule)
  }
  { rules, pattern, json, options, }
}

///|
/// Check a file, given by its path and its paths from the roots of the project.
/// The version is in the name because the program could be replaced by another
/// version while it runs.
let check_files : @parallel.Job[Work, (String, Array[String]), FileResult] = Job(
  name="treesitter-lint \{version}",
  work => file => work.check(file.0, file.1),
)

///|
/// What came out for a file.
#derive(ToJson, @json.FromJson)
priv struct FileResult {
  /// The findings, for the JSON or as text.
  findings : Array[Json]
  text : Array[String]
  problems : Array[Problem]
  mut scanned : Bool
  /// Why the file was not checked.
  mut skipped : String?
  mut count : Int32
  mut fixed : Int32
}

///|
async fn Work::check(
  self : Work,
  path : String,
  relatives : Array[String],
) -> FileResult {
  let options = self.options
  let result = {
    findings: [],
    text: [],
    problems: [],
    scanned: false,
    skipped: None,
    count: 0,
    fixed: 0,
  }
  guard language_of(path) is Some(language) else {
    result.skipped = Some("unknown language")
    return result
  }
  // Only a file given by name can be one of these.
  if !has_rules(self.rules.rules, language) {
    result.skipped = Some("no rule for `\{language.name}`")
    return result
  }
  let rules = self.rules.rules.filter(rule => {
    rule.language.name == language.name &&
    relatives.iter().any(relative => rule.paths.accepts(relative))
  })
  if rules.is_empty() {
    return result
  }
  if options.max_bytes > 0 &&
    (@fs.file_size(path) catch { _ => 0L }) > options.max_bytes.to_int64() {
    result.skipped = Some("larger than \{options.max_bytes} bytes")
    return result
  }
  let bytes = read_file(path) catch {
    e => {
      result.problems.push(file_problem(path, error_message(e)))
      return result
    }
  }
  guard parse_file(language, path, bytes) is Some(tree) else {
    result.problems.push(file_problem(path, "the file cannot be parsed"))
    return result
  }
  result.scanned = true
  let report = @lint.check_file(tree, rules, max_steps=options.max_steps)
  if report.syntax_errors.get(0) is Some((start, _)) {
    let others = report.syntax_errors.length() - 1
    let position = tree.source.position(start)
    let more = if others > 0 { " (and \{others} more)" } else { "" }
    result.problems.push({
      level: "warning",
      kind: "Syntax error",
      message: "syntax error\{more}; the code around it was not checked",
      path,
      rule_id: None,
      position: Some((position.line, position.column)),
    })
  }
  for rule in report.abandoned {
    result.problems.push({
      level: "error",
      kind: "Too many steps",
      message: "the rule took more than \{options.max_steps} steps on this file and was abandoned; its findings are missing",
      path,
      rule_id: Some(rule.id),
      position: None,
    })
  }
  for finding in report.findings {
    if finding.ignored && !options.show_ignored {
      continue
    }
    result.count += 1
    if self.json {
      result.findings.push(finding_json(path, tree.source, finding))
    } else {
      result.text.push(finding_text(path, tree.source, finding))
    }
  }
  if options.fix {
    let findings = if options.show_ignored {
      report.findings.map(finding => { ..finding, ignored: false, })
    } else {
      report.findings
    }
    let (fixed, count) = @lint.apply_fixes(tree.source, findings)
    if count > 0 {
      if !options.dry_run {
        @fs.write_binary(path, fixed) catch {
          e => {
            result.problems.push(file_problem(path, error_message(e)))
            return result
          }
        }
      }
      result.fixed += count
    }
  }
  result
}

///|
/// Add what came out for a file, and print it.
fn Scan::add(self : Scan, path : String, result : FileResult) -> Unit {
  for problem in result.problems {
    self.problem(problem)
  }
  for text in result.text {
    print_out(text)
  }
  self.findings.append(result.findings)
  if result.scanned {
    self.scanned.push(path)
  }
  if result.skipped is Some(reason) {
    self.skipped.push((path, reason))
  }
  self.count += result.count
  self.fixed += result.fixed
}
