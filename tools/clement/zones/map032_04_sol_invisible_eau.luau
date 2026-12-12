--!nocheck
-- map032_04 (MAP-032 point 4, retours de Clement du 12/12 / liste du 11/12 : « sol invisible sur l'eau (PNJ) »).
-- Les passants et les vigiles qui marchent sur l'eau de la zone 2 tombent : les volumes d'eau (Map/Zone_2/Sol_Z2/Eau/Eau_Volume_N et _S, 358 x 3,4 x 222,
-- CanCollide faux, dessus a y -0,2 ; le sable est a y 0) n'ont rien dessous. Ce script pose, sous chaque Eau_Volume_*, un sol invisible :
--   - une piece par volume, meme emprise (X, Z), 2 studs d'epaisseur, DESSUS a 0,35 stud sous la surface de l'eau (y -0,55 : les pieds trempent un peu,
--     sans flotter) et reste DANS le volume (jamais sous le sable, jamais dans une zone de jeu au-dessus de y 0) ;
--   - CanCollide vrai, Transparency 1, CanTouch faux, CanQuery vrai (les rayons de sol des PNJ la voient), CastShadow faux, Anchored, Locked ;
--   - rangees dans le dossier Map/Zone_2/Sol_Z2/Sol_Eau_Invisible (cree et detruit par ce script, jamais autre chose).
-- EFFET SUR LES JOUEURS : le sol les porte aussi (ils pataugent a y -0,55 au lieu de tomber) ; ils restent bornes par Map/LimitesInvisibles. Les coques des navires,
-- Bounds, ZoneGate, SafeZone... ne bougent pas : le script liste ce qui chevauche le sol mais n'y touche pas. Si Clement ne veut pas que les joueurs marchent
-- sur l'eau, il faut un groupe de collision cote code (voir MAP-032, texte pour Cantin).
-- DRY_RUN = true : liste et controles seulement. MODE = "RESTAURER" : detruit Sol_Eau_Invisible (et rien d'autre).
-- Sauvegarde : ServerStorage/MapBackups/2026-12-12_map032_04_sol_invisible_eau (note + liste des pieces posees). Garde DEV. Aucun Script, aucun Highlight.

local DRY_RUN = true
local MODE = "POSER" -- ou "RESTAURER"
local DEV_PLACE_ID = 131580149465482
local NOM = "2026-12-12_map032_04_sol_invisible_eau"
local SOUS_SURFACE = 0.35 -- dessus du sol sous le dessus du volume d'eau
local EPAISSEUR = 2
local DOSSIER = "Sol_Eau_Invisible"

local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
if game.PlaceId ~= DEV_PLACE_ID then note("! place " .. game.PlaceId .. " : DEV seulement (131580149465482)"); return fin() end
if game:GetService("RunService"):IsRunning() then note("! Play en cours : Edit seulement"); return fin() end

local CH = game:GetService("ChangeHistoryService")
local CS = game:GetService("CollectionService")
local SS = game:GetService("ServerStorage")
local map = workspace:FindFirstChild("Map")
local sol = map and map:FindFirstChild("Zone_2") and map.Zone_2:FindFirstChild("Sol_Z2")
if not sol then note("! Map/Zone_2/Sol_Z2 absent"); return fin() end
local eau = sol:FindFirstChild("Eau")
local dossier = sol:FindFirstChild(DOSSIER)

if MODE == "RESTAURER" then
	if not dossier then note("[map032_04] rien a restaurer : " .. DOSSIER .. " absent"); return fin() end
	note(("[map032_04] RESTAURER : %s detruit (%d piece(s)) %s"):format(DOSSIER, #dossier:GetChildren(), DRY_RUN and "(DRY_RUN)" or ""))
	if not DRY_RUN then
		local rec = CH:TryBeginRecording("map032_04 restaurer")
		dossier:Destroy()
		if rec then CH:FinishRecording(rec, Enum.FinishRecordingOperation.Commit) end
	end
	return fin()
end

if not eau then note("! Sol_Z2/Eau absent"); return fin() end
if dossier then note("! " .. DOSSIER .. " existe deja : MODE = \"RESTAURER\" d'abord"); return fin() end

local volumes = {}
for _, d in eau:GetChildren() do
	if d:IsA("BasePart") and d.Name:match("^Eau_Volume") then table.insert(volumes, d) end
end
table.sort(volumes, function(a, b) return a.Name < b.Name end)
if #volumes == 0 then note("! aucun Eau_Volume_* sous Sol_Z2/Eau"); return fin() end

local ZONES_DE_JEU = { "NPCStore", "ZoneGate", "SafeZone", "NightWall", "NightPatrol", "TruckSpawn", "Treadmill", "PlayerPlot", "RewardsZone", "WheelZone" }
local plan = {}
local nbad = 0
for _, v in volumes do
	local top = v.Position.Y + v.Size.Y / 2
	local cf = v.CFrame * CFrame.new(0, v.Size.Y / 2 - SOUS_SURFACE - EPAISSEUR / 2, 0)
	local size = Vector3.new(v.Size.X, EPAISSEUR, v.Size.Z)
	local bas = cf.Position.Y - EPAISSEUR / 2
	local haut = cf.Position.Y + EPAISSEUR / 2
	note(("== %s : dessus de l'eau y %.2f, sol invisible y %.2f a %.2f, %.1f x %.1f, centre (%.1f ; %.1f)"):format(v.Name, top, bas, haut, size.X, size.Z, cf.Position.X, cf.Position.Z))
	if bas < v.Position.Y - v.Size.Y / 2 - 0.001 then nbad += 1; note("! le sol sortirait du volume par le bas") end
	if haut > 0 then nbad += 1; note("! le sol depasserait le niveau du sable (y 0)") end
	plan[#plan + 1] = { Nom = "SolEau_" .. v.Name:gsub("^Eau_Volume_?", ""), CF = cf, Size = size, Vol = v }

	-- chevauchements : liste, jamais de modification
	local p = OverlapParams.new()
	p.FilterType = Enum.RaycastFilterType.Exclude
	p.FilterDescendantsInstances = { eau }
	local touches = workspace:GetPartBoundsInBox(cf, size, p)
	local zones, collides = {}, 0
	for _, t in touches do
		local tag = nil
		for _, name in ZONES_DE_JEU do
			if CS:HasTag(t, name) then tag = name; break end
			local a = t.Parent
			while a and a ~= workspace and not tag do
				if CS:HasTag(a, name) then tag = name end
				a = a.Parent
			end
			if tag then break end
		end
		if tag then zones[tag] = (zones[tag] or 0) + 1 end
		if t.CanCollide then collides += 1 end
	end
	local zl = {}
	for k, n in zones do zl[#zl + 1] = k .. " x" .. n end
	table.sort(zl)
	note(("   pieces qui chevauchent : %d (dont %d avec collision) ; zones de jeu : %s"):format(#touches, collides, #zl > 0 and table.concat(zl, ", ") or "aucune"))
	if #zl > 0 then note("   (sans effet : le sol est sous y -0,35, les zones de jeu sont au-dessus ; a regarder pour une Bounds qui descendrait sous l'eau)") end
end

if DRY_RUN then
	note(("[map032_04] DRY_RUN : %d sol(s) invisible(s) a poser, %d probleme(s). Rien n'est ecrit."):format(#plan, nbad))
	return fin()
end
if nbad > 0 then note("! problemes : rien n'est ecrit"); return fin() end
local mb = SS:FindFirstChild("MapBackups")
if mb and mb:FindFirstChild(NOM) then note("! sauvegarde " .. NOM .. " deja la : la retirer d'abord"); return fin() end

local rec = CH:TryBeginRecording("map032_04 sol invisible sur l'eau")
local ok, err = pcall(function()
	if not mb then mb = Instance.new("Folder"); mb.Name = "MapBackups"; mb.Parent = SS end
	local b = Instance.new("Folder"); b.Name = NOM; b.Parent = mb
	local sv = Instance.new("StringValue"); sv.Name = "Note"
	sv.Value = "map032_04 : aucun objet existant modifie. Cree Map/Zone_2/Sol_Z2/" .. DOSSIER .. " (" .. #plan .. " piece(s)). Restaurer = MODE RESTAURER (detruit ce dossier)."
	sv.Parent = b
	local f = Instance.new("Folder"); f.Name = DOSSIER; f.Parent = sol
	for _, e in plan do
		local p = Instance.new("Part")
		p.Name = e.Nom
		p.Anchored = true
		p.CanCollide = true
		p.CanTouch = false
		p.CanQuery = true
		p.CastShadow = false
		p.Locked = true
		p.Transparency = 1
		p.Material = Enum.Material.Plastic
		p.Size = e.Size
		p.CFrame = e.CF
		p.Parent = f
		local l = Instance.new("StringValue"); l.Name = e.Nom; l.Value = tostring(e.CF.Position) .. " / " .. tostring(e.Size); l.Parent = b
	end
end)
if rec then CH:FinishRecording(rec, ok and Enum.FinishRecordingOperation.Commit or Enum.FinishRecordingOperation.Cancel) end
if not ok then note("! ERREUR : " .. tostring(err)) else note(("[map032_04] ecrit : %d sol(s) invisible(s) dans Sol_Z2/%s ; sauvegarde %s."):format(#plan, DOSSIER, NOM)) end
return fin()
