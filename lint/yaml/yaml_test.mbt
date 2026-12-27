///|
fn parse(code : String) -> @lint.SyntaxTree {
  let grammar = @yaml.yaml.grammar_for_path("deploy.yaml").unwrap()
  @lint.SyntaxTree::parse(@yaml.yaml, grammar, @utf8.encode(code)).unwrap()
}

///|
fn rule(pattern : String, fix? : String) -> @lint.Rule raise {
  {
    id: "test",
    message: "",
    severity: Error,
    language: @yaml.yaml,
    body: Search(Pattern(@lint.Pattern::compile(@yaml.yaml, pattern))),
    fix,
    fix_regex: None,
    metadata: Json::null(),
    paths: @lint.PathFilter::all(),
  }
}

///|
fn matches(pattern : String, code : String) -> Array[String] raise {
  let tree = parse(code)
  assert_eq(tree.errors.length(), 0)
  let report = @lint.check_file(tree, [rule(pattern)])
  assert_eq(report.abandoned.length(), 0)
  report.findings.map(f => tree.source.text(f.start, f.end))
}

///|
#callsite(autofill(loc))
fn check(
  pattern : String,
  code : String,
  expected : Array[String],
  loc~ : SourceLoc,
) -> Unit raise {
  @debug.assert_eq(matches(pattern, code), expected, loc~)
}

///|
fn fixed(pattern : String, fix : String, code : String) -> String raise {
  let tree = parse(code)
  let report = @lint.check_file(tree, [rule(pattern, fix~)])
  @utf8.decode_lossy(@lint.apply_fixes(tree.source, report.findings).0)
}

///|
fn pattern_error(pattern : String) -> (String, Int32) {
  try @lint.Pattern::compile(@yaml.yaml, pattern) catch {
    PatternError(message~, offset~) => (message, offset)
  } noraise {
    _ => ("no error", -1)
  }
}

///|
test "mappings pairs and sequences" {
  assert_true(@yaml.yaml.grammar_for_path("ci.yml") is Some(_))
  let doc =
    #|name: app
    #|replicas: 3
    #|enabled: True
    #|tags:
    #|  - web
    #|  - prod
    #|  - v1
  check("replicas: 3", doc, ["replicas: 3"])
  check("enabled: true", doc, ["enabled: True"])
  check("name: $NAME", doc, ["name: app"])
  // Unordered mapping pairs.
  check("enabled: true\nname: app", doc, [doc])
  check("name: app\n...\nreplicas: 3", doc, [doc])
  // Sequence ellipses.
  check("- web\n- ...\n- v1", doc, ["web\n  - prod\n  - v1"])
  // Flow mapping and flow pair unified with block pair.
  check("privileged: true", "ctx: { runAsUser: 0, privileged: true }", [
    "privileged: true",
  ])
  check(
    "{ privileged: true, ... }",
    "ctx: { runAsUser: 0, privileged: true }",
    ["{ runAsUser: 0, privileged: true }"],
  )
  check("[..., 2, ...]", "nums: [1, 2, 3]", ["[1, 2, 3]"])
}

///|
test "strings metavariables and regex" {
  let doc =
    #|containers:
    #|  - name: web
    #|    image: nginx:latest
    #|  - name: api
    #|    image: "myapp:latest"
    #|  - name: db
    #|    image: 'postgres:16.2'
  // String regex matches plain, double-quoted, and single-quoted YAML strings.
  check("image: \"=~/.*:latest$/\"", doc, [
    "image: nginx:latest", "image: \"myapp:latest\"",
  ])
  check("image: \"...\"", doc, [
    "image: nginx:latest", "image: \"myapp:latest\"", "image: 'postgres:16.2'",
  ])
  check("image: \"$IMG\"", "image: nginx:1.25", ["image: nginx:1.25"])
  check("$K: $V", "a: 1\nb: true", ["a: 1", "b: true"])
  check("$_: 1", "a: 1\nb: 2", ["a: 1"])
}

///|
test "autofix" {
  assert_eq(
    fixed(
      "privileged: true", "privileged: false", "securityContext:\n  privileged: true\n",
    ),
    "securityContext:\n  privileged: false\n",
  )
}

///|
test "kubernetes and ci security rules" {
  let manifest =
    #|apiVersion: v1
    #|kind: Pod
    #|spec:
    #|  hostNetwork: true
    #|  containers:
    #|    - name: app
    #|      image: busybox:latest
    #|      securityContext:
    #|        privileged: true
    #|        allowPrivilegeEscalation: true
    #|    - name: safe
    #|      image: busybox:1.36
    #|      securityContext:
    #|        privileged: false
  let priv_rule : @lint.Rule = {
    id: "k8s-privileged-container",
    message: "Do not run privileged containers",
    severity: Error,
    language: @yaml.yaml,
    body: Search(
      All(
        positive=[
          Inside(@lint.Pattern::compile(@yaml.yaml, "securityContext:\n  ...")),
          Pattern(@lint.Pattern::compile(@yaml.yaml, "privileged: true")),
        ],
        negative=[],
        negative_regexes=[],
        comparisons=[],
        metavariable_patterns=[],
        focus=[],
        conditions=[],
      ),
    ),
    fix: None,
    fix_regex: None,
    metadata: Json::null(),
    paths: @lint.PathFilter::all(),
  }
  let tree = parse(manifest)
  let report = @lint.check_file(tree, [priv_rule])
  @debug.assert_eq(report.findings.map(f => tree.source.text(f.start, f.end)), [
    "privileged: true",
  ])

  // Unpinned container image.
  check("image: \"=~/.*:latest$/\"", manifest, ["image: busybox:latest"])
  check("hostNetwork: true", manifest, ["hostNetwork: true"])
}

///|
test "invalid patterns" {
  assert_true(pattern_error("").0 is "the pattern is empty")
  assert_true(pattern_error("...").0 is "a pattern cannot be just an ellipsis")
  assert_true(
    pattern_error("a: [1, 2").0 is "the pattern is not valid yaml code",
  )
}

///|
test "yaml rule suite" {
  let yaml =
    #|rules:
    #|  - id: yaml-k8s-privileged-container
    #|    message: Containers should not run in privileged mode
    #|    severity: ERROR
    #|    languages: [yaml]
    #|    patterns:
    #|      - pattern-inside: |
    #|          securityContext:
    #|            ...
    #|      - pattern: "privileged: true"
    #|    fix: "privileged: false"
    #|  - id: yaml-unpinned-latest-image
    #|    message: Pin container images to an explicit version or digest instead of :latest
    #|    severity: WARNING
    #|    languages: [yaml]
    #|    pattern: 'image: "=~/.*:latest$/"'
    #|  - id: yaml-k8s-host-network
    #|    message: Avoid sharing the host network namespace
    #|    severity: WARNING
    #|    languages: [yaml]
    #|    pattern: "hostNetwork: true"
  let target =
    #|apiVersion: v1
    #|kind: Pod
    #|spec:
    #|  # ruleid: yaml-k8s-host-network
    #|  hostNetwork: true
    #|  containers:
    #|    - name: web
    #|      # ruleid: yaml-unpinned-latest-image
    #|      image: nginx:latest
    #|      securityContext:
    #|        # ruleid: yaml-k8s-privileged-container
    #|        privileged: true
    #|    - name: api
    #|      # ok: yaml-unpinned-latest-image
    #|      image: myapp:1.4.2
    #|      securityContext:
    #|        # ok: yaml-k8s-privileged-container
    #|        privileged: false
  let loaded = @rules.load(yaml, [@yaml.yaml])
  assert_eq(loaded.errors.length(), 0)
  assert_eq(loaded.rules.length(), 3)
  let tree = parse(target)
  assert_eq(tree.errors.length(), 0)
  let report = @lint.check_file(tree, loaded.rules)
  let ann = @lint.annotations(tree.source)
  for r in loaded.rules {
    let mismatches = @lint.compare_annotations(
      r.id,
      ann,
      tree.source,
      report.findings,
    )
    assert_eq(mismatches.length(), 0)
  }
  // Rules must not trigger on the rule file itself.
  let self_tree = parse(yaml)
  assert_eq(self_tree.errors.length(), 0)
  assert_eq(@lint.check_file(self_tree, loaded.rules).findings.length(), 0)
}
