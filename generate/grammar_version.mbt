// Port of the deserialization in `read_grammar_version` of tree-sitter
// crates/generate/src/generate.rs: its private `TreeSitterJson` and
// `Metadata` structs, as serde_derive deserializes them. The file system walk
// lives with the loader.

///|
/// `serde_json::from_str::<TreeSitterJson>(contents)?.metadata.version`: the
/// unparsed `metadata.version` of a `tree-sitter.json`. Upstream reports an
/// error as ``Failed to parse `{path}` -- {error}``.
pub fn tree_sitter_json_version(
  contents : String,
) -> String raise @serde_json.JsonError {
  @serde_json.from_str(contents, de => {
    deserialize_single_field_struct(de, "struct TreeSitterJson", "metadata", de => {
      deserialize_single_field_struct(de, "struct Metadata", "version", de => {
        de.deserialize_string()
      })
    })
  })
}

///|
fn[T] deserialize_single_field_struct(
  de : @serde_json.Deserializer,
  struct_name : String,
  field_name : String,
  deserialize_field : (@serde_json.Deserializer) -> T raise @serde_json.JsonError,
) -> T raise @serde_json.JsonError {
  de.deserialize_struct(
    @serde_json.Visitor::new(
      struct_name,
      visit_seq=seq => {
        match seq.next_element(deserialize_field) {
          Some(value) => value
          None =>
            raise @serde_json.invalid_length(0, "\{struct_name} with 1 element")
        }
      },
      visit_map=map => {
        let mut value = None
        while map.next_key(key => key == field_name) is Some(matched) {
          if matched {
            if value is Some(_) {
              raise @serde_json.duplicate_field(field_name)
            }
            value = Some(map.next_value(deserialize_field))
          } else {
            map.next_value(de => de.deserialize_ignored_any())
          }
        }
        match value {
          Some(value) => value
          None => raise @serde_json.missing_field(field_name)
        }
      },
    ),
  )
}
