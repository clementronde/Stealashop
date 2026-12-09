--!nocheck
-- MAP-013, script 01 : porter les 3 pilotes (zones 1 a 3) dans Workspace/Map/Zone_N, nommer et marquer les 6 magasins.
-- A lancer en Edit dans le DEV, SANS Play, par l'executant Studio, APRES MAP-012 (zones_placer_dans_la_map.luau), puis 02 et 03.
-- DRY_RUN = true par defaut : tout est lu et compte, rien n'est ecrit. Mettre false pour ecrire.
-- Methode : chaque dossier pilote est RENOMME en Zone_N et deplace sous Workspace/Map (aucune piece ne bouge, aucune position change).
-- Le Name du dossier perd son « _ » : c'est ce qui rend la zone lisible par le code (Find.inMap ignore les ancetres en « _ »).
-- Garde DEV par PlaceId. Sauvegarde (clone) de chaque pilote dans ServerStorage/MapBackups/<date>_map013_zoneN avant toute ecriture.
-- Ne touche ni Lighting, ni Terrain, ni les 4 dossiers d'Ironix, ni les ZoneGate / NightPatrol, ni les zones 4 a 6. Aucun Script, aucun Highlight.
-- Idempotent : relance sans effet si Map/Zone_N existe deja (les magasins deja nommes et marques sont laisses tels quels).
local DRY_RUN = true
local DATE = "2026-12-09"
local DEV_PLACE_ID = 131580149465482
local STEP = "01"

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
note(("[MAP013 %s] porter : %s"):format(STEP, DRY_RUN and "DRY_RUN (rien n'est ecrit)" or "ECRITURE"))

local map = Workspace:FindFirstChild("Map")
if not map then
	note("ARRET : Workspace/Map est absent.")
	return fin()
end

local ZONES = {
	{ n = 1, pilote = "_PROTO_ZONE1_LONG" },
	{ n = 2, pilote = "_PROTO_ZONE2_PIRATE_V6" },
	{ n = 3, pilote = "_PROTO_ZONE3_NOEL" },
}
-- Les 6 magasins : ou ils sont dans le pilote, et leur nom au contrat (STORE_Z<n>_<Id>). Nord = z positif.
local STORES = {
	{ zone = 1, path = { "PROTO_Z1_Superette" }, name = "STORE_Z1_Superette" },
	{ zone = 1, path = { "PROTO_Z1_Kiosque" }, name = "STORE_Z1_Kiosque" },
	{ zone = 2, path = { "Navires", "ENV_Z2_Navire_Maillages", "Navire1" }, name = "STORE_Z2_NavireNord" },
	{ zone = 2, path = { "Navires", "ENV_Z2_Navire_Maillages", "Navire2" }, name = "STORE_Z2_NavireSud" },
	{ zone = 3, path = { "GAB_Magasin_Nord" }, name = "STORE_Z3_MagasinNord" },
	{ zone = 3, path = { "GAB_Magasin_Sud" }, name = "STORE_Z3_MagasinSud" },
}
local WATCH_TAGS = { "NPCStore", "ZoneGate", "NightPatrol", "TruckSpawn" }
local CONTRACT_NAMES = { Window = true, WindowFractured = true, Shutter = true, Door = true, Bounds = true, GuardSpawn = true, SignPart = true }

local function walk(root, names)
	local cur = root
	for _, n in names do
		cur = cur and cur:FindFirstChild(n)
	end
	return cur
end

-- 1. Etat des lieux (lecture seule) ---------------------------------------------------------------
local roots = {}
local problems = 0
local function bad(s) problems += 1; note("  ! " .. s) end
for _, z in ZONES do
	local ported = map:FindFirstChild("Zone_" .. z.n)
	local pilote = Workspace:FindFirstChild(z.pilote)
	if ported and pilote then
		bad(("zone %d : Map/Zone_%d ET %s existent tous les deux : rien ne sera fait pour cette zone, a arbitrer."):format(z.n, z.n, z.pilote))
	elseif ported then
		roots[z.n] = ported
		note(("zone %d : deja portee (Map/Zone_%d), on ne fait que les magasins."):format(z.n, z.n))
	elseif pilote then
		roots[z.n] = pilote
		local scripts, highlights, parts = 0, 0, 0
		local tagged, under = {}, {}
		for _, d in pilote:GetDescendants() do
			if d:IsA("LuaSourceContainer") then scripts += 1 end
			if d:IsA("Highlight") then highlights += 1 end
			if d:IsA("BasePart") then parts += 1 end
			if string.sub(d.Name, 1, 1) == "_" then under[#under + 1] = d:GetFullName() end
			for _, tag in WATCH_TAGS do
				if CollectionService:HasTag(d, tag) then tagged[tag] = (tagged[tag] or 0) + 1 end
			end
		end
		note(("zone %d : pilote %s : %d pieces, %d script(s), %d Highlight, %d element(s) en « _ »"):format(z.n, z.pilote, parts, scripts, highlights, #under))
		if scripts > 0 then bad(("zone %d : %d script(s) dans le pilote (interdit dans le decor sauf FX_)."):format(z.n, scripts)) end
		if highlights > 0 then bad(("zone %d : %d Highlight dans le pilote (interdit)."):format(z.n, highlights)) end
		for tag, c in tagged do
			note(("  tag %s deja pose dans le pilote : %d (a savoir : devient actif dans Map)"):format(tag, c))
		end
		for i = 1, math.min(#under, 8) do note("  element en « _ » : " .. under[i]) end
	else
		bad(("zone %d : ni %s ni Map/Zone_%d trouves."):format(z.n, z.pilote, z.n))
	end
end

local stores = {}
for _, def in STORES do
	local root = roots[def.zone]
	local store = root and (root:FindFirstChild(def.name, true) or walk(root, def.path))
	if store then
		stores[#stores + 1] = { def = def, inst = store }
	else
		bad(("magasin %s introuvable (chemin %s)."):format(def.name, table.concat(def.path, "/")))
	end
end
note(("magasins trouves : %d sur 6"):format(#stores))

-- Objets du contrat cachees derriere un ancetre en « _ » (autre que _ShelfSlots, renomme plus bas).
for _, s in stores do
	for _, d in s.inst:GetDescendants() do
		local isSlot = string.match(d.Name, "^ShelfSlot_%d%d$") ~= nil
		if isSlot or CONTRACT_NAMES[d.Name] then
			local a = d.Parent
			while a and a ~= s.inst do
				if string.sub(a.Name, 1, 1) == "_" and a.Name ~= "_ShelfSlots" then
					bad(("%s : %s est sous un ancetre en « _ » (%s), invisible pour le code."):format(s.def.name, d.Name, a.Name))
					break
				end
				a = a.Parent
			end
		end
	end
end

if problems > 0 then
	note(("ARRET : %d probleme(s) a lever avant d'ecrire."):format(problems))
	if not DRY_RUN then return fin() end
end

-- 2. Ecriture ----------------------------------------------------------------------------------------
if DRY_RUN then
	for _, z in ZONES do
		if roots[z.n] and roots[z.n].Parent ~= map then
			note(("[dry] zone %d : sauvegarde puis %s -> Map/Zone_%d"):format(z.n, z.pilote, z.n))
		end
	end
	for _, s in stores do
		note(("[dry] %s : Name=%s, tag NPCStore, Zone=%d%s"):format(s.inst.Name, s.def.name, s.def.zone, s.inst:FindFirstChild("_ShelfSlots", true) and ", _ShelfSlots -> ShelfSlots" or ""))
	end
	note("DRY_RUN termine : rien n'a ete ecrit. Mettre DRY_RUN = false pour ecrire.")
	return fin()
end

CS:SetWaypoint("MAP013 01 avant")
local backups = SS:FindFirstChild("MapBackups")
if not backups then
	backups = Instance.new("Folder")
	backups.Name = "MapBackups"
	backups.Parent = SS
end
for _, z in ZONES do
	local root = roots[z.n]
	if root and root.Parent ~= map then
		local bname = ("%s_map013_zone%d"):format(DATE, z.n)
		if backups:FindFirstChild(bname) then bname = bname .. "_" .. os.date("%H%M") end
		local copy = root:Clone()
		copy.Name = bname
		copy.Parent = backups
		root.Name = "Zone_" .. z.n
		root.Parent = map
		note(("zone %d : sauvegarde %s, puis %s devient Map/Zone_%d"):format(z.n, bname, z.pilote, z.n))
	end
end
for _, s in stores do
	local inst = s.inst
	inst.Name = s.def.name
	CollectionService:AddTag(inst, "NPCStore")
	inst:SetAttribute("Zone", s.def.zone)
	for _, d in inst:GetDescendants() do
		if d.Name == "_ShelfSlots" then
			d.Name = "ShelfSlots"
			note(("  %s : _ShelfSlots renomme en ShelfSlots"):format(s.def.name))
		end
	end
end
CS:SetWaypoint("MAP013 01 apres")

-- 3. Controle apres ecriture -----------------------------------------------------------------------
local nTag, nOk = 0, 0
for _, inst in CollectionService:GetTagged("NPCStore") do
	if inst:IsDescendantOf(map) then
		nTag += 1
		if type(inst:GetAttribute("Zone")) == "number" and string.sub(inst.Name, 1, 6) == "STORE_" then nOk += 1 end
	end
end
note(("NPCStore dans Map : %d (attendu 6 pour les zones 1 a 3 ; les zones 4 a 6 ajouteront les 6 autres), avec Zone et nom STORE_ : %d"):format(nTag, nOk))
for _, z in ZONES do
	local zf = map:FindFirstChild("Zone_" .. z.n)
	note(("Map/Zone_%d : %s"):format(z.n, zf and "present" or "ABSENT"))
end
note("Suite : lancer map013_02_vitrines_navires.luau puis map013_03_temoins_camion_controle.luau, puis save_place et une ligne dans le journal de Studio.")
return fin()
