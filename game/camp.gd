class_name Camp
# The campaign: nineteen chapters. People answer to what you say, and remember it.
# Talk is written line by line:  "text" is said by whoever you speak with, "@Name: text" by somebody else in the scene.
# "> answer | marks | reply ~ more reply" is an answer to the line above it.  "[mark]" in front shows a line or an answer only if that mark is set, "[!mark]" only if not.
# Marks starting with a_ are friends made; [unity5] needs five of them.
const NEXT := {0: 1, 1: 20, 20: 2, 2: 24, 24: 3, 3: 4, 4: 5, 5: 6, 6: 25, 25: 7, 7: 8, 8: 26, 26: 9, 9: 21, 21: 10, 10: 11, 11: 22, 22: 12, 12: 23}
const ACT := {0: ["ACT ONE", "The Walking Mountain"], 4: ["ACT TWO", "Seven Embers"], 9: ["ACT THREE", "The Man With the Horn"], 11: ["ACT FOUR", "The Great Fire"], 23: ["EPILOGUE", "What Remains"]}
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
			n = "The Night the Hills Walked"
			d = "Something as tall as a mountain walked over the village where you were sleeping. It never looked down. Someone is alive, by the well."
			gold = 40
			xp = 110
			a = [talk("survivor", home, "Speak with the woman by the well", """
				You are alive. I counted the dead, and I counted you with them.
				> Who are you? | | Maera. Maera Thornfield. I kept the inn. That was the inn. That, there, under the footprint.
				> What happened here? | | A giant. But not like the ones in the hills. I looked up, and up, and there was no end of him. There were trees on his shoulders.
				> Are you hurt? | maera_kind | You ask me that? You have ash in your hair and no shoes on. No. I am not hurt. Thank you.
				He did not come to kill us. That is what I cannot get past. He took four steps, and we were in the way of two.
				The hearths fell over, and then everything burned. And he just kept going. Fast. He was running.
				My daughter Isolde was in the bell tower. She rang the bell, so that people could get out.
				The bell stopped. I cannot make my legs go and look. Would you go?
				> I will go. | maera_kind | It is the tall one, to the north. Go slowly. The beams are still hot.
				> Come with me. We go together. | maera_brave | No. If I see it, it is true. You go. I will stand here and be a coward for a little while.
				> We should leave. He may come back. | maera_cold | He may. I am still asking you."""),
				walk(Vector3(3, 0, -20), "Look for Isolde at the bell tower"),
				echo("Say goodbye to Isolde", """
				The tower has fallen. A young woman lies under the bell rope. She is still holding it.
				When you kneel down, something lifts from her, like breath on a cold morning. It goes into you.
				@Isolde: Ring it again. Again. There are still people in the mill.
				You remember it as if it was you. The rope. The heat. And over the roofs, high up, a face as big as a hill.
				He was looking back over his shoulder. He was afraid.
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
				She told me his name, too. Orrun. The Walking Mountain. He was a story to make children sit still.
				Look to the hills, there. That is not a hill. That is his back.
				Go to Aldermere and tell the Queen. And find out one thing for me. What is it that a thing that size runs away from?
				> I will come back when I know. | promise | Then I will try to have a roof on something.
				> What will you do? | | Bury them. Then sweep. I am an innkeeper. There is always sweeping.""")]
		1:
			n = "Footprints to Aldermere"
			d = "Bring word of the Walking Mountain to Queen Ysolde. A scout of the Royal Banner is waiting by the well in Aldermere."
			a = [talk("tamsin", ald, "Speak with the scout by the well in Aldermere", """
				Stop. Ash on your boots, no pack, and you walked in from the east. You are from Harrow's Rest.
				I am Tamsin Reed. I scout for the Banner. I saw him go by. The whole sky was knees. And nobody would let me ride.
				> Why not? | | Orders. The Chancellor said it was a storm. I have seen storms. They do not have a belt.
				> You could have gone anyway. | tam_hard | Yes. I could have. I have been saying that to the ceiling every night.
				> It is not your fault. | tam_kind | Say that again when I am older. I might believe it by then.
				The Queen is in the Great Hall. She is good. Tired, but good. The thin man next to her is Orrin Vale. He is clever. Watch him.
				> I will watch him. | tam_warn | Good. And if you need a friend with a fast horse, I am always by this well."""),
				talk("ruler", ald, "Speak with Queen Ysolde in the Great Hall", """
				Come closer. They tell me you walked here from Harrow's Rest. How many are left?
				> One. Her name is Maera. | queen_name | Maera Thornfield. I stayed at her inn when I was a girl. She gave me honey cake and told me to sit up straight.
				> Almost none. Your soldiers never came. | queen_blame | No. They did not. I will find out why. You may be angry in this hall. I would think less of you if you were not.
				Before there were people here, there were giants. They had one great fire, and they called it the Hearthstone. When it broke, seven of them each carried a piece of it away.
				Seven great giants. Seven embers. They slept for hundreds of years. This winter they are waking up, one by one, and every one of them wakes up mad.
				@Orrin Vale: Majesty, these are nursery stories. The traveller is tired. Perhaps a bed, and a coin.
				The traveller stood in the footprint, Orrin. What did you see?
				> He was running away. And I carry the memory of the dead. | a_queen,told_truth | A Rememberer. In my own hall. Then there is hope, and I had stopped looking for any.
				> He was running away from something. | told_some | Running. You are leaving something out. I can wait.
				> Ask your Chancellor. He seems to know a lot. | vale_annoyed | @Orrin Vale: I know a great many things. It is why I sleep so badly.
				We cannot stop the Walking Mountain. Not with every sword we have. But they say he will go where the Hearthstone is whole.
				Thromgar the Mountain Breaker has closed the northern road. He carries the first ember. Bring it to me.
				First see the smith here in the city. An ember will burn through your hand. You need a lantern to carry it."""),
				talk("vale", ald, "Speak with Chancellor Vale outside", """
				A word, before you go. I was rude in there. I did it on purpose. People talk more freely about a rude man.
				I have read about your kind. There were forty Rememberers once. Do you know what happened to them?
				> Tell me. | | They remembered too much. In the end they could not find themselves in the crowd.
				> I do not trust you. | vale_cold | Good. Keep that. It will serve you well with everyone else too.
				I only ask one thing. When he goes by again, count the houses. Then ask yourself how many times a kingdom can be stepped on.
				> Do you want them all dead? | | I want the farms to be there in ten years. I have done the sums. They are very large, and we are very small, and there is only one land.
				> I will write to you about what I find. | vale_ear,item:hp2*2 | Then you are wiser than my Queen. Here. Something useful. Call it a habit of mine.
				> I answer to the Queen. | vale_no | So do I. That is what makes it hard.
				[vale_ear] Drink it before you are brave, not after.""")]
		20:
			return {}
		2:
			n = "The Mountain Breaker"
			d = "Thromgar the Mountain Breaker carries the first ember, in the snow of Frosthelm."
			a = [Quests.boss_st("thromgar", "Defeat Thromgar the Mountain Breaker"), echo("Listen to Thromgar's echo", """
				The giant is still. His echo is slow and heavy, like snow sliding off a roof.
				@Thromgar: I was asleep. It was warm. I had a good dream about soup.
				@Thromgar: Then the horn. Somebody blows the horn, inside my head. Get up. Get up. Break. Walk. Break.
				@Thromgar: I did not want to. It is very loud, small one. Is it quiet where you are?
				Far off, on the ridge, other giants are standing in a row. They are not coming closer. They are waiting to see what you do.
				> Pile stones over him, as giants do. | a_giants,giant_grave | It takes until dark. When you look up, one of the giants has come down. She puts the last stone on for you. She hums something. It is a song.
				> Bow to them and take the ember. | giant_bow | They bow back. It is a stiff, sad thing. They walk away into the snow.
				> Take the ember, and his gold. He does not need it. | giant_rob,gold+300 | It is heavy gold, and old. On the ridge there is nobody any more."""),
				talk("ruler", ald, "Return to Queen Ysolde", """
				You have it. It is warm. It smells like bread. Put it back in the lantern, please.
				What was he, at the end?
				> He was asleep, and someone woke him with a horn. | thrum_truth | A horn. My soldiers did not speak of any horn. Write that down, Orrin. Write it down exactly.
				> He was a monster, and he is dead. | thrum_hard | Perhaps. But you did not look at me when you said it.
				[giant_rob] The giants have burned a tollhouse. They say someone robbed a grave. I do not suppose you know anything of that.
				[giant_grave] A strange thing. The giants have moved off the road by themselves. Merchants are weeping with joy.
				@Orrin Vale: Majesty. A private matter. Something is missing from the old vault under the palace. A case. It was locked, and now it is empty.
				Then we have a thief. Rememberer, I must ask one more thing of you today.""")]
		24:
			n = "A Thief in Aldermere"
			d = "Something very old was stolen from under the palace. Tamsin has caught a man. She is not sure he is the right man."
			a = [talk("tamsin", ald, "Ask Tamsin about the thief", """
				His name is Corin Ashby. He steals for a living and he is proud of it. But he says he did not do this one, and he seems hurt that we asked.
				The guards want to hang him by morning. It is very quick, for a thief. Someone is in a hurry.
				> Who is in a hurry? | tam_warn | The order has the Chancellor's seal. All orders do. That proves nothing. I hate that it proves nothing.
				> Let me talk to him. | | Please. He is over by the stalls, in irons. He keeps getting out of them and handing them back."""),
				talk("corin", ald, "Question Corin Ashby", """
				Ah. The one with the lantern. Good evening. I would shake your hand, but I am told I am a prisoner.
				> What was in the case? | | Nothing, when I got there. But the velvet kept the shape of it. Long, and curved, and as big as a cow. It was a horn, my friend.
				> Why should I believe a thief? | | Because a thief knows what a good lock looks like. That lock was opened with a key. There are two keys. The Queen has one.
				> Who has the other key? | corin_key | A tall man, thin, sleeps badly. I see you have met him.
				And the dust was old. That case has been empty since long before the night your village burned. Think about that one.
				So. In the morning they hang somebody. It can be me. It would be very tidy.
				> I will tell the Queen you are innocent. | corin_saved,a_corin | You would stand up in front of all of them, for me? Nobody has done that since my mother, and she was lying.
				> [speech10] Work for me, and this never happened. | corin_saved,corin_hired,a_corin | A job! An honest job! Well. Honest-ish. You will not see me. That is how you will know I am there.
				> You are still a thief. Take what comes. | corin_left | Fair. Cold, but fair. Tell them I want my hat with me."""),
				talk("ruler", ald, "Tell Queen Ysolde what you believe", """
				Well? Is it the thief?
				> No. The lock was opened with a key. Ask who has the other one. | accused_vale | I know who has the other one. He taught me to read. Say nothing of this. Not yet. Let me look at him for a few days.
				> No. I do not know who did it. | corin_doubt | Then nobody hangs. I would rather have an open door than a wrong rope.
				> Yes. He did it. | corin_blamed | Then it is done. You sound very sure. I wish it made me feel better.
				[corin_blamed&!corin_hired] @Orrin Vale: A sad business. But a closed one.
				[corin_blamed&corin_hired] @Orrin Vale: It seems the man has slipped his chains and gone. How careless of someone.
				The next ember is in Eldergrove, in the deep forest. They have stopped sending me letters. That is never good. Go to Lady Sylmira.""")]
		3:
			n = "Old Mother Bramble"
			d = "Eldergrove has stopped sending letters. Lady Sylmira of Sylthariel knows why, and does not want to say it."
			a = [talk("ruler", c.call(1), "Speak with Lady Sylmira in Sylthariel", """
				You came by the road. Then you were lucky, or she was not hungry.
				> Who is she? | | Old Mother Bramble. A giantess, all moss and thorns. She carries the second ember. For three hundred years she was the kindest thing in this forest.
				> Aldermere is worried about you. | | Aldermere is worried about its letters. But thank you for walking.
				This winter she began to take children. She picks them up, very gently, and hides them. She says that he is coming, and they must be quiet.
				She sang to me once. I was six, and lost, and it was getting dark. A great soft voice in the trees. I followed it all the way home.
				> Then I am sorry for what I must do. | syl_kind | Do it quickly. That is all I ask. Do not let her be afraid.
				> Is there another way? | syl_ask | I have looked for one since the first snow. If you find it, I will kneel to you in the mud."""),
				Saga.say("apothecary", c.call(1), "Ask the apothecary of Sylthariel how to hurt her", ["She hates fire. Everyone will tell you that. But she is too wet to burn.", "Moss holds water. Water carries lightning. If you have a spell for that, or a charm, or a very bad storm, use it.", "Take these. They are for you, not for her. She has thorns as long as your arm."], {}, {"hp2": 3, "mp1": 2}),
				Quests.boss_st("webs", "Defeat Old Mother Bramble"), echo("Decide about the garden", """
				She sits down slowly, like an old woman in a good chair. The thorns fold in. Her echo is soft.
				@Mother Bramble: Hush now. Hush, little ones. The cold one is coming. If you are quiet he will walk by.
				Behind her is a wall of branches, woven like a basket. There are shapes in it. Two of them are children from the village, warm and cross and alive.
				All around them, in the moss, small round stones are breathing. It is her garden. They would have been giants, one day.
				> Take the children home, and leave the garden in peace. | a_grove,brood_spared | The children wave to the stones. In the trees something very small begins to hum. It sounds like a lullaby.
				> Take the children home, and burn the garden. | brood_burned | It burns slowly. The children hide their faces in your coat. The humming in the trees stops, all at once.
				> Take the children home, and sell a few of the stones. | brood_sold,gold+400 | A collector pays well. You do not ask what they are for. One of the children is still looking at you."""),
				talk("ruler", c.call(1), "Return to Lady Sylmira", """
				They are home. Two of them. I had only hoped for bones to bury.
				[brood_spared] And the little ones in the moss are singing again. Did you do that? No. Do not tell me. Let me have it.
				[brood_spared] When you go to your last mountain, call for Eldergrove. We will come. All of us, and one or two who are still quite small.
				[brood_burned] You burned the garden. I understand. I would have done it too. I would have been wrong too.
				[brood_sold] A man in Goldenreach is selling warm stones from our forest. I will not ask you. I find I do not want to know.
				The cold one, she said to you? She was not afraid of Orrun. They were friends. Orrun is running from the same thing that she was hiding from.
				Here is the second ember. She kept it in the nest, so that the children would be warm.""")]
		4:
			n = "Crown or Coin"
			d = "The Free Cities will not send soldiers to Aldermere. Without them there is no army. With the wrong word there is a civil war."
			a = [talk("tamsin", c.call(8), "Meet Tamsin in Goldenreach", """
				You found it. Isn't it awful? Even the pigeons are fat.
				He went by here two nights ago. Orrun. He stepped over the whole city. He lifted his feet up. I saw it. He was trying not to touch it.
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
				> Stay home, then. See who buys your grain when everyone is flat. | free,gold_threat | Ha! That is the first honest thing anyone has said in this room. I will send half. Half, because I like you. Not more, because I like me.
				One thing more. For free, and I never say that. Someone in Aldermere has been buying old giant maps from me. Where each of them sleeps. He pays with the Queen's own gold.
				> Who? | goldmantle_hint | My buyers do not give names. But the letters are written in a very fine, very tired hand.""")]
		5:
			n = "Bells Under Water"
			d = "Ships go missing off the Shattered Coast. The crews come back. They walk back, along the bottom."
			a = [talk("ruler", c.call(5), "Speak with Harbourmaster Brannoc in Port Saltspire", """
				Three ships since the new moon. The crews came home. That is the trouble. They walked home.
				My brother was on the second one. He knocked on my door at midnight, dripping. He asked if supper was ready.
				> What did you do? | bran_ask | I gave him supper. What would you do? He sat there. Then the bell rang, and he got up and went back.
				> I am sorry. | bran_kind | Aye. So am I. He owed me money, too.
				It is Hollin, the Drowned Giant. In my grandfather's time he carried ships over the rocks on his back. He went under in a storm, holding one up. He never came out.
				Now he is awake, and he does not know that he is dead. He rings his bell, and he calls the crews to work. He hates lightning. If you have any, bring it."""),
				Quests.boss_st("drowned", "Defeat Hollin the Drowned Giant on the Drowned Stair"), echo("Decide about the bell", """
				The water goes quiet. The echo tastes of salt.
				@Hollin: Is the ship safe? I held it. I held it up as long as I could. Somebody blew a horn, and I thought it was the ship.
				The bell hangs behind him, green and huge. All along the stair the drowned are standing. They look at you, and they wait.
				> Tell him the ship is safe. Ring it once, and let them rest. | a_sea,bell_rest | One note, very low. They lie down where they stand, like children at the end of a long day. The water closes over them.
				> Break the bell. | bell_broken | It takes three blows. They fall all together, like cut strings. It is over. It is not gentle.
				> Leave it hanging. Someone may need an army. | bell_kept | They stay standing. They will stand there for a very long time. You can feel them, waiting, when you try to sleep."""),
				talk("ruler", c.call(5), "Return to Harbourmaster Brannoc", """
				It is quiet. I had forgotten what the sea sounds like when it is only the sea.
				[bell_rest] He came by, one last time. My brother. Just before the end. He said the soup was good. He never once said that when he was alive.
				[bell_rest] You have a harbour here, friend. Forty ships. When you need them, light a fire on any beach.
				[bell_broken] We found them on the sand in the morning. All of them. We are digging. It is something, to have a grave.
				[bell_kept] It is quiet, but they are still down there. Standing. You left them standing. Get off my dock.
				My boats saw the big one, by the way. Orrun. Out past the islands, up to his chest in the sea. He holds one hand up, closed, out of the water. He never opens it.""")]
		6:
			n = "Skarn the Red"
			d = "In Blackmarsh there is a giant who eats people. He was a healer once. He carries the fourth ember."
			a = [talk("ruler", c.call(2), "Speak with Reeve Odrick in Mirefen", """
				You are here for Skarn. You need not whisper. Everybody whispers.
				My great grandmother had the grey fever. Everybody in her ward was dying. He knelt down outside, and put one big finger through the window, and he took the sickness out of them and into himself.
				> Then he is a good giant. | odrick_good | He was. Then he was hungry. Then he was both. That is the hard part to explain to children.
				> And now he eats people. | odrick_hard | Yes. And folk still leave flowers. I will not tell you they are wrong. I will not tell you that you are wrong.
				The fever is back, you know. In the villages, up the road. He would have known what to do. The old him."""),
				Quests.boss_st("azareth", "Defeat Skarn the Red"), echo("Decide what becomes of Skarn's book", """
				His echo comes in quietly and sits down so that it will not frighten you. A long room. Forty beds. One candle.
				@Skarn: I only took the sickness. A little each time. It has to go somewhere, small one. It made me so hungry.
				His book is under your hand. Each page is as big as a door. It could cure the grey fever for good. It could also make another one like him.
				> Keep the book. Give it to the healers. | notes | You roll up the pages like sails. Somewhere, in a memory that is now yours, a tired giant puts down his pen.
				> Burn it. Let it end with him. | burned | The pages catch at once. For a moment the smoke smells like a clean bed. Then it is only smoke."""),
				talk("ruler", c.call(2), "Tell Reeve Odrick it is over", """
				So. He can sleep. I will write it down. Healer. Died twice. The second time was kinder.
				[notes] You kept his book. It is sticking out of your pack. There is a village called Grey End in the reeds. If you mean to use it, begin there.
				[burned] No book? Ah. Well. Perhaps it is right. There is a village called Grey End in the reeds. They have the fever. They will ask you if there was anything.
				Tamsin of the Banner is there already. She is digging.""")]
		25:
			n = "The Grey Fever"
			d = "A village is sick. Tamsin is there with a shovel. What you did with the book matters now."
			a = [talk("tamsin", Quests.near(["town"], Quests.city(2).pos).id, "Find Tamsin among the sick", """
				Do not come too close. No, I am well. I just smell like this now.
				There are thirty in the barn. They go grey, then they go quiet. I have been singing to them. I am a terrible singer. Nobody has complained.
				[notes] You have the giant's book? Truly? Give it here. No, wait. Read it to me first. All of it. The bad parts too.
				[notes] It works. It says so. But the cure is blood. Somebody has to give it, and it takes something out of you, for good.
				[notes] > Take mine. | a_marsh,fever_mine | Sit down. Hold my hand. Look at me, not at the arm. There. There. You are an idiot. Thank you.
				[notes] > Ask the village. Let them choose. | a_marsh,fever_share | A whole line of them, out the door. The baker. The boy with the goat. Nobody even argued. A little from each. I have to go outside for a moment.
				[notes] > Sell the cure in Goldenreach. They will pay, and then make more. | fever_sold,gold+600 | And these? These thirty? No. I know. More people, in the end. I know. Go away, please, before I say something.
				[burned] Was there anything? In his cave? A book? A bottle?
				[burned] > There was a book. I burned it. | fever_told | You. All right. All right. You had a reason. Tell me the reason. No. Do not. Hand me that shovel.
				[burned] > No. There was nothing. | fever_lied | All right. Then it is only us. Come on. They like it when somebody holds the cup.
				[burned] > Stay and help her nurse them. | a_marsh,fever_nurse | It takes nine days. Nineteen live. She keeps count out loud, every morning, like a prayer. Nineteen.
				[fever_mine] You look grey yourself. It will pass. Most of it. You did that as if it was nothing. It was not nothing.
				I saw him again last night. Orrun. He stopped, out in the reeds, and he looked at his closed hand. He was talking to it. Very softly, for a mountain.
				Then something howled, far away in the north, and he ran. I have never been so sorry for anything so big.
				Go on. The dwarves want you. Something under their mountain has started to talk.""")]
		7:
			n = "It Is Still Holding"
			d = "Long ago a giant asked the dwarves to lock him inside an iron skin, so that he could never hurt anybody. The lock is breaking."
			a = [talk("ruler", c.call(6), "Go down to Deepholm and speak with Hallmaster Durgrim", """
				Sit. Drink. You want to break the Iron Giant. Now say that again, slowly, to the man whose grandfather's grandfather built his armour.
				> I do not want to break him. I want to understand him. | dur_kind | Hm. Then drink the good one. That one is for guests I mean to keep.
				> He is a danger. | dur_hard | Aye. So is a river. So is my wife. Mind your mouth in my hall.
				He felt the madness coming, nine hundred years ago, before any of the others. He walked to our gate and he knelt. He said, lock me in, small smiths. Lock me in, and throw away the key.
				I hear him at night, through the rock. One word. Holding. Holding. Holding.
				Now the horn has cracked the armour, and he has walked out into the light. He is looking for somebody to repair him. There is nobody left who knows how.
				Be kind to him. If you can manage that with a weapon in your hand."""),
				Quests.boss_st("colossus", "Stop the Iron Giant"), echo("Decide about the Iron Giant", """
				The great hands open. It is the first time in nine hundred years.
				@Iron Giant: Holding. Holding. Is it. Is it done? Does somebody else have it now?
				His chest is open. Behind the iron ribs there is a cog, still turning, very slowly. He is waiting for an answer.
				> I do. You can stop now. | a_stone,col_rest | The cog turns once more. It sounds like a sigh. Then it rests, and the whole mountain seems to sit down.
				> We need you once more. Sleep until I call. | a_stone,col_wake | The light in him goes low, but not out. Somewhere deep in the iron he is counting. He will know when.
				> Take the cog. It is worth a fortune. | col_sold,gold+700 | It comes out easily. The great head turns to look at the place where it was."""),
				talk("ruler", c.call(6), "Return to Hallmaster Durgrim", """
				I know. I was at the wall with my ear on the stone. It is quiet. Nine hundred years, and it is quiet.
				[col_rest] Somebody told him to stop. Gently. We heard that too. The old women are weeping, and they are smiling. I have never seen the like.
				[col_wake] He is still counting, down there. You asked him for one more. Then we will stand next to him when he wakes. All of Deepholm.
				[col_sold] The cog. You sold the cog. Drink up. Then leave by the small door. That one is for people I do not mean to see again.
				That is five embers. The last ones who marched to the Withered Lands did not send word. Commander Varn holds the wall there. Hurry.""")]
		8:
			n = "The Bone King"
			d = "In the Withered Lands the dead march behind a giant's bones. Commander Varn has held the wall for forty-one days."
			a = [talk("ruler", c.call(7), "Report to Commander Varn at Watch's End", """
				Forty-one days without relief. If you are the relief, I am going to laugh, and then I am going to cry, and you will not mention it.
				> I am the relief. | varn_joke | One of you. Good. We were worried it would be crowded.
				> The Queen never sent help? | | She did. I have her letters. The soldiers never came. Somebody turned them around on the road.
				He was king of the giants once. Our people killed him, and took the fire out of his house. It is not in our songs. It should be.
				Now the horn has called him up, and he has no idea who his enemies are. So it is everybody. Every one I lose gets up again, and kneels to him.
				I called the names this morning. Some of them answered from the other side of the wall.
				> I will end him. | varn_trust | End him, and let mine lie down. That is the whole order. I have no more clever ones left."""),
				Quests.boss_st("hollowking", "Defeat the Bone King"), echo("Answer the Bone King", """
				The crown rolls down the steps. The hall is full of kneeling soldiers. None of them looks up.
				@Bone King: Small one. You came in with a lantern. The last small one who came here had a lantern too. She was a queen. She said she was cold.
				@Bone King: I let her sit by our fire. In the morning she was gone, and the heart of the fire was gone. My children turned to stone in their beds.
				His echo is cold, and it fits you far too well. For a moment every kneeling soldier turns toward you.
				> You are dismissed. All of you. Go home. | a_wall,dead_free | Helmets hit the floor, one after another, like rain. Nobody is standing. Nobody is kneeling.
				> Stand. Follow me to one last battle. | dead_kept | They stand up. All together. It is easy. It should not be this easy. They will be there when you call.
				> Sit on the throne. Only for a moment. | throne_sat | It is a good seat, and far too big. You see the whole realm from here. When you get up, it is dark outside. You thought it was a moment.""")]
		26:
			n = "The Man With the Horn"
			d = "The Bone King is gone. Commander Varn's soldiers want to go home. And Tamsin has found out who has the horn."
			a = [talk("ruler", c.call(7), "Speak with Commander Varn", """
				[dead_free] They lay down. All of mine. I walked along the row and said good night to each of them. It took all night. Thank you.
				[dead_kept] They are still standing out there. They are not his any more. They are yours. I do not know if I should salute you or bar the gate.
				[throne_sat] You were in there a day and a night. You said it was a moment. Look at me. Look at me. All right. You are still in there.
				Now the living. I have sixty left. They want to go home. If they go, this wall is empty when the next thing comes. If they stay, I think they break.
				> Send them home. They have done enough. | a_wall,wall_home | You hear that? That is sixty people being quiet, because they are afraid you will change your mind. Go. Go! Ha. Look at them run.
				> Ask them to stay. Tell them why. | wall_stay | You told them the truth. All of it. Fifty-one stayed. I would not have. I am very proud and very angry.
				> Order them to stay. | wall_order | They stayed. Nobody sang tonight. They always sing."""),
				talk("tamsin", c.call(7), "Hear what Tamsin has found", """
				I rode three horses to get here. Do not hug me, I will fall over.
				I found the officer who turned the soldiers around. He had a letter. It is the Chancellor's seal, and it is the Chancellor's own hand.
				It is Vale. He has the horn. He took it from the vault a year ago. He has been waking them up, one by one, and driving them. He was driving Orrun, that night. Over Harrow's Rest.
				[vale_ear] You wrote to him, didn't you? He knew where you were going, every time. I am not angry. I liked him too. That is why I am so angry.
				[accused_vale] You said so weeks ago. The Queen would not hear it. She does now.
				And I know what is in the hand. I got close, last night. He was asleep on his knees. There is a child in it. A giant child. She is as big as a barn, and she was sucking her thumb.
				She is the last one. He is not marching on us. He is carrying her away.
				> Then we go to the Queen. Together. | a_tamsin,tam_with | Together. Yes. You had better ride in front. I may fall asleep.
				> Rest here. I will go. | tam_rest | That was not a request, was it. Fine. One hour. Two. Wake me if the world ends.""")]
		9:
			var f := Quests.near(["castle"], Quests.city(3).pos, 1)
			n = "The Chancellor's Sums"
			d = "Orrin Vale has the giants' horn. He thinks he is saving everyone. The Queen cannot march against him without starting a war."
			a = [talk("ruler", ald, "Speak with Queen Ysolde", """
				He taught me to read. Did I tell you that? He used to do all the voices. He was a very good giant.
				He is at %s, with hired swords and the horn. He wants to drive every giant in the land into the sea. The child too. Then he says there will be peace.
				I went down to the vault. Under the vault. There is a stone there, warm, as big as this room. It is why it never snows on Aldermere. We stole it. My own family. It is the heart of their fire.
				He also asks to see you. Alone. At Harrow's Rest, of all places.
				> I will storm the castle and end this. | vale_storm | Then it is a fight. If he yields. No. Do what you must. I will not make it harder with wishes.
				> I will meet him at Harrow's Rest. | vale_parley | You would talk to him? After all of it? Good. Someone should. I am afraid that I would only shout.""" % f.name),
				{"t": "keep", "place": f.id, "who": "Chancellor Orrin Vale", "txt": "Storm " + f.name + " and stop Chancellor Vale", "if": "vale_storm"},
				echo("Read the letters in Vale's room", """
				He fell beside his desk. His echo is very tidy.
				The horn hangs on the wall. It is cracked, from end to end. He must have blown it once more, at the last, as hard as he could.
				There are letters here, years of them. Every village that was stepped on, by name. Harrow's Rest is on the last page. The ink has run.
				There is something else. An old drawing. The great fire was never one fire. It has eight hearths around it. Seven for the giants. And one, very small, for guests.
				> Take the drawing. | vale_dead,seven_known | You fold it up small. He had found the answer, and he did not see it. He was alone too long.
				> Burn it all. Nobody should read this. | vale_dead,seven_burned | It burns well. The last thing to go is a child's reading book, with a name in it. Ysolde.""", {"if": "vale_storm"}),
				talk("vale", home, "Meet Orrin Vale at Harrow's Rest", """
				Thank you for coming. I have been reading the names on the graves. She has very neat handwriting, your innkeeper.
				I meant to turn him north of the village. I had done the sums. I blew the horn, and he ran the other way. He was not running from me. I did not understand it.
				> Sixty-one people, Orrin. | vale_named | Sixty-one. I know. I know all of the numbers. That is what is wrong with me.
				> You might have been right. | vale_right | Do not be kind to me. I had a speech ready for you hating me.
				I understand it now. The horn wakes them all up. All. There was one under the ice whom they had buried there themselves. Morrun. Orrun's own brother. He froze first, and he hates every fire there is.
				I woke him. That is what Orrun is running from. Not me. I was never even in the sum.
				I found something in the vault. The great fire has eight hearths. Seven for them, and a small one, for us. We were invited. I laughed until I was sick.
				The horn is broken. Here. I will not run. I am too tired. What do you want to do with me?
				> Come back and tell the Queen yourself. | vale_alive,seven_known,a_queen | She will look at me. That is worse than a rope. Yes. All right. Yes.
				> Go. Disappear. Leave the horn. | vale_free,seven_known | You are letting me go. I do not understand it. I will try to deserve it. I am not certain how that is done.
				> Stay here, and dig. Maera decides. | vale_maera,seven_known | @Maera Thornfield: He can start with the well. It is full of ash. He can start right now.""", {"if": "vale_parley"}),
				talk("ruler", ald, "Return to Queen Ysolde", """
				[vale_dead] So he is dead. Did he say anything? No. Do not tell me today. Tell me when I am old.
				[vale_alive] He is in the small room, under guard. I sat outside the door for an hour. Then I went in. We did not talk. I read to him.
				[vale_free] You let him go. I should be furious. I have been trying to be furious all morning.
				[vale_maera] He is digging graves at Harrow's Rest. Maera Thornfield sent me a letter. It says, he is slow, but he does not stop. I think she means it as praise.
				There are letters in his desk about a brother. Morrun, the Cold One. He was asleep under the ice at the top of Frosthelm, and the horn woke him. Where he walks, every fire goes out.
				Orrun cannot run for ever. So we will light the great fire again, and he can bring her home. We need the last ember. Cinder has it, in the volcano.
				Only one blade ever cut a great giant to the bone, and it is broken. Go to Forgemaster Kaelra in Cinderhold.""")]
		10:
			n = "Cinder"
			d = "Cinder, the fire giant, is awake in the great volcano. She has the last ember, and she will not give it to anybody."
			a = [talk("ruler", c.call(4), "Speak with Forgemaster Kaelra in Cinderhold", """
				You have the blade. It is humming. It knows where it is going.
				Listen. Get behind the pillars when the fire comes. When it stops, do not stand in front. Bring frost, or bring patience.
				She is the youngest of the seven. When the others began to freeze, she climbed into the volcano, so that her ember would never go out. She has been alone in there ever since, keeping it lit.
				Are you going up there for them, or for you?
				> For them. For all of them. | kael_them | Good. Then you may still know when to stop.
				> For me. I want somebody to pay. | kael_me | Honest. I made a sword angry, once. It was very sharp, and it broke."""),
				Quests.boss_st("varkhul", "Defeat Cinder in the Maw"), echo("Hear the one who kept the fire", """
				The mountain goes dim. The echo is not angry. It is a small warm room, and somebody waiting at the window.
				@Cinder: Is it time? Did they send you? I kept it lit. I kept it lit the whole time. Tell them I kept it lit.
				The last ember goes into the lantern. All seven of them are humming now, the same slow song.
				In the ash behind her something moves. It is an elk, as tall as a house, with embers in its fur. It has never seen a person before. It looks at your face.
				> Hold out your hand. | a_wing,wing_kind | It smells your fingers. It sneezes, and the sneeze is on fire. Then it puts its whole warm head against your chest.
				> Turn away. Let it choose. | wing_free | You walk down the mountain and you do not look back. Behind you there are footsteps. They stop when you stop.
				> Put a rope on it. You will need it. | wing_rope | It does not fight the rope. It only looks at it, and then at you. You wish it had fought.""")]
		11:
			n = "The Last Council"
			d = "Morrun is coming down from the ice. Every ruler of the realm is in Stormhall, in one room, with their knives on the table."
			a = [talk("ruler", c.call(9), "Go to the council in Stormhall", """
				You are late. Good. They have stopped shouting. Now they are only glaring. Sit by me.
				Look out of the window. No, further. That is Orrun, on the edge of the sea. There is no more land for him to run to. And that cloud behind him, that is not a cloud.
				> Morrun. | | Aye. The Cold One. Every fire in the north is out. My people are sleeping in one bed, all of them, with the dogs.
				> [seven_known] We can light the great fire again. There are eight hearths. One of them is ours. | told_seven | Then say it loud. That one there in gold is deaf on one side.
				Well, Rememberer? They will not listen to each other. They might listen to you. Who leads?
				> Queen Ysolde. | lead_queen,a_queen | @Queen Ysolde: Then I will go up in front. Not behind. And I will bring the stone. My family carried it down that mountain. I will carry it back up.
				> Commander Varn. She knows what it costs. | lead_varn,a_wall | @Commander Varn: Me? I was hoping for a chair by a fire. Fine. Nobody dies for a speech. That is rule one.
				> Nobody leads. We go side by side. | lead_none,a_storm | Ha! Now you talk like Stormhall! No one in front. No one behind. No one to blame, either. I like it.
				[unity5] @Hallmaster Durgrim: Look around this table. I have not seen all of us in one room since. No. I have never seen it.
				[unity5&seven_known] @Lady Sylmira: Eight hearths. Somebody must sit at the small one, every night, and be a good neighbour. I will take a turn. There. I have said it. Who else?
				[unity5&seven_known] One by one they put a hand on the table. Even the gold one. I have fought all these people. I am going to cry on my own axe.
				[!unity5] It is not friendship. But they are all still sitting down. In this room, that is a miracle.
				Go to our priest before you go up. He knows an old thing about those embers. And eat something.""")]
		22:
			return {}
		12:
			n = "The Cold Brother"
			d = "Morrun waits at the top of Frosthelm, where the great fire used to burn. Everyone who said they would come is on the way."
			gold = 1500
			xp = 3000
			a = [Quests.boss_st("nythrax", "Defeat Morrun, the Cold Brother"), echo("Light the great fire", """
				The snow is very quiet. The ground shakes, once, and then again. Slowly. Somebody has stopped running.
				Orrun comes up over the edge of the mountain. He kneels, and the whole sky kneels with him. He looks at his brother for a long time.
				@Orrun: He was always cold. Even when we were small. I gave him my blanket. It was not enough.
				@Morrun: Orrun. Is that you? I ran after you. I only wanted to get warm.
				Orrun opens his hand. The child sits up in it and rubs her eyes. She looks at you. You are the smallest thing she has ever seen.
				@Orrun: Small one. You carry my people in a lamp. I have carried her a long way. I am tired. What will you do?
				@Isolde: Ring it again. Again. There are still people in the mill.
				The seven embers are in the lantern. The heart of the fire lies in the snow. The cracked horn lies next to it.
				[seven_known&unity5] Behind you there are footsteps. All of them came up. All of them are carrying wood.
				> Give the fire back to the giants. All of it. | end_free | It lights with a sound like a deep breath. Orrun kneels down beside it, so that no wind can reach it, and he closes his eyes. By morning there is snow on him, and new small trees. In Aldermere it snows for the first time in four hundred years.
				> Stay up here, and keep the fire yourself. | end_keeper | Somebody must keep it, somebody that both sides trust. You put on the first log. You will not sleep much any more. Far below the farms light their lamps, one by one. Up here a child as big as a barn is learning to say your name.
				> Pick up the horn. | end_emperor | The crack closes under your hand. Orrun looks at you, and you see that he knew. You blow it, softly. The Walking Mountain gets up. From now on he walks where you say. You had such good reasons.
				> [seven_known&unity5] Light all eight hearths. Theirs, and ours. | end_many | Eight fires, in a ring. The seven are as big as houses. The eighth is small. They sit down around it, a queen, a thief of a lord, a dwarf who is crying, and somebody passes the bread. Orrun has to use two fingers.""")]
		23:
			n = "What Remains"
			d = "It is over. Go home, or to what is left of it, and tell her what he was running from."
			gold = 2000
			xp = 3000
			a = [talk("survivor", home, "Return to Maera at Harrow's Rest", """
				You came back. I had counted you with the dead again. I really must stop doing that.
				So. What was it? What does a thing that size run away from?
				> His brother. He was carrying a child. | maera_told | A child. In his hand. The whole time. Well. Then I know what his face was. I had the same one.
				> The cold. | maera_told | The cold. Aye. That will do it. Come here, then. There is a fire.
				[end_free] There is a new mountain in the north. People go and look at it. I went too. I told him that I was not angry any more. I think it was nearly true.
				[end_keeper] Are you sleeping? You do not look as if you sleep. I leave a lamp in the window now. I think somebody up there is keeping watch, and might like the company.
				[end_emperor] He walked past again last night. He went around us, this time. You told him to, I suppose. He did not look back. They do not look at anything now. Isolde would have hated it.
				[end_many] She was here. The little one. She sat down on the hill and she broke it. She wanted to hear the bell. I have started calling her Wren. It suits her. She is enormous.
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
				[end_emperor] You need not have knocked. It is your hall now. Keep the lantern. Some night you may want a light that does not do as it is told.
				[crown] Goldenreach has sent its first tax. In very small coins. All of it. It took two days to count. He is enjoying himself.
				[free] Goldenreach sent me a bill, for its share of the war. I sent him one back. We have dinner on Thursday.
				[a_giants] The giants came down to the city gate. They wanted a song. We sang. It went on for some time.
				[notes&!fever_sold] There is no grey fever in Blackmarsh this year. None. I had to read the letter twice.
				[wall_home] Varn's sixty all got home. One of them sent a cheese.
				They will write songs about it, and get it wrong. I asked them to put in the one who was only asleep. And the one who held up the ship. And the one who asked to be locked in. I do not think they will.
				But you will remember. That was always the whole of it, was it not?""", {"take": {"qlantern": 1}})]
		_:
			return {}
	return {"id": "main%d" % i, "n": n, "d": d, "main": true, "st": 0, "cnt": 0, "stages": a, "gold": gold, "xp": xp, "i": i}
static func marks() -> Array:  # every mark this story can leave
	var o := {}
	for i in 28:
		var q := chapter(i)
		for s: Dictionary in q.get("stages", []):
			for l: String in s.get("say", []):
				if l.contains("> ") and l.count("|") >= 2:
					for f: String in l.get_slice("|", 1).split(","): o[f.strip_edges()] = 1
	return o.keys()
static func ending() -> String:
	for e: String in ["end_many", "end_keeper", "end_free", "end_emperor"]:
		if G.s.flags.has(e): return e
	return ""
const NARR := {"end_keeper": "The Fire Keeper", "end_free": "The Fire Goes Home", "end_emperor": "The One With the Horn", "end_many": "Eight Hearths"}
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
