Generated from `doszer COMMAND --help`. Options are GNU-style: short forms combine (`-nf`), values attach with `=` or follow, options go before or after arguments, `--` ends them.

```
Usage: doszer COMMAND [options] [ARG...]
       doszer FILE.dosz

Commands:
  dump       dump a CD or floppy disk into a source directory
  redump     show the Redump datfile in use, or check tracks against it
  make       make an archive from a CD, a disc image, a game's archive or folder
  init       write a commented DOSZ.TOML into a source directory
  build      build an archive from a source directory
  install    run an installer and extract the result into a source
  replay     install from discs by a Cork manifest into a new folder
  start      list or set the program a source's game starts with
  run        play an archive in DOSBox Pure
  trace      run a game with call tracing on and summarise what it did
  repack     rebuild an archive from its embedded manifest
  manifest   print an archive's embedded manifest
  convert    make an archive a parent (.dosp) or a game (.dosz)
  child      list a parent's programs, or make a game over it starting one
  set        change archives' parent, OS image or shell in place
  pad        show a game's gamepad mapping, or take the one made in DOSBox Pure
  cork       install or update the Cork runtime from its latest release
  prepare    make a game-ready copy of a Windows shell or OS image
  info       show what an archive or source directory holds
  deps       show what archives need: parents, shell or OS image
  imports    list the Windows functions an archive's programs import
  verify     check archives against their manifests and the specification
  lint       warn about what makes archives worse without making them wrong
  export     copy archives, with what they need, into a frontend's folders or a ZIP
  logs       list recorded runs, show one, pack them into a ZIP, or delete them
  env        show the directories, images and tools doszer finds here
  config     show, change or write doszer's configuration
  gui        open the window listing the archives in the ROM directory
  associate  make doszer open .dosz files in Explorer, with its icon
  version    show the versions of doszer and the programs it embeds

Options:
  -h, --help              show this help
  -V, --version           show version
```

## Output

On a terminal, a spinner shows the current step and `✓`/`✗` the finished
ones; piped, only results, warnings and errors. `--format` takes:

| `FMT` | Output |
|---|---|
| `fancy` | Text with progress. Default on a terminal. |
| `plain` | Text without it. Default when piped. |
| `json`, `yaml`, `toml` | The result alone, on stdout (`info`, `verify`, `lint`, `export`, `deps`, `set`, `version`). Several archives are a list under `archives`. |
| `csv` | One row per archive (`info`: its single-valued fields) or program. |

Warnings and errors go to stderr. A failed archive under a structured
format appears in the result (`ok = false`, `errors`), and doszer exits 1.

## dump

```
Usage: doszer dump [options] DIR

Options:
      --dat FILE          datfile to verify against (default: build.redump_dat, else Redump's)
      --drive DRIVE       drive to read, e.g. E: or /dev/sg1 (default: first drive with a disc)
      --floppy DRIVE      floppy drive to read to an image, e.g. A: or /dev/fd0
      --floppy-dat FILE   datfile to identify floppy images by (default: build.floppy_dat)
      --from FILE         import a disc image (.cue, .iso, or a .zip of one), a floppy image (.img, .ima, .vfd, .imd, or a .zip of them) or a game's archive (.zip, or a .dosz without a valid manifest)
      --offset SAMPLES    --from: drive read offset the image's audio wasn't corrected for
      --no-log            don't record this run in the logs
      --format FMT        output: fancy, plain (default: fancy on a terminal)
  -h, --help              show this help
```

See [Dumping discs](Dumping-Discs).

## redump

```
Usage: doszer redump [options] [SHA1|FILE|IMAGE|FILE.dosz...]

Options:
      --dat FILE          datfile to use (default: build.redump_dat, else Redump's)
      --offset SAMPLES    drive read offset a CUE image's audio wasn't corrected for
      --update            fetch Redump's current datfile now
      --format FMT        output: fancy, plain (default: fancy on a terminal)
  -h, --help              show this help
```

See [Dumping discs](Dumping-Discs).

## make

```
Usage: doszer make [options] --drive DRIVE | --floppy DRIVE | --from FILE... NAME [OUTPUT.dosz]
       doszer make [options] --cork MANIFEST [--from DISC...] NAME [OUTPUT.dosz]
       doszer make [options] DIR [OUTPUT.dosz]

Options:
      --audio FMT         CD audio encoding: ogg or wav
      --boot MODEL        boot model: dos, shell or os (default: from the programs)
      --component NAME    --cork: component to install (repeatable)
      --cork MANIFEST     install from the discs by a Cork manifest (--from: the discs)
      --dir PATH          install: the folder to extract when several changed
      --discs N           --drive, --floppy: discs or disks to dump, asking for each (default: 1)
      --display MODE      Windows 9x: switch to WxHxBPP first (640x480x8: 256 colours)
      --drive DRIVE       dump the CD in DRIVE
  -n, --dry-run           print the first commands without running them
      --flatten           collapse single-folder chains, recording it in the manifest
      --floppy DRIVE      dump the floppy disk in DRIVE
      --from FILE         import a disc or floppy image or a game's archive (repeatable, one per disc)
      --install           run the game's setup in DOSBox Pure first
      --os PATH           OS image for Windows 9x, in the system directory, without extension
      --set NAME=VALUE    --cork: placeholder value (repeatable)
      --start PROGRAM     program the game starts with (default: asked, else the likely one)
      --rom-dir DIR       archive directory (default: paths.roms, else ./roms, else RetroDECK's)
      --layout LAYOUT     games in the archive directory: flat or systems (default: layout.systems)
      --folders LIST      systems' subfolders: DOS,WIN3X,WIN9X (default: layout's)
      --system-dir DIR    DOSBox Pure system directory (default: paths.system, else ./system, else RetroDECK's)
      --format FMT        output: fancy, plain (default: fancy on a terminal)
  -h, --help              show this help
```

See [Getting started](Getting-Started#make).

## init

```
Usage: doszer init [options] SOURCE

Options:
      --audio FMT         CD audio encoding: ogg or wav (keeps every track verifiable)
      --boot MODEL        boot model: dos, shell or os (default: from the programs)
      --exec PATH         plain model: DOS program to run at startup
  -f, --force             overwrite an existing manifest
      --name NAME         canonical name (default: source directory name)
      --no-icon           don't look for the game's icon
      --no-ids            don't look the game up (Pure DOS DAT, Wikidata) for its name and [ids]
      --no-media          don't identify disc images in the source
      --os PATH           OS image model: OS image path, without extension
      --shell PATH        shell model: system shell path, without extension
      --system-dir DIR    DOSBox Pure system directory (default: paths.system, else ./system, else RetroDECK's)
      --no-log            don't record this run in the logs
      --format FMT        output: fancy, plain (default: fancy on a terminal)
  -h, --help              show this help
```

See [Init](Init).

## build

```
Usage: doszer build [options] SOURCE [OUTPUT.dosz]

Options:
  -n, --dry-run           print the build plan without writing an archive
      --embed             include the shell's files instead of naming the shell
      --embed-private     embed a shell that is not redistributable (noted in the archive)
      --flatten           collapse single-folder chains, recording it in the manifest
      --name NAME         override the manifest's effective name
      --ogg-quality N     Ogg Vorbis quality, -1 to 10 (default: build.ogg_quality, else 6)
      --strict            fail on any warning
      --no-log            don't record this run in the logs
      --format FMT        output: fancy, plain (default: fancy on a terminal)
  -h, --help              show this help
```

See [Build, repack and set](Build-Repack-and-Set).

## install

```
Usage: doszer install [options] SOURCE

Options:
      --content FILE      archive a --from save was made over
      --dir PATH          folder to extract, relative to the drive root
      --drive LETTER      OS image session: drive to extract from, c or d (default: d, else c if d is unchanged)
  -n, --dry-run           report without writing
  -f, --force             overwrite differing files in the source
      --from FILE         extract from this .sav, .pure.zip, .vhd or .img instead
      --keep              keep the session's save files
      --os PATH           OS image to boot instead of boot.os (default: install.os, else boot.os)
      --save-dir DIR      DOSBox Pure save directory (default: paths.saves, else ./saves, else doszer's once set up)
      --system-dir DIR    DOSBox Pure system directory (default: paths.system, else ./system, else RetroDECK's)
      --template FILE     pristine image to compare a --from image against
      --no-log            don't record this run in the logs
      --format FMT        output: fancy, plain (default: fancy on a terminal)
  -h, --help              show this help
```

See [Install](Install).

## replay

```
Usage: doszer replay [options] MANIFEST OUT

Options:
      --component NAME    component to install (repeatable; default: the manifest's)
  -d, --disc FILE         ISO or CUE of the next disc, disc 1 first (repeatable)
      --set NAME=VALUE    placeholder value (repeatable)
      --format FMT        output: fancy, plain (default: fancy on a terminal)
  -h, --help              show this help
```

See [Replay](Replay).

## start

```
Usage: doszer start [options] SOURCE [PROGRAM]

Options:
      --display MODE      Windows 9x: switch to WxHxBPP first (640x480x8: 256 colours)
  -n, --dry-run           show the change without writing
  -f, --force             replace an existing WINDOWS.BAT
      --wait              Windows 9x: wait for the program's process to end
      --system-dir DIR    DOSBox Pure system directory (default: paths.system, else ./system, else RetroDECK's)
      --no-log            don't record this run in the logs
      --format FMT        output: fancy, plain, json, yaml, toml, csv (default: fancy on a terminal)
  -h, --help              show this help
```

See [Start](Start).

## run

```
Usage: doszer run [options] ARCHIVE.dosz
       doszer run [options] --shell NAME | --os NAME

Options:
      --no-saves          play without saves: none read, none kept
      --option KEY=VALUE  DOSBox Pure core option for this session (repeatable)
      --os NAME           boot the OS image NAME from the system directory, with no game
      --save-dir DIR      DOSBox Pure save directory (default: paths.saves, else ./saves, else RetroDECK's)
      --shell NAME        boot the shell NAME from the system directory, with no game
      --state FILE        resume a save state kept in a run's folder
      --trace             trace runtime calls, saves not kept; the summary goes to the run's folder
      --system-dir DIR    DOSBox Pure system directory (default: paths.system, else ./system, else RetroDECK's)
      --format FMT        output: fancy, plain (default: fancy on a terminal)
  -h, --help              show this help
```

See [Run](Run).

## trace

```
doszer trace - run a game with call tracing on and summarise what it did

Usage: doszer trace [options] ARCHIVE.dosz

Options:
      --frames N          frames to run, 60 a second (default 3600)
      --raw FILE          also write Cork's whole trace to FILE
      --system-dir DIR    DOSBox Pure system directory (default: paths.system, else ./system, else RetroDECK's)
  -h, --help              show this help
```

See [Run](Run).

## repack

```
Usage: doszer repack [options] INPUT.dosz [OUTPUT.dosz]

Options:
      --add PATH=FILE     add FILE to the archive as PATH, replacing any (repeatable)
  -n, --dry-run           print the rebuild plan without writing an archive
      --embed             include the shell's files instead of naming the shell
      --embed-private     embed a shell that is not redistributable (noted in the archive)
      --flatten           collapse single-folder chains, recording it in the manifest
      --manifest FILE     use this manifest instead of the archive's embedded one
      --ogg-quality N     Ogg Vorbis quality, -1 to 10 (default: build.ogg_quality, else 6)
      --remove PATH       leave out a file or folder of the archive (repeatable)
      --shell NAME        use this shell instead of the runtime the archive contains
      --strict            fail on any warning
      --unembed           take out the runtime the archive contains, naming its shell
      --no-log            don't record this run in the logs
      --format FMT        output: fancy, plain (default: fancy on a terminal)
  -h, --help              show this help
```

See [Build, repack and set](Build-Repack-and-Set).

## manifest

```
Usage: doszer manifest FILE.dosz

Options:
      --format FMT        output: fancy, plain (default: fancy on a terminal)
  -h, --help              show this help
```

See [Build, repack and set](Build-Repack-and-Set).

## convert

```
Usage: doszer convert [options] FILE

Options:
      --to TYPE           dosp (a parent, files games share) or dosz (a game) (default: dosp)
  -n, --dry-run           show the changes without making them
      --no-log            don't record this run in the logs
      --format FMT        output: fancy, plain (default: fancy on a terminal)
  -h, --help              show this help
```

See [Parents and dependencies](Parents-and-Dependencies).

## child

```
Usage: doszer child [options] PARENT [PROGRAM [OUTPUT.dosz]]

Options:
      --name NAME         the game's name (default: the program's file name)
  -n, --dry-run           show the manifest without building
  -f, --force             replace an existing OUTPUT
      --no-log            don't record this run in the logs
      --format FMT        output: fancy, plain, json, yaml, toml, csv (default: fancy on a terminal)
  -h, --help              show this help
```

See [Parents and dependencies](Parents-and-Dependencies).

## set

```
Usage: doszer set [options] FILE.dosz...

Options:
  -n, --dry-run           print the changes without writing
      --parent [OLD:]NEW  set the parent archive, only where it is OLD
      --no-parent         remove the parent
      --os [OLD:]NEW      set the OS image, only where it is OLD
      --shell [OLD:]NEW   set the shell, only where it is OLD
      --no-log            don't record this run in the logs
      --format FMT        output: fancy, plain, json, yaml, toml, csv (default: fancy on a terminal)
  -h, --help              show this help
```

See [Build, repack and set](Build-Repack-and-Set).

## pad

```
Usage: doszer pad [options] FILE.dosz

Options:
      --apply             --from-save: write the mapping into the archive's manifest
      --from-save         the mapping DOSBox Pure's Controller Mapper saved for the game
      --save-dir DIR      DOSBox Pure save directory (default: paths.saves, else ./saves, else doszer's once set up)
      --no-log            don't record this run in the logs
      --format FMT        output: fancy, plain, json, yaml, toml, csv (default: fancy on a terminal)
  -h, --help              show this help
```

See [Gamepad mappings](Gamepad-Mappings).

## cork

```
doszer cork - install or update the Cork runtime from its latest release

Usage: doszer cork [options]

Options:
  -c, --check             show the installed and the latest version; change nothing
      --system-dir DIR    DOSBox Pure system directory (default: paths.system, else ./system, else RetroDECK's)
  -h, --help              show this help
```

Downloads `Cork.dosz` from the newest Cork release, checks it against the release's `SHA256SUMS`, and puts it in `system/cork/`. An older copy is replaced only after the new one verifies. The Runtimes page does the same with its Download Cork and Update buttons.

## prepare

```
Usage: doszer prepare shell [options] SHELL OUTPUT
       doszer prepare os [options] IMAGE OUTPUT

Options:
      --add DIR           lay DIR's files over the result (repeatable)
      --reg FILE          os: import FILE, a REGEDIT4 file (repeatable)
      --no-reg            os: no black desktop, and no boot to import settings
      --provides TAGS     os: write a runtime manifest listing TAGS (win95,win98)
      --runtime-version V version to record (default: read from the system files)
  -n, --dry-run           print the changes without writing OUTPUT
  -f, --force             overwrite OUTPUT
      --no-log            don't record this run in the logs
      --format FMT        output: fancy, plain (default: fancy on a terminal)
  -h, --help              show this help
```

See [Preparing a shell](Preparing-a-Shell) and [Windows 9x OS image](Windows-9x-OS-Image).

## info

```
Usage: doszer info FILE.dosz|SOURCE...

Options:
      --format FMT        output: fancy, plain, json, yaml, toml, csv (default: fancy on a terminal)
  -h, --help              show this help
```

See [Inspecting archives](Inspecting-Archives).

## deps

```
Usage: doszer deps [options] FILE...

Options:
      --used-by           also list the archives beside FILE that have it as a parent
      --system-dir DIR    DOSBox Pure system directory (default: paths.system, else ./system, else RetroDECK's)
      --format FMT        output: fancy, plain, json, yaml, toml, csv (default: fancy on a terminal)
  -h, --help              show this help
```

See [Parents and dependencies](Parents-and-Dependencies).

## verify

```
Usage: doszer verify [options] FILE.dosz...
       doszer verify --all [DIR...]

Options:
      --all               check every .dosz and .dosp under DIR (default: the current directory)
      --format FMT        output: fancy, plain, json, yaml, toml, csv (default: fancy on a terminal)
  -h, --help              show this help
```

See [Inspecting archives](Inspecting-Archives).

## lint

```
Usage: doszer lint [options] FILE...
       doszer lint --all [DIR...]

Options:
      --all               check every .dosz and .dosp under DIR (default: the current directory)
      --system-dir DIR    DOSBox Pure system directory (default: paths.system, else ./system, else RetroDECK's)
      --format FMT        output: fancy, plain, json, yaml, toml, csv (default: fancy on a terminal)
  -h, --help              show this help
```

See [Inspecting archives](Inspecting-Archives).

## export

```
Usage: doszer export [options] --to LAYOUT FILE...
       doszer export [options] --to LAYOUT --all [DIR...]

Options:
      --all               export every .dosz under DIR (default: the games folders)
      --to LAYOUT         folder layout: retrodeck, plain
      --zip               write the layout into a new ZIP in --dir
      --dir DIR           the layout's root folder, or the ZIP's (default: the frontend's settings, or .)
      --systems LIST      dos, windows3x, windows9x (default: all)
      --overwrite         replace archives that differ (never a shell or OS image; not for --zip)
      --saves             also copy the games' saves (a newer one there is kept)
      --delete            with --all: delete archives there that aren't exported (not for --zip)
  -n, --dry-run           show the copies without making them
      --system-dir DIR    DOSBox Pure system directory (default: paths.system, else ./system, else RetroDECK's)
      --save-dir DIR      DOSBox Pure save directory (default: paths.saves, else ./saves, else doszer's once set up)
      --no-log            don't record this run in the logs
      --format FMT        output: fancy, plain, json, yaml, toml, csv (default: fancy on a terminal)
  -h, --help              show this help
```

See [Frontend setup](Frontend-Setup#exporting).

## logs

```
Usage: doszer logs [options] [RUN|SESSION|PATH...]

Options:
      --delete            delete the runs
      --export FILE.zip   pack the runs (default: the last run's history) with this machine's environment
  -f, --force             export: overwrite FILE
      --no-redact         export: keep home folders, user and host names
      --transcript        show the runs' output instead of their reports
      --format FMT        output: fancy, plain, json, yaml, toml, csv (default: fancy on a terminal)
  -h, --help              show this help
```

See [Logs](Logs).

## env

```
Usage: doszer env [options]
       doszer env portable [DIR] [--copy] [--from FILE] [-n] [-f]

Options:
      --system-dir DIR    DOSBox Pure system directory (default: paths.system, else ./system, else RetroDECK's)
      --save-dir DIR      DOSBox Pure save directory (default: paths.saves, else ./saves, else doszer's once set up)
      --rom-dir DIR       archive directory (default: paths.roms, else ./roms, else RetroDECK's)
      --copy              portable: copy images, archives and saves from the configured directories
      --from FILE         portable: take settings and directories from FILE (implies --copy)
  -n, --dry-run           portable: show what would be done
  -f, --force             portable: overwrite DIR's config.toml
      --format FMT        output: fancy, plain, json, yaml, toml, csv (default: fancy on a terminal)
  -h, --help              show this help
```

See [Inspecting archives](Inspecting-Archives).

## config

```
Usage: doszer config [options]
       doszer config get KEY
       doszer config set KEY VALUE...
       doszer config unset KEY
       doszer config init [FILE]

Options:
      --file FILE         config file set, unset and init write (default: the user config)
      --current           init: write the settings in effect, not only defaults
  -f, --force             init: overwrite FILE
      --format FMT        output: fancy, plain, json, yaml, toml, csv (default: fancy on a terminal)
  -h, --help              show this help
```

See [Configuration](Configuration).

## gui

```
Usage: doszer gui [options] [FILE|DIR...]

Options:
      --rom-dir DIR       archive directory (default: paths.roms, else ./roms, else RetroDECK's)
      --layout LAYOUT     games in the archive directory: flat or systems (default: layout.systems)
      --folders LIST      systems' subfolders: DOS,WIN3X,WIN9X (default: layout's)
      --system-dir DIR    DOSBox Pure system directory (default: paths.system, else ./system, else RetroDECK's)
      --save-dir DIR      DOSBox Pure save directory (default: paths.saves, else ./saves, else doszer's once set up)
  -h, --help              show this help
```

See [Window](Window).

## associate

```
Usage: doszer associate [--remove] [-n]

Options:
      --remove            remove the association
  -n, --dry-run           show the registry changes without making them
      --format FMT        output: fancy, plain (default: fancy on a terminal)
  -h, --help              show this help
```

See [Run](Run).

## version

```
Usage: doszer version

Options:
      --format FMT        output: fancy, plain, json, yaml, toml, csv (default: fancy on a terminal)
  -h, --help              show this help
```
