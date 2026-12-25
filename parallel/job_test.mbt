///|
suberror Odd {
  Odd(Int32)
}

///|
impl Show for Odd with fn output(self, logger) {
  let Odd(n) = self
  logger.write_string("\{n} is odd")
}

///|
let halves : @parallel.Job[Int32, Int32, Int32] = Job(name="halves", less => {
  item => {
    if item % 2 != 0 {
      raise Odd(item)
    }
    item / 2 - less
  }
})

///|
async test "one process, in order" {
  debug_inspect(
    halves.map([2, 4, 5, 6], setup=1, workers=1),
    content=(
      #|[Ok(0), Ok(1), Err(Raised("5 is odd")), Ok(2)]
    ),
  )
}

///|
async test "each output as soon as it is there" {
  let log = []
  let job : @parallel.Job[String, String, Int32] = Job(name="log", setup => {
    log.push("start \{setup}")
    item => {
      log.push("run \{item}")
      item.length()
    }
  })
  job.each(
    ["a", "bc"],
    (index, output) => log.push("\{index}: \{output.unwrap()}"),
    setup="s",
    workers=1,
  )
  debug_inspect(
    log,
    content=(
      #|["start s", "run a", "0: 1", "run bc", "1: 2"]
    ),
  )
}

///|
async test "nothing to do" {
  let job : @parallel.Job[Unit, Int32, Int32] = Job(name="nothing", _ => {
    fail("started")
  })
  assert_eq(job.map([], setup=(), workers=1).length(), 0)
}

///|
async test "an error in start or on_output ends everything" {
  let job : @parallel.Job[Unit, Int32, Int32] = Job(name="start", _ => {
    raise Odd(1)
  })
  assert_true(
    (Ok(job.map([1, 2], setup=(), workers=1)) catch { e => Err(e) })
    is Err(Odd(1)),
  )
  let mut seen = 0
  let result = Ok(
    halves.each(
      [2, 4],
      (_, _) => {
        seen += 1
        raise Odd(3)
      },
      setup=0,
      workers=1,
    ),
  ) catch {
    e => Err(e)
  }
  assert_true(result is Err(Odd(3)))
  assert_eq(seen, 1)
}

///|
async test "a job that is not served" {
  let message = try halves.map([2], setup=0) catch {
    Failure(message) => message
    error => "\{error}"
  } noraise {
    _ => "no error"
  }
  inspect(
    message,
    content="the job `halves` is not served: call `@parallel.serve` with it at the start of `main`",
  )
}

///|
async test "two jobs of the same name" {
  let other : @parallel.Job[Unit, String, String] = Job(name="halves", _ => {
    item => item
  })
  let message = try @parallel.serve([halves, other]) catch {
    Failure(message) => message
    error => "\{error}"
  } noraise {
    _ => "no error"
  }
  inspect(message, content="two jobs have the name `halves`")
}

///|
test "failures as text" {
  inspect(
    @parallel.ItemFailure::Exited(3),
    content="its process exited with status 3",
  )
  inspect(
    @parallel.ItemFailure::Killed(9),
    content="its process was ended by signal 9",
  )
  inspect(@parallel.ItemFailure::NoAnswer, content="its process gave no answer")
  inspect(@parallel.ItemFailure::Raised("a"), content="a")
}
