// The command line of the linter.

///|
/// The languages the linter knows.
let languages : Array[@lint.Language] = [@ocaml.ocaml]

///|
/// No findings, or the tests passed.
let exit_ok = 0

///|
/// There are findings, or a test failed.
let exit_findings = 1

///|
/// The result is not complete: a bad rule, file or command line.
let exit_error = 2

///|
/// The version of the module, which `tools/lint/check.sh` compares.
let version = "0.2.0"

///|
fn command() -> @clap.Command {
  let config = @clap.Arg::new("config")
    .long("config")
    .short('c')
    .action(Append)
    .value_name("PATH")
    .help("A rule file, or a directory of rule files")
  @clap.Command::new("treesitter-lint")
  .version(version)
  .about("Find code by its syntax, with Semgrep rules")
  .subcommand_required(true)
  .arg_required_else_help(true)
  .subcommand(
    @clap.Command::new("scan")
    .about("Run rules on files")
    .arg(config)
    .arg(
      @clap.Arg::new("pattern")
      .long("pattern")
      .short('e')
      .value_name("PATTERN")
      .help("Look for a pattern instead of using rule files")
      .conflicts_with("config")
      .requires("lang"),
    )
    .arg(
      @clap.Arg::new("lang")
      .long("lang")
      .short('l')
      .value_name("LANGUAGE")
      .help("The language of --pattern")
      .requires("pattern"),
    )
    .arg(flag("json", "Print the results as JSON"))
    .arg(
      @clap.Arg::new("output")
      .long("output")
      .short('o')
      .value_name("PATH")
      .help("Write the results to a file instead of standard output"),
    )
    .arg(
      @clap.Arg::new("exclude")
      .long("exclude")
      .action(Append)
      .value_name("PATTERN")
      .help(
        "Leave out the files and directories that match, such as `*_test.ml`",
      ),
    )
    .arg(flag("no-git-ignore", "Do not leave out what .gitignore files list"))
    .arg(flag("autofix", "Apply the fixes of the rules to the files"))
    .arg(
      flag("dryrun", "With --autofix, do not write the files").requires(
        "autofix",
      ),
    )
    .arg(
      flag("disable-nosem", "Report findings suppressed by nosemgrep comments"),
    )
    .arg(flag("strict", "Exit with status 2 when a file has syntax errors"))
    .arg(
      number(
        "max-target-bytes", "Skip files larger than this (0 for no limit)", "1000000",
      ),
    )
    .arg(
      number(
        "max-steps",
        "Abandon a rule on a file after this many steps",
        @lint.default_max_steps.to_string(),
      ),
    )
    .arg(paths("The files and directories to check [default: .]")),
  )
  .subcommand(
    @clap.Command::new("test")
    .about("Check rules against annotated files")
    .long_about(
      "Check rules against annotated files.\n\nFor each rule file, the files next to it with the same name and the extension of a known language are checked. Comments such as `ruleid: some-rule` and `ok: some-rule` say what the rule has to report on the next line.",
    )
    .arg(flag("json", "Print the results as JSON"))
    .arg(paths("The rule files and directories to test [default: .]")),
  )
}

///|
fn flag(name : String, help : String) -> @clap.Arg {
  @clap.Arg::new(name).long(name).action(SetTrue).help(help)
}

///|
fn number(name : String, help : String, default : String) -> @clap.Arg {
  @clap.Arg::new(name)
  .long(name)
  .value_name("NUMBER")
  .default_value(default)
  .help(help)
}

///|
fn paths(help : String) -> @clap.Arg {
  @clap.Arg::new("paths")
  .value_name("PATH")
  .action(Append)
  .num_args(@clap.ValueRange::at_least(1))
  .help(help)
}

///|
/// Run the command line `args` (with the program name) and exit.
pub async fn run(args : Array[String]) -> Unit {
  let code = run_command(args)
  flush()
  @env.exit(code)
}

///|
async fn run_command(args : Array[String]) -> Int32 {
  let matches = command().try_get_matches_from(args) catch {
    ClapError(_) as e => {
      if e.use_stderr() {
        print_err(e.message())
      } else {
        print_out(e.message())
      }
      return e.exit_code()
    }
  }
  match matches.subcommand() {
    Some(("scan", matches)) => scan(matches)
    Some(("test", matches)) => test_rules(matches)
    _ => exit_error
  }
}

///|
fn is_rule_file(name : String) -> Bool {
  name.has_suffix(".yaml") || name.has_suffix(".yml")
}

///|
/// The language of a file, by its extension.
fn language_of(path : String) -> @lint.Language? {
  for language in languages {
    if language.grammar_for_path(path) is Some(_) {
      return Some(language)
    }
  }
  None
}

///|
/// Read and parse a file.
fn parse_file(
  language : @lint.Language,
  path : String,
  bytes : Bytes,
) -> @lint.SyntaxTree? {
  guard language.grammar_for_path(path) is Some(grammar) else { return None }
  @lint.SyntaxTree::parse(language, grammar, bytes)
}
