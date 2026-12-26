class_name Skills
# id: [title, [[perk name, text, key, value, skill needed]...]]. Every key is read somewhere in the combat, craft or social code.
const L := {
	"onehand": ["Small Weapons", [["Trained Arm", "+15% small weapon damage", "dmg_onehand", 0.15, 5], ["Economy of Motion", "Swings cost 25% less stamina", "cost_onehand", 0.25, 15], ["Steel Dancer", "Attack 12% faster", "spd_onehand", 0.12, 30], ["Blade Teacher", "+30% small weapon damage", "dmg_onehand", 0.30, 50]]], "twohand": ["Great Weapons", [["Heavy Hitter", "+15% great weapon damage", "dmg_twohand", 0.15, 5], ["Long Wind", "Swings cost 25% less stamina", "cost_twohand", 0.25, 15], ["Full Swing", "Attack 12% faster", "spd_twohand", 0.12, 30], ["Giant's Arm", "+30% great weapon damage", "dmg_twohand", 0.30, 50]]],
	"archery": ["Bows", [["True Aim", "+15% bow damage", "dmg_archery", 0.15, 5], ["Fast String", "Draw 30% faster", "draw", 0.3, 15], ["Second Arrow", "20% chance to loose two", "multi", 0.2, 30], ["Heartseeker", "+30% bow damage", "dmg_archery", 0.3, 50]]], "heavy": ["Plate Armour", [["Plated", "+15% heavy armour", "hv", 0.15, 5], ["Used to the Weight", "Heavy armour no longer slows you", "hvw", 1.0, 20], ["Walking Fortress", "+30% heavy armour", "hv", 0.3, 45]]],
	"light": ["Soft Armour", [["Fitted Leathers", "+15% light armour", "lt", 0.15, 5], ["Swift Feet", "You run 15% faster", "run", 0.15, 15], ["Tumbler", "Dodge rolls cost 35% less", "roll", 0.35, 25], ["Like a Glove", "+30% light armour", "lt", 0.3, 45]]], "block": ["Guarding", [["Stout Shield", "Blocking costs 20% less", "blk", 0.2, 5], ["Fast Eyes", "Longer parry window", "parry", 0.08, 15], ["Unmoved", "Blocking costs 30% less", "blk", 0.3, 40]]],
	"stealth": ["Quiet Feet", [["Soft Step", "15% harder to detect", "stl", 0.15, 5], ["From Behind", "+1.5x sneak attack damage", "sneak", 1.5, 15], ["Ghost", "20% harder to detect", "stl", 0.2, 30], ["One Clean Cut", "+3x sneak attack damage", "sneak", 3.0, 50]]], "lockpick": ["Opening Locks", [["Clever Hands", "Wider sweet spot", "lock", 0.25, 5], ["Nose for Gold", "Chests hold 25% more gold", "chestg", 0.25, 20], ["Lock Whisperer", "Much wider sweet spot", "lock", 0.5, 45]]], "pickpocket": ["Quick Pockets", [["Gentle Touch", "+15% success", "pp", 0.15, 5], ["Purse Lifter", "+25% success", "pp", 0.25, 25]]],
	"speech": ["Good Words", [["Hard Bargain", "10% better prices", "price", 0.1, 5], ["Honeyed Words", "+20% persuasion", "pers", 0.2, 15], ["Merchant Prince", "15% better prices", "price", 0.15, 40]]], "smithing": ["Forge Craft", [["Apprentice Smith", "Forge steel and silver", "smith", 1, 10], ["Journeyman Smith", "Forge leafsilver and cogwrought", "smith", 1, 25], ["Master Smith", "Forge obsidian and drake gear", "smith", 1, 45]]], "enchanting": ["Rune Craft", [["Lasting Runes", "+20% enchantment strength", "ench", 0.2, 10], ["Echo Weaver", "+35% enchantment strength", "ench", 0.35, 35]]], "alchemy": ["Brewing", [["Careful Pour", "25% chance to brew double", "brew", 0.25, 10], ["Grand Brewer", "+40% chance to brew double", "brew", 0.4, 35]]], "cooking": ["Cooking", [["Camp Cook", "Food restores 50% more", "cook", 0.5, 10]]], "fishing": ["Fishing", [["Patient", "Carry 20 more", "carry", 20, 10]]], "mining": ["Mining", [["Deep Vein", "+1 ore per vein", "ore", 1, 10], ["Prospector", "25% chance of a gem", "gem", 0.25, 25]]], "woodcutting": ["Woodcutting", [["Broad Back", "Carry 30 more", "carry", 30, 10]]]}
static func title(n: String) -> String:
	return L[n][0] if L.has(n) else n + " Magic"
static func all() -> Array:
	return L.keys() + Magic.SCH
static func perks(n: String) -> Array:
	return L[n][1] if L.has(n) else [["Skilled in " + n, "+15% " + n + " power", "dmg_" + n, 0.15, 5], ["Efficient " + n, n + " spells cost 20% less", "cost_" + n, 0.2, 15], ["Overflowing " + n, "15% chance to cast for free", "free_" + n, 0.15, 30], ["Master of " + n, "+35% " + n + " power", "dmg_" + n, 0.35, 50]]
static func buy(n: String, i: int) -> bool:
	var p: Array = perks(n)[i]
	var k := n + str(i)
	if G.s.perks.has(k) or G.s.perk < 1 or G.player.sk(n) < p[4]:
		return false
	G.s.perks[k] = 1
	G.s.perk -= 1
	if not G.s.has("pkv"):
		G.s.pkv = {}
	G.s.pkv[p[2]] = G.s.pkv.get(p[2], 0.0) + p[3]
	G.player.recalc()
	G.sfx("level", Vector3.INF, -6, 1.3)
	return true
