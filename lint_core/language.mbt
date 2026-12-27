// What the engine needs to know about a language. Everything specific to one
// language lives in a value of this type; the other files of this package
// never name a node kind.

///|
/// A lexical element of pattern text in which metavariables and `...` are not
/// looked for.
pub(all) enum Literal {
  /// A string literal ending before `end`, with its content in
  /// `content_start..content_end` (UTF-16 offsets in the pattern text).
  /// `simple` is true for the ordinary `"..."` form.
  StringLiteral(
    end~ : Int32,
    content_start~ : Int32,
    content_end~ : Int32,
    simple~ : Bool,
  )
  /// A comment, character literal or identifier ending before the offset.
  Opaque(Int32)
}

///|
/// The part of the tree of a pattern in its context that is the pattern proper.
pub(all) enum Selection {
  /// All of it.
  Whole
  /// The first node of this kind.
  Kind(String)
  /// The statements in the block at the end of the only node, of this kind.
  Body(String)
}

///|
/// Text around a pattern that makes it parse, such as ` with ... -> ...` after
/// the incomplete `try $BODY`.
pub(all) struct PatternContext {
  /// What the pattern has to start with.
  before : String
  /// The word the pattern has to end with, if not empty.
  after : String
  prefix : String
  suffix : String
  select : Selection
}

///|
/// A `...` of a pattern standing for things that no name can stand for, such as
/// the cases of a `match`.
pub(all) struct EllipsisItem {
  /// Where it is, in UTF-16 units.
  offset : Int32
  /// What makes a name such a thing: ` => _` after it for a case. The name has
  /// to become the first child of its node, or all of it.
  before : String
  after : String
}

///|
/// How calls and their labelled arguments are represented.
pub(all) struct CallSyntax {
  /// The node kinds with arguments, and how many children come before these:
  /// one for a callee followed by its arguments.
  calls : Map[String, Int32]
  /// The node kinds of labelled arguments.
  labeled_arguments : Array[String]
  /// The node kind of their label.
  label : String
  /// What makes an argument optional: the token it starts with, or the node
  /// kind around its label.
  optional_marker : String
  /// The kinds of callee that take a tuple as separate arguments, so that a
  /// metavariable does not stand for the whole tuple.
  constructors : Array[String]
  tuple : String
}

///|
/// The description of a language.
pub(all) struct Language {
  /// The name used in the `languages` of a rule.
  name : String
  aliases : Array[String]
  /// The grammar of each file extension (without the dot).
  grammars : Array[(String, () -> @treesitter.Language)]
  /// The grammar patterns are parsed with.
  pattern_grammar : () -> @treesitter.Language
  /// Nodes replaced by their only child, without trace.
  wrappers : Array[String]
  /// Parenthesized forms, replaced by what they enclose.
  parentheses : Array[String]
  /// Tokens that carry no information once the tree is built.
  separators : Array[String]
  /// What is not part of a name although its token contains it, by node kind:
  /// the `.` of `.name`.
  token_prefixes : Map[String, String]
  /// Nodes compared by their text, whatever their children.
  atoms : Array[String]
  /// Node kinds the grammar has for a special case of another kind, such as an
  /// empty list, with the name of the general one.
  renamed_kinds : Map[String, String]
  /// Node kinds to treat as one kind, by the name of that kind.
  kind_classes : Map[String, String]
  /// The content of a string literal, as offsets in its text; `None` when the
  /// node kind is not a string.
  string_content : (String, BytesView) -> (Int32, Int32)?
  /// The canonical text of a leaf, given its kind and text.
  canonical_text : (String, String) -> String
  /// By node kind, the kinds of the children that code may have even
  /// though the pattern does not.
  optional_children : Map[String, Array[String]]
  /// The same with the names of their fields.
  optional_fields : Map[String, Array[String]]
  /// Nodes in which `...` alone stands for one child at least: in `let $F ... = $E`,
  /// what has no parameter is not a function.
  nonempty_ellipsis : Array[String]
  /// By node kind, the kind of the children that match in any order, some of
  /// them being allowed to be missing from the pattern.
  unordered_children : Map[String, String]
  /// Nodes whose children are a sequence a pattern can match a part of.
  sequences : Array[String]
  calls : CallSyntax
  /// Nodes that only give a type to their first named child, such as `(e : t)`.
  /// They match what that child matches.
  type_constraints : Array[String]
  /// Words that the grammar takes for keywords, but that are names in most
  /// code. They are read as names where the code is not valid otherwise.
  soft_keywords : Array[String]
  /// The literal, comment or identifier at an offset of a pattern.
  literal_at : (String, Int32) -> Literal?
  /// The `...` in a pattern, in order, that need more than a name in their place.
  ellipsis_items : (String) -> Array[EllipsisItem]
  /// Words after which a metavariable stands for a capitalized name.
  capitalized_after : Array[String]
  /// Whether `$X` in `$X.name` may be a module, which has another syntax than a
  /// value.
  dotted_modules : Bool
  /// Node kinds that the grammar has for another kind of file. A pattern with
  /// one of them is not valid.
  foreign_kinds : Array[String]
  /// Kinds of names that a metavariable does not stand for, so that it is read
  /// as something else that can be in its place.
  fixed_names : Array[String]
  /// What to parse patterns in: the first context in which one is valid counts.
  contexts : Array[PatternContext]
}

///|
/// Whether `name` is the name or an alias of the language.
pub fn Language::is_named(self : Language, name : String) -> Bool {
  let name = name.to_lower()
  self.name == name || self.aliases.contains(name)
}

///|
/// The grammar for a file, chosen by its extension or exact filename (when the
/// entry starts with an uppercase letter, such as `Makefile`).
pub fn Language::grammar_for_path(
  self : Language,
  path : String,
) -> @treesitter.Language? {
  for entry in self.grammars {
    let ext = entry.0
    if path.has_suffix(".\{ext}") ||
      (
        !ext.is_empty() &&
        ext[0] is ('A'..<='Z') &&
        (
          path == ext ||
          path.has_suffix("/\{ext}") ||
          path.has_suffix("\\\{ext}")
        )
      ) {
      return Some((entry.1)())
    }
  }
  None
}
