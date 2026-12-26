// Compiling the text of a pattern. Metavariables and ellipses are replaced by
// identifiers, the result is parsed with the grammar of the language, and the
// identifiers are recognized again in the tree.

///|
/// Why a pattern is invalid. The offset is in UTF-16 units of its text.
pub(all) suberror PatternError {
  PatternError(message~ : String, offset~ : Int32)
}

///|
/// How deeply `<... ...>` deep expressions can be nested.
let max_deep_depth = 8

///|
/// The most nodes a pattern can have. The matcher recurses on patterns (and
/// only on them), so this also bounds its stack.
let max_pattern_nodes = 1000

///|
/// The most metavariables of one pattern that can be read both as a module and
/// as a value; every one doubles the number of trees to try.
let max_ambiguous_metavariables = 4

///|
/// About how many sets of metavariables to try to capitalize; every one is
/// another tree. All sets of seven metavariables are tried.
let max_capital_choices = 127

///|
/// How much text to parse in each context, in UTF-16 units, looking for the
/// metavariables to capitalize. A pattern of ordinary size does not come near it.
let max_tried_text = 200000

///|
/// The prefix of the names standing for metavariables.
let placeholder_prefix = "zzlint_"

///|
priv enum PatternNode {
  /// `$X`: one node. `$_` is not recorded.
  Metavariable(String)
  /// `'$X`: one node of this kind, here a type variable.
  KindMetavariable(String, String)
  /// `$...X`: any number of siblings.
  EllipsisMetavariable(String)
  /// `...`: any number of siblings.
  Ellipsis
  /// `"..."`: any string literal.
  AnyString
  /// `"=~/regex/"`: a string literal whose content matches.
  StringRegex(@regex.Regex)
  /// `"$X"`: a string literal, recording its content.
  StringMetavariable(String)
  /// `<... P ...>`: matches any node whose subtree contains a match of `P`.
  Deep(Pattern)
  Tree(PatternTree)
}

///|
fn PatternNode::is_ellipsis(self : PatternNode) -> Bool {
  self is (Ellipsis | EllipsisMetavariable(_))
}

///|
priv struct PatternTree {
  kind : String
  outer_kind : String
  text : String?
  children : Array[PatternNode]
  /// The optional children this pattern does not have, to be ignored in code.
  ignored : Array[String]
  ignored_fields : Array[String]
  /// `...` stands for one node at least.
  nonempty_ellipsis : Bool
  /// The children that match in any order.
  unordered : Array[PatternNode]
  unordered_kind : String?
  arguments : PatternArguments?
  is_constructor : Bool
}

///|
/// The arguments of a call, when labelled ones are matched by name.
priv struct PatternArguments {
  /// What comes before the arguments.
  callee : Array[PatternNode]
  positional : Array[PatternNode]
  labeled : Array[LabeledPattern]
  has_ellipsis : Bool
  /// There is a `$...ARGS`.
  records_rest : Bool
}

///|
priv struct LabeledPattern {
  label : PatternNode
  value : PatternNode?
  optional : Bool
  /// `~(x : t)`, where the value is the type.
  typed : Bool
}

///|
priv enum PatternRoot {
  One(PatternNode)
  /// Consecutive children of a sequence.
  Window(Array[PatternNode], whole_file~ : Bool)
}

///|
/// A compiled pattern.
pub struct Pattern {
  text : String
  /// The named metavariables it can bind, with their `$`.
  metavariables : Array[String]
  /// Usually one; more when a metavariable has several readings.
  priv roots : Array[PatternRoot]
  /// For each root, texts without which a file cannot match.
  priv required : Array[Array[String]]
  /// Total syntax nodes across this pattern and its `<... ...>` subpatterns.
  priv node_count : Int32
}

///|
priv enum Placeholder {
  Name(String)
  EllipsisName(String)
  Dots
  /// `...` alone on a line.
  LineDots
  /// `...` that needs more than a name in its place.
  ItemDots
  Str(PatternNode)
  /// `<... P ...>`, with the original UTF-16 length in the pattern.
  Deep(Pattern, Int32)
}

///|
/// A piece of pattern text: either copied or replaced by a placeholder.
priv enum Piece {
  Copied(String)
  Placeholder(index~ : Int32, readings~ : Readings)
  /// The same for `...` with what makes it an item.
  Item(index~ : Int32, before~ : String, after~ : String)
  /// A string literal of this length.
  Text(index~ : Int32, length~ : Int32)
}

///|
#derive(Eq)
priv enum Readings {
  Lower
  Upper
  /// Followed by `.` and a name: a module or a value.
  Either
}

///|
priv struct Lexed {
  pieces : Array[Piece]
  placeholders : Array[Placeholder]
}

///|
fn is_upper(c : UInt16) -> Bool {
  c is ('A'..<='Z' | '_')
}

///|
fn is_word(c : UInt16) -> Bool {
  c is ('A'..<='Z' | 'a'..<='z' | '0'..<='9' | '_')
}

///|
/// Whether `c` can be in a name of the language, maybe not an ASCII one.
fn is_name_char(c : UInt16) -> Bool {
  is_word(c) || c >= 0x80
}

///|
/// The end of the metavariable name (`[A-Z_][A-Z_0-9]*`) starting at `start`;
/// `start` itself when there is none.
fn metavariable_end(text : String, start : Int32) -> Int32 {
  if start >= text.length() || !is_upper(text[start]) {
    return start
  }
  let mut end = start + 1
  while end < text.length() &&
        (is_upper(text[end]) || text[end] is ('0'..<='9')) {
    end += 1
  }
  end
}

///|
/// The matcher for the content of a string literal in a pattern, if it is one
/// of the special ones.
fn string_pattern(
  content : String,
  offset : Int32,
) -> PatternNode? raise PatternError {
  if content == "..." {
    return Some(AnyString)
  }
  if content.length() > 1 &&
    content is ['$', ..] &&
    metavariable_end(content, 1) == content.length() {
    return Some(StringMetavariable(content))
  }
  if content.has_prefix("=~/") && content[3:].rev_find("/") is Some(slash) {
    let flags = content[3 + slash + 1:].to_owned()
    let source = content[3:3 + slash].to_owned()
    let prefix = match flags {
      "" => ""
      "i" => "(?i)"
      "m" => "(?m)"
      "im" | "mi" => "(?im)"
      _ =>
        raise PatternError(
          message="unsupported flags `\{flags}` of the regular expression: only `i` and `m` are known",
          offset~,
        )
    }
    let regex = compile_regex(prefix + source) catch {
      InvalidRegex(message) => raise PatternError(message~, offset~)
    }
    return Some(StringRegex(regex))
  }
  None
}

///|
priv suberror InvalidRegex {
  InvalidRegex(String)
}

///|
/// Compile a regular expression of a rule. `\/`, which PCRE accepts, is `/`.
fn compile_regex(source : String) -> @regex.Regex raise InvalidRegex {
  compile_regex_with_mode(source, utf8=false, multiline=false)
}

///|
/// Compile a regular expression in UTF-8 mode so matches always lie on UTF-8
/// character boundaries.
fn compile_utf8_regex(
  source : String,
  multiline~ : Bool = false,
) -> @regex.Regex raise InvalidRegex {
  compile_regex_with_mode(source, utf8=true, multiline~)
}

///|
fn compile_regex_with_mode(
  source : String,
  utf8~ : Bool,
  multiline~ : Bool,
) -> @regex.Regex raise InvalidRegex {
  let text = StringBuilder()
  if multiline {
    text.write_string("(?m)")
  }
  let mut escaped = false
  for c in source {
    if escaped {
      if c != '/' {
        text.write_char('\\')
      }
      text.write_char(c)
      escaped = false
    } else if c == '\\' {
      escaped = true
    } else {
      text.write_char(c)
    }
  }
  if escaped {
    text.write_char('\\')
  }
  Regex(text.to_string(), utf8~) catch {
    Syntax(message) =>
      raise InvalidRegex(
        "invalid or unsupported regular expression `\{source}`: \{message}",
      )
    CompiledTooBig(_) =>
      raise InvalidRegex("the regular expression `\{source}` is too large")
  }
}

///|
/// Find the matching `...>` for a `<...` starting at `start` (right after `<...`),
/// skipping literals/comments and tracking nested `<... ...>`.
fn find_deep_end(language : Language, text : String, start : Int32) -> Int32? {
  let mut depth = 1
  let mut i = start
  while i < text.length() {
    match (language.literal_at)(text, i) {
      Some(Opaque(end) | StringLiteral(end~, ..)) if end > i => {
        i = end
        continue
      }
      _ => ()
    }
    if text[i] == '<' && text.clamped_view(start=i, end=i + 4) == "<..." {
      depth += 1
      i += 4
      continue
    }
    if text[i] == '.' && text.clamped_view(start=i, end=i + 4) == "...>" {
      depth -= 1
      if depth == 0 {
        return Some(i)
      }
      i += 4
      continue
    }
    i += 1
  }
  None
}

///|
/// Find the metavariables and ellipses of a pattern.
///
/// Every `$_` is another placeholder, unless `share_wildcards`.
fn lex_pattern(
  language : Language,
  text : String,
  share_wildcards : Bool,
  deep_depth : Int32,
  node_budget : Int32,
  deep_cache : Map[String, Pattern],
) -> Lexed raise PatternError {
  let pieces : Array[Piece] = []
  let placeholders : Array[Placeholder] = []
  let indices : Map[String, Int32] = Map([])
  let items = (language.ellipsis_items)(text)
  let mut next_item = 0
  let mut remaining_nodes = node_budget
  let mut copied = 0
  let mut previous_word = ""
  let mut i = 0
  fn copy(end : Int32) {
    if end > copied {
      pieces.push(Copied(text.clamped_view(start=copied, end~).to_owned()))
    }
  }

  fn placeholder(key : String, value : Placeholder) -> Int32 {
    match indices.get(key) {
      Some(index) => index
      None => {
        let index = placeholders.length()
        placeholders.push(value)
        indices[key] = index
        index
      }
    }
  }

  // `M$X` and `0...` would be read as other code.
  fn check_start(start : Int32) -> Unit raise PatternError {
    if start > 0 && is_name_char(text[start - 1]) {
      raise PatternError(
        message="a metavariable or `...` is used inside a token",
        offset=start,
      )
    }
  }

  if text.contains(placeholder_prefix) {
    raise PatternError(
      message="names containing `\{placeholder_prefix}` are reserved",
      offset=0,
    )
  }
  while i < text.length() {
    match (language.literal_at)(text, i) {
      Some(Opaque(end)) =>
        if end > i {
          let word = text.clamped_view(start=i, end~).to_owned()
          if is_name_char(text[i]) {
            previous_word = word
          }
          i = end
          continue
        }
      Some(StringLiteral(end~, content_start~, content_end~, simple~)) => {
        let content = text
          .clamped_view(start=content_start, end=content_end)
          .to_owned()
        if simple && string_pattern(content, i) is Some(node) {
          copy(i)
          pieces.push(
            Text(index=placeholder("\"" + content, Str(node)), length=end - i),
          )
          copied = end
        }
        previous_word = ""
        i = end
        continue
      }
      None => ()
    }
    let c = text[i]
    if c == '<' && text.clamped_view(start=i, end=i + 4) == "<..." {
      if deep_depth >= max_deep_depth {
        raise PatternError(
          message="deep expression operators `<... ...>` are nested too deeply",
          offset=i,
        )
      }
      guard find_deep_end(language, text, i + 4) is Some(close) else {
        raise PatternError(
          message="unclosed deep expression operator `<... ...>`",
          offset=i,
        )
      }
      let raw_inner = text.clamped_view(start=i + 4, end=close)
      let trimmed_start = raw_inner.trim_start()
      let leading_ws = raw_inner.length() - trimmed_start.length()
      let inner_text = trimmed_start.trim_end().to_owned()
      if inner_text.is_empty() {
        raise PatternError(
          message="empty deep expression operator `<... ...>`",
          offset=i,
        )
      }
      if remaining_nodes <= 1 {
        raise PatternError(
          message="the pattern is too large (more than \{max_pattern_nodes} nodes)",
          offset=i,
        )
      }
      let inner = match deep_cache.get(inner_text) {
        Some(cached) => {
          if cached.node_count > remaining_nodes - 1 {
            raise PatternError(
              message="the pattern is too large (more than \{max_pattern_nodes} nodes)",
              offset=i,
            )
          }
          cached
        }
        None => {
          let compiled = compile_pattern(
            language,
            inner_text,
            deep_depth + 1,
            remaining_nodes - 1,
            deep_cache,
          ) catch {
            PatternError(message~, offset~) =>
              raise PatternError(message~, offset=i + 4 + leading_ws + offset)
          }
          deep_cache[inner_text] = compiled
          compiled
        }
      }
      remaining_nodes -= inner.node_count
      if remaining_nodes < 0 {
        raise PatternError(
          message="the pattern is too large (more than \{max_pattern_nodes} nodes)",
          offset=i,
        )
      }
      let end = close + 4
      while items.get(next_item) is Some({ offset, .. }) && offset < end {
        next_item += 1
      }
      copy(i)
      let index = placeholder("<...\{i}", Deep(inner, end - i))
      pieces.push(Placeholder(index~, readings=Lower))
      i = end
      copied = i
      previous_word = ""
      continue
    }
    if c == '.' && text.clamped_view(start=i, end=i + 3) == "..." {
      check_start(i)
      copy(i)
      if items.get(next_item) is Some({ offset, before, after, }) && offset == i {
        next_item += 1
        let index = placeholder("...item", ItemDots)
        pieces.push(Item(index~, before~, after~))
        i += 3
        copied = i
        previous_word = ""
        continue
      }
      let index = if text.clamped_view(end=i).trim_end(chars=" \t")
        is ([.., '\n'] | []) &&
        text.clamped_view(start=i + 3).trim_start(chars=" \t\r")
        is (['\n', ..] | []) {
        placeholder("...\n", LineDots)
      } else {
        placeholder("...", Dots)
      }
      pieces.push(Placeholder(index~, readings=Lower))
      i += 3
      copied = i
      previous_word = ""
      continue
    }
    if c == '$' && i + 1 < text.length() {
      let ellipsis = text.clamped_view(start=i + 1, end=i + 4) == "..."
      let start = if ellipsis { i + 4 } else { i + 1 }
      let end = metavariable_end(text, start)
      if end > start && !(end < text.length() && is_name_char(text[end])) {
        check_start(i)
        let name = text.clamped_view(start=i, end~).to_owned()
        let dotted = language.dotted_modules &&
          end + 1 < text.length() &&
          text[end] == '.' &&
          (is_name_char(text[end + 1]) || text[end + 1] == '$')
        let readings = if ellipsis {
          Lower
        } else if (name.has_suffix("_") && name.length() > 2) ||
          language.capitalized_after.contains(previous_word) {
          Upper
        } else if dotted {
          Either
        } else {
          Lower
        }
        copy(i)
        pieces.push(
          Placeholder(
            index=placeholder(
              if name == "$_" && !share_wildcards {
                "$_\{i}"
              } else {
                name
              },
              if ellipsis {
                EllipsisName(name)
              } else {
                Name(name)
              },
            ),
            readings~,
          ),
        )
        i = end
        copied = i
        previous_word = ""
        continue
      }
      if ellipsis ||
        (is_name_char(text[i + 1]) && !(i > 0 && is_operator(text[i - 1]))) {
        raise PatternError(
          message="invalid metavariable: the name must match [A-Z_][A-Z_0-9]*",
          offset=i,
        )
      }
    }
    if !(c is (' ' | '\t' | '\r' | '\n')) {
      previous_word = ""
    }
    i += 1
  }
  copy(text.length())
  { pieces, placeholders, }
}

///|
fn is_operator(c : UInt16) -> Bool {
  c
  is ('$'
  | '&'
  | '*'
  | '+'
  | '-'
  | '/'
  | '='
  | '>'
  | '@'
  | '^'
  | '|'
  | '%'
  | '<'
  | '!'
  | '~'
  | '?'
  | ':'
  | '.')
}

///|
/// The text to parse for a pattern: bit `n` of `upper` makes the `n`th
/// ambiguous metavariable a module, and those in `capitals` are capitalized.
fn Lexed::render(
  self : Lexed,
  ambiguous : Array[Int32],
  upper : Int32,
  capitals : Array[Int32],
) -> String {
  let text = StringBuilder()
  for piece in self.pieces {
    match piece {
      Copied(s) => text.write_string(s)
      Text(index~, ..) =>
        text.write_string("\"\{placeholder_prefix}\{index}_\"")
      Item(index~, before~, after~) =>
        text.write_string("\{before}\{placeholder_prefix}\{index}_\{after}")
      Placeholder(index~, readings~) => {
        let is_name = self.placeholders[index] is Name(_)
        let capital = is_name &&
          (
            (readings == Lower && capitals.contains(index)) ||
            readings == Upper ||
            (
              readings == Either &&
              ambiguous.search(index) is Some(bit) &&
              ((upper >> bit) & 1) == 1
            )
          )
        // A capitalized name still contains the lower-case prefix.
        if capital {
          text.write_string("M")
        }
        text.write_string("\{placeholder_prefix}\{index}_")
      }
    }
  }
  text.to_string()
}

///|
/// What a leaf of the parsed pattern stands for, if it contains a placeholder.
fn Lexed::placeholder_of(
  self : Lexed,
  text : String,
  kind : String,
) -> PatternNode? raise PatternError {
  if !text.contains(placeholder_prefix) {
    return None
  }
  for index, placeholder in self.placeholders {
    let name = "\{placeholder_prefix}\{index}_"
    if (text == "'" + name || text == "'M" + name) && placeholder is Name(name) {
      return Some(KindMetavariable(name, kind))
    }
    if text == name || text == "M" + name {
      return Some(
        match placeholder {
          Name(name) => Metavariable(name)
          EllipsisName(name) => EllipsisMetavariable(name)
          Dots | LineDots | ItemDots => Ellipsis
          Str(node) => node
          Deep(inner, _) => Deep(inner)
        },
      )
    }
  }
  raise PatternError(
    message="a metavariable or `...` is used inside a token",
    offset=0,
  )
}

///|
/// How far the line of an offset is indented.
fn indentation(tree : SyntaxTree, offset : Int32) -> Int32 {
  let line = tree.source.line(tree.source.position(offset).line)
  line.length() - line.trim_start(chars=" \t").length()
}

///|
/// Turn the tree of a pattern into the form the matcher uses.
fn build_pattern(
  language : Language,
  lexed : Lexed,
  tree : SyntaxTree,
  index : Int32,
) -> PatternNode raise PatternError {
  let node = tree.nodes[index]
  if node.text is Some(text) &&
    lexed.placeholder_of(text, node.kind) is Some(special) {
    // `(...)` is one parenthesized expression.
    if special is Ellipsis && node.outer_start < node.start {
      return Metavariable("$_")
    }
    return special
  }
  if lexed.item_name() is Some(name) &&
    node.children.get(0) is Some(first) &&
    tree.nodes[first].text == Some(name) {
    return Ellipsis
  }
  let children = node.children.map(i => build_pattern(language, lexed, tree, i))
  let nodes = node.children.map(i => tree.nodes[i])
  let ignored = language.optional_children
    .get_or_default(node.kind, [])
    .filter(name => !nodes.iter().any(child => child.was_kind(name)))
  let ignored_fields = language.optional_fields
    .get_or_default(node.kind, [])
    .filter(name => !nodes.iter().any(child => child.field == name))
  let unordered_kind = language.unordered_children.get(node.kind)
  let unordered = []
  let ordered = []
  for i, child in children {
    if Some(nodes[i].kind) == unordered_kind {
      // There can always be more of them.
      if !(child is Ellipsis) {
        unordered.push(child)
      }
    } else {
      ordered.push(child)
    }
  }
  let calls = language.calls
  let mut arguments = None
  if calls.calls.get(node.kind) is Some(callee) && children.length() >= callee {
    if children[0].is_ellipsis() {
      raise PatternError(
        message="`...` is applied like a function here; separate it from what follows, for example with `;`",
        offset=0,
      )
    }
    let labeled = []
    let positional = []
    // In parentheses it does not matter where the lines start.
    let bracketed = !nodes[callee - 1].named
    for i in callee..<children.length() {
      if children[i] is Ellipsis &&
        !bracketed &&
        lexed.placeholders.search_by(p => p is LineDots) is Some(at) &&
        nodes[i].text == Some("\{placeholder_prefix}\{at}_") &&
        indentation(tree, nodes[i].start) <= indentation(tree, node.start) {
        // Not indented like an argument, but a new line does not end an
        // expression.
        raise PatternError(
          message="`...` on a line of its own continues the expression before it; write `;;` before it, or indent it if it stands for arguments",
          offset=0,
        )
      }
      if children[i] is Tree(_) &&
        tree.labeled_argument(language, node.children[i])
        is Some({ label, value, optional, typed, .. }) {
        labeled.push(LabeledPattern::{
          label: build_pattern(language, lexed, tree, label),
          value: value.map(j => build_pattern(language, lexed, tree, j)),
          typed,
          optional,
        })
      } else {
        positional.push(children[i])
      }
    }
    arguments = Some({
      callee: children[:callee].to_owned(),
      positional,
      labeled,
      has_ellipsis: positional.iter().any(p => p.is_ellipsis()),
      records_rest: positional.iter().any(p => p is EllipsisMetavariable(_)),
    })
  }
  Tree({
    kind: node.kind,
    outer_kind: node.outer_kind,
    text: node.text,
    children: ordered,
    ignored,
    ignored_fields,
    // In `let $F $X ... = $E` there is a parameter already.
    nonempty_ellipsis: language.nonempty_ellipsis.contains(node.kind) &&
    ordered.length() > 1 &&
    ordered[1].is_ellipsis() &&
    !(ordered.length() > 2 && nodes[2].named),
    unordered,
    unordered_kind,
    arguments,
    is_constructor: calls.calls.contains(node.kind) &&
    nodes.get(0) is Some(callee) &&
    calls.constructors.contains(callee.outer_kind),
  })
}

///|
/// Whether the node was written as `kind`.
fn SyntaxNode::kind_is(
  self : SyntaxNode,
  language : Language,
  kind : String,
) -> Bool {
  self.kind == language.kind_classes.get_or_default(kind, kind)
}

///|
/// Whether the node is of this kind, or was before it was reduced to its only
/// child.
fn SyntaxNode::was_kind(self : SyntaxNode, kind : String) -> Bool {
  self.kind == kind || self.outer_kind == kind
}

///|
/// The name standing for every `...` that needs more than a name.
fn Lexed::item_name(self : Lexed) -> String? {
  self.placeholders
  .search_by(p => p is ItemDots)
  .map(index => "\{placeholder_prefix}\{index}_")
}

///|
/// Total syntax nodes used by `<... ...>` subpatterns in `self`.
fn Lexed::deep_node_count(self : Lexed) -> Int32 {
  let mut total = 0
  for placeholder in self.placeholders {
    if placeholder is Deep(inner, _) {
      total += inner.node_count
    }
  }
  total
}

///|
/// Parse one reading of a pattern. `None` when it is not valid code.
fn parse_reading(
  language : Language,
  lexed : Lexed,
  text : String,
  context : PatternContext,
  node_budget : Int32,
) -> (PatternRoot, Int32)? raise PatternError {
  guard SyntaxTree::parse_pattern(
      language,
      (language.pattern_grammar)(),
      @utf8.encode(text),
    )
    is Some(tree) else {
    return None
  }
  if !tree.errors.is_empty() ||
    tree.nodes.is_empty() ||
    language.foreign_kinds.iter().any(kind => tree.by_outer_kind.contains(kind)) {
    return None
  }
  for kind in language.fixed_names {
    for index in tree.by_outer_kind.get_or_default(kind, []) {
      if tree.nodes[index].text.unwrap_or("").contains(placeholder_prefix) {
        return None
      }
    }
  }
  let total_nodes = tree.nodes.length() + lexed.deep_node_count()
  if total_nodes > node_budget {
    raise PatternError(
      message="the pattern is too large (more than \{max_pattern_nodes} nodes)",
      offset=0,
    )
  }
  let index = match context.select {
    Whole => 0
    Body(kind) => {
      // The pattern must not end the block and start something else.
      guard tree.nodes[0].kind == kind &&
        tree.nodes[0].children.last() is Some(block) else {
        return None
      }
      let statements = tree.nodes[block].children.filter(i => {
        tree.nodes[i].named
      })
      match statements {
        [] => raise PatternError(message="the pattern is empty", offset=0)
        [index] => index
        _ =>
          return Some(
            (
              pattern_window(
                statements.map(i => build_pattern(language, lexed, tree, i)),
                whole_file=false,
              ),
              total_nodes,
            ),
          )
      }
    }
    Kind(kind) => {
      guard tree.nodes.search_by(node => node.kind == kind) is Some(index) else {
        return None
      }
      // Never leave out a part of the pattern.
      if tree.nodes[index].end <
        tree.source.trimmed_length() - @utf8.encode(context.suffix).length() {
        return None
      }
      index
    }
  }
  let node = tree.nodes[index]
  if node.children.is_empty() && node.text.unwrap_or("").is_empty() {
    raise PatternError(message="the pattern is empty", offset=0)
  }
  match build_pattern(language, lexed, tree, index) {
    Ellipsis | EllipsisMetavariable(_) =>
      raise PatternError(
        message="a pattern cannot be just an ellipsis",
        offset=0,
      )
    Tree(root) if language.sequences.contains(root.kind) &&
      node.children.iter().all(i => tree.nodes[i].named) =>
      Some(
        (
          pattern_window(
            root.children,
            whole_file=language.wrappers.contains(root.kind),
          ),
          total_nodes,
        ),
      )
    root => Some((One(root), total_nodes))
  }
}

///|
fn pattern_window(
  patterns : Array[PatternNode],
  whole_file~ : Bool,
) -> PatternRoot raise PatternError {
  if patterns.iter().all(child => child.is_ellipsis()) {
    raise PatternError(message="a pattern cannot be just an ellipsis", offset=0)
  }
  Window(patterns, whole_file~)
}

///|
/// The offset in the pattern of the first thing the parser rejects.
fn Lexed::error_offset(self : Lexed, language : Language) -> Int32 {
  let { prefix, suffix, .. } = language.contexts[0]
  let text = prefix + self.render([], 0, []) + suffix
  guard SyntaxTree::parse_pattern(
      language,
      (language.pattern_grammar)(),
      @utf8.encode(text),
    )
    is Some(tree) else {
    return 0
  }
  guard tree.errors.get(0) is Some((byte, _)) else { return 0 }
  let mut remaining = tree.source.text(0, byte).length() - prefix.length()
  if remaining < 0 {
    return 0
  }
  let mut offset = 0
  for piece in self.pieces {
    let (rendered, original) = match piece {
      Copied(s) => (s.length(), s.length())
      Text(index~, length~) =>
        ("\"\{placeholder_prefix}\{index}_\"".length(), length)
      Item(index~, before~, after~) =>
        ("\{before}\{placeholder_prefix}\{index}_\{after}".length(), 3)
      Placeholder(index~, readings~) => {
        let original = match self.placeholders[index] {
          Name(name) | EllipsisName(name) => name.length()
          Deep(_, length) => length
          _ => 3
        }
        let capital = if readings == Upper { 1 } else { 0 }
        ("\{placeholder_prefix}\{index}_".length() + capital, original)
      }
    }
    if remaining < rendered {
      return offset + (if remaining < original { remaining } else { original })
    }
    remaining -= rendered
    offset += original
  }
  offset
}

///|
fn ends_with_word(text : String, word : String) -> Bool {
  let text = text.trim_end()
  let before = text.length() - word.length()
  word.is_empty() ||
  (text.has_suffix(word) && (before == 0 || !is_word(text[before - 1])))
}

///|
/// The sets of metavariables to capitalize when a pattern is not valid
/// otherwise, small ones first: `$C ($X) -> $F $X` needs only `$C`.
fn Lexed::capital_choices(self : Lexed) -> Array[Array[Int32]] {
  let lower = []
  for piece in self.pieces {
    if piece is Placeholder(index~, readings=Lower) &&
      self.placeholders[index] is Name(_) &&
      !lower.contains(index) {
      lower.push(index)
    }
  }
  // Positions in `lower`, each set followed by those with one more.
  let choices : Array[Array[Int32]] = lower.mapi((i, _) => [i])
  let mut next = 0
  while next < choices.length() && choices.length() < max_capital_choices {
    let choice = choices[next]
    next += 1
    for i in (choice[choice.length() - 1] + 1)..<lower.length() {
      choices.push([..choice, i])
    }
  }
  choices.map(choice => choice.map(i => lower[i]))
}

///|
/// The metavariables that can be a module or a value.
fn Lexed::ambiguous(self : Lexed) -> Array[Int32] {
  let ambiguous = []
  for piece in self.pieces {
    if piece is Placeholder(index~, readings=Either) &&
      !ambiguous.contains(index) {
      ambiguous.push(index)
    }
  }
  ambiguous
}

///|
/// Compile a pattern.
pub fn Pattern::compile(
  language : Language,
  text : String,
) -> Pattern raise PatternError {
  compile_pattern(language, text, 0, max_pattern_nodes, Map([]))
}

///|
fn compile_pattern(
  language : Language,
  text : String,
  deep_depth : Int32,
  node_budget : Int32,
  deep_cache : Map[String, Pattern],
) -> Pattern raise PatternError {
  let mut share_wildcards = false
  let mut lexed = lex_pattern(
    language, text, share_wildcards, deep_depth, node_budget, deep_cache,
  )
  let mut ambiguous = lexed.ambiguous()
  if ambiguous.length() > max_ambiguous_metavariables {
    share_wildcards = true
    lexed = lex_pattern(
      language, text, share_wildcards, deep_depth, node_budget, deep_cache,
    )
    ambiguous = lexed.ambiguous()
  }
  if ambiguous.length() > max_ambiguous_metavariables {
    raise PatternError(
      message="more than \{max_ambiguous_metavariables} metavariables followed by `.` in one pattern",
      offset=0,
    )
  }
  let roots = []
  let mut node_count = 0
  for context in language.contexts {
    if !ends_with_word(text, context.after) ||
      !text.trim_start().has_prefix(context.before) {
      continue
    }
    let lexed = if context.prefix == "" && context.suffix == "" {
      lexed
    } else {
      lex_pattern(
        language,
        context.prefix + text + context.suffix,
        share_wildcards,
        deep_depth,
        node_budget,
        deep_cache,
      )
    }
    let seen = []
    for upper in 0..<(1 << ambiguous.length()) {
      let reading = lexed.render(ambiguous, upper, [])
      if !seen.contains(reading) {
        seen.push(reading)
        if parse_reading(language, lexed, reading, context, node_budget)
          is Some((root, count)) {
          roots.push(root)
          if count > node_count {
            node_count = count
          }
        }
      }
    }
    if roots.is_empty() {
      let mut tried = 0
      // `$C (x)` in a position where only a capitalized name is possible.
      for capitals in lexed.capital_choices() {
        if tried > max_tried_text {
          break
        }
        for upper in 0..<(1 << ambiguous.length()) {
          let reading = lexed.render(ambiguous, upper, capitals)
          tried += reading.length()
          if parse_reading(language, lexed, reading, context, node_budget)
            is Some((root, count)) {
            roots.push(root)
            if count > node_count {
              node_count = count
            }
          }
        }
        if !roots.is_empty() {
          break
        }
      }
    }
    if !roots.is_empty() {
      break
    }
  }
  if roots.is_empty() {
    raise PatternError(
      message="the pattern is not valid \{language.name} code",
      offset=lexed.error_offset(language),
    )
  }
  let metavariables = []
  for placeholder in lexed.placeholders {
    match placeholder {
      Name(name) | EllipsisName(name) | Str(StringMetavariable(name)) =>
        if name != "$_" && !metavariables.contains(name) {
          metavariables.push(name)
        }
      Deep(inner, _) =>
        for name in inner.metavariables {
          if !metavariables.contains(name) {
            metavariables.push(name)
          }
        }
      _ => ()
    }
  }
  let required = roots.map(root => {
    let texts = []
    match root {
      One(node) => node.required_texts(texts)
      Window(nodes, ..) =>
        for node in nodes {
          node.required_texts(texts)
        }
    }
    texts
  })
  { text, metavariables, roots, required, node_count, }
}

///|
/// Collect the texts of the leaves that code must have to match.
fn PatternNode::required_texts(
  self : PatternNode,
  texts : Array[String],
) -> Unit {
  if self is Deep(inner) {
    if inner.required.get(0) is Some(first) {
      for text in first {
        if inner.required.iter().all(req => req.contains(text)) &&
          !texts.contains(text) {
          texts.push(text)
        }
      }
    }
    return
  }
  guard self is Tree(tree) else { return }
  if tree.text is Some(text) && !texts.contains(text) {
    texts.push(text)
  }
  if tree.arguments is Some(arguments) {
    // Without the `:` of labelled arguments: `~x` matches `~x:$X`.
    for child in arguments.callee {
      child.required_texts(texts)
    }
    for argument in arguments.positional {
      argument.required_texts(texts)
    }
    for argument in arguments.labeled {
      argument.label.required_texts(texts)
      if argument.value is Some(value) {
        value.required_texts(texts)
      }
    }
    return
  }
  for child in tree.children {
    child.required_texts(texts)
  }
  for child in tree.unordered {
    child.required_texts(texts)
  }
}
