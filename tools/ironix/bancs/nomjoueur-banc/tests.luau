-- Banc nomjoueur : voir run.sh. Chaque cas décrit ce qu'un joueur voit au-dessus d'une tête : le nom du studio (étiquette BB_PlayerTag
-- allumée, sur la tête, au bon nom et à la bonne police) ou celui de Roblox (Humanoid dont DisplayDistanceType n'est pas None).

local PTC = "client/Controllers/PlayerTitleController"
local MUTANTS = {
	["mut-ajout"] = { "character.ChildAdded:Connect(changed)", "character.ChildAdded:Connect(function() end)" },
	["mut-retrait"] = { "character.ChildRemoved:Connect(changed)", "character.ChildRemoved:Connect(function() end)" },
	["mut-retour"] = { "if character.Parent ~= nil then", "if false then" },
	["mut-garde"] = { "and head and head:FindFirstChild(Titles.Billboard) then", "and false then" },
	["mut-deguise"] = { "if player:GetAttribute(Disguise.Attributes.Zone) ~= nil then", "if false then" },
	["mut-fin"] = { "{ Titles.EquippedAttribute, Disguise.Attributes.Zone }", "{ Titles.EquippedAttribute }" },
	["mut-differe"] = { "child:IsA(\"Humanoid\") then\n\t\t\ttask.defer(refresh, player)", "child:IsA(\"Humanoid\") then\n\t\t\trefresh(player)" },
	["mut-liens"] = { "link:Disconnect()", "local _ = link" },
}
if MUTANTS[SCENARIO] then
	patchSource(PTC, MUTANTS[SCENARIO][1], MUTANTS[SCENARIO][2])
end

-- Cas où le code d'avant doit montrer le bug.
local BUG = { A2 = true, A3 = true, B2 = true, C1 = true, C2 = true, C3 = true, D1 = true, D2 = true, D3 = true, E1 = true }
local checks, fails, seen = 0, 0, {}
local function check(ok, name)
	local id = string.match(name, "^(%w+)")
	if SCENARIO == "avant" then
		if BUG[id] then
			seen[id] = seen[id] or not ok
			if not ok then
				print("  BUG VU " .. name)
			end
			return
		elseif string.match(id, "^[F-Z]") then
			return -- cas propres au code corrigé
		end
	end
	checks += 1
	if not ok then
		fails += 1
		print("  ÉCHEC " .. name)
	elseif VERBOSE then
		print("  ok " .. name)
	end
end

local Players, Workspace = game:GetService("Players"), game:GetService("Workspace")
local NONE, VIEWER = Enum.HumanoidDisplayDistanceType.None, Enum.HumanoidDisplayDistanceType.Viewer

local function newPlayer(name)
	local player = new("Player", name)
	player.DisplayName, player.UserId = name .. " !", #Players:GetChildren() + 1
	return player
end
local function newBody(player, complete)
	local character = new("Model", player.Name)
	if complete then
		new("MeshPart", "Head", character)
		new("Humanoid", "Humanoid", character)
	end
	return character
end
local function spawnBody(player, complete)
	settle()
	local old = player.Character
	local character = newBody(player, complete)
	character.Parent = Workspace
	player.Character = character
	if old then
		old:Destroy()
	end
	player.CharacterAdded:Fire(character)
	return character
end
local function tags(player)
	local list = {}
	for _, inst in player.Character:GetDescendants() do
		if inst.Name == "BB_PlayerTag" then
			table.insert(list, inst)
		end
	end
	return list
end
local function robloxName(player)
	local humanoid = player.Character:FindFirstChildOfClass("Humanoid")
	return player.Character:FindFirstChild("Head") ~= nil and humanoid ~= nil and humanoid.DisplayDistanceType ~= NONE
end
local function studioName(player)
	local list, head = tags(player), player.Character:FindFirstChild("Head")
	local tag = list[1]
	if #list ~= 1 or tag.Parent ~= head or tag.Adornee ~= head or not tag.Enabled then
		return false
	end
	local label = tag.Tag.NameLabel
	return label.Text == player.DisplayName and label.FontFace == FONT and tag.Size == "6, 1.7" and tag.MaxDistance == 90
end
local function named(player, name)
	settle()
	check(studioName(player) and not robloxName(player), `{name} (nom du studio : {studioName(player)}, étiquettes : {#tags(player)}, nom de Roblox : {robloxName(player)})`)
end
local function silent(player, name)
	settle()
	local lit = 0
	for _, tag in tags(player) do
		lit += if tag.Enabled then 1 else 0
	end
	check(lit == 0 and not robloxName(player), `{name} (étiquettes allumées : {lit}, nom de Roblox : {robloxName(player)})`)
end
-- Tête neuve ; oldLast : l'ancienne ne part qu'après.
local function swapHead(player, oldLast)
	local character = player.Character
	local old = character:FindFirstChild("Head")
	if not oldLast then
		old:Destroy()
	end
	new("MeshPart", "Head", character)
	if oldLast then
		settle() -- une image plus tard
		old:Destroy()
	end
end
-- Le joueur s'éloigne puis revient : son étiquette, posée par ce client, est perdue, et le Humanoid reprend la valeur du serveur.
local function away(player)
	settle()
	local character = player.Character
	character.Parent = nil
	for _, tag in tags(player) do
		tag:Destroy()
	end
end

local me = newPlayer("Moi")
new("PlayerGui", "PlayerGui", me)
me.Parent = Players
Players.LocalPlayer = me
spawnBody(me, true)

local here, far = newPlayer("Proche"), newPlayer("Loin")
here.Parent, far.Parent = Players, Players
spawnBody(here, true)
spawnBody(far, false) -- loin à mon arrivée : personnage sans tête

if SCENARIO == "off" then
	FLAGS.PlayerTitles = false
	buildTag()
	local before = LIVE_LINKS
	require(CONTROLLER).Start()
	check(LIVE_LINKS == before, "O1 coupé : rien n'est branché")
	local late = newPlayer("Tard")
	late.Parent = Players
	Players.PlayerAdded:Fire(late)
	spawnBody(late, true)
	swapHead(here)
	for _, player in { me, here, late } do
		check(#tags(player) == 0 and robloxName(player), `O2 coupé : {player.Name} garde le nom de Roblox, sans étiquette`)
	end
	print(`scénario {SCENARIO} : {checks} vérification(s), {fails} échec(s)`)
	return
end

local assets = buildTag()
require(CONTROLLER).Start()

-- A. Arrivée
named(me, "A1 moi, déjà là")
named(here, "A1 joueur proche, déjà là")
advance(60)
new("Humanoid", "Humanoid", far.Character)
new("MeshPart", "Head", far.Character)
named(far, "A2 joueur loin à mon arrivée, rencontré une minute plus tard")
local bodyFirst = newPlayer("CorpsAvantNom")
bodyFirst.Parent = Players
Players.PlayerAdded:Fire(bodyFirst)
spawnBody(bodyFirst, false)
new("MeshPart", "Head", bodyFirst.Character)
advance(11)
new("Humanoid", "Humanoid", bodyFirst.Character)
named(bodyFirst, "A3 Humanoid arrivé plus de 10 s après la tête")

-- B. Réapparition
spawnBody(here, true)
named(here, "B1 réapparition à côté")
spawnBody(here, false)
advance(30)
new("Humanoid", "Humanoid", here.Character)
new("MeshPart", "Head", here.Character)
named(here, "B2 réapparition loin de moi, rencontré 30 s plus tard")

-- C. Parti loin puis revenu (docs Roblox : les changements faits chez le client peuvent se perdre)
spawnBody(here, true)
away(here)
silently(here.Character:FindFirstChildOfClass("Humanoid"), "DisplayDistanceType", VIEWER)
here.Character.Parent = Workspace
named(here, "C1 personnage revenu en entier, réglages du serveur")
spawnBody(here, true)
local head = here.Character:FindFirstChild("Head")
head.Parent = nil
head:FindFirstChild("BB_PlayerTag"):Destroy()
here.Character:FindFirstChildOfClass("Humanoid").DisplayDistanceType = VIEWER
head.Parent = here.Character
named(here, "C2 tête revenue sans son étiquette")
spawnBody(here, true)
away(here)
here.Character:FindFirstChildOfClass("Humanoid"):Destroy()
swapHead(here)
new("Humanoid", "Humanoid", here.Character)
here.Character.Parent = Workspace
named(here, "C3 personnage revenu, tête et Humanoid neufs")
spawnBody(here, true)
head = here.Character:FindFirstChild("Head")
head.Parent = nil
head.Parent = here.Character
named(here, "C4 tête revenue avec son étiquette : une seule")

-- D. Tête remplacée (apparence appliquée après coup)
for i, oldLast in { false, true } do
	spawnBody(here, true)
	swapHead(here, oldLast)
	named(here, `D{i} tête remplacée, l'ancienne partie {if oldLast then "après" else "avant"} la neuve`)
end
here.Character:FindFirstChildOfClass("Humanoid").DisplayDistanceType = VIEWER
named(here, "D3 puis un autre code rend le nom de Roblox")
spawnBody(here, true)
here.Character:FindFirstChildOfClass("Humanoid").DisplayDistanceType = VIEWER
named(here, "D4 même tête, un autre code rend le nom de Roblox")

-- E. Humanoid remplacé
here.Character:FindFirstChildOfClass("Humanoid"):Destroy()
new("Humanoid", "Humanoid", here.Character)
named(here, "E1 Humanoid remplacé")

-- F. Joueur caché par un autre code : tête remplacée pendant, rien ne se voit ; à la fin, le nom du studio revient
local cover = require(HIDE).new()
spawnBody(here, true)
cover.Add(here.Character)
silent(here, "F1 cinématique")
swapHead(here)
silent(here, "F2 cinématique, tête remplacée pendant")
cover.Restore()
named(here, "F3 fin de la cinématique")

local hideOthers = require(HIDE_OTHERS)
MASKED = true
hideOthers.Step()
silent(here, "F4 ouverture d'un colis")
swapHead(here)
here.Character:FindFirstChildOfClass("Humanoid").DisplayDistanceType = VIEWER
silent(here, "F5 ouverture d'un colis, tête remplacée pendant")
MASKED = false
hideOthers.Step()
named(here, "F6 fin de l'ouverture")

local invisible = require(INVISIBLE)
invisible.Start()
here:SetAttribute("InvisibleEndsAt", NOW + 60)
invisible.Step()
silent(here, "F7 invisible")
swapHead(here)
silent(here, "F8 invisible, tête remplacée pendant")
advance(61)
invisible.Step()
named(here, "F9 fin de l'invisibilité")

-- G. Déguisé (serveur : attribut, nom caché, apparence du passant ; à la fin, nom de Roblox rendu, puis apparence rendue)
here:SetAttribute("Disguised", 2)
here.Character:FindFirstChildOfClass("Humanoid").DisplayDistanceType = NONE
swapHead(here)
silent(here, "G1 déguisé : la tête du passant n'a pas d'étiquette")
here.Character:FindFirstChildOfClass("Humanoid").DisplayDistanceType = VIEWER
here:SetAttribute("Disguised", nil)
named(here, "G2 fin du déguisement, encore la tête du passant")
swapHead(here)
named(here, "G3 fin du déguisement, sa tête rendue")

-- H. Titre, et rien qui s'accumule
here:SetAttribute("PlayerTitle", "OG")
swapHead(here)
settle()
local tag = tags(here)[1]
local title = if tag then tag.Tag.TitleLabel else {} -- code d'avant : pas d'étiquette ici
check(title.Visible and title.Text == "OG", "H1 le titre suit sur la tête neuve")
here:SetAttribute("PlayerTitle", nil)
check(not title.Visible, "H2 titre retiré")
spawnBody(here, true)
local before = LIVE_LINKS
for _ = 1, 20 do
	spawnBody(here, true)
	swapHead(here)
	away(here)
	here.Character.Parent = Workspace
end
named(here, "H3 après vingt vies et vingt allers-retours")
check(LIVE_LINKS <= before, `H4 connexions : {before} avant, {LIVE_LINKS} après`)
Players.PlayerRemoving:Fire(here)
check(LIVE_LINKS < before, "H5 joueur parti : ses connexions sont fermées")

-- I. Billboard de Clément absent : le nom de Roblox reste
assets:Destroy()
spawnBody(far, true)
check(#tags(far) == 0 and robloxName(far), "I1 sans BB_PlayerTag, le nom de Roblox reste")

if SCENARIO == "avant" then
	for id in BUG do
		checks += 1
		if not seen[id] then
			fails += 1
			print(`  ÉCHEC {id} : le code d'avant ne montre pas le bug`)
		end
	end
end
print(`scénario {SCENARIO} : {checks} vérification(s), {fails} échec(s)`)
