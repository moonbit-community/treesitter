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
/// Record a problem, and print it unless it goes into the JSON.
fn Scan::problem(self : Scan, problem : Problem) -> Unit {
  self.problems.push(problem)
  if !self.json {
    let place = match problem.position {
      Some(position) => "\{problem.path}:\{position.line}:\{position.column}"
      None => problem.path
    }
    let rule = match problem.rule_id {
      Some(id) => " [\{id}]"
      None => ""
    }
    let separator = if place == "" { "" } else { ": " }
    print_err(
      "\{place}\{separator}\{problem.level}: \{problem.message}\{rule}\n",
    )
  }
}

///|
fn Scan::has_errors(self : Scan) -> Bool {
  self.problems.iter().any(problem => problem.level == "error")
}

///|
/// Load the rule files at the given paths.
async fn load_rules(
  paths : Array[String],
  failed : (Problem) -> Unit,
  skipped : Array[String],
) -> Array[@lint.Rule] {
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
  let result = []
  let ids : Map[String, String] = Map([])
  for path, _ in files {
    let file = read_rules(path, failed)
    skipped.append(file.skipped)
    for rule in file.rules {
      match ids.get(rule.id) {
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
          ids[rule.id] = path
          result.push(rule)
        }
      }
    }
  }
  result
}

///|
async fn read_rules(
  path : String,
  failed : (Problem) -> Unit,
) -> @rules.RuleFile {
  let text = read_text(path) catch {
    e => {
      failed({
        level: "error",
        kind: "Config error",
        message: error_message(e),
        path,
        rule_id: None,
        position: None,
      })
      return { rules: [], errors: [], skipped: [], }
    }
  }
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
  matches : @clap.ArgMatches,
  name : String,
) -> Result[Int32, String] {
  let text = matches.get_one(name).unwrap_or("")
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
async fn scan(matches : @clap.ArgMatches) -> Int32 {
  guard matches.get_one("output") is Some(path) else {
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
async fn scan_files(matches : @clap.ArgMatches) -> Int32 {
  let state = {
    json: matches.get_flag("json"),
    findings: [],
    problems: [],
    scanned: [],
    skipped: [],
    skipped_rules: [],
    count: 0,
    fixed: 0,
  }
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
  let rules = match (matches.get_one("pattern"), matches.get_many("config")) {
    (Some(pattern), _) =>
      match pattern_rule(pattern, matches.get_one("lang").unwrap_or("")) {
        Ok(rule) => [rule]
        Err(message) => return usage(message)
      }
    (None, Some(configs)) =>
      load_rules(
        configs,
        problem => state.problem(problem),
        state.skipped_rules,
      )
    (None, None) => return usage("one of --config and --pattern is required")
  }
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
  for pattern in matches.get_many("exclude").unwrap_or([]) {
    match @lint.PathGlob::new(pattern) {
      Ok(glob) => exclude.push(glob)
      Err(message) => return usage(message)
    }
  }
  let files = Map([])
  let filter = {
    git_ignore: !matches.get_flag("no-git-ignore"),
    exclude,
    roots: Map([]),
    ignored: 0,
  }
  if !rules.is_empty() {
    for path in matches.get_many("paths").unwrap_or(["."]) {
      find_files(
        path,
        name => language_of(name) is Some(_),
        files,
        (path, message) => state.problem(file_problem(path, message)),
        filter~,
      )
    }
  }
  let options = {
    max_bytes,
    max_steps,
    show_ignored: matches.get_flag("disable-nosem"),
    fix: matches.get_flag("autofix"),
    dry_run: matches.get_flag("dryrun"),
  }
  for path, relatives in files {
    let rules = rules.filter(rule => {
      relatives.iter().any(relative => rule.paths.accepts(relative))
    })
    if rules.is_empty() {
      continue
    }
    state.file(path, rules, options)
    flush()
  }
  if state.json {
    state.print_json()
  } else {
    state.summary(rules.length(), filter.ignored, options)
  }
  let incomplete = state.has_errors() ||
    (matches.get_flag("strict") && !state.problems.is_empty())
  if incomplete {
    exit_error
  } else if state.count > 0 {
    exit_findings
  } else {
    exit_ok
  }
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
/// Check one file.
async fn Scan::file(
  self : Scan,
  path : String,
  rules : Array[@lint.Rule],
  options : ScanOptions,
) -> Unit {
  guard language_of(path) is Some(language) else {
    self.skipped.push((path, "unknown language"))
    return
  }
  let rules = rules.filter(rule => rule.language.name == language.name)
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
        @fs.write_file(path, fixed) catch {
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
