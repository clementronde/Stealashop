--!nocheck
-- MAP-016 (09/12) : la salle des deux magasins de la zone 3 remise aux mesures de reference (zone 1 et navires : 112,5 de large x 157,5 de profond x 23,4 de haut
-- sous plafond, a +-0,5), sans toucher a la facade validee ni au contrat.
-- A lancer en Edit dans le DEV, SANS Play, par l'executant Studio, apres l'accord du Chef. DRY_RUN = true par defaut : tout est mesure et compte, rien n'est ecrit.
-- Garde DEV par PlaceId. Sauvegarde des deux magasins dans ServerStorage/MapBackups/<date>_zone3_map016_salle (tags retires du clone, notes dans l'attribut
-- TagsSauvegarde). ChangeHistoryService. Ne touche que Workspace/Map/Zone_3/STORE_Z3_MagasinNord et STORE_Z3_MagasinSud, et seulement leur dossier Interior
-- (plus le Floor, qui est resserre a la meme profondeur que la salle, ShelfSlot et GuardSpawn gardant leur place dans le monde).
-- Jamais touches : Facade, Roof, WindowFractured, Window, Shutter, Door, SignPart, Bounds (deja a 112,5 x 23,4 x 157,5), tags, attributs, Lighting.
--
-- MESURES RELEVEES (Nord, repere de la map) : Int_FlancG / Int_FlancD a x 748,25 et 859,75, epaisseur 1 -> 110,5 de large entre faces ; hauteur 49,95 (y 0,45 a 50,4)
-- au lieu de 23,4 ; profondeur 155 (z 121,5 a 276,5) au lieu de 157,5 ; Int_Plafond a y 49,9 ; Int_Fond a z 277 ; Int_Paroi (110,5 x 30,15 x 1,2) a z 133 : une paroi qui
-- coupe la salle a 12,6 de la vitre, donc la rue ne voit que 12 de profondeur au lieu de 157. Le Corps_Fond de la facade (z 277,5 a 279,5) borne le fond.
--
-- CE QUE FAIT LE SCRIPT, pour chaque magasin :
--   1. flancs : 1 d'epaisseur, faces interieures a CX +-56,25 (112,5 de large), de y 0,45 a 23,85 (23,4 de haut), du plan de facade (121,5) au fond ;
--   2. plafond : sous-face a y 23,85 ; fond (Int_Fond) amene contre le fond ; Floor a la meme profondeur ;
--   3. Int_Paroi retiree (OUVRIR_PAROI) avec le decor accroche a elle (RepIn_Mur*, RepIn2_MurHaut, RepIn2_Plafond) : la rue voit enfin toute la salle ;
--   4. les objets de l'ancien volume : ceux qui pendaient au plafond (bas a 35 ou plus, L-671) descendent de 25,55 ; ceux qui flottent au-dessus de 23,4 sont retires ;
--      ceux qui depassent sont rognes par le haut (le bas reste) ;
--   5. un panneau Vitrine_Fond_Haut (sombre) ferme la partie de la vitre qui est au-dessus du plafond (y 23,85 a 35,04), comme dans les navires.
-- INTERRUPTEURS (decision du Chef, 09/12 : les deux a true) : DEPLACER_CORPS_FOND = false laisserait la profondeur a 155,7 ; true recule le
-- Corps_Fond de la facade de 1,5 + le fond de la salle jusqu a 157,5 de profondeur. Hauteur : Int_Plafond (pas le Ceiling, qui est celui des gabarits) descend de 49,4 a 23,85.
local DRY_RUN = true
local OUVRIR_PAROI = true
local DEPLACER_CORPS_FOND = true     -- decision du Chef (09/12) : profondeur exacte 157,5, le Corps_Fond de la facade recule de 1,5 (face arriere du magasin, pas la facade de devant)
local DATE = "2026-12-09"
local DEV_PLACE_ID = 131580149465482
local NOMS = { "STORE_Z3_MagasinNord", "STORE_Z3_MagasinSud" }

local DEMI = 56.25                 -- demi-largeur de la salle de reference
local Y_SOL, Y_PLAF = 0.45, 23.85  -- dessus du sol, sous-face du plafond (23,4 de haut)
local Z_FACE = 121.5               -- face interieure du plan de facade, depuis l'axe de la rue
local VIEIL_PLAF = 49.4            -- ancienne sous-face du plafond
local DESCENTE = VIEIL_PLAF - Y_PLAF
local LIMITE = 23.4                -- haut des objets de la salle
local DESCENDRE_DES = 35            -- L-671 : etait 40 ; les pancartes (bas a 38) et les pics (bas a 39,2) descendent avec leurs cables au lieu d'etre detruits
local Z_FOND_FACADE = 277.5        -- face avant du Corps_Fond de la facade

local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
if game.PlaceId ~= DEV_PLACE_ID then
	note(("[MAP016 Z3] ARRET : ce n'est pas le DEV (PlaceId %d au lieu de %d), rien n'a ete touche."):format(game.PlaceId, DEV_PLACE_ID))
	return fin()
end
local CS = game:GetService("ChangeHistoryService")
local SS = game:GetService("ServerStorage")
local CollectionService = game:GetService("CollectionService")
note(("[MAP016 Z3] salle de la zone 3 aux mesures de reference : %s"):format(DRY_RUN and "DRY_RUN (rien n'est ecrit)" or "ECRITURE"))

local map = workspace:FindFirstChild("Map")
local zone = map and map:FindFirstChild("Zone_3")
if not zone then note("ARRET : Workspace/Map/Zone_3 introuvable."); return fin() end
local magasins = {}
for _, nm in NOMS do
	local m = zone:FindFirstChild(nm)
	if not m then note("ARRET : " .. nm .. " introuvable."); return fin() end
	for _, c in { "Interior", "Floor", "Bounds", "Window" } do
		if not m:FindFirstChild(c) then note(("ARRET : %s n'a pas de %s."):format(nm, c)); return fin() end
	end
	magasins[#magasins + 1] = m
end

local FOND_FACE = DEPLACER_CORPS_FOND and (Z_FACE + 157.5) or (Z_FOND_FACADE - 0.3)   -- face interieure du fond de la salle
local PROF = FOND_FACE - Z_FACE

local STRUCT = { Int_FlancG = true, Int_FlancD = true, Int_Fond = true, Int_Plafond = true, Int_Paroi = true }
local function accroche(nm)   -- decor accroche a la paroi
	return nm:match("^RepIn_Mur") ~= nil or nm == "RepIn2_MurHaut" or nm == "RepIn2_Plafond"
end

local function traite(m, apply)
	local it = m.Interior
	local bz = m.Bounds.Position.Z
	local s = bz >= 0 and 1 or -1
	local cx = m.Bounds.Position.X
	local r = { retires = {}, descendus = {}, rognes = {}, struct = 0, paroi = 0 }
	-- mesures actuelles
	local fg, fd, fo, pl = it:FindFirstChild("Int_FlancG"), it:FindFirstChild("Int_FlancD"), it:FindFirstChild("Int_Fond"), it:FindFirstChild("Int_Plafond")
	if fg and fd and fo and pl then
		local larg = (fd.Position.X - fd.Size.X / 2) - (fg.Position.X + fg.Size.X / 2)
		local haut = pl.Position.Y - pl.Size.Y / 2 - Y_SOL
		local prof = (fo.Position.Z * s - fo.Size.Z / 2) - Z_FACE
		note(("%s : salle mesuree AVANT : %.2f de large x %.2f de profond x %.2f de haut (reference 112,5 x 157,5 x 23,4)."):format(m.Name, larg, prof, haut))
	else
		note(("%s : ATTENTION, il manque un element structurel (Int_FlancG, Int_FlancD, Int_Fond ou Int_Plafond)."):format(m.Name))
	end
	local cy = (Y_SOL + Y_PLAF) / 2
	local function pose(p, x, y, z, sx, sy, sz)
		if not p then return end
		r.struct += 1
		if apply then
			p.Size = Vector3.new(sx, sy, sz)
			p.Position = Vector3.new(x, y, z)
		end
	end
	pose(fg, cx - DEMI - 0.5, cy, s * (Z_FACE + PROF / 2), 1, Y_PLAF - Y_SOL, PROF)
	pose(fd, cx + DEMI + 0.5, cy, s * (Z_FACE + PROF / 2), 1, Y_PLAF - Y_SOL, PROF)
	local epFond = DEPLACER_CORPS_FOND and 1 or 0.3
	pose(fo, cx, cy, s * (FOND_FACE + epFond / 2), 114.5, Y_PLAF - Y_SOL, epFond)
	pose(pl, cx, Y_PLAF + 0.5, s * (Z_FACE + PROF / 2), 114.5, 1, PROF)
	-- paroi et son decor
	local todo = {}
	for _, d in it:GetChildren() do todo[#todo + 1] = d end
	for _, d in todo do
		local nm = d.Name
		if STRUCT[nm] and nm ~= "Int_Paroi" then continue end
		if nm == "Int_Paroi" then
			if OUVRIR_PAROI then r.paroi += 1; if apply then d:Destroy() end end
			continue
		end
		if not d:IsA("BasePart") then continue end
		if OUVRIR_PAROI and accroche(nm) then
			r.paroi += 1
			if apply then d:Destroy() end
			continue
		end
		local top = d.Position.Y + d.Size.Y / 2
		local bas = d.Position.Y - d.Size.Y / 2
		if top <= LIMITE + 0.001 then continue end
		if bas >= DESCENDRE_DES then
			r.descendus[#r.descendus + 1] = nm
			if apply then d.Position = d.Position - Vector3.new(0, DESCENTE, 0) end
		elseif bas >= LIMITE - 0.2 then
			r.retires[#r.retires + 1] = nm
			if apply then d:Destroy() end
		else
			r.rognes[#r.rognes + 1] = nm
			if apply then
				local h = LIMITE - bas
				d.Size = Vector3.new(d.Size.X, h, d.Size.Z)
				d.Position = Vector3.new(d.Position.X, bas + h / 2, d.Position.Z)
			end
		end
	end
	-- Floor : meme profondeur que la salle, les attachements gardent leur place dans le monde
	local fl = m.Floor
	r.floor = true
	if apply then
		local monde = {}
		for _, a in fl:GetChildren() do
			if a:IsA("Attachment") then monde[a] = a.WorldCFrame end
		end
		fl.Size = Vector3.new(112.5, fl.Size.Y, PROF)
		fl.Position = Vector3.new(cx, fl.Position.Y, s * (Z_FACE + PROF / 2))
		for a, wcf in monde do a.WorldCFrame = wcf end
	end
	-- panneau qui ferme le haut de la vitre
	r.panneau = true
	if apply then
		local ancien = it:FindFirstChild("Vitrine_Fond_Haut")
		if ancien then ancien:Destroy() end
		local p = Instance.new("Part")
		p.Name = "Vitrine_Fond_Haut"
		p.Anchored = true
		p.Size = Vector3.new(76.97, 35.04 - Y_PLAF, 0.4)
		p.Position = Vector3.new(cx, (Y_PLAF + 35.04) / 2, s * (120.375 + 0.85))
		p.Color = Color3.fromHex("#1B1E3A")
		p.Material = Enum.Material.SmoothPlastic
		p.CanCollide = false
		p.CanTouch = false
		p.CastShadow = false
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.Parent = it
	end
	return r
end

local function liste(t)
	if #t == 0 then return "aucun" end
	table.sort(t)
	local n = math.min(#t, 6)
	return ("%d (%s%s)"):format(#t, table.concat(t, ", ", 1, n), #t > n and ", ..." or "")
end
local function rapport(m, r)
	note(("%s : %d pieces structurelles recalees (flancs, fond, plafond), Floor a %.1f de profondeur, panneau Vitrine_Fond_Haut %s."):format(m.Name, r.struct, PROF, "pose"))
	note(("   paroi et decor accroche retires : %d ; objets descendus du plafond (-%.2f) : %s ; objets retires au-dessus de 23,4 : %s ; objets rognes : %s."):format(
		r.paroi, DESCENTE, liste(r.descendus), liste(r.retires), liste(r.rognes)))
end
note(("profondeur visee : %.1f (fond a z %.1f ; Corps_Fond de la facade %s)."):format(PROF, FOND_FACE, DEPLACER_CORPS_FOND and "RECULE de 1,5 : changement de facade" or "non touche : ecart de " .. ("%.1f"):format(157.5 - PROF) .. " sur la profondeur"))

if DRY_RUN then
	for _, m in magasins do rapport(m, traite(m, false)) end
	note("[MAP016 Z3] DRY_RUN termine : rien n'a ete ecrit.")
	return fin()
end

CS:SetWaypoint("map016 zone3 debut")
local mb = SS:FindFirstChild("MapBackups")
if not mb then mb = Instance.new("Folder"); mb.Name = "MapBackups"; mb.Parent = SS end
local base = ("%s_zone3_map016_salle"):format(DATE)
local nmB, kB = base, 1
while mb:FindFirstChild(nmB) do kB += 1; nmB = base .. "_" .. kB end
local bk = Instance.new("Folder")
bk.Name = nmB
local nTags = 0
for _, m in magasins do
	local c = m:Clone()
	local tous = c:GetDescendants()
	table.insert(tous, c)
	for _, d in tous do
		local t = CollectionService:GetTags(d)
		if #t > 0 then
			d:SetAttribute("TagsSauvegarde", table.concat(t, ","))
			for _, x in t do CollectionService:RemoveTag(d, x) end
			nTags += 1
		end
	end
	c.Parent = bk
end
bk.Parent = mb
note(("sauvegarde : MapBackups/%s (%d descendants, %d objets dont les tags ont ete retires du clone)."):format(nmB, #bk:GetDescendants(), nTags))
for _, m in magasins do rapport(m, traite(m, true)) end
if DEPLACER_CORPS_FOND then
	for _, m in magasins do
		local cf = m.Facade:FindFirstChild("Corps_Fond")
		if cf then
			local s = m.Bounds.Position.Z >= 0 and 1 or -1
			cf.Position = Vector3.new(cf.Position.X, cf.Position.Y, s * (FOND_FACE + 1 + cf.Size.Z / 2))
		end
	end
	note("Corps_Fond de la facade recule (DEPLACER_CORPS_FOND = true).")
end
CS:SetWaypoint("map016 zone3 fin")
note("[MAP016 Z3] ECRITURE terminee. Mesures de la salle a relire avec le controle des mesures de la repasse (112,5 x 157,5 x 23,4, +-0,5).")
return fin()
