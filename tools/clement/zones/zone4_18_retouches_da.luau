--!nocheck
-- MAP-027, retouches DA (10/12) apres zone4_17 : revue DA des captures 2026-12-10_MAP027_interieurs_riches.
--   1. Les grandes arches qui traversent la salle (PortiqueDefenses au Nord, ArcheCotes au Sud) coupent la vue de la vitre vers les
--      presentoirs : celles qui sont a moins de PROF_MAX de la vitre sont RANGEES (deplacees, jamais detruites) dans la sauvegarde ;
--      celle du fond (contre le mur du fond, derriere les presentoirs) reste.
--   2. Le sol violet du gabarit jure avec la prehistoire : une nappe de terre ocre (Tapis_Terre_Z4) est posee 0,06 au-dessus du Floor,
--      a la taille du Floor, CanCollide/CanQuery/CanTouch coupes (les rayons et la mesure de salle lisent toujours le Floor).
--      Le Floor lui-meme n'est pas touche (contrat).
-- Ne touche que Map/Zone_4/<magasin>/Interieur_Z4 et ajoute Tapis_Terre_Z4 dans Interieur_Z4. Aucun Script, Highlight ni lumiere.
-- DRY_RUN = true par defaut : rapport seul. MODE = "RESTAURER" remet les arches et retire la nappe.
-- A lancer en Edit dans le DEV, sans Play, par l'executant Studio, apres zone4_17.

local MODE = "POSER"          -- "POSER" ou "RESTAURER"
local DRY_RUN = true
local DEV_PLACE_ID = 131580149465482
local DATE = "2026-12-10"
local PROF_MAX = 125          -- studs depuis la vitre : au-dela, l'arche est contre le mur du fond et reste
local TERRE = Color3.fromHex("#C99A62")    -- v2 : sable ocre clair (v1 #9C6B43 lu mauve-brun sous la lumiere de la salle)
local PLAFOND = Color3.fromHex("#D9BF94") -- v2 : plafond creme ocre (le plafond occupe le haut de la vue par la vitre)
local NOM_PLAFOND = "Tapis_Plafond_Z4"
local HAUT_SALLE = 23.4                     -- hauteur libre de la salle (gabarit commun MAP-025)
local NOM_NAPPE = "Tapis_Terre_Z4"
local ARCHES = { "PortiqueDefenses", "ArcheCotes" }

local SS = game:GetService("ServerStorage")
local CHS = game:GetService("ChangeHistoryService")
local lignes = {}
local function note(s) lignes[#lignes + 1] = s; print(s) end
local function fin() return table.concat(lignes, "\n") end

if game.PlaceId ~= DEV_PLACE_ID then note("ARRET : pas le DEV (PlaceId " .. game.PlaceId .. ")."); return fin() end
local map = workspace:FindFirstChild("Map")
local z4 = map and map:FindFirstChild("Zone_4")
if not z4 then note("ARRET : Workspace/Map/Zone_4 absent."); return fin() end

local MB = SS:FindFirstChild("MapBackups")
local BK_NOM = DATE .. "_zone4_18_retouches_da"

-- magasins = parents d'un Interieur_Z4
local stores = {}
for _, d in z4:GetDescendants() do
	if d.Name == "Interieur_Z4" and d.Parent and d.Parent:IsA("Model") then stores[#stores + 1] = { m = d.Parent, it = d } end
end
if #stores == 0 then note("ARRET : aucun Interieur_Z4 sous Map/Zone_4 (zone4_17 pas passe ?)."); return fin() end

local function estArche(o)
	-- noms reels : Ambi02_PortiqueDefenses_NN, Ambi0N_ArcheCotes_NN (decor) ; jamais les presentoirs PresNN_* (ils portent un colis)
	if string.sub(o.Name, 1, 4) == "Pres" then return false end
	for _, a in ARCHES do if string.find(o.Name, a, 1, true) then return true end end
	return false
end
local function centre(o)
	if o:IsA("BasePart") then return o.Position end
	if o:IsA("Model") then local cf = o:GetBoundingBox(); return cf.Position end
	local s, n = Vector3.zero, 0
	for _, p in o:GetDescendants() do if p:IsA("BasePart") then s += p.Position; n += 1 end end
	return n > 0 and s / n or nil
end

-- ============================ RESTAURER ============================
if MODE == "RESTAURER" then
	local bk = MB and MB:FindFirstChild(BK_NOM)
	if not bk then note("ARRET : MapBackups/" .. BK_NOM .. " absent : rien a restaurer."); return fin() end
	local n, napp = 0, 0
	for _, o in bk:GetChildren() do
		local chemin = o:GetAttribute("OrigParent")
		local dest = chemin and z4
		if chemin then for seg in string.gmatch(chemin, "[^%.]+") do dest = dest and dest:FindFirstChild(seg) end end
		if not dest then note("! " .. o.Name .. " : parent d'origine introuvable (" .. tostring(chemin) .. "), laisse dans la sauvegarde.") end
		if not DRY_RUN and dest then o.Parent = dest end
		n += 1
	end
	for _, s in stores do
		for _, nm in { NOM_NAPPE, NOM_PLAFOND } do
			local t = s.it:FindFirstChild(nm)
			if t then napp += 1; if not DRY_RUN then t:Destroy() end end -- nappes creees par ce script : ses propres objets
		end
	end
	note(("RESTAURER%s : %d arche(s) remise(s), %d nappe(s) retiree(s)."):format(DRY_RUN and " (DRY_RUN)" or "", n, napp))
	if not DRY_RUN then CHS:SetWaypoint("zone4_18 restaurer") end
	return fin()
end

-- ============================ POSER ============================
local problemes = 0
local plan = {}
for _, s in stores do
	local m = s.m
	local win = m:FindFirstChild("Window", true)
	local floor = m:FindFirstChild("Floor", true)
	if not (win and win:IsA("BasePart") and floor and floor:IsA("BasePart")) then
		note("! " .. m.Name .. " : Window ou Floor introuvable, magasin saute."); problemes += 1; continue
	end
	-- direction vitre -> fond, a plat
	local d = floor.Position - win.Position
	d = Vector3.new(d.X, 0, d.Z)
	if d.Magnitude < 1 then note("! " .. m.Name .. " : direction vitre -> fond introuvable."); problemes += 1; continue end
	d = d.Unit
	local ranger, garder = {}, {}
	for _, o in s.it:GetDescendants() do
		if estArche(o) and not estArche(o.Parent) then
			local c = centre(o)
			if c then
				local prof = (c - win.Position):Dot(d)
				if prof < PROF_MAX then ranger[#ranger + 1] = { o = o, prof = prof } else garder[#garder + 1] = ("%s (%.0f)"):format(o.Name, prof) end
			end
		end
	end
	local prof = {}
	for _, r in ranger do prof[#prof + 1] = ("%s (%.0f)"):format(r.o.Name, r.prof) end
	note(("%s : %d arche(s) a ranger : %s ; gardee(s) au fond : %s"):format(m.Name, #ranger, #prof > 0 and table.concat(prof, ", ") or "aucune", #garder > 0 and table.concat(garder, ", ") or "aucune"))
	-- nappe de terre
	local up = floor.CFrame.UpVector
	local fs = floor.Size
	if up.Y < 0.99 then note("! " .. m.Name .. " : Floor incline (UpVector.Y " .. string.format("%.3f", up.Y) .. "), nappe non posee."); problemes += 1 end
	if fs.X > 114 or fs.Z > 159 then
		note(("! %s : Floor de %.1f x %.1f, plus grand que la salle : nappe non posee (risque de deborder sous le trottoir)."):format(m.Name, fs.X, fs.Z)); problemes += 1
	end
	note(("%s : Floor %.1f x %.1f x %.2f, couleur actuelle #%s -> nappe #%s a +0,06."):format(m.Name, fs.X, fs.Z, fs.Y, floor.Color:ToHex(), TERRE:ToHex()))
	plan[#plan + 1] = { s = s, floor = floor, ranger = ranger, nappe = (up.Y >= 0.99 and fs.X <= 114 and fs.Z <= 159) }
end

note(("RESULTAT : %d probleme(s)."):format(problemes))
if DRY_RUN then note("[zone4_18] DRY_RUN : rien n'est ecrit."); return fin() end

local rec = CHS:TryBeginRecording("zone4_18 retouches DA")
if not MB then MB = Instance.new("Folder"); MB.Name = "MapBackups"; MB.Parent = SS end
local bk = MB:FindFirstChild(BK_NOM)
if not bk then bk = Instance.new("Folder"); bk.Name = BK_NOM; bk.Parent = MB end
local nR, nN = 0, 0
for _, p in plan do
	for _, r in p.ranger do
		local o = r.o
		o:SetAttribute("OrigParent", (string.gsub(o.Parent:GetFullName(), "^.-Zone_4%.", "")))
		o.Parent = bk
		nR += 1
	end
	if p.nappe then
		-- v2 (DA 10/12) : sol et plafond lus mauves sous la lumiere de la salle -> tons plus clairs et plus chauds ;
		-- les nappes sont les propres objets du script : relance = mise a jour (couleur, matiere), jamais de doublon
		local f = p.floor
		local function nappe(nom, dy, col, mat)
			local t = p.s.it:FindFirstChild(nom)
			if not t then
				t = Instance.new("Part")
				t.Name = nom
				t.Anchored = true
				t.CanCollide = false
				t.CanQuery = false
				t.CanTouch = false
				t.CastShadow = false
				t.TopSurface = Enum.SurfaceType.Smooth
				t.BottomSurface = Enum.SurfaceType.Smooth
				t.Parent = p.s.it
			end
			t.Size = Vector3.new(f.Size.X - 0.1, 0.1, f.Size.Z - 0.1)
			t.CFrame = f.CFrame * CFrame.new(0, dy, 0)
			t.Color = col
			t.Material = mat
			nN += 1
		end
		local top = f.Size.Y / 2
		nappe(NOM_NAPPE, top + 0.01, TERRE, Enum.Material.Sand) -- dessus a +0,06 au-dessus du Floor
		-- plafond : dessus de la nappe a HAUT_SALLE - 0,06 au-dessus du dessus du Floor (sous le plafond, aucune face commune)
		nappe(NOM_PLAFOND, top + HAUT_SALLE - 0.06 - 0.05, PLAFOND, Enum.Material.SmoothPlastic)
	end
end
if rec then CHS:FinishRecording(rec, Enum.FinishRecordingOperation.Commit) end
note(("[zone4_18] ecrit : %d arche(s) rangee(s) dans MapBackups/%s, %d nappe(s) (sol et plafond) posee(s) ou mise(s) a jour."):format(nR, BK_NOM, nN))
return fin()
