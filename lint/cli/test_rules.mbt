// `treesitter-lint test`: rules against annotated files, laid out as in the
// semgrep-rules repository.

///|
/// The test files of a rule file: same name, other extension.
async fn test_targets(path : String) -> Array[String] {
  let directory = path.rev_find("/").unwrap_or(-1)
  let stem = match path.rev_find(".") {
    Some(dot) if dot > directory + 1 => path.clamped_view(end=dot).to_owned()
    _ => path
  }
  let targets = []
  for language in languages {
    for grammar in language.grammars {
      let target = "\{stem}.\{grammar.0}"
      if @fs.exists(target) {
        targets.push(target)
      }
    }
  }
  targets
}

///|
async fn test_rules(matches : @clap.ArgMatches) -> Int32 {
  let as_json = matches.get_flag("json")
  let mut errors = 0
  let messages : Array[String] = []
  fn say(message : String) {
    messages.push(message)
    if !as_json {
      @support.print_out(message + "\n")
    }
  }

  fn failed(problem : Problem) {
    errors += 1
    let at = match problem.position {
      Some(position) => ":\{position.line}"
      None => ""
    }
    let rule = match problem.rule_id {
      Some(id) => " [\{id}]"
      None => ""
    }
    say("ERROR \{problem.path}\{at}: \{problem.message}\{rule}")
  }

  let files = []
  for path in matches.get_many("paths").unwrap_or(["."]) {
    find_files(path, is_rule_file, files, (path, message) => {
      failed(file_problem(path, message))
    })
  }
  let mut passed = 0
  let mut failures = 0
  let mut untested = 0
  for path in files {
    let file = read_rules(path, failed)
    let rules = file.rules
    let targets = test_targets(path)
    // For each rule: whether a test file mentions it, and what is wrong.
    let tested : Map[String, Array[String]] = Map([])
    for target in targets {
      guard language_of(target) is Some(language) else { continue }
      let bytes = @support.read_file(target) catch {
        e => {
          failed(file_problem(target, @support.io_error_message(e)))
          continue
        }
      }
      guard parse_file(language, target, bytes) is Some(tree) else {
        failed(file_problem(target, "the file cannot be parsed"))
        continue
      }
      let annotations = @lint.annotations(tree.source)
      let rules = rules.filter(rule => rule.language.name == language.name)
      let report = @lint.check_file(tree, rules)
      for annotation in annotations {
        if !file.rules.iter().any(rule => annotation.is_about(rule.id)) &&
          !file.skipped.iter().any(id => annotation.is_about(id)) &&
          annotation.kind == Reported {
          failed({
            ..file_problem(target, "no rule in \{path} has the annotated id"),
            rule_id: Some(annotation.rule_id),
            position: Some({ line: annotation.line, column: 1, }),
          })
        }
      }
      for rule in rules {
        let about = annotations.iter().any(a => a.is_about(rule.id))
        let mismatches = @lint.compare_annotations(
          rule.id,
          annotations,
          tree.source,
          report.findings,
        )
        let abandoned = report.abandoned.iter().any(r => r.id == rule.id)
        if about || abandoned || !mismatches.is_empty() {
          let problems = tested.get_or_default(rule.id, [])
          if abandoned {
            problems.push("\{target}: the rule took too many steps")
          }
          for mismatch in mismatches {
            problems.push(
              if mismatch.unexpected {
                "\{target}:\{mismatch.line}: reported, but not annotated with `ruleid`"
              } else {
                "\{target}:\{mismatch.line}: annotated with `ruleid`, but not reported"
              },
            )
          }
          tested[rule.id] = problems
        }
      }
    }
    for rule in rules {
      match tested.get(rule.id) {
        None => {
          untested += 1
          say("UNTESTED \{rule.id} (\{path})")
        }
        Some([]) => {
          passed += 1
          say("ok \{rule.id}")
        }
        Some(problems) => {
          failures += 1
          say("FAILED \{rule.id} (\{path})")
          for problem in problems {
            say("  \{problem}")
          }
        }
      }
    }
  }
  let total = passed + failures + untested
  if total == 0 && errors == 0 {
    failed(file_problem("", "no rules to test"))
  }
  if as_json {
    @support.print_out(
      @support.to_string_pretty({
        "passed": json(passed),
        "failed": json(failures),
        "untested": json(untested),
        "errors": json(errors),
        "messages": json(messages),
      }) +
      "\n",
    )
  } else {
    @support.print_out(
      "\{plural(total, "rule")}: \{passed} passed, \{failures} failed, \{untested} without test, \{plural(errors, "error")}\n",
    )
  }
  if errors > 0 {
    exit_error
  } else if failures > 0 {
    exit_findings
  } else {
    exit_ok
  }
}
