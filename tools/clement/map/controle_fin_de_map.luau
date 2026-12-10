--!nocheck
-- Passe finale (lot DEV 5, 10/12) : CONTROLE EN LECTURE SEULE de la fin de map et des reperes de gameplay des 6 zones. Rien n'est modifie.
--   1. NightWall : UN seul mur (Contract/Tags : Count = 1), a l'entree du couloir (x ~30) : la nuit il monte et ferme tout le couloir (NightCycleService).
--   0. (v2) Tags du contrat hors de Workspace (ServerStorage/MapBackups...) : CollectionService les voit aussi ; tous les comptes ci-dessous ne prennent que Workspace.
--   2. ZoneGate : 6 reperes, attribut Zone 1 a 6, chacun une seule fois, x croissant avec la zone.
--   3. NightPatrol : pieces ou modeles tagues NightPatrol, comptes par zone (attribut Zone, sinon zone de leur x) ; au moins 1 par magasin attendu (2 par zone).
--   4. Magasins : 12 NPCStore, 2 par zone, avec Bounds, Window, Door, SignPart, GuardSpawn, ShelfSlot_01 a 10 (la mesure fine des salles est faite par
--      zones/mesure_salles_toutes.luau, a lancer dans le meme lot).
--   5. Mur de fin : Map/Zone_6/.../NextZoneWall present, Transparency 0,7 (gris a 30 %), CanCollide, SurfaceGui SG_NextZone avec Title et Countdown ;
--      Collision_Fin present.
-- Sortie : une ligne par point, « ! » = a corriger. Edit seulement, place DEV.

local DEV_PLACE_ID = 131580149465482
local GATES_X = { 30.4, 210, 592, 998, 1448, 1938 } -- debut de chaque zone (repere)
local FIN_X = 2468

local out, nBad = {}, 0
local function note(s) out[#out + 1] = s end
local function bad(s) nBad += 1; note("! " .. s) end
local function fin() note(("FIN : %d probleme(s)."):format(nBad)); local r = table.concat(out, "\n"); print(r); return r end
if game.PlaceId ~= DEV_PLACE_ID then note("! place " .. game.PlaceId .. " : DEV seulement"); return fin() end
local CS = game:GetService("CollectionService")
local function zoneOfX(x)
	local z = 0
	for i, gx in GATES_X do if x >= gx - 1 then z = i end end
	return z
end
local function bbox(inst)
	if inst:IsA("BasePart") then return inst.CFrame, inst.Size end
	if inst:IsA("Model") then return inst:GetBoundingBox() end
	local mn, mx
	for _, d in inst:GetDescendants() do
		if d:IsA("BasePart") then
			local a, b = d.Position - d.Size / 2, d.Position + d.Size / 2
			mn = mn and mn:Min(a) or a; mx = mx and mx:Max(b) or b
		end
	end
	if not mn then return nil end
	return CFrame.new((mn + mx) / 2), mx - mn
end

-- 0. tags hors de Workspace
local function inWs(i) return i:IsDescendantOf(workspace) end
-- modele que le code clone (boutique du joueur) : ses tags sont voulus, ignores ici (note pour Ironix par le Chef)
local PLOT_SHOP = game:GetService("ReplicatedStorage"):FindFirstChild("Assets") and game.ReplicatedStorage.Assets:FindFirstChild("Plots") and game.ReplicatedStorage.Assets.Plots:FindFirstChild("PLOT_Shop")
local function ignore(i) return PLOT_SHOP ~= nil and (i == PLOT_SHOP or i:IsDescendantOf(PLOT_SHOP)) end
do
	local hors = {}
	for _, tg in { "NPCStore", "ZoneGate", "NightWall", "NightPatrol", "SafeZone", "PlayerPlot", "Treadmill", "TruckSpawn" } do
		local n = 0
		for _, i in CS:GetTagged(tg) do if not inWs(i) and not ignore(i) then n += 1 end end
		if n > 0 then hors[#hors + 1] = ("%s %d"):format(tg, n) end
	end
	if #hors > 0 then bad("tags du contrat hors de Workspace (sauvegardes) : " .. table.concat(hors, ", ") .. " -> lancer map/retirer_tags_sauvegardes.luau")
	else note("0. aucun tag du contrat hors de Workspace.") end
end

-- 1. NightWall
do
	local x0, x1, n = math.huge, -math.huge, 0
	for _, w in CS:GetTagged("NightWall") do
		if not inWs(w) then continue end
		local cf, s = bbox(w)
		if cf then
			n += 1
			local h = (cf:VectorToWorldSpace(s / 2)):Abs()
			x0 = math.min(x0, cf.Position.X - math.abs(h.X)); x1 = math.max(x1, cf.Position.X + math.abs(h.X))
		end
	end
	note(("1. NightWall : %d objet(s), de x %.1f a %.1f."):format(n, x0, x1))
	if n ~= 1 then bad(("%d NightWall dans Workspace, 1 attendu (Contract/Tags)"):format(n))
	elseif x0 > GATES_X[1] + 20 or x1 < GATES_X[1] - 20 then bad(("NightWall de x %.1f a %.1f : attendu a l'entree du couloir (x ~%.1f)"):format(x0, x1, GATES_X[1])) end
end

-- 2. ZoneGate
do
	local vus, lst = {}, {}
	for _, g in CS:GetTagged("ZoneGate") do
		if not inWs(g) then continue end
		local cf = bbox(g)
		local z = g:GetAttribute("Zone")
		lst[#lst + 1] = ("Z%s x %.1f"):format(tostring(z), cf and cf.Position.X or -1)
		if type(z) ~= "number" then bad(g:GetFullName() .. " : attribut Zone absent")
		else
			if vus[z] then bad(("ZoneGate Zone %d en double"):format(z)) end
			vus[z] = cf and cf.Position.X or 0
		end
	end
	table.sort(lst)
	note(("2. ZoneGate : %d (%s)."):format(#lst, table.concat(lst, ", ")))
	for z = 1, 6 do
		if not vus[z] then bad(("ZoneGate de la zone %d absent"):format(z))
		elseif math.abs(vus[z] - GATES_X[z]) > 40 then note(("   info : ZoneGate %d a x %.1f (repere %.1f)"):format(z, vus[z], GATES_X[z])) end
	end
end

-- 3. NightPatrol
do
	local par = {}
	for z = 1, 6 do par[z] = 0 end
	local n = 0
	for _, p in CS:GetTagged("NightPatrol") do
		if not inWs(p) then continue end
		n += 1
		local cf = bbox(p)
		local z = p:GetAttribute("Zone") or (cf and zoneOfX(cf.Position.X)) or 0
		if par[z] then par[z] += 1 end
	end
	local t = {}
	for z = 1, 6 do t[#t + 1] = ("Z%d %d"):format(z, par[z]) end
	note(("3. NightPatrol : %d en tout (%s)."):format(n, table.concat(t, ", ")))
	for z = 1, 6 do if par[z] < 2 then bad(("zone %d : %d NightPatrol (2 attendus, 1 par magasin)"):format(z, par[z])) end end
end

-- 4. Magasins
do
	local par = {}
	local REQ = { "Bounds", "Window", "WindowFractured", "Shutter", "Door", "SignPart", "GuardSpawn" }
	local n = 0
	for _, st in CS:GetTagged("NPCStore") do
		if st:IsDescendantOf(workspace) then
			n += 1
			local z = st:GetAttribute("Zone")
			par[z or 0] = (par[z or 0] or 0) + 1
			local manque = {}
			for _, nm in REQ do if not st:FindFirstChild(nm, true) then manque[#manque + 1] = nm end end
			local ns = 0
			for i = 1, 10 do if st:FindFirstChild(("ShelfSlot_%02d"):format(i), true) then ns += 1 end end
			if ns < 10 then manque[#manque + 1] = ("ShelfSlot %d/10"):format(ns) end
			if #manque > 0 then bad(("%s : manque %s"):format(st.Name, table.concat(manque, ", "))) end
		end
	end
	local t = {}
	for z = 1, 6 do t[#t + 1] = ("Z%d %d"):format(z, par[z] or 0) end
	note(("4. NPCStore : %d (%s)."):format(n, table.concat(t, ", ")))
	for z = 1, 6 do if (par[z] or 0) ~= 2 then bad(("zone %d : %d magasin(s), 2 attendus"):format(z, par[z] or 0)) end end
end

-- 5. Mur de fin
do
	local z6 = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Zone_6")
	local w = z6 and z6:FindFirstChild("NextZoneWall", true)
	local cfin = z6 and z6:FindFirstChild("Collision_Fin", true)
	if not w then bad("NextZoneWall absent")
	else
		note(("5. NextZoneWall : x %.2f, Transparency %.2f, CanCollide %s, couleur #%s."):format(w.Position.X, w.Transparency, tostring(w.CanCollide), w.Color:ToHex()))
		if math.abs(w.Transparency - 0.7) > 0.01 then bad("NextZoneWall : Transparency attendue 0,7 (gris a 30 %)") end
		if not w.CanCollide then bad("NextZoneWall : CanCollide attendu") end
		local sg = w:FindFirstChild("SG_NextZone")
		if not sg then bad("SurfaceGui SG_NextZone absent")
		else
			for _, nm in { "Title", "Countdown" } do
				local l = sg:FindFirstChild(nm, true)
				if not l then bad("SG_NextZone : " .. nm .. " absent") else note(("   %s : « %s »"):format(nm, l.Text)) end
			end
		end
	end
	if not cfin then bad("Collision_Fin absent") else note(("   Collision_Fin : face ouest a x %.2f."):format(cfin.Position.X - cfin.Size.X / 2)) end
end
return fin()
