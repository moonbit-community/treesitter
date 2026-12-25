// The side of the worker.

///|
/// Whether `serve` was called.
let serving : Ref[Bool] = Ref(false)

///|
/// A job of any type, for `serve`.
trait Served {
  fn name(Self) -> String
  /// From now on, workers know it.
  fn mark(Self) -> Unit
  /// Start with the setup. The function answers an item.
  async fn start(Self, Json) -> async (Json) -> Json
}

///|
pub impl[Setup : @json.FromJson, Item : @json.FromJson, Output : ToJson] Served for Job[
  Setup,
  Item,
  Output,
] with fn name(self) {
  self.name
}

///|
pub impl[Setup : @json.FromJson, Item : @json.FromJson, Output : ToJson] Served for Job[
  Setup,
  Item,
  Output,
] with fn mark(self) {
  self.served = true
}

///|
pub impl[Setup : @json.FromJson, Item : @json.FromJson, Output : ToJson] Served for Job[
  Setup,
  Item,
  Output,
] with fn start(self, setup) {
  let setup : Setup = @json.from_json(setup)
  let run = (self.start)(setup)
  item => {
    let item : Item = @json.from_json(item)
    ToJson::to_json(run(item))
  }
}

///|
fn is_worker() -> Bool {
  @env.args() is [_, argument] && argument == worker_argument
}

///|
/// Call this once, at the start of `main` and before anything else, with all
/// jobs of the program. A worker is this program, started again: there, `serve`
/// does the work and exits. Otherwise it returns at once.
///
/// It raises an error when two jobs have the same name, or when it is called
/// again: a worker would not come that far.
pub async fn serve(jobs : Array[&Served]) -> Unit {
  let names = Set([])
  for job in jobs {
    if !names.insert_and_check(job.name()) {
      raise Failure("two jobs have the name `\{job.name()}`")
    }
  }
  if serving.val {
    raise Failure("`@parallel.serve` is called again: give it all jobs at once")
  }
  serving.val = true
  for job in jobs {
    job.mark()
  }
  if is_worker() {
    let status = answer(jobs) catch {
      // Nobody reads the answers any more, for example.
      _ => 1
    }
    @env.exit(status)
  }
}

///|
/// Answer until there are no more items. Returns the exit status.
async fn answer(jobs : Array[&Served]) -> Int32 {
  let input = @stdio.stdin
  async fn say(message : Json) {
    @stdio.stdout.write(separator + encode(message))
  }

  say(greeting)
  guard input.read_until(b"\n") is Some(line) else { return 0 }
  guard decode(line) is { "job": String(name), "setup": setup, .. } &&
    jobs.iter().find_first(job => job.name() == name) is Some(job) else {
    return 1
  }
  let run = job.start(setup) catch {
    error => {
      // The parent does the work, and may well succeed: say why it is slow.
      @stdio.stderr.text.write(
        "a worker cannot start the job `\{name}`: \{error}\n",
      )
      return 1
    }
  }
  say(greeting)
  while input.read_until(b"\n") is Some(line) {
    let item = decode(line)
    let output = try run(item) catch {
      error => ({ "error": Json::string("\{error}") } : Json)
    } noraise {
      output => { "output": output }
    }
    say(output)
  }
  0
}
