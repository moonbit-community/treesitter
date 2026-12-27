// The <ctype.h>/<wctype.h> classification functions that the C external
// scanners call, as they behave in the default "C" locale (the reference
// programs never call setlocale).
//
// Verified with a C program on macOS arm64: in the "C" locale libc's
// iswspace/iswalpha/iswalnum/iswdigit/iswlower/iswupper return 0 for every
// code point >= 128, and iswspace is true only for 9-13 and 32. Negative
// arguments (e.g. a decode error, -1, which is WEOF) are false as well.
// glibc's "C" locale behaves the same.

///|
pub fn iswspace(c : Int32) -> Bool {
  c == ' ' || (c >= '\t' && c <= '\r')
}

///|
/// `iswblank` in the "C" locale: only the space and the tab.
pub fn iswblank(c : Int32) -> Bool {
  c == ' ' || c == '\t'
}

///|
pub fn iswdigit(c : Int32) -> Bool {
  c >= '0' && c <= '9'
}

///|
pub fn isdigit(c : Int32) -> Bool {
  iswdigit(c)
}

///|
pub fn iswlower(c : Int32) -> Bool {
  c >= 'a' && c <= 'z'
}

///|
pub fn iswupper(c : Int32) -> Bool {
  c >= 'A' && c <= 'Z'
}

///|
pub fn iswalpha(c : Int32) -> Bool {
  iswlower(c) || iswupper(c)
}

///|
pub fn iswalnum(c : Int32) -> Bool {
  iswalpha(c) || iswdigit(c)
}

///|
/// C `(char)c` on Darwin arm64: `char` is signed, so the result is the low
/// byte sign-extended to an `int`.
pub fn to_c_char(c : Int32) -> Int32 {
  ((c & 0xFF) ^ 0x80) - 0x80
}

///|
/// `TREE_SITTER_SERIALIZATION_BUFFER_SIZE`.
pub const SERIALIZATION_BUFFER_SIZE : Int32 = 1024

///|
/// A failed C `assert(expression)` as the pinned platform's libc reports it
/// (macOS `__assert_rtn`): the diagnostic on stderr, then `abort()` (a panic
/// here).
pub fn[T] c_assert_fail(
  expression : String,
  function : String,
  line : Int32,
) -> T {
  eprintln(
    "Assertion failed: (\{expression}), function \{function}, file scanner.c, line \{line}.",
  )
  panic()
}

///|
pub fn iswxdigit(c : Int32) -> Bool {
  iswdigit(c) || (c >= 'a' && c <= 'f') || (c >= 'A' && c <= 'F')
}

///|
/// `towupper` in the "C" locale maps only 'a'-'z'; every other value,
/// including WEOF, maps to itself.
pub fn towupper(c : Int32) -> Int32 {
  if iswlower(c) {
    c - 'a' + 'A'
  } else {
    c
  }
}

///|
/// `towlower` in the "C" locale maps only 'A'-'Z', like `towupper`.
pub fn towlower(c : Int32) -> Int32 {
  if iswupper(c) {
    c - 'A' + 'a'
  } else {
    c
  }
}
