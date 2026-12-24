# run one test scene in several copies and tell how each ended.  usage: again.sh scene copies   (EXE=1 for the exported game)
cd "$(dirname "$0")/../game"; R="$(cd .. && pwd -W)"; T=${T:-100}
[ -n "$EXE" ] && C="../dist/AshenRealms-0.6.1/AshenRealms.exe" || C="$HOME/Documents/Codex/2026-12-20/okay-2/work/Godot_console.exe --path ."
one(){ mkdir -p ../shots/prof_g$2; L=../shots/ag_$1_$2.log; APPDATA="$R/shots/prof_g$2" timeout $T $C --windowed --position 5000,200 --resolution 900x500 -- --qa=$1 > $L 2>&1; e=$?
 echo "copy $2: exit $e  $(grep -c 'INFO round' $L) rounds  $(grep 'QA DONE\|SCRIPT\|FAIL\|CrashHandler\|signal' $L | head -4 | tr '\n' ';')"; }
for i in $(seq 1 $2); do one $1 $i & done; wait
