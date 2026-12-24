class_name Saga
# The longer chains of the campaign. A "multi" stage opens several smaller quests at once and closes when all of them are done.
# A stage may carry take:{item:n} and give:{item:n}, applied when the stage is completed.
const NEXT := {0: 1, 1: 20, 20: 2, 2: 3, 3: 4, 4: 5, 5: 6, 6: 7, 7: 8, 8: 9, 9: 21, 21: 10, 10: 11, 11: 22, 22: 12, 12: 23}
const ACT := {0: ["ACT ONE", "Ash"], 4: ["ACT TWO", "Seven Seals"], 11: ["ACT THREE", "The Crown"], 23: ["EPILOGUE", "What Remains"]}
const HOUSE := {"ruler": "hall", "smith": "smith", "apothecary": "alchemist", "priest": "chapel", "innkeeper": "tavern", "trader": "shop", "guildmaster": "guild", "mage": "guild"}
static func shrine(r: int) -> Dictionary:
	for p: Dictionary in G.world.places:
		if p.type == "shrine" and p.region == r:
			return p
	return Quests.near(["shrine"], Quests.city(r).pos)
static func say(who: String, place: int, txt: String, lines: Array, take := {}, give := {}) -> Dictionary:
	return {"t": "talk", "who": who, "place": place, "txt": txt, "say": lines, "take": take, "give": give}
static func fetch(mobs: Array, item: String, n: int, txt: String) -> Dictionary:
	return {"t": "fetch", "mobs": mobs, "item": item, "n": n, "txt": txt}
static func _q(id: String, n: String, d: String, st: Array, gold: int, xp: int) -> Dictionary:
	return {"id": id, "n": n, "d": d, "main": false, "st": 0, "cnt": 0, "stages": st, "gold": gold, "xp": xp}
static func main(i: int) -> Dictionary:
	var n := ""
	var d := ""
	var a := []
	var gold := 0
	var xp := 0
	var ald: int = Quests.city(3).id
	match i:
		20:
			n = "A Lantern for a King's Memory"
			d = "Seal shards burn whoever carries them. The smith of Aldermere knows how to build a lantern that can hold one, if someone brings the makings."
			gold = 220
			xp = 320
			a = [say("smith", ald, "Speak with the smith of Aldermere", ["The Queen sent you? Then it is true about the seals, and I have work to do.", "You cannot put a dragon's memory in a sack. It wants a cage. My teacher left me the pattern and I have prayed never to use it.", "Teeth, for the clasp: four, from wolves that hunt together. Cold iron, blessed, for the frame. And a flame that has already outlived somebody. Bring all three. Any order you like."]),
				{"t": "multi", "subs": ["fangs", "iron", "flame"], "n": 3, "txt": "Bring together what the lantern needs"},
				say("smith", ald, "Bring the makings to the smith", ["Teeth. Iron. And... oh. Oh, that is a sad little flame. That will do very well.", "Stand back. Do not look at it while it closes.", "There. It weighs nothing, and you will be tired of carrying it by nightfall. Now go and see what the giant has for you."], {"qfang": 4, "qbless": 1, "qflame": 1}, {"qlantern": 1})]
		21:
			var kae: int = Quests.city(4).id
			n = "Four Hands, One Blade"
			d = "The Keyblade that first chained Varkhul was broken in four, and its makers with it. Forgemaster Kaelra can mend it if four peoples each give something up."
			gold = 900
			xp = 2200
			a = [say("ruler", kae, "Speak with Forgemaster Kaelra about the broken Keyblade", ["Look at it. Four pieces. Four peoples made it: marsh, sea, stone and grave. Then they stopped speaking to one another, and it broke. Nobody hit it. It simply broke.", "I need oil that will not burn, from the marsh. Iron that fell from the sky, from the sea lords. A cog from the hands that held the seal, from the dwarves. And its name, which only the dead remember.", "Four roads, Rememberer. I would not send anyone else down even one."]),
				{"t": "multi", "subs": ["oil", "star", "name", "cog"], "n": 4, "txt": "Win a gift from each of the four peoples"},
				say("ruler", kae, "Bring the four gifts to Forgemaster Kaelra", ["All four. I had a wager with myself, and I am glad to have lost it.", "Hold the lantern up. Higher. Let the shards see what is coming.", "It is done. It remembers its name. Say it quietly, near the mountain, and he will know you are there."], {"qoil": 1, "qstar": 1, "qrune": 1, "qcog": 1}, {"keyblade": 1})]
		22:
			n = "Where They Were Chained"
			d = "The shards must go back to the four old shrines where the chain was first struck. Whatever still guards them will not be glad to see you."
			gold = 1000
			xp = 2600
			a = [say("priest", Quests.city(9).id, "Speak with the priest in Stormhall", ["The council argues. Come here, where it is quiet.", "Nythrax will call his brothers out of you, one by one, the moment you stand before him. Unless they are already home. Four shrines. Four shards. Lay each one down and say that you remember.", "The guardians have been alone a long time. They may not understand that you are helping."], {}, {"qshard": 4}),
				{"t": "multi", "subs": ["st1", "st5", "st7", "st8"], "n": 4, "txt": "Lay the shards at the four old shrines"},
				say("priest", Quests.city(9).id, "Return to the priest in Stormhall", ["You are lighter. I can hear it in your step.", "He has nothing left to call. Now he is only a dragon. Listen to me: only a dragon.", "Take what the shrine has. Eat something. Then go up."], {}, {"hp3": 5, "mp2": 5, "seed": 1})]
		23:
			var f: Dictionary = G.s.flags
			var maera := ["You came back. I had counted you among the dead again. I should stop counting.", "I felt it let go. Every one of us did. I was a bird over the sea for as long as it takes to breathe in.", "We are putting the roof on the inn. It is a bad roof. Come and see it."] if f.has("end_free") else ["You came back. You are... are you sleeping? You do not look as though you sleep.", "I leave a lamp in the window now. I do not know why. It feels as if somebody is keeping watch and might like the company.", "We are putting the roof on the inn. Nobody burned it this week. I think that was you."] if f.has("end_keeper") else ["You came back. Your... Majesty. Is that the word?", "We are putting the roof on the inn. It will be a good roof. The soldiers you sent were very clear about that.", "Do you remember my grandmother's word for you? I do. I hope you do."]
			n = "What Remains"
			d = "It is over. Go home, or to what is left of it, and tell them."
			gold = 2000
			xp = 3000
			a = [say("survivor", Quests.ruin().id, "Return to Maera at Harrow's Rest", maera), say("ruler", ald, "Take the empty lantern to Queen Ysolde", ["Set it there, by the window. It looks like any lamp.", "They will write songs, and get it wrong. I have asked them to put in the giant who was only guarding something, and the tired machine, and the physician. I do not think they will.", "But you will remember. That was always the whole of it, was it not?"] if not f.has("end_emperor") else ["You need not have knocked. It is your hall.", "I will leave the lantern with you. You may find you want a light, some night, that is not your own.", "I taught my scholars to count crowns. One, they say. One, one, one. As if it were a comfort."], {"qlantern": 1})]
		_:
			return {}
	return {"id": "main%d" % i, "n": n, "d": d, "main": true, "st": 0, "cnt": 0, "stages": a, "gold": gold, "xp": xp, "i": i}
static func rite(k: String, r: int, n: String, d: String, foe: String, last: String) -> Dictionary:
	var p := shrine(r)
	return _q(k, n, d, [{"t": "place", "place": p.id, "item": "qshard", "take": {"qshard": 1}, "txt": "Lay a shard at " + p.name}, {"t": "guard", "place": p.id, "foe": foe, "n": 3, "txt": "Survive the guardians"}, {"t": "place", "place": p.id, "item": "", "txt": last}], 250, 500)
static func sub(k: String) -> Dictionary:
	var ald: int = Quests.city(3).id
	match k:
		"fangs":
			return _q(k, "Teeth of the Pack", "Four fangs from wolves that hunt together, for the clasp of the lantern.", [fetch(["wolf", "dire", "werewolf"], "qfang", 4, "Hunt wolves and take their fangs")], 60, 90)
		"iron":
			var p := Quests.near(["dungeon"], Quests.city(3).pos)
			return _q(k, "Cold Iron", "There is cold iron in the %s, and something sitting on it. It must then be blessed." % p.name, [{"t": "clear", "place": p.id, "give": {"qiron": 1}, "txt": "Kill what rules the %s and take the cold iron" % p.name},
				say("priest", ald, "Have the priest in Aldermere bless the iron", ["Cold iron. It is older than the chapel. Older than chapels.", "I shall say the words over it. I ought to tell you that I have never been sure who is listening.", "There. It is warmer now. Perhaps that is an answer."], {"qiron": 1}, {"qbless": 1})], 90, 140)
		"flame":
			var ru := Quests.ruin()
			var c := Quests.near(["camp"], ru.pos)
			return _q(k, "A Flame That Outlived Someone", "Maera kept a candle for her daughter. She may part with it, for the right thing in return.", [say("survivor", ru.id, "Ask Maera at Harrow's Rest about a flame", ["A flame that outlived somebody. You would ask me that. Here.", "My daughter Isolde wore a silver locket. The ones who came after the dragon took it from her. They are camped at %s, laughing, I expect." % c.name, "I have kept a candle lit for her since that night. Bring me the locket and you may have the candle. I will not need both."]),
				{"t": "clear", "place": c.id, "give": {"qlocket": 1}, "txt": "Kill the leader at %s and recover the locket" % c.name},
				say("survivor", ru.id, "Bring the locket to Maera", ["It still opens. Look, that is her. She hated that drawing.", "Take the candle. Keep your hand around it, on the road.", "It is strange. I thought I would mind the dark."], {"qlocket": 1}, {"qflame": 1})], 80, 140)
		"oil":
			var mire: int = Quests.city(2).id
			return _q(k, "The Marsh: Oil That Will Not Burn", "The apothecary of Mirefen can press it, from the hearts of two trolls.", [say("apothecary", mire, "Ask the apothecary in Mirefen for oil that will not burn", ["Oil that will not burn. Yes. It wants troll. The heart keeps mending itself, you see, even in the press.", "Two hearts. Fresh. They live up in the cold and in the deep marsh, and they will object."]), fetch(["troll"], "qheart", 2, "Hunt trolls and take their hearts"),
				say("apothecary", mire, "Bring the hearts to the apothecary", ["Still beating. Lovely. Hold this. Do not let go when it squeezes.", "There. One flask. The marsh gives you this, and it does not give much."], {"qheart": 2}, {"qoil": 1})], 300, 600)
		"star":
			var ci := Quests.city(5)
			var c := Quests.near(["camp"], ci.pos)
			return _q(k, "The Sea: Iron From the Sky", "Harbourmaster Brannoc owns a piece of star iron. He wants a pearl for it, and somebody else has the pearl.", [say("ruler", ci.id, "Ask Harbourmaster Brannoc for the star iron", ["The star iron? It has sat on my family's mantel for nine generations. My wife hates it.", "Still. A trade is a trade. There was a black pearl on a ship of mine, and now it is at %s. Bring me the one and you may have the other." % c.name]), {"t": "clear", "place": c.id, "give": {"qpearl": 1}, "txt": "Take the black pearl from the leader at %s" % c.name},
				say("ruler", ci.id, "Trade the pearl to Harbourmaster Brannoc", ["That is her. Look at the size of her.", "Take the iron. The sea gives you this. My wife gives you her thanks."], {"qpearl": 1}, {"qstar": 1})], 300, 600)
		"name":
			var vig := Quests.city(7)
			var p := Quests.near(["shrine"], vig.pos)
			return _q(k, "The Grave: A Name", "Only the dead remember what the blade was called. Gather their ash, burn it at a shrine, and be ready when they come to tell you.", [fetch(["skeleton", "skelarch", "zombie", "ghost", "wight", "legion", "knight"], "qash", 5, "Put down the restless dead and gather their ash"), {"t": "place", "place": p.id, "item": "qash", "take": {"qash": 5}, "txt": "Burn the ash at " + p.name}, {"t": "guard", "place": p.id, "foe": "ghost", "n": 4, "txt": "Quiet the dead who answer"},
				say("ruler", vig.id, "Ask Commander Varn what the dead said", ["I was on the wall. I heard it from here. They all said the same word, and then every one of my dead lay down at once.", "I have written it out for you. I do not want to say it aloud. The grave gives you this."], {}, {"qrune": 1})], 300, 600)
		"cog":
			var dp := Quests.city(6)
			var p := Quests.near(["dungeon"], dp.pos)
			return _q(k, "The Stone: The Hands That Held", "The Colossus had a twin that never woke. Its cog is still turning, somewhere below.", [say("ruler", dp.id, "Ask Thane Durgrim about the Colossus", ["You were kind to it. Word came. So I shall tell you a thing we do not tell.", "There were two. The second never woke, and we carried it down into the %s and told our children it was a story. Its heart-cog will be turning yet." % p.name]), {"t": "clear", "place": p.id, "give": {"qcogr": 1}, "txt": "Take the cog from the deep of the %s" % p.name},
				say("ruler", dp.id, "Show the cog to Thane Durgrim", ["Aye. That is it. Hear that? No, listen. It is not saying HOLDING. It is only ticking.", "I have cut our mark in it. The stone gives you this."], {"qcogr": 1}, {"qcog": 1})], 300, 600)
		"st1":
			return rite(k, 1, "The Shrine in the Boughs", "The first link of the chain was struck in Eldergrove.", "treant", "Say that you remember the forest")
		"st5":
			return rite(k, 5, "The Shrine by the Sea", "The second link was struck where the bells ring.", "drownedm", "Say that you remember the drowned")
		"st7":
			return rite(k, 7, "The Shrine in the Withered Lands", "The third link was struck before the land died.", "knight", "Say that you remember the king")
		"st8":
			return rite(k, 8, "The Shrine in the Wheat", "The last link was struck in Goldenreach, by people who then went home for supper.", "guardian", "Say that you remember the makers")
	return {}
