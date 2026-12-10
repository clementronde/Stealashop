
local XMAX = 1480                 -- la boite a verifier : x 998 a 1480, |z| <= 460
local ZMAX = 460
local FORCE = false               -- true : continuer meme si la boite est occupee (a eviter)

-- ---------------------------------------------------------------- 1. la boite de la zone 4 est-elle vide ? (lecture seule, apres le placement MAP-012)
local occ, nocc = {}, 0
-- 09/12 (Chef) : les limites et rondes de nuit (ZoneGate, NightPatrol) et les reperes invisibles sans collision (trajets de passants)
-- ne comptent pas comme occupants ; ils sont listes a part.
local CollS = game:GetService("CollectionService")   -- CS est deja ChangeHistoryService (head.lua)
local function tagUp(x, tag)
	while x and x ~= workspace do
		if CollS:HasTag(x, tag) then return true end
		x = x.Parent
	end
	return false
end
for _, d in workspace:GetDescendants() do
	if d:IsA("BasePart") and not d:IsA("Terrain") then
		local top = d
		while top.Parent and top.Parent ~= workspace do top = top.Parent end
		local marqueur = tagUp(d, "ZoneGate") or tagUp(d, "NightPatrol") or (d.Transparency >= 0.99 and not d.CanCollide)
		if marqueur then
			local b = bounds(d)
			if b[2] > X0 + 0.05 and b[1] < XMAX and b[5] < ZMAX and b[6] > -ZMAX then
				occ["(repere, ignore) " .. d:GetFullName()] = -1
			end
		elseif top.Name ~= PILOTE and top.Name ~= "Camera" then
			local b = bounds(d)
			if b[2] > X0 + 0.05 and b[1] < XMAX and b[5] < ZMAX and b[6] > -ZMAX and b[4] > -30 and b[3] < 500 then
				occ[top.Name] = (occ[top.Name] or 0) + 1
			end
		end
	end
end
for nom, n in occ do
	if n < 0 then
		note(("1. %s : dans la boite, laisse en place."):format(nom))
	else
		nocc += 1
		note(("1. OCCUPE : %s (%d pieces) touche la boite x %d a %d, |z| <= %d."):format(nom, n, X0, XMAX, ZMAX))
	end
end
-- la fin de la zone 3 doit etre a x 998 (pilote decale de -2400 par zones_placer_dans_la_map.luau)
local z3 = (workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Zone_3")) or workspace:FindFirstChild("_PROTO_ZONE3_NOEL")   -- porte dans Map/Zone_3 par MAP-013
local z3max = -math.huge
if z3 then
	for _, d in z3:GetDescendants() do
		if d:IsA("BasePart") and d.Name == "Neige_Sol_Rue" then z3max = math.max(z3max, bounds(d)[2]) end
	end
	note(("1. fin de la neige de la zone 3 (Neige_Sol_Rue) : x %.2f (attendu 998)%s."):format(z3max, math.abs(z3max - X0) < 0.1 and "" or " : ECART, le placement MAP-012 n'est pas fait ?"))
else
	note("1. Map/Zone_3 (ou _PROTO_ZONE3_NOEL) absent : jonction non verifiable.")
end
if nocc > 0 and not FORCE then
	note("[Z4 00] ARRET : ranger d'abord ces objets (placement MAP-012, Skyline retiree), ou FORCE = true. Rien n'a ete touche.")
	return fin()
end
note(nocc == 0 and "1. boite x 998 a 1480 vide (hors pilote de la zone 4)." or "1. FORCE : on continue malgre les occupants ci-dessus.")

-- ---------------------------------------------------------------- 2. le pilote
local ancien = workspace:FindFirstChild(PILOTE)
if ancien then
	if DRY_RUN then
		note("2. pilote existant : il serait sauvegarde (MapBackups) puis remplace.")
	else
		local nm, n = backup(ancien)
		note(("2. ancien pilote sauvegarde dans MapBackups/%s (%d descendants), puis retire."):format(nm, n))
	end
else
	note("2. pas de pilote existant : rien a sauvegarder.")
end

local pilote = Instance.new("Folder")
pilote.Name = PILOTE
pilote:SetAttribute("Note", "Zone 4 Prehistoire (MAP-011). Pilote jamais lu par le jeu. x 998 a 1448, coupure droite a 998 (fin de la neige).")
pilote:SetAttribute("Ambiance_Proposee", "Atmosphere Color F2B27A, Decay 9C4A2A, Density 0.24, Offset 0.15, Glare 0.15, Haze 1.6 ; ColorCorrection Tint FFE2BF, Saturation +0.12, Contrast +0.06 ; aucun Bloom. Le Lighting n'est pas touche : a proposer a Cantin.")

-- ---------------------------------------------------------------- 3. sol : cinq dalles cote a cote, meme dessus (y 0), aucune superposition
local sol = fold(pilote, "Sol")
local W = X1 - X0
local XM = (X0 + X1) / 2
-- chaussee de terre battue (z +-64), trottoirs d'herbe (64 a 150), fonds d'herbe sombre (150 a 332) ; epaisseur 4 (dessus a 0)
mk(sol, "Terre_Chaussee", XM, -2, 0, W, 4, 128, "B5693A", "D", { coll = true })
mk(sol, "Herbe_Trottoir_N", XM, -2, 107, W, 4, 86, "6EA43C", "G", { coll = true })
mk(sol, "Herbe_Trottoir_S", XM, -2, -107, W, 4, 86, "6EA43C", "G", { coll = true })
mk(sol, "Herbe_Fond_N", XM, -2, 241, W, 4, 182, "4A7E3E", "G", { coll = true })
mk(sol, "Herbe_Fond_S", XM, -2, -241, W, 4, 182, "4A7E3E", "G", { coll = true })
-- 09/12 (MAP-017) : plus de dalle sous le volcan (il tient maintenant dans x 1304 a 1448, z 133 a 277, sur les fonds d'herbe)
note("3. sol : 5 dalles (chaussee, 2 trottoirs, 2 fonds), la premiere commence a x 998 exactement : joint net avec la neige, rien a cheval.")

-- ---------------------------------------------------------------- 4. marques : la piste d'empreintes de dinosaure (8 grandes, a plat) est posee par zone4_04 (dossier Z4_Grappes/Rue_Empreintes), pas ici :
-- relancer 00 efface tout le pilote, 04 remplace seulement les grappes et la piste (MAP-017, 09/12).
note("4. marques : aucune ici ; les empreintes viennent du script 04.")

-- ---------------------------------------------------------------- 5. reperes (donnees seulement) : ZoneGate_Repere, TruckSpawn_Repere, 12 NightPatrol (6 par cote, pas de 86)
local tr = fold(pilote, "Trajets")
mk(tr, "ZoneGate_Repere", X0 + 10, 15, 0, 20, 30, 128, "9B6BD6", "S", { tr = 1, query = false })
mk(tr, "TruckSpawn_Repere", XC, 0.3, 0, 12.6, 0.2, 34, "F59E0B", "S", { tr = 1, ry = -60, query = false })
for i = 1, 6 do
	local x = 1010 + (i - 1) * 86
	mk(tr, ("NightPatrol_A_Sud_%02d"):format(i), x, 1.5, -44, 3, 3, 3, "9B6BD6", "S", { tr = 1, query = false })
	mk(tr, ("NightPatrol_B_Nord_%02d"):format(i), x, 1.5, 44, 3, 3, 3, "9B6BD6", "S", { tr = 1, query = false })
end
note("5. reperes (tous invisibles, Transparency 1) : ZoneGate_Repere (x 998 a 1018), TruckSpawn_Repere (x 1223), 12 NightPatrol (x 1010 a 1440, z +-44). Les passants et les figurants sont poses par le script 05.")

-- ---------------------------------------------------------------- 6. controles internes (sans ecrire) : aucune superposition de dalles, noms uniques
local ground = {}
for _, d in sol:GetChildren() do ground[#ground + 1] = d end
local over = 0
for i = 1, #ground - 1 do
	for j = i + 1, #ground do
		local a, b = bounds(ground[i]), bounds(ground[j])
		local ox = math.min(a[2], b[2]) - math.max(a[1], b[1])
		local oy = math.min(a[4], b[4]) - math.max(a[3], b[3])
		local oz = math.min(a[6], b[6]) - math.max(a[5], b[5])
		if ox > 0.01 and oy > 0.01 and oz > 0.01 then over += 1; note(("6. SUPERPOSITION : %s et %s"):format(ground[i].Name, ground[j].Name)) end
	end
end
local seen, dup = {}, 0
for _, d in pilote:GetDescendants() do
	if d:IsA("BasePart") then
		if seen[d.Name] then dup += 1 end
		seen[d.Name] = true
	end
end
local parts, scripts, highlights, tags = stats(pilote)
note(("6. pilote : %d pieces, %d superposition(s) de dalles, %d nom(s) en double, %d script, %d Highlight, %d tag."):format(parts, over, dup, scripts, highlights, tags))

-- ---------------------------------------------------------------- 7. ecriture
if DRY_RUN then
	pilote:Destroy()
	note("[Z4 00] DRY_RUN termine : rien n'a ete ecrit. Mettre DRY_RUN = false pour poser le pilote.")
else
	CS:SetWaypoint("zone4_00 debut")
	if ancien then ancien:Destroy() end
	pilote.Parent = workspace
	CS:SetWaypoint("zone4_00 fin")
	note("[Z4 00] pilote pose. Sauvegarder le .rbxl, ajouter la ligne du journal de Studio.")
end
return fin()
