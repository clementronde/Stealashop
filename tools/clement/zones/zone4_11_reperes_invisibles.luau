--!nocheck
-- Zone 4 Prehistoire : reperes de trajet invisibles (revue DA du 10/12, priorite 1 du Chef).
-- Cubes violets NightPatrol, Neon turquoise des passants, ZoneGate_Repere, TruckSpawn_Repere et reperes de figurants
-- passent a Transparency 1 (CanQuery false) : ce sont des donnees, on ne les supprime pas (comme MAP-007 en zone 3).
-- Les fragments _src_zone4/body_00.lua et body_05.lua sont corriges aussi : une relance de 00 ou 05 les pose deja invisibles.
-- A lancer en Edit dans le DEV, SANS Play, par l'executant Studio, avec le jeton. DRY_RUN = true : releve seulement.
-- Garde DEV par PlaceId. Sauvegarde : copie de Trajets et Figurants dans ServerStorage/MapBackups/<DATE>_zone4_11_reperes,
-- et l'ancienne transparence de chaque piece dans l'attribut _TrAvant. RESTAURER = true remet les valeurs d'avant.
-- Hors du pilote : releve des pieces visibles violettes (9B6BD6) ou Neon turquoise dans x 990 a 1456 (pylones du ZoneGate_4 greybox).
-- Celles sans tag sont rendues invisibles ; celles qui portent un tag du contrat sont seulement signalees (rien touche).
local DRY_RUN = true
local RESTAURER = false
local DATE = "2026-12-10"
local DEV_PLACE_ID = 131580149465482
local PILOTE = "_PROTO_ZONE4_PREHISTOIRE"
local XMIN, XMAX = 990, 1456

local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
if game.PlaceId ~= DEV_PLACE_ID then
	note(("[Z4 11] ARRET : ce n'est pas le DEV (PlaceId %d), rien n'a ete touche."):format(game.PlaceId))
	return fin()
end
local CS = game:GetService("ChangeHistoryService")
local SS = game:GetService("ServerStorage")
local Tags = game:GetService("CollectionService")
note(("[Z4 11] reperes invisibles : %s"):format(RESTAURER and "RESTAURER" or (DRY_RUN and "DRY_RUN (rien n'est ecrit)" or "ECRITURE")))

local pilote = workspace:FindFirstChild(PILOTE)
if not pilote then
	note("ARRET : pilote " .. PILOTE .. " absent. Rien n'a ete touche.")
	return fin()
end

-- 1. pieces du pilote : Trajets (et Passants dedans) + Figurants
local cibles = {}
for _, nom in { "Trajets", "Figurants" } do
	local d = pilote:FindFirstChild(nom)
	if d then
		for _, p in d:GetDescendants() do
			if p:IsA("BasePart") then cibles[#cibles + 1] = p end
		end
	else
		note("   (dossier " .. nom .. " absent du pilote)")
	end
end
local visibles = 0
for _, p in cibles do if p.Transparency < 0.99 then visibles += 1 end end
note(("1. pilote : %d reperes, dont %d encore visibles."):format(#cibles, visibles))

-- 2. hors du pilote : violet ou Neon turquoise visibles dans la bande de la zone 4
local function proche(c, h)
	local r = Color3.fromHex(h)
	return math.abs(c.R - r.R) + math.abs(c.G - r.G) + math.abs(c.B - r.B) < 0.08
end
local horsLibres, horsTag = {}, {}
for _, p in workspace:GetDescendants() do
	if p:IsA("BasePart") and not p:IsDescendantOf(pilote) and p.Transparency < 0.99 then
		local x = p.Position.X
		if x >= XMIN and x <= XMAX and (proche(p.Color, "9B6BD6") or (p.Material == Enum.Material.Neon and proche(p.Color, "2BB3B1"))) then
			local tagged = #Tags:GetTags(p) > 0 or (p.Parent and #Tags:GetTags(p.Parent) > 0)
			if tagged then horsTag[#horsTag + 1] = p else horsLibres[#horsLibres + 1] = p end
		end
	end
end
note(("2. hors pilote, x %d a %d : %d piece(s) violette/turquoise sans tag (rendues invisibles), %d avec tag (signalees seulement)."):format(XMIN, XMAX, #horsLibres, #horsTag))
for _, p in horsLibres do note("   sans tag : " .. p:GetFullName()) end
for _, p in horsTag do
	local t = table.concat(Tags:GetTags(p), ",")
	if t == "" and p.Parent then t = "parent:" .. table.concat(Tags:GetTags(p.Parent), ",") end
	note(("   AVEC TAG (non touche) : %s [%s]"):format(p:GetFullName(), t))
end

for _, p in horsLibres do cibles[#cibles + 1] = p end

if RESTAURER then
	CS:SetWaypoint("zone4_11 restaurer debut")
	local n = 0
	for _, p in cibles do
		local v = p:GetAttribute("_TrAvant")
		if v ~= nil then
			p.Transparency = v
			p:SetAttribute("_TrAvant", nil)
			n += 1
		end
	end
	CS:SetWaypoint("zone4_11 restaurer fin")
	note(("RESTAURER : %d piece(s) remises a leur transparence d'avant."):format(n))
	return fin()
end

if DRY_RUN then
	note("[Z4 11] DRY_RUN termine : rien n'a ete ecrit. Attendu : 1. au moins 33 reperes (1 ZoneGate, 1 TruckSpawn, 12 NightPatrol, 16 passants, 4 figurants).")
	return fin()
end

CS:SetWaypoint("zone4_11 debut")
local MB = SS:FindFirstChild("MapBackups") or Instance.new("Folder")
MB.Name = "MapBackups"; MB.Parent = SS
local nm = DATE .. "_zone4_11_reperes"
local bk = MB:FindFirstChild(nm)
if not bk then
	bk = Instance.new("Folder"); bk.Name = nm; bk.Parent = MB
	for _, nom in { "Trajets", "Figurants" } do
		local d = pilote:FindFirstChild(nom)
		if d then d:Clone().Parent = bk end
	end
	note("   sauvegarde : MapBackups/" .. nm)
else
	note("   sauvegarde deja presente : MapBackups/" .. nm .. " (relance, non ecrasee)")
end
local n = 0
for _, p in cibles do
	if p.Transparency < 0.99 then
		if p:GetAttribute("_TrAvant") == nil then p:SetAttribute("_TrAvant", p.Transparency) end
		p.Transparency = 1
		n += 1
	end
	p.CanQuery = false
	p.CastShadow = false
end
CS:SetWaypoint("zone4_11 fin")
local reste = 0
for _, p in cibles do if p.Transparency < 0.99 then reste += 1 end end
note(("[Z4 11] ECRITURE : %d piece(s) passees a Transparency 1 ; reste visibles : %d (attendu 0)."):format(n, reste))
return fin()
