# 0.9.0: a new campaign about giants (asked 24 December 2026)
Work here in `ashen-realms-next` (branch `remaster`, pushed to GitHub `main`). Rules, tests and packing: `REMASTER.md`. Wishes: memory `drakvarn-0-9-wishes.md`.

## The story: THE WALKING MOUNTAIN
Hook: something as tall as a mountain walks over Harrow's Rest at night. It never looks down. Hearths spill and the village burns. At dawn you see its back, going away over the hills. The biggest thing in the world is RUNNING AWAY. From what?
- The main giant: **Orrun, the Walking Mountain**. As high as a mountain (about 250 m), trees and snow on his shoulders, a broken chain on one ankle. Seen far off, going away, in most chapters, always further on.
- Truth, found piece by piece: the giants are the oldest people. Long ago the first Queen of Aldermere cut out the **Hearthstone** (the warm heart of the giants' home) and built her city on it. Giants without it turn to stone or lose their minds, one by one. Chancellor Orrin Vale found the old horn that calls and drives giants by the stone. He blows it to make them clear the land and to be king of a safe realm. Orrun hears the horn wherever he goes; it burns. He runs from it, carrying the last giant child, asleep in his hand.
- So: villain Vale (believable, sad, sure he is right), the horn, and the choice what to do with Orrun and the stone.
- Kept people: Maera, Isolde's bell, Tamsin Reed, Corin Ashby, Queen Ysolde, the other rulers (`Quests.RULER`), Rememberers and echoes (Z). Old marks (a_...) and `unity` keep working.
- The seven great giants, old boss ids kept (arenas, saves, items hang on them), new bodies and names, no dragons, spiders or vampires among them: thromgar = Thromgar the Mountain Breaker (snow); webs = Old Mother Bramble, moss giantess of Eldergrove; drowned = Hollin the Drowned Giant (marsh, coast); azareth = Skarn the Red, giant who eats people; colossus = the Iron Giant, a giant sealed in dwarf armour; hollowking = the Bone King, a dead giant king; varkhul = Cinder, the fire giant of Ashen Peaks; nythrax = the last fight: Orrun's own fallen brother driven by the horn, or Vale in the giant's armour (decide when writing).
- Endings (four): the stone goes home and Orrun lies down and becomes a mountain; Orrun is felled; the horn is kept and you rule the giants; giants and people share the land (needs friends).
- New chapters use the engine in `camp.gd` (talk, echo, walk, boss_st, marks). Simple words, short lines, no dragons at all.
- Opening text, title line (now "The Seven Kings Below"), quest reward "young ash dragon" mount, faction "Dragonwardens", item names (Dragonbone, Dragonscale), tales and books: turn dragon into giant in everything the story shows. Ids inside the code stay the same so saves load.
- Saves in the middle of the old campaign: `older()` in `game.gd` restarts the main quest at chapter 0 of the new story, everything else is kept, with a message.

## Orrun in the world
A mesh far bigger than any mob, no fighting body: own node `orrun.gd`, walks slowly along a path at the edge of sight, always away from the player, feet hidden by hills, haze by distance (camera far plane!), ground shake and low footsteps, birds. Shown at story moments and now and then after. Must run on the GTX 1660 without slowing.

## Opening screen
Like a trailer: a shuffled list of at least 20 different shots (mountains, coast, snow, castles, river, city, night fire, storm, giants, Orrun on the horizon), 6 to 9 s each, soft cut between, other hours and weather, random starting points, and the last ones seen are remembered in the settings so the same shot does not come back soon. Only the camera flies, never a person. Shot helpers exist in `film.gd` (glide, hill, wide, s_peaks...). Menu must stay quick and readable, music stays off.

## Steps
1 story text (DONE, `camp.gd`; final boss is Morrun the Cold Brother, id nythrax; child in Orrun's hand; reward of main10 is an ember elk), 2 giant bosses, 3 Orrun, 4 campaign wired, 5 voices (`tools/story_voices.sh`), 6 opening screen, 7 tests (old saves, quest1..3, menu, fly), 8 release 0.9.0 with a new icon.
