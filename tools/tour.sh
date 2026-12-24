# every place in the world, in 16 parts, J games at a time, 4 unless told otherwise.  usage: tour.sh [first last]
cd "$(dirname "$0")/../dist/AshenRealms-0.7.0"; mkdir -p ../../shots; R="$(cd ../.. && pwd -W)"
one(){ export PART=$1 APPDATA="$R/shots/prof_t$(($1 % 4))"; mkdir -p "$APPDATA"; timeout ${T:-260} ./AshenRealms.exe --windowed --position 5000,200 --resolution 640x360 -- --qa=part > ../../shots/t_$1.log 2>&1 || echo "part $1 stopped early"; grep "FAIL\|SCRIPT ERROR\|INFO places\|waited in vain" ../../shots/t_$1.log | cut -c1-260; }
export R T; export -f one
J=${J:-4}; for ((i=0;i<J;i++)); do (for ((k=i;k<16;k+=J)); do [ $k -ge ${1:-0} ] && [ $k -le ${2:-15} ] && one $k; done) & done; wait
