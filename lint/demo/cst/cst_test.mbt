///|
test "load scannerless grammar, walk CST and run query" {
  // Compact tables for a 4-rule `words` (`pair = key: word "=" value: number`)
  // grammar, keeping `lint` independent of `treesitter-cli/generate`.
  let tables =
    #|AcgCDg8HAAQACAQCAgMcEQABAgEWAwMBBQEGAAIAAgAHAQUCAwADAAkBCwAHIREBDgIAAgEQAQEBEgEAARQBAwQACggIFgAA
    #|AAEIAQEGBAAIAwECBQAKAQEACgcGBgIAAAECAQYBBAAWMQUDAAEBAQIHAQEHAQECBAcDZW5kAT0Ed29yZAZudW1iZXIIZG9j
    #|dW1lbnQEcGFpchAEDShfcmVwZWF0MQMAA2tleQV2YWx1ZQIAAAACAgEAAgQHAgEDAwMDAAcAAgAFAQAGAAgDCwANAB0FAgEA
    #|BAgCA3oACQAFEgQmAAgEA2AJCAMDwgEZAQHBAQAAswECAAEDEQMDAAEBIAABOwAFVAEFALIBAXMFUwA=
  let loaded = @json.parse(@cst.load_language("words", tables))
  guard loaded
    is { "ok": True, "name": "words", "hasExternalScanner": False, .. } else {
    fail(loaded.stringify())
  }
  let parsed = @json.parse(
    @cst.parse(
      "words", "foo=1 bar=2", "(pair key: (word) @k value: (number) @v)",
    ),
  )
  guard parsed
    is {
      "nodes": Array(nodes),
      "sexp": String(sexp),
      "stats": { "totalNodes": Number(total, ..), "rootHasError": False, .. },
      "query": {
        "captures": Array(captures),
        "totalCaptures": Number(4, ..),
        ..
      },
      ..
    } else {
    fail(parsed.stringify())
  }
  assert_eq(nodes.length().to_double(), total)
  // Root subtree_end must equal the last node index.
  guard nodes[0] is { "p": Number(-1, ..), "e": Number(root_end, ..), .. } else {
    fail(nodes[0].stringify())
  }
  assert_eq(root_end, (nodes.length() - 1).to_double())
  assert_true(sexp.contains("key: (word)"))
  assert_eq(captures.length(), 4)
}

///|
test "load grammar with external scanner and UTF-16 offsets" {
  let tables = @tree_sitter_moonbit.language().raw().to_compact_base64()
  let loaded = @json.parse(@cst.load_language("moonbit", tables))
  guard loaded
    is { "ok": True, "name": "moonbit", "hasExternalScanner": True, .. } else {
    fail(loaded.stringify())
  }
  let code =
    #|fn main {
    #|  let s = "é𝒳"
    #|  println(s)
    #|}
  let parsed = @json.parse(@cst.parse("moonbit", code, "(string_literal) @str"))
  guard parsed
    is {
      "stats": { "rootHasError": False, .. },
      "query": {
        "captures": [
          { "name": "str", "from": Number(from, ..), "to": Number(to, ..), .. },
        ],
        ..
      },
      ..
    } else {
    fail(parsed.stringify())
  }
  // `"é𝒳"` starts at UTF-16 index 20 and is 5 UTF-16 code units (`"`, `é`, high, low, `"`).
  assert_eq(from, 20)
  assert_eq(to, 25)
}

///|
test "query syntax error is reported with location" {
  let tables = @tree_sitter_moonbit.language().raw().to_compact_base64()
  let _ = @cst.load_language("moonbit", tables)
  let parsed = @json.parse(
    @cst.parse("moonbit", "fn main {}", "(nonexistent_node) @x"),
  )
  guard parsed
    is {
      "queryError": {
        "kind": "NodeType",
        "row": Number(0, ..),
        "column": Number(1, ..),
        ..
      },
      ..
    } else {
    fail(parsed.stringify())
  }
}

///|
test "syntax error and unloaded language" {
  let unloaded = @json.parse(@cst.parse("does_not_exist", "x", ""))
  guard unloaded is { "error": String(_), .. } else {
    fail(unloaded.stringify())
  }
  let tables = @tree_sitter_moonbit.language().raw().to_compact_base64()
  let _ = @cst.load_language("moonbit", tables)
  let parsed = @json.parse(@cst.parse("moonbit", "fn = =", ""))
  guard parsed
    is {
      "stats": { "rootHasError": True, .. },
      "syntaxErrors": Array(errs),
      ..
    } else {
    fail(parsed.stringify())
  }
  assert_true(errs.length() > 0)
}
