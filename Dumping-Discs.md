`doszer dump DIR` fills a source directory with disc images from a CD, an
existing image, a floppy or a game's archive, and checks them against
Redump or a floppy datfile.

## From a CD

`dump` runs the embedded [redumper](https://github.com/superg/redumper)
and writes `disc<N>.cue` and its tracks to `DIR`. Run it again for each
disc of a multi-disc game. Under WSL it runs the Windows redumper, since
WSL can't reach optical drives; `--drive E:` picks the drive.

- **Resuming**: redumper's work files are kept in `.<DIR>.doszer-dump`
  beside `DIR` until the dump is done, so a failed or interrupted dump
  resumes and re-reads only what's missing. Its log goes to
  `doszer/dumps` in the user cache.
- **Lead-out**: a drive that can't read the lead-out can't read the last
  samples a positive read offset shifts into it. They're left as zeros
  (as they almost always are on the disc) and reported.

## Redump check

Every track's size and SHA-1 is matched against Redump's IBM PC datfile:
`Verified`, the closest disc and the tracks that differ, or no match (a
bad dump, or a disc Redump doesn't have).

The datfile, first found:

1. `--dat` / `build.redump_dat` (any Logiqx datfile)
2. a copy from redump.info, fetched at most weekly into the user cache
3. the snapshot built into doszer (`make dat`)

A match links to `https://redump.info/disc/<id>/`, and the window opens it
from Info and the logs. An older manifest's redump.org link is followed to
redump.info. `doszer redump` shows the datfile in use, `--update` fetches
it, and given SHA-1s, track files, an image or an archive (its discs
rebuilt as Redump has them), it looks them up.

## From an existing image

`dump --from FILE` takes a CUE sheet with BIN or WAV files in any layout,
a bare ISO (one Mode 1 track), or a zip of either. It writes the same
`disc<N>.cue` and per-track files a dump would (each track from its pregap
to the next, `PREGAP` filled with zeros; track 1's pregap is dropped, as
Redump's layout has none) and checks them the same way. The original is
untouched. A sheet with no consistent layout is refused before anything
is written: track numbers outside 1-99 or not increasing, an index out
of order or going back, a FILE listed twice or that is a folder, an empty
track, a track that isn't whole sectors, a WAV whose data runs past its
end. A failed import leaves nothing in `DIR`. An image already imported into `DIR` (the same
CUE sheet and track bytes) is reused, not written again as the next
disc, so a retried import keeps one disc.

From there on, an imported disc is indistinguishable from a dumped one:
two exact copies build byte-identical archives, since §8.2 dates a disc's
files by its volume creation date.

### Read offsets

Rippers other than redumper (ImgBurn, for one) don't correct the drive's
read offset, so audio tracks don't match Redump (data tracks are fine).
`--offset SAMPLES` corrects it: the drive's offset as redumper's log
(`read offset: +6`) or AccurateRip's drive list gives it. `doszer redump
--offset SAMPLES IMAGE` checks without importing.

A disc that won't read cleanly in one drive may in another, or with
another program: check each image with `doszer redump` and import the one
that verifies.

## Floppies

`dump --floppy DRIVE` reads a disk to `disk<N>.img`: `A:` on Windows;
`/dev/fd0` or a USB drive's `/dev/sdX` on Linux. Under WSL, use
`doszer.exe` or attach the drive with usbipd. A failed track is re-read
sector by sector, five times each; a sector still unreadable is zeroed
and named. It prints the SHA-1 and warns about a size DOSBox Pure won't
mount or a disk without FAT (copy-protected or not DOS).

A floppy image given to `--from` (`.img`, `.ima`, `.vfd`) is copied as it
is. DOSBox Pure mounts the content's first floppy image as A:, so an
installer runs from there. The same image already in `DIR` under its name
is reused; a different one there is refused. A zip of floppy images and
nothing else (a disk set) imports each the same way, in name order, under
its own name; a zip with anything else in it is a game's files.

An ImageDisk image (`.imd`) is converted to `.img`, which DOSBox Pure
mounts and ImageDisk isn't. Only a PC disk converts: MFM, 512-byte
sectors, every track numbered alike. FM, other sector sizes, or sectors
missing from or added to a track's numbering (copy protection) are
refused, since no `.img` can hold them. Trailing cylinders with no
sectors are dropped. Sectors ImageDisk couldn't read, and tracks missing
from the image, are zeroed and named. Sectors read with a data error
are kept as read, and deleted-data marks are lost. Both are named.

With `--floppy-dat FILE` or `build.floppy_dat` (any Logiqx datfile, e.g.
[TOSEC](https://www.tosecdev.org/)'s `IBM PC Compatibles - Games - [IMG]`),
floppies are looked up by SHA-1. TOSEC publishes one pack with no
redistribution terms, so doszer neither fetches nor embeds it.

## Game archives

A `.zip` of installed files (as DOSBox game packs come), or a `.dosz`
without a valid manifest, is extracted into the source, each file keeping
its recorded date; `init` and `build` then give it a manifest. A zip
holding exactly one CUE sheet is treated as a disc image instead. An
archive with a valid manifest is refused: `repack` it.
