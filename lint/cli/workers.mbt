// Checking files in several processes at a time. A process runs on one
// processor only, so the program starts itself again as workers. They get the
// rules and the paths of the files on standard input, and answer on standard
// output, with one JSON value in each line.

///|
/// The only argument of a worker.
let worker_argument = "--worker"

///|
/// The files that make a worker of its own worthwhile. Starting one takes as
/// long as checking a few.
let files_per_worker = 16

///|
/// Processes on WebAssembly take longer to start, and can only be started when
/// `moonrun` is known.
#cfg(target="native")
let has_workers = true

///|
#cfg(not(target="native"))
let has_workers = false

///|
/// How long to wait until a worker is ready, in milliseconds. Another program
/// would say nothing.
let start_timeout = 10_000

///|
/// How long to wait for the end of a worker that failed, in milliseconds.
let end_timeout = 2_000

///|
/// What a worker has to know before the first file.
priv struct Work {
  json : Bool
  /// The path and the text of each rule file.
  texts : Array[(String, String)]
  /// The pattern to look for instead, and its language.
  pattern : (String, String)?
  options : ScanOptions
}

///|
/// How many files to check at a time.
async fn number_of_jobs(
  wanted : Int32?,
  files : Int32,
  options : ScanOptions,
) -> Int32 {
  // Two paths can lead to the same file, which cannot be fixed twice at a time.
  if !has_workers || (options.fix && !options.dry_run) {
    return 1
  }
  match wanted {
    Some(n) => @cmp.minimum(n, files)
    None => {
      let most = files / files_per_worker
      if most > 1 {
        @cmp.minimum(most, processors())
      } else {
        1
      }
    }
  }
}

///|
/// The number of processors, or 1 when it cannot be found out.
async fn processors() -> Int32 {
  let text = if @env.get_env_var("NUMBER_OF_PROCESSORS") is Some(text) {
    // Windows.
    text
  } else {
    @process.run(
      "getconf",
      ["_NPROCESSORS_ONLN"],
      stdin=Empty,
      stdout=Collect,
      stderr=Discard,
    ).stdout_text() catch {
      _ => ""
    }
  }
  @string.parse_int(text.trim()) catch {
    _ => 1
  }
}

///|
/// Check the files with `jobs` workers, and report on them in order. Returns
/// how many files are done: when no worker can be started, or not enough of
/// them, the others are left.
async fn Scan::files_in_workers(
  self : Scan,
  files : Array[(String, Array[String])],
  jobs : Int32,
  work : Work,
) -> Int32 {
  let results : Array[Json?] = Array::make(files.length(), None)
  let mut started = 0
  let mut reported = 0
  let reporting = @async.Mutex()

  // Report on the files up to the first one that is not done.
  async fn report() {
    reporting.acquire()
    defer reporting.release()
    while reported < files.length() && results[reported] is Some(result) {
      // Large results are not kept.
      results[reported] = None
      reported += 1
      self.add(result)
      flush()
    }
  }

  @async.with_task_group(group => {
    for _ in 0..<jobs {
      group.spawn_bg(() => {
        while started < files.length() {
          guard Worker::start(group, work) is Some(worker) else { break }
          let mut failed = false
          while !failed && started < files.length() {
            let index = started
            started += 1
            let (path, relatives) = files[index]
            match worker.check(path, relatives) {
              Some(result) => {
                results[index] = Some(result)
                report()
              }
              None => {
                // Another one goes on.
                failed = true
                results[index] = Some(worker.failure(path, self.json))
                report()
              }
            }
          }
          if !failed {
            worker.close()
          }
        }
      })
    }
  })
  reported
}

///|
priv struct Worker {
  process : @process.Process
}

///|
/// Start a worker. There is none when the program cannot be started again by
/// the name it was started with, or when that is another program.
async fn Worker::start(group : @async.TaskGroup, work : Work) -> Worker? {
  guard @env.args() is [program, ..] else { return None }
  let process = @process.spawn(
    group,
    program,
    [worker_argument],
    stdin=FeedFromParent,
    stdout=Collect,
    // A worker has nothing to clean up.
    cancel_handler=@process.hard_cancel(),
  ) catch {
    _ => return None
  }
  let worker = { process, }
  let ready = @async.with_timeout_opt(start_timeout, () => {
    worker.receive() == Some(greeting()) &&
    worker.send(work.to_message()) &&
    worker.receive() == Some(greeting())
  }) catch {
    _ => None
  }
  if ready is Some(true) {
    Some(worker)
  } else {
    worker.close()
    process.cancel()
    None
  }
}

///|
/// What a worker says first, and again when it has read the rules.
fn greeting() -> Json {
  json("treesitter-lint \{version}")
}

///|
/// End the worker: there is nothing more to read for it.
fn Worker::close(self : Worker) -> Unit {
  self.process.stdin.close()
  self.process.stdout.close()
}

///|
async fn Worker::send(self : Worker, message : Json) -> Bool {
  self.process.stdin.write(@utf8.encode(message.stringify() + "\n")) catch {
    _ => return false
  }
  true
}

///|
async fn Worker::receive(self : Worker) -> Json? {
  try {
    match self.process.stdout.read_until(b"\n") {
      Some(line) => Some(decode(line))
      None => None
    }
  } catch {
    _ => None
  }
}

///|
/// The result for a file, or nothing when the worker failed.
async fn Worker::check(
  self : Worker,
  path : String,
  relatives : Array[String],
) -> Json? {
  let request : Json = { "path": json(path), "relatives": json(relatives) }
  if self.send(request) {
    self.receive()
  } else {
    None
  }
}

///|
/// The result for a file that ended the worker, which is closed.
async fn Worker::failure(self : Worker, path : String, json : Bool) -> Json {
  self.close()
  let status = @async.with_timeout_opt(end_timeout, () => self.process.wait()) catch {
    _ => None
  }
  let end = match status {
    // It goes on, or it ended only because it was closed.
    None | Some(0) => {
      self.process.cancel()
      "gave no answer"
    }
    // Windows has large negative numbers for crashes.
    Some(status) if status < 0 && status > -128 =>
      "was ended by signal \{-status}"
    Some(status) => "exited with status \{status}"
  }
  let problem = file_problem(path, "the process that checked the file \{end}")
  let result = Scan::new(json)
  result.problems.push(problem)
  result.to_message("", if json { "" } else { problem_text(problem) })
}

///|
/// A line of a message. The numbers of the metadata of rules stay as they are.
fn decode(line : Bytes) -> Json raise {
  @json.parse(@utf8.decode(line), preserve_number_repr=true)
}

///|
/// Be a worker, until there are no more files.
async fn serve() -> Int32 {
  answer_requests() catch {
    // Nobody reads the answers any more, for example.
    _ => return exit_error
  }
  exit_ok
}

///|
async fn answer_requests() -> Unit {
  let input = @stdio.stdin
  async fn answer(message : Json) {
    @stdio.stdout.write(@utf8.encode(message.stringify() + "\n"))
  }

  answer(greeting())
  guard input.read_until(b"\n") is Some(line) else { return }
  let work = Work::from_message(decode(line))
  let set = RuleSet::new()
  match work.pattern {
    Some((pattern, language)) =>
      if pattern_rule(pattern, language) is Ok(rule) {
        set.rules.push(rule)
      }
    None =>
      for entry in work.texts {
        // The program that started this one told about the mistakes.
        set.add(entry.0, entry.1, _ => (), [])
      }
  }
  answer(greeting())
  while input.read_until(b"\n") is Some(line) {
    let request : Map[String, Json] = @json.from_json(decode(line))
    let path : String = field(request, "path")
    let result = Scan::new(work.json)
    result.file(path, field(request, "relatives"), set.rules, work.options)
    let message = result.to_message(
      printer.out.to_string(),
      printer.err.to_string(),
    )
    printer.out.reset()
    printer.err.reset()
    answer(message)
  }
}

///|
/// A field of a message.
fn[T : @json.FromJson] field(
  message : Map[String, Json],
  name : String,
) -> T raise {
  @json.from_json(message.get(name).unwrap_or(Json::null()))
}

///|
fn Work::to_message(self : Work) -> Json {
  let options = self.options
  let message : Map[String, Json] = {
    "json": json(self.json),
    "texts": json(self.texts),
    "max_bytes": json(options.max_bytes),
    "max_steps": json(options.max_steps),
    "show_ignored": json(options.show_ignored),
    "fix": json(options.fix),
    "dry_run": json(options.dry_run),
  }
  if self.pattern is Some(pattern) {
    message["pattern"] = json(pattern)
  }
  Json::object(message)
}

///|
fn Work::from_message(message : Json) -> Work raise {
  let message : Map[String, Json] = @json.from_json(message)

  {
    json: field(message, "json"),
    texts: field(message, "texts"),
    pattern: if message.contains("pattern") {
      Some(field(message, "pattern"))
    } else {
      None
    },
    options: {
      max_bytes: field(message, "max_bytes"),
      max_steps: field(message, "max_steps"),
      show_ignored: field(message, "show_ignored"),
      fix: field(message, "fix"),
      dry_run: field(message, "dry_run"),
    },
  }
}

///|
/// What came out for a file, with what was printed about it.
fn Scan::to_message(self : Scan, out : String, err : String) -> Json {
  {
    "out": json(out),
    "err": json(err),
    "findings": Json::array(self.findings),
    "problems": Json::array(
      self.problems.map(problem => {
        let message : Map[String, Json] = {
          "level": json(problem.level),
          "kind": json(problem.kind),
          "message": json(problem.message),
          "path": json(problem.path),
        }
        if problem.rule_id is Some(id) {
          message["rule_id"] = json(id)
        }
        if problem.position is Some(position) {
          message["position"] = json((position.line, position.column))
        }
        Json::object(message)
      }),
    ),
    "scanned": json(self.scanned),
    "skipped": json(self.skipped),
    "count": json(self.count),
    "fixed": json(self.fixed),
  }
}

///|
/// Add what came out for a file in another process.
fn Scan::add(self : Scan, message : Json) -> Unit raise {
  let message : Map[String, Json] = @json.from_json(message)

  print_err(field(message, "err"))
  print_out(field(message, "out"))
  self.findings.append(field(message, "findings"))
  self.scanned.append(field(message, "scanned"))
  self.skipped.append(field(message, "skipped"))
  self.count += field(message, "count")
  self.fixed += field(message, "fixed")
  let problems : Array[Map[String, Json]] = field(message, "problems")
  for problem in problems {
    self.problems.push({
      level: field(problem, "level"),
      kind: field(problem, "kind"),
      message: field(problem, "message"),
      path: field(problem, "path"),
      rule_id: if problem.contains("rule_id") {
        Some(field(problem, "rule_id"))
      } else {
        None
      },
      position: match problem.get("position") {
        Some(position) => {
          let (line, column) : (Int32, Int32) = @json.from_json(position)
          Some({ line, column, })
        }
        None => None
      },
    })
  }
}
