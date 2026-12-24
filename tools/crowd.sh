# how many players can one server carry on this computer?  usage: crowd.sh players together(0|1)
cd "$(dirname "$0")/../game"; ROOT="$(cd .. && pwd -W)"; G=$HOME/Documents/Codex/2026-12-20/okay-2/work/Godot_console.exe
export CN=$1 CALL=$2 CPORT=$((25100+$1+$2)) CDIR="$ROOT/shots/crowd$1_$2"; rm -rf "$CDIR"; mkdir -p "$CDIR/accounts" "$ROOT/shots/prof_crowd"; export APPDATA="$ROOT/shots/prof_crowd"
CMAKE=1 timeout 40 $G --headless --path . --script ../tools/crowd.gd 2>&1 | grep ERROR
$G --headless --path . res://server.tscn -- --port=$CPORT --only=127.0.0.1 "--data=$CDIR" > ../shots/crowd_srv$1_$2.log 2>&1 & S=$!
sleep 2; timeout 60 $G --headless --path . --script ../tools/crowd.gd 2>&1 | grep "CROWD\|NOPE\|SCRIPT\|res:" | sort | uniq -c | head; kill $S
grep "ERROR" ../shots/crowd_srv$1_$2.log | sort | uniq -c | head -5
