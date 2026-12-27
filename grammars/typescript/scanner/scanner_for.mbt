///|
/// The external scanner factory for this grammar module.
pub fn scanner_for(name : String) -> @runtime.ExternalScannerFactory? {
  match name {
    "typescript" => Some(typescript_scanner)
    "tsx" => Some(tsx_scanner)
    _ => None
  }
}
