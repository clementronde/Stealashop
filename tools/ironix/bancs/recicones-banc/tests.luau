--!nocheck
-- Banc recicones (13/12, L-862 et L-864). Passe RECI_PASS (run.sh) : « on » (Features.RewardsIcons allumé) ou « off » (coupé,
-- Dev compris), sept paliers, objet fixe, barre polie et cadeau-objet dans les deux. Régressions attrapées : coche affichée sur
-- un repère non pris, ou jamais montrée ; coche d'un autre repère que celui de la case ; OBJ3D_ ignoré quand il existe, ICON_
-- ignoré en repli, image de Clément écrasée sans Decal ; interrupteur coupé qui touche badges ou images ; élément absent qui
-- plante ; Icon de BoxLuck ou d'OfflineTime faux ; préfixes du ContractChecker retirés.
local ON = RECI_PASS == "on"
local Rewards = sharedModule("Config/Rewards")
local SkillTree = sharedModule("Config/SkillTree")

advance(1000)
startServer()
days(10)
local ada = join("Ada", newProfile8(), 50)
advance(1.5)
local ui = buildUi(ada)
-- Barre Progress de Clément avec ses 7 repères ; coches posées VISIBLES exprès (le code doit les cacher tant que non prises) ;
-- le repère 6 n'a pas de ClaimedBadge (élément absent = rien).
local progress = make("Frame", { Name = "Progress", Visible = false }, ui.playPage)
make("TextLabel", { Name = "NextLabel", Text = "" }, progress)
local track = make("Frame", { Name = "Track" }, progress)
make("Frame", { Name = "Fill" }, track)
local badges = {}
for rank = 1, 7 do
	local marker = make("Frame", { Name = `Marker_{rank}` }, if rank == 7 then progress else track) -- repères 1 à 6 sous Track comme dans le DEV (v2313) ; le 7 directement sous Progress (repli)
	make("ImageLabel", { Name = "Icon", Image = "rbxassetid://marker" }, marker)
	if rank ~= 6 then
		badges[rank] = make("ImageLabel", { Name = "ClaimedBadge", Visible = true }, marker)
	end
end
-- Page Free Gift : onglet, page et GiftIcon (image de Clément posée).
local tabs = ui.screen.Root.Tabs
local giftTab = make("TextButton", { Name = "GiftTab", Text = "" }, tabs)
make("ImageLabel", { Name = "Selected", Visible = false }, giftTab)
local giftPage = make("Frame", { Name = "GiftPage", Visible = false }, ui.screen.Root.Window)
make("TextLabel", { Name = "RewardLabel", Text = "" }, giftPage)
local giftIcon = make("ImageLabel", { Name = "GiftIcon", Image = "rbxassetid://clement" }, giftPage)
-- Decals : OBJ3D_ + ICON_ pour la soucoupe (l'image 3D gagne), ICON_ seul pour le renne (repli), rien d'autre.
local RS = ReplicatedStorage
local assets = RS:FindFirstChild("Assets") or make("Folder", { Name = "Assets" }, RS)
local icons = assets:FindFirstChild("Icons") or make("Folder", { Name = "Icons" }, assets)
make("Decal", { Name = "OBJ3D_Z5_SoucoupeVolante", Texture = "rbxassetid://3001" }, icons)
-- ICON_<ItemId> de chaque objet : posés par le harnais (ICON_TEXTURE[ItemId]).
local ICON_SOUCOUPE, ICON_RENNE = ICON_TEXTURE["Z5_SoucoupeVolante"], ICON_TEXTURE["Z3_RenneDore"]
startClient(ada)
advance(0.5)
click(ui.button)
click(ui.playTab)
advance(0.6)

local function badgeStates()
	local out = {}
	for rank = 1, 7 do
		out[rank] = if badges[rank] then badges[rank].Visible else "absent"
	end
	return out
end
local function show(states)
	local parts = {}
	for rank = 1, 7 do
		parts[rank] = tostring(states[rank])
	end
	return table.concat(parts, ",")
end

---------------------------------------------------------------- 1. coches des repères
section(`1 ClaimedBadge (passe {RECI_PASS})`)
check(progress.Visible, "barre Progress visible (PlaytimePolish allumé dans les deux passes)")
local s = badgeStates()
if ON then
	check(show(s) == "false,false,false,false,false,absent,false", `rien de pris : aucune coche ({show(s)})`)
else
	check(show(s) == "true,true,true,true,true,absent,true", `coupé : coches laissées comme posées ({show(s)})`)
end
-- Cases 5 min (rang 1) et 20 min (rang 4) prises, pas les autres.
addPlay(ada, 3700)
advance(0.6)
claimPlay(ada, 5)
claimPlay(ada, 20)
advance(0.6)
s = badgeStates()
if ON then
	check(show(s) == "true,false,false,true,false,absent,false", `5 et 20 min prises : coches 1 et 4 seulement ({show(s)})`)
else
	check(show(s) == "true,true,true,true,true,absent,true", `coupé : coches inchangées ({show(s)})`)
end
for _, minutes in { 10, 15, 30, 45, 60 } do
	claimPlay(ada, minutes)
end
advance(0.6)
s = badgeStates()
if ON then
	check(show(s) == "true,true,true,true,true,absent,true", `toutes prises : toutes les coches, repère 6 sans coche sans erreur ({show(s)})`)
end

---------------------------------------------------------------- 2. image de la case de 1 h
section(`2 image de la case de 1 h (passe {RECI_PASS})`)
local row60 = ui.list:FindFirstChild("Tier_60")
check(row60 ~= nil and row60:FindFirstChild("Icon") ~= nil, "ligne Tier_60 avec son Icon")
local image60 = row60 and row60.Icon.Image
if ON then
	check(image60 == "rbxassetid://3001", `OBJ3D_Z5_SoucoupeVolante avant ICON_ ({image60})`)
else
	check(image60 ~= "rbxassetid://3001" and image60 ~= ICON_SOUCOUPE, `coupé : image de Clément gardée ({image60})`)
end
local row5 = ui.list:FindFirstChild("Tier_5")
check(row5 ~= nil and row5.Icon.Image ~= "rbxassetid://3001" and row5.Icon.Image ~= ICON_SOUCOUPE, `case sans objet fixe : image intacte ({row5 and row5.Icon.Image})`)

---------------------------------------------------------------- 3. image du cadeau du groupe
section(`3 GiftIcon (passe {RECI_PASS})`)
check(Rewards.GroupGiftItemOn == true and Rewards.GroupGiftItem.ItemId == "Z3_RenneDore", "cadeau du groupe = Z3_RenneDore")
click(giftTab)
advance(0.6)
check(giftPage.Visible == true, "onglet Free Gift : page visible")
if ON then
	check(giftIcon.Image == ICON_RENNE and ICON_RENNE ~= nil, `pas d'OBJ3D : repli ICON_Z3_RenneDore ({giftIcon.Image})`)
	make("Decal", { Name = "OBJ3D_Z3_RenneDore", Texture = "rbxassetid://3004" }, icons)
	click(ui.dailyTab)
	advance(0.3)
	click(giftTab)
	advance(0.6)
	check(giftIcon.Image == "rbxassetid://3004", `OBJ3D publiée ensuite : OBJ3D_Z3_RenneDore ({giftIcon.Image})`)
else
	check(giftIcon.Image == "rbxassetid://clement", `coupé : GiftIcon comme posée ({giftIcon.Image})`)
end

---------------------------------------------------------------- 4. arbre et ContractChecker
section("4 SkillTree.Icon et préfixes du ContractChecker (sans interrupteur)")
check(SkillTree.ById.BoxLuck.Icon == "rbxassetid://136054647571033", `BoxLuck.Icon ({SkillTree.ById.BoxLuck.Icon})`)
check(SkillTree.ById.OfflineTime ~= nil and SkillTree.ById.OfflineTime.Icon == "rbxassetid://87205372288170", `OfflineTime.Icon ({SkillTree.ById.OfflineTime and SkillTree.ById.OfflineTime.Icon})`)
local checker = SOURCES["server/Services/ContractChecker.luau"]
local prefixes = checker and string.match(checker, "SHOP_ICON_PREFIXES: { string } = (%b{})")
check(prefixes ~= nil and string.find(prefixes, '"ICON_SKILL_"', 1, true) ~= nil, "ContractChecker : préfixe ICON_SKILL_")
check(prefixes ~= nil and string.find(prefixes, '"ICON_WHEEL_"', 1, true) ~= nil, "ContractChecker : préfixe ICON_WHEEL_")
check(prefixes ~= nil and string.find(prefixes, '"ICON_Aura_"', 1, true) ~= nil and string.find(prefixes, '"ICON_Trail_"', 1, true) ~= nil, "ContractChecker : préfixes d'auras et de traînées gardés")
check(not logHas("ERREUR", nil, nil), "aucune erreur de tâche")

summary(`scénario recicones-{RECI_PASS}`)
