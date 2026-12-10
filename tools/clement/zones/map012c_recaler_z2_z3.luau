--!nocheck
-- MAP-012, option A (decision du Chef de projet, 10/12) : la jonction sable / neige passe du debut de la neige (~610) a x 592,
-- juste apres la proue des navires. Zone 2 = 382, zone 3 = 406 ; la suite reste croissante (160 < 382 < 406 < 450 < 490 < 530).
-- Ne touche NI aux navires (STORE_Z2_*), NI aux magasins, NI a la zone 4, NI au Lighting, NI aux 4 dossiers d'Ironix.
-- Ce que fait le script (tout est MESURE au lancement, rien n'est suppose) :
--   1. mesure J_OLD = debut reel de la neige (dalles plates de Zone_3 qui commencent le plus a l'ouest) et la proue des navires ;
--      ARRET si la proue depasse J_NEW - 0,3, si la neige ne commence pas entre 596 et 625, ou si deja fait (attribut Jonction23 sur Map/Zone_2) ;
--   2. Zone_2, entre J_NEW et J_OLD + 2 :
--      - piece ou modele entierement apres J_NEW : range dans ServerStorage/_ANCIENNES_ZONES/MAP012c_zone2_fin (attribut OrigParent) ;
--      - Part droite (axe aligne sur x) qui chevauche J_NEW et finit avant J_OLD + 2 : rognee pour finir a J_NEW ;
--      - tout autre chevauchement (maillage, piece tournee, modele) : liste « A LA MAIN » -> ecriture refusee ;
--      - les pieces qui traversent toute la jonction (finissent apres J_OLD + 2, ex. mer d'un seul tenant) : laissees, listees ;
--   3. Zone_3 : chaque Part droite qui commence a J_OLD (+-0,5) et fait au moins 20 de long en x (sol de neige, trottoirs, flancs, fond)
--      est etiree vers l'ouest jusqu'a J_NEW ; les autres ne bougent pas (le decor d'entree reste a sa place) ;
--   4. ZoneGate_3 : centre mis a J_NEW (attribut OrigX) ; NightPatrol des zones 2 et 3 : au quart (A) et aux trois quarts (B) de leur zone
--      (limites lues sur ZoneGate_2, J_NEW et ZoneGate_4), z et y gardes (attribut OrigX).
-- DRY_RUN = true par defaut. Garde DEV. Sauvegarde : clone de Map/Zone_2 et Map/Zone_3 dans ServerStorage/MapBackups/<DATE>_map012c_Zone_N.
-- Pieces protegees (jamais rangees, rognees ni etirees) : tout descendant d'un modele tagge NPCStore ou nomme STORE_*, toute piece taggee.
local DRY_RUN = true
local DATE = "2026-12-10"
local DEV_PLACE_ID = 131580149465482
local J_NEW = 592
local J_OLD_MIN, J_OLD_MAX = 596, 625
local MARGE_PROUE = 0.3
local ATTR = "Jonction23"

local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
if game.PlaceId ~= DEV_PLACE_ID then
	note(("[MAP-012c] ARRET : ce n'est pas le DEV (PlaceId %d), rien n'a ete touche."):format(game.PlaceId))
	return fin()
end
local CS = game:GetService("ChangeHistoryService")
local SS = game:GetService("ServerStorage")
local Tags = game:GetService("CollectionService")
note(("[MAP-012c] jonction zones 2 / 3 a x %d : %s"):format(J_NEW, DRY_RUN and "DRY_RUN (rien n'est ecrit)" or "ECRITURE"))

local map = workspace:FindFirstChild("Map")
local function zone(n, proto)
	return (map and map:FindFirstChild("Zone_" .. n)) or workspace:FindFirstChild(proto)
end
local Z2 = zone(2, "_PROTO_ZONE2_PIRATE_V6")
local Z3 = zone(3, "_PROTO_ZONE3_NOEL")
if not Z2 or not Z3 then
	note("ARRET : Map/Zone_2 ou Map/Zone_3 introuvable (ni le pilote). Rien n'a ete touche.")
	return fin()
end
note(("   zone 2 : %s ; zone 3 : %s"):format(Z2:GetFullName(), Z3:GetFullName()))
if Z2:GetAttribute(ATTR) then
	note(("ARRET : deja fait (attribut %s = %s sur %s). Rien n'a ete touche."):format(ATTR, tostring(Z2:GetAttribute(ATTR)), Z2.Name))
	return fin()
end

local function bounds(p)
	local c, s = p.CFrame, p.Size
	local r, u, l = c.RightVector, c.UpVector, c.LookVector
	local hx = (math.abs(r.X) * s.X + math.abs(u.X) * s.Y + math.abs(l.X) * s.Z) / 2
	local hy = (math.abs(r.Y) * s.X + math.abs(u.Y) * s.Y + math.abs(l.Y) * s.Z) / 2
	local hz = (math.abs(r.Z) * s.X + math.abs(u.Z) * s.Y + math.abs(l.Z) * s.Z) / 2
	local q = c.Position
	return q.X - hx, q.X + hx, q.Y - hy, q.Y + hy, q.Z - hz, q.Z + hz
end
local function isStore(inst)
	local a = inst
	while a and a ~= workspace do
		if a:IsA("Model") and (a.Name:match("^STORE_") or Tags:HasTag(a, "NPCStore")) then return true end
		a = a.Parent
	end
	return false
end
local function tagged(inst) return #Tags:GetTags(inst) > 0 end
-- 10/12 (2e passage) : un Model qui CONTIENT un magasin (ENV_Z2_Navire_Maillages, parent des 2 STORE_) n'est pas traite d'un bloc :
-- on descend dedans comme dans un dossier, ses STORE_ restent proteges.
local function contientStore(m)
	for _, d in m:GetDescendants() do
		if d:IsA("Model") and (d.Name:match("^STORE_") or Tags:HasTag(d, "NPCStore")) then return true end
	end
	return false
end
-- un petit Model de decor sans tag a cheval sur la jonction dont le pivot est a moins de RANGER_SI_PIVOT de la jonction
-- (palmiers Palmier_Mesh_B_08 et _A_10, decision du chef Map 10/12) est range comme le reste de la fin de zone.
local RANGER_SI_PIVOT = 10
-- axe local aligne sur x monde : "X" (RightVector), "Z" (LookVector), "Y" (UpVector) ou nil si la piece est tournee
local function axeX(p)
	local c = p.CFrame
	if math.abs(math.abs(c.RightVector.X) - 1) < 1e-3 then return "X" end
	if math.abs(math.abs(c.LookVector.X) - 1) < 1e-3 then return "Z" end
	if math.abs(math.abs(c.UpVector.X) - 1) < 1e-3 then return "Y" end
	return nil
end
local function droite(p)
	return p.ClassName == "Part" and p.Shape == Enum.PartType.Block and axeX(p) ~= nil
end
-- nouvelle taille et nouveau centre d'une Part droite dont on fixe les bords x a [a, b]
local function recaler(p, a, b)
	local ax = axeX(p)
	local s = p.Size
	local L = b - a
	local ns = (ax == "X" and Vector3.new(L, s.Y, s.Z)) or (ax == "Y" and Vector3.new(s.X, L, s.Z)) or Vector3.new(s.X, s.Y, L)
	local dx = (a + b) / 2 - p.Position.X
	return ns, p.CFrame + Vector3.new(dx, 0, 0)
end

-- ---------------------------------------------------------------- 1. mesures
local jOld, nNeige = math.huge, 0
for _, p in Z3:GetDescendants() do
	if p:IsA("BasePart") and not isStore(p) then
		local x0, x1, y0, y1, z0, z1 = bounds(p)
		if (y1 - y0) < 4 and (z1 - z0) > 60 and (x1 - x0) > 40 and math.abs(y1) < 1.5 then
			nNeige += 1
			if x0 < jOld then jOld = x0 end
		end
	end
end
-- Proue = pieces du navire qui touchent le sol (bas sous Y_SOL_PROUE). Les pieces en l'air (greement, cordes,
-- beaupre : decision du chef Map, 10/12, apres l'arret sur ENV_Z2_Navire_GreementCorde a x 595,19) ne comptent pas :
-- elles passent au-dessus de la neige. Elles sont mesurees a part et bloquent seulement au-dela de J_NEW + DEBORD_AERIEN_MAX.
local Y_SOL_PROUE = 6
local DEBORD_AERIEN_MAX = 8
local proue, aerien, aerienNom = -math.huge, -math.huge, "-"
for _, d in Z2:GetDescendants() do
	if d:IsA("BasePart") and isStore(d) then
		local _, x1, y0 = bounds(d)
		local enLair = y0 > Y_SOL_PROUE or d.Name:find("Greement") ~= nil or d.Name:find("Corde") ~= nil
		if enLair then
			if x1 > aerien then aerien, aerienNom = x1, d:GetFullName() end
		elseif x1 > proue then
			proue = x1
		end
	end
end
note(("1. debut de la neige (J_OLD) : x %.2f (%d dalles plates) ; proue des navires au sol : x %.2f ; pieces en l'air jusqu'a x %.2f (%s) ; nouvelle jonction : x %d."):format(jOld, nNeige, proue, aerien, aerienNom, J_NEW))
if aerien > J_NEW + DEBORD_AERIEN_MAX then
	note(("ARRET : une piece en l'air du navire (x %.2f) depasse x %d : a regarder. Rien n'a ete touche."):format(aerien, J_NEW + DEBORD_AERIEN_MAX))
	return fin()
end
if nNeige == 0 or jOld < J_OLD_MIN or jOld > J_OLD_MAX then
	note(("ARRET : debut de la neige hors de x %d a %d. Rien n'a ete touche."):format(J_OLD_MIN, J_OLD_MAX))
	return fin()
end
if proue == -math.huge then
	note("ARRET : aucun navire (STORE_* ou NPCStore) trouve dans la zone 2. Rien n'a ete touche.")
	return fin()
end
if proue > J_NEW - MARGE_PROUE then
	note(("ARRET : la proue (x %.2f) depasse x %.1f : la jonction a %d couperait un navire. Rien n'a ete touche."):format(proue, J_NEW - MARGE_PROUE, J_NEW))
	return fin()
end
local LIM = jOld + 2

-- ---------------------------------------------------------------- 2. zone 2 : ranger, rogner, a la main
local ranger, rogner, main, laisse = {}, {}, {}, {}
local function visit(inst)
	for _, c in inst:GetChildren() do
		if isStore(c) or (c:IsA("Model") and (c.Name:match("^STORE_") or Tags:HasTag(c, "NPCStore"))) then
			-- navire : jamais touche
		elseif c:IsA("Folder") or (c:IsA("Model") and contientStore(c)) then
			visit(c)
		elseif c:IsA("Model") then
			local ok, cf, sz = pcall(function() return c:GetBoundingBox() end)
			if ok then
				local x0, x1 = cf.Position.X - sz.X / 2, cf.Position.X + sz.X / 2
				if x1 > J_NEW + 0.05 then
					if x0 >= J_NEW - 0.05 and x1 <= LIM then
						if tagged(c) then main[#main + 1] = c else ranger[#ranger + 1] = c end
					elseif x0 < J_NEW - 0.05 and x1 <= LIM then
						if not tagged(c) and c:GetPivot().Position.X >= J_NEW - RANGER_SI_PIVOT then
							ranger[#ranger + 1] = c
						else
							main[#main + 1] = c
						end
					elseif x1 > LIM then
						laisse[#laisse + 1] = c
					end
				end
			end
		elseif c:IsA("BasePart") then
			local x0, x1 = bounds(c)
			if x1 > J_NEW + 0.05 then
				if tagged(c) then
					main[#main + 1] = c
				elseif x1 > LIM then
					laisse[#laisse + 1] = c
				elseif x0 >= J_NEW - 0.05 then
					ranger[#ranger + 1] = c
				elseif droite(c) then
					rogner[#rogner + 1] = c
				else
					main[#main + 1] = c
				end
			end
			if #c:GetChildren() > 0 then
				-- une piece qui a des pieces enfants : on ne descend pas, ses enfants suivent leur parent (cas rare)
			end
		end
	end
end
visit(Z2)
note(("2. zone 2 apres x %d : %d a ranger, %d Part(s) droite(s) a rogner, %d A LA MAIN, %d qui traversent la jonction (laissees)."):format(J_NEW, #ranger, #rogner, #main, #laisse))
for k, c in ranger do if k <= 25 then note("     ranger : " .. c:GetFullName()) end end
if #ranger > 25 then note(("     ... et %d autres"):format(#ranger - 25)) end
for _, c in rogner do local x0, x1 = bounds(c); note(("     rogner : %s (x %.1f a %.1f -> %.1f a %d)"):format(c:GetFullName(), x0, x1, x0, J_NEW)) end
for _, c in main do note("     A LA MAIN : " .. c:GetFullName() .. (tagged(c) and " [tag]" or "")) end
for _, c in laisse do note("     laissee (traverse) : " .. c:GetFullName()) end

-- ---------------------------------------------------------------- 3. zone 3 : etirer vers l'ouest
local etirer = {}
for _, p in Z3:GetDescendants() do
	if p:IsA("BasePart") and not isStore(p) and not tagged(p) and droite(p) then
		local x0, x1 = bounds(p)
		if math.abs(x0 - jOld) <= 0.5 and (x1 - x0) >= 20 then etirer[#etirer + 1] = p end
	end
end
note(("3. zone 3 : %d Part(s) droite(s) qui commencent a x %.1f, etirees jusqu'a x %d."):format(#etirer, jOld, J_NEW))
for _, p in etirer do local x0, x1 = bounds(p); note(("     etirer : %s (x %.1f a %.1f)"):format(p:GetFullName(), x0, x1)) end

-- ---------------------------------------------------------------- 4. ZoneGate et NightPatrol
local gates = {}
for _, g in Tags:GetTagged("ZoneGate") do local z = g:GetAttribute("Zone"); if z then gates[z] = g end end
for _, g in workspace:GetDescendants() do
	if g:IsA("Model") and g.Name:match("^ZoneGate_%d$") then
		local z = tonumber(g.Name:match("%d$")); if z and not gates[z] then gates[z] = g end
	end
end
local function centerX(g)
	if g:IsA("Model") then local cf = g:GetBoundingBox(); return cf.Position.X end
	return g.Position.X
end
-- 10/12 (2e passage) : la place n'a pas de ZoneGate_3 (seulement 1, 2, 4, 5, 6) ni de NightPatrol_Z3_A/B (la zone 3 a ses propres
-- reperes Z3_MagasinA/B_01..04 et Z3_Milieu_01, qui restent dans la zone apres le recalage). On ne cree rien : on signale.
-- Sans ZoneGate 2 ou 4, les NightPatrol_Z2 ne sont pas replaces (signale aussi).
local s2 = gates[2] and centerX(gates[2])
local s4 = gates[4] and centerX(gates[4])
local start = { [2] = s2, [3] = J_NEW, [4] = s4 }
if gates[3] then
	note(("4. ZoneGate_3 : x %.1f -> %d."):format(centerX(gates[3]), J_NEW))
else
	note(("4. ZoneGate_3 ABSENT de la place : rien n'est cree. A SIGNALER au Chef de projet (tag ZoneGate du contrat, Zone = 3, a poser a x %d par Clement)."):format(J_NEW))
end
if s2 and s4 then
	note(("   zone 2 = %.1f (x %.1f a %d) ; zone 3 = %.1f (x %d a %.1f)."):format(J_NEW - s2, s2, J_NEW, s4 - J_NEW, J_NEW, s4))
else
	note("   ZoneGate 2 ou 4 absent : les NightPatrol ne sont pas replaces.")
end
local patrols = {}
for _, p in Tags:GetTagged("NightPatrol") do
	local z, ab = p.Name:match("^NightPatrol_Z(%d)_([AB])$")
	z = tonumber(z)
	if p:IsA("BasePart") and (z == 2 or z == 3) and start[z] and start[z + 1] then
		local a, b = start[z], start[z + 1]
		local nx = a + (b - a) * (ab == "A" and 0.25 or 0.75)
		patrols[#patrols + 1] = { p = p, nx = nx }
		note(("     %s : x %.1f -> %.1f"):format(p.Name, p.Position.X, nx))
	end
end
note(("   %d NightPatrol_Z2/Z3_A/B replaces (attendu 2 : seuls NightPatrol_Z2_A et _B existent ; les reperes Z3_* de la zone 3 restent ou ils sont)."):format(#patrols))

local bloque = #main > 0
if DRY_RUN then
	if bloque then note("[MAP-012c] DRY_RUN : des pieces sont A LA MAIN, l'ecriture sera refusee. Rendre la liste au chef Map.") end
	note("[MAP-012c] DRY_RUN termine : rien n'a ete ecrit.")
	return fin()
end
if bloque then
	note("[MAP-012c] ARRET : pieces A LA MAIN (liste ci-dessus). Rien n'a ete ecrit.")
	return fin()
end

-- ---------------------------------------------------------------- ECRITURE
CS:SetWaypoint("MAP-012c debut")
local MB = SS:FindFirstChild("MapBackups") or Instance.new("Folder")
MB.Name = "MapBackups"; MB.Parent = SS
for _, z in { Z2, Z3 } do
	local nm = DATE .. "_map012c_" .. z.Name
	if not MB:FindFirstChild(nm) then
		local c = z:Clone(); c.Name = nm; c.Parent = MB
		note("   sauvegarde : MapBackups/" .. nm)
	end
end
local AZ = SS:FindFirstChild("_ANCIENNES_ZONES") or Instance.new("Folder")
AZ.Name = "_ANCIENNES_ZONES"; AZ.Parent = SS
local dst = AZ:FindFirstChild("MAP012c_zone2_fin") or Instance.new("Folder")
dst.Name = "MAP012c_zone2_fin"; dst.Parent = AZ
for _, c in ranger do c:SetAttribute("OrigParent", c.Parent:GetFullName()); c.Parent = dst end
for _, p in rogner do
	local x0 = bounds(p)
	local ns, ncf = recaler(p, x0, J_NEW)
	p:SetAttribute("OrigSize", p.Size); p:SetAttribute("OrigCFrame", p.CFrame)
	p.Size = ns; p.CFrame = ncf
end
for _, p in etirer do
	local _, x1 = bounds(p)
	local ns, ncf = recaler(p, J_NEW, x1)
	p:SetAttribute("OrigSize", p.Size); p:SetAttribute("OrigCFrame", p.CFrame)
	p.Size = ns; p.CFrame = ncf
end
local g3 = gates[3]
if g3 then
	local dx = J_NEW - centerX(g3)
	g3:SetAttribute("OrigX", centerX(g3))
	if g3:IsA("Model") then g3:PivotTo(g3:GetPivot() + Vector3.new(dx, 0, 0)) else g3.CFrame = g3.CFrame + Vector3.new(dx, 0, 0) end
end
for _, pt in patrols do
	pt.p:SetAttribute("OrigX", pt.p.Position.X)
	pt.p.CFrame = pt.p.CFrame + Vector3.new(pt.nx - pt.p.Position.X, 0, 0)
end
Z2:SetAttribute(ATTR, J_NEW)
CS:SetWaypoint("MAP-012c fin")

-- controles apres
local trou, chev = math.huge, -math.huge
for _, p in Z3:GetDescendants() do
	if p:IsA("BasePart") and not isStore(p) then
		local x0, x1, y0, y1, z0, z1 = bounds(p)
		if (y1 - y0) < 4 and (z1 - z0) > 60 and (x1 - x0) > 40 and math.abs(y1) < 1.5 and x0 < trou then trou = x0 end
	end
end
for _, p in Z2:GetDescendants() do
	if p:IsA("BasePart") and not isStore(p) then
		local _, x1 = bounds(p)
		if x1 <= LIM and x1 > chev then chev = x1 end
	end
end
note(("[MAP-012c] ECRITURE faite : %d range(s), %d rognee(s), %d etiree(s), ZoneGate_3 %s, %d NightPatrol."):format(#ranger, #rogner, #etirer, g3 and ("a x " .. string.format("%.1f", centerX(g3))) or "ABSENT (a poser, signale)", #patrols))
note(("   controle : la neige commence a x %.2f (attendu %d) ; la zone 2 finit a x %.2f (attendu <= %d, hors pieces qui traversent)."):format(trou, J_NEW, chev, J_NEW))
note("   Puis : save_place, ligne du journal de Studio, captures j23 (jonction depuis le sable et depuis la neige) et vue haute.")
return fin()
