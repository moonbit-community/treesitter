///|
/// The external scanner factory for this grammar module.
pub fn scanner_for(name : String) -> @runtime.ExternalScannerFactory? {
  match name {
    "php" => Some(php_scanner)
    "php_only" => Some(php_only_scanner)
    _ => None
  }
}
