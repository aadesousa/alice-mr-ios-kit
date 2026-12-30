// Game controllers through Apple's GameController framework: Backbone, Xbox, PlayStation and other
// MFi pads all arrive as the same kind of gamepad. Serves the runtime as its input driver
// "gamecontroller", and the app's own screens.
#pragma once

#include <cstdint>
#include <string>

namespace rex {
class IModule;
}

namespace controllers {

// Buttons for the app's own screens. The left stick counts as the direction pad.
enum MenuButton : uint32_t {
  kUp = 1 << 0,
  kDown = 1 << 1,
  kLeft = 1 << 2,
  kRight = 1 << 3,
  kAccept = 1 << 4,  // A
  kCancel = 1 << 5,  // B
  kStart = 1 << 6,   // Menu
};

// Starts watching for controllers. Main thread, once.
void Start();

// Checks which controller is in use, and logs what it says. Main thread, once a frame.
void Refresh();

bool IsConnected();

// The name of the controller in use, empty without one.
std::string Name();

// The buttons that went down since the last call.
uint32_t TakeMenuPresses();

// Whether View and Menu have been held together for a second. True once per hold.
bool TakeSettingsHold();

// Whether the game sees the controller. Buttons still held when it gets the controller back count
// only once they have been released, so the press that closed a screen does nothing in the game.
void SetGameInput(bool enabled);

// The module with the input driver, to be registered with the runtime.
rex::IModule& InputModule();

}  // namespace controllers
