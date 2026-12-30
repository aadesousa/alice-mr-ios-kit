# Alice: Madness Returns on iPhone: build kit

Builds an iPhone app from **your own Xbox 360 disc** of *Alice: Madness Returns*. The game's program is translated to iPhone code on your
computer with [ReXGlue](https://github.com/rexglue/rexglue-sdk) 0.13.1. The app then plays from your disc image, which you copy to the phone.

- **Unofficial.** Not connected with, or approved by, Electronic Arts, Spicy Horse, Microsoft or Apple.
- **No game files and no game code are in this repository, and no app is distributed.** You need your own disc image and build the app yourself.
- **The app you build contains the game's translated program. Do not share it**, and do not share the folder `local` that the build makes.
- **A game controller is required.** There are no touch controls.
- **It runs on a real iPhone.** The owner of this repository played a build with the same code on one iPhone and reports that it works. Nothing was
  measured in that session, and nobody has played the story through yet. See [What works, and what is untested](#what-works-and-what-is-untested).
- **It builds on the work of [ibuhs](https://github.com/ibuhs), which has no licence.** Some files here were rewritten from that work and
  still resemble it, and the build needs a runtime that ibuhs made. Read [Credit to ibuhs](#credit-to-ibuhs-and-what-has-no-licence) and
  [The iOS runtime](#the-ios-runtime) before you build.

The steps, in short: check your disc image (step 2), translate the game (step 3), build the app on a Mac (step 4), install it, copy the disc
image to the phone and play (step 5).

## What you need

| | Exact version | Notes |
|---|---|---|
| Alice: Madness Returns | an image (`.iso`) of the Xbox 360 disc with media ID `31C4B45C`, title ID `45410916`, version 0.0.0.2 | about 7.8 GB; checked by the kit and again by the app; other editions are refused |
| iPhone | iOS 26 or newer, 9 GB free | only one phone has been tried, with iOS 27 |
| Game controller | Bluetooth or USB-C: Xbox, PlayStation, Backbone or another MFi controller | required; only a Backbone One has been tried |
| A way to install the app | a sideloading program (SideStore, AltStore, Sideloadly) with your Apple ID | a free Apple ID is enough |
| Mac with Xcode | Xcode **26** (26.6 tested) with the iOS 26 SDK, CMake 3.25 or newer, Ninja | builds the app |
| For step 3 | Linux on x86-64 (tested), or a Mac with Apple silicon (not tested) | ReXGlue's translator has no version for Intel Macs |
| Python | 3.9 or newer | nothing to install besides Python itself |
| Free disk space | 1 GB for step 3, 1 GB on the Mac | plus Xcode |

## Step 1: get the tools

On the Mac: install Xcode from the App Store, start it once so that it installs its iOS parts, then

```bash
brew install cmake ninja
```

On Linux (only if step 3 runs there): `sudo apt install -y git python3 curl unzip`, or the same packages of your distribution.

Then download this kit (green *Code* button, or `git clone`) and go into its folder.

## Step 2: check your disc image

```bash
python3 tools/check_disc.py /path/to/alice.iso
```

It must print a line that starts with `PASS`. The image is only read, never changed. `FAIL ... the port needs ...` means that your disc
has another program than the one this kit was made for; the addresses in `alice_manifest.toml` would be wrong for it.

## Step 3: translate the game

On Linux (x86-64) or on a Mac with Apple silicon:

```bash
tools/codegen.sh /path/to/alice.iso
```

This took 20 seconds. It downloads the official ReXGlue 0.13.1 SDK from ReXGlue's release page (129 MB for Linux, 35 MB for the Mac;
the checksum is checked), takes `default.xex` out of your image and writes about 480 C++ files, 250 MB, to `local/generated/default`.

If this ran on another computer than the Mac that builds, copy the folder `local/generated` into the kit's `local` folder on the Mac.

## The iOS runtime

The app needs two things that neither this kit nor ReXGlue provides: the ReXGlue 0.13.1 runtime libraries built for iOS, and a graphics
driver for Apple's Metal. ReXGlue publishes its SDK for Windows, Linux and macOS only.

The only such build that we know is the file `toolchain.tar.gz` in the repository
[ibuhs/ac3ios](https://github.com/ibuhs/ac3ios), commit `eca23a9`, 9.9 MB, sha256
`aa88899b26a2ab7b4d0903eca7628345b1282acc7dabdb5f81fb36a45a2f8713`. This app was developed against it.

- **This kit contains none of it:** no copy, no mirror, no header from it. `tools/build_ios.sh --download-runtime` downloads it for you
  from its author's repository and checks the checksum.
- **What is in it:** ReXGlue 0.13.1 (BSD 3-Clause) and SDL3 (zlib) built for iOS; inside them FFmpeg and libmspack (LGPL 2.1), MoltenVK
  (Apache 2.0) and other libraries, whose licence texts are in its `licenses` folder; and the Metal renderer of XeniOS (BSD 3-Clause).
- **What has no licence:** ibuhs's own changes to ReXGlue and to XeniOS, and ibuhs's code that joins the Metal renderer to ReXGlue, are
  compiled into those libraries. ibuhs's repositories state no licence for that work. We [asked](https://github.com/ibuhs/BatmanACiOS/issues/1)
  and have no answer. **We are not its authors
  and cannot give you any rights to it.** Whether you may use it is between you and its author.
- **Do not pass on** that package or an app built with it. (The app must not be passed on anyway: it contains the game's translated program.)
- **If you want no part without a licence:** build ReXGlue 0.13.1 and XeniOS's Metal renderer for iOS yourself, from their official sources,
  with changes of your own, and give the result to `tools/build_ios.sh --runtime FOLDER`. This kit does not provide that, and we have not
  done it. What the folder must hold, and the few names the app expects from the driver, are listed in
  [PROVENANCE.md](PROVENANCE.md#what-the-app-expects-from-the-ios-runtime).

The second download of step 4 is the official ReXGlue 0.13.1 SDK for the Mac (BSD 3-Clause), from ReXGlue's own release page, with its
checksum.

## Step 4: the Mac builds the app

```bash
BUNDLE_ID=com.yourname.alicemr tools/build_ios.sh --download-runtime
```

or, with a runtime of your own, `tools/build_ios.sh --runtime FOLDER`.

Choose your own `BUNDLE_ID` and keep it: saved games belong to it. Without one, `io.github.aadesousa.alicemr` is used. The result is `out/alice-unsigned.ipa`, about 34 MB.

The whole build took 4 minutes with three compile jobs on a desktop computer's processor; allow more on a laptop. It first compiles the
kit's own code, then about 235 files of the translated game.

Other settings: `JOBS=2` for fewer compile jobs at a time (4 is the default), `OPTIMIZATION=O2` for a
slower build that may run a little faster (not tried on a phone). If something fails, fix it and run the same command again: downloads
and finished compiles are kept.

## Step 5: install, copy the disc image, play

1. Give `out/alice-unsigned.ipa` to your sideloading program, which signs it with your Apple ID and installs it. With a free Apple ID the app
   stops after 7 days and has to be signed again; saves stay if you install over the old app.
2. Start the app once. It says that the disc image is missing.
3. Copy your `.iso` into the app's folder: in the Files app under *On My iPhone > Alice*, or from a computer (Finder or iTunes file
   sharing). Any file name ending in `.iso` works.
4. Connect the controller and choose *Check again*, then *Play*.

At a start the app can show "Getting the graphics ready" with a count, while the graphics driver prepares the game's shaders.

The game is played as on the console. The app's own settings open when you **hold View and Menu together for a second** (the two small
buttons in the middle; *Share* and *Options* on a PlayStation controller), or tap the screen twice:

| Setting | |
|---|---|
| Vibration (on the phone) | the phone vibrates in place of the controller; on or off, with a test |
| Skip intro videos | on by default: no company logos at start. Story films always play |
| Picture | original shape, or fill the screen |
| Performance display | frames per second, processor, graphics, memory, heat |
| New shaders | wait for them (default), or build them while playing |

The game stands still while the settings are open, while no controller is connected and while the app is not in front.

## Where the files are on the phone

Everything is in the app's own folder, which the Files app shows under *On My iPhone > Alice*:

| File | What it is |
|---|---|
| your `.iso` | the game's data, read only |
| folders made at the first start | saves, settings and the game's other data |
| `alice.log` | a readable log; `alice.old.log` is the run before |

Deleting the app deletes these too, the disc image included.

## What works, and what is untested

**On an iPhone** (one phone, iOS 27, Backbone One, played by the owner of this repository):

- A build with the same iPhone code and the same translated game code as this kit makes (only the bundle identifier differs) was installed
  and played. The report was that it works. No log was taken, and how long and how far it was played was not written down. Sound,
  vibration, the settings, leaving the app and coming back were not reported on one by one.
- An early build with older iPhone code ran one logged session: 30 frames per second in 22 of 24 reports, 1.2 GB of memory at the peak.

**In a Linux test build** (`linux-app`, same translated code and same `game_fixes.cpp`, Vulkan, a scripted controller):

- New Game on foot to the Vale of Tears, the Vorpal Blade and the first fight: about 100 minutes in three runs, 30 frames per second, no
  crash, no graphics fault. Then on to the Duchess. Saving, loading after a restart, dying and restarting from a checkpoint.
- All 59 chapter starts from London to the ending, opened with a test tool: no crash, 30 frames per second.
- The weapons, shrinking, Hysteria, the ship, giant Alice, the start of the final boss fight, the ending and the credits.
- Films with picture, subtitles and sound. Sound was checked by measuring, not by ear.
- A controller taken away and connected again.

**This guide:** step 2 and step 3 were run on Linux from a fresh copy of this kit, and gave the same translated code as the one that was
tested. That code was copied to a Mac, where step 4 was run with `--download-runtime` (Xcode 26.6, macOS 26.7) and gave an app with the same 58 files as
the build that was played on the phone. That app itself was not installed. After that run only the default bundle identifier and the documents were
changed, and step 4 was not run again. Step 3 on a Mac, `--runtime` with a runtime of one's own, and step 5 with an app built
from this kit have not been tried.

Not tested anywhere: the story in one piece from start to end, beating a boss completely, most puzzles, iPads, other phones and controllers.

## Known problems

- No Xbox Live: "Download Content" and the page for *American McGee's Alice* do nothing.
- Final boss: in tests with a tool that fights by itself, the boss's hand took no damage. It is not known whether that is the tool's aim
  or a fault of the port. Nobody has fought it by hand yet.
- Sound in the Linux build had single short gaps at the title and while a level loads on a busy computer. Not reported from the phone.
- Only the one edition of the disc works (see step 2).
- With a free Apple ID the app stops after 7 days and has to be signed again.

## Reporting a problem

Open an [issue](https://github.com/aadesousa/alice-mr-ios-kit/issues). Say which step failed and the exact message, or for a problem in the
game: your iPhone model, iOS version and controller, where in the game it happened, and attach `alice.log` from the app's folder.
**Never post game files, the folder `local`, translated code or the app, and do not ask for them.**

## Common errors

| You see | What to do |
|---|---|
| `FAIL not the disc of ...: ... the port needs ...` | Your disc is another game or another edition. This kit works with media ID `31C4B45C` only. |
| `FAIL ... the copy is not complete` or `this is not a game disc image` | The image was cut short or is in another format. It must be a plain image of the whole disc. |
| `This script knows no ReXGlue code generator for this computer` | Step 3 needs Linux on x86-64 or a Mac with Apple silicon. |
| `no translated code in ...` | Run step 3, or copy `local/generated` to the Mac. |
| `... has the checksum ..., not ...` | A download is damaged or has changed. Nothing of it was used. Run again; if it stays, report it. |
| `REXGLUE_IOS_SOURCE is not set or wrong` | The folder given with `--runtime` does not have the expected layout. |
| CMake cannot find the `iphoneos` SDK | Start Xcode once, or run `xcodebuild -downloadPlatform iOS`. |
| The app says the image "is not complete" | The copy to the phone has not finished. Wait, then choose *Check again*. |
| The app shows "The game stopped" | Read the text and `alice.log`, and report it. |

## For developers

- `alice_manifest.toml`: what the translator is told about this one program. `game_fixes.cpp`: four small fixes, each explained there.
- `ios-app`: the app. `main.mm` starts everything; `start_screen.mm` finds and checks the disc image; `overlay_view.mm` and `menu_list.mm`
  are the settings; `controllers.mm` and `pad_input.h` the controller; `remoteio.mm` the sound; `vibration.mm` the phone's vibration.
- `ios-cpu`: compiles the translated code. `tools/package_ipa.py`: checks and packs the app.
- `tests/run.sh INCLUDE`: the controller test, for example `CXX=g++ tests/run.sh local/sdk-linux/linux-amd64/include`.
- The Linux test build needs Docker and a GPU with Vulkan: `docker build -t alice-linux linux-app`, `tools/codegen.sh IMAGE.iso`,
  `linux-app/build.sh 4`, `linux-app/run.sh IMAGE.iso`; the comments in `run.sh` and `input_script.cpp` say how to press buttons and take
  pictures. These four commands were not run again from the kit's copy; the files are the tested ones.

## Licence and credits

MIT, see [LICENSE](LICENSE), but **only for our own work**. It does not cover the game, the third-party licence texts, or anything in these
files that belongs to ibuhs (next section). Where every part comes from, and what the build
downloads, is in [PROVENANCE.md](PROVENANCE.md).

- [ReXGlue](https://github.com/rexglue/rexglue-sdk) 0.13.1 (BSD 3-Clause) translates the game and is the runtime; it builds on
  [Xenia](https://xenia.jp). Its licence text is in `third-party`.
- XeniOS's Metal renderer (BSD 3-Clause) draws the picture on the phone. Its licence text is in `third-party`.
- [SDL3](https://libsdl.org) (zlib).
- [ibuhs](https://github.com/ibuhs): the iPhone ports this one was modelled on, and the iOS runtime; see
  [below](#credit-to-ibuhs-and-what-has-no-licence).
- *Alice: Madness Returns* is by Spicy Horse, published by Electronic Arts.

### Credit to ibuhs, and what has no licence

This port would not exist without ibuhs, who showed with public iPhone ports that this route works:
[BatmanACiOS](https://github.com/ibuhs/BatmanACiOS), [SpecOpsiOS](https://github.com/ibuhs/SpecOpsiOS) and
[ac3ios](https://github.com/ibuhs/ac3ios), which also holds the iOS runtime.

- Those repositories state **no licence**. We [asked for one](https://github.com/ibuhs/BatmanACiOS/issues/1) on 25 December 2026 and have had no
  answer. **We have no permission from ibuhs**, and ibuhs has nothing to do with this kit.
- No file here is a plain copy of a file of theirs. Our first versions of many files were copied or adapted, and were then written again.
  **Some of the rewritten files still resemble the originals** in structure, order or wording. They are listed in
  [PROVENANCE.md](PROVENANCE.md#what-comes-from-or-resembles-the-work-of-ibuhs).
- Whatever in those files is ibuhs's stays ibuhs's. We cannot license it to you.
- **ibuhs: if you want any of this removed, open an [issue](https://github.com/aadesousa/alice-mr-ios-kit/issues) here or answer in yours, and it
  will be taken down.**
