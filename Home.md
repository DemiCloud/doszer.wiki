doszer builds `.dosz` archives for [DOSBox Pure](https://codeberg.org/schelling/dosbox-pure)
from `DOSZ.TOML` manifests, and is the reference implementation of the
[DOSZ Manifest Specification](https://github.com/DemiCloud/doszer/blob/main/spec/MANIFEST.md).
`§` numbers on these pages refer to the specification.

## Start here

- [Getting started](Getting-Started): from a CD, an image or a folder to a `.dosz`
- [Boot models](Boot-Models): plain DOS, a Windows 3.x shell, a Windows 9x image
- [Commands](Commands): every command's usage, generated from `--help`
- [Specification](Specification): the DOSZ manifest format, summarized

## Making archives

- [Dumping discs](Dumping-Discs): CDs, existing images, floppies, game archives
- [Init](Init): how the manifest is filled in
- [Install](Install): running an installer, extracting the result
- [Start](Start): the program a game starts with
- [Build, repack and set](Build-Repack-and-Set)
- [Media conversion](Media-Conversion)
- [Parents and dependencies](Parents-and-Dependencies)

## Manifest features

- [Icon](Icon)
- [Machine settings](Machine-Settings)
- [Game identifiers](Game-Identifiers)
- [Gamepad mappings](Gamepad-Mappings)

## Windows

- [Preparing a shell](Preparing-a-Shell): Windows 3.x
- [Windows 9x OS image](Windows-9x-OS-Image): Windows 95/98, launchers

## Using doszer

- [Inspecting archives](Inspecting-Archives): `info`, `verify`, `lint`, `env`
- [Built-in player](Built-in-Player): `run`, controllers, hotkeys
- [Run](Run): playing, file association
- [Window](Window)
- [Logs](Logs)
- [Configuration](Configuration)
- [Frontend setup](Frontend-Setup): RetroArch, exporting to RetroDECK
