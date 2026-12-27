///|
/// The external scanner factory for this grammar module.
pub fn scanner_for(name : String) -> @runtime.ExternalScannerFactory? {
  match name {
    "lua" => Some(lua_scanner)
    _ => None
  }
}
