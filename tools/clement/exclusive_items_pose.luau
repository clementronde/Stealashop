--!nocheck
-- Caisse exclusive de la boutique Robux (L-280, L-361) : range les 6 objets ITM_Exclusive_* et leurs icônes là où le
-- jeu les cherche, sans jamais passer par _INBOX_CLEMENT (règle de Clément du 10/12).
--
-- Où le code les lit : Config/Items.Exclusives -> Asset = "ITM_Exclusive_<Nom>", retrouvé par
-- ReplicatedStorage/Assets:FindFirstChild(nom, true) (DisplayService, RevealController, Unbox, ContractChecker). Le
-- dossier choisi par le chef 3D le 26/11 (journal de Studio) est donc :
--     ReplicatedStorage/Assets/Items/Exclusive          (les 6 modèles)
--     ReplicatedStorage/Assets/Icons                    (les 6 Decals ICON_Exclusive_<Nom>, à plat, comme les autres)
--
-- À lancer en Edit (barre de commande), jamais en Play. DRY_RUN = true : ne fait que lire et décrire (rien n'est
-- créé, déplacé ni changé). Passer DRY_RUN à false pour appliquer. Rejouable : un modèle déjà au bon endroit n'est
-- pas touché, un Decal déjà à la bonne image non plus. Rien n'est supprimé, aucun script n'est créé.
--
-- Modèles : ils existent déjà dans le DEV (livrés le 24/11, L-361). Le script les retrouve où qu'ils soient
-- (Assets/Items, Workspace/_INBOX_CLEMENT, ServerStorage/MapBackups exclu), les range dans Exclusive, et contrôle leur
-- structure (Root = PrimaryPart, un MeshPart, os, AnimationController, Animations/Boucle, attributs, aucun script,
-- aucun socle). Un modèle absent est seulement signalé : il se copie du DEV (dossier Exclusive) ou se réimporte
-- depuis StealAShop-Art/Items/V3_Meshy/FBX_Exclusive_Rig/ITM_Exclusive_<Nom>.fbx.
--
-- Icônes : ICON_DECAL_IDS = les ID des Decals publiés par publier_icones.ps1 (colonne AssetId de
-- V3_Meshy/icon_ids_exclusive.csv). Le script lit l'image de chaque Decal par InsertService:LoadAsset (Decal.Texture)
-- et la pose sur Assets/Icons/ICON_Exclusive_<Nom>. À 0 = pas encore publiée : l'icône du DEV (le brouillon du
-- 16/11) reste, rien n'est changé.

local DRY_RUN = true
-- 10/12 (Chef de projet) : les modèles sont déjà en jeu depuis le 24/11 ; on ne touche qu'aux icônes.
local FIX_PHYSICS = false

local ICON_DECAL_IDS = {
	-- à remplir avec les AssetId du CSV après la publication (publier_icones.ps1 -Dossier ...\Icons\ToImport_Exclusive)
	DiscoBall = 123835094838692,
	GoldenGramophone = 105053826468848,
	GoldenRocket = 118373021652004,
	CrystalSkull = 120234335202669,
	NeonJukebox = 92370094525381,
	GoldenPlanet = 84006332063730,
}

-- Plus grande dimension attendue (studs, V3_Meshy/rig_info_exclusive.json) : contrôle de taille à 5 %.
local EXPECTED_HEIGHT = {
	DiscoBall = 1.9,
	GoldenGramophone = 2.0,
	GoldenRocket = 2.4,
	CrystalSkull = 1.7,
	NeonJukebox = 2.4,
	GoldenPlanet = 2.6, -- largeur de l'anneau (hauteur 1,257)
}

local NAMES = { "DiscoBall", "GoldenGramophone", "GoldenRocket", "CrystalSkull", "NeonJukebox", "GoldenPlanet" }

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local InsertService = game:GetService("InsertService")

local log: { string } = {}
local problems = 0
local function say(line: string)
	table.insert(log, line)
end
local function bad(line: string)
	problems += 1
	table.insert(log, "  !! " .. line)
end

local assets = ReplicatedStorage:FindFirstChild("Assets")
assert(assets, "ReplicatedStorage/Assets introuvable : mauvaise place ?")
local items = assets:FindFirstChild("Items")
assert(items, "ReplicatedStorage/Assets/Items introuvable")
local icons = assets:FindFirstChild("Icons")
assert(icons, "ReplicatedStorage/Assets/Icons introuvable")

-- Dossier cible.
local target = items:FindFirstChild("Exclusive")
if target == nil then
	say("Dossier Assets/Items/Exclusive : à créer")
	if not DRY_RUN then
		target = Instance.new("Folder")
		target.Name = "Exclusive"
		target.Parent = items
	end
else
	say("Dossier Assets/Items/Exclusive : présent")
end

-- Où chercher un modèle égaré (jamais ServerStorage : sauvegardes et aperçus).
local function findAll(name: string): { Instance }
	local found = {}
	local roots: { Instance } = { items }
	local inbox = Workspace:FindFirstChild("_INBOX_CLEMENT")
	if inbox then
		table.insert(roots, inbox)
	end
	for _, root in roots do
		for _, inst in root:GetDescendants() do
			if inst.Name == name and inst:IsA("Model") then
				table.insert(found, inst)
			end
		end
	end
	return found
end

local function audit(model: Model, short: string)
	local itemId = "Exclusive_" .. short
	local meshName = "ITM_" .. itemId
	local root = model:FindFirstChild("Root")
	if root == nil or not root:IsA("BasePart") then
		bad("pas de Root")
	elseif model.PrimaryPart ~= root then
		bad("PrimaryPart n'est pas Root")
	end
	local mesh = model:FindFirstChild(meshName)
	if mesh == nil or not mesh:IsA("MeshPart") then
		bad(`pas de MeshPart {meshName}`)
	else
		if mesh.MeshId == "" then
			bad("MeshId vide")
		end
		if mesh.TextureID == "" then
			bad("TextureID vide")
		end
		if #mesh:GetChildren() == 0 or mesh:FindFirstChildWhichIsA("Bone", true) == nil then
			bad("aucun os dans le MeshPart (animation Boucle impossible)")
		end
		local biggest = math.max(mesh.Size.X, mesh.Size.Y, mesh.Size.Z)
		local want = EXPECTED_HEIGHT[short]
		if want and math.abs(biggest - want) > want * 0.05 then
			say(`  note : taille {string.format("%.2f", biggest)} studs, attendu {want} (livraison du 24/11) ; modèle déjà en jeu, laissé tel quel`)
		end
	end
	if model:FindFirstChildWhichIsA("AnimationController") == nil then
		bad("pas d'AnimationController")
	end
	local anims = model:FindFirstChild("Animations")
	local boucle = anims and anims:FindFirstChild("Boucle")
	if boucle == nil or not boucle:IsA("Animation") or boucle.AnimationId == "" then
		bad("Animations/Boucle absente ou sans AnimationId")
	end
	if model:GetAttribute("ItemId") ~= itemId then
		bad(`attribut ItemId = {tostring(model:GetAttribute("ItemId"))}, attendu {itemId}`)
	end
	-- Aucun script, aucun socle : rien d'autre que Root, le MeshPart, l'AnimationController et Animations.
	for _, d in model:GetDescendants() do
		if d:IsA("LuaSourceContainer") then
			bad(`script dans le modèle : {d:GetFullName()}`)
		end
	end
	for _, child in model:GetChildren() do
		local n = child.Name
		if n ~= "Root" and n ~= meshName and n ~= "AnimationController" and n ~= "Animations" then
			bad(`enfant inattendu (socle ?) : {n} ({child.ClassName})`)
		end
	end
	-- Réglages de physique (petit décor : rien ne collisionne, rien n'est cliquable).
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") then
			local changes = {}
			if part.CanCollide then
				table.insert(changes, "CanCollide")
			end
			if part.CanQuery then
				table.insert(changes, "CanQuery")
			end
			if part.CanTouch then
				table.insert(changes, "CanTouch")
			end
			if #changes > 0 then
				say(`  {part.Name} : {table.concat(changes, ", ")} {FIX_PHYSICS and "à couper" or "laissé tel quel (FIX_PHYSICS = false)"}`)
				if not DRY_RUN and FIX_PHYSICS then
					part.CanCollide = false
					part.CanQuery = false
					part.CanTouch = false
				end
			end
		end
	end
end

for _, short in NAMES do
	local name = "ITM_Exclusive_" .. short
	say("")
	say(name)
	local found = findAll(name)
	if #found == 0 then
		bad("ABSENT : copier le dossier Exclusive du DEV, ou réimporter V3_Meshy/FBX_Exclusive_Rig/" .. name .. ".fbx")
	else
		local keep: Model = found[1]
		for _, m in found do
			if target and m.Parent == target then
				keep = m
			end
		end
		if #found > 1 then
			local paths = {}
			for _, m in found do
				table.insert(paths, m:GetFullName())
			end
			bad(`{#found} exemplaires (un seul doit rester) : {table.concat(paths, " ; ")}`)
		end
		if target == nil or keep.Parent ~= target then
			say("  à ranger dans Assets/Items/Exclusive (depuis " .. keep:GetFullName() .. ")")
			if not DRY_RUN and target then
				keep.Parent = target
			end
		else
			say("  déjà dans Assets/Items/Exclusive")
		end
		audit(keep, short)
	end
end

-- Icônes.
say("")
say("Icônes (Assets/Icons)")
for _, short in NAMES do
	local iconName = "ICON_Exclusive_" .. short
	local decal = icons:FindFirstChild(iconName)
	local decalId = ICON_DECAL_IDS[short]
	if decalId == nil or decalId == 0 then
		say(`  {iconName} : ID du Decal à 0, rien à faire (icône actuelle : {decal and decal.Texture or "absente"})`)
		continue
	end
	local okLoad, loaded = pcall(function()
		return InsertService:LoadAsset(decalId)
	end)
	local image = nil
	if okLoad and loaded then
		local d = loaded:FindFirstChildWhichIsA("Decal", true)
		if d then
			image = d.Texture
		end
		loaded:Destroy()
	end
	if image == nil or image == "" then
		bad(`{iconName} : image introuvable pour le Decal {decalId} (pas encore approuvé ?)`)
		continue
	end
	if decal == nil then
		say(`  {iconName} : Decal à créer, Texture = {image}`)
		if not DRY_RUN then
			decal = Instance.new("Decal")
			decal.Name = iconName
			decal.Texture = image
			decal.Parent = icons
		end
	elseif decal.Texture ~= image then
		say(`  {iconName} : {decal.Texture} -> {image}`)
		if not DRY_RUN then
			decal.Texture = image
		end
	else
		say(`  {iconName} : déjà à jour ({image})`)
	end
end

say("")
say(`{DRY_RUN and "DRY_RUN (rien changé)" or "APPLIQUÉ"} : {problems} problème(s)`)
if not DRY_RUN then
	say("À faire ensuite : save_place, une ligne dans docs/claude/journal-studio.md, ContractChecker en Edit.")
end
print(table.concat(log, "\n"))
