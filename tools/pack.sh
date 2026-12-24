# copy the source beside the programs (without this PC's paths) and zip it.  usage: pack.sh 0.2.0
cd "$(dirname "$0")/../dist"; N=AshenRealms-$1; [ -e $N.zip ] && { echo "$N.zip exists, not overwritten"; exit 1; }
mkdir -p $N/source/game $N/source/tools
(cd ../game && tar cf - --exclude=.godot --exclude='*.log' .) | tar xf - -C $N/source/game
cp ../tools/* $N/source/tools/
sed -i 's#G=/c/Users/[^ ;]*Godot_console.exe#G=${GODOT:-godot}#g' $N/source/tools/*.sh
echo "private details left: $(grep -rlisF -e "Users/$USERNAME" -e "Users\\$USERNAME" $N/source | tr '\n' ' ')"
ls -a $N $N/source/game | tr '\n' ' '

