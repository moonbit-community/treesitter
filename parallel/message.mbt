// What the processes say to each other: one JSON value in each line, on the
// standard input and output of the worker.
//
//   worker: the greeting
//   parent: {"job": name, "setup": setup}
//   worker: the greeting, when it is ready
//   parent: an item                               (again and again)
//   worker: {"output": output} or {"error": text}
//
// The messages of a worker begin with a record separator, which JSON does not
// contain, to tell them from what the job prints.

///|
/// The only argument of a worker.
let worker_argument = "--parallel-worker"

///|
let separator = b"\x1e"

///|
/// What a worker says first. Other programs do not know it.
let greeting : Json = "moonbit-community/parallel 1"

///|
fn encode(message : Json) -> Bytes {
  @utf8.encode(message.stringify() + "\n")
}

///|
/// Numbers stay as they are written: a `Json` can be part of the values.
fn decode(line : BytesView) -> Json raise {
  @json.parse(@utf8.decode(line), preserve_number_repr=true)
}
