import subprocess
import yaml


def run_cmd(cmd, raw, value):
    # ruleid: subprocess-shell-true
    subprocess.run(cmd, check=True, shell=True)
    # ok: subprocess-shell-true
    subprocess.run(["echo", cmd], check=True)

    # ruleid: unsafe-yaml-load
    cfg = yaml.load(raw)
    # ok: unsafe-yaml-load
    safe_cfg = yaml.safe_load(raw)

    # ruleid: dynamic-eval
    res = eval(raw)
    # ok: dynamic-eval
    const_res = eval("1 + 2")

    # ruleid: compare-none-with-eq
    if value == None:
        return None
    # ok: compare-none-with-eq
    if value is None:
        return None

    try:
        return (cfg, safe_cfg, res, const_res)
    # ruleid: bare-except-pass
    except:
        pass

    try:
        return value
    # ok: bare-except-pass
    except ValueError:
        return None
