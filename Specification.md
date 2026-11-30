A summary of the [DOSZ Manifest
Specification](https://github.com/DemiCloud/doszer/blob/main/spec/MANIFEST.md),
format version 1 (draft). The specification is normative; this page isn't.
It describes the format, not doszer: other tools can implement it.

## What it defines

A `DOSZ.TOML` manifest describes how to build a `.dosz` archive that
DOSBox Pure runs with no per-game frontend configuration. A manifest is
two things at once:

- **Build description**: how an archive was made from a source
  directory, so it can be rebuilt the same way. It travels inside the
  archive.
- **Recipe**: with the user's own discs, it reproduces the archive
  without anyone distributing the game's files.

It defines the manifest (§5), the processing steps (§6), how discs are
identified (§7), the archive's exact structure (§8), when two archives
count as the same (§9), conformance levels (§10), validation (§11) and
what a frontend must provide (§12). It defines no command line or
configuration file.

## Boot models (§4)

| Model | Manifest key | OS comes from | Game files appear on |
|---|---|---|---|
| Plain | `exec` (or nothing) | DOSBox Pure's built-in DOS | C: |
| Shell | `shell` | A `.dosz` in the system directory, merged under the archive | C: |
| OS image | `os` | A `.vhd`/`.img` in the system directory, booted | D: (discs on E:) |

Shells and images are named by their path in the system directory,
without extension, and never shipped in the archive.

## The manifest (§5)

| Table | Holds |
|---|---|
| top level | `format = 1`, `name`, `notes` |
| `[boot]` | `exec`/`shell`/`os` (at most one), `parent`, `disc` to mount, `skip` frames, `input` keys to type from startup (`(enter)`, `(wait:N)`, `(waitmodechange)`, ...) |
| `[layout]` | `trim` globs, `flatten`, `[[layout.rewrite]]` text replacements |
| `[pack]` | `store` (extensions kept uncompressed), `audio` (`ogg` or `wav`) |
| `[[source.media]]` | Each disc: `id`, `label`, its tracks' normalized SHA-1s, and optionally its Redump name, page and raw track hashes |
| `[[extract]]` | Copy a path from a disc's ISO 9660 file system into the build |
| `[[file]]` | A file whose text is in the manifest (a `WINDOWS.BAT`, say) |
| `[[input.pad]]` | Up to 8 gamepad ports: RetroPad controls bound to 1-4 keyboard, mouse, joystick or frontend actions with labels, plus an action wheel of up to 100 items |
| `[icon]` | An ICO, image, or program's icon resource, from the build or a disc |
| `[machine]` | Emulated hardware: CPU type and one speed (cycles, kHz or year, or a ceiling), memory, video card, sound card and MIDI, volumes |
| `[ids]` | Wikidata, MobyGames, PCGamingWiki and IGDB identifiers |

Keys starting with `x-` are for implementations (doszer uses
`[x-doszer]`); any other unknown key is an error. Paths use `/`, are
relative, and match case-insensitively, as the guest file systems do.

`.dosp` is the recommended extension for a parent that isn't a game on
its own, so frontends listing `.dosz` don't offer it.

## Processing (§6)

An implementation must produce the same result as these steps, in order:

1. **Collect**: the source's files, then `[[extract]]`, then `[[file]]`.
2. **Trim**: remove `trim` matches.
3. **Flatten**: collapse folders holding a single folder, if asked.
4. **Media**: convert each disc image track by track: data to a
   2048-byte-sector ISO, raw CD audio to Ogg Vorbis or WAV, and a new CUE
   sheet with pregaps as `PREGAP` so every track keeps its position. A
   sheet matching a `[[source.media]]` entry is renamed after the game.
5. **Rewrite**: apply `[[layout.rewrite]]` to NUL-free files.
6. **Text**: `.BAT`, `.INI`, `.CONF` and `CONFIG.SYS` get CRLF endings.
7. **Exclude**: `desktop.ini`, `Thumbs.db`, `.DS_Store`, `._*`,
   `Zone.Identifier` streams.
8. **Runtime files**: generated at the root, byte for byte as specified:

| File | From | Read by DOSBox Pure as |
|---|---|---|
| `AUTOBOOT.DBP` | `exec`/`shell`/`os`, `skip`, `disc` | What to start |
| `<parent>.parent` | `parent` | The parent marker (empty) |
| `PADMAP.DBP` | `[[input.pad]]` | The controller mapping |
| `DOS.YML` | `input`, `[machine]`, port 1's bindings and labels | Startup keys, hardware, labels and the reset mapping |
| `DOSZ.ICO` | `[icon]` | (a frontend's icon) |
| `DOSZ.TOML` | the manifest | (the build description) |

## Disc identification (§7)

A disc is identified by its tracks' content, not its file format: the
**normalized track hash** is the SHA-1 of a data track's 2048-byte user
data, or an audio track's PCM samples, from INDEX 01. A BIN/CUE, an ISO
and a converted archive of the same disc hash alike. A build must fail
if `[[extract]]` reads a disc that isn't found; Ogg tracks can't be
checked and are skipped with a warning.

Redump's raw hashes are recorded alongside. A converted Mode 1 or Mode 2
Form 1 track's raw sectors (sync, header, EDC/ECC, XA subheaders) follow
from its data, so an implementation may rebuild them and check an
archive against Redump.

## The archive (§8)

A ZIP using only Store and Deflate (`.ogg` and `store` extensions
stored), with a deterministic structure:

- entries sorted by path, no directory entries, no extra fields (but
  ZIP64's for a file of 4 GiB or more), zero external attributes;
- each entry dated by its source: a file's own time, a disc file's
  recorded time, a whole disc image's volume creation date, and
  1980-01-01 for generated files. Two people dumping the same disc build
  identical archives.

The archive embeds its manifest as `DOSZ.TOML`, padded to a multiple of
4096 bytes so most edits keep its size (DOSBox Pure lays out an OS
image game's D: save by file sizes). The ZIP comment is free for build
information and outside every rule.

## Equivalence and conformance (§9, §10)

Two archives are **equivalent** when they hold the same paths with the
same content, ignoring `DOSZ.TOML`, Ogg Vorbis output and a JPEG-sourced
icon (encoders and decoders vary). A recipe that must reproduce exactly
sets `audio = "wav"`.

| Level | Covers |
|---|---|
| Builder | Manifest, processing, archive, equivalence, without discs |
| Recipe | Builder, plus `[[extract]]`, `[[file]]`, icons from discs and disc identification |

doszer conforms at the Recipe level.

## Validation (§11)

Manifests violating a rule are rejected: one boot model, valid paths,
unique media IDs, well-formed hashes, known actions and labels, valid
`[machine]` and `[ids]` values. Builds are rejected that would ship a
shell's own `WIN.INI`, `SYSTEM.INI`, `PROGMAN.INI` or `.GRP` files, or a
`DOSBOX.BAT` (which would bypass `AUTOBOOT.DBP`) under the shell or OS
image model. A trim, rewrite or disc that matches nothing is a warning.

## Frontend requirements (§12)

| Core option | Value | Why |
|---|---|---|
| `dosbox_pure_bootos_ramdisk` | `true` (Discard) | OS images are shared and never modified; every session starts clean |
| `dosbox_pure_menu_time` | `0` | Closing when the game ends |

An OS image must, at startup, run `D:\WINDOWS.BAT` if the archive has
one and then shut down, or else offer a shell; and must not AutoRun
discs. doszer's [`prepare os`](Windows-9x-OS-Image) makes such an image,
and [`prepare shell`](Preparing-a-Shell) the Windows 3.x equivalent.
