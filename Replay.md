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

## Limits

Discs are ISO images or CUE sheets (the first data track is read; audio
tracks are ignored). Runs are logged like other commands. Extractors for loose files and CAB (stored, MSZIP, LZX) work; InstallShield
and Inno Setup archives, and cabinet sets spanning several files, do not.
