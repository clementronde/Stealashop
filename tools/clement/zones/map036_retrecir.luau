--!nocheck
-- MAP-036 : RETRECIR LA MAP (13/12). Une seule homothetie de tout le couloir, de centre P = (30,4 ; 0,45 ; 0) (ZoneGate_1, dessus du sol), coefficient K = 0,6.
--   x' = 30,4 + K (x - 30,4)   y' = 0,45 + K (y - 0,45)   z' = K z
-- Comme c'est UNE seule fonction lineaire pour tout le couloir, les zones restent collees (aucune couture, aucune translation par zone) et chaque vitrine reste au
-- milieu de sa zone (l'ecart de +9 de la zone 3 et de -9 de la zone 2 est seulement reduit a +-5,4 : voir RECENTRER plus bas, rien n'est recentre par defaut).
-- Ce qui est transforme : tout ce qui est sous Map/Zone_1..6 et Greybox/Corridor/Zone_1..6 (pieces : taille x K et position ; PNJ avec Humanoid : position seulement,
-- jamais la taille ; Attachment : position locale x K ; lumieres : Range x K ; ParticleEmitter : Size, Speed x K ; Beam : Width x K ; Texture : StudsPerTile x K ;
-- SurfaceGui : PixelsPerStud / K ; attributs en position absolue : ShutterClosedPivot, Map032_Avant (Vector3 ou CFrame), OrigX, Map033_OrigX (x), Map014_dx (x K))
-- + Map/LimitesInvisibles (epaisseur gardee). Ne touche JAMAIS : Map/Hub, Map/Entry (NightWall x 27), Map/Bounds_Invisible (a refaire avec tools/clement/map/bounds_invisible.luau),
-- Lighting, src, scripts. Aucun nom, aucun tag, aucun enfant du contrat ne change (les tags restent sur place : on ne fait que Size et CFrame).
-- Les colis et les objets (poses par le code, ShelfBox, ITM_) ne sont pas dans la carte : jamais mis a l'echelle ici.
-- DRY_RUN = true par defaut : mesure, plan, controles AVANT et simulation (rayons, vitrines, z-fighting des sols), AUCUNE ecriture.
-- Ecriture : DRY_RUN = false ET ALLOW_WRITE = true (deux verrous). Sauvegarde : ServerStorage/MapBackups/<DATE>_map036_avant (clones sans tags, attribut Map036_Tags).
-- Retour : MODE = "RESTAURER". Garde : DEV (place 131580149465482) ou LAB (univers 10779757060), Edit seulement, jamais PROD.
-- Apres l'ecriture (exécutant) : bounds_invisible.luau (DRY_RUN puis ecriture), ContractChecker, save_place, journal de Studio, planche de 4 vues.
local REMPLACE_PAR_V2 = true -- plan v2 (13/12) : utiliser map036_retrecir_v2.luau (vitrines au bord de la route) ; mettre false seulement pour la variante B (homothetie pure)
if REMPLACE_PAR_V2 then print("[MAP036] remplace par map036_retrecir_v2.luau. Rien fait."); return end
local DRY_RUN = true
local ALLOW_WRITE = false
local MODE = "RETRECIR" -- ou "RESTAURER"
local K = 0.6
local PX, PY, PZ = 30.4, 0.45, 0
local DATE = "2026-12-13"
local DEV_PLACE_ID = 131580149465482
local LAB_UNIVERSE_ID = 10779757060
local RECENTRER = false -- true : translate chaque magasin (PivotTo) pour que la vitre soit au milieu exact de sa zone neuve (a +-0,5) ; a juger apres le DRY_RUN
local EPAISSEUR_MIN = 0.05 -- plancher d'epaisseur (13/12, decision du Chef) : une dimension qui passerait sous 0,05 est ramenee a 0,05 ; une piece deja plus fine garde sa taille d'origine ; les positions sont reduites normalement
local THIN = 12 -- murs invisibles : une dimension <= 12 est une epaisseur, gardee telle quelle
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

if game.PlaceId ~= DEV_PLACE_ID and game.GameId ~= LAB_UNIVERSE_ID then note("[MAP036] ARRET : ni le DEV ni le LAB, rien touche."); return fin() end
if game:GetService("RunService"):IsRunning() then note("[MAP036] ARRET : Play en cours, Edit seulement."); return fin() end
local mapF = workspace:FindFirstChild("Map")
local greyF = workspace:FindFirstChild("Greybox")
local corr = greyF and greyF:FindFirstChild("Corridor")
if not mapF or not corr then note("[MAP036] ARRET : Map ou Greybox/Corridor absent."); return fin() end
local WRITE = (not DRY_RUN) and ALLOW_WRITE and MODE == "RETRECIR"
note(("[MAP036] %s K=%.2f centre (%.1f ; %.2f ; %.1f) : %s"):format(MODE, K, PX, PY, PZ, MODE == "RESTAURER" and "RESTAURATION" or (WRITE and "ECRITURE" or "DRY_RUN (rien n'est ecrit)")))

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
	note(("[MAP036] RESTAURER %s : %d dossiers remis. Puis bounds_invisible.luau, save_place, journal."):format((DRY_RUN or not ALLOW_WRITE) and "(simulation)" or "fait", n))
	return fin()
end

-- ---------------------------------------------------------------- fonctions de la transformation
local function Tp(v) return Vector3.new(PX + (v.X - PX) * K, PY + (v.Y - PY) * K, PZ + (v.Z - PZ) * K) end
local function Tx(x) return PX + (x - PX) * K end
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

-- ---------------------------------------------------------------- 1. inventaire
local roots = {}
for k = 1, 6 do
	local z = mapF:FindFirstChild("Zone_" .. k)
	if z then roots[#roots + 1] = { inst = z, key = "Map/Zone_" .. k } end
	local g = corr:FindFirstChild("Zone_" .. k)
	if g then roots[#roots + 1] = { inst = g, key = "Greybox/Corridor/Zone_" .. k } end
end
local lim = mapF:FindFirstChild("LimitesInvisibles")
local npc = {}
for _, r in roots do for _, d in r.inst:GetDescendants() do if d:IsA("Humanoid") and d.Parent then npc[d.Parent] = true end end end
local function inNPC(inst) local p = inst; while p and p ~= workspace do if npc[p] then return true end p = p.Parent end return false end
local L = { parts = {}, npcs = {}, att = {}, lights = {}, emit = {}, beams = {}, tex = {}, sgui = {}, prompts = 0, attrDone = {}, attrOther = {}, tiny = {}, floored = {}, welds = 0 }
for m in npc do L.npcs[#L.npcs + 1] = m end
for _, r in roots do
	local function visit(d)
		if d:IsA("BasePart") then
			if not inNPC(d) then
				L.parts[#L.parts + 1] = d
				local s = d.Size
				if math.min(s.X, s.Y, s.Z) < EPAISSEUR_MIN then L.tiny[#L.tiny + 1] = d
				elseif math.min(s.X, s.Y, s.Z) * K < EPAISSEUR_MIN then L.floored[#L.floored + 1] = d end
			end
		elseif inNPC(d) then return
		elseif d:IsA("Attachment") then L.att[#L.att + 1] = d
		elseif d:IsA("PointLight") or d:IsA("SpotLight") or d:IsA("SurfaceLight") then L.lights[#L.lights + 1] = d
		elseif d:IsA("ParticleEmitter") then L.emit[#L.emit + 1] = d
		elseif d:IsA("Beam") then L.beams[#L.beams + 1] = d
		elseif d:IsA("Texture") then L.tex[#L.tex + 1] = d
		elseif d:IsA("SurfaceGui") and d.SizingMode == Enum.SurfaceGuiSizingMode.PixelsPerStud then L.sgui[#L.sgui + 1] = d
		elseif d:IsA("ProximityPrompt") then L.prompts += 1
		elseif d:IsA("Weld") or d:IsA("Motor6D") then L.welds += 1 end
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
note(("1. Inventaire : %d dossiers de zone ; %d pieces a mettre a l'echelle ; %d modeles avec Humanoid (position seulement) ; %d Attachment ; %d lumieres ; %d ParticleEmitter ; %d Beam ; %d Texture ; %d SurfaceGui (PixelsPerStud) ; %d ProximityPrompt (NON mis a l'echelle) ; %d Weld/Motor6D (non touches)."):format(#roots, #L.parts, #L.npcs, #L.att, #L.lights, #L.emit, #L.beams, #L.tex, #L.sgui, L.prompts, L.welds))
note(("   attributs en position absolue a transformer : %d ; attributs Vector3/CFrame NON listes (a lire a la main) : %d%s"):format(#L.attrDone, #L.attrOther, #L.attrOther > 0 and (" ex. " .. L.attrOther[1]) or ""))
note(("   pieces dont une dimension passerait sous 0,05 : %d ramenees au plancher de %s (position reduite, epaisseur 0,05) ; %d deja plus fines (taille gardee, seule la position est reduite) ; seuil d'arret : plus de 200 pieces encore sous le plancher%s"):format(#L.floored, f2(EPAISSEUR_MIN), #L.tiny, #L.tiny > 0 and (" ex. " .. L.tiny[1]:GetFullName():gsub("^Workspace%.Map%.", "")) or ""))
if lim then note(("   Map/LimitesInvisibles : %d murs (epaisseur <= %d gardee)."):format(#lim:GetChildren(), THIN)) end

-- ---------------------------------------------------------------- 2. portes, longueurs, vitrines (avant -> apres prevu)
local gate = {}
for _, t in Tags:GetTagged("ZoneGate") do
	local k = t:GetAttribute("Zone")
	if k and t:IsDescendantOf(workspace) then gate[k] = t:IsA("Model") and t:GetPivot().Position.X or t.Position.X end
end
local cf = mapF:FindFirstChild("Zone_6") and mapF.Zone_6:FindFirstChild("Collision_Fin", true)
if cf then local _, x1 = bx(cf); gate[7] = x1 end
local line, lenOld, lenNew = {}, 0, 0
for k = 1, 7 do
	if gate[k] then line[#line + 1] = ("%s %s -> %s"):format(k <= 6 and ("ZoneGate_" .. k) or "fin", f1(gate[k]), f1(Tx(gate[k]))) end
end
note("2. Portes (avant -> apres) : " .. table.concat(line, " ; "))
if gate[1] and gate[7] then
	lenOld = gate[7] - gate[1]; lenNew = lenOld * K
	note(("   couloir : %s -> %s studs (%.0f %%)"):format(f1(lenOld), f1(lenNew), (K - 1) * 100))
end
local function zoneMid(k) if gate[k] and gate[k + 1] then return (gate[k] + gate[k + 1]) / 2 end end
local stores = {}
for _, m in Tags:GetTagged("NPCStore") do
	if m:IsDescendantOf(mapF) then stores[#stores + 1] = m end
end
table.sort(stores, function(a, b) return a:GetFullName() < b:GetFullName() end)
local function storeLine(m, after)
	local k = m:GetAttribute("Zone")
	local w, b = m:FindFirstChild("Window"), m:FindFirstChild("Bounds")
	if not (k and w and b) then return ("! %s : Window, Bounds ou Zone manquant"):format(m.Name) end
	local wp, ws, bs = w.Position, w.Size, b.Size
	if not after then wp, ws, bs = Tp(wp), ws * K, bs * K end
	local mid = zoneMid(k)
	if mid then mid = after and mid or Tx(mid) end
	return ("   %-26s zone %s : vitre x %s z %s, %s x %s ; salle %s x %s x %s ; ecart au milieu %s"):format(m.Name, tostring(k), f1(wp.X), f1(wp.Z), f1(ws.X), f1(ws.Y), f1(bs.X), f1(bs.Y), f1(bs.Z), mid and string.format("%+.2f", mid - wp.X) or "?")
end
note("3. Magasins AVANT (mesure) :")
for _, m in stores do
	local w, b = m:FindFirstChild("Window"), m:FindFirstChild("Bounds")
	local k = m:GetAttribute("Zone")
	if w and b then note(storeLine(m, true)) end
end
note(("   Magasins APRES (prevu, K = %.2f ; cible : salle %s x %s x %s, vitre %s x %s, dégagement 12 -> %s) :"):format(K, f1(112.5 * K), f1(23.4 * K), f1(157.5 * K), f1(76.97 * K), f1(34 * K), f1(12 * K)))
for _, m in stores do if m:FindFirstChild("Window") and m:FindFirstChild("Bounds") then note(storeLine(m, false)) end end

-- ---------------------------------------------------------------- 3. mur du hub (lecture seule)
local hub = mapF:FindFirstChild("Hub")
local gp = hub and hub:FindFirstChild("Walls") and hub.Walls:FindFirstChild("GatePost_N")
local gs = hub and hub:FindFirstChild("Walls") and hub.Walls:FindFirstChild("GatePost_S")
local openZ = nil
if gp and gs then
	local _, _, n0 = bx(gp); local _, _, _, s1 = bx(gs)
	openZ = { s1, n0 } -- bord interieur de chaque pilier
	note(("4. Hub : ouverture de la porte du hub entre les piliers z %s et %s (%s de large) ; rue (facade a facade) 240 ; apres K : %s"):format(f1(s1), f1(n0), f1(n0 - s1), f1(240 * K)))
end
do
	local nWall, hMax, zMin, zMax = 0, 0, math.huge, -math.huge
	local sz = hub and hub:FindFirstChild("SafeZone")
	if hub and hub:FindFirstChild("Walls") then
		for _, d in hub.Walls:GetDescendants() do
			if d:IsA("BasePart") and d.Position.X > 24 and d.Position.X < 33 and math.abs(d.Position.Z) > 64 and math.abs(d.Position.Z) < 300 then
				nWall += 1
				hMax = math.max(hMax, d.Position.Y + d.Size.Y / 2)
				zMin = math.min(zMin, math.abs(d.Position.Z)); zMax = math.max(zMax, math.abs(d.Position.Z))
			end
		end
	end
	note(("   mur est du hub (x 24 a 33) : %d pieces, |z| de %s a %s, hauteur max %s ; SafeZone %s ; Spawn %s ; NightWall x 27 (ne bouge pas)"):format(nWall, f1(zMin), f1(zMax), f1(hMax), sz and ("x " .. f1(sz.Position.X - sz.Size.X / 2) .. " a " .. f1(sz.Position.X + sz.Size.X / 2) .. ", z +-" .. f1(sz.Size.Z / 2)) or "?", hub and hub:FindFirstChild("Spawn") and f1(hub.Spawn.Position.X) or "?"))
end

-- ---------------------------------------------------------------- 4. rayons : vitres cachees (avant, et apres l'ecriture)
local function raysStreet(m)
	local w = m:FindFirstChild("Window")
	if not w then return 0, 0 end
	local s = w.Position.Z >= 0 and 1 or -1
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude
	local nStop, n = 0, 0
	for i = -10, 10 do
		for j = -7, 7 do
			local tx = w.Position.X + i / 10 * w.Size.X / 2 * 0.98
			local ty = w.Position.Y + j / 7 * w.Size.Y / 2 * 0.98
			local origin = Vector3.new(tx, ty, 0)
			local r = workspace:Raycast(origin, Vector3.new(0, 0, s * (math.abs(w.Position.Z) + 1)), rp)
			n += 1
			if not (r and (r.Instance == w or r.Instance:IsDescendantOf(m))) then nStop += 1 end
		end
	end
	return nStop, n
end
local function raysHub(label)
	-- depuis le hub (spawn, et le long du mur est), vers le centre de chaque vitre : qui cache ?
	local samples = { Vector3.new(-7, 5, 0) }
	for _, z in { -110, -90, -64, -40, -20, 0, 20, 40, 64, 90, 110 } do samples[#samples + 1] = Vector3.new(20, 5, z) end
	local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude
	local blockers, nStop, n = {}, 0, 0
	for _, m in stores do
		local w = m:FindFirstChild("Window")
		local k = m:GetAttribute("Zone")
		if w and k and k <= 2 then
			for _, sp in samples do
				n += 1
				local r = workspace:Raycast(sp, w.Position - sp, rp)
				if r and not (r.Instance == w or r.Instance:IsDescendantOf(m)) then
					nStop += 1
					local nm = r.Instance:GetFullName():gsub("^Workspace%.Map%.", ""):match("^[^%.]+%.[^%.]+") or r.Instance.Name
					blockers[nm] = (blockers[nm] or 0) + 1
				end
			end
		end
	end
	local arr = {}
	for nm, c in blockers do arr[#arr + 1] = ("%s x%d"):format(nm, c) end
	table.sort(arr)
	note(("5. %s : rayons du hub vers les vitres des zones 1 et 2 (%d points de depart) : %d / %d arretes%s"):format(label, #samples, nStop, n, #arr > 0 and (" ; par " .. table.concat(arr, ", ")) or ""))
end
local function raysAll(label)
	local tot, totN = 0, 0
	for _, m in stores do
		local a, n = raysStreet(m)
		tot += a; totN += n
		note(("   %s rue -> vitre : %-26s %d / %d arretes"):format(label, m.Name, a, n))
	end
	note(("   %s total : %d / %d rayons arretes."):format(label, tot, totN))
	return tot
end
raysHub("AVANT")
local stopBefore = raysAll("AVANT")

-- ---------------------------------------------------------------- 5. z-fighting prevu des sols (couches horizontales)
local function layerTops(predict)
	local cells = {}
	for _, p in L.parts do
		local c = p.CFrame
		if math.abs(c.UpVector.Y) > 0.999 and p.Size.Y < 3 then
			local x0, x1, z0, z1 = bx(p)
			local top = c.Position.Y + p.Size.Y / 2
			if predict then x0, x1, z0, z1, top = Tx(x0), Tx(x1), z0 * K, z1 * K, PY + (top - PY) * K end
			local key = math.floor((x0 + x1) / 2 / 8) .. ":" .. math.floor((z0 + z1) / 2 / 8)
			local t = cells[key]; if not t then t = {}; cells[key] = t end
			t[#t + 1] = { p, x0, x1, z0, z1, top }
		end
	end
	return cells
end
local function fightPairs(predict)
	local cells, res = layerTops(predict), {}
	for _, list in cells do
		for i = 1, #list do
			for j = i + 1, #list do
				local a, b = list[i], list[j]
				local ox = math.min(a[3], b[3]) - math.max(a[2], b[2])
				local oz = math.min(a[5], b[5]) - math.max(a[4], b[4])
				if ox > 0.2 and oz > 0.2 and math.abs(a[6] - b[6]) < 0.012 and a[1].Color ~= b[1].Color then
					res[a[1]:GetFullName() .. "|" .. b[1]:GetFullName()] = { a[1], b[1] }
				end
			end
		end
	end
	return res
end
local before = fightPairs(false)
local afterP = fightPairs(true)
local newFight, nb = {}, 0
for k, v in afterP do if not before[k] then newFight[#newFight + 1] = v; nb += 1 end end
local nb0 = 0 for _ in before do nb0 += 1 end
note(("6. Couches de sol de couleurs differentes a moins de 0,012 l'une de l'autre : %d avant ; %d apres K (nouvelles : %d, les couches a 0,03 se resserrent a %s)%s. Controle partiel : la repasse zfight_check.luau reste obligatoire."):format(nb0, nb0 + nb, nb, f2(0.03 * K), nb > 0 and (" ex. " .. newFight[1][1].Name .. " / " .. newFight[1][2].Name) or ""))

if not WRITE then
	note("[MAP036] DRY_RUN termine : rien n'a ete ecrit. Pour ecrire : DRY_RUN = false ET ALLOW_WRITE = true (apres lecture de ce rapport).")
	return fin()
end

-- ---------------------------------------------------------------- 6. ECRITURE
CHS:SetWaypoint("MAP036 avant")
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

for _, p in L.parts do
	local c = p.CFrame
	local np = Tp(c.Position)
	local sz = p.Size
	local function ax(v) local w = v * K; if w >= EPAISSEUR_MIN then return w end return math.min(v, EPAISSEUR_MIN) end
	p.Size = Vector3.new(ax(sz.X), ax(sz.Y), ax(sz.Z))
	p.CFrame = CFrame.new(np) * (c - c.Position)
end
for _, m in L.npcs do
	local pv = m:GetPivot()
	local np = Tp(pv.Position)
	m:PivotTo(CFrame.new(np.X, pv.Position.Y, np.Z) * (pv - pv.Position)) -- taille et hauteur gardees
end
for _, a in L.att do a.Position = a.Position * K end
for _, l in L.lights do l.Range = l.Range * K end
for _, e in L.emit do
	e.Size = nsK(e.Size)
	e.Speed = NumberRange.new(e.Speed.Min * K, e.Speed.Max * K)
	e.Acceleration = e.Acceleration * K
end
for _, b in L.beams do b.Width0 = b.Width0 * K; b.Width1 = b.Width1 * K; b.CurveSize0 = b.CurveSize0 * K; b.CurveSize1 = b.CurveSize1 * K end
for _, t in L.tex do t.StudsPerTileU = t.StudsPerTileU * K; t.StudsPerTileV = t.StudsPerTileV * K end
for _, s in L.sgui do s.PixelsPerStud = s.PixelsPerStud / K end
for _, e in L.attrDone do
	local d, name, v = e[1], e[2], e[3]
	d:SetAttribute("Map036_Orig_" .. name, v)
	if typeof(v) == "Vector3" then d:SetAttribute(name, Tp(v))
	elseif typeof(v) == "CFrame" then d:SetAttribute(name, CFrame.new(Tp(v.Position)) * (v - v.Position))
	elseif SCALE_NUM[name] then d:SetAttribute(name, v * K)
	else d:SetAttribute(name, Tx(v)) end
end
if lim then
	for _, w in lim:GetChildren() do
		if w:IsA("BasePart") and w.Position.X >= PX - 1 then
			local s = w.Size
			local c = w.CFrame
			local function dim(v) return v <= THIN and v or v * K end
			w.Size = Vector3.new(dim(s.X), dim(s.Y), dim(s.Z))
			w.CFrame = CFrame.new(Tp(c.Position)) * (c - c.Position)
		end
	end
end
if RECENTRER then
	for _, m in stores do
		local k, w = m:GetAttribute("Zone"), m:FindFirstChild("Window")
		local mid = zoneMid(k)
		if mid and w then
			local dx = Tx(mid) - w.Position.X
			if math.abs(dx) > 0.5 then m:PivotTo(m:GetPivot() + Vector3.new(dx, 0, 0)); note(("   %s recentre de %+.2f"):format(m.Name, dx)) end
		end
	end
end
CHS:SetWaypoint("MAP036 apres")
note(("6. ECRITURE faite : %d pieces, %d PNJ deplaces, %d lumieres, %d emetteurs, %d beams, %d textures, %d SurfaceGui, %d attributs."):format(#L.parts, #L.npcs, #L.lights, #L.emit, #L.beams, #L.tex, #L.sgui, #L.attrDone))

-- ---------------------------------------------------------------- 7. controles apres
local okAll = true
note("7. APRES : magasins (contrat et taille) :")
for _, m in stores do
	local k, w, b = m:GetAttribute("Zone"), m:FindFirstChild("Window"), m:FindFirstChild("Bounds")
	local good = k ~= nil and w ~= nil and b ~= nil and Tags:HasTag(m, "NPCStore")
	if w and b then
		good = good and math.abs(b.Size.X - 112.5 * K) <= 0.5 and math.abs(b.Size.Z - 157.5 * K) <= 0.5 and math.abs(w.Size.Y - 34 * K) <= 0.2
	end
	for _, nm in { "Window", "WindowFractured", "Shutter", "Door", "Bounds", "GuardSpawn", "SignPart" } do if not m:FindFirstChild(nm) then good = false; note(("   ! %s : enfant %s absent"):format(m.Name, nm)) end end
	for i = 1, 10 do if not m:FindFirstChild(("ShelfSlot_%02d"):format(i)) then good = false; note(("   ! %s : ShelfSlot_%02d absent"):format(m.Name, i)) end end
	if not good then okAll = false end
	note(storeLine(m, true) .. (good and "  ok" or "  A REVOIR"))
end
raysHub("APRES")
local stopAfter = raysAll("APRES")
if stopAfter > stopBefore then okAll = false; note(("   ! %d rayons arretes de plus qu'avant : regarder devant les vitres (le degagement passe de 12 a %s)."):format(stopAfter - stopBefore, f1(12 * K))) end
local afterNow = fightPairs(false)
local nA = 0 for _ in afterNow do nA += 1 end
note(("   couches de sol a moins de 0,012 : %d (avant %d)."):format(nA, nb0))
note(("[MAP036] ECRITURE terminee : %s. A faire : bounds_invisible.luau (DRY_RUN puis ecriture), ContractChecker (aucune ligne rouge nouvelle), save_place, ligne dans docs/claude/journal-studio.md, planche de 4 vues. Retour : MODE = \"RESTAURER\"."):format(okAll and "controles OK" or "CONTROLES A REVOIR"))
return fin()
