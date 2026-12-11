--!nocheck
-- tools/clement/hub/hub_zones_anneau_v2.luau (Chef de projet, 11/12/2026)
-- Clément, 11/12, sur une capture du stand du hub : « C'est horrible, ça doit ressembler à ça », avec en référence
-- (puis : « Les anneaux doivent être par couleur de la zone : weapon rouge, roue violet etc. » : chaque anneau garde
-- la couleur de son ancienne zone, lue dans sa SurfaceGui ; le cyan de la référence ne sert que de repli)
-- un anneau lumineux cyan, net et doux, sous un stand et sous un coffre (jeu « Lasso »).
-- Les zones au sol du hub (GroundZone rectangulaire sous les 4 stands, GroundDisc rond sous la roue, le cadeau et le
-- noob, faites par hub_zones_sol.luau) avaient des bandes concentriques. Ce script pose à la place UN anneau rond :
--   - un trait vif au bord (Core) ;
--   - deux halos autour, de plus en plus larges et transparents (GlowA, GlowB) ;
--   - un voile très léger à l'intérieur (Fill).
-- Le tout dans une SurfaceGui en PixelsPerStud, LightInfluence 0, sur une pièce carrée invisible `GroundRing` posée
-- au même centre que l'ancienne zone : vue de la caméra, le cercle devient une ellipse, comme sur la référence.
-- L'ancienne zone n'est pas supprimée : sa SurfaceGui est seulement coupée (Enabled = false), ses particules restent.
-- Rien n'est touché aux plaques ShopPad ni à la WheelZone (ce qui ouvre les écrans) : seul le visuel change.
-- Décor seulement : aucun script, sans collision, sans requête, sans toucher.
--
-- Utilisation (Edit, sans Play) : DRY_RUN = true d'abord (liste ce qui serait fait), puis DRY_RUN = false.
-- Retour arrière : MODE = "RESTAURER" (détruit les GroundRing, rallume les anciennes SurfaceGui).

local DRY_RUN = true
local MODE = "POSER" -- "POSER" ou "RESTAURER"

local REPLI = Color3.fromRGB(80, 235, 255) -- cyan de la référence, si l'ancienne zone n'a pas de couleur lisible

-- couleur de l'ancienne zone : le Fill de sa SurfaceGui (hub_zones_sol.luau), sinon le premier cadre coloré
local function zoneColor(gui)
	if not gui then return REPLI end
	local fill = gui:FindFirstChild("Fill", true)
	if fill and fill:IsA("GuiObject") then return fill.BackgroundColor3 end
	for _, d in gui:GetDescendants() do
		if d:IsA("UIStroke") then return d.Color end
		if d:IsA("Frame") and d.BackgroundTransparency < 1 then return d.BackgroundColor3 end
	end
	return REPLI
end
-- v3 (11/12, capture de la v2 : rouge sorti orange et rose pâle, roue rose délavée) : couleurs pleines et saturées,
-- et les deux couleurs dites par Clément (« weapon rouge, roue violet ») imposées.
local IMPOSEES = { Weapon = Color3.fromRGB(255, 40, 40), Wheel = Color3.fromRGB(150, 70, 255) }
local function imposee(model)
	for key, c in IMPOSEES do
		if string.find(model.Name, key) then return c end
	end
	return nil
end
local function tones(c)
	local h, s = c:ToHSV()
	local pure = Color3.fromHSV(h, math.max(s, 0.85), 1)
	return pure, pure, pure
end
local PPS = 24 -- pixels par stud de la SurfaceGui
local CORE_STUDS = 0.32 -- épaisseur du trait vif
local GLOW_A_STUDS = 0.7
local GLOW_B_STUDS = 1.6
local FILL_TRANSPARENCY = 0.86
local MARGIN = 1.0 -- studs ajoutés au rayon de l'ancienne zone
local Y_TOP = 0.13 -- dessus de l'anneau (le damier est à 0,03, les anciennes zones à 0,07 à 0,12)

local hub = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Hub")
assert(hub, "Map/Hub introuvable")

local report = {}
local function log(s) table.insert(report, s) end

local zones = {}
for _, grp in { hub:FindFirstChild("Stalls"), hub:FindFirstChild("Zones") } do
	if grp then
		for _, d in grp:GetDescendants() do
			if d:IsA("BasePart") and (d.Name == "GroundZone" or d.Name == "GroundDisc") then table.insert(zones, d) end
		end
	end
end
log(("%d zones au sol trouvées"):format(#zones))

local function strokeFrame(parent, name, color, thickPx, transp, inset)
	local f = Instance.new("Frame")
	f.Name = name
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.Position = UDim2.fromScale(0.5, 0.5)
	f.Size = UDim2.new(1, -inset * 2, 1, -inset * 2)
	f.BackgroundTransparency = 1
	f.BorderSizePixel = 0
	local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(1, 0); c.Parent = f
	local s = Instance.new("UIStroke")
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Color = color
	s.Thickness = thickPx
	s.Transparency = transp
	pcall(function() s.BorderStrokePosition = Enum.BorderStrokePosition.Center end)
	s.Parent = f
	f.Parent = parent
	return f
end

for _, z in zones do
	local model = z.Parent
	local old = z:FindFirstChildWhichIsA("SurfaceGui")
	local existing = model:FindFirstChild("GroundRing")
	if MODE == "RESTAURER" then
		log(("%s : %s"):format(model:GetFullName(), existing and "anneau retiré, ancienne zone rallumée" or "rien à restaurer"))
		if not DRY_RUN then
			if existing then existing:Destroy() end
			if old then old.Enabled = true end
		end
	else
		-- v3 : centre sur ce qui ouvre l'écran (ShopPad des stands, Zone/WheelZone de la roue), sinon sur l'ancienne zone ;
		-- forme de l'ancienne zone : rectangle à bouts ronds sous les stands (GroundZone), cercle ailleurs (GroundDisc).
		local trig = model:FindFirstChild("ShopPad", true) or model:FindFirstChild("WheelZone", true) or model:FindFirstChild("Zone", true)
		if trig and not trig:IsA("BasePart") then trig = nil end
		local center = trig and trig.Position or z.Position
		local sx, sz
		if z.Name == "GroundZone" then sx, sz = z.Size.X, z.Size.Z else local m = math.max(z.Size.X, z.Size.Z); sx, sz = m, m end
		local d = math.max(sx, sz)
		local base = imposee(model) or zoneColor(old)
		local CORE, GLOW, FILL = tones(base)
		log(("%s : anneau %.1f × %.1f, couleur #%s, centré sur %s (ancienne zone %.1f × %.1f, %s)"):format(
			model:GetFullName(), sx, sz, base:ToHex(), trig and trig.Name or "l'ancienne zone", z.Size.X, z.Size.Z, z.Name))
		if not DRY_RUN then
			if existing then existing:Destroy() end
			local p = Instance.new("Part")
			p.Name = "GroundRing"
			p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.CastShadow = false
			p.Transparency = 1
			p.Size = Vector3.new(sx, 0.05, sz)
			local _, yaw = z.CFrame:ToEulerAnglesYXZ()
			p.CFrame = CFrame.new(center.X, Y_TOP - 0.025, center.Z) * CFrame.Angles(0, yaw, 0)
			p:SetAttribute("Note", "Anneau au sol v2 (hub_zones_anneau_v2.luau, 11/12) ; l'ancienne zone " .. z.Name .. " garde ses particules, sa SurfaceGui est coupée")
			local g = Instance.new("SurfaceGui")
			g.Name = "Ring"
			g.Face = Enum.NormalId.Top
			g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
			g.PixelsPerStud = PPS
			g.LightInfluence = 0
			pcall(function() g.Brightness = 3 end)
			g.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
			g.Parent = p
			-- voile intérieur
			local fill = Instance.new("Frame")
			fill.Name = "Fill"; fill.AnchorPoint = Vector2.new(0.5, 0.5); fill.Position = UDim2.fromScale(0.5, 0.5)
			fill.Size = UDim2.new(1, -math.floor(GLOW_B_STUDS * PPS), 1, -math.floor(GLOW_B_STUDS * PPS))
			fill.BackgroundColor3 = FILL; fill.BackgroundTransparency = FILL_TRANSPARENCY; fill.BorderSizePixel = 0
			local fc = Instance.new("UICorner"); fc.CornerRadius = UDim.new(1, 0); fc.Parent = fill
			fill.Parent = g
			-- halos puis trait vif, tous centrés sur le même cercle (à GLOW_B de l'extérieur)
			local inset = math.floor(GLOW_B_STUDS * PPS / 2)
			strokeFrame(g, "GlowB", GLOW, math.floor(GLOW_B_STUDS * PPS), 0.78, inset)
			strokeFrame(g, "GlowA", GLOW, math.floor(GLOW_A_STUDS * PPS), 0.45, inset)
			strokeFrame(g, "Core", CORE, math.max(3, math.floor(CORE_STUDS * PPS)), 0, inset)
			p.Parent = model
			if old then old.Enabled = false end
		end
	end
end

log(DRY_RUN and "DRY_RUN : rien n'a changé" or "écrit")
print(table.concat(report, "\n"))
return table.concat(report, "\n")
