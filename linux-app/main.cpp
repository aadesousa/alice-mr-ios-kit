// Alice: Madness Returns in a window on Linux, to test the translated game without a phone.
// The iPhone app has its own program in ios-app/main.mm.

#include <rex/app/title_app.h>

#include "generated/default/alice_init.h"

// input_script.cpp: lets a test script press the buttons of a virtual controller.
void StartScriptedPad();
// test_stats.cpp: where its "stats:" lines get the count of late sound from.
void WatchAudio(const rex::apu::IAudioSystem& audio);

namespace {

class AliceOnLinux final : public rex::app::TitleApp {
 public:
  AliceOnLinux() : TitleApp("alice", kPPCImageConfig) {}

 protected:
  rex::Result<void> OnTitleLaunch(rex::kernel::TitleRuntime& game) override {
    StartScriptedPad();
    WatchAudio(GetAudio());
    return TitleApp::OnTitleLaunch(game);
  }
};

}  // namespace

REX_TITLE_APP(AliceOnLinux)
