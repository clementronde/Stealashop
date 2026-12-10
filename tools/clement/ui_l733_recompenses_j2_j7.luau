--!nonstrict
-- ui_l733_recompenses_j2_j7.luau (L-733, réponse de Clément du 10/12 dans L-738 : « Jour 2 mettre une boîte de zone 3,
-- Jour 7 mettre une boîte légendaire qui donne un item légendaire de n'importe quelle zone »). À lancer en Edit, dans le
-- DEV ou le LAB (jamais le TEST), par l'exécutant Studio.
--
-- Seuls changements, sur StarterGui/UI_Rewards, page des jours (DailyPage.Streak) ; aucun nom, aucune couleur, aucune
-- taille, aucune position ne change :
--   - Day2.RewardName : « BOX » -> « ZONE 3 BOX » (icône gardée) ;
--   - Day7.RewardName : « EPIC+ BOX » -> « LEGENDARY BOX » ;
--   - Day7.Icon : l'image du colis Épique -> celle du colis Légendaire (lue dans le Decal Assets/Icons/ICON_BOX_Legendary,
--     comme les autres icônes de colis).
-- Le code garde le texte de Clément sur les jours de colis (RewardsController.dayGain : rien pour Box et ZoneBox) :
-- aucun nom nouveau n'est nécessaire. Le calendrier (Config/Rewards.DailyV2, J2 et J7) est à changer par Ironix (L-738).
--
-- DRY_RUN = true : rien n'est écrit. ROLLBACK = true : remet les valeurs d'avant. Garde : chaque valeur doit être
-- l'ancienne ou la nouvelle, sinon arrêt sans rien écrire. Aucun script laissé dans l'UI.
-- Attention : tools/clement/ui_recompenses_v2.luau (DAY_TITLES) réécrit les textes des jours ; s'il est relancé, relancer
-- ce script après.

local DRY_RUN = true
local ROLLBACK = false

local DEV_PLACE_ID = 131580149465482
local LAB_PLACE_ID = 97573431489081

local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ChangeHistoryService = game:GetService("ChangeHistoryService")

assert(RunService:IsEdit(), "ui_l733 : à lancer en Edit, pas en Play.")
assert(game.PlaceId == DEV_PLACE_ID or game.PlaceId == LAB_PLACE_ID, `ui_l733 : place {game.PlaceId} refusée.`)

local gui = StarterGui:FindFirstChild("UI_Rewards")
assert(gui, "ui_l733 : UI_Rewards introuvable.")
local dailyPage = gui:FindFirstChild("DailyPage", true) -- Root.Window.DailyPage dans le DEV (le code le cherche par nom)
local streak = dailyPage and dailyPage:FindFirstChild("Streak")
assert(streak, "ui_l733 : UI_Rewards…DailyPage.Streak introuvable.")
local day2, day7 = streak:FindFirstChild("Day2"), streak:FindFirstChild("Day7")
assert(day2 and day7, "ui_l733 : Day2 ou Day7 introuvable.")
local icons = ReplicatedStorage:WaitForChild("Assets"):FindFirstChild("Icons")
local epic = icons and icons:FindFirstChild("ICON_BOX_Epic")
local legendary = icons and icons:FindFirstChild("ICON_BOX_Legendary")
assert(epic and legendary and epic:IsA("Decal") and legendary:IsA("Decal"), "ui_l733 : ICON_BOX_Epic ou ICON_BOX_Legendary introuvable dans Assets/Icons.")

-- { objet, propriété, ancienne valeur, nouvelle valeur, libellé }
local changes = {
	{ day2.RewardName, "Text", "BOX", "ZONE 3 BOX", "Day2.RewardName" },
	{ day7.RewardName, "Text", "EPIC+ BOX", "LEGENDARY BOX", "Day7.RewardName" },
	{ day7.Icon, "Image", epic.Texture, legendary.Texture, "Day7.Icon" },
}

local lines, plan = {}, {}
for _, c in changes do
	local obj, prop, old, new, label = c[1], c[2], c[3], c[4], c[5]
	local from, to = old, new
	if ROLLBACK then
		from, to = new, old
	end
	local current = obj[prop]
	if current == to then
		table.insert(lines, `{label} : déjà « {to} »`)
	elseif current == from then
		table.insert(lines, `{label} : « {from} » -> « {to} »`)
		table.insert(plan, { obj, prop, to })
	else
		local text = `ui_l733 : ARRET, {label} vaut « {current} » (attendu « {from} »), rien écrit.`
		print(text)
		return text
	end
end

if not DRY_RUN and #plan > 0 then
	local recording = ChangeHistoryService:TryBeginRecording("L-733 récompenses J2 J7")
	for _, p in plan do
		p[1][p[2]] = p[3]
	end
	if recording then
		ChangeHistoryService:FinishRecording(recording, Enum.FinishRecordingOperation.Commit)
	end
end

table.insert(lines, `{if DRY_RUN then "[DRY_RUN] " else ""}{if ROLLBACK then "ROLLBACK " else ""}ui_l733 : {#plan} changement(s).`)
local text = table.concat(lines, "\n")
print(text)
return text
