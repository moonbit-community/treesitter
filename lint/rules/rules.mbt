// Semgrep rule files. Whatever this linter cannot honour is an error: a rule
// that silently lost a condition would report wrong findings.

///|
/// Something wrong with a rule file.
#derive(Eq, Debug)
pub(all) struct RuleError {
  /// The rule, when the problem is in one with an id.
  rule_id : String?
  location : Location
  message : String
}

///|
/// The content of a rule file.
pub(all) struct RuleFile {
  rules : Array[@lint.Rule]
  errors : Array[RuleError]
  /// The ids of the rules for other languages only.
  skipped : Array[String]
}

///|
/// How deep the operators of a rule can be nested.
let max_formula_depth = 50

///|
/// How many operators a rule can have, aliases expanded.
let max_formulas = 10000

///|
/// Load the rules in the text of a YAML file for the given languages. A rule
/// with an error does not prevent the others from being loaded.
pub fn load(text : String, languages : Array[@lint.Language]) -> RuleFile {
  let file = { rules: [], errors: [], skipped: [], }
  let items = rule_nodes(text) catch {
    LoadError(message, location) => {
      file.errors.push({ rule_id: None, location, message, })
      return file
    }
  }
  let ids : Map[String, Unit] = Map([])
  for item in items {
    let mut rule_id = None
    try {
      let entries = item.entries("a rule")
      let id = required(entries, "id", item)
      let name = id.text("`id`")
      if name.is_empty() ||
        !name
        .iter()
        .all(c => c is ('a'..<='z' | 'A'..<='Z' | '0'..<='9' | '.' | '_' | '-')) {
        raise LoadError(
          "invalid rule id `\{name}`: only letters, digits, `.`, `_` and `-` are allowed",
          id.location,
        )
      }
      rule_id = Some(name)
      if ids.contains(name) {
        raise LoadError("duplicate rule id", id.location)
      }
      ids[name] = ()
      // Rules for other languages may use anything.
      let targets = rule_languages(
        required(entries, "languages", item),
        languages,
      )
      if targets.is_empty() {
        file.skipped.push(name)
        continue
      }
      for language in targets {
        file.rules.push(load_rule(item, entries, name, language))
      }
    } catch {
      LoadError(message, location) =>
        file.errors.push({ rule_id, location, message, })
    }
  }
  file
}

///|
fn rule_nodes(text : String) -> Array[Node] raise LoadError {
  let start = { line: 1, column: 1, }
  let documents = parse_yaml(text)
  guard documents is [document] else {
    raise LoadError(
      if documents.is_empty() {
        "the file is empty"
      } else {
        "expected one YAML document"
      },
      start,
    )
  }
  let mut rules = None
  for entry in document.entries("a rule file") {
    match entry.0 {
      "rules" => rules = Some(entry.1)
      key => raise LoadError("unknown key `\{key}` next to `rules`", entry.2)
    }
  }
  guard rules is Some(rules) else {
    raise LoadError("missing key `rules`", document.location)
  }
  rules.items("`rules`")
}

///|
fn required(
  entries : Array[(String, Node, Location)],
  key : String,
  parent : Node,
) -> Node raise LoadError {
  for entry in entries {
    if entry.0 == key {
      return entry.1
    }
  }
  raise LoadError("missing key `\{key}`", parent.location)
}

///|
fn rule_languages(
  node : Node,
  languages : Array[@lint.Language],
) -> Array[@lint.Language] raise LoadError {
  let names = node.items("`languages`")
  if names.is_empty() {
    raise LoadError("`languages` is empty", node.location)
  }
  let names = names.map(name => name.text("a language"))
  languages.filter(language => names.iter().any(name => language.is_named(name)))
}

///|
fn load_rule(
  item : Node,
  entries : Array[(String, Node, Location)],
  id : String,
  language : @lint.Language,
) -> @lint.Rule raise LoadError {
  let message = required(entries, "message", item).text("`message`")
  let severity = load_severity(required(entries, "severity", item))
  let mut metadata = Json::empty_object()
  let mut fix = None
  let mut formula = None
  let mut paths = @lint.PathFilter::all()
  for entry in entries {
    let (key, node, location) = entry
    match key {
      "id" | "message" | "severity" | "languages" => ()
      "metadata" => {
        ignore(node.entries("`metadata`"))
        metadata = node.to_json_value(Ref(0), 0)
      }
      "fix" => {
        let text = node.text("`fix`")
        // The end of a block scalar is not part of the code.
        fix = Some(text.trim_end(chars="\n").to_owned())
      }
      "paths" => paths = load_paths(node)
      "mode" => {
        let mode = node.text("`mode`")
        if mode != "search" {
          raise LoadError(
            "`mode: \{mode}` is not supported: only syntactic search is",
            location,
          )
        }
      }
      "pattern" | "patterns" | "pattern-either" => {
        if formula is Some(_) {
          raise LoadError(
            "only one of `pattern`, `patterns` and `pattern-either` is allowed in a rule",
            location,
          )
        }
        formula = Some(load_formula(key, node, location, language, 0, Ref(0)))
      }
      "pattern-not"
      | "pattern-inside"
      | "pattern-not-inside"
      | "metavariable-regex" =>
        raise LoadError("`\{key}` is only allowed under `patterns`", location)
      _ => raise unsupported(key, location)
    }
  }
  guard formula is Some(formula) else {
    raise LoadError(
      "missing one of `pattern`, `patterns` and `pattern-either`",
      item.location,
    )
  }
  { id, message, severity, language, formula, fix, metadata, paths, }
}

///|
fn load_paths(node : Node) -> @lint.PathFilter raise LoadError {
  let paths = @lint.PathFilter::all()
  for entry in node.entries("`paths`") {
    let (key, value, location) = entry
    let globs = match key {
      "include" => paths.include_
      "exclude" => paths.exclude
      _ => raise LoadError("unknown key `\{key}` in `paths`", location)
    }
    for item in value.items("`\{key}`") {
      match @lint.PathGlob::new(item.text("a path pattern")) {
        Ok(glob) => globs.push(glob)
        Err(message) => raise LoadError(message, item.location)
      }
    }
  }
  paths
}

///|
fn load_severity(node : Node) -> @lint.Severity raise LoadError {
  match node.text("`severity`") {
    "INFO" => Info
    "WARNING" => Warning
    "ERROR" => Error
    "LOW" => Low
    "MEDIUM" => Medium
    "HIGH" => High
    "CRITICAL" => Critical
    other =>
      raise LoadError(
        "unknown severity `\{other}`: expected INFO, WARNING, ERROR, LOW, MEDIUM, HIGH or CRITICAL",
        node.location,
      )
  }
}

///|
/// The keys of Semgrep rules that this linter knows it does not support.
let unsupported_keys : ReadOnlyArray[String] = [
  "pattern-regex", "pattern-not-regex", "pattern-sources", "pattern-sinks", "pattern-sanitizers",
  "pattern-propagators", "pattern-where-python", "focus-metavariable", "metavariable-pattern",
  "metavariable-comparison", "metavariable-type", "metavariable-analysis", "metavariable-name",
  "options", "fix-regex", "min-version", "max-version", "match", "taint", "join",
  "extract", "equivalences", "validators", "r2c-internal-project-depends-on", "product",
  "interfile",
]

///|
fn unsupported(key : String, location : Location) -> LoadError {
  LoadError(
    if unsupported_keys.contains(key) {
      "`\{key}` is not supported"
    } else {
      "unknown key `\{key}`"
    },
    location,
  )
}

///|
fn count_operator(
  count : Ref[Int32],
  location : Location,
) -> Unit raise LoadError {
  count.val += 1
  if count.val > max_formulas {
    raise LoadError("the rule has too many patterns", location)
  }
}

///|
/// Load the operator `key`. Negations and conditions are handled by
/// `patterns`, the only place where they mean something.
fn load_formula(
  key : String,
  node : Node,
  location : Location,
  language : @lint.Language,
  depth : Int32,
  count : Ref[Int32],
) -> @lint.Formula raise LoadError {
  count_operator(count, location)
  if depth > max_formula_depth {
    raise LoadError("the patterns are nested too deeply", location)
  }
  match key {
    "pattern" => Pattern(load_pattern(node, language))
    "pattern-inside" => Inside(load_pattern(node, language))
    "pattern-either" => {
      let formulas = []
      for item in node.items("`pattern-either`") {
        let (key, value, location) = operator(item, "`pattern-either`")
        formulas.push(
          load_formula(key, value, location, language, depth + 1, count),
        )
      }
      if formulas.is_empty() {
        raise LoadError("`pattern-either` is empty", location)
      }
      Either(formulas)
    }
    "patterns" => load_all(node, location, language, depth, count)
    "pattern-not" | "pattern-not-inside" | "metavariable-regex" =>
      raise LoadError(
        "`\{key}` is only allowed directly under `patterns`",
        location,
      )
    _ => raise unsupported(key, location)
  }
}

///|
/// The only key of an item of `patterns` or `pattern-either`.
fn operator(
  item : Node,
  parent : String,
) -> (String, Node, Location) raise LoadError {
  match item.entries("an item of \{parent}") {
    [entry] => entry
    [] => raise LoadError("empty item in \{parent}", item.location)
    [_, second, ..] =>
      raise LoadError(
        "an item of \{parent} must have one key; is a `-` missing before `\{second.0}`?",
        second.2,
      )
  }
}

///|
fn load_all(
  node : Node,
  location : Location,
  language : @lint.Language,
  depth : Int32,
  count : Ref[Int32],
) -> @lint.Formula raise LoadError {
  let positive : Array[@lint.Formula] = []
  let negative : Array[@lint.Formula] = []
  let conditions = []
  for item in node.items("`patterns`") {
    let (key, value, location) = operator(item, "`patterns`")
    if key is ("pattern-not" | "pattern-not-inside" | "metavariable-regex") {
      count_operator(count, location)
    }
    match key {
      "pattern-not" => negative.push(Pattern(load_pattern(value, language)))
      "pattern-not-inside" =>
        negative.push(Inside(load_pattern(value, language)))
      "metavariable-regex" => conditions.push((load_condition(value), location))
      _ =>
        positive.push(
          load_formula(key, value, location, language, depth + 1, count),
        )
    }
  }
  if positive.is_empty() {
    raise LoadError(
      "`patterns` needs at least one of `pattern`, `pattern-inside`, `pattern-either` and `patterns`",
      location,
    )
  }
  for condition in conditions {
    let name = condition.0.metavariable
    if !positive.iter().any(formula => binds(formula, name)) {
      raise LoadError(
        "`metavariable-regex` is about `\{name}`, which no pattern next to it binds",
        condition.1,
      )
    }
  }
  All(positive~, negative~, conditions=conditions.map(c => c.0))
}

///|
/// Whether some match of the formula binds the metavariable.
fn binds(formula : @lint.Formula, name : String) -> Bool {
  match formula {
    Pattern(pattern) | Inside(pattern) => pattern.metavariables.contains(name)
    Either(formulas) => formulas.iter().any(f => binds(f, name))
    All(positive~, ..) => positive.iter().any(f => binds(f, name))
  }
}

///|
fn load_condition(node : Node) -> @lint.MetavariableRegex raise LoadError {
  let entries = node.entries("`metavariable-regex`")
  for entry in entries {
    if !(entry.0 is ("metavariable" | "regex")) {
      raise unsupported(entry.0, entry.2)
    }
  }
  let regex = required(entries, "regex", node)
  match
    @lint.MetavariableRegex::new(
      required(entries, "metavariable", node).text("`metavariable`"),
      regex.text("`regex`"),
    ) {
    Ok(condition) => condition
    Err(message) => raise LoadError(message, regex.location)
  }
}

///|
fn load_pattern(
  node : Node,
  language : @lint.Language,
) -> @lint.Pattern raise LoadError {
  let text = node.text("a pattern")
  @lint.Pattern::compile(language, text) catch {
    PatternError(message~, offset~) => {
      let before = text.clamped_view(end=offset).to_owned()
      let lines = before.iter().filter(c => c == '\n').count()
      // Only literal blocks keep the lines of the file.
      let location = if node.value is Scalar(_, Literal) {
        // The location is that of the first line that is not empty.
        let empty = text.iter().take_while(c => c == '\n').count()
        { ..node.location, line: node.location.line - empty + lines, }
      } else {
        node.location
      }
      let line = text.split("\n").drop(lines).next().unwrap_or("")
      raise LoadError("invalid pattern: \{message}, in `\{line}`", location)
    }
  }
}
