--!nocheck
-- MAP-034 : ESSAI « magasins plus petits » sur la ZONE 1 seule (Clement, 12/12 : « il faut reduire la taille des boutiques, plus petites -> plus facile a comprendre »).
-- A lancer en Edit dans le DEV (place 131580149465482), sans Play, par l'executant (jeton, journal). JAMAIS dans la PROD. Rien dans Lighting, aucun Script, aucun Highlight.
--
-- CE QUE FAIT LE SCRIPT (zone 1, K = 0,75 par defaut ; la salle de reference devient 112,5 x 23,4 x 157,5 multiplie par K : 84,4 x 17,6 x 118,1)
--   1. MISE A L'ECHELLE de chaque unite de SCALE_UNITS (les 2 STORE_Z1_*, CoqueNord, CoqueSud) par Model:ScaleTo(K) puis repositionnement pour que
--      l'echelle se fasse autour d'un point d'ancrage : bord GAUCHE (cote hub) du bloc des magasins, plan de la vitrine (z), sol (y = 0). Effet : le bord gauche, le plan de la
--      facade et le sol ne bougent pas ; le bord droit du bloc recule de 118 x (1 - K) = 29,5 studs (K = 0,75). Vitre 77 x 34 -> 57,7 x 25,5 (centree sur la facade),
--      porte, enseigne, rideau, eclats, Bounds, GuardSpawn, ShelfSlot, GuardPatrol suivent (tout est dans les modeles). Rien n'est renomme, rien n'est retire.
--   2. TRAVEES D'ETAGERE (Interior/Map029_Etageres, Map029_NN_*) : elles retrouvent leur taille d'origine (leur epaisseur de 3 studs doit rester >= la profondeur des colis
--      agrandis, 2,9 au plus), autour de leur propre pied-centre ; les `Place_*` portant un ShelfSlot suivent la meme transformation (position et taille d'origine, decalage
--      du slot par rapport a la travee inchange). Les colis ne sont jamais mis a l'echelle ici.
--   3. FERMETURE DE LA BANDE LIBEREE : x entre A_CUT = bord gauche + 118 K et B = bord gauche + 118 (le vide laisse a droite des magasins). Pour toutes les autres pieces de
--      Map/Zone_1 (hors unites a l'echelle) :
--        - tout ce qui est avant A_CUT : inchange ; tout ce qui est apres B : glisse de -29,5 ; les pieces MINCES (<= 8 studs de large en x : flancs en « mur nu ») dans la bande
--          glissent ou restent selon leur centre ; les sols, trottoirs et marquages LONGS (>= 14 studs, Part droit, non tournes) qui chevauchent la bande sont RACCOURCIS
--          (aucun trou, aucune couture : une seule fonction de x pour tout le monde) ; les dalles de sol (haut < 1,2) entierement dans la bande sont rangees dans la sauvegarde ;
--        - AUCUN decor n'est retire ni coupe : un decor (haut >= 1,2) dans la bande, un repere dans la bande, un petit decor a cheval, une piece oblique ou en maillage a cheval,
--          un groupe dechire (certaines pieces glissent, d'autres non) => ECART, et le script REFUSE d'ecrire (sauf ALLOW_*). La sortie liste chaque cas (nom, x, pieces).
--        - les PNJ (modeles avec Humanoid) glissent en bloc d'apres leur centre.
--   4. Pose l'attribut Map033_Z1 = nouvelle longueur sur Map/Zone_1 : `map033_translation_suite.luau` (DRY_RUN puis ecriture, APRES ce script) decalera alors les zones 2 a 6, les
--      ZoneGate, NightPatrol_Zk_A/B, les murs invisibles, la fin de map. Sans elle, il reste un trou de 29,5 studs entre la zone 1 et la zone 2.
-- CONTROLES (avant, puis apres l'ecriture) : contrat de chaque magasin (noms, nombre de ShelfSlot et d'eclats, tag NPCStore, attribut Zone) identique ; salle = 112,5/23,4/157,5 x K
-- a +-0,5 et identique dans les 2 magasins ; vitre = 76,97/34 x K a +-0,1 ; plan de la vitre (z) inchange ; vitre au milieu exact de la zone neuve (+-0,5) ; 12 studs libres devant
-- chaque vitre (pieces non-sol dans le volume) ; 315 rayons (21 x 15) de la rue vers chaque vitre, 0 arrete de PLUS qu'avant ; chevauchements coplanaires (z-fighting) sur les pieces
-- touchees, NOUVEAUX seulement ; nombre de pieces de la zone ; ContractChecker a lancer ensuite par l'executant (require(...).Start() en Edit).
-- DRY_RUN = true par defaut : mesure et simulation, RIEN n'est ecrit (pas de sauvegarde non plus). Sauvegarde : ServerStorage/MapBackups/<date>_MAP034_avant_z1 (clones des unites a
-- l'echelle, tags retires du clone, notes dans Map034_Tags) + dossier Retires ; chaque piece touchee garde son etat d'origine en attribut Map034_* : MODE = "RESTAURER" remet tout.
-- Un seul passage : l'attribut Map034_K sur Map/Zone_1 bloque le double passage (RESTAURER d'abord).

local DRY_RUN = true
local MODE = "APPLIQUER"          -- "APPLIQUER" | "RESTAURER"
local K = 0.75                    -- 0,75 conseille ; 0,6 = essai limite (colis et plateaux ne tiennent plus partout)
local ALLOW_BAND_DECOR = false    -- true : ecrire meme s'il reste un decor / repere dans la bande (il n'est PAS touche : a deplacer a la main)
local ALLOW_TEARS = false         -- true : ecrire meme avec des groupes dechires ou des pieces a cheval non raccourcissables
local DEV_PLACE_ID = 131580149465482
local DATE = "2026-12-12"
local ZN = 1
local SHELL = 118                 -- largeur de la facade du bloc des magasins (salle 112,5 + flancs), mesuree par MAP-033
local STORE_NAMES = { "STORE_Z1_Superette", "STORE_Z1_Kiosque" }
local SCALE_UNITS = { "STORE_Z1_Superette", "STORE_Z1_Kiosque", "CoqueNord", "CoqueSud" }
local REF = { bx = 112.5, by = 23.4, bz = 157.5, wx = 76.97, wy = 34 }
local FRONT_CLEAR = 12
local GROUND_TOP = 1.2
local CONT_MIN = 14
local THIN = 8
local MAX_LIST = 25
local MIXED_OK = { Ground = true, Chaussee_Marquage = true, Sol_Greybox = true, Neighborhood_Ground = true, FloorTiles = true }
local PROTECT_NAMES = { Rondes_Nuit = true, WitnessPaths = true, TruckSpawn_Repere = true }
local PROTECT_TAGS = { "NightPatrol", "TruckSpawn", "FortuneVaultSpawn", "ZoneGate", "PlayerPlot", "SafeZone", "NPCStore" }
local TITRE = "[MAP034 z1]"

local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
local function f1(x) return string.format("%.1f", x) end
local function f2(x) return string.format("%.2f", x) end
if game.PlaceId ~= DEV_PLACE_ID then note(("%s ARRET : ce n'est pas le DEV (PlaceId %d au lieu de %d), rien n'a ete touche."):format(TITRE, game.PlaceId, DEV_PLACE_ID)); return fin() end
if game:GetService("RunService"):IsRunning() then note(TITRE .. " ARRET : Play en cours (Edit seulement)."); return fin() end
local CS = game:GetService("ChangeHistoryService")
local SSv = game:GetService("ServerStorage")
local Tags = game:GetService("CollectionService")
local mapF = workspace:FindFirstChild("Map")
local zf = mapF and mapF:FindFirstChild("Zone_" .. ZN)
if not zf then note(TITRE .. " ARRET : Workspace/Map/Zone_1 absent."); return fin() end
local BK_NAME = ("%s_MAP034_avant_z%d"):format(DATE, ZN)
local MB = SSv:FindFirstChild("MapBackups")

-- ---------------------------------------------------------------- outils
local function aabb(p)
	local c, s = p.CFrame, p.Size
	local r, u, l = c.RightVector, c.UpVector, c.LookVector
	local hx = (math.abs(r.X) * s.X + math.abs(u.X) * s.Y + math.abs(l.X) * s.Z) / 2
	local hy = (math.abs(r.Y) * s.X + math.abs(u.Y) * s.Y + math.abs(l.Y) * s.Z) / 2
	local hz = (math.abs(r.Z) * s.X + math.abs(u.Z) * s.Y + math.abs(l.Z) * s.Z) / 2
	local q = c.Position
	return { q.X - hx, q.X + hx, q.Y - hy, q.Y + hy, q.Z - hz, q.Z + hz }
end
local function axisX(p)
	local c = p.CFrame
	local function ax(v) return math.abs(v) > 0.9995 or math.abs(v) < 0.0005 end
	local r, u, l = c.RightVector, c.UpVector, c.LookVector
	if not (ax(r.X) and ax(r.Y) and ax(r.Z) and ax(u.X) and ax(u.Y) and ax(u.Z) and ax(l.X) and ax(l.Y) and ax(l.Z)) then return nil end
	if math.abs(r.X) > 0.999 then return "X" elseif math.abs(u.X) > 0.999 then return "Y" elseif math.abs(l.X) > 0.999 then return "Z" end
	return nil
end
local function resizeX(p, nx0, nx1)
	local ax = axisX(p)
	local s, c = p.Size, p.CFrame
	local nl = nx1 - nx0
	if ax == "X" then p.Size = Vector3.new(nl, s.Y, s.Z) elseif ax == "Y" then p.Size = Vector3.new(s.X, nl, s.Z) else p.Size = Vector3.new(s.X, s.Y, nl) end
	p.CFrame = p.CFrame + Vector3.new((nx0 + nx1) / 2 - c.Position.X, 0, 0)
end
local function pathOf(i) return (i:GetFullName():gsub("^Workspace%.Map%.", "")) end
local function hasProtectTag(i)
	for _, t in PROTECT_TAGS do if Tags:HasTag(i, t) then return true end end
	return false
end
local function protectedPart(p)
	local a = p
	while a and a ~= zf do
		if PROTECT_NAMES[a.Name] or hasProtectTag(a) then return true end
		a = a.Parent
	end
	return false
end
local function under(i, anc) return i == anc or i:IsDescendantOf(anc) end
local function gateX(k)
	for _, t in Tags:GetTagged("ZoneGate") do
		if t:GetAttribute("Zone") == k then return t:IsA("Model") and t:GetPivot().Position.X or t.Position.X end
	end
	return nil
end

-- ---------------------------------------------------------------- RESTAURER
local function untag(d)
	local t = Tags:GetTags(d)
	if #t > 0 then d:SetAttribute("Map034_Tags", table.concat(t, ",")); for _, tg in t do Tags:RemoveTag(d, tg) end end
end
if MODE == "RESTAURER" then
	note(("%s RESTAURER : %s"):format(TITRE, DRY_RUN and "DRY_RUN (rien n'est ecrit)" or "ECRITURE"))
	if zf:GetAttribute("Map034_K") == nil then note("   rien a restaurer (attribut Map034_K absent)."); return fin() end
	local nPre, nUnit, nPart, nBack = 0, 0, 0, 0
	local desc = zf:GetDescendants()
	if not DRY_RUN then
		CS:SetWaypoint("MAP034 restaurer avant")
		-- 1. etat « apres echelle » des travees, des Place et des attachements
		for _, d in desc do
			local pc = d:GetAttribute("Map034_PreCF")
			if pc and d:IsA("BasePart") then d.CFrame = pc; d.Size = d:GetAttribute("Map034_PreSize"); d:SetAttribute("Map034_PreCF", nil); d:SetAttribute("Map034_PreSize", nil); nPre += 1
			elseif pc and d:IsA("Attachment") then d.CFrame = pc; d:SetAttribute("Map034_PreCF", nil); nPre += 1 end
		end
		-- 2. unites a l'echelle
		for _, m in zf:GetChildren() do
			local s0 = m:GetAttribute("Map034_OrigScale")
			if s0 and m:IsA("Model") then
				m:ScaleTo(s0); m:PivotTo(m:GetAttribute("Map034_OrigPivot"))
				m:SetAttribute("Map034_OrigScale", nil); m:SetAttribute("Map034_OrigPivot", nil); nUnit += 1
			end
		end
		-- 3. pieces glissees ou raccourcies
		for _, d in zf:GetDescendants() do
			local oc = d:GetAttribute("Map034_OrigCF")
			if oc and d:IsA("BasePart") then
				d.CFrame = oc
				local os = d:GetAttribute("Map034_OrigSize"); if os then d.Size = os end
				d:SetAttribute("Map034_OrigCF", nil); d:SetAttribute("Map034_OrigSize", nil); nPart += 1
			elseif oc and d:IsA("Model") then
				d:PivotTo(oc); d:SetAttribute("Map034_OrigCF", nil); nPart += 1
			end
		end
		-- 4. pieces rangees (sol de la bande)
		local bk = MB and MB:FindFirstChild(BK_NAME)
		local ret = bk and bk:FindFirstChild("Retires")
		if ret then
			for _, c in ret:GetChildren() do
				local pp = c:GetAttribute("Map034_ParentPath")
				local par = pp and workspace:FindFirstChild("Map") and (function()
					local cur = workspace
					for seg in string.gmatch(pp, "[^%.]+") do cur = cur and cur:FindFirstChild(seg) end
					return cur
				end)()
				if par then
					local cp = c:Clone(); cp:SetAttribute("Map034_ParentPath", nil)
					local t0 = cp:GetAttribute("Map034_Tags")
					if t0 then for tg in string.gmatch(t0, "[^,]+") do Tags:AddTag(cp, tg) end; cp:SetAttribute("Map034_Tags", nil) end
					cp.Parent = par; nBack += 1
				end
			end
		end
		for _, a in { "Map034_K", "Map033_Z1", "Map034_DX", "Map034_Zone" } do zf:SetAttribute(a, nil) end
		CS:SetWaypoint("MAP034 restaurer apres")
	end
	note(("   etat apres echelle remis : %d ; unites remises a l'echelle : %d ; pieces remises : %d ; pieces rangees remises : %d (sauvegarde %s)."):format(nPre, nUnit, nPart, nBack, BK_NAME))
	return fin()
end
if zf:GetAttribute("Map034_K") ~= nil then
	note(("%s ARRET : deja applique (Map034_K = %s). Pour rejouer : MODE = \"RESTAURER\"."):format(TITRE, tostring(zf:GetAttribute("Map034_K"))))
	return fin()
end

-- ---------------------------------------------------------------- 1. releves : magasins, bloc, bande
note(("%s %s, K = %s"):format(TITRE, DRY_RUN and "DRY_RUN (rien n'est ecrit, pas de sauvegarde)" or "ECRITURE", tostring(K)))
local stores, units = {}, {}
for _, n in STORE_NAMES do
	local s = zf:FindFirstChild(n)
	if not s then note(("ARRET : %s absent de Map/Zone_1."):format(n)); return fin() end
	stores[#stores + 1] = s
end
for _, n in SCALE_UNITS do
	local u = zf:FindFirstChild(n)
	if not u or not u:IsA("Model") then note(("ARRET : unite a mettre a l'echelle %s absente ou pas un Model."):format(n)); return fin() end
	units[#units + 1] = u
end
local function storeWindow(s) return s:FindFirstChild("Window", true) end
local b1, b2 = stores[1]:FindFirstChild("Bounds"), stores[2]:FindFirstChild("Bounds")
if not b1 or not b2 then note("ARRET : Bounds absent."); return fin() end
local xc = b1.Position.X
local ecart = 0
if math.abs(b1.Position.X - b2.Position.X) > 0.5 then note(("ECART : les deux magasins ne sont pas au meme x (%s et %s)."):format(f2(b1.Position.X), f2(b2.Position.X))); ecart += 1 end
local g1, g2 = gateX(1), gateX(2)
if not g1 or not g2 then note("ARRET : ZoneGate_1 ou ZoneGate_2 introuvable (tag ZoneGate, attribut Zone)."); return fin() end
local L = g2 - g1
local XL = xc - SHELL / 2                 -- bord gauche (cote hub) du bloc : point fixe
local DS = SHELL * (1 - K)                -- longueur gagnee
local A_CUT = XL + SHELL * K              -- nouveau bord droit du bloc
local B = XL + SHELL                      -- ancien bord droit
local Lnew = L - DS
note(("1. bloc des magasins : centre x %s, bord gauche %s, bord droit %s ; zone 1 de %s a %s (L = %s), milieu %s."):format(f2(xc), f2(XL), f2(B), f2(g1), f2(g2), f2(L), f2((g1 + g2) / 2)))
note(("   K = %s : facade %s -> %s, gain %s ; bande a fermer x %s a %s ; zone neuve L = %s, milieu %s, vitrines attendues a x = %s."):format(tostring(K), f1(SHELL), f1(SHELL * K), f1(DS), f2(A_CUT), f2(B), f1(Lnew), f2(g1 + Lnew / 2), f2(XL + SHELL * K / 2)))
if math.abs(XL - (g1 + (L - SHELL) / 2)) > 1 then note(("ECART : le bloc n'est pas centre dans la zone (bord gauche %s, attendu %s) : revoir SHELL."):format(f2(XL), f2(g1 + (L - SHELL) / 2))); ecart += 1 end
if math.abs(xc - (g1 + g2) / 2) > 0.5 then note(("ECART : vitrines a x %s, milieu de la zone %s (ecart %s) : la regle « au milieu » est deja fausse avant."):format(f2(xc), f2((g1 + g2) / 2), f2(xc - (g1 + g2) / 2))); ecart += 1 end

-- ---------------------------------------------------------------- controles (avant et apres)
local REQUIRED = { "Window", "WindowFractured", "Shutter", "Door", "Bounds", "SignPart", "GuardSpawn" }
local function contractOf(s)
	local t = {}
	for _, n in REQUIRED do t[#t + 1] = n .. "=" .. (s:FindFirstChild(n, true) and "1" or "0") end
	local slots, shards = 0, 0
	for _, d in s:GetDescendants() do
		if d:IsA("Attachment") and d.Name:match("^ShelfSlot_%d%d$") then slots += 1 end
		if d.Name:match("^Shard_%d%d$") then shards += 1 end
	end
	t[#t + 1] = "ShelfSlot=" .. slots; t[#t + 1] = "Shard=" .. shards
	t[#t + 1] = "tag=" .. (Tags:HasTag(s, "NPCStore") and "1" or "0"); t[#t + 1] = "Zone=" .. tostring(s:GetAttribute("Zone"))
	return table.concat(t, " ")
end
local function rayCheck(s)
	local w = storeWindow(s)
	if not w or not w:IsA("BasePart") then return nil end
	local cf, sz = w.CFrame, w.Size
	local dirz = -(cf.Position.Z >= 0 and 1 or -1)
	local origin = Vector3.new(cf.Position.X, 5, cf.Position.Z + dirz * 60)
	local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude
	local ex = { w }
	local wf = s:FindFirstChild("WindowFractured", true); if wf then ex[#ex + 1] = wf end
	rp.FilterDescendantsInstances = ex
	local blocked, total, who = 0, 0, {}
	for i = 0, 20 do
		for j = 0, 14 do
			local u = (i / 20 - 0.5) * 0.9 * sz.X
			local v = (j / 14 - 0.5) * 0.9 * sz.Y
			local target = Vector3.new(cf.Position.X + u, cf.Position.Y + v, cf.Position.Z + dirz * 0.75)
			local d = target - origin
			total += 1
			local hit = workspace:Raycast(origin, d, rp)
			if hit and hit.Instance and hit.Distance < d.Magnitude - 0.05 then
				blocked += 1
				local key = hit.Instance.Name .. (under(hit.Instance, s) and " (propre au magasin)" or "")
				who[key] = (who[key] or 0) + 1
			end
		end
	end
	return blocked, total, who
end
local function frontCheck(s)
	local w = storeWindow(s)
	if not w or not w:IsA("BasePart") then return nil end
	local cf, sz = w.CFrame, w.Size
	local dirz = -(cf.Position.Z >= 0 and 1 or -1)
	local center = Vector3.new(cf.Position.X, cf.Position.Y, cf.Position.Z + dirz * (sz.Z / 2 + FRONT_CLEAR / 2))
	local list = {}
	for _, p in workspace:GetPartBoundsInBox(CFrame.new(center), Vector3.new(sz.X, math.max(sz.Y - 1, 1), FRONT_CLEAR), OverlapParams.new()) do
		local top = p.Position.Y + p.Size.Y / 2
		local isChar = p.Parent ~= nil and p.Parent:FindFirstChildOfClass("Humanoid") ~= nil
		if top > GROUND_TOP and not under(p, s) and not isChar then list[#list + 1] = pathOf(p) end
	end
	return list
end
local function sizeCheck(s, k)
	local b, w = s:FindFirstChild("Bounds"), storeWindow(s)
	if not b or not w then return "Bounds ou Window absent" end
	local eb = math.max(math.abs(b.Size.X - REF.bx * k), math.abs(b.Size.Y - REF.by * k), math.abs(b.Size.Z - REF.bz * k))
	local ew = math.max(math.abs(w.Size.X - REF.wx * k), math.abs(w.Size.Y - REF.wy * k))
	return ("salle %s x %s x %s (ecart max %s), vitre %s x %s (ecart max %s), vitre x %s, plan de la vitre z %s, vitre-Bounds %s"):format(f2(b.Size.X), f2(b.Size.Y), f2(b.Size.Z), f2(eb), f2(w.Size.X), f2(w.Size.Y), f2(ew), f2(w.Position.X), f2(w.Position.Z), f2(math.abs(w.Position.X - b.Position.X))), eb, ew
end
-- z-fighting : faces coplanaires de meme sens qui se recouvrent, sur un ensemble de pieces
local function zfightPairs(set)
	local res = {}
	local op = OverlapParams.new()
	for _, p in set do
		if p.Parent and p:IsA("BasePart") and axisX(p) then
			local a = aabb(p)
			local near = workspace:GetPartBoundsInBox(CFrame.new((a[1] + a[2]) / 2, (a[3] + a[4]) / 2, (a[5] + a[6]) / 2), Vector3.new(a[2] - a[1] + 0.2, a[4] - a[3] + 0.2, a[6] - a[5] + 0.2), op)
			for _, q in near do
				if q ~= p and q:IsA("BasePart") and axisX(q) and not (res[q] and res[q][p]) then
					local b = aabb(q)
					for ax = 0, 2 do
						local i0, i1 = 1 + ax * 2, 2 + ax * 2
						for _, side in { i0, i1 } do
							if math.abs(a[side] - b[side]) < 0.02 then
								local ov = 1
								for ax2 = 0, 2 do
									if ax2 ~= ax then
										local j0, j1 = 1 + ax2 * 2, 2 + ax2 * 2
										ov *= math.max(0, math.min(a[j1], b[j1]) - math.max(a[j0], b[j0]))
									end
								end
								if ov > 0.05 then res[p] = res[p] or {}; res[p][q] = true end
							end
						end
					end
				end
			end
		end
	end
	return res
end
local function countPairs(r) local n = 0; for _, t in r do for _ in t do n += 1 end end; return n end

local function controls(tag, k)
	local lines, ok = {}, true
	local info = {}
	for _, s in stores do
		local sc = sizeCheck(s, k)
		local c = contractOf(s)
		local rb, rt, who = rayCheck(s)
		local fr = frontCheck(s)
		info[s.Name] = { contract = c, blocked = rb, front = fr and #fr or -1 }
		lines[#lines + 1] = ("   %s : %s"):format(s.Name, sc)
		lines[#lines + 1] = ("      contrat : %s"):format(c)
		local ws = {}
		if who then for n2, c2 in who do ws[#ws + 1] = ("%s x%d"):format(n2, c2) end end
		lines[#lines + 1] = ("      rayons rue -> vitre : %s arretes sur %s%s ; devant la vitre (12 studs) : %s piece(s) non-sol%s"):format(tostring(rb), tostring(rt), #ws > 0 and (" (" .. table.concat(ws, ", ", 1, math.min(#ws, 6)) .. ")") or "", tostring(fr and #fr or "?"), (fr and #fr > 0) and (" : " .. table.concat(fr, " ; ", 1, math.min(#fr, 6))) or "")
	end
	note(("%s controles %s :"):format("   ", tag))
	for _, l in lines do note(l) end
	return info
end

-- ---------------------------------------------------------------- 2. classement des pieces (hors unites a l'echelle)
local function Wf(x)
	if x <= A_CUT then return x elseif x <= B then return A_CUT else return x - DS end
end
local classOf, order = {}, {}
local counts = { A = 0, S = 0, R = 0, D = 0, T = 0, N = 0 }
local bandDecor, tears, reperes, removedNames, thinList = {}, {}, {}, {}, {}
local nTotal = 0
local npcModels, npcParts = {}, {}
for _, d in zf:GetDescendants() do
	if d:IsA("Model") and d:FindFirstChildOfClass("Humanoid") then
		local skip = false
		for _, u in units do if under(d, u) then skip = true end end
		if not skip then npcModels[#npcModels + 1] = d end
	end
end
for _, m in npcModels do for _, d in m:GetDescendants() do if d:IsA("BasePart") then npcParts[d] = true end end end
local function inUnits(p) for _, u in units do if under(p, u) then return true end end return false end
for _, p in zf:GetDescendants() do
	if p:IsA("BasePart") then
		nTotal += 1
		if not inUnits(p) and not npcParts[p] then
			local a = aabb(p)
			local x0, x1 = a[1], a[2]
			local cls
			local w = x1 - x0
			if x1 <= A_CUT + 0.01 then cls = "A"
			elseif x0 >= B - 0.01 then cls = "S"
			elseif x0 >= A_CUT - 0.01 and x1 <= B + 0.01 then
				if protectedPart(p) then cls = "D"; reperes[#reperes + 1] = ("%s x %s a %s"):format(pathOf(p), f1(x0), f1(x1))
				elseif w <= THIN then cls = ((x0 + x1) / 2 >= (A_CUT + B) / 2) and "S" or "A"; thinList[#thinList + 1] = ("%s x %s a %s -> %s"):format(pathOf(p), f1(x0), f1(x1), cls == "S" and "glisse" or "reste")
				elseif a[4] < GROUND_TOP then cls = "D"; removedNames[#removedNames + 1] = p
				else cls = "D"; bandDecor[#bandDecor + 1] = ("%s x %s a %s, haut %s"):format(pathOf(p), f1(x0), f1(x1), f1(a[4]))
				end
			else
				-- a cheval sur A_CUT ou sur B
				if protectedPart(p) then cls = "A"; reperes[#reperes + 1] = ("%s (a cheval) x %s a %s"):format(pathOf(p), f1(x0), f1(x1))
				elseif w >= CONT_MIN and p.ClassName == "Part" and p.Shape == Enum.PartType.Block and axisX(p) then cls = "R"
				else cls = "T"; tears[#tears + 1] = ("%s (%s, x %s a %s)"):format(pathOf(p), p.ClassName, f1(x0), f1(x1)) end
			end
			classOf[p] = cls; order[#order + 1] = p; counts[cls] += 1
		end
	end
end
-- PNJ : d'apres leur centre
local npcShift = {}
for _, m in npcModels do
	local cx = m:GetPivot().Position.X
	if cx >= B then npcShift[#npcShift + 1] = m
	elseif cx > A_CUT then bandDecor[#bandDecor + 1] = ("PNJ %s a x %s (dans la bande)"):format(pathOf(m), f1(cx)) end
end
-- groupes dechires : un meme parent dont les pieces n'ont pas toutes le meme sort (sauf sols continus)
local byParent = {}
for _, p in order do
	local par = p.Parent
	local c = classOf[p]
	if c == "A" or c == "S" or c == "D" or c == "R" then
		byParent[par] = byParent[par] or {}
		byParent[par][c] = (byParent[par][c] or 0) + 1
	end
end
local mixed = {}
for par, t in byParent do
	local kinds = 0
	for _ in t do kinds += 1 end
	if kinds > 1 and par ~= zf then
		local anc, okc = par, false
		while anc and anc ~= zf do if MIXED_OK[anc.Name] then okc = true end; anc = anc.Parent end
		-- seul un melange A/S sans R/D est un vrai dechirement dans un modele de decor
		if not okc and (t.A or 0) > 0 and (t.S or 0) > 0 then mixed[#mixed + 1] = ("%s (A %d, S %d, R %d, D %d)"):format(pathOf(par), t.A or 0, t.S or 0, t.R or 0, t.D or 0) end
	end
end
note(("2. pieces de Map/Zone_1 : %d ; hors unites a l'echelle : %d ; avant la bande (inchangees) %d, glissent de -%s %d (+ %d PNJ en bloc), raccourcies %d, dalles de sol rangees %d, a cheval non raccourcissables %d, decors/reperes dans la bande %d."):format(nTotal, #order, counts.A, f1(DS), counts.S, #npcShift, counts.R, #removedNames, counts.T, #bandDecor + #reperes))
local function listOf(title, t)
	if #t == 0 then return end
	note(("   %s (%d) :"):format(title, #t))
	for i = 1, math.min(#t, MAX_LIST) do note("      " .. t[i]) end
	if #t > MAX_LIST then note(("      ... et %d autres"):format(#t - MAX_LIST)) end
end
listOf("DECOR OU PNJ DANS LA BANDE (jamais touches : a deplacer a la main, ECART)", bandDecor)
listOf("REPERES dans la bande ou a cheval (jamais retires, ECART s'ils sont dans la bande)", reperes)
listOf("PIECES A CHEVAL NON RACCOURCISSABLES (decor court, oblique ou maillage, ECART)", tears)
listOf("GROUPES DECHIRES (certaines pieces glissent, d'autres non, ECART)", mixed)
listOf("pieces minces (flancs) de la bande", thinList)

-- ---------------------------------------------------------------- 3. unites a l'echelle (simulation)
note("3. unites a l'echelle (autour du bord gauche du bloc, du plan de facade et du sol) :")
for _, u in units do
	local cf, sz = u:GetBoundingBox()
	local x0, x1 = cf.Position.X - sz.X / 2, cf.Position.X + sz.X / 2
	local nx0, nx1 = XL + K * (x0 - XL), XL + K * (x1 - XL)
	note(("   %s : x %s a %s (largeur %s, haut %s, z %s), apres : x %s a %s (largeur %s, haut %s)%s"):format(u.Name, f1(x0), f1(x1), f1(sz.X), f1(sz.Y), f1(cf.Position.Z), f1(nx0), f1(nx1), f1(sz.X * K), f1(sz.Y * K), (x0 < XL - 1 or x1 > B + 1) and " ; DEBORDE du bloc (a verifier)" or ""))
end
local travees = 0
for _, s in stores do
	local et = s:FindFirstChild("Interior") and s.Interior:FindFirstChild("Map029_Etageres")
	if et then
		local g = {}
		for _, p in et:GetChildren() do local nn = p.Name:match("^Map029_(%d+)_"); if nn then g[nn] = true end end
		for _ in g do travees += 1 end
	end
end
note(("   travees d'etagere a remettre a leur taille d'origine : %d (10 attendues par magasin en zone 1 : %d sur 2 magasins).%s"):format(travees, travees, travees == 20 and "" or " ECART : nombre inattendu"))
if travees ~= 20 then ecart += 1 end
local before = controls("AVANT", 1)
-- baseline z-fighting sur les pieces proches de la couture et sur les travees
local seam = {}
for _, p in order do
	local a = aabb(p)
	if (a[2] > A_CUT - 6 and a[1] < A_CUT + 6) or (a[2] > B - 6 and a[1] < B + 6) then seam[#seam + 1] = p end
	if #seam >= 600 then break end
end
local zfPre = zfightPairs(seam)
note(("   z-fighting existant avant (pieces de la couture, %d) : %d paires coplanaires."):format(#seam, countPairs(zfPre)))

-- ---------------------------------------------------------------- 4. decision
local refus = {}
if ecart > 0 then refus[#refus + 1] = ("%d ecart(s) de mesure"):format(ecart) end
if #bandDecor > 0 and not ALLOW_BAND_DECOR then refus[#refus + 1] = ("%d decor(s) ou PNJ dans la bande"):format(#bandDecor) end
local repBand = 0
for _, r in reperes do if not r:find("a cheval", 1, true) then repBand += 1 end end
if repBand > 0 and not ALLOW_BAND_DECOR then refus[#refus + 1] = ("%d repere(s) dans la bande"):format(repBand) end
if (#tears > 0 or #mixed > 0) and not ALLOW_TEARS then refus[#refus + 1] = ("%d piece(s) a cheval + %d groupe(s) dechire(s)"):format(#tears, #mixed) end
if DRY_RUN then
	note(("4. DECISION : %s"):format(#refus == 0 and "ECRITURE possible (relancer avec DRY_RUN = false)" or ("ECRITURE REFUSEE : " .. table.concat(refus, " ; "))))
	note("   Rien n'a ete ecrit. Apres l'ecriture : map033_translation_suite.luau (DRY_RUN puis ecriture), bounds_invisible.luau, ContractChecker en Edit, planche de 4 vues, save_place, journal de Studio.")
	return fin()
end
if #refus > 0 then note("4. ECRITURE REFUSEE : " .. table.concat(refus, " ; ") .. ". Rien n'a ete ecrit."); return fin() end

-- ---------------------------------------------------------------- 5. ecriture
CS:SetWaypoint("MAP034 z1 avant")
if not MB then MB = Instance.new("Folder"); MB.Name = "MapBackups"; MB.Parent = SSv end
if MB:FindFirstChild(BK_NAME) then note(("ARRET : la sauvegarde %s existe deja (un passage a deja ete fait). Rien n'a ete ecrit."):format(BK_NAME)); return fin() end
local bk = Instance.new("Folder"); bk.Name = BK_NAME
local ret = Instance.new("Folder"); ret.Name = "Retires"; ret.Parent = bk
for _, u in units do
	local cp = u:Clone()
	untag(cp); for _, d in cp:GetDescendants() do untag(d) end
	cp.Parent = bk
end
bk.Parent = MB
note(("5. sauvegarde : ServerStorage/MapBackups/%s (%d unites clonees, tags retires du clone, notes dans Map034_Tags)."):format(BK_NAME, #units))
-- 5a. unites a l'echelle autour de l'ancre (XL, 0, plan de facade du cote de l'unite)
local winZ = {}
for _, s in stores do local w = storeWindow(s); winZ[s] = w.Position.Z end
for _, u in units do
	local pv = u:GetPivot()
	local P = pv.Position
	local z0 = u:GetBoundingBox().Position.Z
	local sideZ = (z0 >= 0) and math.abs(winZ[stores[1]]) or -math.abs(winZ[stores[1]])
	local A = Vector3.new(XL, 0, sideZ)
	u:SetAttribute("Map034_OrigScale", u:GetScale()); u:SetAttribute("Map034_OrigPivot", pv)
	u:ScaleTo(u:GetScale() * K)
	u:PivotTo(u:GetPivot() + (1 - K) * (A - P))
end
-- 5b. travees d'etagere : taille d'origine autour de leur pied-centre ; Place portant un ShelfSlot
local nTrav, nPlace = 0, 0
for _, s in stores do
	local et = s:FindFirstChild("Interior") and s.Interior:FindFirstChild("Map029_Etageres")
	if et then
		local groups = {}
		for _, p in et:GetChildren() do
			local nn = p.Name:match("^Map029_(%d+)_")
			if nn and p:IsA("BasePart") then groups[nn] = groups[nn] or {}; table.insert(groups[nn], p) end
		end
		local anchors = {}
		local function back(p, A)
			p:SetAttribute("Map034_PreCF", p.CFrame); p:SetAttribute("Map034_PreSize", p.Size)
			local pos = p.CFrame.Position
			p.Size = p.Size / K
			p.CFrame = p.CFrame.Rotation + (A + (pos - A) / K)
		end
		for nn, ps in groups do
			local x0, x1, z0, z1, y0 = math.huge, -math.huge, math.huge, -math.huge, math.huge
			for _, p in ps do local a = aabb(p); x0 = math.min(x0, a[1]); x1 = math.max(x1, a[2]); z0 = math.min(z0, a[5]); z1 = math.max(z1, a[6]); y0 = math.min(y0, a[3]) end
			local A = Vector3.new((x0 + x1) / 2, y0, (z0 + z1) / 2)
			anchors[#anchors + 1] = A
			for _, p in ps do back(p, A) end
			nTrav += 1
		end
		for _, pl in s:GetDescendants() do
			if pl:IsA("BasePart") and pl.Parent and pl.Parent.Name == "ShelfSlots" then
				local hasSlot = false
				for _, c in pl:GetChildren() do if c:IsA("Attachment") and c.Name:match("^ShelfSlot_%d%d$") then hasSlot = true end end
				if hasSlot then
					local best, bd = nil, math.huge
					for _, A in anchors do local d = (pl.Position - A).Magnitude; if d < bd then best, bd = A, d end end
					if best and bd <= 12 then
						back(pl, best)
						for _, c in pl:GetChildren() do
							if c:IsA("Attachment") then c:SetAttribute("Map034_PreCF", c.CFrame); c.CFrame = c.CFrame.Rotation + c.CFrame.Position / K end
						end
						nPlace += 1
					end
				end
			end
		end
	end
end
note(("   travees remises a leur taille d'origine : %d ; Place avec ShelfSlot suivies : %d."):format(nTrav, nPlace))
-- 5c. fermeture de la bande
local nS, nR, nD = 0, 0, 0
local shiftV = Vector3.new(-DS, 0, 0)
for _, p in order do
	local c = classOf[p]
	if p.Parent then
		if c == "S" then
			p:SetAttribute("Map034_OrigCF", p.CFrame); p.CFrame = p.CFrame + shiftV; nS += 1
		elseif c == "R" then
			local a = aabb(p)
			p:SetAttribute("Map034_OrigCF", p.CFrame); p:SetAttribute("Map034_OrigSize", p.Size)
			local n0, n1 = Wf(a[1]), Wf(a[2])
			if n1 - n0 < 0.05 then
				local cp = p:Clone(); cp:SetAttribute("Map034_ParentPath", (p.Parent:GetFullName():gsub("^Workspace%.", ""))); untag(cp); cp.Parent = ret; p:Destroy(); nD += 1
			else resizeX(p, n0, n1); nR += 1 end
		elseif c == "D" and not protectedPart(p) and aabb(p)[4] < GROUND_TOP then
			local cp = p:Clone(); cp:SetAttribute("Map034_ParentPath", (p.Parent:GetFullName():gsub("^Workspace%.", ""))); untag(cp); cp.Parent = ret; p:Destroy(); nD += 1
		end
	end
end
for _, m in npcShift do m:SetAttribute("Map034_OrigCF", m:GetPivot()); m:PivotTo(m:GetPivot() + shiftV) end
zf:SetAttribute("Map034_K", K); zf:SetAttribute("Map034_DX", DS); zf:SetAttribute("Map033_Z1", f2(Lnew))
note(("   fermeture : %d pieces glissees de -%s (+ %d PNJ), %d raccourcies, %d dalles de sol rangees (Retires). Attribut Map033_Z1 = %s sur Map/Zone_1."):format(nS, f1(DS), #npcShift, nR, nD, f2(Lnew)))
CS:SetWaypoint("MAP034 z1 apres")

-- ---------------------------------------------------------------- 6. controles apres
local info
note("6. APRES l'ecriture :")
info = controls("APRES", K)
for _, s in stores do
	local a, b = before[s.Name], info[s.Name]
	local w = storeWindow(s)
	local mid = g1 + Lnew / 2
	note(("   %s : contrat %s ; rayons arretes %s -> %s (%s) ; devant la vitre %s -> %s (%s) ; vitre x %s, milieu de la zone neuve %s (ecart %s, %s)"):format(
		s.Name, a.contract == b.contract and "IDENTIQUE" or "DIFFERENT", tostring(a.blocked), tostring(b.blocked), (b.blocked or 0) <= (a.blocked or 0) and "ok" or "PLUS D'ARRETES",
		tostring(a.front), tostring(b.front), (b.front or 0) <= (a.front or 0) and "ok" or "PIECE DEVANT LA VITRE", f2(w.Position.X), f2(mid), f2(w.Position.X - mid), math.abs(w.Position.X - mid) <= 0.5 and "ok" or "HORS TOLERANCE"))
end
local zfPost = zfightPairs(seam)
local newPairs, shown = 0, 0
for p, t in zfPost do
	for q in t do
		if not (zfPre[p] and zfPre[p][q]) and not (zfPre[q] and zfPre[q][p]) then
			newPairs += 1
			if shown < 12 then shown += 1; note(("   z-fighting NOUVEAU : %s <-> %s"):format(pathOf(p), pathOf(q))) end
		end
	end
end
local nAfter = 0
for _, d in zf:GetDescendants() do if d:IsA("BasePart") then nAfter += 1 end end
note(("   z-fighting : %d paire(s) nouvelle(s) sur %d pieces de la couture (avant %d, apres %d) ; pieces de Map/Zone_1 : %d -> %d."):format(newPairs, #seam, countPairs(zfPre), countPairs(zfPost), nTotal, nAfter))
note("   A faire ensuite (executant) : ContractChecker en Edit (0 ligne rouge nouvelle), map033_translation_suite.luau, bounds_invisible.luau, planche de 4 vues (vitrine, sortie, objet), save_place, ligne du journal de Studio. Retour : MODE = \"RESTAURER\".")
return fin()
