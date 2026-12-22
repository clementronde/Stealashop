--!nocheck
-- L-532, L-464 : le son de réussite part à la réponse du serveur. Clic : comme l'écran, le son de clic passe par Motion.Click et
-- le bouton envoie Activated. Temps : réussite 0,12 s après la réponse.
local Motion = requireModule(MOTION_MODULE, "client")
for _, name in { "UI_Deny", "Shop_Buy" } do
	new("Sound", { Name = name }, SOUNDS)
end
local function screenWith(name, button)
	local gui = new("ScreenGui", { Name = name, Enabled = true }, PLAYER_GUI)
	local root = new("Frame", { Name = "Root", Size = UDim2.fromScale(0.8, 0.8) }, gui)
	return new("TextButton", { Name = button, Size = UDim2.fromScale(0.2, 0.1) }, root)
end
local weapon = screenWith("UI_WeaponShop", "BuyButton")
local weaponEquip = new("TextButton", { Name = "EquipButton", Size = UDim2.fromScale(0.2, 0.1) }, weapon.Parent)
local aura = screenWith("UI_AuraShop", "BuyButton")
local upgrade = screenWith("UI_Upgrades", "BuyButton")
local daily = screenWith("UI_Rewards", "DailyClaimButton")
local claim = new("TextButton", { Name = "ClaimButton", Size = UDim2.fromScale(0.2, 0.1) }, daily.Parent)
local quest = screenWith("UI_Quests", "ClaimButton")
local robux = screenWith("UI_RobuxShop_v2", "BuyButton")
local robux2 = new("TextButton", { Name = "BuyButton", Size = UDim2.fromScale(0.2, 0.1) }, robux.Parent)
local starter = screenWith("UI_StarterPack", "BuyButton")
local rebirth = screenWith("UI_Rebirth", "ConfirmButton")
local bandeau = screenWith("UI_NextPurchase", "BuyButton")
local offline = screenWith("UI_Offline", "ClaimButton")
local tree = screenWith("UI_SkillTree", "BuyButton")
taskLib.spawn(requireModule(FEEL_MODULE, "client").Start)
step(0.5)

local mark = 0
local function heard()
	local list = {}
	for _, name in soundsSince(mark) do
		if name ~= "UI_Hover" then
			table.insert(list, name)
		end
	end
	mark = #SOUNDS_PLAYED
	return table.concat(list, "+")
end
local function press(button)
	mark = #SOUNDS_PLAYED
	Motion.Click(button, function()
		local sound = SOUNDS:FindFirstChild("UI_Click_Tick"):Clone()
		sound:Play()
	end)
	button.Activated:Fire()
end
local jumped = function(button) return scaleNamed(button, UiMotionC.Hover.ScaleName) ~= nil end

print("\n== Achat à l'argent du jeu et récompenses : réponse par attribut")
local count = 0
for _, case in {
	{ "arme", weapon, "OwnedTools", "Bat,Hammer" },
	{ "aura", aura, "OwnedCosmetics", "Fire" },
	{ "amélioration", upgrade, "Skill_Speed", 3 },
	{ "récompense du jour", daily, "RewardDailyClaimed", 20 },
	{ "récompense de temps", claim, "RewardPlayClaimed", "1" },
	{ "cadeau du groupe", claim, "GroupGiftClaimed", true },
	{ "quête", quest, "Quest2Claimed", true },
} do
	count += 1
	press(case[2])
	local jump = jumped(case[2])
	step(0.6)
	local first = heard()
	P1:SetAttribute(case[3], case[4])
	local after = jumped(case[2])
	step(0.1)
	local early = heard()
	step(0.5)
	local late = heard()
	if ON then
		check(first == "UI_Click_Tick" and not jump, `S{count}a {case[1]} : au clic, le seul son de clic, pas de saut ({first})`)
		check(after and early == "" and late == "UI_Success", `S{count}b {case[1]} : réponse du serveur, saut puis UI_Success à 0,12 s, une fois ({early} / {late})`)
	else
		check(first == "UI_Success" and jump, `S{count}a coupé, {case[1]} : réussite au clic, sans son de clic, comme avant ({first})`)
		check(early == "" and late == "", `S{count}b coupé, {case[1]} : rien à la réponse ({early}{late})`)
	end
	step(1)
end

print("\n== Refus, silence, un seul son")
press(weapon)
step(0.2)
heard()
Motion.PlaySound("UI_Deny") -- message « Warning » du serveur : pas assez d'argent
step(0.3)
local refused = heard()
P1:SetAttribute("OwnedTools", "Bat,Hammer,Axe") -- offert par ailleurs juste après
step(0.5)
local later = heard()
check(refused == "UI_Deny" and later == "", `S8 refusé : UI_Deny seul, aucun son de réussite ensuite ({refused} / {later})`)
press(weapon)
step(6)
heard()
P1:SetAttribute("OwnedTools", "Bat,Hammer,Axe,Saw")
step(0.5)
check(heard() == "", "S9 sans réponse en 5 s : oublié")
press(weapon)
step(0.3)
heard()
P1:SetAttribute("OwnedTools", "Bat,Hammer,Axe,Saw,Mace")
Motion.PlaySound("Shop_Buy") -- WeaponShopController, à la même réponse
step(0.5)
local one = heard()
check(one == "Shop_Buy", `S10 la boutique joue Shop_Buy : pas d'UI_Success en plus ({one})`)
step(1)
P1:SetAttribute("OwnedTools", "Bat")
step(0.5)
check(heard() == "", "S11 attribut changé sans clic : rien")
press(quest)
step(0.2)
heard()
P1:SetAttribute("Quest2Claimed", false) -- nouvelles quêtes du jour
step(0.5)
check(heard() == "", "S12 remise à zéro : pas une réponse")
step(6)

print("\n== Achat en Robux : fin de la fenêtre de Roblox")
press(robux)
step(0.5)
local atClick = heard()
step(20)
MARKET.PromptProductPurchaseFinished:Fire(P1.UserId, 1, false)
step(0.5)
local cancelled = heard()
if ON then
	check(atClick == "UI_Click_Tick" and cancelled == "", `S13 annulé : le son de clic, puis rien ({atClick} / {cancelled})`)
else
	check(atClick == "UI_Success" and cancelled == "", `S13 coupé : réussite au clic, même annulé, comme avant ({atClick})`)
end
MARKET.PromptProductPurchaseFinished:Fire(P1.UserId, 1, true)
step(0.5)
check(heard() == "", "S14 un achat fini après l'annulation (pas demandé ici) : rien")
for index, button in { robux, starter } do
	press(button)
	step(20)
	heard()
	if index == 1 then
		MARKET.PromptProductPurchaseFinished:Fire(P1.UserId, 1, true)
	else
		MARKET.PromptGamePassPurchaseFinished:Fire(P1, 7, true)
	end
	step(0.5)
	local bought = heard()
	check(bought == (if ON then "UI_Success" else ""), `S15.{index} acheté après 20 s de fenêtre : {if ON then "UI_Success une fois" else "rien de plus (coupé)"} ({bought})`)
	step(1)
end
press(robux)
press(robux2)
step(1)
heard()
MARKET.PromptProductPurchaseFinished:Fire(P1.UserId, 1, true)
check(jumped(robux2) == ON and not jumped(robux), "S16 deux boutons touchés : seul le dernier attend")
step(1)
heard()
MARKET.PromptProductPurchaseFinished:Fire(999, 1, true)
step(0.5)
check(heard() == "", "S17 achat d'un autre joueur : rien")

print("\n== Écrans qui jouent leur propre réussite, boutons inchangés")
for _, case in { { "bandeau d'achat", bandeau }, { "renaissance", rebirth }, { "gains hors ligne", offline } } do
	press(case[2])
	step(0.5)
	local got = heard()
	check(got == (if ON then "UI_Click_Tick" else "UI_Success"), `S18 {case[1]} : {if ON then "le seul son de clic" else "UI_Success au clic (coupé)"} ({got})`)
	step(0.5)
end
press(weaponEquip)
step(0.5)
local equip = heard()
check(equip == "UI_Success", `S19 Equip : réussite au clic dans les deux cas, comme avant ({equip})`)
press(tree)
step(0.5)
local skill = heard()
check(skill == "UI_Click_Tick", `S20 arbre de compétences : déjà à la réponse du serveur, inchangé ({skill})`)
summary()
