--!nocheck
-- protocole1612, partie récompenses (fiche L-945 de Contract/UI, T-889) : vrais RewardService (serveur) et RewardsController
-- (client) sur le harnais d'a53 et a166, comme rewardsready (interrupteurs RewardsReadyLabel et …Dev allumés, comme le DEV).
-- L'écran porte des mots d'état partout où une maquette peut en laisser : « READY! » dans Preview_3.RewardName (défaut réel
-- du 16/12) et son ombre, dans Template.RewardName, dans le Timer visible de chaque case d'exemple ; contour Today_Preview_3
-- et coche Claimed de Preview_2 visibles. Le code ne décide jamais sur ces textes ni sur Visible : au départ aucune case ne
-- dit « READY! », rien ne se réclame au toucher ; à 60 s de jeu, seule la case de 1 min est prête et se prend une fois (L-995).
-- Attentes en littéraux.
do
	local mt = getmetatable(make("Frame", {}))
	local baseIndex = mt.__index
	mt.__index = function(self, key)
		local value = baseIndex(self, key)
		if value == nil and key == "InputBegan" then
			local signals = rawget(self, "_signals")
			signals.InputBegan = signals.InputBegan or newSignal()
			return signals.InputBegan
		end
		return value
	end
end

advance(1000)
startServer()
days(10)
local Features = sharedModule("Config/Features")
local function profile()
	local data = newProfile8()
	data.Tutorial = { Step = 13, Done = true }
	data.Lifetime = { Heists = 0, Steals = 0, Defenses = 0, PlaySeconds = 0 }
	data.BestHeistZone = 1
	return data
end

section("config")
check(Features.RewardsReadyLabel == true and Features.RewardsReadyLabelDev == true, "RewardsReadyLabel et …Dev allumés (comme le DEV)")
check(#Rewards.Playtime == 7 and Rewards.Playtime[1].Minutes == 1 and Rewards.Playtime[3].Minutes == 15, "sept paliers : 1 min en 1er, 15 min en 3e")

local u = join("Ecran", profile(), 6101)
advance(1.5)
buildUi(u)
for _, child in UI.list:GetChildren() do
	if child.Name ~= "Template" then
		child:Destroy()
	end
end
make("TextLabel", { Name = "RewardDesc", Text = "" }, UI.template)
local templateName = UI.template:FindFirstChild("RewardName", true)
templateName.Text = "READY!"
-- L-995 : la 1re case passe à 1 min ; le titre posé par Clément (Preview_1) dit encore « 5 MIN » et le code le reprend.
local TITLES = { "5 MIN", "10 MIN", "READY!", "20 MIN", "30 MIN", "45 MIN", "1 HOUR" }
for n = 1, 7 do
	local f = make("Frame", { Name = `Preview_{n}`, Visible = true }, UI.list)
	make("ImageLabel", { Name = "Icon", Image = `rbxassetid://{700 + n}` }, f)
	make("TextLabel", { Name = "F2R_Shadow_RewardName", Text = TITLES[n] }, f)
	make("TextLabel", { Name = "RewardName", Text = TITLES[n] }, f)
	make("TextLabel", { Name = "RewardDesc", Text = "Gift" }, f)
	make("TextLabel", { Name = "Timer", Text = "READY!", Visible = true }, f)
	make("Frame", { Name = "Claimed", Visible = n == 2 }, f)
	make("Frame", { Name = `Today_Preview_{n}`, Visible = n == 3 }, UI.list)
end
startClient(u)
advance(1)
local Controller = clientModule("RewardsController")
Controller.Open()
advance(1)

local MINUTES = { 1, 10, 15, 20, 30, 45, 60 }
local EXPECTED = { "5 MIN", "10 MIN", "15 MIN", "20 MIN", "30 MIN", "45 MIN", "1 HOUR" }
local function part(minutes, name)
	local f = UI.list:FindFirstChild(`Tier_{minutes}`)
	return f and f:FindFirstChild(name, true)
end
local function title(minutes)
	local p = part(minutes, "RewardName")
	return if p then p.Text else "?"
end
local function tap(minutes)
	advance(1.05) -- ClaimPlaytime : 4 appels par seconde au plus
	UI.list:FindFirstChild(`Tier_{minutes}`).InputBegan:Fire({ UserInputType = Enum.UserInputType.MouseButton1 })
	flush()
	advance(0.5)
end
local function claimedList(p)
	return table.concat(stateOf(p).PlayClaimed, ",")
end

section("au repos (0 s de jeu) : aucun état tiré des textes ni de Visible de la maquette")
check(UI.list:FindFirstChild("Preview_3") == nil and UI.list:FindFirstChild("Tier_15") ~= nil, "cases Tier_ branchées, exemples Preview_ retirés")
for i, m in MINUTES do
	check(title(m) == EXPECTED[i], `Tier_{m}.RewardName « {title(m)} », attendu « {EXPECTED[i]} »`)
	local timer = part(m, "Timer")
	check(timer ~= nil and timer.Text ~= "READY!", `Tier_{m}.Timer ne dit pas « READY! » ({if timer then timer.Text else "absent"})`)
	local claimed = part(m, "Claimed")
	check(claimed ~= nil and claimed.Visible == false, `Tier_{m}.Claimed caché (case pas prise)`)
end
local today3 = UI.list:FindFirstChild("Today_Preview_3", true)
check(today3 ~= nil and today3.Visible == false, `Today_Preview_3 caché par le code (visible dans la maquette) : {if today3 then tostring(today3.Visible) else "absent"}`)
for _, m in MINUTES do
	tap(m)
end
check(claimedList(u) == "", `les 7 cases touchées à 0 s : rien de réclamé ({claimedList(u)})`)

section("60 s de jeu : seule la case de 1 min est prête, prise une fois")
for _ = 1, 60 do
	advance(1)
end
check(title(1) == "READY!", `Tier_1 prête : « {title(1)} »`)
check(title(10) == "10 MIN" and title(15) == "15 MIN", `10 et 15 min pas prêtes : « {title(10)} », « {title(15)} »`)
tap(10)
tap(15)
check(claimedList(u) == "", `10 et 15 min touchées : rien de réclamé ({claimedList(u)})`)
tap(1)
check(claimedList(u) == "1", `1 min touchée : réclamée ({claimedList(u)})`)
tap(1)
check(claimedList(u) == "1", `1 min retouchée : pas de seconde prise ({claimedList(u)})`)
advance(1)
check(title(1) == "5 MIN", `1 min prise : « {title(1)} »`)

check(not logHas("[RewardsController]", "ERROR"), "aucune erreur du contrôleur")
summary("scénario protocole1612-recompenses")
