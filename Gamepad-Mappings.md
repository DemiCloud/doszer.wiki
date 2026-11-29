An archive can carry its own controller mapping, so a game plays on a
gamepad-only device (Steam Deck, Steam Machine) with no setup. Without
one, DOSBox Pure uses its built-in mapping for games it recognizes, else
generic keys. Give one `[[input.pad]]` per port (spec §5.9):

```toml
[[input.pad]]
b            = "space Fire"          # action, then an optional label
a            = "leftctrl+enter Use"  # up to 4 actions pressed together
start        = "esc Menu"
lstick_up    = "up"
lstick_down  = "down"
lstick_left  = "left"
lstick_right = "right"
rstick_left  = "mouse_move_left"
rstick_right = "mouse_move_right"
rstick_up    = "mouse_move_up"
rstick_down  = "mouse_move_down"
r2           = "mouse_left_click"
r            = "wheel"               # hold for the action wheel
wheel        = ["f1 Help", "f5 Save", "f9 Load"]
```

Controls are RetroPad names, which are positions, not the printed letters:

| RetroPad | Steam Deck / Xbox | PlayStation |
|---|---|---|
| `b` (bottom) | A | Cross |
| `a` (right) | B | Circle |
| `y` (left) | X | Square |
| `x` (top) | Y | Triangle |
| `l`, `r` / `l2`, `r2` | LB, RB / LT, RT | L1, R1 / L2, R2 |
| `l3`, `r3` | stick clicks | L3, R3 |
| `select`, `start` | View, Menu | Share, Options |

The Deck's back buttons aren't RetroPad controls: bind them to one of the
above in Steam Input.

## What gets written

- **`PADMAP.DBP`**: the file DOSBox Pure's Controller Mapper saves, and
  the one it uses.
- **`DOS.YML`** `input_pad_` lines for port 1: the labels (shown in the
  mapper and the action wheel), and what port 1 falls back to when the
  player resets their mapping. A stick axis is one binding there, so its
  two directions share a joined label ("Forward / Backward"). A source's
  `DOS.YML` keeps its other lines.

A player's own changes go to their save, over the archive's.

## Special controls

- **L3** opens DOSBox Pure's menu unless the mapping binds it. If the game
  needs L3, bind `menu` elsewhere (`lint` warns otherwise).
- **`hold_port1`-`hold_port4`** make a control a shift key: while held,
  the pad uses that port's mapping (`hold_port2` with a second
  `[[input.pad]]` doubles one pad's controls).

## Mapping by playing

Map the controls in DOSBox Pure's Controller Mapper in game, then take
them back: `doszer pad --from-save FILE.dosz` reads the saved `PADMAP.DBP`
(in `<save dir>/<content>.pure.zip`) as `[[input.pad]]`, labelled from
the manifest or `DOS.YML`, and `--apply` writes it into the archive's
manifest. `doszer pad FILE.dosz` prints the current mapping.

## Gamepad editor

A game's menu > Gamepad in the [window](Window) edits `[[input.pad]]` one
port at a time, on a drawn Xbox or Steam controller. Click a control, then
type the binding, build it from Add action, or use Press key (the next
key, Esc included). Labels are typed beside it. The editor uses the
controller's own button names (A is `b`). Preview draws the action wheel
as DOSBox Pure lays it out. Import (or drop) takes a mapping from a
`DOSZ.TOML`, `PADMAP.DBP`, `DOS.YML` or an archive. From save matches
`pad --from-save`, and Save repacks.

With a controller connected, pressing a control picks it, and the drawing
follows the sticks and triggers live.

## RetroArch

Each port's device type (Quick Menu > Controls) must stay "Use Gamepad
Mapper", the default (it may show as `[Pad Mapper] ...`). A preset there
overrides the archive's mapping for that port.
