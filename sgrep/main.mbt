///|
/// `sgrep`: the command line of `treesitter-lint` as a package of its own, so
/// that `moonx moonbit-community/sgrep` runs it.
async fn main {
  @cli.run(@env.args())
}
