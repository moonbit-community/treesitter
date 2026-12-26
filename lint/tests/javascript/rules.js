function handle(req, el) {
  // ruleid: dynamic-eval
  eval(req.body.expr);
  // ok: dynamic-eval
  eval("2 + 2");

  // ruleid: unsafe-innerhtml
  el.innerHTML = req.query.msg;
  // ok: unsafe-innerhtml
  el.innerHTML = "<span>ok</span>";

  // ruleid: duplicate-comparison
  if (req.id === req.id) {
    return;
  }
  // ok: duplicate-comparison
  if (req.id === req.expectedId) {
    return;
  }

  // ruleid: redundant-ternary
  const active = req.count > 0 ? true : false;
  // ok: redundant-ternary
  const label = req.count > 0 ? "some" : "none";

  // ruleid: weak-crypto-hash
  const h1 = crypto.createHash("md5");
  // ok: weak-crypto-hash
  const h2 = crypto.createHash("sha256");
  return [active, label, h1, h2];
}
