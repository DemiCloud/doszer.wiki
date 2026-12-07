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

## What a system provides

doszer judges whether a shell or image runs a game's programs from what it
declares. A shell holds `RUNTIME.TOML` at its root; an image has
`<name>.runtime.toml` beside it:

```toml
name = "Example Shell"
provides = ["win98", "win95"]
license = "MIT"
```

Tags: `dos`, `win31`, `win95`, `win98`, `winme`. `win98` implies `win95`,
`winme` both; nothing implies `win31`, so list it if the shell runs
Windows 3.x programs. Other tags are kept, not judged. Lint, the window's
need badge, the boot menu and the folder a game goes in under a subfolder
per system (`[layout]`) all read it. Without one, doszer guesses from the
file name: a name that says 3.1, 95, 98 or Me counts, any other is not assumed to be any Windows.
A manifest that doesn't parse is ignored. The
format is [specification §13](Specification).

A `[machine]` table (same keys as [DOSZ.TOML](Machine-Settings)) sets what
the runtime needs, e.g. `mem_size = 65536`. `doszer build` and `repack`
write it into the archive's `DOS.YML` for a game that names or embeds the
runtime; keys the game's own `[machine]` sets win. The archive's manifest
keeps only the game's own `[machine]`, so a changed runtime reaches the
game on the next repack. The runtime is read from the system directory.

A CD with both a DOS and a Windows version can use either; the DOS one
needs nothing extra. `init` picks the model from the programs' headers
([Init](Init#boot-model)).

Preparing shells and images for games: [Preparing a
shell](Preparing-a-Shell), [Windows 9x OS image](Windows-9x-OS-Image).
