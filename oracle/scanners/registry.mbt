// Combined scanner registry for the differential oracle, upstream fixture test
// suites, and grammar-module generator. Combines the 21 grammar-owned scanners
// from `grammars/*/scanner` with upstream's test-only grammar scanners.

///|
/// The external scanner for a grammar, by the grammar's `name`.
pub fn scanner_for(name : String) -> @runtime.ExternalScannerFactory? {
  match name {
    "bash" => @bash_scanner.scanner_for(name)
    "c_sharp" => @c_sharp_scanner.scanner_for(name)
    "cpp" => @cpp_scanner.scanner_for(name)
    "css" => @css_scanner.scanner_for(name)
    "haskell" => @haskell_scanner.scanner_for(name)
    "html" => @html_scanner.scanner_for(name)
    "javascript" => @javascript_scanner.scanner_for(name)
    "jsdoc" => @jsdoc_scanner.scanner_for(name)
    "julia" => @julia_scanner.scanner_for(name)
    "lua" => @lua_scanner.scanner_for(name)
    "markdown" | "markdown_inline" => @markdown_scanner.scanner_for(name)
    "moonbit" => @moonbit_scanner.scanner_for(name)
    "ocaml" | "ocaml_interface" | "ocaml_type" =>
      @ocaml_scanner.scanner_for(name)
    "php" | "php_only" => @php_scanner.scanner_for(name)
    "python" => @python_scanner.scanner_for(name)
    "ruby" => @ruby_scanner.scanner_for(name)
    "rust" => @rust_scanner.scanner_for(name)
    "scala" => @scala_scanner.scanner_for(name)
    "toml" => @toml_scanner.scanner_for(name)
    "typescript" | "tsx" => @typescript_scanner.scanner_for(name)
    "yaml" => @yaml_scanner.scanner_for(name)
    _ => test_grammar_scanner(name)
  }
}
