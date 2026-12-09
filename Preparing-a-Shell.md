`doszer prepare shell` makes a game-ready copy of a Windows 3.x shell (a
`.dosz`, `.zip` or folder): one that starts a game and closes DOSBox Pure
when the game quits.

```sh
doszer prepare shell Win31.dosz "Win31 (games).dosz"
```

The output is a new shell for running games, not a faithful copy. Keep the
original. Changes:

- adds [RunExit](https://github.com/andshrew/RunExit) (embedded, MIT) as
  `C:\RUNEXIT\RUNEXIT.EXE`, with its licence;
- adds `RUNTIME.TOML` (provides `win31`, named after the output file) unless the
  input has one, so lint and the window know what the shell runs
  ([Boot models](Boot-Models#what-a-system-provides)); its `version` is
  read from `KRNL386.EXE` (`--runtime-version V` overrides);
- removes swap files (`386SPART.PAR`, `WIN386.SWP`), `~*.TMP`, and the
  permanent swap file settings in `SYSTEM.INI` (Windows would stop to
  report the missing file);
- sets a black desktop in `WIN.INI` (no wallpaper or pattern, background
  `0 0 0`);
- lays each `--add DIR` over the result.

Every other file keeps its content and date. `-n` prints the changes.

## Starting a game

A game's `WINDOWS.BAT` runs instead of the shell's `AUTOEXEC.BAT`, so it
sets `PATH` and `TEMP` itself. It starts Windows with RunExit, which runs
the game and exits Windows when it quits. The shell's startup then ends
and DOSBox Pure closes (`dosbox_pure_menu_time` = `0`; `dosbox_pure_osd.h`,
`PUREMENU -FINISH`). On an unprepared shell it falls back to a plain
Windows session:

```bat
@ECHO OFF
PATH C:\WINDOWS
SET TEMP=C:\WINDOWS\TEMP
IF NOT EXIST C:\RUNEXIT\RUNEXIT.EXE GOTO PLAIN
WIN C:\RUNEXIT\RUNEXIT.EXE /show=3 C:\GAME\GAME.EXE
GOTO END
:PLAIN
WIN C:\GAME\GAME.EXE
:END
```

`doszer start` writes this. `/show=3` maximizes; RunExit's README lists
other options. PRESSKEY is 32-bit and doesn't run under Windows 3.x; use
`[boot] input` to get past a launcher ([Windows 9x OS
image](Windows-9x-OS-Image#getting-past-a-launcher)).

## Long names

DOSBox Pure's DOS has no long-name API. A runtime that sets
`longnames = "cork-1"` in `RUNTIME.TOML` (spec §13.4) gets every file in the
archive renamed to a hashed 8.3 name, plus `CORK/NAMES.MAP` mapping each back.
The names come from cork-pack's `namemap` package.

- Applies to `build` and `repack`, for an embedded or a named runtime.
- The manifest keeps long names; only archive entries are renamed.
- Repack restores long names from an existing map first, so output is
  byte-identical.
- Paths DOS reads itself (`exec`, batch files) should already be 8.3.
- Root `DOSZ.TOML`, `RUNTIME.TOML` and other §6.8 files, and the runtime's own
  files, are not renamed.
