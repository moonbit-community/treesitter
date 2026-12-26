def process(payload, http, items)
  # ruleid: unsafe-yaml-load
  cfg = YAML.load(payload)
  # ok: unsafe-yaml-load
  static_cfg = YAML.load("key: value")

  # ruleid: unsafe-marshal-load
  obj = Marshal.load(payload)
  # ok: unsafe-marshal-load
  ok_obj = JSON.parse(payload)

  # ruleid: dynamic-eval
  eval(payload)
  # ok: dynamic-eval
  eval("1 + 1")

  # ruleid: ssl-verify-none
  http.verify_mode = OpenSSL::SSL::VERIFY_NONE
  # ok: ssl-verify-none
  http.verify_mode = OpenSSL::SSL::VERIFY_PEER

  # ruleid: redundant-length-zero
  if items.length == 0
    return nil
  end
  # ok: redundant-length-zero
  if items.empty?
    return nil
  end

  [cfg, static_cfg, obj, ok_obj]
end
