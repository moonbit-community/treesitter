// Language registry for all built-in `treesitter-lint` adapters.

///|
/// All 28 languages supported by `treesitter-lint`.
pub fn languages() -> Array[@lint.Language] {
  [
    @ocaml.ocaml, @moonbit.moonbit, @javascript.javascript, @typescript.typescript,
    @python.python, @go.go, @rust.rust, @java.java, @c.c, @cpp.cpp, @csharp.csharp,
    @ruby.ruby, @php.php, @scala.scala, @haskell.haskell, @julia.julia, @lua.lua,
    @zig.zig, @bash.bash, @verilog.verilog, @html.html, @css.css, @lint_json.json,
    @yaml.yaml, @toml.toml, @make.make, @markdown.markdown, @embedded_template.embedded_template,
  ]
}
