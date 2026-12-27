///|
fn parse(code : String) -> @lint.SyntaxTree {
  let grammar = @json.json.grammar_for_path("policy.json").unwrap()
  @lint.SyntaxTree::parse(@json.json, grammar, @utf8.encode(code)).unwrap()
}

///|
fn rule(pattern : String, fix? : String) -> @lint.Rule raise {
  {
    id: "test",
    message: "",
    severity: Error,
    language: @json.json,
    body: Search(Pattern(@lint.Pattern::compile(@json.json, pattern))),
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
  try @lint.Pattern::compile(@json.json, pattern) catch {
    PatternError(message~, offset~) => (message, offset)
  } noraise {
    _ => ("no error", -1)
  }
}

///|
test "objects pairs arrays and primitives" {
  let doc =
    #|{
    #|  "name": "demo",
    #|  "debug": true,
    #|  "retries": -1,
    #|  "ports": [80, 443, 8080],
    #|  "empty": null
    #|}
  check("\"debug\": true", doc, ["\"debug\": true"])
  check("\"retries\": -1", doc, ["\"retries\": -1"])
  check("\"empty\": null", doc, ["\"empty\": null"])
  check("\"ports\": [..., 443, ...]", doc, ["\"ports\": [80, 443, 8080]"])
  check("[..., 8080]", doc, ["[80, 443, 8080]"])
  // Unordered object keys, with and without ellipses.
  check("{ \"retries\": -1, \"debug\": true }", doc, [doc])
  check("{ ..., \"debug\": true, ... }", doc, [doc])
  check("{ \"name\": $NAME, ... }", doc, [doc])
}

///|
test "metavariables and string patterns" {
  let doc =
    #|{
    #|  "a": "http://insecure.example.com",
    #|  "b": "https://secure.example.com",
    #|  "dup": [42, 42],
    #|  "diff": [42, 43]
    #|}
  check("$K: \"=~/^http:\\/\\//\"", doc, [
    "\"a\": \"http://insecure.example.com\"",
  ])
  check("\"$K\": \"...\"", doc, [
    "\"a\": \"http://insecure.example.com\"", "\"b\": \"https://secure.example.com\"",
  ])
  check("[$X, $X]", doc, ["[42, 42]"])
  check("[$_, 43]", doc, ["[42, 43]"])
  check("\"a\": ...", doc, ["\"a\": \"http://insecure.example.com\""])
  check("\"dup\": ...", doc, ["\"dup\": [42, 42]"])
}

///|
test "autofix" {
  assert_eq(
    fixed(
      "\"rejectUnauthorized\": false", "\"rejectUnauthorized\": true", "{\n  \"tls\": {\n    \"rejectUnauthorized\": false\n  }\n}",
    ),
    "{\n  \"tls\": {\n    \"rejectUnauthorized\": true\n  }\n}",
  )
}

///|
test "security rules" {
  // Wildcard IAM AssumeRole policy.
  let policy =
    #|{
    #|  "Version": "2012-10-17",
    #|  "Statement": [
    #|    {
    #|      "Effect": "Allow",
    #|      "Action": "sts:AssumeRole",
    #|      "Principal": { "AWS": "*" }
    #|    },
    #|    {
    #|      "Effect": "Allow",
    #|      "Action": "sts:AssumeRole",
    #|      "Principal": { "AWS": "arn:aws:iam::123456789012:root" }
    #|    }
    #|  ]
    #|}
  let wildcard_assume_role : @lint.Rule = {
    id: "iam-wildcard-assume-role",
    message: "Restrict sts:AssumeRole Principal to specific accounts",
    severity: Error,
    language: @json.json,
    body: Search(
      All(
        positive=[
          Inside(
            @lint.Pattern::compile(
              @json.json, "{ \"Effect\": \"Allow\", \"Action\": \"sts:AssumeRole\", ... }",
            ),
          ),
          Pattern(
            @lint.Pattern::compile(
              @json.json, "\"Principal\": { \"AWS\": \"*\", ... }",
            ),
          ),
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
  let tree = parse(policy)
  let report = @lint.check_file(tree, [wildcard_assume_role])
  @debug.assert_eq(report.findings.map(f => tree.source.text(f.start, f.end)), [
    "\"Principal\": { \"AWS\": \"*\" }",
  ])

  // Public S3 policy statement.
  let s3_policy =
    #|{
    #|  "Statement": [
    #|    {
    #|      "Effect": "Allow",
    #|      "Principal": "*",
    #|      "Action": "s3:GetObject",
    #|      "Resource": ["arn:aws:s3:::my-bucket/*"]
    #|    },
    #|    {
    #|      "Effect": "Deny",
    #|      "Principal": "*",
    #|      "Resource": ["arn:aws:s3:::my-bucket/*"]
    #|    }
    #|  ]
    #|}
  check(
    "{\n  \"Effect\": \"Allow\",\n  \"Principal\": \"*\",\n  \"Resource\": [..., \"=~/^arn:aws:s3:/\", ...],\n  ...\n}",
    s3_policy,
    [
      "{\n      \"Effect\": \"Allow\",\n      \"Principal\": \"*\",\n      \"Action\": \"s3:GetObject\",\n      \"Resource\": [\"arn:aws:s3:::my-bucket/*\"]\n    }",
    ],
  )

  // Permissive CORS wildcard with credentials.
  let cors =
    #|{
    #|  "cors": {
    #|    "credentials": true,
    #|    "origin": "*"
    #|  }
    #|}
  check("{ \"origin\": \"*\", \"credentials\": true }", cors, [
    "{\n    \"credentials\": true,\n    \"origin\": \"*\"\n  }",
  ])
}

///|
test "invalid patterns" {
  assert_true(pattern_error("").0 is "the pattern is empty")
  assert_true(pattern_error("...").0 is "a pattern cannot be just an ellipsis")
  assert_true(
    pattern_error("{ \"a\": ").0 is "the pattern is not valid json code",
  )
  // JavaScript-only syntax is rejected.
  assert_true(pattern_error("foo(1)").0 is "the pattern is not valid json code")
  assert_true(pattern_error("1 + 2").0 is "the pattern is not valid json code")
}

///|
test "yaml rule suite" {
  let yaml =
    #|rules:
    #|  - id: json-wildcard-assume-role
    #|    message: Avoid wildcard AWS Principal in sts:AssumeRole
    #|    severity: ERROR
    #|    languages: [json]
    #|    patterns:
    #|      - pattern-inside: '{ "Effect": "Allow", "Action": "sts:AssumeRole", ... }'
    #|      - pattern: '"Principal": { "AWS": "*", ... }'
    #|  - id: json-insecure-tls
    #|    message: Do not disable TLS certificate validation
    #|    severity: ERROR
    #|    languages: [json]
    #|    pattern: '"rejectUnauthorized": false'
    #|    fix: '"rejectUnauthorized": true'
    #|  - id: json-http-endpoint
    #|    message: Prefer HTTPS endpoints in JSON configuration
    #|    severity: WARNING
    #|    languages: [json]
    #|    pattern: '$KEY: "=~/^http:\/\//"'
  let target =
    #|{
    #|  "endpoint": "http://api.example.com",
    #|  "secureEndpoint": "https://api.example.com",
    #|  "tls": { "rejectUnauthorized": false },
    #|  "Statement": [
    #|    {
    #|      "Effect": "Allow",
    #|      "Action": "sts:AssumeRole",
    #|      "Principal": { "AWS": "*" }
    #|    }
    #|  ]
    #|}
  let loaded = @rules.load(yaml, [@json.json])
  assert_eq(loaded.errors.length(), 0)
  assert_eq(loaded.rules.length(), 3)
  let tree = parse(target)
  assert_eq(tree.errors.length(), 0)
  let report = @lint.check_file(tree, loaded.rules)
  @debug.assert_eq(report.findings.map(f => f.rule.id), [
    "json-http-endpoint", "json-insecure-tls", "json-wildcard-assume-role",
  ])
}
