-- Banc dixminutes, partie écran (voir run.sh) : vrais TutorialV4Controller et TreadmillGoalController, sur le faux Roblox de
-- tutocourt2212, rejouant image par image les parties du serveur (SCENES). Attendus écrits à la main.
local GUIDE = PASSE == "on" or PASSE == "guide"
local FIXES = PASSE == "on" or PASSE == "fixes"
IS.LayerCollector.BillboardGui = true
IS.UIScale = { UIScale = true }
function Inst:Clone()
	local copy = new(self.ClassName, self.Name)
	for k, v in self do
		if k ~= "Children" and k ~= "Attributes" and k ~= "_parent" and k ~= "Name" and k ~= "ClassName" then rawset(copy, k, v) end
	end
	copy.Attributes = table.clone(self.Attributes)
	for _, c in self.Children do c:Clone().Parent = copy end
	return copy
end
do
	local make = Instance.new
	Instance = { new = function(class) local o = make(class) if class == "UIScale" then o.Scale = 1 end return o end }
end

-- Voisins ajoutés au monde de tutocourt2212 : modèle BB_TreadmillGoal, glissements immédiats, HudMask et inventaire notés.
local masks, held, inventory = {}, {}, {}
local chased = { on = false }
do
	local base = world
	world = function(gameId, player, stubs, services)
		local C = "client/Controllers/"
		local mask = { active = false }
		stubs[C .. "UI/HudMask"] = {
			Push = function(key, spec) mask.active = true masks[#masks + 1] = { key = key, spec = spec } end,
			Pop = function(key) mask.active = false masks[#masks + 1] = { key = key } end,
			IsActive = function() return mask.active end,
		}
		stubs[C .. "ChaseController"] = { IsChased = function() return chased.on end }
		stubs[C .. "HeistController"] = { InHeist = function() return player:GetAttribute("StealthStore") ~= nil end }
		stubs[C .. "InventoryController"] = {
			GetState = function() return {} end,
			GetInventory = function() return { Items = inventory } end,
			GetHeldItem = function() return held[#held] end,
			HoldItem = function(uid) held[#held + 1] = uid return true end,
		}
		services.TweenService = { Create = function(_, object, _, goal)
			local done = {}
			return { Completed = signal(done), Cancel = function() end, Play = function()
				for k, v in goal do object[k] = v end
				for _, fn in done do fn(Enum.PlaybackState.Completed) end
			end }
		end }
		-- 23/12 : l'écran entier, lu par la place du cadre du HUD (TreadmillGoalController.hudTop) : barre de Roblox de 58 px au-dessus.
		if services.GuiService then
			services.GuiService.GetInsetArea = function() return { Min = vec(0, -58), Max = vec(1920, 1022), Width = 1920, Height = 1080 } end
		end
		local w = base(gameId, player, stubs, services)
		local bb = new("BillboardGui", "BB_TreadmillGoal", { Size = dim(0, 260, 0, 110) })
		bb:Add(new("TextLabel", "Title", { Text = "" }))
		local panel = bb:Add(new("Frame", "Panel", { Visible = true }))
		panel:Add(new("TextLabel", "Goal", { Text = "" }))
		panel:Add(new("TextLabel", "Hint", { Text = "SPEED REQUIRED", Visible = true }))
		local bar = panel:Add(new("Frame", "Progress", { Visible = true }))
		bar:Add(new("Frame", "Fill", { Size = dim(1, 0, 1, 0) }))
		bar:Add(new("TextLabel", "Label", { Text = "" }))
		local assets = new("Folder", "Assets")
		assets:Add(bb)
		services.ReplicatedStorage.FindFirstChild = function(_, name) return if name == "Assets" then assets elseif name == "Shared" then services.ReplicatedStorage.Shared else nil end
		return w
	end
end

local function ecran()
	local t = game1({ input = "Touch" })
	local gui = t.player:FindFirstChildOfClass("PlayerGui")
	gui:Add(new("ScreenGui", "UI_HUD", { Enabled = true }))
	local goal = t.w.req("client/Controllers/TreadmillGoalController")
	local due = 0
	local image = t.play
	function t.play(seconds)
		for _ = 1, math.floor(seconds / 0.1 + 0.5) do
			if clock >= due then due = clock + 0.25 goal.Refresh() end
			image(0.1)
		end
	end
	-- Ce qui est écrit : la consigne du tuto, et le panneau de vitesse (Title + SPEED REQUIRED).
	function t.board()
		local frame = gui:FindFirstChild("NextZoneGoal", true)
		if frame == nil or not frame.Visible then return nil end
		return `{frame:FindFirstChild("Title", true).Text}, {frame:FindFirstChild("Hint", true).Text}`
	end
	t.gui = gui
	return t
end
local function pose(t, f, home)
	t.s.tuto = { Step = f.step, Hint = f.hint, Target = f.target, Have = f.have, Need = f.need }
	local a = t.player.Attributes
	a.TutorialStep, a.TutoAfter, a.TutoAfterTarget, a.TutoAfterTell = f.step, f.key, f.ktarget, f.tell
	a.TrainingMachine = if f.machine then "Treadmill" else nil
	a.ShownSpeed, a.StealthStore, a.Cash = f.speed, f.store, f.cash
	a.Carrying = if f.carry then "Common" else nil
	t.root.Position = f.pos
	t.player.Character = if f.mort then nil else t.root.Parent
	t.pad.Parent:FindFirstChild("Bounds").Position = home
	t.pad.Parent:FindFirstChild("Bounds").CFrame = CFrame.new(home)
end
local function net(text)
	text = string.gsub(text, "<[^>]+>", "")
	return (string.gsub(text, "\n", " / "))
end

-- Rejoue une partie ; rend la liste { t, texte } par demi-seconde, et ce qu'il faut vérifier.
local function rejoue(nom)
	local scene = SCENES[nom]
	local t = ecran()
	local home = scene[1].pos
	local out = { lignes = {}, deux = 0, erreurs = 0, vus = {}, dures = {} }
	local fini
	for i = #scene, 1, -1 do
		local f = scene[i]
		if f.step > 0 or f.key then fini = f.t break end
	end
	out.fini = fini
	local parti = false
	for _, f in scene do
		if f.attach then parti = true continue end
		if parti then parti = false out.erreurs += #t.w.warns t = ecran() end
		pose(t, f, home)
		t.play(0.5)
		local texte, panneau = net(t.now()), t.board()
		if PASSE == "off" then -- comparé à l'arbre de départ (BASE)
			local e = t.controller.GetState()
			print(`VU|{nom}|{f.t}|{texte}|{tostring(panneau)}|{tostring(e.Sub)}|{tostring(e.Mask)}|{tostring(e.Gui)}|{tostring(e.Demo)}|{tostring(e.Edge)}`)
		end
		if texte ~= "" and panneau then out.deux += 1 out.quoi = `{f.t} s : {texte} + {panneau}` end
		local lu = if texte ~= "" then texte elseif panneau and (f.machine or string.find(panneau, "OPEN")) then "[tapis] " .. panneau else ""
		table.insert(out.lignes, { t = f.t, texte = lu, f = f })
		if lu ~= "" and not out.vus[lu] then out.vus[lu] = f.t end
		out.dures[lu] = (out.dures[lu] or 0) + 0.5
	end
	out.erreurs += #t.w.warns
	out.premiere = t.w.warns[1]
	return out
end
-- Plus long moment sans consigne, vivant et connecté, jusqu'à la zone 2 et la dernière consigne du serveur (en zone 2, avant que
-- le Hoverboard se déverrouille, il joue librement).
local function trou(out)
	local long, depuis, ou, zone2 = 0, 0, 0, false
	for _, l in out.lignes do
		if l.t > out.fini then break end
		zone2 = zone2 or l.f.pos.X > 101
		if zone2 then depuis = 0 continue end
		if l.texte == "" and not l.f.mort then depuis += 0.5 if depuis > long then long, ou = depuis, l.t end else depuis = 0 end
	end
	return long, ou
end
local function tours(out)
	local suite, liste = {}, {}
	for _, l in out.lignes do
		local cle = string.gsub(l.texte, "[%d%.,]+[KM]?", "#")
		if cle == "" then continue end
		if #suite == 0 or suite[#suite].cle ~= cle then table.insert(suite, { cle = cle, t = l.t, n = 0 }) end
		suite[#suite].n += 0.5
	end
	for i = 1, #suite - 3 do
		if suite[i].cle == suite[i + 2].cle and suite[i + 1].cle == suite[i + 3].cle and suite[i + 1].n < 10 and suite[i + 2].n < 10 then table.insert(liste, `{suite[i].t} s : {suite[i].cle} / {suite[i + 1].cle}`) end
	end
	return liste
end
local function vu(out, motif) for texte, quand in out.vus do if string.find(texte, motif, 1, true) then return quand end end return nil end

local noms = {}
for nom in SCENES do table.insert(noms, nom) end
table.sort(noms)
check(#noms >= 10, `{#noms} parties reçues du serveur`)
for _, nom in noms do
	local out = rejoue(nom)
	if nom == "trajet" or nom == VOIR then
		for _, l in out.lignes do -- LISTE=1 : une ligne par seconde
			if l.t % 1 == 0 then print(`LISTE {string.format("%2d:%02d", l.t // 60, l.t % 60)}  {if l.texte == "" then "(rien)" else l.texte}`) end
		end
	end
	check(out.erreurs == 0, `{nom} : aucune erreur ({tostring(out.premiere)})`)
	if FIXES and GUIDE then
		local long, ou = trou(out)
		check(long <= 10, `{nom} : jamais plus de 10 s sans consigne jusqu'à la zone 2 (plus long {long} s, vers {ou} s)`)
		check(#tours(out) == 0, `{nom} : aucune alternance ({table.concat(tours(out), " ; ")})`)
		check(out.deux == 0, `{nom} : une seule consigne à la fois ({out.deux} demi-secondes avec deux, {tostring(out.quoi)})`)
	end
	if nom == "trajet" then
		check((vu(out, "UNLOCKS IN 3 MIN") ~= nil) == FIXES, "trajet : UNLOCKS IN 3 MIN écrit seulement avec les corrections")
		check((vu(out, "YOUR SHOP EARNS OFFLINE, UP TO 2H!") ~= nil) == GUIDE, "trajet : gains hors ligne annoncés")
		check((vu(out, "COME BACK TOMORROW FOR A FREE GIFT!") ~= nil) == GUIDE, "trajet : cadeau du lendemain annoncé")
		if GUIDE then
			for _, message in { "YOUR SHOP EARNS OFFLINE, UP TO 2H!", "COME BACK TOMORROW FOR A FREE GIFT!" } do
				local dure = out.dures[message] or 0
				check(dure >= 4.5 and dure <= 6, `trajet : « {message} » 5 s ({dure})`)
			end
			local expose = vu(out, "DISPLAY YOUR HOVERBOARD!")
			check(expose ~= nil and vu(out, "YOUR SHOP EARNS") > expose, "trajet : les messages après le Hoverboard exposé, jamais avant")
			check(vu(out, "GO TO ZONE 2!") ~= nil, "trajet : GO TO ZONE 2!")
			local apres = 0
			for _, l in out.lignes do if l.t > out.fini + 16 and not string.find(l.texte, "^%[tapis%]") and l.texte ~= "" then apres += 1 end end
			check(apres == 0, "trajet : plus rien après la zone 2")
		end
	end
end

print("== masque du HUD au second vol")
do
	local t = ecran()
	masks = {}
	t.s.tuto = { Step = 7, Target = vec(60, 0, 0), Have = 1, Need = 110 } t.play(1)
	t.s.tuto = { Step = 10, Hint = "StealAnother", Target = vec(60, 0, 0) } t.play(1)
	local dernier = masks[#masks].spec
	check((table.find(dernier.HideScreens, "UI_HUD") == nil) == FIXES, "second vol : UI_HUD visible seulement avec les corrections")
	if FIXES then
		local parts = table.concat((dernier.HideParts or {}).UI_HUD or {}, " ")
		check(parts == "AdminButton LeftRail LeftRailTouch RightRail RightRailTouch", `second vol : ADMIN et colonnes toujours cachés ({parts})`)
		check(table.find(dernier.HideScreens, "UI_RobuxShop") ~= nil and table.find(dernier.HideScreens, "UI_Rewards") ~= nil, "second vol : boutique Robux et récompenses toujours cachées")
	end
	t.s.tuto = { Step = 0 } t.play(1)
	check(masks[#masks].spec == nil, "fin du tuto : masque retiré")
end

if GUIDE then
	print("== jamais par-dessus autre chose ; objet mis en main")
	local function apres(key, target)
		local t = ecran()
		t.s.tuto = { Step = 0 }
		t.player.Attributes.TutoAfter, t.player.Attributes.TutoAfterTarget, t.player.Attributes.ShownSpeed = key, target, 100
		t.play(2)
		return t
	end
	local t = apres("Train", vec(20, 0, 0))
	check(t.now() == "RUN ON THE TREADMILL", `départ : la consigne ({t.now()})`)
	local a = t.player.Attributes
	for nom, geste in {
		["objet porté"] = function(oui) a.Carrying = if oui then "Rare" else nil end,
		["ouverture protégée"] = function(oui) a.RevealProtected = if oui then true else nil end,
		["dans un magasin"] = function(oui) a.StealthStore = if oui then "STORE_Z1_Kiosque" else nil end,
		["poursuite"] = function(oui) chased.on = oui end,
		["mort"] = function(oui) t.player.Character = if oui then nil else t.root.Parent end,
		["Starter Pack ouvert, sans ScreenGroup"] = function(oui) if oui then t.gui:Add(new("ScreenGui", "UI_StarterPack", { Enabled = true })) else t.gui:FindFirstChild("UI_StarterPack"):Destroy() end end,
		["fenêtre ouverte"] = function(oui) if oui then t.gui:Add(new("ScreenGui", "UI_Index", { Enabled = true, Attributes = { ScreenGroup = "Windows" } })) else t.gui:FindFirstChild("UI_Index"):Destroy() end end,
	} do
		geste(true) t.play(1)
		check(t.now() == "", `{nom} : consigne cachée ({t.now()})`)
		geste(false) t.play(1)
		check(t.now() == "RUN ON THE TREADMILL", `{nom} : fini, elle revient ({t.now()})`)
	end
	a.TutoAfter, a.TutoAfterTarget = nil, nil t.play(1)
	check(t.now() == "", "clé retirée : plus rien")
	-- La clé change deux fois en moins de Settle : rien ne clignote.
	t = apres("Train", vec(20, 0, 0))
	local avant = #t.texts
	t.player.Attributes.TutoAfter = "GoZone" t.play(0.2) t.player.Attributes.TutoAfter = "Train" t.play(1)
	local go = false
	for i = avant + 1, #t.texts do go = go or string.find(t.texts[i], "ZONE") ~= nil end
	check(not go, "un état passager de 0,2 s ne s'affiche pas")
	-- Zone 2 ouverte sur le tapis : « ZONE 2 OPEN » d'abord, puis GO TO ZONE 2.
	t = apres(nil, nil)
	t.player.Attributes.TrainingMachine = "Treadmill" t.player.Attributes.ShownSpeed = 2990 t.play(1)
	t.player.Attributes.ShownSpeed = 3000 t.player.Attributes.TutoAfter = "GoZoneJump" t.play(2)
	check(string.find(t.board() or "", "ZONE 2 OPEN") ~= nil and t.now() == "", `3 000 de Speed : ZONE 2 OPEN seul ({tostring(t.board())} | {t.now()})`)
	t.play(3)
	check(t.now() == "JUMP OFF, GO TO ZONE 2!" and t.board() == nil, `puis JUMP OFF, GO TO ZONE 2! seul ({tostring(t.board())} | {t.now()})`)
	-- Le Hoverboard libre passe en main près du présentoir, une fois par approche.
	inventory = { { ItemId = "Z1_HotDog", Uid = "autre" }, { ItemId = "Z3_Hoverboard", Uid = "hover" } }
	held = {}
	t = apres("DisplayGift", vec(100, 0, 0))
	check(#held == 0, "loin du présentoir : rien en main")
	t.root.Position = vec(95, 0, 0) t.play(1)
	check(#held == 1 and held[1] == "hover", `à 5 studs : le Hoverboard en main ({tostring(held[1])})`)
	held = { "bat" } t.play(3)
	check(#held == 1, "il reprend sa batte : pas remis de force")
	t.root.Position = vec(0, 0, 0) t.play(1) t.root.Position = vec(95, 0, 0) t.play(1)
	check(#held == 2, "nouvelle approche : remis en main")
	inventory, held = {}, {}
	-- Les textes neufs : 8 mots au plus, majuscules, sans clé oubliée.
	local after = t.w.req("shared/Config/Tutorial").After
	local textes = 0
	local liste = table.clone(after.Tell)
	for _, texte in after.Texts do table.insert(liste, texte) end
	for _, texte in liste do
		textes += 1
		local fini = string.gsub(string.gsub(string.gsub(texte, "{name}", "HOVERBOARD"), "{zone}", "2"), "{hours}", "2")
		local mots = 0
		for _ in string.gmatch(fini, "%S+") do mots += 1 end
		check(mots <= 8 and fini == string.upper(fini) and not string.find(fini, "[{}]"), `« {fini} » : {mots} mots`)
	end
	check(textes == 10, `10 textes neufs ({textes})`)
else
	local t = ecran()
	t.s.tuto = { Step = 0 }
	t.player.Attributes.TutoAfter, t.player.Attributes.TutoAfterTell = "Train", true
	t.play(3)
	check(t.now() == "", "coupé : l'attribut ne fait rien")
end
print(`{checks} vérification(s), {fails} échec(s)`)
