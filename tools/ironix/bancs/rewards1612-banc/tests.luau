--!nocheck
-- Banc rewards1612 (Cantin 16/12 ~23 h 45, fenêtre Récompenses du DEV, écran v16 de Clément) : vrais RewardService (serveur) et
-- RewardsController (client) sur le harnais d'a53 et a166, comme rewardsready. Passes (run.sh) : on (RewardsTextShadow et …Dev
-- allumés), off (coupés : comme avant, le symptôme est vérifié présent).
-- Écran : la page Daily posée comme dans le DEV (lecture de la place, 16/12) : chaque texte a son ombre F2R_Shadow_<Nom> (sœur,
-- même texte, couleur sombre) ; Day5 « Sledge\nhammer » et Day2 « Zone 3\nbox » sur deux lignes ; StreakLine et son ombre ; page
-- Free Gift (ClaimButton, ClaimedPill). Attentes en littéraux.
-- Symptômes : 1. « le sledgehammer en rewards, le texte il est en noir » : le code écrivait « Sledgehammer » dans RewardName et
-- laissait l'ombre sombre « Sledge\nhammer » (plus grande, deux lignes) ; 2. (Free Gift) CLAIM montré avant que le serveur ait
-- dit si le cadeau est pris (attribut GroupGiftClaimed absent).
-- « Quelle régression passerait encore au vert ? » couvert ici : ombre qui garde l'ancien texte (jour d'arme, colis, argent, objet,
-- StreakLine), ombre visible sous une StreakLine cachée (jour 7), mise en page de Clément remplacée par un texte aux mêmes mots,
-- CLAIM ou ClaimedPill pendant le chargement, CLAIM absent une fois l'état connu.

local ON = SCENARIO == "on"

advance(1000)
startServer()
days(10)
local Features = sharedModule("Config/Features")

section(`config (passe {SCENARIO})`)
check(Features.RewardsTextShadow == ON and Features.RewardsTextShadowDev == ON, `RewardsTextShadow et …Dev à {tostring(ON)}`)
check(Rewards.Daily[5].Kind == "Tool" and Rewards.Daily[5].ToolId == "Sledgehammer", "J5 : la masse (calendrier v2)")
check(Rewards.Daily[2].Kind == "ZoneBox" and Rewards.Daily[2].Rule == "Zone3", "J2 : colis de la zone 3 (DailyJ2J7)")
check(Rewards.Daily[7].Kind == "Item", "J7 : objet (DailyDragonEgg)")

local data = newProfile8()
data.Tutorial = { Step = 13, Done = true }
data.Lifetime = { Heists = 0, Steals = 0, Defenses = 0, PlaySeconds = 0 }
data.BestHeistZone = 1
local u = join("Ecran", data, 6101)
advance(1.5)
buildUi(u)

-- Page Daily comme l'écran v16 du DEV : RewardName et son ombre, mêmes textes.
local CLEMENT = { "5 min cash", "Zone 3\nbox", "15 min cash", "Premium\nbox", "Sledge\nhammer", "30 min cash", "Dragon Egg" }
for d = 1, 7 do
	local f = UI.days[d].frame
	f:FindFirstChild("RewardName").Text = CLEMENT[d]
	make("TextLabel", { Name = "F2R_Shadow_RewardName", Text = CLEMENT[d] }, f)
end
local streakShadow = make("TextLabel", { Name = "F2R_Shadow_StreakLine", Text = "Day 7 in 5 days!", Visible = true }, UI.dailyPage)
local streak = make("TextLabel", { Name = "StreakLine", Text = "Day 7 in 5 days!", Visible = true }, UI.dailyPage)
-- Onglet et page Free Gift (comme clement1412).
local window = UI.screen.Root.Window
local giftTab = make("TextButton", { Name = "GiftTab", Text = "" }, UI.screen.Root.Tabs)
make("ImageLabel", { Name = "Selected", Visible = false }, giftTab)
make("Frame", { Name = "TabAlert", Visible = false }, giftTab)
local page = make("Frame", { Name = "GiftPage", Visible = false }, window)
make("TextLabel", { Name = "RewardLabel", Text = "" }, page)
make("TextLabel", { Name = "ClaimHint", Text = "" }, page)
local claimButton = make("TextButton", { Name = "ClaimButton", Text = "CLAIM", Visible = true }, page)
make("Frame", { Name = "DisabledShade", Visible = true }, claimButton)
local pill = make("Frame", { Name = "ClaimedPill", Visible = false }, page)

-- Page du temps de jeu comme l'écran v16 du DEV (Preview_1 à _7 posées à leur place, aucune liste) : RewardDesc, RewardSpeed et
-- leurs ombres, textes relevés dans la place le 16/12.
for _, child in UI.list:GetChildren() do
	if child.Name ~= "Template" then
		child:Destroy()
	end
end
make("TextLabel", { Name = "RewardDesc", Text = "" }, UI.template)
local PT = {
	{ "5 MIN", "2 min cash", "+2 min speed" },
	{ "10 MIN", "5 min cash", "+5 min speed" },
	{ "READY!", "Zone\nbox" },
	{ "20 MIN", "×2 Cash\n10 min" },
	{ "30 MIN", "25 min cash", "+25 min speed" },
	{ "45 MIN", "Rare box\nZone 2" },
	{ "1 HOUR", "Flying Saucer" },
}
for n = 1, 7 do
	local f = make("Frame", { Name = `Preview_{n}`, Visible = true }, UI.list)
	make("ImageLabel", { Name = "Icon", Image = `rbxassetid://{700 + n}` }, f)
	make("TextLabel", { Name = "F2R_Shadow_RewardName", Text = PT[n][1] }, f)
	make("TextLabel", { Name = "RewardName", Text = PT[n][1] }, f)
	make("TextLabel", { Name = "F2R_Shadow_RewardDesc", Text = PT[n][2] }, f)
	make("TextLabel", { Name = "RewardDesc", Text = PT[n][2] }, f)
	if PT[n][3] then
		make("TextLabel", { Name = "F2R_Shadow_RewardSpeed", Text = PT[n][3] }, f)
		make("TextLabel", { Name = "RewardSpeed", Text = PT[n][3] }, f)
		make("ImageLabel", { Name = "SpeedIcon" }, f)
	end
	make("TextLabel", { Name = "Timer", Text = "4:12", Visible = false }, f)
	make("Frame", { Name = "Claimed", Visible = false }, f)
	make("Frame", { Name = `Today_Preview_{n}`, Visible = false }, UI.list)
end

startClient(u)
advance(1)
local Controller = clientModule("RewardsController")
Controller.Open()
advance(1.5)

local function name(d)
	return UI.days[d].frame:FindFirstChild("RewardName").Text
end
local function shadow(d)
	return UI.days[d].frame:FindFirstChild("F2R_Shadow_RewardName").Text
end
local function show(s)
	return (string.gsub(s, "\n", "\\n"))
end

section("1. textes des jours et leur ombre (« le sledgehammer, le texte il est en noir »)")
if ON then
	check(name(5) == "Sledge\nhammer" and shadow(5) == "Sledge\nhammer", `J5 : la mise en page de Clément gardée, ombre identique ({show(name(5))} / {show(shadow(5))})`)
	check(name(2) == "Zone 3\nbox" and shadow(2) == "Zone 3\nbox", `J2 : « Zone 3\\nbox » de Clément gardé ({show(name(2))} / {show(shadow(2))})`)
	check(name(7) == "Dragon Egg" and shadow(7) == "Dragon Egg", `J7 : Dragon Egg, ombre identique ({name(7)} / {shadow(7)})`)
	local same = 0
	for d = 1, 7 do
		if name(d) == shadow(d) then
			same += 1
		end
	end
	check(same == 7, `les 7 jours : ombre = texte ({same}/7)`)
else
	check(name(5) == "Sledgehammer" and shadow(5) == "Sledge\nhammer", `coupé, le symptôme : « Sledgehammer » sur l'ombre sombre « Sledge\\nhammer » ({show(name(5))} / {show(shadow(5))})`)
	check(name(2) == "Zone 3 Box" and shadow(2) == "Zone 3\nbox", `coupé : J2 « Zone 3 Box » sur l'ombre « Zone 3\\nbox » ({show(name(2))})`)
end
check(streak.Text == "Day 7 in 7 days!", `StreakLine : « Day 7 in 7 days! » au jour 1 ({streak.Text})`)
if ON then
	check(streakShadow.Text == "Day 7 in 7 days!", `ombre de StreakLine : même texte ({streakShadow.Text})`)
else
	check(streakShadow.Text == "Day 7 in 5 days!", `coupé, le symptôme : ombre de StreakLine figée sur la maquette ({streakShadow.Text})`)
end

section("4. temps de jeu : textes des cases et leur ombre ; « 2 min cash » et « +2 min speed » de Clément")
do
	local function part(minutes, what)
		local f = UI.list:FindFirstChild(`Tier_{minutes}`)
		local p = f and f:FindFirstChild(what)
		return if p then p.Text else "?"
	end
	check(part(1, "RewardDesc") == "2 min cash" and part(1, "RewardSpeed") == "+2 min speed", `1 min : « {part(1, "RewardDesc")} » et « {part(1, "RewardSpeed")} », les deux formes de l'écran de Clément`)
	check(part(10, "RewardDesc") == "5 min cash" and part(10, "RewardSpeed") == "+5 min speed", `10 min : « {part(10, "RewardDesc")} » / « {part(10, "RewardSpeed")} »`)
	check(part(1, "F2R_Shadow_RewardSpeed") == "+2 min speed" and part(1, "F2R_Shadow_RewardDesc") == "2 min cash", "1 min : ombres identiques")
	if ON then
		check(part(15, "RewardDesc") == "Zone\nbox" and part(15, "F2R_Shadow_RewardDesc") == "Zone\nbox", `15 min : « Zone\\nbox » de Clément gardé ({show(part(15, "RewardDesc"))})`)
		check(part(20, "RewardDesc") == "×2 Cash for 10 min" and part(20, "F2R_Shadow_RewardDesc") == "×2 Cash for 10 min", `20 min : texte du code, ombre identique ({show(part(20, "F2R_Shadow_RewardDesc"))})`)
		check(part(45, "RewardDesc") == part(45, "F2R_Shadow_RewardDesc"), `45 min : ombre = texte ({show(part(45, "RewardDesc"))})`)
	else
		check(part(15, "RewardDesc") == "Zone box" and part(15, "F2R_Shadow_RewardDesc") == "Zone\nbox", "coupé, le symptôme : « Zone box » sur l'ombre « Zone\\nbox »")
		check(part(20, "RewardDesc") == "×2 Cash for 10 min" and part(20, "F2R_Shadow_RewardDesc") == "×2 Cash\n10 min", "coupé, le symptôme : ombre « ×2 Cash\\n10 min » sous « ×2 Cash for 10 min »")
	end
end

section("jours suivants : l'ombre suit, jusqu'au jour 7")
for day = 1, 6 do
	claimDaily(u)
	advance(1.5)
	if day == 1 then
		check(stateOf(u).DailyClaimed == true, "J1 réclamé")
		check(streak.Text == "Day 7 in 6 days!", `après J1 : « Day 7 in 6 days! » ({streak.Text})`)
		if ON then
			check(streakShadow.Text == streak.Text, `ombre : « {streakShadow.Text} »`)
		end
	end
	days(1)
	advance(1.5)
end
check(stateOf(u).Day == 7, `jour 7 atteint ({stateOf(u).Day})`)
check(streak.Visible == false, "jour 7 : StreakLine cachée")
if ON then
	check(streakShadow.Visible == false, "jour 7 : son ombre cachée aussi")
else
	check(streakShadow.Visible == true, "coupé, le symptôme : l'ombre reste visible sous la StreakLine cachée")
end
check(name(5) == (if ON then "Sledge\nhammer" else "Sledgehammer"), `J5 inchangé au jour 7 ({show(name(5))})`)

section("2. Free Gift : rien de réclamable tant que le serveur n'a rien dit")
giftTab.Activated:Fire()
flush()
advance(1)
check(Controller.GetState().Tab == "Gift" and page.Visible == true, `onglet Free Gift ouvert ({Controller.GetState().Tab})`)
check(u:GetAttribute("GroupGiftClaimed") == nil, "(banc) attribut GroupGiftClaimed absent : profil en chargement côté cadeau")
if ON then
	check(claimButton.Visible == false and pill.Visible == false, `état inconnu : ni CLAIM ni ClaimedPill (CLAIM {tostring(claimButton.Visible)}, pill {tostring(pill.Visible)})`)
else
	check(claimButton.Visible == true, "coupé, le symptôme : CLAIM montré avant la réponse du serveur")
end
u:SetAttribute("GroupGiftClaimed", false)
advance(1)
check(claimButton.Visible == true and pill.Visible == false, "pas pris (false) : CLAIM, pas de ClaimedPill")
u:SetAttribute("GroupGiftClaimed", true)
advance(1)
check(claimButton.Visible == false and pill.Visible == true, "pris (true) : ClaimedPill, plus de CLAIM")

check(not logHas("[RewardsController]", "ERROR"), "aucune erreur du contrôleur")
summary(`scénario rewards1612-{SCENARIO}`)
