// Host helpers for the loader's lock files and atomically published cache
// files (`LockFile` and `temp_path` in tree-sitter crates/loader/src/loader.rs)
// and its removal of the legacy macOS cache directory (`fs::remove_dir_all`).

///|
/// `std::env::consts::OS` (`moonrun` tells the platform it runs on).
pub fn target_os() -> String {
  match @async.platform {
    MacOS => "macos"
    Linux => "linux"
    Windows => "windows"
    @types.Platform::.. => "unknown"
  }
}

///|
/// `e.kind() == std::io::ErrorKind::AlreadyExists`.
pub fn is_already_exists(err : Error) -> Bool {
  io_error_cause(err) is @os_error.OsError(AlreadyExists, ..)
}

///|
/// `fs::OpenOptions::new().create_new(true).write(true).open(path)`, closing
/// the file again: `true` if the file was created, `false` if it already
/// existed; other errors are raised.
pub async fn create_new_file(path : String) -> Bool {
  let file = @fs.open(
    path,
    mode=WriteOnly,
    create_mode=CreateNew,
    permission=0o666,
  ) catch {
    e => if is_already_exists(e) { return false } else { raise e }
  }
  file.close()
  true
}

///|
/// `Path::is_dir` (following symbolic links; errors count as `false`).
pub async fn is_dir(path : String) -> Bool {
  let kind = @fs.kind(path, follow_symlink=true) catch { _ => return false }
  kind is Directory
}

///|
/// `fs::remove_dir_all`: remove a directory and everything in it. A symbolic
/// link is removed itself, never followed.
pub async fn remove_dir_all(path : String) -> Unit {
  let is_dir = @fs.kind(path, follow_symlink=false) is Directory
  @fs.remove(path, recursive=is_dir)
}
