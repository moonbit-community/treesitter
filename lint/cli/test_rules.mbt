// `treesitter-lint test`: rules against annotated files, laid out as in the
// semgrep-rules repository.

///|
/// The test files of a rule file: same name, other extension (or `.test.<ext>`
/// for YAML rules whose target is also YAML).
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
      if target != path && @fs.exists(target) {
        targets.push(target)
      }
      let test_target = "\{stem}.test.\{grammar.0}"
      if test_target != path && @fs.exists(test_target) {
        targets.push(test_target)
      }
    }
  }
  targets
}

///|
async fn is_test_rule_file(path : String) -> Bool {
  if !is_rule_file(path) ||
    path.has_suffix(".test.yaml") ||
    path.has_suffix(".test.yml") ||
    path.has_suffix(".fixed.yaml") ||
    path.has_suffix(".fixed.yml") {
    return false
  }
  if path.has_suffix(".yml") {
    let yaml = path.clamped_view(end=path.length() - 4).to_owned() + ".yaml"
    if @fs.exists(yaml) {
      return false
    }
  }
  true
}

///|
async fn test_rules(matches : @argparse.Matches) -> Int32 {
  let as_json = has_flag(matches, "json")
  let mut errors = 0
  let messages : Array[String] = []
  fn say(message : String) {
    messages.push(message)
    if !as_json {
      print_out(message + "\n")
    }
  }

  fn failed(problem : Problem) {
    errors += 1
    let at = match problem.position {
      Some((line, _)) => ":\{line}"
      None => ""
    }
    let rule = match problem.rule_id {
      Some(id) => " [\{id}]"
      None => ""
    }
    say("ERROR \{problem.path}\{at}: \{problem.message}\{rule}")
  }

  let found_files = Map([])
  for path in values(matches, "paths") {
    find_files(path, is_rule_file, found_files, (path, message) => {
      failed(file_problem(path, message))
    })
  }
  let files = Map([])
  for path, _ in found_files {
    if is_test_rule_file(path) {
      files[path] = ()
    }
  }
  let mut passed = 0
  let mut failures = 0
  let mut untested = 0
  for path, _ in files {
    guard read_rule_text(path, failed) is Some(text) else { continue }
    let file = parse_rules(path, text, failed)
    let rules = file.rules
    let targets = test_targets(path)
    // For each rule: whether a test file mentions it, and what is wrong.
    let tested : Map[String, Array[String]] = Map([])
    for target in targets {
      guard language_of(target) is Some(language) else { continue }
      let bytes = read_file(target) catch {
        e => {
          failed(file_problem(target, error_message(e)))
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
            position: Some((annotation.line, 1)),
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
    print_out(
      json_text({
        "passed": json(passed),
        "failed": json(failures),
        "untested": json(untested),
        "errors": json(errors),
        "messages": json(messages),
      }),
    )
  } else {
    print_out(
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
