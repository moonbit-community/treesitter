// Port of tree-sitter crates/cli/src/tags.rs.

///|
pub struct TagsOptions {
  scope : String?
  quiet : Bool
  print_time : Bool
}

///|
/// Rust's `{:<width}`: left-align to `width` characters.
fn left(s : String, width : Int32) -> String {
  pad_right(s, width)
}

///|
pub async fn generate_tags(
  path : String,
  name : String,
  config : @tags.TagsConfiguration,
  indent : Bool,
  opts : TagsOptions,
) -> Unit {
  let context = @tags.TagsContext::new()
  let stdout = @support.stdout_lock()
  let indent_str = if indent {
    if !opts.quiet {
      stdout.write_string("\{name}\n")
    }
    "\t"
  } else {
    ""
  }
  let source = @support.read_file(path)
  let start = @support.now_ns()
  let (tags, _) = context.generate_tags(config, source)
  let text = (range : (Int32, Int32)) => {
    @support.utf8_strict(source[range.0:range.1]).unwrap_or("")
  }
  for tag in tags.iter() {
    let tag = tag.unwrap_or_error()
    if !opts.quiet {
      stdout.write_string(
        "\{indent_str}\{left(text(tag.name_range), 10)}\t | \{left(config.syntax_type_name(tag.syntax_type_id), 8)}\t\{if tag.is_definition { "def" } else { "ref" }} \{tag.span.0} - \{tag.span.1} `\{text(tag.line_range)}`",
      )
      if tag.docs is Some(docs) {
        let docs_utf8 = @support.utf8(docs)
        if docs_utf8.length() > 120 {
          let prefix = @support.utf8_strict(docs_utf8[:120]).unwrap_or("")
          stdout.write_string("\t\{@loader.rust_debug_str(prefix)}...")
        } else {
          stdout.write_string("\t\{@loader.rust_debug_str(docs)}")
        }
      }
      stdout.write_string("\n")
    }
  }
  if opts.print_time {
    stdout.write_string(
      "\{indent_str}time: \{(@support.now_ns() - start) / 1000000L}ms\n",
    )
  }
}
