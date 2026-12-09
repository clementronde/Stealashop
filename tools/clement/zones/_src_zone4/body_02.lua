
-- Coque (murs, plafond), salle (etageres garnies derriere la vitre, lanternes) et toit des deux magasins ; defenses et crane de mammouth (maillages) sur MAMMOTH MART.
-- A lancer APRES zone4_01 (et apres l'import du FBX ENV_Z4_Os : sans lui, defenses et crane manquent, le reste est pose).
local pilote = workspace:FindFirstChild(PILOTE)
local realN = pilote and pilote:FindFirstChild("GAB_Magasin_Nord")
local realS = pilote and pilote:FindFirstChild("GAB_Magasin_Sud")
if not DRY_RUN and not (realN and realS) then
	note("[Z4 02] ARRET : GAB_Magasin_Nord / Sud absents : lancer zone4_01_vitrines.luau d'abord. Rien n'a ete touche.")
	return fin()
end
if DRY_RUN and not (realN and realS) then note("DRY_RUN : zone4_01 pas encore lance, les magasins sont simules dans un conteneur jetable.") end
local BONE, SHADE, FUR1, FUR2, WOOD, WOOD2, DARK = "EBDCB4", "C9B48A", "6B4A33", "5A3E2A", "8A5A2B", "5A3E2A", "4E3F36"

-- ---------------------------------------------------------------- coque et salle
local function coque(S, M, cfg)
	local F = fold(M, "Coque")
	local function p(name, u, y, d, su, sy, sd, col, mat, o) return S.p(F, name, u, y, d, su, sy, sd, col, mat, o) end
	-- flancs pleins de 23,75 (de u 56,25 a 80) : leur face interne est le mur de la salle (Bounds 112,5), leur face externe est le flanc du magasin
	p("Mur_Flanc_G", -68.125, 25.2, 79.5, 23.75, 50.4, 156, "8C7B6B", "L", { coll = true, shadow = true })
	p("Mur_Flanc_D", 68.125, 25.2, 79.5, 23.75, 50.4, 156, "8C7B6B", "L", { coll = true, shadow = true })
	p("Mur_Fond", 0, 25.2, 158.5, 160, 50.4, 2, FUR1, "L", { coll = true })
	p("Plafond", 0, 51.4, 80.5, 160, 2, 158, "B3A08C", "L", { coll = true })
	-- flancs « mur nu » : un revetement mince, de la couleur de la facade
	p("Revet_Flanc_G", -80.25, 25.2, 79.75, 0.5, 50.4, 159.5, cfg.coat, cfg.cmat)
	p("Revet_Flanc_D", 80.25, 25.2, 79.75, 0.5, 50.4, 159.5, cfg.coat, cfg.cmat)
	p("Revet_Fond", 0, 25.2, 159.75, 161, 50.4, 0.5, cfg.coat, cfg.cmat)
end

local function salle(S, M, cfg)
	local F = fold(M, "Salle")
	local function p(name, u, y, d, su, sy, sd, col, mat, o) return S.p(F, name, u, y, d, su, sy, sd, col, mat, o) end
	-- etagere : fond (d 14 a 15,2), trois planches, deux montants ; les 10 ShelfSlot sont a d 9, y 6 et 20, u -30 a 30
	p("Etagere_Fond", 0, 18.45, 14.6, 80, 36, 1.2, WOOD2, "W")
	local tops = { 4.5, 18.5, 31.6 }
	for i, y in { 3.9, 17.9, 31.0 } do
		p(("Etagere_Planche_%d"):format(i), 0, y, 10, 76, 1.2, 8, WOOD, "W", { coll = true })
	end
	p("Etagere_Montant_G", -37.8, 18.45, 10, 0.8, 36, 8, WOOD2, "W")
	p("Etagere_Montant_D", 37.8, 18.45, 10, 0.8, 36, 8, WOOD2, "W")
	-- produits du theme entre les emplacements (les colis sont poses par le code sur les ShelfSlot) : jamais sur un emplacement
	local n = 0
	for L = 1, 3 do
		local ty = tops[L]
		local us = (L < 3) and { -22.5, -7.5, 7.5, 22.5 } or { -30, -15, 0, 15, 30 }
		for i, u in us do
			n += 1
			local kind = (i + L + (cfg.shift or 0)) % 3
			local id = ("%02d"):format(n)
			local isEgg = cfg.eggs and kind == 0
			local isPot = (cfg.eggs and kind == 1) or ((not cfg.eggs) and kind == 0)
			local isSkull = (not cfg.eggs) and kind == 1
			if isEgg then
				p("Oeuf_" .. id, u, ty + 2.8, 10, 4.2, 5.6, 4.2, "EBDCB4", "S", { ry = 20 })
				p("Oeuf_" .. id .. "_Tache_A", u - 0.7, ty + 3.4, 7.75, 1.4, 1.4, 0.3, "8C6B45", "S")
				p("Oeuf_" .. id .. "_Tache_B", u + 0.9, ty + 2.2, 7.75, 1.2, 1.2, 0.3, "2BB5A6", "S")
			elseif isPot then
				p("Pot_" .. id, u, ty + 2.8, 10, 4.6, 5.6, 4.6, "B5693A", "L", { ry = 22 })
				p("Pot_" .. id .. "_Bouchon", u, ty + 6.0, 10, 2.6, 0.8, 2.6, DARK, "S")
			elseif isSkull then
				p("Crane_Petit_" .. id, u, ty + 2.2, 10, 5.6, 4.4, 5.2, BONE, "S", { ry = 10 })
				p("Crane_Petit_" .. id .. "_Orbite_G", u - 1.4, ty + 2.6, 7.2, 1.2, 1.2, 0.4, DARK, "S")
				p("Crane_Petit_" .. id .. "_Orbite_D", u + 1.4, ty + 2.6, 7.2, 1.2, 1.2, 0.4, DARK, "S")
			else
				p("Fourrure_" .. id, u, ty + 1.8, 10, 6, 3.6, 5, FUR1, "F", { ry = -12 })
				p("Fourrure_" .. id .. "_Os", u + 1, ty + 4.4, 10, 1.6, 5, 1.6, BONE, "S", { rz = 25 })
			end
		end
	end
	-- deux lanternes pendues (neon + PointLight orange) : les seules lumieres des deux magasins
	for _, s in { -1, 1 } do
		local nm = s == -1 and "G" or "D"
		p("Lanterne_Corde_" .. nm, s * 33, 40.4, 3.0, 0.4, 20, 0.4, DARK, "S")
		local lant = p("Lanterne_" .. nm, s * 33, 28.4, 3.0, 2.8, 3.6, 2.8, "FF8A3D", "N", { ry = 45 })
		local l = Instance.new("PointLight")
		l.Name = "Lumiere_" .. nm
		l.Color = hex("FFA860")
		l.Brightness = 1.2
		l.Range = 34
		l.Shadows = false
		l.Parent = lant
	end
end

-- ---------------------------------------------------------------- toit de MAMMOTH MART : pente de fourrure raide a l'avant (faite a d 30, y 86), pente douce a l'arriere
local function toitMammoth(S, M)
	local F = fold(M, "Toit")
	local function p(name, u, y, d, su, sy, sd, col, mat, o) return S.p(F, name, u, y, d, su, sy, sd, col, mat, o) end
	-- remplissage des flancs (y 50,4 a 52,4) et pignons : u +-81, epaisseur 2 (hors du plafond u +-80)
	for _, s in { -1, 1 } do
		local nm = s == -1 and "G" or "D"
		p("Pignon_Plein_" .. nm, s * 81, 51.4, 77, 2, 2, 166, FUR1, "F")
		S.gable(F, "Pignon_Av_" .. nm, s * 81, 52.4, -6, 30, 33.6, 2, FUR1, "F")
		S.gable(F, "Pignon_Ar_" .. nm, s * 81, 52.4, 160, 30, 33.6, 2, FUR1, "F")
	end
	p("Pignon_Facade", 0, 54.2, 0.75, 160, 7.6, 1.5, FUR1, "F")          -- ferme le vide entre le haut de la facade et la pente
	for i, u in { -63, -21, 21, 63 } do
		S.beam(F, ("Toit_Av_%d"):format(i), u, 42, -6, 52.4, 30, 86, 2.4, (i % 2 == 1) and FUR1 or FUR2, "F", 1.5)
		S.beam(F, ("Toit_Ar_%d"):format(i), u, 42, 30, 86, 160, 52.4, 2.4, (i % 2 == 1) and FUR2 or FUR1, "F", 1.5)
	end
	p("Toit_Faite", 0, 87.7, 30, 168, 3.0, 4.5, FUR2, "F")
	-- franges de fourrure au bord du toit : 20 pointes (carres tournes), au-dessus de l'enseigne
	for k = 0, 19 do
		p(("Frange_%02d"):format(k + 1), -79.8 + k * 8.4, 51.4, -6.2, 4.5, 4.5, 1.4, (k % 2 == 0) and FUR2 or FUR1, "F", { rz = 45 })
	end
end

-- ---------------------------------------------------------------- toit de REX & CO. : crane qui monte de la face (y 66) a la crete (d 34, y 80) puis redescend (d 160, y 70)
local function toitRex(S, M)
	local F = fold(M, "Toit")
	local function p(name, u, y, d, su, sy, sd, col, mat, o) return S.p(F, name, u, y, d, su, sy, sd, col, mat, o) end
	for _, s in { -1, 1 } do
		local nm = s == -1 and "G" or "D"
		p("Flanc_Plein_" .. nm, s * 81, 51.4, 77, 2, 2, 166, BONE, "S")
		p("Flanc_Av_" .. nm, s * 81, 59.2, 17, 2, 13.6, 34, BONE, "S")                 -- y 52,4 a 66
		S.gable(F, "Flanc_Av_Pente_" .. nm, s * 81, 66, 0, 34, 14, 2, BONE, "S")
		p("Flanc_Ar_" .. nm, s * 81, 61.2, 97, 2, 17.6, 126, BONE, "S")               -- y 52,4 a 70
		S.gable(F, "Flanc_Ar_Pente_" .. nm, s * 81, 70, 160, 34, 10, 2, BONE, "S")
	end
	for i, u in { -61.5, -20.5, 20.5, 61.5 } do
		S.beam(F, ("Crane_Toit_Av_%d"):format(i), u, 41, 0, 66, 34, 80, 2.4, (i % 2 == 1) and BONE or "F4EBD0", "S", 1.5)
		S.beam(F, ("Crane_Toit_Ar_%d"):format(i), u, 41, 34, 80, 160, 70, 2.4, (i % 2 == 1) and "F4EBD0" or BONE, "S", 1.5)
	end
	p("Pignon_Fond", 0, 61.2, 160, 160, 17.6, 1, BONE, "S")
end

local cfgN = { coat = "C9915A", cmat = "F", shift = 0, eggs = false }
local cfgS = { coat = "EBDCB4", cmat = "S", shift = 1, eggs = true }

local function build(MN, MS)
	local N, Sd = newShop(1), newShop(-1)
	coque(N, MN, cfgN); salle(N, MN, cfgN); toitMammoth(N, MN)
	coque(Sd, MS, cfgS); salle(Sd, MS, cfgS); toitRex(Sd, MS)
end

local target = DRY_RUN and Instance.new("Folder") or pilote
local MN = DRY_RUN and Instance.new("Model") or realN
local MS = DRY_RUN and Instance.new("Model") or realS
if not DRY_RUN then
	CS:SetWaypoint("zone4_02 debut")
	local nm, n = backup(pilote)
	note(("sauvegarde : MapBackups/%s (%d descendants)."):format(nm, n))
	for _, m in { MN, MS } do
		for _, f in { "Coque", "Salle", "Toit", "Decor_Mesh" } do
			local o = m:FindFirstChild(f)
			if o then o:Destroy() end
		end
	end
end
local before = nParts
build(MN, MS)
note(("1. coque, salle et toit : %d pieces (2 magasins)."):format(nParts - before))

-- ---------------------------------------------------------------- defenses (une de chaque sens) et crane de mammouth sur la fourrure de MAMMOTH MART
local tuskA, tuskB, skull = need("ENV_Z4_Defense_A"), need("ENV_Z4_Defense_B"), need("ENV_Z4_CraneMammouth")
local function curveDir(m)
	local a, b = centerOf(m, "Defense"), centerOf(m, "Base")
	if not (a and b) then return 0 end
	return (a.X - b.X) > 0 and 1 or -1
end
local N = newShop(1)
local meshBox = Instance.new("Folder"); meshBox.Name = "Decor_Mesh"
local placed = 0
if tuskA and tuskB then
	local cdA = curveDir(tuskA)
	local toEast = (cdA < 0) and tuskA or tuskB      -- defense qui se courbe vers -x : a poser a l'est (u +80), elle se referme vers le centre
	local toWest = (cdA < 0) and tuskB or tuskA
	-- pied a u +-78, d 20 : sur la pente avant (y de la ligne = 52,4 + 33,6 * (20 + 6) / 36 = 76,7), enfonce de 2
	local yRoof = 52.4 + 33.6 * (20 + 6) / 36
	place(toEast, meshBox, "Defense_Est", XC + 78, yRoof, N.z(20), 0, { anchor = "Base", len = nil, k = 1.25, drop = 2 })
	place(toWest, meshBox, "Defense_Ouest", XC - 78, yRoof, N.z(20), 0, { anchor = "Base", k = 1.25, drop = 2 })
	placed += 2
end
if skull then
	-- crane au faite (y 87,7 + 1,5 de dessus), face a la rue (-z) : yaw d'apres la direction des orbites
	local face = dirXZ(skull, "Orbites", "Crane")
	local yaw = face and (angleOf(Vector3.new(0, 0, -1)) - angleOf(face)) or 0
	place(skull, meshBox, "Crane_Mammouth", XC, 89.2, N.z(28), yaw, { len = nil, k = 1.9, drop = 0.4 })
	placed += 1
end
if #missing > 0 then
	note(("2. maillages absents (importer ENV_Z4_Os.fbx, voir MAP-011) : %s. Defenses et crane non poses."):format(table.concat(missing, ", ")))
else
	note(("2. %d maillages poses sur MAMMOTH MART (defenses incurvees vers l'interieur, crane face a la rue)."):format(placed))
end

if DRY_RUN then
	meshBox:Destroy()
	note("[Z4 02] DRY_RUN termine : rien n'a ete ecrit.")
else
	if #meshBox:GetChildren() > 0 then meshBox.Parent = MN else meshBox:Destroy() end
	local moved = storeImports()
	if moved > 0 then note(("   %d import(s) ENV_Z4_* ranges dans ServerStorage/Assets/Env/Zone4_Prehistoire."):format(moved)) end
	CS:SetWaypoint("zone4_02 fin")
	note(("3. pilote : %d pieces, %d script, %d Highlight, %d tag."):format(stats(pilote)))
	note("[Z4 02] fait. Sauvegarder le .rbxl, ajouter la ligne du journal de Studio.")
end
return fin()
