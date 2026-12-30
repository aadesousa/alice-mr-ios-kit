# Where everything comes from

Written for the first public version of this kit, December 2026.

## In this repository

| Part | Origin | Licence |
| --- | --- | --- |
| All code, scripts and documents except the rows below | written for this port | MIT ([LICENSE](LICENSE)) |
| The files listed under [What comes from, or resembles, the work of ibuhs](#what-comes-from-or-resembles-the-work-of-ibuhs) | written again for this port after work of ibuhs | MIT for our own part only. **For whatever in them is ibuhs's there is no licence** |
| `ios-app/icons/*.png` | drawn by `ios-app/icon.py`; an own drawing, no game art | MIT |
| `third-party/ReXGlue-LICENSE` | the file `LICENSE` of ReXGlue 0.13.1, unchanged. It is here because the app uses ReXGlue, the build copies it into the app, and `linux-app/CMakeLists.txt` follows the project file that `rexglue init` writes | BSD 3-Clause |
| `third-party/XeniOS-LICENSE` | the licence text of Xenia, which XeniOS carries, unchanged. The build copies it into the app, which contains XeniOS's Metal renderer | BSD 3-Clause |
| Facts in `alice_manifest.toml`, `disc-manifest.json`, `game_fixes.cpp` | found for this port. The files hold facts about the game's program (identifiers, a checksum, ten addresses) and describe in words what four of its functions do. No game code and no disassembly | as in the row above for these files |

Not in this repository, at any time: game files, the translated game program, disassembly, the app.

This repository was started as one fresh commit. The private repository in which the port was developed is not its history.

## What comes from, or resembles, the work of ibuhs

The port was begun in December 2026 with the public iPhone ports of [ibuhs](https://github.com/ibuhs) as models:
[BatmanACiOS](https://github.com/ibuhs/BatmanACiOS) and [SpecOpsiOS](https://github.com/ibuhs/SpecOpsiOS), and later
[ac3ios](https://github.com/ibuhs/ac3ios). Its first versions contained files copied or adapted from them.

**Those repositories state no licence.** We [asked for one](https://github.com/ibuhs/BatmanACiOS/issues/1) on 25 December 2026 and have had no
answer. We have no permission. **If ibuhs asks, this material, or the whole kit, will be taken down.**

No file in this kit is a plain copy of a file from those repositories, except the two licence texts, which belong to ReXGlue and Xenia.
Every file that had been copied or adapted was removed or written again, in this way: one side read ibuhs's code and described what each
file must do; another side, which opened neither those repositories nor the old files, wrote the files again from that description, from
this port's own files and from public documentation. Both sides were AI agents (Claude) in separate sessions, working for the repository's
owner; nearly all code here was written that way.

A later review found that this was not enough to call the result independent: the description had followed the originals closely, so
some new files came out with the same shape. A second, stricter rewrite was begun but never finished or tested, and is not in this kit.

| Rewritten file | What the review said |
| --- | --- |
| `ios-app/cpu_log.h`, `ios-app/metal_options.h`, `ios-app/gpu_hold.mm`, `ios-app/remoteio.mm`, `ios-app/Info.plist.in`, `ios-app/CMakeLists.txt`, `ios-cpu/CMakeLists.txt`, `game_fixes.cpp`, `linux-app/input_script.cpp` | **still resembles the original** as a whole: structure, order of steps, choice of values or wording |
| `ios-app/main.mm` (the part that runs the game), `ios-app/overlay_view.mm` (the cover and note about shaders), `ios-app/gpu_hold.h` (the comment at the top) | **still resembles the original** in that part |
| `ios-app/controllers.mm`, `ios-app/metal_driver.h`, `linux-app/test_stats.cpp`, `stage.py` | small places |
| `ios-app/overlay_view.h`, `ios-app/disc_check.cpp`, `tools/check_disc.py`, `tools/package_ipa.py`, `alice_manifest.toml`, `disc-manifest.json`, `linux-app/main.cpp`, `linux-app/CMakeLists.txt` | rewritten from descriptions of ibuhs's files; not sent back by the review |

Also theirs, or following theirs:

- **The idea and the general layout of the project**: a manifest, a disc description, a staging script, an app folder and a folder for
  the translated code, and the names of several of these files, build variables and targets.
- **Names that the prebuilt iOS runtime fixes**, listed in the last section. The app must use them to work with that runtime.
- **The dependency itself:** the build needs an iOS runtime, and the only one we know is ibuhs's. It is not in this kit.

### Counting shared lines

Each file was compared with all text files of the three repositories (`BatmanACiOS` at `f3aedea`, `SpecOpsiOS` at `d7347ee`, `ac3ios` at
`eca23a9`; 211 files): how many of our lines of more than 12 characters also occur anywhere in them, spacing ignored. Generic lines such
as includes count too, so a small number is expected even for unrelated code. Rewritten code is not found by such a count, so the count
shows only that nothing is a plain copy; it says nothing against the resemblance described above. For files above 15% the shared lines were read.

| File | Shared lines | What the shared lines are |
| --- | --- | --- |
| alice_manifest.toml | 15% (4 of 27) | |
| disc-manifest.json | 0% (0 of 5) | |
| game_fixes.cpp | 5% (3 of 65) | |
| stage.py | 6% (4 of 70) | |
| ios-app/CMakeLists.txt | 3% (4 of 123) | |
| ios-app/Info.plist.in | 18% (6 of 33) | the three header lines of every property list and three of Apple's key names |
| ios-app/controllers.h | 10% (3 of 29) | |
| ios-app/controllers.mm | 15% (26 of 174) | |
| ios-app/cpu_log.h | 10% (7 of 71) | |
| ios-app/disc_check.cpp | 7% (14 of 210) | |
| ios-app/disc_check.h | 12% (2 of 16) | |
| ios-app/gpu_hold.h | 6% (1 of 16) | |
| ios-app/gpu_hold.mm | 11% (6 of 53) | |
| ios-app/icon.py | 6% (2 of 31) | |
| ios-app/main.mm | 13% (20 of 158) | |
| ios-app/menu_list.h | 5% (1 of 19) | |
| ios-app/menu_list.mm | 4% (5 of 140) | |
| ios-app/metal_driver.h | 13% (4 of 30) | |
| ios-app/metal_options.h | 10% (2 of 21) | |
| ios-app/overlay_view.h | 30% (3 of 10) | the UIKit import and the two lines that declare `rex::gpu::IGraphicsSystem` |
| ios-app/overlay_view.mm | 10% (27 of 269) | |
| ios-app/pad_input.h | 8% (13 of 171) | |
| ios-app/preferences.h | 5% (1 of 19) | |
| ios-app/remoteio.mm | 17% (42 of 241) | 21 include lines; 21 lines fixed by ReXGlue's driver and module interfaces (the `override` lines, the driver's two names, `REX_MODULE_SERVES`, `FindModuleInterface`) or by Apple's API |
| ios-app/start_screen.h | 17% (1 of 6) | `#include <string>` |
| ios-app/start_screen.mm | 5% (9 of 176) | |
| ios-app/vibration.h | 7% (1 of 15) | |
| ios-app/vibration.mm | 6% (8 of 145) | |
| ios-cpu/CMakeLists.txt | 9% (4 of 46) | |
| linux-app/CMakeLists.txt | 21% (4 of 19) | `cmake_minimum_required`, the two C++ standard lines and `find_package(rexglue 0.13.1 ...)`, as in the file `rexglue init` writes |
| linux-app/input_script.cpp | 9% (16 of 177) | |
| linux-app/main.cpp | 7% (1 of 15) | |
| linux-app/stall_thread.py | 8% (3 of 37) | |
| linux-app/test_stats.cpp | 14% (7 of 49) | |
| linux-app/Dockerfile, build.sh, run.sh, shot.sh | 0% | |
| tests/pad_input_test.cpp | 4% (4 of 109) | |
| tests/run.sh | 0% (0 of 9) | |
| tools/build_ios.sh | 1% (1 of 71) | |
| tools/check_disc.py | 4% (4 of 111) | |
| tools/check_ios_constants.py | 12% (2 of 16) | |
| tools/codegen.sh, tools/fetch.sh | 0% | |
| tools/disc_check_main.cpp | 38% (3 of 8) | `#include <cstdio>`, the line of `main` and a loop over its arguments |
| tools/package_ipa.py | 10% (10 of 101) | |
| third-party/ReXGlue-LICENSE, third-party/XeniOS-LICENSE | 100% | licence texts of ReXGlue and Xenia, which their repositories carry too; ours are the same bytes as the official files |

## What the build downloads (not in this repository)

| Download | From | Licence | Used for |
| --- | --- | --- | --- |
| ReXGlue SDK 0.13.1 for Linux x86-64 (`ea928eee...003162c`) or for the Mac (`95f16657...c03578`) | ReXGlue's release page, `github.com/rexglue/rexglue-sdk`, tag `v0.13.1` | BSD 3-Clause; the libraries inside it under their own licences, texts in its `licenses` folder | the translator (`bin/rexglue`), headers, CMake files |
| `toolchain.tar.gz` (`aa88899b...2f8713`), only with `--download-runtime` | `github.com/ibuhs/ac3ios`, commit `eca23a9` | mixed, see below | the runtime libraries and the Metal driver that go into the app |

The full checksums are in `tools/codegen.sh` and `tools/build_ios.sh`.

What `toolchain.tar.gz` holds, as far as we could tell from outside:

| Part | What it is | Licence |
| --- | --- | --- |
| `rexglue-source/out/ios-arm64` | 16 ReXGlue 0.13.1 libraries and SDL3, built for iOS. Inside them FFmpeg, libmspack, MoltenVK and others | ReXGlue BSD 3-Clause, SDL3 zlib, FFmpeg and libmspack LGPL 2.1, MoltenVK Apache 2.0, others as in `licenses/`. **Also compiled in: ibuhs's changes to ReXGlue (17 patches in ibuhs's repository), which have no licence.** Which of the patches are in the binaries is inferred, not proven |
| `rexglue-source/include` | 55 ReXGlue headers and `SDL_main.h`. One header differs from the official ones by two lines: `rex/platform/native_window.h` has one more window kind, `kUIKit` | BSD 3-Clause and zlib; the two changed lines are ibuhs's and have no licence |
| `xenios-gpu/ios/librexgpu-xenos-metal.dylib` | XeniOS's Metal renderer, built from ibuhs's fork with ibuhs's changes, behind ibuhs's own code that joins it to ReXGlue | XeniOS BSD 3-Clause; **ibuhs's changes and joining code have no licence** |
| `licenses/` | licence texts of the libraries | none for ibuhs's own parts |

The licensed and the unlicensed parts are in the same binaries and cannot be separated. The authors of this kit did not write that package,
do not distribute it and cannot give anyone rights to it. An app built with it contains those libraries.

The app's own code is compiled against that package's headers (it needs `kUIKit`). This repository does not carry that header.

## What the app expects from the iOS runtime

For anyone who builds a runtime of their own for `tools/build_ios.sh --runtime FOLDER`.

Layout of FOLDER:

- `rexglue-source/include`: ReXGlue 0.13.1 headers in which `rex::NativeWindow::Type` has a member `kUIKit`, for which `window` is a
  `UIWindow*`. This folder comes before the SDK's headers.
- `rexglue-source/thirdparty/sdl3/include/SDL3/SDL_main.h`.
- `rexglue-source/out/ios-arm64`: `libSDL3.0.dylib` and `librexbase`, `librexppc`, `librexapp`, `librexkernel`, `librexxam`, `librexxbdm`,
  `librexgpu-xenos-vulkan` (linked), `librexfilesystem`, `librexhid`, `librexapu`, `librexui`, `librexgpu`, `librexapu-sdl3`, `librexhid-sdl3`,
  `librexui-sdl3` (opened by name at start), each `.dylib`, built with ReXGlue's option "physical offset in code".
- `xenios-gpu/ios/librexgpu-xenos-metal.dylib`: a ReXGlue graphics driver with the name `metal`.
- `licenses/LICENSE` and the licence texts of what the libraries contain.

Names the app uses. The functions are looked up while the app runs, and the app goes on without one that is missing:

| Name | Where | Meaning |
| --- | --- | --- |
| `bool RexMetalSetPaused(bool, uint32_t timeout_ms)` | Metal driver | stop or restart GPU work, optionally waiting for what was submitted |
| `bool RexMetalSetFillDisplay(bool)` | Metal driver | fill the screen or keep the picture's shape |
| `bool RexMetalShaderPrebuildProgress(uint64_t* done, uint64_t* total)` | Metal driver | progress of rebuilding saved shaders at start |
| `uint64_t RexMetalShaderBacklog()` | Metal driver | shaders waiting to be built |
| `uint64_t RexMetalGpuBusyNanoseconds()` | Metal driver | time the GPU was busy, for the performance display |
| `uint64_t ReXGpuBusyNanoseconds()` | Vulkan driver | the same, when the Vulkan driver is in use |
| `REX_METAL_OPTIONS` | environment variable read by the Metal driver | renderer options |
| `std::atomic<int> rex_host_gpu_paused` | defined by the app, looked up by the Vulkan driver | no GPU work while it is not 0 |
