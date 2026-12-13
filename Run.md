`doszer run FILE.dosz` plays an archive in the [built-in
player](Built-in-Player). Saves are named after the archive in the save
directory, so the next `run` continues; `--no-saves` reads and keeps none.
An OS image archive runs under "Discard" (spec §12): the image is never
written, and only the archive's own D: changes are kept.

`--option KEY=VALUE` sets a core option for the session (`cycles=max`,
`midi=mt32`; the `dosbox_pure_` prefix is optional; keys are in DOSBox
Pure's `core_options.h`). §12's options can't be changed.

`--option diag=true` is doszer's own: the core it embeds (carrying
`patches/dosbox-pure/`) then keeps a ring of real-mode events (CR0 changes,
far jumps to the BIOS area) and dumps it, with registers and the bytes at the
last real-mode address, when a BIOS reboot, keyboard-controller reset or APM
poweroff happens. Lines are tagged `[DOSZER DIAG]` in `core.log`. Reboots
are logged without it. On Windows it also logs a crash report to `core.log`
when the core faults natively: guest CS:EIP, which dynrec block holds the
fault address (live, cleared or being rewritten) and the last 16 blocks the
run loop entered (blocks reached by direct links are not seen). The guest can
write debug text to I/O port 0xE9 (one line per newline, logged as
`guest: ...`), which survives a crash.

`--option diag_flush=true` drops the dynrec code cache after every TLB clear
(CR3 writes, paging changes); `--option diag_nolink=true` stops blocks from
linking directly. Both test the stale-block theory without touching guest
behaviour; both are slow.

`--option diag_ivt=true` logs every write to physical 0x0-0x3FF (the interrupt
vector table) as `ivt write: [addr] old -> new (vector NN) by CS:EIP`: only
changed values, once per address, writer and value, first 4000. Writes by the emulated DOS and BIOS show the guest CS:EIP that called
them. In the dynamic core EIP is that of the running block's start; add
`--option cpu_core=normal` for the exact instruction. With paging on it
watches physical page 0, not linear.

## Tracing runtime calls

`doszer trace GAME.dosz` plays any archive headless with call tracing on
(`--option trace=true`: the core logs each DOS file open, create, delete,
attribute query, search, directory change and program start, outermost call
only, failures marked with the DOS error) and prints what it did: each
distinct DOS call once, with a count when repeated.

For a [Cork](https://github.com/DemiCloud/cork) game it also turns Cork's
Win32 tracer on, from a temporary copy (a `CORK.TRC` in the root and
`> C:\TRACE.TXT` on the last `START` or `WIN` line of `WINDOWS.BAT`), and adds
each call's arguments in order with its tick, Cork's messages (a
`MessageBox`, say), and the calls made over and over (file reads) counted,
not listed. `--raw FILE` keeps Cork's whole trace. Cork stops the game after
25 seconds. `--frames N` bounds the run.

`doszer run --trace` does the same in the window, so you can drive the game:
saves are not kept, and the summary is written to the run's folder (see
[Logs](Logs)) as `TRACE.TXT`, with Cork's whole trace as `CORK-TRACE.TXT`.
*Play (advanced)* has it as *Trace runtime calls*.

## Debugging a shell or OS image

`doszer run --shell NAME` or `--os NAME` boots a shell or OS image from the
system directory (`NAME` as in `boot.shell` and `boot.os`) with no game, as
DOSBox Pure would, with temporary saves. An OS image runs under "Discard".

Dropping a file on the player window restarts the session with it loaded,
to look at in the guest. The libretro core can't load content into a
running session (only DOSBox Pure's standalone build can, `DBPS_OpenContent`
under `DBP_STANDALONE`), so each drop is a fresh boot of the runtime, in a new doszer process (the core can't be loaded twice in one). An
archive's files are laid on D: (or C: under a shell) without what would
start something by itself: its `AUTOBOOT.DBP` and `DOSBOX.BAT` are left
out, and for an OS image its `WINDOWS.BAT`, which the image would run and
then shut down, is renamed `WINDOWS.BAK`. Any other file (an ISO, CUE, IMG)
is mounted as a disc.

## Opening files

`doszer FILE.dosz` with no command does the same, so doszer can be the
handler for `.dosz` (`doszer "%1"`). Any other file or folder opens in
the [window](Window), as if dropped there. Launched from Explorer, doszer
closes the console Windows gives it and reports errors in a message box.

`doszer associate` (Windows) registers doszer for the current user as
the `.dosz` handler, with its icon (`HKCU\Software\Classes`, no admin
rights). `-n` shows the keys, `--remove` removes them. A choice made in
Explorer's "Open with" still wins. Explorer shows doszer's icon for every
archive: per-archive `DOSZ.ICO` icons would need a shell extension.
