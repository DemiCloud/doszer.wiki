`[ids]` (spec §5.13) records the game in outside databases, so a frontend
links to its pages instead of searching by name (doszer's Info does):

```toml
[ids]
wikidata     = "Q389138"
mobygames    = 695                  # mobygames.com/game/695/
pcgamingwiki = "Betrayal_in_Antara"
igdb         = "betrayal-in-antara"
```

`init` fills it in from a Wikidata snapshot built into doszer (CC0; about
4,900 DOS and Windows games up to 2001 with a MobyGames ID; `make
wikidata` refreshes it). Wikidata carries the other three IDs (P11688,
P6337, P5794). The lookup tries the game's name, then its first disc's
Redump name with region tags removed, and takes the first that exactly one
game has: "Ultimate Doom, The (USA, Europe) ..." is The Ultimate Doom. A
title several games share is left to you; a year, when known, picks
among them. `--no-ids` skips the lookup.

For an archive built without `[ids]`, the window's Info links the
snapshot's match and offers Save IDs, which writes them into the manifest
(`repack --manifest`). Without an exact match (an archive named "Vinyl
Goddess" for Vinyl Goddess from Mars), Find IDs searches the snapshot:
every word typed at the start of a word of a title, exact titles first;
a click on a game saves its IDs, names the game by that title, and
renames the archive's file after it (": " becomes " - ") with the saves
that follow its name: `<name>.pure.zip` and `<name>-CDRIVE.sav`, and its
play time. A parent other archives name keeps its file name. An OS image
game's D: save (`<name>-<HASH>.sav`) doesn't survive any repack - its
hash and sectors belong to the disk DOSBox Pure builds from the
archive's files, `DOSZ.TOML` included - so the window asks first.
