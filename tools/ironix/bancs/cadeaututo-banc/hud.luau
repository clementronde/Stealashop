---------------------------------------------------------------- cadeaututo, partie HUD (voir run.sh) ; téléphone 844 × 390
-- Commence là où annonces2512/tests.luau pose ses aides (watch, seen, party, ACT, pill, pillRect, icons…).
taskLib.spawn(requireModule(C.UnboxController, "client").Start)
local Reward = requireModule(UI_FOLDER.TutoReward, "client")
local KEY = "Gift_Z3_Hoverboard"
local pop = EVENT_TOP.StartEvent.Pop
local function cadeau(uid, reste, new_)
	P1:SetAttribute("TutoGift", if uid then string.format("%s|%.3f|%s", uid, EPOCH + now() + reste, new_ or "") else nil)
end
local function pose(uid, owner, reste) -- UnboxService : un objet sous antivol au sol
	local model = new("Model", { Name = "FloorItem" })
	new("Part", { Name = "Root", Size = Vector3.new(2, 2, 2), CFrame = CFrame.new(0, 3, 0) }, model)
	for k, v in { ItemUid = uid, ItemId = "Z3_Hoverboard", OwnerUserId = owner, UnlockAt = EPOCH + now() + reste } do model:SetAttribute(k, v) end
	model.Parent = Workspace
	addTag(model, "FloorItem")
	return model
end
local function etiquette(model) return model:FindFirstChild("BB_AntiTheft", true).RewardLabel.Visible end
local function annonce() return EVENT_TOP.StartEvent.Visible and pop.EventTitle.Text == "HOVERBOARD UNLOCKED!" end
function SANS_SONS() for i = #LOG, 1, -1 do if string.find(LOG[i].text, "sons à venir", 1, true) then table.remove(LOG, i) end end end -- pas de sons dans ce faux jeu
local function attend(secondes, test) -- s avant que test() soit vrai ; nil : jamais
	for i = 1, math.floor(secondes / IMAGE + 0.5) do
		step(IMAGE)
		if test() then return i * IMAGE end
	end
	return nil
end

if not ON then
	cadeau("a", 20, "New")
	local mien = pose("a", P1.UserId, 20)
	watch(3)
	check(icons() == "" and not etiquette(mien), `coupé : ni case, ni étiquette ({icons()})`)
	check(attend(30, annonce) == nil, "coupé : aucune annonce au déblocage")
	SANS_SONS() noErrors() summary()
	return
end

print("== l'écran, puis l'image vole vers la case")
cadeau("a", 180, "New")
local mien, autre = pose("a", P1.UserId, 180), pose("b", 55, 180)
local vole = pose("c", P1.UserId, 180) -- un autre Hoverboard à lui, volé à un joueur
watch(2)
check(icons() == "", `donné : pas de case avant l'écran ({icons()})`)
for _ = 1, 10 do Reward.Update("TutorialGift", 0) step(IMAGE) end
watch(1)
check(OBJ.Reward.Enabled and icons() == "", `écran ouvert : pas de case ({icons()})`)
check(OBJ.Reward.Stage.UnlockHint.Text == "Unlocks in 3 minutes!", OBJ.Reward.Stage.UnlockHint.Text)
watch(1.5)
local grand = drawn(OBJ.Reward.Stage.Item)
OBJ.Reward.Stage.OkButton.Activated:Fire({}, 1)
local debut = attend(1, function() return flying() ~= nil end)
check(debut and debut < 0.3 and not OBJ.Reward.Enabled, `fermé : l'image part ({debut} s)`)
local copie = flying()
local premier = drawn(copie)
check(copie.Image == "rbxassetid://objet" and near(premier[1], grand[1], 15) and near(premier[2], grand[2], 15), `depuis sa place à l'écran ({say(premier)} ; {say(grand)})`)
local dernier = nil
local arrive = attend(2, function() if flying() then dernier = drawn(flying()) end return flying() == nil end)
watch(0.4)
local icone, temps = pillRect(KEY)
check(arrive and near(arrive, 0.55, 0.08), `0,55 s de vol, comme une annonce ({arrive})`)
check(icone and near((dernier[1] + dernier[3]) / 2, (icone[1] + icone[3]) / 2, 25) and dernier[3] - dernier[1] < 80, `jusqu'à la case ({say(dernier)} ; {say(icone)})`)
check(icons() == KEY and pill(KEY).Icon.Image == "rbxassetid://hoverboard" and temps ~= nil, `la case et son temps ({icons()})`)
local cadenas = pill(KEY):FindFirstChild("Lock")
check(cadenas and cadenas.Visible and cadenas.Image == "rbxassetid://cadenas" and cadenas.Position.X.Scale == 0.82 and cadenas.Size.Y.Scale == 0.42, "le cadenas de Clément, tel quel")
check(pill(KEY).TimeLabel.Text == "2:54" or pill(KEY).TimeLabel.Text == "2:53" or pill(KEY).TimeLabel.Text == "2:55", pill(KEY).TimeLabel.Text)
pill(KEY).Hit.Activated:Fire()
local bulle = pill(KEY).Bubble
check(bulle.Visible and bulle.BubbleName.Text == "Your reward" and bulle.BubbleLine.Text == "Hoverboard" and bulle.BubbleTimer.Text == pill(KEY).TimeLabel.Text .. " LEFT", `sa bulle ({bulle.BubbleName.Text}, {bulle.BubbleLine.Text}, {bulle.BubbleTimer.Text})`)
pill(KEY).Hit.Activated:Fire()

print("== au-dessus de l'objet")
check(etiquette(mien), "« Your reward » au-dessus du sien")
check(not etiquette(autre), "pas au-dessus de celui d'un autre joueur")
check(not etiquette(vole), "pas au-dessus d'un autre Hoverboard à lui")

print("== un événement garde la droite")
party("Disco", 60)
watch(8)
local disco = pillRect("Theme_Disco")
icone = pillRect(KEY)
check(icons() == "Theme_Disco " .. KEY and icone and disco and near(icone[3], disco[1] - 6, 0.7), `à sa gauche ({icons()} ; {say(icone)} ; {say(disco)})`)
P1:SetAttribute("CashX2Until", EPOCH + now() + 500)
watch(1.2)
check(string.sub(icons(), 1, #KEY + 12) == "Theme_Disco " .. KEY, `un boost du joueur passe après ({icons()})`)
P1:SetAttribute("CashX2Until", nil)
party(nil)
watch(2)
check(icons() == KEY, `événement fini : la case reste ({icons()})`)

print("== Open Now, poursuite, déblocage")
cadeau("a", 60, "New")
watch(1.2) -- son temps s'écrit une fois par seconde
check(pill(KEY).TimeLabel.Text == "1:00" or pill(KEY).TimeLabel.Text == "0:59", `Open Now avance l'heure ({pill(KEY).TimeLabel.Text})`)
ACT.Run.on()
cadeau("a", 1, "New") mien:SetAttribute("UnlockAt", EPOCH + now() + 1)
watch(3)
check(icons() == "", `déblocage : la case part ({icons()})`)
check(not etiquette(mien) and mien:FindFirstChild("BB_AntiTheft", true).TimeLabel.Text == "UNLOCKED!", "« Your reward » caché à UNLOCKED!")
check(attend(8, annonce) == nil, "poursuivi : pas d'annonce")
ACT.Run.off()
local vu = attend(5, annonce)
check(vu ~= nil, `poursuite finie : l'annonce ({vu})`)
watch(1)
check(pop.ActionText.Text == "Display it now!" and pop.ActionText.Visible and pop.EventTitle.Look.Color == "annonce:Gift", pop.ActionText.Text)
local gain = pop.BoostList.Boost_Cash
check(gain.Pop.FactorLabel.Text == "+$6.2K/s" and gain.Pop.Icon.Image == "icone:Boost_Cash", `le billet et le gain ({gain.Pop.FactorLabel.Text})`)
check(gain.Size.X.Offset == 104 and pop.BoostList.Size.X.Offset == 104 and EVENT_TOP.StartEvent.Size.X.Offset == 483, `largeurs ({gain.Size.X.Offset}, {EVENT_TOP.StartEvent.Size.X.Offset})`)
local vola = false
local fin = attend(9, function() vola = vola or flying() ~= nil return not EVENT_TOP.StartEvent.Visible end)
check(fin and near(fin, 5.4, 0.7) and not vola and icons() == "", `6 s, puis elle remonte, sans voler ({fin})`)
check(attend(20, annonce) == nil, "une seule fois")
cadeau(nil)

print("== déjà exposé, ou vendu, avant l'annonce ; fenêtre ouverte ; objet porté")
cadeau("d", 2)
watch(0.5)
check(icons() == KEY, `retour en jeu : la case tout de suite ({icons()})`)
ACT.Run.on()
watch(3)
cadeau(nil)
ACT.Run.off()
check(attend(10, annonce) == nil and icons() == "", "exposé ou vendu pendant la poursuite : rien")
cadeau("e", 2)
watch(0.5)
local menu = new("ScreenGui", { Name = "UI_Menu", Enabled = true }, PLAYER_GUI)
menu:SetAttribute("ScreenGroup", "Menu")
check(attend(8, annonce) == nil, "fenêtre ouverte : elle attend")
menu.Enabled = false
P1:SetAttribute("Carrying", "Common")
check(attend(5, annonce) == nil, "objet porté : elle attend")
P1:SetAttribute("Carrying", nil)
check(attend(5, annonce) ~= nil, "les mains libres : la voilà")
watch(8)
cadeau(nil)
cadeau("f", -3)
check(attend(8, annonce) == nil and icons() == "", "déjà déverrouillé en arrivant : rien")
cadeau(nil)

print("== écran interrompu par une poursuite : pas de vol, la case se montre")
Reward.Update(nil, 0) -- un autre joueur : l'écran repart de zéro
cadeau("g", 100, "New")
for _ = 1, 10 do Reward.Update("TutorialGift", 0) step(IMAGE) end
watch(1)
check(OBJ.Reward.Enabled and icons() == "", "écran ouvert")
ACT.Run.on()
check(attend(3, function() return flying() ~= nil end) == nil and not OBJ.Reward.Enabled and icons() == KEY, `sans vol ({icons()})`)
ACT.Run.off()
cadeau(nil)
watch(1.2)
check(icons() == "", "exposé avant l'heure : la case part")
SANS_SONS()
noErrors()
summary()
