-- Banc adminv6, partie R (L-857 onglet 5, Features.AdminAbusePresets / …Dev) : préréglages de l'admin abuse. Vrais Admin/PanelV6,
-- Admin/PanelV5 (LAUNCH) et Config/AdminAbuse sur le faux arbre d'UI de fauxclient.luau. Attentes en littéraux.
local PanelV6 = req(node("ModuleScript", "PanelV6"))
local AdminAbuse = req(ConfigF.AdminAbuse)

-- 1. Config ------------------------------------------------------------------------------------------------------------------
do
	local text = {}
	for _, preset in AdminAbuse.BoostPresets do
		local parts = {}
		for _, entry in preset.Boosts do
			table.insert(parts, `{entry.Boost}x{entry.Factor}/{entry.Minutes}`)
		end
		table.insert(text, `{preset.Id}={table.concat(parts, "+")}`)
	end
	check("R1 préréglages V0 : WEEKEND (LUCK ×2 et CASH ×2, 1 h), CLOVERFALL (LUCK ×2, 6 min), SPEED HOUR (SPEED ×2, 1 h)", table.concat(text, ";") == "Weekend=Luckx2/60+Cashx2/60;Cloverfall=Luckx2/6;SpeedHour=Speedx2/60", table.concat(text, ";"))
	local inBounds = true
	for _, preset in AdminAbuse.BoostPresets do
		for _, entry in preset.Boosts do
			-- Bornes du serveur (AdminAbuseService) en littéraux : ×0.1 à ×100, pas ×1 ; 1 s à 24 h.
			if entry.Factor < 0.1 or entry.Factor > 100 or entry.Factor == 1 or entry.Minutes < 1 / 60 or entry.Minutes > 1440 then
				inBounds = false
			end
		end
	end
	check("R2 chaque préréglage reste dans les bornes du serveur", inBounds)
end

-- Section ABUSE : quatre lignes (Luck, Cash, Speed, Glass) comme le panneau v5.
local function abuse()
	table.clear(body.kids)
	local section = node("Frame", "AdminAbuseSection", body)
	local list = node("Frame", "BoostList", section)
	local template = node("TextButton", "Template", list)
	node("TextLabel", "EntryName", template)
	PanelV5.PrepareRows(ctx, template)
	local copies = {}
	for _, id in { "Luck", "Cash", "Speed", "Glass" } do
		local copy = template:Clone()
		copy:SetAttribute("EntryId", id)
		copy.Parent = list
		table.insert(copies, copy)
	end
	local save = node("TextButton", "SavePresetButton", section)
	return section, { template = template, copies = copies }, save
end
local function row(boosts, i)
	return `{boosts.copies[i].RowFactorBox.Text}/{boosts.copies[i].RowMinutesBox.Text}`
end
local function presetButtons(section)
	local out = {}
	for _, kid in section.PresetRow.kids do
		if kid.Name ~= "Template" and kid.ClassName ~= "UIListLayout" then
			out[kid.PresetButton.Text] = kid.PresetButton
		end
	end
	return out
end

-- 2. Coupé ------------------------------------------------------------------------------------------------------------------------
do
	FEATURES.AdminAbusePresets = false
	FEATURES.AdminAbusePresetsDev = false
	local section, boosts, save = abuse()
	PanelV6.BindPresets(ctx, section, boosts)
	check("R3 coupé : aucune rangée de préréglages, SAVE de la maquette laissé tel quel", section:FindFirstChild("PresetRow") == nil and save.Visible == true)
	FEATURES.AdminAbusePresetsDev = true
	PRODUCT.IsDev = false
	section, boosts, save = abuse()
	PanelV6.BindPresets(ctx, section, boosts)
	check("R4 AdminAbusePresetsDev hors du jeu DEV (PROD) : coupé", section:FindFirstChild("PresetRow") == nil)
	PRODUCT.IsDev = true
end

-- 3. Allumé ----------------------------------------------------------------------------------------------------------------------
do
	local section, boosts, save = abuse()
	PanelV6.BindPresets(ctx, section, boosts)
	local buttons = presetButtons(section)
	check("R5 repli gris : un bouton par préréglage", buttons.WEEKEND ~= nil and buttons.CLOVERFALL ~= nil and buttons["SPEED HOUR"] ~= nil)
	check("R6 SAVE caché (rien n'est sauvegardé)", save.Visible == false)
	boosts.copies[4].RowFactorBox.Text = "3" -- une ligne remplie avant : vidée par le préréglage
	click(buttons.WEEKEND)
	check("R7 WEEKEND : LUCK ×2 et CASH ×2 pendant 60 min, les autres lignes vidées", row(boosts, 1) == "2/60" and row(boosts, 2) == "2/60" and row(boosts, 3) == "/" and row(boosts, 4) == "/", row(boosts, 1) .. " " .. row(boosts, 4))
	check("R8 rien n'est lancé par le préréglage seul", #SENT == 0 and string.find(STATUS, "LAUNCH EVENT", 1, true) ~= nil, STATUS)
	PanelV5.Launch(ctx, boosts, false)
	check("R9 LAUNCH EVENT (ALL SERVERS) : les commandes du chemin à la main, validées par le serveur", #SENT == 2 and sent(1) == "AdminAbuse|2|Luck|60" and sent(2) == "AdminAbuse|2|Cash|60", sent(1))
	table.clear(SENT)
	click(buttons["SPEED HOUR"])
	PanelV5.Launch(ctx, boosts, true)
	check("R10 SPEED HOUR puis LAUNCH (THIS SERVER) : SPEED ×2 60 min seul", #SENT == 1 and sent(1) == "AdminAbuseHere|2|Speed|60", sent(1))
	check("R11 préréglage inconnu : refusé", PanelV6.ApplyPreset(boosts, "Nope") == false)
	table.clear(SENT)
end

print(`banc adminv6 R : {checks} vérification(s), {fails} échec(s)`)
