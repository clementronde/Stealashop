--!nocheck
-- OBJ-014 : objets de la zone 5 (Espace). À lancer par l'exécutant Studio en EDIT dans le DEV (barre de commande ou MCP),
-- SANS Play, et SANS la table vide ci-dessous : il faut lancer Publication/assembler_z5_pret.luau, que
-- tools/clement/publier_objets_z5.ps1 écrit (ce même fichier avec la table des ID publiés collée entre les marqueurs).
-- Adapté de objets_pirates_assembler.luau (non modifié) avec trois différences voulues par Clément (10/12) :
--   1. les modèles finis sont posés DIRECTEMENT dans ReplicatedStorage/Assets/Items/<DOSSIER_ZONE>, plus dans _INBOX_CLEMENT ;
--   2. DRY_RUN = true par défaut : le script liste ce qui serait créé ou remplacé et ne touche à rien (même pas un LoadAsset) ;
--   3. avant de remplacer un modèle déjà là (ITM_Z5_Meteorite de l'ancien catalogue, par exemple), copie de sauvegarde dans
--      ServerStorage/MapBackups/Items_Z5_avant_<date> (jamais écrasée : une copie de plus s'ajoute avec un suffixe _b2, _b3…).
-- Pour chaque objet de la table (même forme que les pirates, Zone_2) :
--   - charge le modèle publié au nom du groupe (FBX avec os, ou GLB si FORMAT = "glb") ; contrôle UN MeshPart et les os
--     Base > Body > Top (aucun os nommé Root) ; met à la taille de la table par Model:ScaleTo puis recopie dans un NOUVEAU Model
--     (GetScale() = 1, DisplayService fait ScaleTo en valeur absolue) ; nomme le MeshPart ITM_<ItemId> (la pose du haut de
--     l'animation porte ce nom : ne jamais le renommer) ; SurfaceAppearance = « mélange » (couleur, métal, rugosité ; pas de
--     normales) ; CollisionFidelity Box, CanCollide coupé ; Root invisible (PrimaryPart, pivot en bas au centre) ; attribut ItemId.
--   - Boucle : seulement si la table donne une animation (anim ~= 0 : SoucoupeVolante, AlienEnBocal, TrouNoir, PlaneteAnneaux) :
--     AnimationController + Animator, Animations/Boucle (AnimationId publié), attribut BoucleAnimationId. Les 8 autres objets
--     n'ont ni AnimationController, ni Animations, ni BoucleAnimationId : ItemLoopController ne les suit pas, sans message
--     (comme Z4_LunettesDeStar). Aucun script dans aucun modèle.
-- Les ItemId Z5_* sont ceux de Config/Items (SPACE_V3). L'alien : sa ligne apparaît dans la table dès que le nouveau modèle est
-- publié ; relancer avec SEULEMENT = { "Z5_AlienEnBocal" } pour ne poser que lui (l'ancien est sauvegardé puis remplacé).
-- Les anciens objets de la zone 5 (catalogue Paris) restent où ils sont : rien d'autre que les ITM_Z5_* de la table n'est touché.
local DOSSIER_ZONE = "Zone_5"     -- Clément veut le renommer par thème (Zone_Espace) après la réponse de Cantin : changer ici seulement
local DRY_RUN = true              -- true : liste seulement. Passer à false pour poser vraiment.
local RETIRER_DOUBLONS = true     -- un ITM_Z5_<Nom> du même nom ailleurs sous Assets/Items (ex. _Catalogue_v2) : sauvegardé puis retiré
                                  -- (DisplayService cherche par nom, sous-dossiers compris : deux modèles du même nom = ambigu)
local FORMAT = "fbx"              -- "glb" si les objets ont été publiés avec -Format glb
local FLIP = 0                    -- 180 si, après l'import, la face avant regarde à l'envers (comparer aux pirates)
local SEULEMENT = nil             -- essai ou rattrapage : { "Z5_AlienEnBocal" }
local IDS = {
-- IDS_Z5_DEBUT (écrit par publier_objets_z5.ps1, 2026-12-10 23:05)
	["Z5_AlienEnBocal"] = { model = 108934884567879, modelGlb = 0, color = 96297388256929, metal = 127650318087864, rough = 76021850173818, anim = 136751093533218, taille = 4.2 },
	["Z5_CombinaisonDoree"] = { model = 95703622677933, modelGlb = 0, color = 108800684473882, metal = 119573903034189, rough = 105101690813984, anim = 0, taille = 5.0 },
	["Z5_EpeePlasma"] = { model = 118186253650785, modelGlb = 0, color = 106651886318331, metal = 91935790311884, rough = 135643668221393, anim = 0, taille = 5.0 },
	["Z5_EtoileTombee"] = { model = 127797880926326, modelGlb = 0, color = 124057143815662, metal = 79219480418204, rough = 75742336365842, anim = 0, taille = 3.5 },
	["Z5_Fusee"] = { model = 84042555636829, modelGlb = 0, color = 91784935160290, metal = 82787160412126, rough = 83292107373590, anim = 0, taille = 5.5 },
	["Z5_Meteorite"] = { model = 71173920059019, modelGlb = 0, color = 76103869683618, metal = 92152857569817, rough = 104902418333555, anim = 0, taille = 4.0 },
	["Z5_PistoletLaser"] = { model = 76073472394701, modelGlb = 0, color = 118236645261045, metal = 130147721667339, rough = 136107883335298, anim = 0, taille = 4.0 },
	["Z5_PlaneteAnneaux"] = { model = 91612388579348, modelGlb = 0, color = 91491809757535, metal = 108727481379387, rough = 117961201014985, anim = 74813021044749, taille = 5.5 },
	["Z5_RobotDore"] = { model = 93174642421389, modelGlb = 0, color = 108315540399051, metal = 103838601002746, rough = 112385257052751, anim = 0, taille = 3.4 },
	["Z5_RoverSpatial"] = { model = 107038513997849, modelGlb = 0, color = 94959508648318, metal = 88785778925003, rough = 93291901327883, anim = 0, taille = 3.6 },
	["Z5_SoucoupeVolante"] = { model = 114141457003880, modelGlb = 0, color = 134240156136782, metal = 91523466668013, rough = 73601856406651, anim = 87528530971813, taille = 5.4 },
	["Z5_TrouNoir"] = { model = 105778964719705, modelGlb = 0, color = 86125859490249, metal = 99462771031778, rough = 90222905946872, anim = 135154115924046, taille = 5.5 },
-- IDS_Z5_FIN
}

local IS = game:GetService("InsertService")
local RS = game:GetService("ReplicatedStorage")
local SS = game:GetService("ServerStorage")
local out = {}
local function say(s) table.insert(out, s) end

local ids = {}
for itemId, _ in IDS do
	if not SEULEMENT or table.find(SEULEMENT, itemId) then table.insert(ids, itemId) end
end
table.sort(ids)
if #ids == 0 then
	return "Table des ID vide : lancer Publication/assembler_z5_pret.luau (écrit par publier_objets_z5.ps1)."
end

local assets = RS:FindFirstChild("Assets")
local itemsRoot = assets and assets:FindFirstChild("Items")
assert(itemsRoot, "ReplicatedStorage/Assets/Items introuvable (ce n'est pas le bon Studio ?)")
local target = itemsRoot:FindFirstChild(DOSSIER_ZONE)
local zoneFolders = {}
for _, c in itemsRoot:GetChildren() do
	if c:IsA("Folder") then table.insert(zoneFolders, c.Name) end
end
table.sort(zoneFolders)
say(("Dossiers sous Assets/Items : %s"):format(table.concat(zoneFolders, ", ")))
say(("Dossier de zone « %s » : %s"):format(DOSSIER_ZONE, target and "existe" or "ABSENT, il serait créé (si Clément l'a renommé, changer DOSSIER_ZONE en tête du script)"))

-- les modèles déjà là sous le même nom, dans tout Assets/Items
local function existing(name)
	local found = {}
	for _, d in itemsRoot:GetDescendants() do
		if d:IsA("Model") and d.Name == name then table.insert(found, d) end
	end
	return found
end

-- DRY RUN : rien n'est chargé, rien n'est créé
if DRY_RUN then
	local created, replaced = 0, 0
	for _, itemId in ids do
		local o = IDS[itemId]
		local name = "ITM_" .. itemId
		local modelId = (FORMAT == "glb") and o.modelGlb or o.model
		local problems = ""
		if modelId == 0 then problems = problems .. " [PAS DE MODELE " .. FORMAT .. " PUBLIÉ : sauté]" end
		if o.color == 0 then problems = problems .. " [pas de carte couleur]" end
		local boucle = (o.anim ~= 0) and ("avec Boucle " .. o.anim) or "sans Boucle (ni AnimationController)"
		local found = existing(name)
		if #found == 0 then
			created += 1
			say(("CRÉERAIT %s dans %s : taille %.2f, %s%s"):format(name, DOSSIER_ZONE, o.taille, boucle, problems))
		else
			replaced += 1
			local where = {}
			for _, f in found do
				local inTarget = target and f:IsDescendantOf(target)
				table.insert(where, f:GetFullName() .. (inTarget and " (remplacé)" or (RETIRER_DOUBLONS and " (doublon : sauvegardé puis retiré)" or " (doublon : LAISSÉ, nom ambigu)")))
			end
			say(("REMPLACERAIT %s : sauvegarde de %d copie(s) dans ServerStorage/MapBackups/Items_Z5_avant_%s ; %s ; taille %.2f, %s%s"):format(
				name, #found, os.date("%Y-%m-%d"), table.concat(where, " ; "), o.taille, boucle, problems))
		end
	end
	say(("DRY_RUN : %d à créer, %d à remplacer. Rien n'a été touché. Passer DRY_RUN à false pour poser."):format(created, replaced))
	return table.concat(out, "\n")
end

local function image(decalId: number): string?
	local ok, m = pcall(function() return IS:LoadAsset(decalId) end)
	if not ok then return nil end
	local d = m:FindFirstChildWhichIsA("Decal", true)
	local t = d and d.Texture
	m:Destroy()
	return t
end

-- 1. construire tous les modèles hors de la place
local built = {}
local n = 0
for _, itemId in ids do
	local o = IDS[itemId]
	local name = "ITM_" .. itemId
	local modelId = (FORMAT == "glb") and o.modelGlb or o.model
	if modelId == 0 then say(itemId .. " : pas de modèle " .. FORMAT .. " publié") continue end
	local ok, src = pcall(function() return IS:LoadAsset(modelId) end)
	if not ok then say(itemId .. " : LoadAsset " .. modelId .. " a échoué : " .. tostring(src)) continue end
	local from = FORMAT .. " " .. modelId
	-- un MeshPart, des os
	local meshes = {}
	for _, d in src:GetDescendants() do
		if d:IsA("MeshPart") then table.insert(meshes, d) end
	end
	if #meshes ~= 1 then
		say(itemId .. " : " .. #meshes .. " MeshPart (1 attendu) : " .. from)
		src:Destroy()
		continue
	end
	local mp = meshes[1]
	local function bone(nm, parent)
		local b = parent:FindFirstChild(nm)
		return b and b:IsA("Bone") and b or nil
	end
	local base = src:FindFirstChild("Base", true)
	if not (base and base:IsA("Bone")) then
		say(itemId .. " : ÉCHEC, aucun os Base dans le modèle (" .. from .. "). Plan B : Importateur 3D sur Publication/Modeles/" .. name .. ".fbx.")
		src:Destroy()
		continue
	end
	local body = bone("Body", base)
	local top = body and bone("Top", body)
	if not (body and top) then
		say(itemId .. " : ÉCHEC, chaîne Base > Body > Top incomplète (" .. from .. ")")
		src:Destroy()
		continue
	end
	local warn = ""
	if base.Parent ~= mp then
		warn = warn .. " [os sous " .. base.Parent.ClassName .. " " .. base.Parent.Name .. ", déplacés sous le MeshPart]"
	end
	for _, d in src:GetDescendants() do
		if d:IsA("Bone") and d.Name == "Root" then warn = warn .. " [un os nommé Root : contrat]" break end
	end
	-- taille puis nouveau Model
	local m0 = math.max(mp.Size.X, mp.Size.Y, mp.Size.Z)
	src:ScaleTo(o.taille / m0 * src:GetScale())
	local holder = Instance.new("Model")
	holder.Name = name
	base.Parent = mp
	for _, c in mp:GetChildren() do
		if not c:IsA("Bone") then c:Destroy() end
	end
	mp.Parent = holder
	src:Destroy()
	-- le MeshPart
	mp.Name = name
	mp.Anchored, mp.CanCollide, mp.CanTouch, mp.CanQuery, mp.Massless = true, false, false, false, true
	mp.TextureID = ""
	local sa = Instance.new("SurfaceAppearance")
	for _, spec in { { "ColorMap", o.color }, { "MetalnessMap", o.metal }, { "RoughnessMap", o.rough } } do
		if spec[2] ~= 0 then
			local t = image(spec[2])
			if t then sa[spec[1]] = t else say(itemId .. " : image " .. spec[2] .. " introuvable") end
		end
	end
	sa.Parent = mp
	-- pose : bas au centre sur la rangée (comme les pirates), avant selon FLIP
	local spot = Vector3.new(n * 8, 0, 0)
	mp.CFrame = CFrame.new(spot + Vector3.new(0, mp.Size.Y / 2, 0)) * CFrame.Angles(0, math.rad(FLIP), 0)
	-- Root invisible, PrimaryPart, pivot en bas au centre
	local root = Instance.new("Part")
	root.Name = "Root"
	root.Size = mp.Size
	root.CFrame = CFrame.new(mp.Position)
	root.Transparency = 1
	root.Anchored, root.CanCollide, root.CanTouch, root.CanQuery, root.Massless, root.CastShadow = true, false, false, true, true, false
	root.PivotOffset = CFrame.new(0, -mp.Size.Y / 2, 0)
	root.Parent = holder
	holder.PrimaryPart = root
	-- Boucle : seulement les objets qui en ont une
	if o.anim ~= 0 then
		local ac = Instance.new("AnimationController")
		Instance.new("Animator").Parent = ac
		ac.Parent = holder
		local anims = Instance.new("Folder")
		anims.Name = "Animations"
		anims.Parent = holder
		local loop = Instance.new("Animation")
		loop.Name = "Boucle"
		loop.AnimationId = "rbxassetid://" .. o.anim
		loop.Parent = anims
		holder:SetAttribute("BoucleAnimationId", "rbxassetid://" .. o.anim)
	end
	holder:SetAttribute("ItemId", itemId)
	built[itemId] = holder
	n += 1
	local s = mp.Size
	local err = math.abs(math.max(s.X, s.Y, s.Z) / o.taille - 1)
	say(("%s : %.2f × %.2f × %.2f (cible %.2f%s), os OK, %s, source %s%s"):format(
		name, s.X, s.Y, s.Z, o.taille, err > 0.02 and ", ÉCART > 2 %" or "", o.anim ~= 0 and "avec Boucle" or "sans Boucle", from, warn))
end

-- 2. sauvegarde puis pose (rien n'est détruit avant d'être copié)
local backup
local function backupFolder()
	if backup then return backup end
	local mb = SS:FindFirstChild("MapBackups")
	if not mb then
		mb = Instance.new("Folder")
		mb.Name = "MapBackups"
		mb.Parent = SS
	end
	local bname = "Items_Z5_avant_" .. os.date("%Y-%m-%d")
	backup = mb:FindFirstChild(bname)
	if not backup then
		backup = Instance.new("Folder")
		backup.Name = bname
		backup.Parent = mb
	end
	return backup
end
local function saveCopy(inst)
	local f = backupFolder()
	local c = inst:Clone()
	local base, k = c.Name, 1
	while f:FindFirstChild(c.Name) do
		k += 1
		c.Name = base .. "_b" .. k
	end
	c.Parent = f
end

local replaced, created = 0, 0
local toDelete = {}
for itemId, holder in built do
	for _, f in existing(holder.Name) do
		local inTarget = target and f:IsDescendantOf(target)
		saveCopy(f)
		if inTarget or RETIRER_DOUBLONS then
			table.insert(toDelete, f)
			if not inTarget then say(("%s : doublon retiré de %s (copie dans la sauvegarde)"):format(holder.Name, f:GetFullName())) end
		else
			say(("%s : DOUBLON LAISSÉ dans %s (nom ambigu pour DisplayService)"):format(holder.Name, f:GetFullName()))
		end
	end
end
for _, f in toDelete do f:Destroy() end
if next(built) and not target then
	target = Instance.new("Folder")
	target.Name = DOSSIER_ZONE
	target.Parent = itemsRoot
	say(("Dossier %s créé sous Assets/Items"):format(DOSSIER_ZONE))
end
local names = {}
for itemId, _ in built do table.insert(names, itemId) end
table.sort(names)
for _, itemId in names do
	built[itemId].Parent = target
	created += 1
end
if backup then say(("Sauvegarde : %s (%d copies)"):format(backup:GetFullName(), #backup:GetChildren())) end
game:GetService("ChangeHistoryService"):SetWaypoint("Objets de la zone 5 (Espace)")
say(("%d objets posés dans Assets/Items/%s, %d anciens modèles retirés (sauvegardés)"):format(created, DOSSIER_ZONE, #toDelete))
return table.concat(out, "\n")
