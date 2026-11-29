Every archive runs one of three ways (spec §4):

| The game needs | Model | Manifest | Game files on |
|---|---|---|---|
| DOS | Plain | `exec` = program, or nothing (start menu) | C: |
| An environment on DOS, e.g. Windows 3.x | Shell | `shell` = the shell's path | C:, merged with the shell |
| An OS that boots itself, e.g. Windows 95/98 | OS image | `os` = the image's path | D: |

- **Plain**: DOSBox Pure's built-in DOS. Most DOS games.
- **Shell**: a `.dosz` of files laid under C: and run by the built-in DOS,
  e.g. one Windows 3.x installation shared by many games. It starts
  `C:\WINDOWS.BAT`, else `C:\AUTOEXEC.BAT`, else `C:\WINDOWS\WIN.COM`.
- **OS image**: a `.vhd` or `.img` with an installed OS, which boots
  itself. Windows 95/98 must be images, since they start from their own
  DOS. So must a game that needs real MS-DOS.

Shells and images aren't part of an archive. Each player supplies their
own in the frontend's system directory. `shell` and `os` name it by its
path there, without extension, so every archive sharing one must use the
same name.

A CD with both a DOS and a Windows version can use either; the DOS one
needs nothing extra. `init` picks the model from the programs' headers
([Init](Init#boot-model)).

Preparing shells and images for games: [Preparing a
shell](Preparing-a-Shell), [Windows 9x OS image](Windows-9x-OS-Image).
