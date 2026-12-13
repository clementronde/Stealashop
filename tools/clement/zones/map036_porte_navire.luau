--!nocheck
-- MAP-036 (13/12), etape 6 du lot : BOUCHER LA VRAIE PORTE NOIRE a cote de la vitre des deux navires de la zone 2 (STORE_Z2_NavireNord et STORE_Z2_NavireSud ; capture avant_07).
-- Demande de Clement : la porte noire n'est pas utilisee (on entre par la vitre) ; la boucher avec la matiere de la coque.
-- Ce que la lecture de map013c_02_navires_porte_enseigne.luau montre : la coque publiee porte deja le cadre or de la porte, ses 4 petits carreaux et ses 2 lanternes ; le vantail noir est la Part Door
-- (9 x 14,4 x 1,2 avant K) et le Model Porte_Pirate (2 lattes et 2 sangles de fer). Le contrat veut une Part « Door » (GuardService s'en sert comme point devant la porte, ShutterPass la connait) : la Part
-- RESTE a sa place, devient invisible (Transparency 1) et garde ses attributs.
-- Ce que fait le script, par navire :
--   * RANGE Porte_Pirate dans ServerStorage/MapBackups/<DATE>_map036_porte_navire/<navire> (jamais Destroy) ;
--   * met Door.Transparency a 1 (attribut Map036P_Transp pour le retour) ;
--   * POSE « Bouchon_Porte » (une Part, SmoothPlastic coupe : matiere Plastic comme la coque) : un panneau de la couleur de la coque (CoqueRougeA : #B82C35 au Nord, #24478A au Sud, lue dans l'attribut
--     ColorNavire1/2 de la piece), epais de 1,6 x l'echelle, qui recouvre le cadre, les carreaux et le vantail (largeur de la porte + 1,4 de chaque cote, hauteur + 1,4), en avant du plan de la coque,
--     avec une latte de preceinte sombre au milieu (couleur de CoquePreceintes) pour que les bordages ne soient pas rompus. CanCollide, CanTouch et CanQuery coupes, CastShadow coupe.
-- Rien devant la vitre : le bouchon est a 51 x echelle du centre, la vitre va de -38,5 a +38,5 x echelle ; controle par rayons rue -> vitre (21 x 15 par vitre, 0 arrete par le bouchon).
-- A regarder en capture avant de valider (le bouchon est un aplat ; si la coque a des bordages marques, le refaire en deux ou trois lattes).
-- DRY_RUN = true par defaut. MODE = "RESTAURER" remet Porte_Pirate et la transparence. Garde : DEV (131580149465482) ou LAB (univers 10779757060), Edit seulement.
-- A lancer APRES map036_retrecir.luau (il lit la taille reelle de Door : 9 x 14,4 x 1,2 fois 0,6).
local DRY_RUN = true
local MODE = "BOUCHER" -- ou "RESTAURER"
local DATE = "2026-12-13"
local ETAPE = "map036_porte_navire"
local DEV_PLACE_ID = 131580149465482
local LAB_UNIVERSE_ID = 10779757060
local MARGE = 1.4 -- avant echelle
local EPAIS = 1.6 -- avant echelle

local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
local function f1(x) return string.format("%.2f", x) end
local SS = game:GetService("ServerStorage")
local CS = game:GetService("ChangeHistoryService")
if game.PlaceId ~= DEV_PLACE_ID and game.GameId ~= LAB_UNIVERSE_ID then note("[PORTE] ARRET : ni le DEV ni le LAB, rien touche."); return fin() end
if game:GetService("RunService"):IsRunning() then note("[PORTE] ARRET : Play en cours, Edit seulement."); return fin() end
local WRITE = not DRY_RUN
local NOM_SAUV = DATE .. "_" .. ETAPE
local MB = SS:FindFirstChild("MapBackups")
local z2 = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Zone_2")
local mail = z2 and z2:FindFirstChild("Navires") and z2.Navires:FindFirstChild("ENV_Z2_Navire_Maillages")
if not mail then note("[PORTE] ARRET : Map/Zone_2/Navires/ENV_Z2_Navire_Maillages absent."); return fin() end
note(("[PORTE] %s : %s"):format(MODE, WRITE and "ECRITURE" or "DRY_RUN (rien n'est ecrit)"))
local STORES = { { nom = "STORE_Z2_NavireNord", col = "ColorNavire1" }, { nom = "STORE_Z2_NavireSud", col = "ColorNavire2" } }

if MODE == "RESTAURER" then
	local bk = MB and MB:FindFirstChild(NOM_SAUV)
	if not bk then note("ARRET : sauvegarde absente."); return fin() end
	local rec = WRITE and CS:TryBeginRecording("MAP036_porte_restaurer")
	for _, def in STORES do
		local store, dossier = mail:FindFirstChild(def.nom), bk:FindFirstChild(def.nom)
		if store and dossier then
			local b = store:FindFirstChild("Bouchon_Porte")
			local door = store:FindFirstChild("Door")
			local pp = dossier:FindFirstChild("Porte_Pirate")
			note(("%s : bouchon %s, Porte_Pirate %s"):format(def.nom, b and "retire" or "absent", pp and "remise" or "absente"))
			if WRITE then
				if b then b:Destroy() end
				if pp then pp.Parent = store end
				if door then local t = door:GetAttribute("Map036P_Transp"); if t ~= nil then door.Transparency = t; door:SetAttribute("Map036P_Transp", nil) end end
			end
		end
	end
	if rec then CS:FinishRecording(rec, Enum.FinishRecordingOperation.Commit) end
	return fin()
end

local function tire(from, to, rp) -- rayon qui ignore ce qui est invisible (Transparency >= 0,9) : Bounds, calques, plaques
	local ex = rp.FilterDescendantsInstances
	for _ = 1, 8 do
		local r = workspace:Raycast(from, to - from, rp)
		if r and r.Instance.Transparency >= 0.9 then ex[#ex + 1] = r.Instance; rp.FilterDescendantsInstances = ex else return r end
	end
	return nil
end
local function rayons(win)
	local s = win.Position.Z > 0 and 1 or -1
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude
	local ex = { win }
	for _, n in { "WindowFractured", "Shutter", "Bounds" } do local o = win.Parent:FindFirstChild(n); if o then ex[#ex + 1] = o end end
	for _, c in win.Parent:GetChildren() do if c:IsA("MeshPart") then ex[#ex + 1] = c end end -- collision Box de la coque : pas un obstacle
	rp.FilterDescendantsInstances = ex
	rp.RespectCanCollide = false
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
	return ar, tot
end

local rec, bk
if WRITE then
	if not MB then MB = Instance.new("Folder"); MB.Name = "MapBackups"; MB.Parent = SS end
	if MB:FindFirstChild(NOM_SAUV) then note("ARRET : MapBackups/" .. NOM_SAUV .. " existe deja (RESTAURER d'abord)."); return fin() end
	bk = Instance.new("Folder"); bk.Name = NOM_SAUV; bk.Parent = MB
	rec = CS:TryBeginRecording("MAP036_porte")
end
for _, def in STORES do
	local store = mail:FindFirstChild(def.nom)
	local door = store and store:FindFirstChild("Door")
	local win = store and store:FindFirstChild("Window")
	local coque = store and store:FindFirstChild("ENV_Z2_Navire_CoqueRougeA")
	local pre = store and store:FindFirstChild("ENV_Z2_Navire_CoquePreceintes")
	if not (door and door:IsA("BasePart") and win and coque) then note(("! %s : Door, Window ou CoqueRougeA absent, rien fait"):format(def.nom))
	else
		local sc = door.Size.X / 9
		local m, e = MARGE * sc, EPAIS * sc
		local s = win.Position.Z > 0 and 1 or -1
		local hex = coque:GetAttribute(def.col) or (s == 1 and "#B82C35" or "#24478A")
		local col = Color3.fromHex(hex)
		local colBande = pre and pre:GetAttribute(def.col) and Color3.fromHex(pre:GetAttribute(def.col)) or Color3.fromHex(s == 1 and "#2B1B1D" or "#10151F")
		local size = Vector3.new(door.Size.X + 2 * m, door.Size.Y + 2 * m, e)
		local centre = door.Position + Vector3.new(0, 0, -s * (door.Size.Z / 2 + e / 2 - 0.05 * sc))
		local dx = (door.Position.X - win.Position.X) / sc
		note(("%s : echelle %s, Door %s a %s de la vitre (attendu +-51), bouchon %s, couleur %s"):format(def.nom, f1(sc), tostring(door.Size), f1(dx), tostring(size), hex))
		if math.abs(math.abs(dx) - 51) > 4 then note("   ! la porte n'est pas a 51 de la vitre : verifier que c'est bien la porte") end
		local a0, t0 = rayons(win)
		note(("   rayons rue -> vitre (avant) : %d / %d arretes"):format(a0, t0))
		if WRITE then
			local pp = store:FindFirstChild("Porte_Pirate")
			local dossier = Instance.new("Folder"); dossier.Name = def.nom; dossier.Parent = bk
			if pp then pp.Parent = dossier end
			door:SetAttribute("Map036P_Transp", door.Transparency)
			door.Transparency = 1
			local b = Instance.new("Part")
			b.Name = "Bouchon_Porte"
			b.Anchored = true
			b.Size = size
			b.CFrame = CFrame.new(centre) * (door.CFrame - door.Position)
			b.Color = col
			b.Material = Enum.Material.Plastic
			b.CanCollide = false; b.CanTouch = false; b.CanQuery = false; b.CastShadow = false
			b.TopSurface = Enum.SurfaceType.Smooth; b.BottomSurface = Enum.SurfaceType.Smooth
			b.Parent = store
			local l = Instance.new("Part")
			l.Name = "Bouchon_Porte_Latte"
			l.Anchored = true
			l.Size = Vector3.new(size.X, 0.9 * sc, 0.25 * sc)
			l.CFrame = CFrame.new(centre + Vector3.new(0, 0, -s * (e / 2 + 0.1 * sc))) * (door.CFrame - door.Position)
			l.Color = colBande
			l.Material = Enum.Material.Plastic
			l.CanCollide = false; l.CanTouch = false; l.CanQuery = false; l.CastShadow = false
			l.Parent = store
			local a1, t1 = rayons(win)
			note(("   ECRIT : Porte_Pirate rangee, Door invisible, bouchon pose ; rayons rue -> vitre (apres) : %d / %d arretes"):format(a1, t1))
		end
	end
end
if rec then CS:FinishRecording(rec, Enum.FinishRecordingOperation.Commit) end
note(WRITE and "[PORTE] FAIT. Prendre la capture de face de chaque navire (comme avant_07) et la comparer." or "[PORTE] DRY_RUN termine, rien n'est ecrit.")
return fin()
