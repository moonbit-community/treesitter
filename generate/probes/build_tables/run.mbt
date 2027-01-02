///|
pub fn run_one(inputs : BuildTablesInputs, report : String?) -> String {
  let diagnostics : Array[@generate.Diagnostic] = []
  let out = StringBuilder()
  try
    @generate.build_tables(
      inputs.syntax_grammar,
      inputs.lexical_grammar,
      inputs.simple_aliases,
      inputs.variable_info,
      inputs.inlines,
      inputs.str_pool,
      report,
      @generate.default_opt_level,
      diagnostics,
    )
  catch {
    e => out.write_string("error: \{e}\n")
  } noraise {
    tables => out.write_string(dump_tables(tables, inputs.str_pool))
  }
  for d in diagnostics {
    out.write_string("diagnostic: \{d}\n")
  }
  out.to_string()
}
