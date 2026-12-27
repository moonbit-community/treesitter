///|
/// The external scanner factory for this grammar module.
pub fn scanner_for(name : String) -> @runtime.ExternalScannerFactory? {
  match name {
    "markdown" => Some(markdown_scanner)
    "markdown_inline" => Some(markdown_inline_scanner)
    _ => None
  }
}
