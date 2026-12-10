--!nocheck
-- MAP-026 : creuse la salle des deux navires de la zone 2 a la salle de reference (112,5 x 157,5 x 23,4), sans toucher a la facade vue de la rue.
-- Mesure du DEV (10/12) : salle 111,86 x 155,885 x 23,4 (profondeur comptee depuis le centre de la vitre + 1,125, comme mesure_salles_toutes).
-- Cause : la cavite de la coque (export_navire_v6b : 112,5 x 157,5, devant a 1,125 du CENTRE DU VERRE D'ORIGINE, soit du pivot du modele) est plus grande que la salle de Parts :
--   * les murs G et D (0,3 d'epaisseur) sont poses 0,3 a l'interieur de la cavite : largeur 111,86 ;
--   * le mur du fond est 0,3 trop pres du fond de la cavite ;
--   * la pièce Window (map013_02) a ete posee 1,295 plus loin que le verre d'origine (z 119,895 au lieu de 118,6 au Nord) : de ce plan-la, la cavite ne peut pas faire 157,5.
-- Ce script ne bouge QUE : Murs/Mur_G, Mur_D, Mur_G_Plinthe, Mur_D_Plinthe, Mur_Fond, Mur_Fond_Plinthe ; Plafond/Plafond ; Sol/Plancher_* (bout du fond) ; Bounds (taille seulement).
-- Il ne touche ni la coque, ni la vitre, ni la herse (Shutter), ni Door, SignPart, Porte_Pirate, Enseigne_Pirate, Salle_Z2/Murs/Mur_Devant_* et Vitrine_Fond_Haut.
-- Contenu de la salle (etageres, gondoles, ilots, produits, plots, lanternes) : NON deplace (ecart de 0,3 au plus derriere les rayons du fond et des flancs, invisible).
-- ShelfSlot_01..10, GuardSpawn, ReqSignPoint : jamais deplaces (les Attachments gardent leur position monde).
-- Pas de Floor ajoute : le contrat (Contract/Models.luau) ne le demande pas et les navires n'en ont jamais eu.
--
-- A lancer en Edit dans le DEV, SANS Play, par l'executant Studio, avec le jeton. DRY_RUN = true : mesure et plan seulement, rien n'est ecrit.
-- RESTAURER = true : remet taille et position des pieces de la sauvegarde MapBackups/<DATE>_map026_navires.
-- Apres l'ecriture : relancer mesure_salles_toutes.luau (les navires doivent passer en OK avec le plan « mur de devant », voir la tache), puis save_place.
local DRY_RUN = true
local RESTAURER = false
local DATE = "2026-12-10"
local DEV_PLACE_ID = 131580149465482
local NAVIRES = { "STORE_Z2_NavireNord", "STORE_Z2_NavireSud" }

-- Reference de Clement (10/12)
local LARG, PROF, HAUT, TOL = 112.5, 157.5, 23.4, 0.5
local SOL_RUE = 0.45                        -- dessus du sol de reference
-- Cavite de la coque (export_navire_v6b.py) : 112,5 x 157,5, devant a 1,125 derriere le pivot du modele (centre du verre d'origine)
local CAV_LARG, CAV_PROF, CAV_DEVANT = 112.5, 157.5, 1.125
local MARGE = 0.02                          -- face interieure des nouveaux murs a 0,02 en retrait de la cavite (pas de z-fighting avec la coque)
local DEMI = CAV_LARG / 2 - MARGE           -- 56,23 : demi-largeur libre cible (largeur 112,46)
local ATTENDU_PIVOT_D = { -1.40, -1.20 }    -- profondeur du pivot vue du centre de la Window : -1,295 (sinon la geometrie a change : ARRET)

local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
local function f(x) return x and ("%.3f"):format(x) or "-" end

if game.PlaceId ~= DEV_PLACE_ID then
	note(("[MAP-026 navires] ARRET : ce n'est pas le DEV (PlaceId %d au lieu de %d), rien n'a ete touche."):format(game.PlaceId, DEV_PLACE_ID))
	return fin()
end
local CS = game:GetService("ChangeHistoryService")
local SS = game:GetService("ServerStorage")
local NOM_SAUV = DATE .. "_map026_navires"
note(("[MAP-026 navires] %s"):format(RESTAURER and "RESTAURER" or (DRY_RUN and "DRY_RUN (rien n'est ecrit)" or "ECRITURE")))

-- ------------------------------------------------------------------ restauration
local function resoudre(chemin)
	local cur = game
	for seg in string.gmatch(chemin, "[^%.]+") do
		cur = cur and cur:FindFirstChild(seg)
	end
	return cur
end
if RESTAURER then
	local mb = SS:FindFirstChild("MapBackups")
	local sauv = mb and mb:FindFirstChild(NOM_SAUV)
	if not sauv then
		note("ARRET : sauvegarde MapBackups/" .. NOM_SAUV .. " absente. Rien n'a ete touche.")
		return fin()
	end
	local rec = CS:TryBeginRecording("MAP026_restaurer")
	local n, perdus = 0, 0
	for _, p in sauv:GetDescendants() do
		if p:IsA("BasePart") and p:GetAttribute("OrigPath") then
			local vivant = resoudre(p:GetAttribute("OrigPath"))
			if vivant and vivant:IsA("BasePart") then
				vivant.Size = p:GetAttribute("OrigSize")
				vivant.CFrame = p:GetAttribute("OrigCFrame")
				n += 1
			else
				perdus += 1
			end
		end
	end
	if rec then CS:FinishRecording(rec, Enum.FinishRecordingOperation.Commit) end
	note(("   %d pieces remises a leur taille et position d'origine ; %d introuvables (restees en sauvegarde)."):format(n, perdus))
	return fin()
end

-- ------------------------------------------------------------------ outils geometrie (repere local de la Window : x lateral, y monde, d profondeur vers le fond)
local function chemin(nav, ...)
	local cur = nav
	for _, nm in { ... } do
		cur = cur and cur:FindFirstChild(nm)
	end
	return cur
end
local function aligne(p, LF)
	return math.abs(p.CFrame.RightVector:Dot(LF.RightVector)) > 0.999 and math.abs(p.CFrame.UpVector.Y) > 0.999
end
local function centre(p, LF)
	local v = LF:PointToObjectSpace(p.Position)
	return v.X, p.Position.Y, v.Z
end
local function monde(LF, lx, y, d)
	return LF:PointToWorldSpace(Vector3.new(lx, y - LF.Position.Y, d))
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

-- ------------------------------------------------------------------ releve d'un navire
local function releve(nav)
	local r = { nav = nav, problemes = {} }
	local function pb(s) r.problemes[#r.problemes + 1] = s end
	local win = nav:FindFirstChild("Window")
	if not (win and win:IsA("BasePart")) then pb("Window absente"); return r end
	r.LF = win.CFrame
	r.win = win
	local salle = nav:FindFirstChild("Salle_Z2")
	if not salle then pb("Salle_Z2 absent"); return r end
	r.salle = salle
	local noms = { G = "Mur_G", D = "Mur_D", GP = "Mur_G_Plinthe", DP = "Mur_D_Plinthe", F = "Mur_Fond", FP = "Mur_Fond_Plinthe" }
	r.mur = {}
	for cle, nm in noms do
		local p = chemin(nav, "Salle_Z2", "Murs", nm)
		if p and p:IsA("BasePart") then r.mur[cle] = p else pb("Murs/" .. nm .. " absent") end
	end
	r.devant = {}
	for _, nm in { "Mur_Devant_G", "Mur_Devant_D", "Mur_Devant_Appui" } do
		local p = chemin(nav, "Salle_Z2", "Murs", nm)
		if p and p:IsA("BasePart") then r.devant[#r.devant + 1] = p else pb("Murs/" .. nm .. " absent") end
	end
	r.plafond = chemin(nav, "Salle_Z2", "Plafond", "Plafond")
	if not (r.plafond and r.plafond:IsA("BasePart")) then pb("Plafond/Plafond absent") end
	r.sol = {}
	local dossierSol = chemin(nav, "Salle_Z2", "Sol")
	if dossierSol then
		for _, p in dossierSol:GetChildren() do
			if p:IsA("BasePart") and p.Size.Z >= 100 then r.sol[#r.sol + 1] = p end
		end
	end
	if #r.sol == 0 then pb("aucune planche de Sol (longueur >= 100)") end
	r.bounds = nav:FindFirstChild("Bounds")
	if not (r.bounds and r.bounds:IsA("BasePart")) then pb("Bounds absent") end
	-- alignement des pieces a bouger avec la Window (rotation 0 ou 180)
	local aBouger = { r.plafond, r.bounds }
	for _, p in r.mur do aBouger[#aBouger + 1] = p end
	for _, p in r.sol do aBouger[#aBouger + 1] = p end
	for _, p in aBouger do
		if p and p:IsA("BasePart") and not aligne(p, r.LF) then pb(p.Name .. " n'est pas aligne avec la Window") end
	end
	-- pivot : profondeur de la cavite
	local pv = nav:GetPivot().Position
	r.dPivot = r.LF:PointToObjectSpace(pv).Z
	r.dCavDevant = r.dPivot + CAV_DEVANT
	r.dCavFond = r.dCavDevant + CAV_PROF
	r.dFondInterieurCible = r.dCavFond - MARGE
	if r.dPivot < ATTENDU_PIVOT_D[1] or r.dPivot > ATTENDU_PIVOT_D[2] then
		pb(("pivot du modele a d = %s de la Window (attendu entre %s et %s) : la geometrie a change"):format(f(r.dPivot), ATTENDU_PIVOT_D[1], ATTENDU_PIVOT_D[2]))
	end
	return r
end

-- mesure geometrique de la salle a partir des pieces
local function geometrie(r)
	if #r.problemes > 0 then return nil end
	local LF = r.LF
	local g = {}
	local lxG, _, dG = centre(r.mur.G, LF)
	local lxD = centre(r.mur.D, LF)
	g.interG = math.abs(lxG) - r.mur.G.Size.X / 2
	g.interD = math.abs(lxD) - r.mur.D.Size.X / 2
	g.largeur = g.interG + g.interD
	g.centreLat = (lxG + lxD) / 2
	local _, _, dF = centre(r.mur.F, LF)
	g.fond = dF - r.mur.F.Size.Z / 2
	g.devant = -1e9
	for _, p in r.devant do
		local _, _, dd = centre(p, LF)
		g.devant = math.max(g.devant, dd + p.Size.Z / 2)
	end
	g.profMur = g.fond - g.devant
	g.profVitre = g.fond - 1.125
	g.dessousPlafond = r.plafond.Position.Y - r.plafond.Size.Y / 2
	g.haut = g.dessousPlafond - SOL_RUE
	return g
end

-- mesure par rayons depuis l'interieur (comme mesure_salles_toutes, mais le plan avant est la face interieure du mur de devant)
local EXCLUS = { "Window", "WindowFractured", "Shutter", "Door", "Bounds", "SignPart", "GuardPatrol" }
local function rayons(r, g)
	local LF = r.LF
	local exclus = {}
	for _, nm in EXCLUS do
		for _, d in r.nav:GetDescendants() do
			if d.Name == nm then exclus[#exclus + 1] = d end
		end
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = exclus
	params.RespectCanCollide = false
	local R, D = LF.RightVector, LF.LookVector * -1
	local nR, sans = 0, 0
	local function tire(o, dir)
		nR += 1
		local hit = workspace:Raycast(o, dir, params)
		if not hit then sans += 1 end
		return hit
	end
	local larg, prof, plaf = {}, {}, {}
	local d0 = g.devant
	for _, fp in { 0.15, 0.3, 0.45, 0.6, 0.75, 0.9 } do
		local d = d0 + PROF * fp
		for _, h in { 5, 12, 18 } do
			local o = monde(LF, g.centreLat, SOL_RUE + h, d)
			local a, b = tire(o, -R * 80), tire(o, R * 80)
			if a and b then larg[#larg + 1] = (a.Position - b.Position).Magnitude end
		end
		for _, dx in { -40, -20, 0, 20, 40 } do
			local u = tire(monde(LF, g.centreLat + dx, SOL_RUE + 3, d), Vector3.new(0, 60, 0))
			if u then plaf[#plaf + 1] = u.Position.Y end
		end
	end
	for _, dx in { -40, -20, 0, 20, 40 } do
		for _, h in { 5, 12, 18 } do
			local o = monde(LF, g.centreLat + dx, SOL_RUE + h, d0 + 3)
			local hit = tire(o, D * 250)
			if hit then prof[#prof + 1] = LF:PointToObjectSpace(hit.Position).Z - d0 end
		end
	end
	local function maxi(t) if #t == 0 then return nil end local v = t[1] for _, x in t do v = math.max(v, x) end return v end
	local pl = maxi(plaf)
	return { largeur = maxi(larg), prof = maxi(prof), haut = pl and (pl - SOL_RUE) or nil, n = nR, sans = sans }
end

-- rayons de la rue vers la vitre : 21 x 15 de face + 21 x 15 obliques (depuis la rue, 30 de cote), tout ce qui arrete un rayon hors Window/WindowFractured/Shutter
local function rayonsRue(r)
	local LF = r.LF
	local exclus = {}
	for _, nm in { "Window", "WindowFractured", "Shutter" } do
		for _, d in r.nav:GetDescendants() do
			if d.Name == nm then exclus[#exclus + 1] = d end
		end
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = exclus
	params.RespectCanCollide = false
	local total, arretes, quoi = 0, 0, {}
	for i = 0, 20 do
		local lx = -37.5 + i * 3.75
		for j = 0, 14 do
			local y = 2 + j * (31.5 / 14)
			local cible = monde(LF, lx, y, -0.5)
			for _, depart in { monde(LF, lx, y, -12.5), monde(LF, lx + (lx >= 0 and 30 or -30), 1, -30) } do
				total += 1
				local hit = workspace:Raycast(depart, cible - depart, params)
				if hit then
					arretes += 1
					if #quoi < 4 then quoi[#quoi + 1] = hit.Instance:GetFullName() end
				end
			end
		end
	end
	return total, arretes, quoi
end

-- chevauchements : les 3 grands murs contre les autres pieces de la salle (pieces vraiment en recouvrement, > 0,05 sur les 3 axes)
local function chevauchements(r)
	local murs = { r.mur.G, r.mur.D, r.mur.F }
	local ignores = { Murs = true, Sol = true, Plafond = true, Collision_Coque = true }
	local n, ex = 0, {}
	for _, p in r.salle:GetDescendants() do
		if p:IsA("BasePart") and not ignores[p.Parent.Name] then
			local ax0, ax1, ay0, ay1, az0, az1 = aabb(p)
			for _, m in murs do
				local bx0, bx1, by0, by1, bz0, bz1 = aabb(m)
				if math.min(ax1, bx1) - math.max(ax0, bx0) > 0.05 and math.min(ay1, by1) - math.max(ay0, by0) > 0.05 and math.min(az1, bz1) - math.max(az0, bz0) > 0.05 then
					n += 1
					if #ex < 3 then ex[#ex + 1] = p.Name .. " / " .. m.Name end
					break
				end
			end
		end
	end
	return n, ex
end

local function contrat(nav)
	local manque = {}
	for _, nm in { "Window", "WindowFractured", "Shutter", "Door", "Bounds", "SignPart", "GuardSpawn" } do
		if not nav:FindFirstChild(nm, true) then manque[#manque + 1] = nm end
	end
	local slots = 0
	for i = 1, 10 do
		if nav:FindFirstChild(("ShelfSlot_%02d"):format(i), true) then slots += 1 end
	end
	if slots < 10 then manque[#manque + 1] = ("ShelfSlot (%d sur 10)"):format(slots) end
	local wf = nav:FindFirstChild("WindowFractured")
	local eclats = 0
	if wf then
		for _, c in wf:GetChildren() do
			if c.Name:match("^Shard_%d+$") then eclats += 1 end
		end
	end
	return manque, eclats
end

local function interdits(nav)
	local n = 0
	for _, d in nav:GetDescendants() do
		if d:IsA("LuaSourceContainer") or d:IsA("Highlight") then n += 1 end
	end
	return n
end

-- empreinte de tout ce qui n'est PAS dans Salle_Z2 (facade, coque, vitre, herse, porte, enseigne) : positions et tailles
local function empreinte(nav)
	local e = {}
	for _, d in nav:GetDescendants() do
		if d:IsA("BasePart") and not d:IsDescendantOf(nav.Salle_Z2) and d.Name ~= "Bounds" then
			e[d] = { d.CFrame, d.Size }
		end
	end
	return e
end
local function comparerEmpreinte(avant)
	local diff, total = 0, 0
	for d, v in avant do
		total += 1
		if not d.Parent or (d.CFrame.Position - v[1].Position).Magnitude > 1e-4 or (d.Size - v[2]).Magnitude > 1e-4 then diff += 1 end
	end
	return diff, total
end

-- ------------------------------------------------------------------ 1. releve et mesure AVANT
local map = workspace:FindFirstChild("Map")
local Z2 = map and map:FindFirstChild("Zone_2")
local racine = Z2 and chemin(Z2, "Navires", "ENV_Z2_Navire_Maillages")
if not racine then
	note("ARRET : Workspace/Map/Zone_2/Navires/ENV_Z2_Navire_Maillages absent. Rien n'a ete touche.")
	return fin()
end
local etats, bloquant = {}, false
for _, nom in NAVIRES do
	local nav = racine:FindFirstChild(nom)
	if not nav then
		note("ARRET : " .. nom .. " absent. Rien n'a ete touche.")
		return fin()
	end
	local r = releve(nav)
	note(("---- %s ----"):format(nom))
	if #r.problemes > 0 then
		for _, s in r.problemes do note("   ! " .. s) end
		bloquant = true
	else
		r.g = geometrie(r)
		local g = r.g
		note(("1. AVANT : largeur %s (faces G %s, D %s ; centre lateral %s) ; fond a d %s ; mur de devant a d %s ; profondeur mur de devant -> fond %s (plan vitre + 1,125 : %s) ; dessous du plafond y %s : hauteur %s."):format(
			f(g.largeur), f(g.interG), f(g.interD), f(g.centreLat), f(g.fond), f(g.devant), f(g.profMur), f(g.profVitre), f(g.dessousPlafond), f(g.haut)))
		note(("   Cavite de la coque (export Blender, depuis le pivot du modele a d %s) : de d %s a d %s, soit %s x %s ; largeur 112,5 centree sur la Window."):format(
			f(r.dPivot), f(r.dCavDevant), f(r.dCavFond), CAV_LARG, CAV_PROF))
		r.rayAvant = rayons(r, g)
		local ra = r.rayAvant
		note(("   Rayons AVANT (%d tires, %d sans arret) : largeur %s ; profondeur depuis le mur de devant %s ; hauteur %s."):format(ra.n, ra.sans, f(ra.largeur), f(ra.prof), f(ra.haut)))
		r.rueAvant = { rayonsRue(r) }
		note(("   Rayons rue -> vitre AVANT : %d tires, %d arretes %s."):format(r.rueAvant[1], r.rueAvant[2], #r.rueAvant[3] > 0 and ("(" .. table.concat(r.rueAvant[3], " ; ") .. ")") or ""))
		r.chevAvant = chevauchements(r)
		note(("   Pieces de la salle qui recouvrent un des 3 grands murs AVANT : %d."):format(r.chevAvant))
		local manque, eclats = contrat(nav)
		r.eclatsAvant = eclats
		note(("   Contrat AVANT : %s ; %d eclats de vitre ; %d script/Highlight."):format(#manque == 0 and "complet" or ("MANQUE " .. table.concat(manque, ", ")), eclats, interdits(nav)))
		if #manque > 0 then bloquant = true end
		r.empAvant = empreinte(nav)
	end
	etats[#etats + 1] = r
end
if bloquant then
	note("ARRET : point a regarder ci-dessus. Rien n'a ete touche.")
	return fin()
end

-- ------------------------------------------------------------------ 2. plan
local plans = {}   -- { part, taille, cframe, ancienne, nouvelle }
local dejaFait = true
for _, r in etats do
	local LF, g = r.LF, r.g
	local dInt = r.dFondInterieurCible
	local epFond = r.mur.F.Size.Z
	local dFondExt = dInt + epFond            -- face arriere du nouveau mur du fond
	-- garde-fous : la salle doit etre dans l'etat attendu (ou deja a la cible)
	local okEtat = g.interG > 55.5 and g.interG < DEMI + 0.05 and g.interD > 55.5 and g.interD < DEMI + 0.05 and g.fond > 156.5 and g.fond < dInt + 0.05
	if not okEtat then
		note(("ARRET : %s n'est pas dans l'etat attendu (faces %s / %s, fond %s) : rien n'a ete touche."):format(r.nav.Name, f(g.interG), f(g.interD), f(g.fond)))
		return fin()
	end
	if math.abs(g.centreLat) > 0.1 then
		note(("ARRET : %s : murs G et D non centres sur la Window (%s). Rien n'a ete touche."):format(r.nav.Name, f(g.centreLat)))
		return fin()
	end
	local function ajoute(p, lx, y, d, sx, sz, what)
		local nouveauSize = Vector3.new(sx, p.Size.Y, sz)
		local nouveauCF = CFrame.new(monde(LF, lx, y, d)) * p.CFrame.Rotation
		if (p.Size - nouveauSize).Magnitude > 0.005 or (p.Position - nouveauCF.Position).Magnitude > 0.005 then
			dejaFait = false
			plans[#plans + 1] = { part = p, size = nouveauSize, cf = nouveauCF, nav = r.nav.Name, what = what }
		end
	end
	-- murs lateraux et plinthes : face interieure a DEMI, du mur de devant (bout avant inchange) jusqu'a la face arriere du fond
	for _, cle in { "G", "D", "GP", "DP" } do
		local p = r.mur[cle]
		local lx, y, d = centre(p, LF)
		local avant = d - p.Size.Z / 2
		local sz = dFondExt - avant
		local signe = lx >= 0 and 1 or -1
		ajoute(p, signe * (DEMI + p.Size.X / 2), y, avant + sz / 2, p.Size.X, sz, ("%s : face interieure %s -> %s, fond d %s -> %s"):format(p.Name, f(math.abs(lx) - p.Size.X / 2), f(DEMI), f(d + p.Size.Z / 2), f(dFondExt)))
	end
	-- fond et plinthe du fond : entre les faces interieures des flancs, face avant a dInt
	for _, cle in { "F", "FP" } do
		local p = r.mur[cle]
		local lx, y, d = centre(p, LF)
		ajoute(p, lx, y, dInt + p.Size.Z / 2, 2 * DEMI, p.Size.Z, ("%s : largeur %s -> %s, face avant d %s -> %s"):format(p.Name, f(p.Size.X), f(2 * DEMI), f(d - p.Size.Z / 2), f(dInt)))
	end
	-- plafond : largeur entre flancs, jusqu'a la face arriere du fond
	do
		local p = r.plafond
		local lx, y, d = centre(p, LF)
		local avant = d - p.Size.Z / 2
		ajoute(p, lx, y, avant + (dFondExt - avant) / 2, 2 * DEMI, dFondExt - avant, ("Plafond : largeur %s -> %s, fond d %s -> %s"):format(f(p.Size.X), f(2 * DEMI), f(d + p.Size.Z / 2), f(dFondExt)))
	end
	-- planches du sol : bout du fond jusqu'a la face interieure du fond
	local nSol, solMin, solMax = 0, 1e9, -1e9
	for _, p in r.sol do
		local lx, y, d = centre(p, LF)
		solMin = math.min(solMin, lx - p.Size.X / 2)
		solMax = math.max(solMax, lx + p.Size.X / 2)
		local avant, arriere = d - p.Size.Z / 2, d + p.Size.Z / 2
		if arriere < dInt - 0.005 then
			nSol += 1
			ajoute(p, lx, y, avant + (dInt - avant) / 2, p.Size.X, dInt - avant, "planche")
		end
	end
	r.solCouvre = { solMin, solMax }
	r.nSol = nSol
	-- Bounds : 112,5 x 23,4 x 157,5 autour du meme centre (les Attachments gardent leur place monde)
	do
		local p = r.bounds
		local lx, y, d = centre(p, LF)
		local cCav = (r.dCavDevant + r.dCavFond) / 2
		if math.abs(d - cCav) > 0.1 then
			note(("   ATTENTION : centre de Bounds a d %s, centre de la cavite a d %s : Bounds agrandi autour de SON centre (pas recentre)."):format(f(d), f(cCav)))
		end
		ajoute(p, lx, y, d, CAV_LARG, CAV_PROF, ("Bounds : %s x %s x %s -> %s x %s x %s"):format(f(p.Size.X), f(p.Size.Y), f(p.Size.Z), CAV_LARG, f(p.Size.Y), CAV_PROF))
		-- ajoute() reutilise p.Size.Y : la hauteur de Bounds reste celle d'aujourd'hui (23,4 attendu)
	end
	note(("2. PLAN %s : face interieure des flancs a +-%s, face interieure du fond a d %s (cavite a d %s), %d planches de sol prolongees ; le sol couvre le lateral de %s a %s (flancs a +-%s)."):format(
		r.nav.Name, f(DEMI), f(dInt), f(r.dCavFond), nSol, f(solMin), f(solMax), f(DEMI)))
	if solMin > -DEMI + 0.05 or solMax < DEMI - 0.05 then
		note("   ATTENTION : le sol ne couvre pas toute la largeur entre les flancs : a regarder (non corrige ici).")
	end
end
local nPlanches = 0
for _, p in plans do
	if p.what == "planche" then nPlanches += 1 else note(("   - %s : %s"):format(p.nav, p.what)) end
end
note(("   - %d planches de sol prolongees au total."):format(nPlanches))
note(("   %d pieces seraient modifiees (taille et position) ; aucune creee, aucune detruite."):format(#plans))
if dejaFait then
	note("[MAP-026 navires] rien a faire : la salle est deja a la cible.")
	return fin()
end

-- prevision (calculee sur les chiffres du plan)
for _, r in etats do
	local prevu = ("%s : largeur %s, profondeur mur de devant -> fond %s (plan vitre + 1,125 : %s), hauteur %s"):format(r.nav.Name, f(2 * DEMI), f(r.dFondInterieurCible - r.g.devant), f(r.dFondInterieurCible - 1.125), f(r.g.haut))
	note("   PREVU " .. prevu)
end
if DRY_RUN then
	note("[MAP-026 navires] DRY_RUN termine : rien n'a ete ecrit. Lire les lignes AVANT et PLAN ; si tout est en ordre, relancer avec DRY_RUN = false.")
	return fin()
end

-- ------------------------------------------------------------------ 3. sauvegarde puis ecriture
local mb = SS:FindFirstChild("MapBackups")
if not mb then mb = Instance.new("Folder"); mb.Name = "MapBackups"; mb.Parent = SS end
if mb:FindFirstChild(NOM_SAUV) then
	note("ARRET : MapBackups/" .. NOM_SAUV .. " existe deja (deja lance ?). Rien n'a ete touche. Pour rejouer, RESTAURER d'abord puis renommer ou detruire la sauvegarde.")
	return fin()
end
local rec = CS:TryBeginRecording("MAP026_navires")
local sauv = Instance.new("Folder"); sauv.Name = NOM_SAUV; sauv.Parent = mb
local dossiers = {}
for _, p in plans do
	local dos = dossiers[p.nav]
	if not dos then dos = Instance.new("Folder"); dos.Name = p.nav; dos.Parent = sauv; dossiers[p.nav] = dos end
	local copie = p.part:Clone()
	copie:ClearAllChildren()
	copie:SetAttribute("OrigPath", p.part:GetFullName())
	copie:SetAttribute("OrigParent", p.part.Parent:GetFullName())
	copie:SetAttribute("OrigCFrame", p.part.CFrame)
	copie:SetAttribute("OrigSize", p.part.Size)
	copie.Parent = dos
end
for _, p in plans do
	p.part.Size = p.size
	p.part.CFrame = p.cf
end
if rec then CS:FinishRecording(rec, Enum.FinishRecordingOperation.Commit) end
note(("3. ECRITURE : %d pieces modifiees ; sauvegarde MapBackups/%s (OrigPath, OrigParent, OrigCFrame, OrigSize ; RESTAURER = true les remet)."):format(#plans, NOM_SAUV))

-- ------------------------------------------------------------------ 4. controles APRES
local ok, ecart = 0, 0
for _, r in etats do
	local nav = r.nav
	note(("---- APRES %s ----"):format(nav.Name))
	local g = geometrie(r)
	local ra = rayons(r, g)
	local eg = {}
	if math.abs(g.largeur - LARG) > TOL then eg[#eg + 1] = ("largeur %s"):format(f(g.largeur)) end
	if math.abs(g.profMur - PROF) > TOL then eg[#eg + 1] = ("profondeur %s"):format(f(g.profMur)) end
	if math.abs(g.haut - HAUT) > TOL then eg[#eg + 1] = ("hauteur %s"):format(f(g.haut)) end
	note(("   Pieces : %s x %s (plan vitre + 1,125 : %s) x %s ; rayons (%d tires, %d sans arret) : largeur %s, profondeur %s, hauteur %s."):format(
		f(g.largeur), f(g.profMur), f(g.profVitre), f(g.haut), ra.n, ra.sans, f(ra.largeur), f(ra.prof), f(ra.haut)))
	if ra.largeur and math.abs(ra.largeur - LARG) > TOL then eg[#eg + 1] = ("rayons largeur %s"):format(f(ra.largeur)) end
	if ra.prof and math.abs(ra.prof - PROF) > TOL then eg[#eg + 1] = ("rayons profondeur %s"):format(f(ra.prof)) end
	-- cavite de la coque : les rayons ne doivent pas voir la coque PLUS PRES que la face interieure (sinon le mur serait dans la coque)
	do
		local LF = r.LF
		local coque = {}
		for _, c in nav:GetChildren() do
			if c:IsA("MeshPart") then coque[#coque + 1] = c end
		end
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Include
		params.FilterDescendantsInstances = coque
		params.RespectCanCollide = false
		local o = monde(LF, 0, 10, 80)
		local hG, hD = workspace:Raycast(o, -LF.RightVector * 80, params), workspace:Raycast(o, LF.RightVector * 80, params)
		local hF = workspace:Raycast(monde(LF, 0, 10, 80), LF.LookVector * -200, params)
		local function dist(h) return h and (h.Position - o).Magnitude or nil end
		note(("   Coque vue par rayons depuis le milieu de la salle : flanc G a %s, flanc D a %s (cavite attendue a 56,25), fond a d %s (cavite attendue a %s) [information : la coque est en CollisionFidelity Default, un rayon peut la manquer]."):format(
			f(dist(hG)), f(dist(hD)), hF and f(LF:PointToObjectSpace(hF.Position).Z) or "-", f(r.dCavFond)))
		for _, h in { dist(hG), dist(hD) } do
			if h and h < DEMI - 0.01 then eg[#eg + 1] = ("coque vue a %s, plus pres que le mur (%s)"):format(f(h), f(DEMI)) end
		end
		if hF and LF:PointToObjectSpace(hF.Position).Z < r.dFondInterieurCible - 0.01 then eg[#eg + 1] = "coque vue avant le nouveau fond" end
	end
	local total, arretes, quoi = rayonsRue(r)
	note(("   Rayons rue -> vitre : %d tires, %d arretes (AVANT : %d) %s."):format(total, arretes, r.rueAvant[2], #quoi > 0 and ("(" .. table.concat(quoi, " ; ") .. ")") or ""))
	if arretes ~= r.rueAvant[2] then eg[#eg + 1] = ("rayons de la rue : %d arretes au lieu de %d"):format(arretes, r.rueAvant[2]) end
	local diff, nEmp = comparerEmpreinte(r.empAvant)
	note(("   Facade vue de la rue (%d pieces hors Salle_Z2 et Bounds) : %d differentes de l'empreinte d'avant."):format(nEmp, diff))
	if diff > 0 then eg[#eg + 1] = ("%d pieces de la facade ont bouge"):format(diff) end
	local nChev, exChev = chevauchements(r)
	note(("   Pieces qui recouvrent un des 3 grands murs : %d (AVANT : %d) %s."):format(nChev, r.chevAvant, #exChev > 0 and ("ex. " .. table.concat(exChev, " ; ")) or ""))
	if nChev > r.chevAvant then eg[#eg + 1] = ("%d recouvrements de plus avec les murs"):format(nChev - r.chevAvant) end
	local manque, eclats = contrat(nav)
	note(("   Contrat : %s ; %d eclats (AVANT %d) ; %d script/Highlight."):format(#manque == 0 and "complet" or ("MANQUE " .. table.concat(manque, ", ")), eclats, r.eclatsAvant, interdits(nav)))
	if #manque > 0 or eclats ~= r.eclatsAvant or interdits(nav) > 0 then eg[#eg + 1] = "contrat ou interdits" end
	local b = r.bounds
	note(("   Bounds : %s x %s x %s."):format(f(b.Size.X), f(b.Size.Y), f(b.Size.Z)))
	if #eg == 0 then
		ok += 1
		note(("   => [OK] %s : %s x %s x %s sous plafond."):format(nav.Name, f(g.largeur), f(g.profMur), f(g.haut)))
	else
		ecart += 1
		note(("   => [ECART] %s : %s."):format(nav.Name, table.concat(eg, " ; ")))
	end
end
note(("[MAP-026 navires] %d OK, %d ECART. Relancer mesure_salles_toutes.luau (lecture seule), le ContractChecker, puis save_place. Colis a 8 studs du sol au plus, allees de 5 studs, GuardSpawn et ShelfSlot : rien n'a bouge."):format(ok, ecart))
return fin()
