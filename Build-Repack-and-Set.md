`build` makes an archive from a source directory. `repack` rebuilds one
from its embedded manifest, or from `--manifest FILE` (an edited copy, or
one retrofitted onto a legacy archive). `set` changes an archive's parent,
shell or OS image in place. Disc conversion: [Media
conversion](Media-Conversion).

## Output

`build` writes `<name>.dosz` in the current directory by default,
`repack` beside its input (replacing it when the name matches). `--name`
overrides the manifest's `name`, which defaults to the source directory's
name. A name must be a plain file name on every system (spec §11): no
`/ \ : * ? " < > |`, no control characters, no leading dot, no device
name such as `NUL`, at most 200 characters; so an archive's name can't
send its output anywhere else. `init`, `make`, `child` and the window
derive names that meet it (a folder `Game.` gives `Game`, a program
`NUL.EXE` gives `NUL_`). An output inside the source is replaced, not
collected into the next build.

The ZIP comment holds the game's name, the doszer version and the project
URL. It has no date, so the same source built twice by the same doszer is
the same file. It's outside the reproducibility rules (§8.4), and `verify`
ignores it.

`repack` copies every entry it doesn't change through still compressed,
and writes it exactly as a fresh build would, so repacking a doszer
archive reproduces it byte for byte.

## Disc checks

Each `[[source.media]]` entry is matched against the build's disc images
(spec §7.3). Ogg tracks can't be checked and are skipped with a warning.
A disc not found fails the build only if `[[extract]]` reads it; otherwise
it's a warning (a failure under `--strict`).

## Paths

- Paths match case-insensitively (spec §2). Two files differing only in
  case are one: the one sorting last wins (`readme.txt` over
  `README.TXT`), with a warning (a failure under `--strict`).
- Manifest paths and entry names are `/`-separated, with no empty, `.` or
  `..` component and no `\`. `GAME/./X.TXT`, `GAME//X.TXT` or a trailing
  `/` are rejected, not cleaned. `[[extract]] from = "/"` is the disc's
  root.
- `build` rejects a source file name containing `\`.
- `repack` normalizes legacy entry names: `GAME\X.TXT`, `./GAME/X.TXT` and
  `/GAME/X.TXT` become `GAME/X.TXT`. An entry escaping the archive
  (`../X.TXT`) or two entries with one path are errors.

## Dry run and flattening

`build --dry-run` prints the planned trim, flatten, media conversion and
rewrites without writing anything. For each path flattening moves, it
searches files up to 8 MB for references, suggests `[[layout.rewrite]]`
rules, and reports references in binary files (any NUL byte), which can't
be rewritten. A rewrite applies to any NUL-free file its `files` patterns
name (spec §6.5).

`--flatten` (on `build` and `repack`) turns flattening on and records it
in the archive's manifest: `flatten = true`, the suggested rewrites, and
`boot.exec`, `boot.disc` and the icon path updated. An installer's
`C:\DYNAMIX\BAKCD` becomes `C:\BAKCD`, and `directory = \DYNAMIX\BAKCD` in
its `RESOURCE.CFG` with it. The window flattens by default.

## Embedding a shell

`--embed` (on `build` and `repack`) merges the shell an archive names into
the archive, copies its `RUNTIME.TOML`, and replaces `shell` with
`exec = C:\WINDOWS.BAT` (or the shell's own `AUTOEXEC.BAT`,
`WINDOWS\WIN.COM`). The result is a plain archive: it needs no shell in
the system directory, and repacking it changes nothing further. Never
default; the window has an "Embed shell" checkbox when adding a game and
in the editor.

A shell is embedded only if its `RUNTIME.TOML` says `redistributable =
true`. `--embed-private` overrides that for your own use and writes a
"do not distribute" note into the archive comment, which repacks keep. The
shell is looked up as `NAME.dosz` in the system directory. Spec §13.2.

An archive that holds a runtime is called static: the game list and the
player's status bar show it as `Cork 1.2 (static)` (name and `version` from
its `RUNTIME.TOML`), and `info` shows the same under "Provides".

Embedding appends a `[[files]]` table to the archive's `RUNTIME.TOML` for
each file it added: path, size and CRC-32. `repack --unembed` makes the
archive dynamic again: it removes the listed files that are still as listed
(a file you changed, or one the list doesn't name, stays), drops
`RUNTIME.TOML` and names the shell, found in the system directory by the
name and version in `RUNTIME.TOML`. `repack --shell NAME` names another
shell in its place; with `--embed` it embeds that one, which swaps the
static runtime. If the archive's shell is not in the system directory,
`--unembed` can't name it and stops; `--shell NAME` (an upgrade, once the
system directory holds a newer version) names it, and the files at NAME's
paths are replaced whether changed or not.

`repack --remove PATH` (repeatable) leaves out a file or a folder and
everything under it. It cleans up an archive that names a shell but still
holds the runtime's files with no `RUNTIME.TOML`: those files win over the
shell's, so `--remove CORK` lets the system copy through.

In the window, Edit opens a static archive as its shell, with "Embed shell"
checked and the runtime versions shown beside it. Uncheck it and save to
link the shell again; pick a newer shell and keep it checked to upgrade.
Info shows the runtime's version, in the archive or linked.

## set

```sh
doszer set --os 'dosbox_pure/Win98:dosbox_pure/Windows 98' *.dosz
doszer set --parent 'Base Game (v2).dosz' 'Expansion.dosz'
doszer set *.dosz        # show each archive's settings
```

`OLD:NEW` changes only archives currently set to exactly `OLD` (DOSBox
Pure matches names exactly). A bare `NEW` changes every archive the
setting applies to: `--os` those booting an image, `--shell` those booting
a shell. Only the manifest, `AUTOBOOT.DBP` and the parent marker are
rewritten and everything else is copied through, so it takes seconds. The
result is what `repack` would make from the edited manifest.

`manifest FILE.dosz` prints the embedded manifest, to edit and pass to
`repack --manifest`.

## Warnings

`build`, `repack` and `set` warn when `boot.shell` or `boot.os` isn't in
the system directory here, or differs only in case. It's a warning, not an
error, since archives may be played elsewhere, and it's skipped without a
system directory.

None of them writes a root `.parent` file other than the manifest's
marker: DOSBox Pure refuses an archive with two.
