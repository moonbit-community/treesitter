///|
/// Something to do with many values, in several processes at a time.
///
/// A process gets a `Setup` once and then, one after the other, an `Item`, and
/// makes an `Output` of each. They travel between the processes as JSON.
struct Job[Setup, Item, Output] {
  name : String
  start : async (Setup) -> async (Item) -> Output
  /// Whether `serve` knows it. Another job can have the same name by mistake.
  mut served : Bool
}

///|
/// A job. `start` is called once in each process that does some of the work,
/// and what it returns once for each item. The program must have only one job of
/// this name, and has to give it to `serve`.
///
/// `start` must not use what the program has computed before: a worker is a
/// new process, and knows only the `Setup`.
pub fn[Setup, Item, Output] Job::Job(
  name~ : String,
  start : async (Setup) -> async (Item) -> Output,
) -> Job[Setup, Item, Output] {
  { name, start, served: false, }
}

///|
/// Why there is no output for an item. The other items are not concerned.
///
/// Only a worker can end without ending the program: see `each`.
#non_exhaustive
#derive(Eq, @debug.Debug)
pub(all) enum ItemFailure {
  /// The job raised an error, which shows as this text, or the item or the
  /// output could not be read from JSON.
  Raised(String)
  /// The process ended with this status.
  Exited(Int32)
  /// The process was ended by this signal.
  Killed(Int32)
  /// The process closed its output.
  NoAnswer
}

///|
pub impl Show for ItemFailure with fn output(self, logger) {
  logger.write_string(
    match self {
      Raised(message) => message
      Exited(status) => "its process exited with status \{status}"
      Killed(signal) => "its process was ended by signal \{signal}"
      NoAnswer => "its process gave no answer"
    },
  )
}

///|
/// The outputs for the items, in their order. See `each`.
pub async fn[Setup : ToJson, Item : ToJson, Output : @json.FromJson] Job::map(
  self : Job[Setup, Item, Output],
  items : ArrayView[Item],
  setup~ : Setup,
  workers? : Int32,
  min_items_per_worker? : Int32,
) -> Array[Result[Output, ItemFailure]] {
  let outputs = []
  self.each(
    items,
    (_, output) => outputs.push(output),
    setup~,
    workers?,
    min_items_per_worker?,
  )
  outputs
}

///|
/// Run the job on the items, and call `on_output` with the index and the output
/// of each: in the order of the items and as soon as those before it are done
/// or, when not `ordered`, as soon as it is done itself. The next call waits for
/// the end of the one before.
///
/// `workers` is the number of processes, but there are no more than items.
/// Without it, there is one for each processor, but at least
/// `min_items_per_worker` items (1 by default) for each: starting one takes some
/// milliseconds. With one, or when no process can be started, this process does
/// the work.
///
/// An item that raises an error has an `ItemFailure` as its output, and so has
/// one that ends its worker. No item is tried again. When this process does the
/// work, an item that ends it ends the program.
///
/// An error in `on_output` ends everything, and so does one in `start` in this
/// process. When `start` fails in a worker, the others and this process do the
/// work.
pub async fn[Setup : ToJson, Item : ToJson, Output : @json.FromJson] Job::each(
  self : Job[Setup, Item, Output],
  items : ArrayView[Item],
  on_output : async (Int32, Result[Output, ItemFailure]) -> Unit,
  setup~ : Setup,
  workers? : Int32,
  min_items_per_worker~ : Int32 = 1,
  ordered~ : Bool = true,
) -> Unit {
  // Also when there is only one processor: a mistake shows everywhere.
  if workers != Some(1) && !self.served {
    raise Failure(
      "the job `\{self.name}` is not served: call `@parallel.serve` with it at the start of `main`",
    )
  }
  let workers = number_of_workers(workers, items.length(), min_items_per_worker)
  let done = if workers > 1 {
    self.each_in_workers(setup, items, on_output, workers, ordered)
  } else {
    0
  }
  // What is left for this process: everything, unless there were workers.
  if done < items.length() {
    let run = (self.start)(setup)
    for index in done..<items.length() {
      let output = try run(items[index]) catch {
        error =>
          if @async.is_being_cancelled() {
            raise error
          } else {
            Err(ItemFailure::Raised("\{error}"))
          }
      } noraise {
        output => Ok(output)
      }
      on_output(index, output)
    }
  }
}

///|
async fn number_of_workers(
  wanted : Int32?,
  items : Int32,
  min_items_per_worker : Int32,
) -> Int32 {
  // The processors are busy with the other workers already.
  if is_worker() {
    return 1
  }
  match wanted {
    Some(n) => @cmp.minimum(n, items)
    None => {
      let most = items / @cmp.maximum(min_items_per_worker, 1)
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
