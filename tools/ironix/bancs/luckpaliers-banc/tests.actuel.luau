---------------------------------------------------------------- luckpaliers : l'écran d'aujourd'hui (v26)
-- Après le préambule de catalogue950 (écran v26, modèle ReplicatedStorage.UI_Gamepasses_v26.Template_DoubleLuck). Passes : actuel (jeu
-- DEV, interrupteur allumé), prodactuel (jeu PROD, éteint).
local ON = LP_PASS == "actuel"
local FROM = "GamepassesSection.Grid/Template_DoubleLuck"
local function luckCards()
	local out = {}
	for _, key in LUCK_KEYS do
		if card(key) then
			table.insert(out, key)
		end
	end
	return table.concat(out, " ")
end
local function luckKnown(on) -- 25/12 : la réponse de Roblox sur ce que le joueur possède (PassKnown<Clé>), pour toute l'échelle
	for _, key in { "DoubleLuck", "LuckTier4", "LuckTier8", "LuckTier16", "LuckTier32", "LuckTier64" } do
		P1:SetAttribute("PassKnown" .. key, on)
	end
end
luckKnown(true)
section(`écran d'aujourd'hui ({LP_PASS})`)
for i = 0, 6 do
	if i > 0 then
		P1:SetAttribute("Pass" .. LUCK_KEYS[i], true)
		refresh()
	end
	local at = if ON then math.min(i + 1, 6) else 1
	local key = LUCK_KEYS[at]
	check(luckCards() == key, `{i} palier(s) : une carte, {key} (lu « {luckCards()} »)`)
	check(where(key) == FROM and el(key, "Icon").Image == "rbxassetid://Template_DoubleLuck", `{key} : carte et image de Clément ({where(key)})`)
	local factor = ({ 2, 4, 8, 16, 32, 64 })[at]
	check(text(key, "ItemName") == `×{factor} Luck` and text(key, "F2R_Shadow_ItemName") == `×{factor} Luck` and text(key, "Effect") == `×{factor} Luck: shelf boxes, wheel & crate, forever · {if not ON then "adds up" elseif factor == 2 then "adds up with boosts" else "replaces lower passes, adds up with boosts"}`, `{key} : « {text(key, "ItemName")} », « {text(key, "Effect")} »`)
	check(vis(key, "ChancesButton") == "true", `{key} : ODDS montré`)
	local owned = if ON then i == 6 else i > 0
	check((vis(key, "Owned") == "true") == owned and (vis(key, "BuyButton") == "true") == not owned, `{key} : {if owned then "possédé" else "à vendre"}`)
	local id = if ON then LUCK_IDS[at] else 2130518376
	local before = promptCount("GamePass", id)
	if owned then
		check(text(key, "OwnedLabel") == (if ON then "MAX" else "OWNED"), `{key} possédé : « {text(key, "OwnedLabel")} »`)
	else
		check(text(key, "Price") == tostring(if ON then 1000 + at else 1201), `{key} : prix lu chez Roblox ({text(key, "Price")})`)
	end
	buy(key)
	check(promptCount("GamePass", id) == before + (if owned then 0 else 1) and promptCount("GamePass", 0) == 0, `{key} : {promptCount("GamePass", id) - before} fenêtre d'achat du bon produit`)
end
-- Un modèle propre à un palier, s'il est posé là : pris à la place de celui de la ×2.
if ON then
	outside("UI_Gamepasses_v26", "Template_LuckTier8", function(model)
		shadowed(model, "TextLabel", "ItemName", "Sample")
		shadowed(model, "TextLabel", "Effect", "Sample")
	end)
	for index, key in LUCK_KEYS do
		P1:SetAttribute("Pass" .. key, if index <= 2 then true else nil)
	end
	refresh()
	check(where("LuckTier8") == "GamepassesSection.Grid/Template_LuckTier8" and text("LuckTier8", "ItemName") == "×8 Luck", `modèle propre au palier ({where("LuckTier8")})`)
end
check(not logHas("ERREUR"), "aucune erreur")
summary(`luckpaliers boutique {LP_PASS}`)
