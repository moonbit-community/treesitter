fn demo(v: Vec<i32>, opt: Option<i32>, ptr: *const i32, flag: bool) -> bool {
    // ruleid: unsafe-block-audit
    let _val = unsafe { *ptr };

    // ruleid: panic-unwrap
    let _x = opt.unwrap();
    // ok: panic-unwrap
    let _y = opt.unwrap_or(0);

    // ruleid: len-equals-zero
    if v.len() == 0 {
        return false;
    }
    // ok: len-equals-zero
    if v.is_empty() {
        return false;
    }

    // ruleid: redundant-bool-if
    if flag { true } else { false }
}

fn tls_client(builder: Builder) {
    // ruleid: tls-accept-invalid-certs
    let _a = builder.danger_accept_invalid_certs(true);
    // ok: tls-accept-invalid-certs
    let _b = builder.danger_accept_invalid_certs(false);
}

fn raw_cast(x: u32) -> f32 {
    // ruleid: unsafe-block-audit
    unsafe {
        // ruleid: weak-transmute
        std::mem::transmute(x)
    }
}

fn safe_cast(x: u32) -> f32 {
    // ok: weak-transmute
    f32::from_bits(x)
}
