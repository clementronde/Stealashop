--!nocheck
-- MAP-036 (13/12, demande de Clement) : zone 1, plus d'etageres, des PLOTS comme dans les autres zones, pour qu'on voie les colis beaucoup plus facilement.
-- Magasins touches : STORE_Z1_Superette et STORE_Z1_Kiosque (les deux magasins PNJ de la zone 1 ont les memes travees Map029).
-- Ce que fait le script :
--   * RANGE (jamais Destroy) Interior/Map029_Etageres (les 10 travees d'etagere, 110 pieces par magasin) dans ServerStorage/MapBackups/<DATE>_map036_z1_plots/<magasin>
--     (attribut Map036_OrigParent) ;
--   * CONSTRUIT Interior/Map036_Plots : 10 plots, un par ShelfSlot, sur les memes places que les travees (allee centrale, 2 rangees de chaque cote : x = +-14 et +-36,
--     profondeur 22, 71, 120 et 46,5, 95,5 depuis la vitre ; memoire magasins-salle-identique). Un plot = socle sombre 7,4 x 0,45 x 7,4, fut creme 4,6 x 1,3 x 4,6,
--     filet d'or terne #C39443 (jamais #FFC21A), plateau creme 6,6 x 0,37 x 6,6 ; hauteur totale 2,3 au-dessus du sol = la hauteur des presentoirs des zones 2 a 6 (colis a ~2,3).
--     Parts lisses (SmoothPlastic), sans tenons, sans lumiere, sans script, sans Highlight, CastShadow coupe, CanTouch coupe.
--   * DEPLACE les 10 ShelfSlot_01 a _10 (position seule, rotation gardee, ancienne place dans l'attribut Map036_Orig) sur le dessus du plateau ; nom, nombre et parent inchanges.
--   * Ne touche ni Window, WindowFractured, Shutter, Door, Bounds, SignPart, GuardSpawn, GuardPatrol, Floor, murs, plafond, RayonsMuraux, frigos, la coque ni la facade.
-- A lancer AVANT map036_retrecir.luau (les plots sont ensuite reduits avec tout le reste : hauteur 2,3 devient 1,4 ; le colis est reduit lui aussi, c'est lu au Config).
-- DRY_RUN = true par defaut : mesures et controles (recouvrements, gardes, allees, 5 rayons par colis depuis la vitre et depuis la porte), rien n'est ecrit.
-- Ecriture : DRY_RUN = false. Retour : MODE = "RESTAURER". Garde : DEV (131580149465482) ou LAB (univers 10779757060), Edit seulement.
local DRY_RUN = true
local MODE = "APPLIQUER" -- ou "RESTAURER"
local DATE = "2026-12-13"
local ETAPE = "map036_z1_plots"
local DEV_PLACE_ID = 131580149465482
local LAB_UNIVERSE_ID = 10779757060
local STORES = { "STORE_Z1_Superette", "STORE_Z1_Kiosque" }
local H = 2.3 -- hauteur du dessus du plateau au-dessus du sol (colis a ~2,3 dans les zones 2 a 6)
local SOCLE_C, FUT_C, OR_C, PLATEAU_C = "3B2C22", "E9DFC8", "C39443", "F1E8D2"
local ALLEE_MIN = 5 -- studs libres entre deux plots, et entre un plot et un mur
local GARDE_MIN = 2.5 -- un GuardPatrol ne doit pas etre dans un plot ni a moins de 2,5 de son bord

local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
local function f1(x) return string.format("%.1f", x) end
local SS = game:GetService("ServerStorage")
local CS = game:GetService("ChangeHistoryService")
local Tags = game:GetService("CollectionService")
if game.PlaceId ~= DEV_PLACE_ID and game.GameId ~= LAB_UNIVERSE_ID then note("[Z1 PLOTS] ARRET : ni le DEV ni le LAB, rien touche."); return fin() end
if game:GetService("RunService"):IsRunning() then note("[Z1 PLOTS] ARRET : Play en cours, Edit seulement."); return fin() end
local mapF = workspace:FindFirstChild("Map")
local zone1 = mapF and mapF:FindFirstChild("Zone_1")
if not zone1 then note("[Z1 PLOTS] ARRET : Workspace/Map/Zone_1 absent."); return fin() end
local WRITE = not DRY_RUN
note(("[Z1 PLOTS] %s : %s"):format(MODE, WRITE and "ECRITURE" or "DRY_RUN (rien n'est ecrit)"))
local NOM_SAUV = DATE .. "_" .. ETAPE
local MB = SS:FindFirstChild("MapBackups")

-- ---------------------------------------------------------------- geometrie (meme repere que map029_disposition_couloir)
local function repere(store)
	local b = store:FindFirstChild("Bounds")
	local w = store:FindFirstChild("Window")
	local bp = b.Position
	local look = b.CFrame.LookVector
	local wp = (w and w:IsA("BasePart")) and w.Position or (bp - look * 78)
	if (bp - wp):Dot(look) < 0 then look = -look end
	local zv = Vector3.new(look.X, 0, look.Z).Unit
	local xv = Vector3.yAxis:Cross(zv)
	return CFrame.fromMatrix(Vector3.new(bp.X, 0, bp.Z), xv, Vector3.yAxis, zv), b.Size.X, b.Size.Z
end
local function boiteCF(inv, cf, s)
	local rel = inv * cf
	local r, u, l = rel.RightVector, rel.UpVector, rel.LookVector
	local hx = (math.abs(r.X) * s.X + math.abs(u.X) * s.Y + math.abs(l.X) * s.Z) / 2
	local hy = (math.abs(r.Y) * s.X + math.abs(u.Y) * s.Y + math.abs(l.Y) * s.Z) / 2
	local hz = (math.abs(r.Z) * s.X + math.abs(u.Z) * s.Y + math.abs(l.Z) * s.Z) / 2
	local p = rel.Position
	return { x0 = p.X - hx, x1 = p.X + hx, y0 = p.Y - hy, y1 = p.Y + hy, z0 = p.Z - hz, z1 = p.Z + hz }
end
local function solDe(store)
	local fl = store:FindFirstChild("Floor")
	local y
	if fl and fl:IsA("BasePart") then y = fl.Position.Y + fl.Size.Y / 2 else local b = store.Bounds; y = b.Position.Y - b.Size.Y / 2 end
	local it = store:FindFirstChild("Interior")
	local fs = it and it:FindFirstChild("FloorShop")
	if fs and fs:IsA("BasePart") then y = math.max(y, fs.Position.Y + fs.Size.Y / 2) end
	return y
end
local function chemin(inst) return inst:GetFullName() end
local function pathOf(p)
	local cur = game
	for seg in string.gmatch(p, "[^%.]+") do cur = cur and cur:FindFirstChild(seg) end
	return cur
end

-- ---------------------------------------------------------------- RESTAURER
if MODE == "RESTAURER" then
	local bk = MB and MB:FindFirstChild(NOM_SAUV)
	if not bk then note("ARRET : sauvegarde MapBackups/" .. NOM_SAUV .. " absente."); return fin() end
	local rec = WRITE and CS:TryBeginRecording("MAP036_plots_restaurer")
	local n = 0
	for _, dossier in bk:GetChildren() do
		local store = zone1:FindFirstChild(dossier.Name)
		if store then
			for _, r in dossier:GetChildren() do
				local par = pathOf(r:GetAttribute("Map036_OrigParent") or "")
				if par then
					note(("remet %s dans %s"):format(r.Name, par:GetFullName()))
					if WRITE then r:SetAttribute("Map036_OrigParent", nil); r.Parent = par; n += 1 end
				end
			end
			for _, d in store:GetDescendants() do
				local o = d:GetAttribute("Map036_Orig")
				if o and d:IsA("Attachment") then
					note("remet " .. d.Name .. " a sa place")
					if WRITE then d.CFrame = o; d:SetAttribute("Map036_Orig", nil) end
				end
			end
			local pl = store:FindFirstChild("Interior") and store.Interior:FindFirstChild("Map036_Plots")
			if pl and WRITE then pl:Destroy() end
		end
	end
	if rec then CS:FinishRecording(rec, Enum.FinishRecordingOperation.Commit) end
	note(("[Z1 PLOTS] RESTAURER : %d groupes remis."):format(n))
	return fin()
end

-- ---------------------------------------------------------------- lecture et plan par magasin
local function lire(store)
	local G = { store = store }
	local b, w = store:FindFirstChild("Bounds"), store:FindFirstChild("Window")
	if not b or not w then return nil, "Bounds ou Window absent" end
	G.cf, G.sx, G.sz = repere(store)
	G.inv = G.cf:Inverse()
	G.sol = solDe(store)
	G.wb = boiteCF(G.inv, w.CFrame, w.Size)
	G.zWin = (G.wb.z0 + G.wb.z1) / 2
	G.slots = {}
	for k = 1, 10 do
		local a = store:FindFirstChild(string.format("ShelfSlot_%02d", k), true)
		if not a or not a:IsA("Attachment") then return nil, ("ShelfSlot_%02d absent"):format(k) end
		local p = G.cf:PointToObjectSpace(a.WorldPosition)
		G.slots[k] = { k = k, att = a, x = p.X, z = p.Z }
	end
	G.gardes = {}
	local gp = store:FindFirstChild("GuardPatrol")
	if gp then for _, g in gp:GetChildren() do if g:IsA("BasePart") then local p = G.cf:PointToObjectSpace(g.Position); G.gardes[#G.gardes + 1] = { n = g.Name, x = p.X, z = p.Z } end end end
	local door = store:FindFirstChild("Door")
	if door then
		local cf, sz
		if door:IsA("Model") then cf, sz = door:GetBoundingBox() else cf, sz = door.CFrame, door.Size end
		G.doorPos = cf.Position
	end
	return G
end

local PL = 7.4 -- empreinte
local function specs(G, s)
	local fl = G.sol
	local sp = {}
	local function add(nm, sx, sy, sz, y0, col, mat, collide)
		sp[#sp + 1] = { nm = nm, size = Vector3.new(sx, sy, sz), c = Vector3.new(s.x, fl + y0 + sy / 2, s.z), col = col, mat = mat, collide = collide }
	end
	add("Socle", PL, 0.45, PL, 0, SOCLE_C, "SmoothPlastic", true)
	add("Fut", 4.6, 1.3, 4.6, 0.45, FUT_C, "SmoothPlastic", true)
	add("Filet", 6.8, 0.18, 6.8, 1.75, OR_C, "SmoothPlastic", false)
	add("Plateau", 6.6, H - 1.93, 6.6, 1.93, PLATEAU_C, "SmoothPlastic", true)
	return sp
end

local function tire(from, to, rp) -- rayon qui ignore ce qui est invisible (Transparency >= 0,9) : Bounds, calques, plaques
	local ex = rp.FilterDescendantsInstances
	for _ = 1, 8 do
		local r = workspace:Raycast(from, to - from, rp)
		if r and r.Instance.Transparency >= 0.9 then ex[#ex + 1] = r.Instance; rp.FilterDescendantsInstances = ex else return r end
	end
	return nil
end
local function controles(G, aRanger)
	local pb = {}
	-- 1) empreintes
	local box = {}
	for k, s in G.slots do box[k] = { x0 = s.x - PL / 2, x1 = s.x + PL / 2, z0 = s.z - PL / 2, z1 = s.z + PL / 2 } end
	local minGap, gapTxt = 1e9, ""
	for i = 1, 10 do
		for j = i + 1, 10 do
			local a, b = box[i], box[j]
			local gx = math.max(a.x0 - b.x1, b.x0 - a.x1)
			local gz = math.max(a.z0 - b.z1, b.z0 - a.z1)
			local g = math.max(gx, gz)
			if g < minGap then minGap, gapTxt = g, ("%02d-%02d"):format(i, j) end
		end
	end
	note(("   allee mini entre deux plots : %s studs (%s) ; seuil %d"):format(f1(minGap), gapTxt, ALLEE_MIN))
	if minGap < ALLEE_MIN then pb[#pb + 1] = "allee entre plots < " .. ALLEE_MIN end
	local wallMin = 1e9
	for _, b in box do wallMin = math.min(wallMin, G.sx / 2 - b.x1, b.x0 + G.sx / 2, G.sz / 2 - b.z1, b.z0 + G.sz / 2) end
	note(("   distance mini plot-mur (Bounds) : %s ; seuil %d"):format(f1(wallMin), ALLEE_MIN))
	if wallMin < ALLEE_MIN then pb[#pb + 1] = "plot trop pres d'un mur" end
	-- 2) autres pieces dans l'empreinte (hors etageres rangees, structure, plafond, sol)
	local gc = 0
	for _, g in G.gardes do
		for k, b in box do
			local dx = math.max(b.x0 - g.x, 0, g.x - b.x1)
			local dz = math.max(b.z0 - g.z, 0, g.z - b.z1)
			if math.sqrt(dx * dx + dz * dz) < GARDE_MIN then gc += 1; note(("   ! %s a %s du plot %02d"):format(g.n, f1(math.sqrt(dx * dx + dz * dz)), k)) end
		end
	end
	if gc > 0 then pb[#pb + 1] = gc .. " point(s) de ronde trop pres d'un plot" end
	local gene = {}
	local it = G.store:FindFirstChild("Interior")
	if it then
		for _, d in it:GetDescendants() do
			if d:IsA("BasePart") and not aRanger[d] and d.CanCollide and d.Transparency < 0.95 then
				local nm = d.Name
				if not (nm:find("^Floor") or nm:find("^Ceiling") or nm:find("^InnerWall") or nm:find("^Int_") or nm:find("^EntranceMat") or nm:find("^Plancher")) then
					local bb = boiteCF(G.inv, d.CFrame, d.Size)
					if bb.y1 > G.sol + 0.3 and bb.y0 < G.sol + H + 3.5 then
						for k, b in box do
							if bb.x0 < b.x1 + 0.2 and bb.x1 > b.x0 - 0.2 and bb.z0 < b.z1 + 0.2 and bb.z1 > b.z0 - 0.2 then gene[#gene + 1] = ("%s/%02d"):format(d:GetFullName():gsub("^Workspace%.Map%.Zone_1%.", ""), k) end
						end
					end
				end
			end
		end
	end
	note(("   pieces qui recouvrent l'empreinte d'un plot (hors etageres rangees) : %d%s"):format(#gene, #gene > 0 and (" : " .. table.concat(gene, " ; ", 1, math.min(#gene, 8))) or ""))
	if #gene > 0 then pb[#pb + 1] = #gene .. " piece(s) dans l'empreinte" end
	-- 3) rayons : 5 par colis depuis la vitre, 5 depuis la porte (les plots et le mobilier gardé arretent un rayon ; les etageres rangees sont ignorees)
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude
	local excl = {}
	for _, n in { "Window", "WindowFractured", "Shutter", "Door", "Facade", "Bounds" } do local o = G.store:FindFirstChild(n); if o then excl[#excl + 1] = o end end
	for d in aRanger do excl[#excl + 1] = d end
	rp.FilterDescendantsInstances = excl
	rp.RespectCanCollide = false
	local function visible(from, to)
		local dir = to - from
		local r = tire(from, to, rp)
		return r == nil or (r.Position - to).Magnitude < 3.2
	end
	local vit, por, tot = 0, 0, 0
	local pires = {}
	for k, s in G.slots do
		local top = G.cf:PointToWorldSpace(Vector3.new(s.x, G.sol + H + 1.5, s.z))
		local vOk, pOk = 0, 0
		for i = -2, 2 do
			local w = G.cf:PointToWorldSpace(Vector3.new(i * 14, G.sol + 8, G.zWin - 3))
			if visible(w, top) then vOk += 1 end
			if G.doorPos then
				local d = Vector3.new(G.doorPos.X, G.sol + 7, G.doorPos.Z)
				local dd = d + (G.cf.RightVector * (i * 1.2))
				if visible(dd, top) then pOk += 1 end
			end
		end
		vit += vOk; por += pOk; tot += 5
		if vOk == 0 then pires[#pires + 1] = ("slot %02d invisible depuis la vitre"):format(k) end
	end
	note(("   rayons (colis centre, 5 points de la vitre, 5 de la porte) : %d / %d vus depuis la vitre, %d / %d depuis la porte"):format(vit, tot, por, G.doorPos and tot or 0))
	if #pires > 0 then pb[#pb + 1] = table.concat(pires, " ; ") end
	return pb
end

-- ---------------------------------------------------------------- programme
local bk, rec
if WRITE then
	if not MB then MB = Instance.new("Folder"); MB.Name = "MapBackups"; MB.Parent = SS end
	if MB:FindFirstChild(NOM_SAUV) then note("ARRET : MapBackups/" .. NOM_SAUV .. " existe deja (RESTAURER d'abord). Rien touche."); return fin() end
	bk = Instance.new("Folder"); bk.Name = NOM_SAUV; bk.Parent = MB
	rec = CS:TryBeginRecording("MAP036_plots")
end
local bilan = {}
for _, nom in STORES do
	local store = zone1:FindFirstChild(nom)
	if not store then note(("! %s absent de Zone_1"):format(nom)); bilan[nom] = "absent"
	else
		local G, err = lire(store)
		if not G then note(("! %s : %s"):format(nom, err)); bilan[nom] = "ARRET"
		else
			local it = store:FindFirstChild("Interior")
			local old = it and it:FindFirstChild("Map029_Etageres")
			local aRanger = {}
			if old then for _, d in old:GetDescendants() do if d:IsA("BasePart") then aRanger[d] = true end end end
			note(("%s : sol y %s, salle %s x %s, %d pieces d'etagere a ranger, vitre z %s"):format(nom, f1(G.sol), f1(G.sx), f1(G.sz), (function() local n = 0 for _ in aRanger do n += 1 end return n end)(), f1(G.zWin)))
			if not old then note("   ! pas de dossier Map029_Etageres : un autre mobilier porte peut-etre les colis (a regarder avant d'ecrire)") end
			local pb = controles(G, aRanger)
			for k = 1, 10 do local s = G.slots[k]; note(("   slot %02d : x %s, profondeur %s depuis le centre, y colis %s -> %s"):format(k, f1(s.x), f1(s.z), f1(G.slots[k].att.WorldPosition.Y), f1(G.sol + H))) end
			if #pb > 0 then
				note(("   ! %s : %s"):format(nom, table.concat(pb, " | ")))
				bilan[nom] = "A REVOIR"
			else bilan[nom] = "OK" end
			if WRITE and bilan[nom] == "OK" then
				local dossier = Instance.new("Folder"); dossier.Name = nom; dossier.Parent = bk
				if old then old:SetAttribute("Map036_OrigParent", chemin(old.Parent)); old.Parent = dossier end
				local fold = Instance.new("Folder"); fold.Name = "Map036_Plots"; fold:SetAttribute("Map036", true); fold.Parent = it or store
				local nP = 0
				for k = 1, 10 do
					local s = G.slots[k]
					for _, sp in specs(G, s) do
						local p = Instance.new("Part")
						p.Name = ("Map036_%02d_%s"):format(k, sp.nm)
						p.Anchored = true
						p.Size = sp.size
						p.CFrame = G.cf * CFrame.new(sp.c)
						p.Color = Color3.fromHex(sp.col)
						p.Material = Enum.Material[sp.mat]
						p.CanCollide = sp.collide
						p.CanTouch = false
						p.CastShadow = false
						p.TopSurface = Enum.SurfaceType.Smooth
						p.BottomSurface = Enum.SurfaceType.Smooth
						p.Parent = fold
						nP += 1
					end
					local a = s.att
					a:SetAttribute("Map036_Orig", a.CFrame)
					local wp = G.cf:PointToWorldSpace(Vector3.new(s.x, G.sol + H, s.z))
					a.WorldCFrame = CFrame.new(wp) * (a.WorldCFrame - a.WorldCFrame.Position)
				end
				note(("   ECRIT : %d pieces dans %s, 10 ShelfSlot poses a %s au-dessus du sol, etageres rangees dans MapBackups/%s/%s"):format(nP, fold:GetFullName(), f1(H), NOM_SAUV, nom))
			end
		end
	end
end
if rec then CS:FinishRecording(rec, Enum.FinishRecordingOperation.Commit) end
local ok = true
for n, r in bilan do note(("   bilan %s : %s"):format(n, r)); if r ~= "OK" then ok = false end end
note(("[Z1 PLOTS] %s. Suite : relire la vue de l'interieur depuis l'entree (capture), puis map036_retrecir.luau."):format(ok and "tout est OK" or "AU MOINS UN MAGASIN A REVOIR (rien n'est ecrit pour lui)"))
return fin()
