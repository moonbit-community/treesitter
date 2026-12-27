// Port of tree-sitter crates/cli/src/version.rs.

///|
#derive(Eq, Debug)
pub(all) enum BumpLevel {
  Patch
  Minor
  Major
}

///|
pub fn BumpLevel::default() -> BumpLevel {
  Patch
}

///|
pub struct Version {
  mut version : @loader.SemverVersion?
  current_dir : String
  bump : BumpLevel?
}

///|
/// `UpdateError`.
#derive(Debug)
pub(all) enum UpdateError {
  Io(String, String)
  Command(String, String)
}

///|
pub impl Show for UpdateError with fn output(self, logger) {
  match self {
    // "Failed to update {1}:\n{0}"
    Io(error, path) =>
      logger.write_string("Failed to update \{path}:\n\{error}")
    // "Failed to run `{0}`:\n{1}"
    Command(command, stderr) =>
      logger.write_string("Failed to run `\{command}`:\n\{stderr}")
  }
}

///|
/// `VersionError`. `Json` and `Io` carry the display text of the
/// `serde_json::Error` and `std::io::Error` they wrap (`#[error(transparent)]`).
#derive(Debug)
pub(all) suberror VersionError {
  Json(String)
  Io(String)
  Update(Array[UpdateError])
}

///|
pub impl Show for VersionError with fn output(self, logger) {
  match self {
    Json(message) | Io(message) => logger.write_string(message)
    // "Failed to update one or more files:\n\n{0}", where `UpdateErrors`
    // writes each error followed by a blank line.
    Update(errors) => {
      logger.write_string("Failed to update one or more files:\n\n")
      for error in errors {
        logger.write_string("\{error}\n\n")
      }
    }
  }
}

///|
pub fn Version::Version(
  version : @loader.SemverVersion?,
  current_dir : String,
  bump : BumpLevel?,
) -> Version {
  { version, current_dir, bump, }
}

///|
pub async fn Version::run(self : Version) -> Unit {
  let tree_sitter_json = @support.path_join(
    self.current_dir,
    "tree-sitter.json",
  )
  let text = read_to_string(tree_sitter_json) catch {
    IoError(e) => raise VersionError::Io(e)
  }
  let tree_sitter_json = @loader.TreeSitterJSON::parse(text) catch {
    JsonError(e) => raise VersionError::Json(e)
  }
  let current_version = tree_sitter_json.metadata.version
  let new_version = match (self.version, self.bump) {
    (None, None) => {
      @support.log_info("Current version: \{current_version}")
      return
    }
    (Some(v), None) => v
    (None, Some(Patch)) =>
      { ..current_version, patch: current_version.patch + 1, }
    (None, Some(Minor)) =>
      { ..current_version, minor: current_version.minor + 1, patch: 0, }
    (None, Some(Major)) =>
      {
        ..current_version,
        major: current_version.major + 1,
        minor: 0,
        patch: 0,
      }
    (Some(_), Some(_)) => abort("internal error: entered unreachable code")
  }
  self.version = Some(new_version)
  let ord = semver_cmp(new_version, current_version)
  if ord < 0 {
    @support.log_warn("New version is lower than current!")
    @support.log_warn("Reverting version \{current_version} to \{new_version}")
  } else if ord > 0 {
    @support.log_info("Bumping version \{current_version} to \{new_version}")
  } else {
    @support.log_info("Keeping version \{current_version}")
  }
  let is_multigrammar = tree_sitter_json.grammars.length() > 1
  let errors = []

  // Helper to push errors into the errors vector, returns true if an error
  // was pushed
  fn push_err(result : Result[Unit, UpdateError]) -> Bool {
    if result is Err(e) {
      errors.push(e)
      return true
    }
    false
  }
  ignore(push_err(self.update_treesitter_json()))

  // Only update Cargo.lock if Cargo.toml was updated
  // (`bool::then`: the lock file is regenerated only when pushing the
  // Cargo.toml result reported an error, exactly as upstream does.)
  if push_err(self.update_cargo_toml()) {
    ignore(push_err(self.update_cargo_lock()))
  }

  // Only update package-lock.json if package.json was updated
  if push_err(self.update_package_json()) {
    ignore(push_err(self.update_package_lock_json()))
  }
  ignore(push_err(self.update_makefile(is_multigrammar)))
  ignore(push_err(self.update_cmakelists_txt()))
  ignore(push_err(self.update_pyproject_toml()))
  ignore(push_err(self.update_zig_zon()))
  if !errors.is_empty() {
    raise VersionError::Update(errors)
  }
}

///|
/// `Ord for semver::Version`: major, minor, patch, then the pre-release
/// (a version without one is greater) and the build metadata.
fn semver_cmp(a : @loader.SemverVersion, b : @loader.SemverVersion) -> Int32 {
  let c = a.major.compare(b.major)
  if c != 0 {
    return c
  }
  let c = a.minor.compare(b.minor)
  if c != 0 {
    return c
  }
  let c = a.patch.compare(b.patch)
  if c != 0 {
    return c
  }
  let c = match (a.pre.is_empty(), b.pre.is_empty()) {
    (true, true) => 0
    (true, false) => 1
    (false, true) => -1
    (false, false) => identifiers_cmp(a.pre, b.pre, true)
  }
  if c != 0 {
    return c
  }
  identifiers_cmp(a.build, b.build, false)
}

///|
fn is_numeric_identifier(s : StringView) -> Bool {
  s =~ re"^[0-9]+$"
}

///|
/// `Ord for Prerelease` (`prerelease = true`) and `Ord for BuildMetadata`:
/// dot-separated identifiers compared pairwise; numeric identifiers compare
/// numerically and sort before alphanumeric ones; more identifiers win.
fn identifiers_cmp(a : String, b : String, prerelease : Bool) -> Int32 {
  if a.is_empty() || b.is_empty() {
    return a.length().compare(b.length())
  }
  let xs = a.split(".").to_array()
  let ys = b.split(".").to_array()
  for i in 0..<xs.length() {
    if i >= ys.length() {
      return 1
    }
    let x = xs[i]
    let y = ys[i]
    let c = match (is_numeric_identifier(x), is_numeric_identifier(y)) {
      (true, true) =>
        if prerelease {
          // Respect numeric ordering, for example 99 < 100.
          let c = x.length().compare(y.length())
          if c != 0 {
            c
          } else {
            x.lexical_compare(y)
          }
        } else {
          // 0 < 00 < 1 < 01 < 001 < 2 < 02 < 002 < 10
          let xt = x.trim_start(chars="0")
          let yt = y.trim_start(chars="0")
          let c = xt.length().compare(yt.length())
          let c = if c != 0 { c } else { xt.lexical_compare(yt) }
          if c != 0 {
            c
          } else {
            x.length().compare(y.length())
          }
        }
      (true, false) => -1
      (false, true) => 1
      (false, false) => x.lexical_compare(y)
    }
    if c != 0 {
      return c
    }
  }
  xs.length().compare(ys.length())
}

///|
async fn update_file_with(
  path : String,
  update_fn : (String) -> String,
) -> Result[Unit, UpdateError] {
  let content = read_to_string(path) catch {
    IoError(e) => return Err(Io(e, path))
  }
  let updated_content = update_fn(content)
  fs_write(path, updated_content) catch {
    IoError(e) => return Err(Io(e, path))
  }
  Ok(())
}

///|
/// Replace the quoted value following `prefix` on `line` with `version`:
///
/// ```rust
/// let prefix_index = line.find(prefix).unwrap() + prefix.len();
/// let start_quote = line[prefix_index..].find('"').unwrap() + prefix_index + 1;
/// let end_quote = line[start_quote + 1..].find('"').unwrap() + start_quote + 1;
/// format!("{}{}{}", &line[..start_quote], version, &line[end_quote..])
/// ```
///
/// with byte offsets, panicking as upstream does (at the lines `line_no + 2`
/// and `line_no + 4` of version.rs, where `line_no` is the line of the first
/// `unwrap`) when a quote is missing or the slice after the opening quote
/// does not start at a character boundary.
fn replace_quoted_after(
  line : String,
  prefix : String,
  version : String,
  line_no~ : Int32,
) -> String {
  let bytes = @support.utf8(line)
  let prefix_bytes = @support.utf8(prefix)
  let unwrap_none = (line : Int32, column : Int32) => {
    @support.rust_panic(
      "called `Option::unwrap()` on a `None` value",
      "crates/cli/src/version.rs:\{line}:\{column}",
    )
  }
  let prefix_index = bytes.find(prefix_bytes).unwrap() + prefix_bytes.length()
  let start_quote = match bytes[prefix_index:].find(b"\"") {
    Some(i) => prefix_index + i + 1
    None => unwrap_none(line_no + 2, 60)
  }
  // `line[start_quote + 1..]`
  let from = start_quote + 1
  let location = "crates/cli/src/version.rs:\{line_no + 4}:33"
  if from > bytes.length() {
    @support.rust_panic(
      "start byte index \{from} is out of bounds for string of length \{bytes.length()}",
      location,
    )
  }
  if from < bytes.length() && (bytes[from].to_int() & 0xC0) == 0x80 {
    let mut char_start = from
    while (bytes[char_start].to_int() & 0xC0) == 0x80 {
      char_start -= 1
    }
    let mut char_end = char_start + 1
    while char_end < bytes.length() && (bytes[char_end].to_int() & 0xC0) == 0x80 {
      char_end += 1
    }
    let ch = @support.utf8_lossy(bytes[char_start:char_end])
      .get_char(0)
      .unwrap()
    @support.rust_panic(
      "start byte index \{from} is not a char boundary; it is inside \{@support.rust_debug_char(ch)} (bytes \{char_start}..\{char_end} of string)",
      location,
    )
  }
  let end_quote = match bytes[from:].find(b"\"") {
    Some(i) => from + i
    None => unwrap_none(line_no + 4, 63)
  }
  @support.utf8_lossy(bytes[:start_quote]) +
  version +
  @support.utf8_lossy(bytes[end_quote:])
}

///|
/// `content.lines().map(f).collect::<Vec<_>>().join("\n") + "\n"`.
fn map_lines(content : String, f : (String) -> String) -> String {
  rust_lines(content).map(f).join("\n") + "\n"
}

///|
async fn Version::update_treesitter_json(
  self : Version,
) -> Result[Unit, UpdateError] {
  let json_path = @support.path_join(self.current_dir, "tree-sitter.json")
  let version = Show::to_string(self.version.unwrap())
  update_file_with(json_path, content => {
    map_lines(content, line => {
      if line.contains("\"version\":") {
        replace_quoted_after(line, "\"version\":", version, line_no=163)
      } else {
        line
      }
    })
  })
}

///|
async fn Version::update_cargo_toml(
  self : Version,
) -> Result[Unit, UpdateError] {
  let cargo_toml_path = @support.path_join(self.current_dir, "Cargo.toml")
  if !path_exists(cargo_toml_path) {
    return Ok(())
  }
  let version = Show::to_string(self.version.unwrap())
  update_file_with(cargo_toml_path, content => {
    map_lines(content, line => {
      if line.has_prefix("version =") {
        "version = \"\{version}\""
      } else {
        line
      }
    })
  })
}

///|
async fn Version::update_cargo_lock(
  self : Version,
) -> Result[Unit, UpdateError] {
  if path_exists(@support.path_join(self.current_dir, "Cargo.lock")) {
    // `Command::output()`: stdin is null, and a process ended by a signal
    // did not succeed.
    let (status, _, stderr) = @support.command_output(
      "cargo",
      ["generate-lockfile", "--offline"],
      cwd=self.current_dir,
    ) catch {
      _ => return Ok(()) // cargo is not `executable`, ignore
    }
    if status != 0 {
      let stderr = @support.utf8_lossy(stderr)
      return Err(Command("cargo generate-lockfile", stderr))
    }
  }
  Ok(())
}

///|
async fn Version::update_package_json(
  self : Version,
) -> Result[Unit, UpdateError] {
  let package_json_path = @support.path_join(self.current_dir, "package.json")
  if !path_exists(package_json_path) {
    return Ok(())
  }
  let version = Show::to_string(self.version.unwrap())
  update_file_with(package_json_path, content => {
    map_lines(content, line => {
      if line.contains("\"version\":") {
        replace_quoted_after(line, "\"version\":", version, line_no=244)
      } else {
        line
      }
    })
  })
}

///|
async fn Version::update_package_lock_json(
  self : Version,
) -> Result[Unit, UpdateError] {
  if path_exists(@support.path_join(self.current_dir, "package-lock.json")) {
    // `Command::output()`: stdin is null, and a process ended by a signal
    // did not succeed.
    let (status, _, stderr) = @support.command_output(
      "npm",
      ["install", "--package-lock-only"],
      cwd=self.current_dir,
    ) catch {
      _ => return Ok(()) // npm is not `executable`, ignore
    }
    if status != 0 {
      let stderr = @support.utf8_lossy(stderr)
      return Err(Command("npm install", stderr))
    }
  }
  Ok(())
}

///|
async fn Version::update_makefile(
  self : Version,
  is_multigrammar : Bool,
) -> Result[Unit, UpdateError] {
  let makefile_path = if is_multigrammar {
    @support.path_join(
      @support.path_join(self.current_dir, "common"),
      "common.mak",
    )
  } else {
    @support.path_join(self.current_dir, "Makefile")
  }
  if !path_exists(makefile_path) {
    return Ok(())
  }
  let version = Show::to_string(self.version.unwrap())
  update_file_with(makefile_path, content => {
    map_lines(content, line => {
      if line.has_prefix("VERSION") {
        "VERSION := \{version}"
      } else {
        line
      }
    })
  })
}

///|
async fn Version::update_cmakelists_txt(
  self : Version,
) -> Result[Unit, UpdateError] {
  let cmake_lists_path = @support.path_join(self.current_dir, "CMakeLists.txt")
  if !path_exists(cmake_lists_path) {
    return Ok(())
  }
  let version = Show::to_string(self.version.unwrap())
  update_file_with(cmake_lists_path, content => {
    replace_cmake_version(content, version)
  })
}

///|
/// `\s+` in Rust's regex syntax: the Unicode `White_Space` characters
/// (`[[:space:]]` is ASCII only).
const WHITESPACE = re"[\t-\r \u{85}\u{a0}\u{1680}\u{2000}-\u{200a}\u{2028}\u{2029}\u{202f}\u{205f}\u{3000}]+"

///|
/// `Regex::new(r#"(\s*VERSION\s+)"[0-9]+\.[0-9]+\.[0-9]+""#).replace(content,
/// format!(r#"$1"{}""#, version))`: replace the leftmost-first match.
fn replace_cmake_version(content : String, version : String) -> String {
  // The leading `\s*` only extends group 1, which is kept, so it is left out.
  guard content =~ (
    ((re"VERSION" + WHITESPACE) as key) +
    re"\"[0-9]+\.[0-9]+\.[0-9]+\"",
    before~,
    after~,
  ) else {
    return content
  }
  "\{before}\{key}\"\{version}\"\{after}"
}

///|
async fn Version::update_pyproject_toml(
  self : Version,
) -> Result[Unit, UpdateError] {
  let pyproject_toml_path = @support.path_join(
    self.current_dir,
    "pyproject.toml",
  )
  if !path_exists(pyproject_toml_path) {
    return Ok(())
  }
  let version = Show::to_string(self.version.unwrap())
  update_file_with(pyproject_toml_path, content => {
    map_lines(content, line => {
      if line.has_prefix("version =") {
        "version = \"\{version}\""
      } else {
        line
      }
    })
  })
}

///|
async fn Version::update_zig_zon(self : Version) -> Result[Unit, UpdateError] {
  let zig_zon_path = @support.path_join(self.current_dir, "build.zig.zon")
  if !path_exists(zig_zon_path) {
    return Ok(())
  }
  let version = Show::to_string(self.version.unwrap())
  update_file_with(zig_zon_path, content => {
    let zig_version_prefix = ".version ="
    map_lines(content, line => {
      if line.trim_start(chars=" \t\n\r\u{0C}").has_prefix(zig_version_prefix) {
        replace_quoted_after(line, zig_version_prefix, version, line_no=375)
      } else {
        line
      }
    })
  })
}
