function check_empty(xs)
    # ruleid: length-equals-zero
    a = length(xs) == 0
    # ok: length-equals-zero
    b = isempty(xs)
    return a || b
end

function run_expr(expr)
    # ruleid: dynamic-eval
    eval(expr)
end

function flag(cond)
    # ruleid: redundant-ternary-bool
    x = cond ? true : false
    # ok: redundant-ternary-bool
    y = cond ? 1 : 0
    return (x, y)
end

function compare_vals(a, b)
    # ruleid: self-equality
    same = a == a
    # ok: self-equality
    diff = a == b
    return same && diff
end

function fetch()
    # ruleid: insecure-http-url
    download("http://example.com/data.csv", "out.csv")
    # ok: insecure-http-url
    download("https://example.com/data.csv", "out.csv")
end
