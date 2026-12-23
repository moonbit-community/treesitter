// zmij 1.0.23 `Buffer::format` for `f64` (the float formatting of
// serde_json 1.0.154's serializer and error messages): the shortest
// correctly rounded decimal digits, written in fixed notation when the
// decimal exponent is in -5..=15 and as `d.ddde±x` otherwise. The digits
// come from core's Ryu (`Double::to_string`), which picks the same shortest
// representation.

///|
/// The shortest round-trip digits of a positive finite double and the
/// decimal exponent of the first digit.
fn shortest_digits(f : Double) -> (StringView, Int32) {
  let s = f.to_string()
  let (mantissa, exp) = match s.split_once("e") {
    Some((mantissa, exp_str)) => {
      let mut j = 0
      let negative = exp_str[0] == '-'
      if exp_str[0] == '-' || exp_str[0] == '+' {
        j += 1
      }
      let mut e = 0
      while j < exp_str.length() {
        e = e * 10 + (exp_str[j].to_int() - '0')
        j += 1
      }
      (mantissa, if negative { -e } else { e })
    }
    None => (s[:], 0)
  }
  let int_len = mantissa.find(".").unwrap_or(mantissa.length())
  let all = mantissa.replace(old=".", new="")
  let mut lz = 0
  while lz < all.length() && all[lz] == '0' {
    lz += 1
  }
  let mut end = all.length()
  while end > lz + 1 && all[end - 1] == '0' {
    end -= 1
  }
  (all[lz:end], int_len - 1 - lz + exp)
}

///|
/// `zmij::Buffer::format` of an `f64`.
pub fn zmij_format(f : Double) -> String {
  if f.is_nan() {
    return "NaN"
  }
  if f.is_inf() {
    return if f > 0.0 { "inf" } else { "-inf" }
  }
  let negative = f.reinterpret_as_uint64() >> 63 == 1UL
  let sign = if negative { "-" } else { "" }
  if f == 0.0 {
    return sign + "0.0"
  }
  let (digits, dec_exp) = shortest_digits(f.abs())
  let length = digits.length()
  let sb = StringBuilder()
  sb.write_string(sign)
  if dec_exp >= -5 && dec_exp <= 15 {
    if length - 1 <= dec_exp {
      // 1234e7 -> 12340000000.0
      sb.write_view(digits)
      sb.write_string("0".repeat(dec_exp - (length - 1)))
      sb.write_string(".0")
    } else if 0 <= dec_exp {
      // 1234e-2 -> 12.34
      sb.write_view(digits[:dec_exp + 1])
      sb.write_char('.')
      sb.write_view(digits[dec_exp + 1:])
    } else {
      // 1234e-6 -> 0.001234
      sb.write_string("0.")
      sb.write_string("0".repeat(-dec_exp - 1))
      sb.write_view(digits)
    }
  } else {
    // 1234e30 -> 1.234e33
    sb.write_view(digits[:1])
    if length > 1 {
      sb.write_char('.')
      sb.write_view(digits[1:])
    }
    sb.write_char('e')
    sb.write_char(if dec_exp >= 0 { '+' } else { '-' })
    sb.write_string(dec_exp.abs().to_string())
  }
  sb.to_string()
}
