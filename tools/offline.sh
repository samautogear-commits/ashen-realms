# all single-player tests on the exported game, in a test profile.  usage: offline.sh 1|2|3
cd "$(dirname "$0")"; export APPDATA="$(cd .. && pwd -W)/shots/prof_off"; mkdir -p "$APPDATA"
case $1 in 1) L="play use recover fight inside leaders";; 2) L="quest dungeon magic ui begin menu";; 3) L="bossa bossb bossc bossd maker save";; esac
T=${T:-160} P=${P:-3} bash qax.sh $L > ../shots/off$1.txt 2>&1; grep "SCRIPT\|FAIL\|QA DONE\|limit" ../shots/off$1.txt
