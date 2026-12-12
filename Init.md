`doszer init SOURCE` writes a commented `DOSZ.TOML`. It prints one line
per decision and why.

## Name

`--name`, else the source folder's name - unless the source has no disc
and its files are a [Pure DOS DAT](Inspecting-Archives) set (CRC-32 and
size of every file of the set, folders aside; the datfiles fetched when a
week old). Then the set's title names it, and its year helps the
Wikidata lookup for [`[ids]`](Game-Identifiers): The Ultimate Doom
installed from its CD, in a folder called `stuff`, is The Ultimate Doom.
`--no-ids` skips both lookups.

A matched set's DOSC file (Pure DOS DAT's tested launch settings,
fetched and cached, never built in) gives the manifest its root
`DOS.YML` settings: hardware keys as [`[machine]`](Machine-Settings)
(one speed key), and `run_input` as `boot.input` when the game has a
startup program. Its `run_path`, launch variants, patches and config
files are left. The Ultimate Doom gets `cpu_max_year = 1995`.

## Boot model

Without `--exec`, `--shell`, `--os` or `--boot`, the model comes from the
programs' executable headers: those installed in the source, else those
on its disc images. Helpers (setup, uninstallers, AutoRun menus, DirectX,
Acrobat Reader, registration cards) are ignored when there's anything
else.

| Programs | Model |
|---|---|
| DOS only | Plain |
| DOS and Windows | Plain (the DOS version); `--shell`/`--os` pick Windows |
| Windows 3.x | Shell |
| Windows 95/98 | A shell that provides Windows 9x (Cork), else an OS image |

The shell or image is `defaults.shell`/`defaults.os` if set, else the
first of these found in the system directory, at any depth:

- **Shell**: `Windows 3.1`, `Windows 3.11`, `Win31`, `Win311`, `WFW311`
- **Image**: `Windows 98 (games)`, `Windows 98`, `Win98`, `Windows 98 SE`,
  `Win98SE`, then, if nothing needs 98, `Windows 95 (games)`,
  `Windows 95`, `Win95`

For Windows 95/98 programs a shell in the system directory whose runtime
provides Windows 9x comes first, with no `defaults.os` needed; `--os`
picks an image instead; `--boot os` still prefers the shell.

A configured name is used whether or not it exists here, since the archive
may be played elsewhere. `--boot dos|shell|os` forces the model and still
picks the shell or image as above.

## Start program

Under the plain model, `init` sets `exec` when one program stands out,
with helpers set aside (also DOS extenders, sound setup, VESA tools,
archivers, catalogues, order forms):

1. the only DOS program installed, or
2. of several, the only one named like its folder or the game
   (`DESCENT2/DESCENT2.EXE`).

If the game's own batch file runs it, `exec` is the batch file. That's the
shallowest batch file whose main command it is: the last command no
earlier line ran, so a driver loaded before and unloaded after doesn't
count (Sierra's `sierra -o resource.cfg`). A batch file that pauses or
runs a helper is never picked. Every path component must be 8.3.

## Discs

Every CUE sheet in the source becomes a `[[source.media]]` entry with its
track hashes (spec §7.2), labelled with the sheet's name; `--no-media`
skips this. Sheets with Ogg tracks can't be hashed and are skipped.

A disc whose raw tracks match Redump's datfile also gets `redump_name`,
`redump` (its page) and each track's `redump_sha1`. A built archive keeps
data as 2048-byte sectors, but the rest of each raw sector follows from
it: Mode 1 sync, header, EDC and ECC from the address and data, and Mode 2
XA subheaders from the disc's file system. So `verify` rebuilds the raw
tracks and checks them against `redump_sha1` (spec §5.6). Audio is
checkable only as WAV with a silent pregap. `--audio wav` keeps a disc
fully checkable; `init` notes audio tracks on one line.

`doszer redump FILE.dosz` does the same lookup on any archive, whatever
its manifest says.

## Icon and IDs

See [Icon](Icon) and [Game identifiers](Game-Identifiers). `--no-icon`
and `--no-ids` skip them.
