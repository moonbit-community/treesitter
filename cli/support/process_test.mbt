///|
async test "command_output: null stdin, collected output, signals" {
  let (status, stdout, stderr) = @support.command_output("sh", [
    "-c", "test -c /dev/stdin && echo null-stdin; echo err >&2; exit 3",
  ])
  debug_inspect(
    (status, @support.utf8_lossy(stdout), @support.utf8_lossy(stderr)),
    content=(
      #|(3, "null-stdin\n", "err\n")
    ),
  )
  let (status, _, _) = @support.command_output("sh", ["-c", "kill -TERM $$"])
  inspect(status, content="-15")
  let (status, _, stderr) = @support.command_output(
    "sh",
    ["-c", "echo err >&2"],
    null_stderr=true,
  )
  debug_inspect(
    (status, stderr),
    content=(
      #|(0, <Bytes: []>)
    ),
  )
  try @support.command_output("/nonexistent/program", []) catch {
    e =>
      inspect(
        @support.io_error_message(e),
        content="No such file or directory (os error 2)",
      )
  } noraise {
    _ => fail("expected to fail")
  }
  let (_, stdout, _) = @support.command_output("sh", ["-c", "pwd"], cwd="/")
  inspect(@support.utf8_lossy(stdout), content="/\n")
}

///|
async test "processes: inherited streams, extra environment" {
  inspect(@process.run("sh", ["-c", "exit 4"]).exit_code, content="4")
  inspect(@process.run("sh", ["-c", "kill -KILL $$"]).exit_code, content="-9")
  let result = @process.run(
    "sh",
    ["-c", "test \"$TS_SPAWN_TEST\" = 1 && test -c /dev/stdin"],
    extra_env={ "TS_SPAWN_TEST": "1" },
    stdin=Empty,
    stdout=Discard,
  )
  inspect(result.exit_code, content="0")
}
