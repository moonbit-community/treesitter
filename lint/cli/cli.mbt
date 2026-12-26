// The command line of the linter.

///|
/// The languages the linter knows.
let languages : Array[@lint.Language] = [
  @ocaml.ocaml, @moonbit.moonbit, @javascript.javascript, @typescript.typescript,
  @python.python, @go.go, @rust.rust, @java.java, @c.c, @cpp.cpp, @csharp.csharp,
  @ruby.ruby, @php.php, @scala.scala, @haskell.haskell, @julia.julia, @lua.lua, @zig.zig,
  @bash.bash, @verilog.verilog, @html.html, @css.css, @lint_json.json, @yaml.yaml,
  @toml.toml, @make.make, @markdown.markdown, @embedded_template.embedded_template,
]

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
fn command() -> @argparse.Command {
  let json = @argparse.FlagArg("json", about="Print the results as JSON")
  Command(
    "treesitter-lint",
    version~,
    about="Find code by its syntax, with Semgrep rules",
    subcommand_required=true,
    subcommands=[
      Command(
        "scan",
        about="Run rules on files",
        flags=[
          json,
          FlagArg(
            "no-git-ignore",
            about="Do not leave out what .gitignore files list",
          ),
          FlagArg("autofix", about="Apply the fixes of the rules to the files"),
          FlagArg("dryrun", about="With --autofix, do not write the files", requires=[
            "autofix",
          ]),
          FlagArg(
            "disable-nosem",
            about="Report findings suppressed by nosemgrep comments",
          ),
          FlagArg(
            "strict",
            about="Exit with status 2 when a file has syntax errors",
          ),
        ],
        options=[
          OptionArg(
            "config",
            short='c',
            action=Append,
            about="A rule file, or a directory of rule files",
          ),
          OptionArg(
            "pattern",
            short='e',
            about="Look for a pattern instead of using rule files",
            conflicts_with=["config"],
            requires=["lang"],
          ),
          OptionArg("lang", short='l', about="The language of --pattern", requires=[
            "pattern",
          ]),
          OptionArg(
            "output",
            short='o',
            about="Write the results to a file instead of standard output",
          ),
          OptionArg(
            "exclude",
            action=Append,
            about="Leave out the files and directories that match, such as `*_test.ml`",
          ),
          OptionArg(
            "max-target-bytes",
            about="Skip files larger than this (0 for no limit)",
            default_values=["1000000"],
          ),
          OptionArg(
            "max-steps",
            about="Abandon a rule on a file after this many steps",
            default_values=[@lint.default_max_steps.to_string()],
          ),
          OptionArg(
            "jobs",
            short='j',
            about="Check this many files at a time (by default as many as there are processors, and fewer when there is little to do)",
          ),
        ],
        positionals=[paths("The files and directories to check")],
      ),
      Command(
        "test",
        about="Check rules against annotated files: those next to a rule file with the same name, where comments such as `ruleid: some-rule` and `ok: some-rule` say what a rule has to report on the next line",
        flags=[json],
        positionals=[paths("The rule files and directories to test")],
      ),
    ],
  )
}

///|
fn paths(about : String) -> @argparse.PositionArg {
  PositionArg(
    "paths",
    about~,
    default_values=["."],
    num_args=ValueRange(lower=0),
  )
}

///|
/// Run the command line `args` (with the program name) and exit.
pub async fn run(args : Array[String]) -> Unit {
  @parallel.serve([check_files])
  let code = run_command(args)
  flush()
  @env.exit(code)
}

///|
async fn run_command(args : Array[String]) -> Int32 {
  let command = command()
  // The first argument is the name of the program.
  guard args is [_, .. argv] && argv is [_, ..] else {
    print_err("\{command.render_help()}\n")
    return exit_error
  }
  match command.parse_outcome(argv~) {
    Parsed({ subcommand: Some(("scan", matches)), .. }) => scan(matches)
    Parsed({ subcommand: Some(("test", matches)), .. }) => test_rules(matches)
    // There is always a subcommand: it is required.
    Parsed(_) => exit_error
    Help(text) => {
      print_out("\{text}\n")
      exit_ok
    }
    Version(text) => {
      print_out("treesitter-lint \{text}\n")
      exit_ok
    }
    Failed(error) => {
      print_err("\{error}\n")
      exit_error
    }
  }
}

///|
fn has_flag(matches : @argparse.Matches, name : String) -> Bool {
  matches.flags.get(name).unwrap_or(false)
}

///|
/// The values of an option, or its default ones.
fn values(matches : @argparse.Matches, name : String) -> Array[String] {
  matches.values.get(name).unwrap_or([])
}

///|
/// The value of an option that can be given once.
fn value(matches : @argparse.Matches, name : String) -> String? {
  values(matches, name).get(0)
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
