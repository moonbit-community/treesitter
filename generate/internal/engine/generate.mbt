// Port of the generation entry points in tree-sitter crates/generate/src/generate.rs.

///|
/// `LANGUAGE_VERSION`: must match `TREE_SITTER_LANGUAGE_VERSION`.
pub let language_version : Int32 = @language.language_version

///|
/// The products of preparing and validating a grammar before artifact
/// rendering.
priv struct AnalyzedGrammar {
  prepared : PreparedGrammar
  variable_info : Array[VariableInfo]
}

///|
/// `generate_parser_for_grammar`: generate from `grammar.json` text,
/// returning the grammar name and the `parser.c` text.
pub fn generate_parser_for_grammar(
  grammar_json : String,
  semantic_version : (Int32, Int32, Int32)?,
  optimizations : OptLevel,
  diagnostics : Array[Diagnostic],
) -> (String, String) raise {
  let input_grammar = parse_grammar(grammar_json, diagnostics)
  let name = input_grammar.pool.resolve(input_grammar.name)
  let parser = generate_parser_for_grammar_with_opts(
    input_grammar,
    language_version,
    semantic_version,
    None,
    optimizations,
    diagnostics,
  )
  (name, parser.c_code)
}

///|
/// Raised by `compile_input_grammar` when a parsed grammar defines no rules.
priv suberror EmptyGrammarError {
  EmptyGrammar
}

///|
impl Show for EmptyGrammarError with fn output(self, logger) {
  let EmptyGrammar = self
  logger.write_string("Grammar must have a start rule")
}

///|
/// Prepare grammar and compute variable info before artifact rendering or
/// compilation.
fn analyze_grammar(
  input_grammar : InputGrammar,
  diagnostics : Array[Diagnostic],
) -> AnalyzedGrammar raise {
  let prepared = prepare_grammar(input_grammar, diagnostics)
  for symbol in prepared.syntax_grammar.supertype_symbols {
    if symbol.non_terminal_index() is None {
      let name = match symbol.external_index() {
        Some(i) =>
          prepared.str_pool.resolve(
            prepared.syntax_grammar.external_tokens[i].name,
          )
        None => "unknown"
      }
      raise UndefinedSupertype(name)
    }
  }
  let variable_info = get_variable_info(
    prepared.syntax_grammar,
    prepared.lexical_grammar,
    prepared.default_aliases,
    prepared.inlines,
    prepared.str_pool,
  )
  { prepared, variable_info, }
}

///|
/// Build parse/lex tables and compute the `RenderedParser` shared by C and
/// portable `Language` outputs.
fn render_parser(
  grammar_name : StrId,
  analyzed : AnalyzedGrammar,
  abi_version : Int32,
  semantic_version : (Int32, Int32, Int32)?,
  report_symbol_name : String?,
  optimizations : OptLevel,
  diagnostics : Array[Diagnostic],
) -> RenderedParser raise {
  let prepared = analyzed.prepared
  let supertype_symbol_map = get_supertype_symbol_map(
    prepared.syntax_grammar,
    prepared.default_aliases,
    analyzed.variable_info,
    prepared.inlines,
  )
  prepared.inlines.discard_fully_inlined()
  let tables = build_tables(
    prepared.syntax_grammar,
    prepared.lexical_grammar,
    prepared.default_aliases,
    analyzed.variable_info,
    prepared.inlines,
    prepared.str_pool,
    report_symbol_name,
    optimizations,
    diagnostics,
  )
  Generator(
    grammar_name,
    tables,
    prepared.syntax_grammar,
    prepared.lexical_grammar,
    prepared.default_aliases,
    prepared.str_pool,
    abi_version,
    semantic_version,
    supertype_symbol_map,
  ).generate()
}

///|
/// `node-types.json` text only, for a grammar in `grammar.json` form (the
/// `generate --no-parser` path).
pub fn generate_node_types_for_grammar(
  grammar_json : String,
  diagnostics : Array[Diagnostic],
) -> String raise {
  let input_grammar = parse_grammar(grammar_json, diagnostics)
  generate_node_types_for_input_grammar(input_grammar, diagnostics)
}

///|
/// `generate_node_types_from_grammar(input_grammar, diagnostics)?
/// .node_types_json`: the `generate --no-parser` path of
/// `generate_parser_in_directory`, for an already parsed grammar. Preparation
/// diagnostics go to `diagnostics`.
pub fn generate_node_types_for_input_grammar(
  input_grammar : InputGrammar,
  diagnostics : Array[Diagnostic],
) -> String raise {
  let analyzed = analyze_grammar(input_grammar, diagnostics)
  let prepared = analyzed.prepared
  generate_node_types_json(
    prepared.syntax_grammar,
    prepared.lexical_grammar,
    prepared.default_aliases,
    analyzed.variable_info,
    prepared.inlines,
    prepared.str_pool,
  )
}

///|
/// `generate_parser_for_grammar_with_opts`, also producing the portable
/// `Language` from the same tables as the C code.
pub fn generate_parser_for_grammar_with_opts(
  input_grammar : InputGrammar,
  abi_version : Int32,
  semantic_version : (Int32, Int32, Int32)?,
  report_symbol_name : String?,
  optimizations : OptLevel,
  diagnostics : Array[Diagnostic],
) -> GeneratedParser raise {
  let grammar_name = input_grammar.name
  let analyzed = analyze_grammar(input_grammar, diagnostics)
  let prepared = analyzed.prepared
  let node_types_json = generate_node_types_json(
    prepared.syntax_grammar,
    prepared.lexical_grammar,
    prepared.default_aliases,
    analyzed.variable_info,
    prepared.inlines,
    prepared.str_pool,
  )
  let rendered = render_parser(
    grammar_name, analyzed, abi_version, semantic_version, report_symbol_name, optimizations,
    diagnostics,
  )
  let c_code = rendered.print_c()
  let language = rendered.to_language()
  { c_code, node_types_json, language, }
}

///|
/// Compile an already-parsed/lowered `InputGrammar` directly to portable
/// `@language.Language` tables, skipping `node-types.json` and `parser.c`
/// rendering while preserving all semantic validation.
fn compile_input_grammar(
  input_grammar : InputGrammar,
  abi_version : Int32,
  semantic_version : (Int32, Int32, Int32)?,
  optimizations : OptLevel,
  diagnostics : Array[Diagnostic],
) -> @language.Language raise {
  if input_grammar.variables.is_empty() {
    raise EmptyGrammar
  }
  let grammar_name = input_grammar.name
  let analyzed = analyze_grammar(input_grammar, diagnostics)
  let prepared = analyzed.prepared
  validate_supertype_cycles(
    prepared.syntax_grammar,
    prepared.lexical_grammar,
    prepared.default_aliases,
    analyzed.variable_info,
    prepared.str_pool,
  )
  let rendered = render_parser(
    grammar_name,
    analyzed,
    abi_version,
    semantic_version,
    None,
    optimizations,
    diagnostics,
  )
  rendered.to_language()
}

///|
/// Compile a typed `@grammar.Grammar` directly to portable `@language.Language`
/// tables without JSON round-trip, `node-types.json`, or `parser.c` rendering.
pub fn compile_grammar(
  grammar : @grammar.Grammar,
  semantic_version? : (Int32, Int32, Int32),
  abi_version~ : Int32 = language_version,
  optimizations~ : OptLevel = default_opt_level,
  diagnostics~ : Array[Diagnostic] = [],
) -> @language.Language raise {
  let input_grammar = lower_grammar(grammar, diagnostics)
  compile_input_grammar(
    input_grammar, abi_version, semantic_version, optimizations, diagnostics,
  )
}

///|
/// Compile a `grammar.json` string directly to portable `@language.Language`
/// tables without `node-types.json` or `parser.c` rendering.
pub fn compile_grammar_json(
  grammar_json : String,
  semantic_version? : (Int32, Int32, Int32),
  abi_version~ : Int32 = language_version,
  optimizations~ : OptLevel = default_opt_level,
  diagnostics~ : Array[Diagnostic] = [],
) -> @language.Language raise {
  let input_grammar = parse_grammar(grammar_json, diagnostics)
  compile_input_grammar(
    input_grammar, abi_version, semantic_version, optimizations, diagnostics,
  )
}

///|
/// Generate everything from `grammar.json` text at the current ABI.
pub fn generate_from_grammar_json(
  grammar_json : String,
  semantic_version? : (Int32, Int32, Int32),
  abi_version~ : Int32 = language_version,
  report_symbol_name? : String,
  optimizations~ : OptLevel = default_opt_level,
  diagnostics~ : Array[Diagnostic] = [],
) -> GeneratedParser raise {
  let input_grammar = parse_grammar(grammar_json, diagnostics)
  generate_parser_for_grammar_with_opts(
    input_grammar, abi_version, semantic_version, report_symbol_name, optimizations,
    diagnostics,
  )
}
