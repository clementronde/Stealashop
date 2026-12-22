--!nocheck
-- Banc rewardsready (Cantin 16/12 : « dans les récompenses du jour et les récompenses de playtime, parfois c'est marqué ready,
-- alors qu'en fait on ne peut pas récupérer ») : vrais RewardService (serveur) et RewardsController (client) sur le harnais
-- d'a53 et a166, comme recompenses1412. Passes (run.sh) : on (RewardsReadyLabel et …Dev allumés), off (coupés : comme avant).
-- Base des deux passes : cases v23 (RewardsCardsV23), sept paliers (Playtime7), objet fixe (PlaytimeFixedItem).
-- Écran : la page du temps de jeu de l'écran v16 de Clément (DEV, UI_Rewards depuis le 15/12, tools/clement/f2r_ui015_rewards.luau) :
-- sept cases Preview_1 à Preview_7 posées à leur place (aucune liste), RewardName et son ombre F2R_Shadow_RewardName ; la case de
-- 15 min (Preview_3) porte « READY! » dans la maquette. Attentes en littéraux.
-- « Quelle régression passerait encore au vert ? » couvert ici : « READY! » sur une case pas prête ou déjà prise (maquette,
-- 2e branchement du même écran), ombre qui garde le texte d'exemple, case prête sans « READY! », case touchée qui ne réclame pas,
-- écart entre « READY! » à l'écran et ce que le serveur accepte, seconde par seconde, sur 16 min ; Daily : jour montré
-- réclamable que le serveur refuse (tuto, déjà pris, minuit UTC).

local ON = SCENARIO == "on"

-- Faux Roblox : InputBegan d'un cadre (un signal par instance, comme recompenses1412).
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

local function profile(done)
	local data = newProfile8()
	data.Tutorial = { Step = if done then 13 else 2, Done = done }
	data.Lifetime = { Heists = 0, Steals = 0, Defenses = 0, PlaySeconds = 0 }
	data.BestHeistZone = 1
	return data
end

section(`config (passe {SCENARIO})`)
check(Features.RewardsReadyLabel == ON and Features.RewardsReadyLabelDev == ON, `RewardsReadyLabel et …Dev à {tostring(ON)}`)
check(Features.RewardsCardsV23 == true and Features.RewardsCardsV23Dev == true, "cases v23 allumées dans les deux passes")
check(#Rewards.Playtime == 7 and Rewards.Playtime[1].Minutes == 1 and Rewards.Playtime[3].Minutes == 15, "sept paliers : 1 min en 1er, 15 min en 3e")

-- Écran v16 : les cases de la maquette, posées à leur place.
local u = join("Ecran", profile(true), 6001)
advance(1.5)
buildUi(u)
for _, child in UI.list:GetChildren() do
	if child.Name ~= "Template" then
		child:Destroy()
	end
end
make("TextLabel", { Name = "RewardDesc", Text = "" }, UI.template)
-- L-995 : la 1re case passe à 1 min ; le titre posé par Clément (Preview_1) dit encore « 5 MIN » et le code le reprend.
local TITLES = { "5 MIN", "10 MIN", "READY!", "20 MIN", "30 MIN", "45 MIN", "1 HOUR" }
for n = 1, 7 do
	local f = make("Frame", { Name = `Preview_{n}`, Visible = true }, UI.list)
	make("ImageLabel", { Name = "Icon", Image = `rbxassetid://{700 + n}` }, f)
	make("TextLabel", { Name = "F2R_Shadow_RewardName", Text = TITLES[n] }, f)
	make("TextLabel", { Name = "RewardName", Text = TITLES[n] }, f)
	make("TextLabel", { Name = "F2R_Shadow_RewardDesc", Text = "Gift" }, f)
	make("TextLabel", { Name = "RewardDesc", Text = "Gift" }, f)
	make("TextLabel", { Name = "Timer", Text = "4:12", Visible = false }, f)
	make("Frame", { Name = "Claimed", Visible = false }, f)
	make("Frame", { Name = `Today_Preview_{n}`, Visible = false }, UI.list)
end
startClient(u)
advance(1)
local Controller = clientModule("RewardsController")
Controller.Open()
advance(1)

local MINUTES = { 1, 10, 15, 20, 30, 45, 60 }
local function part(minutes, name)
	local f = UI.list:FindFirstChild(`Tier_{minutes}`)
	return f and f:FindFirstChild(name)
end
local function title(minutes)
	local p = part(minutes, "RewardName")
	return if p then p.Text else "?"
end
local function shadow(minutes)
	local p = part(minutes, "F2R_Shadow_RewardName")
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
-- Cases où l'écran dit « READY! » alors que le serveur refuserait (ou l'inverse), à cet instant.
local function mismatches(p)
	local state = stateOf(p)
	local taken = {}
	for _, m in state.PlayClaimed do
		taken[m] = true
	end
	local wrong = {}
	for _, m in MINUTES do
		local accepts = not taken[m] and state.PlaySeconds >= m * 60
		local shows = title(m) == "READY!"
		if shows ~= accepts then
			table.insert(wrong, `{m}:{if shows then "READY" else "-"}/{if accepts then "ok" else "non"}`)
		end
	end
	return wrong
end

section("temps de jeu, écran v16 : « READY! » seulement quand le serveur accepte")
check(UI.list:FindFirstChild("Tier_15") ~= nil and UI.list:FindFirstChild("Preview_3") == nil, "case de 15 min branchée (Tier_15), maquette retirée")
if ON then
	check(title(1) == "5 MIN" and title(10) == "10 MIN" and title(60) == "1 HOUR", `titres de la maquette gardés ({title(1)}, {title(10)}, {title(60)})`)
	check(title(15) == "15 MIN", `case de 15 min pas prête : « 15 MIN », pas « READY! » ({title(15)})`)
	check(shadow(15) == "15 MIN" and shadow(1) == "5 MIN", `ombres F2R_Shadow_RewardName = RewardName ({shadow(15)}, {shadow(1)})`)
else
	check(title(15) == "READY!", `coupé, comme avant : la case de 15 min garde « READY! » de la maquette ({title(15)})`)
	check(shadow(15) == "READY!", "coupé : ombre pas touchée")
end
do
	local first = mismatches(u)
	if ON then
		check(#first == 0, `aucune case « READY! » refusée au départ ({table.concat(first, " ")})`)
	else
		check(#first == 1 and first[1] == "15:READY/non", `coupé, le symptôme : 15 min « READY! » refusé par le serveur ({table.concat(first, " ")})`)
	end
	tap(15)
	check(claimedList(u) == "", "case de 15 min touchée avant 15 min : rien de réclamé (le serveur aurait refusé)")
	-- 16 min de jeu, relevé toutes les demi-secondes ; les cases prêtes sont prises dès qu'elles le sont.
	local bad, samples, firstBad = 0, 0, nil
	local readyTo = {}
	for _ = 1, 1920 do
		advance(0.5)
		samples += 1
		local wrong = mismatches(u)
		if #wrong > 0 then
			bad += 1
			firstBad = firstBad or `{math.floor(stateOf(u).PlaySeconds)} s : {table.concat(wrong, " ")}`
		end
		for _, m in { 1, 10, 15 } do
			if readyTo[m] == nil and title(m) == "READY!" then
				readyTo[m] = math.floor(stateOf(u).PlaySeconds)
			end
		end
	end
	if ON then
		check(bad == 0, `{samples} relevés : aucun « READY! » que le serveur refuserait, aucune case acceptée sans « READY! » ({firstBad or "aucun écart"})`)
		check(readyTo[1] ~= nil and readyTo[1] >= 60 and readyTo[1] <= 61, `« READY! » sur 1 min à 60 s de jeu ({readyTo[1]})`)
		check(readyTo[15] ~= nil and readyTo[15] >= 900 and readyTo[15] <= 901, `« READY! » sur 15 min à 900 s de jeu ({readyTo[15]})`)
		check(shadow(15) == "READY!" and title(15) == "READY!", "case de 15 min prête : « READY! » et son ombre aussi")
	else
		check(bad > 0, `coupé, le symptôme : {bad} relevé(s) sur {samples} avec un « READY! » refusé ({firstBad or "aucun"})`)
	end
	tap(15)
	check(claimedList(u) == "15", `case de 15 min touchée à 16 min : réclamée ({claimedList(u)})`)
	advance(1)
	if ON then
		check(title(15) == "15 MIN" and shadow(15) == "15 MIN", `case de 15 min prise : « 15 MIN » ({title(15)} / {shadow(15)})`)
		check(#mismatches(u) == 0, `après la prise : aucun écart ({table.concat(mismatches(u), " ")})`)
	else
		check(title(15) == "READY!", "coupé, le symptôme : « READY! » sur la case déjà prise")
	end
	tap(1)
	tap(10)
	check(claimedList(u) == "1,10,15", `1 et 10 min prises aussi ({claimedList(u)})`)
	advance(1)
	if ON then
		check(title(1) == "5 MIN" and title(10) == "10 MIN", "cases prises : leur titre revient")
	end
	days(1)
	advance(1)
	local next = mismatches(u)
	if ON then
		check(#next == 0 and title(15) == "15 MIN", `minuit UTC : tout repart, aucun « READY! » ({table.concat(next, " ")})`)
	else
		check(title(15) == "READY!", "coupé : jour suivant, 15 min toujours « READY! »")
	end
end

section("2e branchement du même écran pendant qu'une case est prête")
do
	local p = u -- même joueur, même client (un seul client par banc)
	addPlay(p, 60)
	advance(1)
	check(title(1) == "READY!", `1 min prête : « READY! » ({title(1)})`)
	local pg = p:FindFirstChild("PlayerGui")
	UI.screen.Parent = nil
	advance(0.5)
	UI.screen.Parent = pg -- ChildAdded : RewardsController rebranche le même écran (Tier_* repris, L-881)
	advance(0.5)
	Controller.Open()
	advance(1)
	local rows = 0
	for _, child in UI.list:GetChildren() do
		if string.sub(child.Name, 1, 5) == "Tier_" then
			rows += 1
		end
	end
	check(rows == 7, `toujours 7 cases ({rows})`)
	tap(1)
	check(claimedList(p) == "1", `case de 1 min touchée : réclamée ({claimedList(p)})`)
	advance(1)
	if ON then
		check(title(1) == "5 MIN" and shadow(1) == "5 MIN", `case prise après le rebranchement : son titre d'origine ({title(1)} / {shadow(1)})`)
	else
		check(title(1) == "READY!", "coupé, le symptôme : « READY! » sur la case prise")
	end
	days(1)
	advance(1)
	local wrong = mismatches(p)
	if ON then
		check(#wrong == 0, `jour suivant : aucun « READY! » refusé ({table.concat(wrong, " ")})`)
	else
		check(#wrong == 2 and wrong[1] == "1:READY/non" and wrong[2] == "15:READY/non", `coupé : le jour suivant, 1 et 15 min « READY! » refusés ({table.concat(wrong, " ")})`)
	end
end

section("Daily : réclamable à l'écran = accepté par le serveur")
do
	local p = u
	dataOf(p).Tutorial.Done = false -- tuto pas fini (DailyAfterTutorial)
	UI.dailyTab.Activated:Fire()
	flush()
	advance(1.5)
	-- Pending compte aussi le temps de jeu : ici, aucune case prête (jour suivant, 0 s de jeu… plus les secondes du banc).
	check(Controller.GetState().Pending == false and UI.claimLabel.Text == "LOCKED", `tuto pas fini : ni pastille ni CLAIM (« {UI.claimLabel.Text} »)`)
	claimDaily(p)
	check(stateOf(p).DailyClaimed == false and #notifies(p, "Finish the tutorial") == 1, "et le serveur refuse, avec la raison")
	dataOf(p).Tutorial.Done = true
	advance(1.5)
	check(Controller.GetState().Pending == true and UI.claimLabel.Text == "CLAIM", `tuto fini : CLAIM (« {UI.claimLabel.Text} »)`)
	claimDaily(p)
	check(stateOf(p).DailyClaimed == true, "le serveur accepte")
	advance(1)
	check(UI.claimLabel.Text == "CLAIMED" and Controller.GetState().DailyClaimed == true, "écran : CLAIMED")
	claimDaily(p)
	check(#notifies(p, "Already claimed") == 1, "redemandé : refusé avec la raison")
	days(1)
	advance(1)
	check(UI.claimLabel.Text == "CLAIM" and stateOf(p).DailyClaimed == false, "minuit UTC : CLAIM, et le serveur accepte le jour 2")
	claimDaily(p)
	check(stateOf(p).DailyClaimed == true, "jour 2 réclamé")
end

check(not logHas("[RewardsController]", "ERROR"), "aucune erreur du contrôleur")
summary(`scénario rewardsready-{SCENARIO}`)
