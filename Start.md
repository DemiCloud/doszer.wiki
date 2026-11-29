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
| Shell | a root `WINDOWS.BAT` starting Windows with RunExit and the program, 8.3 paths ([Preparing a shell](Preparing-a-Shell)) |
| OS image | a `WINDOWS.BAT` (spec §12) that changes to the program's folder on D: and runs `START /W` on it, long names quoted |

For an OS image:

- an `INSTALL.REG` in the program's folder or one above (from `install`)
  is restored first with `REGEDIT /S`;
- `--display 640x480x8` switches Windows 98's mode first, with no restart
  (QuickRes: `RUNDLL DESKCP16.DLL,QUICKRES_RUNDLLENTRY`), for games that
  want 256 colours.

An existing `WINDOWS.BAT` is replaced only with `-f`; `-n` shows the
change.
