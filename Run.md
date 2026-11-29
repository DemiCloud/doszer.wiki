`doszer run FILE.dosz` plays an archive in the [built-in
player](Built-in-Player). Saves are named after the archive in the save
directory, so the next `run` continues; `--no-saves` reads and keeps none.
An OS image archive runs under "Discard" (spec §12): the image is never
written, and only the archive's own D: changes are kept.

`--option KEY=VALUE` sets a core option for the session (`cycles=max`,
`midi=mt32`; the `dosbox_pure_` prefix is optional; keys are in DOSBox
Pure's `core_options.h`). §12's options can't be changed.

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
