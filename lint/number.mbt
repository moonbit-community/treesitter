// Numbers, which are the same code when they have the same value.

///|
/// Integers in decimal, keeping the suffix that gives their type: `0x10` and
/// `1_6` are `16`, but `16L` is not. Floats only lose their underscores.
pub fn canonical_number(text : String) -> String {
  let text = text.replace_all(old="_", new="")
  let (radix, digits) = match text {
    ['0', 'x' | 'X', .. rest] => (16, rest)
    ['0', 'o' | 'O', .. rest] => (8, rest)
    ['0', 'b' | 'B', .. rest] => (2, rest)
    ['0', 'u', .. rest] => (10, rest)
    rest => (10, rest)
  }
  let integer = digits.iter().take_while(c => c.is_ascii_hexdigit()).count()
  if (radix == 10 && digits.contains_any(chars=".eE")) || integer > 1000 {
    // Converting takes quadratic time; nobody writes such numbers twice.
    return text
  }
  let mut value = 0N
  let mut count = 0
  for c in digits {
    let digit = match c {
      '0'..<='9' => c.to_int() - '0'.to_int()
      'a'..<='f' => c.to_int() - 'a'.to_int() + 10
      'A'..<='F' => c.to_int() - 'A'.to_int() + 10
      _ => 99
    }
    if digit >= radix {
      break
    }
    value = value * @bigint.BigInt::from_int(radix) +
      @bigint.BigInt::from_int(digit)
    count += 1
  }
  let rest = digits.clamped_view(start=count)
  // `1.5`, `1e3` and `0x1p3` are not integers.
  if count == 0 || rest is ['.' | 'e' | 'E' | 'p' | 'P', ..] {
    text
  } else {
    // The case of a suffix matters: `1l` and `1L`.
    value.to_string() + rest.to_owned()
  }
}
