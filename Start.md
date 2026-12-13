`doszer start SOURCE` lists a source's installed programs (not those on
its discs), helpers aside, most likely first (`init`'s pick). Under the
plain model these are DOS programs, each shown by the batch file that
starts it if there is one; under shell and OS image models, Windows
programs too.

`doszer start SOURCE PROGRAM` makes the game start with `PROGRAM` (a
path in the source):

| Model | Writes |
|---|---|
| Plain | `boot.exec`, the 8.3 path on C: |
| Shell (Windows 3.x) | a root `WINDOWS.BAT` starting Windows with RunExit and the program, 8.3 paths ([Preparing a shell](Preparing-a-Shell)) |
| Shell providing Windows 9x, image | a `WINDOWS.BAT` (spec §12) that changes to the program's folder on D: and runs `START /W` on it, long names quoted |

For an image or a shell providing Windows 9x (its runtime manifest says so):

- an `INSTALL.REG` in the program's folder or one above (from `install`)
  is restored first with `REGEDIT /S` (an image runs `C:\WINDOWS\REGEDIT.EXE`;
  Cork's START takes only the bare name, so a Cork shell gets that);
- a `CORK.DIR` at the source's root (from `replay`, listing the manifest's
  `[[dir]]` folders) becomes `MKDIR C:\X >NUL` lines in a Cork shell's
  `WINDOWS.BAT`, parents first, before the program starts. An archive keeps
  no empty folder, and a folder that exists only makes MKDIR print an error,
  which the redirect hides;
- `--display 640x480x8` switches Windows 98's mode first, with no restart
  (QuickRes: `RUNDLL DESKCP16.DLL,QUICKRES_RUNDLLENTRY`), for games that
  want 256 colours;
- `--wait` follows `START /W` with WAITEXE (`C:\WINDOWS\WAITEXE.EXE /W 5
  PROGRAM`): a launcher that returns while the game runs on would let the
  image shut Windows down early. Windows stays until the process ends,
  then closes and returns to the front-end. Needs an image prepared by a
  doszer with WAITEXE; on an older one the line is skipped.

An existing `WINDOWS.BAT` is replaced only with `-f`; `-n` shows the
change.
