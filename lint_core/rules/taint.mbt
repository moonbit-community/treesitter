// Fail-closed YAML loader for `mode: taint` rules. Every unsupported option,
// unsupported language, invalid label expression, or ambiguous side-effect
// target raises a `LoadError` with exact source location.

///|
let max_taint_labels = 64

///|
fn load_bool(node : Node, key : String) -> Bool raise LoadError {
  match node.value {
    Scalar("true" | "True" | "TRUE", Plain) => true
    Scalar("false" | "False" | "FALSE", Plain) => false
    _ =>
      raise LoadError(
        "`\{key}` must be a boolean (`true` or `false`)",
        node.location,
      )
  }
}

///|
fn load_side_effect(node : Node) -> @lint.SideEffect raise LoadError {
  match node.value {
    Scalar("true" | "True" | "TRUE", Plain) => Yes
    Scalar("false" | "False" | "FALSE", Plain) => No
    Scalar("only", _) => Only
    _ =>
      raise LoadError(
        "`by-side-effect` must be `true`, `false`, or `only`",
        node.location,
      )
  }
}

///|
fn load_requires(node : Node) -> (@lint.LabelExpr, Location) raise LoadError {
  let text = node.text("`requires`")
  match @lint.LabelExpr::parse(text) {
    Ok(expr) => (expr, node.location)
    Err(message) => raise LoadError(message, node.location)
  }
}

///|
fn is_single_metavariable(name : String) -> Bool {
  is_valid_metavariable(name) && !name.has_prefix("$...")
}

///|
/// Whether `formula` narrows every match via `focus-metavariable` to a single
/// guaranteed-bound non-ellipsis metavariable.
fn has_single_focus(formula : @lint.Formula) -> Bool {
  match formula {
    All(focus~, ..) =>
      match focus.last() {
        Some([name]) =>
          is_single_metavariable(name) && always_binds(formula, name)
        _ => false
      }
    Either(alts) => !alts.is_empty() && alts.iter().all(has_single_focus)
    _ => false
  }
}

///|
fn load_taint_item_formula(
  entries : Array[(String, Node, Location)],
  parent_name : String,
  item : Node,
  language : @lint.Language,
  languages : Array[@lint.Language],
  count : Ref[Int32],
) -> (@lint.Formula, Location) raise LoadError {
  let mut formula_entry : (String, Node, Location)? = None
  for entry in entries {
    let (key, value, location) = entry
    match key {
      "pattern" | "patterns" | "pattern-either" | "pattern-regex" => {
        if formula_entry is Some(_) {
          raise LoadError(
            "only one of `pattern`, `patterns`, `pattern-either` and `pattern-regex` is allowed in an item of `\{parent_name}`",
            location,
          )
        }
        formula_entry = Some((key, value, location))
      }
      "pattern-not"
      | "pattern-inside"
      | "pattern-not-inside"
      | "pattern-not-regex"
      | "metavariable-regex"
      | "metavariable-comparison"
      | "metavariable-pattern"
      | "focus-metavariable" =>
        raise LoadError("`\{key}` is only allowed under `patterns`", location)
      _ => ()
    }
  }
  guard formula_entry is Some((key, value, location)) else {
    raise LoadError(
      "missing one of `pattern`, `patterns`, `pattern-either` and `pattern-regex` in an item of `\{parent_name}`",
      item.location,
    )
  }
  let formula = load_formula(
    key, value, location, language, languages, 0, count, false, false,
  )
  if formula.is_regex_only() {
    raise LoadError(
      "pure regex patterns are not supported in `\{parent_name}`",
      location,
    )
  }
  (formula, location)
}

///|
fn load_taint_source(
  item : Node,
  language : @lint.Language,
  languages : Array[@lint.Language],
  count : Ref[Int32],
) -> (@lint.TaintSource, Location, (@lint.LabelExpr, Location)?) raise LoadError {
  let entries = item.entries("an item of `pattern-sources`")
  let mut exact = false
  let mut by_side_effect : @lint.SideEffect = No
  let mut side_effect_loc = item.location
  let mut label = @lint.default_taint_label
  let mut label_loc = item.location
  let mut requires : (@lint.LabelExpr, Location)? = None
  for entry in entries {
    let (key, value, location) = entry
    match key {
      "pattern"
      | "patterns"
      | "pattern-either"
      | "pattern-regex"
      | "pattern-not"
      | "pattern-inside"
      | "pattern-not-inside"
      | "pattern-not-regex"
      | "metavariable-regex"
      | "metavariable-pattern"
      | "focus-metavariable" => ()
      "exact" => exact = load_bool(value, "exact")
      "by-side-effect" => {
        by_side_effect = load_side_effect(value)
        side_effect_loc = location
      }
      "label" => {
        let name = value.text("`label`")
        if !@lint.is_valid_taint_label(name) {
          raise LoadError(
            "invalid taint label `\{name}`: expected an identifier matching `[A-Za-z_][A-Za-z0-9_]*` (not `and`, `or`, `not`)",
            value.location,
          )
        }
        label = name
        label_loc = value.location
      }
      "requires" => requires = Some(load_requires(value))
      "control" =>
        raise LoadError("`control` taint sources are not supported", location)
      _ =>
        raise LoadError(
          "unsupported key `\{key}` in `pattern-sources`",
          location,
        )
    }
  }
  let (formula, _) = load_taint_item_formula(
    entries, "pattern-sources", item, language, languages, count,
  )
  if !(by_side_effect is No) && !has_single_focus(formula) {
    raise LoadError(
      "`by-side-effect` in `pattern-sources` requires `focus-metavariable` targeting a single bound metavariable",
      side_effect_loc,
    )
  }
  let req_expr = requires.map(r => r.0)
  (
    { formula, exact, by_side_effect, label, requires: req_expr, },
    label_loc,
    requires,
  )
}

///|
fn load_taint_sink(
  item : Node,
  language : @lint.Language,
  languages : Array[@lint.Language],
  count : Ref[Int32],
) -> (@lint.TaintSink, (@lint.LabelExpr, Location)?) raise LoadError {
  let entries = item.entries("an item of `pattern-sinks`")
  let mut exact = true
  let mut requires : (@lint.LabelExpr, Location)? = None
  for entry in entries {
    let (key, value, location) = entry
    match key {
      "pattern"
      | "patterns"
      | "pattern-either"
      | "pattern-regex"
      | "pattern-not"
      | "pattern-inside"
      | "pattern-not-inside"
      | "pattern-not-regex"
      | "metavariable-regex"
      | "metavariable-pattern"
      | "focus-metavariable" => ()
      "exact" => exact = load_bool(value, "exact")
      "requires" => requires = Some(load_requires(value))
      "at-exit" =>
        raise LoadError("`at-exit` taint sinks are not supported", location)
      _ =>
        raise LoadError("unsupported key `\{key}` in `pattern-sinks`", location)
    }
  }
  let (formula, _) = load_taint_item_formula(
    entries, "pattern-sinks", item, language, languages, count,
  )
  ({ formula, exact, requires: requires.map(r => r.0), }, requires)
}

///|
fn load_taint_sanitizer(
  item : Node,
  language : @lint.Language,
  languages : Array[@lint.Language],
  count : Ref[Int32],
) -> @lint.TaintSanitizer raise LoadError {
  let entries = item.entries("an item of `pattern-sanitizers`")
  let mut exact = false
  let mut by_side_effect : @lint.SideEffect = No
  let mut side_effect_loc = item.location
  for entry in entries {
    let (key, value, location) = entry
    match key {
      "pattern"
      | "patterns"
      | "pattern-either"
      | "pattern-regex"
      | "pattern-not"
      | "pattern-inside"
      | "pattern-not-inside"
      | "pattern-not-regex"
      | "metavariable-regex"
      | "metavariable-pattern"
      | "focus-metavariable" => ()
      "exact" => exact = load_bool(value, "exact")
      "by-side-effect" => {
        by_side_effect = load_side_effect(value)
        side_effect_loc = location
      }
      "not_conflicting" =>
        raise LoadError(
          "`not_conflicting` in `pattern-sanitizers` is not supported", location,
        )
      _ =>
        raise LoadError(
          "unsupported key `\{key}` in `pattern-sanitizers`",
          location,
        )
    }
  }
  let (formula, _) = load_taint_item_formula(
    entries, "pattern-sanitizers", item, language, languages, count,
  )
  if !(by_side_effect is No) && !has_single_focus(formula) {
    raise LoadError(
      "`by-side-effect` in `pattern-sanitizers` requires `focus-metavariable` targeting a single bound metavariable",
      side_effect_loc,
    )
  }
  { formula, exact, by_side_effect, }
}

///|
fn load_taint_propagator(
  item : Node,
  language : @lint.Language,
  languages : Array[@lint.Language],
  count : Ref[Int32],
) -> @lint.TaintPropagator raise LoadError {
  let entries = item.entries("an item of `pattern-propagators`")
  let mut from_entry : (String, Location)? = None
  let mut to_entry : (String, Location)? = None
  let mut by_side_effect = true
  for entry in entries {
    let (key, value, location) = entry
    match key {
      "pattern"
      | "patterns"
      | "pattern-either"
      | "pattern-regex"
      | "pattern-not"
      | "pattern-inside"
      | "pattern-not-inside"
      | "pattern-not-regex"
      | "metavariable-regex"
      | "metavariable-pattern"
      | "focus-metavariable" => ()
      "from" => {
        let name = value.text("`from`")
        if !is_single_metavariable(name) {
          raise LoadError(
            "invalid metavariable `\{name}` in `from`",
            value.location,
          )
        }
        from_entry = Some((name, value.location))
      }
      "to" => {
        let name = value.text("`to`")
        if !is_single_metavariable(name) {
          raise LoadError(
            "invalid metavariable `\{name}` in `to`",
            value.location,
          )
        }
        to_entry = Some((name, value.location))
      }
      "by-side-effect" => by_side_effect = load_bool(value, "by-side-effect")
      _ =>
        raise LoadError(
          "unsupported key `\{key}` in `pattern-propagators`",
          location,
        )
    }
  }
  guard from_entry is Some((from, from_loc)) else {
    raise LoadError(
      "missing key `from` in `pattern-propagators`",
      item.location,
    )
  }
  guard to_entry is Some((to, to_loc)) else {
    raise LoadError("missing key `to` in `pattern-propagators`", item.location)
  }
  let (formula, _) = load_taint_item_formula(
    entries, "pattern-propagators", item, language, languages, count,
  )
  if !always_binds(formula, from) {
    raise LoadError(
      "`from` metavariable `\{from}` is not guaranteed to be bound by the propagator pattern",
      from_loc,
    )
  }
  if !always_binds(formula, to) {
    raise LoadError(
      "`to` metavariable `\{to}` is not guaranteed to be bound by the propagator pattern",
      to_loc,
    )
  }
  { formula, from, to, by_side_effect, }
}

///|
fn load_taint_rule(
  item : Node,
  entries : Array[(String, Node, Location)],
  id : String,
  language : @lint.Language,
  languages : Array[@lint.Language],
  mode_loc : Location,
) -> @lint.Rule raise LoadError {
  if !language.supports_taint() {
    raise LoadError(
      "`mode: taint` is not supported for language `\{language.name}`",
      mode_loc,
    )
  }
  let message = required(entries, "message", item).text("`message`")
  let severity = load_severity(required(entries, "severity", item))
  let mut metadata = Json::empty_object()
  let mut paths = @lint.PathFilter::all()
  let mut sources_node : (Node, Location)? = None
  let mut sinks_node : (Node, Location)? = None
  let mut sanitizers_node : (Node, Location)? = None
  let mut propagators_node : (Node, Location)? = None
  for entry in entries {
    let (key, node, location) = entry
    match key {
      "id" | "message" | "severity" | "languages" | "mode" => ()
      "metadata" => {
        ignore(node.entries("`metadata`"))
        metadata = node.to_json_value(Ref(0), 0)
      }
      "paths" => paths = load_paths(node)
      "pattern-sources" => sources_node = Some((node, location))
      "pattern-sinks" => sinks_node = Some((node, location))
      "pattern-sanitizers" => sanitizers_node = Some((node, location))
      "pattern-propagators" => propagators_node = Some((node, location))
      "fix" =>
        raise LoadError(
          "`fix` is not supported in `mode: taint` rules", location,
        )
      "fix-regex" =>
        raise LoadError(
          "`fix-regex` is not supported in `mode: taint` rules", location,
        )
      "pattern" | "patterns" | "pattern-either" | "pattern-regex" =>
        raise LoadError(
          "`\{key}` is not allowed in `mode: taint` rules; use `pattern-sources` and `pattern-sinks`",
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
  guard sources_node is Some((src_node, src_loc)) else {
    raise LoadError(
      "missing key `pattern-sources` in `mode: taint` rule",
      item.location,
    )
  }
  guard sinks_node is Some((snk_node, snk_loc)) else {
    raise LoadError(
      "missing key `pattern-sinks` in `mode: taint` rule",
      item.location,
    )
  }
  let count : Ref[Int32] = Ref(0)
  let src_items = src_node.items("`pattern-sources`")
  if src_items.is_empty() {
    raise LoadError("`pattern-sources` is empty", src_loc)
  }
  let snk_items = snk_node.items("`pattern-sinks`")
  if snk_items.is_empty() {
    raise LoadError("`pattern-sinks` is empty", snk_loc)
  }
  let sources : Array[@lint.TaintSource] = []
  let declared_labels : Map[String, Unit] = Map([])
  let pending_requires : Array[(@lint.LabelExpr, Location)] = []
  for src_item in src_items {
    let (src, label_loc, req) = load_taint_source(
      src_item, language, languages, count,
    )
    if !declared_labels.contains(src.label) {
      if declared_labels.length() >= max_taint_labels {
        raise LoadError(
          "too many distinct taint labels (maximum \{max_taint_labels})",
          label_loc,
        )
      }
      declared_labels[src.label] = ()
    }
    if req is Some(r) {
      pending_requires.push(r)
    }
    sources.push(src)
  }
  let sinks : Array[@lint.TaintSink] = []
  for snk_item in snk_items {
    let (snk, req) = load_taint_sink(snk_item, language, languages, count)
    if req is Some(r) {
      pending_requires.push(r)
    }
    sinks.push(snk)
  }
  // Validate every `requires` label reference against all declared sources.
  for entry in pending_requires {
    let (req, req_loc) = entry
    for name in req.labels() {
      if !declared_labels.contains(name) {
        raise LoadError(
          "unknown taint label `\{name}` in `requires`: not declared by any entry in `pattern-sources`",
          req_loc,
        )
      }
    }
  }
  let sanitizers : Array[@lint.TaintSanitizer] = []
  if sanitizers_node is Some((san_node, san_loc)) {
    let san_items = san_node.items("`pattern-sanitizers`")
    if san_items.is_empty() {
      raise LoadError("`pattern-sanitizers` is empty", san_loc)
    }
    for san_item in san_items {
      sanitizers.push(
        load_taint_sanitizer(san_item, language, languages, count),
      )
    }
  }
  let propagators : Array[@lint.TaintPropagator] = []
  if propagators_node is Some((prop_node, prop_loc)) {
    let prop_items = prop_node.items("`pattern-propagators`")
    if prop_items.is_empty() {
      raise LoadError("`pattern-propagators` is empty", prop_loc)
    }
    for prop_item in prop_items {
      propagators.push(
        load_taint_propagator(prop_item, language, languages, count),
      )
    }
  }
  {
    id,
    message,
    severity,
    language,
    body: Taint({ sources, sinks, sanitizers, propagators, }),
    fix: None,
    fix_regex: None,
    metadata,
    paths,
  }
}
