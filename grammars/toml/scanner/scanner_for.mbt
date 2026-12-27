///|
/// The external scanner factory for this grammar module.
pub fn scanner_for(name : String) -> @runtime.ExternalScannerFactory? {
  match name {
    "toml" => Some(toml_scanner)
    _ => None
  }
}
