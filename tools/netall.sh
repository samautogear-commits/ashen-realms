# the online tests, never more than four games at once.  usage: netall.sh a|b|c   (EXE=1 for the exported programs)
cd "$(dirname "$0")/../shots"; t(){ PORT=$1 T=$3 bash ../tools/net.sh $2 $4 > o_$2.txt 2>&1; }
case $1 in a) S="3 4"; t 24951 net3 105 3 & t 24952 net4 85 1; wait;; b) S="1 2"; t 24953 net1 85 2 & t 24954 net2 85 2; wait;; c) S=5; t 24955 net5 85 2;; esac
for s in $S; do echo "== net$s"; grep "FAIL\|SCRIPT\|QA DONE\|LIMIT\|---\|res:\|vanish\|COULD" o_net$s.txt; echo "passes: $(grep -c PASS o_net$s.txt)"; done
