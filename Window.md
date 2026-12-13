`doszer gui` opens the window. `doszer` with no arguments opens it too
when started without a terminal (Explorer, a shortcut, a desktop menu).
Same on Windows and Linux.

Every action in the window is a doszer command, run in its own process and
shown with its command line and live output, so the command line can do
anything the window does. The exceptions: Info, and deleting archives or
system files (asks first, names the games left unable to start, deletes
permanently).

## Menus

| Menu | |
|---|---|
| File | Open (an archive, to play), Export all games, Quit |
| View | List or grid, sort, refresh |
| Build | Import a disc, Build a folder, Repack an archive, Prepare a shell or OS image |
| Tools | Settings, Verify and Lint (one archive or all), Environment |
| Help | Keyboard shortcuts, Credits, About |

On Windows the menu bar is the title bar: doszer's icon (version on
hover), the menus, the running game, and the window buttons. Drag its
empty part to move, double-click to maximize, drag the edges to resize.
Elsewhere the window manager's title bar stays.

Folders, the system directory and logs are re-read on focus, on tab
change and on View > Refresh.

**Drag and drop**: a `.dosz` with a valid manifest plays; a disc image
(`.cue`, `.iso`, a zip of one), floppy image or game `.zip` starts an
import; a folder starts a build; a `.zip` with a valid manifest is
repacked into the ROM folder. A `.dosz` without a valid manifest says what
it lacks and offers to import it or play it as it is.

## Pages

Three tabs (Ctrl+1 to Ctrl+3); the last one shown comes back next time.

- **Dashboard**: totals (games, parents, systems, size, play time);
  problems (unreadable, broken chain, system missing, Windows too old, no
  icon, failed builds); recently played; recently built (from the logs);
  what games run on. Every entry opens what it counts.
- **Library**
  - **Games**: every `.dosz` under the ROM directory, as a list or grid:
    icon, name, folder, boot (flagged when the system is missing), last
    played, play time, size, the oldest Windows its programs need (red when
    nothing here is new enough), and whether the game is known:
    **Verified** when a datfile matched it - Redump every disc, or without
    a disc the Pure DOS DAT its files (see [Inspecting
    archives](Inspecting-Archives#archives-without-a-disc)) -,
    **Identified** when its manifest has [`[ids]`](Game-Identifiers) (which
    game it is is known; no datfile vouches for the files), else
    **Unverified**. Info shows the hashes and which datfile matched.
    Parent chains are shown, and broken ones say why. Type to filter;
    Enter or a double click plays (`doszer run`, one at a time). The System
    menu filters by system, missing system, broken chain or Unverified.
  - **Parents**: every `.dosp`: what it boots and the games using it.
    Menu: dependencies, verify, lint, Create child, convert to a game.
  - **Systems**: the shells and images in the system directory (kind,
    size, default, games booting each) and those games need but the folder
    lacks. Make one the default, or prepare a game-ready copy beside it.
    Right-click > Run boots it with no game; drop a file on its window to
    look at the file in it ([Run](Run#debugging-a-shell-or-os-image)).
  - **Sources**: folders in `paths.sources`, with size and what the logs
    say (built into which archive, last build failed, or a leftover).
  - **Saves**: DOSBox Pure saves (C:, an OS image's C: and D:), each with
    its game, or "no game" when the archive is gone.
- **Logs**: recorded runs ([Logs](Logs)), one item per session, which
  opens into its runs. A run's report shows its command line, steps and
  timings, choices, warnings, discs and Redump match, install changes, the
  archive and its entries (largest first), and the game's history.
  Transcript and Export match `doszer logs --transcript` / `--export`.

Deleting a game offers its saves (unticked) and its source folder
(ticked); deleting runs offers their source folders (unticked).

## Game menu

Right-click a game:

- **Play**, **Play (advanced)**:
  CPU core, CPU type, memory, graphics chip and cycles for one run, each
  left on Default unless changed (`run --option`), *Without saves*
  (`--no-saves`), and *Log core events*
  (`--option diag=true`), *Flush code cache on paging* (`diag_flush`) and
  *No block linking* (`diag_nolink`), *Trace runtime calls* (`--trace`) and
  *Log writes to the vector table*
  (`diag_ivt`), see [Run](Run)
- **Info**: `doszer info` laid out, linking each disc's Redump page and
  the game's MobyGames, PCGamingWiki and IGDB pages
- **Edit**: a form over the embedded manifest: name; boot (DOS, Windows
  3.x, Windows 9x) with program, shell or image; for Windows, the program
  `WINDOWS.BAT` starts and 256 colours; parent; CPU limit (a year:
  [machine](Machine-Settings) `cpu_max_year`, replacing another speed);
  keys at start (`boot.input`); icon. Save runs `repack
  --manifest`, with `WINDOWS.BAT` stored as a `[[file]]`. `AUTOBOOT.DBP`,
  `PADMAP.DBP` and `DOS.YML` are generated, never edited
- **Gamepad**: the [gamepad editor](Gamepad-Mappings#gamepad-editor)
- **Saves**, **Tools** (Dependencies, Verify, Lint, Build log, Repack,
  Export, Convert to parent; Advanced: `WINDOWS.BAT` or `DOSZ.TOML` as
  text)
- **Change**: Parent, or Runtime (None, each shell, each image). Same-model
  changes apply at once; another model opens Edit. Systems too old for
  the game's programs are greyed.
- **Show in folder**, **Delete**

An OS image game's D: save is named and laid out by the sizes, dates and
paths of the files D: shows, not their contents. doszer pads `DOSZ.TOML`
and `DOS.YML` to a multiple of 4096 bytes (spec §8.3, §6.8.3), so most
manifest edits - a name, notes, IDs, a boot setting, a gamepad or
machine change - keep every size and the save still applies. A save
that would change a size (`WINDOWS.BAT`, the icon, flattening, a
parent, or a manifest past its block) asks first; an archive built
before padding asks once.

Edit and Gamepad save in the background (status bar), one at a time per
archive, and show a dialog only on failure. Repack and Change ask first.

## Selection and text

- **Lists**: Ctrl+click, Shift+click and drag select several. A right
  click on the selection acts on all of it: export, verify or delete
  games; export users of parents and systems; export or delete runs.
- **Text** (dialog messages, build output, reports): drag, double-click
  a word, triple-click a line, then Ctrl+C or right-click > Copy. A
  wrapped line pastes as one; a label and its value paste tab-separated.
  Buttons, list items and links aren't selectable.

## Settings

Tools > Settings (Ctrl+,): folders (typed or Browse: Windows' picker,
zenity or kdialog), the games folders' layout (one folder, or a folder
per system and their names: [Configuration](Configuration#games-folder-layout)),
default shell and image, Ogg quality, Redump datfile, floppy datfile.
Save writes the config file, keeping comments. Empty fields fall back to
the defaults, shown greyed.

## Building games

**Build > Import a disc** (Ctrl+N):

1. **Source**: a CD drive (the number of discs asked in turn), or image
   files, one CUE (or zip) per disc. Several chosen or dropped together
   are one game's discs, ordered by name (Disc 1 ... Disc 10).
2. **Options**: name; OS (Auto, DOS, Windows 3.x, Windows 9x); CD audio
   (Ogg Vorbis with ffmpeg, else WAV); the games folder (with a folder
   per system, the archive goes in its system's, known once `init` has
   chosen the boot model); keep the source; install first (on by
   default).
3. **Build**: `dump` (or `dump --from`) into `paths.sources/<name>`,
   `init`, then `install`: run the setup in DOSBox Pure and close it.
   Finally pick the start program (`doszer start`), and Build runs `start
   SOURCE PROGRAM` and `build`. The new archive is selected.

**Cork manifest** as the source takes a Cork manifest and the discs'
image files. The next page asks for the name, the games folder, the
components to install and the manifest's placeholders (its serials, say).
Build runs `doszer make --cork`: no Windows install and no setup to run.

Without installing, the game boots DOSBox Pure's start menu (or Windows)
and runs from its disc.

**Build > Build a folder** (Ctrl+B) does the same for files on disk,
built in place: `init` if there's no `DOSZ.TOML`, an optional install,
then `build`, as a game (`.dosz`) or parent (`.dosp`). Flatten folders is
on by default in both flows and in Edit.

## First run

With no config file, the window asks where to keep settings, saves and
play time:

- **RetroDECK**: the user config file, with `paths.roms` set to
  RetroDECK's ROM folder, `layout.systems = true` (its `dos`,
  `windows3x` and `windows9x` subfolders, ES-DE's), `paths.system` to its
  BIOS folder and `paths.sources` in `~/.local/share/doszer`.
  `paths.saves` stays unset, so `run` keeps a game's saves where
  RetroDECK's RetroArch does (`<saves_path>/<system>`). Its folders come
  from `retrodeck.json` when it names existing ones (the choice is then
  offered first, and recommended); otherwise Choose asks for a RetroDECK
  folder holding `roms` and `bios` (a synced copy, on Windows). Nothing is
  created in RetroDECK's folders.
- **Portable**: everything beside doszer, as `doszer env portable` sets up
  (not offered if that folder isn't writable); one games folder.
- **User profile**: `~/.config/doszer/config.toml`
  (`%APPDATA%\doszer\config.toml`), with `roms`, `system`, `saves` and
  `sources` in `~/.local/share/doszer` (`%USERPROFILE%\doszer`); one games
  folder.
- **Don't save**: nothing is written; the question returns next time.

State lives in `state/` beside doszer when portable, else
`$XDG_STATE_HOME/doszer` (`~/.local/state/doszer`) or
`%LOCALAPPDATA%\doszer`: `playtime.json`, `window.json` and `logs/`.
Archives are recorded by their path inside the ROM directory, so moving
the whole folder keeps their history.
