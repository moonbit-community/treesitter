// Syntax highlighting for the web page in `../web/`. It is a module of its own,
// so that the linter does not depend on the tokenizers.

///|
let tokenizers : Map[String, @syntax.Tokenizer] = {
  "bash": @shell.mode().tokenizer(),
  "c": @clike.mode(C).tokenizer(),
  "cpp": @clike.mode(Cpp).tokenizer(),
  "csharp": @clike.mode(CSharp).tokenizer(),
  "css": @css.mode().tokenizer(),
  "embedded_template": @htmlembedded.mode().tokenizer(),
  "go": @go.mode().tokenizer(),
  "haskell": @haskell.mode().tokenizer(),
  "html": @htmlmixed.mode().tokenizer(),
  "java": @clike.mode(Java).tokenizer(),
  "javascript": @javascript.mode(dialect=JavaScript).tokenizer(),
  "json": @javascript.json().tokenizer(),
  "julia": @julia.mode().tokenizer(),
  "lua": @lua.mode().tokenizer(),
  "make": @shell.mode().tokenizer(),
  "markdown": @markdown.mode(gfm=true).tokenizer(),
  "moonbit": @moonbit.mode().tokenizer(),
  "ocaml": @mllike.mode().tokenizer(),
  "php": @php.mode().tokenizer(),
  "python": @python.mode().tokenizer(),
  "ruby": @ruby.mode().tokenizer(),
  "rust": @rust.mode().tokenizer(),
  "scala": @clike.mode(Scala).tokenizer(),
  "toml": @toml.mode().tokenizer(),
  "typescript": @javascript.mode(dialect=TypeScript).tokenizer(),
  "verilog": @verilog.mode(systemverilog=true).tokenizer(),
  "yaml": @yaml.mode().tokenizer(),
  "zig": @rust.mode().tokenizer(),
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
