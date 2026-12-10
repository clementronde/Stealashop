--!nocheck
-- MAP-024 : PORTER LA ZONE 4 PREHISTOIRE dans la vraie map (map-zones, 10/12). Suite de MAP-012 / MAP-013 (zones 1 a 3), memes noms et memes contrats.
-- A lancer en Edit dans le DEV, SANS Play, par l'executant Studio, avec le jeton, APRES zone4_13 (Rex v17b) ET zone4_14 (Mammouth v11) et APRES la validation de Clement.
-- DRY_RUN = true par defaut : tout est mesure et verifie, rien n'est ecrit. MODE = "RESTAURER" remet le pilote (voir plus bas).
--
-- GARDES : DEV par PlaceId ; pas de Play ; Workspace/Map present ; le Nord doit etre le MAMMOUTH v11 (dossier Maillages avec l'attribut Version = "v11", ou au moins 20 maillages
--   ENV_Z4_Mammoth_*) : sinon ARRET, meme en DRY_RUN. Le Rex v17b au Sud est controle (14 maillages ENV_Z4_Rex_*) : absent, simple avertissement.
--
-- CE QUE FAIT LE SCRIPT (MODE = "PORTER") :
--   1. PLACEMENT : mesure les dalles de Sol du pilote (x 998 a 1448 attendu, zone de 450). Le pilote est deja au repere final : decalage attendu 0. Si l'ecart depasse 0,05 il est
--      applique (PivotTo / CFrame, les dossiers sont parcourus, rien n'est renomme ni sorti de son dossier) ; au-dela de 40 : ARRET.
--   2. SAUVEGARDE : ServerStorage/MapBackups/<date>_map024_zone4 = copie du pilote (tags retires dans la copie, notes dans l'attribut TagsSauvegarde) + attributs OrigParent
--      (« Workspace »), OrigName, OrigCFrame (centre du pilote avant tout), Dx. Sur les objets vivants : Map024 = true sur la racine et sur tout ce que le script cree,
--      OrigName et OrigCFrame sur chaque magasin.
--   3. PORTAGE : _PROTO_ZONE4_PREHISTOIRE devient Workspace/Map/Zone_4 (le « _ » du nom disparait : c'est ce qui le rend lisible par le code, Find.inMap ignore les ancetres
--      en « _ »). GAB_Magasin_Nord devient STORE_Z4_MammothMart, GAB_Magasin_Sud devient STORE_Z4_RexCo ; tag NPCStore ; attribut Zone = 4 ; un eventuel « _ShelfSlots »
--      devient « ShelfSlots ».
--   4. CONTRAT de chaque magasin, verifie RECURSIVEMENT (Attachments compris), avant et apres : Window (piece, 77 x 34 +-0,5), WindowFractured (Model, 30 a 40 Shard_NN),
--      Shutter, Door, Bounds (piece invisible), ShelfSlot_01 a _10 (Attachment, un seul de chaque, a 8 studs au plus au-dessus du sol), GuardSpawn (Attachment, dans Bounds),
--      SignPart, InfoPoint et ReqSignPoint (Attachments, facultatifs) ; aucun ancetre en « _ » ; aucun nom en double ; Ceiling et CeilingFractured (facultatifs, signales).
--      Ce qui manque est LISTE, jamais invente. Seul ajustement : le Shutter du pilote est en position FERMEE (devant la vitre, y 18,04) ; il est remonte en position OUVERTE
--      (au-dessus de la vitre) comme pour la zone 3 (map013_02, l'attend StoreHeistService) : RELEVER_RIDEAU = true, attribut Map024_RideauDelta sur le Shutter.
--   5. WitnessPaths : un dossier Map/Zone_4/WitnessPaths, une piece invisible « Ancre » avec 6 Attachments WitnessPath_01..06, boucle sur les deux trottoirs (z = +-92),
--      centree sur la moyenne des vitres, demi-longueur 70. Sol verifie sous chaque point, obstacles solides signales.
--   6. TruckSpawn : tag + Zone = 4 sur Trajets/TruckSpawn_Repere du pilote ; s'il manque, copie de celui de la zone 3 au centre des magasins.
--   7. NightPatrol : compte les points tagues NightPatrol avec Zone = 4 dans tout le Workspace (les Greybox/Corridor/Zone_4/NightPatrol_Z4_A et _B de MAP-012 y sont) ; s'il y en a
--      moins de 2, cree les manquants au quart (x 1110,5) et aux trois quarts (x 1335,5) de la zone, z = 0, sur le modele d'un point existant, dans Map/Zone_4/Rondes_Nuit.
--      Les 12 pieces « NightPatrol_A_Sud_NN / B_Nord_NN » de Trajets du pilote sont des reperes de trajet non tagues : laissees telles quelles (le code lit le tag, pas le nom).
--      ZoneGate_4 : seulement controle (tag, Zone = 4, x 998).
--   8. CONTROLES (lecture seule, aussi en DRY_RUN) : RIEN DEVANT LES VITRES (2 x 1 050 rayons de la rue vers chaque vitre, 0 arrete attendu ; plus les pieces du decor dans les
--      12 studs devant chaque vitre : 0 attendu), lumieres (8 attendues : 6 + 2 torches du Mammouth), scripts et Highlight (0), nombre de pieces, murs de Bounds_Invisible qui
--      barrent l'entree de la zone, pieces de Skyline et de Map/Zone_3 qui debordent sur x 998 a 1448.
--   9. ContractChecker (require(...).Start(), lu par LogService) a la fin de l'ecriture (CHECKER_EN_DRY = true pour le lancer aussi en DRY_RUN).
--
-- BOUNDS_INVISIBLE : le script ne le touche pas. Il prolonge sur la zone 4 en RELANCANT tools/clement/map/bounds_invisible.luau (DRY_RUN, lire, puis DRY_RUN = false) APRES le
--   portage : ce script mesure les bords au lancement, sauvegarde ServerStorage/MapBackups/<date>_bounds_invisible et refait Map/Bounds_Invisible. Le mur actuel de la fin de
--   map (Bnd_Zone_4_Xp_95, x 1003, 6 de large, 670 de long) BARRE l'entree de la zone 4 : il est signale plus bas et disparait a la relance. Le bout de zone (x 1448, devant
--   ZoneGate_5) sortira en « A DECIDER » : normal tant que la zone 5 n'est pas portee.
--
-- MODE = "RESTAURER" : remet Map/Zone_4 (attribut Map024) en Workspace/_PROTO_ZONE4_PREHISTOIRE (nom d'origine), reprend les noms GAB_*, retire tag NPCStore et attribut Zone des
--   magasins, remet le Shutter en position fermee, retire le tag TruckSpawn pose par ce script et range les ajouts (WitnessPaths, NightPatrol crees, TruckSpawn copie) dans la
--   sauvegarde (rien n'est detruit), annule le decalage. La sauvegarde est marquee Restaure.
--
-- INTERDITS RESPECTES : aucun Script, aucun Highlight, jamais Lighting ni Terrain ni les 4 dossiers d'Ironix ni les _BENCH_*. Ne touche que le pilote zone 4 et ce qu'il cree.
local MODE = "PORTER"                 -- "PORTER" ou "RESTAURER"
local DRY_RUN = true
local CHECKER_EN_DRY = false
local RELEVER_RIDEAU = true
local DATE = "2026-12-10"
local STEP = "map024"
local DEV_PLACE_ID = 131580149465482
local PILOTE = "_PROTO_ZONE4_PREHISTOIRE"
local ZONE = 4
local X_DEBUT, LONGUEUR = 998, 450
local STORES = {
	{ cherche = { "GAB_Magasin_Nord", "STORE_Z4_MammothMart" }, nom = "STORE_Z4_MammothMart", cote = "Nord" },
	{ cherche = { "GAB_Magasin_Sud", "STORE_Z4_RexCo" }, nom = "STORE_Z4_RexCo", cote = "Sud" },
}
local SIDEWALK_Z, SPAN = 92, 70       -- trottoirs : chaussee de 128 (demi-largeur 64), facades a 120 (comme map013_03)
local VITRE_L, VITRE_H, TOL = 77, 34, 0.5
local DEVANT_LIBRE = 12                -- studs libres devant chaque vitre
local NU, NV = 25, 14                  -- grille de points visee sur chaque vitre (350) ; 3 origines dans la rue = 1 050 rayons par vitre
local LUMIERES_ATTENDUES = 8
local SLOT_HAUT_MAX = 8                -- un colis a 8 studs au plus au-dessus du sol (L-671)
local WATCH_TAGS = { "NPCStore", "ZoneGate", "NightPatrol", "TruckSpawn" }
local NOMS_CONTRAT = { Window = true, WindowFractured = true, Shutter = true, Door = true, Bounds = true, GuardSpawn = true, SignPart = true, InfoPoint = true, ReqSignPoint = true }

local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
local function f(n) return n and ("%.2f"):format(n) or "-" end
if game.PlaceId ~= DEV_PLACE_ID then
	note(("[MAP024] ARRET : ce n'est pas le DEV (PlaceId %d au lieu de %d), rien n'a ete touche."):format(game.PlaceId, DEV_PLACE_ID))
	return fin()
end
local RunService = game:GetService("RunService")
if RunService:IsRunning() then
	note("[MAP024] ARRET : Play en cours. Le script ne tourne qu'en Edit.")
	return fin()
end
local SS = game:GetService("ServerStorage")
local CS = game:GetService("ChangeHistoryService")
local Tags = game:GetService("CollectionService")
local LogService = game:GetService("LogService")
local ServerScriptService = game:GetService("ServerScriptService")
local map = workspace:FindFirstChild("Map")
if not map then note("[MAP024] ARRET : Workspace/Map est absent."); return fin() end
note(("[MAP024] %s %s : zone %d Prehistoire -> Workspace/Map/Zone_%d"):format(MODE, DRY_RUN and "DRY_RUN (rien n'est ecrit)" or "ECRITURE", ZONE, ZONE))

local problemes, alertes = 0, 0
local function bad(s) problemes += 1; note("  ! " .. s) end
local function warn_(s) alertes += 1; note("  ~ " .. s) end

local function aabb(p)
	local c, s = p.CFrame, p.Size
	local r, u, l = c.RightVector, c.UpVector, c.LookVector
	local hx = (math.abs(r.X) * s.X + math.abs(u.X) * s.Y + math.abs(l.X) * s.Z) / 2
	local hy = (math.abs(r.Y) * s.X + math.abs(u.Y) * s.Y + math.abs(l.Y) * s.Z) / 2
	local hz = (math.abs(r.Z) * s.X + math.abs(u.Z) * s.Y + math.abs(l.Z) * s.Z) / 2
	local q = c.Position
	return q.X - hx, q.X + hx, q.Y - hy, q.Y + hy, q.Z - hz, q.Z + hz
end
local function shiftTree(inst, v)
	for _, c in inst:GetChildren() do
		if c:IsA("Model") then c:PivotTo(c:GetPivot() + v)
		elseif c:IsA("BasePart") then c.CFrame = c.CFrame + v
		elseif c:IsA("Folder") then shiftTree(c, v) end
	end
end
local function backupsFolder()
	local mb = SS:FindFirstChild("MapBackups")
	if not mb then mb = Instance.new("Folder"); mb.Name = "MapBackups"; mb.Parent = SS end
	return mb
end
local function trouveStore(root, def)
	for _, nm in def.cherche do
		local s = root:FindFirstChild(nm, true)
		if s and s:IsA("Model") then return s end
	end
	return nil
end

-- =====================================================================================================================================================================
-- MODE RESTAURER
-- =====================================================================================================================================================================
if MODE == "RESTAURER" then
	local zr = map:FindFirstChild("Zone_" .. ZONE)
	if not (zr and zr:GetAttribute("Map024") == true) then
		note("ARRET : Workspace/Map/Zone_4 absent ou pas porte par MAP-024 (attribut Map024). Rien a restaurer.")
		return fin()
	end
	local origName = zr:GetAttribute("OrigName") or PILOTE
	if workspace:FindFirstChild(origName) then note("ARRET : Workspace/" .. origName .. " existe deja.") return fin() end
	local bk
	local mbk = SS:FindFirstChild("MapBackups")
	if mbk then
		for _, c in mbk:GetChildren() do
			if string.find(c.Name, "_map024_zone4", 1, true) and (not bk or c.Name > bk.Name) then bk = c end
		end
	end
	if not bk then note("ARRET : aucune sauvegarde *_map024_zone4 dans ServerStorage/MapBackups (les ajouts ne pourraient pas etre ranges).") return fin() end
	note(("sauvegarde : %s"):format(bk:GetFullName()))
	local stores, ajouts = {}, {}
	for _, d in zr:GetDescendants() do
		if d:GetAttribute("OrigName") and Tags:HasTag(d, "NPCStore") then stores[#stores + 1] = d end
		if d:GetAttribute("Map024") == true then ajouts[#ajouts + 1] = d end
	end
	note(("%d magasin(s) a remettre, %d ajout(s) a ranger, decalage Dx = %s."):format(#stores, #ajouts, tostring(zr:GetAttribute("Dx"))))
	if DRY_RUN then note("[dry] rien n'est ecrit. Mettre DRY_RUN = false pour restaurer.") return fin() end
	CS:SetWaypoint("MAP024 restaurer avant")
	local rangement = bk:FindFirstChild("Ajouts_retires")
	if not rangement then rangement = Instance.new("Folder"); rangement.Name = "Ajouts_retires"; rangement.Parent = bk end
	for _, a in ajouts do
		if a ~= zr and a.Parent then
			if a:GetAttribute("Map024_TruckTag") then
				Tags:RemoveTag(a, "TruckSpawn"); a:SetAttribute("Zone", nil); a:SetAttribute("Map024_TruckTag", nil); a:SetAttribute("Map024", nil)
			else
				for _, t in Tags:GetTags(a) do Tags:RemoveTag(a, t) end
				a:SetAttribute("OrigParent", a.Parent:GetFullName())
				a.Parent = rangement
			end
		end
	end
	for _, s in stores do
		Tags:RemoveTag(s, "NPCStore")
		s:SetAttribute("Zone", nil)
		local sh = s:FindFirstChild("Shutter", true)
		local dlt = sh and sh:GetAttribute("Map024_RideauDelta")
		if sh and dlt then
			if sh:IsA("BasePart") then sh.CFrame = sh.CFrame - Vector3.new(0, dlt, 0) elseif sh:IsA("Model") then sh:PivotTo(sh:GetPivot() - Vector3.new(0, dlt, 0)) end
			sh:SetAttribute("Map024_RideauDelta", nil)
		end
		s.Name = s:GetAttribute("OrigName")
		s:SetAttribute("OrigName", nil)
		s:SetAttribute("OrigCFrame", nil)
	end
	local dx = zr:GetAttribute("Dx")
	if type(dx) == "number" and math.abs(dx) > 0.05 then shiftTree(zr, Vector3.new(-dx, 0, 0)) end
	zr.Name = origName
	zr.Parent = workspace
	for _, a in { "Map024", "OrigName", "OrigParent", "OrigCFrame", "Dx" } do zr:SetAttribute(a, nil) end
	bk:SetAttribute("Restaure", true)
	CS:SetWaypoint("MAP024 restaurer apres")
	note(("restaure : Workspace/%s, magasins renommes, tags retires, ajouts ranges dans %s/Ajouts_retires."):format(origName, bk.Name))
	return fin()
end

-- =====================================================================================================================================================================
-- MODE PORTER : 1. etat des lieux
-- =====================================================================================================================================================================
local pilote = workspace:FindFirstChild(PILOTE)
local porte = map:FindFirstChild("Zone_" .. ZONE)
local root
if porte and pilote then
	note(("ARRET : Map/Zone_%d ET %s existent tous les deux : a arbitrer, rien n'est fait."):format(ZONE, PILOTE))
	return fin()
elseif porte then
	root = porte
	note(("zone %d deja portee (Map/Zone_%d) : on ne verifie et ne complete que les magasins et les ajouts."):format(ZONE, ZONE))
elseif pilote then
	root = pilote
else
	note(("ARRET : ni %s ni Map/Zone_%d."):format(PILOTE, ZONE))
	return fin()
end
local dejaPorte = porte ~= nil

local stores = {}
for _, def in STORES do
	local st = trouveStore(root, def)
	if st then stores[#stores + 1] = { def = def, inst = st } else bad(("magasin %s (%s) introuvable dans %s."):format(def.nom, def.cherche[1], root.Name)) end
end
if #stores < 2 then note("ARRET : il faut les 2 magasins.") return fin() end

-- 1b. garde : le Nord est le Mammouth v11
local nord = stores[1].inst
local mail = nord:FindFirstChild("Maillages")
local nMammoth = 0
for _, d in nord:GetDescendants() do
	if d:IsA("MeshPart") and string.sub(d.Name, 1, 14) == "ENV_Z4_Mammoth" then nMammoth += 1 end
end
local versionOk = mail ~= nil and mail:GetAttribute("Version") == "v11"
if not (versionOk or nMammoth >= 20) then
	note(("ARRET : le Nord (%s) n'est pas le MAMMOUTH v11 : dossier Maillages %s, attribut Version = %s, %d maillages ENV_Z4_Mammoth_* (20 attendus). Lancer zone4_14_mammouth_v11.luau d'abord. Rien n'a ete touche."):format(
		nord.Name, mail and "present" or "absent", tostring(mail and mail:GetAttribute("Version")), nMammoth))
	return fin()
end
note(("garde : Nord = Mammouth v11 (Version = %s, %d maillages ENV_Z4_Mammoth_*)."):format(tostring(mail and mail:GetAttribute("Version")), nMammoth))
local sud = stores[2].inst
local nRex = 0
for _, d in sud:GetDescendants() do
	if d:IsA("MeshPart") and string.sub(d.Name, 1, 11) == "ENV_Z4_Rex_" then nRex += 1 end
end
if nRex < 10 then warn_(("le Sud n'a que %d maillages ENV_Z4_Rex_* (Rex v17b : 14 attendus) : zone4_13 pas passe ?"):format(nRex)) else note(("garde : Sud = Rex v17b (%d maillages ENV_Z4_Rex_*)."):format(nRex)) end

-- 1c. inventaire
local nParts, nScripts, nHL, nMesh, nSous = 0, 0, 0, 0, 0
local lumieres, parClasseLum = 0, {}
local dessous = {}
local balises = {}
for _, d in root:GetDescendants() do
	if d:IsA("BasePart") then nParts += 1; if d:IsA("MeshPart") then nMesh += 1 end end
	if d:IsA("LuaSourceContainer") then nScripts += 1 end
	if d:IsA("Highlight") then nHL += 1 end
	if d:IsA("PointLight") or d:IsA("SpotLight") or d:IsA("SurfaceLight") then
		lumieres += 1
		parClasseLum[d.ClassName] = (parClasseLum[d.ClassName] or 0) + 1
	end
	if string.sub(d.Name, 1, 1) == "_" then nSous += 1; dessous[#dessous + 1] = d:GetFullName() end
	for _, tg in WATCH_TAGS do
		if Tags:HasTag(d, tg) then balises[tg] = (balises[tg] or 0) + 1 end
	end
end
note(("inventaire de %s : %d pieces (dont %d maillages), %d script(s), %d Highlight, %d element(s) en « _ »."):format(root.Name, nParts, nMesh, nScripts, nHL, nSous))
if nScripts > 0 then bad(("%d script(s) dans la zone (interdit dans le decor sauf FX_ visuel)."):format(nScripts)) end
if nHL > 0 then bad(("%d Highlight dans la zone (interdit)."):format(nHL)) end
for i = 1, math.min(#dessous, 6) do note("  element en « _ » : " .. dessous[i]) end
for tg, c in balises do note(("  tag %s deja pose dans la zone : %d"):format(tg, c)) end
local classes = {}
for k, v in parClasseLum do classes[#classes + 1] = ("%s %d"):format(k, v) end
table.sort(classes)
if lumieres == LUMIERES_ATTENDUES then
	note(("lumieres : %d (attendu %d : 6 + 2 torches du Mammouth) [%s]"):format(lumieres, LUMIERES_ATTENDUES, table.concat(classes, ", ")))
else
	warn_(("lumieres : %d au lieu de %d attendues [%s]. A comprendre avant la sortie (budget et ambiance)."):format(lumieres, LUMIERES_ATTENDUES, table.concat(classes, ", ")))
end

-- 1d. placement
local sol = root:FindFirstChild("Sol")
local minX, maxX = math.huge, -math.huge
if sol then
	for _, p in sol:GetDescendants() do
		if p:IsA("BasePart") then
			local x0, x1 = aabb(p)
			minX, maxX = math.min(minX, x0), math.max(maxX, x1)
		end
	end
end
if minX == math.huge then note("ARRET : pas de dalle dans Sol : debut de zone non mesure.") return fin() end
local dx = X_DEBUT - minX
note(("placement : dalles de Sol x %s a %s (longueur %s, attendu %d a %d = %d) ; decalage a appliquer %s."):format(f(minX), f(maxX), f(maxX - minX), X_DEBUT, X_DEBUT + LONGUEUR, LONGUEUR, f(dx)))
if math.abs(dx) > 40 then note("ARRET : decalage de plus de 40 studs, il y a une erreur de repere.") return fin() end
if math.abs((maxX - minX) - LONGUEUR) > 1 then warn_(("longueur de la zone %s au lieu de %d."):format(f(maxX - minX), LONGUEUR)) end
local z3 = map:FindFirstChild("Zone_3")
local z3sol = z3 and z3:FindFirstChild("Sol")
if z3sol then
	local m3 = -math.huge
	for _, p in z3sol:GetDescendants() do if p:IsA("BasePart") then local _, x1 = aabb(p); m3 = math.max(m3, x1) end end
	note(("jonction avec la zone 3 : fin du sol de Map/Zone_3/Sol a x %s (debut de la zone 4 a %s) : %s."):format(f(m3), f(minX + dx), math.abs(m3 - (minX + dx)) <= 0.5 and "joint propre" or "A REGARDER (ecart " .. f(m3 - (minX + dx)) .. ")"))
end
if math.abs(dx) > 0.05 then warn_(("le pilote n'est pas au repere final : decalage de %s a appliquer."):format(f(dx))) end

-- =====================================================================================================================================================================
-- 2. contrat des magasins (recursif)
-- =====================================================================================================================================================================
local function indexe(st)
	local idx = {}
	for _, d in st:GetDescendants() do
		local l = idx[d.Name]
		if not l then l = {}; idx[d.Name] = l end
		l[#l + 1] = d
	end
	return idx
end
local function aAncetreSous(st, d)
	local a = d.Parent
	while a and a ~= st do
		if string.sub(a.Name, 1, 1) == "_" and a.Name ~= "_ShelfSlots" then return a.Name end
		a = a.Parent
	end
	return nil
end
local function boxY(inst)
	if inst:IsA("BasePart") then local _, _, y0, y1 = aabb(inst); return y0, y1 end
	local cf, size = inst:GetBoundingBox()
	return cf.Position.Y - size.Y / 2, cf.Position.Y + size.Y / 2
end
local function controle(st, label, apres)
	note(("contrat %s :"):format(label))
	local idx = indexe(st)
	local manque, doublons, soulignes, facultatifs = {}, {}, {}, {}
	local function unique(nom, classe, obligatoire)
		local l = idx[nom]
		if not l or #l == 0 then
			if obligatoire then manque[#manque + 1] = nom else facultatifs[#facultatifs + 1] = nom end
			return nil
		end
		if #l > 1 then doublons[#doublons + 1] = ("%s x%d"):format(nom, #l) end
		local d = l[1]
		if classe and not d:IsA(classe) then manque[#manque + 1] = ("%s (classe %s au lieu de %s)"):format(nom, d.ClassName, classe) end
		local sous = aAncetreSous(st, d)
		if sous then soulignes[#soulignes + 1] = ("%s sous %s"):format(nom, sous) end
		return d
	end
	local win = unique("Window", "BasePart", true)
	local wf = unique("WindowFractured", "Model", true)
	local shutter = unique("Shutter", "PVInstance", true)
	unique("Door", "PVInstance", true)
	local bounds = unique("Bounds", "BasePart", true)
	local guard = unique("GuardSpawn", "Attachment", true)
	unique("SignPart", "PVInstance", true)
	unique("InfoPoint", "Attachment", false)
	unique("ReqSignPoint", "Attachment", false)
	unique("Ceiling", nil, false)
	unique("CeilingFractured", "Model", false)
	local slots = {}
	for i = 1, 10 do slots[i] = unique(("ShelfSlot_%02d"):format(i), "Attachment", true) end
	local shards = 0
	if wf then
		for _, c in wf:GetChildren() do if string.match(c.Name, "^Shard_%d%d$") then shards += 1 end end
		if shards < 30 then manque[#manque + 1] = ("WindowFractured : %d morceaux au lieu de 30 a 40"):format(shards)
		elseif shards > 40 then warn_(label .. (" : WindowFractured a %d morceaux (40 au plus)."):format(shards)) end
	end
	if bounds and bounds.Transparency < 0.99 then manque[#manque + 1] = "Bounds pas invisible (Transparency < 1)" end
	-- vitre : taille, centrage
	local floor = (idx["Floor"] and idx["Floor"][1]) or nil
	if win then
		local x0, x1, y0, y1 = aabb(win)
		local wl, wh = x1 - x0, y1 - y0
		local okT = math.abs(wl - VITRE_L) <= TOL and math.abs(wh - VITRE_H) <= TOL
		note(("   Window : %s x %s (reference %d x %d) : %s ; centre x %s"):format(f(wl), f(wh), VITRE_L, VITRE_H, okT and "OK" or "ECART", f(win.Position.X)))
		if not okT then warn_(label .. (" : vitre %s x %s au lieu de %d x %d."):format(f(wl), f(wh), VITRE_L, VITRE_H)) end
		if floor and floor:IsA("BasePart") and math.abs(floor.Position.X - win.Position.X) > TOL then
			warn_(label .. (" : vitre decentree de %s par rapport a Floor."):format(f(win.Position.X - floor.Position.X)))
		end
	end
	-- rideau en position ouverte
	if win and shutter then
		local _, winTop = boxY(win)
		local shBot, shTop = boxY(shutter)
		local ouvert = shBot >= winTop - 1
		note(("   Shutter : bas %s / haut %s, haut de la vitre %s : %s"):format(f(shBot), f(shTop), f(winTop), ouvert and "OUVERT (ok)" or "FERME (devant la vitre)"))
		if not ouvert then
			if RELEVER_RIDEAU and not apres then
				note(("   ~ le Shutter sera remonte de %s (position ouverte, comme la zone 3)"):format(f(winTop - shBot)))
			else
				warn_(label .. " : Shutter en position fermee (StoreHeistService l'attend ouvert, au-dessus de la vitre).")
			end
		end
	end
	-- colis : hauteur et place
	if floor and floor:IsA("BasePart") then
		local _, _, _, fy1 = aabb(floor)
		local hauts, vides = {}, 0
		for i = 1, 10 do
			local a = slots[i]
			if a then
				local h = a.WorldPosition.Y - fy1
				if h > SLOT_HAUT_MAX or h < -0.5 then hauts[#hauts + 1] = ("%02d (%s)"):format(i, f(h)) end
			else vides += 1 end
		end
		if #hauts > 0 then warn_(label .. (" : ShelfSlot hors de portee (plus de %d au-dessus du sol, ou sous le sol) : %s"):format(SLOT_HAUT_MAX, table.concat(hauts, ", "))) end
	end
	if guard and bounds then
		local p = guard.WorldPosition
		local x0, x1, y0, y1, z0, z1 = aabb(bounds)
		local dedans = p.X >= x0 - 0.5 and p.X <= x1 + 0.5 and p.Z >= z0 - 0.5 and p.Z <= z1 + 0.5
		if not dedans then warn_(label .. (" : GuardSpawn en (%s ; %s) hors de Bounds."):format(f(p.X), f(p.Z))) end
	end
	if #manque > 0 then bad(label .. " : MANQUE " .. table.concat(manque, ", ")) end
	if #doublons > 0 then bad(label .. " : noms en double (le code veut un nom unique) : " .. table.concat(doublons, ", ")) end
	if #soulignes > 0 then bad(label .. " : sous un ancetre en « _ », invisible pour le code : " .. table.concat(soulignes, ", ")) end
	if #facultatifs > 0 then warn_(label .. " : facultatifs absents : " .. table.concat(facultatifs, ", ")) end
	if #manque == 0 and #doublons == 0 and #soulignes == 0 then note(("   contrat %s : COMPLET (10 ShelfSlot, GuardSpawn, %d morceaux de vitre)"):format(label, shards)) end
	if apres then
		local tagOk = Tags:HasTag(st, "NPCStore") and st:GetAttribute("Zone") == ZONE
		if not tagOk then bad(label .. " : tag NPCStore ou attribut Zone = 4 manquant.") end
	end
end
for _, s in stores do controle(s.inst, s.def.nom, false) end

-- =====================================================================================================================================================================
-- 3. controles de lecture : rien devant les vitres
-- =====================================================================================================================================================================
local function devantVitres()
	note("RIEN DEVANT LES VITRES :")
	local totalRayons, totalArretes, totalDecor = 0, 0, 0
	for _, s in stores do
		local st = s.inst
		local win = st:FindFirstChild("Window", true)
		if not (win and win:IsA("BasePart")) then continue end
		local x0, x1, y0, y1, z0, z1 = aabb(win)
		local sg = win.Position.Z >= 0 and 1 or -1
		local demi = (z1 - z0) / 2
		local zT = win.Position.Z - sg * (demi + 0.3)
		local excl = {}
		for _, nm in { "Window", "WindowFractured", "Shutter", "Bounds" } do
			for _, d in st:GetDescendants() do if d.Name == nm then excl[#excl + 1] = d end end
		end
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.RespectCanCollide = false
		local rayons, arretes = 0, 0
		local stoppeurs = {}
		local invisibles = {}
		for i = 0, NU - 1 do
			local tx = x0 + 0.6 + (x1 - x0 - 1.2) * i / (NU - 1)
			for j = 0, NV - 1 do
				local ty = y0 + 0.8 + (y1 - y0 - 1.6) * j / (NV - 1)
				local cible = Vector3.new(tx, ty, zT)
				for _, ox in { -40, 0, 40 } do
					rayons += 1
					local o = Vector3.new(tx + ox, 4, 0)
					local list = table.clone(excl)
					local touche = nil
					for _ = 1, 8 do
						params.FilterDescendantsInstances = list
						local r = workspace:Raycast(o, cible - o, params)
						if not r then break end
						if r.Instance.Transparency >= 0.95 then
							list[#list + 1] = r.Instance
							invisibles[r.Instance] = true
						else
							touche = r.Instance
							break
						end
					end
					if touche then
						arretes += 1
						local k = touche:GetFullName()
						stoppeurs[k] = (stoppeurs[k] or 0) + 1
					end
				end
			end
		end
		local nInv = 0
		for _ in invisibles do nInv += 1 end
		totalRayons += rayons
		totalArretes += arretes
		note(("   %s : %d rayons de la rue (z = 0) vers la vitre, %d arrete(s) ; %d piece(s) invisible(s) traversee(s) (Transparency >= 0,95)"):format(s.def.nom, rayons, arretes, nInv))
		local k = 0
		for nom, c in stoppeurs do
			k += 1
			if k <= 6 then note(("      arrete par %s : %d rayon(s)"):format(nom, c)) end
		end
		-- volume des 12 studs devant la vitre : pieces du decor (hors magasin) et du magasin (information)
		local zA, zB = win.Position.Z - sg * demi, win.Position.Z - sg * (demi + DEVANT_LIBRE)
		local zMin, zMax = math.min(zA, zB), math.max(zA, zB)
		local decor, propre = {}, {}
		for _, p in root:GetDescendants() do
			if p:IsA("BasePart") and p.Transparency < 0.95 then
				local a0, a1, b0, b1, c0, c1 = aabb(p)
				local d = math.min(a1, x1) - math.max(a0, x0)
				local e = math.min(b1, y1) - math.max(b0, y0)
				local g = math.min(c1, zMax) - math.max(c0, zMin)
				if d > 0.05 and e > 0.05 and g > 0.05 then
					if p:IsDescendantOf(st) then propre[#propre + 1] = p.Name else decor[#decor + 1] = p:GetFullName() end
				end
			end
		end
		totalDecor += #decor
		note(("   %s : %d piece(s) du DECOR dans les %d studs devant la vitre (0 attendu) ; %d piece(s) du magasin lui-meme (maillages du Rex/Mammouth : boites en CanQuery faux, leurs triangles sont verifies par zone4_13 / zone4_14 6b et 6c)"):format(s.def.nom, #decor, DEVANT_LIBRE, #propre))
		for i = 1, math.min(#decor, 8) do note("      decor devant la vitre : " .. decor[i]) end
	end
	if totalArretes > 0 then bad(("%d rayon(s) arrete(s) devant les vitres sur %d."):format(totalArretes, totalRayons)) end
	if totalDecor > 0 then bad(("%d piece(s) de decor dans les 12 studs devant une vitre."):format(totalDecor)) end
	note(("   total : %d rayons, %d arrete(s) ; %d piece(s) de decor devant une vitre"):format(totalRayons, totalArretes, totalDecor))
end
devantVitres()

-- =====================================================================================================================================================================
-- 4. reperes lus par le code : ZoneGate, NightPatrol, TruckSpawn, WitnessPaths (releve)
-- =====================================================================================================================================================================
local gates = {}
for _, g in Tags:GetTagged("ZoneGate") do
	if g:IsDescendantOf(workspace) and g:GetAttribute("Zone") == ZONE then gates[#gates + 1] = g end
end
for _, g in gates do
	local cx = g:IsA("Model") and g:GetBoundingBox().Position.X or g.Position.X
	note(("ZoneGate zone 4 : %s, x %s %s"):format(g:GetFullName(), f(cx), math.abs(cx - X_DEBUT) <= 2 and "(ok, 998)" or "(ECART avec 998)"))
	if math.abs(cx - X_DEBUT) > 2 then warn_("ZoneGate_4 pas a x 998.") end
end
if #gates == 0 then bad("aucun ZoneGate taggue de zone 4 (tag ZoneGate + Zone = 4).") end
if #gates > 1 then warn_(("%d ZoneGate de zone 4 : un seul attendu."):format(#gates)) end

local nuits = {}
for _, p in Tags:GetTagged("NightPatrol") do
	if p:IsDescendantOf(workspace) and p:GetAttribute("Zone") == ZONE then nuits[#nuits + 1] = p end
end
table.sort(nuits, function(a, b) return a.Position.X < b.Position.X end)
for _, p in nuits do note(("NightPatrol zone 4 existant : %s, x %s, z %s"):format(p:GetFullName(), f(p.Position.X), f(p.Position.Z))) end
local quart, troisQuarts = X_DEBUT + LONGUEUR * 0.25, X_DEBUT + LONGUEUR * 0.75
local nuitsACreer = {}
if #nuits >= 2 then
	note(("NightPatrol : %d deja presents (2 attendus, au quart x %s et aux trois quarts x %s) : rien a creer."):format(#nuits, f(quart), f(troisQuarts)))
else
	for i, x in { quart, troisQuarts } do
		local prisX = false
		for _, p in nuits do if math.abs(p.Position.X - x) < 30 then prisX = true end end
		if not prisX then nuitsACreer[#nuitsACreer + 1] = { x = x, nom = i == 1 and "NightPatrol_Z4_A" or "NightPatrol_Z4_B" } end
	end
	note(("NightPatrol : %d present(s) sur 2 : a creer %d (%s)."):format(#nuits, #nuitsACreer, table.concat((function() local t = {} for _, n in nuitsACreer do t[#t + 1] = n.nom .. " x " .. f(n.x) end return t end)(), ", ")))
end
local gabaritNuit
if #nuitsACreer > 0 then
	for _, p in Tags:GetTagged("NightPatrol") do
		if p:IsA("BasePart") and p:IsDescendantOf(workspace) and p:GetAttribute("Zone") ~= ZONE then gabaritNuit = gabaritNuit or p end
	end
	if not gabaritNuit then bad("aucun NightPatrol existant pour servir de modele.") end
end
local piloteNightMarks = 0
local trajets = root:FindFirstChild("Trajets")
if trajets then
	for _, p in trajets:GetChildren() do
		if string.sub(p.Name, 1, 11) == "NightPatrol" and not Tags:HasTag(p, "NightPatrol") then piloteNightMarks += 1 end
	end
end
if piloteNightMarks > 0 then note(("Trajets : %d repere(s) « NightPatrol_* » non tagues (trajets du pilote, laisses tels quels : le code lit le tag)."):format(piloteNightMarks)) end

local camionDeja = false
for _, t in Tags:GetTagged("TruckSpawn") do
	if t:IsDescendantOf(workspace) and t:GetAttribute("Zone") == ZONE then camionDeja = true; note("TruckSpawn zone 4 deja pose : " .. t:GetFullName()) end
end
local repereCamion = root:FindFirstChild("TruckSpawn_Repere", true)
if not camionDeja then
	if repereCamion then note(("TruckSpawn : repere existant %s -> tag + Zone = 4."):format(repereCamion:GetFullName()))
	else note("TruckSpawn : aucun repere dans le pilote : copie de celui de la zone 3.") end
end
local dejaWitness = root:FindFirstChild("WitnessPaths") ~= nil
local xSum, xN = 0, 0
for _, s in stores do
	local w = s.inst:FindFirstChild("Window", true)
	if w and w:IsA("BasePart") then xSum += w.Position.X; xN += 1 end
end
if xN == 0 then note("ARRET : aucune vitre pour centrer les temoins.") return fin() end
local xc = xSum / xN
note(("WitnessPaths : %s ; centre des magasins x %s, boucle x %s a %s, trottoirs z = +-%d."):format(dejaWitness and "deja present, laisse tel quel" or "a creer (6 points)", f(xc), f(xc - SPAN), f(xc + SPAN), SIDEWALK_Z))
local ptsTemoins = {
	Vector3.new(xc - SPAN, 3, SIDEWALK_Z), Vector3.new(xc, 3, SIDEWALK_Z), Vector3.new(xc + SPAN, 3, SIDEWALK_Z),
	Vector3.new(xc + SPAN, 3, -SIDEWALK_Z), Vector3.new(xc, 3, -SIDEWALK_Z), Vector3.new(xc - SPAN, 3, -SIDEWALK_Z),
}
do
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Include
	rp.FilterDescendantsInstances = { root }
	local op = OverlapParams.new()
	op.FilterType = Enum.RaycastFilterType.Include
	op.FilterDescendantsInstances = { root }
	for i, p in ptsTemoins do
		local r = workspace:Raycast(Vector3.new(p.X, 40, p.Z), Vector3.new(0, -80, 0), rp)
		local solOk = r and r.Position.Y > -1 and r.Position.Y < 2
		local gens = {}
		for _, o in workspace:GetPartBoundsInRadius(p + Vector3.new(0, 1.5, 0), 2.5, op) do
			if o.CanCollide and o.Transparency < 0.95 and not o:IsDescendantOf(sol) then gens[#gens + 1] = o.Name end
		end
		if not solOk then warn_(("point de temoin %d (%s ; %s) : pas de sol a y 0 sous le point."):format(i, f(p.X), f(p.Z))) end
		if #gens > 0 then warn_(("point de temoin %d (%s ; %s) : %d piece(s) solide(s) a moins de 2,5 : %s."):format(i, f(p.X), f(p.Z), #gens, table.concat(gens, ", ", 1, math.min(#gens, 4)))) end
	end
end

-- 4b. Bounds_Invisible, Skyline, debordements de la zone 3 (information)
local bi = map:FindFirstChild("Bounds_Invisible")
if bi then
	local barre = {}
	for _, p in bi:GetDescendants() do
		if p:IsA("BasePart") then
			local a0, a1, _, _, c0, c1 = aabb(p)
			if a0 < X_DEBUT + 15 and a1 > X_DEBUT - 15 and (c1 - c0) > 200 then barre[#barre + 1] = ("%s (x %s a %s, z %s a %s)"):format(p:GetFullName(), f(a0), f(a1), f(c0), f(c1)) end
		end
	end
	if #barre > 0 then
		warn_(("Bounds_Invisible : %d mur(s) barrent l'entree de la zone 4 (fin de map d'avant le portage). A relancer apres le portage : tools/clement/map/bounds_invisible.luau."):format(#barre))
		for i = 1, math.min(#barre, 4) do note("      " .. barre[i]) end
	else
		note("Bounds_Invisible : aucun mur ne barre l'entree de la zone 4.")
	end
end
local sky = map:FindFirstChild("Skyline")
if sky then
	local gene = {}
	for _, p in sky:GetDescendants() do
		if p:IsA("BasePart") then
			local a0, a1, _, _, c0, c1 = aabb(p)
			if a1 > X_DEBUT and a0 < X_DEBUT + LONGUEUR and c0 < 350 and c1 > -350 then gene[#gene + 1] = p:GetFullName() end
		end
	end
	if #gene > 0 then warn_(("Skyline : %d piece(s) sur l'emprise de la zone 4 (|z| < 350), a ranger comme en MAP-012 (OrigParent) : %s ..."):format(#gene, gene[1])) else note("Skyline : rien sur l'emprise de la zone 4.") end
end
if z3 then
	local deborde = {}
	for _, p in z3:GetDescendants() do
		if p:IsA("BasePart") then
			local a0, a1 = aabb(p)
			if a1 > X_DEBUT + 0.5 then deborde[#deborde + 1] = ("%s (jusqu'a x %s)"):format(p.Name, f(a1)) end
		end
	end
	if #deborde > 0 then
		note(("Map/Zone_3 : %d piece(s) depassent x 998 (reperes invisibles de MAP-011 ?), a laisser ou ranger : %s"):format(#deborde, table.concat(deborde, ", ", 1, math.min(#deborde, 5))))
	end
end

-- =====================================================================================================================================================================
-- 5. arret ou ecriture
-- =====================================================================================================================================================================
if problemes > 0 then
	note(("ARRET : %d probleme(s) a lever avant d'ecrire."):format(problemes))
	if not DRY_RUN then return fin() end
end
if DRY_RUN then
	if not dejaPorte then
		note(("[dry] sauvegarde MapBackups/%s_map024_zone4, puis %s devient Map/Zone_%d (decalage %s)."):format(DATE, PILOTE, ZONE, f(dx)))
	end
	for _, s in stores do
		note(("[dry] %s -> %s, tag NPCStore, Zone = %d%s"):format(s.inst.Name, s.def.nom, ZONE, s.inst:FindFirstChild("_ShelfSlots", true) and ", _ShelfSlots -> ShelfSlots" or ""))
	end
	if RELEVER_RIDEAU then note("[dry] Shutter remonte en position ouverte s'il est ferme.") end
	if not dejaWitness then note("[dry] WitnessPaths a creer (6 points).") end
	if #nuitsACreer > 0 then note(("[dry] %d NightPatrol a creer."):format(#nuitsACreer)) end
	if CHECKER_EN_DRY then note("(CHECKER_EN_DRY : le ContractChecker tourne ci-dessous, il lit l'etat actuel.)") end
else
	CS:SetWaypoint("MAP024 avant")
	-- sauvegarde
	if not dejaPorte then
		local mb = backupsFolder()
		local base = ("%s_map024_zone4"):format(DATE)
		local nm, k = base, 1
		while mb:FindFirstChild(nm) do k += 1; nm = base .. "_" .. k end
		local bk = Instance.new("Folder")
		bk.Name = nm
		local copie = root:Clone()
		copie.Name = "Pilote_Zone4_copie"
		local nTags = 0
		local tous = copie:GetDescendants()
		tous[#tous + 1] = copie
		for _, d in tous do
			local t = Tags:GetTags(d)
			if #t > 0 then
				d:SetAttribute("TagsSauvegarde", table.concat(t, ","))
				for _, tg in t do Tags:RemoveTag(d, tg) end
				nTags += 1
			end
		end
		copie.Parent = bk
		local mnx, mxx, mnz, mxz, mny, mxy = math.huge, -math.huge, math.huge, -math.huge, math.huge, -math.huge
		for _, p in root:GetDescendants() do
			if p:IsA("BasePart") then
				local a0, a1, b0, b1, c0, c1 = aabb(p)
				mnx, mxx, mny, mxy, mnz, mxz = math.min(mnx, a0), math.max(mxx, a1), math.min(mny, b0), math.max(mxy, b1), math.min(mnz, c0), math.max(mxz, c1)
			end
		end
		bk:SetAttribute("OrigParent", "Workspace")
		bk:SetAttribute("OrigName", root.Name)
		bk:SetAttribute("OrigCFrame", CFrame.new((mnx + mxx) / 2, (mny + mxy) / 2, (mnz + mxz) / 2))
		bk:SetAttribute("Dx", dx)
		bk:SetAttribute("Etape", STEP)
		bk:SetAttribute("Horodatage", os.time())
		bk.Parent = mb
		note(("sauvegarde : %s (%d element(s) avec tags notes dans TagsSauvegarde)."):format(bk:GetFullName(), nTags))
		-- decalage, renommage, deplacement
		if math.abs(dx) > 0.05 then shiftTree(root, Vector3.new(dx, 0, 0)) note(("pilote decale de %s en x."):format(f(dx))) end
		root:SetAttribute("Map024", true)
		root:SetAttribute("OrigParent", "Workspace")
		root:SetAttribute("OrigName", root.Name)
		root:SetAttribute("OrigCFrame", CFrame.new((mnx + mxx) / 2, (mny + mxy) / 2, (mnz + mxz) / 2))
		root:SetAttribute("Dx", math.abs(dx) > 0.05 and dx or 0)
		root.Name = "Zone_" .. ZONE
		root.Parent = map
		note(("%s devient Workspace/Map/%s."):format(PILOTE, root.Name))
	end
	-- magasins
	for _, s in stores do
		local inst = s.inst
		if inst.Name ~= s.def.nom then
			inst:SetAttribute("OrigName", inst.Name)
			inst:SetAttribute("OrigCFrame", inst:GetPivot())
			inst.Name = s.def.nom
		end
		Tags:AddTag(inst, "NPCStore")
		inst:SetAttribute("Zone", ZONE)
		for _, d in inst:GetDescendants() do
			if d.Name == "_ShelfSlots" then d.Name = "ShelfSlots"; note(("  %s : _ShelfSlots renomme en ShelfSlots"):format(s.def.nom)) end
		end
		if RELEVER_RIDEAU then
			local win, sh = inst:FindFirstChild("Window", true), inst:FindFirstChild("Shutter", true)
			if win and sh and not sh:GetAttribute("Map024_RideauDelta") then
				local _, winTop = boxY(win)
				local shBot = boxY(sh)
				if shBot < winTop - 1 then
					local delta = winTop - shBot
					if sh:IsA("BasePart") then sh.CFrame = sh.CFrame + Vector3.new(0, delta, 0) elseif sh:IsA("Model") then sh:PivotTo(sh:GetPivot() + Vector3.new(0, delta, 0)) end
					sh:SetAttribute("Map024_RideauDelta", delta)
					note(("  %s : Shutter remonte de %s (position ouverte)."):format(s.def.nom, f(delta)))
				end
			end
		end
	end
	-- WitnessPaths
	if not dejaWitness then
		local folder = Instance.new("Folder")
		folder.Name = "WitnessPaths"
		folder:SetAttribute("Map024", true)
		local anchor = Instance.new("Part")
		anchor.Name = "Ancre"
		anchor.Anchored, anchor.CanCollide, anchor.CanQuery, anchor.CanTouch, anchor.CastShadow = true, false, false, false, false
		anchor.Transparency = 1
		anchor.Size = Vector3.new(1, 1, 1)
		anchor.CFrame = CFrame.new(xc, 3, 0)
		anchor.Parent = folder
		for i, p in ptsTemoins do
			local a = Instance.new("Attachment")
			a.Name = ("WitnessPath_%02d"):format(i)
			a.Visible = false
			a.Parent = anchor
			a.WorldPosition = p
		end
		folder.Parent = root
		note("  + WitnessPaths : 6 points (WitnessPath_01..06).")
	end
	-- TruckSpawn
	if not camionDeja then
		if repereCamion then
			Tags:AddTag(repereCamion, "TruckSpawn")
			repereCamion:SetAttribute("Zone", ZONE)
			repereCamion:SetAttribute("Map024_TruckTag", true)
			repereCamion:SetAttribute("Map024", true)
			note("  TruckSpawn : tag + Zone = 4 sur " .. repereCamion:GetFullName())
		else
			local ref = z3 and z3:FindFirstChild("TruckSpawn_Repere", true)
			if ref then
				local c2 = ref:Clone()
				c2.Name = "TruckSpawn_Repere"
				c2.CFrame = (ref.CFrame - ref.Position) + Vector3.new(xc, ref.Position.Y, 0)
				Tags:AddTag(c2, "TruckSpawn")
				c2:SetAttribute("Zone", ZONE)
				c2:SetAttribute("Map024", true)
				c2.Parent = root
				note("  + TruckSpawn : repere copie de la zone 3 en x " .. f(xc))
			else bad("TruckSpawn : ni repere dans le pilote ni modele en zone 3.") end
		end
	end
	-- NightPatrol
	if #nuitsACreer > 0 and gabaritNuit then
		local dossier = root:FindFirstChild("Rondes_Nuit")
		if not dossier then dossier = Instance.new("Folder"); dossier.Name = "Rondes_Nuit"; dossier:SetAttribute("Map024", true); dossier.Parent = root end
		for _, n in nuitsACreer do
			local c = gabaritNuit:Clone()
			c.Name = n.nom
			c:SetAttribute("OrigX", nil)
			c:SetAttribute("Map024", true)
			c.CFrame = CFrame.new(n.x, gabaritNuit.Position.Y, 0) * (gabaritNuit.CFrame - gabaritNuit.Position)
			Tags:AddTag(c, "NightPatrol")
			c:SetAttribute("Zone", ZONE)
			c.Parent = dossier
			note(("  + NightPatrol %s en x %s (copie de %s)."):format(n.nom, f(n.x), gabaritNuit.Name))
		end
	end
	CS:SetWaypoint("MAP024 apres")

	-- controle apres ecriture
	note("--- controle apres ecriture ---")
	local nTag, nOk = 0, 0
	for _, inst in Tags:GetTagged("NPCStore") do
		if inst:IsDescendantOf(map) then
			nTag += 1
			if type(inst:GetAttribute("Zone")) == "number" and string.sub(inst.Name, 1, 6) == "STORE_" then nOk += 1 end
		end
	end
	note(("NPCStore dans Map : %d (attendu 8 apres la zone 4 : zones 1 a 4 ; 12 quand les zones 5 et 6 seront portees), avec Zone et nom STORE_ : %d"):format(nTag, nOk))
	if nTag ~= nOk then bad("un NPCStore n'a pas Zone ou un nom STORE_.") end
	for _, s in stores do controle(s.inst, s.def.nom, true) end
	local z4 = 0
	for _, inst in Tags:GetTagged("NPCStore") do if inst:IsDescendantOf(map) and inst:GetAttribute("Zone") == ZONE then z4 += 1 end end
	if z4 ~= 2 then bad(("%d NPCStore de zone 4 au lieu de 2."):format(z4)) end
	local tw = root:FindFirstChild("WitnessPaths")
	local nWp = 0
	if tw then for _, d in tw:GetDescendants() do if d:IsA("Attachment") and string.match(d.Name, "^WitnessPath_%d%d$") then nWp += 1 end end end
	note(("WitnessPaths : %d points (6 attendus)."):format(nWp))
	if nWp < 6 then bad("WitnessPaths incomplet.") end
	local nNuit, nCamion = 0, 0
	for _, p in Tags:GetTagged("NightPatrol") do
		if p:IsDescendantOf(workspace) and p:GetAttribute("Zone") == ZONE then nNuit += 1 end
	end
	for _, t in Tags:GetTagged("TruckSpawn") do
		if t:IsDescendantOf(workspace) and t:GetAttribute("Zone") == ZONE then nCamion += 1 end
	end
	note(("NightPatrol zone 4 apres : %d (2 attendus) ; TruckSpawn zone 4 : %d (1 attendu)."):format(nNuit, nCamion))
	if nNuit < 2 then bad("moins de 2 NightPatrol de zone 4.") end
	if nCamion < 1 then bad("aucun TruckSpawn de zone 4.") end
	devantVitres()
end

-- =====================================================================================================================================================================
-- 6. ContractChecker (lecture seule)
-- =====================================================================================================================================================================
if (not DRY_RUN) or CHECKER_EN_DRY then
	note("--- ContractChecker ---")
	local lignes = {}
	local conn = LogService.MessageOut:Connect(function(msg, kind)
		if string.find(msg, "[Contrat]", 1, true) then lignes[#lignes + 1] = { msg = msg, kind = kind } end
	end)
	local mod = ServerScriptService:FindFirstChild("ContractChecker", true)
	if not mod then
		conn:Disconnect()
		bad("ContractChecker introuvable dans ServerScriptService.")
	else
		local ok, err = pcall(function() require(mod).Start() end)
		task.wait(0.5)
		conn:Disconnect()
		if not ok then bad("ContractChecker : erreur d'execution : " .. tostring(err)) end
		local rouge, derniere = 0, nil
		for _, l in lignes do
			local avert = l.kind == Enum.MessageType.MessageWarning or l.kind == Enum.MessageType.MessageError
			if avert then rouge += 1 end
			if string.find(l.msg, "Contrat :", 1, true) then derniere = l.msg end
			if avert or string.find(l.msg, "STORE_Z4", 1, true) or string.find(l.msg, "Magasin", 1, true) or string.find(l.msg, "Tags", 1, true) then
				note((avert and "  ROUGE/ORANGE " or "  ") .. l.msg)
			end
		end
		note(("lignes [Contrat] lues : %d ; en rouge ou orange : %d ; derniere ligne : %s"):format(#lignes, rouge, derniere or "(aucune)"))
	end
end

note(("[MAP024] problemes : %d ; alertes : %d."):format(problemes, alertes))
if DRY_RUN then
	note("DRY_RUN termine : rien n'a ete ecrit. Mettre DRY_RUN = false pour porter. Ensuite : relancer tools/clement/map/bounds_invisible.luau (DRY_RUN puis ecriture), save_place, une ligne dans docs/claude/journal-studio.md, mesure_salles_toutes.luau.")
else
	note("Fait. Suite : save_place ; ContractChecker sans ligne rouge ; relancer tools/clement/map/bounds_invisible.luau ; mesure_salles_toutes.luau ; ligne dans docs/claude/journal-studio.md. Retour arriere : MODE = \"RESTAURER\".")
end
return fin()
