# the online tests of the wider online game, two at a time so that at most four games run.  usage: netnew.sh a|b
cd "$(dirname "$0")/../shots"; t(){ PORT=$1 T=${3} SA="$4" bash ../tools/net.sh $2 2 > o_$2.txt 2>&1; }
case $1 in a) S="6 7"; t 24956 net6 ${T:-110} "" & t 24957 net7 ${T:-130} "--wait=3" & wait;; b) S="8 9"; t 24958 net8 ${T:-120} "--take=6 --minute=3" & t 24959 net9 ${T:-80} "--minute=3" & wait;; esac
for s in $S; do echo "== net$s"; grep "FAIL\|SCRIPT\|ERROR\|QA DONE\|LIMIT\|---\|res:\|COULD\|INFO" o_net$s.txt | cut -c1-190; echo "passes: $(grep -c PASS o_net$s.txt)"; done
