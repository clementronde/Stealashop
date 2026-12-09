--!nonstrict
-- assets_zoneart_z2_z3.luau (UI-012, réponse de Clément le 10/12 : « Yes, replace »).
-- À lancer en Edit, dans le DEV ou le LAB (jamais le TEST), par l'exécutant Studio. NON LANCÉ au moment de l'écriture.
--
-- Crée (ou met à jour) deux Decals dans ReplicatedStorage/Assets/UI : UI_ZoneArt_Z2 (port pirate) et UI_ZoneArt_Z3
-- (village de Noël). Rien d'autre : UI_Index_v3 n'est pas touché.
--
-- Ce que lit le code (IndexController sur origin/main, zoneArtOf, ligne 1687) : cherche dans
-- ReplicatedStorage/Assets (GetDescendants, donc à n'importe quelle profondeur) un Decal dont le NOM est exactement
-- « UI_ZoneArt_Z<zone> » (ou « UI_ZoneArt_Secrets ») et dont la Texture n'est pas vide ; cette Texture devient l'Image de
-- ZoneArt. Le dossier Assets/UI existe déjà : on y range les deux Decals. Sans Texture, le code les ignore.
--
-- ATTENTION (relevé du 10/12) : ce chemin n'est pris que par l'écran « UI_Index_v4 » (findV4 / render, lignes 1676 et
-- 1824-1830). Or le DEV n'a que « UI_Index_v3 », que le code branche par l'autre chemin, et ce chemin-là n'écrit jamais
-- ZoneArt.Image. Tant qu'aucun écran « UI_Index_v4 » n'existe, ces Decals ne changent donc rien à l'écran.
-- Pour changer l'image tout de suite, voir ui_index_zoneart_z2_z3.luau (Image des deux ZoneArt, jamais réécrite par le code).
--
-- IMAGE_Z2 / IMAGE_Z3 : « rbxassetid://<ID de l'image> » relevé par relever_image_zoneart.luau après la publication
-- (tools/clement/publier_zoneart_z2_z3.ps1). Vides tant que rien n'est publié : le script ne fait alors rien.
--
-- DRY_RUN = true : rien n'est écrit, le bilan est seulement affiché.
-- Sauvegarde : ServerStorage/MapBackups/<date>_UI_zoneart_decals_avant = copie des Decals UI_ZoneArt_* déjà là (un dossier
-- vide s'il n'y en a pas), gardée telle quelle si elle existe déjà. Rejouable : un 2e passage ne trouve rien à changer.
-- Aucun script laissé dans l'UI.

local DRY_RUN = true
local IMAGE_Z2 = "" -- ex. "rbxassetid://123456789"
local IMAGE_Z3 = ""

local DEV_PLACE_ID = 131580149465482
local LAB_PLACE_ID = 97573431489081
local PARENT_PATH = { "Assets", "UI" } -- sous ReplicatedStorage
local WANTED = {
	{ Name = "UI_ZoneArt_Z2", Texture = IMAGE_Z2 },
	{ Name = "UI_ZoneArt_Z3", Texture = IMAGE_Z3 },
}

local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ChangeHistoryService = game:GetService("ChangeHistoryService")

-- Garde : Edit seulement, DEV ou LAB seulement (jamais le TEST ni une autre place).
assert(RunService:IsEdit(), "assets_zoneart_z2_z3 : à lancer en Edit, pas en Play.")
assert(
	game.PlaceId == DEV_PLACE_ID or game.PlaceId == LAB_PLACE_ID,
	`assets_zoneart_z2_z3 : place {game.PlaceId} refusée (seulement le DEV {DEV_PLACE_ID} ou le LAB {LAB_PLACE_ID}).`
)

local parent = ReplicatedStorage
for _, name in PARENT_PATH do
	parent = parent:FindFirstChild(name)
	assert(parent, `assets_zoneart_z2_z3 : ReplicatedStorage/{table.concat(PARENT_PATH, "/")} introuvable (manque {name}).`)
end
local assets = ReplicatedStorage.Assets

-- Textures valides : vides (pas publié) ou « rbxassetid://<chiffres> ».
for _, wanted in WANTED do
	assert(
		wanted.Texture == "" or string.match(wanted.Texture, "^rbxassetid://%d+$") ~= nil,
		`assets_zoneart_z2_z3 : Texture de {wanted.Name} invalide : "{wanted.Texture}" (attendu rbxassetid://<chiffres>).`
	)
end

-- Decals déjà là, n'importe où sous Assets (c'est ce que le code cherche).
local function existing(name)
	local found = {}
	for _, descendant in assets:GetDescendants() do
		if descendant.Name == name and descendant:IsA("Decal") then
			table.insert(found, descendant)
		end
	end
	return found
end

-- Bilan.
local plan = {} -- { name, decal (ou nil), texture, action }
local lines = {}
for _, wanted in WANTED do
	local decals = existing(wanted.Name)
	if #decals > 1 then
		warn(`[UI-012] {wanted.Name} : {#decals} Decals de ce nom sous Assets ; le code prend le premier trouvé. À régler à la main.`)
	end
	local decal = decals[1]
	if wanted.Texture == "" then
		table.insert(lines, `{wanted.Name} : image pas encore publiée (Texture vide), rien à faire`)
	elseif decal == nil then
		table.insert(plan, { name = wanted.Name, decal = nil, texture = wanted.Texture })
		table.insert(lines, `{wanted.Name} : créé dans Assets/{table.concat(PARENT_PATH, "/", 2)}, Texture = {wanted.Texture}`)
	elseif decal.Texture ~= wanted.Texture then
		table.insert(plan, { name = wanted.Name, decal = decal, texture = wanted.Texture })
		table.insert(lines, `{wanted.Name} : Texture "{decal.Texture}" → "{wanted.Texture}" ({decal:GetFullName()})`)
	else
		table.insert(lines, `{wanted.Name} : déjà bon ({decal:GetFullName()})`)
	end
end
print(`[UI-012] {if DRY_RUN then "DRY_RUN, rien n'est écrit" else "écriture"}`)
for _, line in lines do
	print("[UI-012] " .. line)
end
if #plan == 0 then
	print("[UI-012] Rien à faire.")
	return
end
if DRY_RUN then
	print(`[UI-012] {#plan} Decal(s) créés ou mis à jour. Passer DRY_RUN à false pour écrire.`)
	return
end

-- Sauvegarde (une seule fois : jamais écrasée).
local backups = ServerStorage:FindFirstChild("MapBackups")
if backups == nil then
	backups = Instance.new("Folder")
	backups.Name = "MapBackups"
	backups.Parent = ServerStorage
end
local backupName = `{os.date("!%Y-%m-%d")}_UI_zoneart_decals_avant`
if backups:FindFirstChild(backupName) == nil then
	local folder = Instance.new("Folder")
	folder.Name = backupName
	for _, wanted in WANTED do
		local decal = existing(wanted.Name)[1]
		if decal then
			decal:Clone().Parent = folder
		end
	end
	folder.Parent = backups
	print(`[UI-012] Sauvegarde : ServerStorage/MapBackups/{backupName} ({#folder:GetChildren()} Decal(s) déjà là)`)
else
	print(`[UI-012] Sauvegarde déjà là, gardée : ServerStorage/MapBackups/{backupName}`)
end

-- Écriture.
local countBefore = #assets:GetDescendants()
local created = 0
local recording = ChangeHistoryService:TryBeginRecording("UI-012 Decals ZoneArt")
for _, item in plan do
	local decal = item.decal
	if decal == nil then
		decal = Instance.new("Decal")
		decal.Name = item.name
		decal.Parent = parent
		created += 1
	end
	decal.Texture = item.texture
end
if recording then
	ChangeHistoryService:FinishRecording(recording, Enum.FinishRecordingOperation.Commit)
end

-- Vérification : seuls les Decals voulus sont nés ; rien d'autre sous Assets n'a bougé de nombre ; UI_Index_v3 intact.
local countAfter = #assets:GetDescendants()
local problems = 0
if countAfter ~= countBefore + created then
	problems += 1
	warn(`[UI-012] Descendants de Assets : {countBefore} avant, {countAfter} après, {created} Decal(s) attendus en plus.`)
end
for _, item in plan do
	local decals = existing(item.name)
	if #decals ~= 1 or decals[1].Texture ~= item.texture then
		problems += 1
		warn(`[UI-012] {item.name} : état final inattendu ({#decals} Decal(s)).`)
	end
end
print(
	`[UI-012] {#plan} Decal(s) ({created} créé(s)) ; `
		.. (if problems == 0 then "rien d'autre n'a changé sous Assets." else `{problems} PROBLÈME(S), voir les avertissements.`)
)
