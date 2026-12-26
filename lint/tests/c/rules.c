#include <stdio.h>
#include <stdlib.h>
#include <string.h>

void read_input(char *buf, size_t n) {
  // ruleid: banned-gets
  gets(buf);
  // ok: banned-gets
  fgets(buf, n, stdin);
}

void copy_text(char *dst, const char *src, size_t n) {
  // ruleid: unsafe-strcpy
  strcpy(dst, src);
  // ruleid: unsafe-strcpy
  strcat(dst, src);
  // ok: unsafe-strcpy
  strncpy(dst, src, n);
}

void cleanup_bad(char *p) {
  // ruleid: double-free
  free(p);
  puts("done");
  free(p);
}

void cleanup_ok(char *p) {
  // ok: double-free
  free(p);
  p = malloc(16);
  free(p);
}

void log_msg(const char *msg) {
  // ruleid: format-string-printf
  printf(msg);
  // ok: format-string-printf
  printf("hello\n");
}

int checks(int a, int b) {
  // ruleid: self-comparison
  int same = a == a;
  // ok: self-comparison
  int diff = a == b;
  // ruleid: redundant-ternary-bool
  return same ? 1 : 0;
}
