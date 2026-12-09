--[[
MAP-010 : mise en stock des 6 anciennes zones de la vraie map (Clément, 09/12 :
« Tu les retires pour le moment, on ne garde que les nouvelles zones, tu les stocks à un endroit et tu les retires »).

Ce que fait le script (DEV seulement, Edit, rejouable) :
  - déplace Workspace/Map/Zone_1 à Zone_6 (zone 1 Supérette, Londres, Tokyo, Los Angeles, Paris, New York)
    dans ServerStorage/_ANCIENNES_ZONES, sans rien détruire ni retirer aucun tag ;
  - hors de Workspace et dans un dossier en « _ », le code ne les lit plus (Contract/Find.inMap) et elles ne vont jamais en PROD ;
  - garde le chemin d'origine dans l'attribut OrigParent de chaque zone (pour map010b_restaurer_anciennes_zones.luau) ;
  - ne touche ni à Map/Hub, ni à Map/Entry (mur de nuit), ni à Map/Skyline, ni à Workspace/Greybox (ZoneGate, NightPatrol),
    ni aux pilotes _PROTO_ZONE1_LONG, _PROTO_ZONE2_PIRATE_V6, _PROTO_ZONE3_NOEL.
DRY_RUN = true : compte rendu sans rien déplacer.
]]

local DRY_RUN = false
local DEV_PLACE_ID = 131580149465482

local ServerStorage = game:GetService("ServerStorage")
local CollectionService = game:GetService("CollectionService")
local ChangeHistoryService = game:GetService("ChangeHistoryService")

local out = {}
local function say(s) table.insert(out, "[MAP010] " .. s) end

if game.PlaceId ~= DEV_PLACE_ID then
	return "[MAP010] ARRET : ce n'est pas la place DEV (" .. tostring(game.PlaceId) .. ")"
end

local map = workspace:FindFirstChild("Map")
if not map then return "[MAP010] ARRET : Workspace/Map introuvable" end

local stock = ServerStorage:FindFirstChild("_ANCIENNES_ZONES")

local zones = {}
for i = 1, 6 do
	local name = "Zone_" .. i
	local z = map:FindFirstChild(name)
	if z then
		if stock and stock:FindFirstChild(name) then
			return "[MAP010] ARRET : " .. name .. " existe deja dans ServerStorage/_ANCIENNES_ZONES (second passage ?)"
		end
		table.insert(zones, z)
	else
		say(name .. " absente de Workspace/Map (deja en stock ?)")
	end
end
if #zones == 0 then return table.concat(out, "\n") .. "\n[MAP010] Rien a deplacer." end

local total, scripts = 0, 0
local tags = {}
for _, z in ipairs(zones) do
	local d = z:GetDescendants()
	total += #d
	for _, inst in ipairs(d) do
		if inst:IsA("LuaSourceContainer") then scripts += 1 end
		for _, t in ipairs(CollectionService:GetTags(inst)) do tags[t] = (tags[t] or 0) + 1 end
	end
	say(("%s : %d descendants"):format(z.Name, #d))
end
local tl = {}
for t, n in pairs(tags) do table.insert(tl, t .. " " .. n) end
table.sort(tl)
say(("Total : %d descendants, %d script(s), tags emportes : %s"):format(total, scripts, table.concat(tl, ", ")))

if DRY_RUN then
	say("DRY_RUN : rien deplace.")
	return table.concat(out, "\n")
end

local rec = ChangeHistoryService:TryBeginRecording("MAP010_stock_anciennes_zones")
if not stock then
	stock = Instance.new("Folder")
	stock.Name = "_ANCIENNES_ZONES"
	stock:SetAttribute("Note", "Anciennes zones de la vraie map, en stock depuis le 2026-12-09 (MAP-010, L-663). Jamais lues par le jeu, jamais en PROD.")
	stock.Parent = ServerStorage
end
for _, z in ipairs(zones) do
	z:SetAttribute("OrigParent", "Workspace/Map")
	z:SetAttribute("StockedAt", "2026-12-09")
	z.Parent = stock
end
if rec then ChangeHistoryService:FinishRecording(rec, Enum.FinishRecordingOperation.Commit) end

local left = 0
for i = 1, 6 do if map:FindFirstChild("Zone_" .. i) then left += 1 end end
say(("Fait : %d zone(s) dans ServerStorage/_ANCIENNES_ZONES ; il reste %d Zone_n dans Workspace/Map ; NPCStore restants dans Workspace : %d"):format(
	#stock:GetChildren(), left,
	(function()
		local n = 0
		for _, s in ipairs(CollectionService:GetTagged("NPCStore")) do if s:IsDescendantOf(workspace) then n += 1 end end
		return n
	end)()))
return table.concat(out, "\n")
