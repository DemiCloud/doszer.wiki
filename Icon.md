`[icon]` (spec §5.11) writes `DOSZ.ICO` into the archive's root, from:

- an ICO file;
- a PNG, GIF, JPEG or BMP up to 4096 px a side, converted (at most 256 px
  a side, centred on a transparent square);
- a Windows program's icon (NE or PE resources; `index` picks one).

The source is a file in the build, or, with `media`, a file on a disc,
which isn't added to the archive:

```toml
[icon]
media = "disc1"
path  = "AUTORUN.ICO"
```

`init` fills it in from the icon an `AUTORUN.INF` names (in the source
root or on a disc), else from the Windows program named after its folder
or the game. `--no-icon` skips it. `info` lists the icon's sizes, and the
window shows it.
