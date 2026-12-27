// Child processes, with the exit statuses of `@process`: that of the process,
// or the negated number of the signal that ended it (`ExitStatus::code()` is
// `None` then).

///|
/// Whether each argument of the process (`std::env::args_os()`, including
/// the program name) is not valid UTF-8. `@env.args()` decodes such an
/// argument lossily.
pub fn os_args_invalid_utf8() -> Array[Bool] {
  [
    for arg in os_args() => utf8_error(arg) is Some(_)
  ]
}

///|
/// `Command::output()`: run `program` with its standard input `/dev/null`
/// (`output`'s default `Stdio::null()`) and its standard output and error
/// collected (standard error goes to `/dev/null` instead when `null_stderr`).
/// Returns the exit status, standard output and standard error. Fails when the
/// process cannot be started.
pub async fn command_output(
  program : String,
  args : Array[String],
  cwd? : StringView,
  null_stderr~ : Bool = false,
) -> (Int32, Bytes, Bytes) {
  let result = @process.run(
    program,
    args,
    cwd?,
    stdin=Empty,
    stdout=Collect,
    stderr=if null_stderr { Discard } else { Collect },
  )
  let stderr = if null_stderr { b"" } else { result.stderr_binary() }
  (result.exit_code, result.stdout_binary(), stderr)
}
