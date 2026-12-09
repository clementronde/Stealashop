--!nocheck
-- MAP-013, script 02 : mettre les 6 magasins des zones 1 a 3 au contrat (Models.luau, NPCStore).
--   - Zone 2 : les deux navires n'ont pas de vitrine : on cree Window, WindowFractured (36 morceaux), Shutter, Door, Bounds,
--     SignPart, InfoPoint, ReqSignPoint et GuardSpawn, tous INVISIBLES sauf la vitre (verre transparent dans l'ouverture
--     existante de la coque). Rien d'existant ne bouge, rien ne change de couleur ni de taille.
--   - Zone 3 : le Shutter est remonte a sa position OUVERTE (au-dessus de la vitre), comme l'attend StoreHeistService.
--   - Zone 1 : aucune modification, controle seulement (le Shutter est lu a part).
--   - Pour finir : tableau de conformite des 6 magasins.
-- A lancer en Edit dans le DEV, SANS Play, APRES map013_01_porter.luau. DRY_RUN = true par defaut.
-- Garde DEV par PlaceId. Sauvegarde des 4 magasins touches (clones) dans ServerStorage/MapBackups/<date>_map013_02_vitrines.
-- Ne touche que Workspace/Map/Zone_2 (navires) et Zone_3 (deux Shutter). Aucun Script, aucun Highlight, Lighting intact.
local DRY_RUN = true
local DATE = "2026-12-09"
local DEV_PLACE_ID = 131580149465482
local STEP = "02"

local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
if game.PlaceId ~= DEV_PLACE_ID then
	note(("[MAP013 %s] ARRET : ce n'est pas le DEV (PlaceId %d au lieu de %d), rien n'a ete touche."):format(STEP, game.PlaceId, DEV_PLACE_ID))
	return fin()
end

local Workspace = game:GetService("Workspace")
local SS = game:GetService("ServerStorage")
local CS = game:GetService("ChangeHistoryService")
local CollectionService = game:GetService("CollectionService")
note(("[MAP013 %s] vitrines et navires : %s"):format(STEP, DRY_RUN and "DRY_RUN (rien n'est ecrit)" or "ECRITURE"))

local map = Workspace:FindFirstChild("Map")
if not map then note("ARRET : Workspace/Map absent."); return fin() end

local NAMES = {
	"STORE_Z1_Superette", "STORE_Z1_Kiosque", "STORE_Z2_NavireNord", "STORE_Z2_NavireSud", "STORE_Z3_MagasinNord", "STORE_Z3_MagasinSud",
}
local stores = {}
for _, n in NAMES do
	local s = map:FindFirstChild(n, true)
	if not s then
		note(("ARRET : %s est introuvable dans Map : lancer map013_01_porter.luau d'abord."):format(n))
		return fin()
	end
	stores[n] = s
end
local tpl = stores["STORE_Z3_MagasinNord"]
local srcWin, srcWF = tpl:FindFirstChild("Window", true), tpl:FindFirstChild("WindowFractured", true)
local srcSign, srcBounds = tpl:FindFirstChild("SignPart", true), tpl:FindFirstChild("Bounds", true)
local srcInfo = srcSign and srcSign:FindFirstChild("InfoPoint")
local srcReq = srcBounds and srcBounds:FindFirstChild("ReqSignPoint")
if not (srcWin and srcWF and srcSign and srcBounds and srcInfo and srcReq) then
	note("ARRET : le modele de reference STORE_Z3_MagasinNord n'a pas tous ses elements (Window, WindowFractured, SignPart/InfoPoint, Bounds/ReqSignPoint).")
	return fin()
end

local created = 0
local issues = 0
local function bad(s) issues += 1; note("  ! " .. s) end
local function has(store, name) return store:FindFirstChild(name, true) ~= nil end

local function marker(name, size, cf, parent)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Transparency = 1
	p.Size = size
	p.CFrame = cf
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	created += 1
	return p
end

-- Sauvegarde ---------------------------------------------------------------------------------------
if not DRY_RUN then
	CS:SetWaypoint("MAP013 02 avant")
	local backups = SS:FindFirstChild("MapBackups")
	if not backups then
		backups = Instance.new("Folder")
		backups.Name = "MapBackups"
		backups.Parent = SS
	end
	local bname = ("%s_map013_02_vitrines"):format(DATE)
	if backups:FindFirstChild(bname) then bname = bname .. "_" .. os.date("%H%M") end
	local folder = Instance.new("Folder")
	folder.Name = bname
	folder.Parent = backups
	for _, n in { "STORE_Z2_NavireNord", "STORE_Z2_NavireSud", "STORE_Z3_MagasinNord", "STORE_Z3_MagasinSud" } do
		local c = stores[n]:Clone()
		c.Name = n
		-- une copie de sauvegarde ne porte pas le tag (ni le contrat) : elle n'est jamais lue par le jeu
		CollectionService:RemoveTag(c, "NPCStore")
		c.Parent = folder
	end
	note("sauvegarde : ServerStorage/MapBackups/" .. bname)
end

-- Zone 2 : creer ce qui manque aux navires -------------------------------------------------------------
local function buildShip(ship)
	local label = ship.Name
	local g = ship:FindFirstChild("Mur_Devant_G", true)
	local d = ship:FindFirstChild("Mur_Devant_D", true)
	local appui = ship:FindFirstChild("Mur_Devant_Appui", true)
	local fond = ship:FindFirstChild("Mur_Fond", true)
	if not (g and d and appui and fond) then
		bad(label .. " : murs Mur_Devant_G / _D / _Appui / Mur_Fond introuvables, rien cree.")
		return
	end
	local cx = appui.Position.X
	local frontZ = appui.Position.Z
	local s = frontZ > 0 and 1 or -1 -- cote du magasin (Nord = +1) ; la rue est du cote -s, l'interieur du cote +s
	local bottom = appui.Position.Y + appui.Size.Y / 2 -- haut du rebord = bas de la vitre
	local top = g.Position.Y + g.Size.Y / 2 -- haut des murs = haut de l'ouverture
	local H = top - bottom
	local W = appui.Size.X
	local rot = CFrame.Angles(0, s > 0 and 0 or math.pi, 0)
	local function at(x, y, z) return CFrame.new(x, y, z) * rot end
	note(("%s : ouverture mesuree : largeur %.2f, hauteur %.2f (au lieu des 34 du gabarit : la coque fait %.2f), x %.2f, z %.3f, cote %s"):format(label, W, H, g.Size.Y, cx, frontZ, s > 0 and "Nord" or "Sud"))

	-- doublons de noms du contrat dans le navire (la recherche du code est recursive : un nom doit etre unique)
	for _, nm in { "Window", "WindowFractured", "Shutter", "Door", "Bounds", "SignPart", "GuardSpawn", "InfoPoint", "ReqSignPoint" } do
		local c = 0
		for _, x in ship:GetDescendants() do if x.Name == nm then c += 1 end end
		if c > 1 then bad(("%s : %d objets nommes %s (un seul attendu)."):format(label, c, nm)) end
	end

	local winCF = at(cx, bottom + H / 2, frontZ)
	if not has(ship, "Window") then
		note(("  + Window : verre %.2f x %.2f dans l'ouverture"):format(W, H))
		if not DRY_RUN then
			local w = srcWin:Clone()
			w.Size = Vector3.new(W, H, srcWin.Size.Z)
			w.CFrame = winCF
			w.Parent = ship
			created += 1
		end
	end
	if not has(ship, "WindowFractured") then
		note(("  + WindowFractured : %d morceaux clones de la vitrine de la zone 3, remis a l'echelle de l'ouverture"):format(#srcWF:GetChildren()))
		if not DRY_RUN then
			local wf = srcWF:Clone()
			local sx, sy = W / srcWin.Size.X, H / srcWin.Size.Y
			for _, shard in wf:GetChildren() do
				if shard:IsA("BasePart") then
					local rel = srcWin.CFrame:Inverse() * shard.CFrame
					local p = rel.Position
					local rotOnly = rel - p
					shard.Size = Vector3.new(shard.Size.X * sx, shard.Size.Y * sy, shard.Size.Z)
					shard.CFrame = winCF * (CFrame.new(p.X * sx, p.Y * sy, p.Z) * rotOnly)
				end
			end
			wf.Parent = ship
			created += 1
		end
	end
	if not has(ship, "Shutter") then
		note("  + Shutter : invisible, en position OUVERTE (juste au-dessus de la vitre), hauteur de la vitre")
		if not DRY_RUN then
			marker("Shutter", Vector3.new(W, H, 0.5), at(cx, bottom + H * 1.5, frontZ - s * 0.775), ship)
		end
	end
	if not has(ship, "Door") then
		note(("  + Door : repere invisible 9 x 14,4 dans le mur du cote %s (la coque n'a pas de porte modelisee)"):format(g.Position.X > cx and "+x" or "-x"))
		if not DRY_RUN then
			marker("Door", Vector3.new(9, 14.4, 0.8), at(g.Position.X, g.Position.Y - g.Size.Y / 2 + 7.2, frontZ - s * 0.4), ship)
		end
	end
	local bounds = ship:FindFirstChild("Bounds", true)
	if not bounds then
		local depth = math.abs(fond.Position.Z - frontZ)
		local bw = W + 2 * g.Size.X
		note(("  + Bounds : %.2f x 23,4 x %.2f invisible (de la facade au Mur_Fond)"):format(bw, depth))
		if not DRY_RUN then
			bounds = marker("Bounds", Vector3.new(bw, 23.4, depth), at(cx, 12.15, frontZ + s * depth / 2), ship)
		end
	end
	if not has(ship, "ReqSignPoint") then
		note("  + ReqSignPoint : clone de celui de la zone 3 (position locale dans Bounds)")
		if not DRY_RUN and bounds then
			local c = srcReq:Clone()
			c.Parent = bounds
			created += 1
		end
	end
	local sign = ship:FindFirstChild("SignPart", true)
	if not sign then
		note("  + SignPart : repere invisible au-dessus de la vitre (aucune enseigne visible dans la coque : a dessiner par Clement)")
		if not DRY_RUN then
			sign = marker("SignPart", Vector3.new(W + 6, 12, 0.9), at(cx, top + 8, frontZ - s * 0.825), ship)
		end
	end
	if not has(ship, "InfoPoint") then
		note("  + InfoPoint : clone de celui de la zone 3 (sur SignPart)")
		if not DRY_RUN and sign then
			local c = srcInfo:Clone()
			c.Parent = sign
			created += 1
		end
	end
	if not has(ship, "GuardSpawn") then
		local gx, gz = g.Position.X, frontZ + s * 15
		local gy = 1.3
		local rp = RaycastParams.new()
		rp.FilterType = Enum.RaycastFilterType.Include
		rp.FilterDescendantsInstances = { ship }
		local hit = Workspace:Raycast(Vector3.new(gx, 8, gz), Vector3.new(0, -10, 0), rp)
		if hit then gy = hit.Position.Y + 0.85 end
		note(("  + GuardSpawn : Attachment a (%.1f, %.2f, %.1f), pres de la porte, sous Bounds%s"):format(gx, gy, gz, hit and "" or " (sol non trouve : y 1,3 comme en zone 3)"))
		if not DRY_RUN and bounds then
			local a = Instance.new("Attachment")
			a.Name = "GuardSpawn"
			a.Visible = false
			a.CFrame = bounds.CFrame:ToObjectSpace(CFrame.new(gx, gy, gz))
			a.Parent = bounds
			created += 1
		end
	end
end
buildShip(stores["STORE_Z2_NavireNord"])
buildShip(stores["STORE_Z2_NavireSud"])

-- Zone 3 : Shutter en position ouverte -----------------------------------------------------------------
local function boxOf(inst)
	if inst:IsA("BasePart") then return inst.Position.Y - inst.Size.Y / 2, inst.Position.Y + inst.Size.Y / 2 end
	local cf, size = inst:GetBoundingBox()
	return cf.Position.Y - size.Y / 2, cf.Position.Y + size.Y / 2
end
for _, n in NAMES do
	local st = stores[n]
	local win, sh = st:FindFirstChild("Window", true), st:FindFirstChild("Shutter", true)
	if win and sh then
		local _, winTop = boxOf(win)
		local shBottom, shTop = boxOf(sh)
		local open = shBottom >= winTop - 1
		note(("%s : Shutter bas %.2f / haut %.2f, haut de la vitre %.2f : %s"):format(n, shBottom, shTop, winTop, open and "OUVERT (ok)" or "FERME"))
		if not open then
			if string.sub(n, 1, 8) == "STORE_Z3" and sh:IsA("BasePart") then
				local delta = winTop - shBottom
				note(("  ~ %s : Shutter remonte de %.2f (au-dessus de la vitre)"):format(n, delta))
				if not DRY_RUN then sh.CFrame = sh.CFrame + Vector3.new(0, delta, 0) end
			else
				bad(n .. " : Shutter en position fermee, a remonter par Clement (je ne touche pas la zone 1).")
			end
		end
	end
end

-- Tableau de conformite (apres ecriture ; en DRY_RUN, ce qui sera cree n'y est pas encore) ----------------
note("--- conformite au contrat (Models.luau) ---")
local conform = 0
for _, n in NAMES do
	local st = stores[n]
	local miss = {}
	for _, nm in { "Window", "Shutter", "Door", "GuardSpawn", "SignPart" } do
		if not has(st, nm) then miss[#miss + 1] = nm end
	end
	local wf = st:FindFirstChild("WindowFractured", true)
	local shards = 0
	if wf then for _, c in wf:GetChildren() do if string.match(c.Name, "^Shard_%d%d$") then shards += 1 end end else miss[#miss + 1] = "WindowFractured" end
	if wf and shards < 30 then miss[#miss + 1] = ("WindowFractured (%d morceaux < 30)"):format(shards) end
	local b = st:FindFirstChild("Bounds", true)
	if not (b and b:IsA("BasePart")) then miss[#miss + 1] = "Bounds" end
	local slots = 0
	for i = 1, 10 do if has(st, ("ShelfSlot_%02d"):format(i)) then slots += 1 end end
	if slots < 10 then miss[#miss + 1] = ("ShelfSlot (%d sur 10)"):format(slots) end
	local tagOk = CollectionService:HasTag(st, "NPCStore") and type(st:GetAttribute("Zone")) == "number"
	if not tagOk then miss[#miss + 1] = "tag NPCStore / attribut Zone" end
	local win = st:FindFirstChild("Window", true)
	if win and not win:IsA("PVInstance") then miss[#miss + 1] = "Window pas PVInstance" end
	if #miss == 0 then conform += 1 end
	note(("%s : %s%s"):format(n, #miss == 0 and "conforme" or "MANQUE ", table.concat(miss, ", ")))
end
note(("conformes : %d sur 6 ; elements crees : %d ; problemes signales : %d"):format(conform, created, issues))
if DRY_RUN then
	note("DRY_RUN termine : rien n'a ete ecrit (la conformite des navires ne sera complete qu'apres l'ecriture). Mettre DRY_RUN = false pour ecrire.")
else
	CS:SetWaypoint("MAP013 02 apres")
end
return fin()
