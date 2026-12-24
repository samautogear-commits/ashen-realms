# run several test scenes, up to 3 at once; each has its own log.  usage: qa.sh name name ...
cd "$(dirname "$0")/../game"; export APPDATA="$(cd .. && pwd -W)/shots/prof_off"; mkdir -p "$APPDATA"; export G=$HOME/Documents/Codex/2026-12-20/okay-2/work/Godot_console.exe; export T=${T:-60} R
if [ -z "$SKIP" ]; then E=$(bash ../tools/check.sh; bash ../tools/pe.sh); if [ -n "$E" ]; then echo "SCRIPT ERRORS, tests not started:"; echo "$E"; exit 1; fi; fi
printf '%s\n' "$@" | xargs -P ${P:-3} -I{} bash ../tools/qa1.sh {}
for n in "$@"; do echo "--- $n"; grep -v "leaked at exit\|cleanup (core\|Unreferenced static\|PagedAllocator\|string_name.cpp" ../shots/$n.log | grep -A3 "ERROR\|SHOT\|PASS\|FAIL\|QA\|WARN\|INFO" | grep -v "^--\|   GDScript backtrace" | cut -c1-210 | awk '!s[$0]++' | head -${L:-40}; done
