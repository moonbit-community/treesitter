// Native helpers for the tree-sitter CLI port, for what neither MoonBit's core
// library nor its async library offers (stub.mbt says why for each of them):
// synchronous writes to file descriptors with Rust's `std::io` error reporting,
// blocking reads of files that the event loop cannot wait for,
// the `dot` process that receives graphs while the parser runs, the
// account-database home directory (`std::env::home_dir`) and the macOS temporary
// directory, the execute bits of a file, the OS thread id shown in panic
// messages and the macOS default-browser launch of `webbrowser`.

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
#include <pthread.h>
#include <sys/stat.h>
#include <spawn.h>
#ifdef __linux__
#include <sys/syscall.h>
#endif
#endif
#ifdef __APPLE__
#include <dlfcn.h>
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

static moonbit_bytes_t ts_cli_bytes_of(const char *s, size_t n) {
  moonbit_bytes_t b = moonbit_make_bytes((int32_t)n, 0);
  memcpy(b, s, n);
  return b;
}

// The OS id of the calling thread, as Rust prints it in panic messages
// (`thread 'main' (<id>) panicked at ...`).
MOONBIT_FFI_EXPORT
uint64_t ts_cli_thread_id(void) {
#if defined(__APPLE__)
  uint64_t tid = 0;
  pthread_threadid_np(NULL, &tid);
  return tid;
#elif defined(__linux__)
  return (uint64_t)syscall(SYS_gettid);
#elif defined(_WIN32)
  return (uint64_t)GetCurrentThreadId();
#else
  return 0;
#endif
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

// The fallback of `std::env::temp_dir` on Apple platforms when `TMPDIR` is
// not set: `confstr(_CS_DARWIN_USER_TEMP_DIR)`, or `/tmp` when that fails.
// Elsewhere `/tmp`.
MOONBIT_FFI_EXPORT
moonbit_bytes_t ts_cli_default_temp_dir(void) {
#ifdef __APPLE__
  size_t len = confstr(_CS_DARWIN_USER_TEMP_DIR, NULL, 0);
  if (len > 1) {
    char *buf = (char *)malloc(len);
    if (buf != NULL) {
      size_t got = confstr(_CS_DARWIN_USER_TEMP_DIR, buf, len);
      if (got > 1 && got <= len) {
        moonbit_bytes_t result = moonbit_make_bytes((int32_t)(got - 1), 0);
        memcpy(result, buf, got - 1);
        free(buf);
        return result;
      }
      free(buf);
    }
  }
#endif
  moonbit_bytes_t result = moonbit_make_bytes(4, 0);
  memcpy(result, "/tmp", 4);
  return result;
}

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

// Whether `path` (NUL-terminated) is a regular file with an execute bit
// (`metadata.is_file() && metadata.permissions().mode() & 0o111 != 0`).
MOONBIT_FFI_EXPORT
int32_t ts_cli_is_executable_file(moonbit_bytes_t path) {
#ifndef _WIN32
  struct stat st;
  if (stat((const char *)path, &st) != 0) {
    return 0;
  }
  return S_ISREG(st.st_mode) && (st.st_mode & 0111) != 0;
#else
  (void)path;
  return 0;
#endif
}

// `webbrowser::open` on macOS: open `url` (NUL-terminated) with the
// application that handles `https://` URLs (falling back to Safari) through
// Launch Services, which `NSWorkspace` wraps. The frameworks are loaded at
// run time so that the executable does not link against them.
//
// Results: 0 = launched; 1 = browser not found; 2 = the URL could not be
// created; 3 = the launch failed (`ts_cli_macos_open_status` is the
// `OSStatus`, `ts_cli_macos_open_message` its description); 4 = Launch
// Services is not available. 16 is added when the default browser could
// not be determined and Safari was used instead.
static int32_t ts_cli_open_status = 0;
static char *ts_cli_open_message = NULL;

MOONBIT_FFI_EXPORT
int32_t ts_cli_macos_open(moonbit_bytes_t url) {
#ifdef __APPLE__
  typedef const void *CFTypeRef;
  typedef const void *CFAllocatorRef;
  typedef const void *CFURLRef;
  typedef const void *CFArrayRef;
  typedef const void *CFStringRef;
  typedef const void *CFErrorRef;
  typedef long CFIndex;
  typedef struct {
    CFIndex version;
    const void *retain;
    const void *release;
    const void *copyDescription;
    const void *equal;
  } CFArrayCallBacks;
#pragma pack(push, 2)
  typedef struct {
    CFURLRef appURL;
    CFArrayRef itemURLs;
    const void *passThruParams;
    uint32_t launchFlags;
    void *asyncRefCon;
  } LSLaunchURLSpec;
#pragma pack(pop)
  const uint32_t kCFStringEncodingUTF8 = 0x08000100;
  const uint32_t kLSRolesAll = 0xFFFFFFFF;

  static void *cf = NULL;
  static void *cs = NULL;
  if (!cf) {
    cf = dlopen("/System/Library/Frameworks/CoreFoundation.framework/CoreFoundation", RTLD_LAZY);
  }
  if (!cs) {
    cs = dlopen("/System/Library/Frameworks/CoreServices.framework/CoreServices", RTLD_LAZY);
  }
  if (!cf || !cs) {
    return 4;
  }
  CFURLRef (*CFURLCreateWithBytes)(CFAllocatorRef, const uint8_t *, CFIndex, uint32_t, CFURLRef) =
    dlsym(cf, "CFURLCreateWithBytes");
  CFArrayRef (*CFArrayCreate)(CFAllocatorRef, const void **, CFIndex, const CFArrayCallBacks *) =
    dlsym(cf, "CFArrayCreate");
  const void *(*CFArrayGetValueAtIndex)(CFArrayRef, CFIndex) = dlsym(cf, "CFArrayGetValueAtIndex");
  CFIndex (*CFArrayGetCount)(CFArrayRef) = dlsym(cf, "CFArrayGetCount");
  CFStringRef (*CFStringCreateWithCString)(CFAllocatorRef, const char *, uint32_t) =
    dlsym(cf, "CFStringCreateWithCString");
  CFTypeRef (*CFRetain)(CFTypeRef) = dlsym(cf, "CFRetain");
  void (*CFRelease)(CFTypeRef) = dlsym(cf, "CFRelease");
  CFErrorRef (*CFErrorCreate)(CFAllocatorRef, CFStringRef, CFIndex, const void *) =
    dlsym(cf, "CFErrorCreate");
  CFStringRef (*CFErrorCopyDescription)(CFErrorRef) = dlsym(cf, "CFErrorCopyDescription");
  CFIndex (*CFStringGetLength)(CFStringRef) = dlsym(cf, "CFStringGetLength");
  CFIndex (*CFStringGetMaximumSizeForEncoding)(CFIndex, uint32_t) =
    dlsym(cf, "CFStringGetMaximumSizeForEncoding");
  unsigned char (*CFStringGetCString)(CFStringRef, char *, CFIndex, uint32_t) =
    dlsym(cf, "CFStringGetCString");
  const CFArrayCallBacks *kCFTypeArrayCallBacks = dlsym(cf, "kCFTypeArrayCallBacks");
  const CFStringRef *kCFErrorDomainOSStatus = dlsym(cf, "kCFErrorDomainOSStatus");
  CFURLRef (*LSCopyDefaultApplicationURLForURL)(CFURLRef, uint32_t, CFErrorRef *) =
    dlsym(cs, "LSCopyDefaultApplicationURLForURL");
  CFArrayRef (*LSCopyApplicationURLsForBundleIdentifier)(CFStringRef, CFErrorRef *) =
    dlsym(cs, "LSCopyApplicationURLsForBundleIdentifier");
  int32_t (*LSOpenFromURLSpec)(const LSLaunchURLSpec *, CFURLRef *) = dlsym(cs, "LSOpenFromURLSpec");
  if (!CFURLCreateWithBytes || !CFArrayCreate || !CFArrayGetValueAtIndex || !CFArrayGetCount ||
      !CFStringCreateWithCString || !CFRetain || !CFRelease || !CFErrorCreate ||
      !CFErrorCopyDescription || !CFStringGetLength || !CFStringGetMaximumSizeForEncoding ||
      !CFStringGetCString || !kCFTypeArrayCallBacks || !kCFErrorDomainOSStatus ||
      !LSCopyDefaultApplicationURLForURL || !LSCopyApplicationURLsForBundleIdentifier ||
      !LSOpenFromURLSpec) {
    return 4;
  }

  int32_t flags = 0;
  // resolve_default_browser
  CFURLRef app_url = NULL;
  CFURLRef https = CFURLCreateWithBytes(NULL, (const uint8_t *)"https://", 8, kCFStringEncodingUTF8, NULL);
  if (https) {
    app_url = LSCopyDefaultApplicationURLForURL(https, kLSRolesAll, NULL);
    CFRelease(https);
  }
  if (!app_url) {
    flags = 16;
    CFStringRef safari = CFStringCreateWithCString(NULL, "com.apple.Safari", kCFStringEncodingUTF8);
    if (safari) {
      CFArrayRef apps = LSCopyApplicationURLsForBundleIdentifier(safari, NULL);
      if (apps) {
        if (CFArrayGetCount(apps) > 0) {
          app_url = CFRetain(CFArrayGetValueAtIndex(apps, 0));
        }
        CFRelease(apps);
      }
      CFRelease(safari);
    }
  }
  if (!app_url) {
    return flags | 1;
  }

  size_t url_len = strlen((const char *)url);
  CFURLRef target = CFURLCreateWithBytes(NULL, (const uint8_t *)url, (CFIndex)url_len, kCFStringEncodingUTF8, NULL);
  if (!target) {
    CFRelease(app_url);
    return flags | 2;
  }
  const void *items[1] = {target};
  CFArrayRef urls = CFArrayCreate(NULL, items, 1, kCFTypeArrayCallBacks);
  // kLSLaunchDefaults, as `NSWorkspaceLaunchOptions::Default`.
  LSLaunchURLSpec spec = {app_url, urls, NULL, 0x00000001, NULL};
  int32_t status = LSOpenFromURLSpec(&spec, NULL);
  CFRelease(urls);
  CFRelease(target);
  CFRelease(app_url);
  if (status == 0) {
    return flags;
  }
  ts_cli_open_status = status;
  free(ts_cli_open_message);
  ts_cli_open_message = NULL;
  CFErrorRef error = CFErrorCreate(NULL, *kCFErrorDomainOSStatus, status, NULL);
  if (error) {
    CFStringRef description = CFErrorCopyDescription(error);
    if (description) {
      CFIndex size = CFStringGetMaximumSizeForEncoding(CFStringGetLength(description), kCFStringEncodingUTF8) + 1;
      ts_cli_open_message = malloc((size_t)size);
      if (ts_cli_open_message && !CFStringGetCString(description, ts_cli_open_message, size, kCFStringEncodingUTF8)) {
        ts_cli_open_message[0] = 0;
      }
      CFRelease(description);
    }
    CFRelease(error);
  }
  return flags | 3;
#else
  (void)url;
  return 4;
#endif
}

MOONBIT_FFI_EXPORT
int32_t ts_cli_macos_open_status(void) {
  return ts_cli_open_status;
}

MOONBIT_FFI_EXPORT
moonbit_bytes_t ts_cli_macos_open_message(void) {
  const char *s = ts_cli_open_message ? ts_cli_open_message : "";
  return ts_cli_bytes_of(s, strlen(s));
}
