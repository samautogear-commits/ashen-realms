class_name Feats
# The rules of raids, arenas, guild halls, territory and businesses. Plain tables read by both the game and the server.
const RAIDS := {
	"catacomb": {"n": "The Ashen Catacombs", "theme": "crypt", "grp": "undead", "lv": 12, "region": 7, "boss": ["boss:r_sexton", "boss:r_choir", "boss:r_saint"], "txt": "Three keepers of the dead, one below the other.", "gold": 900},
	"frostvault": {"n": "The Vault of Winter", "theme": "ice", "grp": "ice", "lv": 22, "region": 0, "boss": ["boss:r_rime", "boss:r_matron", "boss:r_winter"], "txt": "Something under the ice has been counting the years.", "gold": 1800},
	"cinderthrone": {"n": "The Cinder Throne", "theme": "lava", "grp": "fire", "lv": 32, "region": 4, "boss": ["boss:r_forge", "boss:r_herald", "boss:r_throne"], "txt": "The Crown was forged here. The forge is still lit.", "gold": 3200}}
const RAID_MOST := 18
const BOSS := {
	"boss:r_sexton": {"n": "The Grey Sexton", "team": "undead", "hp": 900, "d": 24, "sp": 4.6, "xp": 700, "base": "wight", "look": {"s": 1.7}, "wp": ["scythe"], "am": ["Steel"], "ph": [[["melee", 1, 1.5], ["heavy", 1.4, 6]], [["melee", 1, 1.4], ["summon", 0, 13, "skeleton"], ["heavy", 1.4, 5]], [["melee", 1.1, 1.2], ["summon", 0, 12, "skelarch"], ["nova", 1, 7, "frost"]]], "say": ["You are early. The graves are not dug.", "Up. All of you, up. There is work.", "Then I will dig yours with my hands."]},
	"boss:r_choir": {"n": "Mother of the Choir", "team": "undead", "hp": 1050, "d": 24, "sp": 4.8, "xp": 850, "base": "ghost", "look": {"s": 2.1, "fade": 0.85, "crown": true}, "ph": [[["melee", 1, 1.6, "frost"], ["bolt", 1, 3.0, "Shadow Bolt"]], [["bolt", 1, 2.4, "Shadow Bolt"], ["blink", 0, 6], ["summon", 0, 13, "ghost"]], [["nova", 1, 6, "frost"], ["bolt", 1.1, 2.0, "Shadow Bolt"], ["blink", 0, 5]]], "say": ["Hush. They are singing.", "Can you hear your name in it?", "Sing. SING."]},
	"boss:r_saint": {"n": "Saint Aldric, Who Did Not Rest", "team": "undead", "hp": 1700, "d": 31, "sp": 5.2, "xp": 1600, "base": "knight", "look": {"s": 2.2, "crown": true}, "wp": ["greatsword"], "am": ["Silver"], "cape": Color(0.6, 0.55, 0.4), "ph": [[["melee", 1, 1.4], ["charge", 1.3, 8]], [["melee", 1, 1.3], ["wave", 1.1, 6], ["summon", 0, 14, "knight"]], [["melee", 1.1, 1.1], ["nova", 1.1, 6, "holy"], ["leapslam", 1.3, 7], ["wave", 1.1, 6]]], "say": ["I swore to keep this door.", "The oath outlived the reason. I did not.", "Release me, then. If you can."]},
	"boss:r_rime": {"n": "Rimeheart", "team": "ice", "hp": 1350, "d": 30, "sp": 4.0, "xp": 1100, "base": "icele", "look": {"s": 3.2, "bulk": 1.5}, "armor": 30, "ph": [[["melee", 1, 1.9, "frost"], ["slam", 1.3, 6]], [["melee", 1, 1.8, "frost"], ["slam", 1.3, 5], ["nova", 1, 8, "frost"]], [["quake", 1.1, 7], ["melee", 1.1, 1.6, "frost"], ["nova", 1, 6, "frost"]]], "say": ["...cold... good...", "...louder than the others...", "...CRACKS... CLOSE THE CRACKS..."]},
	"boss:r_matron": {"n": "The White Matron", "team": "beast", "hp": 1400, "d": 31, "sp": 6.2, "xp": 1200, "base": "spider", "look": {"s": 3.4, "skin": Color(0.75, 0.82, 0.9), "mark": Color(0.4, 0.7, 1)}, "ph": [[["melee", 1, 1.5, "poison"], ["web", 0.6, 5]], [["melee", 1, 1.4, "poison"], ["web", 0.6, 4], ["summon", 0, 12, "spider"]], [["leapslam", 1.3, 6], ["melee", 1.1, 1.2, "poison"], ["nova", 1, 7, "frost"]]], "say": ["...warm. It has come in warm...", "...wake, little ones. Wake and eat...", "...MINE. ALL THE WARMTH, MINE..."]},
	"boss:r_winter": {"n": "Oskarr, the Last Winter", "team": "giant", "hp": 2500, "d": 40, "sp": 5.0, "xp": 2400, "base": "giant", "look": {"s": 4.4, "bulk": 1.35, "skin": Color(0.55, 0.65, 0.78), "tattoo": 1, "crown": true}, "ph": [[["melee", 1, 2.0], ["slam", 1.3, 6]], [["melee", 1, 1.8], ["slam", 1.3, 5], ["rock", 1.1, 6]], [["melee", 1.1, 1.6], ["quake", 1.2, 7], ["nova", 1.1, 8, "frost"], ["rock", 1.1, 5]]], "say": ["Four hundred years and not one knock.", "Outside, is it spring? Do not tell me.", "THEN LET IT BE WINTER FOR EVERYONE."]},
	"boss:r_forge": {"n": "Forgemaster Ulk", "team": "fire", "hp": 1900, "d": 39, "sp": 4.0, "xp": 1700, "base": "guardian", "look": {"s": 3.2, "bulk": 1.5, "layer": 31}, "armor": 50, "ph": [[["melee", 1, 2.0], ["slam", 1.3, 5]], [["melee", 1, 1.8], ["beam", 1, 7], ["slam", 1.3, 5]], [["quake", 1.2, 7], ["melee", 1.1, 1.6, "fire"], ["charge", 1.3, 8]]], "say": ["UNSCHEDULED. VISITORS. TO THE SLAG.", "HEAT RISING. GOOD. HEAT IS WORK.", "THE FORGE. DOES NOT. GO OUT."]},
	"boss:r_herald": {"n": "The Herald of Cinders", "team": "cult", "hp": 2000, "d": 38, "sp": 5.6, "xp": 1900, "base": "demon", "look": {"s": 2.3, "bulk": 1.4}, "ph": [[["melee", 1, 1.4, "fire"], ["bolt", 1, 3.2, "Ember Dart"]], [["melee", 1, 1.3, "fire"], ["summon", 0, 13, "cultist"], ["meteor", 1, 9]], [["melee", 1.1, 1.1, "fire"], ["nova", 1.1, 6, "fire"], ["blink", 0, 6], ["bolt", 1.1, 2.4, "Ember Dart"]]], "say": ["Kneel for the announcement.", "He is awake. He knows how many you are.", "He is COMING and you are IN HIS CHAIR."]},
	"boss:r_throne": {"n": "Karrumeth, Who Wore It First", "team": "fire", "hp": 3600, "d": 50, "sp": 5.4, "xp": 4000, "base": "knight", "look": {"s": 2.9, "bulk": 1.3, "crown": true}, "wp": ["greatsword"], "am": ["Drakebone"], "cape": Color(0.7, 0.2, 0.05), "ph": [[["melee", 1, 1.5, "fire"], ["heavy", 1.4, 6]], [["melee", 1, 1.4, "fire"], ["wave", 1.1, 6], ["summon", 0, 14, "firele"]], [["melee", 1.1, 1.2, "fire"], ["nova", 1.1, 6, "fire"], ["leapslam", 1.3, 7], ["quake", 1.1, 9]]], "say": ["Another head, come to be measured.", "It burns, yes. It burned me too. I kept it on.", "I AM WHAT IS LEFT WHEN THE CROWN IS DONE."]}}
const UNIQ := {"r_saint": ["greatsword", "Silver", 5, "Aldric's Unkept Rest", {"holy": 22, "leech": 7}], "r_winter": ["warhammer", "Obsidian", 5, "The Long December", {"frost": 28, "crit": 6}], "r_throne": ["greatsword", "Drakebone", 6, "Kingmaker's Ember", {"fire": 32, "crit": 10, "leech": 6}]}
# practice bouts in the arena: one wave after another
const BOUT := [["bandit", "bandit", "pirate"], ["orc", "pirate", "banarch", "orc"], ["bear", "werewolf"], ["knight", "knight", "skelarch"], ["*troll", "orc", "orc"]]
const PITS := {"arena1": 1, "arena2": 2, "arena3": 3}
const HALL_COST := 3000
# guild hall upgrades: name, price from the treasury, what it does
const UPS := {"forge": ["Forge and anvil", 1200, "Smith without leaving the hall."], "alchemy": ["Alchemy table", 1000, "Brew in the hall."], "enchant": ["Enchanting altar", 2000, "Enchant in the hall."], "quarters": ["Kitchen and beds", 800, "Cook, and sleep for free."], "vault": ["Great vault", 1500, "The guild chest holds 250 things instead of 100."], "banners": ["War room", 1500, "A map table, and your territories pay a fifth more."]}
const COLS := [Color(0.65, 0.14, 0.14), Color(0.16, 0.32, 0.6), Color(0.18, 0.45, 0.22), Color(0.5, 0.22, 0.55), Color(0.8, 0.55, 0.12), Color(0.12, 0.5, 0.5), Color(0.16, 0.16, 0.18), Color(0.85, 0.82, 0.75)]
# one banner to hold in each region: where it stands, how hard its garrison is, who they are, gold an hour
const LAND := [
	{"n": "Keep of the Whispering Moon", "x": 273.7, "z": -1443.3, "lv": 21, "grp": "bandit", "pay": 260}, {"n": "Castle Winterwick", "x": -1548.2, "z": -169.5, "lv": 9, "grp": "bandit", "pay": 140}, {"n": "Fort Fallowfield", "x": -1210.5, "z": 2642.7, "lv": 14, "grp": "bandit", "pay": 190}, {"n": "Castle Fallowdale", "x": -1393.2, "z": -708.3, "lv": 3, "grp": "bandit", "pay": 90}, {"n": "Keep of the Howling Serpent", "x": 1619.8, "z": -2995.3, "lv": 28, "grp": "cult", "pay": 320},
	{"n": "Keep of the Forgotten King", "x": 1947.7, "z": 1968.6, "lv": 9, "grp": "pirate", "pay": 140}, {"n": "The Deepholm Gate", "x": -968.2, "z": -587.6, "lv": 16, "grp": "goblin", "pay": 210, "rad": 26}, {"n": "Keep of the Bleeding Beggar", "x": 1583.5, "z": -694.7, "lv": 21, "grp": "undead", "pay": 260}, {"n": "Castle Hartbury", "x": 26.1, "z": 3105.7, "lv": 5, "grp": "bandit", "pay": 100}, {"n": "Keep of the Burning King", "x": -1583.9, "z": -3185.1, "lv": 16, "grp": "bandit", "pay": 210}]
const HOLD := 28.0  # how close to the banner counts
const TAKE_S := 60.0  # seconds one attacker needs, alone at the banner
const SIEGE_S := 600
const TRUCE_S := 7200
const WAR_S := 1800
const WAR_STAKE := 500
# businesses: price, gold a minute, what townsfolk call it, kinds of goods that keep it running
const BIZ := {"tavern": ["Tavern", 1500, 10, ["food", "drink", "ingr"], "Food and drink"], "apothecary": ["Apothecary", 2000, 14, ["ingr", "potion"], "Herbs and potions"], "smithy": ["Smithy", 2500, 18, ["mat", "gem"], "Ore, metal, leather and gems"], "trader": ["Trading house", 1200, 8, ["junk", "tool", "ammo", "food", "mat"], "Household goods, tools and materials"]}
const BIZ_MUL := [1.0, 1.7, 2.6]
const BIZ_UP := [2000, 4500]
const BIZ_MOST := 3
const PLOTS := 3
const SUP_COST := 2
static func sup_most(lv: int) -> int:
	return 240 * lv
static func shelf(lv: int) -> int:
	return 8 + 6 * lv
static func flag_at(r: int) -> Vector2:
	var l: Dictionary = LAND[r]
	var o: float = l.get("rad", 44.0) + 5.0
	return Vector2(l.x + o * 0.6 + 9.0, l.z + o + 9.0)
static func boss_scale(n: int, lv: int, base: int) -> Vector2:  # health and damage for so many players of that level
	var k := 1.0 + maxi(0, lv - base) * 0.05
	return Vector2((0.6 + 0.4 * n) * k, minf(1.0 + 0.02 * (n - 1), 1.25) * (1.0 + maxi(0, lv - base) * 0.03))
static func clock(s: float) -> String:
	return "%d:%02d" % [int(s) / 60, int(s) % 60]
