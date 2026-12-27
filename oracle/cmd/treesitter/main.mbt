// Oracle driver for `tools/oracle/diff_cli.sh`: runs the CLI with all ported
// upstream fixture & test-grammar scanners pre-registered.

///|
async fn main {
  let args = @env.args()
  if args.get(0) is Some(argv0) && is_default_executable_name(argv0) {
    args[0] = "tree-sitter"
  }
  @cli.cli_main(args, scanners=@scanners.scanner_for)
}

///|
/// Whether the file name of `path` is the name moon gives this executable.
fn is_default_executable_name(path : String) -> Bool {
  path.rev_after("/").unwrap_or(path[:]) is ("treesitter" | "treesitter.exe")
}
