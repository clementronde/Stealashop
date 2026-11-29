--!nocheck
-- banque_portique_v3.luau — devanture de la Banque, v3 (29/11, retour de Clément sur la planche v2 :
-- « les poteaux sont blancs mais la banque est grise, c'est bizarre ; les poteaux et le toit des poteaux (préau)
-- doivent être plus avancés, quitte à être sur la route »).
--   1. Une seule famille de pierre crème : façade crème, colonnes et entablement ivoire, plinthes et abaques sable.
--   2. Le portique avance de 8 studs : colonnes sur la voie de bus (z −65,5 dans le repère du magasin),
--      préau couvert jusqu'au mur (architrave avant, retours sur les côtés portés par deux antes engagées),
--      plafond de préau, toit à deux pentes derrière le fronton, en tuiles vert cuivre.
--   3. Rien n'est ajouté au sol : les plinthes reposent sur la chaussée. Le lampadaire StreetLamp_N3 (x −32,5)
--      n'est pas touché : colonnes extérieures à ±28. Porte, vitre et plan du rideau restent libres.
-- S'applique à Map/Zone_6/STORE_Z6_Banque et à sa copie _PROTO_MAGASINS/PROTO_MAG_Banque. Idempotent : refait FacadeV2.
-- Sans Highlight, sans script. Après : _G.ZFightSafe, contrôle des chevauchements et du ContractChecker.
local function hex(h) return Color3.fromHex(h) end
local BRIQUE = "rbxasset://textures/StealAShopStuds/Brique_4x4.png"
local TUILE_L = "rbxasset://textures/StealAShopStuds/Tenon_L_4x4.png"
local NF = Enum.NormalId
-- palette : une seule famille de pierre crème (plus de blanc pur sur du gris ; colonnes efdcb4, f6ecd6 sortait blanc à l image)
local CREME, IVOIRE, SABLE, SABLE_D = hex("e8cf9c"), hex("efdcb4"), hex("d6bd8c"), hex("b89c6a")
local GOLD, GOLD_L, BRONZE, GLASS_D = hex("e8b422"), hex("f5d36b"), hex("5a3f24"), hex("2e3a48")
local CUIVRE, GREEN = hex("5e8f7a"), hex("2f4a42")

local function build(m)
	local P0 = m:GetPivot().Position
	local PARENT
	local function P(name, x0, y0, z0, x1, y1, z1, color, opt)
		opt = opt or {}
		local p = Instance.new("Part") p.Name = name p.Anchored = true
		p.Size = Vector3.new(math.max(0.05, math.abs(x1 - x0)), math.max(0.05, math.abs(y1 - y0)), math.max(0.05, math.abs(z1 - z0)))
		p.CFrame = CFrame.new(P0 + Vector3.new((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2))
		p.Color = color p.Material = opt.mat or Enum.Material.SmoothPlastic
		p.TopSurface = Enum.SurfaceType.Smooth p.BottomSurface = Enum.SurfaceType.Smooth
		if opt.deco then p.CanCollide = false p.CastShadow = false p.CanTouch = false end
		p.Parent = PARENT
		return p
	end
	local function PC(name, size, cf, color, opt)
		opt = opt or {}
		local p = Instance.new("Part") p.Name = name p.Anchored = true p.Size = size
		p.CFrame = CFrame.new(P0) * cf
		p.Color = color p.Material = opt.mat or Enum.Material.SmoothPlastic
		p.TopSurface = Enum.SurfaceType.Smooth p.BottomSurface = Enum.SurfaceType.Smooth
		if opt.shape then p.Shape = opt.shape end
		if opt.deco then p.CanCollide = false p.CastShadow = false p.CanTouch = false end
		p.Parent = PARENT
		return p
	end
	local function vcyl(name, x, y0, y1, z, dia, color, opt) return PC(name, Vector3.new(y1 - y0, dia, dia), CFrame.new(x, (y0 + y1) / 2, z) * CFrame.Angles(0, 0, math.rad(90)), color, opt) end
	local function WG(name, size, cf, color)
		local w = Instance.new("WedgePart") w.Name = name w.Anchored = true w.Size = size
		w.CFrame = CFrame.new(P0) * cf w.Color = color w.Material = Enum.Material.SmoothPlastic
		w.TopSurface = Enum.SurfaceType.Smooth w.BottomSurface = Enum.SurfaceType.Smooth
		w.CanCollide = false w.Parent = PARENT
		return w
	end
	local function tex(p, img, tile, faces)
		for _, f in faces do
			local o = p:FindFirstChild("Tex_" .. f.Name) if o then o:Destroy() end
			local t = Instance.new("Texture") t.Name = "Tex_" .. f.Name t.Texture = img t.Face = f t.StudsPerTileU = tile t.StudsPerTileV = tile t.Parent = p
		end
	end
	local function bordureToit(nm, segs, yTop, col)
		for _, s in segs do local b = P(nm, s[1], s[5], s[2], s[3], yTop, s[4], col) tex(b, TUILE_L, 2, { NF.Top, NF.Front, NF.Back, NF.Left, NF.Right }) end
	end

	-- façade : la même pierre crème partout, piliers d'angle et socle en sable
	local F = m.Facade
	for _, nm in { "UpperFacade", "FrontWall_L", "FrontWall_Mid", "FrontWall_R" } do local p = F:FindFirstChild(nm) if p then p.Color = CREME end end
	for _, nm in { "Pilaster_L", "Pilaster_R" } do local p = F:FindFirstChild(nm) if p then p.Color = SABLE end end
	for _, nm in { "Plinth_1", "Plinth_2", "Plinth_3" } do local p = F:FindFirstChild(nm) if p then p.Color = SABLE_D end end
	if F:FindFirstChild("Cornice") then F.Cornice.Color = SABLE end
	if F:FindFirstChild("Lintel") then F.Lintel.Color = BRONZE end
	for _, nm in { "Frame_L", "Frame_R", "Frame_T", "Frame_B" } do local p = F:FindFirstChild(nm) if p then p.Color = BRONZE end end

	local old = m:FindFirstChild("FacadeV2") if old then old:Destroy() end
	local FV = Instance.new("Model") FV.Name = "FacadeV2"
	PARENT = FV
	-- cadres épais de la vitrine et de la porte, devant le plan du rideau
	P("Vitrine_Cadre", -10.6, 1.0, -55.5, -9.2, 14.4, -54.75, BRONZE) -- posé sur l'appui (pas de faces confondues)
	P("Vitrine_Cadre", 9.2, 1.0, -55.5, 10.6, 14.4, -54.75, BRONZE)
	P("Vitrine_Cadre", -9.2, 13.3, -55.5, 9.2, 14.4, -54.75, BRONZE)
	P("Vitrine_Appui", -11, 0.45, -55.9, 11, 1.0, -54.75, SABLE_D)
	P("Porte_Cadre", 15.4, 0.45, -55.5, 16.5, 14.5, -54.2, BRONZE)
	P("Porte_Cadre", 22.5, 0.45, -55.5, 23.6, 14.5, -54.2, BRONZE)
	P("Porte_Cadre", 16.5, 13.5, -55.5, 22.5, 14.5, -54.2, BRONZE)
	-- fausse fenêtre à grille de bronze, en pendant de la porte
	P("FausseFenetre_Cadre", -23.6, 0.45, -55.5, -22.5, 14.5, -54.0, BRONZE)
	P("FausseFenetre_Cadre", -16.5, 0.45, -55.5, -15.4, 14.5, -54.0, BRONZE)
	P("FausseFenetre_Cadre", -22.5, 13.5, -55.5, -16.5, 14.5, -54.0, BRONZE)
	P("FausseFenetre_Cadre", -22.5, 0.45, -55.5, -16.5, 1.6, -54.0, BRONZE)
	P("FausseFenetre_Vitre", -22.5, 1.6, -54.08, -16.5, 13.5, -54.0, GLASS_D, { mat = Enum.Material.Glass })
	for x = -21.3, -17.6, 1.2 do P("FausseFenetre_Barreau", x - 0.1, 1.6, -54.45, x + 0.1, 13.5, -54.2, BRONZE) end
	for _, y in { 5.5, 9.5 } do P("FausseFenetre_Traverse", -22.5, y - 0.1, -54.5, -16.5, y + 0.1, -54.25, BRONZE) end

	-- portique avancé : 4 colonnes sur la voie de bus, plinthes posées sur la chaussée (rien n'est ajouté au sol)
	local ZC, XE = -65.5, 30.3
	for i, x in { -28, -13, 13, 28 } do
		local n = "Colonne_" .. i
		P(n .. "_Plinthe", x - 1.8, 0, ZC - 1.8, x + 1.8, 1.25, ZC + 1.8, SABLE)
		vcyl(n .. "_Tore", x, 1.25, 1.75, ZC, 3.2, IVOIRE)
		vcyl(n .. "_Fut", x, 1.75, 19.9, ZC, 2.6, IVOIRE)
		for k = 0, 7 do
			local a = k * math.pi / 4
			PC(n .. "_Cannelure", Vector3.new(0.14, 17.4, 0.14), CFrame.new(x + 1.27 * math.cos(a), 10.8, ZC + 1.27 * math.sin(a)), SABLE, { deco = true })
		end
		vcyl(n .. "_Astragale", x, 19.9, 20.3, ZC, 2.9, GOLD)
		vcyl(n .. "_Echine", x, 20.3, 20.9, ZC, 3.3, IVOIRE)
		P(n .. "_Abaque", x - 1.9, 20.9, ZC - 1.9, x + 1.9, 21.5, ZC + 1.9, SABLE)
	end
	-- antes engagées dans le mur : elles portent l'arrière des retours d'entablement
	for _, s in { -1, 1 } do P("Ante", s * (XE - 1.6), 0.45, -56.1, s * XE, 21.5, -54.9, SABLE) end
	-- entablement : poutre avant sur les colonnes, retours sur les côtés jusqu'au mur, plafond du préau
	P("Architrave", -XE, 21.5, -67.6, XE, 22.5, -63.4, IVOIRE)
	P("Architrave_Filet", -XE, 22.3, -67.7, XE, 22.5, -67.6, GOLD)
	P("Frise", -XE, 22.5, -67.3, XE, 26.1, -63.4, IVOIRE) -- pierre lisse : la brique reste pour les murs
	for _, s in { -1, 1 } do
		P("Architrave_Retour", s * (XE - 1.6), 21.5, -63.4, s * XE, 22.5, -54.9, IVOIRE)
		P("Frise_Retour", s * (XE - 1.6), 22.5, -63.4, s * XE, 26.1, -54.9, IVOIRE)
	end
	P("Plafond_Preau", -(XE - 1.6), 22.5, -63.4, XE - 1.6, 23.0, -54.9, SABLE)
	for z = -61.6, -56.6, 2.5 do P("Plafond_Preau_Caisson", -(XE - 1.6), 22.3, z - 0.15, XE - 1.6, 22.5, z + 0.15, SABLE_D, { deco = true }) end
	P("Denticules_Bande", -XE, 26.1, -67.5, XE, 26.5, -54.9, SABLE)
	for k = 1, 29 do local x = -29.6 + k * 1.973 P("Denticule", x - 0.35, 26.1, -67.9, x + 0.35, 26.5, -67.5, IVOIRE) end
	local corn = P("Corniche_Portique", -XE - 0.6, 26.5, -68.4, XE + 0.6, 27.5, -54.9, IVOIRE)
	tex(corn, TUILE_L, 2, { NF.Top })
	P("Corniche_Portique_Liseré", -XE - 0.6, 27.3, -68.5, XE + 0.6, 27.5, -68.4, GOLD)
	-- l'enseigne BANK du contrat dans la frise avant (même pièce, même texte)
	local sp = m.SignPart
	sp.Size = Vector3.new(22, 3.0, 0.6)
	sp.CFrame = (sp.CFrame - sp.CFrame.Position) + (P0 + Vector3.new(0, 24.3, -67.6))
	-- fronton et toit à deux pentes du préau, du fronton jusqu'au mur
	local pw, ph, y0 = XE, 6.6, 27.5
	local L, R = CFrame.Angles(0, math.rad(90), 0), CFrame.Angles(0, math.rad(-90), 0)
	WG("Tympan_G", Vector3.new(2.6, ph, pw), CFrame.new(-pw / 2, y0 + ph / 2, -65.7) * L, CREME)
	WG("Tympan_D", Vector3.new(2.6, ph, pw), CFrame.new(pw / 2, y0 + ph / 2, -65.7) * R, CREME)
	WG("Comble_G", Vector3.new(10.3, ph - 0.05, pw), CFrame.new(-pw / 2, y0 + (ph - 0.05) / 2, -59.25) * L, SABLE)
	WG("Comble_D", Vector3.new(10.3, ph - 0.05, pw), CFrame.new(pw / 2, y0 + (ph - 0.05) / 2, -59.25) * R, SABLE)
	local slope = math.atan2(ph, pw)
	local len = math.sqrt(pw * pw + ph * ph) + 0.8
	for _, s in { -1, 1 } do
		local cx, cy = s * (pw / 2 + 0.1), y0 + ph / 2 + 0.38
		local rc = PC("Corniche_Rampante", Vector3.new(len, 0.8, 1.4), CFrame.new(cx, cy, -67.7) * CFrame.Angles(0, 0, -s * slope), IVOIRE)
		tex(rc, TUILE_L, 2, { NF.Top })
		local toit = PC("Toit_Preau", Vector3.new(len - 0.6, 0.35, 12.3), CFrame.new(s * (pw / 2), y0 + ph / 2 + 0.2, -60.85) * CFrame.Angles(0, 0, -s * slope), CUIVRE)
		tex(toit, TUILE_L, 2, { NF.Top })
	end
	local AX = CFrame.Angles(0, math.rad(90), 0)
	PC("Piece_Bord", Vector3.new(0.3, 3.8, 3.8), CFrame.new(0, 30.4, -67.15) * AX, GOLD, { shape = Enum.PartType.Cylinder })
	PC("Piece_Face", Vector3.new(0.2, 3.2, 3.2), CFrame.new(0, 30.4, -67.35) * AX, GOLD_L, { shape = Enum.PartType.Cylinder })
	P("Acrotere", -0.6, y0 + ph + 0.35, -68.6, 0.6, y0 + ph + 1.6, -67.4, GOLD)
	P("Acrotere", -XE - 0.6, 27.5, -68.4, -XE + 0.6, 28.7, -66.8, GOLD)
	P("Acrotere", XE - 0.6, 27.5, -68.4, XE + 0.6, 28.7, -66.8, GOLD)
	-- attique derrière la haute façade, et bordure de toit vert sombre puis or (rentrée avant les immeubles voisins)
	local att = P("Attique", -38.95, 25.2, -52.5, 38.95, 33.6, -40, SABLE)
	tex(att, BRIQUE, 8, { NF.Left, NF.Right, NF.Back })
	local att2 = P("Attique_Toit", -39.05, 33.6, -52.5, 39.05, 34.0, -40, hex("a3a8b0"))
	tex(att2, TUILE_L, 2, { NF.Top })
	bordureToit("Toit_Bordure_Vert", { { -39.55, -56.1, 39.55, -54.7, 34.3 }, { -39.55, -54.7, -38.4, -40, 34.0 }, { 38.4, -54.7, 39.55, -40, 34.0 }, { -38.4, -41.4, 38.4, -40, 34.0 } }, 36.0, GREEN)
	bordureToit("Toit_Bordure_Or", { { -38.4, -54.7, 38.4, -53.7, 34.3 }, { -38.4, -53.7, -37.4, -41.4, 34.0 }, { 37.4, -53.7, 38.4, -41.4, 34.0 }, { -37.4, -42.4, 37.4, -41.4, 34.0 } }, 35.0, GOLD)
	FV.Parent = m
	local n = 0 for _, d in FV:GetDescendants() do if d:IsA("BasePart") then n += 1 end end
	return n
end

local out = {}
for _, m in { workspace.Map.Zone_6:FindFirstChild("STORE_Z6_Banque"), workspace:FindFirstChild("_PROTO_MAGASINS") and workspace._PROTO_MAGASINS:FindFirstChild("PROTO_MAG_Banque") } do
	if m then
		local n = build(m)
		if _G.ZFightSafe then for _ = 1, 4 do _G.ZFightSafe(m, true) end end
		table.insert(out, m:GetFullName() .. " : FacadeV2 " .. n .. " pièces ; z-fight " .. tostring(_G.ZFight and _G.ZFight(m, false)))
	end
end
return table.concat(out, "\n")
