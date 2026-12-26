local function run(cmd, src, x, y, fn, env)
  -- ruleid: dynamic-os-execute
  os.execute(cmd)
  -- ok: dynamic-os-execute
  os.execute("date")

  -- ruleid: dynamic-io-popen
  local p = io.popen(cmd, "r")
  -- ok: dynamic-io-popen
  local p2 = io.popen("uname", "r")

  -- ruleid: deprecated-loadstring
  local f1 = loadstring(src)
  -- ok: deprecated-loadstring
  local f2 = load(src)

  -- ruleid: duplicate-comparison
  if x == x then
    return nil
  end
  -- ok: duplicate-comparison
  if x == y then
    return nil
  end

  -- ruleid: debug-setfenv
  debug.setfenv(fn, env)
  -- ok: debug-setfenv
  debug.traceback()

  return p, p2, f1, f2
end
