-- Steal a Shop, chef animation (10/12) : passant pirate de la zone 2 dans le DEV, au même contrat que NPC_Passerby_Z1_01
-- (L-585). En Edit, SANS Play, SANS caméra ; ne touche que ReplicatedStorage/Assets/Passersby/Models (et MapBackups), plus un
-- dossier temporaire Workspace/_TMP_ChefAnim_Z2, effacé à la fin (et au lancement suivant si une erreur l'a laissé).
-- 10/12 soir : la signature attendue (447991641, relevé du LAB) est écrite dans le script ; DRY_RUN et APPLY s'arrêtent
-- sans rien ranger si la tenue bâtie dans le DEV ne la reproduit pas.
-- Méthode : comme le Z1 (tools/clement/pnj_z1_dev_ranger.luau), le modèle est REBÂTI par code. La construction est la même
-- que celle du prototype validé du LAB (tools/clement/pnj_zones_lab_build.luau, partie « passant pirate », repasses du 01/12
-- comprises) : rig R15 standard ×1,0 (HumanoidDescription, couleurs par pièce, pas de BodyColors), Humanoid + Animator,
-- aucun script, pièces non ancrées, pivot au sol au centre, face -Z, accessoires Accessory + Handle + Attachment du corps
-- + soudures (comme le Z1). Rien n'est publié, rien n'est copié d'une place à l'autre.
--   ReplicatedStorage/Assets/Passersby/Models/NPC_Passerby_Z2_01 :
--     accessoires ACC_Pirate_Bandana, ACC_Pirate_Barbe, ACC_Pirate_Ceinture, ACC_Pirate_Mariniere, ACC_Pirate_Gilet ;
--     dossier Animations avec 5 objets Animation (publiés au nom du groupe par Clément le 10/12, ANIM-002) :
--     Idle, Walk, Look, Flee (contrat Animations.Passerby) et Shout (hors contrat : question à Cantin dans la liaison).
--   Le pirate n'a pas de caddie.
-- MODE :
--   "DRY_RUN" (par défaut) : bâtit le modèle hors du jeu (Parent = nil), contrôle tout, affiche ce qui serait fait et la
--     signature de la tenue ; rien n'est modifié.
--   "LAB_SIGNATURE" : à lancer dans le LAB ; affiche la signature de Workspace/_PROTO_PNJ/PROTO_Passant_Pirate. Elle doit
--     être identique à celle du DRY_RUN du DEV (sinon le prototype a changé depuis le 01/12 : s'arrêter et prévenir).
--   "APPLY" : range le modèle dans le DEV. Un NPC_Passerby_Z2_01 déjà là est d'abord copié dans
--     ServerStorage/MapBackups/2026-12-10_NPC_Passerby_Z2_01_avant. NPC_Passerby_Z1_01 n'est jamais touché.
-- Rejouable. Jeton DEV demandé au Chef de projet ; une ligne dans docs/claude/journal-studio.md après APPLY ; save_place ;
-- ContractChecker en Edit (0 ligne rouge attendue ; Shout peut sortir en orange « hors contrat »).
local MODE = "DRY_RUN"

local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local SS = game:GetService("ServerStorage")
local NAME = "NPC_Passerby_Z2_01"
local ANIMS = {
	{ "Idle", 107772907246982 },
	{ "Walk", 100560622879572 },
	{ "Look", 102642191753442 },
	{ "Flee", 75463302969872 },
	{ "Shout", 83759965714825 },
}
local out = {}
local function note(s: string) table.insert(out, s) end

local function need(parent: Instance, name: string): any
	local c = parent:FindFirstChild(name)
	assert(c, `{parent:GetFullName()} : {name} manquant`)
	return c
end
local function hex(h: string): Color3 return Color3.fromHex(h) end

-- signature de la tenue : chaque pièce d'accessoire dans le repère de la pièce du corps qui la porte (taille, position,
-- couleur, forme), triée ; plus les couleurs du corps. Identique au LAB et au DEV si la construction est la même.
local function signature(rig: Model): (string, number)
	local lines = {}
	local function r(x: number): string return string.format("%.2f", x) end
	for _, p in rig:GetChildren() do
		if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" then
			table.insert(lines, `corps {p.Name} {p.Color:ToHex()}`)
		end
	end
	for _, acc in rig:GetChildren() do
		if acc:IsA("Accessory") then
			local h = acc:FindFirstChild("Handle")
			local body: BasePart? = nil
			for _, j in acc:GetDescendants() do
				if j:IsA("JointInstance") then
					for _, q in { j.Part0, j.Part1 } do if q and not q:IsDescendantOf(acc) then body = q end end
				elseif j:IsA("Constraint") then
					for _, a in { j.Attachment0, j.Attachment1 } do
						if a and not a:IsDescendantOf(acc) and a.Parent and a.Parent:IsA("BasePart") then body = a.Parent end
					end
				end
			end
			assert(h and body, `{acc.Name} : pas de Handle ou pas de liaison au corps`)
			for _, p in acc:GetDescendants() do
				if p:IsA("BasePart") then
					local o = (body :: BasePart).CFrame:ToObjectSpace(p.CFrame)
					local x, y, z = o:ToEulerAnglesXYZ()
					table.insert(lines, `{acc.Name}/{p.Name} sur {(body :: BasePart).Name} s {r(p.Size.X)} {r(p.Size.Y)} {r(p.Size.Z)} o {r(o.X)} {r(o.Y)} {r(o.Z)} a {r(math.deg(x))} {r(math.deg(y))} {r(math.deg(z))} {p.Color:ToHex()} {p.Shape.Name}`)
				end
			end
		end
	end
	table.sort(lines)
	local s = table.concat(lines, "\n")
	local hsh = 0
	for i = 1, #s do hsh = (hsh * 31 + string.byte(s, i)) % 2147483647 end
	return s, hsh
end

if MODE == "LAB_SIGNATURE" then
	local proto = workspace:FindFirstChild("_PROTO_PNJ") and workspace._PROTO_PNJ:FindFirstChild("PROTO_Passant_Pirate")
	assert(proto, "Workspace/_PROTO_PNJ/PROTO_Passant_Pirate absent : ce mode se lance dans le LAB")
	local s, h = signature(proto)
	return `signature LAB {h} ({#string.split(s, "\n")} lignes)\n{s}`
end
assert(MODE == "DRY_RUN" or MODE == "APPLY", "MODE inconnu : " .. tostring(MODE))

local Assets = need(RS, "Assets")
local Passersby = need(Assets, "Passersby")
local Models = need(Passersby, "Models")
local z1 = Models:FindFirstChild("NPC_Passerby_Z1_01")
assert(z1, "Passersby/Models/NPC_Passerby_Z1_01 absent : ce n'est pas le DEV attendu")

-- ------------------------------------------------------------------ construction (pnj_zones_lab_build.luau, 01/12)
local function block(parent: Instance, name: string, size: Vector3, cf: CFrame, color: string, shape: Enum.PartType?, material: Enum.Material?): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cf
	p.Color = hex(color)
	p.Material = material or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	if shape then p.Shape = shape end
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.Massless = true
	p.Anchored = false
	p.Parent = parent
	return p
end
type Piece = { n: string, s: Vector3, o: CFrame, c: string, shape: Enum.PartType?, m: Enum.Material? }
local function P(n, sx, sy, sz, ox, oy, oz, c, rx, ry, rz, shape, m): Piece
	return { n = n, s = Vector3.new(sx, sy, sz), o = CFrame.new(ox, oy, oz) * CFrame.Angles(math.rad(rx or 0), math.rad(ry or 0), math.rad(rz or 0)), c = c, shape = shape, m = m }
end
local function accessory(rig: Model, name: string, bodyPartName: string, attName: string, pieces: { Piece })
	local body = need(rig, bodyPartName) :: BasePart
	local acc = Instance.new("Accessory")
	acc.Name = name
	local handle
	for i, pc in pieces do
		local p = block(acc, if i == 1 then "Handle" else pc.n, pc.s, body.CFrame * pc.o, pc.c, pc.shape, pc.m)
		if i == 1 then
			handle = p
		else
			local w = Instance.new("Weld")
			w.Name = "AccessoryPartWeld"
			w.Part0 = handle
			w.Part1 = p
			w.C0 = handle.CFrame:ToObjectSpace(p.CFrame)
			w.Parent = p
		end
	end
	local bodyAtt = need(body, attName) :: Attachment
	local a = Instance.new("Attachment")
	a.Name = attName
	a.CFrame = handle.CFrame:ToObjectSpace(bodyAtt.WorldCFrame)
	a.Parent = handle
	local w = Instance.new("Weld")
	w.Name = "AccessoryWeld"
	w.Part0 = handle
	w.Part1 = body
	w.C0 = handle.CFrame:ToObjectSpace(body.CFrame)
	w.Parent = handle
	acc.Parent = rig
end

local PSKIN = "#E8B48A"
local COLORS = {
	Head = PSKIN, LeftHand = PSKIN, RightHand = PSKIN, LeftLowerArm = PSKIN, RightLowerArm = PSKIN,
	UpperTorso = "#F3F3F3", LeftUpperArm = "#F3F3F3", RightUpperArm = "#F3F3F3",
	LowerTorso = "#B3262D", LeftUpperLeg = "#2B2525", RightUpperLeg = "#2B2525", LeftLowerLeg = "#2B2525", RightLowerLeg = "#2B2525",
	LeftFoot = "#1B1B24", RightFoot = "#1B1B24",
}
local rig = Players:CreateHumanoidModelFromDescription(Instance.new("HumanoidDescription"), Enum.HumanoidRigType.R15)
rig.Name = NAME
for _, d in rig:GetDescendants() do
	if d:IsA("LuaSourceContainer") then d:Destroy() end
end
for part, col in COLORS do
	local p = rig:FindFirstChild(part)
	if p and p:IsA("BasePart") then p.Color = hex(col) end
end
local hum = need(rig, "Humanoid") :: Humanoid
local bc = rig:FindFirstChildOfClass("BodyColors")
if bc then bc:Destroy() end
local hd = hum:FindFirstChildOfClass("HumanoidDescription")
if hd then
	hd.HeadColor, hd.TorsoColor = hex(PSKIN), hex("#F3F3F3")
	hd.LeftArmColor, hd.RightArmColor = hex("#F3F3F3"), hex("#F3F3F3")
	hd.LeftLegColor, hd.RightLegColor = hex("#2B2525"), hex("#2B2525")
end
if not hum:FindFirstChildOfClass("Animator") then Instance.new("Animator").Parent = hum end
local anims = Instance.new("Folder")
anims.Name = "Animations"
anims.Parent = rig
for _, a in ANIMS do
	local an = Instance.new("Animation")
	an.Name = a[1]
	an.AnimationId = "rbxassetid://" .. tostring(a[2])
	an.Parent = anims
end
-- Comme dans le LAB (npc() de pnj_zones_lab_build.luau), le rig est posé dans le Workspace AVANT les accessoires : Roblox
-- y redimensionne alors les Handle des accessoires et recale leurs pièces (relevé du LAB du 10/12, signature 447991641 :
-- Bandana 1,18 au lieu de 1,22, Gilet 1,94 × 1,72 au lieu de 2,0 × 1,62, etc.). Bâti hors du Workspace, le modèle n'aurait
-- pas ces tailles. Dossier temporaire _TMP_ChefAnim_Z2, effacé à la fin (Edit : pas de physique, rien ne tombe).
local tmpOld = workspace:FindFirstChild("_TMP_ChefAnim_Z2")
if tmpOld then tmpOld:Destroy() end
local tmp = Instance.new("Folder")
tmp.Name = "_TMP_ChefAnim_Z2"
tmp.Parent = workspace
rig.Parent = tmp
-- au sol à y 0, pivot au centre, face -Z (comme NPC_Passerby_Z1_01)
rig:PivotTo(CFrame.new(0, 4, 0))
local bcf, bsize = rig:GetBoundingBox()
rig:PivotTo(rig:GetPivot() + Vector3.new(0, -(bcf.Position.Y - bsize.Y / 2), 0))

accessory(rig, "ACC_Pirate_Bandana", "Head", "HatAttachment", {
	P("Band", 1.22, 0.3, 1.22, 0, 0.55, 0, "#D7263D"),
	P("Top", 1.0, 0.1, 1.0, 0, 0.72, 0, "#D7263D"),
	P("Knot", 0.3, 0.24, 0.14, -0.3, 0.5, 0.67, "#B3262D"),
	P("TailA", 0.16, 0.4, 0.06, -0.24, 0.22, 0.62, "#D7263D", 0, 0, -10),
	P("TailB", 0.16, 0.34, 0.06, -0.4, 0.25, 0.62, "#D7263D", 0, 0, 14),
})
accessory(rig, "ACC_Pirate_Barbe", "Head", "FaceFrontAttachment", {
	P("Beard", 0.92, 0.26, 0.12, 0, -0.44, -0.53, "#5A3520"),
	P("Chin", 0.6, 0.1, 0.12, 0, -0.52, -0.47, "#5A3520"),
	P("Earring", 0.14, 0.14, 0.14, 0.62, -0.02, 0, "#FFC21A", 0, 0, 0, Enum.PartType.Ball),
})
accessory(rig, "ACC_Pirate_Ceinture", "LowerTorso", "WaistCenterAttachment", {
	P("Sash", 2.0, 0.26, 1.04, 0, 0.08, 0, "#B3262D"),
	P("Knot", 0.3, 0.3, 0.08, 0.6, 0.02, 0.55, "#8E1C22"),
})
accessory(rig, "ACC_Pirate_Mariniere", "UpperTorso", "BodyFrontAttachment", {
	P("Stripe1", 1.955, 0.13, 1.04, 0, 0.45, 0, "#1E3F8A"),
	P("Stripe2", 1.955, 0.13, 1.04, 0, 0.1, 0, "#1E3F8A"),
	P("Stripe3", 1.955, 0.13, 1.04, 0, -0.25, 0, "#1E3F8A"),
	P("Stripe4", 1.955, 0.13, 1.04, 0, -0.6, 0, "#1E3F8A"),
})
accessory(rig, "ACC_Pirate_Gilet", "UpperTorso", "BodyBackAttachment", {
	P("Back", 2.0, 1.62, 0.06, 0, 0.02, 0.54, "#6B3E1F"),
	P("FrontL", 0.62, 1.62, 0.06, -0.69, 0.02, -0.54, "#6B3E1F"),
	P("FrontR", 0.62, 1.62, 0.06, 0.69, 0.02, -0.54, "#6B3E1F"),
	P("ShoulderL", 0.36, 0.06, 1.1, -0.78, 0.86, 0, "#6B3E1F"),
	P("ShoulderR", 0.36, 0.06, 1.1, 0.78, 0.86, 0, "#6B3E1F"),
})
for _, d in rig:GetDescendants() do
	if d:IsA("BasePart") then d.Anchored = false end
end
-- attendre le redimensionnement des accessoires par Roblox (Handle du bandana : 1,22 -> 1,18), 3 s au plus
local bandana = rig:FindFirstChild("ACC_Pirate_Bandana")
local t0 = os.clock()
while os.clock() - t0 < 3 and bandana and math.abs(bandana.Handle.Size.X - 1.22) < 0.005 do task.wait(0.1) end
note(`Handle du bandana après pose dans le Workspace : {string.format("%.3f", bandana.Handle.Size.X)} (LAB : 1,18)`)

-- ------------------------------------------------------------------ contrôles (même contrat que le Z1)
local nScripts, nParts, nAcc = 0, 0, 0
for _, d in rig:GetDescendants() do
	if d:IsA("LuaSourceContainer") then nScripts += 1 end
	if d:IsA("BasePart") then nParts += 1 end
	if d:IsA("Accessory") then nAcc += 1 end
end
assert(nScripts == 0, "script trouvé dans le modèle")
assert(rig:FindFirstChild("HumanoidRootPart") and hum:FindFirstChildOfClass("Animator"), "HumanoidRootPart ou Animator manquant")
for _, a in ANIMS do
	local an = anims:FindFirstChild(a[1])
	assert(an and an:IsA("Animation") and an.AnimationId ~= "rbxassetid://" and an.AnimationId ~= "", `Animation {a[1]} vide`)
end
-- le Z1 : mêmes enfants obligatoires, et type de liaison de ses accessoires (pour comparer)
local function joints(m: Model): string
	local t = {}
	for _, acc in m:GetChildren() do
		if acc:IsA("Accessory") then
			for _, j in acc:GetDescendants() do
				if (j:IsA("JointInstance") or j:IsA("Constraint")) then t[j.ClassName] = (t[j.ClassName] or 0) + 1 end
			end
		end
	end
	local s = {}
	for k, v in t do table.insert(s, `{k} ×{v}`) end
	table.sort(s)
	return table.concat(s, ", ")
end
local z1hum = z1:FindFirstChildOfClass("Humanoid")
note(`Z1 : Humanoid {z1hum ~= nil}, Animator {z1hum ~= nil and z1hum:FindFirstChildOfClass("Animator") ~= nil}, Animations {z1:FindFirstChild("Animations") ~= nil}, liaisons des accessoires : {joints(z1)}`)
note(`Z2 : {nParts} pièces, {nAcc} accessoires, 0 script, 5 Animation, liaisons des accessoires : {joints(rig)}`)
local LAB_SIG = 447991641 -- relevé du LAB du 10/12 (anim002_signature_LAB_2026-12-10.txt, 34 lignes)
local sigText, sig = signature(rig)
note(`signature de la tenue : {sig} (LAB : {LAB_SIG}) -> {if sig == LAB_SIG then "IDENTIQUE" else "DIFFÉRENTE"}`)
if sig ~= LAB_SIG then
	tmp:Destroy()
	return table.concat(out, "\n") .. "\nARRÊT : la tenue ne reproduit pas le prototype du LAB ; rien n'est rangé. Lignes du DEV :\n" .. sigText
end
local pcf = rig:GetPivot()
note(`pivot {string.format("%.2f, %.2f, %.2f", pcf.X, pcf.Y, pcf.Z)} ; regard {string.format("%.2f, %.2f, %.2f", pcf.LookVector.X, pcf.LookVector.Y, pcf.LookVector.Z)} (Z1 : {string.format("%.2f", z1:GetPivot().Y)} de haut)`)

local existing = Models:FindFirstChild(NAME)
if MODE == "DRY_RUN" then
	tmp:Destroy()
	note(if existing then `DRY_RUN : {NAME} existe déjà ; APPLY le sauvegarderait dans MapBackups/2026-12-10_{NAME}_avant puis le remplacerait` else `DRY_RUN : APPLY rangerait {NAME} dans Passersby/Models`)
	note("DRY_RUN : rien n'a été modifié")
	return table.concat(out, "\n")
end

-- APPLY
if existing then
	local backups = need(SS, "MapBackups")
	local bname = `2026-12-10_{NAME}_avant`
	local prev = backups:FindFirstChild(bname)
	if prev then prev:Destroy() end
	local b = existing:Clone()
	b.Name = bname
	b.Parent = backups
	existing:Destroy()
	note(`ancien {NAME} sauvegardé dans MapBackups/{bname}`)
end
rig.Parent = Models
tmp:Destroy()
local _, sig2 = signature(rig)
assert(sig2 == LAB_SIG, `signature changée après le rangement ({sig2}) : à vérifier`)
assert(z1.Parent == Models, "NPC_Passerby_Z1_01 a bougé : on arrête")
note(`APPLY : {NAME} rangé dans ReplicatedStorage/Assets/Passersby/Models ; Z1 intact ; save_place puis ContractChecker`)
return table.concat(out, "\n")
