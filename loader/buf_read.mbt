// Rust std `BufRead::lines` over `BufReader::new(File::open(path)?)`, as the
// loader uses it to read the first lines of a file: only the bytes up to the
// requested line are interpreted, and each line must be valid UTF-8.

///|
/// The `io::Error` of `BufRead::read_line` for a line that is not UTF-8
/// (`ErrorKind::InvalidData`).
priv suberror StreamNotUtf8

///|
/// Rust's `Display` of the `io::Error` raised while reading lines.
fn line_error_message(e : Error) -> String {
  match e {
    StreamNotUtf8 => "stream did not contain valid UTF-8"
    e => @support.io_error_message(e)
  }
}

///|
/// `BufReader<File>` with the iterator state of `Lines`.
priv struct LineReader {
  file : @fs.File
  /// Bytes read from the file but not consumed yet.
  buf : Array[Byte]
  mut eof : Bool
}

///|
/// `fs::File::open(path)` wrapped in a `BufReader`.
async fn LineReader::open(path : String) -> LineReader {
  { file: @fs.open(path, mode=ReadOnly), buf: [], eof: false, }
}

///|
fn LineReader::close(self : LineReader) -> Unit {
  self.file.close()
}

///|
/// `Lines::next`: the next line without its `\n` or `\r\n` terminator,
/// `None` at the end of the file. Raises the read error, or `StreamNotUtf8`
/// if the line is not valid UTF-8 (its bytes are consumed, as `read_line`
/// does).
async fn LineReader::next_line(self : LineReader) -> String? {
  let chunk = FixedArray::make(8192, b'\x00')
  // `read_until(b'\n')`
  let mut end = None
  let mut scanned = 0
  for ;; {
    if self.buf[scanned:].search(b'\n') is Some(i) {
      end = Some(scanned + i + 1)
      break
    }
    if self.eof {
      break
    }
    scanned = self.buf.length()
    let n = self.file.read_into(chunk.mut_view())
    if n == 0 {
      self.eof = true
    } else {
      self.buf.append(chunk[:n])
    }
  }
  let end = end.unwrap_or(self.buf.length())
  if end == 0 {
    return None
  }
  let line = Bytes::from_array(self.buf.drain(0, end))
  guard @support.utf8_strict(line) is Some(text) else { raise StreamNotUtf8 }
  // `Lines` strips the `\n` and a `\r` before it.
  let text = if text.strip_suffix("\n") is Some(s) {
    s.strip_suffix("\r").unwrap_or(s).to_owned()
  } else {
    text
  }
  Some(text)
}
