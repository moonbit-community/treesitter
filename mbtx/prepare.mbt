///|
pub suberror ScriptError {
  InvalidScript(String)
}

///|
/// Split an mbtx frontmatter block (`---- ... ----`) from its MoonBit body.
/// Preserves line numbers in the body for compiler diagnostics.
pub fn prepare(source : String) -> (String, String) raise ScriptError {
  guard source =~ (re"^----[ \t]*\r?\n", after=frontmatter_start) else {
    raise InvalidScript(
      "mbtx file must start with a `---- ... ----` frontmatter block",
    )
  }
  let (frontmatter, body_rest) = for cur = frontmatter_start {
    if cur =~ (re"^----[ \t]*(\r?\n|$)", after=after_close) {
      let fm = frontmatter_start[:frontmatter_start.length() - cur.length()].to_owned()
      break (fm, after_close)
    }
    if cur =~ (re"^[^\n]*\n", after=next_line) {
      continue next_line
    }
    raise InvalidScript(
      "unterminated frontmatter block: expected closing `----`",
    )
  }
  let prefix = source[:source.length() - body_rest.length()]
  let blank = String::from_iter(prefix.iter().filter(c => c is ('\n' | '\r')))
  (frontmatter, "\{blank}\{body_rest}")
}
