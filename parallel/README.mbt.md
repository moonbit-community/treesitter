# parallel

Run a function on many values, on all processors. MoonBit has no threads, so the
program starts itself again as worker processes, which get the values and send
back what the function makes of them.

```moonbit check
///|
/// The outer function runs once in each process, the inner one for each item.
let count_words : @parallel.Job[String, String, Int32] = Job(
  name="count-words",
  word => text => text.split(" ").iter().filter(part => part == word).count(),
)
```

`serve` has to be the first thing in `main`, with all jobs of the program. In a
worker, it does the work and exits; otherwise it returns at once.

```moonbit nocheck
///|
async fn main {
  @parallel.serve([count_words])
  let counts = count_words.map(texts, setup="the")
  ...
}
```

`map` returns an array with an `Ok` for each item, or an `Err` with the
`ItemFailure`, in the order of the items. `each` calls a function with each of
them instead, as soon as those before it are done. With `ordered=false` it does
not wait for those: to show the progress, or to stop at the first match by
raising an error. Either way, one call ends before the next begins.

```moonbit check
///|
async test "count words" {
  let texts : ReadOnlyArray[String] = ["the cat and the dog", "a cat"]
  // With one worker, everything happens in this process.
  let counts = count_words.map(texts, setup="the", workers=1)
  debug_inspect(counts, content="[Ok(2), Ok(0)]")
}
```

## What to know

- The setup, the items and the outputs travel as JSON, so their types need
  `ToJson` and `FromJson`: `#derive(ToJson, @json.FromJson)`.
- A worker is a new process. It knows the setup and the item, not what the
  program has computed or changed before. The outer function can run more than
  once in all, and also in the program itself.
- An item goes to the next worker that is free. One that takes long delays only
  its own worker, but in `map` and an ordered `each` the outputs after it wait.
- When an item raises an error, its output is `Err(Raised(text))`. When it ends
  its worker, that is an `Err` too, and a new worker takes over. No item is tried
  again.
- There is one worker for each processor, or as many as `workers` says, but no
  more than items. Starting one takes some milliseconds; `min_items_per_worker`
  keeps a few quick items in one process.
- `workers` is no protection from crashes: the program does the work itself when
  one worker would be enough, as for a single item, or when none can be started.
  An item that ends its process then ends the program.
- On WebAssembly, workers run in `moonrun`, which has to be in the `PATH`. They
  do not get options that `moonrun` itself was given, such as `--stack-size`,
  and no `--policy`: one that lets a program start processes does not hold for
  its workers.
- When no worker can be started, the program does the work itself. So it does in
  a job that runs another job.
- A worker reads its items from standard input: a job must not read it. What it
  prints appears on the standard output of the program, in no particular order.
- Call `serve` once, with all jobs. Two of the same name, or using a job that it
  does not know, raise an error.
- More kinds of `ItemFailure` can come: a `match` needs a case for the others.

The checks run on Linux and macOS (`moon run tools/parallel_check.mbtx`), but not on
Windows.
