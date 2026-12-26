------------------------------------------------------------------------------ cadeaututo, partie écran (voir run.sh)
-- Vrais TutorialV4Controller et UI/TutoReward sur la mise en place de tutoreward2212. L'attribut est celui de la partie serveur.
FLOWN = {}
SOURCES["client/Controllers/EventTopController.luau"] = [[return { FlyGift = function(icon) table.insert(FLOWN, { image = icon.Image, visible = icon.Visible }) end }]]
local function partie2(opts)
	opts = opts or {}
	local hint
	opts.tweak = function(reward)
		local stage = reward.Stage or reward:FindFirstChild("Stage")
		stage:Add(el("TextLabel", "RewardLabel", { Text = "Your reward" }))
		hint = stage:Add(el("TextLabel", "UnlockHint", { Text = "studio UnlockHint" }))
	end
	local t = game1(opts)
	t.hint = hint
	table.clear(FLOWN)
	return t
end
local function cadeau(t, reste, new) t.player.Attributes.TutoGift = `abc|{clock + reste}|{new}` end

-- Retour en jeu, donné à l'instant : l'écran de la fin, le bon texte, puis l'image part.
do
	local t = partie2()
	t.play(1)
	check(not t.shown(), "sans cadeau : pas d'écran")
	cadeau(t, 178, "New")
	t.play(1)
	check(t.shown() == ON, if ON then "retour en jeu : l'écran s'ouvre" else "coupé : rien au retour")
	if ON then
		eq(t.find("Title").Text, "TUTORIAL COMPLETE!", "titre")
		eq(t.hint.Text, "Unlocks in 3 minutes!", "UnlockHint")
		check(t.hint.Visible, "UnlockHint montré")
		eq(t.find("RewardLabel").Text, "Your reward", "RewardLabel pas touché")
		eq(t.find("Gain").Text ~= "studio Gain", true, "gain écrit")
		check(t.module.Holds(), "la case attend")
		t.play(6)
		check(t.shown(), "7 s : encore là")
		t.play(2)
		t.free("après 8 s")
		check(not t.module.Holds(), "la case peut venir")
		check(#FLOWN == 1 and FLOWN[1].image == "img-Item-hover", "l'image de l'objet part vers sa case, une fois")
		eq(t.hint.Text, "studio UnlockHint", "texte de Clément remis")
		t.play(30)
		eq(t.opens, 1, "une seule fois")
		t.humanoid.Health = 0 t.play(1) t.humanoid.Health = 100
		t.play(5)
		eq(t.opens, 1, "ni après une mort")
	end
end
-- Revenu avec un cadeau déjà vu, ou déjà déverrouillé : pas d'écran.
do
	local t = partie2()
	cadeau(t, 100, "")
	t.play(5)
	eq(t.opens, 0, "cadeau de la partie d'avant : pas d'écran")
	t = partie2()
	cadeau(t, -5, "New")
	t.play(5)
	eq(t.opens, 0, "déjà déverrouillé : pas d'écran")
end
-- Une fenêtre à l'écran d'abord, puis lui ; poursuivi, il se ferme.
if ON then
	local t = partie2()
	t.menu.Enabled = true
	cadeau(t, 178, "New")
	t.play(3)
	check(not t.shown() and t.module.Holds(), "une fenêtre ouverte : il attend")
	t.menu.Enabled = false
	t.play(1)
	check(t.shown(), "fenêtre fermée : il s'ouvre")
	t.s.chased = true
	t.play(1)
	t.free("poursuivi")
	eq(#FLOWN, 0, "poursuivi : rien ne vole")
	-- OK avant la fin.
	t = partie2()
	cadeau(t, 178, "New")
	t.play(4)
	t.ok()
	t.play(1)
	t.free("OK")
	eq(#FLOWN, 1, "OK : l'image part")
end
-- Fin du tuto en jeu : l'écran une seule fois, l'attribut reste ensuite.
do
	local t = partie2()
	cadeau(t, 180, if ON then "New" else "")
	t.gift().play(2)
	check(t.shown(), "fin du tuto : l'écran")
	eq(t.hint.Text, if ON then "Unlocks in 3 minutes!" else "studio UnlockHint", "UnlockHint à la fin du tuto")
	t.play(2) t.after(4)
	t.go(0, nil)
	t.play(40)
	eq(t.opens, 1, "jamais remontré une fois le tuto fini")
	t.free("après le tuto")
	eq(#FLOWN, if ON then 1 else 0, "l'image part, si allumé")
end
print(`{checks} vérification(s), {fails} échec(s)`)
