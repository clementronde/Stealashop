--!nonstrict
-- renommer_ecrans_f2r.luau (15/12, accord de Clément « Oui, renomme ») : les écrans F2R validés prennent le nom que le code
-- lit (liaison L-910 point 8 : « quand tu valides un écran en jeu, tu le renommes à la place de l'ancien »).
--
-- Pour chaque paire, AVANT de toucher quoi que ce soit, le script vérifie dans l'écran F2R tous les éléments obligatoires du
-- contrat (ReplicatedStorage/Shared/Contract/UI, recherche Contract/Find.path comme le code) et leur classe. Un écran à qui
-- il manque un élément obligatoire n'est PAS renommé : le script dit lesquels manquent (l'ancien écran reste en service).
-- Écran complet : l'ancien est rangé dans ServerStorage/MapBackups/2026-12-15_Renommage_F2R (rien n'est supprimé), le F2R
-- prend son nom et reprend ses réglages de comportement (Enabled, ResetOnSpawn, DisplayOrder).
--
-- Pas touchés : UI_EventPills_F2R (le code construit UI_EventPills et lit déjà ses icônes dans UI_EventPills_F2R) ;
-- UI_NextPurchase_F2R (version corrigée pas encore validée).
--
-- En Edit, dans le DEV ou le LAB seulement. DRY_RUN = true : rien ne change, le script fait le bilan.
-- Ensuite DRY_RUN = false, puis ContractChecker en Edit, save_place et une ligne dans docs/claude/journal-studio.md.

local DRY_RUN = true
-- SEULEMENT : liste des écrans F2R à traiter ce coup-ci (ex. { "UI_RobuxShop_v2_F2R" }) ; nil = toutes les paires.
local SEULEMENT = nil

local PAIRES = {
	{ "UI_RobuxShop_v2_F2R", "UI_RobuxShop_v2" },
	{ "UI_Rewards_F2R", "UI_Rewards" },
	{ "UI_TheftAlert_F2R", "UI_TheftAlert" },
	{ "UI_Admin_F2R", "UI_Admin" },
	{ "UI_Feedback_F2R", "UI_Feedback" },
	{ "UI_ChanceDetails_F2R", "UI_ChanceDetails" },
	{ "UI_Upgrades_F2R", "UI_Upgrades" },
	{ "UI_Index_F2R", "UI_Index" }, -- contrat du 15/12 (L-917) : UI_Index = écran F2R validé ; UI_Index_v3 devenu facultatif. Ne renommer qu'après la v18 validée et posée
	{ "UI_TreadmillAd_F2R", "UI_TreadmillAd" }, -- nouvel écran : pas d'ancien, pas encore au contrat (L-911)
}

local PLACES = { [131580149465482] = "DEV" } -- LAB : univers 10779757060
if not PLACES[game.PlaceId] and game.GameId ~= 10779757060 then
	error(("place %d : ni DEV ni LAB, rien n'est fait"):format(game.PlaceId))
end

local RS = game:GetService("ReplicatedStorage")
local SG = game:GetService("StarterGui")
local SS = game:GetService("ServerStorage")
local contrat = RS:WaitForChild("Shared"):WaitForChild("Contract")
local UI = require(contrat:WaitForChild("UI"))
local Find = require(contrat:WaitForChild("Find"))

local function elementsDe(nom)
	local liste, trouve = {}, false
	for _, ecran in UI.Screens do
		if ecran.Name == nom then
			trouve = true
			for _, e in ecran.Elements do
				table.insert(liste, e)
			end
		end
	end
	return liste, trouve
end

local function verifier(ecran, nom)
	local elements, auContrat = elementsDe(nom)
	local manquants, facultatifs = {}, 0
	for _, e in elements do
		local inst = Find.path(ecran, e.Path)
		local classe = e.Class
		if classe == nil and e.Path:match("Button$") then
			classe = "GuiButton"
		end
		local ok = inst ~= nil and (classe == nil or inst:IsA(classe))
		if not ok then
			if e.Optional then
				facultatifs += 1
			else
				table.insert(manquants, e.Path .. (if inst and classe then (" (" .. inst.ClassName .. " au lieu de " .. classe .. ")") else ""))
			end
		end
	end
	return manquants, facultatifs, auContrat, #elements
end

local sauvegarde
local function dossierSauvegarde()
	if sauvegarde then
		return sauvegarde
	end
	local backups = SS:FindFirstChild("MapBackups") or Instance.new("Folder")
	backups.Name = "MapBackups"
	backups.Parent = SS
	sauvegarde = backups:FindFirstChild("2026-12-15_Renommage_F2R") or Instance.new("Folder")
	sauvegarde.Name = "2026-12-15_Renommage_F2R"
	sauvegarde.Parent = backups
	return sauvegarde
end

local lignes, faits = {}, 0
for _, paire in PAIRES do
	if SEULEMENT and not table.find(SEULEMENT, paire[1]) then continue end
	local source, cible = paire[1], paire[2]
	local f2r = SG:FindFirstChild(source)
	local ancien = SG:FindFirstChild(cible)
	if f2r == nil then
		table.insert(lignes, ("%s : absent de StarterGui, rien"):format(source))
		continue
	end
	local manquants, facultatifs, auContrat, total = verifier(f2r, cible)
	if #manquants > 0 then
		table.insert(lignes, ("NON  %s -> %s : %d élément(s) obligatoire(s) manquant(s) : %s"):format(source, cible, #manquants, table.concat(manquants, ", ")))
		continue
	end
	local etat = if auContrat then ("contrat OK (%d éléments, %d facultatifs absents)"):format(total, facultatifs) else "pas au contrat"
	if DRY_RUN then
		table.insert(lignes, ("OUI  %s -> %s : %s ; ancien %s"):format(source, cible, etat, if ancien then "présent (sera sauvegardé)" else "absent"))
		continue
	end
	if ancien then
		f2r.Enabled = ancien.Enabled
		f2r.ResetOnSpawn = ancien.ResetOnSpawn
		f2r.DisplayOrder = ancien.DisplayOrder
		ancien.Name = cible .. "_avant_F2R"
		ancien.Parent = dossierSauvegarde()
	end
	f2r.Name = cible
	f2r:SetAttribute("RenommeDepuis", source)
	faits += 1
	table.insert(lignes, ("FAIT %s -> %s : %s ; ancien %s"):format(source, cible, etat, if ancien then "rangé dans MapBackups/2026-12-15_Renommage_F2R" else "absent"))
end

local bilan = ("%s renommage F2R : %d fait(s)\n%s"):format(if DRY_RUN then "[ESSAI]" else "[RÉEL]", faits, table.concat(lignes, "\n"))
print(bilan)
return bilan
