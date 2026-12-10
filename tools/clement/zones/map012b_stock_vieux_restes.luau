--!strict
-- MAP-012 b (09/12/2026, demande de Clément : « je crois que l'ancienne route est encore là »)
-- Range dans ServerStorage/_ANCIENNES_ZONES/Restes_2026-12-09 ce qui reste de l'ancienne rue
-- dans le couloir des nouvelles zones :
--   - Greybox/Corridor/Zone_1..6/Ground (ancien sol de la rue grise, x 30..868) ;
--     les ZoneGate et NightPatrol restent en place ;
--   - _PROTO_ZONE1 (ancien pilote de la zone 1, x 1593..1905, à l'endroit de la future zone 5) ;
--   - _PREVIEW_StoreReqSigns (panneaux des anciens magasins, au milieu de la rue) ;
--   - _PREVIEW_ShelfOpen (aperçu posé dans la zone 1) ;
--   - SnowArea_Stores (ancienne zone de neige, au-dessus de la zone 3).
-- Rien n'est supprimé : chaque objet garde l'attribut OrigParent. _INBOX_CLEMENT n'est pas touché.
-- Rejouable : refuse un objet déjà présent dans le stock. Ctrl+Z possible (ChangeHistoryService).

local DRY_RUN = true

assert(game.PlaceId == 131580149465482, "Ce script ne tourne que dans le DEV")

local CS = game:GetService("CollectionService")
local CHS = game:GetService("ChangeHistoryService")
local SS = game:GetService("ServerStorage")

local function lines(t: {string}, s: string) table.insert(t, s) end
local out: {string} = {}

local cibles: {{inst: Instance, nom: string}} = {}
local function ajoute(inst: Instance?, nom: string)
	if inst then
		table.insert(cibles, {inst = inst, nom = nom})
	else
		lines(out, "absent : " .. nom)
	end
end

local gb = workspace:FindFirstChild("Greybox")
local corr = gb and gb:FindFirstChild("Corridor")
for k = 1, 6 do
	local z = corr and corr:FindFirstChild("Zone_" .. k)
	ajoute(z and z:FindFirstChild("Ground"), "Greybox_Zone_" .. k .. "_Ground")
end
ajoute(workspace:FindFirstChild("_PROTO_ZONE1"), "_PROTO_ZONE1")
ajoute(workspace:FindFirstChild("_PREVIEW_StoreReqSigns"), "_PREVIEW_StoreReqSigns")
ajoute(workspace:FindFirstChild("_PREVIEW_ShelfOpen"), "_PREVIEW_ShelfOpen")
ajoute(workspace:FindFirstChild("SnowArea_Stores"), "SnowArea_Stores")

-- Garde-fou : aucun marqueur de jeu ne doit partir avec les restes.
local INTERDITS = {"ZoneGate", "NightPatrol", "NightWall", "SafeZone", "PlayerPlot", "Treadmill"}
local bloque = false
for _, c in ipairs(cibles) do
	local all = c.inst:GetDescendants()
	table.insert(all, c.inst)
	local n, scripts, tags = 0, 0, {} :: {[string]: number}
	for _, d in ipairs(all) do
		if d:IsA("BasePart") then n += 1 end
		if d:IsA("LuaSourceContainer") then scripts += 1 end
		-- 10/12 (MAP-012d) : un portail sans tag mais nomme ZoneGate_N ou NightPatrol_* bloque aussi
		if d.Name:match("^ZoneGate_%d$") or d.Name:match("^NightPatrol_") then bloque = true; lines(out, "ARRET : " .. c.nom .. " contient " .. d:GetFullName()) end
		for _, t in ipairs(CS:GetTags(d)) do tags[t] = (tags[t] or 0) + 1 end
	end
	local ts: {string} = {}
	for t, v in pairs(tags) do
		table.insert(ts, t .. " " .. v)
		for _, x in ipairs(INTERDITS) do
			if t == x then bloque = true; lines(out, "ARRET : " .. c.nom .. " porte le tag " .. t) end
		end
	end
	lines(out, string.format("%s : %d pièces, %d scripts, tags [%s]", c.inst:GetFullName(), n, scripts, table.concat(ts, ", ")))
end

local stock = SS:FindFirstChild("_ANCIENNES_ZONES")
assert(stock, "ServerStorage/_ANCIENNES_ZONES absent (MAP-010 pas fait ?)")
local dest = stock:FindFirstChild("Restes_2026-12-09")
if dest then
	for _, c in ipairs(cibles) do
		if dest:FindFirstChild(c.nom) then bloque = true; lines(out, "ARRET : déjà dans le stock : " .. c.nom) end
	end
end

if bloque then
	lines(out, "Rien n'a bougé.")
	return table.concat(out, "\n")
end

if DRY_RUN then
	lines(out, "DRY_RUN : rien n'a bougé. Passer DRY_RUN = false pour ranger " .. #cibles .. " objets.")
	return table.concat(out, "\n")
end

local rec = CHS:TryBeginRecording("MAP-012b stock des vieux restes")
if not dest then
	local f = Instance.new("Folder")
	f.Name = "Restes_2026-12-09"
	f:SetAttribute("Note", "MAP-012 b, 09/12 : restes de l'ancienne rue sortis du couloir des nouvelles zones ; rien n'est supprimé")
	f.Parent = stock
	dest = f
end
for _, c in ipairs(cibles) do
	local origine = c.inst.Parent and c.inst.Parent:GetFullName() or "?"
	c.inst:SetAttribute("OrigParent", origine)
	c.inst:SetAttribute("OrigName", c.inst.Name)
	c.inst:SetAttribute("StockedAt", "2026-12-09")
	c.inst.Name = c.nom
	c.inst.Parent = dest
	lines(out, "rangé : " .. c.nom .. " (venait de " .. origine .. ")")
end
if rec then CHS:FinishRecording(rec, Enum.FinishRecordingOperation.Commit) end

-- Contrôle : ce qui reste visible au niveau du sol dans la rue, hors pilotes et hors Map.
local pilotes = {}
for _, n in ipairs({"_PROTO_ZONE1_LONG", "_PROTO_ZONE2_PIRATE_V6", "_PROTO_ZONE3_NOEL"}) do
	local p = workspace:FindFirstChild(n); if p then table.insert(pilotes, p) end
end
local reste: {[string]: number} = {}
for _, d in ipairs(workspace:GetDescendants()) do
	if d:IsA("BasePart") and d.Transparency < 1 then
		local dedans = d:IsDescendantOf(workspace.Map)
		for _, p in ipairs(pilotes) do if d:IsDescendantOf(p) then dedans = true end end
		local p, s = d.Position, d.Size
		if not dedans and p.X + s.X / 2 > 31 and p.X - s.X / 2 < 2600 and math.abs(p.Z) - s.Z / 2 < 130
			and p.Y + s.Y / 2 > -3 and p.Y - s.Y / 2 < 3 then
			local racine = d:GetFullName():match("^Workspace%.([^%.]+)") or d:GetFullName()
			reste[racine] = (reste[racine] or 0) + 1
		end
	end
end
for k, v in pairs(reste) do lines(out, "reste au sol dans la rue : " .. k .. " " .. v) end
return table.concat(out, "\n")
