--[[
MAP-010 (retour en arrière) : remet dans Workspace/Map les zones rangées par map010_stock_anciennes_zones.luau.
DEV seulement, Edit. NAMES = les zones à remettre (toutes par défaut). DRY_RUN = true : compte rendu seulement.
]]

local DRY_RUN = true
local NAMES = { "Zone_1", "Zone_2", "Zone_3", "Zone_4", "Zone_5", "Zone_6" }
local DEV_PLACE_ID = 131580149465482

local ServerStorage = game:GetService("ServerStorage")
local ChangeHistoryService = game:GetService("ChangeHistoryService")

if game.PlaceId ~= DEV_PLACE_ID then return "[MAP010b] ARRET : ce n'est pas la place DEV" end
local stock = ServerStorage:FindFirstChild("_ANCIENNES_ZONES")
local map = workspace:FindFirstChild("Map")
if not (stock and map) then return "[MAP010b] ARRET : stock ou Workspace/Map introuvable" end

local out, moves = {}, {}
for _, name in ipairs(NAMES) do
	local z = stock:FindFirstChild(name)
	if not z then
		table.insert(out, name .. " : pas dans le stock")
	elseif map:FindFirstChild(name) then
		table.insert(out, name .. " : deja une " .. name .. " dans Workspace/Map, saute")
	else
		table.insert(moves, z)
		table.insert(out, name .. " : a remettre (" .. #z:GetDescendants() .. " descendants)")
	end
end
if DRY_RUN or #moves == 0 then
	table.insert(out, DRY_RUN and "DRY_RUN : rien deplace." or "Rien a remettre.")
	return "[MAP010b] " .. table.concat(out, "\n[MAP010b] ")
end
local rec = ChangeHistoryService:TryBeginRecording("MAP010b_restaurer")
for _, z in ipairs(moves) do
	z:SetAttribute("StockedAt", nil)
	z.Parent = map
end
if rec then ChangeHistoryService:FinishRecording(rec, Enum.FinishRecordingOperation.Commit) end
table.insert(out, "Fait : " .. #moves .. " zone(s) remise(s) dans Workspace/Map.")
return "[MAP010b] " .. table.concat(out, "\n[MAP010b] ")
