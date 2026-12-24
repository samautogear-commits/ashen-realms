# film scenes of the trailer (game/film.gd) into shots/film/<scene>, P at a time.  usage: [STEP=40] film.sh scene ...
cd "$(dirname "$0")/../game"; ROOT="$(cd .. && pwd -W)"; export ROOT G="$HOME/Documents/Codex/2026-12-20/okay-2/work/Godot_console.exe" T=${T:-100}
timeout 30 "$G" --headless --path . -s ../tools/filmcheck.gd 2>&1 | grep -q "FILM OK" || { echo "film.gd has a mistake"; exit 1; }
one(){ export FILM=$1 APPDATA="$ROOT/shots/prof_film_$1"; mkdir -p "$APPDATA" ../shots/film; timeout $T "$G" --path . --windowed --position 5000,200 --resolution 1920x1080 --fixed-fps 60 --disable-vsync -- --qa=film > ../shots/film/$1.log 2>&1 || echo "$1 stopped early"
 echo "$1: $(grep "INFO film\|SCRIPT ERROR" -A2 ../shots/film/$1.log | cut -c1-200 | head -8 | tr '\n' ' ')"; }
export -f one; printf '%s\n' "$@" | xargs -P ${P:-2} -I{} bash -c 'one {}'
