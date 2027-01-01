///|
fn fnv1a(text : String) -> UInt64 {
  let mut h : UInt64 = 0xcbf29ce484222325
  for unit in text.code_unit_iter() {
    h = (h ^ unit.to_uint64()) * 0x100000001b3UL
  }
  h
}

///|
/// Permutations of tie-heavy inputs, compared by FNV-1a hash with the output of
/// the same program compiled with Rust 1.97.1 (`v.sort_unstable_by_key`).
test "rust_sort_unstable_by_key matches Rust 1.97" {
  let mut state : UInt64 = 12345
  let buf = StringBuilder()
  let sizes = [
    ..Array::makei(200, i => i),
    255,
    256,
    300,
    500,
    1000,
    1500,
    3000,
    5000,
  ]
  for n in sizes {
    for modulus in [1U, 2, 3, 7, 50, 1000000] {
      let keys = Array::makei(n, _ => {
        state = state * 6364136223846793005UL + 1442695040888963407UL
        ((state >> 33).to_uint() % modulus).to_uint64().reinterpret_as_int64()
      })
      let v = Array::makei(n, i => i)
      rust_sort_unstable_by_key(v, i => -keys[i])
      buf.write_string(v.map(x => x.to_string()).join(" "))
      buf.write_char('\n')
    }
  }
  let text = buf.to_string()
  inspect(text.length(), content="693420")
  assert_eq(fnv1a(text), 0x7a6af8aebbf3c27bUL)
}

///|
/// The same for 32-byte elements, as upstream's `report_state_info` sorts
/// `(usize, BTreeSet<usize>)` with `sort_unstable_by_key`.
test "rust_sort_unstable_by_key_large matches Rust 1.97" {
  let mut state : UInt64 = 12345
  let buf = StringBuilder()
  let sizes = [
    ..Array::makei(200, i => i),
    255,
    256,
    300,
    500,
    1000,
    1500,
    3000,
  ]
  for n in sizes {
    for modulus in [1U, 2, 3, 7, 50] {
      let v = Array::makei(n, i => {
        state = state * 6364136223846793005UL + 1442695040888963407UL
        (i, ((state >> 33).to_uint() % modulus).reinterpret_as_int())
      })
      rust_sort_unstable_by_key_large(v, e => -e.1)
      buf.write_string(v.map(e => e.0.to_string()).join(" "))
      buf.write_char('\n')
    }
  }
  let text = buf.to_string()
  inspect(text.length(), content="458400")
  assert_eq(fnv1a(text), 0x4a9bf7cfc48a0dd1UL)
}
