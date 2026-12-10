--!nocheck
-- MAP-022 (suite) : zone 5, retouches apres la revue DA du 10/12 (captures MAP022_zone5_v2) :
--   1. Planete a anneaux : on n'en voyait qu'un coin coupe en haut a droite -> le dossier Planete (boule, bandes, anneaux) descend et recule :
--      deplacement (-60, -25, +90) : centre (1700, 190, 330) -> (1640, 165, 420) ; la lune ne bouge pas.
--   2. Enseignes : les grands disques orange Neon cercles de corail se lisaient comme des yeux jaune vif ->
--      Icone_Disque* passent en or terne #B8963E SmoothPlastic, et tout l'embleme (disque, anneau Enseigne_Anneau*, oeil, pupille) est reduit de 30 %
--      autour de son centre, dans le plan de la facade (la profondeur ne change pas : aucune nouvelle face commune avec le mur).
--   (le rectangle plat au bout de la rue, vu de la zone 5, est le fond de la zone 6 : range par zone6_02 / map031)
-- DRY_RUN = true par defaut ; MODE = "RESTAURER" remet CFrame, Size, Color, Material d'origine (attributs Z503_*). Idempotent (attribut Z503).
-- A lancer en Edit dans le DEV, sans Play, apres zone5_02.

local MODE = "POSER"          -- "POSER" ou "RESTAURER"
local DRY_RUN = true
local DEV_PLACE_ID = 131580149465482
local DEP_PLANETE = Vector3.new(-60, -25, 90)
local ECHELLE = 0.7
local OR_TERNE = Color3.fromHex("#B8963E")

local CHS = game:GetService("ChangeHistoryService")
local lignes = {}
local function note(s) lignes[#lignes + 1] = s; print(s) end
local function fin() return table.concat(lignes, "\n") end

if game.PlaceId ~= DEV_PLACE_ID then note("ARRET : pas le DEV (PlaceId " .. game.PlaceId .. ")."); return fin() end
if game:GetService("RunService"):IsRunning() then note("ARRET : Play en cours, Edit seulement."); return fin() end
local z5 = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Zone_5")
if not z5 then note("ARRET : Map/Zone_5 absent."); return fin() end

local function garder(p)
	if p:GetAttribute("Z503_CF") == nil then
		p:SetAttribute("Z503_CF", p.CFrame); p:SetAttribute("Z503_Size", p.Size)
		p:SetAttribute("Z503_Color", p.Color); p:SetAttribute("Z503_Mat", p.Material.Name)
	end
end

local rec = (not DRY_RUN) and CHS:TryBeginRecording("zone5_03 retouches DA") or nil

if MODE == "RESTAURER" then
	local n = 0
	for _, p in z5:GetDescendants() do
		if p:IsA("BasePart") and p:GetAttribute("Z503_CF") then
			n += 1
			if not DRY_RUN then
				p.Size = p:GetAttribute("Z503_Size"); p.CFrame = p:GetAttribute("Z503_CF")
				p.Color = p:GetAttribute("Z503_Color"); p.Material = Enum.Material[p:GetAttribute("Z503_Mat")]
				for _, a in { "Z503_CF", "Z503_Size", "Z503_Color", "Z503_Mat" } do p:SetAttribute(a, nil) end
			end
		end
	end
	if not DRY_RUN then z5:SetAttribute("Z503", nil) end
	if rec then CHS:FinishRecording(rec, Enum.FinishRecordingOperation.Commit) end
	note(("[Z5 03] RESTAURER%s : %d piece(s)."):format(DRY_RUN and " (DRY_RUN)" or "", n))
	return fin()
end
if z5:GetAttribute("Z503") then note("[Z5 03] deja pose (attribut Z503) : rien a faire. RESTAURER d'abord pour rejouer."); return fin() end

-- 1. PLANETE
local planete
for _, d in z5:GetDescendants() do if d.Name == "Planete" and d:IsA("Folder") then planete = d; break end end
if not planete then note("! dossier Planete introuvable (zone5_02 pas passe ?).") else
	local n = 0
	for _, p in planete:GetDescendants() do
		if p:IsA("BasePart") and not p.Name:match("^Lune") then
			n += 1
			if not DRY_RUN then garder(p); p.CFrame = p.CFrame + DEP_PLANETE end
		end
	end
	note(("1. planete : %d piece(s) deplacee(s) de (%d, %d, %d)."):format(n, DEP_PLANETE.X, DEP_PLANETE.Y, DEP_PLANETE.Z))
end

-- 2. EMBLEMES : groupes par magasin et par cote (G / D), centre = moyenne des pieces de l'anneau
local function cleGroupe(p)
	local n = p.Name
	local cote = n:match("^Icone_Disque(%a)") or n:match("^Enseigne_Anneau(%a)_") or n:match("^Enseigne_Oeil(%a)") or n:match("^Enseigne_Pupille(%a)")
	if not cote then return nil end
	local a = p.Parent
	while a and a ~= z5 and not a.Name:match("^STORE_") and not a.Name:match("^Magasin_") do a = a.Parent end
	return ((a and a ~= z5) and a:GetFullName() or p.Parent:GetFullName()) .. "/" .. cote
end
local groupes = {}
for _, p in z5:GetDescendants() do
	if p:IsA("BasePart") then
		local k = cleGroupe(p)
		if k then groupes[k] = groupes[k] or { parts = {}, anneau = {} }; table.insert(groupes[k].parts, p); if p.Name:match("^Enseigne_Anneau") then table.insert(groupes[k].anneau, p) end end
	end
end
local nG, nP, nC = 0, 0, 0
for k, g in groupes do
	local src = #g.anneau > 0 and g.anneau or g.parts
	local c = Vector3.zero
	for _, p in src do c += p.Position end
	c /= #src
	nG += 1
	for _, p in g.parts do
		nP += 1
		local off = p.Position - c
		local newPos = c + Vector3.new(off.X * ECHELLE, off.Y * ECHELLE, off.Z) -- facades N / S : la profondeur est l'axe Z du monde, gardee
		-- taille : l'axe local le plus proche de Z monde (profondeur) est garde, les deux autres x 0,7
		local cf = p.CFrame
		local ax = { math.abs(cf.RightVector.Z), math.abs(cf.UpVector.Z), math.abs(cf.LookVector.Z) }
		local prof = (ax[1] >= ax[2] and ax[1] >= ax[3]) and 1 or ((ax[2] >= ax[3]) and 2 or 3)
		local s = p.Size
		local ns = Vector3.new(prof == 1 and s.X or s.X * ECHELLE, prof == 2 and s.Y or s.Y * ECHELLE, prof == 3 and s.Z or s.Z * ECHELLE)
		if not DRY_RUN then
			garder(p)
			p.Size = ns
			p.CFrame = (cf - cf.Position) + newPos
			if p.Name:match("^Icone_Disque") then p.Color = OR_TERNE; p.Material = Enum.Material.SmoothPlastic; nC += 1 end
		elseif p.Name:match("^Icone_Disque") then nC += 1 end
	end
end
note(("2. emblemes : %d groupe(s), %d piece(s) reduites de 30 %% dans le plan de la facade ; %d disque(s) en or terne SmoothPlastic."):format(nG, nP, nC))
if nG == 0 then note("! aucun embleme trouve (noms Icone_Disque*, Enseigne_Anneau*_ attendus).") end

if not DRY_RUN then z5:SetAttribute("Z503", true) end
if rec then CHS:FinishRecording(rec, Enum.FinishRecordingOperation.Commit) end
note(("[Z5 03] %s termine."):format(DRY_RUN and "DRY_RUN" or "ECRITURE"))
return fin()
