///|
/// The external scanner factory for this grammar module.
pub fn scanner_for(name : String) -> @runtime.ExternalScannerFactory? {
  match name {
    "c_sharp" => Some(c_sharp_scanner)
    _ => None
  }
}
