## Parents

A parent (spec §5.3) holds files games share: a shell, a common library,
a games pack the games sit on. It's named `.dosp` so frontends listing
`.dosz` don't offer it as a game. The window lists parents on their own
page.

- **`convert FILE`** renames an archive to `.dosp` (`--to dosz` back),
  re-points the archives beside it that use it, and adds a minimal
  manifest to one built without doszer. Converting to `.dosp` removes
  `WINDOWS.BAT`, which would otherwise run in every child without its
  own.
- **`child PARENT`** lists the parent's programs. **`child PARENT
  PROGRAM`** builds a game over it, beside it, that starts `PROGRAM`: it
  names the parent, boots what the parent boots, starts the program the
  way `start` would, and takes the program's icon. `--name` names it
  (default: the program's file name).

For example, a Windows 3.x games pack on a floppy: Build > Import a disc
with the floppy image (Windows 3.x, Install first: its setup runs from
A:), then Convert to parent, then Create child for each game.

## Dependencies

`doszer deps FILE...` shows what an archive needs, as DOSBox Pure resolves
it: its parent markers, archive by archive (each looked up beside the one
naming it), and the shell or image the `AUTOBOOT.DBP` in effect boots. The
nearest archive's wins, since the chain merges into one C: with a child's
files on top.

```
SkiFree.dosz
└─ BOWEP.shell (parent; AUTOBOOT.DBP S*dosbox_pure/Win31, in effect)
   └─ dosbox_pure/Win31 (shell: /path/to/system/dosbox_pure/Win31.dosz)
```

A missing parent, a loop, two parent markers, or a missing shell or image
is reported, and exits 1. `--used-by` lists the archives beside `FILE`
that depend on it, at any depth: what a shared shell is holding up. A
game's right-click menu shows the same.
