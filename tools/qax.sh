# run test scenes against the exported game, up to 3 at once.  usage: qax.sh name name ...
cd "$(dirname "$0")/../dist/Drakvarn-${V:-0.9.1}"; mkdir -p ../../shots/prof_qax; export APPDATA="$(cd ../.. && pwd -W)/shots/prof_qax" T=${T:-60}
one(){ L=../../shots/x_$1.log; ./Drakvarn.exe --audio-driver Dummy --windowed --position 5000,200 --resolution 1280x720 -- --qa=$1 > $L 2>&1 & p=$!
 for ((i=0;i<T*2;i++)); do kill -0 $p 2>/dev/null || return 0; sleep 0.5; done; kill $p; echo "$1 hit the ${T}s limit"; }
export -f one; printf '%s\n' "$@" | xargs -P ${P:-3} -I{} bash -c 'one {}'
for n in "$@"; do echo "--- $n"; grep "SCRIPT ERROR\|FAIL\|INFO\|QA DONE\|   at: .*res:" ../../shots/x_$n.log | cut -c1-220; done
