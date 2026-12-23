// What the CLI needs from the operating system and MoonBit's libraries do not
// offer: C functions (stub.c and the C library) on native, with fallbacks on
// WebAssembly, where only tests run this code. Everything else goes through
// `moonbitlang/core/env` and `moonbitlang/core/async`.

///|
/// Write `data[offset:offset + len]` to the blocking descriptor `fd`: 0, the
/// `errno` of the failing write or -1 when a write wrote nothing.
///
/// `@stdio` only writes from async functions. `print!` and panics do not, nor
/// do the parser's callbacks.
#cfg(target="native")
#borrow(data)
extern "C" fn write_fd(
  fd : Int32,
  data : Bytes,
  offset : Int32,
  len : Int32,
) -> Int32 = "ts_cli_write"

///|
#cfg(target="wasm")
let unwritten : Map[Int32, @buffer.Buffer] = Map([])

///|
/// Standard output and standard error by lines, which is how `println` and
/// `eprintln` write them: the end of the output is lost when it is no line.
#cfg(target="wasm")
fn write_fd(fd : Int32, data : Bytes, offset : Int32, len : Int32) -> Int32 {
  let buffer = unwritten.get_or_init(fd, () => Buffer())
  buffer.write_bytesview(data[offset:offset + len])
  let written = buffer.to_bytes()
  if written.rev_find(b"\n") is Some(end) {
    let lines = utf8_lossy(written[:end])
    if fd == 2 {
      eprintln(lines)
    } else {
      println(lines)
    }
    buffer.reset()
    buffer.write_bytesview(written[end + 1:])
  }
  0
}

///|
/// Open `path` (NUL-terminated) to read it: a blocking descriptor or the
/// negated `errno`.
#cfg(target="native")
#borrow(path)
extern "C" fn open_fd(path : Bytes) -> Int32 = "ts_cli_open"

///|
/// Read into `buffer`: the number of bytes or the negated `errno`.
#cfg(target="native")
#borrow(buffer)
extern "C" fn read_fd(
  fd : Int32,
  buffer : FixedArray[Byte],
  len : Int32,
) -> Int32 = "ts_cli_read"

///|
/// The contents of a file that is not a regular one, such as a FIFO.
///
/// `@fs` waits for the next event of such a file, and macOS sometimes gives
/// none for the end of a FIFO: when the writer closes it right after a read,
/// `@fs.read_binary` never returns. It also makes the terminal behind
/// `/dev/stdin` non-blocking, which the shell notices afterwards.
#cfg(target="native")
fn read_special(path : String) -> Bytes raise {
  let fd = open_fd(c_string(path))
  if fd < 0 {
    raise @os_error.from_errno(-fd, context="open")
  }
  defer ignore(close_fd(fd))
  let contents = Buffer()
  let chunk = FixedArray::make(8192, b'\x00')
  while true {
    match read_fd(fd, chunk, chunk.length()) {
      0 => break
      _..<0 as error => raise @os_error.from_errno(-error, context="read")
      n => contents.write_iter(chunk[:n].iter())
    }
  }
  contents.to_bytes()
}

///|
/// `moonrun` offers no other way to read.
#cfg(target="wasm")
async fn read_special(path : String) -> Bytes {
  @fs.read_binary(path)
}

///|
/// Whether `fd` is a terminal. (`@tty` opens the controlling terminal, and
/// the kind of a file does not tell a terminal from another device.)
#cfg(target="native")
extern "C" fn isatty(fd : Int32) -> Int32 = "isatty"

///|
#cfg(target="wasm")
fn isatty(_fd : Int32) -> Int32 {
  0
}

///|
/// `std::process::id()`. (The async library does not export its own.)
#cfg(target="native")
pub extern "C" fn process_id() -> Int32 = "getpid"

///|
#cfg(target="wasm")
let random_id : Int32 = match @env.rand(4) {
  Some([i32le(id)]) => id & 0x7fffffff
  _ => 1
}

///|
/// A number that stands for this process in the names of temporary files.
#cfg(target="wasm")
pub fn process_id() -> Int32 {
  random_id
}

///|
/// The OS id of this thread, which Rust's panic messages show.
#cfg(target="native")
extern "C" fn thread_id() -> UInt64 = "ts_cli_thread_id"

///|
#cfg(target="wasm")
fn thread_id() -> UInt64 {
  1
}

///|
/// The home directory in the account database, after a byte that is 1 when
/// there is one. (`@env` only knows the environment variables.)
#cfg(target="native")
extern "C" fn passwd_home() -> Bytes = "ts_cli_passwd_home"

///|
#cfg(target="wasm")
fn passwd_home() -> Bytes {
  b"\x00"
}

///|
/// The per-user temporary directory of macOS, or `/tmp`. (`@fs.tmpdir` makes
/// a new directory, in `/tmp` when `TMPDIR` is not set.)
#cfg(target="native")
extern "C" fn default_temp_dir() -> Bytes = "ts_cli_default_temp_dir"

///|
#cfg(target="wasm")
fn default_temp_dir() -> Bytes {
  b"/tmp"
}

///|
/// Whether `path` (NUL-terminated) is a regular file that somebody may
/// execute. (`@fs.can_execute` is about the current user, and `@fs` does not
/// give the mode of a file.)
#cfg(target="native")
#borrow(path)
extern "C" fn has_execute_bit(path : Bytes) -> Int32 = "ts_cli_is_executable_file"

///|
#cfg(target="wasm")
fn has_execute_bit(_path : Bytes) -> Int32 {
  0
}

///|
/// The arguments of the process before they are decoded. (`@env.args`
/// decodes them lossily.)
#cfg(all(target="native", not(platform="windows")))
extern "C" fn os_args() -> FixedArray[Bytes] = "moonbit_rt_get_cli_args"

///|
/// Windows arguments are UTF-16 and decoded as such, and `moonrun` has decoded
/// the arguments already.
#cfg(any(target="wasm", platform="windows"))
fn os_args() -> FixedArray[Bytes] {
  FixedArray::from_iter(@env.args().iter().map(utf8))
}

///|
/// Start `dot -Tsvg` with its output going to the file `out`: its pid or the
/// negated `errno`, and the write end of its standard input, a blocking
/// descriptor for `write_fd`. (`@process` only gives a pipe that is written to
/// from async functions. The parser calls back with the graphs while it runs,
/// and a graph has to reach `dot` even when the parser never returns.)
#cfg(target="native")
#borrow(out, stdin)
extern "C" fn spawn_dot(out : @types.Fd, stdin : Ref[Int32]) -> Int32 = "ts_cli_spawn_dot"

///|
/// There is no way to write to a pipe while the parser runs: `ENOSYS`.
#cfg(target="wasm")
fn spawn_dot(_out : @types.Fd, _stdin : Ref[Int32]) -> Int32 {
  if @async.platform is Linux {
    -38
  } else {
    -78
  }
}

///|
/// `write_fd` for an open file, at its position, which `@fs.File` does not
/// use.
#cfg(all(target="native", not(platform="windows")))
#borrow(fd, data)
extern "C" fn write_to_file(
  fd : @types.Fd,
  data : Bytes,
  offset : Int32,
  len : Int32,
) -> Int32 = "ts_cli_write"

///|
/// Nothing: `spawn_dot` fails next.
#cfg(any(target="wasm", platform="windows"))
fn write_to_file(
  _fd : @types.Fd,
  _data : Bytes,
  _offset : Int32,
  _len : Int32,
) -> Int32 {
  0
}

///|
#cfg(target="native")
extern "C" fn close_fd(fd : Int32) -> Int32 = "close"

///|
#cfg(target="wasm")
fn close_fd(_fd : Int32) -> Int32 {
  0
}

///|
/// Open `url` (NUL-terminated) through Launch Services; see stub.c for the
/// results. (No library opens a browser.)
#cfg(target="native")
#borrow(url)
extern "C" fn macos_open(url : Bytes) -> Int32 = "ts_cli_macos_open"

///|
/// The status of the last `macos_open` that failed.
#cfg(target="native")
extern "C" fn macos_open_status() -> Int32 = "ts_cli_macos_open_status"

///|
/// The description of that status.
#cfg(target="native")
extern "C" fn macos_open_message() -> Bytes = "ts_cli_macos_open_message"

///|
/// Launch Services is not available.
#cfg(target="wasm")
fn macos_open(_url : Bytes) -> Int32 {
  4
}

///|
#cfg(target="wasm")
fn macos_open_status() -> Int32 {
  0
}

///|
#cfg(target="wasm")
fn macos_open_message() -> Bytes {
  b""
}
