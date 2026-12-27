///|
struct Record {
  label : String
  secret : String
}

///|
fn basic_flow() -> Unit {
  let mut data = read_secret()
  // ruleid: secret-to-publish
  publish(data)
  data = "clean"
  // ok: secret-to-publish
  publish(data)
  let clean = redact(read_secret())
  // ok: secret-to-publish
  publish(clean)
}

///|
fn guard_flow() -> Unit {
  let secret = read_secret()
  guard is_safe(secret) else {
    // ruleid: secret-to-publish
    publish(secret)
    return
  }
  // ok: secret-to-publish
  publish(secret)
}

///|
fn cascade_flow() -> Unit {
  let secret = read_secret()
  let buf = StringBuilder()
  let alias_buf = buf
  buf..write_string("prefix:")..write_string(secret)
  // ruleid: secret-to-publish
  publish(alias_buf.to_string())
}

///|
fn struct_flow() -> Unit {
  let rec = Record::{ label: "public", secret: read_secret() }
  // ok: secret-to-publish
  publish(rec.label)
  // ruleid: secret-to-publish
  publish(rec.secret)
}
