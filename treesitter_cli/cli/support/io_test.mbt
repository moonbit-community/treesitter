///|
test "io errors" {
  let broken_pipe = @os_error.from_errno(32, context="write")
  inspect(
    @support.io_error_message(broken_pipe),
    content="Broken pipe (os error 32)",
  )
  inspect(
    @support.io_error_debug(broken_pipe),
    content=(
      #|Os { code: 32, kind: BrokenPipe, message: "Broken pipe" }
    ),
  )
  inspect(@support.is_broken_pipe(broken_pipe), content="true")
  let custom = @support.Custom(kind="NotFound", error="No \"valid\"\nbrowsers")
  inspect(@support.io_error_message(custom), content="No \"valid\"\nbrowsers")
  inspect(
    @support.io_error_debug(custom),
    content=(
      #|Custom { kind: NotFound, error: "No \"valid\"\nbrowsers" }
    ),
  )
  inspect(@support.is_broken_pipe(custom), content="false")
}

///|
async test "fs::read of special files" {
  inspect(@support.read_file("/dev/null").length(), content="0")
  inspect(@support.read_to_string("/dev/null"), content="")
  try @support.read_file("/") catch {
    e =>
      inspect(
        @support.io_error_message(e),
        content="Is a directory (os error 21)",
      )
  } noraise {
    _ => fail("expected to fail")
  }
  try @support.read_file("/nonexistent/x") catch {
    e =>
      inspect(
        @support.io_error_message(e),
        content="No such file or directory (os error 2)",
      )
  } noraise {
    _ => fail("expected to fail")
  }
}

///|
async test "fs::read of regular files" {
  let dir = @fs.tmpdir(prefix="treesitter-support-")
  defer (@fs.remove(dir, recursive=true) catch { _ => () })
  let path = dir + "/file"
  @fs.write_binary(path, b"\xEF\xBB\xBFtext\n")
  inspect(@support.read_file(path).length(), content="8")
  inspect(@support.read_to_string(path), content="\u{FEFF}text\n")
  @fs.write_binary(path, b"a\xFF", create_mode=OpenExisting)
  try @support.read_to_string(path) catch {
    e =>
      inspect(
        @support.io_error_message(e),
        content="stream did not contain valid UTF-8",
      )
  } noraise {
    _ => fail("expected to fail")
  }
}

///|
/// On native only: `moonrun` can only read through `@fs`, which on macOS may
/// miss the end of a FIFO and wait forever (see `read_special`).
#cfg(target="native")
async test "fs::read of a FIFO" {
  let dir = @fs.tmpdir(prefix="treesitter-support-")
  defer (@fs.remove(dir, recursive=true) catch { _ => () })
  let (status, _, _) = @support.command_output(
    "sh",
    ["-c", "mkfifo fifo; (exec >&- 2>&-; echo text > fifo) &"],
    cwd=dir,
    null_stderr=true,
  )
  assert_eq(status, 0)
  inspect(@support.read_to_string(dir + "/fifo"), content="text\n")
}

///|
test "home directory" {
  inspect(@support.home_dir() is Some(_), content="true")
}

///|
test "temporary directory" {
  let set = @env.get_env_var("TMPDIR")
  @env.set_env_var("TMPDIR", "")
  let empty = @support.temp_dir()
  @env.unset_env_var("TMPDIR")
  let unset = @support.temp_dir()
  if set is Some(dir) {
    @env.set_env_var("TMPDIR", dir)
    assert_eq(@support.temp_dir(), dir)
  }
  inspect(empty, content="")
  assert_true(@support.is_absolute(unset))
}
