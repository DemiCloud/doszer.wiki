`doszer prepare os` makes a game-ready copy of a Windows 95/98 image, with
spec §12's startup: run `D:\WINDOWS.BAT` if the archive has one, then shut
down.

```sh
doszer prepare os "Windows 98.vhd" "Windows 98 (games).vhd"
```

The output is a new image for running games, not a faithful copy. Keep the
original.

- **Input**: a VHD (fixed or dynamic) or raw `.img`, only read.
- **Output**: a fixed VHD (raw for raw input) of the same size, named
  `.vhd`, `.img` or `.ima` (the extensions DOSBox Pure lists). The file
  system is rebuilt in the same geometry with every file contiguous. The
  MBR and boot sectors are copied unchanged, and files keep their short and
  long names, attributes and dates.
- **Refused**: an image without Windows Script Host (`WSCRIPT.EXE`), or
  with setup still pending (`WINDOWS\WININIT.INI`: boot it once first).

## Changes

- `SYSTEM.INI` `[boot]`: `shell=Explorer.exe` becomes
  `shell=wscript.exe C:\WINDOWS\STARTRUN.VBS` (below).
- A Program Manager group, `TOOLS.GRP` (Shutdown, Explorer, Registry
  Editor, Control Panel, Notepad, and Notepad on `STARTRUN.VBS` and
  `SYSTEM.INI`): what a session without a game shows.
- [PRESSKEY](https://github.com/DemiCloud/presskey) (embedded, MIT) as
  `C:\WINDOWS\PRESSKEY.EXE`, with its licence.
- [WAITEXE](https://github.com/DemiCloud/waitexe) (embedded, MIT) as
  `C:\WINDOWS\WAITEXE.EXE`, with its licence: waits for a named process to
  start, then to end (`doszer start --wait`).
- Removes the Recycle Bin's contents, `WINDOWS\TEMP`, `WINDOWS\Recent`,
  `WIN386.SWP`, `~*.TMP`, `BOOTLOG.PRV`, `SCANDISK.LOG`, `FOUND.*`.
- Lays each `--add DIR` over C: (new long names get `~N` short names).
- Registry: a black desktop without wallpaper (Windows 98 ignores
  `WIN.INI`'s `[colors]`), then each `--reg FILE` (REGEDIT4, no
  deletions). doszer reads but doesn't write registries, so Windows
  imports them: the new image boots once, hidden, under "Keep", with a
  `WINDOWS.BAT` running `REGEDIT /S`, then shuts down. doszer checks every
  value landed (`HKEY_CURRENT_USER` is `USER.DAT`'s `.DEFAULT`, so images
  with user profiles fail), removes the boot's leftovers and rebuilds the
  image. That takes a few seconds; `--no-reg` skips it and the black
  desktop.

## Runtime manifest

`--provides win98,win95` writes `<output name>.runtime.toml` beside the
image, declaring what it runs (lint and the window read it; see [Boot
models](Boot-Models#what-a-system-provides)). Nothing in an image tells 95,
98 and Me apart, so doszer doesn't guess which you mean.

It also records `version`, read from the version resource of
`WINDOWS\SYSTEM\KERNEL32.DLL` (`4.10.2222` is 98 SE). `--runtime-version V`
sets it instead, for an image without one. Spec §13.1.

## STARTRUN.VBS

```vbs
Set fso = CreateObject("Scripting.FileSystemObject")
Set sh  = CreateObject("WScript.Shell")
If fso.FileExists("D:\WINDOWS.BAT") Then
    sh.Run "COMMAND.COM /C D:\WINDOWS.BAT >NUL", 0, True
    sh.Run "RUNDLL32.EXE SHELL32.DLL,SHExitWindowsEx 1", 0, False
Else
    sh.Run "C:\WINDOWS\PROGMAN.EXE", 1, False
End If
```

- **Hidden and silent**: window style `0` hides the console, and output
  goes to `NUL`. A hidden DOS window that has printed anything (one
  `ECHO`, a line echoed without `@ECHO OFF`) stays open after its batch
  file ends, so the script never shuts Windows down. Images prepared by
  older doszer versions, or hand-made ones running `D:\WINDOWS.BAT`
  directly, have this problem: prepare them again, or keep `WINDOWS.BAT`
  silent.
- **Program Manager** is the fallback because Explorer started by a script
  that isn't the configured shell opens a folder window, not a desktop.
- **No AutoRun**: AutoRun is Explorer's, and Explorer never runs as the
  shell.
- Without Explorer, Control Panel shows a harmless "Cannot find the file"
  error; open applets directly (`control desk.cpl`).

## Installing on a prepared image

`install` can use the prepared image (fixed, so "Save Difference" is
safe). Without a `D:\WINDOWS.BAT` it starts Program Manager: run the
installer from File > Run or Explorer in the Tools group. Installers that
add icons through Program Manager find it running. For an installer that
needs Explorer as the shell, map the prepared image to the original in
`install.os` ([Configuration](Configuration)).

`install` refuses dynamic VHDs ([Install](Install#os-image-sessions));
under "Discard" they're fine.

## Getting past a launcher

`[boot] input` (spec §5.3) types keys from startup under every boot model,
written to `DOS.YML`, so it works in RetroArch too. Waits count emulated
time, and DOSBox Pure draws nothing and runs flat out while typing, so a
launcher a minute into Windows' boot is passed in seconds:

```toml
[boot]
os    = "dosbox_pure/Windows 98 (games)"
input = "(wait:45000)(enter)"             # Windows booted: press Play
```

Characters type as on a US keyboard. Anything else goes in parentheses:
keys (`(enter)`, `(f4)`, `(space)`, since a bare space ends the input),
held keys (`(leftalt:down)(f4)(leftalt:up)`), `(wait:MS)`,
`(waitmodechange)` and `(delay:MS)` between keys. Keys are typed blind, so
waits must cover the slowest boot. `input` can't be combined with `skip`.

PRESSKEY instead waits for the launcher's window, for launchers whose
timing varies (Windows 98's Script Host 1.0 has no `SendKeys`). A
prepared image has it in `C:\WINDOWS`. Start it from `WINDOWS.BAT` only if
present, so the archive still runs on an unprepared image (`%` is `%%`
there):

```bat
IF EXIST C:\WINDOWS\PRESSKEY.EXE START C:\WINDOWS\PRESSKEY.EXE /C 104 GAME
START /W GAME.EXE
```

A source can also carry its own helper as ordinary content, with a
manifest comment giving the release, where to get it and its SHA-256.
Programs run under DOSBox Pure's CPU must not use CMOV or SSE.
