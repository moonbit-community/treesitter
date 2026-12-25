// The side of the parent. A process runs on one processor only, so the program
// starts itself again as workers.

///|
/// The program and the arguments that start this program again as a worker.
#cfg(target="native")
fn worker_command() -> (String, Array[String])? {
  guard @env.args() is [program, ..] else { return None }
  Some((program, [worker_argument]))
}

///|
/// On WebAssembly the first argument is the path of the module, which needs
/// `moonrun` to run. That is how `moon run` and `moonx` do it too.
#cfg(not(target="native"))
fn worker_command() -> (String, Array[String])? {
  guard @env.args() is [program, ..] else { return None }
  Some(("moonrun", [program, "--", worker_argument]))
}

///|
/// How long to wait until a worker is ready, in milliseconds. Another program
/// would say nothing.
let start_timeout = 10_000

///|
/// How long to wait for the end of a worker that has nothing more to do, in
/// milliseconds.
let end_timeout = 2_000

///|
/// Returns how many items are done: when no worker can be started, or not
/// enough of them, the others are left.
async fn[Setup : ToJson, Item : ToJson, Output : @json.FromJson] Job::each_in_workers(
  self : Job[Setup, Item, Output],
  setup : Setup,
  items : ArrayView[Item],
  on_output : async (Int32, Result[Output, ItemFailure]) -> Unit,
  workers : Int32,
  ordered : Bool,
) -> Int32 {
  let first = encode({
    "job": Json::string(self.name),
    "setup": ToJson::to_json(setup),
  })
  // Those that wait for one before them.
  let outputs : Array[Result[Output, ItemFailure]?] = Array::make(
    items.length(),
    None,
  )
  let mut started = 0
  let mut reported = 0
  let reporting = @async.Mutex()

  // Report this output or, in order, all up to the first one that is not there.
  async fn report(index : Int32, output : Result[Output, ItemFailure]) {
    reporting.acquire()
    defer reporting.release()
    if !ordered {
      if !@async.is_being_cancelled() {
        on_output(index, output)
      }
      return
    }
    outputs[index] = Some(output)
    while !@async.is_being_cancelled() &&
          reported < items.length() &&
          outputs[reported] is Some(output) {
      // Large ones are not kept.
      outputs[reported] = None
      reported += 1
      on_output(reported - 1, output)
    }
  }

  @async.with_task_group(group => {
    for _ in 0..<workers {
      group.spawn_bg(() => {
        while started < items.length() {
          guard Worker::start(group, first) is Some(worker) else { break }
          defer worker.close()
          let mut failed = false
          while !failed && started < items.length() {
            let index = started
            started += 1
            let output = match worker.run(ToJson::to_json(items[index])) {
              Some(output) => output
              None => {
                // Another worker goes on.
                failed = true
                Err(worker.failure())
              }
            }
            report(index, output)
          }
          if !failed {
            worker.end() |> ignore
          }
        }
      })
    }
  })
  // Each one that a worker took is reported.
  started
}

///|
priv struct Worker {
  process : @process.Process
}

///|
/// Start a worker, and wait until it is ready. There is none when the program
/// cannot be started again by the name it was started with, or when that is
/// another program.
async fn Worker::start(group : @async.TaskGroup, first : Bytes) -> Worker? {
  guard worker_command() is Some((program, arguments)) else { return None }
  let process = @process.spawn(
    group,
    program,
    arguments,
    stdin=FeedFromParent,
    stdout=Collect,
    cancel_handler=@process.graceful_cancel(timeout=1_000),
  ) catch {
    error => {
      if @async.is_being_cancelled() {
        raise error
      }
      return None
    }
  }
  let worker = { process, }
  errdefer worker.close()
  let ready = @async.with_timeout_opt(start_timeout, () => {
    guard process.stdout.read_until(b"\n") is Some(line) &&
      line.find(separator) == Some(0) &&
      decode(line[1:]) == greeting else {
      return false
    }
    process.stdin.write(first)
    worker.receive() == Some(greeting)
  }) catch {
    error => if @async.is_being_cancelled() { raise error } else { None }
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
/// Close the pipes, also a second time. The end of the process does not do it.
fn Worker::close(self : Worker) -> Unit {
  self.process.stdin.close()
  self.process.stdout.close()
}

///|
/// The next message. What the job printed before it is printed here.
async fn Worker::receive(self : Worker) -> Json? {
  while self.process.stdout.read_until(b"\n", include_delimiter=true)
        is Some(line) {
    match line.find(separator) {
      Some(at) => {
        if at > 0 {
          @stdio.stdout.write(line[:at])
        }
        return Some(decode(line[at + 1:]))
      }
      None => @stdio.stdout.write(line)
    }
  }
  None
}

///|
/// The output for an item, or nothing when the worker failed.
async fn[Output : @json.FromJson] Worker::run(
  self : Worker,
  item : Json,
) -> Result[Output, ItemFailure]? {
  let answer = try {
    self.process.stdin.write(encode(item))
    self.receive()
  } catch {
    error => if @async.is_being_cancelled() { raise error } else { None }
  }
  match answer {
    Some({ "output": output, .. }) =>
      Some(
        Ok(@json.from_json(output)) catch {
          error => Err(Raised("the output cannot be read: \{error}"))
        },
      )
    Some({ "error": String(message), .. }) => Some(Err(Raised(message)))
    _ => None
  }
}

///|
/// Let the worker end, and print what is left of its output. Returns its exit
/// status, or nothing when it had to be ended.
async fn Worker::end(self : Worker) -> Int32? {
  let process = self.process
  process.stdin.close()
  let status = @async.with_timeout_opt(end_timeout, () => {
    ignore(self.receive()) catch {
      // It cannot be read or printed. The status matters more.
      _ => ()
    }
    process.stdout.close()
    process.wait()
  }) catch {
    error => if @async.is_being_cancelled() { raise error } else { None }
  }
  if status is None {
    process.stdout.close()
    process.cancel()
  }
  status
}

///|
/// Why the worker did not answer. It ends.
async fn Worker::failure(self : Worker) -> ItemFailure {
  match self.end() {
    // It ended only because it was asked to, or not even then.
    None | Some(0) => NoAnswer
    // Windows has large negative numbers for crashes.
    Some(status) if status < 0 && status > -128 => Killed(-status)
    Some(status) => Exited(status)
  }
}
