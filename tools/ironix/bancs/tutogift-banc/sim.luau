-- Banc tutogift, simulation (L-941 a) : vrai TutorialService sur la mise en place du banc tutov5 (a28 jusqu'à « == A. », faux
-- BotService d'a121, bot-extra d'a124, pre.luau du banc tutov5), tuto du DEV d'aujourd'hui (v4, v5, v7 et leurs variantes).
-- GIFT_PASS (posé par run.sh) : "off" (TutorialGiftMessage éteint : la fin d'avant) ou "on" (allumé). Attentes en littéraux :
-- TUTORIAL COMPLETE! 4 s, puis (allumé) TutorialGift 4 s, puis l'étape 0. Le serveur contrôle toutes les 0,5 s (Tutorial.Tick) :
-- les fenêtres de temps ci-dessous laissent cette marge.
--   A. cadeau donné à la fin ; B. cadeau déjà reçu avant ; C. cadeau pas donné (inventaire plein) ; D. sortie.

local ON = GIFT_PASS == "on"
local GIFT_ID = "Z3_ProjecteurGalaxie"

local function giftsOf(data)
	local n = 0
	for _, entry in data.Items do
		if entry.Id == GIFT_ID then
			n += 1
		end
	end
	return n
end
-- Indices TutorialStep envoyés au joueur, dans l'ordre, sans doublon de suite.
local function hintsOf(player)
	local out = {}
	for _, args in stepsTo(player) do
		local key = if args[2] == nil then `#{tostring(args[1])}` else args[2]
		if out[#out] ~= key then
			table.insert(out, key)
		end
	end
	return out
end
local function indexOf(list, value)
	for i, v in list do
		if v == value then
			return i
		end
	end
	return nil
end

-- Un joueur à l'étape 7 qui possède l'arme : la fin par le jeu au premier contrôle, puis le second vol guidé jamais fait :
-- TutorialComplete au bout de 300 s (V5.SecondStealTimeout).
local function endOfTutorial(name, userId, plotIndex, z, prepare)
	local plotX, PX = makePlot(plotIndex, -150, z)
	local player = makePlayer(name, userId, PX.spawn)
	local data = newProfile()
	data.Tutorial.Step = 7
	data.Lifetime.Heists = 1
	data.Items["x"] = { Id = Tutorial.GuaranteedItemId, Source = "NPC", At = 0, Zone = 1 }
	data.Display["1"] = "x"
	table.insert(data.Tools.Owned, if Tools.ById.Plunger then "Plunger" else "Wrench")
	if prepare then
		prepare(data)
	end
	PROFILES[player] = data
	SHIELD[player] = true
	assignPlot(player, plotX)
	step(0.6)
	check(data.Tutorial.Done == true and player:GetAttribute("TutorialStep") == 10, `{name} : fin par le jeu, second vol guidé (étape 10)`)
	step(299)
	check(lastStep(player)[2] ~= "TutorialComplete", `{name} : pas de TutorialComplete avant 300 s ` .. describe(player))
	for _ = 1, 30 do -- à 0,1 s près : l'envoi vient d'arriver
		if lastStep(player)[2] == "TutorialComplete" then
			break
		end
		step(0.1)
	end
	check(lastStep(player)[2] == "TutorialComplete", `{name} : au bout de 300 s, TutorialComplete ` .. describe(player))
	return player, data
end

-- Heure (simTime) des envois TutorialStep au joueur : le premier TutorialComplete, puis le premier TutorialGift et la première
-- étape 0 qui le suivent.
local function timesOf(player)
	local complete, gift, zero = nil, nil, nil
	for _, e in REMOTE_LOG do
		if e.name == "TutorialStep" and e.to == player then
			if complete == nil then
				if e.args[2] == "TutorialComplete" then
					complete = e.t
				end
			elseif gift == nil and e.args[2] == "TutorialGift" then
				gift = e.t
			elseif zero == nil and e.args[1] == 0 then
				zero = e.t
			end
		end
	end
	return complete, gift, zero
end
local function secs(a, b)
	return if a and b then string.format("%.2f", b - a) else "?"
end

-- Après TutorialComplete : 4 s de TUTORIAL COMPLETE!, puis 4 s de message (allumé), puis l'étape 0. Le serveur contrôle toutes
-- les 0,5 s : chaque durée mesurée est entre 4 et 4,6 s.
local function expectEnd(player, label, withGift)
	step(3.0)
	check(stateOk(player, 10, "TutorialComplete", nil), `{label} : 3 s plus tard, toujours TUTORIAL COMPLETE! ` .. describe(player))
	step(1.6)
	if withGift then
		check(stateOk(player, 10, "TutorialGift", nil), `{label} : le message du cadeau (TutorialGift, étape 10) ` .. describe(player))
		check(player:GetAttribute("TutorialStep") == 10 and player:GetAttribute("TutorialHint") == "TutorialGift", `{label} : attributs TutorialStep 10, TutorialHint TutorialGift`)
		step(4.6)
	end
	check(player:GetAttribute("TutorialStep") == 0 and lastStep(player)[1] == 0, `{label} : puis tout est caché (étape 0) ` .. describe(player))
	local complete, gift, zero = timesOf(player)
	if withGift then
		check(complete and gift and gift - complete >= 4 and gift - complete <= 4.6, `{label} : TUTORIAL COMPLETE! 4 s ({secs(complete, gift)} s)`)
		check(gift and zero and zero - gift >= 4 and zero - gift <= 4.6, `{label} : message 4 s ({secs(gift, zero)} s)`)
	else
		check(complete and zero and zero - complete >= 4 and zero - complete <= 4.6, `{label} : TUTORIAL COMPLETE! 4 s, puis la fin ({secs(complete, zero)} s)`)
	end
	local hints = hintsOf(player)
	local iComplete, iGift, iZero = indexOf(hints, "TutorialComplete"), indexOf(hints, "TutorialGift"), indexOf(hints, "#0")
	if withGift then
		check(iComplete ~= nil and iGift == iComplete + 1 and iZero == iGift + 1, `{label} : ordre TutorialComplete, TutorialGift, étape 0 ({table.concat(hints, ", ")})`)
	else
		check(iComplete ~= nil and iGift == nil and iZero == iComplete + 1, `{label} : ordre TutorialComplete, étape 0, jamais TutorialGift ({table.concat(hints, ", ")})`)
	end
end

print(`== TUTOGIFT-A. Cadeau donné à la fin (passe {GIFT_PASS})`)
do
	local NOVA, data = endOfTutorial("Nova", 951, 51, -60)
	check(giftsOf(data) == 1 and data.Tutorial.Gifts.EndGift == true, "Nova : le Galaxy Projector donné avec TUTORIAL COMPLETE! (comme avant)")
	expectEnd(NOVA, "Nova", ON)
	check(giftsOf(data) == 1, "Nova : un seul cadeau")
	step(5)
	check(NOVA:GetAttribute("TutorialStep") == 0 and lastStep(NOVA)[1] == 0, "Nova : rien après la fin")
end

print(`== TUTOGIFT-B. Cadeau déjà reçu avant (passe {GIFT_PASS})`)
do
	local VEGA, data = endOfTutorial("Vega", 952, 52, 60, function(d)
		d.Tutorial.Gifts = { EndGift = true }
		d.Items["g"] = { Id = GIFT_ID, Source = "NPC", At = 0, Zone = 3, AntiTheft = true, UnlockAt = 0 }
	end)
	check(giftsOf(data) == 1, "Vega : pas de second cadeau")
	expectEnd(VEGA, "Vega", ON)
end

print(`== TUTOGIFT-C. Cadeau pas donné, inventaire plein (passe {GIFT_PASS})`)
do
	FakeDisplay.HasInventoryRoom = function()
		return false
	end
	local LYRA, data = endOfTutorial("Lyra", 953, 53, 180)
	check(giftsOf(data) == 0 and data.Tutorial.Gifts.EndGiftPending == true, "Lyra : inventaire plein, cadeau attendu (retenté à la reprise)")
	expectEnd(LYRA, "Lyra", false) -- jamais « YOU GOT … » sans l'objet
	FakeDisplay.HasInventoryRoom = nil
end

print("== TUTOGIFT-D. Sortie")
check(not logHas("mal formé", "WARN"), "aucun envoi de remote mal formé")
check(not logHas("contrôle :", "WARN", "server"), "aucune erreur dans le contrôle régulier")
summary()
