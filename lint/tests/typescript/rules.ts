function demo(raw: unknown, sanitizer: any, flag: boolean): string {
  // ruleid: avoid-as-any
  const unsafeVal = raw as any;
  // ok: avoid-as-any
  const safeVal = raw as string;

  // ruleid: identical-ternary-branches
  const same = flag ? safeVal : safeVal;
  // ok: identical-ternary-branches
  const diff = flag ? safeVal : "fallback";

  // ruleid: bypass-angular-sanitizer
  sanitizer.bypassSecurityTrustHtml(safeVal);
  // ok: bypass-angular-sanitizer
  sanitizer.sanitize(1, safeVal);

  // ruleid: jwt-in-localstorage
  localStorage.setItem("authToken", safeVal);
  // ok: jwt-in-localstorage
  localStorage.setItem("theme", "dark");

  // ruleid: redundant-boolean-ternary
  const ok = safeVal.length > 0 ? true : false;
  // ok: redundant-boolean-ternary
  const mode = safeVal.length > 0 ? "full" : "empty";

  return `${unsafeVal}${same}${diff}${ok}${mode}`;
}
