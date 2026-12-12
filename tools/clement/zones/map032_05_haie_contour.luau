--!nocheck
-- map032_05 (MAP-032 point 5, retours de Clement du 12/12, capture haie_contour.png : « contour noir sur une haie » dans le hub).
-- Releve du 12/12 (lecture seule, place PROD 121215476173365 ouverte) : dans tout Workspace il n'y a qu'UN Highlight (OutlineHighlight de
-- Hub/Zones/ENV_Hub_ExclusiveShowcase/CrateDisplay/ExclusiveCrate) et AUCUN SelectionBox ; les 10 ENV_Nature_Bush_Hedge (Hub/Garden/Decor/Back, 12 enfants :
-- 6 Base + Sway_TuftA..D, attributs Source et SwayAngle) ne contiennent ni Highlight ni piece invisible. Le contour navy (#040435) de la capture ressemble a
-- celui que le CODE pose (Config/Outlines, Highlight FX_Outline sur les elements interactifs) : il vient donc probablement d'un element interactif ou
-- balise qui chevauche cette haie. Ce script le cherche et le corrige ; il ne devine pas.
--
-- 1. DIAGNOSTIC (toujours, lecture seule), pour chacune des haies du hub :
--    a. Highlight, SelectionBox, SelectionSphere, adornements, Beam, Trail, ParticleEmitter, Script dans la haie ;
--    b. pieces de la haie transparentes (>= 0,9) ou hors du motif (ni Base ni Tuft) ;
--    c. pieces voisines (boite de la haie + 6 studs) qui portent un tag, ou dont un ancetre en porte un, ou dont le nom est un nom du contrat lu par
--       OutlineController (Window, PlotDoor), ou invisibles (>= 0,9) : ce sont les « candidats » (chevauchement d'une zone de declenchement, d'une porte...).
-- 2. CORRECTION (DRY_RUN = false), seulement ce qui est sur et local au decor de la haie :
--    - adornements / Highlight / pieces invisibles A L'INTERIEUR d'une haie : deplaces dans la sauvegarde (jamais detruits) ;
--    - DECALER_HAIES = true : une haie chevauchee par un candidat exterieur est deplacee de la distance minimale (15 studs au plus, sur le sol) pour sortir de
--      sa boite ; ancien pivot dans l'attribut Map032_OrigPivot ; si 15 ne suffit pas : [ECART], rien n'est bouge. Le candidat, lui, n'est JAMAIS touche
--      (tag, Window, PlotDoor, zones de declenchement appartiennent au code et au contrat).
-- MODE = "RESTAURER" : remet les pieces retirees et les pivots des haies. DRY_RUN = true par defaut. Garde DEV. Aucun Script, aucun Highlight cree.

local DRY_RUN = true
local MODE = "CORRIGER" -- ou "RESTAURER"
local DECALER_HAIES = true
local MARGE = 6 -- studs autour de la boite de la haie pour chercher les candidats
local DECALAGE_MAX = 15
local DEV_PLACE_ID = 131580149465482
local NOM = "2026-12-12_map032_05_haie_contour"

local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
if game.PlaceId ~= DEV_PLACE_ID then note("! place " .. game.PlaceId .. " : DEV seulement (131580149465482)"); return fin() end
if game:GetService("RunService"):IsRunning() then note("! Play en cours : Edit seulement"); return fin() end

local CS = game:GetService("CollectionService")
local CH = game:GetService("ChangeHistoryService")
local SS = game:GetService("ServerStorage")
local hub = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Hub")
if not hub then note("! Map/Hub absent"); return fin() end
local mb = SS:FindFirstChild("MapBackups")
local backup = mb and mb:FindFirstChild(NOM)

if MODE == "RESTAURER" then
	if not backup then note("! sauvegarde " .. NOM .. " introuvable"); return fin() end
	local rec = (not DRY_RUN) and CH:TryBeginRecording("map032_05 restaurer") or nil
	local nb = 0
	local retires, parents = backup:FindFirstChild("Retires"), backup:FindFirstChild("Parents")
	if retires and parents then
		local byIdx = {}
		for _, p in retires:GetChildren() do byIdx[p:GetAttribute("Map032_Idx")] = p end
		for _, ov in parents:GetChildren() do
			local p = byIdx[tonumber(ov.Name)]
			if p and ov.Value then
				nb += 1; note("  remet " .. p.Name .. " dans " .. ov.Value:GetFullName())
				if not DRY_RUN then p:SetAttribute("Map032_Idx", nil); p.Parent = ov.Value end
			end
		end
	end
	for _, m in hub:GetDescendants() do
		local o = m:IsA("Model") and m:GetAttribute("Map032_OrigPivot")
		if o then
			nb += 1; note("  haie " .. m:GetFullName() .. " : pivot d'origine")
			if not DRY_RUN then m:PivotTo(o); m:SetAttribute("Map032_OrigPivot", nil) end
		end
	end
	if rec then CH:FinishRecording(rec, Enum.FinishRecordingOperation.Commit) end
	note(("[map032_05] RESTAURER %s : %d element(s)"):format(DRY_RUN and "(DRY_RUN)" or "ecrit", nb))
	return fin()
end

-- ---------------------------------------------------------------------------------------------------- diagnostic
local ADORN = { "Highlight", "SelectionBox", "SelectionSphere", "SelectionLasso", "BoxHandleAdornment", "SphereHandleAdornment", "ConeHandleAdornment", "CylinderHandleAdornment", "Beam", "Trail", "ParticleEmitter", "Script", "LocalScript" }
local function estAdorn(i)
	for _, c in ADORN do if i:IsA(c) then return true end end
	return false
end
local function chemin(i) return (i:GetFullName():gsub("^Workspace%.Map%.Hub%.", "")) end

local nbHighlight, nbSel = 0, 0
for _, d in workspace:GetDescendants() do
	if d:IsA("Highlight") then nbHighlight += 1 elseif d:IsA("SelectionBox") then nbSel += 1 end
end
note(("== MAP-032 point 5 : contour sur une haie (Workspace : %d Highlight, %d SelectionBox)"):format(nbHighlight, nbSel))

local haies = {}
for _, d in hub:GetDescendants() do
	if d:IsA("Model") and d.Name:match("Hedge") then table.insert(haies, d) end
end
note(("  %d haie(s) trouvee(s) dans le hub"):format(#haies))

local aRetirer, candidats, decales, ecarts = {}, {}, {}, {}
for hi, h in haies do
	local cf, size = h:GetBoundingBox()
	local etat = {}
	for _, d in h:GetDescendants() do
		if estAdorn(d) then
			aRetirer[#aRetirer + 1] = d; etat[#etat + 1] = "adornement " .. d.ClassName .. " " .. d.Name
		elseif d:IsA("BasePart") then
			if d.Transparency >= 0.9 then
				aRetirer[#aRetirer + 1] = d; etat[#etat + 1] = ("piece invisible %s (%.1f x %.1f x %.1f)"):format(d.Name, d.Size.X, d.Size.Y, d.Size.Z)
			end
		end
	end
	-- voisins
	local p = OverlapParams.new()
	p.FilterType = Enum.RaycastFilterType.Exclude
	p.FilterDescendantsInstances = { h }
	local voisins = workspace:GetPartBoundsInBox(cf, size + Vector3.one * (2 * MARGE), p)
	local mes = {}
	for _, v in voisins do
		local raison = nil
		local tags = CS:GetTags(v)
		if #tags > 0 then raison = "tag " .. table.concat(tags, "+") end
		if not raison then
			local a = v.Parent
			while a and a ~= workspace and not raison do
				local t = CS:GetTags(a)
				if #t > 0 then raison = "ancetre " .. a.Name .. " tag " .. table.concat(t, "+") end
				a = a.Parent
			end
		end
		if not raison and (v.Name == "Window" or v.Name == "PlotDoor") then raison = "nom lu par OutlineController" end
		if not raison and v.Transparency >= 0.9 and v.CanTouch then raison = ("piece invisible %.1f x %.1f x %.1f (zone de declenchement ?)"):format(v.Size.X, v.Size.Y, v.Size.Z) end
		if raison and not v:IsDescendantOf(h) then
			mes[#mes + 1] = { Part = v, Raison = raison }
		end
	end
	if #etat > 0 or #mes > 0 then
		note(("-- haie %d : %s @ (%.0f ; %.0f), boite %.1f x %.1f x %.1f"):format(hi, chemin(h), cf.Position.X, cf.Position.Z, size.X, size.Y, size.Z))
		for _, e in etat do note("   dedans : " .. e) end
		for _, m in mes do
			note(("   CANDIDAT voisin : %s (%s) centre (%.0f ; %.0f ; %.0f) taille %.1f x %.1f x %.1f"):format(chemin(m.Part), m.Raison, m.Part.Position.X, m.Part.Position.Y, m.Part.Position.Z, m.Part.Size.X, m.Part.Size.Y, m.Part.Size.Z))
			candidats[#candidats + 1] = m
		end
		-- decalage : sortir de la boite du candidat le plus proche qui CHEVAUCHE la boite de la haie (sans la marge)
		if DECALER_HAIES and #mes > 0 then
			local plusProche, dmin = nil, 1e9
			for _, m in mes do
				local lp = cf:PointToObjectSpace(m.Part.Position)
				local rel = math.max(0, math.abs(lp.X) - size.X / 2) + math.max(0, math.abs(lp.Z) - size.Z / 2)
				local chevauche = math.abs(lp.X) < size.X / 2 + m.Part.Size.X / 2 and math.abs(lp.Z) < size.Z / 2 + m.Part.Size.Z / 2
				if chevauche and rel < dmin then plusProche, dmin = m, rel end
			end
			if plusProche then
				local v = plusProche.Part
				local away = Vector3.new(cf.Position.X - v.Position.X, 0, cf.Position.Z - v.Position.Z)
				if away.Magnitude < 0.5 then away = cf.RightVector * Vector3.new(1, 0, 1) end
				away = away.Unit
				local need = math.max(v.Size.X, v.Size.Z) / 2 + math.max(size.X, size.Z) / 2 + 1 - (cf.Position - v.Position).Magnitude
				need = math.max(need, 2)
				if need <= DECALAGE_MAX then
					decales[#decales + 1] = { Haie = h, Delta = away * need }
					note(("   -> decaler la haie de %.1f studs (direction %.2f ; %.2f)"):format(need, away.X, away.Z))
				else
					ecarts[#ecarts + 1] = chemin(h) .. " : decalage de " .. ("%.0f"):format(need) .. " studs necessaire (> " .. DECALAGE_MAX .. ") : a regarder a la main"
				end
			end
		end
	end
end
for _, e in ecarts do note("[ECART] " .. e) end
if #aRetirer == 0 and #candidats == 0 then
	note("  RIEN TROUVE : aucune haie ne porte d'adornement ni de piece invisible, aucun candidat voisin (tag, Window, PlotDoor, zone invisible) a moins de " .. MARGE .. " studs.")
	note("  -> le contour ne vient pas de la carte : c'est un Highlight cree par le code (OutlineController), a chercher cote client (voir le texte pour Cantin dans MAP-032).")
end

if DRY_RUN then
	note(("[map032_05] DRY_RUN : %d piece(s)/adornement(s) a retirer, %d candidat(s), %d haie(s) a decaler. Rien n'est ecrit."):format(#aRetirer, #candidats, #decales))
	return fin()
end
if #aRetirer == 0 and #decales == 0 then note("[map032_05] rien a corriger dans la carte."); return fin() end
if backup then note("! sauvegarde " .. NOM .. " existe deja : la retirer d'abord"); return fin() end

local rec = CH:TryBeginRecording("map032_05 contour de haie")
local ok, err = pcall(function()
	if not mb then mb = Instance.new("Folder"); mb.Name = "MapBackups"; mb.Parent = SS end
	backup = Instance.new("Folder"); backup.Name = NOM; backup.Parent = mb
	local retires = Instance.new("Folder"); retires.Name = "Retires"; retires.Parent = backup
	local parents = Instance.new("Folder"); parents.Name = "Parents"; parents.Parent = backup
	for i, d in aRetirer do
		local ov = Instance.new("ObjectValue"); ov.Name = tostring(i); ov.Value = d.Parent; ov.Parent = parents
		d:SetAttribute("Map032_Idx", i)
		d.Parent = retires
	end
	for _, e in decales do
		e.Haie:SetAttribute("Map032_OrigPivot", e.Haie:GetPivot())
		e.Haie:PivotTo(e.Haie:GetPivot() + e.Delta)
	end
end)
if rec then CH:FinishRecording(rec, ok and Enum.FinishRecordingOperation.Commit or Enum.FinishRecordingOperation.Cancel) end
if not ok then note("! ERREUR : " .. tostring(err)) else note(("[map032_05] ecrit : %d retire(s), %d haie(s) decalee(s) ; sauvegarde %s"):format(#aRetirer, #decales, NOM)) end
return fin()
