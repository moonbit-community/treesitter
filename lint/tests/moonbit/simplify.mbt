///|
fn first(items : Array[Int]) -> Int? {
  // ruleid: length-compared-with-zero
  if items.length() == 0 {
    return None
  }
  // ok: length-compared-with-zero
  if items.is_empty() || items.length() == 1 {
    return None
  }
  Some(items[0])
}

///|
fn both(a : Bool, b : Bool) -> Bool {
  // ruleid: compare-with-bool
  let x = a == true
  // ok: compare-with-bool
  let y = a == b
  // ruleid: condition-as-value
  if x && y { true } else { false }
}

///|
fn quiet() -> Unit {
  // ruleid: ignored-error
  try run() catch {
    Failure(_) => log("failed")
    _ => ()
  }
  // ok: ignored-error
  run() catch {
    Failure(_) => ()
  }
}
