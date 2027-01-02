///|
pub fn render_c_code(input : RenderInput) -> String raise {
  @generate.render_c_code(
    input.name,
    input.tables,
    input.syntax_grammar,
    input.lexical_grammar,
    input.default_aliases,
    input.str_pool,
    input.abi_version,
    input.semantic_version,
    input.supertype_symbol_map,
  )
}

///|
pub fn render_language(input : RenderInput) -> @language.Language raise {
  @generate.render_language(
    input.name,
    input.tables,
    input.syntax_grammar,
    input.lexical_grammar,
    input.default_aliases,
    input.str_pool,
    input.abi_version,
    input.semantic_version,
    input.supertype_symbol_map,
  )
}
