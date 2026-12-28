// Runs the Patricia chess engine inside the app.
//
// Patricia is a console program: it reads commands from stdin and prints
// replies to stdout. An app has neither to spare, so the few functions the
// engine uses for that are replaced here with a queue and a callback. See
// README.md for the list of edits made to the engine's own files.
#include <pthread.h>

#include <condition_variable>
#include <cstdarg>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <deque>
#include <functional>
#include <memory>
#include <mutex>
#include <stdexcept>
#include <string>
#include <thread>
#include <utility>

#define ROK_EXPORT extern "C" __attribute__((visibility("default"))) __attribute__((used))

typedef void (*RokLineCallback)(char *line);

namespace {
std::mutex g_in_mutex;
std::condition_variable g_in_ready;
std::deque<std::string> g_in;

std::mutex g_out_mutex;
std::string g_partial;
RokLineCallback g_callback = nullptr;
bool g_running = false;
}  // namespace

static bool rok_read_line(std::string &line) {
  std::unique_lock<std::mutex> lock(g_in_mutex);
  g_in_ready.wait(lock, [] { return !g_in.empty(); });
  line = std::move(g_in.front());
  g_in.pop_front();
  return true;
}

// Whole lines go to Dart, which frees each one with rok_engine_free.
static int rok_printf(const char *format, ...) {
  va_list args, again;
  va_start(args, format);
  va_copy(again, args);
  const int size = vsnprintf(nullptr, 0, format, args);
  va_end(args);
  if (size < 0) {
    va_end(again);
    return size;
  }
  std::string text(static_cast<size_t>(size) + 1, '\0');
  vsnprintf(&text[0], text.size(), format, again);
  va_end(again);
  text.pop_back();

  std::lock_guard<std::mutex> lock(g_out_mutex);
  g_partial += text;
  size_t end;
  while ((end = g_partial.find('\n')) != std::string::npos) {
    const std::string line = g_partial.substr(0, end);
    g_partial.erase(0, end + 1);
    if (g_callback != nullptr && !line.empty()) g_callback(strdup(line.c_str()));
  }
  return size;
}

// The engine exits the process on a position it cannot read. Thrown instead,
// and caught by the command loop, it costs one search rather than the app.
[[noreturn]] static void rok_fatal() {
  throw std::runtime_error("unreadable position");
}

// Apple gives a secondary thread 512 KB of stack, which a deep search can
// outgrow. std::thread has no way to ask for more.
class RokThread {
 public:
  RokThread() = default;
  template <class F, class... A>
  explicit RokThread(F &&function, A &&...args) {
    auto *work = new std::function<void()>(
        std::bind(std::forward<F>(function), std::forward<A>(args)...));
    pthread_attr_t attributes;
    pthread_attr_init(&attributes);
    pthread_attr_setstacksize(&attributes, 8 * 1024 * 1024);
    joinable_ = pthread_create(&thread_, &attributes, run, work) == 0;
    pthread_attr_destroy(&attributes);
    if (!joinable_) delete work;
  }
  RokThread(RokThread &&other) noexcept { *this = std::move(other); }
  RokThread &operator=(RokThread &&other) noexcept {
    thread_ = other.thread_;
    joinable_ = std::exchange(other.joinable_, false);
    return *this;
  }
  bool joinable() const { return joinable_; }
  void join() {
    pthread_join(thread_, nullptr);
    joinable_ = false;
  }
  void detach() {
    pthread_detach(thread_);
    joinable_ = false;
  }

 private:
  static void *run(void *raw) {
    std::unique_ptr<std::function<void()>> work(
        static_cast<std::function<void()> *>(raw));
    (*work)();
    return nullptr;
  }
  pthread_t thread_{};
  bool joinable_ = false;
};

#define printf rok_printf
#include "engine/search.h"
#include "engine/uci.h"
#undef printf

static void engine_main() {
  static Position position;
  static std::unique_ptr<ThreadInfo> thread_info = std::make_unique<ThreadInfo>();
  init_LMR();
  init_bbs();
  for (;;) {
    try {
      uci(*thread_info, position);
    } catch (const std::exception &) {
      rok_printf("info string unreadable position\n");
    }
  }
}

// Safe to call again: a hot restart gives the running engine a new listener.
ROK_EXPORT void rok_engine_start(RokLineCallback callback) {
  std::lock_guard<std::mutex> lock(g_out_mutex);
  g_callback = callback;
  if (g_running) return;
  g_running = true;
  RokThread(engine_main).detach();
}

ROK_EXPORT void rok_engine_send(const char *command) {
  // `quit` would end the process, and nothing in the app wants that.
  if (strncmp(command, "quit", 4) == 0) return;
  {
    std::lock_guard<std::mutex> lock(g_in_mutex);
    g_in.emplace_back(command);
  }
  g_in_ready.notify_one();
}

ROK_EXPORT void rok_engine_free(char *line) { free(line); }
