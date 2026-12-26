///|
/// Verilog and SystemVerilog, as seen by the linter.
pub let verilog : @lint.Language = {
  name: "verilog",
  aliases: ["systemverilog", "sv"],
  grammars: [
    ("v", @tree_sitter_verilog.language),
    ("sv", @tree_sitter_verilog.language),
    ("vh", @tree_sitter_verilog.language),
    ("svh", @tree_sitter_verilog.language),
  ],
  pattern_grammar: @tree_sitter_verilog.language,
  wrappers: [
    "source_file", "package_or_generate_item_declaration", "module_or_generate_item",
    "interface_or_generate_item", "non_port_program_item", "class_item", "statement_or_null",
    "statement", "statement_item", "function_statement_or_null", "function_statement",
    "action_block", "expression", "constant_expression", "primary", "constant_primary",
    "primary_literal", "cond_predicate", "case_expression", "case_item_expression",
    "variable_lvalue", "net_lvalue", "nonrange_variable_lvalue", "mintypmax_expression",
    "constant_mintypmax_expression", "subroutine_call", "function_subroutine_call",
    "integral_number", "real_number", "decimal_number", "port_identifier", "parameter_identifier",
    "instance_identifier", "function_identifier", "task_identifier", "class_identifier",
    "member_identifier", "method_identifier", "package_identifier", "interface_identifier",
    "genvar_identifier", "tf_identifier",
  ],
  parentheses: ["primary", "constant_primary"],
  separators: [",", ";", "endfunction", "endmodule"],
  token_prefixes: Map([]),
  atoms: [
    "binary_number", "fixed_point_number", "hex_number", "octal_number", "time_literal",
    "unbased_unsized_literal", "unsigned_number",
  ],
  renamed_kinds: { "double_quoted_string": "string_literal" },
  kind_classes: { "escaped_identifier": "simple_identifier" },
  string_content,
  canonical_text,
  optional_children: {
    "conditional_statement": ["unique_priority", "else"],
    "case_statement": ["unique_priority"],
    "module_header": ["attribute_instance", "lifetime"],
    "function_declaration": ["lifetime"],
    "task_declaration": ["lifetime"],
    "class_declaration": ["lifetime", "parameter_port_list"],
    "blocking_assignment": ["delay_or_event_control"],
    "nonblocking_assignment": ["delay_or_event_control"],
    "continuous_assign": ["drive_strength", "delay3", "delay_control"],
  },
  optional_fields: Map([]),
  nonempty_ellipsis: [],
  unordered_children: { "case_statement": "case_item" },
  sequences: [
    "source_file", "module_declaration", "seq_block", "par_block", "generate_block",
    "generate_region",
  ],
  calls: {
    calls: Map([]),
    labeled_arguments: [],
    label: "",
    optional_marker: "",
    constructors: [],
    tuple: "",
  },
  type_constraints: [],
  soft_keywords: [],
  literal_at,
  ellipsis_items,
  capitalized_after: [],
  dotted_modules: false,
  foreign_kinds: [],
  fixed_names: [],
  contexts: [
    // Continuous assignments: `assign $LHS = $RHS;`.
    {
      before: "assign",
      after: "",
      prefix: "module zz_;\n  generate\n",
      suffix: "\n  endgenerate\nendmodule",
      select: Body("module_declaration"),
    },
    // Procedural statements and statement sequences inside a block.
    {
      before: "",
      after: "",
      prefix: "function new;\n  begin\n",
      suffix: "\n  end\nendfunction",
      select: Body("class_constructor_declaration"),
    },
    // Module-level items: `always_ff ...`, `always_comb ...`, `initial ...`.
    {
      before: "",
      after: "",
      prefix: "module zz_;\n  generate\n",
      suffix: "\n  endgenerate\nendmodule",
      select: Body("module_declaration"),
    },
    // Expressions: `$X == $X`, `$random`, `a + b`, `foo(...)`.
    {
      before: "",
      after: "",
      prefix: "let zz_ = {",
      suffix: "};",
      select: Body("let_declaration"),
    },
    // Top-level modules, interfaces, packages, classes, functions, tasks, directives.
    { before: "", after: "", prefix: "", suffix: "", select: Whole, },
  ],
}

///|
/// The content of `"..."`.
fn string_content(kind : String, text : BytesView) -> (Int32, Int32)? {
  let length = text.length()
  match kind {
    "string_literal" if length >= 2 &&
      text[0] == b'"' &&
      text[length - 1] == b'"' => Some((1, length - 1))
    _ => None
  }
}

///|
fn canonical_text(kind : String, text : String) -> String {
  match kind {
    "unsigned_number" | "fixed_point_number" => @lint.canonical_number(text)
    _ => text
  }
}

///|
fn is_name_char(c : UInt16) -> Bool {
  c is ('a'..<='z' | 'A'..<='Z' | '0'..<='9' | '_' | 0x80..<=0xFFFF)
}

///|
/// Strings, comments, system task identifiers (`$display`), macro usages and
/// identifiers in pattern text.
fn literal_at(text : String, start : Int32) -> @lint.Literal? {
  fn line_end() -> Int32 {
    match text.clamped_view(start~).find("\n") {
      Some(length) => start + length
      None => text.length()
    }
  }

  match text.clamped_view(start~) {
    ['"', ..] => {
      let (end, closed) = string_end(text, start)
      Some(
        StringLiteral(
          end~,
          content_start=start + 1,
          content_end=if closed { end - 1 } else { end },
          simple=closed,
        ),
      )
    }
    ['/', '/', ..] => Some(Opaque(line_end()))
    ['/', '*', .. rest] =>
      Some(
        Opaque(
          match rest.find("*/") {
            Some(length) => start + length + 4
            None => text.length()
          },
        ),
      )
    // System task/function identifiers like `$display`, `$finish`, `$clog2`.
    // Uppercase `$X` and `$_` and `$...ARGS` stay metavariables.
    ['$', c, ..] if c is ('a'..<='z') => {
      let mut end = start + 2
      while end < text.length() && (is_name_char(text[end]) || text[end] == '$') {
        end += 1
      }
      Some(Opaque(end))
    }
    // Compiler directives and macro usages like `` `ifdef ``, `` `define ``.
    ['`', c, ..] if is_name_char(c.to_int().to_uint16()) => {
      let mut end = start + 2
      while end < text.length() && is_name_char(text[end]) {
        end += 1
      }
      Some(Opaque(end))
    }
    [c, ..] if is_name_char(c.to_int().to_uint16()) => {
      let mut end = start + 1
      while end < text.length() && is_name_char(text[end]) {
        end += 1
      }
      Some(Opaque(end))
    }
    _ => None
  }
}

///|
fn string_end(text : String, start : Int32) -> (Int32, Bool) {
  let mut i = start + 1
  while i < text.length() {
    match text[i] {
      '\\' => i += 2
      '"' => return (i + 1, true)
      _ => i += 1
    }
  }
  (text.length(), false)
}

///|
/// Turn standalone `...` in statement position (not inside `(...)`, `[...]`,
/// `{...}`) into a valid statement `zzlint_k_;`.
fn ellipsis_items(text : String) -> Array[@lint.EllipsisItem] {
  let result = []
  let mut paren_depth = 0
  let mut starts = true
  let mut i = 0
  while i < text.length() {
    if literal_at(text, i) is Some(Opaque(end) | StringLiteral(end~, ..)) &&
      end > i {
      let word = text.clamped_view(start=i, end~)
      if word.has_prefix("//") || word.has_prefix("/*") {
        i = end
        continue
      }
      starts = word is ("begin" | "fork" | "generate")
      i = end
      continue
    }
    match text[i] {
      '(' | '[' | '{' => {
        paren_depth += 1
        starts = false
      }
      ')' | ']' | '}' => {
        if paren_depth > 0 {
          paren_depth -= 1
        }
        starts = false
      }
      ';' | '\n' => starts = true
      ' ' | '\t' | '\r' => ()
      _ =>
        if text.clamped_view(start=i).has_prefix("...") {
          let after = text.clamped_view(start=i + 3).trim_start(chars=" \t\r")
          if paren_depth == 0 &&
            starts &&
            after is ([] | ['\n' | ';' | '/', ..] | ['e', 'n', 'd', ..]) {
            result.push(@lint.EllipsisItem::{
              offset: i,
              before: "",
              after: "++;",
            })
          }
          starts = false
          i += 3
          continue
        } else {
          starts = false
        }
    }
    i += 1
  }
  result
}
