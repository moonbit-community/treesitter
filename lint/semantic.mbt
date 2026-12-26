// Intraprocedural semantic analysis on a normalized `SyntaxTree`:
// 1. Import & module alias resolution (e.g. `import subprocess as sp`,
//    `from os.path import join as j`, `import { exec as run } from "child_process"`,
//    `import { readFileSync } from "node:fs"`, `import cp from "child_process"`,
//    `import h "crypto/md5"`, `use std::mem::transmute as t`,
//    `module H = Hashtbl`, `open Hashtbl`, `import javax.crypto.Cipher`).
// 2. Scoped single-assignment constant propagation (e.g. `BITS = 1024`,
//    `const URL = "http://..."`, `let x = 10`) that respects lexical scoping,
//    shadowing, branch reassignment, and mutation so mutated or conditionally
//    reassigned bindings are never falsely propagated.
//
// All tree traversals use explicit work stacks so deeply nested inputs never
// overflow the call stack on JS, Wasm, or native targets.

///|
/// Persistent singly-linked list of open module prefixes (e.g. OCaml `open M`),
/// shared in O(1) across all identifier references in the same scope.
priv enum OpenEnv {
  Empty
  Cons(Array[String], OpenEnv)
}

///|
priv enum SemBinding {
  Const(Int32)
  Alias(Array[String])
  Dynamic
}

///|
priv enum ScopeKind {
  Normal
  Branch
  Function
  Class
}

///|
priv struct SemScope {
  kind : ScopeKind
  bindings : Map[String, SemBinding]
  /// Names freshly declared in this scope (block-local declarations in
  /// block-scoped languages), which should not invalidate enclosing bindings.
  declared_here : Map[String, Unit]
  /// Names assigned/reassigned inside this scope without being freshly declared
  /// here; propagated to invalidate enclosing bindings on scope exit.
  reassigned : Map[String, Unit]
  mut open_env : OpenEnv
}

///|
fn SemScope::new(kind : ScopeKind, open_env : OpenEnv) -> SemScope {
  {
    kind,
    bindings: Map([]),
    declared_here: Map([]),
    reassigned: Map([]),
    open_env,
  }
}

///|
priv struct SemAnalyzer {
  language : Language
  source : Source
  nodes : Array[SyntaxNode]
  /// Parent node index for each node in `nodes` (`-1` for the root).
  parent_of : Array[Int32]
  texts : Map[String, Unit]
  constants : Map[Int32, Int32]
  alias_refs : Map[Int32, Array[String]]
  open_refs : Map[Int32, OpenEnv]
  scopes : Array[SemScope]
}

///|
priv enum VisitTask {
  VisitNode(Int32, Map[String, Unit], Bool)
  PushScope(ScopeKind)
  PopScope
  PopBranchInto(Map[String, Unit])
  ApplyMerged(Map[String, Unit])
  BindDynamic(String, Bool)
  FinishBinding(Int32, Int32, Bool, Bool, Map[String, Unit])
  FinishJsVarBinding(Int32, Int32, Bool, Map[String, Unit])
}

///|
priv enum MutWalkTask {
  WalkNode(Int32, Bool)
  PopShadows(Array[String])
}

///|
priv enum NestedScanTask {
  ScanNode(Int32)
  ScanPopShadows(Array[String])
}

///|
fn is_ident_kind(kind : String) -> Bool {
  kind
  is ("identifier"
  | "value"
  | "value_name"
  | "value_pattern"
  | "module_name"
  | "lowercase_identifier"
  | "uppercase_identifier"
  | "variable_name"
  | "simple_identifier"
  | "shorthand_property_identifier_pattern")
}

///|
fn is_qualified_kind(kind : String) -> Bool {
  kind
  is ("attribute"
  | "member_expression"
  | "selector_expression"
  | "scoped_identifier"
  | "field_access"
  | "value_path"
  | "module_path"
  | "qualified_identifier"
  | "dotted_name"
  | "long_ident")
}

///|
/// Member / field access expressions whose first named child is the receiver
/// expression and subsequent named children are field/property/method names
/// (not standalone variable references).
fn is_member_access_kind(kind : String) -> Bool {
  kind
  is ("field_expression"
  | "access_expression"
  | "field_get_expression"
  | "member_access_expression"
  | "dot_index_expression"
  | "method_index_expression"
  | "member_access")
}

///|
fn is_function_scope_kind(kind : String) -> Bool {
  kind
  is ("function_definition"
  | "function_declaration"
  | "generator_function_declaration"
  | "function_expression"
  | "function_item"
  | "func_literal"
  | "method_declaration"
  | "method_definition"
  | "method"
  | "singleton_method"
  | "do_block"
  | "anonymous_function"
  | "arrow_function"
  | "lambda"
  | "closure_expression"
  | "fun_expression")
}

///|
fn is_class_scope_kind(kind : String) -> Bool {
  kind
  is ("class_definition"
  | "class_declaration"
  | "class_body"
  | "impl_item"
  | "module_structure"
  | "structure")
}

///|
fn is_branch_scope_kind(kind : String) -> Bool {
  kind
  is ("if_statement"
  | "if_expression"
  | "else_clause"
  | "elif_clause"
  | "for_statement"
  | "for_in_statement"
  | "for_expression"
  | "enhanced_for_statement"
  | "while_statement"
  | "while_expression"
  | "loop_expression"
  | "try_statement"
  | "catch_clause"
  | "except_clause"
  | "finally_clause"
  | "match_expression"
  | "match_arm"
  | "match_case"
  | "switch_statement"
  | "switch_case"
  | "case_clause")
}

///|
fn is_block_scope_kind(kind : String) -> Bool {
  kind
  is ("block"
  | "statement_block"
  | "compound_statement"
  | "let_expression"
  | "block_expression")
}

///|
fn is_python_comprehension_kind(kind : String) -> Bool {
  kind
  is ("list_comprehension"
  | "set_comprehension"
  | "dictionary_comprehension"
  | "generator_expression")
}

///|
fn is_number_or_bool_kind(kind : String) -> Bool {
  kind
  is ("integer"
  | "number"
  | "int_literal"
  | "integer_literal"
  | "decimal_integer_literal"
  | "hex_integer_literal"
  | "octal_integer_literal"
  | "binary_integer_literal"
  | "hex_literal"
  | "octal_literal"
  | "binary_literal"
  | "float"
  | "float_literal"
  | "floating_point_literal"
  | "decimal_floating_point_literal"
  | "hex_floating_point_literal"
  | "real_literal"
  | "imaginary_literal"
  | "number_literal"
  | "boolean"
  | "boolean_literal"
  | "bool_literal"
  | "true"
  | "false"
  | "integer_scalar"
  | "float_scalar"
  | "boolean_scalar")
}

///|
fn SemAnalyzer::is_constant_literal(self : SemAnalyzer, idx : Int32) -> Bool {
  let node = self.nodes[idx]
  if node.error || node.broken {
    return false
  }
  if node.content is Some(_) {
    return true
  }
  if node.children.is_empty() && node.text is Some(t) {
    if is_number_or_bool_kind(node.kind) ||
      t is ("true" | "false" | "True" | "False") {
      return true
    }
  }
  // Unary `-` or `+` on a numeric literal (e.g. `-1024`, `-3.14`).
  if node.kind
    is ("unary_operator"
    | "unary_expression"
    | "sign_expression"
    | "negative_expression") &&
    node.children.length() == 2 {
    let op = self.nodes[node.children[0]]
    let operand = self.nodes[node.children[1]]
    if op.text is Some("-" | "+") &&
      operand.children.is_empty() &&
      operand.text is Some(_) &&
      is_number_or_bool_kind(operand.kind) {
      return true
    }
  }
  false
}

///|
fn SemAnalyzer::current_open_env(self : SemAnalyzer) -> OpenEnv {
  match self.scopes.last() {
    Some(scope) => scope.open_env
    None => Empty
  }
}

///|
fn SemAnalyzer::push_scope(self : SemAnalyzer, kind : ScopeKind) -> Unit {
  self.scopes.push(SemScope::new(kind, self.current_open_env()))
}

///|
fn SemAnalyzer::pop_scope_reassigned(self : SemAnalyzer) -> Map[String, Unit] {
  match self.scopes.pop() {
    Some(popped) if popped.kind is (Branch | Normal) => popped.reassigned
    _ => Map([])
  }
}

///|
fn SemAnalyzer::pop_scope(self : SemAnalyzer) -> Unit {
  let reassigned = self.pop_scope_reassigned()
  if !reassigned.is_empty() {
    for name, _ in reassigned {
      self.invalidate_enclosing(name)
    }
  }
}

///|
/// Mark `name` as dynamically overwritten in the enclosing scope when a
/// nested block or conditional/loop branch may reassign it.
fn SemAnalyzer::invalidate_enclosing(self : SemAnalyzer, name : String) -> Unit {
  if self.scopes.last() is Some(parent) {
    if self.lookup(name) is Some(_) {
      parent.bindings[name] = Dynamic
      if parent.kind is (Branch | Normal) &&
        !parent.declared_here.contains(name) {
        parent.reassigned[name] = ()
      }
    }
  }
}

///|
/// Record a binding or reassignment to `name` in the current scope. If `name`
/// is not a fresh block-local declaration (or in Python, where blocks share
/// function/module scope), record it so exiting the block/branch invalidates
/// any enclosing alias or constant binding.
fn SemAnalyzer::record_reassignment(
  self : SemAnalyzer,
  name : String,
  binding : SemBinding,
  is_fresh_block_decl : Bool,
) -> Unit {
  guard self.scopes.last() is Some(scope) else { return }
  let shadows_locally = is_fresh_block_decl && self.language.name != "python"
  if shadows_locally {
    scope.declared_here[name] = ()
  }
  scope.bindings[name] = binding
  if scope.kind is (Branch | Normal) &&
    !shadows_locally &&
    !scope.declared_here.contains(name) {
    scope.reassigned[name] = ()
  }
}

///|
fn SemAnalyzer::lookup(self : SemAnalyzer, name : String) -> SemBinding? {
  let is_python = self.language.name == "python"
  let mut passed_function = false
  for i = self.scopes.length() - 1; i >= 0; i = i - 1 {
    let scope = self.scopes[i]
    // In Python, a class body's namespace is not in the enclosing lexical
    // scope of methods defined inside that class.
    if is_python && passed_function && scope.kind is Class {
      continue
    }
    if scope.bindings.get(name) is Some(b) {
      return Some(b)
    }
    if scope.kind is Function {
      passed_function = true
    }
  }
  None
}

///|
fn SemAnalyzer::bind_current(
  self : SemAnalyzer,
  name : String,
  binding : SemBinding,
) -> Unit {
  if self.scopes.last() is Some(scope) {
    scope.declared_here[name] = ()
    scope.bindings[name] = binding
  }
}

///|
fn SemAnalyzer::register_alias_texts(
  self : SemAnalyzer,
  segs : Array[String],
) -> Unit {
  for seg in segs {
    self.texts[seg] = ()
  }
  self.texts["."] = ()
  self.texts["::"] = ()
}

///|
/// Collect all leaf identifier segments of a dotted/scoped path node iteratively
/// over its normalized preorder span.
fn SemAnalyzer::extract_path_segments(
  self : SemAnalyzer,
  idx : Int32,
  out : Array[String],
) -> Unit {
  let last = self.nodes[idx].last
  let mut i = idx
  while i <= last {
    let node = self.nodes[i]
    if node.error {
      i = node.last + 1
      continue
    }
    if node.children.is_empty() &&
      node.named &&
      node.text is Some(t) &&
      !t.is_empty() {
      out.push(t)
    }
    i += 1
  }
}

///|
/// Unquoted string literal content of `idx`, if it is a string literal.
fn SemAnalyzer::string_value(self : SemAnalyzer, idx : Int32) -> String? {
  let node = self.nodes[idx]
  match node.content {
    Some((s, e)) => Some(self.source.text(s, e))
    None => None
  }
}

///|
/// Extract a clean identifier name if `idx` is a simple identifier leaf.
fn SemAnalyzer::ident_name(self : SemAnalyzer, idx : Int32) -> String? {
  let node = self.nodes[idx]
  if node.named &&
    node.children.is_empty() &&
    is_ident_kind(node.kind) &&
    node.text is Some(name) {
    Some(name)
  } else {
    None
  }
}

///|
/// Normalize a JS/TS module specifier (e.g. `"node:child_process"` -> `"child_process"`).
/// Returns `None` for relative paths (`./`, `../`) or empty specifiers.
fn normalize_js_module(spec : String) -> String? {
  if spec.is_empty() || spec.has_prefix(".") || spec.has_prefix("/") {
    return None
  }
  let stripped = spec.strip_prefix("node:").unwrap_or(spec).to_owned()
  if stripped.is_empty() {
    None
  } else {
    Some(stripped)
  }
}

///|
/// Whether a JS/TS `function_declaration` / `class_declaration` sits in a
/// statement position (declaring a binding in its enclosing scope) rather than
/// an expression position (e.g. `const cb = function r() {}`, which JS/TS
/// normalizes to `function_declaration` via `renamed_kinds`).
fn SemAnalyzer::is_js_statement_decl(self : SemAnalyzer, idx : Int32) -> Bool {
  let node = self.nodes[idx]
  if node.outer_start != node.start {
    return false
  }
  let parent = self.parent_of[idx]
  if parent < 0 {
    return true
  }
  self.nodes[parent].kind
  is ("program"
  | "statement_block"
  | "export_statement"
  | "switch_case"
  | "switch_default"
  | "if_statement"
  | "else_clause"
  | "for_statement"
  | "for_in_statement"
  | "while_statement"
  | "do_statement"
  | "labeled_statement"
  | "statement_list"
  | "namespace_body"
  | "internal_module")
}

///|
/// Return `(child_idx, name)` for the declared function name of a function
/// declaration that introduces a binding in its enclosing lexical scope.
/// Returns `None` for anonymous functions, lambdas, arrow functions, named
/// function expressions, and class/object methods.
fn SemAnalyzer::enclosing_function_decl_name(
  self : SemAnalyzer,
  idx : Int32,
) -> (Int32, String)? {
  let node = self.nodes[idx]
  let introduces_enclosing = match (self.language.name, node.kind) {
    ("python", "function_definition") => true
    (
      "javascript"
      | "typescript",
      "function_declaration"
      | "generator_function_declaration",
    ) => self.is_js_statement_decl(idx)
    ("go", "function_declaration") => true
    ("rust", "function_item") => true
    _ => false
  }
  if !introduces_enclosing {
    return None
  }
  let mut last_ident : (Int32, String)? = None
  for child in node.children {
    if self.is_param_container(child) {
      break
    }
    if self.ident_name(child) is Some(name) {
      last_ident = Some((child, name))
    }
  }
  last_ident
}

///|
/// Iteratively extract all identifier names bound by a destructuring/LHS/
/// parameter/match pattern, ignoring default value expressions, type
/// annotations, and constructor/field labels.
fn SemAnalyzer::extract_pattern_names(
  self : SemAnalyzer,
  root : Int32,
  out : Array[String],
) -> Unit {
  let stack : Array[Int32] = [root]
  while stack.pop() is Some(idx) {
    let node = self.nodes[idx]
    if node.kind
      is ("constructor_path"
      | "constructor_name"
      | "module_path"
      | "field_path"
      | "type"
      | "type_annotation"
      | "type_constructor_path") {
      continue
    }
    if self.ident_name(idx) is Some(name) {
      if name != "_" {
        out.push(name)
      }
      continue
    }
    match node.kind {
      "default_parameter" | "assignment_pattern" =>
        for child in node.children {
          if self.nodes[child].named {
            stack.push(child)
            break
          }
        }
      "typed_parameter"
      | "typed_default_parameter"
      | "required_parameter"
      | "optional_parameter"
      | "typed_pattern" =>
        for child in node.children {
          let c = self.nodes[child]
          if c.named &&
            !(c.kind is ("type" | "type_annotation" | "accessibility_modifier")) {
            stack.push(child)
            break
          }
        }
      "parameter" => {
        let lang = self.language.name
        let items : Array[Int32] = []
        if lang == "rust" {
          for child in node.children {
            let c = self.nodes[child]
            if !c.named && c.text == Some(":") {
              break
            }
            if c.named {
              items.push(child)
            }
          }
        } else {
          let mut saw_eq = false
          for child in node.children {
            let c = self.nodes[child]
            if !c.named && c.text == Some("=") {
              saw_eq = true
              continue
            }
            if saw_eq {
              continue
            }
            if c.named &&
              !(c.kind is ("type" | "type_annotation" | "type_constructor_path")) {
              items.push(child)
            }
          }
        }
        for i = items.length() - 1; i >= 0; i = i - 1 {
          stack.push(items[i])
        }
      }
      "parameter_declaration" | "variadic_parameter_declaration" => {
        let named = node.children.filter(c => self.nodes[c].named)
        if named.length() >= 2 {
          for i = named.length() - 2; i >= 0; i = i - 1 {
            stack.push(named[i])
          }
        }
      }
      "formal_parameter" | "spread_parameter" | "catch_formal_parameter" => {
        let mut last_name : String? = None
        for child in node.children {
          if self.ident_name(child) is Some(name) {
            last_name = Some(name)
          }
        }
        if last_name is Some(name) {
          out.push(name)
        }
      }
      "pair_pattern" => {
        let named = node.children.filter(c => self.nodes[c].named)
        if named.length() >= 2 {
          stack.push(named[1])
        }
      }
      "field_pattern" => {
        let named = node.children.filter(c => self.nodes[c].named)
        if named.length() >= 2 {
          stack.push(named[named.length() - 1])
        } else if named.length() == 1 {
          stack.push(named[0])
        }
      }
      "constructor_pattern" | "application_pattern" => {
        let named = node.children.filter(c => self.nodes[c].named)
        for i = named.length() - 1; i >= 1; i = i - 1 {
          stack.push(named[i])
        }
      }
      "self_parameter" => out.push("self")
      "list_splat_pattern"
      | "dictionary_splat_pattern"
      | "rest_pattern"
      | "tuple_pattern"
      | "list_pattern"
      | "array_pattern"
      | "object_pattern"
      | "record_pattern"
      | "cons_pattern"
      | "alias_pattern"
      | "or_pattern"
      | "pattern_list"
      | "expression_list"
      | "identifier_list"
      | "parenthesized_pattern"
      | "tuple_struct_pattern"
      | "struct_pattern"
      | "as_pattern_target"
      | "exception_pattern" =>
        for i = node.children.length() - 1; i >= 0; i = i - 1 {
          let child = node.children[i]
          if self.nodes[child].named {
            stack.push(child)
          }
        }
      _ => ()
    }
  }
}

///|
/// Collect parameter binding names from a parameter list or single parameter
/// node, while collecting any default-value / type-annotation subtrees that
/// should still be visited for references.
fn SemAnalyzer::collect_param_bindings_and_exprs(
  self : SemAnalyzer,
  root : Int32,
  names : Array[String],
  exprs : Array[Int32],
) -> Unit {
  let stack : Array[Int32] = [root]
  while stack.pop() is Some(param_node) {
    let node = self.nodes[param_node]
    match node.kind {
      "parameters"
      | "formal_parameters"
      | "parameter_list"
      | "method_parameters"
      | "block_parameters"
      | "closure_parameters"
      | "lambda_parameters" =>
        for i = node.children.length() - 1; i >= 0; i = i - 1 {
          let child = node.children[i]
          if self.nodes[child].named {
            stack.push(child)
          }
        }
      "default_parameter" | "assignment_pattern" => {
        let named = node.children.filter(c => self.nodes[c].named)
        if named.length() >= 1 {
          self.extract_pattern_names(named[0], names)
        }
        if named.length() >= 2 {
          exprs.push(named[1])
        }
      }
      "typed_parameter"
      | "typed_default_parameter"
      | "required_parameter"
      | "optional_parameter" => {
        let named = node.children.filter(c => self.nodes[c].named)
        if named.length() >= 1 {
          self.extract_pattern_names(named[0], names)
        }
        for i in 1..<named.length() {
          exprs.push(named[i])
        }
      }
      "parameter" => {
        self.extract_pattern_names(param_node, names)
        let mut saw_sep = false
        for child in node.children {
          let c = self.nodes[child]
          if !c.named && c.text is Some("=" | ":") {
            saw_sep = true
            continue
          }
          if saw_sep && c.named {
            exprs.push(child)
          }
        }
      }
      _ => self.extract_pattern_names(param_node, names)
    }
  }
}

///|
/// Whether `idx` is a parameter list container node (including single-parameter
/// containers collapsed by normalization, such as Python `lambda t: ...`).
fn SemAnalyzer::is_param_container(self : SemAnalyzer, idx : Int32) -> Bool {
  let node = self.nodes[idx]
  node.kind
  is ("parameters"
  | "formal_parameters"
  | "parameter_list"
  | "method_parameters"
  | "block_parameters"
  | "closure_parameters"
  | "lambda_parameters") ||
  node.outer_kind
  is ("parameters"
  | "formal_parameters"
  | "parameter_list"
  | "method_parameters"
  | "block_parameters"
  | "closure_parameters"
  | "lambda_parameters")
}

///|
/// Pre-scan the lexical scope rooted at `root` for variables that are assigned
/// more than once or mutated in place, without conflating independent bindings
/// in nested functions/blocks/comprehensions. Uses explicit work stacks and
/// push/pop shadow ref-counts so scanning is strictly O(N) with O(1) call stack.
fn SemAnalyzer::find_mutated_vars(
  self : SemAnalyzer,
  root : Int32,
) -> Map[String, Unit] {
  let counts : Map[String, Int32] = Map([])
  let mutated : Map[String, Unit] = Map([])
  let shadow_counts : Map[String, Int32] = Map([])
  let is_python = self.language.name == "python"
  let is_block_scoped = !is_python

  fn is_shadowed(name : String) -> Bool {
    shadow_counts.get_or_default(name, 0) > 0
  }

  fn push_shadows(names : Array[String]) -> Unit {
    for name in names {
      shadow_counts[name] = shadow_counts.get_or_default(name, 0) + 1
    }
  }

  fn pop_shadows(names : Array[String]) -> Unit {
    for name in names {
      let cur = shadow_counts.get_or_default(name, 0)
      if cur <= 1 {
        shadow_counts.remove(name)
      } else {
        shadow_counts[name] = cur - 1
      }
    }
  }

  fn bump_write(name : String, force_mut : Bool) -> Unit {
    if force_mut {
      mutated[name] = ()
    } else {
      let n = counts.get_or_default(name, 0) + 1
      counts[name] = n
      if n > 1 {
        mutated[name] = ()
      }
    }
  }

  fn collect_nested_decls(start : Int32, out : Array[String]) -> Unit {
    let stack : Array[Int32] = [start]
    while stack.pop() is Some(idx) {
      let node = self.nodes[idx]
      for i = node.children.length() - 1; i >= 0; i = i - 1 {
        let child = node.children[i]
        let c = self.nodes[child]
        if self.is_param_container(child) {
          let dummy : Array[Int32] = []
          self.collect_param_bindings_and_exprs(child, out, dummy)
          continue
        }
        if c.kind
          is ("lexical_declaration"
          | "variable_declaration"
          | "local_variable_declaration") {
          for sub in c.children {
            if self.ident_name(sub) is Some(name) {
              out.push(name)
            }
          }
          stack.push(child)
        } else if c.kind
          is ("variable_declarator"
          | "let_declaration"
          | "const_item"
          | "static_item"
          | "var_spec"
          | "const_spec"
          | "short_var_declaration"
          | "init_declarator") {
          for sub in c.children {
            let sc = self.nodes[sub]
            if !sc.named && sc.text is Some("=" | ":=") {
              break
            }
            if sc.named {
              self.extract_pattern_names(sub, out)
              break
            }
          }
        } else if self.enclosing_function_decl_name(child) is Some((_, name)) {
          out.push(name)
        } else if c.kind is ("class_declaration" | "class_definition") {
          for sub in c.children {
            if self.ident_name(sub) is Some(name) {
              out.push(name)
              break
            }
          }
        } else if !is_function_scope_kind(c.kind) &&
          !is_class_scope_kind(c.kind) {
          stack.push(child)
        }
      }
    }
  }

  // Iteratively scan a nested function/closure for writes to non-local outer variables.
  fn scan_nested_func(start : Int32) -> Unit {
    if is_python {
      let last = self.nodes[start].last
      let mut i = start
      while i <= last {
        let node = self.nodes[i]
        if node.kind is ("global_statement" | "nonlocal_statement") {
          for child in node.children {
            if self.ident_name(child) is Some(name) {
              mutated[name] = ()
            }
          }
          i = node.last + 1
          continue
        }
        i += 1
      }
      return
    }
    let stack : Array[NestedScanTask] = [ScanNode(start)]
    while stack.pop() is Some(task) {
      match task {
        ScanPopShadows(names) => pop_shadows(names)
        ScanNode(idx) => {
          let node = self.nodes[idx]
          match node.kind {
            "augmented_assignment"
            | "augmented_assignment_expression"
            | "compound_assignment_expr"
            | "update_expression"
            | "inc_statement"
            | "dec_statement" =>
              for child in node.children {
                if self.nodes[child].named {
                  if self.ident_name(child) is Some(name) && !is_shadowed(name) {
                    mutated[name] = ()
                  }
                  break
                }
              }
            "assignment" | "assignment_expression" | "assignment_statement" => {
              let mut lhs : Int32? = None
              for child in node.children {
                let c = self.nodes[child]
                if !c.named && c.text is Some(op) && op.contains("=") {
                  break
                }
                if c.named && lhs is None {
                  lhs = Some(child)
                }
              }
              if lhs is Some(l) &&
                self.ident_name(l) is Some(name) &&
                !is_shadowed(name) {
                mutated[name] = ()
              }
            }
            "reference_expression" =>
              if node.children
                .iter()
                .any(c => self.nodes[c].kind == "mutable_specifier") {
                for child in node.children {
                  if self.ident_name(child) is Some(name) && !is_shadowed(name) {
                    mutated[name] = ()
                  }
                }
              }
            _ => ()
          }
          for i = node.children.length() - 1; i >= 0; i = i - 1 {
            let child = node.children[i]
            let c = self.nodes[child]
            if is_function_scope_kind(c.kind) {
              let local_names : Array[String] = []
              if c.kind is ("arrow_function" | "fun_expression") {
                for sub in c.children {
                  let sc = self.nodes[sub]
                  if !sc.named && sc.text is Some("=>" | "->") {
                    break
                  }
                  if self.ident_name(sub) is Some(name) {
                    local_names.push(name)
                    break
                  }
                }
              }
              collect_nested_decls(child, local_names)
              push_shadows(local_names)
              stack.push(ScanPopShadows(local_names))
              stack.push(ScanNode(child))
            } else {
              stack.push(ScanNode(child))
            }
          }
        }
      }
    }
  }

  let walk_stack : Array[MutWalkTask] = [WalkNode(root, true)]
  while walk_stack.pop() is Some(task) {
    match task {
      PopShadows(names) => pop_shadows(names)
      WalkNode(idx, is_root) => {
        let node = self.nodes[idx]
        if node.error {
          continue
        }
        if !is_root {
          if is_python && is_python_comprehension_kind(node.kind) {
            let last = node.last
            for j in idx..<=last {
              let cur = self.nodes[j]
              if cur.kind == "named_expression" {
                for child in cur.children {
                  if self.nodes[child].named {
                    let names : Array[String] = []
                    self.extract_pattern_names(child, names)
                    for name in names {
                      bump_write(name, true)
                    }
                    break
                  }
                }
              }
            }
            continue
          }
          if is_function_scope_kind(node.kind) {
            if self.enclosing_function_decl_name(idx) is Some((_, name)) &&
              !is_shadowed(name) {
              bump_write(name, false)
            }
            let local_names : Array[String] = []
            if node.kind is ("arrow_function" | "fun_expression") {
              for child in node.children {
                let c = self.nodes[child]
                if !c.named && c.text is Some("=>" | "->") {
                  break
                }
                if self.ident_name(child) is Some(name) {
                  local_names.push(name)
                  break
                }
              }
            }
            collect_nested_decls(idx, local_names)
            push_shadows(local_names)
            scan_nested_func(idx)
            pop_shadows(local_names)
            continue
          }
          if is_class_scope_kind(node.kind) {
            let is_enclosing_class = match (self.language.name, node.kind) {
              ("javascript" | "typescript", "class_declaration") =>
                self.is_js_statement_decl(idx)
              (_, "class_definition" | "class_declaration") => true
              _ => false
            }
            if is_enclosing_class {
              for child in node.children {
                if self.ident_name(child) is Some(name) && !is_shadowed(name) {
                  bump_write(name, false)
                  break
                }
              }
            }
            continue
          }
        }
        match node.kind {
          "augmented_assignment"
          | "augmented_assignment_expression"
          | "compound_assignment_expr"
          | "update_expression"
          | "inc_statement"
          | "dec_statement" =>
            for child in node.children {
              if self.nodes[child].named {
                if self.ident_name(child) is Some(name) && !is_shadowed(name) {
                  bump_write(name, true)
                }
                break
              }
            }
          "assignment"
          | "assignment_expression"
          | "assignment_statement"
          | "named_expression" => {
            let mut lhs : Int32? = None
            let mut is_compound = false
            for child in node.children {
              let c = self.nodes[child]
              if !c.named && c.text is Some(op) && op.contains("=") {
                if op != "=" && op != ":=" {
                  is_compound = true
                }
                break
              }
              if c.named && lhs is None {
                lhs = Some(child)
              }
            }
            if lhs is Some(l) {
              let names : Array[String] = []
              self.extract_pattern_names(l, names)
              for name in names {
                if !is_shadowed(name) {
                  bump_write(name, is_compound)
                }
              }
            }
          }
          "reference_expression" =>
            if node.children
              .iter()
              .any(c => self.nodes[c].kind == "mutable_specifier") {
              for child in node.children {
                if self.ident_name(child) is Some(name) && !is_shadowed(name) {
                  bump_write(name, true)
                }
              }
            }
          "variable_declarator"
          | "init_declarator"
          | "let_declaration"
          | "const_item"
          | "static_item"
          | "const_spec"
          | "var_spec"
          | "short_var_declaration"
          | "let_expression" => {
            let is_mut = node.children
              .iter()
              .any(c => {
                self.nodes[c].kind == "mutable_specifier" ||
                self.nodes[c].text == Some("mut")
              })
            let names : Array[String] = []
            for child in node.children {
              let c = self.nodes[child]
              if !c.named && c.text is Some("=" | ":=") {
                break
              }
              if c.named &&
                (
                  self.ident_name(child) is Some(_) ||
                  c.kind == "object_pattern"
                ) {
                self.extract_pattern_names(child, names)
                break
              }
            }
            for name in names {
              if !is_shadowed(name) {
                bump_write(name, is_mut)
              }
            }
          }
          "for_in_statement" if self.language.name
            is ("javascript" | "typescript") => {
            let is_block_local = node.children
              .iter()
              .any(c => {
                !self.nodes[c].named &&
                self.nodes[c].text is Some("let" | "const")
              })
            if !is_block_local {
              for child in node.children {
                let c = self.nodes[child]
                if !c.named && c.text is Some("in" | "of") {
                  break
                }
                if c.named {
                  let names : Array[String] = []
                  self.extract_pattern_names(child, names)
                  for name in names {
                    if !is_shadowed(name) {
                      bump_write(name, true)
                    }
                  }
                }
              }
            }
          }
          "range_clause" if self.language.name == "go" => {
            let is_assign = node.children
              .iter()
              .any(c => !self.nodes[c].named && self.nodes[c].text == Some("="))
            if is_assign {
              for child in node.children {
                let c = self.nodes[child]
                if !c.named && c.text == Some("=") {
                  break
                }
                if c.named {
                  let names : Array[String] = []
                  self.extract_pattern_names(child, names)
                  for name in names {
                    if !is_shadowed(name) {
                      bump_write(name, true)
                    }
                  }
                }
              }
            }
          }
          "for_statement" if is_python =>
            for child in node.children {
              let c = self.nodes[child]
              if !c.named && c.text == Some("in") {
                break
              }
              if c.named {
                let names : Array[String] = []
                self.extract_pattern_names(child, names)
                for name in names {
                  bump_write(name, true)
                }
              }
            }
          "as_pattern" if is_python => {
            let mut after_as = false
            for child in node.children {
              let c = self.nodes[child]
              if !c.named && c.text == Some("as") {
                after_as = true
                continue
              }
              if after_as && c.named {
                let names : Array[String] = []
                self.extract_pattern_names(child, names)
                for name in names {
                  bump_write(name, true)
                }
              }
            }
          }
          "as_pattern_target" if is_python => {
            let names : Array[String] = []
            self.extract_pattern_names(idx, names)
            for name in names {
              bump_write(name, true)
            }
          }
          "except_clause" if is_python => {
            let mut after_as = false
            for child in node.children {
              let c = self.nodes[child]
              if !c.named && c.text == Some("as") {
                after_as = true
                continue
              }
              if after_as && self.ident_name(child) is Some(name) {
                bump_write(name, true)
              }
            }
          }
          _ => ()
        }
        if is_python && node.outer_kind == "as_pattern_target" {
          let names : Array[String] = []
          self.extract_pattern_names(idx, names)
          for name in names {
            bump_write(name, true)
          }
        }
        if !is_root &&
          is_block_scoped &&
          (is_block_scope_kind(node.kind) || is_branch_scope_kind(node.kind)) {
          let local_names : Array[String] = []
          for child in node.children {
            let c = self.nodes[child]
            if c.kind
              is ("lexical_declaration"
              | "local_variable_declaration"
              | "let_declaration"
              | "short_var_declaration"
              | "var_declaration"
              | "const_declaration") {
              collect_nested_decls(child, local_names)
              for sub in c.children {
                if self.ident_name(sub) is Some(name) {
                  local_names.push(name)
                }
              }
            } else if c.kind
              is ("variable_declarator" | "var_spec" | "const_spec") {
              for sub in c.children {
                if self.ident_name(sub) is Some(name) {
                  local_names.push(name)
                  break
                }
              }
            }
          }
          push_shadows(local_names)
          walk_stack.push(PopShadows(local_names))
          for i = node.children.length() - 1; i >= 0; i = i - 1 {
            walk_stack.push(WalkNode(node.children[i], false))
          }
          continue
        }
        for i = node.children.length() - 1; i >= 0; i = i - 1 {
          let child = node.children[i]
          if is_root && self.is_param_container(child) {
            continue
          }
          walk_stack.push(WalkNode(child, false))
        }
      }
    }
  }
  mutated
}

///|
/// Handle import / module alias statements. Returns true if `idx` was an import
/// or alias statement whose children have already been handled (or pushed onto
/// `work`).
fn SemAnalyzer::handle_import(
  self : SemAnalyzer,
  idx : Int32,
  mutated : Map[String, Unit],
  work : Array[VisitTask],
) -> Bool {
  let node = self.nodes[idx]
  let lang = self.language.name
  match (lang, node.kind) {
    ("python", "import_statement") => {
      for child in node.children {
        let c = self.nodes[child]
        if c.kind == "aliased_import" {
          let named = c.children.filter(i => self.nodes[i].named)
          if named.length() >= 2 &&
            self.ident_name(named[named.length() - 1]) is Some(alias_name) {
            if mutated.contains(alias_name) {
              self.record_reassignment(alias_name, Dynamic, false)
            } else {
              let segs : Array[String] = []
              self.extract_path_segments(named[0], segs)
              if !segs.is_empty() {
                self.record_reassignment(alias_name, Alias(segs), false)
                self.register_alias_texts(segs)
              }
            }
          }
        } else if c.named {
          let segs : Array[String] = []
          self.extract_path_segments(child, segs)
          if segs.get(0) is Some(top) {
            self.record_reassignment(top, Dynamic, false)
          }
        }
      }
      true
    }
    ("python", "import_from_statement") => {
      let mut module_segs : Array[String]? = None
      let mut is_relative = false
      let mut after_import = false
      for child in node.children {
        let c = self.nodes[child]
        if !c.named && c.text == Some("import") {
          after_import = true
          continue
        }
        if !after_import {
          if c.kind == "relative_import" {
            is_relative = true
            continue
          }
          if c.named && module_segs is None {
            let segs : Array[String] = []
            self.extract_path_segments(child, segs)
            if !segs.is_empty() {
              module_segs = Some(segs)
            }
          }
          continue
        }
        if c.kind == "aliased_import" {
          let named = c.children.filter(i => self.nodes[i].named)
          if named.length() >= 2 &&
            self.ident_name(named[named.length() - 1]) is Some(alias_name) {
            if !is_relative &&
              !mutated.contains(alias_name) &&
              module_segs is Some(mod_segs) {
              let item_segs : Array[String] = []
              self.extract_path_segments(named[0], item_segs)
              if !item_segs.is_empty() {
                let full = [..mod_segs, ..item_segs]
                self.record_reassignment(alias_name, Alias(full), false)
                self.register_alias_texts(full)
                continue
              }
            }
            self.record_reassignment(alias_name, Dynamic, false)
          }
        } else if c.named {
          let item_segs : Array[String] = []
          self.extract_path_segments(child, item_segs)
          if item_segs.length() == 1 {
            if !is_relative &&
              !mutated.contains(item_segs[0]) &&
              module_segs is Some(mod_segs) {
              let full = [..mod_segs, item_segs[0]]
              self.record_reassignment(item_segs[0], Alias(full), false)
              self.register_alias_texts(full)
            } else {
              self.record_reassignment(item_segs[0], Dynamic, false)
            }
          }
        }
      }
      true
    }
    ("javascript" | "typescript", "import_statement") => {
      let mut mod_name : String? = None
      for child in node.children {
        if self.string_value(child) is Some(spec) {
          mod_name = normalize_js_module(spec)
        }
      }
      guard mod_name is Some(mod_str) else { return true }
      for child in node.children {
        let c = self.nodes[child]
        if !c.named && c.text == Some("from") {
          break
        }
        if self.ident_name(child) is Some(def_name) {
          let segs = [mod_str]
          self.bind_current(def_name, Alias(segs))
          self.register_alias_texts(segs)
        }
      }
      let last = node.last
      for i in idx..<=last {
        let cur = self.nodes[i]
        match cur.kind {
          "namespace_import" =>
            for c in cur.children {
              if self.ident_name(c) is Some(alias_name) {
                let segs = [mod_str]
                self.bind_current(alias_name, Alias(segs))
                self.register_alias_texts(segs)
              }
            }
          "named_imports" =>
            for c in cur.children {
              if self.ident_name(c) is Some(name) {
                let segs = [mod_str, name]
                self.bind_current(name, Alias(segs))
                self.register_alias_texts(segs)
              }
            }
          "import_specifier" => {
            let named = cur.children.filter(c => self.nodes[c].named)
            match named {
              [orig] =>
                if self.ident_name(orig) is Some(name) {
                  let segs = [mod_str, name]
                  self.bind_current(name, Alias(segs))
                  self.register_alias_texts(segs)
                }
              [orig, alias_node] =>
                if self.ident_name(orig) is Some(orig_name) &&
                  self.ident_name(alias_node) is Some(local_name) {
                  let segs = [mod_str, orig_name]
                  self.bind_current(local_name, Alias(segs))
                  self.register_alias_texts(segs)
                }
              _ => ()
            }
          }
          "import_clause" =>
            for c in cur.children {
              if self.ident_name(c) is Some(def_name) {
                let segs = [mod_str]
                self.bind_current(def_name, Alias(segs))
                self.register_alias_texts(segs)
              }
            }
          _ => ()
        }
      }
      true
    }
    ("go", "import_spec") => {
      let mut alias_name : String? = None
      let mut pkg_path : String? = None
      for child in node.children {
        if self.string_value(child) is Some(spec) {
          pkg_path = Some(spec)
        } else if self.ident_name(child) is Some(name) &&
          name != "_" &&
          name != "." {
          alias_name = Some(name)
        }
      }
      if alias_name is Some(alias_id) && pkg_path is Some(path) {
        let short = match path.rev_find("/") {
          Some(slash) => path.clamped_view(start=slash + 1).to_owned()
          None => path
        }
        if !short.is_empty() {
          let segs = [short]
          self.bind_current(alias_id, Alias(segs))
          self.register_alias_texts(segs)
        }
      }
      true
    }
    ("rust", "use_declaration") => {
      for child in node.children {
        if self.nodes[child].named {
          self.handle_rust_use_tree(child)
        }
      }
      true
    }
    ("java", "import_declaration") => {
      let has_star = node.children
        .iter()
        .any(c => {
          self.nodes[c].kind == "asterisk" || self.nodes[c].text == Some("*")
        })
      if !has_star {
        let segs : Array[String] = []
        for child in node.children {
          if self.nodes[child].named {
            self.extract_path_segments(child, segs)
          }
        }
        if segs.length() >= 2 && segs.last() is Some(short) {
          self.bind_current(short, Alias(segs))
          self.register_alias_texts(segs)
        }
      }
      true
    }
    ("ocaml", "module_definition") => {
      let to_visit : Array[Int32] = []
      for child in node.children {
        let c = self.nodes[child]
        if c.kind != "module_binding" {
          continue
        }
        let named = c.children.filter(n => self.nodes[n].named)
        if named.length() == 2 && self.ident_name(named[0]) is Some(alias_name) {
          let target_node = self.nodes[named[1]]
          if target_node.kind is ("module_path" | "module_name") {
            let segs : Array[String] = []
            self.extract_path_segments(named[1], segs)
            if !segs.is_empty() {
              self.bind_current(alias_name, Alias(segs))
              self.register_alias_texts(segs)
              continue
            }
          }
          self.bind_current(alias_name, Dynamic)
          to_visit.push(named[1])
        } else {
          if named.get(0) is Some(name_node) &&
            self.ident_name(name_node) is Some(mod_name) {
            self.bind_current(mod_name, Dynamic)
          }
          for i in 1..<named.length() {
            to_visit.push(named[i])
          }
        }
      }
      for i = to_visit.length() - 1; i >= 0; i = i - 1 {
        work.push(VisitNode(to_visit[i], mutated, true))
      }
      true
    }
    ("ocaml", "open_module") => {
      let segs : Array[String] = []
      for child in node.children {
        if self.nodes[child].named {
          self.extract_path_segments(child, segs)
        }
      }
      if !segs.is_empty() && self.scopes.last() is Some(scope) {
        scope.open_env = Cons(segs, scope.open_env)
        self.register_alias_texts(segs)
      }
      true
    }
    _ => false
  }
}

///|
fn SemAnalyzer::handle_rust_use_tree(self : SemAnalyzer, root : Int32) -> Unit {
  let stack : Array[(Int32, Array[String])] = [(root, [])]
  while stack.pop() is Some((idx, prefix)) {
    let node = self.nodes[idx]
    match node.kind {
      "use_as_clause" => {
        let named = node.children.filter(c => self.nodes[c].named)
        if named.length() >= 2 &&
          self.ident_name(named[named.length() - 1]) is Some(alias_name) {
          let segs : Array[String] = []
          self.extract_path_segments(named[0], segs)
          let full = [..prefix, ..segs]
          if !full.is_empty() {
            self.bind_current(alias_name, Alias(full))
            self.register_alias_texts(full)
          }
        }
      }
      "scoped_use_list" => {
        let named = node.children.filter(c => self.nodes[c].named)
        if named.length() == 2 {
          let segs : Array[String] = []
          self.extract_path_segments(named[0], segs)
          let next_prefix = [..prefix, ..segs]
          stack.push((named[1], next_prefix))
        }
      }
      "use_list" =>
        for i = node.children.length() - 1; i >= 0; i = i - 1 {
          let child = node.children[i]
          if self.nodes[child].named {
            stack.push((child, prefix))
          }
        }
      "scoped_identifier" => {
        let segs : Array[String] = []
        self.extract_path_segments(idx, segs)
        let full = [..prefix, ..segs]
        if full.length() >= 2 && full.last() is Some(short) {
          self.bind_current(short, Alias(full))
          self.register_alias_texts(full)
        }
      }
      _ =>
        if self.ident_name(idx) is Some(name) {
          if name == "self" {
            if prefix.last() is Some(short) {
              self.bind_current(short, Alias(prefix))
              self.register_alias_texts(prefix)
            }
          } else {
            let full = [..prefix, name]
            if full.length() >= 2 {
              self.bind_current(name, Alias(full))
              self.register_alias_texts(full)
            }
          }
        }
    }
  }
}

///|
/// Try to handle a JS/TS `require("mod")` declarator:
/// `const cp = require("child_process")` or `const { exec: run } = require("child_process")`.
fn SemAnalyzer::try_js_require(
  self : SemAnalyzer,
  lhs : Int32,
  rhs : Int32,
  is_decl : Bool,
  mutated : Map[String, Unit],
) -> Bool {
  if !(self.language.name is ("javascript" | "typescript")) {
    return false
  }
  let call = self.nodes[rhs]
  if call.kind != "call_expression" {
    return false
  }
  let named = call.children.filter(c => self.nodes[c].named)
  guard named.length() >= 2 &&
    self.ident_name(named[0]) == Some("require") &&
    self.lookup("require") is None else {
    return false
  }
  let args = self.nodes[named[1]].children.filter(c => self.nodes[c].named)
  guard args.length() == 1 && self.string_value(args[0]) is Some(spec) else {
    return false
  }
  guard normalize_js_module(spec) is Some(mod_str) else { return false }
  if self.ident_name(lhs) is Some(name) {
    if mutated.contains(name) {
      self.record_reassignment(name, Dynamic, is_decl)
    } else {
      let segs = [mod_str]
      self.record_reassignment(name, Alias(segs), is_decl)
      self.register_alias_texts(segs)
    }
    return true
  }
  if self.nodes[lhs].kind == "object_pattern" {
    for child in self.nodes[lhs].children {
      let c = self.nodes[child]
      if c.kind == "pair_pattern" {
        let pair_named = c.children.filter(p => self.nodes[p].named)
        if pair_named.length() == 2 &&
          self.ident_name(pair_named[0]) is Some(orig) &&
          self.ident_name(pair_named[1]) is Some(local_name) {
          if mutated.contains(local_name) {
            self.record_reassignment(local_name, Dynamic, is_decl)
          } else {
            let segs = [mod_str, orig]
            self.record_reassignment(local_name, Alias(segs), is_decl)
            self.register_alias_texts(segs)
          }
        }
      } else if self.ident_name(child) is Some(name) {
        if mutated.contains(name) {
          self.record_reassignment(name, Dynamic, is_decl)
        } else {
          let segs = [mod_str, name]
          self.record_reassignment(name, Alias(segs), is_decl)
          self.register_alias_texts(segs)
        }
      }
    }
    return true
  }
  false
}

///|
/// Resolve a constant RHS expression to its canonical literal node index.
fn SemAnalyzer::resolve_const_rhs(self : SemAnalyzer, rhs : Int32) -> Int32? {
  if self.is_constant_literal(rhs) {
    return Some(rhs)
  }
  if self.ident_name(rhs) is Some(name) {
    match self.lookup(name) {
      Some(Const(val_idx)) => return Some(val_idx)
      _ => ()
    }
  }
  None
}

///|
/// Try to extract `(lhs_idx, rhs_idx, is_mutable, is_fresh_decl)` from a
/// declaration or simple assignment node.
fn SemAnalyzer::extract_binding_pair(
  self : SemAnalyzer,
  idx : Int32,
) -> (Int32, Int32, Bool, Bool)? {
  let node = self.nodes[idx]
  match node.kind {
    "assignment"
    | "assignment_expression"
    | "assignment_statement"
    | "named_expression" => {
      let mut lhs : Int32? = None
      let mut rhs : Int32? = None
      let mut saw_eq = false
      for child in node.children {
        let c = self.nodes[child]
        if !c.named && c.text is Some("=" | ":=") {
          saw_eq = true
          continue
        }
        if !c.named && c.text is Some(op) && op.contains("=") {
          return None
        }
        if c.named {
          if !saw_eq && lhs is None {
            lhs = Some(child)
          } else if saw_eq && rhs is None {
            rhs = Some(child)
          }
        }
      }
      match (lhs, rhs) {
        (Some(l), Some(r)) => Some((l, r, false, false))
        _ => None
      }
    }
    "variable_declarator"
    | "init_declarator"
    | "let_declaration"
    | "const_item"
    | "static_item"
    | "const_spec"
    | "var_spec"
    | "short_var_declaration"
    | "let_expression"
    | "const_definition"
    | "let_binding"
    | "val_definition"
    | "local_declaration" => {
      let is_mut = node.children
        .iter()
        .any(c => {
          self.nodes[c].kind == "mutable_specifier" ||
          self.nodes[c].text == Some("mut")
        })
      let mut lhs : Int32? = None
      let mut rhs : Int32? = None
      let mut saw_eq = false
      for child in node.children {
        let c = self.nodes[child]
        if !c.named && c.text is Some("=" | ":=") {
          saw_eq = true
          continue
        }
        if c.named {
          if !saw_eq && lhs is None {
            if self.ident_name(child) is Some(_) || c.kind == "object_pattern" {
              lhs = Some(child)
            }
          } else if saw_eq && rhs is None {
            rhs = Some(child)
          }
        }
      }
      if node.kind == "let_binding" {
        let mut before_eq = 0
        for child in node.children {
          let c = self.nodes[child]
          if !c.named && c.text == Some("=") {
            break
          }
          if c.named {
            before_eq += 1
          }
        }
        if before_eq != 1 {
          return None
        }
      }
      match (lhs, rhs) {
        (Some(l), Some(r)) => Some((l, r, is_mut, true))
        _ => None
      }
    }
    _ => None
  }
}

///|
/// Queue visits for any evaluated subexpressions on an assignment LHS (such as
/// receiver expressions in `obj.prop = v` or index expressions in
/// `obj[t.run()] = v`), without treating the assigned target identifier itself
/// as a variable read.
fn SemAnalyzer::push_assignment_target(
  self : SemAnalyzer,
  root : Int32,
  mutated : Map[String, Unit],
  work : Array[VisitTask],
) -> Unit {
  let eval_nodes : Array[Int32] = []
  let stack : Array[Int32] = [root]
  while stack.pop() is Some(idx) {
    if self.ident_name(idx) is Some(_) {
      continue
    }
    let node = self.nodes[idx]
    if is_qualified_kind(node.kind) || is_member_access_kind(node.kind) {
      for child in node.children {
        if self.nodes[child].named {
          eval_nodes.push(child)
          break
        }
      }
      continue
    }
    if node.kind
      is ("subscript"
      | "subscript_expression"
      | "index_expression"
      | "element_access_expression") {
      for child in node.children {
        if self.nodes[child].named {
          eval_nodes.push(child)
        }
      }
      continue
    }
    if node.kind
      is ("tuple_pattern"
      | "pattern_list"
      | "list_pattern"
      | "array_pattern"
      | "object_pattern"
      | "expression_list"
      | "pair_pattern"
      | "assignment_pattern") {
      for i = node.children.length() - 1; i >= 0; i = i - 1 {
        let child = node.children[i]
        if self.nodes[child].named {
          stack.push(child)
        }
      }
      continue
    }
    for child in node.children {
      if self.nodes[child].named {
        eval_nodes.push(child)
      }
    }
  }
  for i = eval_nodes.length() - 1; i >= 0; i = i - 1 {
    work.push(VisitNode(eval_nodes[i], mutated, true))
  }
}

///|
/// Handle an OCaml function `let_binding` (`let g x y = body`).
fn SemAnalyzer::handle_ocaml_let_function(
  self : SemAnalyzer,
  idx : Int32,
  mutated : Map[String, Unit],
  work : Array[VisitTask],
) -> Bool {
  let node = self.nodes[idx]
  if self.language.name != "ocaml" || node.kind != "let_binding" {
    return false
  }
  let before_eq : Array[Int32] = []
  let after_eq : Array[Int32] = []
  let mut saw_eq = false
  for child in node.children {
    let c = self.nodes[child]
    if !c.named && c.text == Some("=") {
      saw_eq = true
      continue
    }
    if c.named {
      if !saw_eq {
        before_eq.push(child)
      } else {
        after_eq.push(child)
      }
    }
  }
  if before_eq.length() <= 1 {
    return false
  }
  let fn_names : Array[String] = []
  self.extract_pattern_names(before_eq[0], fn_names)
  for name in fn_names {
    self.bind_current(name, Dynamic)
  }
  let param_names : Array[String] = []
  let param_exprs : Array[Int32] = []
  for i in 1..<before_eq.length() {
    self.collect_param_bindings_and_exprs(
      before_eq[i],
      param_names,
      param_exprs,
    )
  }
  let inner_mutated = self.find_mutated_vars(idx)
  work.push(PopScope)
  for i = after_eq.length() - 1; i >= 0; i = i - 1 {
    work.push(VisitNode(after_eq[i], inner_mutated, true))
  }
  for name in param_names {
    work.push(BindDynamic(name, false))
  }
  work.push(PushScope(Function))
  for i = param_exprs.length() - 1; i >= 0; i = i - 1 {
    work.push(VisitNode(param_exprs[i], mutated, true))
  }
  true
}

///|
/// Handle OCaml `match_case` (`| pattern [when guard] -> body`).
fn SemAnalyzer::handle_ocaml_match_case(
  self : SemAnalyzer,
  idx : Int32,
  work : Array[VisitTask],
) -> Bool {
  let node = self.nodes[idx]
  if self.language.name != "ocaml" || node.kind != "match_case" {
    return false
  }
  let pat_nodes : Array[Int32] = []
  let body_nodes : Array[Int32] = []
  let mut after_pat = false
  for child in node.children {
    let c = self.nodes[child]
    if !c.named && c.text is Some("->" | "when") {
      after_pat = true
      continue
    }
    if c.named {
      if !after_pat {
        pat_nodes.push(child)
      } else {
        body_nodes.push(child)
      }
    }
  }
  self.push_scope(Branch)
  for pat in pat_nodes {
    let names : Array[String] = []
    self.extract_pattern_names(pat, names)
    for name in names {
      self.bind_current(name, Dynamic)
    }
  }
  let inner_mutated = self.find_mutated_vars(idx)
  work.push(PopScope)
  for i = body_nodes.length() - 1; i >= 0; i = i - 1 {
    work.push(VisitNode(body_nodes[i], inner_mutated, true))
  }
  true
}

///|
/// Handle uninitialized or destructuring declarations (`let r;`, `var r int`,
/// `let (a, b) = ...`) and JS `var` function-scoped declarations.
fn SemAnalyzer::handle_uninitialized_declaration(
  self : SemAnalyzer,
  idx : Int32,
  mutated : Map[String, Unit],
  work : Array[VisitTask],
) -> Bool {
  let node = self.nodes[idx]
  match node.kind {
    "variable_declaration" if self.language.name
      is ("javascript" | "typescript") => {
      // Queue children in reverse so they execute left-to-right.
      for i = node.children.length() - 1; i >= 0; i = i - 1 {
        let child = node.children[i]
        if self.ident_name(child) is Some(name) {
          work.push(BindDynamic(name, true))
        } else if self.extract_binding_pair(child)
          is Some((lhs, rhs, is_mut, _)) {
          work.push(FinishJsVarBinding(lhs, rhs, is_mut, mutated))
          work.push(VisitNode(rhs, mutated, true))
        } else if self.nodes[child].kind == "variable_declarator" {
          let names : Array[String] = []
          let rhs_list : Array[Int32] = []
          let mut saw_eq = false
          for sub in self.nodes[child].children {
            let sc = self.nodes[sub]
            if !sc.named && sc.text == Some("=") {
              saw_eq = true
              continue
            }
            if sc.named {
              if !saw_eq {
                self.extract_pattern_names(sub, names)
              } else {
                rhs_list.push(sub)
              }
            }
          }
          for name in names {
            work.push(BindDynamic(name, true))
          }
          for j = rhs_list.length() - 1; j >= 0; j = j - 1 {
            work.push(VisitNode(rhs_list[j], mutated, true))
          }
        } else {
          work.push(VisitNode(child, mutated, true))
        }
      }
      true
    }
    "lexical_declaration" | "local_variable_declaration" => {
      for i = node.children.length() - 1; i >= 0; i = i - 1 {
        let child = node.children[i]
        if self.ident_name(child) is Some(name) {
          work.push(BindDynamic(name, false))
        } else {
          work.push(VisitNode(child, mutated, true))
        }
      }
      true
    }
    "variable_declarator"
    | "init_declarator"
    | "let_declaration"
    | "var_spec"
    | "const_spec"
    | "short_var_declaration"
    | "local_declaration" => {
      let names : Array[String] = []
      let rhs_list : Array[Int32] = []
      let mut saw_eq = false
      for child in node.children {
        let c = self.nodes[child]
        if !c.named && c.text is Some("=" | ":=") {
          saw_eq = true
          continue
        }
        if c.named {
          if !saw_eq {
            self.extract_pattern_names(child, names)
          } else {
            rhs_list.push(child)
          }
        }
      }
      if names.is_empty() {
        return false
      }
      for name in names {
        work.push(BindDynamic(name, false))
      }
      for i = rhs_list.length() - 1; i >= 0; i = i - 1 {
        work.push(VisitNode(rhs_list[i], mutated, true))
      }
      true
    }
    "augmented_assignment"
    | "augmented_assignment_expression"
    | "compound_assignment_expr"
    | "update_expression"
    | "inc_statement"
    | "dec_statement" => {
      let named = node.children.filter(c => self.nodes[c].named)
      for i = named.length() - 1; i >= 1; i = i - 1 {
        work.push(VisitNode(named[i], mutated, true))
      }
      if named.get(0) is Some(lhs) {
        if self.ident_name(lhs) is Some(name) {
          work.push(BindDynamic(name, true))
        }
        self.push_assignment_target(lhs, mutated, work)
      }
      true
    }
    _ => false
  }
}

///|
fn SemAnalyzer::visit_step(
  self : SemAnalyzer,
  idx : Int32,
  mutated : Map[String, Unit],
  in_rvalue : Bool,
  work : Array[VisitTask],
) -> Unit {
  let node = self.nodes[idx]
  if node.error {
    return
  }
  if self.handle_import(idx, mutated, work) {
    return
  }
  if self.handle_ocaml_let_function(idx, mutated, work) {
    return
  }
  if self.handle_ocaml_match_case(idx, work) {
    return
  }
  // Python `with expr as target:` / `as_pattern` / `except_clause`.
  if self.language.name == "python" {
    if node.kind == "as_pattern" {
      let before_as : Array[Int32] = []
      let target_names : Array[String] = []
      let mut after_as = false
      for child in node.children {
        let c = self.nodes[child]
        if !c.named && c.text == Some("as") {
          after_as = true
          continue
        }
        if c.named {
          if !after_as {
            before_as.push(child)
          } else {
            self.extract_pattern_names(child, target_names)
          }
        }
      }
      for name in target_names {
        work.push(BindDynamic(name, true))
      }
      for i = before_as.length() - 1; i >= 0; i = i - 1 {
        work.push(VisitNode(before_as[i], mutated, true))
      }
      return
    }
    if node.kind == "as_pattern_target" ||
      node.outer_kind == "as_pattern_target" {
      let names : Array[String] = []
      self.extract_pattern_names(idx, names)
      for name in names {
        self.record_reassignment(name, Dynamic, false)
      }
      return
    }
    if node.kind == "except_clause" {
      let mut after_as = false
      let mut saw_colon = false
      let exc_exprs : Array[Int32] = []
      let target_names : Array[String] = []
      let body_nodes : Array[Int32] = []
      for child in node.children {
        let c = self.nodes[child]
        if !c.named && c.text == Some("as") {
          after_as = true
          continue
        }
        if !c.named && c.text == Some(":") {
          saw_colon = true
          continue
        }
        if !c.named {
          continue
        }
        if saw_colon || c.kind == "block" {
          body_nodes.push(child)
        } else if !after_as {
          exc_exprs.push(child)
        } else {
          self.extract_pattern_names(child, target_names)
        }
      }
      work.push(PopScope)
      for i = body_nodes.length() - 1; i >= 0; i = i - 1 {
        work.push(VisitNode(body_nodes[i], mutated, true))
      }
      for name in target_names {
        work.push(BindDynamic(name, true))
      }
      work.push(PushScope(Branch))
      for i = exc_exprs.length() - 1; i >= 0; i = i - 1 {
        work.push(VisitNode(exc_exprs[i], mutated, true))
      }
      return
    }
  }
  // Python comprehensions have their own local scope for `for_in_clause` targets.
  if self.language.name == "python" && is_python_comprehension_kind(node.kind) {
    let target_names : Array[String] = []
    let iterables : Array[Int32] = []
    let other_children : Array[Int32] = []
    for child in node.children {
      let c = self.nodes[child]
      if c.kind == "for_in_clause" {
        let mut after_in = false
        for sub in c.children {
          let sc = self.nodes[sub]
          if !sc.named && sc.text == Some("in") {
            after_in = true
            continue
          }
          if sc.named {
            if !after_in {
              self.extract_pattern_names(sub, target_names)
            } else {
              iterables.push(sub)
            }
          }
        }
      } else if c.named {
        other_children.push(child)
      }
    }
    work.push(PopScope)
    for i = other_children.length() - 1; i >= 0; i = i - 1 {
      work.push(VisitNode(other_children[i], mutated, true))
    }
    for i = iterables.length() - 1; i >= 1; i = i - 1 {
      work.push(VisitNode(iterables[i], mutated, true))
    }
    for name in target_names {
      work.push(BindDynamic(name, false))
    }
    work.push(PushScope(Branch))
    if iterables.get(0) is Some(first_iter) {
      work.push(VisitNode(first_iter, mutated, true))
    }
    return
  }
  // Python `for target in iterable:` binds `target` in the enclosing scope.
  if self.language.name == "python" && node.kind == "for_statement" {
    let targets : Array[Int32] = []
    let mut iterable : Int32? = None
    let body_children : Array[Int32] = []
    let mut after_in = false
    for child in node.children {
      let c = self.nodes[child]
      if !c.named && c.text == Some("in") {
        after_in = true
        continue
      }
      if !c.named {
        continue
      }
      if !after_in {
        targets.push(child)
      } else if iterable is None {
        iterable = Some(child)
      } else {
        body_children.push(child)
      }
    }
    work.push(PopScope)
    for i = body_children.length() - 1; i >= 0; i = i - 1 {
      work.push(VisitNode(body_children[i], mutated, true))
    }
    work.push(PushScope(Branch))
    for i = targets.length() - 1; i >= 0; i = i - 1 {
      let t = targets[i]
      let names : Array[String] = []
      self.extract_pattern_names(t, names)
      for name in names {
        work.push(BindDynamic(name, true))
      }
      self.push_assignment_target(t, mutated, work)
    }
    if iterable is Some(iter_node) {
      work.push(VisitNode(iter_node, mutated, true))
    }
    return
  }
  // JS/TS `for (let/const/var? target in/of iterable) body`.
  if self.language.name is ("javascript" | "typescript") &&
    node.kind == "for_in_statement" {
    let is_block_local = node.children
      .iter()
      .any(c => {
        !self.nodes[c].named && self.nodes[c].text is Some("let" | "const")
      })
    let targets : Array[Int32] = []
    let mut iterable : Int32? = None
    let body_children : Array[Int32] = []
    let mut after_in_of = false
    for child in node.children {
      let c = self.nodes[child]
      if !c.named && c.text is Some("in" | "of") {
        after_in_of = true
        continue
      }
      if !c.named {
        continue
      }
      if !after_in_of {
        targets.push(child)
      } else if iterable is None {
        iterable = Some(child)
      } else {
        body_children.push(child)
      }
    }
    let inner_mutated = self.find_mutated_vars(idx)
    work.push(PopScope)
    for i = body_children.length() - 1; i >= 0; i = i - 1 {
      work.push(VisitNode(body_children[i], inner_mutated, true))
    }
    for i = targets.length() - 1; i >= 0; i = i - 1 {
      let t = targets[i]
      let names : Array[String] = []
      self.extract_pattern_names(t, names)
      for name in names {
        work.push(BindDynamic(name, !is_block_local))
      }
      self.push_assignment_target(t, mutated, work)
    }
    work.push(PushScope(Branch))
    if iterable is Some(iter_node) {
      work.push(VisitNode(iter_node, mutated, true))
    }
    return
  }
  // Go `for` with `range_clause`.
  if self.language.name == "go" && node.kind == "for_statement" {
    let mut range_idx : Int32? = None
    for child in node.children {
      if self.nodes[child].kind == "range_clause" {
        range_idx = Some(child)
        break
      }
    }
    if range_idx is Some(r_idx) {
      let r_node = self.nodes[r_idx]
      let is_short_decl = r_node.children
        .iter()
        .any(c => !self.nodes[c].named && self.nodes[c].text == Some(":="))
      let targets : Array[Int32] = []
      let rhs_nodes : Array[Int32] = []
      let mut after_range = false
      for sub in r_node.children {
        let sc = self.nodes[sub]
        if !sc.named && sc.text == Some("range") {
          after_range = true
          continue
        }
        if sc.named {
          if !after_range {
            targets.push(sub)
          } else {
            rhs_nodes.push(sub)
          }
        }
      }
      let inner_mutated = self.find_mutated_vars(idx)
      work.push(PopScope)
      for i = node.children.length() - 1; i >= 0; i = i - 1 {
        let child = node.children[i]
        if child != r_idx && self.nodes[child].named {
          work.push(VisitNode(child, inner_mutated, true))
        }
      }
      for i = targets.length() - 1; i >= 0; i = i - 1 {
        let t = targets[i]
        let names : Array[String] = []
        self.extract_pattern_names(t, names)
        for name in names {
          work.push(BindDynamic(name, !is_short_decl))
        }
        self.push_assignment_target(t, mutated, work)
      }
      work.push(PushScope(Branch))
      for i = rhs_nodes.length() - 1; i >= 0; i = i - 1 {
        work.push(VisitNode(rhs_nodes[i], mutated, true))
      }
      return
    }
  }
  // Declarations and simple assignments.
  if self.extract_binding_pair(idx) is Some((lhs, rhs, is_mut, is_decl)) {
    let after_rhs_nodes : Array[Int32] = []
    let mut after_rhs = false
    for child in node.children {
      if child == rhs {
        after_rhs = true
        continue
      }
      if after_rhs {
        after_rhs_nodes.push(child)
      }
    }
    for i = after_rhs_nodes.length() - 1; i >= 0; i = i - 1 {
      work.push(VisitNode(after_rhs_nodes[i], mutated, true))
    }
    work.push(FinishBinding(lhs, rhs, is_mut, is_decl, mutated))
    work.push(VisitNode(rhs, mutated, true))
    self.push_assignment_target(lhs, mutated, work)
    return
  }
  if self.handle_uninitialized_declaration(idx, mutated, work) {
    return
  }
  // Record identifier references in expression/rvalue positions, excluding
  // normalized field/property/accessor/label nodes.
  if in_rvalue && self.ident_name(idx) is Some(name) {
    if node.outer_kind
      is ("accessor"
      | "field_identifier"
      | "field_name"
      | "property_identifier"
      | "label"
      | "field_path"
      | "method_name"
      | "type_identifier") {
      return
    }
    match self.lookup(name) {
      Some(Const(val_idx)) => self.constants[idx] = val_idx
      Some(Alias(segs)) => self.alias_refs[idx] = segs
      Some(Dynamic) => ()
      None =>
        match self.current_open_env() {
          Empty => ()
          env => self.open_refs[idx] = env
        }
    }
    return
  }
  // Qualified accesses & member/field accesses.
  if is_qualified_kind(node.kind) || is_member_access_kind(node.kind) {
    if node.kind == "field_expression" &&
      node.children
      .iter()
      .any(c => !self.nodes[c].named && self.nodes[c].text == Some("=")) {
      let mut saw_eq = false
      let pairs : Array[(Int32, Bool)] = []
      for child in node.children {
        let c = self.nodes[child]
        if !c.named && c.text == Some("=") {
          saw_eq = true
          continue
        }
        if c.named {
          pairs.push((child, saw_eq))
        }
      }
      for i = pairs.length() - 1; i >= 0; i = i - 1 {
        work.push(VisitNode(pairs[i].0, mutated, pairs[i].1))
      }
      return
    }
    let named = node.children.filter(c => self.nodes[c].named)
    for i = named.length() - 1; i >= 0; i = i - 1 {
      work.push(VisitNode(named[i], mutated, i == 0))
    }
    return
  }
  // Method invocations & dot-apply calls.
  if node.kind
    is ("method_invocation"
    | "dot_apply_expression"
    | "dot_dot_apply_expression"
    | "member_call_expression"
    | "scoped_call_expression") {
    if node.kind == "method_invocation" && self.language.name == "ocaml" {
      let named = node.children.filter(c => self.nodes[c].named)
      for i = named.length() - 1; i >= 0; i = i - 1 {
        work.push(VisitNode(named[i], mutated, i == 0))
      }
      return
    }
    let has_dot = node.children
      .iter()
      .any(c => {
        !self.nodes[c].named &&
        self.nodes[c].text is Some("." | ".." | "->" | "::")
      })
    let mut seen_sep = false
    let mut skipped_method_name = false
    let to_visit : Array[Int32] = []
    for child in node.children {
      let c = self.nodes[child]
      if !c.named && c.text is Some("." | ".." | "->" | "::") {
        seen_sep = true
        continue
      }
      if !c.named {
        continue
      }
      if !skipped_method_name && (!has_dot || seen_sep) {
        if self.ident_name(child) is Some(_) ||
          c.kind is ("accessor" | "dot_dot_identifier" | "method_name") ||
          c.outer_kind == "accessor" {
          skipped_method_name = true
          continue
        }
      }
      to_visit.push(child)
    }
    for i = to_visit.length() - 1; i >= 0; i = i - 1 {
      work.push(VisitNode(to_visit[i], mutated, true))
    }
    return
  }
  // Keyword/labelled arguments, struct/record field initializers, Go keyed elements.
  if node.kind
    is ("keyword_argument"
    | "labeled_argument"
    | "pair"
    | "field_initializer"
    | "keyed_element"
    | "initializer_pair") {
    let mut saw_sep = false
    let pairs : Array[(Int32, Bool)] = []
    for child in node.children {
      let c = self.nodes[child]
      if !c.named && c.text is Some("=" | ":") {
        saw_sep = true
        continue
      }
      if c.named {
        pairs.push((child, saw_sep))
      }
    }
    for i = pairs.length() - 1; i >= 0; i = i - 1 {
      work.push(VisitNode(pairs[i].0, mutated, pairs[i].1))
    }
    return
  }
  // Function / lambda / closure / method definitions.
  if is_function_scope_kind(node.kind) {
    let mut skip_name_child : Int32? = None
    let mut self_name : String? = None
    if self.enclosing_function_decl_name(idx) is Some((child, name)) {
      skip_name_child = Some(child)
      self.bind_current(name, Dynamic)
    } else if node.kind
      is ("method_declaration"
      | "method_definition"
      | "function_expression"
      | "function_declaration"
      | "generator_function_declaration") {
      let mut last_ident : (Int32, String)? = None
      for child in node.children {
        if self.is_param_container(child) {
          break
        }
        if self.ident_name(child) is Some(name) {
          last_ident = Some((child, name))
        }
      }
      if last_ident is Some((child, name)) {
        skip_name_child = Some(child)
        if node.kind
          is ("function_expression"
          | "function_declaration"
          | "generator_function_declaration") {
          self_name = Some(name)
        }
      }
    }
    let param_items : Array[Int32] = []
    let param_children : Map[Int32, Unit] = Map([])
    let mut saw_arrow = false
    for child in node.children {
      let c = self.nodes[child]
      if !c.named && c.text is Some("=>" | "->") {
        saw_arrow = true
        continue
      }
      if skip_name_child == Some(child) {
        continue
      }
      if self.is_param_container(child) ||
        c.kind
        is ("parameter"
        | "required_parameter"
        | "optional_parameter"
        | "typed_parameter"
        | "default_parameter"
        | "typed_default_parameter") {
        param_children[child] = ()
        if self.is_param_container(child) &&
          c.kind
          is ("parameters"
          | "formal_parameters"
          | "parameter_list"
          | "method_parameters"
          | "block_parameters"
          | "closure_parameters"
          | "lambda_parameters") {
          for p in c.children {
            if self.nodes[p].named {
              param_items.push(p)
            }
          }
        } else {
          param_items.push(child)
        }
      } else if !saw_arrow &&
        node.kind is ("arrow_function" | "fun_expression") &&
        self.ident_name(child) is Some(_) {
        param_children[child] = ()
        param_items.push(child)
      }
    }
    let inner_mutated = self.find_mutated_vars(idx)
    work.push(PopScope)
    for i = node.children.length() - 1; i >= 0; i = i - 1 {
      let child = node.children[i]
      if skip_name_child == Some(child) || param_children.contains(child) {
        continue
      }
      work.push(VisitNode(child, inner_mutated, true))
    }
    if self.language.name is ("javascript" | "typescript") {
      for i = param_items.length() - 1; i >= 0; i = i - 1 {
        let p_names : Array[String] = []
        let p_exprs : Array[Int32] = []
        self.collect_param_bindings_and_exprs(param_items[i], p_names, p_exprs)
        for name in p_names {
          work.push(BindDynamic(name, false))
        }
        for j = p_exprs.length() - 1; j >= 0; j = j - 1 {
          work.push(VisitNode(p_exprs[j], inner_mutated, true))
        }
      }
      if self_name is Some(name) {
        work.push(BindDynamic(name, false))
      }
      work.push(PushScope(Function))
    } else {
      let param_names : Array[String] = []
      let param_exprs : Array[Int32] = []
      for p in param_items {
        self.collect_param_bindings_and_exprs(p, param_names, param_exprs)
      }
      for name in param_names {
        work.push(BindDynamic(name, false))
      }
      if self_name is Some(name) {
        work.push(BindDynamic(name, false))
      }
      work.push(PushScope(Function))
      for i = param_exprs.length() - 1; i >= 0; i = i - 1 {
        work.push(VisitNode(param_exprs[i], mutated, true))
      }
    }
    return
  }
  // Class / impl / module structure definitions.
  if is_class_scope_kind(node.kind) {
    let mut class_name_child : Int32? = None
    let mut class_self_name : String? = None
    if node.kind is ("class_definition" | "class_declaration") {
      let declares_enclosing = if self.language.name
        is ("javascript" | "typescript") {
        self.is_js_statement_decl(idx)
      } else {
        true
      }
      for child in node.children {
        if self.ident_name(child) is Some(name) {
          class_name_child = Some(child)
          if declares_enclosing {
            self.bind_current(name, Dynamic)
          } else {
            class_self_name = Some(name)
          }
          break
        }
      }
    }
    self.push_scope(Class)
    if class_self_name is Some(name) {
      self.bind_current(name, Dynamic)
    }
    let inner_mutated = self.find_mutated_vars(idx)
    work.push(PopScope)
    for i = node.children.length() - 1; i >= 0; i = i - 1 {
      let child = node.children[i]
      if class_name_child == Some(child) {
        continue
      }
      work.push(VisitNode(child, inner_mutated, true))
    }
    return
  }
  // Mutually exclusive `if` / `elif` / `else` branches.
  if node.kind is ("if_statement" | "if_expression") {
    let named = node.children.filter(c => self.nodes[c].named)
    let is_go = self.language.name == "go"
    if is_go {
      self.push_scope(Branch)
      work.push(PopScope)
    }
    let cond_end = if is_go {
      let mut idx_b = named.length()
      for i, c in named {
        if self.nodes[c].kind == "block" {
          idx_b = i
          break
        }
      }
      idx_b
    } else if named.length() >= 1 {
      1
    } else {
      0
    }
    let inner_mutated = if self.language.name == "python" {
      mutated
    } else {
      self.find_mutated_vars(idx)
    }
    let merged_reassigned : Map[String, Unit] = Map([])
    work.push(ApplyMerged(merged_reassigned))
    for i = named.length() - 1; i >= cond_end; i = i - 1 {
      work.push(PopBranchInto(merged_reassigned))
      work.push(VisitNode(named[i], inner_mutated, true))
      work.push(PushScope(Branch))
    }
    for i = cond_end - 1; i >= 0; i = i - 1 {
      work.push(VisitNode(named[i], inner_mutated, true))
    }
    return
  }
  // Conditional / loop / try / match branches.
  if is_branch_scope_kind(node.kind) {
    self.push_scope(Branch)
    let skip_children : Map[Int32, Unit] = Map([])
    for child in node.children {
      let c = self.nodes[child]
      if c.kind is ("catch_formal_parameter" | "exception_pattern" | "pattern") {
        skip_children[child] = ()
        let names : Array[String] = []
        self.extract_pattern_names(child, names)
        for name in names {
          self.bind_current(name, Dynamic)
        }
      } else if node.kind
        is ("for_expression" | "enhanced_for_statement" | "catch_clause") &&
        self.ident_name(child) is Some(name) {
        skip_children[child] = ()
        self.bind_current(name, Dynamic)
      }
    }
    let inner_mutated = if self.language.name == "python" {
      mutated
    } else {
      self.find_mutated_vars(idx)
    }
    work.push(PopScope)
    for i = node.children.length() - 1; i >= 0; i = i - 1 {
      let child = node.children[i]
      if skip_children.contains(child) {
        continue
      }
      work.push(VisitNode(child, inner_mutated, true))
    }
    return
  }
  // Plain lexical blocks (`{ ... }`, `let ... in ...`).
  if is_block_scope_kind(node.kind) {
    if self.language.name == "python" {
      for i = node.children.length() - 1; i >= 0; i = i - 1 {
        work.push(VisitNode(node.children[i], mutated, true))
      }
      return
    }
    self.push_scope(Normal)
    let inner_mutated = self.find_mutated_vars(idx)
    work.push(PopScope)
    for i = node.children.length() - 1; i >= 0; i = i - 1 {
      work.push(VisitNode(node.children[i], inner_mutated, true))
    }
    return
  }
  // Default: traverse all children iteratively.
  for i = node.children.length() - 1; i >= 0; i = i - 1 {
    work.push(VisitNode(node.children[i], mutated, in_rvalue))
  }
}

///|
fn SemAnalyzer::run(
  self : SemAnalyzer,
  root_mutated : Map[String, Unit],
) -> Unit {
  let work : Array[VisitTask] = [VisitNode(0, root_mutated, true)]
  while work.pop() is Some(task) {
    match task {
      VisitNode(idx, mutated, in_rvalue) =>
        self.visit_step(idx, mutated, in_rvalue, work)
      PushScope(kind) => self.push_scope(kind)
      PopScope => self.pop_scope()
      PopBranchInto(merged) => {
        let reassigned = self.pop_scope_reassigned()
        for name, _ in reassigned {
          merged[name] = ()
        }
      }
      ApplyMerged(merged) =>
        for name, _ in merged {
          self.invalidate_enclosing(name)
        }
      BindDynamic(name, is_reassignment) =>
        if is_reassignment {
          self.record_reassignment(name, Dynamic, false)
        } else {
          self.bind_current(name, Dynamic)
        }
      FinishBinding(lhs, rhs, is_mut, is_decl, mutated) => {
        if !is_mut && self.try_js_require(lhs, rhs, is_decl, mutated) {
          continue
        }
        if self.ident_name(lhs) is Some(name) {
          let val : SemBinding = if is_mut || mutated.contains(name) {
            Dynamic
          } else if self.resolve_const_rhs(rhs) is Some(val_idx) {
            Const(val_idx)
          } else {
            Dynamic
          }
          self.record_reassignment(name, val, is_decl)
        } else {
          let names : Array[String] = []
          self.extract_pattern_names(lhs, names)
          for name in names {
            self.record_reassignment(name, Dynamic, is_decl)
          }
        }
      }
      FinishJsVarBinding(lhs, rhs, is_mut, mutated) => {
        if !is_mut && self.try_js_require(lhs, rhs, false, mutated) {
          continue
        }
        if self.ident_name(lhs) is Some(name) {
          let val : SemBinding = if is_mut || mutated.contains(name) {
            Dynamic
          } else if self.resolve_const_rhs(rhs) is Some(val_idx) {
            Const(val_idx)
          } else {
            Dynamic
          }
          self.record_reassignment(name, val, false)
        } else {
          let names : Array[String] = []
          self.extract_pattern_names(lhs, names)
          for name in names {
            self.record_reassignment(name, Dynamic, false)
          }
        }
      }
    }
  }
}

///|
/// Run intraprocedural import/alias resolution and scoped constant propagation
/// on a normalized tree.
fn analyze_semantics(
  language : Language,
  source : Source,
  nodes : Array[SyntaxNode],
  texts : Map[String, Unit],
) -> (Map[Int32, Int32], Map[Int32, Array[String]], Map[Int32, OpenEnv]) {
  if nodes.is_empty() ||
    !(language.name
    is ("python"
    | "javascript"
    | "typescript"
    | "go"
    | "rust"
    | "java"
    | "ocaml"
    | "c"
    | "cpp"
    | "csharp"
    | "moonbit"
    | "ruby"
    | "php"
    | "scala"
    | "zig"
    | "lua"
    | "julia")) {
    return (Map([]), Map([]), Map([]))
  }
  let parent_of = Array::make(nodes.length(), -1)
  for i, node in nodes {
    for child in node.children {
      parent_of[child] = i
    }
  }
  let analyzer : SemAnalyzer = {
    language,
    source,
    nodes,
    parent_of,
    texts,
    constants: Map([]),
    alias_refs: Map([]),
    open_refs: Map([]),
    scopes: [SemScope::new(Normal, Empty)],
  }
  let mutated = analyzer.find_mutated_vars(0)
  analyzer.run(mutated)
  (analyzer.constants, analyzer.alias_refs, analyzer.open_refs)
}
