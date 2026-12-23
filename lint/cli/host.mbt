// The terminal and the files, on every target of the async library: native and
// WebAssembly (`moonrun`).

///|
/// Text on its way to standard output and standard error.
priv struct Printer {
  out : StringBuilder
  err : StringBuilder
  /// Keep what goes to standard output for a file.
  mut to_file : Bool
}

///|
let printer : Printer = {
  out: StringBuilder(),
  err: StringBuilder(),
  to_file: false,
}

///|
/// Print to standard output, at the next `flush`.
fn print_out(text : String) -> Unit {
  printer.out.write_string(text)
}

///|
/// Print to standard error, at the next `flush`.
fn print_err(text : String) -> Unit {
  printer.err.write_string(text)
}

///|
/// Write out what was printed. Errors are ignored: there is nobody to tell
/// when, for example, the reader of a pipe is gone.
async fn flush() -> Unit {
  if !printer.err.is_empty() {
    let text = printer.err.to_string()
    printer.err.reset()
    @stdio.stderr.text.write(text) catch {
      _ => ()
    }
  }
  if !printer.out.is_empty() && !printer.to_file {
    let text = printer.out.to_string()
    printer.out.reset()
    @stdio.stdout.text.write(text) catch {
      _ => ()
    }
  }
}

///|
/// Write what was printed since `to_file` was set to a file.
async fn write_output(path : String) -> Unit {
  let text = printer.out.to_string()
  printer.out.reset()
  printer.to_file = false
  @fs.write_text(path, text, create_mode=CreateOrTruncate)
}

///|
async fn read_file(path : String) -> Bytes {
  @fs.read_binary(path)
}

///|
/// The file is not UTF-8 text.
priv suberror NotText {
  NotText
}

///|
priv suberror NotRegular {
  NotRegular
}

///|
async fn read_text(path : String) -> String {
  let bytes = read_file(path)
  @utf8.decode(bytes) catch {
    _ => raise NotText
  }
}

///|
fn json_text(value : Json) -> String {
  value.stringify(indent=2) + "\n"
}

///|
/// What went wrong with a file, without its path, which is printed next to it.
fn error_message(error : Error) -> String {
  match error {
    @io.ReaderError::TransportError(error, ..)
    | @io.WriterError::TransportError(error, ..) => error_message(error)
    @os_error.OsError(_, raw_code~, ..) => {
      // An `OsError` is shown as "<context>: <strerror>".
      let shown = @os_error.from_errno(raw_code, context="").to_string()
      shown.strip_prefix(": ").unwrap_or(shown).to_owned()
    }
    NotText => "the file is not valid UTF-8"
    NotRegular => "not a regular file"
    _ => "\{error}"
  }
}
