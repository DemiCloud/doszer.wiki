`info`, `verify`, `lint` and `env`.

## info

An archive's size, two SHA-256 hashes, then its name, boot model, parent
chain, programs, compression, discs, gamepad files, VM settings one per line, resolved and marked `[Manual]`, `[DOS.YML]` (set there, as by a runtime), `[Auto]` or `[Default]`, what a shell provides and needs (`RUNTIME.TOML`), `notes` and archive
comment.

| Hash | Covers | Changed by |
|---|---|---|
| `SHA-256` | The file, as `sha256sum` prints it | Anything, including `notes` or another doszer version |
| `Content` | Every file but `DOSZ.TOML`: what equivalence compares (spec §9) | A game file, the boot model, a gamepad mapping, re-encoded Ogg Vorbis audio |

The content hash can be checked without doszer. In the unzipped archive:

```sh
find . -type f ! -name DOSZ.TOML | LC_ALL=C sort | sed 's|^./||' | xargs -d '\n' sha256sum | sha256sum
```

- **Programs**: the oldest system that runs them all, from their
  executable headers (MZ, NE, PE): DOS, Windows 3.1, Windows 95, Windows
  98.
- **Discs**: each image's tracks, the `[[source.media]]` entry declaring
  it, its track hashes (§7.2) and any Redump match recorded with them.
- **Parents**: each looked up beside the archive that names it.

Given a source directory, `info` shows what `init` and `build` start
from: its `DOSZ.TOML`, programs and what they need, files and disc images.
Trim, extract and conversion aren't applied.

### Archives without a disc

An archive whose files are a set in the [Pure DOS
DAT](https://github.com/PureDOS/DAT) is identified by it: every file
matched by name, size and CRC-32 from the central directory. It shows as
`PureDOS:` in `info` and a PureDOS tag in the window. The datfiles are
fetched into the user cache (`doszer/puredos/`) weekly and never built in,
since they state no redistribution terms. Disc games are left to Redump:
Pure DOS lists discs as CHD.

### Cache

Hashes are cached in the user cache (`doszer/info/`), keyed by the
archive's size, mtime, central directory and comment, so any change
misses. `info`, `lint` and the window share it. It's safe to delete.

## imports

`doszer imports FILE` reads every program in an archive (`.exe`, `.dll`,
`.ocx`, `.drv`, `.scr`, `.cpl`, `.vxd`) and lists the functions they import,
grouped by DLL: the list a Windows replacement shell has to provide. A DLL
the archive carries itself is marked "(in the archive)"; the rest come from
the system. Imports by ordinal show as `#5`, delay-loaded ones are marked
in the structured formats. DOS and 16-bit (NE) programs have no imports and
are left out; a Windows program that can't be read is listed as skipped.
`--format json` also gives each program's imports, machine and subsystem
version. Only the archive's own files are read, not its parents'. The result is
cached in the user cache directory (`doszer/imports`), keyed like the hash
cache by the archive's size, modification time and central directory, so
it's computed once per state of the archive; it's never stored in the
archive or its manifest.

## verify

Checks archives against their embedded manifest and the specification:
§11's content rules, §6.4 conversion, §6.6 text normalization, §6.7
exclusions, §8 determinism, and the runtime files' bytes (`AUTOBOOT.DBP`,
`PADMAP.DBP`, `DOS.YML`) against what the manifest implies. A
`[[source.media]]` entry no disc matches is a warning. `--all [DIR...]`
checks every `.dosz` and `.dosp` below; any failure exits 1.

## lint

Warns about what makes an archive worse without making it wrong. Always
exits 0.

| Check | Warns when |
|---|---|
| `manifest` | None embedded: `repack` can't rebuild it |
| `icon` | No `DOSZ.ICO` (games only) |
| `media` | A disc image no `[[source.media]]` entry identifies |
| `audio` | CD audio in WAV the manifest didn't ask for |
| `chain` | A parent, shell or OS image is missing |
| `os` | Its programs need a newer Windows than the image it boots (by the image's name) |
| `imports` | Its programs import functions from a library the booted shell carries (`SYSTEM/KERNEL32.DLL`, say) that the shell's copy doesn't export. Libraries the archive bundles, ones the shell lacks and delay-loaded imports aren't judged; OS images aren't read (cached) |
| `type` | A `.dosz` used as a parent with no programs, or a `.dosp` nothing uses |
| `start` | No program to start: DOSBox Pure's start menu opens |
| `pad` | Port 1 rebinds `l3` without binding `menu`; wheel items nothing opens; a `wheel` with no items; keyboard bindings without labels |
| `ids` | No [`[ids]`](Game-Identifiers), though exactly one game in the built-in Wikidata snapshot has the archive's name (Info's Save IDs adds them) |

## env

What doszer finds on this machine: config files; the system and save
directories and where each came from (flag, setting, `./system`, beside
doszer, RetroDECK); the shells and OS images DOSBox Pure would list
(dynamic VHDs flagged, since `install` refuses them); whether
`defaults.shell`, `defaults.os` and `install.os` exist here; the Redump
datfiles; ffmpeg.
