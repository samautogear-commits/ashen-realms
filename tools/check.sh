G=$HOME/Documents/Codex/2026-12-20/okay-2/work/Godot_console.exe
cd "$(dirname "$0")/../game"; timeout 100 $G --headless --path . --import > ../import.log 2>&1
grep -A1 "SCRIPT ERROR\|Parse Error" ../import.log | grep -v "^--" | paste - - | sed 's/SCRIPT ERROR: //;s/GDScript::reload//' | sort -u | head -${1:-60}
