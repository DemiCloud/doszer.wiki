Once doszer is set up (a config file exists), every command that makes or
changes something records its run under `logs/` in the state directory:
`dump`, `init`, `build`, `install`, `start` and `child` with a program,
`repack`, `convert`, `set`, `prepare`, `export` and `run` (a session that
crashes leaves its report here). Dry runs aren't
recorded; `--no-log` skips one.

Runs are grouped by session: the commands one of the window's flows ran,
or a single command on its own. Session folders are named by start time;
runs are numbered in order.

```
logs/
  20261127-123432.519/
    session.json        the game, its source and archive, the result, the runs
    01-dump/            report.json, transcript.log, redumper.log
    02-init/            report.json, transcript.log, DOSZ.TOML.after
    03-install/
    04-start/
    05-build/
```

A run's ID is `<session>/<folder>` (`20261127-123432.519/05-build`).

| File | Holds |
|---|---|
| `report.json` | Command line, working directory, doszer/DOSBox Pure/redumper versions, every setting and its source, steps and timings, choices doszer made and why, warnings, result (`ok`, `failed`, `interrupted`, `crashed`), and per command: files collected, trimmed, flattened, rewritten, discs and their Redump match, the archive written with every entry (build, repack, set, convert, child); files added, changed, deleted and the folder chosen (install); track hashes and Redump match (dump) |
| `transcript.log` | Everything printed, timestamped (`out`, `err`), plus steps (`step`), choices (`why`) and detail the terminal hides (`log`) |
| `crash.log` | Only after a crash: the Go runtime's report of the fatal error (a native fault in the DOSBox Pure core, an unrecovered panic) with every goroutine's stack and, on Windows, the exception code, address and registers. The run shows as `crashed`; a panic on the main goroutine is saved here too |
| `core.log` | The core's own log at every level, written as it goes (the last MiB; `core.log.1` the part before), so what it said just before it died survives |
| `frame-last.png`, `frame-NNs.png` | `run` only: the last screen, and one every two seconds before it (up to 16 s; a screen that hasn't changed is kept once), `NN` the seconds before the end. A guest that dies leaves its last screens here |
| `input.log` | `run` only: the last 4000 key and mouse-button events with time and frame number; the core's end of session (`core.log` says whether the core asked to shut down or the window was closed) |
| `state-last.state.gz`, `state-before.state.gz` | `run` only: the core's save states from the last two 15-second marks before the session ended (gzip), so a death can be approached from a few seconds earlier. Not kept if the core refuses or a state is over 256 MiB; `core.log` says so. Resume one with `doszer run --state FILE ARCHIVE.dosz` (the same archive, core and options; `--no-saves` for a clean start) |
| `state-kept-N.state.gz` | `run` only: states kept by hand with Ctrl+F7 (the newest four), for a bug a few steps from a known place |
| `guest/`, `guest-files.txt` | `run` only: what the guest wrote into the session's save (`<name>.pure.zip`) that is new or changed since the start, up to 1 MiB a file and 8 MiB in all, smallest first; the list says what was left out. A guest that dies often leaves its own dump there (a DOS extender's fault dump in `OUT.TXT`, a game's log). Disc-image OS sessions (`.sav`) aren't covered |
| `core.txt` | Where the core was loaded (Windows: its base address; Linux: its `/proc/self/maps` lines), its size, the content and the core options, to turn a crash address into an offset in the core |
| `*.before`, `*.after` | The source's `DOSZ.TOML` and `WINDOWS.BAT` before and after the run |
| `DOSZ.TOML.archive` | The manifest embedded in the archive written |
| `redumper.log` | redumper's own log |

## doszer logs

- `logs`: runs, newest first.
- `logs RUN`: the run's report.
- `logs SESSION|SOURCE|ARCHIVE`: that game's history, every run linked
  through a shared source, archive or session, along the chain (a build,
  that archive's repack, the repack's `set`).
- `--transcript`: output instead of reports.
- `--delete`: delete the runs' logs (never archives).
- `--export FILE.zip`: a debug bundle (default: the last run's history).

## Export

The ZIP holds `commands.txt` (the command lines in order, with working
directories and each run's time, result and choices as comments, to
replay them), the sessions under `runs/` as in `logs/`, and this machine's
`env.json` and `settings.json`. Game data is never included: files are
listed by name, size and hash only.

Everything is redacted unless `--no-redact`: the home folder becomes `~`,
any user folder in a path (`C:\Users\x`, `/mnt/c/Users/x`, `/home/x`)
becomes `<user>`, and the user and host names, as words, become `<user>`
and `<host>`.
