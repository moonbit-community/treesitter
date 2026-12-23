// Running several rules on one file.

///|
/// The steps a rule can take on one file before it is abandoned. Ordinary
/// rules take a few steps for each node they look at.
pub let default_max_steps : Int32 = 20_000_000

///|
/// The result of running rules on a file.
pub(all) struct FileReport {
  findings : Array[Finding]
  /// The byte ranges that could not be parsed. The rest was checked.
  syntax_errors : Array[(Int32, Int32)]
  /// The rules that took too many steps: their findings are missing.
  abandoned : Array[Rule]
}

///|
/// Run the rules on a parsed file.
pub fn check_file(
  tree : SyntaxTree,
  rules : Array[Rule],
  max_steps~ : Int32 = default_max_steps,
) -> FileReport {
  let findings = []
  let abandoned = []
  for rule in rules {
    findings.append(rule.check(tree, Budget::new(max_steps))) catch {
      BudgetExceeded => abandoned.push(rule)
    }
  }
  // Rules in order for the findings at the same place.
  findings.sort_by((a, b) => {
    if a.start != b.start {
      a.start.compare(b.start)
    } else {
      a.end.compare(b.end)
    }
  })
  { findings, syntax_errors: tree.errors, abandoned, }
}
