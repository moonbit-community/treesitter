// Port of the `LogSession` part of tree-sitter crates/cli/src/util.rs
// (`print_tree_graph`, `log_graphs`, `LogSession` and its `Drop`). It lives
// here rather than in `cli` because the fuzzing and corpus-test harness
// (`cli/testing`, upstream's `fuzz` module) uses it too.

///|
let html_header : String = "\n<!DOCTYPE html>\n\n<style>\nsvg { width: 100%; }\n</style>\n\n"

///|
/// `LogSession`: a running `dot -Tsvg` whose standard input receives dot
/// graphs and whose output is appended to the HTML file at `path`. Call
/// `close` (upstream's `Drop`) on every path out of the session's scope.
pub struct LogSession {
  path : String
  priv mut dot_process : Int32?
  priv mut dot_process_stdin : Int32?
  open_log : Bool
}

///|
pub async fn print_tree_graph(
  tree : @treesitter.Tree,
  path : String,
  open_log : Bool,
) -> Unit {
  let session = LogSession::new(path, open_log)
  defer @async.protect_from_cancel(() => session.close())
  let graph = StringBuilder()
  tree.print_dot_graph(graph)
  session.write_graph(graph.to_string())
}

///|
pub async fn log_graphs(
  parser : @treesitter.Parser,
  path : String,
  open_log : Bool,
) -> LogSession {
  let session = LogSession::new(path, open_log)
  parser.print_dot_graphs(s => session.write_graph(s))
  session
}

///|
/// The `dot` command could not be started: the CLI adds the context
/// "Failed to run the `dot` command. Check that graphviz is installed.".
pub(all) suberror DotSpawnError {
  DotSpawnError(Error)
}

///|
async fn LogSession::new(path : String, open_log : Bool) -> LogSession {
  // `File::create(path)` and `write_all(HTML_HEADER)`: the file becomes
  // dot's standard output, after the header.
  let dot_file = @fs.open(
    path,
    mode=WriteOnly,
    create_mode=CreateOrTruncate,
    permission=0o666,
  )
  defer dot_file.close()
  // Not `dot_file.write`, which writes at explicit offsets and leaves the
  // file position before the header. Opening the file to append is no
  // solution either: `--dot --debug-graph` runs two sessions on one file,
  // which overwrite each other's output upstream.
  let header = utf8(html_header)
  let code = write_to_file(dot_file.fd(), header, 0, header.length())
  if code != 0 {
    raise write_error(code)
  }
  let dot_stdin = Ref(-1)
  let dot_process = spawn_dot(dot_file.fd(), dot_stdin)
  if dot_process < 0 {
    raise DotSpawnError(@os_error.from_errno(-dot_process, context="spawn"))
  }
  {
    path,
    dot_process: Some(dot_process),
    dot_process_stdin: Some(dot_stdin.val),
    open_log,
  }
}

///|
/// Write graph text to the `dot` process (ignoring errors, as the C library
/// does).
fn LogSession::write_graph(self : LogSession, graph : String) -> Unit {
  if self.dot_process_stdin is Some(stdin) {
    raw_write_all(stdin, utf8(graph)) catch {
      _ => ()
    }
  }
}

///|
/// `Drop for LogSession`: close the input of `dot`, wait for it and open
/// the log in a browser if requested. Does nothing when the session was
/// closed already.
pub async fn LogSession::close(self : LogSession) -> Unit {
  guard self.dot_process_stdin is Some(stdin) else { return }
  self.dot_process_stdin = None
  ignore(close_fd(stdin))
  guard self.dot_process is Some(pid) else { return }
  self.dot_process = None
  let status = @process.wait_pid(pid) catch {
    e =>
      rust_panic(
        "called `Result::unwrap()` on an `Err` value: \{io_error_debug(e)}",
        "crates/cli/src/util.rs:118:74",
      )
  }
  if status == 0 {
    if self.open_log {
      let len = file_len(self.path) catch {
        e =>
          rust_panic(
            "called `Result::unwrap()` on an `Err` value: \{io_error_debug(e)}",
            "crates/cli/src/util.rs:120:58",
          )
      }
      if len > utf8_len(html_header).to_int64() {
        match @open_in_browser.open(self.path) {
          Launched => ()
          Skipped(reason) => log_warn("Not opening \{self.path} \{reason}")
          Failed(error) => log_error("Failed to open \{self.path}: \{error}")
        }
      }
    }
  } else {
    // The output of `dot` goes to the log file and its error output is
    // inherited, so neither is captured.
    log_error("Dot failed:  ")
  }
}

///|
/// `fs::metadata(path).len()`.
async fn file_len(path : String) -> Int64 {
  let file = @fs.open(path, mode=ReadOnly)
  defer file.close()
  file.size()
}
