///|
/// A position in a file, both numbers counted from 1. Columns count Unicode
/// code points.
#derive(Eq, Debug)
pub(all) struct Position {
  line : Int32
  column : Int32
}

///|
/// The bytes of a file, with the offsets of its lines.
pub struct Source {
  bytes : Bytes
  priv line_starts : Array[Int32]
  /// The number of characters that start before every `column_step`th byte, so
  /// that finding a column does not take longer on a long line.
  priv characters : Array[Int32]
}

///|
let column_step = 1024

///|
pub fn Source::Source(bytes : Bytes) -> Source {
  let line_starts = [0]
  let characters = []
  let mut count = 0
  for i in 0..<bytes.length() {
    if i % column_step == 0 {
      characters.push(count)
    }
    if starts_character(bytes[i]) {
      count += 1
    }
    if bytes[i] == b'\n' {
      line_starts.push(i + 1)
    }
  }
  if bytes.length() % column_step == 0 {
    characters.push(count)
  }
  { bytes, line_starts, characters, }
}

///|
/// Every byte but the continuation bytes of UTF-8 starts a character.
fn starts_character(byte : Byte) -> Bool {
  (byte.to_int() & 0xC0) != 0x80
}

///|
/// The number of characters that start before a byte offset.
fn Source::characters_before(self : Source, offset : Int32) -> Int32 {
  let step = offset / column_step
  let mut count = self.characters[step]
  for i in (step * column_step)..<offset {
    if starts_character(self.bytes[i]) {
      count += 1
    }
  }
  count
}

///|
/// The text between two byte offsets. Invalid UTF-8 is replaced.
pub fn Source::text(self : Source, start : Int32, end : Int32) -> String {
  @utf8.decode_lossy(self.bytes[start:end])
}

///|
/// The text between two byte offsets, cut after `max_bytes` bytes or so. `...`
/// takes the place of what is left out.
pub fn Source::excerpt(
  self : Source,
  start : Int32,
  end : Int32,
  max_bytes~ : Int32,
) -> String {
  if end - start <= max_bytes {
    return self.text(start, end)
  }
  let mut cut = start + max_bytes
  while cut > start && !starts_character(self.bytes[cut]) {
    cut -= 1
  }
  self.text(start, cut) + "..."
}

///|
/// The index (from 0) of the line containing a byte offset.
fn Source::line_index(self : Source, offset : Int32) -> Int32 {
  let mut low = 0
  let mut high = self.line_starts.length()
  while high - low > 1 {
    let middle = (low + high) / 2
    if self.line_starts[middle] <= offset {
      low = middle
    } else {
      high = middle
    }
  }
  low
}

///|
/// The position of a byte offset.
pub fn Source::position(self : Source, offset : Int32) -> Position {
  let offset = offset.clamp(min=0, max=self.bytes.length())
  let line = self.line_index(offset)
  let column = self.characters_before(offset) -
    self.characters_before(self.line_starts[line]) +
    1
  { line: line + 1, column, }
}

///|
/// The text of a line (counted from 1) without its terminator; empty when
/// there is no such line.
pub fn Source::line(self : Source, line : Int32) -> String {
  let (start, end) = self.line_range(line)
  self.text(start, end)
}

///|
/// The byte offsets of a line (counted from 1) without its terminator.
pub fn Source::line_range(self : Source, line : Int32) -> (Int32, Int32) {
  if line < 1 || line > self.line_starts.length() {
    return (0, 0)
  }
  let start = self.line_starts[line - 1]
  let mut end = if line < self.line_starts.length() {
    self.line_starts[line] - 1
  } else {
    self.bytes.length()
  }
  if end > start && self.bytes[end - 1] == b'\r' {
    end -= 1
  }
  (start, end)
}

///|
/// The length without the white space at the end.
fn Source::trimmed_length(self : Source) -> Int32 {
  match trimmed_range(self.bytes, 0, self.bytes.length()) {
    Some((_, end)) => end
    None => 0
  }
}

///|
/// The number of lines.
pub fn Source::line_count(self : Source) -> Int32 {
  self.line_starts.length()
}
