<?php
function handle($ch, $raw, $secret) {
    // ruleid: dynamic-eval
    eval($raw);
    // ok: dynamic-eval
    eval("return 1;");

    // ruleid: unsafe-unserialize
    $obj = unserialize($raw);
    // ok: unsafe-unserialize
    $safe = json_decode($raw, true);

    // ruleid: curl-no-ssl-verify
    curl_setopt($ch, CURLOPT_SSL_VERIFYPEER, false);
    // ok: curl-no-ssl-verify
    curl_setopt($ch, CURLOPT_SSL_VERIFYPEER, true);

    // ruleid: weak-hash-md5
    $digest = md5($secret);
    // ok: weak-hash-md5
    $strong = hash('sha256', $secret);

    // ruleid: echoed-superglobal
    echo $_GET['name'];
    // ok: echoed-superglobal
    echo htmlspecialchars($_GET['name']);

    return [$obj, $safe, $digest, $strong];
}
