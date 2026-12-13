--!nocheck
-- MAP-036 (13/12), derniere etape du lot : CONTROLE DE LECTURE SEULE, a lancer apres chaque etape et a la fin. N'ecrit RIEN (pas de sauvegarde, pas de ChangeHistory).
-- Il lit et chiffre : longueur de chaque zone (ZoneGate_k, fin = Collision_Fin / NextZoneWall), ordre croissant, vitre de chaque magasin PNJ au milieu de sa zone (a +-0,5), distance de l'apparition
-- (le hub, Spawn) a la premiere vitre et a la fin, contrat de chaque NPCStore (enfants obligatoires, ShelfSlot_01 a _10, GuardSpawn, attribut Zone), rayons rue -> vitre (21 x 15 = 315 par vitre, aucun
-- arrete : rien devant la vitre sur 12 studs, 7,2 apres K), rayons hub -> vitres de la zone 1, murs invisibles (LimitesInvisibles et Bounds_Invisible presents), ZoneGate et NightWall.
-- Seuils d'arret pour continuer le lot : 0 ligne « ! », 0 rayon arrete, vitres a 0,5 du milieu, ordre croissant, 12 magasins au contrat.
-- Garde : DEV (131580149465482) ou LAB (univers 10779757060), Edit seulement. Rien d'ecrit : peut etre relance autant qu'on veut.
local DEV_PLACE_ID = 131580149465482
local LAB_UNIVERSE_ID = 10779757060
local CIBLES = { 115, 190, 205, 220, 235, 250 } -- progression douce (piste 2)
local OBLIGATOIRES = { "Window", "WindowFractured", "Shutter", "Door", "Bounds", "SignPart" }

local out = {}
local nBang = 0
local function note(s) out[#out + 1] = s end
local function bang(s) nBang += 1; out[#out + 1] = "! " .. s end
local function fin() note(("[CONTROLE] %d ligne(s) « ! »."):format(nBang)); local r = table.concat(out, "\n"); print(r); return r end
local function f1(x) return string.format("%.1f", x) end
local Tags = game:GetService("CollectionService")
if game.PlaceId ~= DEV_PLACE_ID and game.GameId ~= LAB_UNIVERSE_ID then note("[CONTROLE] ARRET : ni le DEV ni le LAB."); return fin() end
if game:GetService("RunService"):IsRunning() then note("[CONTROLE] ARRET : Play en cours, Edit seulement."); return fin() end
local mapF = workspace:FindFirstChild("Map")
local corr = workspace:FindFirstChild("Greybox") and workspace.Greybox:FindFirstChild("Corridor")
if not mapF or not corr then note("[CONTROLE] ARRET : Map ou Greybox/Corridor absent."); return fin() end

local function bxx(p)
	local c, s = p.CFrame, p.Size
	local hx = (math.abs(c.RightVector.X) * s.X + math.abs(c.UpVector.X) * s.Y + math.abs(c.LookVector.X) * s.Z) / 2
	return c.Position.X - hx, c.Position.X + hx
end
-- zones
local G = {}
for k = 1, 6 do
	local z = corr:FindFirstChild("Zone_" .. k)
	local g = z and z:FindFirstChild("ZoneGate_" .. k)
	if not g then bang(("ZoneGate_%d absent"):format(k)); return fin() end
	G[k] = g:GetPivot().Position.X
end
local z6 = mapF:FindFirstChild("Zone_6")
local fc = z6 and (z6:FindFirstChild("Collision_Fin", true) or z6:FindFirstChild("NextZoneWall", true))
if not fc then bang("fin de la zone 6 introuvable"); return fin() end
G[7] = select(2, bxx(fc))
local total = G[7] - G[1]
local long = {}
for k = 1, 6 do
	long[k] = G[k + 1] - G[k]
	local ecart = long[k] - CIBLES[k]
	note(("zone %d : x %s a %s, longueur %s (cible %d, ecart %s)"):format(k, f1(G[k]), f1(G[k + 1]), f1(long[k]), CIBLES[k], f1(ecart)))
	if math.abs(ecart) > 1 then bang(("zone %d : longueur a %s de la cible"):format(k, f1(ecart))) end
	if k > 1 and long[k] < long[k - 1] - 0.6 then bang(("ordre : zone %d plus courte que la zone %d"):format(k, k - 1)) end
end
note(("total %s studs ; marche a 44,8 studs/s : %d s ; porte 1 a x %s"):format(f1(total), math.floor(total / 44.8 + 0.5), f1(G[1])))

local function tire(from, to, rp) -- rayon qui ignore ce qui est invisible (Transparency >= 0,9) : Bounds, calques, plaques
	local ex = rp.FilterDescendantsInstances
	for _ = 1, 8 do
		local r = workspace:Raycast(from, to - from, rp)
		if r and r.Instance.Transparency >= 0.9 then ex[#ex + 1] = r.Instance; rp.FilterDescendantsInstances = ex else return r end
	end
	return nil
end
-- magasins
local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Exclude
rp.RespectCanCollide = false
local nStores, tousArretes, tousRayons = 0, 0, 0
local premiere
for _, t in Tags:GetTagged("NPCStore") do
	if t:IsDescendantOf(mapF) and t:IsA("Model") then
		nStores += 1
		local k = t:GetAttribute("Zone")
		local win = t:FindFirstChild("Window")
		local manque = {}
		for _, n in OBLIGATOIRES do if not t:FindFirstChild(n) then manque[#manque + 1] = n end end
		local nSlots, nGS = 0, 0
		for _, d in t:GetDescendants() do
			if d.Name:match("^ShelfSlot_%d%d$") then nSlots += 1 elseif d.Name == "GuardSpawn" then nGS += 1 end
		end
		local wf = t:FindFirstChild("WindowFractured")
		local nShard = 0
		if wf then for _, d in wf:GetChildren() do if d.Name:match("^Shard_%d%d$") then nShard += 1 end end end
		if #manque > 0 then bang(("%s : enfants manquants %s"):format(t.Name, table.concat(manque, ","))) end
		if nSlots ~= 10 then bang(("%s : %d ShelfSlot (10 attendus)"):format(t.Name, nSlots)) end
		if nGS < 1 then bang(t.Name .. " : GuardSpawn absent") end
		if nShard ~= 40 then bang(("%s : %d Shard (40 attendus)"):format(t.Name, nShard)) end
		if not k then bang(t.Name .. " : attribut Zone absent") end
		if win and win:IsA("BasePart") and k and G[k] then
			local milieu = (G[k] + G[k + 1]) / 2
			local ecart = win.Position.X - milieu
			note(("%s (zone %s) : vitre x %s, %s du milieu, taille %s, contrat %s, ShelfSlot %d, Shard %d"):format(t.Name, tostring(k), f1(win.Position.X), f1(ecart), tostring(win.Size), #manque == 0 and "ok" or "INCOMPLET", nSlots, nShard))
			if math.abs(ecart) > 0.5 then bang(("%s : vitre a %s du milieu de la zone (seuil 0,5)"):format(t.Name, f1(ecart))) end
			do -- plan v2 : la face de la vitre est au bord de la chaussee (|z| = 64, a 0,5 pres)
				local fr = math.abs(win.Position.Z) - win.Size.Z / 2
				if math.abs(fr - 64) > 0.5 then bang(("%s : face de la vitre a |z| = %s au lieu de 64"):format(t.Name, f1(fr))) end
			end
			if k == 1 and (not premiere or win.Position.X - win.Size.X / 2 < premiere) then premiere = win.Position.X - win.Size.X / 2 end
			-- rayons rue -> vitre
			local ex = { win }
			for _, n in { "WindowFractured", "Shutter", "Bounds" } do local o = t:FindFirstChild(n); if o then ex[#ex + 1] = o end end
			for _, c in t:GetChildren() do if c:IsA("MeshPart") then ex[#ex + 1] = c end end -- collision Box des coques de navire : pas un obstacle
			rp.FilterDescendantsInstances = ex
			local s = win.Position.Z > 0 and 1 or -1
			local ar, tot = 0, 0
			for i = 0, 20 do
				for j = 0, 14 do
					local px = win.Position.X + (i / 20 - 0.5) * (win.Size.X - 1)
					local py = win.Position.Y + (j / 14 - 0.5) * (win.Size.Y - 1)
					local from = Vector3.new(px, py, s * 20)
					local to = Vector3.new(px, py, win.Position.Z - s * 0.5)
					local r = tire(from, to, rp)
					tot += 1
					if r and (r.Position - to).Magnitude > 1.2 then ar += 1 end
				end
			end
			tousArretes += ar; tousRayons += tot
			if ar > 0 then bang(("%s : %d / %d rayons rue -> vitre arretes"):format(t.Name, ar, tot)) end
		else bang(t.Name .. " : vitre ou zone illisible") end
	end
end
-- plan v2 : plus rien entre la chaussee et les facades (bande |z| de 64,5 a 118), hors magasins et hors pieces invisibles
do
	local inStore, nStrip, ex = {}, 0, nil
	for _, t in Tags:GetTagged("NPCStore") do if t:IsDescendantOf(mapF) then for _, d in t:GetDescendants() do inStore[d] = true end end end
	for k = 1, 6 do
		local zf = mapF:FindFirstChild("Zone_" .. k)
		if zf then for _, d in zf:GetDescendants() do
			if d:IsA("BasePart") and not inStore[d] and d.Transparency < 0.9 and d.Name ~= "Bounds" and not d:FindFirstAncestorWhichIsA("Humanoid") then
				local c, s = d.Position, d.Size
				local r = (math.abs(d.CFrame.RightVector.Z) * s.X + math.abs(d.CFrame.UpVector.Z) * s.Y + math.abs(d.CFrame.LookVector.Z) * s.Z) / 2
				local a0, a1 = math.abs(c.Z) - r, math.abs(c.Z) + r
				if a0 >= 64.5 and a1 <= 118 then nStrip += 1; ex = ex or d:GetFullName():gsub("^Workspace%.Map%.", "") end
			end
		end end
	end
	note(("bande entre la chaussee et les facades : %d pieces visibles%s"):format(nStrip, ex and (" ex. " .. ex) or ""))
	if nStrip > 0 then bang(("%d pieces restent dans la bande entre la chaussee et les facades (plan v2 : rien au-dela de la route)"):format(nStrip)) end
end
note(("%d magasins PNJ lus (12 attendus) ; rayons rue -> vitre : %d arretes sur %d"):format(nStores, tousArretes, tousRayons))
if nStores ~= 12 then bang(nStores .. " magasins NPCStore au lieu de 12") end
local sp = workspace:FindFirstChild("Spawn", true) or workspace:FindFirstChild("SpawnLocation", true)
local spx = sp and sp:IsA("BasePart") and sp.Position.X or -7
if premiere then note(("apparition (x %s) -> premiere vitre de la zone 1 (bord a x %s) : %s studs, %d s a 44,8 studs/s ; apparition -> fin : %s studs"):format(f1(spx), f1(premiere), f1(premiere - spx), math.floor((premiere - spx) / 44.8 + 0.5), f1(G[7] - spx))) end

-- hub -> vitres de la zone 1
local z1 = mapF:FindFirstChild("Zone_1")
if z1 then
	local ex, fen = {}, {}
	for _, n in { "STORE_Z1_Superette", "STORE_Z1_Kiosque" } do
		local s = z1:FindFirstChild(n)
		local w = s and s:FindFirstChild("Window")
		if w then fen[#fen + 1] = w; for _, c in { "Window", "WindowFractured", "Shutter", "Bounds" } do local o = s:FindFirstChild(c); if o then ex[#ex + 1] = o end end end
	end
	rp.FilterDescendantsInstances = ex
	local pts = { Vector3.new(-7, 5, 0), Vector3.new(15, 5, -100), Vector3.new(15, 5, -60), Vector3.new(15, 5, 0), Vector3.new(15, 5, 60), Vector3.new(15, 5, 100) }
	local lignes, vus, tot = {}, 0, 0
	for _, from in pts do
		local v = 0
		for _, w in fen do for _, dx in { -0.3, 0, 0.3 } do
			local to = w.Position + w.CFrame.RightVector * (dx * w.Size.X)
			tot += 1
			local r = tire(from, to, rp)
			if r == nil or (r.Position - to).Magnitude < 2 then vus += 1; v += 1 end
		end end
		lignes[#lignes + 1] = ("(%s ; %s) %d"):format(f1(from.X), f1(from.Z), v)
	end
	note(("rayons hub -> vitres de la zone 1 : %d / %d libres ; par point : %s"):format(vus, tot, table.concat(lignes, " ")))
	if vus < tot / 2 then bang("moins de la moitie des vitres de la zone 1 visibles depuis le hub (porte et mur du hub : etape hub a faire ?)") end
end

-- murs, portes, fin
local lim = mapF:FindFirstChild("LimitesInvisibles")
local bi = mapF:FindFirstChild("Bounds_Invisible")
note(("LimitesInvisibles : %s ; Bounds_Invisible : %s"):format(lim and (#lim:GetChildren() .. " murs") or "ABSENT", bi and (#bi:GetDescendants() .. " pieces") or "ABSENT"))
if not lim then bang("Map/LimitesInvisibles absent") end
if not bi then bang("Map/Bounds_Invisible absent : lancer tools/clement/map/bounds_invisible.luau") end
local nw = mapF:FindFirstChild("Entry") and mapF.Entry:FindFirstChild("NightWall")
note(("NightWall : %s ; ZoneGate : %s ; fin de map : x %s"):format(nw and ("pivot x " .. f1(nw:GetPivot().Position.X)) or "ABSENT", Tags:GetTagged("ZoneGate")[1] and (#Tags:GetTagged("ZoneGate") .. " pieces taguees") or "AUCUNE", f1(G[7])))
return fin()
