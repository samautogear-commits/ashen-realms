class_name Camp
# The campaign: nineteen chapters. People answer to what you say, and remember it.
# Talk is written line by line:  "text" is said by whoever you speak with, "@Name: text" by somebody else in the scene.
# "> answer | marks | reply ~ more reply" is an answer to the line above it.  "[mark]" in front shows a line or an answer only if that mark is set, "[!mark]" only if not.
# Marks starting with a_ are friends made; [unity5] needs five of them.
const NEXT := {0: 1, 1: 20, 20: 2, 2: 24, 24: 3, 3: 4, 4: 5, 5: 6, 6: 25, 25: 7, 7: 8, 8: 26, 26: 9, 9: 21, 21: 10, 10: 11, 11: 22, 22: 12, 12: 23}
const ACT := {0: ["ACT ONE", "Ash"], 4: ["ACT TWO", "Seven Seals"], 9: ["ACT THREE", "The Man With the Shards"], 11: ["ACT FOUR", "The Crown"], 23: ["EPILOGUE", "What Remains"]}
const NAMED := {"tamsin": "Tamsin Reed", "vale": "Orrin Vale", "corin": "Corin Ashby"}
static func lines(t: String) -> Array:
	var a: Array = []
	for l in t.split("\n", false):
		if l.strip_edges() != "": a.append(l.strip_edges())
	return a
static func talk(who: String, place: int, txt: String, say: String, o := {}) -> Dictionary:
	var d := {"t": "talk", "who": who, "place": place, "txt": txt, "say": lines(say)}
	d.merge(o)
	return d
static func echo(txt: String, say: String, o := {}) -> Dictionary:
	var d := {"t": "choice", "txt": txt, "say": lines(say)}
	d.merge(o)
	return d
static func walk(off: Vector3, txt: String) -> Dictionary:
	var p: Vector3 = Quests.ruin().pos + off
	return {"t": "goto", "place": Quests.ruin().id, "pos": Vector3(p.x, G.world.height(p.x, p.z) + 1.0, p.z), "r": 5.0, "txt": txt}
static func unity() -> int:
	var n := 0
	for k: String in G.s.flags:
		if k.begins_with("a_"): n += 1
	return n
static func holds(c: String) -> bool:
	for k in c.split("&"):
		var no := k.begins_with("!")
		var w := k.trim_prefix("!")
		var y := false
		if w.begins_with("unity"): y = unity() >= int(w.substr(5))
		elif w.begins_with("speech"): y = G.player.sk("speech") >= int(w.substr(6))
		elif w.begins_with("gold"): y = G.s.gold >= int(w.substr(4))
		else: y = G.s.flags.has(w)
		if y == no: return false
	return true
static func cond(l: String) -> Array:  # [may it be shown, the rest]
	if not l.begins_with("["): return [true, l]
	var e := l.find("]")
	return [holds(l.substr(1, e - 1)), l.substr(e + 1).strip_edges()]
static func speaker(l: String) -> Array:  # [name or "", words]
	if not l.begins_with("@"): return ["", l]
	var e := l.find(": ")
	return [l.substr(1, e - 1), l.substr(e + 2)]
static func mark(fx: String) -> void:
	for f in fx.split(","):
		f = f.strip_edges()
		if f == "": continue
		if f.begins_with("gold"):
			G.s.gold = maxi(0, G.s.gold + int(f.substr(4)))
			G.ui.toast("%s gold" % f.substr(4), Color(1, 0.86, 0.4))
		elif f.begins_with("item:"):
			var b := f.substr(5).split("*")
			G.game.give(Items.stack(b[0], int(b[1]) if b.size() > 1 else 1))
		else:
			if f.begins_with("a_") and not G.s.flags.has(f): G.ui.toast("They will remember this.", Color(0.7, 0.9, 0.6))
			G.s.flags[f] = 1
static func chapter(i: int) -> Dictionary:
	var c := func(r: int) -> int: return Quests.city(r).id
	var ald: int = c.call(3)
	var home: int = Quests.ruin().id
	var a := []
	var n := ""
	var d := ""
	var gold := 100 + i * 60
	var xp := 120 + i * 120
	match i:
		0:
			n = "Ashes at Harrow's Rest"
			d = "A dragon burned the village where you were sleeping. It is gone. Someone is alive, down by the well."
			gold = 40
			xp = 110
			a = [talk("survivor", home, "Speak with the woman by the well", """
				You are alive. I counted the dead, and I counted you with them.
				> Who are you? | | Maera. Maera Thornfield. I kept the inn. That was the inn, over there.
				> What happened here? | | A dragon. It came at night. It did not hunt. It circled three times, and then it burned us.
				> Are you hurt? | maera_kind | You ask me that? You have ash in your hair and no shoes on. No. I am not hurt. Thank you.
				My daughter Isolde was in the bell tower. She rang the bell, so that people could run.
				The bell stopped. I cannot make my legs go and look. Would you go?
				> I will go. | maera_kind | It is the tall one, to the north. Go slowly. The beams are still hot.
				> Come with me. We go together. | maera_brave | No. If I see it, it is true. You go. I will stand here and be a coward for a little while.
				> We should leave. It may come back. | maera_cold | It may. I am still asking you."""),
				walk(Vector3(3, 0, -20), "Look for Isolde at the bell tower"),
				echo("Say goodbye to Isolde", """
				The tower has fallen. A young woman lies under the bell rope. She is still holding it.
				When you kneel down, something lifts from her, like breath on a cold morning. It goes into you.
				@Isolde: Ring it again. Again. There are still people in the mill.
				You remember it as if it was you. The rope. The heat. You were not even afraid.
				> Close her eyes and ring the bell once. | isolde_bell | The bell is cracked, and the sound is ugly. Down by the well, a woman puts her hand on her mouth.
				> Take the rope end back for her mother. | isolde_rope | It is a short piece of rope, worn smooth by one pair of hands.
				> Go back. There is nothing to do here. | isolde_left | You go back. The memory comes with you. It does not ask."""),
				talk("survivor", home, "Tell Maera what you found", """
				You were a long time.
				> She rang the bell until the end. People lived because of her. | maera_truth | Yes. Yes, that is Isolde. She never could stop a thing once she had started it.
				> She did not suffer. | maera_lie | You are a kind liar. I will keep it anyway.
				[isolde_bell] I heard the bell. I thought, for a moment. Well. It was good of you.
				[isolde_rope] Is that. Give it here. She complained about this rope every single day.
				There is something else. You have a look on you. My grandmother told me about it. She called them Rememberers.
				The dead leave an echo. Most of us walk through it. You take it with you. Stand near the fallen and press Z, and they will help you.
				The dragon said a word when it circled. I heard it. Nythrax. I think it is a name.
				Go to Aldermere and tell the Queen. The road runs west. There is nothing on it tonight but the wind.
				> I will come back when this is over. | promise | Then I will try to have a roof on something.
				> What will you do? | | Bury them. Then sweep. I am an innkeeper. There is always sweeping.""")]
		1:
			n = "A Road to Aldermere"
			d = "Bring word of the dragon to Queen Ysolde. A scout of the Royal Legion is waiting by the well in Aldermere."
			a = [talk("tamsin", ald, "Speak with the scout by the well in Aldermere", """
				Stop. Ash on your boots, no pack, and you walked in from the east. You are from Harrow's Rest.
				I am Tamsin Reed. I scout for the Legion. I saw the smoke four days ago and nobody would let me ride.
				> Why not? | | Orders. The Chancellor said it was a grass fire. I have seen grass fires. They do not scream.
				> You could have gone anyway. | tam_hard | Yes. I could have. I have been saying that to the ceiling every night.
				> It is not your fault. | tam_kind | Say that again when I am older. I might believe it by then.
				The Queen is in the Great Hall. She is good. Tired, but good. The thin man next to her is Orrin Vale. He is clever. Watch him.
				> I will watch him. | tam_warn | Good. And if you need a friend with a fast horse, I am always by this well."""),
				talk("ruler", ald, "Speak with Queen Ysolde in the Great Hall", """
				Come closer. They tell me you walked here from Harrow's Rest. How many are left?
				> One. Her name is Maera. | queen_name | Maera Thornfield. I stayed at her inn when I was a girl. She gave me honey cake and told me to sit up straight.
				> Almost none. Your soldiers never came. | queen_blame | No. They did not. I will find out why. You may be angry in this hall. I would think less of you if you were not.
				Seven dragon kings sleep under our mountains. Something old holds them there. We call it the Ashen Crown. It has seven seals, and each seal has a keeper.
				The keepers are going mad. One by one. If all of them fall, the seven will wake.
				@Orrin Vale: Majesty, these are nursery stories. The traveller is tired. Perhaps a bed, and a coin.
				The traveller heard the dragon speak, Orrin. What did it say?
				> It said a name. Nythrax. And I carry the memory of the dead. | a_queen,told_truth | A Rememberer. In my own hall. Then there is hope, and I had stopped looking for any.
				> It said a name. Nythrax. | told_some | The eldest of the seven. You are leaving something out. I can wait.
				> Ask your Chancellor. He seems to know a lot. | vale_annoyed | @Orrin Vale: I know a great many things. It is why I sleep so badly.
				A giant named Thromgar has closed the northern road. He keeps the first seal. Bring me the shard of it, before he breaks.
				First see the smith here in the city. A shard will burn through your hand. You need a lantern to carry it."""),
				talk("vale", ald, "Speak with Chancellor Vale outside", """
				A word, before you go. I was rude in there. I did it on purpose. People talk more freely about a rude man.
				I have read about your kind. There were forty Rememberers once. Do you know what happened to them?
				> Tell me. | | They remembered too much. In the end they could not find themselves in the crowd.
				> I do not trust you. | vale_cold | Good. Keep that. It will serve you well with everyone else too.
				I only ask one thing. When you hold the first shard, listen to it. Then ask yourself who built the prison, and who told us they were monsters.
				> Do you want them free? | | I want the farms to be there in ten years. I have done the sums. Seven dragons cannot be killed. They might be spoken to.
				> I will write to you about what I find. | vale_ear,item:hp2*2 | Then you are wiser than my Queen. Here. Something useful. Call it a habit of mine.
				> I answer to the Queen. | vale_no | So do I. That is what makes it hard.
				[vale_ear] Drink it before you are brave, not after.""")]
		20:
			return {}
		2:
			n = "The Breaker's Table"
			d = "Thromgar the Mountain Breaker keeps the first seal in the snow of Frosthelm."
			a = [Quests.boss_st("thromgar", "Defeat Thromgar the Mountain Breaker"), echo("Listen to Thromgar's echo", """
				The giant is still. His echo is slow and heavy, like snow sliding off a roof.
				@Thromgar: Small ones came. They gave me a bright thing. They said, keep this, big one, and we will bring you songs.
				@Thromgar: I kept it. Nobody came with songs. Four hundred winters. Then it began to talk.
				Far off, on the ridge, other giants are standing in a row. They are not coming closer. They are waiting to see what you do.
				> Pile stones over him, as giants do. | a_giants,giant_grave | It takes until dark. When you look up, one of the giants has come down. She puts the last stone on for you. She hums something. It is a song.
				> Bow to them and take the shard. | giant_bow | They bow back. It is a stiff, sad thing. They walk away into the snow.
				> Take the shard, and his gold. He does not need it. | giant_rob,gold+300 | It is heavy gold, and old. On the ridge there is nobody any more."""),
				talk("ruler", ald, "Return to Queen Ysolde", """
				You have it. It is warm. It is almost breathing. Put it back in the lantern, please.
				What was he, at the end?
				> He was a guard. We forgot him, and he went mad alone. | thrum_truth | Four hundred years. And we sent him soldiers instead of songs. Write that down, Orrin. Write it down exactly.
				> He was a monster, and he is dead. | thrum_hard | Perhaps. But you did not look at me when you said it.
				[giant_rob] The giants have burned a tollhouse. They say someone robbed a grave. I do not suppose you know anything of that.
				[giant_grave] A strange thing. The giants have moved off the road by themselves. Merchants are weeping with joy.
				@Orrin Vale: Majesty. A private matter. One of the shards from the vault is missing. We had one, from my own collection. Now we do not.
				Then we have a thief. Rememberer, I must ask one more thing of you today.""")]
		24:
			n = "A Thief in Aldermere"
			d = "A seal shard was stolen from the palace. Tamsin has caught a man. She is not sure he is the right man."
			a = [talk("tamsin", ald, "Ask Tamsin about the thief", """
				His name is Corin Ashby. He steals for a living and he is proud of it. But he says he did not do this one, and he seems hurt that we asked.
				The guards want to hang him by morning. It is very quick, for a thief. Someone is in a hurry.
				> Who is in a hurry? | tam_warn | The order has the Chancellor's seal. All orders do. That proves nothing. I hate that it proves nothing.
				> Let me talk to him. | | Please. He is over by the stalls, in irons. He keeps getting out of them and handing them back."""),
				talk("corin", ald, "Question Corin Ashby", """
				Ah. The one with the lantern. Good evening. I would shake your hand, but I am told I am a prisoner.
				> Did you take the shard? | | No. I took the silver spoons, the small clock, and one very nice hat. The box for the shard was already empty.
				> Why should I believe a thief? | | Because a thief knows what a good lock looks like. That lock was opened with a key. There are two keys. The Queen has one.
				> Who has the other key? | corin_key | A tall man, thin, sleeps badly. I see you have met him.
				I could be wrong. I have been wrong before. That is how I got these scars, and a wife.
				So. In the morning they hang somebody. It can be me. It would be very tidy.
				> I will tell the Queen you are innocent. | corin_saved,a_corin | You would stand up in front of all of them, for me? Nobody has done that since my mother, and she was lying.
				> [speech10] Work for me, and this never happened. | corin_saved,corin_hired,a_corin | A job! An honest job! Well. Honest-ish. You will not see me. That is how you will know I am there.
				> You are still a thief. Take what comes. | corin_left | Fair. Cold, but fair. Tell them I want the hat with me."""),
				talk("ruler", ald, "Tell Queen Ysolde what you believe", """
				Well? Is it the thief?
				> No. The lock was opened with a key. Ask who has the other one. | accused_vale | I know who has the other one. He taught me to read. Say nothing of this. Not yet. Let me look at him for a few days.
				> No. I do not know who did it. | corin_doubt | Then nobody hangs. I would rather have an open door than a wrong rope.
				> Yes. He did it. | corin_blamed | Then it is done. You sound very sure. I wish it made me feel better.
				[corin_blamed&!corin_hired] @Orrin Vale: A sad business. But a closed one.
				[corin_blamed&corin_hired] @Orrin Vale: It seems the man has slipped his chains and gone. How careless of someone.
				The next seal is in Eldergrove, in the deep forest. They have stopped sending me letters. That is never good. Go to Lady Sylmira.""")]
		3:
			n = "The Silent Boughs"
			d = "Eldergrove has stopped sending letters. Lady Sylmira of Sylthariel knows why, and does not want to say it."
			a = [talk("ruler", c.call(1), "Speak with Lady Sylmira in Sylthariel", """
				You came by the road. Then you were lucky, or she was not hungry.
				> Who is she? | | We call her the Mother of Webs. She keeps the second seal. For three hundred years she never harmed one of us.
				> Aldermere is worried about you. | | Aldermere is worried about its letters. But thank you for walking.
				In spring she began to take children. Ours first. Then her own.
				She sang to me once. I was six, and lost, and it was getting dark. A great soft voice in the trees. I followed it all the way home.
				> Then I am sorry for what I must do. | syl_kind | Do it quickly. That is all I ask. Do not let her be afraid.
				> Is there another way? | syl_ask | I have looked for one since the snow melted. If you find it, I will kneel to you in the mud."""),
				Saga.say("apothecary", c.call(1), "Ask the apothecary of Sylthariel how to hurt her", ["She hates fire. Everyone will tell you that. But she is too wet to burn.", "Bring me three silk glands from her daughters. The thing that makes the silk will carry the flame."]), Saga.fetch(["spider"], "qsilk", 3, "Hunt giant spiders and take their silk glands"), Saga.say("apothecary", c.call(1), "Bring the glands to the apothecary", ["Good. Do not breathe in.", "There. Firebrand oil. It will find her when you draw your blade. She will be weaker before you begin."], {"qsilk": 3}, {"qbrand": 1}),
				Quests.boss_st("webs", "Defeat the Mother of Webs"), echo("Decide about the nest", """
				The great spider folds her legs in, like a hand closing. Her echo is soft.
				@Mother of Webs: Hush now. Hush. This way home, little one.
				Behind her, in the dark, is a wall of silk. There are shapes in it. Small ones. Some of them are breathing.
				Two of them are children from the village. The rest are eggs. Hundreds of eggs, and they are warm.
				> Cut the children free, and leave the eggs in peace. | a_grove,brood_spared | The children cough and cling to your neck. In the trees something very small begins to hum. It sounds like a lullaby.
				> Cut the children free, and burn the nest. | brood_burned | It burns fast. The children hide their faces in your coat. The humming in the trees stops, all at once.
				> Cut the children free, and sell a few eggs. | brood_sold,gold+400 | A collector pays well. You do not ask what they are for. One of the children is still looking at you."""),
				talk("ruler", c.call(1), "Return to Lady Sylmira", """
				They are home. Two of them. I had only hoped for bones to bury.
				[brood_spared] And the little ones in the trees are singing again. Did you do that? No. Do not tell me. Let me have it.
				[brood_spared] When you go to your last mountain, call for Eldergrove. We will come, all of us. Two legs and eight.
				[brood_burned] You burned the nest. I understand. I would have done it too. I would have been wrong too.
				[brood_sold] A man in Goldenreach is selling eggs from our forest. I will not ask you. I find I do not want to know.
				Here is the second shard. She had it in her mouth, very gently, the way a cat carries a kitten.""")]
		4:
			n = "Crown or Coin"
			d = "The Free Cities will not send soldiers to Aldermere. Without them there is no army. With the wrong word there is a civil war."
			a = [talk("tamsin", c.call(8), "Meet Tamsin in Goldenreach", """
				You found it. Isn't it awful? Even the pigeons are fat.
				Lord Goldmantle has four thousand soldiers and he pays them on time. The Queen has nine hundred and she pays them in speeches.
				[corin_blamed&!corin_hired] They hanged Corin Ashby. I was on duty. He told the hangman a joke. The hangman laughed. I keep thinking about that.
				[corin_saved] Your friend Corin sends his regards. I know, because my purse is gone and there was a note in my pocket.
				> What should I say to Goldmantle? | | Something true. He collects lies. He has a whole cellar of them.
				> Are you all right, Tamsin? | a_tamsin,tam_kind | No. But ask me again after this. It was nice to be asked."""),
				talk("ruler", c.call(8), "Hear Lord Goldmantle", """
				Sit. The chair costs more than your horse, so do enjoy it.
				The Queen wants my soldiers, my grain, and my name on a paper. When Goldenreach burned, in my father's time, no banner came from the south. Not one.
				So tell me, traveller. Why should I kneel?
				> Stand together under one crown. A house with two roofs leaks. | crown,a_gold | One crown. You say it as if it weighs nothing. Very well. I will kneel. And I will remember who asked me to.
				> Do not kneel. Stand beside her, as an equal. | free,a_gold | Equals! At last, a person of business. My soldiers will march beside hers. Never behind. She will hate it.
				> Stay home, then. See who buys your grain when everyone is dead. | free,gold_threat | Ha! That is the first honest thing anyone has said in this room. I will send half. Half, because I like you. Not more, because I like me.
				One thing more. For free, and I never say that. Someone in Aldermere has been buying old maps from me. Maps of the seals. He pays with the Queen's own gold.
				> Who? | goldmantle_hint | My buyers do not give names. But the letters are written in a very fine, very tired hand.""")]
		5:
			n = "Bells Under Water"
			d = "Ships go missing off the Shattered Coast. The crews come back. They walk back, along the bottom."
			a = [talk("ruler", c.call(5), "Speak with Harbourmaster Brannoc in Port Saltspire", """
				Three ships since the new moon. The crews came home. That is the trouble. They walked home.
				My brother was on the second one. He knocked on my door at midnight, dripping. He asked if supper was ready.
				> What did you do? | bran_ask | I gave him supper. What would you do? He sat there. Then the bells rang, and he got up and went back.
				> I am sorry. | bran_kind | Aye. So am I. He owed me money, too.
				It is the old lord of this port. He made a bargain with the sea, and he drowned for it. He keeps the third seal at the bottom of his stair. He rings, and they go to him.
				He hates lightning. If you have any, bring it."""),
				Quests.boss_st("drowned", "Defeat the Drowned Lord on the Drowned Stair"), echo("Decide about the bell", """
				The water goes quiet. The echo tastes of salt.
				@Drowned Lord: I only wanted them to come home. I asked the sea. The sea said yes. I did not ask how.
				The bell hangs behind him, green and huge. All along the stair the drowned are standing. They look at you, and they wait.
				> Ring it once more, and tell them to rest. | a_sea,bell_rest | One note, very low. They lie down where they stand, like children at the end of a long day. The water closes over them.
				> Break the bell. | bell_broken | It takes three blows. They fall all together, like cut strings. It is over. It is not gentle.
				> Leave it hanging. Someone may need an army. | bell_kept | They stay standing. They will stand there for a very long time. You can feel them, waiting, when you try to sleep."""),
				talk("ruler", c.call(5), "Return to Harbourmaster Brannoc", """
				It is quiet. I had forgotten what the sea sounds like when it is only the sea.
				[bell_rest] He came by, one last time. My brother. Just before the end. He said the soup was good. He never once said that when he was alive.
				[bell_rest] You have a harbour here, friend. Forty ships. When you need them, light a fire on any beach.
				[bell_broken] We found them on the sand in the morning. All of them. We are digging. It is something, to have a grave.
				[bell_kept] It is quiet, but they are still down there. Standing. You left them standing. Get off my dock.""")]
		6:
			n = "The Physician of Blackmarsh"
			d = "Azareth the Bloodbound was a healer once. Now he keeps the fourth seal, and a very long list of patients."
			a = [talk("ruler", c.call(2), "Speak with Reeve Odrick in Mirefen", """
				You are here for the Physician. You need not whisper. Everybody whispers.
				My great grandmother had the grey fever. Everybody in her ward was dying. He cured them. He pulled the sickness out of them and put it in himself.
				> Then he is a good man. | odrick_good | He was. Then he was hungry. Then he was both. That is the hard part to explain to children.
				> And now he kills people. | odrick_hard | Yes. And folk still leave flowers. I will not tell you they are wrong. I will not tell you that you are wrong.
				The fever is back, you know. In the villages, up the road. He would have known what to do. The old him."""),
				Quests.boss_st("azareth", "Defeat Azareth the Bloodbound"), echo("Decide what becomes of Azareth's notes", """
				His echo comes in quietly and closes the door behind it. A long room. Forty beds. One candle.
				@Azareth: Bed nine is better. Bed ten is better. I am so thirsty. Bed eleven. Write it down, or it did not happen.
				His notes are under your hand. They could cure the grey fever for good. They could also make another one like him.
				> Keep the notes. Give them to the healers. | notes | You fold the pages into your coat. Somewhere, in a memory that is now yours, a tired man puts down his pen.
				> Burn them. Let it end with him. | burned | The pages catch at once. For a moment the smoke smells like a clean bed. Then it is only smoke."""),
				talk("ruler", c.call(2), "Tell Reeve Odrick it is over", """
				So. He can sleep. I will put it in the book. Physician. Died twice. The second time was kinder.
				[notes] You kept his writing. I can see it in your coat. There is a village called Grey End in the reeds. If you mean to use it, begin there.
				[burned] No notes? Ah. Well. Perhaps it is right. There is a village called Grey End in the reeds. They have the fever. They will ask you if there was anything.
				Tamsin of the Legion is there already. She is digging.""")]
		25:
			n = "The Grey Fever"
			d = "A village is sick. Tamsin is there with a shovel. What you did with the notes matters now."
			a = [talk("tamsin", Quests.near(["town"], Quests.city(2).pos).id, "Find Tamsin among the sick", """
				Do not come too close. No, I am well. I just smell like this now.
				There are thirty in the barn. They go grey, then they go quiet. I have been singing to them. I am a terrible singer. Nobody has complained.
				[notes] You have the notes? Truly? Give them here. No, wait. Read them to me first. All of it. The bad parts too.
				[notes] It works. It says so. But the cure is blood. Somebody has to give it, and it takes something out of you, for good.
				[notes] > Take mine. | a_marsh,fever_mine | Sit down. Hold my hand. Look at me, not at the arm. There. There. You are an idiot. Thank you.
				[notes] > Ask the village. Let them choose. | a_marsh,fever_share | A whole line of them, out the door. The baker. The boy with the goat. Nobody even argued. A little from each. I have to go outside for a moment.
				[notes] > Sell the cure in Goldenreach. They will pay, and then make more. | fever_sold,gold+600 | And these? These thirty? No. I know. More people, in the end. I know. Go away, please, before I say something.
				[burned] Was there anything? In his house? A book? A bottle?
				[burned] > There were notes. I burned them. | fever_told | You. All right. All right. You had a reason. Tell me the reason. No. Do not. Hand me that shovel.
				[burned] > No. There was nothing. | fever_lied | All right. Then it is only us. Come on. They like it when somebody holds the cup.
				[burned] > Stay and help her nurse them. | a_marsh,fever_nurse | It takes nine days. Nineteen live. She keeps count out loud, every morning, like a prayer. Nineteen.
				[fever_mine] You look grey yourself. It will pass. Most of it. You did that as if it was nothing. It was not nothing.
				When this is done I am going to sleep for a year. Then I am going to learn one song properly.
				Go on. The dwarves want you. Something under their mountain has started to talk.""")]
		7:
			n = "It Is Still Holding"
			d = "Long ago the dwarves built a machine to hold a seal shut with its own hands. It was never meant to know that it was tired."
			a = [talk("ruler", c.call(6), "Go down to Deepholm and speak with Thane Durgrim", """
				Sit. Drink. You want to break the Colossus. Now say that again, slowly, to the man whose grandfather's grandfather built it.
				> I do not want to break it. I want to understand it. | dur_kind | Hm. Then drink the good one. That one is for guests I mean to keep.
				> It is a machine. | dur_hard | Aye. So is a cradle. So is a church bell. Mind your mouth in my hall.
				I hear it at night, through the rock. One word. Holding. Holding. Holding.
				When the seal cracked it walked out, into the light. It was looking for somebody to repair it. There is nobody left who knows how.
				Be kind to it. If you can manage that with a weapon in your hand."""),
				Quests.boss_st("colossus", "Stop the Iron Colossus"), echo("Decide about the Colossus", """
				The great hands open. It is the first time in nine hundred years.
				@Colossus: Holding. Holding. Who holds now?
				Its chest is open. There is a cog inside, still turning, very slowly. It is waiting for an answer.
				> I do. You can stop now. | a_stone,col_rest | The cog turns once more. It sounds like a sigh. Then it rests, and the whole mountain seems to sit down.
				> We need you once more. Sleep until I call. | a_stone,col_wake | The light in it goes low, but not out. Somewhere deep in the metal it is counting. It will know when.
				> Take the cog. It is worth a fortune. | col_sold,gold+700 | It comes out easily. The great head turns to look at the place where it was."""),
				talk("ruler", c.call(6), "Return to Thane Durgrim", """
				I know. I was at the wall with my ear on the stone. It is quiet. Nine hundred years, and it is quiet.
				[col_rest] Somebody told it to stop. Gently. We heard that too. The old women are weeping, and they are smiling. I have never seen the like.
				[col_wake] It is still counting, down there. You asked it for one more. Then we will stand next to it when it wakes. All of Deepholm.
				[col_sold] The cog. You sold the cog. Drink up. Then leave by the small door. That one is for people I do not mean to see again.
				That is five shards. The last ones who marched to the Withered Lands did not send word. Commander Varn holds the wall there. Hurry.""")]
		8:
			n = "The Court Is in Session"
			d = "In the Withered Lands the dead march under a king's banner. Commander Varn has held the wall for forty-one days."
			a = [talk("ruler", c.call(7), "Report to Commander Varn at Vigil's End", """
				Forty-one days without relief. If you are the relief, I am going to laugh, and then I am going to cry, and you will not mention it.
				> I am the relief. | varn_joke | One of you. Good. We were worried it would be crowded.
				> The Queen never sent help? | | She did. I have her letters. The soldiers never came. Somebody turned them around on the road.
				Every one I lose gets up again. They walk out through my gate, over there, to a throne. And they kneel to him.
				I called the names this morning. Some of them answered from the other side of the wall.
				> I will end him. | varn_trust | End him, and let mine lie down. That is the whole order. I have no more clever ones left."""),
				Quests.boss_st("hollowking", "Defeat the Hollow King"), echo("Answer the Hollow King", """
				The crown rolls down the steps. The hall is full of kneeling soldiers. None of them looks up.
				@Hollow King: They asked me to protect them for ever. So I did. Nobody may leave. It is not safe out there.
				His echo is cold, and it fits you far too well. For a moment every kneeling soldier turns toward you.
				> You are dismissed. All of you. Go home. | a_wall,dead_free | Helmets hit the floor, one after another, like rain. Nobody is standing. Nobody is kneeling.
				> Stand. Follow me to one last battle. | dead_kept | They stand up. All together. It is easy. It should not be this easy. They will be there when you call.
				> Sit on the throne. Only for a moment. | throne_sat | It is a good seat. You see the whole realm from here. When you get up, it is dark outside. You thought it was a moment.""")]
		26:
			n = "The Wall at Vigil's End"
			d = "The Hollow King is gone. Commander Varn's soldiers want to go home. And Tamsin has found out who turned the help around."
			a = [talk("ruler", c.call(7), "Speak with Commander Varn", """
				[dead_free] They lay down. All of mine. I walked along the row and said good night to each of them. It took all night. Thank you.
				[dead_kept] They are still standing out there. They are not his any more. They are yours. I do not know if I should salute you or bar the gate.
				[throne_sat] You were in there a day and a night. You said it was a moment. Look at me. Look at me. All right. You are still in there.
				Now the living. I have sixty left. They want to go home. If they go, this wall is empty when the last dragon wakes. If they stay, I think they break.
				> Send them home. They have done enough. | a_wall,wall_home | You hear that? That is sixty people being quiet, because they are afraid you will change your mind. Go. Go! Before she changes her mind! Ha. Look at them run.
				> Ask them to stay. Tell them why. | wall_stay | You told them the truth. All of it. Fifty-one stayed. I would not have. I am very proud and very angry.
				> Order them to stay. | wall_order | They stayed. Nobody sang tonight. They always sing."""),
				talk("tamsin", c.call(7), "Hear what Tamsin has found", """
				I rode three horses to get here. Do not hug me, I will fall over.
				I found the officer who turned the soldiers around. He had a letter. It is the Chancellor's seal, and it is the Chancellor's own hand.
				It was Vale. The grass fire at Harrow's Rest. The empty lockbox. This wall. It was always Vale.
				[vale_ear] You wrote to him, didn't you? He knew where you were going, every time. I am not angry. I liked him too. That is why I am so angry.
				[accused_vale] You said so weeks ago. The Queen would not hear it. She does now.
				He is gone. He took the shards from the vault with him. The Queen has shut her door and she will not come out.
				> Then we go to her. Together. | a_tamsin,tam_with | Together. Yes. You had better ride in front. I may fall asleep.
				> Rest here. I will go. | tam_rest | That was not a request, was it. Fine. One hour. Two. Wake me if the world ends.""")]
		9:
			var f := Quests.near(["castle"], Quests.city(3).pos, 1)
			n = "The Chancellor's Hand"
			d = "Orrin Vale has the shards. He thinks he is saving everyone. The Queen cannot march against him without starting a war."
			a = [talk("ruler", ald, "Speak with Queen Ysolde", """
				He taught me to read. Did I tell you that? He used to do all the voices.
				He is at %s, with hired swords. He sent me a letter. He wants to give the shards back to Nythrax. He thinks the dragon will be grateful.
				He also asks to see you. Alone. At Harrow's Rest, of all places.
				> I will storm the castle and end this. | vale_storm | Then it is a fight. If he yields. No. Do what you must. I will not make it harder with wishes.
				> I will meet him at Harrow's Rest. | vale_parley | You would talk to him? After all of it? Good. Someone should. I am afraid that I would only shout.""" % f.name),
				{"t": "keep", "place": f.id, "who": "Chancellor Orrin Vale", "txt": "Storm " + f.name + " and stop Chancellor Vale", "if": "vale_storm"},
				echo("Read the letters in Vale's room", """
				He fell beside his desk. His echo is very tidy.
				@Orrin Vale: If I am wrong, somebody must write down where I went wrong. Please check my sums.
				There are letters here, years of them. Every village he lost, by name. Harrow's Rest is on the last page. The ink has run.
				There is something else. An old drawing. The Crown was never made for one head. It has seven clasps. Seven people were meant to hold it, together.
				> Take the drawing. | vale_dead,seven_known | You fold it up small. He had found the answer, and he did not see it. He was alone too long.
				> Burn it all. Nobody should read this. | vale_dead,seven_burned | It burns well. The last thing to go is a child's reading book, with a name in it. Ysolde.""", {"if": "vale_storm"}),
				talk("vale", home, "Meet Orrin Vale at Harrow's Rest", """
				Thank you for coming. I have been reading the names on the graves. She has very neat handwriting, your innkeeper.
				I said it was a grass fire. I knew. I had to choose. Nine hundred soldiers, against a dragon. They would all have died. So I said grass fire.
				> Sixty-one people, Orrin. | vale_named | Sixty-one. I know. I know all of the numbers. That is what is wrong with me.
				> You might have been right. | vale_right | Do not be kind to me. I had a speech ready for you hating me.
				I found something. The Crown has seven clasps. It was made for seven people, not for one. I found it last night. After everything. I laughed until I was sick.
				I will not run. I am too tired. What do you want to do with me?
				> Come back and tell the Queen yourself. | vale_alive,seven_known,a_queen | She will look at me. That is worse than a rope. Yes. All right. Yes.
				> Go. Disappear. Leave the shards. | vale_free,seven_known | You are letting me go. I do not understand it. I will try to deserve it. I am not certain how that is done.
				> Stay here, and dig. Maera decides. | vale_maera,seven_known | @Maera Thornfield: He can start with the well. It is full of ash. He can start right now.""", {"if": "vale_parley"}),
				talk("ruler", ald, "Return to Queen Ysolde", """
				[vale_dead] So he is dead. Did he say anything? No. Do not tell me today. Tell me when I am old.
				[vale_alive] He is in the small room, under guard. I sat outside the door for an hour. Then I went in. We did not talk. I read to him.
				[vale_free] You let him go. I should be furious. I have been trying to be furious all morning.
				[vale_maera] He is digging graves at Harrow's Rest. Maera Thornfield sent me a letter. It says, he is slow, but he does not stop. I think she means it as praise.
				The shards are safe. But I made a mistake. I trusted one man with everything, because it was easier. I will not do that again.
				Varkhul is awake, in the great volcano. He burned your village. Only one blade ever hurt him, and it is broken. Go to Forgemaster Kaelra in Cinderhold.""")]
		10:
			n = "Up the Mountain"
			d = "Varkhul, the Ancient Flame, is awake in the great volcano. It was Varkhul who burned Harrow's Rest."
			a = [talk("ruler", c.call(4), "Speak with Forgemaster Kaelra in Cinderhold", """
				You have the blade. It is humming. It knows where it is going.
				Listen. When he flies, get behind the pillars. When he lands, do not stand in front. Bring frost, or bring patience.
				Are you going up there for them, or for you?
				> For them. For Harrow's Rest. | kael_them | Good. Then you may still know when to stop.
				> For me. I want him dead. | kael_me | Honest. I made a sword angry, once. It was very sharp, and it broke."""),
				Quests.boss_st("varkhul", "Slay Varkhul in the Maw"), echo("Hear the one who burned your home", """
				The mountain goes dim. His echo is not fire. It is a clear, cold, enormous sky.
				@Varkhul: I flew over your village three times. I was looking for the lake. There was a lake there, when I was young.
				@Varkhul: They were all so small, and they were all shouting. I had been asleep for so long. I only wanted it to be quiet.
				In the ash behind him something moves. It is a dragon, no bigger than a horse. It has never seen a person before. It looks at your face.
				> Hold out your hand. | a_wing,wing_kind | It smells your fingers. It sneezes, and the sneeze is on fire. Then it puts its whole warm head against your chest.
				> Turn away. Let it choose. | wing_free | You walk down the mountain and you do not look back. Behind you there are footsteps. They stop when you stop.
				> Put a rope on it. You will need it. | wing_rope | It does not fight the rope. It only looks at it, and then at you. You wish it had fought.""")]
		11:
			n = "The Last Council"
			d = "One seal is left. Every ruler of the realm is in Stormhall, in one room, with their knives on the table."
			a = [talk("ruler", c.call(9), "Go to the council in Stormhall", """
				You are late. Good. They have stopped shouting. Now they are only glaring. Sit by me.
				Nythrax is the eldest. The other six kings were his chain. We have been cutting his chain, link by link. Did you know that?
				> No. I did not know. | | Nor did I. We were all so very brave, and nobody asked what the thing was for.
				> [seven_known] Yes. And I know what the Crown is for. | told_seven | Then say it loud. That one there in gold is deaf on one side.
				@Queen Ysolde: The links were rotten. They would have broken without us. What matters is who stands on that mountain.
				@Lord Goldmantle: And who gives the orders. I have four thousand opinions on that, all of them armed.
				@Commander Varn: Somebody say a name. I have a wall to get back to.
				Well, Rememberer? They will not listen to each other. They might listen to you. Who leads?
				> Queen Ysolde. | lead_queen,a_queen | @Queen Ysolde: Then I will go up in front. Not behind. I have sent enough people to places I did not go.
				> Commander Varn. She knows what it costs. | lead_varn,a_wall | @Commander Varn: Me? I was hoping for a chair by a fire. Fine. Nobody dies for a speech. That is rule one.
				> Nobody leads. We go side by side. | lead_none,a_storm | Ha! Now you talk like Stormhall! No one in front. No one behind. No one to blame, either. I like it.
				[unity5] @Thane Durgrim: Look around this table. I have not seen all of us in one room since. No. I have never seen it.
				[unity5&seven_known] @Lady Sylmira: Seven clasps. Seven hands. I will take one. There. I have said it. Who else?
				[unity5&seven_known] One by one they put a hand on the table. Even the gold one. I have fought all these people. I am going to cry on my own axe.
				[!unity5] It is not friendship. But they are all still sitting down. In this room, that is a miracle.
				Go to our priest before you go up. He knows an old thing about those shards. And eat something.""")]
		22:
			return {}
		12:
			n = "Emperor of Ash"
			d = "Nythrax waits at the Ashen Crown, high in Frosthelm. Everyone who said they would come is on the way."
			gold = 1500
			xp = 3000
			a = [Quests.boss_st("nythrax", "Defeat Nythrax, Emperor of Ash"), echo("Decide the fate of the Ashen Crown", """
				The snow is very quiet.
				@Nythrax: So small. You carried all of my brothers up here, inside you. Was it heavy?
				> Yes. | | @Nythrax: Yes. I carried them too. I was their eldest. Nobody ever asks the eldest.
				> They helped me. | | @Nythrax: Did they. They never listened to me. Not once. Good. Good.
				@Nythrax: The one with the bell is in you too. I hear her. Again, she says. Again. There are still people in the mill.
				The Crown lies in the ash. It is only a circle of dark metal. It would fit.
				[seven_known&unity5] Behind you there are footsteps. All of them came up. All of them are holding out a hand.
				> Take the Crown. Hold the seven yourself, for as long as you last. | end_keeper | You put it on. It is heavy, and then it is not. You will not sleep again, and neither will they. Far below, the farms light their lamps, one by one. They do not know. That is all right.
				> Break the Crown. Let the memories go free. | end_free | It breaks like old bread. They leave you all at once, a rush of great wings. For one breath, everybody in the realm remembers how to fly.
				> Wear the Crown, and rule. | end_emperor | It fits. Of course it fits. The seven bow their heads inside you. In the valleys, every fire leans toward the mountain. You had such good reasons.
				> [seven_known&unity5] Open the seven clasps. Share it. | end_many | Seven hands close around it, and yours. It should be too heavy. It is not heavy at all. It is as heavy as a full table that everybody carries together."""),]
		23:
			n = "What Remains"
			d = "It is over. Go home, or to what is left of it, and tell her."
			gold = 2000
			xp = 3000
			a = [talk("survivor", home, "Return to Maera at Harrow's Rest", """
				You came back. I had counted you with the dead again. I really must stop doing that.
				[end_free] I felt it let go. All of us did. I was a bird over the sea, for as long as it takes to breathe in. Isolde would have laughed so much.
				[end_keeper] Are you sleeping? You do not look as if you sleep. I leave a lamp in the window now. I think somebody up there is keeping watch, and might like the company.
				[end_emperor] Your. Majesty. Is that the word? Do you remember what my grandmother called you? I do. I hope that you do.
				[end_many] They say eight of you carried it down together. They say the lord in gold tripped, and the chief of Stormhall laughed so hard that she nearly dropped a dragon.
				[promise] You said that you would come back. People say it. You did it.
				[vale_maera] He is still here, your Chancellor. He built the wall of the kitchen. It is a very straight wall. We do not talk. But I leave him soup.
				[isolde_bell] We hung the bell again. It is still cracked. I like it better so.
				[isolde_rope] The rope is on the wall, by the door. I touch it when I go out.
				We are putting a roof on the inn. It is a bad roof. Come and see it."""),
				talk("tamsin", ald, "Find Tamsin by the well", """
				There you are. I am not crying. It is the wind. There is no wind. Shut up.
				[a_tamsin] I learned a song. One. All the way through. You have to listen to it now. You asked me once if I was all right. That is the price.
				[!a_tamsin] They made me a captain. I have a hat. I look like a mushroom.
				[corin_saved] Corin gave back the spoons. He kept the clock. He says a man must have something to believe in.
				[corin_blamed&!corin_hired] I put a hat on Corin's grave. A very nice one. I thought you should know that somebody did."""),
				talk("ruler", ald, "Take the empty lantern to Queen Ysolde", """
				[!end_emperor] Set it there, by the window. It looks like any lamp.
				[end_emperor] You need not have knocked. It is your hall now. Keep the lantern. Some night you may want a light that is not your own.
				[crown] Goldenreach has sent its first tax. In very small coins. All of it. It took two days to count. He is enjoying himself.
				[free] Goldenreach sent me a bill, for its share of the war. I sent him one back. We have dinner on Thursday.
				[a_giants] The giants came down to the city gate. They wanted a song. We sang. It went on for some time.
				[notes&!fever_sold] There is no grey fever in Blackmarsh this year. None. I had to read the letter twice.
				[wall_home] Varn's sixty all got home. One of them sent a cheese.
				They will write songs about it, and get it wrong. I asked them to put in the giant who was only guarding something. And the tired machine, and the physician. I do not think they will.
				But you will remember. That was always the whole of it, was it not?""", {"take": {"qlantern": 1}})]
		_:
			return {}
	return {"id": "main%d" % i, "n": n, "d": d, "main": true, "st": 0, "cnt": 0, "stages": a, "gold": gold, "xp": xp, "i": i}
static func ending() -> String:
	for e: String in ["end_many", "end_keeper", "end_free", "end_emperor"]:
		if G.s.flags.has(e): return e
	return ""
const NARR := {"end_keeper": "The Keeper", "end_free": "The Open Sky", "end_emperor": "The Ashen Emperor", "end_many": "Eight Hands"}
static func book() -> Array:  # everything that is said in the campaign, with the voice that says it: [voice, words]
	var o: Array = []
	var seen := {}
	var put := func(v: Array, t: String) -> void:
		var k := Voice.key(v, t)
		if not seen.has(k):
			seen[k] = 1
			o.append([v, t])
	var qs: Array = []
	for i in 28:
		var q := Quests.main(i) if NEXT.has(i) or i == 23 else {}
		if not q.is_empty(): qs.append(q)
	for k: String in ["fangs", "iron", "flame", "oil", "star", "name", "cog", "st1", "st5", "st7", "st8"]: qs.append(Saga.sub(k))
	for x: Array in Plight.book(): put.call(x[0], x[1])
	for t: String in Learn.HELLO + Learn.BYE + [Learn.QUICK] + Learn.ORDER.map(func(k: String) -> String: return Learn.S[k][2]): put.call(Voice.CAST[Learn.WHO], t)
	for q: Dictionary in qs:
		for s: Dictionary in q.stages:
			if not s.has("say"): continue
			var me := Voice.tone(null)
			if s.t == "talk":
				var rg: int = G.world.places[int(s.place)].region
				if s.who == "ruler": me = Voice.CAST[Quests.RULER[rg]]
				elif s.who == "survivor": me = Voice.CAST["Maera Thornfield"]
				elif NAMED.has(s.who): me = Voice.CAST[NAMED[s.who]]
				else: me = Voice._tone("%s of %d" % [s.who, rg], Voice.fem_of(s.who, rg), false, rg == 6)
			for l: String in s.say:
				l = l.substr(l.find("]") + 1).strip_edges() if l.begins_with("[") else l
				var parts: Array = [l] if not l.begins_with(">") else Array(l.split("|", true, 2)[2].split("~")) if l.count("|") >= 2 else []
				for p: String in parts:
					var sp := speaker(p.strip_edges())
					if sp[1] != "": put.call(Voice.by_name(sp[0]) if sp[0] != "" else me, sp[1])
	return o
