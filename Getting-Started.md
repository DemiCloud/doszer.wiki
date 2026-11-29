Three ways in: `doszer make` runs every step, the steps can be run one at
a time, or a manifest can be written by hand. The [window](Window)'s
Build > Import a disc and Build a folder run the same commands.

## Make

```sh
doszer make --drive E: --install "Example Game"         # CD: dump, init, install, start, build
doszer make --from "Example Game (Disc 1).cue" --from "Example Game (Disc 2).cue" "Example Game"
doszer make --from DOSBOX_EXAMPLE.ZIP "Example Game"    # a game's archive: extract, init, build
doszer make /path/to/Example\ Game                       # a folder, built where it is
```

- **Source**: from a drive or files, the game goes into
  `paths.sources/<NAME>` (kept), or a temporary folder until doszer is set
  up.
- **Output**: `OUTPUT`, else `NAME.dosz` in the ROM folder. An archive
  that already has a manifest is repacked as it is.
- **Prompts**: on a terminal, `make` asks where the window does: the next
  disc, before the install session, which folder to keep, which program
  starts the game. Without a terminal it takes the likely choice, and
  fails where only a flag (`--dir`, `--start`) can decide.
- **`-n`** prints the commands first.

All of it is one session in the [logs](Logs).

## Step by step

A DOS game installed from CD, under the plain model.
[King's Quest VII](https://github.com/DemiCloud/doszer/blob/main/examples/kings-quest-vii/DOSZ.TOML)
is the result for one.

1. **Dump** each disc ([Dumping discs](Dumping-Discs)):

   ```sh
   doszer dump "Example Game"
   ```

   It writes `disc1.cue` and its tracks, offset-corrected by redumper,
   and checks them against Redump: `Verified` means the dump is exact. A
   BIN/CUE or ISO from another ripper works too (`dump --from`). File
   names don't matter: `build` renames discs after the game.

2. **Write a manifest** ([Init](Init)):

   ```sh
   doszer init "Example Game"
   ```

3. **Install** ([Install](Install)):

   ```sh
   doszer install "Example Game"
   ```

   DOSBox Pure opens with the CD as `D:`. `install` prints the installer
   it found (`Installer: D:\GAME\INSTALL.BAT`). Pick it in the start menu,
   whose default is often a useless Windows `AUTORUN.EXE`, or run it from
   the prompt. Install to `C:` in the default folder.

   - Sound: Sound Blaster 16 at 220, IRQ 7, DMA 1, HDMA 5. General MIDI
     (MPU-401 at 330) needs a soundfont or device chosen in DOSBox Pure's
     settings.
   - If the installer offers to copy data to the hard disk, choose the
     least: in the archive, CD and hard disk are the same file.
   - Errors for commands DOSBox lacks (`Illegal command: mode.`) are
     usually harmless.

   Close DOSBox Pure when done. The installed folder (`C:\GAME`) is copied
   to `Example Game/GAME/`.

4. **Check the start program**. `install` lists what the installer wrote
   and sets the one that stands out as `exec`:

   ```
   Programs installed:
     C:\GAME\GAME.BAT
     C:\GAME\GAME.EXE
     C:\GAME\SETUP.EXE
   Set boot.exec = 'C:\GAME\GAME.BAT' in DOSZ.TOML
   ```

   Otherwise, set `[boot] exec` to what the installer said to run, or use
   `doszer start` ([Start](Start)). Keep the folder where it is:
   installers write their path, and the CD's `D:`, into the game's files.

5. **Build and check**:

   ```sh
   doszer build --dry-run "Example Game"
   doszer build "Example Game"
   doszer verify "Example Game.dosz"
   ```

6. **Play**: `doszer run "Example Game.dosz"`, or copy it to your
   frontend's content ([Frontend setup](Frontend-Setup)).

## By hand

```sh
mkdir "Example Game"          # copy the game's files and disc images in
doszer init --os dosbox_pure/Win98 "Example Game"
$EDITOR "Example Game/DOSZ.TOML"
doszer build --dry-run "Example Game"
doszer build "Example Game"
```

The format is the [DOSZ Manifest
Specification](https://github.com/DemiCloud/doszer/blob/main/spec/MANIFEST.md).
[examples/](https://github.com/DemiCloud/doszer/tree/main/examples) holds
complete manifests:
[Betrayal in Antara](https://github.com/DemiCloud/doszer/blob/main/examples/betrayal-in-antara/DOSZ.TOML)
(Windows 95 under an OS image: trimming, flattening, rewrites, a startup
`WINDOWS.BAT`, discs identified by track hash) and
[King's Quest VII](https://github.com/DemiCloud/doszer/blob/main/examples/kings-quest-vii/DOSZ.TOML)
(DOS, installed from CD, plain model).
