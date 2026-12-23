// Native helpers for the tree-sitter CLI port, for what neither MoonBit's core
// library nor its async library offers (stub.mbt says why for each of them):
// synchronous writes to file descriptors with Rust's `std::io` error reporting,
// blocking reads of files that the event loop cannot wait for,
// the `dot` process that receives graphs while the parser runs, and the
// account-database home directory (`std::env::home_dir`).

#if defined(__linux__) && !defined(_GNU_SOURCE)
#define _GNU_SOURCE
#endif

#include <moonbit.h>
#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <string.h>
#include <errno.h>
#ifdef _WIN32
#include <fcntl.h>
#include <io.h>
#include <windows.h>
#else
#include <unistd.h>
#include <fcntl.h>
#include <pwd.h>
#include <signal.h>
#include <spawn.h>
#endif

// Write all of `data[offset..offset+len]` to `fd` (`write_all` over a raw
// file descriptor). Returns 0 on success, the `errno` of the failing write,
// or -1 when a write wrote nothing (`ErrorKind::WriteZero`). As Rust's
// `StdoutRaw`/`StderrRaw` do, a closed standard stream (`EBADF`) swallows
// the output. C stdio output of the same stream (MoonBit's `println`) is
// flushed first so that both kinds of output stay in order.
MOONBIT_FFI_EXPORT
int32_t ts_cli_write(int32_t fd, moonbit_bytes_t data, int32_t offset, int32_t len) {
  if (fd == 1) {
    fflush(stdout);
  } else if (fd == 2) {
    fflush(stderr);
  }
  const char *p = (const char *)data + offset;
  size_t remaining = (size_t)len;
  while (remaining > 0) {
#ifdef _WIN32
    int n = _write(fd, p, (unsigned int)remaining);
#else
    ssize_t n = write(fd, p, remaining);
#endif
    if (n < 0) {
      if (errno == EINTR) {
        continue;
      }
      if (errno == EBADF && (fd == 1 || fd == 2)) {
        return 0;
      }
      return errno;
    }
    if (n == 0) {
      return -1;
    }
    p += n;
    remaining -= (size_t)n;
  }
  return 0;
}

// Open a file to read it: the descriptor or the negated `errno`.
MOONBIT_FFI_EXPORT
int32_t ts_cli_open(moonbit_bytes_t path) {
  int fd;
  do {
#ifdef _WIN32
    fd = _open((const char *)path, _O_RDONLY | _O_BINARY);
#else
    fd = open((const char *)path, O_RDONLY | O_CLOEXEC);
#endif
  } while (fd < 0 && errno == EINTR);
  return fd < 0 ? -errno : fd;
}

// Read into `buffer`: the number of bytes, 0 at the end of the file, or the
// negated `errno`.
MOONBIT_FFI_EXPORT
int32_t ts_cli_read(int32_t fd, uint8_t *buffer, int32_t len) {
  int32_t n;
  do {
#ifdef _WIN32
    n = _read(fd, buffer, (unsigned int)len);
#else
    n = (int32_t)read(fd, buffer, (size_t)len);
#endif
  } while (n < 0 && errno == EINTR);
  return n < 0 ? -errno : n;
}

// Start `dot -Tsvg` with its output going to `out_fd`, as `Command::spawn` of
// Rust's standard library does: the child gets an empty signal mask and the
// default `SIGPIPE` action, and its standard input is a pipe with blocking
// ends (`Stdio::piped()`). Returns the child's pid, with the write end of the
// pipe in `stdin_fd`, or the negated `errno`.
#ifndef _WIN32
extern char **environ;

MOONBIT_FFI_EXPORT
int32_t ts_cli_spawn_dot(int32_t out_fd, int32_t *stdin_fd) {
  int fds[2];
  if (pipe(fds) < 0) {
    return -errno;
  }
  fcntl(fds[0], F_SETFD, FD_CLOEXEC);
  fcntl(fds[1], F_SETFD, FD_CLOEXEC);
  char *argv[] = {"dot", "-Tsvg", NULL};
  pid_t pid = 0;
  sigset_t mask, defaults;
  sigemptyset(&mask);
  sigemptyset(&defaults);
  sigaddset(&defaults, SIGPIPE);
  posix_spawn_file_actions_t actions;
  posix_spawnattr_t attr;
  int err = posix_spawn_file_actions_init(&actions);
  if (err == 0) {
    err = posix_spawnattr_init(&attr);
    if (err == 0) {
      err = posix_spawnattr_setsigmask(&attr, &mask);
      if (err == 0) {
        err = posix_spawnattr_setsigdefault(&attr, &defaults);
      }
      if (err == 0) {
        err = posix_spawnattr_setflags(&attr, POSIX_SPAWN_SETSIGMASK | POSIX_SPAWN_SETSIGDEF);
      }
      if (err == 0) {
        err = posix_spawn_file_actions_adddup2(&actions, fds[0], 0);
      }
      if (err == 0) {
        err = posix_spawn_file_actions_adddup2(&actions, out_fd, 1);
      }
      if (err == 0) {
        err = posix_spawnp(&pid, argv[0], &actions, &attr, argv, environ);
      }
      posix_spawnattr_destroy(&attr);
    }
    posix_spawn_file_actions_destroy(&actions);
  }
  close(fds[0]);
  if (err != 0) {
    close(fds[1]);
    return -err;
  }
  *stdin_fd = fds[1];
  return (int32_t)pid;
}
#else
// `out_fd` is a `HANDLE` on Windows, where `dot` is not supported.
MOONBIT_FFI_EXPORT
int32_t ts_cli_spawn_dot(void *out_fd, int32_t *stdin_fd) {
  (void)out_fd;
  (void)stdin_fd;
  return -ENOSYS;
}
#endif

// The home directory of the current user in the account database
// (`getpwuid_r(getuid())`, the fallback of `std::env::home_dir`). The first
// byte of the result is 1 when the directory was found.
MOONBIT_FFI_EXPORT
moonbit_bytes_t ts_cli_passwd_home(void) {
#ifndef _WIN32
  long amt = sysconf(_SC_GETPW_R_SIZE_MAX);
  size_t size = amt < 0 ? 512 : (size_t)amt;
  char *buf = malloc(size);
  struct passwd pwd;
  struct passwd *result = NULL;
  int r = getpwuid_r(getuid(), &pwd, buf, size, &result);
  if (r == 0 && result != NULL && result->pw_dir != NULL) {
    size_t n = strlen(result->pw_dir);
    moonbit_bytes_t b = moonbit_make_bytes((int32_t)n + 1, 1);
    memcpy(b + 1, result->pw_dir, n);
    free(buf);
    return b;
  }
  free(buf);
#endif
  return moonbit_make_bytes(1, 0);
}
