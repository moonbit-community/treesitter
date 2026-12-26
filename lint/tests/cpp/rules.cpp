#include <cstdio>
#include <cstdlib>
#include <memory>
#include <vector>

void run_cmd(const char* cmd) {
  // ruleid: dangerous-system-call
  std::system(cmd);
  // ruleid: dangerous-system-call
  system(cmd);
}

void alloc_demo() {
  // ruleid: raw-new-without-smart-ptr
  auto* p = new int(42);
  delete p;
  // ok: raw-new-without-smart-ptr
  auto q = std::make_unique<int>(42);
}

bool check_vec(const std::vector<int>& v, int a, int b) {
  // ruleid: size-equals-zero
  if (v.size() == 0) {
    return true;
  }
  // ok: size-equals-zero
  if (v.empty()) {
    return true;
  }
  // ruleid: self-comparison
  bool same = a == a;
  // ok: self-comparison
  bool diff = a == b;
  return same || diff;
}

void catch_demo() {
  try {
    throw 1;
  // ruleid: empty-catch-block
  } catch (const std::exception& e) {}

  try {
    throw 1;
  // ok: empty-catch-block
  } catch (const std::exception& e) {
    std::puts("error");
  }
}

void format_demo(char* buf, const char* s) {
  // ruleid: unsafe-sprintf
  std::sprintf(buf, "%s", s);
  // ok: unsafe-sprintf
  std::snprintf(buf, 64, "%s", s);
}
