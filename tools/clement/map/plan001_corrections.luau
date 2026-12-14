--!nocheck
-- PLAN-001, section 4 (carte) : corrections demandees par Clement apres son test du 13/12 au soir. Agent map, 13/12 nuit. Rien n'a ete lance.
--   D3 panneaux des zones : ReqSignPoint abaisse au sol (pied du panneau) et tourne de ANGLE_YAW degres vers l'arrivee du joueur (le hub, x petit).
--   D4 classements : les 4 ENV_Hub_Leaderboard (Speed, Income, WeeklyIncome, WeeklySteals) descendus a hauteur de lecture ; les 2 de la semaine, poses sur le mur ouest
--      a 43 studs, sont ramenes au sol devant le mur (x cherche automatiquement, sans toucher rien d'autre).
--   D6 ce qui flotte : bonhomme de neige de la rue de la zone 3 (BonhommeB_*), PNJ temoins a Humanoid (Map/Zone_n/Witnesses) ; balayage des zones en LISTE
--      (rien n'est deplace sans GENERIC_APPLY = true, a decider apres lecture du DRY_RUN). Le hub : liste seulement.
--   D7 zone 2 (pirate) : retire 6 petits groupes de decor (environ un tiers des pieces du petit decor), jamais un repere. Liste nominative plus bas (RETIRER_Z2).
--   D8 trop gros : soucoupe du UfoMart (zone 5) reduite (x K_UFO) et reculee derriere la facade (SETBACK) ; balayage « gros » en LISTE pour decider la suite.
--   D9 poteaux : Pillar_N et Pillar_S des ZoneGate (Greybox/Corridor/Zone_n/ZoneGate_n), le SignPart transparent reste, le pivot de l'arche est conserve.
-- Garde : DEV (place 131580149465482) ou LAB (univers 10779757060), Edit seulement, jamais PROD. DRY_RUN = true : mesure et liste, AUCUNE ecriture.
-- Ecriture : DRY_RUN = false. Avant toute ecriture, chaque point fait sa sauvegarde ServerStorage/MapBackups/2026-12-14_PLAN001_<point> (clones des objets
--   retires, sans tags, tags rendus par l'attribut Plan001_Tags ; et pour les objets deplaces, un ObjectValue « Rec » avec l'ancien CFrame / Size en attributs).
-- Retour : MODE = "RESTAURER" (les points actives dans SECTIONS). La sauvegarde est alors renommee « ..._restaure ».
-- Un point deja ecrit porte l'attribut Map.Plan001_<point> : un second passage est refuse tant qu'on n'a pas restaure.
-- Ne touche JAMAIS : Lighting, scripts, src, les 4 dossiers d'Ironix, Map/Bounds_Invisible, Map/LimitesInvisibles, un objet tague (NPCStore, ZoneGate, Leaderboard...
--   les tags des objets deplaces restent en place : on ne change que CFrame / Size), un enfant du contrat d'un magasin (Window, Door, Bounds, ShelfSlot...).
-- Aucun Highlight, aucun script ajoute. Apres l'ecriture (executant) : zfight_check.luau si D8 ou D6 a bouge quelque chose, ContractChecker en Edit, save_place, journal.
local DRY_RUN = true
local MODE = "APPLIQUER" -- ou "RESTAURER"
local SECTIONS = { D3 = true, D4 = true, D6 = true, D7 = true, D8 = true, D9 = true }
local DATE_BK = "2026-12-14"
local DEV_PLACE_ID = 131580149465482
local LAB_UNIVERSE_ID = 10779757060

-- D3
local ANGLE_YAW = 22 -- degres, vers l'arrivee du joueur (le hub, x plus petit) ; 20 a 25 demandes
local ABAISSER_POINTS = true -- le point se pose sur le sol de la rue (code Cantin StoreReqSignGround le fait deja dans le DEV ; la PROD, non)
-- D4
local PIED_CLEARANCE = 3.5 -- bas du pied de page (Footer) a cette hauteur au-dessus du sol : l'ecran commence a environ 5 studs
local HEBDO_X_DEBUT, HEBDO_X_FIN, HEBDO_PAS = -277.5, -250, 0.5 -- les deux classements de la semaine : x cherche dans cette plage (devant le mur ouest)
-- D6
local GAP_MIN, GAP_MAX = 0.3, 8 -- un objet flotte si son bas est a plus de 0,3 au-dessus d'un sol, et a 8 studs au plus (au-dela : liste « suspect », jamais deplace)
local GENERIC_APPLY = false -- true : reposer aussi les candidats du balayage (a ne mettre qu'apres lecture de la liste)
local PERSONNAGES_APPLY = true -- reposer les temoins (Map/Zone_n/Witnesses) qui flottent
local REPOSER_NOMME = { { dossier = "Zone_3/Z3_Decor/Decor/Rue", prefixe = "BonhommeB" } } -- groupes reposes d'office (pieces « Prefixe_... » d'un dossier)
-- D7
local RETIRER_Z2 = { -- liste nominative de ce qui part (zone 2) ; chemins sous Workspace.Map.Zone_2
	"Decor_Plage/Grappe_03_E_N", -- transat, parasol, serviette, ballon (nord)
	"Decor_Plage_V2/18_K8_S_x2894", -- parasol, transat, pelle (sud)
	"Decor_Plage_V2/17_K5_S_x2857", -- filet de volley (sud)
	"Decor_Plage_V3/Bande_Basse/96_serviette_N_x2715", -- serviette (nord)
	"Decor_Plage_V3/Bande_Basse/68_seau_N_x2841", -- seau (nord)
	"Decor_Plage_V3/Bande_Basse/97_bouee_S_x2959", -- bouee (sud)
}
local PETIT_DECOR_Z2 = { -- le « petit decor » (denominateur du tiers) ; les reperes ne comptent pas
	"Decor_Plage/Grappe_01_A_N", "Decor_Plage/Grappe_03_E_N", "Decor_Plage/Grappe_05_D_N", "Decor_Plage/Grappe_08_E_S",
	"Decor_Plage_V2/03_K8_N_x2717", "Decor_Plage_V2/18_K8_S_x2894", "Decor_Plage_V2/05_K5_N_x2797", "Decor_Plage_V2/17_K5_S_x2857",
	"Decor_Plage_V2/09_K1_N_x2939", "Decor_Plage_V2/12_K1_S_x2672", "Decor_Plage_V2/20_K1_S_x2982",
	"Decor_Plage_V3/Bande_Basse/96_serviette_N_x2715", "Decor_Plage_V3/Bande_Basse/68_seau_N_x2841", "Decor_Plage_V3/Bande_Basse/97_bouee_S_x2959",
}
-- D8
local K_UFO = 0.6 -- echelle de la soucoupe (78 studs de diametre -> 47, la largeur de la vitrine)
local SETBACK = 14 -- le bord avant de la soucoupe reste a 14 studs derriere le plan de la vitrine
local GROS_EMPRISE, GROS_HAUTEUR = 45, 45 -- balayage « gros » : liste les groupes de decor plus grands que ca (le perso fait 5 studs)

local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
local function f1(x) return string.format("%.1f", x) end
local function f2(x) return string.format("%.2f", x) end
local Tags = game:GetService("CollectionService")
local SSv = game:GetService("ServerStorage")
local CHS = game:GetService("ChangeHistoryService")

if game.PlaceId ~= DEV_PLACE_ID and game.GameId ~= LAB_UNIVERSE_ID then note("[PLAN001] ARRET : ni le DEV ni le LAB, rien touche."); return fin() end
if game:GetService("RunService"):IsRunning() then note("[PLAN001] ARRET : Play en cours, Edit seulement."); return fin() end
local MAP = workspace:FindFirstChild("Map")
local GREY = workspace:FindFirstChild("Greybox")
if not MAP then note("[PLAN001] ARRET : Workspace.Map absent."); return fin() end
local WRITE = (not DRY_RUN) and MODE == "APPLIQUER"
note(("[PLAN001] %s : %s"):format(MODE, MODE == "RESTAURER" and "RESTAURATION" or (WRITE and "ECRITURE" or "DRY_RUN (rien n'est ecrit)")))

-- ---------------------------------------------------------------- aides
local function resolve(root, path)
	local cur = root
	for seg in path:gmatch("[^/]+") do cur = cur and cur:FindFirstChild(seg) end
	return cur
end
local function rel(i) return (i:GetFullName():gsub("^Workspace%.", "")) end
local function aabbOf(cf, s)
	local r, u, l = cf.RightVector, cf.UpVector, cf.LookVector
	local hx = (math.abs(r.X) * s.X + math.abs(u.X) * s.Y + math.abs(l.X) * s.Z) / 2
	local hy = (math.abs(r.Y) * s.X + math.abs(u.Y) * s.Y + math.abs(l.Y) * s.Z) / 2
	local hz = (math.abs(r.Z) * s.X + math.abs(u.Z) * s.Y + math.abs(l.Z) * s.Z) / 2
	return cf.Position - Vector3.new(hx, hy, hz), cf.Position + Vector3.new(hx, hy, hz)
end
local function union(items) -- items : { {cf=, size=} } ou BasePart
	local mn, mx
	for _, it in ipairs(items) do
		local cf, s
		if typeof(it) == "Instance" then cf, s = it.CFrame, it.Size else cf, s = it.cf, it.size end
		local a, b = aabbOf(cf, s)
		mn = mn and Vector3.new(math.min(mn.X, a.X), math.min(mn.Y, a.Y), math.min(mn.Z, a.Z)) or a
		mx = mx and Vector3.new(math.max(mx.X, b.X), math.max(mx.Y, b.Y), math.max(mx.Z, b.Z)) or b
	end
	return mn, mx
end
local function visibleParts(root)
	local t = {}
	local list = root:IsA("BasePart") and { root } or root:GetDescendants()
	for _, d in ipairs(list) do
		if d:IsA("BasePart") and d.Transparency < 0.99 then t[#t + 1] = d end
	end
	return t
end
local function rayParams(extra)
	local list = {}
	for _, n in ipairs({ "LimitesInvisibles", "Bounds_Invisible" }) do
		local f = MAP:FindFirstChild(n)
		if f then list[#list + 1] = f end
	end
	if extra then for _, e in ipairs(extra) do list[#list + 1] = e end end
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude
	rp.FilterDescendantsInstances = list
	rp.IgnoreWater = true
	return rp
end
local function groundAt(x, yFrom, z, rp) -- premier sol visible sous le point
	local y = yFrom
	for _ = 1, 12 do
		local r = workspace:Raycast(Vector3.new(x, y, z), Vector3.new(0, -90, 0), rp)
		if not r then return nil end
		if r.Instance.Transparency < 0.95 then return r end
		y = r.Position.Y - 0.02
	end
	return nil
end
local function hasContractTag(inst)
	local list = { inst }
	for _, d in ipairs(inst:GetDescendants()) do list[#list + 1] = d end
	for _, d in ipairs(list) do
		if #Tags:GetTags(d) > 0 then return d end
	end
	return nil
end

-- ---------------------------------------------------------------- sauvegardes
local MB = SSv:FindFirstChild("MapBackups")
local function bkName(point) return DATE_BK .. "_PLAN001_" .. point end
local function bkGet(point) return MB and MB:FindFirstChild(bkName(point)) end
local function bkCreate(point)
	if not MB then MB = Instance.new("Folder"); MB.Name = "MapBackups"; MB.Parent = SSv end
	local f = Instance.new("Folder"); f.Name = bkName(point); f.Parent = MB
	return f
end
local function stripTags(root)
	local list = { root }
	for _, d in ipairs(root:GetDescendants()) do list[#list + 1] = d end
	for _, d in ipairs(list) do
		local t = Tags:GetTags(d)
		if #t > 0 then
			d:SetAttribute("Plan001_Tags", table.concat(t, ","))
			for _, tg in ipairs(t) do Tags:RemoveTag(d, tg) end
		end
	end
end
local function retag(root)
	local list = { root }
	for _, d in ipairs(root:GetDescendants()) do list[#list + 1] = d end
	for _, d in ipairs(list) do
		local t = d:GetAttribute("Plan001_Tags")
		if t then
			for tg in t:gmatch("[^,]+") do Tags:AddTag(d, tg) end
			d:SetAttribute("Plan001_Tags", nil)
		end
	end
end
local function recCF(bk, inst, kind) -- kind : "CF" (Part : CFrame + Size), "ATT" (Attachment, CFrame local), "WPIVOT", "MPIVOT" (Model)
	local rec = Instance.new("ObjectValue")
	rec.Name = "Rec"
	rec.Value = inst
	rec:SetAttribute("Kind", kind)
	if kind == "CF" then
		rec:SetAttribute("CF", inst.CFrame); rec:SetAttribute("Size", inst.Size)
	elseif kind == "ATT" then
		rec:SetAttribute("CF", inst.CFrame)
	elseif kind == "WPIVOT" then
		rec:SetAttribute("CF", inst.WorldPivot)
	elseif kind == "MPIVOT" then
		rec:SetAttribute("CF", inst:GetPivot())
	elseif kind == "RANGE" then
		rec:SetAttribute("N", inst.Range)
	end
	rec.Parent = bk
end
local function recClone(bk, inst)
	local c = inst:Clone()
	stripTags(c)
	local pr = Instance.new("ObjectValue"); pr.Name = "__Parent"; pr.Value = inst.Parent; pr.Parent = c
	c.Parent = bk
end
local function restorePoint(point)
	local bk = bkGet(point)
	if not bk then note(("[PLAN001 %s] pas de sauvegarde %s : rien a restaurer."):format(point, bkName(point))); return end
	local nRec, nClone, nLost = 0, 0, 0
	for _, rec in ipairs(bk:GetChildren()) do
		if rec:IsA("ObjectValue") and rec.Name == "Rec" then
			local t, k = rec.Value, rec:GetAttribute("Kind")
			if t then
				if k == "CF" then t.Size = rec:GetAttribute("Size"); t.CFrame = rec:GetAttribute("CF")
				elseif k == "ATT" then t.CFrame = rec:GetAttribute("CF")
				elseif k == "WPIVOT" then t.WorldPivot = rec:GetAttribute("CF")
				elseif k == "MPIVOT" then t:PivotTo(rec:GetAttribute("CF"))
				elseif k == "RANGE" then t.Range = rec:GetAttribute("N") end
				nRec += 1
			else nLost += 1 end
		else
			local pr = rec:FindFirstChild("__Parent")
			if pr and pr.Value then
				local parent = pr.Value
				pr:Destroy()
				retag(rec)
				rec.Parent = parent
				nClone += 1
			else nLost += 1 end
		end
	end
	MAP:SetAttribute("Plan001_" .. point, nil)
	bk.Name = bkName(point) .. "_restaure"
	note(("[PLAN001 %s] restaure : %d reglages remis, %d objets remis en place, %d introuvables ; sauvegarde renommee %s."):format(point, nRec, nClone, nLost, bk.Name))
end

if MODE == "RESTAURER" then
	if not DRY_RUN then
		CHS:SetWaypoint("PLAN001 restaurer debut")
		for _, p in ipairs({ "D3", "D4", "D6", "D7", "D8", "D9" }) do
			if SECTIONS[p] then restorePoint(p) end
		end
		CHS:SetWaypoint("PLAN001 restaurer fin")
		note("[PLAN001] restauration finie : save_place, journal de Studio.")
	else
		for _, p in ipairs({ "D3", "D4", "D6", "D7", "D8", "D9" }) do
			if SECTIONS[p] then note(("[PLAN001 %s] DRY_RUN restauration : sauvegarde %s %s."):format(p, bkName(p), bkGet(p) and "presente" or "ABSENTE")) end
		end
		note("[PLAN001] DRY_RUN : rien restaure (DRY_RUN = false pour restaurer).")
	end
	return fin()
end

-- Prepare un point : refuse un second passage, cree la sauvegarde (ecriture seulement).
local function openPoint(point)
	if MAP:GetAttribute("Plan001_" .. point) then
		note(("[PLAN001 %s] deja ecrit (attribut Map.Plan001_%s) : rien a faire, restaurer d'abord."):format(point, point))
		return nil, true
	end
	if not WRITE then return false, false end
	if bkGet(point) then
		note(("[PLAN001 %s] ARRET : la sauvegarde %s existe deja (deplacer ou renommer d'abord)."):format(point, bkName(point)))
		return nil, true
	end
	return bkCreate(point), false
end
local function closePoint(point) if WRITE then MAP:SetAttribute("Plan001_" .. point, DATE_BK) end end

if WRITE then CHS:SetWaypoint("PLAN001 debut") end

-- ================================================================ D9 : poteaux des arches de zone
if SECTIONS.D9 then
	local bk, skip = openPoint("D9")
	if not skip then
		local cible = {}
		local corr = GREY and GREY:FindFirstChild("Corridor")
		for n = 1, 6 do
			local zf = corr and corr:FindFirstChild("Zone_" .. n)
			local gate = zf and zf:FindFirstChild("ZoneGate_" .. n)
			if gate then
				for _, c in ipairs(gate:GetChildren()) do
					if c:IsA("BasePart") and c.Name:match("^Pillar") then cible[#cible + 1] = { gate = gate, part = c } end
				end
				if not gate:FindFirstChild("SignPart") then note(("[PLAN001 D9] ! %s n'a pas de SignPart (rien a changer, a regarder)."):format(rel(gate))) end
			else
				note(("[PLAN001 D9] ZoneGate_%d absent (non touche)."):format(n))
			end
		end
		local bad = 0
		for _, c in ipairs(cible) do
			local t = hasContractTag(c.part)
			if t then bad += 1; note(("[PLAN001 D9] ! %s porte un tag (%s) : non retire."):format(rel(c.part), table.concat(Tags:GetTags(t), ","))) end
			local sz = c.part.Size
			note(("  a retirer : %s (%.1f x %.1f x %.1f a (%.1f ; %.1f ; %.1f), CanCollide %s)"):format(rel(c.part), sz.X, sz.Y, sz.Z, c.part.Position.X, c.part.Position.Y, c.part.Position.Z, tostring(c.part.CanCollide)))
		end
		local arches, nArches = {}, 0
		for _, c in ipairs(cible) do if not arches[c.gate] then arches[c.gate] = true; nArches += 1 end end
		note(("[PLAN001 D9] %d poteaux sur %d arches ; %d refuses (tag)."):format(#cible, nArches, bad))
		-- autres « poteaux » du couloir, a titre d'information (jamais touches)
		local info = {}
		if corr then
			for _, d in ipairs(corr:GetDescendants()) do
				if d:IsA("BasePart") and d.Name:match("^Pillar") and not d.Parent.Name:match("^ZoneGate_") then info[#info + 1] = rel(d) end
			end
		end
		if #info > 0 then note("[PLAN001 D9] info : autres Pillar dans Greybox/Corridor (non touches) : " .. table.concat(info, ", ")) end
		note("[PLAN001 D9] non touches : Map/Hub/Walls/GatePost_N, GatePost_S (+ Cap : piliers de la porte du hub), Entry/NightWall/Post_1, Post_2 (mur de nuit), SignPart des arches (transparents, lus par le code).")
		if WRITE and bk then
			local done = 0
			for _, c in ipairs(cible) do
				if not hasContractTag(c.part) then
					local pivotAvant = c.gate:GetPivot()
					recClone(bk, c.part)
					recCF(bk, c.gate, "WPIVOT")
					c.part:Destroy()
					c.gate.WorldPivot = pivotAvant -- le code lit GetPivot() de l'arche : on le fixe explicitement
					if (c.gate:GetPivot().Position - pivotAvant.Position).Magnitude > 0.01 then note(("[PLAN001 D9] ! pivot de %s a bouge."):format(rel(c.gate))) end
					done += 1
				end
			end
			closePoint("D9")
			note(("[PLAN001 D9] ECRIT : %d poteaux retires (clones dans %s), pivots des arches gardes."):format(done, bkName("D9")))
		end
	end
end

-- ================================================================ D7 : zone 2, retirer un tiers du petit decor
if SECTIONS.D7 then
	local bk, skip = openPoint("D7")
	if not skip then
		local z2 = MAP:FindFirstChild("Zone_2")
		if not z2 then note("[PLAN001 D7] ! Zone_2 absente.") else
			local function count(path)
				local f = resolve(z2, path)
				if not f then return 0, nil end
				local n = 0
				for _, d in ipairs(f:GetDescendants()) do if d:IsA("BasePart") then n += 1 end end
				return n, f
			end
			local total = 0
			for _, p in ipairs(PETIT_DECOR_Z2) do local n = count(p); total += n end
			local retire, cibles = 0, {}
			for _, p in ipairs(RETIRER_Z2) do
				local n, f = count(p)
				if not f then
					note(("[PLAN001 D7] ! introuvable : Zone_2/%s (rien a retirer)."):format(p))
				else
					local tg = hasContractTag(f)
					local mn, mx = union(visibleParts(f))
					local ctr = mn and (mn + mx) / 2 or f:GetPivot().Position
					note(("  a retirer : Zone_2/%s : %d pieces, centre (%.0f ; %.0f ; %.0f)%s"):format(p, n, ctr.X, ctr.Y, ctr.Z, tg and (" ! TAG " .. table.concat(Tags:GetTags(tg), ",")) or ""))
					if not tg then retire += n; cibles[#cibles + 1] = f end
				end
			end
			note(("[PLAN001 D7] petit decor de la zone 2 : %d pieces ; retire : %d (%.0f %%) dans %d groupes."):format(total, retire, total > 0 and 100 * retire / total or 0, #cibles))
			note("[PLAN001 D7] gardes : reperes (3 cabines K3, 2 tours K2, 2 rochers K7, tonneau-ancre-coffre, mat, rochers nord, 9 palmiers) ; petit decor garde : Grappe_01_A_N, 05_D_N (filet et bouees), 08_E_S, K8_N, K5_N, K1 x3.")
			if WRITE and bk then
				for _, f in ipairs(cibles) do recClone(bk, f); f:Destroy() end
				closePoint("D7")
				note(("[PLAN001 D7] ECRIT : %d groupes retires (clones dans %s)."):format(#cibles, bkName("D7")))
			end
		end
	end
end

-- ================================================================ D3 : panneaux des zones (ReqSignPoint)
if SECTIONS.D3 then
	local bk, skip = openPoint("D3")
	if not skip then
		local pts = {}
		for _, d in ipairs(MAP:GetDescendants()) do
			if d:IsA("Attachment") and d.Name == "ReqSignPoint" then pts[#pts + 1] = d end
		end
		table.sort(pts, function(a, b) return a.WorldPosition.X < b.WorldPosition.X end)
		local rad = math.rad(ANGLE_YAW)
		local plan = {}
		for _, att in ipairs(pts) do
			local store = att:FindFirstAncestorOfClass("Model")
			local w = att.WorldCFrame
			local look = Vector3.new(w.LookVector.X, 0, w.LookVector.Z)
			local nom = store and store.Name or att.Parent.Name
			if att:GetAttribute("Flat") == true then
				note(("  %s : point Flat (panneau couche) : non touche."):format(nom))
			elseif look.Magnitude < 1e-3 or not att.Parent:IsA("BasePart") then
				note(("  %s : ! point vertical ou parent sans CFrame : non touche."):format(nom))
			else
				look = look.Unit
				local nl = (look * math.cos(rad) + Vector3.new(-1, 0, 0) * math.sin(rad)).Unit
				local pos = w.Position
				local ny, sol = pos.Y, nil
				if ABAISSER_POINTS then
					local rp = rayParams({ store })
					local r = groundAt(pos.X, pos.Y + 3, pos.Z, rp)
					if r and r.Position.Y < 1.5 and pos.Y - r.Position.Y > 0.2 and pos.Y - r.Position.Y < 6 then
						ny = r.Position.Y + 0.02
						sol = r.Instance
					end
				end
				local ang = math.deg(math.acos(math.clamp(look:Dot(nl), -1, 1)))
				note(("  %s : look (%.2f ; %.2f) -> (%.2f ; %.2f) (%.0f deg), y %.2f -> %.2f%s"):format(nom, look.X, look.Z, nl.X, nl.Z, ang, pos.Y, ny, sol and (" (sol : " .. sol.Name .. ")") or " (hauteur gardee)"))
				plan[#plan + 1] = { att = att, nl = nl, newPos = Vector3.new(pos.X, ny, pos.Z) }
			end
		end
		note(("[PLAN001 D3] %d points ReqSignPoint trouves, %d a tourner de %d deg vers l'arrivee (x decroissant) et poser au sol."):format(#pts, #plan, ANGLE_YAW))
		note("[PLAN001 D3] qui les place : les points sont dans la carte (Attachment ReqSignPoint de chaque magasin) ; le panneau lui-meme est pose par le code (StoreReqSignController, SignPose.place) avec le LookVector du point. Rien d'autre a changer cote code pour l'angle.")
		if WRITE and bk then
			for _, p in ipairs(plan) do
				recCF(bk, p.att, "ATT")
				local world = CFrame.lookAt(p.newPos, p.newPos + p.nl)
				p.att.CFrame = p.att.Parent.CFrame:ToObjectSpace(world)
				local verif = p.att.WorldCFrame.LookVector:Dot(p.nl)
				if verif < 0.999 then note(("[PLAN001 D3] ! orientation de %s non conforme (%.4f)."):format(rel(p.att), verif)) end
			end
			closePoint("D3")
			note(("[PLAN001 D3] ECRIT : %d points (anciens CFrame dans %s)."):format(#plan, bkName("D3")))
		end
	end
end

-- ================================================================ D4 : classements du hub
if SECTIONS.D4 then
	local bk, skip = openPoint("D4")
	if not skip then
		local zf = resolve(MAP, "Hub/Zones")
		local boards = {}
		if zf then
			for _, m in ipairs(zf:GetChildren()) do
				if m:IsA("Model") and m.Name == "ENV_Hub_Leaderboard" then boards[#boards + 1] = m end
			end
		end
		note(("[PLAN001 D4] %d classements ENV_Hub_Leaderboard dans Map/Hub/Zones (tous dans la carte, aucun place par le code)."):format(#boards))
		local plans = {}
		for _, m in ipairs(boards) do
			local stat = tostring(m:GetAttribute("Stat"))
			local parts = {}
			for _, c in ipairs(m:GetChildren()) do if c:IsA("BasePart") then parts[#parts + 1] = c end end
			local legs, body = {}, {}
			for _, p in ipairs(parts) do
				if p.Name:match("^Leg") and math.abs(p.CFrame.UpVector.Y) > 0.99 then legs[#legs + 1] = p else body[#body + 1] = p end
			end
			if #legs == 0 or #body == 0 then
				note(("  %s : ! structure inattendue (%d pieds, %d autres) : non touche."):format(stat, #legs, #body))
			else
				local bMn = union(body)
				local legMn, legMx = union(legs)
				local B = bMn.Y -- bas du corps (Footer)
				local pv = m.WorldPivot
				local semaine = stat:match("^Weekly") ~= nil
				local xs = { 0 }
				if semaine then
					xs = {}
					local x = HEBDO_X_DEBUT
					while x <= HEBDO_X_FIN + 1e-6 do xs[#xs + 1] = x - pv.Position.X; x += HEBDO_PAS end
				end
				local choisi
				for _, dx in ipairs(xs) do
					-- sol sous les deux pieds
					local sol = -math.huge
					local okSol = true
					for _, lg in ipairs(legs) do
						-- rayon depuis le haut (y 60) : si le premier « sol » est le sommet du mur ou un arbre (>= 3), ce x est refuse et on essaie le suivant
						local r2 = groundAt(lg.Position.X + dx, 60, lg.Position.Z, rayParams({ m }))
						if r2 then sol = math.max(sol, r2.Position.Y) else okSol = false end
					end
					if okSol and sol < 3 then
						local newB = sol + PIED_CLEARANCE
						local dy = B - newB
						if dy > 0.01 then
							local items = {}
							for _, p in ipairs(body) do items[#items + 1] = { part = p, cf = p.CFrame + Vector3.new(dx, -dy, 0), size = p.Size } end
							for _, lg in ipairs(legs) do
								local top = lg.Position.Y + lg.Size.Y / 2 - dy
								local h = top - sol
								if h < 0.5 then h = 0.5 end
								items[#items + 1] = { part = lg, cf = CFrame.new(lg.Position.X + dx, sol + h / 2, lg.Position.Z) * (lg.CFrame - lg.CFrame.Position), size = Vector3.new(lg.Size.X, h, lg.Size.Z) }
							end
							local mn, mx = union((function() local t = {} for _, it in ipairs(items) do t[#t + 1] = { cf = it.cf, size = it.size } end return t end)())
							local op = OverlapParams.new()
							op.FilterType = Enum.RaycastFilterType.Exclude
							local ex = { m }
							for _, n in ipairs({ "LimitesInvisibles", "Bounds_Invisible" }) do local f = MAP:FindFirstChild(n); if f then ex[#ex + 1] = f end end
							op.FilterDescendantsInstances = ex
							local hits = workspace:GetPartBoundsInBox(CFrame.new((mn + mx) / 2), mx - mn, op)
							local bloc = {}
							for _, h in ipairs(hits) do
								local _, hTop = aabbOf(h.CFrame, h.Size)
								if h.Transparency < 0.95 and hTop.Y > sol + 0.6 then bloc[#bloc + 1] = h end
							end
							if #bloc == 0 then
								choisi = { dx = dx, dy = dy, sol = sol, items = items, mn = mn, mx = mx }
								break
							elseif dx == xs[1] then
								local noms = {}
								for i = 1, math.min(4, #bloc) do noms[#noms + 1] = rel(bloc[i]) end
								note(("  %s : a x %.1f, %d pieces genent (%s)%s"):format(stat, pv.Position.X + dx, #bloc, table.concat(noms, ", "), semaine and " : recherche plus loin du mur" or ""))
							end
						end
					end
				end
				if not choisi then
					note(("  %s : ! aucune place libre trouvee : a placer a la main."):format(stat))
				else
					note(("  %s : pivot (%.1f ; %.1f ; %.1f) -> (%.1f ; %.1f ; %.1f), corps descendu de %.1f (bas du pied de page %.1f -> %.1f), pieds raccourcis jusqu'au sol %.2f, emprise %.1f x %.1f x %.1f"):format(
						stat, pv.Position.X, pv.Position.Y, pv.Position.Z, pv.Position.X + choisi.dx, choisi.sol, pv.Position.Z, choisi.dy, B, B - choisi.dy, choisi.sol,
						choisi.mx.X - choisi.mn.X, choisi.mx.Y - choisi.mn.Y, choisi.mx.Z - choisi.mn.Z))
					plans[#plans + 1] = { model = m, c = choisi, pv = pv }
				end
			end
		end
		note(("[PLAN001 D4] %d classements a descendre ; Speed et Income restent contre le mur est (x 25,6), les deux de la semaine quittent le haut du mur ouest (y 43) pour le sol."):format(#plans))
		note("[PLAN001 D4] non touches : les deux ENV_Hub_LeaderboardStatue (statues du n 1, sur le haut du mur ouest a y 39, x -281, z +-44,5) : meme probleme d'acces, a decider.")
		if WRITE and bk then
			for _, pl in ipairs(plans) do
				recCF(bk, pl.model, "WPIVOT")
				for _, it in ipairs(pl.c.items) do
					recCF(bk, it.part, "CF")
					it.part.Size = it.size
					it.part.CFrame = it.cf
				end
				pl.model.WorldPivot = CFrame.new(pl.pv.Position.X + pl.c.dx, pl.c.sol, pl.pv.Position.Z) * (pl.pv - pl.pv.Position)
			end
			closePoint("D4")
			note(("[PLAN001 D4] ECRIT : %d classements (anciens CFrame / Size dans %s)."):format(#plans, bkName("D4")))
		end
	end
end

-- ================================================================ D6 : ce qui flotte
if SECTIONS.D6 then
	local bk, skip = openPoint("D6")
	if not skip then
		local aFaire = {} -- { kind="parts", parts=, dy= } ou { kind="model", model=, dy= }
		-- (a) groupes nommes
		for _, e in ipairs(REPOSER_NOMME) do
			local f = resolve(MAP, e.dossier)
			if not f then
				note(("[PLAN001 D6] ! dossier introuvable : Map/%s"):format(e.dossier))
			else
				local ps = {}
				for _, c in ipairs(f:GetChildren()) do
					if c:IsA("BasePart") and (c.Name:match("^([^_]+)_") or c.Name) == e.prefixe then ps[#ps + 1] = c end
				end
				if #ps == 0 then
					note(("[PLAN001 D6] ! aucune piece %s_ dans Map/%s"):format(e.prefixe, e.dossier))
				else
					local mn, mx = union(ps)
					local rp = rayParams(ps)
					local cx, cz = (mn.X + mx.X) / 2, (mn.Z + mx.Z) / 2
					local r = groundAt(cx, mn.Y + 0.3, cz, rp)
					if not r or r.Position.Y >= 1.5 then
						note(("  %s_ (%d pieces) : ! pas de sol sous le groupe : non touche (bas %.2f)."):format(e.prefixe, #ps, mn.Y))
					else
						local dy = r.Position.Y - mn.Y
						note(("  %s_ dans Map/%s : %d pieces, bas %.2f, sol %.2f (%s) : descendre de %.2f ; hauteur du groupe %.1f. Il n'y a pas de boule du bas : le groupe reposera sur sa boule du milieu."):format(
							e.prefixe, e.dossier, #ps, mn.Y, r.Position.Y, r.Instance.Name, -dy, mx.Y - mn.Y))
						if math.abs(dy) > GAP_MIN and math.abs(dy) <= 12 then aFaire[#aFaire + 1] = { kind = "parts", parts = ps, dy = dy, nom = e.prefixe } end
					end
				end
			end
		end
		-- (b) personnages a Humanoid (temoins des zones) ; le hub : liste seulement
		local function persos(root, apply)
			for _, d in ipairs(root:GetDescendants()) do
				if d:IsA("Humanoid") and d.Parent:IsA("Model") then
					local m = d.Parent
					local feet = {}
					for _, p in ipairs(m:GetChildren()) do
						if p:IsA("BasePart") and (p.Name:match("Foot$")) then feet[#feet + 1] = p end
					end
					if #feet == 0 then for _, p in ipairs(m:GetChildren()) do if p:IsA("BasePart") then feet[#feet + 1] = p end end end
					local rp = rayParams({ m })
					local gapMin, solY
					for _, p in ipairs(feet) do
						local mn = aabbOf(p.CFrame, p.Size)
						local r = groundAt(p.Position.X, mn.Y + 0.3, p.Position.Z, rp)
						if r and r.Position.Y < 1.5 then
							local g = mn.Y - r.Position.Y
							if not gapMin or g < gapMin then gapMin, solY = g, r.Position.Y end
						end
					end
					if not gapMin then
						note(("  perso %s : ! pas de sol sous les pieds, non touche."):format(rel(m)))
					elseif gapMin > GAP_MIN and gapMin <= 15 then
						note(("  perso %s : flotte de %.2f (sol %.2f)%s"):format(rel(m), gapMin, solY, apply and " : a reposer" or " (hub : liste seulement)"))
						if apply and PERSONNAGES_APPLY then aFaire[#aFaire + 1] = { kind = "model", model = m, dy = -gapMin } end
					elseif gapMin > 15 then
						note(("  perso %s : ! %.1f au-dessus du sol : suspect, non touche."):format(rel(m), gapMin))
					end
				end
			end
		end
		for n = 1, 6 do local z = MAP:FindFirstChild("Zone_" .. n); if z then persos(z, true) end end
		local hub = MAP:FindFirstChild("Hub"); if hub then persos(hub, false) end
		-- (c) balayage des zones : groupes de decor dont le bas ne repose sur rien
		local SKIP = { Sol = 1, Sol_Greybox = 1, Sol_Z2 = 1, Neighborhood_Ground = 1, Chaussee_Marquage = 1, Transition = 1, Fond = 1, Skyline = 1, Ciel = 1, MurDeVille = 1,
			WitnessPaths = 1, Trajets = 1, Rondes_Nuit = 1, Witnesses = 1, Figurants = 1, Navires = 1, Bounds = 1, Z3_NeigeFX = 1, Z4_Ambiance = 1, Z4_Relief = 1, Z3_Symboles = 1,
			Collision_Coque = 1, Interieur = 1, Interior = 1, Interieurs = 1, Z3_Interieurs = 1, Sol_Rides = 1, Amorce_Port = 1 }
		local candidats, suspects, scanned = {}, {}, 0
		local function unite(parts, nom, parent)
			if #parts == 0 or #parts > 400 then return end
			for _, p in ipairs(parts) do if #Tags:GetTags(p) > 0 then return end end
			scanned += 1
			local vis = {}
			for _, p in ipairs(parts) do if p.Transparency < 0.99 then vis[#vis + 1] = p end end
			if #vis == 0 then return end
			local mn, mx = union(vis)
			local rp = rayParams(parts)
			local samples = { Vector3.new((mn.X + mx.X) / 2, 0, (mn.Z + mx.Z) / 2) }
			for _, fx in ipairs({ 0.3, 0.7 }) do for _, fz in ipairs({ 0.3, 0.7 }) do
				samples[#samples + 1] = Vector3.new(mn.X + (mx.X - mn.X) * fx, 0, mn.Z + (mx.Z - mn.Z) * fz)
			end end
			local gaps, n = nil, 0
			for _, s in ipairs(samples) do
				local r = groundAt(s.X, mn.Y + 0.3, s.Z, rp)
				if r and r.Position.Y < 1.5 then
					n += 1
					local g = mn.Y - r.Position.Y
					if not gaps or g < gaps then gaps = g end
				end
			end
			if n >= 3 and gaps and gaps > GAP_MIN then
				-- tient-il a quelque chose ? (une piece voisine qui touche sa boite)
				local op = OverlapParams.new()
				op.FilterType = Enum.RaycastFilterType.Exclude
				local ex = { }
				for _, p in ipairs(parts) do ex[#ex + 1] = p end
				for _, nme in ipairs({ "LimitesInvisibles", "Bounds_Invisible" }) do local f = MAP:FindFirstChild(nme); if f then ex[#ex + 1] = f end end
				op.FilterDescendantsInstances = ex
				local size = (mx - mn) + Vector3.new(0.5, 0.5, 0.5)
				local touch = {}
				for _, h in ipairs(workspace:GetPartBoundsInBox(CFrame.new((mn + mx) / 2), size, op)) do
					if h.Transparency < 0.95 then touch[#touch + 1] = h end
				end
				local row = { nom = nom, parent = parent, parts = parts, gap = gaps, mn = mn, mx = mx, tient = #touch > 0 and rel(touch[1]) or nil }
				if gaps > GAP_MAX then suspects[#suspects + 1] = row
				elseif not row.tient then candidats[#candidats + 1] = row end
			end
		end
		local function visite(inst)
			for _, c in ipairs(inst:GetChildren()) do
				if SKIP[c.Name] or c.Name:match("^STORE_") or c.Name:match("^FX_") then
					-- saute
				elseif c:IsA("Model") then
					if not c:FindFirstChildWhichIsA("Humanoid", true) then
						local ps = {}
						for _, d in ipairs(c:GetDescendants()) do if d:IsA("BasePart") then ps[#ps + 1] = d end end
						unite(ps, c.Name, c)
					end
				elseif c:IsA("Folder") then
					local groupes = {}
					for _, d in ipairs(c:GetChildren()) do
						if d:IsA("BasePart") then
							local pre = d.Name:match("^([^_]+)_") or d.Name
							groupes[pre] = groupes[pre] or {}
							table.insert(groupes[pre], d)
						end
					end
					for pre, ps in pairs(groupes) do unite(ps, pre .. "_", c) end
					visite(c)
				end
			end
		end
		for n = 1, 6 do local z = MAP:FindFirstChild("Zone_" .. n); if z then visite(z) end end
		table.sort(candidats, function(a, b) return a.gap > b.gap end)
		note(("[PLAN001 D6] balayage des zones : %d groupes mesures ; %d candidats qui flottent (de %.1f a %d studs, rien ne les touche) ; %d suspects (plus de %d studs ou tenus) :"):format(scanned, #candidats, GAP_MIN, GAP_MAX, #suspects, GAP_MAX))
		for i, c in ipairs(candidats) do
			if i <= 60 then
				note(("  candidat %s dans %s : %d pieces, flotte de %.2f, emprise %.1f x %.1f x %.1f a (%.0f ; %.0f ; %.0f)"):format(c.nom, rel(c.parent), #c.parts, c.gap, c.mx.X - c.mn.X, c.mx.Y - c.mn.Y, c.mx.Z - c.mn.Z, (c.mn.X + c.mx.X) / 2, c.mn.Y, (c.mn.Z + c.mx.Z) / 2))
			end
		end
		table.sort(suspects, function(a, b) return a.gap < b.gap end)
		for i, c in ipairs(suspects) do
			if i <= 25 then note(("  suspect %s dans %s : %d pieces, a %.1f au-dessus du sol (non touche)"):format(c.nom, rel(c.parent), #c.parts, c.gap)) end
		end
		if GENERIC_APPLY then
			for _, c in ipairs(candidats) do aFaire[#aFaire + 1] = { kind = "parts", parts = c.parts, dy = -c.gap, nom = c.nom } end
		end
		local nObj = 0
		for _, a in ipairs(aFaire) do nObj += 1 end
		note(("[PLAN001 D6] %d reposes prevus (GENERIC_APPLY = %s : %d candidats du balayage %s)."):format(nObj, tostring(GENERIC_APPLY), #candidats, GENERIC_APPLY and "inclus" or "listes seulement"))
		if WRITE and bk then
			for _, a in ipairs(aFaire) do
				if a.kind == "parts" then
					for _, p in ipairs(a.parts) do recCF(bk, p, "CF"); p.CFrame = p.CFrame + Vector3.new(0, a.dy, 0) end
				else
					recCF(bk, a.model, "MPIVOT")
					a.model:PivotTo(a.model:GetPivot() + Vector3.new(0, a.dy, 0))
				end
			end
			closePoint("D6")
			note(("[PLAN001 D6] ECRIT : %d objets reposes (anciens CFrame dans %s)."):format(nObj, bkName("D6")))
		end
	end
end

-- ================================================================ D8 : trop gros (soucoupe du UfoMart) + balayage
if SECTIONS.D8 then
	local bk, skip = openPoint("D8")
	if not skip then
		local plan = nil
		local z5 = MAP:FindFirstChild("Zone_5")
		local store = z5 and z5:FindFirstChild("STORE_Z5_UfoMart")
		local roof = store and store:FindFirstChild("Roof")
		local win = store and store:FindFirstChild("Window")
		if not (roof and win) then
			note("[PLAN001 D8] ! STORE_Z5_UfoMart/Roof ou Window introuvable : rien pour la soucoupe.")
		else
			local sauc, pil = {}, {}
			for _, c in ipairs(roof:GetChildren()) do
				if c:IsA("BasePart") then
					if c.Name:match("^Soucoupe_") then sauc[#sauc + 1] = c elseif c.Name == "Pilier" then pil[#pil + 1] = c end
				end
			end
			local haut = roof:FindFirstChild("Soucoupe_Coque_Haut")
			local dalle = roof:FindFirstChild("Toit_Dalle")
			if not haut then
				note("[PLAN001 D8] ! Soucoupe_Coque_Haut introuvable.")
			else
				local unit = {}
				for _, p in ipairs(sauc) do unit[#unit + 1] = p end
				for _, p in ipairs(pil) do unit[#unit + 1] = p end
				local sgn = win.Position.Z >= 0 and 1 or -1
				local pMn = union(#pil > 0 and pil or sauc)
				local O = Vector3.new(haut.Position.X, pMn.Y, haut.Position.Z)
				local items = {}
				for _, p in ipairs(unit) do
					local np = O + (p.Position - O) * K_UFO
					items[#items + 1] = { part = p, cf = CFrame.new(np) * (p.CFrame - p.Position), size = p.Size * K_UFO }
				end
				-- recul : le bord avant (cote rue) reste a SETBACK studs derriere le plan de la vitre
				-- d = sgn * z : distance a l'axe de la rue, qui croit en s'eloignant de la rue
				local function dRange(its)
					local lo, hi = math.huge, -math.huge
					for _, it in ipairs(its) do
						local a, b = aabbOf(it.cf, it.size)
						local d1, d2 = sgn * a.Z, sgn * b.Z
						lo = math.min(lo, d1, d2)
						hi = math.max(hi, d1, d2)
					end
					return lo, hi
				end
				local dW = sgn * win.Position.Z
				local avantLo = dRange((function() local t = {} for _, p in ipairs(unit) do t[#t + 1] = { cf = p.CFrame, size = p.Size } end return t end)())
				local lo, hi = dRange(items)
				local shift = math.max(0, dW + SETBACK - lo)
				if dalle then
					local _, dalleHi = dRange({ { cf = dalle.CFrame, size = dalle.Size } })
					if hi + shift > dalleHi - 1 then
						note(("[PLAN001 D8] ! la soucoupe reculee depasse la dalle du toit (%.1f > %.1f) : recul limite."):format(hi + shift, dalleHi - 1))
						shift = math.max(0, dalleHi - 1 - hi)
					end
				end
				if shift > 0 then
					for _, it in ipairs(items) do it.cf = it.cf + Vector3.new(0, 0, sgn * shift) end
				end
				local oldMn, oldMx = union(sauc)
				local newItems = {}
				for _, it in ipairs(items) do if it.part.Name:match("^Soucoupe_") then newItems[#newItems + 1] = { cf = it.cf, size = it.size } end end
				local nMn, nMx = union(newItems)
				note(("  soucoupe (%d pieces + %d piliers) : diametre %.1f -> %.1f, hauteur %.1f -> %.1f, bord avant a %.1f de la vitre (avant : %.1f), recul %.1f"):format(
					#sauc, #pil, oldMx.X - oldMn.X, nMx.X - nMn.X, oldMx.Y - oldMn.Y, nMx.Y - nMn.Y, (dRange(items)) - dW, avantLo - dW, shift))
				local lights = {}
				for _, p in ipairs(unit) do for _, l in ipairs(p:GetChildren()) do if l:IsA("PointLight") or l:IsA("SpotLight") then lights[#lights + 1] = l end end end
				note(("[PLAN001 D8] soucoupe du UfoMart (zone 5, magasin au nord) : reduite de %.0f %%, %d lumieres (Range x %.2f) ; centre reste sur le toit, piliers suivent ; Window, Door, Bounds, SignPart intacts."):format((1 - K_UFO) * 100, #lights, K_UFO))
				plan = { items = items, lights = lights }
			end
		end
		-- balayage « gros » (liste seulement)
		local SKIPG = { Sol = 1, Sol_Greybox = 1, Sol_Z2 = 1, Neighborhood_Ground = 1, Chaussee_Marquage = 1, Transition = 1, Fond = 1, Skyline = 1, Ciel = 1, MurDeVille = 1, Navires = 1,
			WitnessPaths = 1, Trajets = 1, Rondes_Nuit = 1, Witnesses = 1, Figurants = 1, Collision_Coque = 1, Interieur = 1, Interior = 1, Z3_Interieurs = 1, Sol_Rides = 1, Bounds = 1 }
		local gros = {}
		local function mesure(ps, nom, parent)
			local vis = {}
			for _, p in ipairs(ps) do if p.Transparency < 0.99 then vis[#vis + 1] = p end end
			if #vis == 0 then return end
			local mn, mx = union(vis)
			local sx, sy, sz = mx.X - mn.X, mx.Y - mn.Y, mx.Z - mn.Z
			if math.max(sx, sz) > GROS_EMPRISE or sy > GROS_HAUTEUR then
				gros[#gros + 1] = { nom = nom, parent = parent, n = #vis, sx = sx, sy = sy, sz = sz, cx = (mn.X + mx.X) / 2, cz = (mn.Z + mx.Z) / 2, vol = sx * sy * sz }
			end
		end
		local function visiteG(inst, dansStore)
			for _, c in ipairs(inst:GetChildren()) do
				if SKIPG[c.Name] then
					-- saute
				elseif c.Name:match("^STORE_") then
					for _, sub in ipairs({ "Roof", "Facade" }) do
						local f = c:FindFirstChild(sub)
						if f then
							local groupes = {}
							for _, d in ipairs(f:GetChildren()) do
								if d:IsA("BasePart") then
									local pre = d.Name:match("^([^_]+)_") or d.Name
									groupes[pre] = groupes[pre] or {}
									table.insert(groupes[pre], d)
								end
							end
							for pre, ps in pairs(groupes) do mesure(ps, pre .. "_", f) end
						end
					end
				elseif c:IsA("Model") then
					if not c:FindFirstChildWhichIsA("Humanoid", true) then
						local ps = {}
						for _, d in ipairs(c:GetDescendants()) do if d:IsA("BasePart") then ps[#ps + 1] = d end end
						if #ps <= 600 then mesure(ps, c.Name, c.Parent) end
					end
				elseif c:IsA("Folder") then
					local groupes = {}
					for _, d in ipairs(c:GetChildren()) do
						if d:IsA("BasePart") then
							local pre = d.Name:match("^([^_]+)_") or d.Name
							groupes[pre] = groupes[pre] or {}
							table.insert(groupes[pre], d)
						end
					end
					for pre, ps in pairs(groupes) do mesure(ps, pre .. "_", c) end
					visiteG(c)
				end
			end
		end
		for n = 1, 6 do local z = MAP:FindFirstChild("Zone_" .. n); if z then visiteG(z) end end
		table.sort(gros, function(a, b) return a.vol > b.vol end)
		note(("[PLAN001 D8] balayage « gros » (emprise > %d ou hauteur > %d, perso = 5, vitrine 46 x 20) : %d groupes, les 40 plus gros (liste, rien n'est change) :"):format(GROS_EMPRISE, GROS_HAUTEUR, #gros))
		for i, g in ipairs(gros) do
			if i <= 40 then note(("  %s dans %s : %d pieces, %.0f x %.0f x %.0f a x %.0f z %.0f"):format(g.nom, rel(g.parent), g.n, g.sx, g.sy, g.sz, g.cx, g.cz)) end
		end
		if WRITE and bk and plan then
			for _, it in ipairs(plan.items) do
				recCF(bk, it.part, "CF")
				it.part.Size = it.size
				it.part.CFrame = it.cf
			end
			for _, l in ipairs(plan.lights) do recCF(bk, l, "RANGE"); l.Range = l.Range * K_UFO end
			closePoint("D8")
			note(("[PLAN001 D8] ECRIT : soucoupe reduite (%d pieces, anciens Size / CFrame dans %s)."):format(#plan.items, bkName("D8")))
		end
	end
end

if WRITE then CHS:SetWaypoint("PLAN001 fin") end
if WRITE then
	note("[PLAN001] a faire ensuite : zfight_check.luau (D6, D8), ContractChecker en Edit (require(...).Start()), save_place, ligne du journal de Studio, captures (voir MAP-036, section PLAN-001 carte).")
else
	note("[PLAN001] DRY_RUN fini : lire les lignes « ! », puis DRY_RUN = false pour ecrire (un point a la fois possible avec SECTIONS).")
end
return fin()
