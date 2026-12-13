--!nocheck
-- 13/12 (suite plan v2) : etape 6b ajoutee (recalage du WorldPivot des modeles : portes de zone, magasins, decor) et son controle ; rien d autre ne change.
-- MAP-036 PLAN V2 (13/12) : RETRECIR LA MAP AVEC LES VITRINES AU BORD DE LA ROUTE. Remplace map036_retrecir.luau (homothetie seule) : meme K = 0,6 sur x, mais la rue ne s'elargit plus
-- en trottoirs. Regle de Clement : « on ne va plus plus a gauche et a droite que la route, la vitrine au niveau des traits rouges » = la face de la vitre est a |z| = 64 (bord de la chaussee de 128).
-- La chaussee GARDE ses 128 : la porte du hub (129) colle deja, plus d'elargissement du hub ni du NightWall.
-- Transformation (centre P = (30,4 ; 0,45 ; 0), ZF = plan de facade mesure sur les vitres, ZB = 64) :
--   x' = Tx(x) = 30,4 + K (x - 30,4)     y' = 0,45 + K (y - 0,45) (pour tout ce qui est derriere la facade)
--   |z| <= 64 (chaussee)                : inchange
--   64 < |z| <= ZF (le trottoir de 56)   : ecrase en |z| = 64 (aucune piece n'y reste)
--   |z| > ZF (magasins et derriere)      : |z|' = 64 + K (|z| - ZF), tout ce qui est dans un NPCStore ou derriere la facade garde exactement l'homothetie K
-- Classement de chaque piece (hors PNJ) par son etendue en |z| (boite alignee sur les axes ; sinon sa boite englobante) :
--   MAGASIN  descendante d'un NPCStore : homothetie K sur les 3 axes (z lineaire, meme devant la facade : auvents, enseignes)
--   DERRIERE tout entiere au-dela de ZF - 0,5 : meme homothetie K
--   CHAUSSEE tout entiere a |z| <= 64,5 : z et y gardes ; x : etendue > 16 -> bornes reduites par Tx (sols, bandes), sinon centre seulement (petits decors gardent leur taille)
--   TROTTOIR tout entiere entre 63,5 et ZF + 0,5, hors magasin : deux cas (13/12, decision du Chef : les coques et façades des immeubles ne disparaissent pas)
--     * BORD  = façade ou saillie d'immeuble (Coque*, Voisin*, Facade*, Immeuble*, Maison*, Toit*, Auvent*, Enseigne*, Frise*, Portique*, MurDeVille ; ou piece a moins de 16 de la façade qui est haute (>= 9) ou en hauteur (bas >= 4)) :
--       ramenee contre la façade comme DERRIERE (homothetie K, |z|' = 64 + K (|z| - ZF)), donc la rue garde un mur continu ;
--     * TROTTOIR = mobilier et sol de trottoir (nom d'un ancetre ou de la piece contenant lamp, etal, banc, fanion, terrasse, caddie, sapin, poubelle, abribus, guirlande, patinoire, mobilier, arbre, cone, chantier, amphore, grappe, congere, trace, berge, dalle, marche ; ou tout ce qui n'est pas BORD) :
--       RANGEE dans la sauvegarde (clone) puis supprimee de la carte.
--     Piece taguee dans la bande (NightPatrol...) : jamais supprimee, deplacee par script a |z| = 60 (x applique par Tx), tag et nom intacts.
--     Piece de la chaussee ou a cheval qui entrerait dans le degagement de 7,2 devant une vitre (taille max <= 30, non taguee) : rangee aussi (listee).
--   A CHEVAL (sol qui traverse chaussee, trottoir, facade) : bornes en z par la fonction ci-dessus, x par Tx, y homothetie si elle va jusqu'au-dela de la facade
--   piece tournee (non alignee) : chaussee/cheval = translation en x seulement (listee) ; magasin/derriere = position homothetique + taille x K
-- Les PNJ (modeles avec Humanoid) : position seulement (x Tx, z fonction ci-dessus), taille jamais ; lumieres, emetteurs, faisceaux, textures, Attachment, SurfaceGui : mis a l'echelle seulement
-- sous les pieces MAGASIN et DERRIERE (les autres gardent leur taille). Attributs en position absolue (ShutterClosedPivot, Map032_Avant, OrigX, Map033_OrigX, Map014_dx) comme la v1.
-- Plancher d'epaisseur 0,05 (decision du Chef 13/12) : une dimension qui passerait sous 0,05 est ramenee a 0,05 ; une piece deja plus fine garde sa taille.
-- Ne touche JAMAIS Map/Hub, Map/Entry (NightWall x 27), Lighting, src, scripts, Map/Bounds_Invisible (a refaire par tools/clement/map/bounds_invisible.luau). Aucun nom, aucun tag, aucun enfant du contrat.
-- Map/LimitesInvisibles : murs remappes par leur centre (epaisseur <= 12 gardee), a relire apres bounds_invisible.luau.
-- DRY_RUN = true par defaut : classement, pieces rangees (par groupe), pieces taguees dans le trottoir, pieces qui boucheraient le degagement devant une vitre apres coup (7,2), rayons AVANT. AUCUNE ecriture.
-- Ecriture : DRY_RUN = false ET ALLOW_WRITE = true. Sauvegarde : ServerStorage/MapBackups/<DATE>_map036_avant (clones sans tags, attribut Map036_Tags). Retour : MODE = "RESTAURER".
-- Garde : DEV (place 131580149465482) ou LAB (univers 10779757060), Edit seulement.
local DRY_RUN = true
local ALLOW_WRITE = false
local MODE = "RETRECIR" -- ou "RESTAURER"
local K = 0.6
local PX, PY = 30.4, 0.45
local ZB = 64 -- bord de la chaussee : la face de la vitre y arrive
local ZF = 119.5 -- plan de facade AVANT (face avant des vitres, mesuree : fenetre a 119,895, epaisseur 0,9) ; le script reporte la valeur mesuree de chaque vitrine
local CLEAR = 12 * K -- degagement devant une vitre apres K (7,2)
local DATE = "2026-12-13"
local DEV_PLACE_ID = 131580149465482
local LAB_UNIVERSE_ID = 10779757060
local EPAISSEUR_MIN = 0.05
local LONG = 16 -- sur la chaussee, une etendue en x > 16 est reduite par Tx, sinon la piece garde sa taille
local THIN = 12
local STOP_TINY = 750 -- 13/12 (Chef de projet) : la relance compte 680 pièces au plancher 0,05, surtout des vitres, des arcs, des tableaux, des lames et des cadrans fins (zones 1 et 2) ; 0,05 est sans effet visible pour elles. Le reste du DRY_RUN est bon.
local ABS_VEC = { ShutterClosedPivot = true, Map032_Avant = true }
local ABS_X = { OrigX = true, Map033_OrigX = true }
local SCALE_NUM = { Map014_dx = true }

local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
local function f1(x) return string.format("%.1f", x) end
local function f2(x) return string.format("%.2f", x) end
local Tags = game:GetService("CollectionService")
local SSv = game:GetService("ServerStorage")
local CHS = game:GetService("ChangeHistoryService")

if game.PlaceId ~= DEV_PLACE_ID and game.GameId ~= LAB_UNIVERSE_ID then note("[MAP036v2] ARRET : ni le DEV ni le LAB, rien touche."); return fin() end
if game:GetService("RunService"):IsRunning() then note("[MAP036v2] ARRET : Play en cours, Edit seulement."); return fin() end
local mapF = workspace:FindFirstChild("Map")
local greyF = workspace:FindFirstChild("Greybox")
local corr = greyF and greyF:FindFirstChild("Corridor")
if not mapF or not corr then note("[MAP036v2] ARRET : Map ou Greybox/Corridor absent."); return fin() end
local WRITE = (not DRY_RUN) and ALLOW_WRITE and MODE == "RETRECIR"
note(("[MAP036v2] %s K=%.2f, vitrine a |z| = %d : %s"):format(MODE, K, ZB, MODE == "RESTAURER" and "RESTAURATION" or (WRITE and "ECRITURE" or "DRY_RUN (rien n'est ecrit)")))

-- ---------------------------------------------------------------- RESTAURER
local MB = SSv:FindFirstChild("MapBackups")
local BK_NAME = DATE .. "_map036_avant"
local function pathOf(key)
	local cur = workspace
	for seg in key:gmatch("[^/]+") do cur = cur and cur:FindFirstChild(seg) end
	return cur
end
if MODE == "RESTAURER" then
	local bk = MB and MB:FindFirstChild(BK_NAME)
	if not bk then note("ARRET : sauvegarde " .. BK_NAME .. " absente."); return fin() end
	local n = 0
	for _, c in bk:GetChildren() do
		local key = c:GetAttribute("Map036_Src")
		local cur = key and pathOf(key)
		local parent = cur and cur.Parent
		if parent then
			note(("restaure %s (%d descendants)"):format(key, #c:GetDescendants()))
			if not DRY_RUN and ALLOW_WRITE then
				local nm = cur.Name
				local back = c:Clone()
				back.Name = nm
				local function retag(d) local t = d:GetAttribute("Map036_Tags"); if t then for tg in t:gmatch("[^,]+") do Tags:AddTag(d, tg) end d:SetAttribute("Map036_Tags", nil) end end
				retag(back)
				for _, d in back:GetDescendants() do retag(d) end
				back:SetAttribute("Map036_Src", nil)
				cur:Destroy()
				back.Parent = parent
				n += 1
			end
		else
			note("! " .. tostring(key) .. " : cible introuvable")
		end
	end
	note(("[MAP036v2] RESTAURER %s : %d dossiers remis. Puis bounds_invisible.luau, save_place, journal."):format((DRY_RUN or not ALLOW_WRITE) and "(simulation)" or "fait", n))
	return fin()
end

-- ---------------------------------------------------------------- fonctions de la transformation
local function Tx(x) return PX + (x - PX) * K end
local function Ty(y) return PY + (y - PY) * K end
local function sg(z) return z >= 0 and 1 or -1 end
local function zm(az) if az <= ZB then return az elseif az <= ZF then return ZB end return ZB + K * (az - ZF) end -- non-magasin
local function zl(az) return ZB + K * (az - ZF) end -- magasin et derriere : homothetie
local function Zs(z, lin) local a = math.abs(z); return sg(z) * (lin and zl(a) or zm(a)) end
local function Pmap(v) return Vector3.new(Tx(v.X), Ty(v.Y), Zs(v.Z, true)) end
local function bx(p)
	local c, s = p.CFrame, p.Size
	local r, u, l = c.RightVector, c.UpVector, c.LookVector
	local hx = (math.abs(r.X) * s.X + math.abs(u.X) * s.Y + math.abs(l.X) * s.Z) / 2
	local hz = (math.abs(r.Z) * s.X + math.abs(u.Z) * s.Y + math.abs(l.Z) * s.Z) / 2
	return c.Position.X - hx, c.Position.X + hx, c.Position.Z - hz, c.Position.Z + hz
end
local function nsK(ns)
	local kp = {}
	for _, k in ns.Keypoints do kp[#kp + 1] = NumberSequenceKeypoint.new(k.Time, k.Value * K, k.Envelope * K) end
	return NumberSequence.new(kp)
end
local function comp(s, i) return i == 1 and s.X or (i == 2 and s.Y or s.Z) end
local function alignInfo(p) -- axe monde -> axe local, ou nil si la piece est tournee
	local c = p.CFrame
	local vecs = { c.RightVector, c.UpVector, c.LookVector }
	local map = {}
	for w = 1, 3 do
		local found
		for i = 1, 3 do
			local v = vecs[i]
			local d = w == 1 and v.X or (w == 2 and v.Y or v.Z)
			if math.abs(d) > 0.999 then found = i end
		end
		if not found then return nil end
		map[w] = found
	end
	if map[1] == map[2] or map[1] == map[3] or map[2] == map[3] then return nil end
	return map
end
local function fl(old, new) if new >= EPAISSEUR_MIN then return new end return math.min(old, EPAISSEUR_MIN) end

-- ---------------------------------------------------------------- 1. inventaire et classement
local roots = {}
for k = 1, 6 do
	local z = mapF:FindFirstChild("Zone_" .. k)
	if z then roots[#roots + 1] = { inst = z, key = "Map/Zone_" .. k } end
	local g = corr:FindFirstChild("Zone_" .. k)
	if g then roots[#roots + 1] = { inst = g, key = "Greybox/Corridor/Zone_" .. k } end
end
local lim = mapF:FindFirstChild("LimitesInvisibles")
local stores = {}
for _, m in Tags:GetTagged("NPCStore") do if m:IsDescendantOf(mapF) then stores[#stores + 1] = m end end
table.sort(stores, function(a, b) return a:GetFullName() < b:GetFullName() end)
local inStoreSet = {}
for _, m in stores do for _, d in m:GetDescendants() do inStoreSet[d] = true end end
local npc = {}
for _, r in roots do for _, d in r.inst:GetDescendants() do if d:IsA("Humanoid") and d.Parent then npc[d.Parent] = true end end end
local function inNPC(inst) local p = inst; while p and p ~= workspace do if npc[p] then return true end p = p.Parent end return false end

local function groupOf(p, rootInst) -- groupe de rapport : Zone_k/enfant direct
	local q = p
	while q.Parent and q.Parent ~= rootInst do q = q.Parent end
	return rootInst.Name .. "/" .. q.Name
end

local L = { parts = {}, npcs = {}, att = {}, lights = {}, emit = {}, beams = {}, tex = {}, sgui = {}, attrDone = {}, attrOther = {}, tiny = {}, floored = {} }
local mode = {} -- piece -> "MAGASIN" | "DERRIERE" | "CHAUSSEE" | "TROTTOIR" | "CHEVAL" | "TROTTOIR_TAGUE"
local counts = { MAGASIN = 0, DERRIERE = 0, BORD = 0, CHAUSSEE = 0, TROTTOIR = 0, CHEVAL = 0, TROTTOIR_TAGUE = 0, TOURNEE = 0 }
local stripGroups, keptGroups, taggedStrip, rotated = {}, {}, {}, {}
local FURN = { "lamp", "etal", "banc", "fanion", "terrasse", "caddie", "sapin", "poubelle", "abribus", "guirlande", "patinoire", "mobilier", "arbre", "tree", "bush", "cone", "chantier", "amphore", "grappe", "congere", "trace", "berge", "dalle", "marche" }
local FACADE = { "coque", "voisin", "facade", "immeuble", "maison", "toit", "murdeville", "flanc", "auvent", "enseigne", "frise", "portique", "ufomart", "lab51" }
local function hasAny(str, list) for _, w in list do if str:find(w, 1, true) then return true end end return false end
local function chainOf(p, rootInst) -- noms de la piece et de ses ancetres jusqu'au dossier de zone, en minuscules, sans accents utiles
	local t, q = {}, p
	while q and q ~= rootInst and q ~= workspace do t[#t + 1] = q.Name:lower(); q = q.Parent end
	return table.concat(t, "/")
end
for m in npc do L.npcs[#L.npcs + 1] = m end
local function classify(p, rootInst)
	if inStoreSet[p] then return "MAGASIN" end
	local _, _, z0, z1 = bx(p)
	local az0 = (z0 <= 0 and z1 >= 0) and 0 or math.min(math.abs(z0), math.abs(z1))
	local az1 = math.max(math.abs(z0), math.abs(z1))
	if az1 <= ZB + 0.5 then return "CHAUSSEE" end
	if az0 >= ZB - 0.5 and az1 <= ZF + 0.5 then
		if #Tags:GetTags(p) > 0 or p:FindFirstChildWhichIsA("ProximityPrompt") then return "TROTTOIR_TAGUE" end
		local chain = chainOf(p, rootInst)
		if hasAny(chain, FURN) then return "TROTTOIR" end
		local ymin, ymax = p.Position.Y - p.Size.Y / 2, p.Position.Y + p.Size.Y / 2
		if hasAny(chain, FACADE) or (az0 >= ZF - 16 and (ymin >= 4 or ymax - ymin >= 9)) then return "BORD" end
		return "TROTTOIR"
	end
	if az0 >= ZF - 0.5 then return "DERRIERE" end
	return "CHEVAL"
end
for _, r in roots do
	local function visit(d)
		if d:IsA("BasePart") then
			if not inNPC(d) then
				L.parts[#L.parts + 1] = d
				local md = classify(d, r.inst)
				mode[d] = md
				counts[md] += 1
				if md == "TROTTOIR" then local g = groupOf(d, r.inst); stripGroups[g] = (stripGroups[g] or 0) + 1 end
				if md == "BORD" then local g = groupOf(d, r.inst); keptGroups[g] = (keptGroups[g] or 0) + 1 end
				if md == "TROTTOIR_TAGUE" then taggedStrip[#taggedStrip + 1] = d:GetFullName():gsub("^Workspace%.", "") .. " [" .. table.concat(Tags:GetTags(d), ",") .. "]" end
				if not alignInfo(d) and md ~= "TROTTOIR" then counts.TOURNEE += 1; if #rotated < 6 then rotated[#rotated + 1] = d.Name .. " (" .. md .. ")" end end
				local s = d.Size
				if math.min(s.X, s.Y, s.Z) < EPAISSEUR_MIN then L.tiny[#L.tiny + 1] = d
				elseif (md == "MAGASIN" or md == "DERRIERE" or md == "BORD") and math.min(s.X, s.Y, s.Z) * K < EPAISSEUR_MIN then L.floored[#L.floored + 1] = d end
			end
		elseif inNPC(d) then return
		elseif d:IsA("Attachment") then L.att[#L.att + 1] = d
		elseif d:IsA("PointLight") or d:IsA("SpotLight") or d:IsA("SurfaceLight") then L.lights[#L.lights + 1] = d
		elseif d:IsA("ParticleEmitter") then L.emit[#L.emit + 1] = d
		elseif d:IsA("Beam") then L.beams[#L.beams + 1] = d
		elseif d:IsA("Texture") then L.tex[#L.tex + 1] = d
		elseif d:IsA("SurfaceGui") and d.SizingMode == Enum.SurfaceGuiSizingMode.PixelsPerStud then L.sgui[#L.sgui + 1] = d end
		for name, v in d:GetAttributes() do
			local t = typeof(v)
			if ABS_VEC[name] and (t == "Vector3" or t == "CFrame") or ABS_X[name] and t == "number" or SCALE_NUM[name] and t == "number" then
				L.attrDone[#L.attrDone + 1] = { d, name, v }
			elseif t == "Vector3" or t == "CFrame" then
				L.attrOther[#L.attrOther + 1] = ("%s.%s"):format(d:GetFullName():gsub("^Workspace%.", ""), name)
			end
		end
	end
	visit(r.inst)
	for _, d in r.inst:GetDescendants() do visit(d) end
end
note(("1. Classement de %d pieces : MAGASIN %d, DERRIERE %d, BORD (façades et saillies ramenees contre le plan des façades) %d, CHAUSSEE %d, A CHEVAL %d, TROTTOIR a ranger (mobilier, sol) %d, TROTTOIR taguee (deplacee a |z| = 60) %d ; tournees (translation seule) %d%s."):format(#L.parts, counts.MAGASIN, counts.DERRIERE, counts.BORD, counts.CHAUSSEE, counts.CHEVAL, counts.TROTTOIR, counts.TROTTOIR_TAGUE, counts.TOURNEE, #rotated > 0 and (" ex. " .. table.concat(rotated, ", ")) or ""))
note(("   %d PNJ (Humanoid, position seulement) ; %d Attachment ; %d lumieres ; %d emetteurs ; %d beams ; %d textures ; %d SurfaceGui ; attributs absolus a transformer %d ; autres attributs Vector3/CFrame NON listes %d%s."):format(#L.npcs, #L.att, #L.lights, #L.emit, #L.beams, #L.tex, #L.sgui, #L.attrDone, #L.attrOther, #L.attrOther > 0 and (" ex. " .. L.attrOther[1]) or ""))
note(("   plancher 0,05 : %d pieces ramenees (magasin/derriere) ; %d deja plus fines ; ARRET si plus de %d pieces encore sous le plancher."):format(#L.floored, #L.tiny, STOP_TINY))
local arr = {}
for g, c in stripGroups do arr[#arr + 1] = { g, c } end
table.sort(arr, function(a, b) return a[2] > b[2] end)
local lines = {}
for i = 1, math.min(14, #arr) do lines[#lines + 1] = ("%s x%d"):format(arr[i][1], arr[i][2]) end
note(("2. Bande de 56 (|z| de 64 a 120) : %d pieces de mobilier et de sol rangees puis supprimees de la carte (clones dans la sauvegarde), par groupe : %s%s"):format(counts.TROTTOIR, table.concat(lines, ", "), #arr > 14 and (" ... +" .. (#arr - 14) .. " groupes") or ""))
local arrK = {}
for g, c in keptGroups do arrK[#arrK + 1] = { g, c } end
table.sort(arrK, function(a, b) return a[2] > b[2] end)
local linesK = {}
for i = 1, math.min(14, #arrK) do linesK[#linesK + 1] = ("%s x%d"):format(arrK[i][1], arrK[i][2]) end
note(("   %d pieces de façade ou de saillie d'immeuble RAMENEES (ne disparaissent pas), par groupe : %s%s"):format(counts.BORD, table.concat(linesK, ", "), #arrK > 14 and (" ... +" .. (#arrK - 14) .. " groupes") or ""))
if #taggedStrip > 0 then note(("   %d pieces taguees dans la bande, DEPLACEES a |z| = 60 (x mappe, tag et nom gardes) : %s"):format(#taggedStrip, table.concat(taggedStrip, " ; "):sub(1, 600))) end
if lim then note(("   Map/LimitesInvisibles : %d murs remappes par leur centre (epaisseur <= %d gardee) ; bounds_invisible.luau ensuite."):format(#lim:GetChildren(), THIN)) end

-- ---------------------------------------------------------------- 3. portes, vitrines
local gate = {}
for _, t in Tags:GetTagged("ZoneGate") do
	local k = t:GetAttribute("Zone")
	if k and t:IsDescendantOf(workspace) then gate[k] = t:IsA("Model") and t:GetPivot().Position.X or t.Position.X end
end
local cf = mapF:FindFirstChild("Zone_6") and mapF.Zone_6:FindFirstChild("Collision_Fin", true)
if cf then local _, x1 = bx(cf); gate[7] = x1 end
local line = {}
for k = 1, 7 do if gate[k] then line[#line + 1] = ("%s %s -> %s"):format(k <= 6 and ("ZoneGate_" .. k) or "fin", f1(gate[k]), f1(Tx(gate[k]))) end end
note("3. Portes (avant -> apres homothetie x) : " .. table.concat(line, " ; "))
local winBox = {} -- store -> { x0, x1, y0, y1, frontAz }
note("   Vitrines (avant -> apres) : face avant |z| mesuree, prevue ; vitre taille ; salle")
for _, m in stores do
	local w, b = m:FindFirstChild("Window"), m:FindFirstChild("Bounds")
	if w and b then
		local x0, x1, z0, z1 = bx(w)
		local front = math.min(math.abs(z0), math.abs(z1))
		local nf = zl(front)
		winBox[m] = { Tx(x0), Tx(x1), Ty(w.Position.Y - w.Size.Y / 2), Ty(w.Position.Y + w.Size.Y / 2), nf, sg(w.Position.Z) }
		note(("   %-26s zone %s : face %s -> %s %s ; vitre %s x %s -> %s x %s ; salle %s x %s x %s -> %s x %s x %s"):format(m.Name, tostring(m:GetAttribute("Zone")), f2(front), f2(nf), math.abs(nf - ZB) <= 0.3 and "(au bord de la route)" or "(ECART : regler ZF)", f1(w.Size.X), f1(w.Size.Y), f1(w.Size.X * K), f1(w.Size.Y * K), f1(b.Size.X), f1(b.Size.Y), f1(b.Size.Z), f1(b.Size.X * K), f1(b.Size.Y * K), f1(b.Size.Z * K)))
	else note("   ! " .. m.Name .. " : Window ou Bounds manquant") end
end

-- ---------------------------------------------------------------- 4. fonction de placement (pure : rend centre et taille, n'ecrit rien)
local function place(p, md)
	local c, s = p.CFrame, p.Size
	local pos = c.Position
	local map = alignInfo(p)
	if not map then
		if md == "MAGASIN" or md == "DERRIERE" or md == "BORD" then return Pmap(pos), Vector3.new(fl(s.X, s.X * K), fl(s.Y, s.Y * K), fl(s.Z, s.Z * K)) end
		if md == "TROTTOIR_TAGUE" then return Vector3.new(Tx(pos.X), pos.Y, sg(pos.Z) * (ZB - 4)), s end
		return Vector3.new(Tx(pos.X), pos.Y, pos.Z), s
	end
	local ws = { comp(s, map[1]), comp(s, map[2]), comp(s, map[3]) }
	local x0, x1 = pos.X - ws[1] / 2, pos.X + ws[1] / 2
	local y0, y1 = pos.Y - ws[2] / 2, pos.Y + ws[2] / 2
	local z0, z1 = pos.Z - ws[3] / 2, pos.Z + ws[3] / 2
	local nx0, nx1, ny0, ny1, nz0, nz1 = x0, x1, y0, y1, z0, z1
	if md == "TROTTOIR_TAGUE" then
		return Vector3.new(Tx(pos.X), pos.Y, sg(pos.Z) * (ZB - 4)), s
	elseif md == "MAGASIN" or md == "DERRIERE" or md == "BORD" then
		nx0, nx1, ny0, ny1 = Tx(x0), Tx(x1), Ty(y0), Ty(y1)
		nz0, nz1 = Zs(z0, true), Zs(z1, true)
	elseif md == "CHAUSSEE" then
		if ws[1] > LONG then nx0, nx1 = Tx(x0), Tx(x1) else local cx = Tx(pos.X); nx0, nx1 = cx - ws[1] / 2, cx + ws[1] / 2 end
	else -- CHEVAL
		nx0, nx1 = Tx(x0), Tx(x1)
		nz0, nz1 = Zs(z0, false), Zs(z1, false)
		if math.max(math.abs(z0), math.abs(z1)) > ZF + 0.5 then ny0, ny1 = Ty(y0), Ty(y1) end
	end
	if nz0 > nz1 then nz0, nz1 = nz1, nz0 end
	local nw = { nx1 - nx0, ny1 - ny0, nz1 - nz0 }
	local ns = {}
	for i = 1, 3 do -- axe local i -> axe monde w tel que map[w] == i
		for w = 1, 3 do if map[w] == i then ns[i] = fl(ws[w], nw[w]) end end
	end
	return Vector3.new((nx0 + nx1) / 2, (ny0 + ny1) / 2, (nz0 + nz1) / 2), Vector3.new(ns[1], ns[2], ns[3])
end

-- ---------------------------------------------------------------- 5. degagement devant les vitres APRES (prevision) et rayons AVANT
local clearBlockers = {}
local function overlapBox(c, s, wb)
	-- boite (alignee) de la piece contre le volume de degagement : x dans la vitre, |z| de ZB - CLEAR a ZB, y de 0 a la hauteur de la vitre
	local half = Vector3.new(s.X, s.Y, s.Z) / 2
	local x0, x1 = c.X - half.X, c.X + half.X
	local az0 = math.min(math.abs(c.Z - half.Z), math.abs(c.Z + half.Z))
	local az1 = math.max(math.abs(c.Z - half.Z), math.abs(c.Z + half.Z))
	return x1 > wb[1] and x0 < wb[2] and az1 > ZB - CLEAR and az0 < ZB - 0.2 and (c.Y + half.Y) > 0.5 and (c.Y - half.Y) < wb[4]
end
local nClear, rangeDeg, gardeDeg = 0, {}, {}
for _, p in L.parts do
	local md = mode[p]
	if md ~= "TROTTOIR" and md ~= "TROTTOIR_TAGUE" and md ~= "MAGASIN" and md ~= "DERRIERE" and p.Transparency < 0.9 and p.Name ~= "Bounds" then
		local c, s = place(p, md)
		for _, wb in winBox do
			if overlapBox(c, s, wb) then
				nClear += 1
				local nm = p:GetFullName():gsub("^Workspace%.", "")
				if math.max(p.Size.X, p.Size.Y, p.Size.Z) <= 30 and #Tags:GetTags(p) == 0 then
					counts[md] -= 1; counts.TROTTOIR += 1; mode[p] = "TROTTOIR"
					rangeDeg[#rangeDeg + 1] = nm
				else gardeDeg[#gardeDeg + 1] = nm end
				break
			end
		end
	end
end
note(("4. Degagement de %s devant les vitres APRES : %d pieces visibles de la chaussee ou a cheval y entreraient ; %d petites (<= 30, non taguees) sont RANGEES avec le mobilier%s ; %d grandes ou taguees restent a regler a la main%s. Nouveau decompte : TROTTOIR rangees %d, BORD ramenees %d."):format(f1(CLEAR), nClear, #rangeDeg, #rangeDeg > 0 and (" : " .. table.concat(rangeDeg, " ; "):sub(1, 400)) or "", #gardeDeg, #gardeDeg > 0 and (" : " .. table.concat(gardeDeg, " ; "):sub(1, 300)) or "", counts.TROTTOIR, counts.BORD))
-- rayon qui ignore l'invisible (Transparency >= 0,9, Bounds) ; les maillages de coque du magasin (collision Box qui couvre le trou de la vitre), son rideau et ses eclats sont comptes a part : ce ne sont pas des obstacles de la rue
local function tireM(from, to, rp, m, win)
	local ex = rp.FilterDescendantsInstances
	local hull = false
	for _ = 1, 12 do
		local r = workspace:Raycast(from, to - from, rp)
		if not r then return nil, hull end
		local ins = r.Instance
		local own = ins ~= win and ((ins.Parent == m and ins:IsA("MeshPart")) or ins:IsDescendantOf(m) and (ins:FindFirstAncestor("Shutter") ~= nil or ins:FindFirstAncestor("WindowFractured") ~= nil))
		if ins.Transparency >= 0.9 or ins.Name == "Bounds" then ex[#ex + 1] = ins; rp.FilterDescendantsInstances = ex
		elseif own then hull = true; ex[#ex + 1] = ins; rp.FilterDescendantsInstances = ex
		else return r, hull end
	end
	return nil, hull
end
local function raysStreet(m)
	local w = m:FindFirstChild("Window")
	if not w then return 0, 0, 0 end
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude
	rp.RespectCanCollide = false
	local nStop, n, nHull = 0, 0, 0
	for i = -10, 10 do
		for j = -7, 7 do
			local tx = w.Position.X + i / 10 * w.Size.X / 2 * 0.98
			local ty = w.Position.Y + j / 7 * w.Size.Y / 2 * 0.98
			local from = Vector3.new(tx, ty, 0)
			local to = Vector3.new(tx, ty, w.Position.Z)
			rp.FilterDescendantsInstances = {}
			local r, hull = tireM(from, to, rp, m, w)
			n += 1
			if hull then nHull += 1 end
			if r and (r.Position - to).Magnitude > 1.2 then nStop += 1 end
		end
	end
	return nStop, n, nHull
end
local function raysAll(label)
	local tot, totN, totH = 0, 0, 0
	for _, m in stores do
		local a, n, h = raysStreet(m)
		tot += a; totN += n; totH += h
		note(("   %s rue -> vitre : %-26s %d / %d vrais obstacles ; %d rayons traversent d'abord le maillage ou le rideau du magasin (ignores)"):format(label, m.Name, a, n, h))
	end
	note(("   %s total : %d / %d rayons arretes par un vrai obstacle (%d rayons ont croise des maillages du magasin, non comptes)."):format(label, tot, totN, totH))
	return tot
end
note("5. Rayons de la rue (z = 0) vers chaque vitre :")
local stopBefore = raysAll("AVANT")

if STOP_TINY and #L.floored > STOP_TINY then note(("[MAP036v2] ARRET : %d pieces sous le plancher (limite %d)."):format(#L.floored, STOP_TINY)); return fin() end
if not WRITE then
	note("[MAP036v2] DRY_RUN termine : rien n'a ete ecrit. Pour ecrire : DRY_RUN = false ET ALLOW_WRITE = true (apres lecture de ce rapport). Cible apres ecriture : chaque vitrine a |z| = 64, rue de 128 (porte du hub 129), 0 piece dans la bande de 56.")
	return fin()
end

-- ---------------------------------------------------------------- 6. ECRITURE
CHS:SetWaypoint("MAP036v2 avant")
MB = MB or Instance.new("Folder")
MB.Name = "MapBackups"; MB.Parent = SSv
local bk = MB:FindFirstChild(BK_NAME)
if bk then note("ARRET : la sauvegarde " .. BK_NAME .. " existe deja (deja lance ? faire MODE = RESTAURER d'abord)."); return fin() end
bk = Instance.new("Folder"); bk.Name = BK_NAME; bk.Parent = MB
local function untag(d)
	local t = Tags:GetTags(d)
	if #t > 0 then d:SetAttribute("Map036_Tags", table.concat(t, ",")); for _, tg in t do Tags:RemoveTag(d, tg) end end
end
local function saveRoot(inst, key)
	local c = inst:Clone()
	c.Name = key:gsub("/", "__")
	c:SetAttribute("Map036_Src", key)
	untag(c)
	for _, d in c:GetDescendants() do untag(d) end
	c.Parent = bk
end
for _, r in roots do saveRoot(r.inst, r.key) end
if lim then saveRoot(lim, "Map/LimitesInvisibles") end
note(("6. Sauvegarde : ServerStorage/MapBackups/%s (%d dossiers)."):format(BK_NAME, #bk:GetChildren()))

-- PIVOTS (13/12, faute trouvee par l'executant au 3e passage) : une piece qu'on replace ne deplace pas le WorldPivot de son modele. Le jeu lit GetPivot() des portes de zone
-- (ZoneGateController, ArmoredVanService) et des magasins (garde, temoins, deguisement, revelation, aide). On releve donc, AVANT de bouger quoi que ce soit, le pivot de chaque Model sans
-- PrimaryPart (hors PNJ : PivotTo les suit deja), puis on le recale APRES, par la meme fonction que les pieces du modele (voir 6b).
local pivotsAvant = {}
for _, r in roots do
	for _, d in r.inst:GetDescendants() do
		if d:IsA("Model") and d.PrimaryPart == nil and not npc[d] and not inNPC(d) then pivotsAvant[d] = d:GetPivot() end
	end
end

local toDestroy = {}
local kScaled = {} -- pieces dont les enfants (lumieres...) suivent K
for _, p in L.parts do
	local md = mode[p]
	if md == "TROTTOIR" then toDestroy[#toDestroy + 1] = p
	else
		local c = p.CFrame
		local np, ns = place(p, md)
		p.Size = ns
		p.CFrame = CFrame.new(np) * (c - c.Position)
		if md == "MAGASIN" or md == "DERRIERE" or md == "BORD" then kScaled[p] = true end
	end
end
for _, m in L.npcs do
	local pv = m:GetPivot()
	local pos = pv.Position
	local nz = Zs(pos.Z, math.abs(pos.Z) > ZF)
	if math.abs(nz) > ZB - 4 and math.abs(pos.Z) > ZB and math.abs(pos.Z) < ZF then nz = sg(pos.Z) * (ZB - 4) end -- un PNJ dans la bande passe sur la chaussee
	m:PivotTo(CFrame.new(Tx(pos.X), pos.Y, nz) * (pv - pv.Position))
end
for _, a in L.att do if a.Parent and kScaled[a.Parent] then a.Position = a.Position * K end end
for _, l in L.lights do if l.Parent and kScaled[l.Parent] then l.Range = l.Range * K end end
for _, e in L.emit do
	if e.Parent and kScaled[e.Parent] then
		e.Size = nsK(e.Size)
		e.Speed = NumberRange.new(e.Speed.Min * K, e.Speed.Max * K)
		e.Acceleration = e.Acceleration * K
	end
end
for _, b in L.beams do if b.Attachment0 and b.Attachment0.Parent and kScaled[b.Attachment0.Parent] then b.Width0 = b.Width0 * K; b.Width1 = b.Width1 * K; b.CurveSize0 = b.CurveSize0 * K; b.CurveSize1 = b.CurveSize1 * K end end
for _, t in L.tex do if t.Parent and kScaled[t.Parent] then t.StudsPerTileU = t.StudsPerTileU * K; t.StudsPerTileV = t.StudsPerTileV * K end end
for _, s in L.sgui do if s.Parent and kScaled[s.Parent] then s.PixelsPerStud = s.PixelsPerStud / K end end
for _, e in L.attrDone do
	local d, name, v = e[1], e[2], e[3]
	local own = d:IsA("BasePart") and d or d:FindFirstAncestorWhichIsA("BasePart")
	local lin = (own and kScaled[own]) or inStoreSet[d] or false
	d:SetAttribute("Map036_Orig_" .. name, v)
	if typeof(v) == "Vector3" then d:SetAttribute(name, lin and Pmap(v) or Vector3.new(Tx(v.X), v.Y, v.Z))
	elseif typeof(v) == "CFrame" then d:SetAttribute(name, CFrame.new(lin and Pmap(v.Position) or Vector3.new(Tx(v.Position.X), v.Position.Y, v.Position.Z)) * (v - v.Position))
	elseif SCALE_NUM[name] then d:SetAttribute(name, v * K)
	else d:SetAttribute(name, Tx(v)) end
end
if lim then
	for _, w in lim:GetChildren() do
		if w:IsA("BasePart") and w.Position.X >= PX - 1 then
			local s, c = w.Size, w.CFrame
			local function dim(v) return v <= THIN and v or v * K end
			w.Size = Vector3.new(dim(s.X), dim(s.Y), dim(s.Z))
			local pos = c.Position
			w.CFrame = CFrame.new(Tx(pos.X), pos.Y, Zs(pos.Z, math.abs(pos.Z) > ZF)) * (c - pos)
		end
	end
end
local removed = 0
for _, p in toDestroy do
	local par = p.Parent
	p:Destroy(); removed += 1
	-- un modele ou dossier devenu vide (hors magasin) est retire aussi
	while par and par ~= workspace and par ~= mapF and par ~= corr and par.Parent and (par:IsA("Model") or par:IsA("Folder")) and #par:GetChildren() == 0 and #Tags:GetTags(par) == 0 and not par:GetAttribute("Zone") do
		local up = par.Parent; par:Destroy(); par = up
	end
end
-- 6b. PIVOTS : WorldPivot = ancien pivot passe par la meme fonction que les pieces du modele (portes de zone : x seulement ; magasin et ce qui est dedans : homothetie K ;
-- le reste : vote des pieces restantes, MAGASIN / DERRIERE / BORD = homothetie K, CHAUSSEE / A CHEVAL = x par Tx, y et z gardes). L'ancien pivot reste dans l'attribut Map036_PivotAvant.
local isStoreModel = {}
for _, m in stores do isStoreModel[m] = true end
local nPiv, nPivGate, nPivStore, nPivLin, nPivRoad = 0, 0, 0, 0, 0
for m, pv in pivotsAvant do
	if m.Parent then
		local pos = pv.Position
		local np
		if Tags:HasTag(m, "ZoneGate") then np = Vector3.new(Tx(pos.X), pos.Y, pos.Z); nPivGate += 1
		elseif isStoreModel[m] or inStoreSet[m] then np = Pmap(pos); nPivStore += 1
		else
			local lin, road = 0, 0
			for _, q in m:GetDescendants() do
				if q:IsA("BasePart") and mode[q] then
					local mq = mode[q]
					if mq == "MAGASIN" or mq == "DERRIERE" or mq == "BORD" then lin += 1 elseif mq == "CHAUSSEE" or mq == "CHEVAL" or mq == "TROTTOIR_TAGUE" then road += 1 end
				end
			end
			if lin == 0 and road == 0 then np = nil
			elseif lin >= road then np = Pmap(pos); nPivLin += 1
			else np = Vector3.new(Tx(pos.X), pos.Y, Zs(pos.Z, false)); nPivRoad += 1 end
		end
		if np then
			m:SetAttribute("Map036_PivotAvant", pv)
			m.WorldPivot = CFrame.new(np) * (pv - pos)
			nPiv += 1
		end
	end
end
note(("6b. PIVOTS recales : %d modeles (portes de zone %d, magasins et dedans %d, decor derriere la facade %d, decor de la chaussee %d) ; ancien pivot dans Map036_PivotAvant."):format(nPiv, nPivGate, nPivStore, nPivLin, nPivRoad))
CHS:SetWaypoint("MAP036v2 apres")
note(("6. ECRITURE faite : %d pieces replacees, %d rangees (bande de 56 videe), %d PNJ, %d attributs."):format(#L.parts - removed, removed, #L.npcs, #L.attrDone))

-- ---------------------------------------------------------------- 7. controles apres
local okAll = true
note("7. APRES : magasins (contrat, taille, face de la vitre) :")
for _, m in stores do
	local k, w, b = m:GetAttribute("Zone"), m:FindFirstChild("Window"), m:FindFirstChild("Bounds")
	local good = k ~= nil and w ~= nil and b ~= nil and Tags:HasTag(m, "NPCStore")
	local front = "?"
	if w and b then
		local _, _, z0, z1 = bx(w)
		local fr = math.min(math.abs(z0), math.abs(z1)); front = f2(fr)
		good = good and math.abs(fr - ZB) <= 0.5 and math.abs(b.Size.X - 112.5 * K) <= 0.5 and math.abs(b.Size.Z - 157.5 * K) <= 0.5 and math.abs(w.Size.Y - 34 * K) <= 0.2
	end
	for _, nm in { "Window", "WindowFractured", "Shutter", "Door", "Bounds", "GuardSpawn", "SignPart" } do if not m:FindFirstChild(nm) then good = false; note(("   ! %s : enfant %s absent"):format(m.Name, nm)) end end
	for i = 1, 10 do if not m:FindFirstChild(("ShelfSlot_%02d"):format(i)) then good = false; note(("   ! %s : ShelfSlot_%02d absent"):format(m.Name, i)) end end
	if not good then okAll = false end
	note(("   %-26s zone %s : face de la vitre |z| = %s %s"):format(m.Name, tostring(k), front, good and "ok" or "A REVOIR"))
end
do -- controle des pivots : porte de zone = centre de sa boite en x ; modeles du decor dont le pivot reste a plus de 60 studs de leur boite
	local nStale, exStale = 0, {}
	for _, g in Tags:GetTagged("ZoneGate") do
		if g:IsA("Model") and g:IsDescendantOf(workspace) then
			local cfb = g:GetBoundingBox()
			local dx = math.abs(g:GetPivot().Position.X - cfb.Position.X)
			note(("   pivot %s : x %s, centre de la boite x %s, ecart %s %s"):format(g.Name, f1(g:GetPivot().Position.X), f1(cfb.Position.X), f1(dx), dx <= 3 and "ok" or "A REVOIR"))
			if dx > 3 then okAll = false end
		end
	end
	for m in pivotsAvant do
		if m.Parent and not m:GetAttribute("Map036_PivotAvant") then
			local ok, cfb, sz = pcall(function() local a, b = m:GetBoundingBox(); return a, b end)
			if ok and cfb then
				local d = (m:GetPivot().Position - cfb.Position).Magnitude
				if d > sz.Magnitude / 2 + 60 then nStale += 1; if #exStale < 8 then exStale[#exStale + 1] = (m:GetFullName():gsub("^Workspace%.", "")) end end
			end
		end
	end
	note(("   modeles sans PrimaryPart dont le pivot est reste loin de leur boite (non recales : plus aucune piece a vote, souvent tout rangé) : %d%s"):format(nStale, nStale > 0 and (" ex. " .. table.concat(exStale, " ; ")) or ""))
end
local stopAfter = raysAll("APRES")
if stopAfter > stopBefore then okAll = false; note(("   ! %d rayons arretes de plus qu'avant : regarder devant les vitres (degagement %s)."):format(stopAfter - stopBefore, f1(CLEAR))) end
note(("[MAP036v2] ECRITURE terminee : %s. A faire : map036_progression.luau (DRY_RUN puis ecriture), bounds_invisible.luau, map036_99_controle.luau, ContractChecker (aucune ligne rouge nouvelle), save_place, journal de Studio, planche de 4 vues. Retour : MODE = \"RESTAURER\"."):format(okAll and "controles OK" or "CONTROLES A REVOIR"))
return fin()
