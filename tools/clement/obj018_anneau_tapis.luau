--!nocheck
-- tools/clement/obj018_anneau_tapis.luau (exécutant Studio, 12/12/2026) — OBJ-018, zone visible au sol autour de chaque tapis.
-- Clément, 12/12 (PROD) : les joueurs sautent par-dessus le tapis. Il veut au sol une zone qui entoure le tapis, comme les
-- anneaux de la boutique de prêt et de l'échange du hub (hub/hub_zones_anneau_v2.luau, v3). Ce script reprend la même recette
-- (un trait vif au bord `Core`, deux halos `GlowA` et `GlowB`, un voile léger `Fill`, dans une SurfaceGui en PixelsPerStud
-- sur une pièce invisible) et la pose autour de chaque modèle taggé `Treadmill` :
--   - 6 tapis de la map : Workspace/Map/Hub/Shops/PLOT_Shop_0N/Treadmill ;
--   - le modèle de parcelle : ReplicatedStorage/Assets/Plots/PLOT_Shop/Treadmill (cloné par le code).
-- NOM POUR LE CODE : une pièce `TreadmillRing` (enfant direct du modèle de PARCELLE, frère de `Treadmill`, donc elle ne
-- disparaît pas quand une variante de tapis remplace le modèle) ; attribut `RingKind` = "Treadmill" ; SurfaceGui `Ring`.
-- Trouver l'anneau d'un tapis : `tapis.Parent:FindFirstChild("TreadmillRing")`.
-- Forme et taille : exactement l'empreinte (X, Z) de la pièce `UseZone` du tapis (celle qui déclenche la course) : ce qu'on
-- voit au sol est ce qui compte. Même orientation que UseZone. Aucune collision, aucune requête, aucun toucher, aucun script.
-- Couleur : « Speed » du jeu (Config/UiMotion Colors.Speed = 4FD2FF), à faire valider par Clément ; changer COLOR au besoin.
-- Rien d'existant n'est modifié : seuls des `TreadmillRing` sont ajoutés. Retour : MODE = "RESTAURER" (les détruit).
--
-- Utilisation (Edit, sans Play) : DRY_RUN = true d'abord (liste ce qui serait fait), puis DRY_RUN = false.

local DRY_RUN = true
local MODE = "POSER" -- "POSER" | "RESTAURER"

local COLOR = Color3.fromHex("4FD2FF")
local RING_NAME = "TreadmillRing"
local PPS = 24 -- pixels par stud de la SurfaceGui
local CORE_STUDS = 0.6 -- v2 (23:00) : trait plus épais pour être bien visible (v1 : 0,32)
local GLOW_A_STUDS = 1.2 -- v1 : 0,7
local GLOW_B_STUDS = 2.4 -- v1 : 1,6
local FILL_TRANSPARENCY = 0.72 -- v1 : 0,86
local Y_ABOVE_GROUND = 0.1 -- dessus de l'anneau au-dessus du sol (Ground_Plaza à 0)
local BACKUP_NAME = "2026-12-12_obj018_anneau_tapis_avant"

local CS = game:GetService("CollectionService")
local SS = game:GetService("ServerStorage")
local CHS = game:GetService("ChangeHistoryService")

local report = {}
local function log(s)
	table.insert(report, s)
end

local function tones(c)
	local h, s = c:ToHSV()
	local pure = Color3.fromHSV(h, math.max(s, 0.85), 1)
	return pure
end

local function strokeFrame(parent, name, color, thickPx, transp, inset)
	local f = Instance.new("Frame")
	f.Name = name
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.Position = UDim2.fromScale(0.5, 0.5)
	f.Size = UDim2.new(1, -inset * 2, 1, -inset * 2)
	f.BackgroundTransparency = 1
	f.BorderSizePixel = 0
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(1, 0)
	c.Parent = f
	local s = Instance.new("UIStroke")
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Color = color
	s.Thickness = thickPx
	s.Transparency = transp
	pcall(function()
		s.BorderStrokePosition = Enum.BorderStrokePosition.Center
	end)
	s.Parent = f
	f.Parent = parent
	return f
end

-- Tapis : tout modèle taggé Treadmill (map + modèle de parcelle des Assets), avec une UseZone.
local targets = {}
for _, t in CS:GetTagged("Treadmill") do
	local inMap = t:IsDescendantOf(workspace)
	local inAssets = t:IsDescendantOf(game:GetService("ReplicatedStorage"))
	if (inMap or inAssets) and t.Parent and t.Parent:IsA("Model") then
		table.insert(targets, t)
	end
end
table.sort(targets, function(a, b)
	return a:GetFullName() < b:GetFullName()
end)
log(("%d tapis taggés Treadmill trouvés"):format(#targets))

local rec = if DRY_RUN then nil else CHS:TryBeginRecording("OBJ-018 : anneau au sol des tapis (12/12)")
local ok, err = pcall(function()
	local created = 0
	for _, t in targets do
		local plot = t.Parent
		local existing = plot:FindFirstChild(RING_NAME)
		if MODE == "RESTAURER" then
			log(("%s : %s"):format(plot:GetFullName(), existing and "anneau retiré" or "rien à restaurer"))
			if existing and not DRY_RUN then
				existing:Destroy()
			end
		else
			local uz = t:FindFirstChild("UseZone", true)
			if not (uz and uz:IsA("BasePart")) then
				log(("%s : PAS DE UseZone, ignoré"):format(t:GetFullName()))
			else
				-- hauteur du sol sous l'empreinte (rayon vers le bas, le tapis exclu)
				local rp = RaycastParams.new()
				rp.FilterType = Enum.RaycastFilterType.Exclude
				rp.FilterDescendantsInstances = { t }
				rp.RespectCanCollide = false
				local groundY = 0
				local isMap = t:IsDescendantOf(workspace)
				if isMap then
					local r = workspace:Raycast(Vector3.new(uz.Position.X, 10, uz.Position.Z), Vector3.new(0, -20, 0), rp)
					if r then
						groundY = r.Position.Y
					end
				else
					-- modèle des Assets : même hauteur que le bas du modèle de tapis
					local cf, size = t:GetBoundingBox()
					groundY = cf.Position.Y - size.Y / 2
				end
				local sx, sz = uz.Size.X, uz.Size.Z
				local _, yaw = uz.CFrame:ToEulerAnglesYXZ()
				local cf = CFrame.new(uz.Position.X, groundY + Y_ABOVE_GROUND - 0.025, uz.Position.Z) * CFrame.Angles(0, yaw, 0)
				log(("%s : anneau %.1f × %.1f, sol y %.2f, centre (%.1f, %.1f), yaw %.0f°, couleur #%s%s"):format(
					plot:GetFullName(), sx, sz, groundY, uz.Position.X, uz.Position.Z, math.deg(yaw), COLOR:ToHex(),
					existing and " (remplace l'existant)" or ""))
				if not DRY_RUN then
					if existing then
						existing:Destroy()
					end
					local p = Instance.new("Part")
					p.Name = RING_NAME
					p.Anchored = true
					p.CanCollide = false
					p.CanQuery = false
					p.CanTouch = false
					p.CastShadow = false
					p.Transparency = 1
					p.Size = Vector3.new(sx, 0.05, sz)
					p.CFrame = cf
					p:SetAttribute("RingKind", "Treadmill")
					p:SetAttribute("Note", "Anneau au sol du tapis (obj018_anneau_tapis.luau, 12/12) : décor seulement, taille = UseZone")
					local g = Instance.new("SurfaceGui")
					g.Name = "Ring"
					g.Face = Enum.NormalId.Top
					g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
					g.PixelsPerStud = PPS
					g.LightInfluence = 0
					pcall(function()
						g.Brightness = 3
					end)
					g.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
					g.Parent = p
					local fill = Instance.new("Frame")
					fill.Name = "Fill"
					fill.AnchorPoint = Vector2.new(0.5, 0.5)
					fill.Position = UDim2.fromScale(0.5, 0.5)
					fill.Size = UDim2.new(1, -math.floor(GLOW_B_STUDS * PPS), 1, -math.floor(GLOW_B_STUDS * PPS))
					fill.BackgroundColor3 = tones(COLOR)
					fill.BackgroundTransparency = FILL_TRANSPARENCY
					fill.BorderSizePixel = 0
					local fc = Instance.new("UICorner")
					fc.CornerRadius = UDim.new(1, 0)
					fc.Parent = fill
					fill.Parent = g
					local inset = math.floor(GLOW_B_STUDS * PPS / 2)
					strokeFrame(g, "GlowB", tones(COLOR), math.floor(GLOW_B_STUDS * PPS), 0.78, inset)
					strokeFrame(g, "GlowA", tones(COLOR), math.floor(GLOW_A_STUDS * PPS), 0.45, inset)
					strokeFrame(g, "Core", tones(COLOR), math.max(3, math.floor(CORE_STUDS * PPS)), 0, inset)
					p.Parent = plot
					created += 1
				end
			end
		end
	end
	if not DRY_RUN and MODE == "POSER" then
		local mb = SS:FindFirstChild("MapBackups")
		local f = mb and (mb:FindFirstChild(BACKUP_NAME) or Instance.new("Folder"))
		if f then
			f.Name = BACKUP_NAME
			f:SetAttribute("Note", "Rien d'existant modifié : seuls des TreadmillRing ajoutés ; retour : MODE = RESTAURER")
			f.Parent = mb
		end
		log(created .. " anneaux posés")
	end
end)
if rec then
	CHS:FinishRecording(rec, ok and Enum.FinishRecordingOperation.Commit or Enum.FinishRecordingOperation.Cancel)
end
print(table.concat(report, "\n"))
if not ok then
	error(err)
end
return string.format("%s : %d tapis%s", MODE, #targets, DRY_RUN and " (simulation, rien d'écrit)" or "")
