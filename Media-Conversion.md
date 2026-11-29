`build` and `repack` convert every disc image in the build (spec §6.4):
data tracks become ISO, raw CD-DA becomes Ogg Vorbis or WAV, and the CUE
sheet is rewritten to match. Each converted track is exactly its §7.2
normalized content, so the result re-hashes to the manifest's track
hashes.

- **Ogg Vorbis**: `ffmpeg`'s `libvorbis` at `build.ogg_quality` (default
  6), with `-fflags +bitexact -flags +bitexact`, so the same ffmpeg and
  libvorbis produce identical files. WAV is written directly.
- **Parallel**: one track per CPU, into a temporary `.doszer-build-*`
  directory beside the output, removed afterwards.
- **Extraction**: a data track `[[extract]]` reads is used in place if
  it's already 2048-byte sectors (ISO, `MODE1/2048` BIN), else copied to a
  temporary `.doszer-media-*.iso` while it's being identified.
- **Repack**: disc images inside the archive are streamed, never loaded
  whole.
- **Left alone**: a sheet whose files aren't all in the build, or that
  uses `MOTOROLA` (big-endian) files, stays unconverted with a warning (a
  failure under `--strict`). Already-encoded audio (any `FILE` type but
  `BINARY`) is kept as it is, whatever `[pack].audio` says.
- **Idempotent**: a sheet already in converted form plans to nothing.
  `verify` reports any sheet §6.4 would still change.
