# several test scenes side by side, off-screen, each with its own profile.  usage: two.sh scene [scene ...]   env T seconds
cd "$(dirname "$0")/../game"; d=$(grep -oh "^func [a-z_0-9]*" qa.gd | sort | uniq -d); [ -n "$d" ] && { echo "TWICE IN qa.gd: $d"; exit 1; }; for s in "$@"; do grep -q "^func t_$s(" qa.gd || { echo "no scene $s"; exit 1; }; done; ROOT="$(cd .. && pwd -W)"; G=$HOME/Documents/Codex/2026-12-20/okay-2/work/Godot_console.exe; T=${T:-100}
one(){ mkdir -p "$ROOT/shots/prof_$1"; APPDATA="$ROOT/shots/prof_$1" $G --path . --windowed --position 5000,200 --resolution ${R:-1280x720} -- --qa=$1 > ../shots/$1.log 2>&1 & p=$!
 for ((i=0;i<T*2;i++)); do kill -0 $p 2>/dev/null || break; grep -q "Failed to load script\|SCRIPT ERROR: Parse Error\|SHADER ERROR" ../shots/$1.log && { kill $p; break; }; sleep 0.5; done; kill $p 2>/dev/null && echo "$1 STOPPED AFTER ${T}s"
 echo "== $1"; grep -A3 "SCRIPT ERROR\|FAIL\|INFO\|QA DONE\|SHADER\|shader error\|Parse" ../shots/$1.log | grep -v "^--\|GDScript backtrace\|PASS\|SHOT" | cut -c1-200 | awk '!s[$0]++' | head -${L:-40}; echo "passes $(grep -c PASS ../shots/$1.log)"; }
for s in "$@"; do one $s & done; wait
