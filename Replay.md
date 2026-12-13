# Replay

`doszer replay MANIFEST OUT` installs a game from its discs without running
the installer. MANIFEST is a [Cork](https://github.com/DemiCloud/cork-install)
install manifest; OUT is a new folder.

```
doszer replay -d disc1.iso -d disc2.iso game.cork.toml /path/to/out
```

## What it checks

Nothing is written until everything checks out:

1. Each disc (`-d`, in manifest order) matches the manifest's media identity
   (label plus file listing, hashed).
2. Every file the manifest names is found on the disc and its size and hash
   match.
3. With default selections, the result hash matches the manifest's.

The files are staged in a hidden folder beside OUT and renamed into place;
on any failure the stage is removed. OUT must not exist.

## Options

- `--component NAME` picks an optional component (repeatable).
- `--set NAME=VALUE` fills a placeholder such as the install path
  (repeatable; the value may be empty).

On a terminal, discs the manifest needs but `-d` did not give are asked
for one by one (an empty answer stops); otherwise it is an error.

## To an archive

```
doszer make --cork game.cork.toml --from disc1.iso --from disc2.iso "Example Game"
```

`make --cork` runs `replay` into the source folder, then `init`, `start` and
`build`, as one session in the logs. The start program is the manifest's
`[meta] start` unless `--start` is given. `--component` and `--set` pass
through to `replay`; `--boot` and the other `make` options apply as usual.
`--from` gives the discs here; without it, a terminal asks for them. `--cork`
excludes `--drive`, `--floppy` and `--install`.

A tree of Win32 programs needs no Windows install. A shell in the system
directory that provides Windows 9x, such as Cork, runs the game. `--os`
names an OS image instead, and an image is used when no such shell exists.
A start program that is Win32 makes the game Windows even when the tree also
holds DOS programs. With neither, `make --cork` stops before building and names
the directory it looked in and `--os`; an archive that cannot boot Windows
is never written. `--boot dos` or `--boot shell` skips the check.

A manifest's `[[dir]]` entries (folders the game expects but the installer
makes empty) are created in the tree where they can be, and listed one a line
in `CORK.DIR` at its root. An archive keeps no empty folder, so `start` has the
guest make them ([Start](Start)).

Cork matches paths case-insensitively (ASCII only) and keeps the case of
each file's `to`; `[meta] start` may spell the path differently. `make`
matches it against the installed tree the same way, then gives `start` the
tree's own spelling (`doszer start` itself is case-sensitive). `--start` is
used as typed.

## Limits

Discs are ISO images or CUE sheets (the first data track is read; audio
tracks are ignored). Runs are logged like other commands. Extractors for loose files and CAB (stored, MSZIP, LZX) work; InstallShield
and Inno Setup archives, and cabinet sets spanning several files, do not.
