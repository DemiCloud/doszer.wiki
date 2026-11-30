Archives assume these DOSBox Pure core options (spec §12):

| Option | Value |
|---|---|
| `dosbox_pure_bootos_ramdisk` | `true` (Discard) |
| `dosbox_pure_menu_time` | `0` |

Shells and OS images go in a `dosbox_pure/` folder of the frontend's
system directory, named however you like. A manifest's `shell` or `os`
names one by its path there without extension (`dosbox_pure/<image>`), so
archives sharing one must agree on the name.

In RetroArch, leave each port's device type at "Use Gamepad Mapper", or
the archive's [gamepad mapping](Gamepad-Mappings) is ignored.

## Exporting

`doszer export --to LAYOUT FILE...` (or `--all`: every game in the games
folders) copies archives with what they need into a frontend's folders:

- each game into the layout's ROM folder, or its system's subfolder there;
- its parents beside it, where DOSBox Pure looks for them;
- its shell or OS image into the BIOS folder, at the path its
  `AUTOBOOT.DBP` names.

A layout names those folders under a root:

| Layout | ROMs | BIOS | Saves | Found from |
|---|---|---|---|---|
| `retrodeck` | `roms/dos`, `roms/windows3x`, `roms/windows9x` (ES-DE's: DOS, a 3.x shell or image, a 9x image or one whose name doesn't tell) | `bios` | `saves/<system>` | `retrodeck.json` |
| `plain` | `roms` | `bios` | `saves` | |

The destination is `--dir` (a folder holding the layout's ROM and BIOS
folders), else the folder the layout's frontend's own settings name;
nothing else is guessed. More layouts come as frontends are tested.

- A file there with the same size and time is skipped; one that differs
  is kept unless `--overwrite`.
- A shell or OS image is copied only when missing, never replaced: the
  frontend's copy may have changed through play.
- `--systems dos,windows3x,windows9x` limits the export; `-n` shows the
  copies.
- `--saves` also copies each game's saves (`<name>.pure.zip`,
  `<name>-CDRIVE.sav`, `<name>-<HASH>.sav`, from its save folder or
  `--save-dir`) into the layout's saves folder (`saves/<system>/` for
  RetroDECK, where RetroArch keeps a game's saves per ROM folder). By modification time: missing there, copied;
  older there, replaced; newer there (played since), kept and reported.
- `--delete` makes the export a sync, as rsync's `--delete`: archives
  (`.dosz`, `.dosp`) in the exported systems' ROM folders (the ROM folder
  itself, for `plain`; never below it) that aren't in the library are
  deleted - only with `--all`, since a partial
  export would delete the rest. The `bios` folder, saves and other files
  there (ES-DE's) are never touched; `-n` lists the deletions first.
  The window's Export calls it Sync and asks before it runs.

### To a ZIP

`--zip` writes the layout into a new ZIP in `--dir` (default: the
current folder), `doszer <date>.zip`, to unpack into the frontend's
folder. Archives are stored (already deflated), OS images deflated, and
times are kept. It never replaces a file. Two games with one file name
in one folder stop the export.

Why ZIP over 7z: 7z would shrink OS images by about a third more (a
Windows 98 VHD: 84 MB deflated, 58 MB with xz), but archives barely at
all. It would also need an external program, and every system opens ZIP.

The window's File > Export all games and a game's Tools > Export do the
same from a dialog.
