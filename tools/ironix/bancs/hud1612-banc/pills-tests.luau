---------------------------------------------------------------- aides
local function gui(world)
	return world.playerGui:FindFirstChild("UI_EventPills")
end
local function pill(world, key)
	local g = gui(world)
	return if g then g:FindFirstChild("Pills"):FindFirstChild("Pill_" .. key) else nil
end
local function pillKeys(world)
	return table.concat(world.Pills.GetState().Pills, ",")
end
local function bubbleText(p, name)
	return p:FindFirstChild("Bubble"):FindFirstChild(name).Text
end
local function ribbonCount(world)
	local g = gui(world)
	local n = 0
	if g then
		for _, c in g:FindFirstChild("Ribbon").kids do
			if c:IsA("TextLabel") then
				n += 1
			end
		end
	end
	return n
end
local CASH = "rbxassetid://70607106051026"
local STUDIO_IMAGE = "rbxassetid://9100000077"

---------------------------------------------------------------- allumé (DEV) : quatre bonus
do
	CLOCK.t = 1000000
	BONUSES = {
		{ Key = "Friend", Amount = "+0%", Image = STUDIO_IMAGE },
		{ Key = "Cash", Amount = "x2", Seconds = 125 },
		{ Key = "Training", Amount = "x4" },
	}
	local w = newWorld({ fixesdev = true, isDev = true })
	w.Pills.Start()
	check("allumé : BonusOn() vrai en DEV", w.Pills.BonusOn() == true)
	check("allumé : trois pastilles dans l'ordre de HudMenuController", pillKeys(w) == "Bonus_Friend,Bonus_Cash,Bonus_Training", pillKeys(w))
	local f, c, t = pill(w, "Bonus_Friend"), pill(w, "Bonus_Cash"), pill(w, "Bonus_Training")
	check("allumé : aucun ruban de 10 s pour un bonus", ribbonCount(w) == 0, ribbonCount(w))
	check("Friend : « +0% », bulle « FRIEND BONUS », image de la pastille de Clément, pas de chrono",
		f and f:FindFirstChild("FactorLabel").Text == "+0%" and bubbleText(f, "BubbleName") == "FRIEND BONUS" and f:FindFirstChild("Icon").Image == STUDIO_IMAGE and f:FindFirstChild("Bubble"):FindFirstChild("BubbleTimer").Visible == false and bubbleText(f, "BubbleTimer") == "",
		f and bubbleText(f, "BubbleName"))
	check("Friend : texte de la bulle lisible entier (ligne d'effet écrite)", f and bubbleText(f, "BubbleLine") == "EXTRA CASH WITH FRIENDS IN YOUR SERVER", f and bubbleText(f, "BubbleLine"))
	check("Cash : « ×2 » (x remplacé par ×), « ×2 CASH », billet de LiveEvents, chrono « 2:05 LEFT »",
		c and c:FindFirstChild("FactorLabel").Text == "×2" and bubbleText(c, "BubbleName") == "×2 CASH" and c:FindFirstChild("Icon").Image == CASH and bubbleText(c, "BubbleTimer") == "2:05 LEFT" and c:FindFirstChild("Bubble"):FindFirstChild("BubbleTimer").Visible == true,
		c and bubbleText(c, "BubbleTimer"))
	check("Training : « ×4 SPEED » sans image (signe ⚡ de repli), sans chrono", t and t:FindFirstChild("FactorLabel").Text == "×4" and bubbleText(t, "BubbleName") == "×4 SPEED" and t:FindFirstChild("Glyph").Text == "⚡" and bubbleText(t, "BubbleTimer") == "", t and bubbleText(t, "BubbleName"))
	advance(30)
	BONUSES[2].Seconds = 95 -- HudMenuController recalcule le temps restant à chaque appel
	advance(1)
	check("Cash : 30 s plus tard le chrono suit (« 1:35 LEFT » au pas de 1 s près)", (function()
		local x = bubbleText(pill(w, "Bonus_Cash"), "BubbleTimer")
		return x == "1:35 LEFT" or x == "1:34 LEFT"
	end)(), bubbleText(pill(w, "Bonus_Cash"), "BubbleTimer"))
	-- le bonus change : ×2 → ×4 sur le Training, pastille refaite sans ruban
	BONUSES = { { Key = "Training", Amount = "x8" } }
	w.me:SetAttribute("PassDoubleSpeed", true)
	check("achat d'un palier : la pastille Training passe à ×8, les autres disparaissent, toujours sans ruban",
		pillKeys(w) == "Bonus_Training" and pill(w, "Bonus_Training"):FindFirstChild("FactorLabel").Text == "×8" and ribbonCount(w) == 0, pillKeys(w))
	BONUSES = {}
	w.me:SetAttribute("PassDoubleSpeed", false)
	check("plus aucun bonus : l'écran part", gui(w) == nil)
end

---------------------------------------------------------------- image arrivée après la pastille (Cantin 23/12 : « il manque l'icône pour les amis »)
-- Régression attrapée : bonus des amis montré avant que UI_HUD soit là, resté sans icône toute la partie.
do
	CLOCK.t = 1000000
	BONUSES = { { Key = "Friend", Amount = "+0%" } }
	local w = newWorld({ fixesdev = true, isDev = true })
	w.Pills.Start()
	local early = pill(w, "Bonus_Friend")
	check("écran pas prêt : la pastille des amis est là, sans image", early ~= nil and early:FindFirstChild("Icon") == nil)
	BONUSES = { { Key = "Friend", Amount = "+0%", Image = STUDIO_IMAGE } }
	advance(2)
	local late = pill(w, "Bonus_Friend")
	check("écran prêt : l'icône des amis arrive", late ~= nil and late:FindFirstChild("Icon") ~= nil and late:FindFirstChild("Icon").Image == STUDIO_IMAGE)
	check("une seule pastille des amis, sans ruban", pillKeys(w) == "Bonus_Friend" and ribbonCount(w) == 0, pillKeys(w))
	advance(3)
	check("image là : la pastille n'est plus refaite", pill(w, "Bonus_Friend") == late)
end

---------------------------------------------------------------- un événement et un bonus côte à côte (ruban seulement pour l'événement)
do
	CLOCK.t = 1000000
	BONUSES = { { Key = "Cash", Amount = "x2" } }
	local w = newWorld({ fixesdev = true, isDev = true, v4dev = true })
	w.Pills.Start()
	w.ws:SetAttribute("LiveEvent", "LuckRush")
	w.ws:SetAttribute("LiveEventEndsAt", CLOCK.t + 600)
	check("événement + bonus : les deux pastilles, un seul ruban (celui de l'événement)", ribbonCount(w) == 1 and pillKeys(w) == "Live_LuckRush,Bonus_Cash", pillKeys(w) .. " / " .. ribbonCount(w))
end

---------------------------------------------------------------- coupé (PROD, ou DEV sans l'interrupteur) : comme avant
for _, case in {
	{ label = "PROD éteint", opts = { fixes = false, fixesdev = false, isDev = false } },
	{ label = "DEV sans interrupteur Dev", opts = { fixes = false, fixesdev = false, isDev = true } },
	{ label = "PROD (Dev allumé, IsDev faux)", opts = { fixesdev = true, isDev = false } },
} do
	CLOCK.t = 1000000
	BONUSES = { { Key = "Friend", Amount = "+0%" }, { Key = "Cash", Amount = "x2" } }
	local w = newWorld(case.opts)
	w.Pills.Start()
	check(case.label .. " : BonusOn() faux, aucun écran, aucune pastille", w.Pills.BonusOn() == false and gui(w) == nil and pillKeys(w) == "", pillKeys(w))
end

print(`banc hud1612 (pastilles) : {checks} vérification(s), {fails} échec(s)`)
