Every setting is also a flag. Precedence, highest first:

1. flags
2. `<source>/DOSZ.TOML`'s `[x-doszer]` table (per game; `repack` has no
   source, so it skips this layer)
3. the config file: `config.toml` beside the executable (portable), else
   `$XDG_CONFIG_HOME/doszer/config.toml` (`%APPDATA%\doszer\config.toml`
   on Windows)
4. defaults

A `config.toml` in the working directory is never read: it belongs to
some other program. Relative paths are relative to the file that sets
them.

```toml
[paths]
roms    = "/path/to/roms"          # or a list: ["/path/to/roms", "/other/roms"]
system  = "/path/to/system"        # DOSBox Pure's system directory (shells, OS images)
saves   = "/path/to/saves"
sources = "/path/to/sources"       # where dumped and imported games are kept

[layout]
systems   = false                  # true: a subfolder per system in each games folder
dos       = "dos"
windows3x = "windows3x"
windows9x = "windows9x"

[defaults]
os    = "dosbox_pure/Windows 98 (games)"  # init's image for Windows 9x games
shell = "dosbox_pure/Windows 3.1"         # init's shell for Windows 3.x games

[build]
ogg_quality = 6
redump_dat  = "/path/to/datfile.dat"      # instead of Redump's
floppy_dat  = "/path/to/tosec.dat"        # identifies floppy images

[install.os]                       # boot.os -> image install sessions boot instead
"dosbox_pure/Win98 (games)" = "dosbox_pure/Win98"

[install.templates]                # pristine images for install --from IMAGE
"dosbox_pure/Win98" = "/path/to/Win98.template.vhd"
```

In a manifest:

```toml
[x-doszer.build]
ogg_quality = 10
```

`install.os` and `install.templates` merge by key across layers; every
other setting is replaced whole by the most specific layer.

## Default directories

The first that exists:

| Setting | Defaults |
|---|---|
| `paths.roms` | `./roms`, `roms/` beside doszer, RetroDECK's `roms_path` |
| `paths.system` | `./system`, `system/` beside doszer, RetroDECK's `bios_path` |
| `paths.sources` | `./sources`, `sources/` beside doszer, the data folder's `sources` once set up (`~/.local/share/doszer/sources`, `%USERPROFILE%\doszer\sources`); until then a temporary folder |
| `paths.saves` | `./saves`, `saves/` beside doszer; for `run`, RetroDECK's `saves_path/<folder>` for an archive under its `roms_path`; doszer's cache once set up; until then a temporary folder per game |

RetroDECK's paths come from its `retrodeck.json`, read-only. Its
`saves_path/<folder>` matches RetroArch's sort-by-content-directory, so
`run` and RetroDECK share saves.

`doszer env` and `doszer config` show which applies and where it came
from.

## Games folder layout

`layout.systems` decides where games go in each `paths.roms` folder, and
nothing else does:

- `false` (the default; portable and user profile setups): in the folder
  itself. The window lists archives at any depth below it.
- `true` (the RetroDECK setup): in a subfolder per system, named by
  `layout.dos`, `layout.windows3x` and `layout.windows9x` (ES-DE's names
  by default; two systems may share one). A game's system comes from what its
  shell or OS image provides (its runtime manifest, else a Windows version
  in its name): 3.x or 9x; no runtime, or one that provides no Windows,
  goes in `layout.dos`. `make` and
  the window's Import a disc and Build a folder build into it (created
  when needed), so the folder is known only after `init` has chosen the
  boot model; the window lists only these subfolders.

Flags: `--layout flat|systems` and `--folders DOS,WIN3X,WIN9X` on `make`
and `gui`. A folder name is one plain name, never a path.

## doszer config

`config` lists every setting, its value and its source. Keys are dotted
(`paths.system`, `build.ogg_quality`; tables: `install.os.NAME`,
`install.templates.NAME`).

- `config set KEY VALUE...` / `config unset KEY` edit the user config
  file (`--file` another), keeping comments. Only `paths.roms` takes
  several values. A relative path is resolved from the working
  directory, and stored relative to the file if it lies below it.
- `config init [FILE]` writes a commented file of every setting (`-` for
  stdout); `--current` writes the settings in effect instead of defaults.

## Portable

A `config.toml` beside the executable makes doszer portable: `system/`,
`saves/` and `roms/` beside it are the defaults, and `state/` holds play
time, window state and logs.

`doszer env portable [DIR]` sets this up in `DIR` (default: doszer's own
folder): a copy of the executable, the three folders, and a commented
`config.toml` with the current settings minus directories.

- `--copy` also copies the system directory's shells and images (and
  soundfonts, MT-32 ROMs), every `.dosz` under the ROM directories with
  its parents, and their saves. Other systems' BIOS files and ROMs stay
  behind.
- `--from FILE` takes settings and directories from `FILE` (implies
  `--copy`).
- Files already there with the same size are skipped, so re-running
  copies only what's new.

## Before setup

Until a config file exists, doszer writes nothing of its own: `run` saves
into a temporary folder removed afterwards, and the window keeps play time
in memory. Caches (the extracted core, Redump's datfile) are kept. The
window asks on first run ([Window](Window#first-run)).
