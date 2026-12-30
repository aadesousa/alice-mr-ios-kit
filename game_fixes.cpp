// Host code for Alice: Madness Returns, default.xex 0.0.0.2 (title 45410916, media 31C4B45C).
// Part of the iPhone app and of the Linux test build. alice_manifest.toml places the three
// functions that are called from the middle of translated functions.
//
// Three of the four fixes cure the same thing. On the console some loops poll with no pause but a
// processor hint or a Sleep(0). Translated, such a loop keeps one core fully busy: the phone gets
// hot and the threads that do real work get less time.

#include "alice_pch.h"

#include <chrono>
#include <thread>

#include <rex/kernel/object/kernel_thread.h>

namespace {

// The pause of a loop that polls. Call Next() each time the loop is about to look again.
//
// A wait starts cheap and gets lazier the longer it lasts:
//   up to kSpinFor      only the rest of the time slice is given away, so a short wait stays short;
//   up to kNapsFor      short naps;
//   after that          long naps, which cost a few percent of a core at most.
// The loop's own work between two calls takes microseconds. A longer gap therefore means the
// thread was doing something else, and the wait starts again from the cheap end.
class PollingPause {
 public:
  void Next() {
    const Clock::time_point now = Clock::now();
    if (!waiting_ || now - left_ > kFreshAfter) {
      waiting_ = true;
      began_ = now;
    }
    const Clock::duration waited = now - began_;
    // The runtime's own sleep, and its check, end the thread when the game is being shut down.
    // A plain sleep would leave a thread in such a loop running for ever.
    if (waited < kSpinFor) {
      rex::kernel::KernelThread::CheckStop();
      std::this_thread::yield();
    } else if (waited < kNapsFor) {
      rex::kernel::KernelThread::SleepFor(kShortNap);
    } else {
      rex::kernel::KernelThread::SleepFor(kLongNap);
    }
    left_ = Clock::now();
  }

  // The loop got what it waited for.
  void Over() { waiting_ = false; }

 private:
  using Clock = std::chrono::steady_clock;
  static constexpr Clock::duration kSpinFor = std::chrono::microseconds(250);
  static constexpr Clock::duration kNapsFor = std::chrono::milliseconds(3);
  static constexpr std::chrono::microseconds kShortNap{100};
  static constexpr std::chrono::microseconds kLongNap{900};
  static constexpr Clock::duration kFreshAfter = std::chrono::milliseconds(2);

  bool waiting_ = false;
  Clock::time_point began_{};
  Clock::time_point left_{};
};

}  // namespace

// 1. Direct3D waits for the GPU. The library calls sub_82B5BE88 in a loop; the answer in r3 is 1
// for "not yet" and 0 for "done". Its own pause is a row of no-operation instructions, of which
// nothing is left after translation.
REX_EXTERN(__imp__sub_82B5BE88);
REX_HOOK_RAW(sub_82B5BE88) {
  thread_local PollingPause pause;
  __imp__sub_82B5BE88(ctx, base);
  if (ctx.r3.u32 != 0) {
    pause.Next();
  } else {
    pause.Over();
  }
}

// 2. The rendering thread (sub_82418DA0) has an empty command queue and would call Sleep(0).
void AliceRenderThreadIdle() {
  thread_local PollingPause pause;
  pause.Next();
}

// 3. The notification thread (sub_82A4F860) sleeps 0 ms between two looks. Sixty looks a second
// are plenty.
void AliceNotificationPollSleep(PPCRegister& milliseconds) {
  milliseconds.u64 = 16;
}

// 4. While the game has rendering suspended, a Direct3D thread (sub_82B60FD0) presents the last
// frame again every 30 ms. The game suspends rendering during loads, yet its rendering thread goes
// on drawing, so two threads wrote into one command buffer and the picture broke after some loads
// (log: "ExecutePacketType0 overflow"; 5 of 30 starts of one map). With the flag word read as 0
// the thread never presents: 0 of 30. The host keeps the last picture on screen by itself.
void AliceKeepAlivePresent(PPCRegister& flags) {
  flags.u64 = 0;
}
