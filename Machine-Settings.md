`[machine]` (spec §5.12) sets the emulated hardware for a game that needs
other than DOSBox Pure's defaults. It's written to `DOS.YML` in the
archive's root, which DOSBox Pure applies at startup, in RetroArch as in
doszer's player.

```toml
[machine]
cpu_max_year = 1995      # at most the speed of a 1995 PC
mem_ems      = false
sound_card   = "sbpro2"
sound_midi   = true
```

The keys are `DOS.YML`'s own:

| Group | Keys |
|---|---|
| CPU | `cpu_type`; one speed: `cpu_cycles`, `cpu_hz` (kHz), `cpu_year`, or a `cpu_max_` form (a ceiling) |
| Memory | `mem_size`, `mem_xms`, `mem_ems`, `mem_umb`, `mem_doslimit` |
| Video | `video_card`, `video_memory` (KB, multiples of 1024), `video_voodoo`, `video_cga_composite` |
| Sound | `sound_card`, `sound_port`, `sound_irq`, `sound_dma`, `sound_hdma`, `sound_midi`/`sound_mt32`/`sound_sc55` (`true`, `false`, or a soundfont/ROM name), `sound_gus`, `sound_tandy` |
| Volume | `volume_sb`, `volume_midi`, `volume_adlib`, `volume_speaker`, `volume_cdrom`, `volume_other` (percent) |

A source's own `DOS.YML` keeps its other lines; the keys `[machine]` sets
replace its own. Settings that need a restart reboot the machine once at
startup.
