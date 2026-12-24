# apply a patch file to the game folder, then list real errors.  usage: ap.sh patch.txt
cd "$(dirname "$0")/../game"; perl ../tools/rep.pl < "$1" && bash ../tools/pe.sh
