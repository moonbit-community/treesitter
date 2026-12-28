///|
/// A session with a `dot` that copies its input: the graphs reach it while the
/// session is open, after the header.
///
/// On native only: on WebAssembly nothing can write to a process while the
/// parser runs, and `LogSession` does not start one (see `spawn_dot`).
///
/// It is here rather than in `cli/support` because it changes `PATH`: the
/// async tests of a package run at the same time, and those of `cli/support`
/// start processes too.
#cfg(target="native")
async test "LogSession" {
  let dir = @fs.tmpdir(prefix="treesitter-log-")
  defer (@fs.remove(dir, recursive=true) catch { _ => () })
  @fs.write_text(dir + "/dot", "#!/bin/sh\necho \"$1\"\nexec cat\n")
  @fs.chmod(dir + "/dot", 0o755)
  let path = @env.get_env_var("PATH").unwrap_or("")
  defer @env.set_env_var("PATH", path)
  @env.set_env_var("PATH", dir + ":" + path)
  let log = dir + "/log.html"
  let parser = @treesitter.Parser(test_words_language())
  let session = @support.log_graphs(parser, log, false)
  session.close()
  session.close()
  let html =
    #|
    #|<!DOCTYPE html>
    #|
    #|<style>
    #|svg { width: 100%; }
    #|</style>
    #|
    #|-Tsvg
    #|
  assert_eq(@fs.read_text(log), html)
  // Two sessions on one file, as with `parse --dot --debug-graph`: each has
  // its own position in the file, and overwrites what the other one wrote.
  let first = @support.log_graphs(parser, log, false)
  let second = @support.log_graphs(parser, log, false)
  first.close()
  second.close()
  assert_eq(@fs.read_text(log), html)
  // The log is only opened when `dot` wrote something.
  @fs.write_text(
    dir + "/browser",
    "#!/bin/sh\nprintf %s \"$1\" > '\{dir}/new'\nmv '\{dir}/new' '\{dir}/opened'\n",
  )
  @fs.chmod(dir + "/browser", 0o755)
  let browser = @env.get_env_var("BROWSER")
  @env.set_env_var("BROWSER", dir + "/browser")
  @support.log_graphs(parser, log, true).close()
  match browser {
    Some(browser) => @env.set_env_var("BROWSER", browser)
    None => @env.unset_env_var("BROWSER")
  }
  let opened = dir + "/opened"
  for _ in 0..<500 {
    if @fs.exists(opened) {
      break
    }
    @async.sleep(10)
  }
  assert_eq(@fs.read_text(opened), log)
}
