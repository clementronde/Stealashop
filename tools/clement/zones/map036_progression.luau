--!nocheck
-- MAP-036 (13/12 soir), PLAN V3 de l'etape 2 : PROGRESSION DES LONGUEURS DE ZONE 115 / 190 / 205 / 220 / 235 / 250, zone par zone, depuis N'IMPORTE QUEL etat du couloir.
-- Remplace les deux versions precedentes : (1) la coupe par tranches libres (refusee le 3e passage : une piece rigide traverse chaque tranche), (2) map036_zone_compresser.luau
-- (unites rigides rapprochees : 113 recouvrements a 205 en zone 3). Ce script ne rapproche jamais deux pieces rigides : il applique UNE fonction G(x) croissante a TOUTES les pieces
-- de la zone, donc deux pieces qui ne se touchaient pas ne peuvent plus se toucher (0 nouveau recouvrement par construction). Il ne coupe pas de tranche : il en fait l'equivalent partout.
--   * ZoneGate_k = L (debut), ZoneGate_k+1 (ou fin du couloir) = R, T = cible, wx = x moyen des vitres de la zone, [A ; B] = emprise en x de TOUTES les pieces des magasins de la zone ;
--   * sh = L + T/2 - wx : decalage rigide des magasins (la vitrine est a L + T/2, ecart 0 ; salle, vitre, Bounds, ShelfSlot, GuardSpawn, interieur : INCHANGES, seul x bouge) ;
--   * G(x) = x pour x <= L ; L + sL (x - L) sur [L ; A] ; x + sh sur [A ; B] (translation pure : pente 1) ; B + sh + sR (x - B) sur [B ; R] ; x + delta pour x >= R (delta = T - (R - L)) ;
--     sL et sR sont les echelles en x de tout ce qui n'est pas un magasin (facades, sols, decor), entre SO_MIN et SO_MAX ; y et z ne changent JAMAIS (face des vitres a |z| 64, rue de 128) ;
--   * piece alignee sur l'axe x (un axe local parallele a x : tourner autour de x est permis) : ses deux bords en x passent par G (taille et centre) = « recoupee » (sols, bandes, facades, toits) ;
--     piece non alignee (tournee d'un angle quelconque autour de y ou z) ou Ball : TRANSLATEE de G(centre) - centre, jamais etiree ; PNJ (Humanoid) : PivotTo de G(pivot) - pivot ; point du jeu
--     (NightPatrol, TruckSpawn, FortuneVaultSpawn, GuardSpawn, WitnessPath*, InfoPoint, ReqSignPoint, ZoneGate_k) : translate ; les zones suivantes : decalees de delta, rien d'autre ;
--   * WorldPivot des modeles sans PrimaryPart recale par G (ancien pivot dans Map036_PivotAvant) ; attributs en x absolu (ShutterClosedPivot, Map032_Avant, OrigX, Map033_OrigX) par G
--     (l'ancien dans Map036_Orig_<nom>) ; Map/LimitesInvisibles par G. Aucun nom, aucun tag, aucun enfant du contrat, aucune piece creee ni retiree. Textures (StudsPerTile) et briques : en studs,
--     elles gardent leur taille (rien ne s'etire) ; seuls les Decal et les SurfaceAppearance de maillage suivent la piece.
-- Pourquoi pas de coupe : le DRY_RUN du 13/12 (3e passage) ne trouve aucune tranche libre dans les zones 2, 4, 5, 6 (rangees d'immeubles continues, coques, sols). La zone se raccourcit donc
-- sur toute sa longueur, hors magasins. L'echelle des facades vaut sL / sR : 0,87 en zone 3 (225 -> 205), 0,94 en zone 4, 0,92 en zone 5, 0,73 en zone 6 si on veut 250.
-- CORRECTION du 13/12 nuit (cause des « nouveaux recouvrements » 6/16/39/14 et du plafond de 265 en zone 6, voir MAP-036.md) :
--  (1) le NOYAU RIGIDE d'un magasin n'est plus toute l'emprise du modele (colonnades, ailes, boucliers, ornements de toit : 121,7 en zone 6) mais ses Bounds +- CORE_MARGIN (67,5 + 1) ;
--      le reste du modele de magasin est du decor, recoupe par G comme les facades voisines ; zone 6 a SO_MIN 0,73 : environ 250,6 (TOL_T accepte jusqu'a 1 stud de manque) ;
--  (2) une piece TOURNEE n'est plus seulement translatee (elle gardait sa largeur pendant que ses voisines se comprimaient : elles se chevauchaient) : ses axes locaux qui ont une
--      composante en x sont reduits de la pente locale de G (SHRINK_NONALIGNED), son bord devient l'image de son bord ; une boule est reduite en tout sens ; un cylindre debout reste rond ;
--  (3) les recouvrements se mesurent sur les VOLUMES ORIENTES (SAT, profondeur > PEN) et non plus sur des boites alignees (le coin vide d'une piece a 45 degres comptait) ;
--  (4) un PNJ pris dans un decor apres le recalage est glisse en x (NPC_SEARCH) ; ceux qu'on ne degage pas sont listes (NPC_UNRESOLVED_MAX).
-- ANCIENNE LIMITE (plan v3 initial) : SO_MIN = 0,80. En dessous, une facade devient trop etroite : la zone se limite a T_min (zone 6 : environ 268 au lieu de 250). Le DRY_RUN donne T_min et le tableau « longueur atteinte
-- selon l'echelle ». ALLOW_SHORTFALL = true accepte T_min ; sinon l'ecriture est REFUSEE. Pour descendre plus bas : baisser SO_MIN (decision de Clement : facades plus elancees).
-- Controles du DRY_RUN (l'ecriture est REFUSEE si l'un echoue) : emprise des magasins dans la zone ; echelle entre SO_MIN et SO_MAX (ou ALLOW_SHORTFALL) ; NOUVEAUX recouvrements (pieces non
-- alignees et PNJ contre toute piece visible, boites alignees, plus de 0,5 sur les 3 axes, qui ne se recouvraient pas avant) <= OVERLAP_MAX (0) ; pieces ramenees sous 0,05 : 0 de plus.
-- (le DRY_RUN affiche aussi : noyau rigide / emprise totale des modeles de magasin, pieces tournees reduites ou translatees, PNJ glisses, tolerance de longueur)
-- ZONES = { 3, 4, 5, 6 } est le lot (zone 2 : T = 190 deja, mettre 2 en tete pour recentrer la vitre du navire si le Chef le veut ; zone 1 : T = 115, a decider). L'analyse de chaque zone est
-- valable sur l'etat actuel (la zone d'avant ne fait que decaler rigidement les suivantes) : un seul DRY_RUN chiffre tout le lot. L'ecriture (DRY_RUN = false ET ALLOW_WRITE = true) refait
-- l'analyse zone par zone sur l'etat vivant puis ecrit ; une zone refusee arrete le lot (les zones deja ecrites restent : MODE = "RESTAURER" remet tout).
-- Sauvegarde : ServerStorage/MapBackups/<DATE>_map036_progression_avant (zones >= la premiere du lot + LimitesInvisibles, clones sans tags, attribut Map036_Tags). Garde : DEV (131580149465482)
-- ou LAB (univers 10779757060), Edit seulement. Ne touche jamais Map/Hub, Map/Entry (NightWall), Map/Bounds_Invisible, Lighting, src/, scripts.
-- APRES : map036_pnj_recaler.luau, tools/clement/map/bounds_serres.luau, map036_99_controle.luau, zfight_check.luau, ContractChecker, save_place, journal.
local DRY_RUN = true
local ALLOW_WRITE = false
local ALLOW_SHORTFALL = false
local MODE = "PROGRESSION" -- ou "RESTAURER"
local ZONES = { 3, 4, 5, 6 }
local TARGETS = { [1] = 115, [2] = 190, [3] = 205, [4] = 220, [5] = 235, [6] = 250 }
local SO_MIN = 0.73 -- echelle minimale des facades en x (decision de Clement 13/12 soir : facades etroites, zone 6 a 250)
local TOL_T = 1.0 -- une zone qui manque sa cible de moins de TOL_T studs au plus serre (SO_MIN) est acceptee (0,73 donne 250,4 en zone 6)
local CORE_MARGIN = 0.5 -- le NOYAU rigide d'un magasin = x de ses Bounds +- CORE_MARGIN ; le reste du modele (colonnades, ailes, ornements de toit) est du decor recoupe
local PEN = 0.5 -- profondeur de recouvrement (SAT sur les vrais volumes orientes) au-dela de laquelle deux pieces « se chevauchent »
local SHRINK_NONALIGNED = true -- une piece tournee est reduite dans ses axes locaux selon la pente locale de G (au lieu d'etre seulement translatee)
local NUDGE_X = 8 -- une piece tournee qui se recouvre encore apres le recalage est decalee en x (+-NUDGE_X, pas de 0,5) et au besoin relevee (NUDGE_Y), a la place libre la plus proche
local NUDGE_Y = 3
local NUDGE_PASSES = 3
local NPC_SEARCH = 10 -- un PNJ pris dans un decor apres le recalage est glisse en x de 1 en 1 jusqu'a +-NPC_SEARCH
local NPC_UNRESOLVED_MAX = 4 -- PNJ qu'on n'arrive pas a degager (listes, a deplacer a la main par pnj_recaler) : au-dela, ecriture refusee
local SO_MAX = 1.12
local OVERLAP_MAX = 0
local TINY = 0.05
local TINY_MAX = 750 -- pieces ramenees au plancher acceptees (decision du Chef : 750)
local FLAT_T, FLAT_TOP = 6, 10
local PLAY_Z = 175
local GAP_INFO = 6
local MAX_LIST = 12
local DATE = "2026-12-13"
local BK_NAME = DATE .. "_map036_progression_avant"
local DEV_PLACE_ID = 131580149465482
local LAB_UNIVERSE_ID = 10779757060
local ABS_VEC = { ShutterClosedPivot = true, Map032_Avant = true }
local ABS_X = { OrigX = true, Map033_OrigX = true }
local POINT_PATTERNS = { "^NightPatrol", "^TruckSpawn", "^FortuneVaultSpawn", "^GuardSpawn", "^GuardPatrol", "^WitnessPath", "^InfoPoint", "^ReqSignPoint", "^HealthBarPoint", "^ZoneGate" }
local POINT_FOLDERS = { WitnessPaths = true, Trajets = true, Rondes_Nuit = true }
local POINT_TAGS = { "NightPatrol", "TruckSpawn", "FortuneVaultSpawn", "ZoneGate" }

local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
local function f1(x) return string.format("%.1f", x) end
local function f2(x) return string.format("%.2f", x) end
local Tags = game:GetService("CollectionService")
local SSv = game:GetService("ServerStorage")
local CHS = game:GetService("ChangeHistoryService")

if game.PlaceId ~= DEV_PLACE_ID and game.GameId ~= LAB_UNIVERSE_ID then note("[PROG] ARRET : ni le DEV ni le LAB, rien touche."); return fin() end
if game:GetService("RunService"):IsRunning() then note("[PROG] ARRET : Play en cours, Edit seulement."); return fin() end
local mapF = workspace:FindFirstChild("Map")
local corr = workspace:FindFirstChild("Greybox") and workspace.Greybox:FindFirstChild("Corridor")
if not mapF or not corr then note("[PROG] ARRET : Map ou Greybox/Corridor absent."); return fin() end
local WRITE = (not DRY_RUN) and ALLOW_WRITE
local MB = SSv:FindFirstChild("MapBackups")
local lim = mapF:FindFirstChild("LimitesInvisibles")
note(("[PROG] %s : %s ; zones %s ; cibles %s ; echelle des facades entre %s et %s"):format(MODE, MODE == "RESTAURER" and (WRITE and "RESTAURATION" or "RESTAURATION (simulation)") or (WRITE and "ECRITURE" or "DRY_RUN (rien n'est ecrit)"), table.concat(ZONES, ","), table.concat(TARGETS, "/"), f2(SO_MIN), f2(SO_MAX)))

-- ---------------------------------------------------------------- RESTAURER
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
			if WRITE then
				local back = c:Clone()
				back.Name = cur.Name
				local function retag(d) local t = d:GetAttribute("Map036_Tags"); if t then for tg in t:gmatch("[^,]+") do Tags:AddTag(d, tg) end d:SetAttribute("Map036_Tags", nil) end end
				retag(back)
				for _, d in back:GetDescendants() do retag(d) end
				back:SetAttribute("Map036_Src", nil)
				cur:Destroy()
				back.Parent = parent
				n += 1
			end
		else note("! " .. tostring(key) .. " : cible introuvable") end
	end
	note(("[PROG] RESTAURER %s : %d dossiers remis. Refaire ensuite pnj_recaler, bounds_serres, 99_controle."):format(WRITE and "fait" or "(simulation)", n))
	return fin()
end

-- ---------------------------------------------------------------- outils
local function bx(p)
	local c, s = p.CFrame, p.Size
	local r, u, l = c.RightVector, c.UpVector, c.LookVector
	local hx = (math.abs(r.X) * s.X + math.abs(u.X) * s.Y + math.abs(l.X) * s.Z) / 2
	local hy = (math.abs(r.Y) * s.X + math.abs(u.Y) * s.Y + math.abs(l.Y) * s.Z) / 2
	local hz = (math.abs(r.Z) * s.X + math.abs(u.Z) * s.Y + math.abs(l.Z) * s.Z) / 2
	return c.Position.X - hx, c.Position.X + hx, c.Position.Y - hy, c.Position.Y + hy, c.Position.Z - hz, c.Position.Z + hz
end
local function xAxis(p) -- indice (1 X, 2 Y, 3 Z) de l'axe local parallele a l'axe x du monde, ou nil
	local c = p.CFrame
	local vs = { c.RightVector, c.UpVector, c.LookVector }
	for i = 1, 3 do if math.abs(vs[i].X) > 0.9995 then return i end end
	return nil
end
local function comp(sz, i) return i == 1 and sz.X or (i == 2 and sz.Y or sz.Z) end
local function ov(a1, a2, b1, b2) return math.min(a2, b2) - math.max(a1, b1) end
local function isPoint(p, rootInst)
	for _, pat in POINT_PATTERNS do if p.Name:match(pat) then return true end end
	for _, tg in POINT_TAGS do if Tags:HasTag(p, tg) then return true end end
	local a = p.Parent
	while a and a ~= rootInst and a ~= workspace do
		if POINT_FOLDERS[a.Name] or a.Name:match("^ZoneGate") then return true end
		a = a.Parent
	end
	return false
end
local function groupOf(p, rootInst)
	local chain = {}
	local a = p
	while a and a ~= rootInst and a ~= workspace do table.insert(chain, 1, a.Name); a = a.Parent end
	return (rootInst and rootInst.Name or "?") .. "/" .. (chain[1] or "") .. (chain[2] and ("/" .. chain[2]) or "")
end

-- boite englobante alignee d'un volume oriente (cf, size)
local function aabbOf(cf, sz)
	local r, u, l = cf.RightVector, cf.UpVector, cf.LookVector
	local hx = (math.abs(r.X) * sz.X + math.abs(u.X) * sz.Y + math.abs(l.X) * sz.Z) / 2
	local hy = (math.abs(r.Y) * sz.X + math.abs(u.Y) * sz.Y + math.abs(l.Y) * sz.Z) / 2
	local hz = (math.abs(r.Z) * sz.X + math.abs(u.Z) * sz.Y + math.abs(l.Z) * sz.Z) / 2
	local p = cf.Position
	return p.X - hx, p.X + hx, p.Y - hy, p.Y + hy, p.Z - hz, p.Z + hz
end
-- profondeur de recouvrement de deux volumes ORIENTES (SAT, 15 axes) : > 0 = ils se recouvrent de cette profondeur, <= 0 = separes
local function pen(ca, sa, cb, sb)
	local A = { ca.RightVector, ca.UpVector, ca.LookVector }
	local B = { cb.RightVector, cb.UpVector, cb.LookVector }
	local ah = { sa.X / 2, sa.Y / 2, sa.Z / 2 }
	local bh = { sb.X / 2, sb.Y / 2, sb.Z / 2 }
	local d = cb.Position - ca.Position
	local best = math.huge
	local function test(ax)
		local m = ax.Magnitude
		if m < 1e-3 then return true end
		ax = ax / m
		local ra, rb = 0, 0
		for i = 1, 3 do ra += ah[i] * math.abs(A[i]:Dot(ax)); rb += bh[i] * math.abs(B[i]:Dot(ax)) end
		local o = ra + rb - math.abs(d:Dot(ax))
		if o < best then best = o end
		return o > 0
	end
	for i = 1, 3 do if not test(A[i]) then return best end end
	for i = 1, 3 do if not test(B[i]) then return best end end
	for i = 1, 3 do for j = 1, 3 do if not test(A[i]:Cross(B[j])) then return best end end end
	return best
end

-- ---------------------------------------------------------------- analyse d'une zone (etat vivant) : renvoie un plan, n'ecrit rien
local function analyse(Z)
	local P = { Z = Z, ok = true, lines = {}, done = false }
	local function ln(s) P.lines[#P.lines + 1] = s end
	local function bad(s) P.ok = false; ln("! " .. s) end
	local T = TARGETS[Z]
	if not T then bad("pas de cible pour la zone " .. tostring(Z)); return P end
	local gateX = {}
	for _, t in Tags:GetTagged("ZoneGate") do
		local zk = t:GetAttribute("Zone")
		if type(zk) == "number" and t:IsDescendantOf(workspace) then
			local cf
			if t:IsA("Model") then cf = t:GetBoundingBox() elseif t:IsA("BasePart") then cf = t.CFrame end
			if cf then gateX[zk] = cf.Position.X end
		end
	end
	for k = 1, 6 do if not gateX[k] then bad(("ZoneGate de la zone %d absente"):format(k)); return P end end
	local z6 = mapF:FindFirstChild("Zone_6")
	local cfin = z6 and z6:FindFirstChild("Collision_Fin", true)
	if not (cfin and cfin:IsA("BasePart")) then bad("Collision_Fin absent (fin du couloir)"); return P end
	local _, finX = bx(cfin)
	gateX[7] = finX
	local L, R = gateX[Z], gateX[Z + 1]
	local len = R - L
	P.L, P.R, P.len = L, R, len

	-- magasins de la zone
	local stores, inStore = {}, {}
	for _, m in Tags:GetTagged("NPCStore") do
		if m:IsDescendantOf(mapF) and tonumber(m:GetAttribute("Zone")) == Z then stores[#stores + 1] = m end
	end
	table.sort(stores, function(a, b) return a:GetFullName() < b:GetFullName() end)
	if #stores == 0 then bad("aucun NPCStore de la zone " .. Z); return P end
	-- NOYAU rigide = x des Bounds de chaque magasin +- CORE_MARGIN (salle, vitre, porte, enseigne, interieur). Tout le reste du modele de magasin
	-- (colonnades, ailes, ornements de toit, boucliers...) est du DECOR : recoupe par G comme une facade voisine (le plan v3 initial prenait toute
	-- l'emprise du modele, 121,7 en zone 6, d'ou T_min 265 au lieu de 250 : c'est la cause du plafond de la zone 6).
	local A, B = math.huge, -math.huge
	local fA, fB = math.huge, -math.huge
	local wsum, nw = 0, 0
	for _, m in stores do
		local b = m:FindFirstChild("Bounds")
		if not (b and b:IsA("BasePart")) then bad(m.Name .. " : Bounds absent"); return P end
		local bx0, bx1 = bx(b)
		if bx0 - CORE_MARGIN < A then A = bx0 - CORE_MARGIN end
		if bx1 + CORE_MARGIN > B then B = bx1 + CORE_MARGIN end
		for _, d in m:GetDescendants() do
			if d:IsA("BasePart") then
				inStore[d] = m
				if d.Size.Magnitude < 400 then
					local x0, x1 = bx(d)
					if x0 < fA then fA = x0 end
					if x1 > fB then fB = x1 end
				end
			end
		end
		local w = m:FindFirstChild("Window")
		if w and w:IsA("BasePart") then wsum += w.Position.X; nw += 1 end
	end
	if nw == 0 then bad("aucune vitre (Window) dans les magasins de la zone"); return P end
	local wx = wsum / nw
	if A <= L + 1 or B >= R - 1 then bad(("noyau des magasins x %s a %s hors de la zone %s a %s"):format(f1(A), f1(B), f1(L), f1(R))); return P end
	local function isCore(d) local x0, x1 = bx(d); return x0 >= A - 0.05 and x1 <= B + 0.05 end
	-- les pieces du contrat doivent toutes etre dans le noyau (elles ne bougent que d'un bloc)
	local nCoreOut = 0
	for d, m in inStore do if not isCore(d) then nCoreOut += 1 end end
	for _, m in stores do
		for _, nm in { "Window", "WindowFractured", "Shutter", "Door", "Bounds", "SignPart", "Floor" } do
			local c = m:FindFirstChild(nm)
			if c then
				local parts = c:IsA("BasePart") and { c } or {}
				for _, d in c:GetDescendants() do if d:IsA("BasePart") then parts[#parts + 1] = d end end
				for _, d in parts do if not isCore(d) then bad(("%s : %s sort du noyau x %s a %s (piece du contrat, ne peut pas etre recoupee)"):format(m.Name, d:GetFullName():gsub("^Workspace%.", ""), f1(A), f1(B))); break end end
			end
		end
	end
	P.stores, P.wx, P.A, P.B = stores, wx, A, B
	ln(("   noyau rigide des magasins : x %s a %s (%s, Bounds +- %s) ; emprise totale des modeles de magasin x %s a %s (%s) ; %d pieces de magasin hors noyau traitees en decor."):format(f1(A), f1(B), f1(B - A), tostring(CORE_MARGIN), f1(fA), f1(fB), f1(fB - fA), nCoreOut))

	-- echelle et longueur atteignable
	local function tOf(so) return 2 * math.max(so * (A - L) + (wx - A), so * (R - B) + (B - wx)) end
	local tMin = tOf(SO_MIN)
	local tMax = 2 * math.min(SO_MAX * (A - L) + (wx - A), SO_MAX * (R - B) + (B - wx))
	local Teff = T
	local short = false
	local tolOk = false
	if T < tMin then Teff = tMin; short = true; tolOk = (tMin - T) <= TOL_T elseif T > tMax then Teff = tMax; short = true end
	local sh = L + Teff / 2 - wx
	local sL = (A + sh - L) / (A - L)
	local sR = (L + Teff - B - sh) / (R - B)
	local delta = Teff - len
	P.Teff, P.sh, P.delta, P.sL, P.sR = Teff, sh, delta, sL, sR
	local function G(x)
		if x <= L then return x end
		if x >= R then return x + delta end
		if x <= A then return L + sL * (x - L) end
		if x <= B then return x + sh end
		return B + sh + sR * (x - B)
	end
	P.G = G
	local tbl = {}
	for _, so in { 0.95, 0.90, 0.85, 0.80, 0.75, 0.70 } do tbl[#tbl + 1] = ("%s -> %s"):format(f2(so), f1(tOf(so))) end
	ln(("zone %d : L %s, R %s, longueur %s -> cible %d%s ; vitres a x %s (milieu actuel %s) ; emprise des magasins x %s a %s (%s)."):format(Z, f1(L), f1(R), f1(len), T, short and (" -> ATTEINTE " .. f1(Teff)) or "", f1(wx), f1((L + R) / 2), f1(A), f1(B), f1(B - A)))
	ln(("   magasins decales de %s ; echelle des facades : avant les magasins %s, apres %s ; zones suivantes decalees de %s ; longueur atteinte selon l'echelle des facades : %s"):format(f2(sh), f2(sL), f2(sR), f2(delta), table.concat(tbl, " ; ")))
	if short then
		if T < tMin then
			local msg = ("la cible %d demande une echelle de %s (avant) / %s (apres) : sous SO_MIN %s ; plus court possible %s"):format(T, f2((T / 2 - (wx - A)) / (A - L)), f2((T / 2 - (B - wx)) / (R - B)), f2(SO_MIN), f1(tMin))
			if tolOk then ln(("   tolerance : la cible %d manque de %s studs au plus serre (SO_MIN %s), accepte (TOL_T %s) : la zone fera %s."):format(T, f2(tMin - T), f2(SO_MIN), f2(TOL_T), f1(tMin)))
			elseif ALLOW_SHORTFALL then ln("   ATTENTION (ALLOW_SHORTFALL) : " .. msg) else bad(msg .. " : ecriture refusee (ALLOW_SHORTFALL = true pour accepter " .. f1(tMin) .. ")") end
		else
			local msg = ("la cible %d depasse l'etirement permis (SO_MAX %s) : plus long possible %s"):format(T, f2(SO_MAX), f1(tMax))
			if ALLOW_SHORTFALL then ln("   ATTENTION (ALLOW_SHORTFALL) : " .. msg) else bad(msg) end
		end
	end
	if math.abs(len - Teff) < 0.5 and math.abs(sh) < 0.5 then ln("   rien a faire : la zone est deja a la bonne longueur et la vitre est au milieu."); P.nothing = true; return P end

	-- inventaire des pieces
	local roots = {}
	for k = Z, 6 do
		local a, b = mapF:FindFirstChild("Zone_" .. k), corr:FindFirstChild("Zone_" .. k)
		if a then roots[#roots + 1] = { inst = a, key = "Map/Zone_" .. k, zone = k } end
		if b then roots[#roots + 1] = { inst = b, key = "Greybox/Corridor/Zone_" .. k, zone = k } end
	end
	P.roots = roots
	local npcSet = {}
	for _, r in roots do for _, d in r.inst:GetDescendants() do if d:IsA("Humanoid") and d.Parent and d.Parent:IsA("Model") then npcSet[d.Parent] = true end end end
	local function inNPC(inst) local p = inst; while p and p ~= workspace do if npcSet[p] then return p end p = p.Parent end return nil end
	P.npcSet = npcSet

	local scaleOps, shiftOps, follow, npcOps = {}, {}, {}, {}
	local solid = {}
	local cnt = { RECOUPEES = 0, MAGASIN = 0, NON_ALIGNEES = 0, REDUITES = 0, POINTS = 0, PNJ = 0, SUIVANTES = 0, TROP_FINES = 0 }
	local nonxGroups = {}
	local nid = 0
	local function addPart(p, rootInst)
		local x0, x1, y0, y1, z0, z1 = bx(p)
		local store = inStore[p]
		local rigid = store and isCore(p)
		local npc = inNPC(p)
		if npc then return end
		local entry
		if rigid then
			if math.abs(sh) > 1e-6 then shiftOps[#shiftOps + 1] = { p = p, dx = sh } end
			cnt.MAGASIN += 1
			entry = { x0 = x0, x1 = x1, nx0 = x0 + sh, nx1 = x1 + sh }
		elseif isPoint(p, rootInst) then
			local c = p.Position.X
			local d = G(c) - c
			if math.abs(d) > 1e-6 then shiftOps[#shiftOps + 1] = { p = p, dx = d } end
			cnt.POINTS += 1
		else
			local idx = xAxis(p)
			local ball = p:IsA("Part") and p.Shape == Enum.PartType.Ball
			if idx and not ball then
				local n0, n1 = G(x0), G(x1)
				local changed = math.abs(n0 - x0) > 1e-6 or math.abs(n1 - x1) > 1e-6
				local szi = comp(p.Size, idx)
				local newI = math.max(n1 - n0, math.min(TINY, szi))
				if szi >= TINY and (n1 - n0) < TINY then cnt.TROP_FINES += 1 end
				local sz = { p.Size.X, p.Size.Y, p.Size.Z }
				sz[idx] = newI
				-- un cylindre debout (axe local X vertical) reste rond : son autre diametre horizontal suit le premier
				if p:IsA("Part") and p.Shape == Enum.PartType.Cylinder and idx ~= 1 and szi > 0 then
					local other = idx == 2 and 3 or 2
					sz[other] = math.max(sz[other] * newI / szi, math.min(TINY, sz[other]))
				end
				local newSize = Vector3.new(sz[1], sz[2], sz[3])
				local c = p.CFrame
				if changed then
					scaleOps[#scaleOps + 1] = { p = p, size = newSize, pos = Vector3.new((n0 + n1) / 2, c.Position.Y, c.Position.Z), rot = c - c.Position }
					cnt.RECOUPEES += 1
				end
				entry = { x0 = x0, x1 = x1, nx0 = n0, nx1 = n1 }
			else
				-- piece tournee (ou boule) : sa position suit G ; si SHRINK_NONALIGNED, ses axes locaux qui ont une composante en x sont reduits de la pente
				-- locale de G sur son etendue (meme effet qu'une piece alignee : son bord est l'image du bord d'origine), le bas de la boite reste a sa hauteur.
				local c = p.CFrame
				local g0, g1 = G(x0), G(x1)
				local se = (x1 - x0) > 1e-6 and (g1 - g0) / (x1 - x0) or 1
				local sz0 = p.Size
				local newPos, newSize = nil, sz0
				local opRef
				if SHRINK_NONALIGNED and math.abs(se - 1) > 0.002 and se > 0.05 then
					local f = { 1, 1, 1 }
					if ball then f = { se, se, se }
					else
						local vs = { c.RightVector, c.UpVector, c.LookVector }
						for i = 1, 3 do if math.abs(vs[i].X) > 0.05 then f[i] = se end end
					end
					newSize = Vector3.new(math.max(sz0.X * f[1], math.min(TINY, sz0.X)), math.max(sz0.Y * f[2], math.min(TINY, sz0.Y)), math.max(sz0.Z * f[3], math.min(TINY, sz0.Z)))
					local _, _, ny0, ny1 = aabbOf(c, newSize)
					local hy = (ny1 - ny0) / 2
					newPos = Vector3.new((g0 + g1) / 2, y0 + hy, c.Position.Z)
					opRef = { p = p, size = newSize, pos = newPos, rot = c - c.Position }
					scaleOps[#scaleOps + 1] = opRef
					cnt.REDUITES += 1
					local g = groupOf(p, rootInst)
					nonxGroups[g] = (nonxGroups[g] or 0) + 1
				else
					local cx = p.Position.X
					local d = G(cx) - cx
					opRef = { p = p, dx = d, dy = 0 }
					shiftOps[#shiftOps + 1] = opRef
					if math.abs(d) > 1e-6 then
						cnt.NON_ALIGNEES += 1
						local g = groupOf(p, rootInst)
						nonxGroups[g] = (nonxGroups[g] or 0) + 1
					end
					newPos = c.Position + Vector3.new(d, 0, 0)
				end
				local cf1 = CFrame.new(newPos) * (c - c.Position)
				local a0, a1, b0, b1, d0, d1 = aabbOf(cf1, newSize)
				entry = { x0 = x0, x1 = x1, nx0 = a0, nx1 = a1, exc = true, cf0 = c, s0 = sz0, cf1 = cf1, s1 = newSize, ny0 = b0, ny1 = b1, nz0 = d0, nz1 = d1, op = opRef }
			end
		end
		if entry and p.Transparency < 0.95 then
			local th = math.min(p.Size.X, p.Size.Y, p.Size.Z)
			local flat = th <= FLAT_T and y1 <= FLAT_TOP and not entry.exc
			if not flat then
				entry.y0, entry.y1, entry.z0, entry.z1, entry.p, entry.store = y0, y1, z0, z1, p, rigid and store or nil
				entry.ny0 = entry.ny0 or y0
				entry.ny1 = entry.ny1 or y1
				entry.nz0 = entry.nz0 or z0
				entry.nz1 = entry.nz1 or z1
				nid += 1
				entry.id = nid
				solid[#solid + 1] = entry
			end
		end
	end
	for _, r in roots do
		if r.zone == Z then
			for _, d in r.inst:GetDescendants() do if d:IsA("BasePart") then addPart(d, r.inst) end end
		else
			for _, d in r.inst:GetDescendants() do if d:IsA("BasePart") and not inNPC(d) then follow[#follow + 1] = d; cnt.SUIVANTES += 1 end end
		end
	end
	if lim then for _, d in lim:GetDescendants() do if d:IsA("BasePart") then addPart(d, lim) end end end
	local npcHere = {}
	for m in npcSet do
		local rootOf
		for _, r in roots do if m:IsDescendantOf(r.inst) then rootOf = r end end
		if rootOf then
			if rootOf.zone == Z then
				local c = m:GetPivot().Position.X
				local e = { m = m, base = G(c) - c, dx = G(c) - c }
				local a0, a1, b0, b1, d0, d1 = math.huge, -math.huge, math.huge, -math.huge, math.huge, -math.huge
				for _, d in m:GetDescendants() do
					if d:IsA("BasePart") and d.Transparency < 0.95 then
						local x0, x1, y0, y1, z0, z1 = bx(d)
						a0, a1, b0, b1, d0, d1 = math.min(a0, x0), math.max(a1, x1), math.min(b0, y0), math.max(b1, y1), math.min(d0, z0), math.max(d1, z1)
					end
				end
				e.box = { a0, a1, b0, b1, d0, d1 }
				npcOps[#npcOps + 1] = e
				npcHere[#npcHere + 1] = e
				cnt.PNJ += 1
			else
				npcOps[#npcOps + 1] = { m = m, dx = delta }
			end
		end
	end
	ln(("   pieces : %d recoupees (aux deux bords en x), %d de magasin deplacees en bloc (noyau), %d tournees reduites (axes locaux x pente de G), %d tournees seulement translatees, %d points du jeu translates, %d PNJ, %d pieces des zones suivantes decalees, %d recoupees ramenees au plancher de %s."):format(cnt.RECOUPEES, cnt.MAGASIN, cnt.REDUITES, cnt.NON_ALIGNEES, cnt.POINTS, cnt.PNJ, cnt.SUIVANTES, cnt.TROP_FINES, tostring(TINY)))
	if cnt.NON_ALIGNEES + cnt.REDUITES > 0 then
		local arr = {}
		for g, n in nonxGroups do arr[#arr + 1] = { g, n } end
		table.sort(arr, function(a, b) return a[2] > b[2] end)
		local sl = {}
		for i = 1, math.min(6, #arr) do sl[#sl + 1] = ("%s %d"):format(arr[i][1], arr[i][2]) end
		ln("   pieces tournees par groupe : " .. table.concat(sl, " ; "))
	end
	if cnt.TROP_FINES > TINY_MAX then bad(("%d pieces ramenees au plancher de %s apres le recoupage (limite %d)"):format(cnt.TROP_FINES, tostring(TINY), TINY_MAX)) end

	-- NOUVEAUX recouvrements : pieces tournees (volumes ORIENTES, profondeur > PEN, SAT) contre toute piece visible non plate, qui ne se recouvraient pas avant.
	-- (l'ancien test comparait des boites alignees : le coin vide d'une piece a 45 degres comptait comme un recouvrement)
	local function boxOf(e, after)
		if e.exc then if after then return e.cf1, e.s1 else return e.cf0, e.s0 end end
		local a0, a1 = e.x0, e.x1
		local b0, b1, d0, d1 = e.y0, e.y1, e.z0, e.z1
		if after then a0, a1 = e.nx0, e.nx1 end
		return CFrame.new((a0 + a1) / 2, (b0 + b1) / 2, (d0 + d1) / 2), Vector3.new(a1 - a0, b1 - b0, d1 - d0)
	end
	local exc = {}
	for _, e in solid do if e.exc then exc[#exc + 1] = e end end
	local function detect()
		local pairs_ = {}
		for _, e in exc do
			for _, s in solid do
				if s.id ~= e.id and not (s.exc and s.id < e.id) then
					if e.nx1 > s.nx0 + 0.2 and e.nx0 < s.nx1 - 0.2 and ov(e.ny0, e.ny1, s.ny0, s.ny1) > 0.2 and ov(e.nz0, e.nz1, s.nz0, s.nz1) > 0.2 then
						local c1, s1 = boxOf(e, true)
						local c2, s2 = boxOf(s, true)
						if pen(c1, s1, c2, s2) > PEN then
							local c3, s3 = boxOf(e, false)
							local c4, s4 = boxOf(s, false)
							if pen(c3, s3, c4, s4) <= PEN then pairs_[#pairs_ + 1] = { e, s } end
						end
					end
				end
			end
		end
		return pairs_
	end
	-- decale la piece te (tournee) a la place libre la plus proche : x +-NUDGE_X, puis relevee de NUDGE_Y ; une paire qui se recouvrait deja avant n'est pas comptee
	local function nudge(te)
		if not te.exc or not te.op then return false end
		local cands = {}
		for iy = 0, NUDGE_Y * 2 do for ix = -NUDGE_X * 2, NUDGE_X * 2 do cands[#cands + 1] = { ix * 0.5, iy * 0.5 } end end
		table.sort(cands, function(a, b) return math.abs(a[1]) + a[2] * 1.5 < math.abs(b[1]) + b[2] * 1.5 end)
		for _, cd in cands do
			local dxn, dyn = cd[1], cd[2]
			if dxn ~= 0 or dyn ~= 0 then
				local cf = te.cf1 + Vector3.new(dxn, dyn, 0)
				local a0, a1, b0, b1, d0, d1 = aabbOf(cf, te.s1)
				local free = true
				for _, s in solid do
					if s.id ~= te.id and a1 > s.nx0 + 0.2 and a0 < s.nx1 - 0.2 and ov(b0, b1, s.ny0, s.ny1) > 0.2 and ov(d0, d1, s.nz0, s.nz1) > 0.2 then
						local c2, s2 = boxOf(s, true)
						if pen(cf, te.s1, c2, s2) > PEN then
							local c3, s3 = boxOf(te, false)
							local c4, s4 = boxOf(s, false)
							if pen(c3, s3, c4, s4) <= PEN then free = false break end
						end
					end
				end
				if free then
					te.cf1, te.nx0, te.nx1, te.ny0, te.ny1, te.nz0, te.nz1 = cf, a0, a1, b0, b1, d0, d1
					if te.op.pos then te.op.pos = te.op.pos + Vector3.new(dxn, dyn, 0) else te.op.dx += dxn; te.op.dy = (te.op.dy or 0) + dyn end
					te.nudged = true
					return true
				end
			end
		end
		return false
	end
	local pairsNow = detect()
	local nNudged = 0
	for pass = 1, NUDGE_PASSES do
		if #pairsNow == 0 then break end
		local seen = {}
		for _, pr in pairsNow do
			local e, s = pr[1], pr[2]
			if not seen[e.id] and not seen[s.id] then
				-- on decale d'abord la plus petite des deux pieces (un ornement plutot qu'un rampant de toit)
				local first, second = e, s
				if s.exc and s.s1 and e.s1 and s.s1.X * s.s1.Y * s.s1.Z < e.s1.X * e.s1.Y * e.s1.Z then first, second = s, e end
				if nudge(first) then seen[first.id] = true; nNudged += 1
				elseif nudge(second) then seen[second.id] = true; nNudged += 1 end
			end
		end
		pairsNow = detect()
	end
	local exOv = {}
	for _, pr in pairsNow do
		if #exOv < MAX_LIST then exOv[#exOv + 1] = ("%s <-> %s"):format((pr[1].p:GetFullName():gsub("^Workspace%.", "")), (pr[2].p:GetFullName():gsub("^Workspace%.", ""))) end
	end
	local newOv = #pairsNow
	ln(("   NOUVEAUX recouvrements (%d pieces tournees contre %d pieces visibles, volumes orientes, profondeur > %s) : %d apres decalage de %d pieces tournees (limite %d)%s"):format(#exc, #solid, tostring(PEN), newOv, nNudged, OVERLAP_MAX, #exOv > 0 and ("\n      " .. table.concat(exOv, "\n      ")) or ""))
	if newOv > OVERLAP_MAX then bad(("%d nouveaux recouvrements, au-dela de %d"):format(newOv, OVERLAP_MAX)) end

	-- PNJ : la position suit G ; si le PNJ se retrouve dans un decor, on le glisse en x (0, +1, -1, +2...) jusqu'a une place libre
	local moved, stuck, stuckList = 0, 0, {}
	for _, e in npcHere do
		local b = e.box
		local function conflict(dx)
			for _, s in solid do
				if s.nx1 > b[1] + dx + 0.3 and s.nx0 < b[2] + dx - 0.3 and ov(b[3], b[4], s.ny0, s.ny1) > 0.3 and ov(b[5], b[6], s.nz0, s.nz1) > 0.3 then
					-- deja pris dans cette piece avant le recalage : on ne compte pas
					if not (s.x1 > b[1] + 0.3 and s.x0 < b[2] - 0.3 and ov(b[3], b[4], s.y0, s.y1) > 0.3 and ov(b[5], b[6], s.z0, s.z1) > 0.3) then return true end
				end
			end
			return false
		end
		if conflict(e.base) then
			local found = nil
			for k = 1, NPC_SEARCH do
				if not conflict(e.base + k) then found = e.base + k break end
				if not conflict(e.base - k) then found = e.base - k break end
			end
			if found then e.dx = found; moved += 1
			else stuck += 1; if #stuckList < MAX_LIST then stuckList[#stuckList + 1] = e.m:GetFullName():gsub("^Workspace%.", "") end end
		end
	end
	ln(("   PNJ de la zone : %d, glisses en x pour sortir d'un decor : %d, impossibles a degager : %d (limite %d)%s"):format(#npcHere, moved, stuck, NPC_UNRESOLVED_MAX, #stuckList > 0 and (" : " .. table.concat(stuckList, " ; ")) or ""))
	if stuck > NPC_UNRESOLVED_MAX then bad(("%d PNJ ne peuvent pas etre degages d'un decor"):format(stuck)) end

	-- information : tranches libres de la zone (hors magasins), pieces visibles non plates sur |z| <= PLAY_Z
	local iv = {}
	for _, s in solid do
		if not s.store and not s.npc and s.z0 < PLAY_Z and s.z1 > -PLAY_Z and s.x1 > L and s.x0 < R and not (s.x0 >= A and s.x1 <= B) then iv[#iv + 1] = { math.max(s.x0, L), math.min(s.x1, R) } end
	end
	table.sort(iv, function(a, b) return a[1] < b[1] end)
	local gaps, cur = {}, L
	for _, v in iv do
		if v[1] - cur >= GAP_INFO and not (cur >= A - 0.5 and v[1] <= B + 0.5) then gaps[#gaps + 1] = ("%s a %s (%s)"):format(f1(cur), f1(v[1]), f1(v[1] - cur)) end
		if v[2] > cur then cur = v[2] end
	end
	ln(("   info : %d tranches libres de %d studs ou plus (visibles, |z| <= %d) : %s"):format(#gaps, GAP_INFO, PLAY_Z, #gaps > 0 and table.concat(gaps, " ; ", 1, math.min(#gaps, 6)) or "aucune (rangees continues : d'ou la reduction d'echelle)"))

	-- vitrines
	local mid = L + Teff / 2
	for _, m in stores do
		local w, b = m:FindFirstChild("Window"), m:FindFirstChild("Bounds")
		if w and w:IsA("BasePart") then
			local _, _, _, _, z0, z1 = bx(w)
			local face = math.min(math.abs(z0), math.abs(z1))
			local ecart = (w.Position.X + sh) - mid
			ln(("   %-26s vitre x %s -> %s (milieu de zone %s, ecart %s), face |z| %s inchangee, Bounds %s x %s inchange"):format(m.Name, f1(w.Position.X), f1(w.Position.X + sh), f1(mid), f2(ecart), f2(face), b and f1(b.Size.X) or "?", b and f1(b.Size.Z) or "?"))
			if math.abs(ecart) > 0.5 then bad(m.Name .. " : vitre a plus de 0,5 du milieu apres ecriture (les vitres de la zone ne sont pas toutes au meme x)") end
		end
	end
	P.scaleOps, P.shiftOps, P.npcOps, P.follow = scaleOps, shiftOps, npcOps, follow
	return P
end

-- ---------------------------------------------------------------- ecriture d'une zone
local function appliquer(P)
	local G, delta, Z = P.G, P.delta, P.Z
	local roots = P.roots
	local npcSet = P.npcSet
	local function inNPC(inst) local p = inst; while p and p ~= workspace do if npcSet[p] then return true end p = p.Parent end return false end
	local pivots = {}
	for _, r in roots do for _, d in r.inst:GetDescendants() do
		if d:IsA("Model") and d.PrimaryPart == nil and not inNPC(d) then pivots[d] = d:GetPivot() end
	end end
	local absList = {}
	for _, r in roots do
		for _, d in r.inst:GetDescendants() do
			for name, v in d:GetAttributes() do
				local t = typeof(v)
				if (ABS_VEC[name] and (t == "Vector3" or t == "CFrame")) or (ABS_X[name] and t == "number") then absList[#absList + 1] = { d, name, v } end
			end
		end
	end
	for _, e in P.scaleOps do e.p.Size = e.size; e.p.CFrame = CFrame.new(e.pos) * e.rot end
	for _, e in P.shiftOps do e.p.CFrame = e.p.CFrame + Vector3.new(e.dx, e.dy or 0, 0) end
	for _, p in P.follow do p.CFrame = p.CFrame + Vector3.new(delta, 0, 0) end
	for _, e in P.npcOps do e.m:PivotTo(e.m:GetPivot() + Vector3.new(e.dx, 0, 0)) end
	local nPiv = 0
	for m, pv in pivots do
		if m.Parent then
			if m:GetAttribute("Map036_PivotAvant") == nil then m:SetAttribute("Map036_PivotAvant", pv) end
			m.WorldPivot = CFrame.new(G(pv.Position.X), pv.Position.Y, pv.Position.Z) * (pv - pv.Position)
			nPiv += 1
		end
	end
	for _, e in absList do
		local d, name, v = e[1], e[2], e[3]
		if d:GetAttribute("Map036_Orig_" .. name) == nil then d:SetAttribute("Map036_Orig_" .. name, v) end
		if typeof(v) == "Vector3" then d:SetAttribute(name, Vector3.new(G(v.X), v.Y, v.Z))
		elseif typeof(v) == "CFrame" then d:SetAttribute(name, CFrame.new(G(v.Position.X), v.Position.Y, v.Position.Z) * (v - v.Position))
		else d:SetAttribute(name, G(v)) end
	end
	return #P.scaleOps, #P.shiftOps, #P.follow, #P.npcOps, nPiv, #absList
end

-- ---------------------------------------------------------------- 1. analyse de tout le lot (etat actuel)
local plans, allOk = {}, true
for _, Z in ZONES do
	local P = analyse(Z)
	for _, l in P.lines do note(l) end
	if not P.ok then allOk = false end
	plans[#plans + 1] = { Z = Z, ok = P.ok, Teff = P.Teff, len = P.len, nothing = P.nothing }
end
local resume = {}
for _, p in plans do resume[#resume + 1] = ("zone %d : %s -> %s%s"):format(p.Z, p.len and f1(p.len) or "?", p.Teff and f1(p.Teff) or "?", p.ok and "" or " (REFUSEE)") end
note("[PROG] Resume : " .. table.concat(resume, " ; "))
do
	local prev, ordre = nil, true
	for _, p in plans do if prev and p.Teff and prev.Teff and p.Teff < prev.Teff - 0.6 then ordre = false end prev = p end
	note("[PROG] ordre croissant entre les zones du lot : " .. (ordre and "oui" or "NON"))
end
if not allOk then note("[PROG] ARRET : au moins un controle echoue, ecriture refusee. Renvoyer ce rapport a l'agent map (reglage de SO_MIN, de TARGETS ou des pieces citees)."); return fin() end
if not WRITE then note("[PROG] DRY_RUN termine : rien n'a ete ecrit. Pour ecrire : DRY_RUN = false ET ALLOW_WRITE = true, apres lecture (echelle, recouvrements, vitres), puis pnj_recaler, bounds_serres, 99_controle."); return fin() end

-- ---------------------------------------------------------------- 2. ecriture, zone par zone, sur l'etat vivant
CHS:SetWaypoint("MAP036 progression avant")
MB = MB or Instance.new("Folder"); MB.Name = "MapBackups"; MB.Parent = SSv
if MB:FindFirstChild(BK_NAME) then note("ARRET : la sauvegarde " .. BK_NAME .. " existe deja (RESTAURER d'abord, ou la renommer)."); return fin() end
local bk = Instance.new("Folder"); bk.Name = BK_NAME; bk.Parent = MB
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
local zmin = math.huge
for _, Z in ZONES do zmin = math.min(zmin, Z) end
for k = zmin, 6 do
	local a, b = mapF:FindFirstChild("Zone_" .. k), corr:FindFirstChild("Zone_" .. k)
	if a then saveRoot(a, "Map/Zone_" .. k) end
	if b then saveRoot(b, "Greybox/Corridor/Zone_" .. k) end
end
if lim then saveRoot(lim, "Map/LimitesInvisibles") end
note(("[PROG] Sauvegarde : ServerStorage/MapBackups/%s (%d dossiers)."):format(BK_NAME, #bk:GetChildren()))
local fait = {}
for _, Z in ZONES do
	local P = analyse(Z)
	if not P.ok then note(("[PROG] ARRET a la zone %d : l'analyse sur l'etat vivant est refusee (voir ci-dessous). Les zones deja ecrites restent ; MODE = \"RESTAURER\" remet tout."):format(Z)); for _, l in P.lines do note(l) end return fin() end
	if P.nothing then note(("[PROG] zone %d : rien a faire."):format(Z))
	else
		local a, b, c, d, e, f = appliquer(P)
		fait[#fait + 1] = Z
		note(("[PROG] zone %d ECRITE : %s -> %s ; %d pieces recoupees, %d deplacees en bloc, %d des zones suivantes decalees de %s, %d PNJ, %d pivots, %d attributs."):format(Z, f1(P.len), f1(P.Teff), a, b, c, f2(P.delta), d, e, f))
	end
end
CHS:SetWaypoint("MAP036 progression apres")

-- ---------------------------------------------------------------- 3. controles apres
local gl = {}
local gx = {}
for _, t in Tags:GetTagged("ZoneGate") do
	local zk = t:GetAttribute("Zone")
	if type(zk) == "number" and t:IsDescendantOf(workspace) then local cf = t:IsA("Model") and t:GetBoundingBox() or t.CFrame; gx[zk] = cf.Position.X end
end
for k = 1, 6 do gl[#gl + 1] = ("%d : %s"):format(k, gx[k] and f1(gx[k]) or "?") end
note("[PROG] portes apres : " .. table.concat(gl, " ; "))
local okAll = true
for _, m in Tags:GetTagged("NPCStore") do
	if m:IsDescendantOf(mapF) then
		local k = tonumber(m:GetAttribute("Zone"))
		local w, b = m:FindFirstChild("Window"), m:FindFirstChild("Bounds")
		if k and gx[k] and gx[k + 1] and w and b then
			local _, _, _, _, z0, z1 = bx(w)
			local face = math.min(math.abs(z0), math.abs(z1))
			local ecart = w.Position.X - (gx[k] + gx[k + 1]) / 2
			local good = math.abs(face - 64) <= 0.5 and math.abs(b.Size.Z - 94.5) <= 0.5 and math.abs(b.Size.X - 67.5) <= 0.5
			local touched = false
			for _, Z in fait do if Z == k then touched = true end end
			if touched and math.abs(ecart) > 0.5 then good = false end
			if not good then okAll = false end
			note(("   %-26s zone %d : vitre x %s, ecart au milieu %s, face |z| %s, Bounds %s x %s : %s"):format(m.Name, k, f1(w.Position.X), f2(ecart), f2(face), f1(b.Size.X), f1(b.Size.Z), good and "ok" or "A REVOIR"))
		end
		for _, nm in { "Window", "WindowFractured", "Shutter", "Door", "Bounds", "GuardSpawn", "SignPart" } do if not m:FindFirstChild(nm, true) then okAll = false; note(("   ! %s : enfant %s absent"):format(m.Name, nm)) end end
	end
end
note(("[PROG] ECRITURE terminee : %s. A faire dans l'ordre : map036_pnj_recaler.luau, tools/clement/map/bounds_serres.luau, map036_99_controle.luau, zfight_check.luau, ContractChecker, save_place, journal, planche de 4 vues. Retour : MODE = \"RESTAURER\" (sauvegarde %s)."):format(okAll and "controles OK" or "CONTROLES A REVOIR", BK_NAME))
return fin()
