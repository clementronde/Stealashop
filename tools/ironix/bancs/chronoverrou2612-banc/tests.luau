-- Banc chronoverrou2612 (voir run.sh). Le serveur est simulé : états du verrou en attributs (LockTrapService), TheftAlert et
-- Wanted par le vrai Net.
local V = Vector2.new
local function carte()
	local gui = new("ScreenGui", { Name = "UI_LockTrap", Enabled = false, ResetOnSpawn = false, IgnoreGuiInset = true })
	local card = new("Frame", { Name = "Counter", AnchorPoint = V(1, 0.5), Position = UDim2.fromScale(0.98, 0.5), Size = UDim2.fromOffset(150, 120) }, gui)
	new("Frame", { Name = "Red", Visible = false, Size = UDim2.fromScale(1, 1) }, card)
	new("Frame", { Name = "Green", Visible = false, Size = UDim2.fromScale(1, 1) }, card)
	new("ImageLabel", { Name = "LockIcon", Visible = false, Size = UDim2.fromScale(0.2, 0.2) }, card)
	local timer = new("TextLabel", { Name = "Timer", Text = "00s", Size = UDim2.fromScale(0.5, 0.4) }, card)
	timer:SetAttribute("OwnerPosition", UDim2.fromScale(0.5, 0.1))
	timer:SetAttribute("ThiefPosition", UDim2.fromScale(0.6, 0.3))
	local message = new("TextLabel", { Name = "Message", Text = "MESSAGE", Size = UDim2.fromScale(1, 0.4) }, card)
	message:SetAttribute("EscapeText", "Smash any <b>window</b>!")
	message:SetAttribute("EscapingText", "They're <b>escaping</b>!")
	local thieves = new("Frame", { Name = "Thieves", Visible = false, Position = UDim2.fromScale(0, 0.6), Size = UDim2.fromScale(1, 0.3) }, card)
	thieves:SetAttribute("MaxHeads", 2)
	local head = new("Frame", { Name = "Template", Visible = true, Size = UDim2.fromScale(0.2, 1) }, thieves)
	new("ImageLabel", { Name = "Avatar", Size = UDim2.fromScale(1, 1) }, head)
	local holding = new("Frame", { Name = "Holding", Visible = false, Size = UDim2.fromScale(1, 1) }, head)
	new("ImageLabel", { Name = "ItemIcon" }, holding)
	new("ImageLabel", { Name = "Cross", Visible = true, AnchorPoint = V(0.5, 0.5), Size = UDim2.fromScale(1, 1) }, head)
	return gui
end
remplace(carte())
-- L-1057 : l'alarme de Clément, en boucle.
new("Sound", { Name = "Heist_Alarm", SoundId = "rbxassetid://9400001", Volume = 0.5, Looped = true }, ReplicatedStorage.Assets.Sounds)
local function alarms() local n = 0 for _, s in SOUNDS_PLAYED do if s.name == "Heist_Alarm" then n += 1 end end return n end
local function ringing() return SoundService:FindFirstChild("Heist_Alarm") ~= nil end
local Counter = PLAYER_GUI.UI_LockTrap.Counter
local HOME = Counter.Position
local NetServer = requireModule(ReplicatedStorage.Shared.Net.Net, "server")
P1:SetAttribute("Cash", 0)
lance({ "HudController", "AnnounceController", "WantedController", "TheftAlertController", "LockTrapController" })
local HudMask = requireModule(UI_FOLDER.HudMask, "client")
local P3 = new("Player", { Name = "Cy", UserId = 56, DisplayName = "Cy" })
P3.Parent = Players
local P4 = new("Player", { Name = "Dan", UserId = 57, DisplayName = "Dan" })
P4.Parent = Players

local function drawn(object)
	local node = object
	while node and node.ClassName ~= "ScreenGui" do
		if node.Visible == false then return false end
		node = node.Parent
	end
	return node ~= nil and node.Enabled == true
end
local function top() return drawn(PLAYER_GUI.UI_TheftAlert.Banner) end
local function posters()
	local n = 0
	for _, row in PLAYER_GUI.UI_Wanted.List:GetChildren() do
		if string.find(row.Name, "^Wanted_") and drawn(row) then n += 1 end
	end
	return n
end
local function heads()
	local list = {}
	for _, row in Counter.Thieves:GetChildren() do
		if string.find(row.Name, "^Head_") then table.insert(list, row) end
	end
	table.sort(list, function(a, b) return a.LayoutOrder < b.LayoutOrder end)
	return list
end
local function card() return drawn(Counter) end
local function part(name) return drawn(Counter:FindFirstChild(name, true)) end
local function announce() return drawn(PLAYER_GUI.UI_Announce.Banner) end
local clock = 0
local function play(seconds, each)
	for _ = 1, math.floor(seconds / IMAGE + 0.5) do
		clock += IMAGE
		step(IMAGE)
		if each then each() end
	end
end
local function lock(player, state, seconds)
	player:SetAttribute("LockTrapEndsAt", if seconds then EPOCH + now() + seconds else nil)
	player:SetAttribute("LockTrapState", state)
end
local function alert(player, item) NetServer.Server.TheftAlert:Fire(P1, true, player, item) end
local function noAlert() NetServer.Server.TheftAlert:Fire(P1, false) end
local function inside(player, on, item) NetServer.Server.Wanted:Fire(P1, player.UserId, player.DisplayName, on, item ~= nil, item) end
local function clear()
	noAlert()
	for _, p in { P2, P3, P4 } do inside(p, false) lock(p, nil) end
	lock(P1, nil)
	play(4)
end
local Theft = C.TheftAlertController
play(2)

if MODE == "alarme" or MODE == "mut-boucle" then
	check(alarms() == 0, "pas de verrou : pas d'alarme")
	lock(P1, "Hunt", 6)
	play(0.4)
	check(alarms() == 1 and ringing(), `propriétaire : l'alarme au début du décompte ({alarms()})`)
	play(5)
	check(alarms() == 1 and ringing(), "une seule fois, tant que le décompte dure")
	lock(P1, "Escaping")
	play(0.4)
	check(not ringing(), "décompte fini : l'alarme se tait")
	lock(P1, nil)
	play(2)
	lock(P1, "Trapped", 15)
	play(0.4)
	check(alarms() == 2 and ringing(), "enfermé : l'alarme aussi")
	lock(P1, nil)
	play(0.4)
	check(alarms() == 2 and not ringing(), "sorti : l'alarme se tait")
	lock(P1, "Escape")
	play(1)
	check(alarms() == 2, "verrou relancé, sortie déjà ouverte : pas d'alarme")
	summary()
	return
end

if MODE == "coupe" then
	inside(P2, true) alert(P2, nil)
	play(1)
	lock(P2, "Trapped", 15) lock(P1, "Hunt", 15)
	local missing = 0
	play(0.3)
	play(5, function() if not top() then missing += 1 end end)
	check(missing == 0 and posters() == 1, `LockChase coupé : l'alerte et l'affiche restent ({missing})`)
	check(C.LockTrapController.Counter() == nil and not C.LockTrapController.Counting(), "la carte n'est pas lue, aucune annonce retenue")
	check(not HudMask.IsActive(), "aucun masque")
	check(#heads() == 0, "aucune tête")
	summary()
	return
end

-- 1. Propriétaire, alerte déjà là
inside(P2, true) inside(P3, true) inside(P4, true)
alert(P2, nil) alert(P3, nil)
play(1)
check(top() and posters() == 3 and not card(), "avant le verrou : l'alerte et ses affiches, pas de carte")
C.AnnounceController.Push("Bob GOT Crown", "MYTHIC", nil, "x", 3)
play(1)
check(not announce(), "alerte à l'écran : l'annonce attend (comme avant)")
for _, p in { P2, P3, P4 } do lock(p, "Trapped", 15) end
lock(P1, "Hunt", 15)
local start, wrong, up, off, said, texts = clock, {}, 0, 0, 0, {}
play(0.24)
play(14.5, function()
	local left = 15 - (clock - start)
	local text = Counter.Timer.Text
	local a, b = `{math.ceil(left - 1e-6)}s`, `{math.ceil(left + 0.2 + IMAGE - 1e-6)}s`
	if text ~= a and text ~= b then table.insert(wrong, `{text} au lieu de {a}`) end
	if texts[#texts] ~= text then table.insert(texts, text) end
	if top() or posters() > 0 then up += 1 end
	if not card() then off += 1 end
	if announce() then said += 1 end
	if clock - start > 5 and clock - start < 5 + IMAGE then
		alert(P3, ITEM.Id) inside(P3, true, ITEM.Id)
	end
end)
check(#wrong == 0 and texts[1] == "15s" and #texts >= 14, `les secondes, justes à chaque image ({table.concat(wrong, ", ", 1, math.min(3, #wrong))} ; {#texts} textes)`)
check(up == 0, `ni alerte, ni affiche en haut pendant le décompte ({up} images)`)
check(off == 0, `la carte reste à droite ({off})`)
check(said == 0, `aucune annonce pendant le décompte ({said})`)
check(Counter.Message.Text == "", "Message vide pendant le décompte")
check(part("Thieves") and not part("LockIcon") and not part("Red") and not part("Green"), "propriétaire : les têtes, ni cadenas, ni rouge, ni vert")
check(Counter.Timer.Position == UDim2.fromScale(0.5, 0.1), "Timer à OwnerPosition")
check(Counter.Position == HOME, "la carte n'est jamais déplacée")
check(Theft.GetState().Active and Theft.IsShown(), "l'alerte continue dessous (surbrillance, batte)")
local list = heads()
if #list < 2 then check(false, `deux têtes au plus, le porteur d'abord ({#list})`) summary() return end
check(#list == 2 and list[1].Name == "Head_56" and list[1].Holding.Visible and not list[2].Holding.Visible, `deux têtes au plus (MaxHeads), le porteur d'abord ({#list})`)
check(Counter.Thieves.Template.Visible == false and not list[1].Cross.Visible, "modèle caché, pas de croix")
P2:SetAttribute("BatStun", 1)
noAlert() alert(P3, ITEM.Id) -- frappé : le serveur ne l'annonce plus (TheftAlertService réannonce les autres)
inside(P2, false)
play(0.3)
list = heads()
check(list[2] ~= nil and list[2].Name == "Head_55" and list[2].Cross.Visible, "frappé : sa croix")
lock(P2, nil)
play(2)
list = heads()
check(#list == 2 and list[2].Name == "Head_57", "puis sa tête part, le suivant prend la place")

-- 2. Fin du décompte, puis un voleur dehors avec l'objet
lock(P3, "Escape") lock(P4, "Escape") lock(P1, "Escaping")
play(0.3)
lock(P1, "Chase")
play(0.3)
check(card() and Counter.Timer.Text == "" and Counter.Message.Text == "They're <b>escaping</b>!" and part("Red") and not part("Green"), `fin : son texte, en rouge ({Counter.Message.Text})`)
check(not top(), "tant qu'ils sont dedans, l'alerte attend")
lock(P3, nil) inside(P3, false, ITEM.Id)
play(0.3)
check(top() and not card(), "dehors avec l'objet : l'alerte rouge revient, la carte s'en va")
local gone = 0
play(3, function() if not top() then gone += 1 end end)
check(gone == 0, `et elle reste ({gone})`)
clear()
check(not top() and not card() and not HudMask.IsActive(), "tout est rendu, plus aucun masque")
play(6)

-- 3. Alerte finie pendant le masque : elle ne revient pas, même une image
inside(P2, true) alert(P2, nil)
play(1)
lock(P2, "Trapped", 15) lock(P1, "Hunt", 15)
play(4)
P2:SetAttribute("BatStun", 2)
noAlert() inside(P2, false) lock(P2, nil)
play(1)
lock(P1, nil)
local flash = 0
play(2, function() if top() then flash += 1 end end)
check(flash == 0, `voleur frappé : l'alerte finie ne revient pas ({flash} images)`)
clear()

-- 4. Alerte arrivée pendant le masque, vol qui continue après la fin de l'état
inside(P2, true)
lock(P2, "Trapped", 15) lock(P1, "Hunt", 15)
play(1)
alert(P2, ITEM.Id) inside(P2, true, ITEM.Id)
local early = 0
play(5, function() if top() then early += 1 end end)
check(early == 0 and card(), `alerte arrivée pendant le décompte : cachée ({early})`)
lock(P1, nil)
play(0.4)
check(top() and not card(), "verrou fini, vol en cours : l'alerte revient")
clear()

-- 5. Personne ne sort : la carte s'en va avec le HUD allégé
inside(P2, true) alert(P2, nil)
lock(P2, "Trapped", 5) lock(P1, "Hunt", 5)
play(5)
lock(P2, "Escape") lock(P1, "Escaping")
play(9)
check(card() and not top(), "9 s après le décompte : la carte")
play(1.6)
check(not card() and top() and not HudMask.IsActive(), "10 s après : HUD rendu, la carte lui laisse la place, l'alerte revient")
clear()

-- 6. Voleur enfermé
C.AnnounceController.Push("Eve GOT Crown", "MYTHIC", nil, "x", 3)
play(1)
check(announce(), "une annonce est à l'écran")
lock(P1, "Trapped", 15)
play(1.2)
check(not announce(), "le décompte commence : elle s'en va")
C.AnnounceController.Push("Dan GOT Crown", "MYTHIC", nil, "x", 3)
said = 0
play(5, function() if announce() then said += 1 end end)
check(said == 0, "la suivante attend")
check(card() and part("LockIcon") and not part("Thieves") and not part("Red") and not part("Green") and Counter.Message.Text == "", "voleur : cadenas et secondes, rien d'autre")
check(Counter.Timer.Position == UDim2.fromScale(0.6, 0.3) and Counter.Timer.Text == "9s", `Timer à ThiefPosition ({Counter.Timer.Text})`)
alert(P2, nil)
play(1)
check(top() and card(), "sa propre boutique braquée : son alerte reste prioritaire")
noAlert()
play(1)
lock(P1, "Escape")
play(0.3)
check(part("Green") and not part("LockIcon") and Counter.Message.Text == "Smash any <b>window</b>!" and Counter.Timer.Text == "", "sa sortie : vert, son texte")
said = 0
play(3, function() if announce() then said += 1 end end)
check(said > 0, `l'annonce qui attendait passe ({said} images)`)
lock(P1, nil)
play(0.4)
check(not card() and not HudMask.IsActive(), "sorti : tout est rendu")
play(12)
lock(P1, "Escape")
play(0.4)
check(card(), "verrou relancé, sortie déjà ouverte : son texte se voit")
lock(P1, nil)
play(1)
check(alarms() == 0, `écran de duel allumé : pas d'alarme en plus ({alarms()})`)
for _, l in LOG do
	if l.kind == "WARN" and not string.find(l.text, "NightCountdown", 1, true) then check(false, `avertissement : {l.text}`) end
end
summary()
