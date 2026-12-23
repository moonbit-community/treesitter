// Syntax highlighting for the web page in `../web/`. It is a module of its own,
// so that the linter does not depend on the tokenizers.

///|
let tokenizers : Map[String, @syntax.Tokenizer] = {
  "moonbit": @moonbit.mode().tokenizer(),
  "ocaml": @mllike.mode().tokenizer(),
  "yaml": @yaml.mode().tokenizer(),
}

///|
/// The tokens of a text as JSON, in order: `[start, end, type]` with offsets in
/// UTF-16 units, as JavaScript counts, and a type such as `"keyword"`. There are
/// none in a language that is not known.
#export_name("highlight")
pub fn highlight(language : String, text : String) -> String {
  let result : Array[Json] = []
  if tokenizers.get(language) is Some(tokenizer) {
    let lines = @syntax.lines(text)
    let (tokens, _) = tokenizer.tokenize_lines(lines, Repair)
    let mut offset = 0
    for i, line in lines {
      for token in tokens[i] {
        result.push([
          ToJson::to_json(offset + token.start),
          ToJson::to_json(offset + token.end),
          ToJson::to_json(token.tag.token_type().name()),
        ])
      }
      offset += line.length() + 1
    }
  }
  Json::array(result).stringify()
}
