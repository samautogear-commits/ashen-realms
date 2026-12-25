# The 0.7.0 graphics remaster: where it stands (branch `remaster`, folder `ashen-realms-next`)

## Done
- `tools/Tex2.cs` + `tools/tex2.ps1` paint 65 surfaces of 512 dots into `shots/paint`; `tools/texpack.gd` packs them into `game/baked/surf.bin` and `surfn.bin`. `noise.dat` comes from the same painter.
- `lit.gdshaderinc` (shared light) and new `terrain`, `solid`, `leaf`, `grass`, `litter`, `sky`, `water`, `mist`, `fx`, `smoke`, `post.glsl`, `copy.glsl`. Colours tuned (snow, leaves, paving, mist, dungeons).
- `look.gd`: five sets, every switch in `KEYS`, dynamic resolution. `post.gd`: final picture pass.
- `ui.gd` `graphics()`: the settings page with the five sets and all switches.
- `fx.gd`: `impact()` per element, sparks, embers, flames, ice shards, stains on the ground (Decal), branching lightning, shock waves, heat (`Look.hot`). `slash.gd`: trail of the blade and what enchanted weapons give off. `shot.gd`: flying spells and breath.
- `world.gd` `flame()` / `_flicker()`: lamps flicker, the nearest indoor ones throw shadows. Cloth and hair stir (`solid.gdshader` vertex).
- Faces use layer 65.
- Tests can never catch the mouse: only `G.hold_mouse()` may set it.
- Tests: `--qa=looks` (env SET, PICK; `TAG=a` for a second copy at once), `--qa=sets` (speed of each set, R=1920x1080, PICK=0,2,4), `tools/shade.sh`, `tools/grid.ps1` (run it from the PowerShell tool). Text edits: `tools/rep.pl < patch`. No python here.

## Next
1. Speed is good: High at 1080p gives 75 in the big city and 68 at a camp (`--qa=cost`). `fight` and `magic` pictures looked at: good.
2. Passed: `fight`, `magic` (78 spells), `ui`, `dungeon`, `fly`, `save`; cave, magic and menu pictures looked at. Fly: 38 pictures a second and one stop of 520 ms (two games at once): run `fly` alone and compare with 0.6.1. Still to run: `mouth`, `maker`, `menu`, `quest1`, `old`. Look once more at `lo_*_{snow,forest,river,city}` after the last colour changes, and at the fly pictures.
3. Version is set to 0.7.0 everywhere, `publish.sh` pushes `HEAD:main`. Still: export, check that the server build leaves the new files out, guides (new section, five picture sets, Settings names), pack, ZIP, icon, upload, memory, report.
   Sam wants a percent on every step and message (whole update: 80%).
4. Release plan: build in `ashen-realms-next/dist`, copy `voice`, `GUIDE.txt`, `README.txt`, `SERVER-GUIDE.txt` from `../ashen-realms/dist/AshenRealms-0.6.1`, test the exe with `qax.sh`, then copy the folder, ZIP and ico into `../ashen-realms/dist`, desktop icon pointing there. `publish.sh` pushes `main`: from this worktree push `HEAD:main` instead. `main` had no new commits at 18:05.
5. 18:27: flying is smooth now (cities are built one at a time, nearest first; worst stop 1.4 s before, 0.28 s now; `stream()` in `world.gd`). README, GUIDE and SERVER-GUIDE for 0.7.0 are written in `dist/AshenRealms-0.7.0`. Running: maker, quest1, old, mouth, menu, inside (`shots/<name>.log`). Then: `Godot --headless --export-release "Windows Desktop"` and `"Server"` from `game`, copy `voice` from the 0.6.1 folder, `qax.sh fight fly`, server start test, then step 4.
6. NEXT UPDATE, asked by Sam 2026-12-24, start right after 0.7.0 is released: people pull all menus out on old medieval paper (notebook pages); same buttons, same blurry background.
   Sam 18:40: the book comes in from the RIGHT side of the screen, ONLY for Escape and I and what lies inside those two. Everything else (talk, shop, board, craft, lock, main menu) keeps the old frame.

7. NEXT: 0.8.0. The list is in the memory file ashen-realms-0-8-wishes.md. Nothing of it is built yet.
   Done so far: clothes, shoes, skin and scales in solid.gdshaderinc (tailor), beast faces, drape.gd (capes and tails). Test scene: folk.

## 0.8.0 "Drakvarn" (24 December)
Everything on the wish list is built: open book of two pages (`stage.page`, `ui.window`, `ui._turn_page`, `turn.gdshader`, `_grab/_carry`), lock picking in the world (`ui.lockpick`, `LockView`, `rig.reach`), chest opening (`ui.unchest`), talking (`ui.say_win`), bars (`Hud._core`), burnt houses (`sites._charred`), doors (`kit.door`), clear hallways (`interior.dodge`), name Drakvarn (user folder stays "Ashen Realms" so old saves load).
0.8.0 is packed in `dist/Drakvarn-0.8.0` and published as v0.8.0. Nothing is left open.
Added late on 24 December: secret room (`hoard.gd`, Backspace), music off by default (`cfg.hush`), long hair swings (`Human._strings`, `Drape._mane_step`), HUD stages are only drawn when something moves (`Stage.wake`). Scenes: hoard, hair, bars, slow.

# 0.9.0 (24 December 2026)
The campaign is new: THE WALKING MOUNTAIN (`camp.gd`, plan and story in `GIANTS.md`). `orrun.gd` is the giant himself (scenery, 190 times a person, own shader `shaders/orrun.gdshader`, `Orrun.tick` in `game.gd`, seen at every new chapter, now and then, on the first morning, and kneeling at the last arena after the final fight). `trailer.gd` is the opening screen (8 kinds of shots, last 40 remembered in `cfg.seen`). Boss ids are the old ones, their bodies and names are new (`mobs.gd`). `_anew()` in `game.gd` restarts the main story for saves older than 0.9.0. Voices: `tools/story_voices.sh`; the voice program and `dl/book` were copied into this worktree.
Tests: `orrun`, `ending`, `shots` (HALF=1 for the other four kinds), `big`, `bossa`..`bossd`, `quest`..`quest3`, `old`.
Release steps left for 0.9.0, tick here: voices (`shots/voices2.log` says PACK) -> `dist/Drakvarn-0.9.0/voice` (copy of 0.8.0's with the new `story.bin`) -> `bash shots/x2.sh quest shots`, `ending old`, `fly cave` on the finished program -> `tools/pack.sh 0.9.0`, ZIP, `tools/emblem.ps1`/`desktop.ps1` icon, `tools/publish.sh 0.9.0 "text"` in the background -> report, spoken, "I am done."
