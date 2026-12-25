# usage: many.sh rounds  - the opening, four at once
cd "$(dirname "$0")"; for r in $(seq 1 $1); do bash plays.sh Drakvarn-0.8.0:r${r}a Drakvarn-0.8.0:r${r}b Drakvarn-0.8.0:r${r}c AshenRealms:r${r}old; done
grep -h "stuck\|near" ../shots/pl_r*[abc].log | cut -c1-420 | head -40
