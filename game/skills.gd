class_name Skills
# id: [title, [[perk name, text, key, value, skill needed]...]]. Every key is read somewhere in the combat, craft or social code.
const L := {
	"onehand": ["One-Handed", [["Armsman", "+15% one-handed damage", "dmg_onehand", 0.15, 5], ["Economy of Motion", "Swings cost 25% less stamina", "cost_onehand", 0.25, 15], ["Bladedancer", "Attack 12% faster", "spd_onehand", 0.12, 30], ["Master-at-Arms", "+30% one-handed damage", "dmg_onehand", 0.30, 50]]], "twohand": ["Two-Handed", [["Heavy Hitter", "+15% two-handed damage", "dmg_twohand", 0.15, 5], ["Long Wind", "Swings cost 25% less stamina", "cost_twohand", 0.25, 15], ["Momentum", "Attack 12% faster", "spd_twohand", 0.12, 30], ["Giant's Arm", "+30% two-handed damage", "dmg_twohand", 0.30, 50]]],
	"archery": ["Archery", [["Marksman", "+15% bow damage", "dmg_archery", 0.15, 5], ["Quick Draw", "Draw 30% faster", "draw", 0.3, 15], ["Second Arrow", "20% chance to loose two", "multi", 0.2, 30], ["Heartseeker", "+30% bow damage", "dmg_archery", 0.3, 50]]], "heavy": ["Heavy Armor", [["Plated", "+15% heavy armour", "hv", 0.15, 5], ["Conditioned", "Heavy armour no longer slows you", "hvw", 1.0, 20], ["Walking Fortress", "+30% heavy armour", "hv", 0.3, 45]]],
	"light": ["Light Armor", [["Fitted Leathers", "+15% light armour", "lt", 0.15, 5], ["Windrunner", "Sprinting costs 35% less stamina", "run", 0.35, 15], ["Tumbler", "Dodge rolls cost 35% less", "roll", 0.35, 25], ["Second Skin", "+30% light armour", "lt", 0.3, 45]]], "block": ["Blocking", [["Shield Wall", "Blocking costs 20% less", "blk", 0.2, 5], ["Quick Reflexes", "Longer parry window", "parry", 0.08, 15], ["Bulwark", "Blocking costs 30% less", "blk", 0.3, 40]]],
	"stealth": ["Stealth", [["Soft Step", "15% harder to detect", "stl", 0.15, 5], ["Backstab", "+1.5x sneak attack damage", "sneak", 1.5, 15], ["Ghost", "20% harder to detect", "stl", 0.2, 30], ["Executioner", "+3x sneak attack damage", "sneak", 3.0, 50]]], "lockpick": ["Lockpicking", [["Nimble Fingers", "Wider sweet spot", "lock", 0.25, 5], ["Treasure Sense", "Chests hold 25% more gold", "chestg", 0.25, 20], ["Master Thief", "Much wider sweet spot", "lock", 0.5, 45]]], "pickpocket": ["Pickpocketing", [["Light Fingers", "+15% success", "pp", 0.15, 5], ["Cutpurse", "+25% success", "pp", 0.25, 25]]],
	"speech": ["Speech", [["Haggler", "10% better prices", "price", 0.1, 5], ["Silver Tongue", "+20% persuasion", "pers", 0.2, 15], ["Merchant Prince", "15% better prices", "price", 0.15, 40]]], "smithing": ["Blacksmithing", [["Apprentice Smith", "Forge steel and silver", "smith", 1, 10], ["Journeyman Smith", "Forge elven and dwarven", "smith", 1, 25], ["Master Smith", "Forge obsidian and dragon gear", "smith", 1, 45]]], "enchanting": ["Enchanting", [["Lasting Runes", "+20% enchantment strength", "ench", 0.2, 10], ["Soulweaver", "+35% enchantment strength", "ench", 0.35, 35]]], "alchemy": ["Alchemy", [["Steady Hand", "25% chance to brew double", "brew", 0.25, 10], ["Grand Alchemist", "+40% chance to brew double", "brew", 0.4, 35]]], "cooking": ["Cooking", [["Camp Cook", "Food restores 50% more", "cook", 0.5, 10]]], "fishing": ["Fishing", [["Patient", "Carry 20 more", "carry", 20, 10]]], "mining": ["Mining", [["Deep Vein", "+1 ore per vein", "ore", 1, 10], ["Prospector", "25% chance of a gem", "gem", 0.25, 25]]], "woodcutting": ["Woodcutting", [["Broad Back", "Carry 30 more", "carry", 30, 10]]]}
static func title(n: String) -> String:
	return L[n][0] if L.has(n) else n + " Magic"
static func all() -> Array:
	return L.keys() + Magic.SCH
static func perks(n: String) -> Array:
	return L[n][1] if L.has(n) else [["Adept of " + n, "+15% " + n + " power", "dmg_" + n, 0.15, 5], ["Efficient " + n, n + " spells cost 20% less", "cost_" + n, 0.2, 15], ["Overflowing " + n, "15% chance to cast for free", "free_" + n, 0.15, 30], ["Master of " + n, "+35% " + n + " power", "dmg_" + n, 0.35, 50]]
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
