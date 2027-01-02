///|
pub using @types {
  type Diagnostic,
  type OptLevel,
  type RenderError,
  type GeneratedParser,
  default_opt_level,
  abi_version_min,
  abi_version_max,
}

///|
/// An opaque parsed `grammar.json` ready for node-types or full parser
/// generation. Treat as single-use because preparation mutates the underlying
/// grammar.
struct ParsedGrammar {
  raw : @engine.InputGrammar
}

///|
/// Parse a `grammar.json` string into a [`ParsedGrammar`].
pub fn parse_grammar(
  input : String,
  diagnostics : Array[Diagnostic],
) -> ParsedGrammar raise {
  { raw: @engine.parse_grammar(input, diagnostics), }
}

///|
/// Generate `node-types.json` only (the `generate --no-parser` path).
pub fn ParsedGrammar::node_types(
  self : ParsedGrammar,
  diagnostics : Array[Diagnostic],
) -> String raise {
  @engine.generate_node_types_for_input_grammar(self.raw, diagnostics)
}

///|
/// Generate C code, `node-types.json`, and portable language tables from a
/// parsed grammar.
pub fn ParsedGrammar::generate(
  self : ParsedGrammar,
  abi_version : Int32,
  semantic_version : (Int32, Int32, Int32)?,
  report_symbol_name : String?,
  optimizations : OptLevel,
  diagnostics : Array[Diagnostic],
) -> GeneratedParser raise {
  @engine.generate_parser_for_grammar_with_opts(
    self.raw,
    abi_version,
    semantic_version,
    report_symbol_name,
    optimizations,
    diagnostics,
  )
}

///|
/// Generate a parser (`parser.c`, `node-types.json`, and portable language
/// tables) from a `grammar.json` string.
pub fn generate_from_grammar_json(
  grammar_json : String,
  semantic_version? : (Int32, Int32, Int32),
  abi_version~ : Int32 = @language.language_version,
  report_symbol_name? : String,
  optimizations~ : OptLevel = default_opt_level,
  diagnostics~ : Array[Diagnostic] = [],
) -> GeneratedParser raise {
  @engine.generate_from_grammar_json(
    grammar_json,
    semantic_version?,
    abi_version~,
    report_symbol_name?,
    optimizations~,
    diagnostics~,
  )
}

///|
/// Structured JSON representation of a generator error, matching upstream
/// `tree-sitter generate --json-summary`.
pub fn generate_error_json(err : Error) -> Json? {
  @engine.generate_error_json(err)
}

///|
/// Error decoding `metadata.version` from `tree-sitter.json`.
#derive(Eq, Debug)
pub suberror TreeSitterJsonError {
  TreeSitterJsonError(String)
}

///|
pub impl Show for TreeSitterJsonError with fn output(self, logger) {
  let TreeSitterJsonError(message) = self
  logger.write_string(message)
}

///|
/// Parse `metadata.version` from a `tree-sitter.json` string using upstream's
/// exact serde error formatting.
pub fn tree_sitter_json_version(
  contents : String,
) -> String raise TreeSitterJsonError {
  @engine.tree_sitter_json_version(contents) catch {
    e => raise TreeSitterJsonError(Show::to_string(e))
  }
}
