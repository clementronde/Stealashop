--!nonstrict
-- vfx010_vitres_reflets.luau (VFX-010, 13/12, validé par Clément : « une vitre un peu plus opaque, environ 0,35, avec de vrais
-- reflets blancs en diagonale »). Pourquoi : les nouveaux joueurs ne voient pas que la vitre est à casser (L-827).
-- A lancer en Edit, par l'exécutant Studio, dans le DEV (ou le LAB), APRES le lot de la map MAP-036 (la réduction x0,6 change
-- la taille des vitres ; ce script lit la taille de chaque vitre au moment où il tourne). NON LANCE par l'agent VFX.
-- DRY_RUN = true (défaut) : ne change rien, liste ce qui serait fait, vitre par vitre.
--
-- Ce que le script fait, sur la pièce « Window » de chaque modèle taggé NPCStore (BasePart, Part ou MeshPart) :
--   1. Transparency -> TRANSPARENCY (0,35) ; Color -> COULEUR_VITRE (un bleu plus franc que #BFE6FF, retour de Clément 13/12 :
--      « plus bleu peut-être »). Les navires (zone 2, verre crème #EBDDB5, MAP-013c) gardent leur couleur : seule leur transparence change.
--      Les anciennes valeurs sont gardées dans les attributs VFX010_TransparencyAvant et VFX010_CouleurAvant (RESTAURER = true les remet).
--   2. Un Decal « FX_WindowGlints » (le PNG de reflets, FX_Window_Glints.png) sur la face de la vitre qui regarde la rue,
--      étiré sur toute la vitre (la vitre fait 77 x 34 ; l'image est dessinée pour ce rapport, les bandes restent à 45 degrés).
--      Face rue = le côté opposé à l'intérieur du magasin (Bounds, sinon Floor, sinon le pivot du modèle).
-- Sauvegarde : ServerStorage/MapBackups/2026-12-13_vfx010_vitres/<Magasin>/Window (copie de la vitre avant changement).
-- Jamais touché : la couleur des navires, WindowFractured et ses Shard_*, les vitres des boutiques des joueurs (Hub/Shops/PLOT_Shop_xx/PlotDoor/Window :
-- des Model à deux vantaux, pas des NPCStore), Highlight (aucun), Reflectance, Material, CanCollide.
-- Idempotent : relancé, il remet les mêmes valeurs sans doubler le Decal ni écraser la valeur d'origine ni la sauvegarde.
-- Annulable : ChangeHistoryService (Ctrl+Z), ou RESTAURER = true, ou la copie de sauvegarde.
--
-- Avant de lancer en écriture : publier le PNG (tools/clement/publier_vitre_reflets.ps1), coller l'ID dans GLINT_TEXTURE.
-- Le Decal ne suit PAS le LocalTransparencyModifier de la vitre : sans la ligne de liaison de VFX-010.md (Cantin), les reflets
-- resteraient en l'air quand la vitre casse ou se creuse. A lancer donc seulement quand Cantin a fait la ligne de liaison
-- (ou en DEV pour juger le rendu, sachant que la casse laissera les reflets en l'air).

local DRY_RUN = true -- passer à false SEULEMENT après le oui de Clément
local RESTAURER = false -- true : remet la transparence d'avant et retire les Decals de reflets
local TRANSPARENCY = 0.35
local COULEUR_VITRE = Color3.fromHex("#7CC0FF") -- variantes de la planche apercu_vitre_bleus.png : A #9FD3FF, B #7CC0FF, C #5AA8F0 ; nil = ne pas toucher la couleur
local GLINT_TEXTURE = "rbxassetid://106878056405528" -- publié le 13/12 par Clément ; ID du PNG publié (nombre ou rbxassetid://...). Vide : écriture refusée, sauf SANS_REFLETS
local SANS_REFLETS = false -- true : seulement la transparence, pas de Decal
local SEULEMENT = "" -- nom d'un magasin (ex. "STORE_Z1_Superette") : un essai sur une seule vitre avant de généraliser
local DECAL_NAME = "FX_WindowGlints"
local ASPECT_REFERENCE = 77 / 34 -- rapport pour lequel le PNG est dessiné
local ASPECT_TOLERANCE = 0.15 -- au-delà, un avertissement : les bandes ne seront plus à 45 degrés
local BACKUP_NAME = "2026-12-13_vfx010_vitres"

local DEV_PLACE_ID = 131580149465482
local LAB_PLACE_ID = 97573431489081

local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local CollectionService = game:GetService("CollectionService")
local InsertService = game:GetService("InsertService")
local ChangeHistoryService = game:GetService("ChangeHistoryService")

-- Garde : Edit seulement, DEV ou LAB seulement (jamais le TEST ni la PROD).
assert(RunService:IsEdit(), "vfx010 : à lancer en Edit, pas en Play.")
assert(
	game.PlaceId == DEV_PLACE_ID or game.PlaceId == LAB_PLACE_ID,
	`vfx010 : place {game.PlaceId} refusée (seulement le DEV {DEV_PLACE_ID} ou le LAB {LAB_PLACE_ID}).`
)

local function say(text: string)
	print("[vfx010] " .. text)
end

---------------------------------------------------------------- texture

-- Un ID de Decal publié par l'API (publier_vitre_reflets.ps1) n'est pas l'ID de l'image : LoadAsset rend le Decal, on lit son Texture.
local function resolveTexture(raw: string): string?
	local digits = string.match(raw, "%d+")
	if digits == nil then
		return nil
	end
	local ok, model = pcall(function()
		return InsertService:LoadAsset(tonumber(digits))
	end)
	if ok and model then
		local decal = model:FindFirstChildWhichIsA("Decal", true)
		local texture = if decal then decal.Texture else nil
		model:Destroy()
		if texture and texture ~= "" then
			return texture
		end
	end
	return "rbxassetid://" .. digits -- repli : l'ID donné est déjà celui de l'image
end

local textureUrl: string? = nil
if not RESTAURER and not SANS_REFLETS then
	if GLINT_TEXTURE == "" then
		if DRY_RUN then
			say("GLINT_TEXTURE est vide : le DRY_RUN continue, mais l'écriture sera refusée tant qu'il n'y a pas d'ID.")
		else
			error("vfx010 : GLINT_TEXTURE est vide (publier le PNG d'abord), ou mettre SANS_REFLETS = true.")
		end
	else
		textureUrl = resolveTexture(GLINT_TEXTURE)
		say("texture : " .. tostring(textureUrl))
	end
end

---------------------------------------------------------------- vitrines

-- Le navire garde son verre crème (MAP-013c) : reconnu au nom du magasin ou à l'attribut que MAP-013c a posé sur la vitre.
local function isNavire(store: Instance, window: Instance): boolean
	return string.find(string.lower(store.Name), "navire", 1, true) ~= nil or window:GetAttribute("MAP013C_ColorAvant") ~= nil
end

local function insideMap(instance: Instance): boolean
	local map = workspace:FindFirstChild("Map")
	return map ~= nil and instance:IsDescendantOf(map)
end

-- La pièce Window d'un magasin PNJ, comme le fait WindowService (enfant direct d'abord, sinon en profondeur), jamais dans WindowFractured.
local function windowOf(store: Instance): Instance?
	local found = store:FindFirstChild("Window")
	if found == nil then
		for _, d in store:GetDescendants() do
			if d.Name == "Window" and not d:FindFirstAncestor("WindowFractured") then
				found = d
				break
			end
		end
	end
	return found
end

local function interiorPoint(store: Model): Vector3
	local bounds = store:FindFirstChild("Bounds")
	if bounds and bounds:IsA("BasePart") then
		return bounds.Position
	end
	local floor = store:FindFirstChild("Floor")
	if floor and floor:IsA("BasePart") then
		return floor.Position
	end
	return store:GetPivot().Position
end

-- Face de la vitre qui regarde la rue : sur une Part, Front = -Z local et Back = +Z local ; l'intérieur est du côté opposé.
local function streetFace(window: BasePart, store: Model): Enum.NormalId?
	local sizes = { window.Size.X, window.Size.Y, window.Size.Z }
	table.sort(sizes)
	if window.Size.Z > sizes[1] + 0.001 then
		return nil -- l'épaisseur n'est pas sur l'axe Z : pas une vitre à plat, on ne devine pas
	end
	local localInside = window.CFrame:PointToObjectSpace(interiorPoint(store))
	if math.abs(localInside.Z) < 1 then
		return nil -- le point de repère est dans le plan de la vitre : on ne sait pas dire
	end
	return if localInside.Z > 0 then Enum.NormalId.Front else Enum.NormalId.Back
end

local backupFolder: Folder? = nil
local function backup(): Folder
	if backupFolder then
		return backupFolder
	end
	local maps = ServerStorage:FindFirstChild("MapBackups")
	if maps == nil then
		maps = Instance.new("Folder")
		maps.Name = "MapBackups"
		maps.Parent = ServerStorage
	end
	local folder = maps:FindFirstChild(BACKUP_NAME)
	if folder == nil then
		folder = Instance.new("Folder")
		folder.Name = BACKUP_NAME
		folder.Parent = maps
	end
	backupFolder = folder
	return folder
end

local function backupWindow(store: Instance, window: BasePart): boolean
	local root = backup()
	local key = store:GetFullName():gsub("^Workspace%.Map%.", "")
	for _, existing in root:GetChildren() do
		if existing:GetAttribute("VFX010_Source") == key then
			return true -- déjà sauvegardée : on ne l'écrase pas (la copie garde l'état d'origine)
		end
	end
	local copy = window:Clone()
	if copy == nil then
		return false
	end
	local holder = Instance.new("Folder")
	holder.Name = store.Name
	holder:SetAttribute("VFX010_Source", key)
	copy.Parent = holder
	holder.Parent = root
	return true
end

---------------------------------------------------------------- passage

local stores = {}
for _, tagged in CollectionService:GetTagged("NPCStore") do
	if tagged:IsA("Model") and insideMap(tagged) and (SEULEMENT == "" or tagged.Name == SEULEMENT) then
		table.insert(stores, tagged)
	end
end
table.sort(stores, function(a, b)
	return a:GetFullName() < b:GetFullName()
end)
say(`{#stores} magasin(s) NPCStore, {RESTAURER and "RESTAURER" or "pose"}, {DRY_RUN and "DRY_RUN (rien n'est écrit)" or "ECRITURE"}`)

local recording = nil
if not DRY_RUN then
	recording = ChangeHistoryService:TryBeginRecording("VFX-010 vitres", "VFX-010 vitres")
end

local nOk, nSkip, nWarn = 0, 0, 0
for _, store in stores do
	local window = windowOf(store)
	local label = store.Name
	if window == nil or not window:IsA("BasePart") then
		say(`[SAUTE] {label} : pas de Window en pièce (Part ou MeshPart)`)
		nSkip += 1
		continue
	end
	local size = window.Size
	local aspect = size.X / size.Y
	local face = streetFace(window, store)
	local warnings = {}
	if window.Material ~= Enum.Material.Glass then
		table.insert(warnings, `matériau {window.Material.Name} (pas Glass : ShatterController ne la prendrait pas)`)
	end
	if face == nil then
		table.insert(warnings, "face rue introuvable (Front par défaut)")
		face = Enum.NormalId.Front
	end
	if math.abs(aspect / ASPECT_REFERENCE - 1) > ASPECT_TOLERANCE then
		table.insert(warnings, `rapport {string.format("%.2f", aspect)} (PNJ dessiné pour {string.format("%.2f", ASPECT_REFERENCE)}) : les bandes ne seront plus à 45 degrés`)
	end
	local before = window:GetAttribute("VFX010_TransparencyAvant")
	local colorBefore = window:GetAttribute("VFX010_CouleurAvant")
	local recolor = COULEUR_VITRE ~= nil and not isNavire(store, window)
	local current = window.Transparency
	local line = `{label} : {string.format("%.1f x %.1f x %.2f", size.X, size.Y, size.Z)}, transparence {string.format("%.2f", current)}`
	if RESTAURER then
		local target = if type(before) == "number" then before else current
		line ..= ` -> {string.format("%.2f", target)}, Decal retiré`
		if not DRY_RUN then
			window.Transparency = target
			window:SetAttribute("VFX010_TransparencyAvant", nil)
			if typeof(colorBefore) == "Color3" then
				window.Color = colorBefore
			end
			window:SetAttribute("VFX010_CouleurAvant", nil)
			local decal = window:FindFirstChild(DECAL_NAME)
			if decal then
				decal:Destroy()
			end
		end
	else
		line ..= ` -> {string.format("%.2f", TRANSPARENCY)}, couleur {if recolor then "#" .. (COULEUR_VITRE :: Color3):ToHex() else "inchangée" .. (if COULEUR_VITRE ~= nil then " (navire)" else "")}, reflets face {face.Name}`
		if not DRY_RUN then
			if not backupWindow(store, window) then
				say(`[ECHEC] {label} : sauvegarde impossible, vitre non touchée`)
				nSkip += 1
				continue
			end
			if type(before) ~= "number" then
				window:SetAttribute("VFX010_TransparencyAvant", current)
			end
			window.Transparency = TRANSPARENCY
			if recolor then
				if typeof(colorBefore) ~= "Color3" then
					window:SetAttribute("VFX010_CouleurAvant", window.Color)
				end
				window.Color = COULEUR_VITRE :: Color3
			end
			if not SANS_REFLETS then
				local decal = window:FindFirstChild(DECAL_NAME)
				if decal == nil or not decal:IsA("Decal") then
					if decal then
						decal:Destroy()
					end
					decal = Instance.new("Decal")
					decal.Name = DECAL_NAME
				end
				decal.Face = face
				decal.Texture = textureUrl
				decal.Color3 = Color3.new(1, 1, 1)
				decal.Transparency = 0
				decal:SetAttribute("VFX010", true)
				decal.Parent = window
			end
		end
	end
	if #warnings > 0 then
		nWarn += 1
		line ..= "  [ATTENTION] " .. table.concat(warnings, " ; ")
	end
	say(line)
	nOk += 1
end

if recording then
	ChangeHistoryService:FinishRecording(recording, Enum.FinishRecordingOperation.Commit)
end
say(`{nOk} vitre(s) traitée(s), {nSkip} sautée(s), {nWarn} avertissement(s). {DRY_RUN and "DRY_RUN : rien n'a été écrit. Mettre DRY_RUN = false pour écrire." or "Fait. Sauvegarde : ServerStorage/MapBackups/" .. BACKUP_NAME}`)
