///|
/// `generate::Diagnostic`.
#derive(Eq, Debug)
pub(all) enum Diagnostic {
  UnnecessaryConflicts(Array[Array[String]])
  UnaryChoice(name~ : String?)
  UnarySeq(name~ : String?)
  UnsupportedRegexFlag(flag~ : Char, pattern~ : String)
  SupertypeInlined(name~ : String)
}

///|
/// Upstream's `Display` text for a diagnostic.
pub impl Show for Diagnostic with fn output(self, logger) {
  match self {
    UnnecessaryConflicts(conflicts) => {
      logger.write_string("unnecessary conflicts:\n")
      for i, conflict in conflicts {
        logger.write_string("  ")
        for j, symbol in conflict {
          logger.write_string("`\{symbol}`")
          if j < conflict.length() - 1 {
            logger.write_string(", ")
          }
        }
        if i < conflicts.length() - 1 {
          logger.write_string("\n")
        }
      }
    }
    UnaryChoice(name~) =>
      logger.write_string(
        "rule \{name.unwrap_or("<ANONYMOUS>")} contains a `choice` rule with a single element. this is unnecessary.",
      )
    UnarySeq(name~) =>
      logger.write_string(
        "rule \{name.unwrap_or("<ANONYMOUS>")} contains a `seq` rule with a single element. this is unnecessary.",
      )
    UnsupportedRegexFlag(flag~, pattern~) =>
      logger.write_string(
        "unsupported regex flag `\{flag}` in pattern `\{pattern}`",
      )
    SupertypeInlined(name~) =>
      logger.write_string(
        "rule `\{name}` is both a supertype and inlined. the supertype is ignored.",
      )
  }
}

///|
/// `generate::OptLevel`; upstream's only flag is `MergeStates`.
#derive(Eq, Debug)
pub(all) struct OptLevel {
  merge_states : Bool
}

///|
pub let default_opt_level : OptLevel = { merge_states: true, }

///|
pub let abi_version_min : Int32 = 14

///|
pub let abi_version_max : Int32 = @language.language_version

///|
/// Upstream `RenderError`.
#derive(Eq, Debug)
pub(all) suberror RenderError {
  ParseTable(Int32)
  ABI(Int32)
}

///|
pub impl Show for RenderError with fn output(self, logger) {
  match self {
    ParseTable(count) =>
      logger.write_string(
        "Parse table action count \{count} exceeds maximum value of 65535",
      )
    ABI(version) =>
      logger.write_string(
        "This version of Tree-sitter can only generate parsers with ABI version \{abi_version_min} - \{abi_version_max}, not \{version}",
      )
  }
}

///|
/// The products of generating a parser: the `parser.c` text, the
/// `node-types.json` text and the portable language tables.
pub(all) struct GeneratedParser {
  c_code : String
  node_types_json : String
  language : @language.Language
}
