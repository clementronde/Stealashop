-- tools/clement/ouverture_lab_v4.luau — VFX-005 v4 (chef VFX, 2026-12-09), LAB seulement, en Edit, sans Play.
-- L'essai 3b est refusé par Clément (« AI slop ») : on recopie le mouvement et le style de la référence
-- StealAShop-Art/References/VFX/Benchmarks/2026-12-09_ouverture_ref_mutation/ (fiche de mesures dans analyse/fiche.md),
-- avec nos pièces, nos textes en anglais et les vraies valeurs de Config :
--   objet : Dragon Egg (Z5_OeufDeDragon, Légendaire), 3 140 kg (classe COLOSSAL), cote 1 IN 190 puis 1 IN 11,000
--   (ItemOdds.OneIn, avec et sans la classe de taille), taille à l'écran tirée de Weight.DisplayScaleAt.
-- Pile de textes : petite ligne (nom de l'objet), gros mot (rareté), ligne du poids qui monte par paliers de couleur, puis
-- la classe COLOSSAL! ; cote fixe en bas de l'écran. Vrai texte Roblox (TextLabel, UIGradient, UIStroke), aucun PNG,
-- aucun Highlight, aucun script laissé, Lighting non touché, BOX_ des Assets non touchés (copie seulement).
--
-- Tournage : le temps T est celui de la référence (secondes depuis 1:33), de 4,10 à 18,60 s, à 24 i/s.
-- _G.OV4_FRAME(T) pose tout l'état de l'image et renvoie { pos = {x,y,z}, cible = {x,y,z} } pour screen_capture.
-- L'UI est dessinée sur une plaque à 1 stud devant la caméra (SurfaceGui, seul calque d'UI rendu par les captures en
-- Edit) : en jeu, ce sera un ScreenGui (cote, barres) et le BillboardGui BB_Reveal (pile).

local RS = game:GetService("ReplicatedStorage")
local TextService = game:GetService("TextService")
local Shared = RS:WaitForChild("Shared")
local Weight = require(Shared.Config.Weight)
local ItemWeight = require(Shared.ItemWeight)
local ItemOdds = require(Shared.ItemOdds)
local Rarities = require(Shared.Config.Rarities)
local Items = require(Shared.Config.Items)

local ITEM_ID = "Z5_OeufDeDragon"
local KG_FINAL = 3140
local item
for _, it in Items.List do
	if it.Id == ITEM_ID then
		item = it
	end
end
local CLASSE = ItemWeight.SizeClassFor(KG_FINAL) -- « Colossal »
local ODDS_RARETE = ItemOdds.OneIn(ITEM_ID) -- 190
local ODDS_FINALE = ItemOdds.OneIn(ITEM_ID, { Size = CLASSE }) -- 11 000
local RARETE = Rarities.ById and Rarities.ById[item.Rarity] or Rarities[item.Rarity]

-- tour 2 : la scène est posée sur la pelouse du hub de la vraie map du LAB (entre les boutiques), comme la référence
-- qui se passe dans le jeu ; la map n'est pas touchée, on lit seulement la hauteur du sol
local ORIGINE
do
	local prm = RaycastParams.new()
	prm.FilterType = Enum.RaycastFilterType.Include
	prm.FilterDescendantsInstances = { workspace:WaitForChild("Map") }
	-- la zone SafeZone (invisible, haute de 160 studs) coiffe le hub : on saute les pièces transparentes
	local hit
	local depart = 300
	for _ = 1, 8 do
		hit = workspace:Raycast(Vector3.new(-118, depart, 6), Vector3.new(0, -depart - 300, 0), prm)
		if not hit or hit.Instance.Transparency < 0.9 and hit.Instance.CanCollide then
			break
		end
		depart = hit.Position.Y - 0.05
	end
	assert(hit, "sol du hub introuvable")
	ORIGINE = Vector3.new(-118, hit.Position.Y, 6)
end
local O = CFrame.new(ORIGINE)
local HAUT_SOCLE = 0 -- posé dans l'herbe, comme chez eux
local VP_H = 812 -- hauteur de la vue en pixels (captures 1626 × 812)
local VP_W = 1626
local FOV = 70
local TAN = math.tan(math.rad(FOV / 2))
local FPS = 24

-------------------------------------------------------------------------------------------------------------- outils
local function part(parent, name, size, cf, props)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cf
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	for k, v in props or {} do
		p[k] = v
	end
	p.Parent = parent
	return p
end
local function clamp01(x)
	return math.clamp(x, 0, 1)
end
local function outQuad(x)
	return 1 - (1 - x) * (1 - x)
end
local function outCubic(x)
	return 1 - (1 - x) ^ 3
end
local function outBack(x)
	local c1 = 1.70158
	local c3 = c1 + 1
	return 1 + c3 * (x - 1) ^ 3 + c1 * (x - 1) ^ 2
end
local function lerp(a, b, u)
	return a + (b - a) * u
end
local function hex(h)
	return Color3.fromHex(h)
end
local function seqT(points)
	local k = {}
	for _, pt in points do
		table.insert(k, NumberSequenceKeypoint.new(pt[1], pt[2]))
	end
	return NumberSequence.new(k)
end
local function seqC(c1, c2, c3)
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, c1),
		ColorSequenceKeypoint.new(0.5, c2),
		ColorSequenceKeypoint.new(1, c3),
	})
end
-- courbe par points { {t, v}, … } (interpolation linéaire, tenue aux bouts)
local function courbe(pts, t)
	if t <= pts[1][1] then
		return pts[1][2]
	end
	for i = 1, #pts - 1 do
		local a, b = pts[i], pts[i + 1]
		if t <= b[1] then
			return lerp(a[2], b[2], (t - a[1]) / (b[1] - a[1]))
		end
	end
	return pts[#pts][2]
end
local function milliers(n)
	local s = tostring(math.floor(n + 0.5))
	local r = s:reverse():gsub("(%d%d%d)", "%1,"):reverse()
	return (r:gsub("^,", ""))
end

------------------------------------------------------------------------------------------------------------ la scène
local ancien = workspace:FindFirstChild("_PROTO_OUVERTURE") -- essai 3b refusé : il ne doit plus exister
if ancien then
	ancien:Destroy()
end
local old = workspace:FindFirstChild("_PROTO_OUVERTURE_V4")
if old then
	old:Destroy()
end
local root = Instance.new("Folder")
root.Name = "_PROTO_OUVERTURE_V4"

-- colis : copie de BOX_Common (le modèle des Assets n'est pas touché)
local sourceColis = RS.Assets.Boxes:FindFirstChild("BOX_Common")
assert(sourceColis, "BOX_Common absent des Assets")
local colis = sourceColis:Clone()
for _, d in colis:GetDescendants() do
	if d:IsA("LuaSourceContainer") or d:IsA("Highlight") then
		d:Destroy()
	elseif d:IsA("BasePart") then
		d.Anchored = true
	end
end
colis.PrimaryPart = nil
colis.WorldPivot = colis:GetBoundingBox()
local _, dimColis = colis:GetBoundingBox()
colis.Parent = root
local scaleColis = colis:GetScale()

-- l'objet : trois copies de l'ITM (le modèle des Assets n'est pas touché)
--   oeuf : ses vraies couleurs ; teinte : même forme, une seule couleur (phases blanche, violette, flashs) ;
--   contour : même forme en blanc, un peu plus grande et posée juste derrière (le contour blanc de la référence,
--   sans Highlight)
local sourceOeuf = RS.Assets.Items:FindFirstChild("ITM_" .. ITEM_ID, true)
assert(sourceOeuf, "ITM_" .. ITEM_ID .. " absent des Assets")
local function copieOeuf(nom, unie)
	local m = sourceOeuf:Clone()
	m.Name = nom
	for _, d in m:GetDescendants() do
		if d:IsA("LuaSourceContainer") or d:IsA("Highlight") or d:IsA("AnimationController") then
			d:Destroy()
		elseif unie and d:IsA("SurfaceAppearance") then
			d:Destroy()
		elseif d:IsA("BasePart") then
			d.Anchored = true
			d.CastShadow = false
			if unie and d.Transparency < 1 then
				d.Material = Enum.Material.Neon
				d.Color = Color3.new(1, 1, 1)
				if d:IsA("MeshPart") then
					d.TextureID = ""
				end
			end
		end
	end
	m.Parent = root
	return m
end
local oeuf = copieOeuf("Oeuf", false)
local teinte = copieOeuf("OeufTeinte", true)
local contour = copieOeuf("OeufContour", true)
local scaleOeuf = oeuf:GetScale()
local _, dimOeuf = oeuf:GetBoundingBox()
local H_OEUF = dimOeuf.Y -- 1,5 stud : hauteur à 10 kg (×2 de Weight.DisplayScaleAt), base de la croissance
local LARG_OEUF = math.max(dimOeuf.X, dimOeuf.Z)
local function partsDe(m)
	local t = {}
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") and d.Transparency < 1 then
			table.insert(t, d)
		end
	end
	return t
end
local partsOeuf, partsTeinte, partsContour = partsDe(oeuf), partsDe(teinte), partsDe(contour)
local function montrer(liste, visible)
	for _, p in liste do
		p.LocalTransparencyModifier = visible and 0 or 1
	end
end

-- disque au sol (halo) et lueur douce derrière l'objet
-- tour 2 : 14 anneaux empilés font un dégradé radial (opacité du centre ≈ 1 − (1 − a)^14), sans bord ni coupure nette
local N_ANNEAUX = 14
local function plaqueRadiale(nom, face)
	local p = part(root, nom, Vector3.new(4, 4, 0.05), O, { Transparency = 1 })
	local g = Instance.new("SurfaceGui")
	g.Face = face
	g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	g.PixelsPerStud = 50
	g.LightInfluence = 0
	g.Brightness = 1.3
	g.Parent = p
	local anneaux = {}
	for i = 1, N_ANNEAUX do
		local f = Instance.new("Frame")
		f.AnchorPoint = Vector2.new(0.5, 0.5)
		f.Position = UDim2.fromScale(0.5, 0.5)
		local r = (i / N_ANNEAUX) ^ 0.7
		f.Size = UDim2.fromScale(r, r)
		f.BorderSizePixel = 0
		f.BackgroundTransparency = 1
		f.ZIndex = N_ANNEAUX + 1 - i
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0.5, 0)
		c.Parent = f
		f.Parent = g
		anneaux[i] = f
	end
	local P = { p = p, gui = g, anneaux = anneaux }
	-- opacité au centre (0 à 1) et couleur
	function P.regler(opacite, couleur)
		local a = opacite <= 0 and 0 or 1 - (1 - math.min(opacite, 0.97)) ^ (1 / N_ANNEAUX)
		for _, f in anneaux do
			f.BackgroundColor3 = couleur
			f.BackgroundTransparency = 1 - a
		end
	end
	return P
end
local disqueR = plaqueRadiale("DisqueSol", Enum.NormalId.Top) -- lueur au sol
local lueurR = plaqueRadiale("Lueur", Enum.NormalId.Front) -- halo derrière l'objet
local coeurR = plaqueRadiale("CoeurFinal", Enum.NormalId.Front) -- tour 4 : cœur blanc du final, derrière l'objet
coeurR.gui.Brightness = 2.2
local foyers = { plaqueRadiale("FoyerG", Enum.NormalId.Front), plaqueRadiale("FoyerD", Enum.NormalId.Front) } -- tour 5
for _, f in foyers do
	f.gui.Brightness = 2.2
end
local disque, lueur = disqueR.p, lueurR.p

-- tour 3 : anneaux horizontaux (vus en ellipse) et onde au sol, cercles à contour sur des plaques couchées
local function plaqueCercle(nom)
	local p = part(root, nom, Vector3.new(4, 0.05, 4), O, { Transparency = 1 })
	local g = Instance.new("SurfaceGui")
	g.Face = Enum.NormalId.Top
	g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	g.PixelsPerStud = 100
	g.LightInfluence = 0
	g.Brightness = 1.6
	g.Enabled = false
	g.Parent = p
	local f = Instance.new("Frame")
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.Position = UDim2.fromScale(0.5, 0.5)
	f.Size = UDim2.fromScale(0.94, 0.94)
	f.BackgroundTransparency = 1
	f.Parent = g
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0.5, 0)
	c.Parent = f
	local st = Instance.new("UIStroke")
	st.Color = Color3.new(1, 1, 1)
	st.Thickness = 10
	st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	st.Parent = f
	local gr = Instance.new("UIGradient")
	gr.Parent = st
	return { p = p, gui = g, f = f, st = st, gr = gr }
end
local anneauxH = { plaqueCercle("AnneauH_1"), plaqueCercle("AnneauH_2") }
for _, a in anneauxH do
	a.gr.Transparency = seqT({ { 0, 0.6 }, { 0.3, 0.4 }, { 0.65, 0.05 }, { 1, 0 } })
end
local onde = plaqueCercle("OndeSol")

-- assombrissement : deux plaques noires (sol devant, fond derrière l'objet), l'objet reste éclairé
local voileSol = part(root, "VoileSol", Vector3.new(400, 0.02, 400), O, { Transparency = 1 })
local voileFond = part(root, "VoileFond", Vector3.new(600, 400, 0.05), O, { Transparency = 1 })
-- tour 4 : voiles dessinés par une SurfaceGui sans lumière (même teinte au sol et au fond : plus de coupure à
-- l'horizon) ; ils passent aussi dans la même file que le calque d'écran
local function voileGui(p, face)
	local g = Instance.new("SurfaceGui")
	g.Face = face
	g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	g.PixelsPerStud = 1
	g.LightInfluence = 0
	g.Parent = p
	local f = Instance.new("Frame")
	f.Size = UDim2.fromScale(1, 1)
	f.BorderSizePixel = 0
	f.BackgroundColor3 = hex("000000") -- tour 6 : assombrissement neutre (×0,53 sur R, G et B)
	f.BackgroundTransparency = 1
	f.Parent = g
	return f
end
local voileSolF = voileGui(voileSol, Enum.NormalId.Top)
local voileFondF = voileGui(voileFond, Enum.NormalId.Front)

-- colonnes de lumière : panneaux tournés vers la caméra, dégradé horizontal (bords transparents)
local colonnes = {}
local function colonne(nom)
	local p = part(root, nom, Vector3.new(1, 60, 0.05), O, { Transparency = 1 })
	local g = Instance.new("SurfaceGui")
	g.Face = Enum.NormalId.Front
	g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	g.PixelsPerStud = 20
	g.LightInfluence = 0
	g.Brightness = 1.8
	g.Enabled = false
	g.Parent = p
	-- tour 7 : bords durs au tour 6 (rectangle jaune) : couches dans un CanvasGroup qui s'efface en bas et en haut
	local cg = Instance.new("CanvasGroup")
	cg.Size = UDim2.fromScale(1, 1)
	cg.BackgroundTransparency = 1
	cg.Parent = g
	local grV = Instance.new("UIGradient")
	grV.Rotation = 90
	grV.Transparency = seqT({ { 0, 0.5 }, { 0.25, 0 }, { 0.8, 0 }, { 1, 1 } })
	grV.Parent = cg
	local couches = {}
	for i, w in { 1, 0.6, 0.2 } do
		local f = Instance.new("Frame")
		f.AnchorPoint = Vector2.new(0.5, 0)
		f.Position = UDim2.fromScale(0.5, 0)
		f.Size = UDim2.fromScale(w, 1)
		f.BorderSizePixel = 0
		f.ZIndex = i
		local gr = Instance.new("UIGradient")
		gr.Transparency = seqT({ { 0, 1 }, { 0.2, 0.5 }, { 0.5, 0 }, { 0.8, 0.5 }, { 1, 1 } }) -- tour 7 : bords à 0 (étaient à 25 %)
		gr.Parent = f
		f.Parent = cg
		couches[i] = { f = f, g = gr }
	end
	local c = { p = p, gui = g, couches = couches }
	table.insert(colonnes, c)
	return c
end
colonne("Colonne_1")
colonne("Colonne_2")
colonne("Colonne_3")
colonne("Colonne_4")

-- tour 6 : effets en calques blancs (méthode des tutos du 05/12, demande de Clément du 09/12) : 4 calques par élément
-- (Lueur, Bord sombre, Corps, Coeur), teints ici ; planches dessinées par VFX_Calques/VFX-005_ouverture/_src/calques_v2.py.
-- Aperçu local : rbxasset://textures/StealAShopFX/Ouverture_v5b/ (sur ce PC seulement, à importer au nom du groupe)
local CALQ = "rbxasset://textures/StealAShopFX/Ouverture_v5b/"
local NOMS_CALQUES = { "Lueur", "Bord", "Corps", "Coeur" }
local PACKS = { -- Lueur, Bord (double sombre), Corps, Coeur
	Or = { hex("C78A1B"), hex("8A4A06"), hex("FFE14A"), hex("FFFFE6") },
	Rose = { hex("E0405E"), hex("7A1E3C"), hex("FF9EC4"), hex("FFF4F8") }, -- le rouge seulement en lueur
	Violet = { hex("604295"), hex("3B1E63"), hex("EA96F8"), hex("FFFFFD") },
}
local function plaqueCalques(nom, sheet, face)
	local p = part(root, nom, Vector3.new(4, 4, 0.05), O, { Transparency = 1 })
	local g = Instance.new("SurfaceGui")
	g.Face = face or Enum.NormalId.Front
	g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	g.PixelsPerStud = 50
	g.LightInfluence = 0
	g.Brightness = 1.6
	g.Enabled = false
	g.Parent = p
	local images = {}
	for i, n in NOMS_CALQUES do
		local im = Instance.new("ImageLabel")
		im.BackgroundTransparency = 1
		im.Size = UDim2.fromScale(1, 1)
		im.AnchorPoint = Vector2.new(0.5, 0.5)
		im.Position = UDim2.fromScale(0.5, 0.5)
		im.Image = CALQ .. sheet .. "_" .. n .. ".png"
		im.ZIndex = i
		im.Parent = g
		images[i] = im
	end
	local P = { p = p, gui = g, images = images }
	-- case de la planche (taille en px), couleurs du pack, opacité
	function P.case(offset, taille, pack, op)
		for i, im in images do
			im.ImageRectOffset = offset
			im.ImageRectSize = taille
			im.ImageColor3 = pack[i]
			im.ImageTransparency = 1 - op * (i == 1 and 0.9 or 1)
		end
	end
	return P
end
local foudre = plaqueCalques("Foudre", "Eclair")
local impactC = plaqueCalques("ImpactCalques", "Impact")
local arcsC = { plaqueCalques("ArcAura_1", "Arc", Enum.NormalId.Top), plaqueCalques("ArcAura_2", "Arc", Enum.NormalId.Top) }

-- particules : petites pièces Neon qui montent autour de l'objet (disques jaunes, étincelles blanches, paillettes d'or)
local T_CLASSE_PART = 15.90
local particules = {}
-- tour 3 : 40 % d'étoiles, 30 % de fragments, 20 % de poussières, 10 % de ronds, plus petits
local SORTES = { "Disque", "Poussiere", "Etoile", "Disque", "Poussiere", "Disque", "Etoile", "Poussiere", "Disque", "Poussiere" } -- tour 6
for i = 1, 40 do
	local sorte = SORTES[(i - 1) % 10 + 1]
	local p = part(root, "Particule_" .. i, Vector3.one * 0.1, O, {
		Material = Enum.Material.Neon,
		Shape = (sorte == "Disque" or sorte == "Poussiere") and Enum.PartType.Ball or Enum.PartType.Block,
		Transparency = 1,
	})
	local r = Random.new(i * 7919)
	particules[i] = {
		p = p,
		sorte = sorte,
		angle = r:NextNumber(0, math.pi * 2),
		rayon = r:NextNumber(0.7, 1.9),
		y0 = r:NextNumber(-0.4, 0.6),
		vie = r:NextNumber(0.9, 1.5),
		-- 12 à 20 pendant la croissance, puis 30 à 45 au final (critique du tour 1)
		t0 = i <= 18 and (8.47 + (i - 1) * 0.12) or (T_CLASSE_PART + (i - 19) * 0.03),
		taille = r:NextNumber(0.5, 1.6),
		tour = r:NextNumber(-3, 3),
	}
end

---------------------------------------------------------------------------------------------- l'écran (calque d'UI)
local ecran = part(root, "Ecran", Vector3.new(1, 1, 0.01), O, { Transparency = 1 })
local ui = Instance.new("SurfaceGui")
ui.Name = "UI"
ui.Face = Enum.NormalId.Back
ui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
ui.LightInfluence = 0
ui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ui.ZOffset = 5 -- (AlwaysOnTop efface tout le calque dans les captures en Edit)
ui.Parent = ecran

local function frame(parent, nom, z, props)
	local f = Instance.new("Frame")
	f.Name = nom
	f.BorderSizePixel = 0
	f.BackgroundTransparency = 1
	f.ZIndex = z
	for k, v in props or {} do
		f[k] = v
	end
	f.Parent = parent
	return f
end

local flash = frame(ui, "Flash", 2, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1) })

local FONT = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Heavy, Enum.FontStyle.Italic)

-- une ligne de texte : ombre pleine (copie décalée vers le bas, couleur du contour) + texte en dégradé + contour
-- (recette de la référence : contour 0,12 × TextSize, ombre décalée de 0,19 × la hauteur des capitales)
local function ligne(parent, nom, taille, contourCouleur, decalageOmbre, z)
	local holder = frame(parent, nom, z, { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(1400, taille * 1.4) })
	local echelle = Instance.new("UIScale")
	echelle.Parent = holder
	local function label(n, zz)
		local t = Instance.new("TextLabel")
		t.Name = n
		t.BackgroundTransparency = 1
		t.AnchorPoint = Vector2.new(0.5, 0.5)
		t.Size = UDim2.fromScale(1, 1)
		t.Position = UDim2.fromScale(0.5, 0.5)
		t.FontFace = FONT
		t.TextSize = taille
		t.TextColor3 = Color3.new(1, 1, 1)
		t.ZIndex = zz
		t.Text = ""
		local s = Instance.new("UIStroke")
		s.Color = contourCouleur
		s.Thickness = math.max(2, taille * 0.12)
		s.LineJoinMode = Enum.LineJoinMode.Round
		s.Parent = t
		t.Parent = holder
		return t, s
	end
	local ombre, sOmbre = label("Ombre", 1)
	ombre.TextColor3 = contourCouleur
	ombre.Position = UDim2.new(0.5, 0, 0.5, taille * 0.7 * decalageOmbre)
	local texte, sTexte = label("Texte", 2)
	local grad = Instance.new("UIGradient")
	grad.Rotation = 90
	grad.Parent = texte
	local L = { holder = holder, echelle = echelle, ombre = ombre, texte = texte, grad = grad, strokes = { sOmbre, sTexte }, taille = taille }
	function L.ecrire(s)
		texte.Text = s
		ombre.Text = s
	end
	function L.couleurs(c1, c2, c3)
		grad.Color = seqC(c1, c2, c3)
	end
	function L.alpha(a)
		texte.TextTransparency = a
		ombre.TextTransparency = a
		for _, s in L.strokes do
			s.Transparency = a
		end
	end
	return L
end

-- cote fixe en bas (ScreenGui en jeu) : « 1 IN » blanc + le nombre, plaque floue derrière
local coteBloc = frame(ui, "Cote", 14, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.761), Size = UDim2.fromOffset(10, 10) })
local coteEchelle = Instance.new("UIScale")
coteEchelle.Parent = coteBloc
local plaque = {}
for i = 1, 4 do
	local f = frame(coteBloc, "Plaque_" .. i, i, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(150 + i * 45, 34 + i * 12),
		BackgroundColor3 = hex("5E5878"),
	})
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0.5, 0)
	c.Parent = f
	plaque[5 - i] = f
end
local TAILLE_COTE = 45 -- capitales ≈ 3,6 % de l'écran à l'échelle 1
local coteIn = ligne(coteBloc, "OneIn", TAILLE_COTE, hex("0F0A1E"), 0, 10)
local coteNb = ligne(coteBloc, "Nombre", TAILLE_COTE, hex("0F0A1E"), 0, 11)
for _, L in { coteIn, coteNb } do
	L.ombre.Visible = false -- pas d'ombre sur la cote
	L.holder.Size = UDim2.fromOffset(600, TAILLE_COTE * 1.4)
	L.texte.TextXAlignment = Enum.TextXAlignment.Left
end
coteIn.ecrire("1 IN")
coteIn.couleurs(Color3.new(1, 1, 1), Color3.new(1, 1, 1), Color3.new(1, 1, 1))
local largeurs = {}
local function largeur(s)
	if not largeurs[s] then
		local prm = Instance.new("GetTextBoundsParams")
		prm.Text = s
		prm.Font = FONT
		prm.Size = TAILLE_COTE
		prm.Width = 4000
		largeurs[s] = TextService:GetTextBoundsAsync(prm).X
	end
	return largeurs[s]
end

-- pile de textes (BB_Reveal en jeu) : accrochée par le bas de la ligne du poids
local pile = frame(ui, "Pile", 6, { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(1, 1) })
local pileEchelle = Instance.new("UIScale")
pileEchelle.Parent = pile
-- tailles à l'échelle finale (×1) : capitales 2,9 / 5,8 / 4,8 / 3,4 % de l'écran
-- tour 2 : nom +12 %, classe +20 %, poids +15 % ; contours et dégradés de la critique
local lNom = ligne(pile, "ItemName", 40, hex("160F14"), 0.12, 1)
local lRarete = ligne(pile, "Rarity", 68, hex("482500"), 0.21, 2)
local lClasse = ligne(pile, "SizeClass", 69, hex("16071B"), 0.19, 3)
local lPoids = ligne(pile, "Weight", 45, hex("140617"), 0.16, 4)
lRarete.ombre.TextColor3 = hex("351900")
lRarete.strokes[1].Color = hex("351900")
lNom.ecrire(item.DisplayName)
lNom.couleurs(hex("FFFFFF"), hex("FFF9EA"), hex("FFF3D6"))
lRarete.ecrire(RARETE.DisplayNameUpper .. "!")
lRarete.couleurs(hex("FFF9CF"), hex("FADF9F"), hex("F4C579"))
lClasse.ecrire(string.upper(CLASSE) .. "!")
lClasse.couleurs(hex("F7ABE3"), hex("EE8BCF"), hex("E66ABB"))

-- « ? » au-dessus de l'objet avant la cote (BB_UnboxMark en jeu)
local marque = ligne(ui, "Mark", 29, hex("0F0A1E"), 0.18, 7)
marque.ecrire("???")
marque.couleurs(Color3.new(1, 1, 1), Color3.new(1, 1, 1), Color3.new(1, 1, 1))

-- grand halo blanc qui masque le début (65 à 85 % de la hauteur, 85 % au centre), dessiné à l'écran
local grandHalo = frame(ui, "GrandHalo", 3, { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(600, 600) })
local anneauxHalo = {}
local N_HALO = 40 -- plus d'anneaux : avec 14, on voyait des bandes
for i = 1, N_HALO do
	local r = (i / N_HALO) ^ 0.85 -- tour 6 : bloom sans bord
	local f = frame(grandHalo, "A" .. i, N_HALO + 1 - i, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(r, r),
		BackgroundColor3 = Color3.new(1, 1, 1),
	})
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0.5, 0)
	c.Parent = f
	anneauxHalo[i] = f
end
local function reglerHalo(opacite, couleur)
	local a = opacite <= 0 and 0 or 1 - (1 - math.min(opacite, 0.97)) ^ (1 / N_HALO)
	for _, f in anneauxHalo do
		f.BackgroundColor3 = couleur
		f.BackgroundTransparency = 1 - a
	end
end

local function radialEcran(nom, z, n)
	local g = frame(ui, nom, z, { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(100, 100), Visible = false })
	local an = {}
	for i = 1, n do
		local r = (i / n) ^ 0.8
		local f = frame(g, "A" .. i, n + 1 - i, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(r, r),
			BackgroundColor3 = Color3.new(1, 1, 1),
		})
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0.5, 0)
		c.Parent = f
		an[i] = f
	end
	return {
		g = g,
		regler = function(op, couleur)
			g.Visible = op > 0
			local a = op <= 0 and 0 or 1 - (1 - math.min(op, 0.995)) ^ (1 / n)
			for _, f in an do
				f.BackgroundColor3 = couleur
				f.BackgroundTransparency = 1 - a
			end
		end,
	}
end
local auraOr = radialEcran("AuraOr", 4, 24)
local auraBlanche = radialEcran("AuraBlanche", 5, 24)

-- deux anneaux blancs incomplets qui tournent autour de l'objet (5,67 → 6,23 s)
local anneauxTour = {}
for i = 1, 2 do
	local f = frame(ui, "AnneauTour_" .. i, 8, { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(100, 100) })
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0.5, 0)
	c.Parent = f
	local st = Instance.new("UIStroke")
	st.Color = Color3.new(1, 1, 1)
	st.Thickness = 5
	st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	st.Parent = f
	local gr = Instance.new("UIGradient")
	gr.Transparency = seqT({ { 0, 1 }, { 0.35, 1 }, { 0.6, 0.1 }, { 1, 0 } })
	gr.Parent = st
	anneauxTour[i] = { f = f, st = st }
end

-- tour 6 (critique DA) : éclairs remplis, faits des 4 calques de la planche Eclair (lueur, bord #160700, corps de
-- la couleur du palier, cœur blanc), 8 images en 0,33 s ; plus de polyligne creuse (proche du style refusé)
local eclairs = {}
for i = 1, 6 do
	local g = frame(ui, "Eclair_" .. i, 9, { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(10, 10) })
	local ims = {}
	for j, n in NOMS_CALQUES do
		local im = Instance.new("ImageLabel")
		im.BackgroundTransparency = 1
		im.Size = UDim2.fromScale(1, 1)
		im.Image = CALQ .. "Eclair_" .. n .. ".png"
		im.ImageRectSize = Vector2.new(128, 1024)
		im.ZIndex = j
		im.Parent = g
		ims[j] = im
	end
	eclairs[i] = { g = g, ims = ims }
end
local function poserEclair(e, x, y, h, couleur, angle, alpha, k)
	e.g.Visible = alpha > 0
	if alpha <= 0 then
		return
	end
	e.g.Position = UDim2.fromOffset(x, y)
	e.g.Size = UDim2.fromOffset(h * 0.42, h)
	e.g.Rotation = angle
	local cols = { couleur, hex("160700"), couleur, hex("FFFFF4") }
	for j, im in e.ims do
		im.ImageRectOffset = Vector2.new((k or 0) * 128, 0)
		im.ImageColor3 = cols[j]
		im.ImageTransparency = 1 - alpha * (j == 1 and 0.8 or 1)
	end
end

-- étoiles à quatre branches sur la typographie (0,15 s, toutes les 0,4 à 0,8 s)
local etoiles = {}
for i = 1, 3 do
	local g = frame(ui, "Etoile_" .. i, 12, { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(40, 40) })
	for j, rot in { 0, 90 } do
		local b = frame(g, "B" .. j, 1, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.16, 1),
			Rotation = rot,
			BackgroundColor3 = Color3.new(1, 1, 1),
		})
		local gr = Instance.new("UIGradient")
		gr.Rotation = 90
		gr.Transparency = seqT({ { 0, 1 }, { 0.5, 0 }, { 1, 1 } })
		gr.Parent = b
	end
	etoiles[i] = g
end

-- barres noires (8,2 % en haut, 8,5 % en bas), plus larges que l'écran pour tourner sans montrer leurs bouts
local barreHaut = frame(ui, "BarTop", 20, { AnchorPoint = Vector2.new(0.5, 0), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0 })
local barreBas = frame(ui, "BarBottom", 20, { AnchorPoint = Vector2.new(0.5, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0 })

ecran.Parent = nil
root.Parent = workspace
ecran.Parent = root

------------------------------------------------------------------------------------------------------- le minutage
-- (temps de la référence, en secondes ; voir analyse/fiche.md, § 1)
local T_ECLAT = 4.30 -- le colis éclate (l'œuf touche le sol chez eux)
local T_COUPE = 5.667 -- coupe vers le plan serré, objet blanc sur son disque, « ? »
local T_COTE = 6.267 -- la cote apparaît, la scène s'assombrit en 0,75 s
local T_EPIQUE = 7.333 -- flash violet (la rareté passe à Épique)
local T_REVEL = 8.467 -- révélation : flash, colonne d'or, la pile entre à ×2,55
local T_CLASSE = 15.90 -- COLOSSAL!
local T_FONDU = 17.31 -- textes et cote s'effacent en 0,2 s
local T_BARRES = 18.03 -- barres qui sortent en 0,55 s
local ETAPES = { 10.733, 11.567, 12.40, 13.267, 14.167, 15.033 } -- rafales de 0,45 s
local POIDS = { 10, 40, 130, 360, 860, 1800, KG_FINAL } -- valeur au début de chaque rafale, puis la finale
local PULSES = { 9.80, 10.733, 11.567, 12.40, 13.267, 14.167, 15.033 } -- pulsation de la pile (+14 %)
-- tour 2 : flashs blancs (opacité max, descente) et colonnes (largeur en % de la largeur de l'écran, couleur,
-- durée), d'après la critique de ChatGPT du tour 1 ; montée en une image, descente Quad Out
local FLASHS = { -- début, opacité, couleur, descente (pic tenu 0,04 s, 0,08 s au final)
	-- tour 6 (critique DA) : flashs teintés de la couleur du palier, gains +63 / +92 / +56 / +49 / +53 / +48 / +77
	{ T_ECLAT, 0.15, hex("F4FFE1"), 0.6 },
	{ T_EPIQUE, 0.36, hex("C9A6FF"), 0.2 },
	{ T_REVEL, 0.5, hex("FFD75A"), 0.35 },
	{ 9.80, 0.30, hex("FFE45C"), 0.17 },
	{ 11.567, 0.28, hex("F8EA80"), 0.17 },
	{ 13.267, 0.30, hex("F4B474"), 0.18 },
	{ 13.73, 0.12, hex("F38270"), 0.22 },
	{ 15.033, 0.29, hex("F38270"), 0.18 },
	{ 15.27, 0.14, hex("F874D1"), 0.30 },
	{ T_CLASSE, 0.42, hex("FFE36A"), 0.45 },
}
local SECOUSSES = { -- début, durée, roulis des barres (°), déplacement de l'image (px à 812 de haut)
	{ T_EPIQUE, 0.25, 0.6, 34 },
	{ T_REVEL, 0.28, 0.7, 42 },
	{ 9.80, 0.18, 0.35, 18 },
	{ 11.567, 0.18, 0.35, 18 },
	{ 13.267, 0.18, 0.35, 18 },
	{ 15.033, 0.18, 0.35, 18 },
	{ T_CLASSE, 0.28, 0.7, 36 },
}
local COLONNES = { -- début, durée, couleur, largeur visible (fraction de l'écran), cœur blanc (fraction de la colonne)
	{ T_EPIQUE, 0.45, hex("BB8FFF"), 0.18, 0.25 }, -- tour 6 : largeur vue 4,5 % de l'écran
	{ T_REVEL, 0.6, hex("FFDF57"), 0.12, 0.25 },
	{ 9.80, 0.45, hex("FFE343"), 0.13, 0.22 },
	{ 11.567, 0.45, hex("FFCF36"), 0.13, 0.22 },
	{ 13.267, 0.5, hex("FFD755"), 0.15, 0.22 },
	{ 13.73, 0.55, hex("FF536D"), 0.17, 0.2 },
	{ 15.033, 0.45, hex("FFD748"), 0.16, 0.22 },
	{ 15.27, 0.6, hex("E167FF"), 0.21, 0.2 },
	{ T_CLASSE, 0.85, hex("FFDC38"), 0.28, 0.29 },
}
-- éclairs : 2 à 5 par frappe (temps, nombre)
local FRAPPES = { { T_EPIQUE, 2 }, { T_REVEL, 4 }, { 9.80, 2 }, { 11.567, 3 }, { 13.267, 3 }, { 13.73, 2 }, { 15.033, 3 }, { 15.27, 2 }, { T_CLASSE, 5 } }
-- hauteur de l'objet à l'écran (fraction de la hauteur), mesurée chez eux (dents de scie, § 2.6)
local HAUTEUR_ECRAN = {
	{ T_COUPE, 0.098 }, { T_COTE, 0.088 }, { 7.2, 0.07 }, { T_REVEL, 0.068 }, { 8.60, 0.048 }, { 8.767, 0.048 }, { 9.167, 0.084 }, { 9.767, 0.096 },
	{ 10.067, 0.12 }, { 10.367, 0.105 }, { 10.733, 0.108 }, { 11.033, 0.161 }, { 11.233, 0.133 }, { 11.567, 0.14 },
	{ 11.933, 0.203 }, { 12.267, 0.157 }, { 12.40, 0.16 }, { 12.767, 0.245 }, { 13.2, 0.177 }, { 13.267, 0.18 },
	{ 13.467, 0.267 }, { 13.6, 0.236 }, { 14.167, 0.232 }, { 14.467, 0.275 }, { 14.867, 0.206 }, { 15.033, 0.21 },
	{ 15.5, 0.24 }, { 15.867, 0.203 }, { 16.667, 0.207 }, { 17.53, 0.200 }, { 18.3, 0.2 }, { 18.6, 0.168 },
}
for _, pt in HAUTEUR_ECRAN do
	if pt[1] >= 9.2 then
		pt[2] *= 1.0 -- tour 6 (critique DA) : 0,9 rendait l'œuf trop petit (17 % contre 20-22 %)
	end
end
-- v5, essai 3 (10/12) : la courbe mesurée image par image sur la référence (ressort compris) peut remplacer celle-ci.
-- tools/clement/ouverture_v5_ressort.luau la pose dans _G.OV4_HAUTEUR_ECRAN avant le chargement de ce script.
if type(_G.OV4_HAUTEUR_ECRAN) == "table" then
	HAUTEUR_ECRAN = _G.OV4_HAUTEUR_ECRAN
end
-- taille de base de la pile (1 = sa taille finale), puis plafond (§ 2.4)
local PILE_BASE = { { T_REVEL, 0.39 }, { 8.9, 0.50 }, { 10.0, 0.59 }, { 11.2, 0.75 }, { 12.1, 0.97 }, { 12.7, 1.0 } }
-- paliers de couleur du poids (dégradé haut, milieu, bas) et pulsation au changement
local PALIERS = {
	{ 0, hex("F6F1FF"), hex("E9EAFB"), hex("E0E4F8"), 0, 1 },
	{ 10, hex("CDFFB1"), hex("B8FB9B"), hex("9EF888"), 0, 1 },
	{ 100, hex("F6F396"), hex("F8EA80"), hex("F3E16C"), 0.31, 1 },
	{ 250, hex("FFD098"), hex("F4B474"), hex("E99750"), 0.27, 1 },
	{ 820, hex("F59E86"), hex("F38270"), hex("F2625E"), 0.35, 1.17 },
	{ 2500, hex("F993DF"), hex("F874D1"), hex("FB56C3"), 0.43, 1.24 },
}
-- v5, essai 3 : seuils de couleur calés sur les paliers de poids (le rouge arrive avec le 1 000 qui claque)
if type(_G.OV4_SEUILS_PALIERS) == "table" then
	for i, s in _G.OV4_SEUILS_PALIERS do
		if PALIERS[i] then
			PALIERS[i][1] = s
		end
	end
end

-- poids affiché au temps t (une valeur par image pendant les rafales, courbe en S sur le logarithme)
local LENT = { { 8.467, 1 }, { 8.93, 1 }, { 9.10, 1.5 }, { 9.25, 2 }, { 9.40, 3 }, { 9.90, 3 }, { 10.0, 4 }, { 10.08, 5 }, { 10.13, 6 }, { 10.17, 8 }, { 10.23, 10 } }
local function poidsA(t)
	-- v5, essai 3 (10/12) : paliers de poids de Clément (le compteur bute sur 99 et 999, puis 100 et 1 000 claquent),
	-- posés par ouverture_v5_ressort.luau dans _G.OV4_POIDS ; nil = courbe de la v4
	if type(_G.OV4_POIDS) == "function" then
		local v = _G.OV4_POIDS(t)
		if v then
			return v
		end
	end
	if t < ETAPES[1] then
		local v = courbe(LENT, t)
		return v < 10 and math.floor(v * 2 + 0.5) / 2 or 10
	end
	for i = #ETAPES, 1, -1 do
		if t >= ETAPES[i] then
			local u = clamp01((t - ETAPES[i]) / 0.45)
			local e = (1 - math.cos(math.pi * u)) / 2
			local a, b = math.log(POIDS[i]), math.log(POIDS[i + 1])
			return math.floor(math.exp(a + (b - a) * e) + 0.5)
		end
	end
	return 1
end
local function palierDe(kg)
	local idx = 1
	for i, p in PALIERS do
		if kg >= p[1] then
			idx = i
		end
	end
	return idx
end
-- moment où le poids a passé chaque seuil (pour la pulsation du changement de couleur)
local passages = {}
do
	local prev = 1
	for k = 0, math.ceil((18.6 - 8.467) * FPS) do
		local t = 8.467 + k / FPS
		local p = palierDe(poidsA(t))
		if p ~= prev then
			passages[p] = t
			prev = p
		end
	end
end
-- tour 3 : à chaque palier de poids, 2 éclairs et des étoiles
for _, tp in passages do
	table.insert(FRAPPES, { tp, 2 })
end
-- cote au temps t
local function coteA(t)
	-- tour 2 : 2 → 14 avant la frappe violette, saut à 38, → 68, puis saut à 190 à la révélation (× 2,8)
	if t < T_EPIQUE then
		local u = clamp01((t - T_COTE) / (T_EPIQUE - 1 / FPS - T_COTE))
		return 2 * 7 ^ (u * u) -- tour 6 : la montée accélère
	elseif t < T_REVEL then
		local u = clamp01((t - T_EPIQUE) / (T_REVEL - 1 / FPS - T_EPIQUE))
		return 38 * (68 / 38) ^ (0.5 - 0.5 * math.cos(math.pi * u)) -- tour 6 : Sine InOut, plus fort pas vers 7,9 s
	end
	local kg = poidsA(t)
	if kg <= 10 then
		return ODDS_RARETE
	end
	local u = math.log(kg / 10) / math.log(KG_FINAL / 10)
	local v = ODDS_RARETE * (ODDS_FINALE / ODDS_RARETE) ^ u
	return v
end

------------------------------------------------------------------------------------------------------- une image
local function impulsion(t, t0, duree)
	local u = (t - t0) / duree
	if u < 0 or u > 1 then
		return 0
	end
	return 1 - outQuad(u)
end

local function sineInOut(x)
	return (1 - math.cos(math.pi * clamp01(x))) / 2
end
local function cubicInOut(x)
	x = clamp01(x)
	return x < 0.5 and 4 * x ^ 3 or 1 - (-2 * x + 2) ^ 3 / 2
end
local function hasard(n)
	return (math.sin(n * 12.9898) * 43758.5453) % 1
end
-- teintes posées sur l'objet (couleur, opacité) à chaque frappe : 3 images pleines puis retour en 0,22 s
local TEINTES = { { 11.567, hex("FFE343"), 0.6 }, { 13.73, hex("FF5879"), 0.6 }, { 15.033, hex("FFD65A"), 0.65 }, { 15.27, hex("DF69FF"), 0.55 } }
local VIOLET = hex("8A77E0") -- tour 5 : saturation −35 % (était 5A3CE0) -- en Neon, un lavande clair ressort blanc et un violet moyen ressort rose

-- caméra serrée au temps t (centre de l'objet non soulevé, distance tirée de la hauteur voulue à l'écran)
-- vitesse d'orbite (°/s) par morceaux, intégrée : 15 jusqu'à 6,8 s, 19 jusqu'à 8,4, 25 jusqu'à 10,8, 22 jusqu'à
-- COLOSSAL, puis ralentie de 40 % en 0,55 s
local VITESSES = { { T_COUPE, 15 }, { 6.8, 19 }, { 8.4, 25 }, { 10.8, 22 }, { 15.9, 22 }, { 16.45, 13 }, { 19, 13 } }
local function orbite(t)
	local a, pas = 0, 1 / 96
	local x = T_COUPE
	while x < t do
		local dx = math.min(pas, t - x)
		a += courbe(VITESSES, x + dx / 2) * dx
		x += dx
	end
	return a
end
local function sineOut(x)
	return math.sin(math.pi / 2 * clamp01(x))
end
local function camSerree(t, centre0, H)
	local h = courbe(HAUTEUR_ECRAN, t)
	local d = H / (h * 2 * TAN)
	local az = math.rad(160 + orbite(t))
	local el = math.rad(14 + 12 * sineInOut((t - 12.1) / 4))
	local dir = Vector3.new(math.sin(az) * math.cos(el), math.sin(el), math.cos(az) * math.cos(el))
	-- centre de l'objet à l'écran : 50 % à la coupe, descend à 57 % (Sine Out) à 6,27 s, puis 62 % (la lévitation le
	-- remonte vers 54 %), 64 % après 9,2 s
	local decal
	if t < T_COTE then
		decal = lerp(0, 0.075, sineOut((t - T_COUPE) / (T_COTE - T_COUPE)))
	elseif t < 9.2 then
		decal = lerp(0.075, 0.117, sineInOut((t - T_COTE) / 0.78))
	else
		decal = lerp(0.117, 0.14, clamp01((t - 9.2) / 1.0))
	end
	return centre0 + dir * d, centre0 + Vector3.new(0, decal * 2 * d * TAN, 0), d
end

local function frameA(t)
	local cam = workspace.CurrentCamera
	local k = math.floor((t - 4.10) * FPS + 0.5)

	-- objet : poids → taille (Weight.DisplayScaleAt, relative à 10 kg), posé dans l'herbe
	local kg = t >= T_REVEL and poidsA(t) or 1
	local s = Weight.DisplayScaleAt(math.max(kg, 1)) / Weight.DisplayScaleAt(10)
	local H = H_OEUF * s
	local base0 = O * CFrame.new(0, HAUT_SOCLE, 0)
	local centre0 = base0.Position + Vector3.new(0, H / 2, 0)

	-- caméra : plan large du jeu jusqu'à 5,20 s, rapprochement Cubic InOut caché sous le halo jusqu'à 5,667 s,
	-- puis plan serré en orbite (12°/s, puis 20°/s après 8,4 s) qui monte de 12° entre 12,1 et 16,1 s
	local posCam, cible, d
	-- tour 3 : plan large 28 % plus près, rapprochement 0,35 s plus tôt
	local posL, cibleL = ORIGINE + Vector3.new(3.762, 4.5, -10.336) * 0.55 + Vector3.new(0, 0.6, 0), ORIGINE + Vector3.new(0, 1.2, 0)
	if t < 4.55 then
		posCam, cible = posL, cibleL
		d = (posCam - centre0).Magnitude
	elseif t < T_COUPE then
		local pS, cS = camSerree(T_COUPE, centre0, H)
		local u = cubicInOut((t - 4.55) / (T_COUPE - 4.55))
		posCam, cible = posL:Lerp(pS, u), cibleL:Lerp(cS, u)
		d = (posCam - centre0).Magnitude
	else
		posCam, cible, d = camSerree(t, centre0, H)
	end
	-- secousses : déplacement de l'image (le roulis ne passe que dans les barres)
	local rot, decalPx = 0, 0
	for _, se in SECOUSSES do
		local u = (t - se[1]) / se[2]
		if u >= 0 and u < 1 then
			local signe = (math.floor(k / 2) % 2 == 0) and 1 or -1
			rot = se[3] * (1 - u) * signe
			decalPx = se[4] * (1 - u) * signe
		end
	end
	do
		local cf0 = CFrame.lookAt(posCam, cible)
		local pxS = 2 * d * TAN / VP_H
		local v = cf0.RightVector * decalPx * 0.5 * pxS + cf0.UpVector * decalPx * pxS
		posCam, cible = posCam + v, cible + v
	end
	local camCF = CFrame.lookAt(posCam, cible)
	cam.CameraType = Enum.CameraType.Scriptable
	cam.FieldOfView = FOV
	cam.CFrame = camCF
	local vers = (posCam - centre0).Unit
	local plat = Vector3.new(vers.X, 0, vers.Z).Unit
	local face = CFrame.lookAt(Vector3.zero, -plat) -- le devant (−Z du modèle) regarde la caméra
	-- tour 3 : rotation propre de l'objet (30°/s dès 9,2 s) et inclinaison de ±3° (période 1,25 s)
	if t >= 9.2 then
		face = face * CFrame.Angles(math.rad(3) * math.sin(2 * math.pi * (t - 9.2) / 1.25), math.rad(30) * (t - 9.2), 0)
	end
	local pxStud = 2 * d * TAN / VP_H

	-- levée : l'œuf s'élève de 8 % de l'écran entre 6,27 et 7,05 s (Sine InOut), flotte, puis retombe à la révélation ;
	-- arrivée : petit saut hors du colis en 0,45 s ; ensuite oscillation de ±0,6 % de l'écran sur 0,9 s
	local leve = 0
	if t >= T_ECLAT and t < T_ECLAT + 0.45 then
		leve = 2.2 * H_OEUF * math.sin(math.pi * (t - T_ECLAT) / 0.45)
	elseif t >= T_COTE and t < T_REVEL then
		leve = 0.08 * VP_H * pxStud * sineInOut((t - T_COTE) / 0.78) + 0.006 * VP_H * pxStud * math.sin(2 * math.pi * (t - T_COTE) / 0.9)
	elseif t >= T_REVEL and t < T_REVEL + 0.15 then
		leve = 0.08 * VP_H * pxStud * (1 - outQuad((t - T_REVEL) / 0.15))
	end
	if t >= T_REVEL + 0.15 then
		leve = 0.006 * VP_H * pxStud * (1 + math.sin(2 * math.pi * (t - T_REVEL) / 0.9))
	end
	local base = base0 * CFrame.new(0, leve, 0)
	local centre = base.Position + Vector3.new(0, H / 2, 0)

	-- colis : grossit un peu juste avant l'éclatement, puis disparaît
	if t < T_ECLAT then
		local u = clamp01((t - (T_ECLAT - 0.2)) / 0.2)
		colis:ScaleTo(scaleColis * (1 + 0.15 * u * u))
		local _, dc = colis:GetBoundingBox()
		colis:PivotTo(base0 * CFrame.new(0, dc.Y / 2, 0))
	end
	for _, dsc in colis:GetDescendants() do
		if dsc:IsA("BasePart") then
			dsc.LocalTransparencyModifier = t < T_ECLAT and 0 or 1
		end
	end

	-- objet : blanc, puis il vire au violet (6,35 → 7,15 s), or à la révélation, puis ses vraies couleurs sous un
	-- remplissage or qui s'efface ; aux frappes, une teinte translucente (le modèle reste lisible)
	local opTeinte, couleurTeinte, montrerOeuf, montrerContour = 0, Color3.new(1, 1, 1), false, false
	if t >= T_ECLAT and t < T_REVEL then
		opTeinte = 1
		couleurTeinte = Color3.new(1, 1, 1):Lerp(VIOLET, clamp01((t - 6.35) / 0.8))
		montrerContour = t >= 6.6
	elseif t >= T_REVEL and t < 8.73 then
		opTeinte, couleurTeinte = 1, hex("FFE27A")
	elseif t >= 8.73 then
		montrerOeuf, montrerContour = true, true
		if t < 9.95 then
			opTeinte, couleurTeinte = lerp(0.7, 0.4, clamp01((t - 8.73) / 0.3)) * (1 - clamp01((t - 9.5) / 0.45)), hex("FFE9A0")
		end
		if t >= T_CLASSE then -- remplissage du final (tour 4) : 95, 85, 60, 40, 20, 10, 0 %
			local o = courbe({ { 0, 0.95 }, { 0.15, 0.85 }, { 0.3, 0.6 }, { 0.5, 0.4 }, { 0.75, 0.2 }, { 1.1, 0.1 }, { 1.6, 0 } }, t - T_CLASSE)
			if o > opTeinte then
				opTeinte, couleurTeinte = o, hex("FFF5B8")
			end
		end
		for _, te in TEINTES do
			local age = t - te[1]
			if age >= 0 and age < 3 / FPS + 0.22 then
				local o = te[3] * (age < 3 / FPS and 1 or 1 - (age - 3 / FPS) / 0.22)
				if o > opTeinte then
					opTeinte, couleurTeinte = o, te[2]
				end
			end
		end
	end
	local surOeuf = montrerOeuf and opTeinte > 0
	oeuf:ScaleTo(scaleOeuf * s)
	oeuf:PivotTo(CFrame.new(base.Position) * face)
	teinte:ScaleTo(scaleOeuf * s * (surOeuf and 1.03 or 1))
	teinte:PivotTo(CFrame.new(base.Position - Vector3.new(0, surOeuf and H * 0.015 or 0, 0)) * face)
	montrer(partsOeuf, montrerOeuf)
	montrer(partsTeinte, opTeinte > 0)
	-- tour 7 : en Neon le violet ressortait rose pâle ; pendant la phase violette, plastique lisse #B39BE9 translucide (65 %)
	local phaseViolette = t >= 6.6 and t < T_REVEL
	for _, pt in partsTeinte do
		pt.Color = phaseViolette and hex("B39BE9") or couleurTeinte
		pt.Material = phaseViolette and Enum.Material.SmoothPlastic or Enum.Material.Neon
		pt.Transparency = phaseViolette and 0.35 or 1 - opTeinte
	end
	-- contour : copie blanche posée derrière l'objet sur le rayon de la caméra, agrandie de 3 px de chaque côté
	local dist = (posCam - centre).Magnitude
	local hPx = H / (2 * dist * TAN) * VP_H
	local delta = LARG_OEUF * s * 0.9
	local kContour = s * (dist + delta) / dist * (1 + 2 * 3 / math.max(hPx, 1))
	contour:ScaleTo(scaleOeuf * kContour)
	local hC = H_OEUF * kContour
	local centreC = centre - vers * delta
	contour:PivotTo(CFrame.new(centreC - Vector3.new(0, hC / 2, 0)) * face)
	montrer(partsContour, montrerContour)

	-- lueur au sol (35-45 % au centre, 0 au bord, 1,8 × l'objet) et halo radial derrière (45 % → 0, 2,2 × l'objet)
	local couleurPhase = t < 6.35 and Color3.new(1, 1, 1) or (t < 9.7 and hex("C698FF") or hex("FFD25A"))
	local violetCroissance = t >= 9.7 and t < T_CLASSE -- tour 4 : l'aura violette reste pendant la croissance
	local pulsH = lerp(0.9, 1.12, (1 - math.cos(2 * math.pi * (t - T_COTE) / 1.5)) / 2)
	local opHalo, couleurHalo, kHalo = 0.6, couleurPhase, 2.5 * pulsH
	if t >= 6.35 and t < 9.7 then -- aura violette : opacité ×2, diamètre ×1,7
		opHalo, kHalo = 0.22, 1.6 * pulsH -- tour 6 : plus de bulle, le disque au sol porte la phase
	end
	if violetCroissance then
		opHalo, couleurHalo, kHalo = 0.5, hex("C698FF"), 2.7 * pulsH
	end
	for tp in pairs(passages) do -- pulsation ×1,35 du halo à chaque palier
		kHalo *= 1 + 0.35 * impulsion(t, passages[tp], 0.3)
	end
	for _, te in TEINTES do -- pulsation ×1,5 aux changements de couleur
		local a = t - te[1]
		if a >= 0 and a < 0.36 then
			kHalo *= a < 0.08 and lerp(1, 1.5, a / 0.08) or lerp(1.5, 1, (a - 0.08) / 0.28)
		end
	end
	local opCoeur = 0
	if t >= T_CLASSE then -- final (tour 4) : halo or #FFCE21 2,6 × l'objet et cœur blanc 1,25 ×, derrière l'objet
		local u = t - T_CLASSE
		opHalo = courbe({ { 0, 0.9 }, { 0.3, 0.85 }, { 0.5, 0.8 }, { 0.75, 0.75 }, { 1.1, 0.65 }, { 1.6, 0.55 }, { 2.2, 0.4 }, { 3.0, 0.35 } }, u)
		couleurHalo, kHalo = hex("FFCE21"):Lerp(hex("FFE044"), 0.5), 2.6
		opCoeur = courbe({ { 0, 1 }, { 0.3, 0.95 }, { 0.5, 0.9 }, { 0.75, 0.85 }, { 1.1, 0.75 }, { 1.6, 0.7 }, { 2.2, 0.55 }, { 3.0, 0.45 } }, u)
	end
	if t >= T_ECLAT then
		local violet = t >= 6.35 and t < 9.7
		local dd = LARG_OEUF * s * (violet and 2.25 or 2.25)
		disque.Size = Vector3.new(dd, 0.05, dd)
		disque.CFrame = base0 * CFrame.new(0, 0.04, 0)
		disqueR.gui.PixelsPerStud = 300 / dd
		disqueR.regler(t < T_COUPE and 0.6 or (violet and 0.5 or (t < T_CLASSE and 0.25 or 0.4)), violet and hex("CEB3FF") or couleurPhase)
		local tl = LARG_OEUF * s * kHalo
		lueur.Size = Vector3.new(tl, tl, 0.05)
		local cL = centre - vers * (LARG_OEUF * s * 0.45)
		lueur.CFrame = CFrame.lookAt(cL, cL + vers)
		lueurR.gui.PixelsPerStud = 300 / tl
		lueurR.regler(t < T_COUPE and 0 or opHalo, couleurHalo)
		local tc = LARG_OEUF * s * 1.25 * 1.5
		coeurR.p.Size = Vector3.new(tc, tc, 0.05)
		local cC = centre - vers * (LARG_OEUF * s * 0.35)
		coeurR.p.CFrame = CFrame.lookAt(cC, cC + vers)
		coeurR.gui.PixelsPerStud = 300 / tc
		coeurR.regler(opCoeur, hex("FFFFFF"))
		-- tour 5 : foyers asymétriques (gauche 40 %, −42 %, haut 15 %, 85 %, 1,8 s ; droit 30 %, +45 %, haut 28 %, 75 %, 2,1 s)
		local FOY = { { 0.40, -0.42, 0.15, 0.85, 1.8, 0.12, hex("FFFFFF"), 0 }, { 0.30, 0.45, 0.28, 0.75, 2.1, 0.15, hex("FFFCE1"), 0.15 } }
		for i, fy in FOY do
			local f = foyers[i]
			local u = t - T_CLASSE
			local op = 0
			if u >= 0 and u < fy[5] then
				op = fy[4] * clamp01(u / 0.1) * (1 - clamp01((u - fy[5] * 0.6) / (fy[5] * 0.4)))
			end
			local puls = 1 + fy[6] * math.sin(2 * math.pi * (u - fy[8]) / 0.6)
			local tf = LARG_OEUF * s * fy[1] * 2.2 * puls
			f.p.Size = Vector3.new(tf, tf, 0.05)
			local cF = centre - vers * (LARG_OEUF * s * 0.3) + camCF.RightVector * (fy[2] * LARG_OEUF * s) + Vector3.new(0, fy[3] * H, 0)
			f.p.CFrame = CFrame.lookAt(cF, cF + vers)
			f.gui.PixelsPerStud = 300 / tf
			f.regler(op, fy[7])
		end
	else
		for _, f in foyers do
			f.regler(0, Color3.new(1, 1, 1))
		end
		coeurR.regler(0, Color3.new(1, 1, 1))
		disqueR.regler(0, couleurPhase)
		lueurR.regler(0, couleurPhase)
	end

	-- anneaux horizontaux autour de l'objet (5,667 → 6,23 s) : plaques couchées un peu penchées vers la caméra,
	-- vues en ellipse ; 2,5 × la largeur de l'objet, contour épais, 340°/s en sens contraires
	for i, an in anneauxH do
		local u = (t - T_COUPE) / (6.23 - T_COUPE) -- tour 7 : anneaux remis (vus dans la référence), fins et presque à plat
		an.gui.Enabled = u >= 0 and u < 1
		if an.gui.Enabled then
			local dA = LARG_OEUF * s * 2.7 * (i == 1 and 1 or 0.88)
			an.p.Size = Vector3.new(dA, 0.05, dA)
			local axe = plat:Cross(Vector3.yAxis)
			an.p.CFrame = CFrame.new(centre + Vector3.new(0, (i - 1.5) * H * 0.25, 0)) * CFrame.fromAxisAngle(axe, math.rad(-14)) -- tour 7 : ellipse 0,25-0,35 ; tour 5 : +22° penchait la face vers l'arrière (vue de profil)
			an.gui.PixelsPerStud = 400 / dA
			an.st.Thickness = 24 -- tour 7 : −40 %
			if not an.st:FindFirstChild("Arc") then -- arc incomplet : bouts qui s'effacent
				local gr = Instance.new("UIGradient")
				gr.Name = "Arc"
				gr.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0), NumberSequenceKeypoint.new(0.7, 0), NumberSequenceKeypoint.new(1, 1) })
				gr.Parent = an.st
			end
			an.f.Rotation = (i == 1 and 1 or -1) * 340 * (t - T_COUPE) + i * 120
			an.st.Transparency = 1 - 0.55 * math.min(1, 2.2 * math.sin(math.pi * u)) -- tour 7 : opacité 45-60 %
		end
	end
	-- tour 6 : la foudre s'abat sur l'objet à chaque palier (8 images, 1/3 s) et un impact en 16 images (0,5 s) ;
	-- deux arcs d'aura en calques tournent autour de l'objet pendant la croissance
	do
		local FOUDRE = { { 9.80, "Or" }, { 10.733, "Or" }, { 11.567, "Or" }, { 12.40, "Or" }, { 13.267, "Or" }, { 13.73, "Rose" },
			{ 14.167, "Or" }, { 15.033, "Or" }, { 15.27, "Violet" }, { T_CLASSE, "Or" } }
		local fo, im = nil, nil
		for _, f in FOUDRE do
			local age = t - f[1]
			if age >= 0 and age < 8 / 24 then fo = { age, f[2] } end
			if age >= 0 and age < 0.5 then im = { age, f[2] } end
		end
		foudre.gui.Enabled = fo ~= nil
		if fo then
			local k = math.min(7, math.floor(fo[1] * 24))
			local haut = centre + Vector3.new(0, H * 0.45, 0)
			local cfB = CFrame.lookAt(haut, Vector3.new(posCam.X, haut.Y, posCam.Z))
			local lim = 0.084 * VP_H
			local function yE(pnt)
				local l = camCF:PointToObjectSpace(pnt)
				if l.Z >= -0.01 then return -1e9 end
				return VP_H / 2 - (l.Y / -l.Z) / TAN * VP_H / 2
			end
			local b0, h0 = 1, 90
			if yE((cfB * CFrame.new(0, h0, 0)).Position) < lim then
				for _ = 1, 14 do
					local m = (b0 + h0) / 2
					if yE((cfB * CFrame.new(0, m, 0)).Position) < lim then h0 = m else b0 = m end
				end
			end
			local lg = b0 * 128 / 1024
			foudre.p.Size = Vector3.new(lg, b0, 0.05)
			foudre.p.CFrame = cfB * CFrame.new(0, b0 / 2, 0) + vers * (LARG_OEUF * s * 0.2)
			foudre.gui.PixelsPerStud = math.min(1024 / b0, 60)
			foudre.case(Vector2.new(k * 128, 0), Vector2.new(128, 1024), PACKS[fo[2]], 1)
		end
		impactC.gui.Enabled = im ~= nil
		if im then
			local k = math.min(15, math.floor(im[1] / 0.5 * 16))
			local ti = LARG_OEUF * s * 1.8
			impactC.p.Size = Vector3.new(ti, ti, 0.05)
			local cI = centre + Vector3.new(0, H * 0.2, 0) + vers * (LARG_OEUF * s * 0.6)
			impactC.p.CFrame = CFrame.lookAt(cI, cI + vers)
			impactC.gui.PixelsPerStud = 256 / ti
			impactC.case(Vector2.new((k % 4) * 256, math.floor(k / 4) * 256), Vector2.new(256, 256), PACKS[im[2]], 1)
		end
		local actif = t >= 9.7 and t < T_CLASSE + 1.2
		for i, a in arcsC do
			a.gui.Enabled = actif
			if actif then
				local op = clamp01((t - 9.7) / 0.2) * (1 - clamp01((t - T_CLASSE - 0.8) / 0.4))
				local dA = LARG_OEUF * s * (i == 1 and 2.5 or 2.1)
				a.p.Size = Vector3.new(dA, 0.05, dA)
				local axe = plat:Cross(Vector3.yAxis)
				a.p.CFrame = CFrame.new(centre + Vector3.new(0, (i == 1 and -0.18 or 0.22) * H, 0)) * CFrame.fromAxisAngle(axe, math.rad(i == 1 and -28 or -36))
				a.gui.PixelsPerStud = 256 / dA
				local k = math.floor(t * 12) % 16
				for _, imL in a.images do
					imL.Rotation = (i == 1 and 1 or -1) * (i == 1 and 260 or 200) * (t - 9.7) + i * 140
				end
				a.case(Vector2.new((k % 4) * 256, math.floor(k / 4) * 256), Vector2.new(256, 256), t >= T_CLASSE and PACKS.Or or PACKS.Violet, op)
			end
		end
	end
	-- onde au sol, violette, toutes les 0,75 s pendant la phase violette
	do
		local actif = t >= 6.35 and t < 9.7
		onde.gui.Enabled = actif
		if actif then
			local u = ((t - 6.35) % 0.75) / 0.75
			local dO = LARG_OEUF * s * lerp(1.2, 3.4, outQuad(u))
			onde.p.Size = Vector3.new(dO, 0.05, dO)
			onde.p.CFrame = base0 * CFrame.new(0, 0.06, 0)
			onde.gui.PixelsPerStud = 400 / dO
			onde.st.Color = hex("E2CCFF")
			onde.st.Thickness = 12
			onde.st.Transparency = 1 - 0.85 * (1 - u)
			onde.gr.Transparency = seqT({ { 0, 0 }, { 1, 0 } })
		end
	end

	-- assombrissement (≈ 42 % en 0,75 s, un peu rendu après la révélation, rendu à COLOSSAL)
	local sombre = 0
	if t >= T_COTE and t < T_CLASSE then
		sombre = t < T_REVEL and clamp01((t - T_COTE) / 0.75) or 1
	end
	-- tour 4 : 0,52 jusqu'à la révélation, puis 0,38 jusqu'à 10,02 s, 0,48 jusqu'à 13,27 s, 0,44 jusqu'à COLOSSAL
	local aSombre = 0.44 * sombre -- tour 5 : 0,52 → 0,44 ; croissance 0,40 puis 0,35 (transitions 0,15 s)
	if t >= T_REVEL and t < T_CLASSE then
		aSombre = courbe({ { T_REVEL, 0.38 }, { 10.02, 0.38 }, { 10.17, 0.40 }, { 13.27, 0.40 }, { 13.42, 0.35 }, { 15.9, 0.35 } }, t)
	end
	voileSolF.BackgroundTransparency = sombre > 0 and (1 - aSombre) or 1
	voileFondF.BackgroundTransparency = sombre > 0 and (1 - aSombre) or 1
	local derriere = centre0 - plat * (LARG_OEUF * s * 1.4)
	voileFond.CFrame = CFrame.lookAt(derriere, derriere + plat) * CFrame.new(0, 150, 0)
	-- tour 5 : le voile du sol commence au bas de l'image, devant la caméra ; il partait 60 studs derrière elle,
	-- son centre était plus près que le calque d'écran, il se dessinait par-dessus (coupure des flashs, cote grise)
	local dirBas = camCF:VectorToWorldSpace(Vector3.new(0, -TAN, -1)).Unit
	local proche = 0
	if dirBas.Y < -0.01 then
		local hit = posCam + dirBas * ((posCam.Y - ORIGINE.Y) / -dirBas.Y)
		proche = math.max(0, (hit - posCam):Dot(-plat) - 1.5)
	end
	local pres = Vector3.new(posCam.X, ORIGINE.Y, posCam.Z) - plat * proche
	local loin = Vector3.new(derriere.X, ORIGINE.Y, derriere.Z)
	local milieu = (pres + loin) / 2
	local longueur = math.max((pres - loin).Magnitude, 1)
	voileSol.Size = Vector3.new(400, 0.02, longueur)
	voileSol.CFrame = CFrame.lookAt(milieu, milieu + plat) * CFrame.new(0, 0.06, 0)

	-- colonnes : cœur blanc (20 %, 85 %), bande de couleur (60 %, 55 %), diffusion (100 %, 20 %), inclinaison ±8°
	local largeurEcranStuds = 2 * dist * TAN * VP_W / VP_H
	local libres = { 1, 2, 3, 4 }
	for _, c in colonnes do
		c.gui.Enabled = false
	end
	for n, co in COLONNES do
		local u = (t - co[1]) / co[2]
		if u >= 0 and u < 1 and #libres > 0 then
			local c = colonnes[table.remove(libres, 1)]
			local w = co[4] * largeurEcranStuds
			local inclin = math.rad(-11) -- tour 7 : colonne penchée de 11° comme la référence (le haut vers la droite)
			local bas = base0.Position
			-- tour 4 : hauteur bornée pour que le haut reste sous la barre noire (la colonne passait devant)
			local cfB = CFrame.lookAt(bas, Vector3.new(posCam.X, bas.Y, posCam.Z)) * CFrame.Angles(0, 0, inclin)
			local lim = 0.084 * VP_H
			local function yEcran(pnt) -- projection sur l'image de 1626 × 812 (pas la fenêtre de Studio)
				local l = camCF:PointToObjectSpace(pnt)
				if l.Z >= -0.01 then
					return -1e9
				end
				return VP_H / 2 - (l.Y / -l.Z) / TAN * VP_H / 2
			end
			local bas0, haut0 = 1, 80
			if yEcran((cfB * CFrame.new(0, haut0, 0)).Position) < lim then
				for _ = 1, 14 do
					local m = (bas0 + haut0) / 2
					if yEcran((cfB * CFrame.new(0, m, 0)).Position) < lim then
						haut0 = m
					else
						bas0 = m
					end
				end
			end
			c.p.Size = Vector3.new(w, bas0, 0.05)
			c.p.CFrame = cfB * CFrame.new(0, bas0 / 2, 0)
			c.gui.PixelsPerStud = math.min(300 / w, 40)
			c.gui.Enabled = true
			local a = (u < 0.08 and 1 or 1 - outQuad((u - 0.08) / 0.92)) -- tour 5 : lancement −20 %
			local fond = { 0.5, 0.22, 0.1 } -- diffusion 50 %, bande 78 %, cœur 90 %
			c.couches[3].f.Size = UDim2.fromScale(co[5], 1)
			for i, cc in c.couches do
				cc.f.BackgroundColor3 = i == 3 and hex("FFFEEB") or co[3]
				cc.f.BackgroundTransparency = 1 - (1 - fond[i]) * a
			end
		end
	end

	-- particules : 18 qui tournent pendant la croissance, puis 22 éclats d'or projetés au final
	local droite = camCF.RightVector
	for i, pa in particules do
		local age = t - pa.t0
		local visible = false
		if i <= 18 and age >= 0 and t < T_FONDU + 0.2 then
			local ph = (age % pa.vie) / pa.vie
			local r = pa.rayon * LARG_OEUF * s * 1.2
			local ang = pa.angle + age * 0.25 -- tour 6 : montée lente, presque verticale
			local pos = centre + droite * math.cos(ang) * r + Vector3.new(0, (pa.y0 + ph * 0.9) * H, 0) + vers * (math.sin(ang) * r * 0.6)
			pa.p.CFrame = CFrame.lookAt(pos, posCam) * CFrame.Angles(0, 0, pa.tour + age * 2)
			pa.p.Transparency = 1 - 0.85 * math.sin(math.pi * ph)
			visible = true
		elseif i > 18 and age >= 0 and age < 1.3 then
			local dir = (droite * math.cos(pa.angle) + Vector3.new(0, math.abs(math.sin(pa.angle)) + 0.3, 0)).Unit
			local v = pa.rayon * LARG_OEUF * s * 2.2
			local pos = centre + dir * v * age + Vector3.new(0, -1.5 * H * age * age, 0)
			pa.p.CFrame = CFrame.lookAt(pos, posCam) * CFrame.Angles(0, 0, pa.tour + age * 6)
			pa.p.Transparency = 0.1 + 0.9 * age / 1.3
			visible = true
		end
		if visible then
			local sz = pa.taille * 1.2
			if pa.sorte == "Disque" then
				pa.p.Size = Vector3.one * 9 * sz * pxStud
				pa.p.Color = hex("FFE45C")
				pa.p.Transparency = math.max(pa.p.Transparency, 0.35) -- plus doux
			elseif pa.sorte == "Poussiere" then
				pa.p.Size = Vector3.one * 5 * sz * pxStud
				pa.p.Color = (i % 2 == 0) and hex("D9C2FF") or Color3.new(1, 1, 1)
			elseif pa.sorte == "Etoile" then -- losange blanc
				pa.p.Size = Vector3.new(2 * sz * pxStud, 12 * sz * pxStud, 1 * pxStud) -- tour 6 : branche fine, pas de losange plein
				pa.p.CFrame = pa.p.CFrame * CFrame.Angles(0, 0, -(pa.tour + age * 2))
				pa.p.Color = Color3.new(1, 1, 1)
			else -- fragment d'or
				pa.p.Size = Vector3.new(13 * sz * pxStud, 4 * sz * pxStud, 3 * pxStud)
				pa.p.Color = hex("FFC94A")
			end
		else
			pa.p.Transparency = 1
		end
	end

	--------------------------------------------------------------------------------------------------- l'écran
	local hEcran = 2 * 1 * TAN
	ecran.Size = Vector3.new(hEcran * VP_W / VP_H, hEcran, 0.01)
	ecran.CFrame = camCF * CFrame.new(0, 0, -1)
	ui.PixelsPerStud = VP_H / hEcran

	-- flash
	local aFlash, cFlash = 0, Color3.new(1, 1, 1)
	for _, fl in FLASHS do
		local tenue = fl[1] == T_CLASSE and 0.08 or 0.04
		local v = (t >= fl[1] and t < fl[1] + tenue) and fl[2] or impulsion(t, fl[1] + tenue, fl[4]) * fl[2]
		if v > aFlash then
			aFlash, cFlash = v, fl[3]
		end
	end
	flash.BackgroundColor3 = cFlash:Lerp(Color3.new(1, 1, 1), 0.5) -- tour 6 : teinte à moitié, sinon filtre jaune sur toute l'image
	flash.BackgroundTransparency = 1 - aFlash

	-- position de l'objet à l'écran
	local function aEcran(pnt)
		local v = cam:WorldToViewportPoint(pnt)
		return v.X, v.Y
	end
	local hautX, hautY = aEcran(centre + Vector3.new(0, H / 2, 0))
	local cX, cY = aEcran(centre)
	local largPx = LARG_OEUF * s / (2 * dist * TAN) * VP_H

	-- grand halo blanc du début : monte en 0,15 s, tient, se dissipe d'un coup vers 5,6 s
	local opG = 0
	if t >= T_ECLAT and t < 5.75 then
		opG = 0.9 * clamp01((t - T_ECLAT) / 0.5) * (1 - clamp01((t - 5.60) / 0.12) ^ 2) -- tour 6 : montée sur 0,5 s
	end
	grandHalo.Visible = opG > 0
	if opG > 0 then
		local dG = VP_H * lerp(0.8, 1.0, clamp01((t - T_ECLAT) / 0.6))
		grandHalo.Size = UDim2.fromOffset(dG, dG)
		grandHalo.Position = UDim2.fromOffset(cX, cY)
		reglerHalo(opG, hex("F4FFE1"))
	end

	-- final : halo blanc #FFFEEB (1,35 × l'objet) et halo or (2,8 × l'objet), par-dessus l'œuf, pendant 2,2 s puis
	-- tenus en partie jusqu'au bout (critique du tour 2 : 36 % de pixels blancs chez eux, 2 % chez nous)
	if t >= T_CLASSE and t < 18.9 then
		local u = t - T_CLASSE
		local opB = courbe({ { 0, 1 }, { 0.15, 1 }, { 0.35, 0.85 }, { 0.6, 0.65 }, { 0.9, 0.5 }, { 1.4, 0.38 }, { 1.8, 0.3 }, { 2.2, 0.24 }, { 3.0, 0.18 } }, u)
		local opO = 0.35 * courbe({ { 0, 0.9 }, { 0.35, 0.85 }, { 0.6, 0.75 }, { 0.9, 0.7 }, { 1.4, 0.65 }, { 1.8, 0.55 }, { 2.2, 0.45 }, { 3.0, 0.35 } }, u) -- diffusion légère par-dessus
		local dB, dO = largPx * 1.35 * 1.5, largPx * 2.8 * 1.3
		auraBlanche.g.Size = UDim2.fromOffset(dB, dB)
		auraBlanche.g.Position = UDim2.fromOffset(cX, cY)
		auraBlanche.regler(0, hex("FFFEEB")) -- tour 4 : plus de blanc devant l'œuf
		auraOr.g.Size = UDim2.fromOffset(dO, dO)
		auraOr.g.Position = UDim2.fromOffset(cX, cY)
		auraOr.regler(opO, (u < 0.6) and hex("FFE044") or hex("FFE044"):Lerp(hex("FFB521"), clamp01((u - 0.6) / 1.2)))
	else
		auraBlanche.regler(0, Color3.new(1, 1, 1))
		auraOr.regler(0, Color3.new(1, 1, 1))
	end

	-- anneaux à l'écran : remplacés au tour 3 par les anneaux horizontaux en 3D
	for i, an in anneauxTour do
		local u = -1
		an.f.Visible = u >= 0 and u < 1
		if an.f.Visible then
			local dA = largPx * 2.3 * (i == 1 and 1 or 0.82)
			an.f.Size = UDim2.fromOffset(dA, dA)
			an.f.Position = UDim2.fromOffset(cX, cY)
			an.f.Rotation = (i == 1 and 1 or -1) * 340 * (t - T_COUPE) + i * 120
			an.st.Transparency = 1 - math.min(1, 2.2 * math.sin(math.pi * u))
		end
	end

	-- « ??? »
	marque.holder.Visible = t >= T_COUPE and t < T_COTE
	marque.holder.Position = UDim2.fromOffset(hautX, hautY - 30)

	-- cote
	local fondu = 1 - clamp01((t - T_FONDU) / 0.17)
	coteBloc.Visible = t >= T_COTE and fondu > 0
	if coteBloc.Visible then
		local nb = milliers(coteA(t))
		local nbAvant = milliers(coteA(t - 1 / FPS))
		coteEchelle.Scale = lerp(0.83, 1.12, clamp01((t - T_COTE) / 9.63)) * ((nb ~= nbAvant) and 1.04 or 1)
		coteNb.ecrire(nb)
		if t < T_EPIQUE then
			coteNb.couleurs(hex("FFFEFF"), hex("FFFEFF"), hex("FFFEFF"))
			coteNb.strokes[2].Color = hex("090810")
		elseif t < T_REVEL then
			coteNb.couleurs(hex("F6EBFF"), hex("EAE0FA"), hex("DDD5F6"))
			coteNb.strokes[2].Color = hex("090810")
		else
			coteNb.couleurs(hex("FFE0AA"), hex("F6D097"), hex("EFC185"))
			coteNb.strokes[2].Color = hex("160B0C")
		end
		local wIn, wNb, esp = largeur("1 IN"), largeur(nb), TAILLE_COTE * 0.3
		local tot = wIn + esp + wNb
		coteIn.holder.Position = UDim2.fromOffset(-tot / 2 + 300, 0)
		coteNb.holder.Position = UDim2.fromOffset(-tot / 2 + wIn + esp + 300, 0)
		coteIn.alpha(1 - fondu)
		coteNb.alpha(1 - fondu)
		for i, f in plaque do
			f.BackgroundTransparency = 1 - (0.14 * fondu)
			f.Size = UDim2.fromOffset(tot * (0.7 + i * 0.16), TAILLE_COTE * (0.75 + i * 0.28))
		end
	end

	-- pile
	pile.Visible = t >= T_REVEL and fondu > 0
	local P = PALIERS[1]
	if pile.Visible then
		local baseP = courbe(PILE_BASE, t)
		local S = baseP
		-- seul le gros titre frappe : 2,05 → 0,94 en 0,13 s (Cubic Out) puis → 1 en 0,10 s, rotation −7° → 0°
		local ur = t - T_REVEL
		-- tour 6 (critique DA) : toute la pile entre à ×2,4, tenue une image, puis Cubic Out 0,2 s ; aucune inclinaison
		lRarete.echelle.Scale = 1
		lRarete.holder.Rotation = 0
		local entree = ur < 0.042 and 2.4 or lerp(2.4, 1, outCubic(clamp01((ur - 0.042) / 0.2)))
		local puls = 0
		for _, tp in PULSES do
			puls = math.max(puls, impulsion(t, tp, 0.3) * 0.14)
			if t >= tp + 0.3 and t < tp + 0.87 then
				S = S * (1 - 0.06 * clamp01((t - tp - 0.3) / 0.5))
			end
		end
		pileEchelle.Scale = S * (1 + puls) * entree

		local kgA = poidsA(t)
		local pal = palierDe(kgA)
		P = PALIERS[pal]
		lPoids.ecrire(ItemWeight.Format(kgA))
		lPoids.couleurs(P[2], P[3], P[4])
		local pp = 0
		if passages[pal] and P[5] > 0 then
			pp = impulsion(t, passages[pal], 0.3) * P[5]
		end
		local ePoids = P[6] * (1 + pp)
		-- COLOSSAL! à 155 % et poids à 140 %, puis 95 % à 0,16 s et 100 % à 0,27 s
		local function impact(uc, depart)
			if uc < 0.16 then
				return lerp(depart, 0.95, outCubic(uc / 0.16))
			end
			return lerp(0.95, 1, outQuad(clamp01((uc - 0.16) / 0.11)))
		end
		local avecClasse = t >= T_CLASSE
		local sc = 1
		if avecClasse then -- tour 6 : COLOSSAL ×1,7 → ×1 en Back Out 0,33 s (creux ≈ 0,92) ; le poids ne bouge plus
			local uc = clamp01((t - T_CLASSE) / 0.33)
			sc = lerp(1.7, 1, outBack(uc))
		end
		lPoids.echelle.Scale = ePoids

		-- disposition (px à l'échelle 1, origine = bas de la ligne du poids)
		-- tour 3 : poids +8 px, COLOSSAL +20, LEGENDARY +24, Dragon Egg +29 (lignes resserrées)
		local cPoids = -8
		lPoids.holder.Position = UDim2.fromOffset(0, cPoids)
		if avecClasse then
			lClasse.holder.Visible = true
			lClasse.holder.Position = UDim2.fromOffset(0, cPoids - 59)
			lClasse.echelle.Scale = sc
			local monte = math.max(0, sc - 1) * 60 -- les lignes du dessus s'écartent pendant que COLOSSAL est gros
			lRarete.holder.Position = UDim2.fromOffset(0, cPoids - 147 - monte)
			lNom.holder.Position = UDim2.fromOffset(0, cPoids - 219 - monte)
		else
			lClasse.holder.Visible = false
			lRarete.holder.Position = UDim2.fromOffset(0, cPoids - 70)
			lNom.holder.Position = UDim2.fromOffset(0, cPoids - 134)
		end
		-- la pile suit le haut de l'objet ; tremblement horizontal à 8 Hz à partir de 11,87 s
		local tremble = 0
		if t >= 11.87 then
			tremble = lerp(6, 14, clamp01((t - 11.87) / 4)) * math.sin(2 * math.pi * 8 * t)
		end
		pile.Position = UDim2.fromOffset(hautX + tremble, hautY - 12)
		local fonduOmbre = 1 - clamp01((t - T_FONDU + 0.04) / 0.13)
		for _, L in { lNom, lRarete, lClasse, lPoids } do
			L.alpha(1 - fondu)
			L.ombre.TextTransparency = 1 - fonduOmbre
			L.strokes[1].Transparency = 1 - fonduOmbre
		end
	end

	-- éclairs aux frappes (0,15 s), devant les chiffres et autour de la pile
	local nE = 0
	for n, fr in FRAPPES do
		local age = t - fr[1]
		if age >= 0 and age < 0.33 then
			for j = 1, fr[2] do
				nE += 1
				local e = eclairs[nE]
				if e then
					local cote = (j % 2 == 0) and 1 or -1
					-- le premier sur la ligne de poids, le troisième sur la cote, les autres autour de la pile
					local x, y
					if j == 1 and t >= T_REVEL then
						x, y = hautX + cote * lerp(50, 90, hasard(n * 7 + j)), hautY - 30
					elseif j % 3 == 0 then
						x, y = VP_W / 2 + cote * lerp(80, 146, hasard(n * 7 + j)), 0.761 * VP_H - 10
					else
						x, y = hautX + cote * lerp(80, 146, hasard(n * 7 + j)), hautY - lerp(40, 150, hasard(n * 11 + j))
					end
					local h = VP_W * lerp(0.07, 0.09, hasard(n * 13 + j))
					local coul = t < T_REVEL and hex("B68CFF") or ((j % 2 == 0) and hex("FFD84A") or P[3])
					poserEclair(e, x, y, h, coul, cote * lerp(10, 30, hasard(n * 17 + j)), age < 0.25 and 1 or 1 - (age - 0.25) / 0.08, math.min(7, math.floor(age * 24)))
				end
			end
		end
	end
	for i = nE + 1, #eclairs do
		eclairs[i].g.Visible = false
	end

	-- étoiles sur la typographie : 1 à 3, 0,15 s toutes les 0,4 à 0,8 s
	for i, et in etoiles do
		local periode = (t >= T_CLASSE) and (0.25 + 0.07 * i) or (0.4 + 0.2 * i)
		local cycle = math.floor((t - T_REVEL) / periode)
		local age = (t - T_REVEL) - cycle * periode
		local on = t >= T_REVEL + 0.3 and fondu > 0 and age < 0.15
		et.Visible = on
		if on then
			local taille = 34 * math.sin(math.pi * age / 0.15)
			et.Size = UDim2.fromOffset(taille, taille)
			et.Position = UDim2.fromOffset(hautX + lerp(-170, 170, hasard(cycle * 3 + i)), hautY - lerp(40, 200, hasard(cycle * 5 + i)))
			et.Rotation = 15
		end
	end

	-- barres (8,2 % et 8,5 %), roulis aux secousses, sortie Quad Out de 0,47 s
	local sortie = 1 - outQuad(clamp01((t - T_BARRES) / 0.57))
	local plus = math.abs(decalPx) * 0.6
	for _, bs in { { T_EPIQUE, 1.1, 0.4 }, { T_REVEL, 1.9, 0.6 }, { 9.80, 1.0, 0.33 }, { 11.567, 1.0, 0.33 }, { 13.267, 1.1, 0.33 }, { 15.033, 1.1, 0.33 }, { T_CLASSE, 1.6, 0.6 } } do
		plus = math.max(plus, impulsion(t, bs[1], bs[3]) * bs[2] * 0.01 * VP_H) -- tour 6 : +1 à +1,9 point
	end
	barreHaut.Size = UDim2.new(1.2, 0, 0, (0.082 * VP_H + plus) * sortie)
	barreHaut.Position = UDim2.new(0.5, 0, 0, -plus * 0.5 * sortie)
	barreBas.Size = UDim2.new(1.2, 0, 0, (0.085 * VP_H + plus) * sortie)
	barreBas.Position = UDim2.new(0.5, 0, 1, plus * 0.5 * sortie)
	barreHaut.Rotation = rot
	barreBas.Rotation = rot
	barreHaut.Visible = sortie > 0.001
	barreBas.Visible = sortie > 0.001

	return {
		pos = { posCam.X, posCam.Y, posCam.Z },
		cible = { cible.X, cible.Y, cible.Z },
	}
end

_G.OV4_FRAME = frameA
_G.OV4_FPS = FPS
_G.OV4_T0 = 4.10
_G.OV4_T1 = 18.60
frameA(9.6)
return `_PROTO_OUVERTURE_V4 posé : {item.DisplayName}, {RARETE.DisplayNameUpper}, {ItemWeight.Format(KG_FINAL)} ({CLASSE}), 1 IN {milliers(ODDS_RARETE)} → 1 IN {milliers(ODDS_FINALE)}`
