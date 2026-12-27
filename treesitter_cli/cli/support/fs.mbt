// `std::fs::read`, `std::fs::read_to_string` and `std::env::current_dir`.

///|
/// `std::fs::read`.
pub async fn read_file(path : String) -> Bytes {
  // `CString::new` of the path in `File::open`.
  if path.contains_char('\u{0}') {
    raise Custom(
      kind="InvalidInput",
      error="file name contained an unexpected NUL byte",
    )
  }
  try {
    if @fs.kind(path) is Regular {
      @fs.read_binary(path)
    } else {
      read_special(path)
    }
  } catch {
    e => raise io_error_cause(e)
  }
}

///|
/// `std::fs::read_to_string`.
pub async fn read_to_string(path : String) -> String {
  let contents = read_file(path)
  match from_utf8(contents) {
    Some(s) => s
    None =>
      raise Custom(
        kind="InvalidData",
        error="stream did not contain valid UTF-8",
      )
  }
}

///|
/// A string as a NUL-terminated UTF-8 C string.
#cfg(target="native")
fn c_string(s : String) -> Bytes {
  @utf8.encode(s + "\u{0}")
}

///|
/// `std::env::current_dir()` (fails when the current directory was removed,
/// for example).
pub fn current_dir() -> String raise {
  if @env.current_dir() is Some(dir) {
    return dir
  }
  // On native this is the error of `getcwd`; `moonrun` does not tell it.
  @os_error.check_errno("getcwd")
  raise @os_error.from_errno(2, context="getcwd")
}

///|
/// `std::env::current_dir().unwrap()` at `location`.
pub fn current_dir_or_panic(location : String) -> String {
  current_dir() catch {
    e =>
      rust_panic(
        "called `Result::unwrap()` on an `Err` value: \{io_error_debug(e)}",
        location,
      )
  }
}
