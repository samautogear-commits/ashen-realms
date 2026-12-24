# speaks every fixed line of the campaign once, with the right voice, and packs them in tools/voice/out/story.bin.  Lines made before are kept.  usage: story_voices.sh
cd "$(dirname "$0")/../game"; ROOT="$(cd .. && pwd -W)"; G=$HOME/Documents/Codex/2026-12-20/okay-2/work/Godot_console.exe; B="$ROOT/dl/book"; mkdir -p "$B" ../shots/prof_book
APPDATA="$ROOT/shots/prof_book" $G --headless --path . -- --qa=book_list > ../shots/book.log 2>&1 & p=$!; for i in $(seq 100); do kill -0 $p 2>/dev/null || break; sleep .5; done; kill $p 2>/dev/null
grep "BOOK\|ERROR" ../shots/book.log | head -5
for k in 0 1; do ../tools/voice/out/AshenVoice.exe 0 2 < "$B/jobs$k.txt" 2> ../shots/book$k.log & done; wait
APPDATA="$ROOT/shots/prof_book" $G --headless --path . -- --qa=book_pack >> ../shots/book.log 2>&1 & p=$!; for i in $(seq 100); do kill -0 $p 2>/dev/null || break; sleep .5; done; kill $p 2>/dev/null
grep "PACK\|ERROR" ../shots/book.log | head
