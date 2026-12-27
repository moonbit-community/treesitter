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
/// `embedded_languages`, when provided, is used to resolve `language:` inside
/// `metavariable-pattern` independently of top-level `languages:` filtering.
pub fn load(
  text : String,
  languages : Array[@lint.Language],
  embedded_languages? : Array[@lint.Language],
) -> RuleFile {
  let embedded = match embedded_languages {
    Some(extra) => [..languages, ..extra]
    None => languages
  }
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
      let compiled : Array[@lint.Rule] = []
      for language in targets {
        compiled.push(load_rule(item, entries, name, language, embedded))
      }
      file.rules.append(compiled)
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
  languages : Array[@lint.Language],
) -> @lint.Rule raise LoadError {
  for entry in entries {
    if entry.0 == "mode" {
      let mode = entry.1.text("`mode`")
      if mode == "taint" {
        return load_taint_rule(item, entries, id, language, languages, entry.2)
      }
      if mode != "search" {
        raise LoadError(
          "`mode: \{mode}` is not supported: expected `search` or `taint`",
          entry.2,
        )
      }
    }
  }
  let message = required(entries, "message", item).text("`message`")
  let severity = load_severity(required(entries, "severity", item))
  let mut metadata = Json::empty_object()
  let mut fix = None
  let mut fix_regex : @lint.FixRegex? = None
  let mut formula = None
  let mut paths = @lint.PathFilter::all()
  for entry in entries {
    let (key, node, location) = entry
    match key {
      "id" | "message" | "severity" | "languages" | "mode" => ()
      "metadata" => {
        ignore(node.entries("`metadata`"))
        metadata = node.to_json_value(Ref(0), 0)
      }
      "fix" => {
        if fix_regex is Some(_) {
          raise LoadError(
            "cannot specify both `fix` and `fix-regex` in one rule", location,
          )
        }
        let text = node.text("`fix`")
        // The end of a block scalar is not part of the code.
        fix = Some(text.trim_end(chars="\n").to_owned())
      }
      "fix-regex" => {
        if fix is Some(_) {
          raise LoadError(
            "cannot specify both `fix` and `fix-regex` in one rule", location,
          )
        }
        fix_regex = Some(load_fix_regex(node))
      }
      "paths" => paths = load_paths(node)
      "pattern" | "patterns" | "pattern-either" | "pattern-regex" => {
        if formula is Some(_) {
          raise LoadError(
            "only one of `pattern`, `patterns`, `pattern-either` and `pattern-regex` is allowed in a rule",
            location,
          )
        }
        formula = Some(
          load_formula(
            key,
            node,
            location,
            language,
            languages,
            0,
            Ref(0),
            false,
            false,
          ),
        )
      }
      "pattern-sources"
      | "pattern-sinks"
      | "pattern-sanitizers"
      | "pattern-propagators" =>
        raise LoadError(
          "`\{key}` is only allowed under `mode: taint`",
          location,
        )
      "pattern-not"
      | "pattern-inside"
      | "pattern-not-inside"
      | "pattern-not-regex"
      | "metavariable-regex"
      | "metavariable-comparison"
      | "metavariable-pattern"
      | "focus-metavariable" =>
        raise LoadError("`\{key}` is only allowed under `patterns`", location)
      _ => raise unsupported(key, location)
    }
  }
  guard formula is Some(formula) else {
    raise LoadError(
      "missing one of `pattern`, `patterns`, `pattern-either` and `pattern-regex`",
      item.location,
    )
  }
  {
    id,
    message,
    severity,
    language,
    body: Search(formula),
    fix,
    fix_regex,
    metadata,
    paths,
  }
}

///|
fn load_fix_regex(node : Node) -> @lint.FixRegex raise LoadError {
  let entries = node.entries("`fix-regex`")
  for entry in entries {
    if !(entry.0 is ("regex" | "replacement" | "count")) {
      raise unsupported(entry.0, entry.2)
    }
  }
  let regex_node = required(entries, "regex", node)
  let replacement_node = required(entries, "replacement", node)
  let count = match entries.iter().find_first(e => e.0 == "count") {
    Some((_, count_node, _)) => {
      let text = count_node.text("`count`").trim().to_owned()
      let n = @string.parse_int(text) catch {
        _ =>
          raise LoadError(
            "`count` in `fix-regex` must be a non-negative integer",
            count_node.location,
          )
      }
      if n < 0 {
        raise LoadError(
          "`count` in `fix-regex` cannot be negative",
          count_node.location,
        )
      }
      n
    }
    None => 0
  }
  match
    @lint.FixRegex::new(
      regex_node.text("`regex`"),
      replacement_node.text("`replacement`"),
      count~,
    ) {
    Ok(fr) => fr
    Err(message) => raise LoadError(message, regex_node.location)
  }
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
  "pattern-where-python", "metavariable-type", "metavariable-analysis", "metavariable-name",
  "options", "min-version", "max-version", "match", "taint", "join", "extract", "equivalences",
  "validators", "r2c-internal-project-depends-on", "product", "interfile",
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
  languages : Array[@lint.Language],
  depth : Int32,
  count : Ref[Int32],
  allow_only_negative : Bool,
  regex_only : Bool,
) -> @lint.Formula raise LoadError {
  count_operator(count, location)
  if depth > max_formula_depth {
    raise LoadError("the patterns are nested too deeply", location)
  }
  match key {
    "pattern" => {
      if regex_only {
        raise LoadError(
          "`language: generic` only supports `pattern-regex` and `pattern-not-regex`",
          location,
        )
      }
      Pattern(load_pattern(node, language))
    }
    "pattern-inside" => {
      if regex_only {
        raise LoadError(
          "`language: generic` only supports `pattern-regex` and `pattern-not-regex`",
          location,
        )
      }
      Inside(load_pattern(node, language))
    }
    "pattern-regex" => Regex(load_pattern_regex(node))
    "pattern-either" => {
      let formulas = []
      for item in node.items("`pattern-either`") {
        let (key, value, location) = operator(item, "`pattern-either`")
        formulas.push(
          load_formula(
            key,
            value,
            location,
            language,
            languages,
            depth + 1,
            count,
            false,
            regex_only,
          ),
        )
      }
      if formulas.is_empty() {
        raise LoadError("`pattern-either` is empty", location)
      }
      Either(formulas)
    }
    "patterns" =>
      load_all(
        node, location, language, languages, depth, count, allow_only_negative, regex_only,
      )
    "pattern-not"
    | "pattern-not-inside"
    | "pattern-not-regex"
    | "metavariable-regex"
    | "metavariable-pattern"
    | "focus-metavariable" =>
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
fn is_valid_metavariable(name : String) -> Bool {
  if !name.has_prefix("$") {
    return false
  }
  let start = if name.has_prefix("$...") { 4 } else { 1 }
  if start >= name.length() {
    return false
  }
  let first = name[start]
  if !(first is ('A'..<='Z' | '_')) {
    return false
  }
  for i in (start + 1)..<name.length() {
    if !(name[i] is ('A'..<='Z' | '0'..<='9' | '_')) {
      return false
    }
  }
  name != "$_"
}

///|
fn load_focus(node : Node) -> Array[String] raise LoadError {
  let names = match node.value {
    Sequence(_) => {
      let items = node.items("`focus-metavariable`")
      if items.is_empty() {
        raise LoadError("`focus-metavariable` is empty", node.location)
      }
      items.map(item => item.text("a metavariable"))
    }
    _ => [node.text("`focus-metavariable`")]
  }
  for name in names {
    if !is_valid_metavariable(name) {
      raise LoadError(
        "invalid metavariable `\{name}` in `focus-metavariable`",
        node.location,
      )
    }
  }
  names
}

///|
fn load_pattern_regex(node : Node) -> @lint.PatternRegex raise LoadError {
  let source = node.text("a regular expression")
  match @lint.PatternRegex::new(source) {
    Ok(regex) => regex
    Err(message) => raise LoadError(message, node.location)
  }
}

///|
fn load_metavariable_pattern(
  node : Node,
  language : @lint.Language,
  languages : Array[@lint.Language],
  depth : Int32,
  count : Ref[Int32],
) -> @lint.MetavariablePattern raise LoadError {
  let entries = node.entries("`metavariable-pattern`")
  let metavariable_node = required(entries, "metavariable", node)
  let metavariable = metavariable_node.text("`metavariable`")
  if !is_valid_metavariable(metavariable) {
    raise LoadError(
      "invalid metavariable `\{metavariable}` in `metavariable-pattern`",
      metavariable_node.location,
    )
  }
  let mut target_language : @lint.Language? = None
  let mut language_name : String? = None
  let mut regex_only = false
  let mut formula_entry : (String, Node, Location)? = None
  for entry in entries {
    let (key, value, location) = entry
    match key {
      "metavariable" => ()
      "language" => {
        let name = value.text("`language`")
        if name.to_lower() == "generic" {
          regex_only = true
        } else {
          guard languages.iter().find_first(l => l.is_named(name))
            is Some(found) else {
            raise LoadError(
              "unknown language `\{name}` in `metavariable-pattern`",
              value.location,
            )
          }
          target_language = Some(found)
          language_name = Some(name)
        }
      }
      "pattern" | "patterns" | "pattern-either" | "pattern-regex" => {
        if formula_entry is Some(_) {
          raise LoadError(
            "only one of `pattern`, `patterns`, `pattern-either` and `pattern-regex` is allowed in `metavariable-pattern`",
            location,
          )
        }
        formula_entry = Some((key, value, location))
      }
      _ => raise unsupported(key, location)
    }
  }
  guard formula_entry is Some((key, value, location)) else {
    raise LoadError(
      "missing one of `pattern`, `patterns`, `pattern-either` and `pattern-regex` in `metavariable-pattern`",
      node.location,
    )
  }
  let compile_language = target_language.unwrap_or(language)
  let formula = load_formula(
    key,
    value,
    location,
    compile_language,
    languages,
    depth + 1,
    count,
    true,
    regex_only,
  )
  { metavariable, language: target_language, language_name, formula, }
}

///|
fn load_all(
  node : Node,
  location : Location,
  language : @lint.Language,
  languages : Array[@lint.Language],
  depth : Int32,
  count : Ref[Int32],
  allow_only_negative : Bool,
  regex_only : Bool,
) -> @lint.Formula raise LoadError {
  let positive : Array[@lint.Formula] = []
  let negative : Array[@lint.Formula] = []
  let negative_regexes : Array[@lint.PatternRegex] = []
  let conditions = []
  let comparisons : Array[(@lint.MetavariableComparison, Location)] = []
  let metavariable_patterns : Array[(@lint.MetavariablePattern, Location)] = []
  let focus : Array[(Array[String], Location)] = []
  for item in node.items("`patterns`") {
    let (key, value, location) = operator(item, "`patterns`")
    if key
      is ("pattern-not"
      | "pattern-not-inside"
      | "pattern-not-regex"
      | "metavariable-regex"
      | "metavariable-comparison"
      | "metavariable-pattern"
      | "focus-metavariable") {
      count_operator(count, location)
    }
    match key {
      "pattern-not" => {
        if regex_only {
          raise LoadError(
            "`language: generic` only supports `pattern-regex` and `pattern-not-regex`",
            location,
          )
        }
        negative.push(Pattern(load_pattern(value, language)))
      }
      "pattern-not-inside" => {
        if regex_only {
          raise LoadError(
            "`language: generic` only supports `pattern-regex` and `pattern-not-regex`",
            location,
          )
        }
        negative.push(Inside(load_pattern(value, language)))
      }
      "pattern-not-regex" => negative_regexes.push(load_pattern_regex(value))
      "metavariable-regex" => conditions.push((load_condition(value), location))
      "metavariable-comparison" =>
        comparisons.push((load_comparison(value), location))
      "metavariable-pattern" =>
        metavariable_patterns.push(
          (
            load_metavariable_pattern(
              value,
              language,
              languages,
              depth + 1,
              count,
            ),
            location,
          ),
        )
      "focus-metavariable" => focus.push((load_focus(value), location))
      _ =>
        positive.push(
          load_formula(
            key,
            value,
            location,
            language,
            languages,
            depth + 1,
            count,
            false,
            regex_only,
          ),
        )
    }
  }
  if positive.is_empty() &&
    !(allow_only_negative &&
    (
      !negative.is_empty() ||
      !negative_regexes.is_empty() ||
      !conditions.is_empty() ||
      !comparisons.is_empty() ||
      !metavariable_patterns.is_empty()
    )) {
    raise LoadError(
      "`patterns` needs at least one of `pattern`, `pattern-inside`, `pattern-either`, `patterns` and `pattern-regex`",
      location,
    )
  }
  fn is_bound(name : String) -> Bool {
    positive.iter().any(formula => binds(formula, name)) ||
    metavariable_patterns.iter().any(mp => binds(mp.0.formula, name))
  }

  // Topologically order `metavariable-pattern` conditions so a condition on a
  // metavariable bound by a sibling `metavariable-pattern` runs after its
  // provider (distinguishing guaranteed positive bindings from conditional ones
  // in `pattern-either`), and reject cycles or unbound metavariables.
  let ordered_mps : Array[@lint.MetavariablePattern] = []
  let placed = Array::make(metavariable_patterns.length(), false)
  fn has_pending_exclusion_dep(idx : Int32) -> Bool {
    let entry = metavariable_patterns[idx]
    let extra_deps : Array[String] = []
    collect_unbound_check_deps(entry.0.formula, [], extra_deps)
    for dep in extra_deps {
      if positive.iter().any(formula => always_binds(formula, dep)) {
        continue
      }
      for j, other in metavariable_patterns {
        if j != idx && !placed[j] && binds(other.0.formula, dep) {
          return true
        }
      }
    }
    false
  }

  let mut progress = true
  while progress && ordered_mps.length() < metavariable_patterns.length() {
    progress = false
    // Prefer conditions whose target is guaranteed by `positive` or has no
    // unplaced sibling provider, and whose exclusions/checks have no unplaced
    // sibling provider.
    for i, entry in metavariable_patterns {
      if placed[i] {
        continue
      }
      let name = entry.0.metavariable
      let has_provider = positive.iter().any(formula => binds(formula, name)) ||
        ordered_mps.iter().any(prev => binds(prev.formula, name))
      if !has_provider {
        continue
      }
      let always_from_positive = positive
        .iter()
        .any(formula => always_binds(formula, name))
      let mut pending_sibling_provider = false
      for j, other in metavariable_patterns {
        if j != i &&
          !placed[j] &&
          !always_from_positive &&
          binds(other.0.formula, name) {
          pending_sibling_provider = true
          break
        }
      }
      if !pending_sibling_provider && has_pending_exclusion_dep(i) {
        pending_sibling_provider = true
      }
      if !pending_sibling_provider {
        placed[i] = true
        ordered_mps.push(entry.0)
        progress = true
      }
    }
    // If remaining conditions mutually depend on conditional positive bindings
    // across `pattern-either` branches (without cyclic exclusion dependencies),
    // place one that `positive` or already-placed conditions can bind; per-range
    // scheduling resolves the branch order at runtime.
    if !progress {
      for i, entry in metavariable_patterns {
        if placed[i] || has_pending_exclusion_dep(i) {
          continue
        }
        let name = entry.0.metavariable
        let ready = positive.iter().any(formula => binds(formula, name)) ||
          ordered_mps.iter().any(prev => binds(prev.formula, name))
        if ready {
          placed[i] = true
          ordered_mps.push(entry.0)
          progress = true
          break
        }
      }
    }
  }
  for i, entry in metavariable_patterns {
    if !placed[i] {
      let name = entry.0.metavariable
      let has_cycle = has_pending_exclusion_dep(i) ||
        metavariable_patterns
        .iter()
        .any(other => {
          other.0.metavariable != name && binds(other.0.formula, name)
        })
      raise LoadError(
        if has_cycle {
          "cyclic `metavariable-pattern` dependency involving `\{name}`"
        } else {
          "`metavariable-pattern` is about `\{name}`, which no pattern next to it binds"
        },
        entry.1,
      )
    }
  }
  for condition in conditions {
    let name = condition.0.metavariable
    if !is_bound(name) {
      raise LoadError(
        "`metavariable-regex` is about `\{name}`, which no pattern next to it binds",
        condition.1,
      )
    }
  }
  for comp in comparisons {
    for name in comp.0.metavariables {
      if !is_bound(name) {
        raise LoadError(
          "`metavariable-comparison` is about `\{name}`, which no pattern next to it binds",
          comp.1,
        )
      }
    }
  }
  for entry in focus {
    for name in entry.0 {
      if !is_bound(name) {
        raise LoadError(
          "`focus-metavariable` is about `\{name}`, which no pattern next to it binds",
          entry.1,
        )
      }
    }
  }
  All(
    positive~,
    negative~,
    negative_regexes~,
    conditions=conditions.map(c => c.0),
    comparisons=comparisons.map(c => c.0),
    metavariable_patterns=ordered_mps,
    focus=focus.map(f => f.0),
  )
}

///|
/// Whether some match of the formula binds the metavariable.
fn binds(formula : @lint.Formula, name : String) -> Bool {
  match formula {
    Pattern(pattern) | Inside(pattern) => pattern.metavariables.contains(name)
    Regex(_) => false
    Either(formulas) => formulas.iter().any(f => binds(f, name))
    All(positive~, metavariable_patterns~, ..) =>
      positive.iter().any(f => binds(f, name)) ||
      metavariable_patterns.iter().any(mp => binds(mp.formula, name))
  }
}

///|
/// Collect metavariables referenced by exclusions, `metavariable-regex`,
/// `metavariable-pattern`, or `focus-metavariable` inside `formula` that are
/// NOT guaranteed to be bound in the enclosing branch.
fn collect_unbound_check_deps(
  formula : @lint.Formula,
  bound_here : Array[String],
  out : Array[String],
) -> Unit {
  fn add_if_unbound(name : String, bound : Array[String]) {
    if !bound.contains(name) && !out.contains(name) {
      out.push(name)
    }
  }

  fn collect_all_names(f : @lint.Formula, bound : Array[String]) {
    match f {
      Pattern(p) | Inside(p) =>
        for name in p.metavariables {
          add_if_unbound(name, bound)
        }
      Regex(_) => ()
      Either(fs) => fs.each(sub => collect_all_names(sub, bound))
      All(
        positive~,
        negative~,
        negative_regexes=_,
        conditions~,
        comparisons~,
        metavariable_patterns~,
        focus~,
      ) => {
        positive.each(sub => collect_all_names(sub, bound))
        negative.each(sub => collect_all_names(sub, bound))
        for c in conditions {
          add_if_unbound(c.metavariable, bound)
        }
        for comp in comparisons {
          comp.metavariables.each(name => add_if_unbound(name, bound))
        }
        for mp in metavariable_patterns {
          add_if_unbound(mp.metavariable, bound)
          collect_all_names(mp.formula, bound)
        }
        for group in focus {
          group.each(name => add_if_unbound(name, bound))
        }
      }
    }
  }

  fn collect_guaranteed_binds(f : @lint.Formula, target : Array[String]) {
    match f {
      Pattern(p) | Inside(p) =>
        for name in p.metavariables {
          if !target.contains(name) {
            target.push(name)
          }
        }
      Regex(_) => ()
      Either(fs) =>
        if fs.get(0) is Some(first) {
          let first_names : Array[String] = []
          collect_guaranteed_binds(first, first_names)
          for name in first_names {
            if fs.iter().all(sub => always_binds(sub, name)) &&
              !target.contains(name) {
              target.push(name)
            }
          }
        }
      All(positive~, metavariable_patterns~, ..) => {
        positive.each(sub => collect_guaranteed_binds(sub, target))
        metavariable_patterns.each(mp => {
          collect_guaranteed_binds(mp.formula, target)
        })
      }
    }
  }

  match formula {
    Pattern(_) | Inside(_) | Regex(_) => ()
    Either(fs) => fs.each(f => collect_unbound_check_deps(f, bound_here, out))
    All(
      positive~,
      negative~,
      negative_regexes=_,
      conditions~,
      comparisons~,
      metavariable_patterns~,
      focus~,
    ) => {
      positive.each(f => collect_unbound_check_deps(f, bound_here, out))
      let local_bound = bound_here.copy()
      positive.each(f => collect_guaranteed_binds(f, local_bound))
      negative.each(f => collect_all_names(f, local_bound))
      for c in conditions {
        add_if_unbound(c.metavariable, local_bound)
      }
      for comp in comparisons {
        comp.metavariables.each(name => add_if_unbound(name, local_bound))
      }
      for mp in metavariable_patterns {
        add_if_unbound(mp.metavariable, local_bound)
        collect_unbound_check_deps(mp.formula, local_bound, out)
        collect_guaranteed_binds(mp.formula, local_bound)
      }
      for group in focus {
        group.each(name => add_if_unbound(name, local_bound))
      }
    }
  }
}

///|
/// Whether every match of the formula is guaranteed to bind the metavariable.
fn always_binds(formula : @lint.Formula, name : String) -> Bool {
  match formula {
    Pattern(pattern) | Inside(pattern) => pattern.metavariables.contains(name)
    Regex(_) => false
    Either(formulas) =>
      !formulas.is_empty() && formulas.iter().all(f => always_binds(f, name))
    All(positive~, metavariable_patterns~, ..) =>
      positive.iter().any(f => always_binds(f, name)) ||
      metavariable_patterns.iter().any(mp => always_binds(mp.formula, name))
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
fn load_comparison(node : Node) -> @lint.MetavariableComparison raise LoadError {
  let entries = node.entries("`metavariable-comparison`")
  for entry in entries {
    if !(entry.0 is ("metavariable" | "comparison" | "base" | "strip")) {
      raise unsupported(entry.0, entry.2)
    }
  }
  let comparison_node = required(entries, "comparison", node)
  let metavariable = match
    entries.iter().find_first(e => e.0 == "metavariable") {
    Some((_, mv_node, _)) => {
      let name = mv_node.text("`metavariable`")
      let valid = is_valid_metavariable(name) ||
        (
          name.has_prefix("$...") &&
          is_valid_metavariable("$" + name.clamped_view(start=4).to_owned())
        )
      if !valid {
        raise LoadError(
          "invalid metavariable `\{name}` in `metavariable-comparison`",
          mv_node.location,
        )
      }
      Some(name)
    }
    None => None
  }
  let base = match entries.iter().find_first(e => e.0 == "base") {
    Some((_, base_node, _)) => {
      let text = base_node.text("`base`").trim().to_owned()
      let n = @string.parse_int(text) catch {
        _ =>
          raise LoadError(
            "`base` in `metavariable-comparison` must be an integer",
            base_node.location,
          )
      }
      Some(n)
    }
    None => None
  }
  let strip = match entries.iter().find_first(e => e.0 == "strip") {
    Some((_, strip_node, _)) =>
      match strip_node.text("`strip`").trim().to_owned().to_lower() {
        "true" => true
        "false" => false
        other =>
          raise LoadError(
            "`strip` in `metavariable-comparison` must be `true` or `false`, not `\{other}`",
            strip_node.location,
          )
      }
    None => false
  }
  match
    @lint.MetavariableComparison::new(
      comparison_node.text("`comparison`"),
      metavariable?,
      base?,
      strip~,
    ) {
    Ok(comp) => comp
    Err(message) => raise LoadError(message, comparison_node.location)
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
