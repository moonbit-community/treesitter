///|
let words_compact_b64 : String =
  #|AdkBFQ8EAAIABQQBAAIQDAABAAECAwAFAAATHAcACQEDAAsADQEDBAEQAQABABIAAAABCAEBBgIACAMBAgIACgEBAQoKAwEB
  #|BgMCAAABAgEGGQQDAQEHBANlbmQEd29yZAhkb2N1bWVudBAECBJfcmVwZWF0MQAAAAQCAwMABAAAUgAAiQEAAAgABwATAwIB
  #|AAIJAAUSBCYACAIDwgEZAQF8AgABAg0AASQAAjQBBQBqAXMFOQA=

///|
fn dummy_external_scanner() -> @runtime.ExternalScanner {
  {
    scan: (_, _) => false,
    serialize: _ => 0,
    deserialize: _ => (),
    destroy: () => (),
  }
}

///|
test "Language::from_compact_base64 and to_compact_base64 round trip" {
  let lang = @treesitter.Language::from_compact_base64(words_compact_b64)
  let encoded = lang.to_compact_base64()
  let round_tripped = @treesitter.Language::from_compact_base64(encoded)
  assert_eq(round_tripped.raw(), lang.raw())
  let parser = @treesitter.Parser(round_tripped)
  guard parser.parse_string("hello moonbit") is Some(tree) else {
    fail("parse failed")
  }
  inspect(tree.root_node().to_sexp(), content="(document (word) (word))")
}

///|
test "Language::from_compact_base64 ignores ASCII whitespace" {
  let padded = "  \t\r\n\{words_compact_b64}\r\n  "
  let lang = @treesitter.Language::from_compact_base64(padded)
  assert_eq(
    lang.to_compact_base64(),
    @treesitter.Language::from_compact_base64(words_compact_b64).to_compact_base64(),
  )
}

///|
test "Language::from_compact_base64 preserves external scanner attachment" {
  let base = @treesitter.Language::from_compact_base64(words_compact_b64)
  assert_true(base.external_scanner() is None)

  let with_scanner = @treesitter.Language::from_compact_base64(
    words_compact_b64,
    external_scanner=dummy_external_scanner,
  )
  assert_true(with_scanner.external_scanner() is Some(_))

  let external_raw = { ..base.raw(), external_token_count: 1, }
  let external_b64 = @treesitter.Language::Language(external_raw).to_compact_base64()
  let missing_scanner = @treesitter.Language::from_compact_base64(external_b64)
  assert_false(missing_scanner.is_parseable())
  let attached = @treesitter.Language::from_compact_base64(
    external_b64,
    external_scanner=dummy_external_scanner,
  )
  assert_true(attached.is_parseable())
}

///|
test "Language::from_compact_base64 raises re-exported CompactError on malformed input" {
  let bad_inputs = ["", "!!!", "AAAA"]
  for bad in bad_inputs {
    let caught = try {
      ignore(@treesitter.Language::from_compact_base64(bad))
      false
    } catch {
      CompactError(_) => true
    }
    assert_true(caught)
  }
}
