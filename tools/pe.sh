# real syntax errors only, per file
cd "$(dirname "$0")/../game"; G=$HOME/Documents/Codex/2026-12-20/okay-2/work/Godot_console.exe
one(){ timeout 60 $G --headless --path . --check-only --script $1 2>&1 | grep -A1 "SCRIPT ERROR" | grep -v "^--" | paste - - | sed 's/SCRIPT ERROR: Parse Error: //;s/GDScript::reload//'; }
export -f one; export G; ls *.gd | xargs -P 6 -I{} bash -c 'one {}' | grep -v "Could not parse global\|Could not resolve\|depended\|Cannot infer\|Failed to load" | sort -u
