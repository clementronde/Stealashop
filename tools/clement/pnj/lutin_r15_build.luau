--!nocheck
-- Steal a Shop, modeles-objets (08/12), tache OBJ-010 : le lutin de Noel (passant de la zone 3) en vrai rig R15 reduit.
-- Planche validee par Clement le 08/12 : StealAShop-Art/References/Personnages/PNJ_Noel_2026-12-08/lutin_v2.png.
-- A lancer dans le LAB seulement (Voler une boutique [LAB], PlaceId 97573431489081), en Edit, SANS Play, par l'executant Studio.
-- Rejouable : le dossier Workspace/_PROTO_PNJ_NOEL est recree a chaque lancement ; l'ancien est d'abord copie dans
--   ServerStorage/MapBackups/<date>_PNJ_NOEL (suffixe _n si le nom existe). Rien d'autre n'est touche : ni Workspace/Map,
--   ni ReplicatedStorage/Assets, ni ServerStorage/AnimRigs (clone en lecture seule), ni Lighting, ni les 4 dossiers d'Ironix.
-- Aucun script, aucun Highlight, aucun tag, aucun attribut de jeu, aucun credit Meshy.
-- Apres le lancement : l'executant enregistre la place (save_place), prend les captures et ajoute la ligne du journal de Studio.
--
-- Ce que le script construit dans Workspace/_PROTO_PNJ_NOEL :
--   NPC_Lutin_Rouge   bonnet rouge, tunique verte (planche, vue de gauche)
--   NPC_Lutin_Vert    bonnet vert, tunique rouge (variante de la planche)
--   Echelle_R15       R15 gris de 5 studs pour comparer (a jeter ensuite)
--   Sol_Apercu        dalle grise ancree pour les captures (a jeter ensuite)
-- Chaque lutin : clone d'un rig R15 de Clement (Rig_Witness d'abord), vetements et accessoires retires, tete grossie de 1,3x
-- (cou recale), ScaleTo pour tenir en 3,2 studs bonnet compris, puis un costume en Parts soudees (Weld) aux membres, toutes
-- Massless, CanCollide/CanTouch/CanQuery coupes, SmoothPlastic, sans texture. Les Motor6D / AnimationConstraint du rig ne sont
-- jamais renommes ni deplaces (seul le cou est recale apres le grossissement de la tete).
--
-- v2 (08/12, apres le lancement dans le LAB) : HipHeight et hauteur relus apres attente (settle) sur les coins reels des pieces ;
--   pieds poses a ORIGIN.Y par relecture ; oreilles et bonnet en chaines de blocs (plus de WedgePart) ; pointe de botte recourbee ;
--   peau #FFC63A. Les ecarts (oreilles < 0,25 stud, hauteur hors 3,0-3,4, pieds hors sol) sont imprimes.
--
-- Reglages (modifiables en tete de fichier) :
local LAB_PLACE_ID = 97573431489081
local DEV_PLACE_ID = 131580149465482
local DATE = "2026-12-08"
local FOLDER_NAME = "_PROTO_PNJ_NOEL"
local ORIGIN = Vector3.new(-4000, 500, 1800)  -- sol de l'apercu ; le script signale si la zone n'est pas vide
local TARGET_HEIGHT = 3.2                      -- studs, bonnet compris
local HEAD_K = 1.3                             -- grossissement de la tete avant ScaleTo
local AVATAR_HEIGHT = 5.0                      -- hauteur de l'avatar d'echelle (Echelle_R15)
local HEAD_MODE = "Block"                      -- "Block" : tete cubique en Part soudee (tete d'origine invisible) ; "Mesh" : tete d'origine coloree + Decal

local Players = game:GetService("Players")
local SS = game:GetService("ServerStorage")
local CS = game:GetService("ChangeHistoryService")
local CollectionService = game:GetService("CollectionService")

local out = {}
local function note(s) table.insert(out, s) end
local function fin() local r = table.concat(out, "\n"); print(r); return r end

if game.PlaceId == DEV_PLACE_ID then
	note("[OBJ-010] ARRET : c'est le DEV, ce script se lance dans le LAB seulement. Rien n'a ete touche.")
	return fin()
end
if game.PlaceId ~= LAB_PLACE_ID then
	note(("[OBJ-010] ARRET : PlaceId %d, attendu le LAB (%d). Rien n'a ete touche."):format(game.PlaceId, LAB_PLACE_ID))
	return fin()
end

-- ------------------------------------------------------------------ couleurs de la planche
local function hex(h: string): Color3 return Color3.fromHex(h) end
-- Peau : la planche donne #F8D048, mais sous l'eclairage « Adapte » (ambiance lavande) il vire au vert-jaune a l'ecran ;
-- on prend un jaune plus chaud, #FFC63A, qui reste jaune une fois eclaire (v2, retour du Chef de projet).
local SKIN, RED, GREEN, CREAM, BROWN, GOLD = "FFC63A", "C82322", "126036", "FFF4D9", "5D3626", "CA9B42"

CS:SetWaypoint("OBJ-010 lutin debut")

-- ------------------------------------------------------------------ dossier : sauvegarde de l'ancien puis recreation
local mb = SS:FindFirstChild("MapBackups")
if not mb then
	mb = Instance.new("Folder")
	mb.Name = "MapBackups"
	mb.Parent = SS
end
local old = workspace:FindFirstChild(FOLDER_NAME)
if old then
	local bname = ("%s_PNJ_NOEL"):format(DATE)
	local nm, k = bname, 1
	while mb:FindFirstChild(nm) do k += 1; nm = bname .. "_" .. k end
	local bk = old:Clone()
	bk.Name = nm
	bk.Parent = mb
	note(("sauvegarde de l'ancien dossier : ServerStorage/MapBackups/%s (%d descendants)."):format(nm, #bk:GetDescendants()))
	old:Destroy()
end
-- zone libre ? (apres avoir retire l'ancien dossier)
do
	local near = workspace:GetPartBoundsInBox(CFrame.new(ORIGIN + Vector3.new(3, 5, 0)), Vector3.new(30, 14, 14))
	if #near > 0 then
		note(("ATTENTION : %d pieces deja presentes autour de ORIGIN %s : changer ORIGIN en tete de fichier si besoin."):format(#near, tostring(ORIGIN)))
	end
end
local root = Instance.new("Folder")
root.Name = FOLDER_NAME
root.Parent = workspace

local GROUND_Y = ORIGIN.Y
local floorPart = Instance.new("Part")
floorPart.Name = "Sol_Apercu"
floorPart.Anchored = true
floorPart.Size = Vector3.new(40, 1, 24)
floorPart.CFrame = CFrame.new(ORIGIN.X + 3, GROUND_Y - 0.5, ORIGIN.Z)
floorPart.Color = hex("C9CDD3")
floorPart.Material = Enum.Material.SmoothPlastic
floorPart.TopSurface = Enum.SurfaceType.Smooth
floorPart.BottomSurface = Enum.SurfaceType.Smooth
floorPart.CanCollide = false
floorPart.CanTouch = false
floorPart.CanQuery = false
floorPart.Parent = root

-- ------------------------------------------------------------------ aides sur le rig
local LIMBS = {
	"HumanoidRootPart", "LowerTorso", "UpperTorso", "Head",
	"LeftUpperArm", "LeftLowerArm", "LeftHand", "RightUpperArm", "RightLowerArm", "RightHand",
	"LeftUpperLeg", "LeftLowerLeg", "LeftFoot", "RightUpperLeg", "RightLowerLeg", "RightFoot",
}

local function isR15(m: Instance): boolean
	if not m:IsA("Model") then return false end
	local h = m:FindFirstChildOfClass("Humanoid")
	return h ~= nil and h.RigType == Enum.HumanoidRigType.R15 and m:FindFirstChild("HumanoidRootPart") ~= nil and m:FindFirstChild("UpperTorso") ~= nil
end

-- Base : Rig_Witness (rig de travail de Clement), sinon un autre rig R15 d'AnimRigs, sinon un temoin de la map, sinon un R15 par defaut.
local function cloneBase(): (Model, string)
	local ar = SS:FindFirstChild("AnimRigs")
	if ar then
		local order = { "Rig_Witness", "Rig_Player" }
		for _, n in order do
			local m = ar:FindFirstChild(n)
			if m and isR15(m) then return (m :: Model):Clone(), "ServerStorage/AnimRigs/" .. n end
		end
		for _, m in ar:GetChildren() do
			if isR15(m) then return (m :: Model):Clone(), "ServerStorage/AnimRigs/" .. m.Name end
		end
	end
	local map = workspace:FindFirstChild("Map")
	if map then
		for _, d in map:GetDescendants() do
			if d:IsA("Model") and d.Name:match("^NPC_Witness_Z") and isR15(d) then
				return d:Clone(), "Workspace/Map : " .. d:GetFullName()
			end
		end
	end
	local m = Players:CreateHumanoidModelFromDescription(Instance.new("HumanoidDescription"), Enum.HumanoidRigType.R15)
	return m, "Players:CreateHumanoidModelFromDescription (R15 par defaut)"
end

-- Dossier Animations a garder : celui du clone s'il existe, sinon celui d'un temoin de la map (memes ID que nos temoins).
local function findAnimationsFolder(clone: Model): (Instance?, string)
	local own = clone:FindFirstChild("Animations")
	if own then return own, "celui du rig de base" end
	local map = workspace:FindFirstChild("Map")
	if map then
		for _, d in map:GetDescendants() do
			if d:IsA("Model") and d.Name:match("^NPC_Witness_Z") then
				local a = d:FindFirstChild("Animations")
				if a and #a:GetChildren() > 0 then return a:Clone(), "copie de " .. d:GetFullName() end
			end
		end
	end
	return nil, "aucun trouve"
end

local function part(rig: Model, name: string): BasePart
	local p = rig:FindFirstChild(name)
	assert(p and p:IsA("BasePart"), ("rig %s : %s manquant"):format(rig.Name, name))
	return p :: BasePart
end

local function clean(rig: Model)
	for _, d in rig:GetDescendants() do
		if d:IsA("Accessory") or d:IsA("Clothing") or d:IsA("ShirtGraphic") or d:IsA("CharacterMesh") or d:IsA("BodyColors")
			or d:IsA("LuaSourceContainer") or d:IsA("Highlight") or d:IsA("FaceControls") or d:IsA("SurfaceAppearance")
			or d:IsA("Decal") or d:IsA("Texture") or d:IsA("Tool") then
			d:Destroy()
		end
	end
	local saves = rig:FindFirstChild("AnimSaves")
	if saves then saves:Destroy() end
	for _, d in rig:GetDescendants() do
		for _, tg in CollectionService:GetTags(d) do CollectionService:RemoveTag(d, tg) end
	end
end

-- Pose le rig a plat, sans rotation, pour mesurer proprement.
local function flatten(rig: Model)
	local hrp = part(rig, "HumanoidRootPart")
	rig.PrimaryPart = hrp
	rig:PivotTo(CFrame.new(hrp.Position))
end

-- Les 8 coins d'une piece, dans le monde (la piece peut etre tournee).
local function corners(p: BasePart): { Vector3 }
	local h = p.Size / 2
	local c = {}
	for _, sx in { -1, 1 } do
		for _, sy in { -1, 1 } do
			for _, sz in { -1, 1 } do
				table.insert(c, p.CFrame:PointToWorldSpace(Vector3.new(h.X * sx, h.Y * sy, h.Z * sz)))
			end
		end
	end
	return c
end

-- Point le plus bas des deux pieds (coins reels, pas Position - Size/2).
local function feetBottomY(rig: Model): number
	local y = math.huge
	for _, n in { "LeftFoot", "RightFoot" } do
		for _, c in corners(part(rig, n)) do y = math.min(y, c.Y) end
	end
	return y
end

-- Haut et bas de tout ce qui se voit (Transparency < 1, sans le HumanoidRootPart), sur les coins de chaque piece.
local function visibleExtents(rig: Model): (number, number, Vector3, Vector3)
	local lo, hi = Vector3.one * math.huge, Vector3.one * -math.huge
	for _, d in rig:GetDescendants() do
		if d:IsA("BasePart") and d.Name ~= "HumanoidRootPart" and d.Transparency < 1 then
			for _, c in corners(d) do
				lo = Vector3.new(math.min(lo.X, c.X), math.min(lo.Y, c.Y), math.min(lo.Z, c.Z))
				hi = Vector3.new(math.max(hi.X, c.X), math.max(hi.Y, c.Y), math.max(hi.Z, c.Z))
			end
		end
	end
	return lo.Y, hi.Y, lo, hi
end

-- Apres ScaleTo / PivotTo, les CFrame lus dans la meme image peuvent etre perimes (v1 : HipHeight 2,66 ecrit pour 0,99 reel).
-- On attend quelques images, jusqu'a ce que la hauteur tete-pieds lue colle a la valeur attendue.
local function settle(rig: Model, expectedBody: number?)
	for _ = 1, 40 do
		task.wait(0.05)
		if expectedBody then
			local head = part(rig, "Head")
			local body = (head.Position.Y + head.Size.Y / 2) - feetBottomY(rig)
			if math.abs(body - expectedBody) <= 0.02 * expectedBody then return end
		else
			return
		end
	end
end

-- Pose les pieds exactement a groundY (relit apres chaque pivot, jusqu'a 4 corrections).
local function putFeetOnGround(rig: Model, x: number, z: number, groundY: number)
	local hrp = part(rig, "HumanoidRootPart")
	rig.PrimaryPart = hrp
	rig:PivotTo(CFrame.new(x, hrp.Position.Y, z))
	for _ = 1, 4 do
		task.wait(0.05)
		local err = groundY - feetBottomY(rig)
		if math.abs(err) < 0.002 then return end
		rig:PivotTo(rig:GetPivot() + Vector3.new(0, err, 0))
	end
	task.wait(0.05)
end

-- Cadre d'un segment : long axe Y le long de P -> Q ; X et Z perpendiculaires (ref donne le sens de X : X = d x ref).
local function segFrame(P: Vector3, Q: Vector3, ref: Vector3): (CFrame, number)
	local d = Q - P
	local len = d.Magnitude
	local up = d.Unit
	local vx = up:Cross(ref).Unit
	local vz = vx:Cross(up)
	return CFrame.fromMatrix((P + Q) / 2, vx, up, vz), len
end

-- Coins (repere de l'espace des unites) d'une piece decrite par { s, cf, k } : rend le haut, l'exterieur le plus lointain en X.
local function specExtents(list)
	local lo, hi = Vector3.one * math.huge, Vector3.one * -math.huge
	for _, e in list do
		local h = e.s / 2
		if e.k == "ball" then
			local r = h.X
			lo = Vector3.new(math.min(lo.X, e.cf.Position.X - r), math.min(lo.Y, e.cf.Position.Y - r), math.min(lo.Z, e.cf.Position.Z - r))
			hi = Vector3.new(math.max(hi.X, e.cf.Position.X + r), math.max(hi.Y, e.cf.Position.Y + r), math.max(hi.Z, e.cf.Position.Z + r))
		else
			for _, sx in { -1, 1 } do
				for _, sy in { -1, 1 } do
					for _, sz in { -1, 1 } do
						local c = e.cf:PointToWorldSpace(Vector3.new(h.X * sx, h.Y * sy, h.Z * sz))
						lo = Vector3.new(math.min(lo.X, c.X), math.min(lo.Y, c.Y), math.min(lo.Z, c.Z))
						hi = Vector3.new(math.max(hi.X, c.X), math.max(hi.Y, c.Y), math.max(hi.Z, c.Z))
					end
				end
			end
		end
	end
	return lo, hi
end

-- ------------------------------------------------------------------ formes de la tete, en unites de tete (u = cote de la tete ; tete = cube de +-0,5)
local function hatSpec(hatColor: string)
	local list = {}
	-- bande creme en bas (rebord epais), puis le bonnet : une chaine de blocs qui rapetissent, monte, se couche vers
	-- la gauche du lutin (cote -X) et un peu vers l'arriere (+Z), et retombe avec un gros grelot or au bout.
	table.insert(list, { n = "Bonnet_Bande", s = Vector3.new(1.22, 0.32, 1.22), cf = CFrame.new(0, 0.50, 0), c = CREAM, k = "block" })
	local path = {
		Vector3.new(0.00, 0.62, 0.00), Vector3.new(-0.03, 0.95, 0.00), Vector3.new(-0.20, 1.18, 0.05),
		Vector3.new(-0.50, 1.22, 0.18), Vector3.new(-0.82, 1.05, 0.32), Vector3.new(-0.98, 0.82, 0.38),
	}
	local widths = { 1.04, 0.80, 0.60, 0.46, 0.34 }
	for i = 1, #path - 1 do
		local cf, len = segFrame(path[i], path[i + 1], Vector3.zAxis)
		table.insert(list, { n = "Bonnet_" .. i, s = Vector3.new(widths[i], len + 0.10, widths[i]), cf = cf, c = hatColor, k = "block" })
	end
	local last = path[#path]
	table.insert(list, { n = "Bonnet_Grelot", s = Vector3.new(0.34, 0.34, 0.34), cf = CFrame.new(last.X - 0.02, last.Y - 0.16, last.Z), c = GOLD, k = "ball" })
	return list
end

-- Oreille : 3 blocs plats qui s'effilent le long d'un axe qui sort de cote et monte de 30 degres ; side = +1 (droite du lutin) ou -1.
-- Depart un peu dans la tete, longueur 0,66 u dont ~0,54 dehors : la pointe sort de ~0,5 u de la tete (0,35 stud environ).
local function earSpec(side: number)
	local list = {}
	local a = math.rad(30)
	local dir = Vector3.new(side * math.cos(a), math.sin(a), 0)
	local start = Vector3.new(side * 0.50, 0.08, 0) - dir * 0.04
	local lens = { 0.24, 0.22, 0.20 }
	local widths = { 0.50, 0.34, 0.18 }
	local at = 0
	for i = 1, 3 do
		local P = start + dir * at
		local Q = start + dir * (at + lens[i])
		local cf, len = segFrame(P, Q, Vector3.zAxis)
		table.insert(list, { n = ("Oreille_%s_%d"):format(side == 1 and "D" or "G", i), s = Vector3.new(widths[i], len + 0.03, 0.12), cf = cf, c = SKIN, k = "block" })
		at += lens[i]
	end
	return list
end

-- Bout de botte recourbe vers le haut : 3 blocs le long d'une courbe vers l'avant (-Z) puis le haut, en unites de foot.Z.
-- Retourne des entrees { s, cf } dans le repere du pied, a multiplier par F.Z.
local function toeSpec()
	local pts = { Vector3.new(0, 0.04, -0.80), Vector3.new(0, 0.12, -1.02), Vector3.new(0, 0.30, -1.16), Vector3.new(0, 0.58, -1.18) }
	local widths = { 0.20, 0.16, 0.12 }
	local list = {}
	for i = 1, 3 do
		local cf, len = segFrame(pts[i], pts[i + 1], Vector3.xAxis)
		-- repere du segment : X = dans le plan (largeur), Y = le long de la courbe, Z = en travers de la botte
		table.insert(list, { w = widths[i], len = len + 0.05, cf = cf })
	end
	return list
end

-- Grossit la tete de K sans casser le cou : le bas de la tete reste au cou.
local function growHead(rig: Model, K: number)
	local head = part(rig, "Head")
	local ut = part(rig, "UpperTorso")
	head.Size = head.Size * K
	for _, a in head:GetChildren() do
		if a:IsA("Attachment") then a.Position = a.Position * K end
	end
	local neck = head:FindFirstChild("Neck")
	if neck and neck:IsA("Motor6D") then
		-- rig a Motor6D : C1 est dans le repere de la tete ; le moteur recale la tete lui-meme
		neck.C1 = CFrame.new(neck.C1.Position * K) * neck.C1.Rotation
	elseif neck and neck:IsA("AnimationConstraint") and neck.Attachment0 and neck.Attachment1 then
		head.CFrame = ut.CFrame * neck.Attachment0.CFrame * neck.Attachment1.CFrame:Inverse()
	else
		error("Neck introuvable ou de type inconnu : " .. tostring(neck))
	end
end

-- ------------------------------------------------------------------ pieces du costume
local TRI = { block = 12, wedge = 8, ball = 96 }

local function newBuilder(rig: Model, tag: string)
	local folder = Instance.new("Folder")
	folder.Name = "Costume"
	folder.Parent = rig
	local self = { pieces = {}, tri = 0 }
	-- limb : membre porteur ; cf : repere local du membre ; kind : "block" | "wedge" | "ball"
	function self.mk(limb: BasePart, name: string, size: Vector3, cf: CFrame, color: string, kind: string?): Part
		kind = kind or "block"
		local p = Instance.new(if kind == "wedge" then "WedgePart" else "Part")
		p.Name = name
		p.Size = size
		if kind == "ball" then p.Shape = Enum.PartType.Ball end
		p.Color = hex(color)
		p.Material = Enum.Material.SmoothPlastic
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.Anchored = false
		p.Massless = true
		p.CanCollide = false
		p.CanTouch = false
		p.CanQuery = false
		p.CFrame = limb.CFrame * cf
		p.Parent = folder
		local w = Instance.new("Weld")
		w.Name = "Soudure_" .. limb.Name
		w.Part0 = limb
		w.Part1 = p
		w.C0 = limb.CFrame:ToObjectSpace(p.CFrame)
		w.Parent = p
		table.insert(self.pieces, p)
		self.tri += TRI[kind :: string]
		return p
	end
	return self
end

local function recolor(rig: Model, colors: { [string]: string })
	for _, n in LIMBS do
		local p = rig:FindFirstChild(n)
		if p and p:IsA("MeshPart") then
			p.TextureID = ""
			p.Material = Enum.Material.SmoothPlastic
			if colors[n] then p.Color = hex(colors[n]) end
		end
	end
end

local FACE_TEXTURE = "rbxasset://textures/face.png"

-- Construit un lutin complet. hatColor / tunicColor : hex. Retourne le modele et ses mesures.
local function buildLutin(name: string, hatColor: string, tunicColor: string, offsetX: number)
	local rig, baseSrc = cloneBase()
	rig.Name = name
	clean(rig)
	rig.Parent = root
	flatten(rig)
	local hum = rig:FindFirstChildOfClass("Humanoid")
	assert(hum, name .. " : Humanoid manquant")
	hum.AutomaticScalingEnabled = false  -- ScaleTo fait foi ; on ne veut pas qu'un script d'avatar rescale ce rig

	-- dossier Animations
	local animFolder, animSrc = findAnimationsFolder(rig)
	if animFolder and animFolder.Parent ~= rig then
		animFolder.Parent = rig
	elseif not animFolder then
		local f = Instance.new("Folder")
		f.Name = "Animations"
		f.Parent = rig
	end

	-- 1. proportions : tete x HEAD_K, puis ScaleTo pour tenir en TARGET_HEIGHT bonnet compris
	growHead(rig, HEAD_K)
	settle(rig)
	local head0 = part(rig, "Head")
	local u0 = (head0.Size.X + head0.Size.Y + head0.Size.Z) / 3
	local _, hatHi0 = specExtents(hatSpec(hatColor))
	local bodyH = (head0.Position.Y + head0.Size.Y / 2) - feetBottomY(rig)
	-- hauteur totale = corps (pieds -> haut de la tete) + le bonnet au-dessus de la tete, calcule sur la forme exacte du bonnet
	local s = TARGET_HEIGHT / (bodyH + (hatHi0.Y - 0.5) * u0)
	local expectedBody = bodyH * s
	rig:ScaleTo(s)
	settle(rig, expectedBody)
	flatten(rig)
	settle(rig, expectedBody)

	-- recalage de la hanche : HipHeight = bas du HumanoidRootPart moins le point le plus bas des pieds, lus APRES ScaleTo
	local hrp = part(rig, "HumanoidRootPart")
	hum.HipHeight = math.max(0, (hrp.Position.Y - hrp.Size.Y / 2) - feetBottomY(rig))

	-- 2. couleurs du corps (sous le costume : pas de texture, pas de gris qui perce)
	recolor(rig, {
		Head = SKIN, LeftHand = SKIN, RightHand = SKIN,
		UpperTorso = tunicColor, LowerTorso = tunicColor,
		LeftUpperArm = tunicColor, LeftLowerArm = tunicColor, RightUpperArm = tunicColor, RightLowerArm = tunicColor,
		LeftUpperLeg = CREAM, LeftLowerLeg = CREAM, RightUpperLeg = CREAM, RightLowerLeg = CREAM,
		LeftFoot = GREEN, RightFoot = GREEN,
	})

	local B = newBuilder(rig, name)
	local head, ut, lt = part(rig, "Head"), part(rig, "UpperTorso"), part(rig, "LowerTorso")
	local H, UT, LT = head.Size, ut.Size, lt.Size
	local CFn, CFa = CFrame.new, CFrame.Angles

	-- 3. tete
	if HEAD_MODE == "Block" then
		head.Transparency = 1
		local hb = B.mk(head, "Tete_Bloc", H, CFn(0, 0, 0), SKIN)
		local d = Instance.new("Decal")
		d.Name = "face"
		d.Face = Enum.NormalId.Front
		d.Texture = FACE_TEXTURE
		d.Parent = hb
	else
		head.Color = hex(SKIN)
		local d = Instance.new("Decal")
		d.Name = "face"
		d.Face = Enum.NormalId.Front
		d.Texture = FACE_TEXTURE
		d.Parent = head
	end

	local u = (H.X + H.Y + H.Z) / 3
	local function mkSpec(limb: BasePart, e, unit: number): Part
		return B.mk(limb, e.n, e.s * unit, CFn(e.cf.Position * unit) * e.cf.Rotation, e.c, e.k)
	end

	-- oreilles pointues : 3 blocs plats qui s'effilent, axe sortant de cote et montant de 30 degres (v2 : plus de WedgePart,
	-- l'orientation des wedges n'est pas verifiable par script). Position de la pointe calculee et controlee.
	local earOut = {}
	for _, side in { 1, -1 } do
		local spec = earSpec(side)
		for _, e in spec do mkSpec(head, e, u) end
		local lo, hi = specExtents(spec)
		local tipX = if side == 1 then hi.X else -lo.X            -- unites de tete, depuis le centre
		local beyond = tipX * u - H.X / 2                            -- studs au-dela du flanc de la tete
		table.insert(earOut, beyond)
	end

	-- bonnet : bande creme, chaine de blocs qui monte puis se couche a gauche et retombe, gros grelot or au bout
	local hatSpecList = hatSpec(hatColor)
	for _, e in hatSpecList do mkSpec(head, e, u) end
	local _, hatHi = specExtents(hatSpecList)
	do
		-- attachement de la bulle des temoins, au-dessus du bonnet
		local wh = head:FindFirstChild("WitnessHead")
		if not wh then
			wh = Instance.new("Attachment")
			wh.Name = "WitnessHead"
			wh.Parent = head
		end
		wh.CFrame = CFn(0, (hatHi.Y + 0.35) * u, 0)
	end

	-- 4. buste : tunique, col en dents, ceinture et boucle
	B.mk(ut, "Tunique_Haut", Vector3.new(UT.X * 1.05, UT.Y * 0.98, UT.Z * 1.10), CFn(0, 0, 0), tunicColor)
	do
		local colH = 0.14 * UT.Y
		B.mk(ut, "Col_Base", Vector3.new(UT.X * 0.92, colH, UT.Z * 1.16), CFn(0, UT.Y / 2 - 0.06 * UT.Y, 0), CREAM)
		local a = 0.15 * UT.X
		local rowY = UT.Y / 2 - 0.06 * UT.Y - colH / 2
		local fz = -(UT.Z * 0.55 + 0.02 * UT.Z)
		local bz = UT.Z * 0.55 + 0.02 * UT.Z
		local front = { { -0.30, 0 }, { -0.15, -0.05 }, { 0, -0.10 }, { 0.15, -0.05 }, { 0.30, 0 } }
		for i, d in front do
			B.mk(ut, "Col_Dent_Av" .. i, Vector3.new(a, a, 0.06 * UT.Z), CFn(d[1] * UT.X, rowY + d[2] * UT.Y, fz) * CFa(0, 0, math.rad(45)), CREAM)
		end
		for i, x in { -0.25, 0, 0.25 } do
			B.mk(ut, "Col_Dent_Ar" .. i, Vector3.new(a, a, 0.06 * UT.Z), CFn(x * UT.X, rowY - 0.02 * UT.Y, bz) * CFa(0, 0, math.rad(45)), CREAM)
		end
	end
	do
		-- jupe de tunique sur les hanches (soudee au bassin) avec dents au bord
		local skirtH = LT.Y * 1.7
		local yTop = 0.25 * LT.Y
		local yBot = yTop - skirtH
		B.mk(lt, "Tunique_Bas", Vector3.new(LT.X * 1.10, skirtH, LT.Z * 1.16), CFn(0, (yTop + yBot) / 2, 0), tunicColor)
		local a = 0.20 * LT.X
		local fz = -(LT.Z * 0.58 - 0.02 * LT.Z)
		local bz = -fz
		for i, x in { -0.36, -0.12, 0.12, 0.36 } do
			B.mk(lt, "Jupe_Dent_Av" .. i, Vector3.new(a, a, 0.06 * LT.Z), CFn(x * LT.X, yBot + 0.02 * LT.Y, fz) * CFa(0, 0, math.rad(45)), tunicColor)
			B.mk(lt, "Jupe_Dent_Ar" .. i, Vector3.new(a, a, 0.06 * LT.Z), CFn(x * LT.X, yBot + 0.02 * LT.Y, bz) * CFa(0, 0, math.rad(45)), tunicColor)
		end
		-- ceinture marron et boucle or carree (au bas du buste, sur le bassin)
		local beltH = 0.22 * UT.Y
		local beltY = 0.20 * LT.Y
		local bz2 = LT.Z * 1.22
		B.mk(lt, "Ceinture", Vector3.new(LT.X * 1.16, beltH, bz2), CFn(0, beltY, 0), BROWN)
		B.mk(lt, "Boucle", Vector3.new(0.22 * UT.X, beltH * 1.25, 0.05 * UT.Z), CFn(0, beltY, -(bz2 / 2 + 0.005)), GOLD)
		B.mk(lt, "Boucle_Centre", Vector3.new(0.10 * UT.X, beltH * 0.6, 0.03 * UT.Z), CFn(0, beltY, -(bz2 / 2 + 0.03 * UT.Z)), BROWN)
	end

	-- 5. bras : manches vertes, poignets creme, mains jaunes (deja colorees)
	for _, side in { "Left", "Right" } do
		local ua, la = part(rig, side .. "UpperArm"), part(rig, side .. "LowerArm")
		local UA, LA = ua.Size, la.Size
		B.mk(ua, "Manche_Haut_" .. side, Vector3.new(UA.X * 1.16, UA.Y * 0.98, UA.Z * 1.16), CFn(0, 0, 0), tunicColor)
		B.mk(la, "Manche_Bas_" .. side, Vector3.new(LA.X * 1.12, LA.Y * 0.72, LA.Z * 1.12), CFn(0, LA.Y * 0.14, 0), tunicColor)
		B.mk(la, "Poignet_" .. side, Vector3.new(LA.X * 1.22, LA.Y * 0.32, LA.Z * 1.22), CFn(0, -LA.Y * 0.5 + LA.Y * 0.16, 0), CREAM)
	end

	-- 6. jambes rayees rouge et creme (les jambes sont creme, on pose les bandes rouges) ; bottes vertes a pointe recourbee
	for _, side in { "Left", "Right" } do
		local ul, ll, ft = part(rig, side .. "UpperLeg"), part(rig, side .. "LowerLeg"), part(rig, side .. "Foot")
		local UL, LL, F = ul.Size, ll.Size, ft.Size
		for i, f in { 0.22, 0.62 } do
			B.mk(ul, ("Bande_Cuisse_%s_%d"):format(side, i), Vector3.new(UL.X * 1.06, UL.Y * 0.20, UL.Z * 1.06), CFn(0, UL.Y * (0.5 - f), 0), RED)
		end
		for i, f in { 0.12, 0.45 } do
			B.mk(ll, ("Bande_Tibia_%s_%d"):format(side, i), Vector3.new(LL.X * 1.06, LL.Y * 0.20, LL.Z * 1.06), CFn(0, LL.Y * (0.5 - f), 0), RED)
		end
		local extra = 0.55 * F.Y
		B.mk(ft, "Botte_" .. side, Vector3.new(F.X * 1.14, F.Y + extra, F.Z * 1.30), CFn(0, extra / 2, -0.15 * F.Z), GREEN)
		-- pointe recourbee : 3 blocs le long d'une courbe vers l'avant puis le haut (visible de profil et de face)
		for i, e in toeSpec() do
			B.mk(ft, ("Botte_Pointe_%s_%d"):format(side, i), Vector3.new(e.w * F.Z, e.len * F.Z, F.X * 0.80),
				CFn(e.cf.Position * F.Z) * e.cf.Rotation, GREEN)
		end
	end

	-- 7. attachement du flash (devant la main droite)
	do
		local rh = part(rig, "RightHand")
		local fp = rh:FindFirstChild("FlashPoint")
		if not fp then
			fp = Instance.new("Attachment")
			fp.Name = "FlashPoint"
			fp.Parent = rh
		end
		fp.CFrame = CFn(0, 0, -(rh.Size.Z * 0.5 + 0.12))
	end

	-- 8. pose au sol : bas des pieds exactement sur GROUND_Y (relu apres chaque pivot), face -Z, HRP comme pivot
	putFeetOnGround(rig, ORIGIN.X + offsetX, ORIGIN.Z, GROUND_Y)
	local feet = feetBottomY(rig)
	-- HipHeight relu une derniere fois sur la geometrie finale
	local hipReal = math.max(0, (hrp.Position.Y - hrp.Size.Y / 2) - feet)
	if math.abs(hipReal - hum.HipHeight) > 0.005 then hum.HipHeight = hipReal end

	-- mesures : coins de toutes les pieces visibles, apres ScaleTo et apres la pose
	local lowY, highY, lo, hi = visibleExtents(rig)
	local unwelded = 0
	for _, p in B.pieces do
		local ok = false
		for _, c in p:GetChildren() do
			if c:IsA("Weld") and c.Part1 == p and c.Part0 ~= nil and c.Part0:IsDescendantOf(rig) and c.Part0.Parent == rig then ok = true end
		end
		if not ok then unwelded += 1 end
	end
	local anims = {}
	local af = rig:FindFirstChild("Animations")
	if af then for _, a in af:GetChildren() do table.insert(anims, a.Name) end end
	return rig, {
		base = baseSrc, animSrc = animSrc, scale = s,
		height = highY - lowY, bodyHeight = (head.Position.Y + head.Size.Y / 2) - feet,
		feetErr = feet - GROUND_Y, lowY = lowY, earOut = earOut,
		pieces = #B.pieces, tri = B.tri, unwelded = unwelded, anims = anims,
		hipHeight = hum.HipHeight, width = hi.X - lo.X, depth = hi.Z - lo.Z,
	}
end

-- ------------------------------------------------------------------ les deux lutins
local rouge, mr = buildLutin("NPC_Lutin_Rouge", RED, GREEN, -2.5)
local vert, mv = buildLutin("NPC_Lutin_Vert", GREEN, RED, 2.5)

-- ------------------------------------------------------------------ avatar d'echelle gris de 5 studs
local avatarH = 0
do
	local av = Players:CreateHumanoidModelFromDescription(Instance.new("HumanoidDescription"), Enum.HumanoidRigType.R15)
	av.Name = "Echelle_R15"
	clean(av)
	av.Parent = root
	flatten(av)
	local h0 = part(av, "Head")
	local H1 = (h0.Position.Y + h0.Size.Y / 2) - feetBottomY(av)
	av:ScaleTo(AVATAR_HEIGHT / H1)
	settle(av, AVATAR_HEIGHT)
	flatten(av)
	settle(av, AVATAR_HEIGHT)
	for _, d in av:GetDescendants() do
		if d:IsA("BasePart") and d.Name ~= "HumanoidRootPart" then
			d.Color = hex("B9BCC2")
			d.Material = Enum.Material.SmoothPlastic
			if d:IsA("MeshPart") then d.TextureID = "" end
		end
	end
	local hum = av:FindFirstChildOfClass("Humanoid")
	assert(hum, "Echelle_R15 : Humanoid manquant")
	local hrp = part(av, "HumanoidRootPart")
	hum.AutomaticScalingEnabled = false
	hum.HipHeight = math.max(0, (hrp.Position.Y - hrp.Size.Y / 2) - feetBottomY(av))
	av.PrimaryPart = hrp
	putFeetOnGround(av, ORIGIN.X + 8, ORIGIN.Z, GROUND_Y)
	local hd = part(av, "Head")
	avatarH = (hd.Position.Y + hd.Size.Y / 2) - feetBottomY(av)
end

-- ------------------------------------------------------------------ controles de fin
local scripts, highlights, tags = 0, 0, 0
for _, d in root:GetDescendants() do
	if d:IsA("LuaSourceContainer") then scripts += 1 end
	if d:IsA("Highlight") then highlights += 1 end
	if #CollectionService:GetTags(d) > 0 then tags += 1 end
end

local function report(m: Model, r)
	local hrp = part(m, "HumanoidRootPart")
	note(("%s : hauteur bonnet compris %.2f studs (corps sans bonnet %.2f), largeur %.2f, profondeur %.2f ; ScaleTo %.3f ; HipHeight %.2f ; HRP non ancre = %s"):format(
		m.Name, r.height, r.bodyHeight, r.width, r.depth, r.scale, r.hipHeight, tostring(not hrp.Anchored)))
	note(("   base : %s ; dossier Animations : %s ; %d animation(s) : %s"):format(r.base, r.animSrc, #r.anims, #r.anims > 0 and table.concat(r.anims, ", ") or "(vide)"))
	note(("   pieds : point le plus bas %.3f pour un sol a %.3f (ecart %.3f) ; hauteur mesuree sur les coins de %s apres ScaleTo"):format(r.lowY, GROUND_Y, r.feetErr, "toutes les pieces visibles"))
	note(("   oreilles : pointes a %.2f (droite) et %.2f (gauche) stud hors de la tete%s"):format(r.earOut[1], r.earOut[2],
		(r.earOut[1] < 0.25 or r.earOut[2] < 0.25) and " : ECART, moins de 0,25 stud, agrandir les oreilles (earSpec)" or " : ok (>= 0,25)"))
	note(("   costume : %d pieces soudees, environ %d triangles (costume seul, ball a 96) ; pieces non soudees : %d"):format(r.pieces, r.tri, r.unwelded))
end
note(("[OBJ-010] lutins poses dans Workspace/%s (sol a y %.1f, origine %s)."):format(FOLDER_NAME, GROUND_Y, tostring(ORIGIN)))
report(rouge, mr)
report(vert, mv)
note(("Echelle_R15 : hauteur de l'avatar %.2f studs (cible %.1f)."):format(avatarH, AVATAR_HEIGHT))
note(("controles : %d script, %d Highlight, %d tag dans le dossier. Cible de hauteur : %.1f studs, fenetre 3,0 a 3,4."):format(scripts, highlights, tags, TARGET_HEIGHT))
if math.abs(mr.height - TARGET_HEIGHT) > 0.2 then note("ECART : la hauteur du lutin sort de la fenetre 3,0 a 3,4 : regler TARGET_HEIGHT.") end
if mr.unwelded + mv.unwelded > 0 then note("ECART : des pieces du costume ne sont pas soudees.") end
CS:SetWaypoint("OBJ-010 lutin fin")
note("[OBJ-010] fait. Sauvegarder la place (save_place), controler Walk et Idle par Animator:StepAnimations, captures face, profil, dos, trois-quarts et a cote de Echelle_R15, puis la ligne du journal de Studio.")
return fin()
