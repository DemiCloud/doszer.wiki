Once doszer is set up (a config file exists), every command that makes or
changes something records its run under `logs/` in the state directory:
`dump`, `init`, `build`, `install`, `start` and `child` with a program,
`repack`, `convert`, `set`, `prepare` and `export`. Dry runs aren't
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
| `report.json` | Command line, working directory, doszer/DOSBox Pure/redumper versions, every setting and its source, steps and timings, choices doszer made and why, warnings, result (`ok`, `failed`, `interrupted`), and per command: files collected, trimmed, flattened, rewritten, discs and their Redump match, the archive written with every entry (build, repack, set, convert, child); files added, changed, deleted and the folder chosen (install); track hashes and Redump match (dump) |
| `transcript.log` | Everything printed, timestamped (`out`, `err`), plus steps (`step`), choices (`why`) and detail the terminal hides (`log`) |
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
