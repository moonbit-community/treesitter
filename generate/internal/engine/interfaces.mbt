// Cross-module contracts of the generator port. Each `declare` is implemented
// in the file that ports the corresponding upstream module.

///|
/// `prepare_grammar::LexicalToken`: a token extracted from the input grammar
/// but not yet expanded into the lexical NFA.
#derive(Debug)
pub(all) struct LexicalToken {
  /// Generated for anonymous tokens, the rule name for absorbed variables.
  name : StrId
  kind : VariableType
  /// Pool root defining this token.
  root : RuleId
}

///|
/// `node_types::ChildQuantity`.
#derive(Eq, Debug)
pub(all) struct ChildQuantity {
  mut exists : Bool
  mut required : Bool
  mut multiple : Bool
}

///|
/// `node_types::FieldInfo`.
#derive(Eq, Debug)
pub(all) struct FieldInfo {
  mut quantity : ChildQuantity
  mut types : Array[ChildType]
}

///|
/// `node_types::VariableInfo`. Upstream's `fields` is an `FxHashMap`; its
/// iteration order must never influence output.
#derive(Eq, Debug)
pub(all) struct VariableInfo {
  mut fields : Map[StrId, FieldInfo]
  mut children : FieldInfo
  mut children_without_fields : FieldInfo
  mut has_multi_step_production : Bool
}

///|
/// `build_tables::Tables`.
pub(all) struct Tables {
  parse_table : ParseTable
  main_lex_table : LexTable
  keyword_lex_table : LexTable
  large_character_sets : Array[(Symbol?, CharacterSet)]
}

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
/// `prepare_grammar::PreparedGrammar`.
pub(all) struct PreparedGrammar {
  syntax_grammar : SyntaxGrammar
  lexical_grammar : LexicalGrammar
  inlines : InlinedProductionMap
  default_aliases : AliasMap
  str_pool : StrPool
}
