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
1. Speed: High at 1080p gave 47 in the big city (probably the processor, Low gave 43), 63 at a camp. Goal 60.
2. Tests `fly`, `dungeon`, `mouth`, `fight`, `ui`, `maker`, `save`, `menu`, `magic`; look at the pictures. Flying must stay exactly as it is.
3. `qax.sh`, `project.godot`, `export_presets.cfg`, version 0.7.0; new files packed, server build leaves them out. Merge `main`. Then exe, pack, ZIP, icon, upload, memory, report.
