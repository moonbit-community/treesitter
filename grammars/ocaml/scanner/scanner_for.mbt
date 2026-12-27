///|
/// The external scanner factory for this grammar module.
pub fn scanner_for(name : String) -> @runtime.ExternalScannerFactory? {
  match name {
    "ocaml" => Some(ocaml_scanner)
    "ocaml_interface" => Some(ocaml_interface_scanner)
    "ocaml_type" => Some(ocaml_type_scanner)
    _ => None
  }
}
