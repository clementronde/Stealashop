--!nocheck
-- Objets pirates de la zone 2 (OBJ-006, 07/12). À lancer par l'exécutant Studio en EDIT dans le DEV (barre de commande ou
-- MCP), SANS Play, et SANS la table vide ci-dessous : il faut lancer Publication/assembler_pirates_pret.luau, que
-- tools/clement/publier_objets_pirates.ps1 écrit (ce même fichier avec la table des ID publiés collée entre les marqueurs).
-- Ce que fait le script, pour chaque objet de la table :
--   1. charge le modèle publié au nom du groupe (FBX avec os, ou GLB si FORMAT = "glb"), ou prend à la place un modèle
--      importé à la main par l'Importateur 3D et déposé dans Workspace/_INBOX_CLEMENT/IMPORT_pirate/<ITM_Z2_...> (plan B
--      si le chemin Open Cloud perd les os) ;
--   2. contrôle qu'il y a UN MeshPart et les os Base > Body > Top (aucun os nommé Root) ;
--   3. met à la taille du tableau d'OBJ-002 par Model:ScaleTo (les os suivent), puis recopie dans un NOUVEAU Model pour que
--      GetScale() revienne à 1 (DisplayService fait ScaleTo en valeur absolue ; les translations de l'idle sont en studs) ;
--   4. nomme le MeshPart ITM_<ItemId> (la pose du haut de l'animation porte ce nom : ne jamais le renommer), pose le
--      « mélange » en SurfaceAppearance (couleur, métal, rugosité ; pas de normales), CollisionFidelity Box, CanCollide coupé ;
--   5. Root invisible (PrimaryPart, pivot en bas au centre, comme les objets v3 animés), AnimationController + Animator,
--      Animations/Boucle (AnimationId publié), attributs ItemId et BoucleAnimationId ; aucun script.
-- Résultat : Workspace/_INBOX_CLEMENT/ITM_pirate/ITM_<ItemId> en rangée, plus une boîte grise 2 × 5 × 1 (_REF_R15_Boite)
-- pour juger la taille. Refait le dossier ITM_pirate à chaque lancement ; ne range RIEN dans ReplicatedStorage/Assets/Items
-- (après la vérification en jeu et l'accord de Clément, quand les noms sont au catalogue Config/Items côté Cantin).
-- Le perroquet : sa ligne apparaît dans la table dès qu'il est publié, rien à changer ici.
local FORMAT = "fbx"          -- "glb" si les objets ont été publiés avec -Format glb
local FLIP = 0                -- 180 si, après l'import, la face avant regarde à l'envers (comparer au banc du LAB _PROTO_OBJETS_V5)
local SEULEMENT = nil         -- essai sur un objet : { "Z2_TonneauDeRhum" }
local IDS = {
-- IDS_PIRATES_DEBUT
-- IDS_PIRATES_FIN
}

local IS = game:GetService("InsertService")
local out = {}
local function say(s) table.insert(out, s) end

local function image(decalId: number): string?
	local ok, m = pcall(function() return IS:LoadAsset(decalId) end)
	if not ok then return nil end
	local d = m:FindFirstChildWhichIsA("Decal", true)
	local t = d and d.Texture
	m:Destroy()
	return t
end

local inbox = workspace:FindFirstChild("_INBOX_CLEMENT") or Instance.new("Folder")
inbox.Name = "_INBOX_CLEMENT"
inbox.Parent = workspace
local manual = inbox:FindFirstChild("IMPORT_pirate")
local old = inbox:FindFirstChild("ITM_pirate")
if old then old:Destroy() end
local F = Instance.new("Folder")
F.Name = "ITM_pirate"

local ids = {}
for itemId, _ in IDS do
	if not SEULEMENT or table.find(SEULEMENT, itemId) then table.insert(ids, itemId) end
end
table.sort(ids)
if #ids == 0 then
	return "Table des ID vide : lancer Publication/assembler_pirates_pret.luau (écrit par publier_objets_pirates.ps1)."
end

local n = 0
for _, itemId in ids do
	local o = IDS[itemId]
	local name = "ITM_" .. itemId
	-- 1. source
	local src, from
	local imported = manual and manual:FindFirstChild(name)
	if imported then
		src, from = imported:Clone(), "importé à la main"
	else
		local modelId = (FORMAT == "glb") and o.modelGlb or o.model
		if modelId == 0 then say(itemId .. " : pas de modèle " .. FORMAT .. " publié") continue end
		local ok, res = pcall(function() return IS:LoadAsset(modelId) end)
		if not ok then say(itemId .. " : LoadAsset " .. modelId .. " a échoué : " .. tostring(res)) continue end
		src, from = res, FORMAT .. " " .. modelId
	end
	-- 2. un MeshPart, des os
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
		say(itemId .. " : ÉCHEC, aucun os Base dans le modèle (" .. from .. "). Plan B : Importateur 3D sur Publication/Modeles/" .. name .. ".fbx, déposer le résultat dans _INBOX_CLEMENT/IMPORT_pirate, relancer.")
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
	local rootBone = false
	for _, d in src:GetDescendants() do
		if d:IsA("Bone") and d.Name == "Root" then rootBone = true end
	end
	if rootBone then warn = warn .. " [un os nommé Root : contrat]" end
	local rightX = base.CFrame.RightVector.X   -- pour information : +1 sur le tonneau (OBJ-007), l'avant était bon avec FLIP = 0
	-- 3. taille puis nouveau Model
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
	-- 4. le MeshPart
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
	-- pose : bas au centre sur la rangée, avant selon FLIP
	local spot = Vector3.new((n) * 8, 0, 0)
	mp.CFrame = CFrame.new(spot + Vector3.new(0, mp.Size.Y / 2, 0)) * CFrame.Angles(0, math.rad(FLIP), 0)
	-- 5. Root, animation, attributs
	local root = Instance.new("Part")
	root.Name = "Root"
	root.Size = mp.Size
	root.CFrame = CFrame.new(mp.Position)
	root.Transparency = 1
	root.Anchored, root.CanCollide, root.CanTouch, root.CanQuery, root.Massless, root.CastShadow = true, false, false, true, true, false
	root.PivotOffset = CFrame.new(0, -mp.Size.Y / 2, 0)
	root.Parent = holder
	holder.PrimaryPart = root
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
	holder:SetAttribute("ItemId", itemId)
	holder:SetAttribute("BoucleAnimationId", "rbxassetid://" .. o.anim)
	holder.Parent = F
	-- CollisionFidelity : posée plus bas, une fois F dans le Workspace (OBJ-007 et OBJ-008 : avant, elle restait à Default)
	n += 1
	local s = mp.Size
	local err = math.abs(math.max(s.X, s.Y, s.Z) / o.taille - 1)
	say(("%s : %.2f × %.2f × %.2f (cible %.2f%s), os OK, repère de l'os RightVector.X = %.0f, source %s%s"):format(
		name, s.X, s.Y, s.Z, o.taille, err > 0.02 and ", ÉCART > 2 %" or "", rightX, from, warn))
end
-- boîte de référence R15 (2 × 5 × 1), à gauche de la rangée
local ref = Instance.new("Part")
ref.Name, ref.Size, ref.Anchored, ref.CanCollide, ref.CanTouch, ref.CanQuery = "_REF_R15_Boite", Vector3.new(2, 5, 1), true, false, false, false
ref.Color, ref.Transparency, ref.CFrame = Color3.fromRGB(120, 140, 200), 0.5, CFrame.new(-6, 2.5, 0)
ref.Parent = F
F.Parent = inbox
-- OBJ-008 : la valeur ne tient qu'une fois le dossier dans le Workspace
for _, d in F:GetDescendants() do
	if d:IsA("MeshPart") then
		local okCF = pcall(function() d.CollisionFidelity = Enum.CollisionFidelity.Box end)
		if not okCF or d.CollisionFidelity ~= Enum.CollisionFidelity.Box then
			say(("%s : CollisionFidelity pas à Box, la poser à la main"):format(d:GetFullName()))
		end
	end
end
say(("%d objets assemblés dans Workspace/_INBOX_CLEMENT/ITM_pirate"):format(n))
return table.concat(out, "\n")
