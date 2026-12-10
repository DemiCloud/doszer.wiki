`install` runs an installer under the [built-in DOSBox
Pure](Built-in-Player) and extracts what it wrote into the source. A game
that comes installed doesn't need it.

It packs the source (install media included, `DOSZ.TOML` and
`DOSBOX.BAT` left out) into a temporary archive with a unique name, so the
session's saves start fresh. It then runs DOSBox Pure on it, waits for the
window to close, and reads the saves:

| Boot model | Session starts | Install to | Changes read from |
|---|---|---|---|
| OS image | `boot.os` | D: | `<name>-<HASH>.sav`, over the D: disk DOSBox Pure synthesizes |
| Shell | `boot.shell` | C: | `<name>.pure.zip` |
| Plain | the start menu | C: | `<name>.pure.zip` |

## OS image sessions

- **Ramdisk**: the session runs under "Save Difference Per Content", so
  the image is never modified and C: changes land in `<name>-CDRIVE.sav`.
  Those are listed, not extracted, since every archive shares C:.
  (Archives themselves run under "Discard", spec §12.)
- **No dynamic VHDs**: under "Save Difference", DOSBox Pure compares
  written sectors against the wrong bytes of a dynamic VHD and silently
  drops some writes. `install` refuses one. "Discard", which `run` uses,
  is unaffected. To convert:
  `qemu-img convert -O vpc -o subformat=fixed dynamic.vhd fixed.vhd`.
- **Which image**: `boot.os`; a [prepared image](Windows-9x-OS-Image)
  starts Program Manager, which runs installers. `install.os` maps
  `boot.os` to another image (e.g. the unprepared original, for an
  installer that needs Explorer), and `--os` overrides both.
- **C: installs**: a session that changed nothing on D: but added a
  folder outside `WINDOWS` on C: is read from C: (installers that insist
  on their default folder), and says so. `--drive c|d` forces one. The
  game's paths then name C:, which `[[layout.rewrite]]` can fix
  (`build --dry-run` suggests rules).

## Which folder

`--dir`, else from the top-level folders the changes are in:

1. the only one (root files beside it, such as a launcher batch file, are
   listed but not extracted);
2. of several, the only one named like the game (`HOCUS`, `DESCENT2`);
3. the one holding at least 80% of the bytes (a driver or utility folder
   beside the game is small);
4. with no folder, the root (`--dir /`).

When none stands out, `install` lists them with sizes, keeps the session's
save, and prints the `install --from` command that extracts one without
installing again. The window offers the choice.

- A session that changed nothing extracts nothing: DOSBox Pure doesn't
  save a file rewritten unchanged.
- A source file with different content stops extraction unless `-f`.
- Paths match case-insensitively: a changed `GAME/SETUP.CFG` replaces
  `game/setup.cfg`.
- Saves are removed after a successful extraction unless `--keep`.

Under the plain model, `install` lists the `.BAT`, `.COM` and `.EXE` files
added in the folder (or one below) and, without an `exec`, sets the one
that stands out by [init's rule](Init#start-program). Under the other
models the game starts from `WINDOWS.BAT` ([Start](Start)).

## Windows 9x: registry and DLLs

Whenever C: is read from a Windows 9x image, `install` also carries over
what the archive's untouched C: would lack:

- **Registry**: it diffs `SYSTEM.DAT` and `USER.DAT` and writes the keys
  the installer added under `Software` (minus `Microsoft`, `Classes`,
  `Description`) to `INSTALL.REG` in the extracted folder. It prints the
  line `WINDOWS.BAT` needs, `REGEDIT /S D:\GAME\INSTALL.REG`, which `start`
  adds. With `--drive c`, paths in it move from C: to D:.
- **DLLs**: it reads the import tables of the extracted programs, and
  copies any DLL the installer added to or changed in `C:\WINDOWS` or
  `C:\WINDOWS\SYSTEM` that they import (transitively) beside the program,
  where Windows looks first. Other changes to Windows, fonts for one, are
  listed only.

## From existing files

`install --from FILE` skips DOSBox Pure:

| `--from` | Also needs |
|---|---|
| `<content>-<HASH>.sav` (D:) | `--content`, the archive it was made over (the hash must match) |
| `<content>-CDRIVE.sav` (C:) | the image it was made over: `--os`, `install.os` or `boot.os` |
| `.pure.zip` | (`--content`, to tell modified files from added) |
| `.vhd`, `.img` | `--template` or `install.templates`, else `--dir` |

Changes are detected by size or mtime. The content must not have its own
`.pure.zip` layered over it, or parents.

## Unattended

With an `[install]` table (spec 5.14), `install` and `make --install` run
the installer hidden, with no window: `exec` starts it, `input` types its
keys, and the run fails after `timeout` seconds if it hasn't ended.

```toml
[install]
exec    = 'D:\SETUP.EXE'
input   = '(wait:3000)(enter)'
timeout = 120
media   = ["disc1"]
expect  = "<sha-256>"
```

The result is hashed over the captured files (path and content, not dates),
after `layout.trim`. Without `expect`, `install` prints the hash; with it, a
mismatch fails and writes nothing. Status: experimental.

Under the plain model the session runs `exec` from a generated
`DOSZINST.BAT` on C: (named by `AUTOBOOT.DBP`) that ends with `EXIT`:
DOSBox Pure keeps `AUTOBOOT.DBP`'s program only if it exists when the file is
read, before a disc image is mounted as D:, and closes the session itself
only after an `AUTOBOOT.DBP` program (otherwise it waits for a key, as it
also does when the program ends within half a second of real time).

Finding `input`: `DOSZER_PROBE_SOURCE`/`DOSZER_PROBE_OUT` with
`TestProbeSession` write the session archive; `TestProbe` in
`internal/libretro` plays it headless and saves a PNG every
`DOSZER_PROBE_EVERY` frames, with `DOSZER_PROBE_KEYS` (e.g. `300:c,enter`)
to try keys by frame. `examples/hocus-pocus` is an installer verified this
way: five runs gave the same hash. That installer never reads the clock, so
clock-dependent output is not covered.
