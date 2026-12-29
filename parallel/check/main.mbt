// The checks that need real workers, which tests cannot start: they are not a
// program with a `main` of its own. Run them with
//
//   moon run tools/parallel_check.mbtx

///|
#derive(ToJson, @json.FromJson)
priv struct Setup {
  factor : Int32
  /// Raise an error in a worker instead of starting.
  broken : Bool
}

///|
#derive(ToJson, @json.FromJson)
priv enum Item {
  Times(Int32)
  Slow(Int32)
  Text(String)
  /// Print a line, in the way that is written out only at the end.
  Print(String)
  /// Write at once, without the end of a line.
  Write(String)
  Raise
  Exit(Int32)
  /// Be killed by signal 9.
  Kill
  /// Another job, inside of this one.
  Nested
}

///|
/// The parent has more arguments, or none.
fn in_worker() -> Bool {
  @env.args() is [_, "--parallel-worker"]
}

///|
let job : @parallel.Job[Setup, Item, String] = Job(name="check", setup => {
  if setup.broken && in_worker() {
    fail("as asked")
  }
  item => {
    match item {
      Times(n) => "\{n * setup.factor}"
      Slow(n) => {
        @async.sleep(200)
        "\{n * setup.factor}"
      }
      Text(text) => text
      Print(text) => {
        println(text)
        "printed"
      }
      Write(text) => {
        @stdio.stdout.text.write(text)
        "written"
      }
      Raise => fail("no")
      Exit(status) => @env.exit(status)
      Kill => {
        ignore(@process.run("sh", ["-c", "kill -9 $PPID"]))
        "still here"
      }
      Nested => @debug.to_string(job_inside.map([1, 2, 3], setup=()))
    }
  }
})

///|
let job_inside : @parallel.Job[Unit, Int32, Bool] = Job(name="inside", _ => {
  item => item > 1 && in_worker()
})

///|
/// Not given to `serve`, but another job of the same name is.
let forgotten : @parallel.Job[Unit, Int32, Int32] = Job(name="inside", _ => {
  item => item
})

///|
/// How many files, pipes among them, this process has open.
async fn open_files() -> Int32 {
  let count = "if [ -d /proc/$PPID/fd ]; then ls /proc/$PPID/fd; else lsof -p $PPID; fi | wc -l"
  let result = @process.run("sh", ["-c", count], stdout=Collect)
  @string.parse_int(result.stdout_text().trim())
}

///|
fn main {
  @parallel.serve([job, job_inside])
  let setup = { factor: 3, broken: false, }

  // More items than workers, slow ones among them: the order stays.
  let items = Array::makei(200, n => {
    if n % 50 == 0 {
      Slow(n)
    } else {
      Times(n)
    }
  })
  let expected = Array::makei(200, n => Ok("\{n * 3}"))
  for workers in [1, 2, 7, 20] {
    guard job.map(items, setup~, workers~) == expected else {
      abort("\{workers} workers")
    }
  }
  guard job.map(items, setup~) == expected else { abort("default") }
  guard job.map(items[:9], setup~, workers=1000) == expected[:9].to_owned() else {
    abort("more workers than items")
  }
  guard job.map([], setup~) == [] else { abort("nothing") }

  // As soon as they are done: the slow ones let others pass.
  let order = []
  job.each(
    items,
    (index, output) => {
      guard output == expected[index] else { abort("ordered=false: \{index}") }
      order.push(index)
    },
    setup~,
    workers=4,
    ordered=false,
  )
  let all = Array::makei(200, n => n)
  guard order != all else { abort("ordered=false: in order") }
  order.sort()
  guard order == all else { abort("ordered=false: not each one once") }

  // At the same time: one after the other, they would take 6 s.
  let start = @async.now()
  ignore(job.map(Array::make(30, Slow(1)), setup~, workers=10))
  guard @async.now() - start < 4_000L else { abort("not at the same time") }

  // One that fails costs its own output only.
  let outputs = job.map(
    [Times(1), Raise, Exit(3), Times(2), Exit(0), Kill, Times(3)],
    setup~,
    workers=2,
  )
  guard outputs
    is [
      Ok("3"),
      Err(Raised(message)),
      Err(Exited(3)),
      Ok("6"),
      Err(NoAnswer),
      Err(Killed(9)),
      Ok("9"),
    ] &&
    message.contains("no") else {
    abort(@debug.to_string(outputs))
  }

  // Large values, and every kind of character.
  let text = "\u{0}\u{1e}\n\r\"\\é😀" + "x".repeat(1_000_000)
  guard job.map([Text(text), Text("")], setup~, workers=2) == [Ok(text), Ok("")] else {
    abort("text")
  }

  // Workers do not start workers of their own.
  guard job.map([Nested, Nested], setup~, workers=2) is [Ok(first), Ok(second)] &&
    first == second &&
    first.contains("true") else {
    abort("nested")
  }

  // Without workers, this process does the work.
  guard job.map(items, setup={ ..setup, broken: true, }, workers=2) == expected else {
    abort("broken")
  }

  // An error in `on_output` ends the workers and everything.
  let mut seen = 0
  let result = Ok(
    job.each(
      items,
      (_, _) => {
        seen += 1
        if seen == 3 {
          fail("enough")
        }
      },
      setup~,
      workers=4,
    ),
  ) catch {
    e => Err(e)
  }
  guard result is Err(_) && seen == 3 else { abort("on_output: \{seen}") }

  // Jobs that end early leave no pipes open: these have 160 of them.
  let before = open_files()
  for _ in 0..<10 {
    job.each(items, (_, _) => fail("enough"), setup~, workers=4) catch {
      _ => ()
    }
    @async.with_timeout_opt(100, () => {
      job.map(Array::make(100, Slow(1)), setup~, workers=4)
    })
    |> ignore
  }
  let after = open_files()
  guard after < before + 20 else {
    abort("open files: \{before} before, \{after} after")
  }

  // A job that `serve` does not know, and calling it again.
  guard (Ok(forgotten.map([1, 2], setup=())) catch { e => Err(e) })
    is Err(Failure(message)) &&
    message.contains("`inside` is not served") else {
    abort("forgotten")
  }
  guard (Ok(@parallel.serve([forgotten])) catch { e => Err(e) })
    is Err(Failure(message)) &&
    message.contains("again") else {
    abort("serve again")
  }

  // What a job prints appears once. The script that runs this looks for it.
  ignore(
    job.map([Print("a line"), Write("no end"), Times(1)], setup~, workers=2),
  )
  println("")
  println("parallel check passed")
}
