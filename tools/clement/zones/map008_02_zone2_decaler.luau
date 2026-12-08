--!nocheck
-- MAP-008, script 02 : la zone 2 (pilote pirate) glisse de 20 studs vers la zone 1, d'un seul bloc (map-zones, 08/12). A lancer en Edit dans le DEV, SANS Play.
-- Pourquoi : la zone 1 perd 20 studs a chaque bout (script 01) ; la zone 2 doit rester collee a elle. Ses 370 de long, ses navires, sa salle et son sable ne changent pas :
-- chaque piece est seulement translatee de -20 en x (meme vecteur pour toutes, rien n'est redimensionne ni supprime). Les centres des vitres de la zone 2 passent de x 2825 a x 2805.
-- Pilote touche : Workspace/_PROTO_ZONE2_PIRATE_V6 seulement. Sauvegarde : ServerStorage/MapBackups/<date>_MAP008_zone2_decaler.
-- Rejouable : l'attribut MAP008_DX du pilote retient le decalage deja applique ; un second lancement ne decale que de la difference (0 si deja fait).
-- Ni Script, ni Highlight, ni tag. Lighting et Workspace/Map intacts.
local DEV_PLACE_ID = 131580149465482
local PILOTE = "_PROTO_ZONE2_PIRATE_V6"
local DX_CIBLE = -20
local DATE = os.date("!%Y-%m-%d")
local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
if game.PlaceId ~= DEV_PLACE_ID then
	note(("[MAP008 02] ARRET : ce n'est pas le DEV (PlaceId %d au lieu de %d), rien n'a ete touche."):format(game.PlaceId, DEV_PLACE_ID))
	return fin()
end
local pilote = workspace:FindFirstChild(PILOTE)
if not pilote or not pilote:FindFirstChild("Navires") or not pilote:FindFirstChild("Sol_Z2") then
	note("[MAP008 02] ARRET : pilote de la zone 2 introuvable ou incomplet. Rien n'a ete touche.")
	return fin()
end
local CS = game:GetService("ChangeHistoryService")
local SS = game:GetService("ServerStorage")
CS:SetWaypoint("map008_02 debut")

local function partsOf(inst)
	local t = {}
	for _, d in inst:GetDescendants() do if d:IsA("BasePart") then t[#t + 1] = d end end
	return t
end
local function aabbX(p)
	local x, _, _, r00, r01, r02 = p.CFrame:GetComponents()
	local s = p.Size
	local h = (math.abs(r00) * s.X + math.abs(r01) * s.Y + math.abs(r02) * s.Z) / 2
	return x - h, x + h
end
local function spanOf(inst)
	local a, b = math.huge, -math.huge
	for _, p in partsOf(inst) do
		local lo, hi = aabbX(p)
		if lo < a then a = lo end
		if hi > b then b = hi end
	end
	return a, b
end

local mb = SS:FindFirstChild("MapBackups")
if not mb then mb = Instance.new("Folder"); mb.Name = "MapBackups"; mb.Parent = SS end
local bname = ("%s_MAP008_zone2_decaler"):format(DATE)
local nm, kk = bname, 1
while mb:FindFirstChild(nm) do kk += 1; nm = bname .. "_" .. kk end
local bk = pilote:Clone(); bk.Name = nm; bk.Parent = mb
note(("[MAP008 02] sauvegarde : MapBackups/%s (%d descendants)."):format(nm, #bk:GetDescendants()))

local function windows()
	local r = {}
	for _, d in pilote:GetDescendants() do
		if d:IsA("BasePart") and d.Name == "Window" then r[#r + 1] = d end
	end
	return r
end
local avantN, avantS = spanOf(pilote.Navires)
local avantA, avantB = spanOf(pilote.Sol_Z2)
local nBefore = #pilote:GetDescendants()
local wAvant = {}
for _, w in windows() do wAvant[#wAvant + 1] = ("%s x %.2f"):format(w:GetFullName(), w.Position.X) end
note(("[MAP008 02] avant : Navires x %.1f a %.1f (%.1f), Sol_Z2 x %.1f a %.1f ; %d descendants ; vitres : %s"):format(avantN, avantS, avantS - avantN, avantA, avantB, nBefore, #wAvant > 0 and table.concat(wAvant, " | ") or "aucune piece nommee Window"))

local deja = pilote:GetAttribute("MAP008_DX") or 0
local delta = DX_CIBLE - deja
if math.abs(delta) < 0.0001 then
	note("[MAP008 02] deja decale de " .. tostring(deja) .. " : rien a faire.")
	return fin()
end
local v = Vector3.new(delta, 0, 0)
local n = 0
for _, p in partsOf(pilote) do
	p.CFrame = p.CFrame + v
	n += 1
end
pilote:SetAttribute("MAP008_DX", DX_CIBLE)

local apresN, apresS = spanOf(pilote.Navires)
local apresA, apresB = spanOf(pilote.Sol_Z2)
note(("[MAP008 02] apres : %d pieces translatees de %+d ; Navires x %.1f a %.1f (%.1f, cible 370) ; Sol_Z2 x %.1f a %.1f ; %d descendants (avant %d)."):format(
	n, delta, apresN, apresS, apresS - apresN, apresA, apresB, #pilote:GetDescendants(), nBefore))
for _, w in windows() do note(("   vitre %s : x %.2f, z %.2f"):format(w:GetFullName(), w.Position.X, w.Position.Z)) end
local nScript, nHl = 0, 0
for _, d in pilote:GetDescendants() do
	if d:IsA("LuaSourceContainer") then nScript += 1 end
	if d:IsA("Highlight") then nHl += 1 end
end
note(("   scripts : %d, Highlight : %d (doivent etre 0)."):format(nScript, nHl))
CS:SetWaypoint("map008_02 fin")
return fin()
