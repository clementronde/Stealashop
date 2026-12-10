--!nocheck
-- LECTURE SEULE (MAP-024, 10/12) : mesure l'interieur libre de la salle de TOUS les magasins PNJ de la map (tag NPCStore dans Workspace/Map : 12 attendus)
-- et, tant que la zone 4 n'est pas portee, des deux pilotes de _PROTO_ZONE4_PREHISTOIRE (GAB_Magasin_Nord = MAMMOTH MART, GAB_Magasin_Sud = REX & CO.).
-- Ne cree, ne deplace, ne modifie rien (aucun Instance.new, aucune ecriture de propriete, pas de ChangeHistory). A lancer en Edit, sans Play, par l'executant Studio.
-- Etend mesure_salles_z4.luau (MAP-016) : meme reference de Clement (10/12) : interieur 112,5 x 157,5 (+-0,5), plafond a 23,4 au-dessus du sol (sous-face a y 23,85),
-- vitre 77 x 34 (+-0,5). Une ligne par magasin : [OK] ou [ECART] avec les ecarts chiffres.
--
-- Deux methodes, comme mesure_salles_z4 :
--   (A) RAYONS depuis l'interieur (6 profondeurs x 3 hauteurs pour les flancs, 5 decalages x 3 hauteurs pour le fond, 6 profondeurs x 5 decalages pour le plafond). Les
--       etageres et les comptoirs arretent certains rayons : on garde le MAXIMUM (largeur : le plus large couple de flancs ; profondeur : le fond le plus loin ; plafond :
--       la sous-face la plus haute), car un meuble est toujours devant le mur, jamais derriere. Un rayon ne voit que les pieces CanQuery = true : les maillages du Rex
--       et du Mammouth sont en CanQuery = false, la mesure passe alors par leurs pieces Collision_Coque (B). Ignores : Window, WindowFractured, Shutter, Door, Bounds,
--       SignPart, ShelfSlots, GuardPatrol (le contrat ne limite pas la salle).
--   (B) FACES INTERIEURES des pieces Collision_Coque (Mur_Flanc_G/D, Mur_Fond, Mur_Dalle_Plafond) quand le magasin les a (zone 4) : lues dans leurs CFrame et Size.
--       Quand (B) existe, c'est elle qui decide du verdict ; sinon (A).
-- Verdict : largeur, profondeur, hauteur sous plafond et vitre (largeur, hauteur) a +-0,5 de la reference. Les navires ont une vitre de 77 x 22,85 depuis MAP-013 : ECART attendu
-- tant que map013c_01 n'est pas passe. Le plan avant de la salle est a 1,125 du centre de la vitre (meme repere que mesure_salles_z4).
local LARG, PROF, HAUT = 112.5, 157.5, 23.4
local VITRE_L, VITRE_H = 77, 34
local TOL = 0.5
local DECALAGE_AVANT = 1.125
local SOL_DEFAUT = 0.45
local PILOTE = "_PROTO_ZONE4_PREHISTOIRE"
local PILOTES = { "GAB_Magasin_Nord", "GAB_Magasin_Sud" }
local IGNORES = { "Window", "WindowFractured", "Shutter", "Door", "Bounds", "SignPart", "ShelfSlots", "GuardPatrol" }
local ATTENDUS = 12

local CollectionService = game:GetService("CollectionService")
local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
local function f(n) return n and ("%.3f"):format(n) or "-" end
local function ecart(nom, v, ref)
	if v == nil then return nil end
	if math.abs(v - ref) <= TOL then return nil end
	return ("%s %s au lieu de %s (%+.2f)"):format(nom, f(v), ref, v - ref)
end
local function aabb(p)
	local c, s = p.CFrame, p.Size
	local r, u, l = c.RightVector, c.UpVector, c.LookVector
	local hx = (math.abs(r.X) * s.X + math.abs(u.X) * s.Y + math.abs(l.X) * s.Z) / 2
	local hy = (math.abs(r.Y) * s.X + math.abs(u.Y) * s.Y + math.abs(l.Y) * s.Z) / 2
	local hz = (math.abs(r.Z) * s.X + math.abs(u.Z) * s.Y + math.abs(l.Z) * s.Z) / 2
	local q = c.Position
	return q.X - hx, q.X + hx, q.Y - hy, q.Y + hy, q.Z - hz, q.Z + hz
end

-- 1. liste des magasins --------------------------------------------------------------------------------------------------------------------------------------------------
local map = workspace:FindFirstChild("Map")
local liste = {}
if map then
	for _, inst in CollectionService:GetTagged("NPCStore") do
		if inst:IsA("Model") and inst:IsDescendantOf(map) then
			local z = inst:GetAttribute("Zone")
			liste[#liste + 1] = { inst = inst, etiquette = inst.Name, zone = type(z) == "number" and z or 99, pilote = false }
		end
	end
end
local nMap = #liste
local zone4Porte = false
for _, e in liste do if e.zone == 4 then zone4Porte = true end end
local pilote = workspace:FindFirstChild(PILOTE)
if not zone4Porte and pilote then
	for _, nm in PILOTES do
		local m = pilote:FindFirstChild(nm)
		if m and m:IsA("Model") then liste[#liste + 1] = { inst = m, etiquette = nm .. " (pilote zone 4, pas encore porte)", zone = 4, pilote = true } end
	end
end
table.sort(liste, function(a, b)
	if a.zone ~= b.zone then return a.zone < b.zone end
	return a.inst.Name < b.inst.Name
end)
note(("[MESURE SALLES TOUTES] lecture seule. Reference : %s x %s x %s sous plafond, vitre %s x %s, tolerance +-%s. Magasins NPCStore dans Map : %d ; pilotes zone 4 ajoutes : %d ; total mesure : %d (12 attendus quand les zones 4 a 6 seront portees : 6 aujourd'hui + 2 pilotes = 8)."):format(
	LARG, PROF, HAUT, VITRE_L, VITRE_H, TOL, nMap, #liste - nMap, #liste))

-- 2. mesure d'un magasin ---------------------------------------------------------------------------------------------------------------------------------------------------
local nOk, nEcart, nImpossible = 0, 0, 0
local resume = {}

local function mesurer(e)
	local m = e.inst
	note(("---- %s (zone %s) ----"):format(e.etiquette, e.zone == 99 and "?" or tostring(e.zone)))
	local win = m:FindFirstChild("Window", true)
	local floor = m:FindFirstChild("Floor", true)
	local bounds = m:FindFirstChild("Bounds", true)
	if not (win and win:IsA("BasePart")) then
		note("   Window absent ou pas une piece : mesure impossible.")
		nImpossible += 1
		resume[#resume + 1] = ("[IMPOSSIBLE] %s : pas de Window"):format(e.etiquette)
		return
	end
	local wx0, wx1, wy0, wy1, wz0, wz1 = aabb(win)
	local vL, vH = wx1 - wx0, wy1 - wy0
	local s = win.Position.Z >= 0 and 1 or -1
	local xC = (floor and floor:IsA("BasePart")) and floor.Position.X or win.Position.X
	local solTop = SOL_DEFAUT
	local solSource = ("repli %s"):format(SOL_DEFAUT)
	if floor and floor:IsA("BasePart") then
		local _, _, _, fy1 = aabb(floor)
		solTop = fy1
		solSource = "dessus de Floor"
	end
	local zPlan = win.Position.Z + s * DECALAGE_AVANT
	-- MAP-026 : navires de la zone 2. Leur Window est posee 1,295 plus loin que le verre d'origine de la coque ; le plan avant de la salle est la face
	-- interieure des Mur_Devant_* (Salle_Z2/Murs), pas Window + 1,125. Sans ces murs (zones 1, 3, 4), rien ne change.
	local mdev = m:FindFirstChild("Mur_Devant_G", true)
	if mdev and mdev:IsA("BasePart") then
		zPlan = mdev.Position.Z + s * (mdev.Size.Z / 2)
		note(("   Plan avant : face interieure de Mur_Devant_G (z %s) au lieu de Window + 1,125."):format(f(zPlan)))
	end
	note(("   Window : centre (%s, %s, %s), %s x %s x %s ; sens du fond %s z ; centre de salle x %s (%s) ; dessus du sol y %s (%s) ; plan avant z %s."):format(
		f(win.Position.X), f(win.Position.Y), f(win.Position.Z), f(vL), f(vH), f(wz1 - wz0), s > 0 and "+" or "-", f(xC),
		(floor and "Floor") or "Window", f(solTop), solSource, f(zPlan)))
	note(("   Floor : %s ; Bounds : %s (pour memoire, non utilises dans le verdict)."):format(
		(floor and floor:IsA("BasePart")) and ("%s x %s x %s"):format(f(floor.Size.X), f(floor.Size.Y), f(floor.Size.Z)) or "absent",
		(bounds and bounds:IsA("BasePart")) and ("%s x %s x %s"):format(f(bounds.Size.X), f(bounds.Size.Y), f(bounds.Size.Z)) or "absent"))

	-- (A) rayons
	local exclus = {}
	for _, nom in IGNORES do
		for _, d in m:GetDescendants() do
			if d.Name == nom and (d:IsA("BasePart") or d:IsA("Model") or d:IsA("Folder")) then exclus[#exclus + 1] = d end
		end
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = exclus
	params.RespectCanCollide = false
	local nRayons, sansTouche = 0, 0
	local function tire(o, d)
		nRayons += 1
		local r = workspace:Raycast(o, d, params)
		if not r then sansTouche += 1 end
		return r
	end
	local larg, prof, plaf = {}, {}, {}
	for _, fp in { 0.15, 0.3, 0.45, 0.6, 0.75, 0.9 } do
		local zP = zPlan + s * (PROF * fp)
		for _, h in { 5, 12, 18 } do
			local o = Vector3.new(xC, solTop + h, zP)
			local g, d = tire(o, Vector3.new(-80, 0, 0)), tire(o, Vector3.new(80, 0, 0))
			if g and d then larg[#larg + 1] = d.Position.X - g.Position.X end
		end
		for _, dx in { -40, -20, 0, 20, 40 } do
			local u = tire(Vector3.new(xC + dx, solTop + 3, zP), Vector3.new(0, 60, 0))
			if u then plaf[#plaf + 1] = u.Position.Y end
		end
	end
	for _, dx in { -40, -20, 0, 20, 40 } do
		for _, h in { 5, 12, 18 } do
			local r = tire(Vector3.new(xC + dx, solTop + h, zPlan + s * 3), Vector3.new(0, 0, s * 200))
			if r then prof[#prof + 1] = (r.Position.Z - zPlan) * s end
		end
	end
	local function maxi(t) if #t == 0 then return nil end local v = t[1] for _, x in t do v = math.max(v, x) end return v end
	local aLarg, aProf, aPlaf = maxi(larg), maxi(prof), maxi(plaf)
	local aHaut = aPlaf and (aPlaf - solTop) or nil
	note(("   (A) RAYONS (%d tires, %d sans arret) : largeur %s ; profondeur depuis le plan avant %s ; plafond a y %s, soit %s au-dessus du sol."):format(nRayons, sansTouche, f(aLarg), f(aProf), f(aPlaf), f(aHaut)))

	-- (B) Collision_Coque
	local cc = m:FindFirstChild("Collision_Coque", true)
	local bLarg, bProf, bHaut
	if cc then
		local g, d, fo, dalle = cc:FindFirstChild("Mur_Flanc_G"), cc:FindFirstChild("Mur_Flanc_D"), cc:FindFirstChild("Mur_Fond"), cc:FindFirstChild("Mur_Dalle_Plafond")
		if g and d and g:IsA("BasePart") and d:IsA("BasePart") then bLarg = (d.Position.X - d.Size.X / 2) - (g.Position.X + g.Size.X / 2) end
		if fo and fo:IsA("BasePart") then bProf = ((fo.Position.Z - s * fo.Size.Z / 2) - zPlan) * s end
		if dalle and dalle:IsA("BasePart") then bHaut = (dalle.Position.Y - dalle.Size.Y / 2) - solTop end
		if bLarg or bProf or bHaut then
			note(("   (B) COLLISION_COQUE : largeur entre faces des flancs %s ; profondeur (plan avant -> face du fond) %s ; sous-face du plafond %s au-dessus du sol."):format(f(bLarg), f(bProf), f(bHaut)))
		else
			note("   (B) Collision_Coque presente mais sans Mur_Flanc_G/D, Mur_Fond, Mur_Dalle_Plafond (autres noms) : non utilisee.")
		end
	else
		note("   (B) pas de Collision_Coque : verdict par les rayons (A).")
	end
	local viaB = bLarg ~= nil and bProf ~= nil and bHaut ~= nil

	-- verdict
	local vLarg, vProf, vHaut = (viaB and bLarg or aLarg), (viaB and bProf or aProf), (viaB and bHaut or aHaut)
	local ecarts = {}
	local function ajoute(x) if x then ecarts[#ecarts + 1] = x end end
	ajoute(ecart("largeur", vLarg, LARG))
	ajoute(ecart("profondeur", vProf, PROF))
	ajoute(ecart("hauteur sous plafond", vHaut, HAUT))
	ajoute(ecart("vitre largeur", vL, VITRE_L))
	ajoute(ecart("vitre hauteur", vH, VITRE_H))
	if vLarg == nil or vProf == nil or vHaut == nil then ecarts[#ecarts + 1] = "mesure incomplete (un rayon n'a rien touche)" end
	if floor and floor:IsA("BasePart") and math.abs(floor.Position.X - win.Position.X) > TOL then
		ecarts[#ecarts + 1] = ("vitre decentree de %+.2f par rapport a Floor"):format(win.Position.X - floor.Position.X)
	end
	local ligne
	if #ecarts == 0 then
		nOk += 1
		ligne = ("[OK] %s : %s x %s x %s sous plafond, vitre %s x %s [%s]"):format(e.etiquette, f(vLarg), f(vProf), f(vHaut), f(vL), f(vH), viaB and "methode B" or "methode A")
	else
		nEcart += 1
		ligne = ("[ECART] %s : %s [%s]"):format(e.etiquette, table.concat(ecarts, " ; "), viaB and "methode B" or "methode A")
	end
	note("   => " .. ligne)
	resume[#resume + 1] = ligne
end

for _, e in liste do mesurer(e) end

note("==== RESUME (une ligne par magasin) ====")
for _, l in resume do note(l) end
note(("[MESURE SALLES TOUTES] %d magasins : %d OK, %d ECART, %d impossible(s)%s. Rien n'a ete ecrit."):format(#liste, nOk, nEcart, nImpossible, #liste == ATTENDUS and "" or (" ; %d sur %d attendus au total"):format(#liste, ATTENDUS)))
return fin()
