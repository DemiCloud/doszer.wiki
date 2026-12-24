`install` and `run` use the DOSBox Pure libretro core doszer embeds (1.0
Preview 8, `make core`), in a window of their own. The core is unpacked to
the user cache on first use. doszer passes it options directly, so no
frontend configuration is read or changed.

Builds: linux/amd64, linux/arm64 and windows/amd64. The window, audio and
gamepads come from DemiGlass; no SDL is needed.

Each release binary has a CycloneDX SBOM (`.cdx.json`) listing its Go modules
and the programs embedded in it (core, redumper, guest programs).

## Directories

- **System** (shells, OS images): `paths.system` (`--system-dir`), else
  `./system`, else `system/` beside doszer, else RetroDECK's `bios_path`.
  `os = 'dosbox_pure/Win98'` is then `system/dosbox_pure/Win98.vhd` (or
  `.img`).
- **Saves** (`run`): `paths.saves` (`--save-dir`), else `./saves`, else
  `saves/` beside doszer, else, for an archive under RetroDECK's
  `roms_path`, `<saves_path>/<archive's folder>`. That's RetroArch's
  sort-by-content-directory (`roms/dos/Game.dosz` saves in `saves/dos`),
  so `run` and RetroDECK continue each other's games. Otherwise, and
  always for `install`, `doszer/saves` in the user cache.
  Each game's saves go in their own folder, `Game [0123456789ab]`: the
  archive's name and the first 12 hex digits of its content hash
  (`doszer info`), which ignores `DOSZ.TOML`. The folder is found by the
  hash, so a manifest edit or a rename keeps the saves and a changed file
  starts fresh. RetroDECK's folder stays flat, as RetroArch reads it.
  Saves from before this stay where they are.

## Status bar

Along the window's bottom, hidden in fullscreen: Running, Paused or
Fast-forward; frames run a second and the speed against the core's own
rate; the disc in the drive, when there are several; the mouse; the
CPU and RAM (read from the core; shown as `actual ≠ configured` when they differ from the core options and the archive's `DOS.YML`; a parent's is not read. A stock core lacks the readout and the configured values are shown), the game's resolution and the core's version. The window is opened that much
taller, so the game keeps its whole-pixel scale.

While Alt+F12 is held the core is told it is fast-forwarding, as
RetroArch tells it: it skips drawing most frames and runs fixed cycles
(10000 in real mode, 30000 in protected mode) until it ends.

## Controllers

The first connected controller is port 1, the next port 2, plugged in
before or during play. Each is a RetroPad, so the archive's
[`[[input.pad]]`](Gamepad-Mappings), DOSBox Pure's built-in mappings and
its Controller Mapper (L3 by default) work as in RetroArch. Buttons go by
position: the bottom face button is the RetroPad's B, whatever it's
labelled.

## Hotkeys

| Keys | |
|---|---|
| Click | capture the mouse |
| Ctrl+F10 | release the mouse |
| Alt+Pause | pause/resume (releases the mouse) |
| Alt+Enter | fullscreen |
| Alt+F12 (hold) | fast-forward, muted |
| Ctrl+F5 | screenshot at the game's resolution, to `~/Pictures/doszer` |
| Ctrl+F4 | next disc or floppy image, named in the title |

Pause, fast-forward, screenshot, disc swap and mouse release are DOSBox's
own keys. On a Steam Deck, put them on a Steam menu or the back buttons.
A game's rarely used keys belong in the archive's action wheel
(`[[input.pad]]` `wheel`), so they work the same in RetroArch.

Under WSLg the desktop pointer stays visible over the window (WSLg draws
it on the Windows side); use the Windows build there.
