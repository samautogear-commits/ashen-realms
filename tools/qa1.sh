# one test scene; ends early if its script cannot load
cd "$(dirname "$0")/../game"; L=../shots/$1.log; : > $L
$G --path . --windowed --resolution ${R:-1280x720} -- --qa=$1 > $L 2>&1 & p=$!
for ((i=0;i<T*2;i++)); do kill -0 $p 2>/dev/null || exit 0; if grep -q "Failed to load script" $L; then kill $p; echo "$1 SCRIPT DID NOT LOAD"; exit 1; fi; sleep 0.5; done
kill $p; echo "$1 hit the ${T}s limit"
