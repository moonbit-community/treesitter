// Multi-language Tree-sitter CST and Query engine for the web playground:
// compact language tables + source code + S-expression query in, JSON out.

///|
fn[T : ToJson] json(value : T) -> Json {
  ToJson::to_json(value)
}

///|
/// Maximum CST nodes returned to the browser in one parse.
let max_nodes = 12_000

///|
/// Maximum query captures returned to the browser in one run.
let max_captures = 5_000

///|
/// Maximum S-expression characters formatted in the browser.
let max_sexp_chars = 150_000

///|
/// Languages decoded from compact base64 tables, cached by grammar id.
let loaded_languages : Map[String, @treesitter.Language] = Map([])

///|
/// The UTF-16 offset of every UTF-8 byte offset, as JavaScript strings count.
fn utf16_offsets(bytes : Bytes) -> Array[Int32] {
  let offsets = Array(capacity=bytes.length() + 1)
  let mut offset = 0
  for byte in bytes {
    offsets.push(offset)
    let b = byte.to_int()
    if b >= 0xF0 {
      offset += 2
    } else if (b & 0xC0) != 0x80 {
      offset += 1
    }
  }
  offsets.push(offset)
  offsets
}

///|
fn to_utf16(offsets : Array[Int32], byte_offset : Int32) -> Int32 {
  if byte_offset <= 0 {
    0
  } else if byte_offset >= offsets.length() {
    offsets[offsets.length() - 1]
  } else {
    offsets[byte_offset]
  }
}

///|
/// External scanner lookup across the 21 grammar-owned scanner packages.
fn scanner_for(name : String) -> @runtime.ExternalScannerFactory? {
  match name {
    "bash" => @bash_scanner.scanner_for(name)
    "c_sharp" => @c_sharp_scanner.scanner_for(name)
    "cpp" => @cpp_scanner.scanner_for(name)
    "css" => @css_scanner.scanner_for(name)
    "haskell" => @haskell_scanner.scanner_for(name)
    "html" => @html_scanner.scanner_for(name)
    "javascript" => @javascript_scanner.scanner_for(name)
    "jsdoc" => @jsdoc_scanner.scanner_for(name)
    "julia" => @julia_scanner.scanner_for(name)
    "lua" => @lua_scanner.scanner_for(name)
    "markdown" | "markdown_inline" => @markdown_scanner.scanner_for(name)
    "moonbit" => @moonbit_scanner.scanner_for(name)
    "ocaml" | "ocaml_interface" | "ocaml_type" =>
      @ocaml_scanner.scanner_for(name)
    "php" | "php_only" => @php_scanner.scanner_for(name)
    "python" => @python_scanner.scanner_for(name)
    "ruby" => @ruby_scanner.scanner_for(name)
    "rust" => @rust_scanner.scanner_for(name)
    "scala" => @scala_scanner.scanner_for(name)
    "toml" => @toml_scanner.scanner_for(name)
    "typescript" | "tsx" => @typescript_scanner.scanner_for(name)
    "yaml" => @yaml_scanner.scanner_for(name)
    _ => None
  }
}

///|
/// Decode and cache a grammar from its compact base64 tables.
/// External scanners are wired automatically from each grammar's scanner package.
#export_name("load_language")
pub fn load_language(id : String, tables : String) -> String {
  let raw = @language.Language::from_compact_base64(tables) catch {
    e =>
      return Json::object({
        "ok": json(false),
        "error": json(Show::to_string(e)),
      }).stringify()
  }
  let has_external = raw.external_token_count > 0
  let language : @treesitter.Language = if has_external {
    Language(raw, external_scanner?=scanner_for(raw.name))
  } else {
    Language(raw)
  }
  if !language.is_parseable() {
    return Json::object({
      "ok": json(false),
      "error": json(
        "external scanner for `\{raw.name}` is not available in this build",
      ),
    }).stringify()
  }
  loaded_languages[id] = language
  Json::object({
    "ok": json(true),
    "name": json(raw.name),
    "abiVersion": json(language.abi_version()),
    "symbolCount": json(language.node_kind_count()),
    "fieldCount": json(language.field_count()),
    "stateCount": json(language.parse_state_count()),
    "hasExternalScanner": json(has_external),
  }).stringify()
}

///|
priv struct FlatNode {
  parent : Int32
  depth : Int32
  mut subtree_end : Int32
  kind : String
  kind_id : Int32
  field : String?
  named : Bool
  extra : Bool
  error : Bool
  missing : Bool
  has_error : Bool
  from : Int32
  to : Int32
  sr : Int32
  sc : Int32
  er : Int32
  ec : Int32
}

///|
fn FlatNode::to_json(self : FlatNode) -> Json {
  let obj : Map[String, Json] = {
    "p": json(self.parent),
    "d": json(self.depth),
    "e": json(self.subtree_end),
    "k": json(self.kind),
    "id": json(self.kind_id),
    "n": json(self.named),
    "from": json(self.from),
    "to": json(self.to),
    "sr": json(self.sr),
    "sc": json(self.sc),
    "er": json(self.er),
    "ec": json(self.ec),
  }
  if self.field is Some(f) {
    obj["f"] = json(f)
  }
  if self.extra {
    obj["x"] = json(true)
  }
  if self.error {
    obj["err"] = json(true)
  }
  if self.missing {
    obj["miss"] = json(true)
  }
  if self.has_error {
    obj["herr"] = json(true)
  }
  Json::object(obj)
}

///|
fn make_flat_node(
  node : @treesitter.Node,
  field : String?,
  parent : Int32,
  depth : Int32,
  index : Int32,
  offsets : Array[Int32],
) -> FlatNode {
  let start = node.start_position()
  let end = node.end_position()
  {
    parent,
    depth,
    subtree_end: index,
    kind: node.kind(),
    kind_id: node.kind_id(),
    field,
    named: node.is_named(),
    extra: node.is_extra(),
    error: node.is_error(),
    missing: node.is_missing(),
    has_error: node.has_error(),
    from: to_utf16(offsets, node.start_byte()),
    to: to_utf16(offsets, node.end_byte()),
    sr: start.row,
    sc: start.column,
    er: end.row,
    ec: end.column,
  }
}

///|
fn query_error_kind_name(kind : @treesitter.QueryErrorKind) -> String {
  match kind {
    Syntax => "Syntax"
    NodeType => "NodeType"
    Field => "Field"
    Capture => "Capture"
    Predicate => "Predicate"
    Structure => "Structure"
    Language => "Language"
  }
}

///|
fn run_query(
  language : @treesitter.Language,
  root : @treesitter.Node,
  bytes : Bytes,
  offsets : Array[Int32],
  query_source : String,
) -> (Json?, Json?) {
  let trimmed = query_source.trim()
  if trimmed.length() == 0 {
    return (None, None)
  }
  let query = @treesitter.Query(language, query_source) catch {
    QueryError(row~, column~, offset~, message~, kind~) => {
      let query_offsets = utf16_offsets(@utf8.encode(query_source))
      let err = Json::object({
        "row": json(row),
        "column": json(column),
        "offset": json(to_utf16(query_offsets, offset)),
        "message": json(message),
        "kind": json(query_error_kind_name(kind)),
      })
      return (None, Some(err))
    }
  }
  let cursor = @treesitter.QueryCursor()
  cursor.set_match_limit(256)
  let capture_names = query.capture_names()
  let captures : Array[Json] = []
  let mut total_captures = 0
  let mut truncated = false
  let iter = cursor.captures(query, root, bytes)
  while iter.next() is Some((m, capture_idx)) {
    total_captures += 1
    if captures.length() < max_captures {
      let cap = m.captures()[capture_idx]
      let node = cap.node
      let start = node.start_position()
      let end = node.end_position()
      captures.push(
        Json::object({
          "name": json(capture_names[cap.index]),
          "captureIndex": json(cap.index),
          "pattern": json(m.pattern_index),
          "kind": json(node.kind()),
          "from": json(to_utf16(offsets, node.start_byte())),
          "to": json(to_utf16(offsets, node.end_byte())),
          "sr": json(start.row),
          "sc": json(start.column),
          "er": json(end.row),
          "ec": json(end.column),
        }),
      )
    } else {
      truncated = true
    }
  }
  let names_json : Array[Json] = []
  for name in capture_names {
    names_json.push(json(name))
  }
  let result = Json::object({
    "captureNames": json(names_json),
    "captures": json(captures),
    "totalCaptures": json(total_captures),
    "truncated": json(truncated),
    "didExceedMatchLimit": json(cursor.did_exceed_match_limit()),
  })
  (Some(result), None)
}

///|
/// Parse `code` with a previously loaded language `id`, returning its full CST
/// as a flat preorder node array, formatted S-expression, stats, syntax errors,
/// and (when `query_source` is non-empty) S-expression query captures.
#export_name("parse")
pub fn parse(id : String, code : String, query_source : String) -> String {
  guard loaded_languages.get(id) is Some(language) else {
    return Json::object({ "error": json("language `\{id}` is not loaded yet") }).stringify()
  }
  let parser = @treesitter.Parser()
  parser.set_language(language) catch {
    e => return Json::object({ "error": json(Show::to_string(e)) }).stringify()
  }
  let bytes = @utf8.encode(code)
  guard parser.parse(bytes) is Some(tree) else {
    return Json::object({ "error": json("parser returned no tree") }).stringify()
  }
  let offsets = utf16_offsets(bytes)
  let root = tree.root_node()
  let cursor = root.walk()
  let nodes : Array[FlatNode] = []
  let stack : Array[Int32] = []
  let syntax_errors : Array[Json] = []
  let mut named_count = 0
  let mut anonymous_count = 0
  let mut error_count = 0
  let mut missing_count = 0
  let mut extra_count = 0
  let mut truncated = false

  let record_node = (
    node : @treesitter.Node,
    field : String?,
    parent : Int32,
    depth : Int32,
  ) => {
    let idx = nodes.length()
    let flat = make_flat_node(node, field, parent, depth, idx, offsets)
    nodes.push(flat)
    if flat.named {
      named_count += 1
    } else {
      anonymous_count += 1
    }
    if flat.extra {
      extra_count += 1
    }
    if flat.error {
      error_count += 1
      syntax_errors.push(
        Json::object({
          "from": json(flat.from),
          "to": json(flat.to),
          "line": json(flat.sr + 1),
          "column": json(flat.sc + 1),
          "missing": json(false),
          "kind": json(flat.kind),
        }),
      )
    } else if flat.missing {
      missing_count += 1
      syntax_errors.push(
        Json::object({
          "from": json(flat.from),
          "to": json(flat.to),
          "line": json(flat.sr + 1),
          "column": json(flat.sc + 1),
          "missing": json(true),
          "kind": json(flat.kind),
        }),
      )
    }
    idx
  }

  let root_idx = record_node(root, None, -1, 0)
  stack.push(root_idx)
  while stack.length() > 0 {
    if cursor.goto_first_child() {
      if nodes.length() >= max_nodes {
        truncated = true
        while stack.pop() is Some(finished) {
          nodes[finished].subtree_end = nodes.length() - 1
        }
        break
      }
      let parent_idx = stack[stack.length() - 1]
      let idx = record_node(
        cursor.node(),
        cursor.field_name(),
        parent_idx,
        stack.length(),
      )
      stack.push(idx)
      continue
    }
    while stack.pop() is Some(finished) {
      nodes[finished].subtree_end = nodes.length() - 1
      if cursor.goto_next_sibling() {
        if nodes.length() >= max_nodes {
          truncated = true
          while stack.pop() is Some(rem) {
            nodes[rem].subtree_end = nodes.length() - 1
          }
          break
        }
        let parent_idx = if stack.length() > 0 {
          stack[stack.length() - 1]
        } else {
          -1
        }
        let idx = record_node(
          cursor.node(),
          cursor.field_name(),
          parent_idx,
          stack.length(),
        )
        stack.push(idx)
        break
      }
      if !cursor.goto_parent() {
        break
      }
    }
  }

  let raw_sexp = root.to_sexp()
  let sexp = if raw_sexp.length() <= max_sexp_chars {
    @treesitter.format_sexp(raw_sexp, 0)
  } else {
    raw_sexp.clamped_view(end=max_sexp_chars).to_owned() + "\n... (truncated)"
  }

  let (query_result, query_error) = run_query(
    language, root, bytes, offsets, query_source,
  )

  let nodes_json = nodes.map(FlatNode::to_json)
  let response : Map[String, Json] = {
    "nodes": json(nodes_json),
    "sexp": json(sexp),
    "syntaxErrors": json(syntax_errors),
    "stats": Json::object({
      "totalNodes": json(nodes.length()),
      "namedNodes": json(named_count),
      "anonymousNodes": json(anonymous_count),
      "errorNodes": json(error_count),
      "missingNodes": json(missing_count),
      "extraNodes": json(extra_count),
      "truncated": json(truncated),
      "rootHasError": json(root.has_error()),
    }),
  }
  if query_result is Some(q) {
    response["query"] = q
  }
  if query_error is Some(err) {
    response["queryError"] = err
  }
  Json::object(response).stringify()
}
