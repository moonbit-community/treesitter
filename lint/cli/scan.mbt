// `treesitter-lint scan`.

///|
/// A problem that is not a finding.
priv struct Problem {
  level : String
  kind : String
  message : String
  path : String
  rule_id : String?
  position : @lint.Position?
}

///|
priv struct Scan {
  json : Bool
  findings : Array[Json]
  problems : Array[Problem]
  scanned : Array[String]
  skipped : Array[(String, String)]
  /// The ids of the rules for other languages.
  skipped_rules : Array[String]
  mut count : Int32
  mut fixed : Int32
}

///|
fn Scan::new(json : Bool) -> Scan {
  {
    json,
    findings: [],
    problems: [],
    scanned: [],
    skipped: [],
    skipped_rules: [],
    count: 0,
    fixed: 0,
  }
}

///|
/// Record a problem, and print it unless it goes into the JSON.
fn Scan::problem(self : Scan, problem : Problem) -> Unit {
  self.problems.push(problem)
  if !self.json {
    print_err(problem_text(problem))
  }
}

///|
fn problem_text(problem : Problem) -> String {
  let place = match problem.position {
    Some(position) => "\{problem.path}:\{position.line}:\{position.column}"
    None => problem.path
  }
  let rule = match problem.rule_id {
    Some(id) => " [\{id}]"
    None => ""
  }
  let separator = if place == "" { "" } else { ": " }
  "\{place}\{separator}\{problem.level}: \{problem.message}\{rule}\n"
}

///|
fn Scan::has_errors(self : Scan) -> Bool {
  self.problems.iter().any(problem => problem.level == "error")
}

///|
/// The rules to run, and what they come from: processes that help with the
/// files compile them again.
priv struct RuleSet {
  rules : Array[@lint.Rule]
  /// The path and the text of each rule file.
  texts : Array[(String, String)]
  /// The rule file of each id.
  ids : Map[String, String]
}

///|
fn RuleSet::new() -> RuleSet {
  { rules: [], texts: [], ids: Map([]), }
}

///|
/// Add the rules of a file.
fn RuleSet::add(
  self : RuleSet,
  path : String,
  text : String,
  failed : (Problem) -> Unit,
  skipped : Array[String],
) -> Unit {
  self.texts.push((path, text))
  let file = parse_rules(path, text, failed)
  skipped.append(file.skipped)
  for rule in file.rules {
    match self.ids.get(rule.id) {
      Some(other) if other != path =>
        failed({
          level: "error",
          kind: "Rule error",
          message: "duplicate rule id, already used in \{other}",
          path,
          rule_id: Some(rule.id),
          position: None,
        })
      _ => {
        self.ids[rule.id] = path
        self.rules.push(rule)
      }
    }
  }
}

///|
/// Load the rule files at the given paths.
async fn load_rules(
  paths : Array[String],
  failed : (Problem) -> Unit,
  skipped : Array[String],
) -> RuleSet {
  let files = Map([])
  for path in paths {
    find_files(path, is_rule_file, files, (path, message) => {
      failed({
        level: "error",
        kind: "Config error",
        message,
        path,
        rule_id: None,
        position: None,
      })
    })
  }
  let set = RuleSet::new()
  for path, _ in files {
    if read_rule_text(path, failed) is Some(text) {
      set.add(path, text, failed, skipped)
    }
  }
  set
}

///|
async fn read_rule_text(path : String, failed : (Problem) -> Unit) -> String? {
  Some(read_text(path)) catch {
    e => {
      failed({
        level: "error",
        kind: "Config error",
        message: error_message(e),
        path,
        rule_id: None,
        position: None,
      })
      None
    }
  }
}

///|
fn parse_rules(
  path : String,
  text : String,
  failed : (Problem) -> Unit,
) -> @rules.RuleFile {
  let file = @rules.load(text, languages)
  for error in file.errors {
    failed({
      level: "error",
      kind: "Rule error",
      message: error.message,
      path,
      rule_id: error.rule_id,
      position: Some({
        line: error.location.line,
        column: error.location.column,
      }),
    })
  }
  file
}

///|
/// The rule for `--pattern`.
fn pattern_rule(pattern : String, name : String) -> Result[@lint.Rule, String] {
  guard languages.iter().find_first(l => l.is_named(name)) is Some(language) else {
    return Err("unknown language `\{name}`")
  }
  let compiled = @lint.Pattern::compile(language, pattern) catch {
    PatternError(message~, offset~) =>
      return Err("invalid pattern at offset \{offset}: \{message}")
  }
  Ok({
    id: "-",
    message: pattern,
    severity: Error,
    language,
    formula: Pattern(compiled),
    fix: None,
    metadata: Json::empty_object(),
    paths: @lint.PathFilter::all(),
  })
}

///|
fn number_argument(
  matches : @argparse.Matches,
  name : String,
) -> Result[Int32, String] {
  let text = value(matches, name).unwrap_or("")
  let mut value = 0L
  for c in text {
    if !(c is ('0'..<='9')) || value > 1_000_000_000L {
      return Err("invalid value `\{text}` for --\{name}")
    }
    value = value * 10L + (c.to_int() - '0'.to_int()).to_int64()
  }
  if text.is_empty() || value > 2_000_000_000L {
    return Err("invalid value `\{text}` for --\{name}")
  }
  Ok(value.to_int())
}

///|
async fn scan(matches : @argparse.Matches) -> Int32 {
  guard value(matches, "output") is Some(path) else {
    return scan_files(matches)
  }
  printer.to_file = true
  let code = scan_files(matches)
  if !printer.to_file {
    return code
  }
  write_output(path) catch {
    e => {
      print_err("\{path}: error: \{error_message(e)}\n")
      return exit_error
    }
  }
  code
}

///|
async fn scan_files(matches : @argparse.Matches) -> Int32 {
  let state = Scan::new(has_flag(matches, "json"))
  fn usage(message : String) -> Int32 {
    state.problem({
      level: "error",
      kind: "Usage error",
      message,
      path: "",
      rule_id: None,
      position: None,
    })
    if state.json {
      state.print_json()
    } else {
      // There are no results: leave the file of --output as it is.
      printer.to_file = false
    }
    exit_error
  }

  let max_bytes = match number_argument(matches, "max-target-bytes") {
    Ok(n) => n
    Err(message) => return usage(message)
  }
  let max_steps = match number_argument(matches, "max-steps") {
    Ok(0) => return usage("--max-steps cannot be 0")
    Ok(n) => n
    Err(message) => return usage(message)
  }
  let jobs = if value(matches, "jobs") is Some(_) {
    match number_argument(matches, "jobs") {
      Ok(0) => return usage("--jobs cannot be 0")
      Ok(n) => Some(n)
      Err(message) => return usage(message)
    }
  } else {
    None
  }
  let pattern = value(matches, "pattern").map(pattern => {
    (pattern, value(matches, "lang").unwrap_or(""))
  })
  let set = match (pattern, values(matches, "config")) {
    (Some((pattern, language)), _) =>
      match pattern_rule(pattern, language) {
        Ok(rule) => { ..RuleSet::new(), rules: [rule], }
        Err(message) => return usage(message)
      }
    (None, [_, ..] as configs) =>
      load_rules(
        configs,
        problem => state.problem(problem),
        state.skipped_rules,
      )
    (None, []) => return usage("one of --config and --pattern is required")
  }
  let rules = set.rules
  if rules.is_empty() && !state.has_errors() {
    state.problem({
      level: "error",
      kind: "Config error",
      message: if state.skipped_rules.is_empty() {
        "no rules to run: no rule was found"
      } else {
        "no rules to run: the rule files have none for the supported languages"
      },
      path: "",
      rule_id: None,
      position: None,
    })
  }
  let exclude = []
  for pattern in values(matches, "exclude") {
    match @lint.PathGlob::new(pattern) {
      Ok(glob) => exclude.push(glob)
      Err(message) => return usage(message)
    }
  }
  let files = Map([])
  let filter = {
    git_ignore: !has_flag(matches, "no-git-ignore"),
    exclude,
    roots: Map([]),
    ignored: 0,
  }
  if !rules.is_empty() {
    for path in values(matches, "paths") {
      find_files(
        path,
        name => {
          language_of(name) is Some(language) && has_rules(rules, language)
        },
        files,
        (path, message) => state.problem(file_problem(path, message)),
        filter~,
      )
    }
  }
  let options = {
    max_bytes,
    max_steps,
    show_ignored: has_flag(matches, "disable-nosem"),
    fix: has_flag(matches, "autofix"),
    dry_run: has_flag(matches, "dryrun"),
  }
  let files = files.to_array()
  let jobs = number_of_jobs(jobs, files.length(), options)
  let next = if jobs > 1 {
    state.files_in_workers(files, jobs, {
      json: state.json,
      texts: set.texts,
      pattern,
      options,
    })
  } else {
    0
  }
  // What is left for this process: everything, unless there were workers.
  for i in next..<files.length() {
    state.file(files[i].0, files[i].1, rules, options)
    flush()
  }
  if state.json {
    state.print_json()
  } else {
    state.summary(rules.length(), filter.ignored, options)
  }
  let incomplete = state.has_errors() ||
    (has_flag(matches, "strict") && !state.problems.is_empty())
  if incomplete {
    exit_error
  } else if state.count > 0 {
    exit_findings
  } else {
    exit_ok
  }
}

///|
fn has_rules(rules : Array[@lint.Rule], language : @lint.Language) -> Bool {
  rules.iter().any(rule => rule.language.name == language.name)
}

///|
fn Scan::print_json(self : Scan) -> Unit {
  print_out(json_text(self.to_json_report()))
}

///|
fn file_problem(path : String, message : String) -> Problem {
  {
    level: "error",
    kind: "File error",
    message,
    path,
    rule_id: None,
    position: None,
  }
}

///|
priv struct ScanOptions {
  max_bytes : Int32
  max_steps : Int32
  show_ignored : Bool
  fix : Bool
  dry_run : Bool
}

///|
/// Check one file with the rules for it. `relatives` are its paths from the
/// roots of the project.
async fn Scan::file(
  self : Scan,
  path : String,
  relatives : Array[String],
  rules : Array[@lint.Rule],
  options : ScanOptions,
) -> Unit {
  guard language_of(path) is Some(language) else {
    self.skipped.push((path, "unknown language"))
    return
  }
  // Only a file given by name can be one of these.
  if !has_rules(rules, language) {
    self.skipped.push((path, "no rule for `\{language.name}`"))
    return
  }
  let rules = rules.filter(rule => {
    rule.language.name == language.name &&
    relatives.iter().any(relative => rule.paths.accepts(relative))
  })
  if rules.is_empty() {
    return
  }
  if options.max_bytes > 0 &&
    (@fs.file_size(path) catch { _ => 0L }) > options.max_bytes.to_int64() {
    self.skipped.push((path, "larger than \{options.max_bytes} bytes"))
    return
  }
  let bytes = read_file(path) catch {
    e => {
      self.problem(file_problem(path, error_message(e)))
      return
    }
  }
  guard parse_file(language, path, bytes) is Some(tree) else {
    self.problem(file_problem(path, "the file cannot be parsed"))
    return
  }
  self.scanned.push(path)
  let report = @lint.check_file(tree, rules, max_steps=options.max_steps)
  if report.syntax_errors.get(0) is Some((start, _)) {
    let others = report.syntax_errors.length() - 1
    let more = if others > 0 { " (and \{others} more)" } else { "" }
    self.problem({
      level: "warning",
      kind: "Syntax error",
      message: "syntax error\{more}; the code around it was not checked",
      path,
      rule_id: None,
      position: Some(tree.source.position(start)),
    })
  }
  for rule in report.abandoned {
    self.problem({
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
    self.count += 1
    if self.json {
      self.findings.push(finding_json(path, tree.source, finding))
    } else {
      print_out(finding_text(path, tree.source, finding))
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
            self.problem(file_problem(path, error_message(e)))
            return
          }
        }
      }
      self.fixed += count
    }
  }
}

///|
fn plural(n : Int32, word : String) -> String {
  if n == 1 {
    "1 \{word}"
  } else {
    "\{n} \{word}s"
  }
}

///|
fn Scan::summary(
  self : Scan,
  rules : Int32,
  ignored : Int32,
  options : ScanOptions,
) -> Unit {
  let text = StringBuilder()
  text.write_string(
    "\{plural(self.count, "finding")} from \{plural(rules, "rule")} in \{plural(self.scanned.length(), "file")}",
  )
  if !self.skipped.is_empty() {
    text.write_string("; skipped \{plural(self.skipped.length(), "file")}")
  }
  if ignored > 0 {
    text.write_string(
      "; left out \{plural(ignored, "path")} by ignore files or --exclude",
    )
  }
  if !self.skipped_rules.is_empty() {
    text.write_string(
      "; ignored \{plural(self.skipped_rules.length(), "rule")} for other languages",
    )
  }
  if options.fix {
    text.write_string(
      if options.dry_run {
        "; \{plural(self.fixed, "fix").replace(old="fixs", new="fixes")} not written"
      } else {
        "; applied \{plural(self.fixed, "fix").replace(old="fixs", new="fixes")}"
      },
    )
  }
  print_err("\{text}\n")
  for entry in self.skipped {
    print_err("skipped \{entry.0}: \{entry.1}\n")
  }
}
