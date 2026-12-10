
-- Ambiance de la zone : particules NATIVES sans script (cendres et braises du cratere, vapeur du geyser). Le Lighting n'est pas touche (pas d'Atmosphere, pas de ColorCorrection :
-- les valeurs proposees a Cantin sont dans l'attribut Ambiance_Proposee du pilote). Aucun Highlight, aucune autre lumiere que les 2 PointLight de chaque magasin (4 au total).
-- A lancer APRES zone4_03 (volcan) et zone4_04 (geyser). Les emetteurs sont sur des pieces d'ancrage invisibles (CanQuery coupe).
local pilote = workspace:FindFirstChild(PILOTE)
if not pilote then
	note("[Z4 06] ARRET : pilote absent. Rien n'a ete touche.")
	return fin()
end
local box = Instance.new("Folder")
box.Name = "Z4_Ambiance"
local relief = pilote:FindFirstChild("Z4_Relief")
local volc = relief and relief:FindFirstChild("Volcan")
local craterY = (volc and volc:GetAttribute("CratereY")) or 201
local craterX = (volc and volc:GetAttribute("CratereX")) or 1355      -- 10/12 : volcan de fond derriere le mur nord (x 1262 a 1448, z 326 a 564, sommet y 201)
local craterZ = (volc and volc:GetAttribute("CratereZ")) or 445
if not volc then note("   volcan absent (zone4_03 pas lance) : cratere suppose a y 201, x 1355, z 445.") end
local geyserTop = 8
local gy = pilote:FindFirstChild("Z4_Grappes") and pilote.Z4_Grappes:FindFirstChild("Grappe_C_Mare") and pilote.Z4_Grappes.Grappe_C_Mare:FindFirstChild("Geyser")
local geyserX, geyserZ = 1376, 112
if gy then
	local mn, mx = aabbOf(meshParts(gy))
	geyserTop = mx.Y; geyserX = (mn.X + mx.X) / 2; geyserZ = (mn.Z + mx.Z) / 2
else
	note("   geyser absent (zone4_04 pas lance) : sommet suppose a y 8.")
end

local function anchor(name, x, y, z)
	local p = mk(box, name, x, y, z, 1, 1, 1, "FFFFFF", "S", { tr = 1, query = false })
	return p
end
local function emitter(parent, name, props)
	local e = Instance.new("ParticleEmitter")
	e.Name = name
	for k, v in props do e[k] = v end
	e.Parent = parent
	return e
end
-- cendres : colonne grise chaude qui monte et s'etale (grosses particules lentes)
local a1 = anchor("Ancre_Cendres", craterX, craterY + 1, craterZ)
emitter(a1, "Cendres", {
	Rate = 9, Lifetime = NumberRange.new(9, 14), Speed = NumberRange.new(10, 16), SpreadAngle = Vector2.new(18, 18), Acceleration = Vector3.new(6, 1, 2),
	Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-8, 8), LightEmission = 0, LightInfluence = 1,
	Color = ColorSequence.new(hex("8C7B6B"), hex("4E3F36")),
	Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 26), NumberSequenceKeypoint.new(0.5, 54), NumberSequenceKeypoint.new(1, 86) }),     -- 10/12 : x1,6 (le volcan est a 430 de la rue)
	Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(0.7, 0.75), NumberSequenceKeypoint.new(1, 1) }),
	EmissionDirection = Enum.NormalId.Top,
})
-- braises : petits points orange qui jaillissent du cratere
local a2 = anchor("Ancre_Braises", craterX, craterY - 4, craterZ)
emitter(a2, "Braises", {
	Rate = 5, Lifetime = NumberRange.new(3, 5), Speed = NumberRange.new(24, 38), SpreadAngle = Vector2.new(28, 28), Acceleration = Vector3.new(0, -10, 0),
	LightEmission = 1, LightInfluence = 0, Color = ColorSequence.new(hex("FF8A3D"), hex("E23B1E")),
	Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1.4), NumberSequenceKeypoint.new(1, 0.2) }),
	Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) }),
	EmissionDirection = Enum.NormalId.Top,
})
-- vapeur du geyser : blanc chaud
local a3 = anchor("Ancre_Vapeur", geyserX, geyserTop, geyserZ)
emitter(a3, "Vapeur", {
	Rate = 9, Lifetime = NumberRange.new(3, 4.5), Speed = NumberRange.new(14, 22), SpreadAngle = Vector2.new(8, 8), Acceleration = Vector3.new(0, 2, 0),
	Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-20, 20), LightEmission = 0.1, LightInfluence = 1,
	Color = ColorSequence.new(hex("F2E6D0"), hex("D9C8AA")),
	Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 4), NumberSequenceKeypoint.new(1, 16) }),
	Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 1) }),
	EmissionDirection = Enum.NormalId.Top,
})
note("1. ambiance : 3 emetteurs natifs (cendres, braises, vapeur), 3 pieces d'ancrage invisibles ; aucune lumiere ajoutee ; Lighting intact.")

local parts, scripts, highlights, tags = stats(box)
local lights = 0
for _, d in pilote:GetDescendants() do if d:IsA("PointLight") then lights += 1 end end
note(("2. %d piece(s), %d script, %d Highlight, %d tag ; PointLight dans tout le pilote : %d (4 au plus)."):format(parts, scripts, highlights, tags, lights))

if DRY_RUN then
	box:Destroy()
	note("[Z4 06] DRY_RUN termine : rien n'a ete ecrit.")
else
	CS:SetWaypoint("zone4_06 debut")
	local nm, n = backup(pilote)
	note(("   sauvegarde : MapBackups/%s (%d descendants)."):format(nm, n))
	local old = pilote:FindFirstChild("Z4_Ambiance")
	if old then old:Destroy() end
	box.Parent = pilote
	CS:SetWaypoint("zone4_06 fin")
	note("[Z4 06] ambiance posee. Les particules ne naissent pas si une fenetre Roblox Player est devant Studio. Sauvegarder le .rbxl, ajouter la ligne du journal de Studio.")
end
return fin()
