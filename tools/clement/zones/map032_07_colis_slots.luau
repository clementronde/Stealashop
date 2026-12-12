--!nocheck
-- map032_07 (MAP-032, retours de Clement du 12/12, suite du lot DEV v2225) : les colis agrandis ne doivent traverser ni meuble ni etagere, et chaque ShelfSlot
-- doit etre atteignable. Pour chaque magasin PNJ des zones 1, 3, 4, 5 et 6 (zone 2 exclue : coques de navires), slot par slot :
--   A. EMPREINTE du colis agrandi : la plus grande boite des BOX_Z<n>_* de la zone, a l'echelle CIBLE (ECHELLE_CIBLE ; relancer apres l'assembleur ne change rien :
--      l'empreinte est ramenee a la cible quelle que soit l'echelle actuelle). Largeur X x hauteur Y x profondeur Z du colis, face avant vers -Z.
--   B. AJUSTEMENT : on cherche, dans cet ordre de cout, une position/orientation du colis sur le dessus du presentoir sans AUCUNE piece visible dans son volume
--      (parois, etageres du dessus, decor) et posee (5 points d'appui a ras du slot) :
--        - zone 1 (presentoirs Map029, etagere de 3 studs de profondeur) : le colis est TOURNE de 90 degres pour que sa largeur suive l'etagere (11,3 de long)
--          et que sa face avant regarde l'allee (hors de la paroi Map029_NN_Ame) ; sinon recherche generale ;
--        - recherche generale : sens actuel, puis +90, puis -90 degres, avec un decalage du slot de 0 a 1,2 stud (pas de 0,4), le plus petit d'abord.
--      Ce qui tient deja n'est PAS touche. Seuls la POSITION et l'ORIENTATION du ShelfSlot changent : jamais son nom, jamais son nombre, jamais son parent.
--      Ancienne pose gardee dans l'attribut Map032_Avant (CFrame) de l'Attachment et dans ServerStorage/MapBackups/<NOM>.
--      Si rien ne tient a l'echelle cible : ligne « ! » avec le plus grand facteur relatif qui tient (0,95 a 0,6) et le facteur de zone conseille ; rien n'est ecrit pour ce slot.
--   C. ACCES : un point de sol libre (capsule 2 x 4,2 x 2) a 2,5-5,5 studs du slot, avec un test corrige par rapport a map032_06 (le rayon de sol ignore les pieces
--      non collisionnees, RespectCanCollide). Un slot inaccessible est diagnostique (liste des pieces collisionnees qui barrent la capsule, chemin, taille) puis
--      corrige : les pieces de DECOR (sous Interior, nom hors contrat et hors « Int_ », plus grande dimension <= 9) qui barrent sont mises en CanCollide faux
--      (attribut Map032_CanCollide = true pour le retour), a condition que cela libere l'acces ; sinon « ! » sans rien ecrire.
-- DRY_RUN = true : tout est calcule et liste, rien n'est ecrit. MODE = "RESTAURER" : remet les ShelfSlot et les CanCollide d'avant.
-- Garde DEV (131580149465482), Edit sans Play. Aucun Script, aucun Highlight, aucun nom du contrat touche.
-- Ordre conseille : assembler_caisses_zones.luau (ECHELLE_SEULEMENT, memes facteurs que ECHELLE_CIBLE) puis ce script ; le relancer ensuite ne change rien (idempotent).

local DRY_RUN = true
local MODE = "APPLIQUER" -- ou "RESTAURER"
local DEV_PLACE_ID = 131580149465482
local NOM = "2026-12-12_map032_07_colis_slots"
-- facteurs cibles par zone (MAP-032, revus apres le lot DEV : zone 1 baissee de 2,6 a 2,2 pour tenir dans les 3 studs de profondeur des etageres Map029)
local ECHELLE_CIBLE = { [1] = 2.2, [2] = 2.4, [3] = 1.9, [4] = 2.2, [5] = 1.9, [6] = 1.7 }
local ZONES = { [1] = true, [3] = true, [4] = true, [5] = true, [6] = true }
local FACE_ALLEE_Z1 = true
local MARGE = 0.1
local RAYONS_ACCES = { 2.5, 4, 5.5 }
local ANGLES_ACCES = 16

local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
if game.PlaceId ~= DEV_PLACE_ID then note("! place " .. game.PlaceId .. " : DEV seulement (131580149465482)"); return fin() end
if game:GetService("RunService"):IsRunning() then note("! Play en cours : Edit seulement"); return fin() end

local CH = game:GetService("ChangeHistoryService")
local CS = game:GetService("CollectionService")
local RS = game:GetService("ReplicatedStorage")
local SS = game:GetService("ServerStorage")
local map = workspace:FindFirstChild("Map")
if not map then note("! Workspace/Map absent"); return fin() end

local mb = SS:FindFirstChild("MapBackups")
local backup = mb and mb:FindFirstChild(NOM)

local function zoneDe(st)
	local a = st.Parent
	while a and a ~= workspace do
		local n = a.Name:match("^Zone_(%d)$")
		if n then return tonumber(n) end
		a = a.Parent
	end
	return nil
end

-- ---------------------------------------------------------------------------------------------------- restauration
if MODE == "RESTAURER" then
	local rec = (not DRY_RUN) and CH:TryBeginRecording("map032_07 restaurer") or nil
	local nS, nC = 0, 0
	for _, d in map:GetDescendants() do
		if d:IsA("Attachment") and d.Name:match("^ShelfSlot_%d%d$") and d:GetAttribute("Map032_Avant") then
			nS += 1
			note("  remet " .. d:GetFullName())
			if not DRY_RUN then d.WorldCFrame = d:GetAttribute("Map032_Avant"); d:SetAttribute("Map032_Avant", nil) end
		elseif d:IsA("BasePart") and d:GetAttribute("Map032_CanCollide") ~= nil then
			nC += 1
			note("  CanCollide remis sur " .. d:GetFullName())
			if not DRY_RUN then d.CanCollide = d:GetAttribute("Map032_CanCollide"); d:SetAttribute("Map032_CanCollide", nil) end
		end
	end
	if rec then CH:FinishRecording(rec, Enum.FinishRecordingOperation.Commit) end
	note(("[map032_07] RESTAURER %s : %d ShelfSlot, %d piece(s) CanCollide"):format(DRY_RUN and "(DRY_RUN)" or "ecrit", nS, nC))
	return fin()
end

-- ---------------------------------------------------------------------------------------------------- empreintes des colis
local boxes = RS:FindFirstChild("Assets") and RS.Assets:FindFirstChild("Boxes")
if not boxes then note("! ReplicatedStorage/Assets/Boxes absent"); return fin() end
local fp = {} -- fp[zone] = Vector3(largeur X, hauteur Y, profondeur Z) a l'echelle cible
for _, m in boxes:GetChildren() do
	local z = m:IsA("Model") and tonumber(m.Name:match("^BOX_Z(%d)_"))
	if z then
		local _, sz = m:GetBoundingBox()
		local cur = m:GetScale()
		local k = (ECHELLE_CIBLE[z] or cur) / cur
		sz = sz * k
		fp[z] = fp[z] and fp[z]:Max(sz) or sz
	end
end
note("== Empreintes des colis a l'echelle cible (large x haut x profond, max des BOX_Z<n>_*)")
for z = 1, 6 do
	if fp[z] then note(("   zone %d (x%.2f) : %.2f x %.2f x %.2f"):format(z, ECHELLE_CIBLE[z] or 0, fp[z].X, fp[z].Y, fp[z].Z)) end
end

-- ---------------------------------------------------------------------------------------------------- magasins
local stores = {}
for _, d in map:GetDescendants() do
	if d:IsA("Model") and (CS:HasTag(d, "NPCStore") or d.Name:match("^STORE_")) and (d:FindFirstChild("Bounds") or d:FindFirstChild("Window")) then
		if not (d.Parent and d.Parent:IsA("Model") and d.Parent.Name:match("^STORE_")) then table.insert(stores, d) end
	end
end
table.sort(stores, function(a, b) return a:GetFullName() < b:GetFullName() end)

local function halfY(p)
	local s, c = p.Size, p.CFrame
	return (math.abs(c.UpVector.Y) * s.Y + math.abs(c.RightVector.Y) * s.X + math.abs(c.LookVector.Y) * s.Z) / 2
end
local function chemin(p, st) return (p:GetFullName():sub(#st:GetFullName() + 2)) end
local function ignore(p)
	if p.Name == "Bounds" or CS:HasTag(p, "SafeZone") then return true end
	if p.Name:match("^Plot_") or p.Name:match("^Place_") or p.Name:match("^Colis_Temoin") or p.Name:match("^GuardPatrol") then return true end
	return false
end
local function paramsPour(st, ray)
	local ex = {}
	for _, n in { "Window", "WindowFractured", "Shutter" } do
		local x = st:FindFirstChild(n)
		if x then ex[#ex + 1] = x end
	end
	if ray then
		local p = RaycastParams.new()
		p.FilterType = Enum.RaycastFilterType.Exclude
		p.FilterDescendantsInstances = ex
		return p
	end
	local p = OverlapParams.new()
	p.FilterType = Enum.RaycastFilterType.Exclude
	p.FilterDescendantsInstances = ex
	return p
end

-- pieces VISIBLES dans le volume du colis (pose cf = bas-centre, face avant -Z), echelle relative k, au-dessus du slot
local function obstacles(cf, f, k, posY, params)
	local size = Vector3.new(f.X * k - 2 * MARGE, f.Y * k - 0.15, f.Z * k - 2 * MARGE)
	local centre = cf * CFrame.new(0, 0.1 + size.Y / 2, 0)
	local res = {}
	for _, p in workspace:GetPartBoundsInBox(centre, size, params) do
		if p.Transparency < 0.9 and not ignore(p) and (p.Position.Y + halfY(p)) > posY + 0.12 then res[#res + 1] = p end
	end
	return res
end
-- le colis repose : le centre et au moins 3 coins (a 70 % de la demi-largeur) retrouvent un dessus a ras du slot
local function pose(cf, f, k, posY, rayp)
	local n, centreOk = 0, false
	for _, c in { { 0, 0 }, { -1, -1 }, { -1, 1 }, { 1, -1 }, { 1, 1 } } do
		local o = cf:PointToWorldSpace(Vector3.new(c[1] * 0.35 * f.X * k, 0.6, c[2] * 0.35 * f.Z * k))
		local h = workspace:Raycast(o, Vector3.new(0, -1.6, 0), rayp)
		if h and h.Position.Y > posY - 0.3 and h.Position.Y < posY + 0.12 then
			n += 1
			if c[1] == 0 then centreOk = true end
		end
	end
	return centreOk and n >= 4
end

local OFFS = {}
for _, dx in { 0, 0.4, -0.4, 0.8, -0.8, 1.2, -1.2 } do
	for _, dz in { 0, 0.4, -0.4, 0.8, -0.8, 1.2, -1.2 } do
		OFFS[#OFFS + 1] = { dx, dz, math.sqrt(dx * dx + dz * dz) }
	end
end
table.sort(OFFS, function(a, b) return a[3] < b[3] end)

-- cherche la pose de plus petit cout ; rots = { { rot = CFrame (rotation seule), cout = n, nom = "..." } }
local function chercher(pos, rots, f, k, params, rayp)
	local meilleur, coutM = nil, math.huge
	for _, r in rots do
		for _, o in OFFS do
			local c = r.cout + o[3]
			if c >= coutM then break end
			local cf = CFrame.new(pos + Vector3.new(o[1], 0, o[2])) * r.rot
			if #obstacles(cf, f, k, pos.Y, params) == 0 and pose(cf, f, k, pos.Y, rayp) then
				meilleur, coutM = { cf = cf, nom = r.nom, dx = o[1], dz = o[2] }, c
				break
			end
		end
	end
	return meilleur
end

-- zone 1 : rotation qui met la face avant (-Z du colis) hors de la paroi Map029_NN_Ame la plus proche
local function sortieAme(st, pos)
	local dossier = st:FindFirstChild("Map029_Etageres", true)
	if not dossier then return nil end
	local best, bd
	for _, p in dossier:GetChildren() do
		if p:IsA("BasePart") and p.Name:match("^Map029_%d+_Ame$") then
			local d = (Vector3.new(p.Position.X, 0, p.Position.Z) - Vector3.new(pos.X, 0, pos.Z)).Magnitude
			if not bd or d < bd then best, bd = p, d end
		end
	end
	if not best or bd > 8 then return nil end
	local s = best.Size
	local axe = best.CFrame.UpVector
	if s.X <= s.Y and s.X <= s.Z then axe = best.CFrame.RightVector elseif s.Z <= s.Y and s.Z <= s.X then axe = best.CFrame.LookVector end
	axe = Vector3.new(axe.X, 0, axe.Z)
	if axe.Magnitude < 0.5 then return nil end
	axe = axe.Unit
	if Vector3.new(pos.X - best.Position.X, 0, pos.Z - best.Position.Z):Dot(axe) < 0 then axe = -axe end
	return CFrame.lookAt(Vector3.zero, axe), best.Name
end

-- ---------------------------------------------------------------------------------------------------- acces (test corrige)
local function accesLibre(att, st, rayp, params, bloqueurs)
	local pos = att.WorldPosition
	local bounds = st:FindFirstChild("Bounds")
	local function dedans(pt)
		if not (bounds and bounds:IsA("BasePart")) then return true end
		local l = bounds.CFrame:PointToObjectSpace(pt)
		return math.abs(l.X) <= bounds.Size.X / 2 and math.abs(l.Z) <= bounds.Size.Z / 2
	end
	local points = 0
	for _, r in RAYONS_ACCES do
		for a = 0, ANGLES_ACCES - 1 do
			local ang = a / ANGLES_ACCES * math.pi * 2
			local fl = workspace:Raycast(pos + Vector3.new(math.cos(ang) * r, 1.5, math.sin(ang) * r), Vector3.new(0, -14, 0), rayp)
			if fl and dedans(fl.Position) and math.abs(fl.Position.Y - pos.Y) <= 8 then
				points += 1
				local libre = true
				for _, p in workspace:GetPartBoundsInBox(CFrame.new(fl.Position + Vector3.new(0, 2.3, 0)), Vector3.new(2, 4.2, 2), params) do
					if p.CanCollide and p ~= fl.Instance and not ignore(p) and (p.Position.Y + halfY(p)) > fl.Position.Y + 0.8 then
						libre = false
						if bloqueurs then bloqueurs[p] = (bloqueurs[p] or 0) + 1 end
					end
				end
				if libre then return true, points end
			end
		end
	end
	return false, points
end
local function decorLibre(p, st)
	local inter = st:FindFirstChild("Interior")
	if not inter or not p:IsDescendantOf(inter) then return false end
	if p.Name:match("^Int_") or p.Name:match("^Window") or p.Name:match("^Door") or p.Name:match("^Shutter") or p.Name:match("^Shard_") then return false end
	if math.max(p.Size.X, p.Size.Y, p.Size.Z) > 9 then return false end
	return true
end

-- ---------------------------------------------------------------------------------------------------- traitement
local plan = {}      -- { att, cf, avant }
local rendre = {}    -- { part } CanCollide a couper
local nSlots, nOk, nChg, nKo, nAcc, nAccKo = 0, 0, 0, 0, 0, 0
local kMin = {}
note(("== %d magasin(s) PNJ lus ; zones traitees : 1, 3, 4, 5, 6"):format(#stores))
for _, st in stores do
	local z = zoneDe(st)
	if not (z and ZONES[z] and fp[z]) then continue end
	local f = fp[z]
	local params = paramsPour(st, false)
	local rayp = paramsPour(st, true)
	local rayCollide = paramsPour(st, true)
	rayCollide.RespectCanCollide = true
	local paramsCap = paramsPour(st, false)
	local slots = {}
	for _, d in st:GetDescendants() do
		local n = d:IsA("Attachment") and d.Name:match("^ShelfSlot_(%d%d)$")
		if n then slots[tonumber(n)] = d end
	end
	note(("-- %s (zone %d)"):format(st.Name, z))
	for i = 1, 10 do
		local att = slots[i]
		if not att then continue end
		nSlots += 1
		local wcf = att.WorldCFrame
		local pos = wcf.Position
		local base = wcf.Rotation
		local libre0 = #obstacles(CFrame.new(pos) * base, f, 1, pos.Y, params) == 0 and pose(CFrame.new(pos) * base, f, 1, pos.Y, rayp)

		local rots, face = {}, nil
		if z == 1 and FACE_ALLEE_Z1 then
			local rot, ame = sortieAme(st, pos)
			if rot then
				face = ame
				rots[#rots + 1] = { rot = rot, cout = 0, nom = "tourne, face avant vers l'allee (" .. ame .. ")" }
				rots[#rots + 1] = { rot = base, cout = 3, nom = "sens actuel" }
				rots[#rots + 1] = { rot = base * CFrame.Angles(0, math.pi / 2, 0), cout = 4.5, nom = "tourne +90" }
				rots[#rots + 1] = { rot = base * CFrame.Angles(0, -math.pi / 2, 0), cout = 4.5, nom = "tourne -90" }
			end
		end
		if #rots == 0 then
			rots = {
				{ rot = base, cout = 0, nom = "sens actuel" },
				{ rot = base * CFrame.Angles(0, math.pi / 2, 0), cout = 1.5, nom = "tourne +90" },
				{ rot = base * CFrame.Angles(0, -math.pi / 2, 0), cout = 1.5, nom = "tourne -90" },
			}
		end
		local cand = chercher(pos, rots, f, 1, params, rayp)
		local verdict
		if cand and not (not face and cand.nom == "sens actuel" and cand.dx == 0 and cand.dz == 0) then
			local avant = wcf
			local change = (cand.cf.Position - pos).Magnitude > 0.01 or (cand.cf.LookVector - base.LookVector).Magnitude > 0.01
			if change then
				nChg += 1
				plan[#plan + 1] = { att = att, cf = cand.cf, avant = avant, st = st }
				verdict = ("ShelfSlot_%02d : %s%s -> decale (%.1f ; %.1f), colis %.1f x %.1f x %.1f"):format(i, cand.nom, libre0 and " (tenait deja)" or "", cand.dx, cand.dz, f.X, f.Y, f.Z)
				note("   " .. verdict)
			else
				nOk += 1
			end
		elseif cand then
			nOk += 1
		else
			nKo += 1
			local ok_k = nil
			for _, k in { 0.95, 0.9, 0.85, 0.8, 0.75, 0.7, 0.65, 0.6 } do
				if chercher(pos, rots, f, k, params, rayp) then ok_k = k; break end
			end
			local bl = obstacles(CFrame.new(pos) * base, f, 1, pos.Y, params)
			local noms = {}
			for j, p in bl do if j <= 3 then noms[#noms + 1] = chemin(p, st) end end
			if ok_k then
				kMin[z] = math.min(kMin[z] or 1, ok_k)
				note(("! %s ShelfSlot_%02d : le colis ne tient a aucune pose a l'echelle cible ; il tient a x%.2f de la cible (zone %d : facteur conseille %.2f) ; gene : %s"):format(st.Name, i, ok_k, z, (ECHELLE_CIBLE[z] or 1) * ok_k, table.concat(noms, ", ")))
			else
				kMin[z] = 0.5
				note(("! %s ShelfSlot_%02d : ne tient meme pas a 60 %% ; a voir a la main ; gene : %s"):format(st.Name, i, table.concat(noms, ", ")))
			end
		end

		-- acces (apres l'ajustement : on teste la position d'origine, l'acces ne depend pas de quelques decimetres)
		nAcc += 1
		local bloq = {}
		local ok, pts = accesLibre(att, st, rayCollide, paramsCap, bloq)
		if not ok then
			nAccKo += 1
			local tri = {}
			for p, c in bloq do tri[#tri + 1] = { p = p, c = c } end
			table.sort(tri, function(a, b) return a.c > b.c end)
			note(("! %s ShelfSlot_%02d : ACCES BARRE (%d points de sol trouves, aucun libre). Pieces collisionnees qui barrent :"):format(st.Name, i, pts))
			for j, e in tri do
				if j <= 10 then note(("     %s [%s] %.1f x %.1f x %.1f, %d point(s)"):format(chemin(e.p, st), e.p.ClassName, e.p.Size.X, e.p.Size.Y, e.p.Size.Z, e.c)) end
			end
			if pts == 0 then note("     aucun point de sol : le dessous du slot est vide ou hors Bounds, a voir a la main") end
			-- remede : couper la collision du decor qui barre, si cela libere l'acces
			local aCouper = {}
			for _, e in tri do if decorLibre(e.p, st) and e.p.CanCollide then aCouper[#aCouper + 1] = e.p end end
			if #aCouper > 0 then
				for _, p in aCouper do p.CanCollide = false end
				local ok2 = accesLibre(att, st, rayCollide, paramsCap, nil)
				if ok2 and not DRY_RUN then
					for _, p in aCouper do p:SetAttribute("Map032_CanCollide", true); rendre[#rendre + 1] = p end
					note(("     remede ecrit : %d piece(s) de decor sans collision, l'acces est libre"):format(#aCouper))
				else
					for _, p in aCouper do p.CanCollide = true end
					if ok2 then
						note(("     remede (DRY_RUN) : couper la collision de %d piece(s) de decor libererait l'acces : %s"):format(#aCouper, chemin(aCouper[1], st)))
						for _, p in aCouper do rendre[#rendre + 1] = p end
					else
						note("     la collision du decor ne suffit pas : a voir a la main (pieces de structure ou murs)")
					end
				end
			else
				note("     aucune de ces pieces n'est du decor coupable (structure) : a voir a la main")
			end
		end
	end
end

-- bilan
note("")
note(("[map032_07] %d slot(s) lus : %d tenaient deja, %d a ajuster, %d impossibles ; acces : %d lus, %d barres."):format(nSlots, nOk, nChg, nKo, nAcc, nAccKo))
for z = 1, 6 do
	if kMin[z] then note(("   zone %d : facteur conseille %.2f (au lieu de %.2f) pour que tous les colis tiennent sans decalage ; a refaire avec assembler_caisses_zones.luau"):format(z, (ECHELLE_CIBLE[z] or 1) * kMin[z], ECHELLE_CIBLE[z] or 1)) end
end
if DRY_RUN then note("[map032_07] DRY_RUN : rien n'est ecrit. Passer DRY_RUN = false apres lecture."); return fin() end
if #plan == 0 and #rendre == 0 then note("[map032_07] rien a ecrire."); return fin() end
if backup then note("! la sauvegarde " .. NOM .. " existe deja : RESTAURER d'abord ou la renommer"); return fin() end

-- ---------------------------------------------------------------------------------------------------- ecriture
local rec = CH:TryBeginRecording("map032_07 colis et slots")
local ok, err = pcall(function()
	mb = mb or Instance.new("Folder")
	if not mb.Parent then mb.Name = "MapBackups"; mb.Parent = SS end
	backup = Instance.new("Folder"); backup.Name = NOM; backup.Parent = mb
	for i, e in plan do
		local v = Instance.new("CFrameValue")
		v.Name = ("%s__%s"):format(e.st.Name, e.att.Name)
		v.Value = e.avant
		v.Parent = backup
		e.att:SetAttribute("Map032_Avant", e.avant)
		e.att.WorldCFrame = e.cf
	end
end)
if rec then CH:FinishRecording(rec, ok and Enum.FinishRecordingOperation.Commit or Enum.FinishRecordingOperation.Cancel) end
if not ok then note("! ERREUR : " .. tostring(err)) else
	note(("[map032_07] ecrit : %d ShelfSlot ajuste(s) (sauvegarde %s), %d piece(s) de decor sans collision. Noms et nombre des ShelfSlot inchanges."):format(#plan, NOM, #rendre))
end
return fin()
