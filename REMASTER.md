# The 0.7.0 graphics remaster: where it stands (branch `remaster`, folder `ashen-realms-next`)

## Done
- `tools/Tex2.cs` + `tools/tex2.ps1` paint 65 surfaces of 512 dots (colour, relief, roughness, height) into `shots/paint`; `tools/texpack.gd` packs them into `game/baked/surf.bin` and `surfn.bin`. `noise.dat` comes from the same painter (copy `shots/paint/noise.png`).
- `game/shaders/lit.gdshaderinc`: the shared light (sun, sky from above, ground bounce, skin, cloth, hair, metal, cloud shadows, optional ink). New `terrain`, `solid`, `leaf`, `grass`, `litter`, `sky`, `water`, `mist`, `fx`, `smoke`, `post.glsl`, `copy.glsl`.
- `game/look.gd`: five sets (Low..Cinematic), every switch in `KEYS`, dynamic resolution. `game/post.gd`: final picture pass.
- `game/world.gd`: hemisphere light, mist, ripples, floating seeds / fireflies / embers / dust, grass and litter rings.
- Tests can never catch the mouse: only `G.hold_mouse()` may set it, and it refuses during `--qa`. Keep it so.
- Tests: `--qa=looks` (`game/looks.gd`; env SET, PICK), `TAG=a` lets a scene run twice at once, `tools/shade.sh` checks shaders in 3 s, `tools/grid.ps1` lays pictures on a sheet. "Before" pictures: `shots/lo_old_*.jpg`.

## Next
1. `looks.gd`: for the indoor scenes make the player's own camera current (the pictures are black only because the test camera is still outside).
2. Tuning: snow too bright, and roofs get none (loosen the slope limit for roofs 18, 19); town mist too thick and white in deep valleys (`dip` in `mist.gdshader`, at most 1.0); leaves still too pale (about 0.45 with a soft cap), pines too blue-green; far trees (`near_lod` below 0) too dark; clouds a little grainy; paving 58 to 61 too bright (about 0.78).
3. Faces: `human.gd:172` uses layer 51 for skin; give it 65, which `solid.gdshader` already treats as a face (other shaders and the icon code must cope with 65).
4. `fx.gd`: `mat()` must hand `noi` to the shader; `puff_mesh()` should use `smoke.gdshader` (also used by map3, site, world); ring shape 4 is for shock waves, shape 1 is the circle of runes; `Look.hot()` for heat and shock waves is ready but nothing calls it.
5. Still to write: trail of the blade (shape 2), sparks, lingering smoke and embers, scorch marks, glowing enchanted weapons, flicker of torches and shadows for the nearest lamps, a check of indoor light.
6. Settings page in `ui.gd` (about line 565): use `Look.SETS`, `Look.preset()` and `Look.KEYS`; keep the ink look and the pixels as switches.
7. Speed: run `--qa=pace` alone. Goal 60 pictures a second at 1080p on High with a GTX 1660 SUPER. The runs so far (720p, two games at once) gave 36 to 61.
8. Tests `fly`, `dungeon`, `mouth`, and that fights, menus, map, icons, character maker and save games still work. Flying must stay exactly as it is.
9. `qax.sh` and `export_presets.cfg`: version 0.7.0, make sure the new files are packed and the server build leaves them out. Then exe, pack, ZIP, icon, upload, memory, report.
