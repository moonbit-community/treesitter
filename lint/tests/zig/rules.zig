const std = @import("std");

fn demo(opt: ?i32, raw: *anyopaque, a: i32, b: i32, flag: bool) !bool {
    // ruleid: catch-unreachable
    const v1 = mayFail() catch unreachable;
    // ok: catch-unreachable
    const v2 = try mayFail();
    _ = v1 + v2;

    // ruleid: unsafe-ptr-cast
    const p: *u32 = @ptrCast(@alignCast(raw));
    _ = p;

    // ruleid: self-comparison
    const same = a == a;
    // ok: self-comparison
    const diff = a == b;
    _ = same or diff;

    // ruleid: debug-print-leftover
    std.debug.print("value={}\n", .{a});

    // ruleid: orelse-unreachable
    const x = opt orelse unreachable;
    // ok: orelse-unreachable
    const y = opt orelse 0;
    _ = x + y;

    // ruleid: redundant-bool-if
    return if (flag) true else false;
}

fn mayFail() !i32 {
    return 1;
}
