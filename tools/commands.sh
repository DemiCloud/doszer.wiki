#!/bin/sh
# Regenerates the wiki's Commands page from doszer's own --help.
# Usage: tools/commands.sh path/to/doszer > Commands.md
D=$1
page() {
  case $1 in
    dump|redump) echo "Dumping-Discs|Dumping discs" ;;
    make) echo "Getting-Started#make|Getting started" ;;
    init) echo "Init|Init" ;;
    build|repack|set|manifest) echo "Build-Repack-and-Set|Build, repack and set" ;;
    install) echo "Install|Install" ;;
    replay) echo "Replay|Replay" ;;
    start) echo "Start|Start" ;;
    run|associate) echo "Run|Run" ;;
    convert|child|deps) echo "Parents-and-Dependencies|Parents and dependencies" ;;
    pad) echo "Gamepad-Mappings|Gamepad mappings" ;;
    prepare) echo "SPECIAL" ;;
    info|imports|verify|lint|env) echo "Inspecting-Archives|Inspecting archives" ;;
    export) echo "Frontend-Setup#exporting|Frontend setup" ;;
    logs) echo "Logs|Logs" ;;
    config) echo "Configuration|Configuration" ;;
    gui) echo "Window|Window" ;;
    version) echo "" ;;
  esac
}
echo "Generated from \`doszer COMMAND --help\`. Options are GNU-style: short forms combine (\`-nf\`), values attach with \`=\` or follow, options go before or after arguments, \`--\` ends them."
echo
echo '```'
$D --help 2>&1 | sed -n '/^Usage:/,$p'
echo '```'
cat <<'TXT'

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
TXT
for c in dump redump make init build install replay start run repack manifest convert child set pad prepare info deps verify lint export logs env config gui associate version; do
  echo
  echo "## $c"
  echo
  echo '```'
  $D $c --help 2>&1 | sed -n '/^Usage:/,$p'
  echo '```'
  p=$(page $c)
  if [ "$p" = SPECIAL ]; then echo; echo "See [Preparing a shell](Preparing-a-Shell) and [Windows 9x OS image](Windows-9x-OS-Image)."; elif [ -n "$p" ]; then echo; echo "See [${p#*|}](${p%%|*})."; fi
done
