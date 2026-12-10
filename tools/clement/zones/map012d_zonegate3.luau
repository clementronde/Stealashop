--!nocheck
-- MAP-012d : repose le ZoneGate_3 manquant (releve par l'executant le 10/12 : seuls ZoneGate 1, 2, 4, 5, 6 dans la place,
-- alors que L-669 du 09/12 en posait un a x 610) et controle les reperes de nuit de la zone 3.
-- Demande du Chef de projet (10/12) : c'est la map de Clement, on le pose nous-memes.
--   1. garde : DEV, et MAP-012c deja passe (attribut Jonction23 = 592 sur Map/Zone_2) ;
--   2. si un ZoneGate de zone 3 existe deja (tag ZoneGate + Zone = 3, ou un Model/Part nomme ZoneGate_3) : rien n'est fait ;
--   3. recherche, pour information, d'un ancien ZoneGate de zone 3 range dans ServerStorage (MapBackups, _ANCIENNES_ZONES) ;
--   4. copie de ZoneGate_2 (meme forme, meme taille, memes proprietes, memes enfants) posee a x J (592), meme y et meme z,
--      dans Workspace/Greybox/Corridor/Zone_3 (cree s'il manque, sur le modele de Zone_2), nom ZoneGate_3, tag ZoneGate,
--      attribut Zone = 3 (sur la racine et partout ou la copie de ZoneGate_2 portait Zone = 2) ;
--   5. controle en lecture des reperes de nuit de la zone 3 : le code (NightRoutes, GuardService) ne lit que le tag
--      NightPatrol et l'attribut Zone, pas le nom. Liste des pieces Z3_* et des NightPatrol de zone 3 ; rien n'est tague
--      sauf si POSER_TAG_RONDE = true ET que la piece est sans ambiguite un repere de ronde de nuit (voir la regle plus bas).
-- A lancer en Edit dans le DEV, SANS Play, par l'executant Studio, avec le jeton, APRES map012c. DRY_RUN = true : releve seulement.
-- Annuler : supprimer Workspace/Greybox/Corridor/Zone_3/ZoneGate_3 (attribut CreeParMAP012d = true).
local DRY_RUN = true
local POSER_TAG_RONDE = false
local DEV_PLACE_ID = 131580149465482
local J = 592
local ATTR_JONCTION = "Jonction23"

local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
if game.PlaceId ~= DEV_PLACE_ID then
	note(("[MAP-012d] ARRET : ce n'est pas le DEV (PlaceId %d), rien n'a ete touche."):format(game.PlaceId))
	return fin()
end
local CS = game:GetService("ChangeHistoryService")
local SS = game:GetService("ServerStorage")
local Tags = game:GetService("CollectionService")
note(("[MAP-012d] ZoneGate_3 et reperes de nuit de la zone 3 : %s"):format(DRY_RUN and "DRY_RUN (rien n'est ecrit)" or "ECRITURE"))

-- 1. MAP-012c passe ?
local map = workspace:FindFirstChild("Map")
local Z2 = map and map:FindFirstChild("Zone_2")
local Z3 = map and map:FindFirstChild("Zone_3")
if not (Z2 and Z3) then
	note("ARRET : Workspace/Map/Zone_2 ou Zone_3 introuvable. Rien n'a ete touche.")
	return fin()
end
if Z2:GetAttribute(ATTR_JONCTION) ~= J then
	note(("ARRET : MAP-012c n'est pas passe (attribut %s de Map/Zone_2 = %s, attendu %d). Lancer map012c d'abord. Rien n'a ete touche."):format(ATTR_JONCTION, tostring(Z2:GetAttribute(ATTR_JONCTION)), J))
	return fin()
end
note(("1. MAP-012c passe : jonction zones 2 / 3 a x %d."):format(J))

local function centerX(g)
	if g:IsA("Model") then local cf = g:GetBoundingBox(); return cf.Position.X end
	return g.Position.X
end
local function dansWorkspace(i) return i:IsDescendantOf(workspace) end

-- 2. un ZoneGate de zone 3 existe-t-il deja ?
local gates, g3 = {}, nil
for _, g in Tags:GetTagged("ZoneGate") do
	if dansWorkspace(g) then
		local z = g:GetAttribute("Zone")
		if z then gates[z] = gates[z] or g end
	end
end
for _, g in workspace:GetDescendants() do
	if (g:IsA("Model") or g:IsA("BasePart")) and g.Name:match("^ZoneGate_%d$") then
		local z = tonumber(g.Name:match("%d$"))
		if z and not gates[z] then gates[z] = g end
	end
end
g3 = gates[3]
local liste = {}
for z = 1, 6 do liste[#liste + 1] = gates[z] and ("%d : x %.1f (%s)"):format(z, centerX(gates[z]), gates[z]:GetFullName()) or (z .. " : ABSENT") end
note("2. ZoneGate dans le Workspace :\n     " .. table.concat(liste, "\n     "))
if g3 then
	note(("   ZoneGate de zone 3 deja present (%s, x %.1f) : rien a poser."):format(g3:GetFullName(), centerX(g3)))
end

-- 3. ancien ZoneGate de zone 3 range quelque part (information)
for _, d in SS:GetDescendants() do
	if (d:IsA("Model") or d:IsA("BasePart")) and (d.Name == "ZoneGate_3" or (Tags:HasTag(d, "ZoneGate") and d:GetAttribute("Zone") == 3)) then
		note(("3. ancien ZoneGate de zone 3 trouve dans ServerStorage : %s (x %.1f). Non utilise : on copie ZoneGate_2 (demande du Chef)."):format(d:GetFullName(), centerX(d)))
	end
end

-- 4. copie de ZoneGate_2
local plan
if not g3 then
	local g2 = gates[2]
	if not g2 then
		note("ARRET : ZoneGate_2 introuvable, rien a copier. Rien n'a ete touche.")
		return fin()
	end
	local corridor = workspace:FindFirstChild("Greybox") and workspace.Greybox:FindFirstChild("Corridor")
	if not corridor then
		note("ARRET : Workspace/Greybox/Corridor introuvable. Rien n'a ete touche.")
		return fin()
	end
	local dx = J - centerX(g2)
	note(("4. ZoneGate_2 (%s, %s, x %.1f) copie en ZoneGate_3 a x %d (decalage %.1f en x, y et z gardes), dans %s/Zone_3%s."):format(
		g2:GetFullName(), g2.ClassName, centerX(g2), J, dx, corridor:GetFullName(), corridor:FindFirstChild("Zone_3") and "" or " (dossier a creer)"))
	plan = { g2 = g2, corridor = corridor, dx = dx }
end

-- 5. reperes de nuit de la zone 3 (lecture)
-- Regle pour poser le tag (seulement si POSER_TAG_RONDE) : BasePart nommee Z3_Magasin*_NN ou Z3_Milieu_NN, hors de tout
-- magasin (pas sous un STORE_ / NPCStore, pas dans un dossier GuardPatrol de ronde de jour), dans la chaussee de la zone 3
-- (x entre J et ZoneGate_4, |z| <= 64). Sinon : signalee, jamais taguee.
local x4 = gates[4] and centerX(gates[4]) or 998
local function dansMagasin(i)
	local a = i.Parent
	while a and a ~= workspace do
		if a.Name == "GuardPatrol" then return true end
		if a:IsA("Model") and (a.Name:match("^STORE_") or Tags:HasTag(a, "NPCStore")) then return true end
		a = a.Parent
	end
	return false
end
local nuitZ3, candidats, aTaguer = {}, {}, {}
for _, p in Tags:GetTagged("NightPatrol") do
	if dansWorkspace(p) and p:GetAttribute("Zone") == 3 then nuitZ3[#nuitZ3 + 1] = p end
end
for _, p in workspace:GetDescendants() do
	if p:IsA("BasePart") and p.Name:match("^Z3_") then candidats[#candidats + 1] = p end
end
note(("5. reperes de nuit : %d piece(s) avec le tag NightPatrol et Zone = 3 (le code n'en lit pas d'autres) ; %d piece(s) nommees Z3_*."):format(#nuitZ3, #candidats))
for _, p in nuitZ3 do note(("     NightPatrol Zone 3 : %s (x %.1f, z %.1f)"):format(p:GetFullName(), p.Position.X, p.Position.Z)) end
for _, p in candidats do
	local tag = Tags:HasTag(p, "NightPatrol")
	local zone = p:GetAttribute("Zone")
	local x, z = p.Position.X, p.Position.Z
	local conforme = tag and zone == 3
	local sur = (p.Name:match("^Z3_Magasin%a*_%d+$") or p.Name:match("^Z3_Milieu_%d+$")) and not dansMagasin(p)
		and x >= J and x <= x4 and math.abs(z) <= 64
	note(("     %s : tag NightPatrol %s, Zone %s, x %.1f, z %.1f%s"):format(p:GetFullName(), tag and "oui" or "NON", tostring(zone), x, z,
		conforme and " -> conforme" or (sur and " -> MANQUE (repere de chaussee de la zone 3)" or " -> MANQUE, usage incertain : non tague")))
	if not conforme and sur then aTaguer[#aTaguer + 1] = p end
end
if #nuitZ3 == 0 then
	note("   ATTENTION : aucun repere de nuit lu par le code en zone 3 : les vigiles de nuit n'y patrouillent pas.")
end
if #aTaguer > 0 and not POSER_TAG_RONDE then
	note(("   %d repere(s) de chaussee sans tag ou sans Zone = 3 : POSER_TAG_RONDE = false, rien n'est tague (rendre la liste au chef Map)."):format(#aTaguer))
end

if DRY_RUN then
	note("[MAP-012d] DRY_RUN termine : rien n'a ete ecrit.")
	return fin()
end
if not plan and not (POSER_TAG_RONDE and #aTaguer > 0) then
	note("[MAP-012d] rien a ecrire.")
	return fin()
end

-- ECRITURE
local rec = CS:TryBeginRecording("MAP012d_zonegate3")
if plan then
	local z3 = plan.corridor:FindFirstChild("Zone_3")
	if not z3 then
		local z2f = plan.corridor:FindFirstChild("Zone_2")
		z3 = Instance.new(z2f and z2f.ClassName == "Model" and "Model" or "Folder")
		z3.Name = "Zone_3"
		z3.Parent = plan.corridor
	end
	local c = plan.g2:Clone()
	c.Name = "ZoneGate_3"
	for _, d in c:GetDescendants() do
		if d:IsA("LuaSourceContainer") then d:Destroy() end
	end
	for _, d in c:GetDescendants() do
		if d:GetAttribute("Zone") == 2 then d:SetAttribute("Zone", 3) end
	end
	c:SetAttribute("Zone", 3)
	c:SetAttribute("CreeParMAP012d", true)
	c:SetAttribute("CopieDe", plan.g2:GetFullName())
	if c:IsA("Model") then c:PivotTo(c:GetPivot() + Vector3.new(plan.dx, 0, 0)) else c.CFrame = c.CFrame + Vector3.new(plan.dx, 0, 0) end
	c.Parent = z3
	if not Tags:HasTag(c, "ZoneGate") then Tags:AddTag(c, "ZoneGate") end
	-- une copie garde les tags des descendants de ZoneGate_2 : on ne garde le tag ZoneGate que sur la racine
	for _, d in c:GetDescendants() do
		if Tags:HasTag(d, "ZoneGate") then Tags:RemoveTag(d, "ZoneGate") end
	end
	note(("6. ZoneGate_3 pose : %s, x %.1f, tag ZoneGate, Zone = 3."):format(c:GetFullName(), centerX(c)))
end
if POSER_TAG_RONDE then
	for _, p in aTaguer do
		p:SetAttribute("Zone", 3)
		if not Tags:HasTag(p, "NightPatrol") then Tags:AddTag(p, "NightPatrol") end
		p:SetAttribute("TagParMAP012d", true)
	end
	note(("7. %d repere(s) de chaussee de la zone 3 tagues NightPatrol, Zone = 3 (attribut TagParMAP012d)."):format(#aTaguer))
end
if rec then CS:FinishRecording(rec, Enum.FinishRecordingOperation.Commit) end
note("[MAP-012d] ECRITURE faite. Puis : ContractChecker (0 ligne rouge), save_place, ligne du journal de Studio.")
return fin()
