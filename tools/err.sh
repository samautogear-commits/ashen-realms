# the first mistake in each named script.  usage: err.sh ui stage
cd "$(dirname "$0")/../game"; for f in "$@"; do $HOME/Documents/Codex/2026-12-20/okay-2/work/Godot_console.exe --headless --path . --check-only --script res://$f.gd 2>&1 | grep -A1 "SCRIPT ERROR" | head -8; done
