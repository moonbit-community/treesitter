// The linter for the web page in `web/`: text in, JSON out.

///|
fn[T : ToJson] json(value : T) -> Json {
  ToJson::to_json(value)
}

///|
/// The steps a rule can take: fewer than on the command line, because someone
/// is waiting.
let max_steps = 5_000_000

///|
/// The most findings to return.
let max_findings = 1000

///|
/// The UTF-16 offset of every byte offset, as JavaScript counts.
fn utf16_offsets(bytes : Bytes) -> Array[Int32] {
  let offsets = []
  let mut offset = 0
  for byte in bytes {
    offsets.push(offset)
    // The first byte tells how long the character is.
    let byte = byte.to_int()
    if byte >= 0xF0 {
      offset += 2
    } else if (byte & 0xC0) != 0x80 {
      offset += 1
    }
  }
  offsets.push(offset)
  offsets
}

///|
/// What keeps a rule or pattern from being used.
fn error(
  message : String,
  rule? : String,
  line? : Int32,
  column? : Int32,
) -> Json {
  let object : Map[String, Json] = { "message": json(message) }
  if rule is Some(rule) {
    object["rule"] = json(rule)
  }
  if line is Some(line) {
    object["line"] = json(line)
  }
  if column is Some(column) {
    object["column"] = json(column)
  }
  Json::object(object)
}

///|
/// The languages of the page.
let languages : Array[@lint.Language] = [
  @ocaml.ocaml, @moonbit.moonbit, @javascript.javascript, @typescript.typescript,
  @python.python, @go.go, @rust.rust, @java.java, @c.c, @cpp.cpp, @csharp.csharp,
  @ruby.ruby, @php.php, @scala.scala, @haskell.haskell, @julia.julia, @lua.lua, @zig.zig,
  @bash.bash, @verilog.verilog, @html.html, @css.css, @lint_json.json, @yaml.yaml,
  @toml.toml, @make.make, @markdown.markdown, @embedded_template.embedded_template,
]

///|
/// The language of a file, by its extension.
fn language_of(path : String) -> @lint.Language? {
  languages
  .iter()
  .find_first(language => language.grammar_for_path(path) is Some(_))
}

///|
fn check(
  path : String,
  code : String,
  rules : Array[@lint.Rule],
  errors : Array[Json],
) -> String {
  let bytes = @utf8.encode(code)
  guard language_of(path) is Some(language) &&
    language.grammar_for_path(path) is Some(grammar) &&
    @lint.SyntaxTree::parse(language, grammar, bytes) is Some(tree) else {
    errors.push(error("the code cannot be parsed"))
    let nothing : Array[Json] = []
    return Json::object({
      "errors": json(errors),
      "findings": json(nothing),
      "total": json(0),
      "syntaxErrors": json(nothing),
      "fixes": json(0),
    }).stringify()
  }
  let report = @lint.check_file(tree, rules, max_steps~)
  for rule in report.abandoned {
    errors.push(
      error("the rule took too many steps and was abandoned", rule=rule.id),
    )
  }
  let offsets = utf16_offsets(bytes)
  let findings = report.findings
    .iter()
    .take(max_findings)
    .map(finding => {
      let position = tree.source.position(finding.start)
      let object : Map[String, Json] = {
        "rule": json(finding.rule.id),
        "severity": json("\{finding.rule.severity}"),
        "message": json(finding.message),
        "line": json(position.line),
        "column": json(position.column),
        "from": json(offsets[finding.start]),
        "to": json(offsets[finding.end]),
        "ignored": json(finding.ignored),
        "captures": json(
          finding.captures.map(capture => {
            json({
              "name": json(capture.name),
              "text": json(
                tree.source.excerpt(capture.start, capture.end, max_bytes=200),
              ),
            })
          }),
        ),
      }
      if finding.fix is Some(fix) {
        object["fix"] = json(fix)
      }
      Json::object(object)
    })
    .collect()
  let (fixed, fixes) = @lint.apply_fixes(tree.source, report.findings)
  let result : Map[String, Json] = {
    "errors": json(errors),
    "findings": json(findings),
    "total": json(report.findings.length()),
    "syntaxErrors": json(
      report.syntax_errors.map(range => {
        json({
          "line": json(tree.source.position(range.0).line),
          "from": json(offsets[range.0]),
          "to": json(offsets[range.1]),
        })
      }),
    ),
    "fixes": json(fixes),
  }
  if fixes > 0 {
    result["fixed"] = json(@utf8.decode_lossy(fixed))
  }
  Json::object(result).stringify()
}

///|
/// Run the rules of a YAML text on code. `path` chooses the grammar. As in
/// `treesitter-lint test`, rules run whatever their `paths`: the page has one
/// file, which is in no project.
#export_name("lint")
pub fn lint(path : String, code : String, rules : String) -> String {
  guard language_of(path) is Some(language) else {
    return check(path, code, [], [])
  }
  let file = @rules.load(rules, [language], embedded_languages=languages)
  let errors = file.errors.map(e => {
    error(
      e.message,
      rule?=e.rule_id,
      line=e.location.line,
      column=e.location.column,
    )
  })
  for id in file.skipped {
    errors.push(error("the rule is for other languages", rule=id))
  }
  check(path, code, file.rules, errors)
}

///|
/// Look for one pattern in code.
#export_name("search")
pub fn search(path : String, code : String, pattern : String) -> String {
  guard language_of(path) is Some(language) else {
    return check(path, code, [], [])
  }
  let compiled = @lint.Pattern::compile(language, pattern) catch {
    PatternError(message~, ..) => return check(path, code, [], [error(message)])
  }
  let rule : @lint.Rule = {
    id: "pattern",
    message: "",
    severity: Info,
    language,
    body: Search(Pattern(compiled)),
    fix: None,
    fix_regex: None,
    metadata: Json::null(),
    paths: @lint.PathFilter::all(),
  }
  check(path, code, [rule], [])
}
