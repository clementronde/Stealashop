--!nocheck
-- MAP-031 : regle de Clement du 10/12 : AUCUN FOND ne ferme une zone (le couloir est sans fin). Ce script cherche, dans tout Workspace/Map,
-- les pieces qui barrent la rue comme un panneau (planes, hautes, en travers de l'axe), et les RANGE dans une sauvegarde (jamais Destroy).
-- Vu le 10/12 : depuis la zone 1, un grand panneau plat pastel (crane, defense) ferme la rue au loin ; depuis la zone 5, un rectangle plat (soleil, montagne).
-- Critere, par piece (BasePart, CanQuery ou non) :
--   * boite qui coupe l'axe de la rue (z de -20 a +20 couverts), x entre 30 et 2468 ;
--   * mince en x (<= 30) et haute (hauteur >= 12, bas sous y 8) : un panneau debout, pas un sol ni une poutre d'arche haute ;
--   * Transparency < 0,95 ; ni elle ni un ancetre ne portent de tag (ZoneGate, NightWall, NPCStore... jamais touches) ;
--   * jamais : Collision_*, NextZoneWall, Bounds, les pieces dans un magasin (ancetre tague NPCStore).
-- Un Model dont le nom dit Fond / Horizon / Ciel / Panneau / Toile / Backdrop est range en entier si une de ses pieces repond au critere.
-- DRY_RUN = true : liste seulement (chemin, x, taille). MODE = "RESTAURER" remet chaque element a son parent d'origine (attribut Map031_Orig).
-- A lancer en Edit dans le DEV, sans Play, apres zone6_02. Rien n'est cree dans la map.

local MODE = "POSER"          -- "POSER" ou "RESTAURER"
local DRY_RUN = true
local DEV_PLACE_ID = 131580149465482
local NOM_SAUVEGARDE = "2026-12-10_map031_fonds_en_travers"

local CS = game:GetService("CollectionService")
local SS = game:GetService("ServerStorage")
local CHS = game:GetService("ChangeHistoryService")
local lignes = {}
local function note(s) lignes[#lignes + 1] = s; print(s) end
local function fin() return table.concat(lignes, "\n") end

if game.PlaceId ~= DEV_PLACE_ID then note("ARRET : pas le DEV (PlaceId " .. game.PlaceId .. ")."); return fin() end
if game:GetService("RunService"):IsRunning() then note("ARRET : Play en cours, Edit seulement."); return fin() end
local map = workspace:FindFirstChild("Map")
if not map then note("ARRET : Workspace/Map absent."); return fin() end
local mb = SS:FindFirstChild("MapBackups")

if MODE == "RESTAURER" then
	local bk = mb and mb:FindFirstChild(NOM_SAUVEGARDE)
	if not bk then note("Rien a restaurer : sauvegarde " .. NOM_SAUVEGARDE .. " absente."); return fin() end
	local n, perdu = 0, 0
	for _, c in bk:GetChildren() do
		local chemin = c:GetAttribute("Map031_Orig")
		local cible = workspace
		for seg in string.gmatch(chemin or "", "[^%.]+") do
			if cible == workspace and seg == "Workspace" then continue end
			cible = cible and cible:FindFirstChild(seg)
		end
		if chemin and cible then
			n += 1
			if not DRY_RUN then c.Parent = cible; c:SetAttribute("Map031_Orig", nil) end
		else perdu += 1; note("! parent introuvable pour " .. c.Name .. " (" .. tostring(chemin) .. ") : reste dans la sauvegarde.") end
	end
	note(("[map031] RESTAURER%s : %d element(s) remis, %d introuvable(s)."):format(DRY_RUN and " (DRY_RUN)" or "", n, perdu))
	return fin()
end

local function tagueOuMagasin(inst)
	local a = inst
	while a and a ~= workspace do
		if #CS:GetTags(a) > 0 then return true end
		a = a.Parent
	end
	return false
end
local function exclu(p)
	local n = p.Name
	return n:match("^Collision") or n == "NextZoneWall" or n == "Bounds" or n:match("^Bounds") or p:FindFirstAncestor("Bounds") ~= nil
end
local function aabb(p)
	local cf, sz = p.CFrame, p.Size
	local r = cf.RightVector:Abs() * sz.X + cf.UpVector:Abs() * sz.Y + cf.LookVector:Abs() * sz.Z
	local c = cf.Position
	return c.X - r.X / 2, c.X + r.X / 2, c.Y - r.Y / 2, c.Y + r.Y / 2, c.Z - r.Z / 2, c.Z + r.Z / 2
end
local NOM_FOND = { "Fond", "Horizon", "Ciel", "Panneau", "Toile", "Backdrop" }
local function modeleFond(p)
	local a = p.Parent
	while a and a ~= map do
		if a:IsA("Model") or a:IsA("Folder") then
			for _, k in NOM_FOND do
				if string.find(a.Name, k, 1, true) and a:IsA("Model") then return a end
			end
		end
		a = a.Parent
	end
	return nil
end

local cibles, vus = {}, {}
for _, p in map:GetDescendants() do
	if p:IsA("BasePart") and p.Transparency < 0.95 and not exclu(p) then
		local x0, x1, y0, y1, z0, z1 = aabb(p)
		local barre = z0 <= -20 and z1 >= 20 and x1 >= 30 and x0 <= 2468 and (x1 - x0) <= 30 and (y1 - y0) >= 12 and y0 < 8
		if barre and not tagueOuMagasin(p) then
			local el = modeleFond(p) or p
			if not vus[el] and not tagueOuMagasin(el) then
				vus[el] = true
				cibles[#cibles + 1] = el
				local s = el:IsA("Model") and el:GetExtentsSize() or p.Size
				note(("- %s (%s) : x %.0f a %.0f, y %.0f a %.0f, z %.0f a %.0f ; taille %.0f x %.0f x %.0f"):format(el:GetFullName(), el.ClassName, x0, x1, y0, y1, z0, z1, s.X, s.Y, s.Z))
			end
		end
	end
end
note(("[map031] %d element(s) en travers de la rue trouve(s)%s."):format(#cibles, DRY_RUN and " (DRY_RUN : rien n'est range)" or ""))
if DRY_RUN or #cibles == 0 then return fin() end

local rec = CHS:TryBeginRecording("map031 fonds en travers")
if not mb then mb = Instance.new("Folder"); mb.Name = "MapBackups"; mb.Parent = SS end
local bk = mb:FindFirstChild(NOM_SAUVEGARDE)
if not bk then bk = Instance.new("Folder"); bk.Name = NOM_SAUVEGARDE; bk.Parent = mb end
for _, el in cibles do
	el:SetAttribute("Map031_Orig", el.Parent:GetFullName())
	el.Parent = bk
end
if rec then CHS:FinishRecording(rec, Enum.FinishRecordingOperation.Commit) end
note(("[map031] ECRITURE : %d element(s) ranges dans ServerStorage/MapBackups/%s. Retour : MODE = \"RESTAURER\"."):format(#cibles, NOM_SAUVEGARDE))
return fin()
