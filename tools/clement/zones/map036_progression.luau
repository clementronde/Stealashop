--!nocheck
-- NOTE 13/12 (MAP-036 suite plan v2) : REMPLACE par tools/clement/zones/map036_zone_compresser.luau (reduction d echelle en x de la zone, une zone a la fois, decalage de toutes les suivantes) ; la coupe par tranches libres ci-dessous a ete refusee par l executant (pieces rigides, une seule coupe libre). Ne plus lancer.
-- MAP-036 (13/12), etape 4 du lot : PROGRESSION DOUCE des longueurs de zone, 115 / 190 / 205 / 220 / 235 / 250, APRES map036_retrecir.luau (K = 0,6 donne 108 / 229 / 244 / 270 / 294 / 318).
-- IMPORTANT (a lire avant de lancer) : une simple translation par zone ne suffit pas. Les zones 2 a 6 doivent PERDRE 39 / 39 / 50 / 59 / 68 studs et la zone 1 en GAGNER 7 : il faut couper de
-- l'espace dans la zone, pas la deplacer. Ce script coupe, donc il redimensionne seulement les pieces PLATES (sols, sable, eau, trottoirs, chaussee, murs invisibles : Size.Y <= 3) qui
-- traversent une coupe ; tout le reste (batiments, murs, vitrines, navire, decor) est deplace ENTIER, jamais etire, jamais retire.
-- Methode (meme idee que le moteur de MAP-033, mais en 2D et par pieces) :
--   * chaque zone coupe la moitie de son exces AVANT le bloc des magasins et l'autre moitie APRES (le bloc des magasins ne change pas de place dans la zone : la vitrine reste au milieu exact,
--     controle a +-0,5) ; la zone 1 insere la moitie de son gain avant et apres ;
--   * une COUPE est une tranche [s ; s + w] de x choisie dans une bande libre : aucune piece rigide (hauteur > 3 et plus de 16 de large) ne la traverse ; les petites pieces (un lampadaire, un
--     rocher, un banc : unite de 16 de large au plus) qui s'y trouvent sont rapprochees du bord de la coupe (translation entiere, comptees et listees) ; les recouvrements sont controles apres ;
--   * x' = f(x) = x - somme des coupes (lineaire dans chaque tranche) + somme des insertions : UNE fonction pour tout le couloir, donc zones collees, portes ZoneGate, NightPatrol, TruckSpawn,
--     FortuneVaultSpawn, Collision_Fin, NextZoneWall, trajets de passants et temoins suivent d'eux-memes ; les attributs en x absolu (ShutterClosedPivot, Map032_Avant, OrigX, Map033_OrigX) aussi ;
--   * les murs de Map/LimitesInvisibles longs sont etires, les bouts remappes ; Map/Bounds_Invisible n'est PAS touche (a refaire par tools/clement/map/bounds_invisible.luau).
-- Ne touche jamais : Map/Hub, Map/Entry (NightWall x 27), Lighting, src, scripts, noms, tags, enfants du contrat. Les pieces du contrat (Window, Bounds, Door, Shutter, ShelfSlot...) sont des pieces rigides :
-- jamais dans une coupe.
-- DRY_RUN = true par defaut : plan chiffre (tranches, pieces rapprochees, longueurs atteintes, vitrines au milieu, recouvrements), AUCUNE ecriture.
-- Ecriture : DRY_RUN = false ET ALLOW_WRITE = true ; si une zone n'atteint pas sa longueur, l'ecriture est REFUSEE sauf ALLOW_SHORTFALL = true (la zone garde alors la plus courte longueur atteinte).
-- Sauvegarde : ServerStorage/MapBackups/<DATE>_map036_progression (clones des pieces redimensionnees, sans tags) + attributs Map036P_CF / Map036P_Size sur chaque piece deplacee ; MODE = "RESTAURER" remet tout.
-- Garde : DEV (131580149465482) ou LAB (univers 10779757060), Edit seulement. Apres : bounds_invisible.luau, map036_99_controle.luau, save_place, journal.
local DRY_RUN = true
local ALLOW_WRITE = false
local ALLOW_SHORTFALL = false
local MODE = "COUPER" -- ou "RESTAURER"
local LONGUEURS = { 115, 190, 205, 220, 235, 250 }
local DATE = "2026-12-13"
local ETAPE = "map036_progression"
local DEV_PLACE_ID = 131580149465482
local LAB_UNIVERSE_ID = 10779757060
local EDGE_Z = 3 -- garde entre une coupe et la porte de zone (la transition douce de sable y deborde)
local EDGE_B = 0.5 -- garde entre une coupe et le bloc des magasins (les bandes bloquees par une piece rigide protegent deja le bloc)
local UNIT_W = 16 -- une piece ou un modele de cette largeur (x) au plus est une petite unite
local FLAT_H = 3 -- une piece de hauteur <= 3 (et 8 de long au moins) peut etre etiree
local MIN_SLAB = 3
local MAX_SLABS = 6
local OVERLAP_TOL = 0.3
local ABS_VEC = { ShutterClosedPivot = true, Map032_Avant = true }
local ABS_X = { OrigX = true, Map033_OrigX = true }

local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
local function f1(x) return string.format("%.1f", x) end
local function f2(x) return string.format("%.2f", x) end
local SSv = game:GetService("ServerStorage")
local CHS = game:GetService("ChangeHistoryService")
local Tags = game:GetService("CollectionService")
if game.PlaceId ~= DEV_PLACE_ID and game.GameId ~= LAB_UNIVERSE_ID then note("[MAP036 prog] ARRET : ni le DEV ni le LAB, rien touche."); return fin() end
if game:GetService("RunService"):IsRunning() then note("[MAP036 prog] ARRET : Play en cours, Edit seulement."); return fin() end
local mapF = workspace:FindFirstChild("Map")
local corr = workspace:FindFirstChild("Greybox") and workspace.Greybox:FindFirstChild("Corridor")
if not mapF or not corr then note("[MAP036 prog] ARRET : Map ou Greybox/Corridor absent."); return fin() end
local WRITE = (not DRY_RUN) and ALLOW_WRITE and MODE == "COUPER"
local NOM_SAUV = DATE .. "_" .. ETAPE
local MB = SSv:FindFirstChild("MapBackups")
note(("[MAP036 prog] %s : %s ; cibles %s"):format(MODE, WRITE and "ECRITURE" or "DRY_RUN (rien n'est ecrit)", table.concat(LONGUEURS, " / ")))

-- ---------------------------------------------------------------- pieces et unites
local roots = {}
for k = 1, 6 do
	local z = mapF:FindFirstChild("Zone_" .. k)
	if z then roots[#roots + 1] = z end
	local g = corr:FindFirstChild("Zone_" .. k)
	if g then roots[#roots + 1] = g end
end
local lim = mapF:FindFirstChild("LimitesInvisibles")
if lim then roots[#roots + 1] = lim end

local function bx(p)
	local c, s = p.CFrame, p.Size
	local r, u, l = c.RightVector, c.UpVector, c.LookVector
	local hx = (math.abs(r.X) * s.X + math.abs(u.X) * s.Y + math.abs(l.X) * s.Z) / 2
	local hz = (math.abs(r.Z) * s.X + math.abs(u.Z) * s.Y + math.abs(l.Z) * s.Z) / 2
	return c.Position.X - hx, c.Position.X + hx, c.Position.Z - hz, c.Position.Z + hz
end

-- RESTAURER
if MODE == "RESTAURER" then
	local n, nres = 0, 0
	local rec = (not DRY_RUN) and ALLOW_WRITE and CHS:TryBeginRecording("MAP036_progression_restaurer")
	for _, r in roots do
		for _, d in r:GetDescendants() do
			local cf = d:GetAttribute("Map036P_CF")
			if cf and d:IsA("BasePart") then
				n += 1
				if rec then
					d.CFrame = cf
					local sz = d:GetAttribute("Map036P_Size")
					if sz then d.Size = sz; nres += 1 end
					d:SetAttribute("Map036P_CF", nil); d:SetAttribute("Map036P_Size", nil)
				end
			end
			for name, v in d:GetAttributes() do
				if name:sub(1, 11) == "Map036P_AV_" and rec then d:SetAttribute(name:sub(12), v); d:SetAttribute(name, nil) end
			end
		end
	end
	if rec then CHS:FinishRecording(rec, Enum.FinishRecordingOperation.Commit) end
	note(("[MAP036 prog] RESTAURER %s : %d pieces a remettre, %d tailles. Puis bounds_invisible.luau."):format((rec and "fait") or "(simulation)", n, nres))
	return fin()
end

local parts, unitOf, units, bbCache = {}, {}, {}, {}
local function modelBox(m)
	local c = bbCache[m]
	if c then return c end
	local x0, x1 = math.huge, -math.huge
	for _, d in m:GetDescendants() do if d:IsA("BasePart") then local a, b = bx(d); if a < x0 then x0 = a end if b > x1 then x1 = b end end end
	bbCache[m] = { x0, x1 }
	return bbCache[m]
end
local function hasHum(m) return m:FindFirstChildWhichIsA("Humanoid") ~= nil end
local nParts = 0
for _, r in roots do
	local inLim = (r == lim)
	for _, d in r:GetDescendants() do
		if d:IsA("BasePart") then
			nParts += 1
			local u = d
			local anc = d.Parent
			while anc and anc ~= r and anc ~= workspace and anc:IsA("Model") do
				local bb = modelBox(anc)
				if hasHum(anc) or bb[2] - bb[1] <= UNIT_W then u = anc; anc = anc.Parent else break end
			end
			if not unitOf[u] then
				local x0, x1 = math.huge, -math.huge
				local list = {}
				if u:IsA("BasePart") then local a, b = bx(u); x0, x1 = a, b; list[1] = u
				else for _, p in u:GetDescendants() do if p:IsA("BasePart") then local a, b = bx(p); if a < x0 then x0 = a end if b > x1 then x1 = b end list[#list + 1] = p end end end
				local U = { inst = u, parts = list, x0 = x0, x1 = x1, lim = inLim }
				if u:IsA("BasePart") then
					local s = u.Size
					local ex = x1 - x0
					local aligned = math.abs(u.CFrame.RightVector.X) > 0.999 or math.abs(u.CFrame.LookVector.X) > 0.999
					if aligned and ex >= 8 and (s.Y <= FLAT_H or inLim) then U.kind = "etire"
					elseif ex <= UNIT_W then U.kind = "petit" else U.kind = "rigide" end
				else
					U.kind = (x1 - x0 <= UNIT_W or hasHum(u)) and "petit" or "rigide"
				end
				unitOf[u] = U
				units[#units + 1] = U
			end
			parts[#parts + 1] = d
		end
	end
end
local nK = { etire = 0, petit = 0, rigide = 0 }
for _, U in units do nK[U.kind] += 1 end
note(("   %d pieces, %d unites : %d etirables (plates), %d petites, %d rigides"):format(nParts, #units, nK.etire, nK.petit, nK.rigide))

-- ---------------------------------------------------------------- zones : portes, fin, blocs de magasins, vitrines
local function gateModel(k) local z = corr:FindFirstChild("Zone_" .. k); return z and z:FindFirstChild("ZoneGate_" .. k) end
local G = {}
for k = 1, 6 do
	local g = gateModel(k)
	if not g then note(("ARRET : ZoneGate_%d absent."):format(k)); return fin() end
	G[k] = g:GetPivot().Position.X
end
local z6 = mapF:FindFirstChild("Zone_6")
local fcol = z6 and (z6:FindFirstChild("Collision_Fin", true) or z6:FindFirstChild("NextZoneWall", true))
if not fcol or not fcol:IsA("BasePart") then note("ARRET : fin de la zone 6 (Collision_Fin ou NextZoneWall) introuvable."); return fin() end
G[7] = select(2, bx(fcol))
local zone = {}
for k = 1, 6 do
	local Z = { a = G[k], b = G[k + 1], L = G[k + 1] - G[k], bloc0 = math.huge, bloc1 = -math.huge, wins = {} }
	zone[k] = Z
end
for _, t in Tags:GetTagged("NPCStore") do
	if t:IsDescendantOf(mapF) then
		local k = t:GetAttribute("Zone")
		local Z = k and zone[k]
		if Z then
			for _, p in t:GetDescendants() do if p:IsA("BasePart") and p.Name ~= "Bounds" then local a, b = bx(p); if a < Z.bloc0 then Z.bloc0 = a end if b > Z.bloc1 then Z.bloc1 = b end end end
			local w = t:FindFirstChild("Window")
			if w and w:IsA("BasePart") then Z.wins[#Z.wins + 1] = w.Position.X end
		end
	end
end
for k = 1, 6 do
	local Z = zone[k]
	if Z.bloc0 == math.huge then note(("ARRET : aucun NPCStore dans la zone %d."):format(k)); return fin() end
	local wm = 0
	for _, x in Z.wins do wm += x end
	Z.win = #Z.wins > 0 and wm / #Z.wins or (Z.a + Z.b) / 2
	note(("   zone %d : x %s a %s (longueur %s) ; bloc des magasins %s a %s (%s de large) ; vitre x %s (ecart au milieu %s) ; cible %d"):format(k, f1(Z.a), f1(Z.b), f1(Z.L), f1(Z.bloc0), f1(Z.bloc1), f1(Z.bloc1 - Z.bloc0), f1(Z.win), f1(Z.win - (Z.a + Z.b) / 2), LONGUEURS[k]))
end

-- ---------------------------------------------------------------- recherche des coupes
local cuts, ins = {}, {} -- cuts : { s, w, zone } ; ins : { t, w, zone }
local resume = {}
local function planRegion(k, r0, r1, need)
	-- bandes libres de [r0 ; r1] : bin de 1 stud bloque si une unite rigide le recouvre ; cout d'une tranche = petites unites qu'elle touche
	local n = math.floor(r1 - r0)
	if n < MIN_SLAB then return {}, need end
	local blocked, small = {}, {}
	for i = 1, n do blocked[i] = false; small[i] = {} end
	for _, U in units do
		if U.x1 > r0 and U.x0 < r1 and U.kind ~= "etire" then
			local i0 = math.max(1, math.floor(U.x0 - r0) + 1)
			local i1 = math.min(n, math.ceil(U.x1 - r0))
			for i = i0, i1 do if U.kind == "rigide" then blocked[i] = true else small[i][U] = true end end
		end
	end
	local runs, i = {}, 1
	while i <= n do
		if not blocked[i] then
			local j = i
			while j + 1 <= n and not blocked[j + 1] do j += 1 end
			if j - i + 1 >= MIN_SLAB then runs[#runs + 1] = { i, j } end
			i = j + 1
		else i += 1 end
	end
	table.sort(runs, function(a, b) return (a[2] - a[1]) > (b[2] - b[1]) end)
	local res, reste = {}, need
	for _, rn in runs do
		if reste < MIN_SLAB - 0.001 or #res >= MAX_SLABS then break end
		local w = math.min(rn[2] - rn[1] + 1, math.ceil(reste))
		if w >= MIN_SLAB or reste < MIN_SLAB then
			local best, bi = math.huge, rn[1]
			for s = rn[1], rn[2] - w + 1 do
				local seen, c = {}, 0
				for b = s, s + w - 1 do for U in small[b] do if not seen[U] then seen[U] = true; c += 1 end end end
				if c < best then best, bi = c, s end
			end
			local wr = math.min(w, reste)
			res[#res + 1] = { s = r0 + bi - 1, w = wr, c = best }
			reste -= wr
		end
	end
	return res, math.max(reste, 0)
end
local atteint = {}
for k = 1, 6 do
	local Z = zone[k]
	local d = Z.L - LONGUEURS[k]
	if math.abs(d) < 0.25 then atteint[k] = Z.L; resume[#resume + 1] = ("zone %d : deja a %s"):format(k, f1(Z.L))
	elseif d > 0 then
		local pre, preReste = planRegion(k, Z.a + EDGE_Z, Z.bloc0 - EDGE_B, d / 2)
		local post, postReste = planRegion(k, Z.bloc1 + EDGE_B, Z.b - EDGE_Z, d / 2)
		-- le reste d'un cote peut etre repris de l'autre, a condition de rester symetrique : sinon la vitrine sort du milieu ; on garde la plus petite moitie atteinte des deux
		local got1, got2 = d / 2 - preReste, d / 2 - postReste
		local got = math.min(got1, got2)
		local function garde(list, g)
			local res, acc = {}, 0
			for _, s in list do
				if acc >= g - 0.001 then break end
				local w = math.min(s.w, g - acc)
				res[#res + 1] = { s = s.s, w = w, c = s.c }
				acc += w
			end
			return res
		end
		local p1, p2 = garde(pre, got), garde(post, got)
		for _, s in p1 do cuts[#cuts + 1] = { s = s.s, w = s.w, zone = k, c = s.c } end
		for _, s in p2 do cuts[#cuts + 1] = { s = s.s, w = s.w, zone = k, c = s.c } end
		atteint[k] = Z.L - 2 * got
		resume[#resume + 1] = ("zone %d : couper %s -> %s atteints (%s avant le bloc en %d tranche(s), %s apres en %d) ; petites pieces touchees %d"):format(k, f1(d), f1(2 * got), f1(got), #p1, f1(got), #p2, (function() local c = 0 for _, s in p1 do c += s.c end for _, s in p2 do c += s.c end return c end)())
	else
		-- insertion de |d| / 2 avant et apres le bloc, la ou aucune unite rigide ne traverse
		local g = -d / 2
		local function pointLibre(r0, r1)
			local mid = (r0 + r1) / 2
			local best, bx0 = math.huge, nil
			for x = math.floor(r0), math.floor(r1) do
				local bad = false
				for _, U in units do if U.kind == "rigide" and U.x0 < x - 0.01 and U.x1 > x + 0.01 then bad = true; break end end
				if not bad and math.abs(x - mid) < best then best, bx0 = math.abs(x - mid), x end
			end
			return bx0
		end
		local t1, t2 = pointLibre(Z.a + EDGE_Z, Z.bloc0 - EDGE_B), pointLibre(Z.bloc1 + EDGE_B, Z.b - EDGE_Z)
		if t1 and t2 then
			ins[#ins + 1] = { t = t1, w = g, zone = k }; ins[#ins + 1] = { t = t2, w = g, zone = k }
			atteint[k] = LONGUEURS[k]
			resume[#resume + 1] = ("zone %d : inserer %s (%s en x %s, %s en x %s)"):format(k, f1(-d), f1(g), f1(t1), f1(g), f1(t2))
		else
			atteint[k] = Z.L
			resume[#resume + 1] = ("zone %d : AUCUN point d'insertion libre (une piece rigide traverse tout x) : reste a %s"):format(k, f1(Z.L))
		end
	end
end
for _, r in resume do note("   " .. r) end
for _, c in cuts do note(("   coupe zone %d : x %s a %s (largeur %s, %d petite(s) piece(s) a rapprocher)"):format(c.zone, f1(c.s), f1(c.s + c.w), f1(c.w), c.c)) end

local function f(x)
	local y = x
	for _, c in cuts do y -= c.w * math.clamp((x - c.s) / c.w, 0, 1) end
	for _, i in ins do if x >= i.t then y += i.w end end
	return y
end

-- ---------------------------------------------------------------- longueurs obtenues, vitrines
local ecart = false
local total = 0
local nouv = {}
for k = 1, 6 do
	local Z = zone[k]
	local L2 = f(Z.b) - f(Z.a)
	total += L2
	local milieu = (f(Z.a) + f(Z.b)) / 2
	local wo = f(Z.win) - milieu
	nouv[k] = { a = f(Z.a), b = f(Z.b), L = L2 }
	note(("   zone %d : %s -> %s (cible %d) ; porte a x %s ; vitre a %s du milieu"):format(k, f1(Z.L), f1(L2), LONGUEURS[k], f1(f(Z.a)), f2(wo)))
	if math.abs(L2 - LONGUEURS[k]) > 0.6 then ecart = true end
	if math.abs(wo) > 0.5 then note(("   ! zone %d : la vitre sort du milieu (%s)"):format(k, f2(wo))); ecart = true end
end
note(("   total %s studs, fin de la zone 6 a x %s ; marche a 44,8 studs/s : %d s"):format(f1(total), f1(f(G[7])), math.floor(total / 44.8 + 0.5)))
local ordreOk = true
for k = 2, 6 do if nouv[k].L < nouv[k - 1].L - 0.6 then ordreOk = false end end
note(("   ordre croissant des longueurs : %s"):format(ordreOk and "oui" or "NON"))

-- ---------------------------------------------------------------- recouvrements des petites unites rapprochees
local deplace = {}
for _, U in units do
	local cx = (U.x0 + U.x1) / 2
	local sh
	if U.kind == "etire" then sh = nil else sh = f(cx) - cx end
	U.shift = sh
	if sh and math.abs(sh) > 0.01 then
		-- piece rapprochee = dans une coupe (le decalage ne vaut pas celui de ses voisins immediats) : on la repere par sa position
		for _, c in cuts do if cx > c.s and cx < c.s + c.w then deplace[#deplace + 1] = U; break end end
	end
end
local nRecouv, exemples = 0, {}
for _, U in deplace do
	local a0, a1 = U.x0 + U.shift, U.x1 + U.shift
	local zlo, zhi = math.huge, -math.huge
	for _, p in U.parts do local _, _, z0, z1 = bx(p); if z0 < zlo then zlo = z0 end if z1 > zhi then zhi = z1 end end
	for _, V in units do
		if V ~= U and V.kind ~= "etire" and V.shift ~= nil then
			local b0, b1 = V.x0 + V.shift, V.x1 + V.shift
			if a0 < b1 - OVERLAP_TOL and a1 > b0 + OVERLAP_TOL then
				local vz0, vz1 = math.huge, -math.huge
				for _, p in V.parts do local _, _, z0, z1 = bx(p); if z0 < vz0 then vz0 = z0 end if z1 > vz1 then vz1 = z1 end end
				if zlo < vz1 - OVERLAP_TOL and zhi > vz0 + OVERLAP_TOL and (V.shift ~= U.shift or math.abs(V.shift) < 0.01) then
					nRecouv += 1
					if #exemples < 8 then exemples[#exemples + 1] = ("%s / %s"):format(U.inst.Name, V.inst.Name) end
				end
			end
		end
	end
end
note(("   %d petite(s) piece(s) rapprochee(s) d'une coupe ; %d recouvrement(s) avec une autre piece (> %s) %s"):format(#deplace, nRecouv, OVERLAP_TOL, #exemples > 0 and (": " .. table.concat(exemples, " ; ")) or ""))
local etires, pieces = 0, 0
for _, U in units do if U.kind == "etire" then etires += 1 end end
note(("   %d pieces plates etirables, %d unites deplacees entieres (dont %d decalees de plus de 0,01)"):format(etires, #units - etires, (function() local c = 0 for _, U in units do if U.shift and math.abs(U.shift) > 0.01 then c += 1 end end return c end)()))

local blocage = {}
if ecart then blocage[#blocage + 1] = "longueur ou vitrine hors cible" end
if nRecouv > 0 then blocage[#blocage + 1] = nRecouv .. " recouvrement(s)" end
if not ordreOk then blocage[#blocage + 1] = "ordre non croissant" end
if #blocage > 0 then
	note("! " .. table.concat(blocage, " ; "))
	if WRITE and not ALLOW_SHORTFALL then note("[MAP036 prog] ECRITURE REFUSEE (ALLOW_SHORTFALL = false). Lire le plan, ajuster LONGUEURS ou regler a la main les zones citees."); return fin() end
end
if not WRITE then note("[MAP036 prog] DRY_RUN termine, rien n'est ecrit. Seuil d'arret pour continuer : 0 recouvrement, longueurs a 0,6 pres, vitrines a 0,5 pres, ordre croissant."); return fin() end

-- ---------------------------------------------------------------- ECRITURE
if not MB then MB = Instance.new("Folder"); MB.Name = "MapBackups"; MB.Parent = SSv end
if MB:FindFirstChild(NOM_SAUV) then note("ARRET : MapBackups/" .. NOM_SAUV .. " existe deja (RESTAURER d'abord)."); return fin() end
local bk = Instance.new("Folder"); bk.Name = NOM_SAUV; bk.Parent = MB
local rec = CHS:TryBeginRecording("MAP036_progression")
local nMove, nStretch, nAttr = 0, 0, 0
local function sauver(p)
	local c = p:Clone()
	for _, d in c:GetDescendants() do for _, tg in Tags:GetTags(d) do Tags:RemoveTag(d, tg) end end
	for _, tg in Tags:GetTags(c) do Tags:RemoveTag(c, tg) end
	c.Parent = bk
end
for i, U in units do
	if U.kind == "etire" then
		local p = U.inst
		local n0, n1 = f(U.x0), f(U.x1)
		if math.abs((n1 - n0) - (U.x1 - U.x0)) > 0.01 or math.abs(n0 - U.x0) > 0.01 then
			p:SetAttribute("Map036P_CF", p.CFrame)
			if math.abs((n1 - n0) - (U.x1 - U.x0)) > 0.01 then
				p:SetAttribute("Map036P_Size", p.Size)
				sauver(p)
				local s = p.Size
				if math.abs(p.CFrame.RightVector.X) > 0.999 then p.Size = Vector3.new(math.max(n1 - n0, 0.05), s.Y, s.Z) else p.Size = Vector3.new(s.X, s.Y, math.max(n1 - n0, 0.05)) end
				nStretch += 1
			end
			local pos = p.Position
			p.CFrame = p.CFrame + Vector3.new((n0 + n1) / 2 - pos.X, 0, 0)
			nMove += 1
		end
	elseif U.shift and math.abs(U.shift) > 0.001 then
		local sh = Vector3.new(U.shift, 0, 0)
		for _, p in U.parts do
			if p:GetAttribute("Map036P_CF") == nil then p:SetAttribute("Map036P_CF", p.CFrame) end
			p.CFrame = p.CFrame + sh
		end
		nMove += 1
	end
	if i % 3000 == 0 then task.wait() end
end
-- attributs en x absolu
for _, r in roots do
	for _, d in r:GetDescendants() do
		for name, v in d:GetAttributes() do
			local t = typeof(v)
			if ABS_VEC[name] and t == "Vector3" then d:SetAttribute("Map036P_AV_" .. name, v); d:SetAttribute(name, Vector3.new(f(v.X), v.Y, v.Z)); nAttr += 1
			elseif ABS_VEC[name] and t == "CFrame" then d:SetAttribute("Map036P_AV_" .. name, v); d:SetAttribute(name, v + Vector3.new(f(v.X) - v.X, 0, 0)); nAttr += 1
			elseif ABS_X[name] and t == "number" then d:SetAttribute("Map036P_AV_" .. name, v); d:SetAttribute(name, f(v)); nAttr += 1 end
		end
	end
end
for k = 1, 6 do
	local zf = mapF:FindFirstChild("Zone_" .. k)
	if zf then zf:SetAttribute("Map036_Long", nouv[k].L) end
end
if rec then CHS:FinishRecording(rec, Enum.FinishRecordingOperation.Commit) end
note(("[MAP036 prog] ECRIT : %d unites deplacees, %d pieces etirees (clones dans MapBackups/%s), %d attributs absolus recales. Zones : %s. Suite : bounds_invisible.luau, map036_99_controle.luau, save_place."):format(nMove, nStretch, NOM_SAUV, nAttr, (function() local t = {} for k = 1, 6 do t[k] = f1(nouv[k].L) end return table.concat(t, " / ") end)()))
return fin()
