--!nocheck
-- MAP-009, script 00 : controles de la retouche du 08/12 (map-zones). A lancer en Edit dans le DEV, SANS Play, par l'executant Studio,
-- AVANT le script 01 (etat de depart) puis APRES le script 07 (verdict). Lecture seule : aucun objet n'est cree, modifie ni detruit.
-- Controles :
--   1. coupures droites : marche de hauteur du sol (rayons verticaux) de chaque cote de x 2610 (zones 1/2) et x 3010 (zones 2/3), pieces de sable de la zone 2 hors de son emprise,
--      pieces plates de la zone 3 avant x 3010, paires de dessus plats qui se recouvrent aux jonctions ;
--   2. textes : TextLabel restants (zone 3 : doit etre 0 hors interieurs ; KIOSK et MINI MART de la zone 1 : doivent rester) ; arche de la zone 3 ;
--   3. figurants : nombre, ancres, scripts, distance aux vitres (jamais dans les 53,5 studs de chaque cote du centre d'une vitre) ;
--   4. rien devant les vitres : 12 studs libres et au moins 300 rayons de la rue vers chaque vitre, 0 arrete (zone 1 : Superette, Kiosque ; zone 2 : navires ; zone 3 : Atelier, Poste) ;
--   5. z-fighting des dessus plats (zones 1, 2, 3) ;
--   6. budget de pieces par pilote, dont Decor_Plage ; scripts et Highlight (doivent etre 0).
local DEV_PLACE_ID = 131580149465482
local Z1, Z2, Z3 = "_PROTO_ZONE1_LONG", "_PROTO_ZONE2_PIRATE_V6", "_PROTO_ZONE3_NOEL"
local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
if game.PlaceId ~= DEV_PLACE_ID then
	note(("[MAP009 00] ARRET : ce n'est pas le DEV (PlaceId %d au lieu de %d)."):format(game.PlaceId, DEV_PLACE_ID))
	return fin()
end
local p1, p2, p3 = workspace:FindFirstChild(Z1), workspace:FindFirstChild(Z2), workspace:FindFirstChild(Z3)
if not (p1 and p2 and p3) then
	note("[MAP009 00] ARRET : un des trois pilotes manque (" .. tostring(p1 ~= nil) .. ", " .. tostring(p2 ~= nil) .. ", " .. tostring(p3 ~= nil) .. ").")
	return fin()
end
local function aabb(p)
	local x, y, z, r00, r01, r02, r10, r11, r12, r20, r21, r22 = p.CFrame:GetComponents()
	local s = p.Size
	local hx = (math.abs(r00) * s.X + math.abs(r01) * s.Y + math.abs(r02) * s.Z) / 2
	local hy = (math.abs(r10) * s.X + math.abs(r11) * s.Y + math.abs(r12) * s.Z) / 2
	local hz = (math.abs(r20) * s.X + math.abs(r21) * s.Y + math.abs(r22) * s.Z) / 2
	return x - hx, x + hx, y - hy, y + hy, z - hz, z + hz
end
local function partsOf(inst)
	local t = {}
	if inst:IsA("BasePart") then t[1] = inst end
	for _, d in inst:GetDescendants() do if d:IsA("BasePart") then t[#t + 1] = d end end
	return t
end
local function extent(inst)
	local xa, xb, ya, yb, za, zb = math.huge, -math.huge, math.huge, -math.huge, math.huge, -math.huge
	local n = 0
	for _, p in partsOf(inst) do
		local a, b, c, d, e, f = aabb(p)
		if a < xa then xa = a end
		if b > xb then xb = b end
		if c < ya then ya = c end
		if d > yb then yb = d end
		if e < za then za = e end
		if f > zb then zb = f end
		n += 1
	end
	if n == 0 then return nil end
	return { xa = xa, xb = xb, ya = ya, yb = yb, za = za, zb = zb, n = n }
end
local function boxFree(pilote, st, win)
	local sgn = win.Position.Z >= 0 and 1 or -1
	local we = extent(win)
	local front = sgn > 0 and we.za or we.zb          -- face cote rue
	local zlo, zhi
	if sgn > 0 then zlo, zhi = front - 12, front else zlo, zhi = front, front + 12 end
	local bad = {}
	for _, p in partsOf(pilote) do
		if not p:IsDescendantOf(st) and p.Transparency < 0.95 then
			local xa, xb, ya, yb, za, zb = aabb(p)
			if xb > we.xa and xa < we.xb and zb > zlo + 0.05 and za < zhi - 0.05 and yb > 0.6 and ya < we.yb then bad[#bad + 1] = p:GetFullName() end
		end
	end
	return bad
end
local function rays(win)
	local sgn = win.Position.Z >= 0 and 1 or -1
	local we = extent(win)
	local wx, wy = (we.xa + we.xb) / 2, (we.ya + we.yb) / 2
	local front = sgn > 0 and we.za or we.zb
	local tz = front - sgn * 0.3
	local total, blocked, firstHits = 0, 0, {}
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	for ox = -60, 60, 10 do
		for _, oz in { -60, -20, 20, 60 } do
			for _, du in { -30, 0, 30 } do
				for _, dv in { -10, 0, 10 } do
					local origin = Vector3.new(wx + ox, 5.4, sgn * (-oz))
					local target = Vector3.new(wx + du, wy + dv, tz)
					local dir = target - origin
					local ign = {}
					local res
					for _ = 1, 6 do
						params.FilterDescendantsInstances = ign
						res = workspace:Raycast(origin, dir, params)
						if res and res.Instance.Transparency >= 0.95 then ign[#ign + 1] = res.Instance else break end
					end
					total += 1
					if res then
						blocked += 1
						if #firstHits < 3 then firstHits[#firstHits + 1] = res.Instance:GetFullName() end
					end
				end
			end
		end
	end
	return total, blocked, firstHits
end
local function verdict(ok) return ok and "OK" or "A REVOIR" end
local function zfight(pilote, label)
	local buckets = {}
	for _, p in partsOf(pilote) do
		if p:IsA("Part") and p.Shape == Enum.PartType.Block and p.Size.Y <= 2.5 and p.Transparency < 0.95 then
			local cf = p.CFrame
			if math.abs(cf.UpVector.Y) > 0.999 and (math.abs(cf.RightVector.X) > 0.999 or math.abs(cf.RightVector.Z) > 0.999) then
				local xa, xb, ya, yb, za, zb = aabb(p)
				if yb <= 4 then
					local k = math.floor(yb * 1000 + 0.5)
					buckets[k] = buckets[k] or {}
					table.insert(buckets[k], { p = p, xa = xa, xb = xb, za = za, zb = zb, hex = p.Color:ToHex() })
				end
			end
		end
	end
	local pairsN, ex = 0, {}
	for _, list in buckets do
		for i = 1, #list do
			for j = i + 1, #list do
				local a, b = list[i], list[j]
				if a.hex ~= b.hex and math.min(a.xb, b.xb) - math.max(a.xa, b.xa) > 0.05 and math.min(a.zb, b.zb) - math.max(a.za, b.za) > 0.05 then
					pairsN += 1
					if #ex < 3 then ex[#ex + 1] = a.p.Name .. " / " .. b.p.Name end
				end
			end
		end
	end
	note(("   %s : %d paires de dessus plats a la meme hauteur qui se recouvrent %s %s"):format(label, pairsN, #ex > 0 and ("(" .. table.concat(ex, " ; ") .. ")") or "", verdict(pairsN == 0)))
end

local function groundY(x, z)
	local r = workspace:Raycast(Vector3.new(x, 12, z), Vector3.new(0, -24, 0))
	return r and r.Position.Y or nil, r and r.Instance:GetFullName() or nil
end
local function state()
	local s = {}
	for _, k in { "MAP009_Z2_COUPURE", "MAP009_Z3_RETRAITS", "MAP009_Z2_DECOR", "MAP009_Z3_SYMBOLES", "MAP009_Z2_PNJ", "MAP009_Z3_LUTINS", "MAP009_Z3_PINGOUIN" } do
		local host = (k:sub(1, 10) == "MAP009_Z2_") and p2 or p3
		s[#s + 1] = k .. "=" .. tostring(host:GetAttribute(k) == true)
	end
	return table.concat(s, " ")
end
note("[MAP009 00] scripts deja passes : " .. state())

-- ---------------------------------------------------------------- 1. coupures droites
note("[MAP009 00] COUPURES (marche de hauteur du sol, rayons verticaux a z = -60, -40, -20, 0, 20, 40, 60)")
local function step(label, xa, xb)
	local worst, desc = 0, ""
	local holes = 0
	for z = -60, 60, 20 do
		local ya, na = groundY(xa, z)
		local yb, nb = groundY(xb, z)
		if not ya or not yb then
			holes += 1
			desc = desc .. ("(z %d : pas de sol cote %s) "):format(z, not ya and "gauche" or "droit")
		else
			local d = math.abs(ya - yb)
			if d > worst then worst = d; desc = ("marche max %.2f a z %d : %s -> %s"):format(d, z, na, nb) end
		end
	end
	note(("   %s : %s%s, trous %d %s"):format(label, desc, "", holes, verdict(worst <= 0.1 and holes == 0)))
end
step("jonction zone 1 / zone 2 (x 2609,5 contre 2610,5)", 2609.5, 2610.5)
step("jonction zone 2 / zone 3 (x 3009,5 contre 3010,5)", 3009.5, 3010.5)
local sand, strayZ2, tongues = 0, 0, 0
for _, p in partsOf(p2) do
	local xa, xb, ya, yb, za, zb = aabb(p)
	local lname = (p.Name .. (p.Parent and p.Parent.Name or "")):lower()
	if lname:find("sable") or lname:find("transition") or lname:find("tache") then
		sand += 1
		if xa < 2609.9 then strayZ2 += 1 end
		if lname:find("tache") then tongues += 1 end
	end
end
note(("   zone 2 : %d pieces de sable ou de transition, %d depassent a gauche de x 2610, %d « Tache » restantes %s"):format(sand, strayZ2, tongues, verdict(strayZ2 == 0 and tongues == 0)))
local z1low, z1past = 0, 0
for _, p in partsOf(p1) do
	local xa, xb, ya, yb = aabb(p)
	if xb > 2610.5 and yb <= 1 then z1past += 1 end
end
note(("   zone 1 : %d pieces basses (sol) au-dela de x 2610,5 %s"):format(z1past, verdict(z1past == 0)))
local z3early = 0
for _, p in partsOf(p3) do
	if p:IsA("Part") and p.Size.Y <= 2.5 and p.Transparency < 0.95 then
		local xa, xb, ya, yb = aabb(p)
		if xa < 3009.9 and yb <= 2 and not p:IsDescendantOf(p3:FindFirstChild("Z3_Decor") or p3) then z3early += 1 end
	end
end
note(("   zone 3 : %d pieces plates basses commencant avant x 3010 (a lire : ce sont les sols a couper ; 0 apres le script 02) %s"):format(z3early, verdict(z3early == 0)))

-- ---------------------------------------------------------------- 2. textes
note("[MAP009 00] TEXTES")
local function texts(root)
	local list = {}
	for _, d in root:GetDescendants() do
		if d:IsA("TextLabel") or d:IsA("TextButton") then
			local sg = d:FindFirstAncestorWhichIsA("SurfaceGui")
			if sg then list[#list + 1] = ("%s = %q"):format(sg.Parent and sg.Parent:GetFullName() or "?", d.Text) end
		end
	end
	return list
end
local t3 = texts(p3)
note(("   zone 3 : %d texte(s) sur des faces %s"):format(#t3, #t3 == 0 and "OK" or ("(a lire : interieurs admis) " .. table.concat(t3, " ; ", 1, math.min(8, #t3)))))
local t1 = texts(p1)
local hasKiosk, hasMini = false, false
for _, s in t1 do
	if s:upper():find("KIOSK") then hasKiosk = true end
	if s:upper():find("MINI MART") then hasMini = true end
end
note(("   zone 1 : %d texte(s), KIOSK present %s, MINI MART present %s %s"):format(#t1, tostring(hasKiosk), tostring(hasMini), verdict(hasKiosk and hasMini)))
local arche = 0
for _, d in p3:GetDescendants() do if d.Name:lower():find("arche") or d.Name:find("^Marque_Damier") then arche += 1 end end
note(("   zone 3 : %d objet(s) nomme(s) Arche ou Marque_Damier %s"):format(arche, verdict(arche == 0)))
local zg = 0
for _, d in p3:GetDescendants() do if d:IsA("BasePart") and d:HasTag("ZoneGate") then zg += 1 end end
note(("   zone 3 : %d piece(s) taguee(s) ZoneGate dans le pilote (information pour Ironix)"):format(zg))

-- ---------------------------------------------------------------- 3. figurants
note("[MAP009 00] FIGURANTS")
local WIN_X = { [Z2] = { 2805 }, [Z3] = { 3195 } }
for _, pr in { { Z2, p2 }, { Z3, p3 } } do
	local f = pr[2]:FindFirstChild("Figurants")
	if not f then
		note(("   %s : pas de dossier Figurants"):format(pr[1]))
	else
		local n, scripts, unanch, bad = 0, 0, 0, 0
		local names = {}
		for _, m in f:GetChildren() do
			n += 1
			names[#names + 1] = m.Name
			local e = extent(m)
			for _, d in m:GetDescendants() do
				if d:IsA("LuaSourceContainer") then scripts += 1 end
				if d:IsA("BasePart") and not d.Anchored then unanch += 1 end
			end
			if e then
				local cx, cz = (e.xa + e.xb) / 2, (e.za + e.zb) / 2
				for _, wx in WIN_X[pr[1]] do
					if math.abs(cx - wx) <= 53.5 and math.abs(cz) > 20 then bad += 1 end
				end
				if math.abs(cz) < 12 then bad += 1 end
			end
		end
		note(("   %s : %d figurant(s) [%s], scripts %d, pieces non ancrees %d, dans un couloir de vitre ou sur l'axe %d %s"):format(pr[1], n, table.concat(names, ", "), scripts, unanch, bad, verdict(scripts == 0 and unanch == 0 and bad == 0)))
	end
end

-- ---------------------------------------------------------------- 4. rien devant les vitres
local STORES = {
	{ label = "Z1 Superette", m = p1:FindFirstChild("PROTO_Z1_Superette"), pil = p1 },
	{ label = "Z1 Kiosque", m = p1:FindFirstChild("PROTO_Z1_Kiosque"), pil = p1 },
	{ label = "Z3 Atelier", m = p3:FindFirstChild("GAB_Magasin_Nord"), pil = p3 },
	{ label = "Z3 Poste", m = p3:FindFirstChild("GAB_Magasin_Sud"), pil = p3 },
}
if p2:FindFirstChild("Navires") then
	for _, d in p2.Navires:GetDescendants() do
		if d:IsA("Model") and (d.Name == "Navire1" or d.Name == "Navire2") then STORES[#STORES + 1] = { label = "Z2 " .. d.Name, m = d, pil = p2 } end
	end
end
note("[MAP009 00] RIEN DEVANT LES VITRES (12 studs libres, rayons de la rue, decor et figurants compris)")
for _, s in STORES do
	if s.m then
		local win = s.m:FindFirstChild("Window", true)
		if win and win:IsA("BasePart") then
			local bad = boxFree(s.pil, s.m, win)
			local total, blocked, hits = rays(win)
			note(("   %s : %d pieces dans les 12 studs %s ; rayons %d, arretes %d %s %s"):format(s.label, #bad, #bad > 0 and ("(" .. table.concat(bad, ", ", 1, math.min(3, #bad)) .. ")") or "", total, blocked,
				blocked > 0 and ("(" .. table.concat(hits, ", ") .. ")") or "", verdict(#bad == 0 and blocked == 0 and total >= 300)))
		else
			note("   " .. s.label .. " : pas de Window.")
		end
	else
		note("   " .. s.label .. " : modele introuvable.")
	end
end

-- ---------------------------------------------------------------- 5. z-fighting
note("[MAP009 00] Z-FIGHTING (dessus plats)")
zfight(p1, "zone 1")
zfight(p2, "zone 2")
zfight(p3, "zone 3")

-- ---------------------------------------------------------------- 6. budget
note("[MAP009 00] BUDGET ET INTERDITS")
for _, pr in { { Z1, p1 }, { Z2, p2 }, { Z3, p3 } } do
	local nParts, nScript, nHl = 0, 0, 0
	for _, d in pr[2]:GetDescendants() do
		if d:IsA("BasePart") then nParts += 1 end
		if d:IsA("LuaSourceContainer") then nScript += 1 end
		if d:IsA("Highlight") then nHl += 1 end
	end
	note(("   %s : %d pieces, %d scripts, %d Highlight %s"):format(pr[1], nParts, nScript, nHl, verdict(nScript == 0 and nHl == 0)))
end
local dp = p2:FindFirstChild("Decor_Plage")
if dp then
	local n, cc, cs = 0, 0, 0
	for _, d in dp:GetDescendants() do
		if d:IsA("BasePart") then
			n += 1
			if d.CanCollide then cc += 1 end
			if d.CastShadow then cs += 1 end
		end
	end
	note(("   Decor_Plage : %d pieces (budget 600), CanCollide actifs %d, CastShadow actifs %d %s"):format(n, cc, cs, verdict(n <= 600)))
else
	note("   Decor_Plage : absent (script 03 pas encore lance)")
end
return fin()
