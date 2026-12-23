///|
pub suberror ScriptError {
  InvalidScript(String)
}

///|
/// Split the standard mbtx import prelude from its body. Preserve line numbers
/// in the body for compiler diagnostics. String/comment contents do not close
/// the import block. Package imports retain their MoonBit aliases.
pub fn prepare(source : String) -> (String, String) raise ScriptError {
  let import_block = skip_trivia(source)
  guard import_block =~ (re"^import[ \t\r\n]*", after=rest) else {
    raise InvalidScript("grammar.mbtx must start with an import block")
  }
  guard rest =~ (re"^[{]", after=rest) else {
    raise InvalidScript("expected '{' after import")
  }
  let body = for rest = rest {
    lexmatch rest with longest {
      (re"^[^\"/}]+", after~) => continue after
      (re"^\"([^\"\\]|\\(.|\n))*\"", after~) => continue after
      (re"^//[^\n]*", after~) => continue after
      (re"^/", after~) => continue after
      (re"^\}", after~) => break after
      _ => raise InvalidScript("unterminated import block")
    }
  }
  let imports = import_block[:import_block.length() - body.length()].to_owned()
  let blank = String::from_iter(
    imports.iter().map(c => if c is ('\n' | '\r') { c } else { ' ' }),
  )
  let leading = source[:source.length() - import_block.length()]
  (imports, "\{leading}\{blank}\{body}")
}

///|
/// `source` without its leading whitespace and line comments.
fn skip_trivia(source : StringView) -> StringView {
  for rest = source {
    lexmatch rest with longest {
      (re"^[ \t\r\n]+", after~) => continue after
      (re"^//[^\n]*", after~) => continue after
      _ => break rest
    }
  }
}
