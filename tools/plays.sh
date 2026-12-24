# play the opening with real keys, several times.  usage: plays.sh folder:tag ...
cd "$(dirname "$0")/.."; R="$(pwd -W)"
one(){ d=${1%%:*}; t=${1##*:}; mkdir -p shots/prof_$t; APPDATA="$R/shots/prof_$t" ./dist/$d/AshenRealms.exe --windowed --resolution 960x540 -- --qa=play > shots/pl_$t.log 2>&1 & p=$!
 for ((i=0;i<220;i++)); do kill -0 $p 2>/dev/null || break; sleep .5; done; kill $p 2>/dev/null; echo "$t: $(grep -o 'INFO seconds.*' shots/pl_$t.log | cut -c1-120) $(grep 'QA DONE' shots/pl_$t.log)"; }
for a in "$@"; do one $a & done; wait
