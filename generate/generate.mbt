///|
pub using @types {
  type Diagnostic,
  type OptLevel,
  type GeneratedParser,
  default_opt_level,
}

///|
pub using @upstream {generate_from_grammar_json}

///|
/// Error returned by [`compile`] or [`compile_json`].
#derive(Eq, Debug)
pub(all) suberror CompileError {
  Validation(@grammar.GrammarError)
  Generation(message~ : String, detail~ : Json?)
}

///|
pub impl Show for CompileError with fn output(self, logger) {
  match self {
    Validation(InvalidGrammar(message)) => logger.write_string(message)
    Generation(message~, ..) => logger.write_string(message)
  }
}

///|
fn generation_error(err : Error) -> CompileError {
  Generation(
    message=Show::to_string(err),
    detail=@engine.generate_error_json(err),
  )
}

///|
/// Validate and compile a typed [`@grammar.Grammar`] directly into a
/// [`@treesitter.Language`] without JSON round-tripping or rendering
/// `parser.c` / `node-types.json`.
pub fn compile(
  grammar : @grammar.Grammar,
  external_scanner? : @runtime.ExternalScannerFactory,
  semantic_version? : (Int32, Int32, Int32),
  abi_version~ : Int32 = @language.language_version,
  optimizations~ : OptLevel = default_opt_level,
  diagnostics~ : Array[Diagnostic] = [],
) -> @treesitter.Language raise CompileError {
  grammar.validate() catch {
    e => raise Validation(e)
  }
  let raw = @engine.compile_grammar(
    grammar,
    semantic_version?,
    abi_version~,
    optimizations~,
    diagnostics~,
  ) catch {
    e => raise generation_error(e)
  }
  Language(raw, external_scanner?)
}

///|
/// Compile an upstream `grammar.json` string directly into a
/// [`@treesitter.Language`] without rendering `parser.c` or `node-types.json`.
pub fn compile_json(
  grammar_json : String,
  external_scanner? : @runtime.ExternalScannerFactory,
  semantic_version? : (Int32, Int32, Int32),
  abi_version~ : Int32 = @language.language_version,
  optimizations~ : OptLevel = default_opt_level,
  diagnostics~ : Array[Diagnostic] = [],
) -> @treesitter.Language raise CompileError {
  let raw = @engine.compile_grammar_json(
    grammar_json,
    semantic_version?,
    abi_version~,
    optimizations~,
    diagnostics~,
  ) catch {
    e => raise generation_error(e)
  }
  Language(raw, external_scanner?)
}
