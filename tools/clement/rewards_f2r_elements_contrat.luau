--!nonstrict
-- rewards_f2r_elements_contrat.luau (15/12, L-910 point 8, réponse d'Ironix : « ajoute les 9 petits éléments, puis renomme ») :
-- ajoute à StarterGui/UI_Rewards_F2R les 9 éléments obligatoires du contrat qui lui manquent, SANS rien changer de visible :
--   - Tabs.DailyTab.TabAlert.Pulse et Tabs.PlaytimeTab.TabAlert.Pulse : UIScale (Scale 1) que le code fait battre ;
--   - DailyPage.Streak.Day1..7.Today : Frame vide et invisible. Le code (RewardsCardsV23) montre d'abord le contour validé
--     Streak.Today_DayN quand il existe ; ce Today ne sert qu'au contrat.
-- Rejouable (n'ajoute que ce qui manque). À relancer après chaque régénération de f2r_ui015_rewards*.luau.
-- En Edit, DEV ou LAB seulement. DRY_RUN = true : bilan seul. Ensuite renommer_ecrans_f2r.luau renomme UI_Rewards_F2R en UI_Rewards.

local DRY_RUN = true

if game.PlaceId ~= 131580149465482 and game.GameId ~= 10779757060 then
	error(("place %d : ni DEV ni LAB, rien n'est fait"):format(game.PlaceId))
end

local Find = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Contract"):WaitForChild("Find"))
local ecran = game:GetService("StarterGui"):FindFirstChild("UI_Rewards_F2R")
assert(ecran, "UI_Rewards_F2R absent de StarterGui")

local lignes, ajouts = {}, 0
local function ajouter(cheminParent, nom, classe, props)
	local parent = Find.path(ecran, cheminParent)
	if parent == nil then
		table.insert(lignes, ("MANQUE le parent %s : %s non ajouté"):format(cheminParent, nom))
		return
	end
	if parent:FindFirstChild(nom) then
		table.insert(lignes, ("déjà là : %s.%s"):format(cheminParent, nom))
		return
	end
	ajouts += 1
	table.insert(lignes, ("%s %s.%s (%s)"):format(if DRY_RUN then "ajouterait" else "ajouté", cheminParent, nom, classe))
	if DRY_RUN then
		return
	end
	local inst = Instance.new(classe)
	inst.Name = nom
	for k, v in props do
		inst[k] = v
	end
	inst:SetAttribute("Contrat", "L-910 : élément exigé par le contrat, sans rôle visible")
	inst.Parent = parent
end

ajouter("Tabs.DailyTab.TabAlert", "Pulse", "UIScale", { Scale = 1 })
ajouter("Tabs.PlaytimeTab.TabAlert", "Pulse", "UIScale", { Scale = 1 })
for day = 1, 7 do
	ajouter(("DailyPage.Streak.Day%d"):format(day), "Today", "Frame", {
		Visible = false,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
	})
end

-- 15/12 (ContractChecker) : un nom du contrat doit être unique sous son parent. GroupCard.GroupIcon est lu par le code ;
-- l'image de l'exemple « comment rejoindre » (HowToShot.RobloxElement.GroupIcon) porte le même nom : elle est renommée
-- ShotGroupIcon (rien ne change à l'écran).
do
	local shot = Find.path(ecran, "GiftPage.GroupCard.HowToShot")
	local double = shot and shot:FindFirstChild("RobloxElement", true)
	double = double and double:FindFirstChild("GroupIcon")
	if double then
		ajouts += 1
		table.insert(lignes, ("%s HowToShot.RobloxElement.GroupIcon -> ShotGroupIcon"):format(if DRY_RUN then "renommerait" else "renommé"))
		if not DRY_RUN then
			double.Name = "ShotGroupIcon"
		end
	else
		table.insert(lignes, "pas de GroupIcon en double dans HowToShot")
	end
end

local bilan = ("%s éléments du contrat sur UI_Rewards_F2R : %d %s\n%s"):format(
	if DRY_RUN then "[ESSAI]" else "[RÉEL]", ajouts, if DRY_RUN then "à ajouter" else "ajoutés", table.concat(lignes, "\n"))
print(bilan)
return bilan
