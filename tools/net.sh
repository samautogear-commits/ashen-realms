# one server and several games at once.  usage: net.sh scene [players]   env: T seconds, EXE=1 for the exported programs
cd "$(dirname "$0")/../game"; ROOT="$(cd .. && pwd -W)"; S=$1; N=${2:-2}; T=${T:-100}; PORT=${PORT:-$((24900 + RANDOM % 90))}
D="$ROOT/shots/net_$S"; rm -rf "$D"; mkdir -p "$D/data"
if [ -n "$EXE" ]; then C="${FROM:-../dist/AshenRealms-0.6.1}/AshenRealms.exe"; V="${FROM:-../dist/AshenRealms-0.6.1}/AshenRealmsServer.exe --headless --"; CA="--"; else
 G=$HOME/Documents/Codex/2026-12-20/okay-2/work/Godot_console.exe; C="$G --path ."; V="$G --headless --path . res://server.tscn --"; CA="--"; fi
prof(){ mkdir -p "$ROOT/shots/prof_$1"; cd - >/dev/null 2>&1; }
APPDATA="$ROOT/shots/prof_S" ; mkdir -p "$APPDATA"; export APPDATA
$V --port=$PORT --only=127.0.0.1 "--data=$D/data" $SA > ../shots/net_${S}_srv.log 2>&1 & SV=$!
sleep 2; P=(); for r in $(echo A B C | cut -d' ' -f1-$N); do mkdir -p "$ROOT/shots/prof_$r"
 APPDATA="$ROOT/shots/prof_$r" $C --windowed --position ${POS:-5000,200} --resolution ${R:-1100x620} $CA --qa=$S --as=$r --port=$PORT "--dir=$D" --of=$N > ../shots/net_${S}_$r.log 2>&1 & P+=($!); done
for ((i=0;i<T*2;i++)); do a=0; for p in ${P[@]}; do kill -0 $p 2>/dev/null && a=1; done; [ $a = 0 ] && break; sleep 0.5; done
for p in ${P[@]}; do if kill -0 $p 2>/dev/null; then kill $p; echo "A GAME HIT THE ${T}s LIMIT"; else wait $p; echo "EXIT CODE $?"; fi; done; kill $SV 2>/dev/null
for r in srv $(echo A B C | cut -d' ' -f1-$N); do echo "--- $S $r"; grep -A4 "ERROR\|SHOT\|PASS\|FAIL\|QA DONE\|INFO\|entered\|left\|refused\|COULD\|account\|made" ../shots/net_${S}_$r.log | grep -v "^--\|leaked at exit\|GDScript backtrace\|PagedAlloc\|Unreferenced\|cleanup" | cut -c1-200 | awk '!s[$0]++' | head -${L:-60}; done
