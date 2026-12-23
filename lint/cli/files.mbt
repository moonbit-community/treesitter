// Finding the files to check, and the ignore files that leave some out.

///|
/// Which files of a directory to leave out, besides those of other languages.
priv struct FileFilter {
  git_ignore : Bool
  /// The patterns of `--exclude`.
  exclude : Array[@lint.PathGlob]
  /// The root of the project of each directory looked up so far.
  roots : Map[String, String?]
  /// How many files and directories were left out.
  mut ignored : Int32
}

///|
fn FileFilter::excludes(self : FileFilter, path : String) -> Bool {
  self.exclude.iter().any(glob => glob.matches(path))
}

///|
/// `name` in a directory, which is empty for the current one or the root of
/// the project.
fn join_path(directory : String, name : String) -> String {
  if directory == "" || directory.has_suffix("/") {
    directory + name
  } else {
    directory + "/" + name
  }
}

///|
/// The directory of a path, and the name in it.
fn split_path(path : String) -> (String, String) {
  match path.rev_find("/") {
    Some(0) => ("/", path.clamped_view(start=1).to_owned())
    Some(slash) =>
      (
        path.clamped_view(end=slash).to_owned(),
        path.clamped_view(start=slash + 1).to_owned(),
      )
    None => (".", path)
  }
}

///|
/// The closest directory from `directory`, an absolute path, upwards that has
/// a `.git`.
async fn FileFilter::git_root(self : FileFilter, directory : String) -> String? {
  if self.roots.get(directory) is Some(root) {
    return root
  }
  let mut at = directory
  let root = while true {
    if (@fs.exists(join_path(at, ".git")) catch { _ => false }) {
      break Some(at)
    }
    if at == "/" || !at.has_prefix("/") {
      break None
    }
    at = split_path(at).0
  } nobreak {
    None
  }
  self.roots[directory] = root
  root
}

///|
/// The root of the project a directory is in, and the path of the directory
/// from there. As in Semgrep, that is the Git repository, or the directory
/// itself outside of one.
async fn FileFilter::locate(
  self : FileFilter,
  directory : String,
) -> (String, String) {
  let absolute = @fs.realpath(directory) catch { _ => return (directory, "") }
  match self.git_root(absolute) {
    Some(root) => {
      let relative = absolute.strip_prefix(root).unwrap_or("")
      (root, relative.trim_start(chars="/").to_owned())
    }
    None => (absolute, "")
  }
}

///|
/// Reading a device or a pipe, which a repository can name, may never end.
async fn read_ignore_file(path : String) -> String {
  guard @fs.kind(path, follow_symlink=true) is Regular else { raise NotRegular }
  let text = read_text(path)
  // Git skips a byte order mark too.
  text.strip_prefix("\u{FEFF}").unwrap_or(text).to_owned()
}

///|
/// Add the ignore files of a directory to `rules`.
async fn FileFilter::add_ignore_files(
  self : FileFilter,
  rules : @lint.IgnoreRules,
  directory : String,
  relative : String,
  failed : (String, String) -> Unit,
) -> @lint.IgnoreRules {
  let mut rules = rules
  for name in [".gitignore", ".semgrepignore"] {
    if name == ".gitignore" && !self.git_ignore {
      continue
    }
    let path = join_path(directory, name)
    if !(@fs.exists(path) catch { _ => false }) {
      continue
    }
    // Git does not follow links here.
    if name == ".gitignore" &&
      (@fs.kind(path, follow_symlink=false) catch { _ => Unknown }) is SymLink {
      continue
    }
    let text = read_ignore_file(path) catch {
      e => {
        failed(path, error_message(e))
        continue
      }
    }
    if name == ".gitignore" {
      rules = rules.add(relative, text)
      continue
    }
    // The order counts: the last pattern that matches decides.
    let patterns = []
    for line in text.split("\n") {
      if !(line is [':', ..]) {
        patterns.push(line.to_owned())
        continue
      }
      let included = match line.trim().strip_prefix(":include") {
        Some([] | [' ' | '\t', ..] as included) => included.trim()
        _ => {
          failed(path, "unknown directive `\{line.trim()}`")
          continue
        }
      }
      let included = match included {
        ['.', '/', .. rest] => rest.to_owned()
        [] => {
          failed(path, "`:include` without a file")
          continue
        }
        name => name.to_owned()
      }
      let other = join_path(directory, included)
      let is_git_ignore = split_path(included).1 == ".gitignore"
      // Common in these files, whether there is one or not.
      if is_git_ignore &&
        (!self.git_ignore || !(@fs.exists(other) catch { _ => false })) {
        continue
      }
      let text = read_ignore_file(other) catch {
        e => {
          failed(other, error_message(e))
          continue
        }
      }
      for line in text.split("\n") {
        // `:` is nothing special to Git.
        if line is [':', ..] && !is_git_ignore {
          failed(other, "an included file cannot have directives")
        } else {
          patterns.push(line.to_owned())
        }
      }
    }
    rules = rules.add(relative, patterns.join("\n"))
  }
  rules
}

///|
/// Whether a directory is not worth looking into.
fn is_ignored_directory(name : String) -> Bool {
  name.has_prefix(".") || name is ("_build" | "_opam" | "node_modules")
}

///|
priv struct FoundDirectory {
  path : String
  /// The path from the root of the project.
  relative : String
  /// From the ignore files of the directories around it.
  rules : @lint.IgnoreRules
}

///|
/// The directory to start from, with the ignore files of those around it.
/// `None` when they or `--exclude` list it or a directory it is in.
async fn FileFilter::start(
  self : FileFilter,
  path : String,
  failed : (String, String) -> Unit,
) -> FoundDirectory? {
  let (root, relative) = self.locate(path)
  let mut rules = @lint.IgnoreRules::new()
  let mut around = ""
  if relative != "" {
    for name in relative.split("/") {
      rules = self.add_ignore_files(
        rules,
        join_path(root, around),
        around,
        failed,
      )
      around = join_path(around, name.to_owned())
      if rules.ignores(around, is_directory=true) || self.excludes(around) {
        self.ignored += 1
        return None
      }
    }
  }
  Some({ path, relative, rules, })
}

///|
/// Add the files at a path to `files`: itself, or what is in the directory and
/// accepted. Each comes with its path from the root of the project, which is
/// only looked for when there is a `filter`. Outside of Git repositories there
/// can be several, as each path to scan is a root. A path that is a file is there
/// whatever the ignore files say. Links to directories are not followed, so
/// there are no cycles.
async fn find_files(
  path : String,
  accept : (String) -> Bool,
  files : Map[String, Array[String]],
  failed : (String, String) -> Unit,
  filter? : FileFilter,
) -> Unit {
  fn add(path : String, relative : String) -> Unit {
    let known = files.get_or_init(path, () => [])
    if !known.contains(relative) {
      known.push(relative)
    }
  }

  let kind = @fs.kind(path, follow_symlink=true) catch {
    e => {
      failed(path, error_message(e))
      return
    }
  }
  if !(kind is Directory) {
    let relative = match filter {
      Some(filter) => {
        let (directory, name) = split_path(path)
        let relative = join_path(filter.locate(directory).1, name)
        if filter.excludes(relative) {
          filter.ignored += 1
          return
        }
        relative
      }
      None => path
    }
    add(path, relative)
    return
  }
  let start = match filter {
    Some(filter) => filter.start(path, failed)
    None => Some({ path, relative: "", rules: @lint.IgnoreRules::new(), })
  }
  guard start is Some(start) else { return }
  let directories = [start]
  while directories.pop() is Some(directory) {
    let names = @fs.readdir(directory.path, sort=true) catch {
      e => {
        failed(directory.path, error_message(e))
        continue
      }
    }
    let rules = match filter {
      Some(filter) =>
        filter.add_ignore_files(
          directory.rules,
          directory.path,
          directory.relative,
          failed,
        )
      None => directory.rules
    }
    // Count what is left out.
    fn is_left_out(relative : String, is_directory : Bool) -> Bool {
      guard filter is Some(filter) else { return false }
      let left_out = rules.ignores(relative, is_directory~) ||
        filter.excludes(relative)
      if left_out {
        filter.ignored += 1
      }
      left_out
    }

    let inner = []
    for name in names {
      let path = if directory.path == "." {
        name
      } else {
        join_path(directory.path, name)
      }
      let relative = join_path(directory.relative, name)
      match (@fs.kind(path, follow_symlink=false) catch { _ => Unknown }) {
        Directory =>
          if !is_ignored_directory(name) && !is_left_out(relative, true) {
            inner.push({ path, relative, rules, })
          }
        Regular | SymLink =>
          if accept(name) &&
            (@fs.kind(path, follow_symlink=true) catch { _ => Unknown })
            is Regular &&
            !is_left_out(relative, false) {
            add(path, relative)
          }
        _ => ()
      }
    }
    for i in inner.length()>..0 {
      directories.push(inner[i])
    }
  }
}
