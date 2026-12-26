// Which files to check: the `paths` of rules and ignore files. Paths are
// relative to the root of the project and separated by `/`.

///|
/// The regular expression for a glob without its leading and trailing slashes.
/// `*`, `?` and `[...]` never match a `/`; `**` stands for any directories.
fn glob_regex(glob : StringView) -> String {
  let regex = StringBuilder()
  // After a `[` that is not closed, no other one is looked at.
  let mut closed = true
  let mut i = 0
  while i < glob.length() {
    let rest = glob.clamped_view(start=i)
    let at_segment = i == 0 || glob[i - 1] == '/'
    match rest {
      ['*', ..] => {
        let stars = rest.iter().take_while(c => c == '*').count()
        i += stars
        let after = rest.clamped_view(start=stars)
        if stars > 1 && at_segment && after is ['/', ..] {
          regex.write_string("(?:[^/]+/)*")
          i += 1
        } else if stars > 1 && at_segment && after is [] {
          // What is in a directory, not the directory.
          regex.write_string(".+")
        } else {
          regex.write_string("[^/]*")
        }
      }
      ['?', ..] => {
        regex.write_string("[^/]")
        i += 1
      }
      ['[', ..] if closed =>
        match class_regex(rest) {
          Some((class, length)) => {
            regex.write_string(class)
            i += length
          }
          None => closed = false
        }
      ['\\', c, ..] => {
        write_literal(regex, c)
        i += 1 + c.utf16_len()
      }
      [c, ..] => {
        write_literal(regex, c)
        i += c.utf16_len()
      }
      [] => break
    }
  }
  regex.to_string()
}

///|
fn write_literal(regex : StringBuilder, c : Char) -> Unit {
  // Not every other character can be escaped: `\<` is the start of a word.
  if c
    is ('\\'
    | '.'
    | '+'
    | '*'
    | '?'
    | '('
    | ')'
    | '|'
    | '['
    | ']'
    | '{'
    | '}'
    | '^'
    | '$'
    | '#'
    | '&'
    | '-'
    | '~') {
    regex.write_char('\\')
  }
  regex.write_char(c)
}

///|
/// The names in `[[:digit:]]`.
let posix_classes : ReadOnlyArray[String] = [
  "alnum", "alpha", "blank", "cntrl", "digit", "graph", "lower", "print", "punct",
  "space", "upper", "xdigit",
]

///|
/// The length of the longest of these.
let posix_class_length : Int32 = 6

///|
/// The regular expression for the `[...]` that `glob` starts with, and its
/// length in the glob. `None` when it is not closed.
fn class_regex(glob : StringView) -> (String, Int32)? {
  let regex = StringBuilder()
  let mut i = 1
  let negated = i < glob.length() && glob[i] is ('!' | '^')
  if negated {
    i += 1
  }
  // The character at `at`, and where the next one is.
  fn character(at : Int32) -> (Char, Int32)? {
    match glob.clamped_view(start=at) {
      ['\\', c, ..] => Some((c, at + 1 + c.utf16_len()))
      [c, ..] => Some((c, at + c.utf16_len()))
      [] => None
    }
  }

  let first = i
  while character(i) is Some((c, next)) {
    let rest = glob.clamped_view(start=i)
    // `]` is an ordinary character at the start.
    if rest is [']', ..] && i > first {
      let not = if negated { "^" } else { "" }
      return Some(("[[^/]&&[\{not}\{regex}]]", i + 1))
    }
    if rest is ['[', ':', .. name] &&
      name.clamped_view(end=posix_class_length + 2).find(":]") is Some(length) &&
      posix_classes.contains(name.clamped_view(end=length).to_owned()) {
      regex.write_string("[:\{name.clamped_view(end=length)}:]")
      i += length + 4
      continue
    }
    i = next
    // A `-` before the end is an ordinary character too.
    if glob.clamped_view(start=i) is ['-', after, ..] &&
      after != ']' &&
      character(i + 1) is Some((last, next)) {
      i = next
      write_literal(regex, c)
      // As in Git, a range that goes backwards has only its first character.
      if c <= last {
        regex.write_char('-')
        write_literal(regex, last)
      }
    } else {
      write_literal(regex, c)
    }
  }
  None
}

///|
fn path_matches(regex : @regex.Regex, path : String) -> Bool {
  regex.is_match(@utf8.encode(path))
}

///|
/// A glob in the `paths` of a rule, or of `--exclude`. As in Semgrep, it
/// matches in any directory unless it starts with `/`, and a directory stands
/// for everything in it.
pub struct PathGlob {
  source : String
  priv regex : @regex.Regex
}

///|
/// Compile a glob. The error is a message.
pub fn PathGlob::new(source : String) -> Result[PathGlob, String] {
  let glob = if source.has_prefix("./") {
    source.clamped_view(start=1)
  } else {
    source[:]
  }
  let body = glob.trim(chars="/")
  if body.is_empty() {
    return Err("the path pattern `\{source}` is empty")
  }
  let start = if glob.has_prefix("/") { "" } else { "(?:.*/)?" }
  let regex = @regex.Regex("(?s)^\{start}\{glob_regex(body)}(?:/.*)?$") catch {
    _ => return Err("invalid path pattern `\{source}`")
  }
  Ok({ source, regex, })
}

///|
/// Whether the glob matches the path or a directory it is in.
pub fn PathGlob::matches(self : PathGlob, path : String) -> Bool {
  path_matches(self.regex, path)
}

///|
/// The `paths` of a rule: the files it applies to.
pub(all) struct PathFilter {
  /// Everything, when empty.
  include_ : Array[PathGlob]
  /// These win over `include_`.
  exclude : Array[PathGlob]
}

///|
/// The filter that accepts every file.
pub fn PathFilter::all() -> PathFilter {
  { include_: [], exclude: [], }
}

///|
pub fn PathFilter::accepts(self : PathFilter, path : String) -> Bool {
  (self.include_.is_empty() || self.include_.iter().any(g => g.matches(path))) &&
  !self.exclude.iter().any(g => g.matches(path))
}

///|
priv struct IgnorePattern {
  regex : @regex.Regex
  negated : Bool
  directory_only : Bool
}

///|
/// A line of an ignore file, in the syntax of `.gitignore`. `None` for a blank
/// line, a comment, or a pattern that cannot match.
fn IgnorePattern::parse(line : StringView) -> IgnorePattern? {
  let mut line = line.trim_end(chars="\r")
  // Spaces at the end count only after a backslash.
  while line is [.. rest, ' '] && !(rest is [.., '\\']) {
    line = rest
  }
  if line is ([] | ['#', ..]) {
    return None
  }
  let negated = line is ['!', ..]
  if negated {
    line = line.clamped_view(start=1)
  }
  let directory_only = line.has_suffix("/")
  let body = line.trim_end(chars="/")
  // A slash that is not at the end ties the pattern to the directory of the file.
  let start = if body.contains("/") { "" } else { "(?:.*/)?" }
  let body = body.trim_start(chars="/")
  if body.is_empty() {
    return None
  }
  let regex = @regex.Regex("(?s)^\{start}\{glob_regex(body)}$") catch {
    _ => return None
  }
  Some({ regex, negated, directory_only, })
}

///|
/// The patterns of the ignore files that apply in a directory.
struct IgnoreRules {
  /// The directory of each file, empty or ending with `/`, and its patterns.
  files : Array[(String, Array[IgnorePattern])]
}

///|
pub fn IgnoreRules::IgnoreRules() -> IgnoreRules {
  { files: [], }
}

///|
/// These rules and those of the ignore file `text` in `directory`, which is
/// empty for the root of the project. The last file added wins.
pub fn IgnoreRules::add(
  self : IgnoreRules,
  directory : String,
  text : String,
) -> IgnoreRules {
  let patterns = text
    .split("\n")
    .filter_map(line => IgnorePattern::parse(line))
    .collect()
  if patterns.is_empty() {
    return self
  }
  let base = if directory == "" { "" } else { directory + "/" }
  { files: [..self.files, (base, patterns)], }
}

///|
/// Whether a file or directory is ignored. As in Git, what is in an ignored
/// directory is ignored too, which is up to the caller.
pub fn IgnoreRules::ignores(
  self : IgnoreRules,
  path : String,
  is_directory~ : Bool,
) -> Bool {
  for i in self.files.length()>..0 {
    let (base, patterns) = self.files[i]
    guard path.strip_prefix(base) is Some(relative) else { continue }
    let relative = relative.to_owned()
    for j in patterns.length()>..0 {
      let pattern = patterns[j]
      if (is_directory || !pattern.directory_only) &&
        path_matches(pattern.regex, relative) {
        return !pattern.negated
      }
    }
  }
  false
}
