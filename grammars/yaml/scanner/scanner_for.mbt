///|
/// The external scanner factory for this grammar module.
pub fn scanner_for(name : String) -> @runtime.ExternalScannerFactory? {
  match name {
    "yaml" => Some(yaml_scanner)
    _ => None
  }
}
