///|
fn hex(n : Int32) -> String {
  n.to_string(radix=16)
}

///|
fn esc(s : String) -> String {
  s
  .replace_all(old="\\", new="\\\\")
  .replace_all(old="\n", new="\\n")
  .replace_all(old="\r", new="\\r")
}

///|
pub fn pattern_parse(
  pattern : String,
  case_insensitive : Bool,
) -> @hir.Hir raise {
  @generate.pattern_parse(pattern, case_insensitive)
}
