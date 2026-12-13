--!nonstrict
-- fortune_vault_casse.luau (OBJ-019, 13/12 ; demande de Clément du 12/12, L-796 point 2).
-- Prépare la casse de la Fortune Vault dans ReplicatedStorage/Assets/Events/ENV_Event_FortuneVault : quand elle s'ouvre, la porte
-- et les deux pans de façade se cassent en 16 morceaux qui tombent et laissent voir les caisses posées sur les étagères du coffre.
--
-- Ce que le script pose (rien du contrat ne change de nom) :
--   1. Model `WindowFractured` (le nom que lit ShatterController, comme les magasins) avec `Shard_01` à `Shard_16` : 16 Parts simples,
--      invisibles (Transparency 1), ancrées, sans collision ni requête, EXACTEMENT à la place de ce qu'elles remplacent :
--        Shard_01 à _04  la porte `Window` (16 x 13 x 1,4, acier DiamondPlate, 4 plaques) ;
--        Shard_05 à _08  la roue : le moyeu doré (cylindre) et les 3 rayons (7,2 x 0,5 x 0,5, rotation 0, 60, 120) ; l'anneau de la roue
--                        et les boulons partent avec la porte (cachés), seuls les rayons tombent : « la roue casse », elle ne reste pas
--                        en disque plein devant l'ouverture ;
--        Shard_09 à _16  les pans de façade `Front_L` et `Front_R` (pierre grise, 1,2 d'épaisseur, 4 morceaux de chaque côté).
--      Chaque morceau garde la matière, la couleur et le MaterialVariant d'origine. Attributs par morceau : `BrokenTransparency` = 0 (le code
--      le montre plein, pas à 0,5 comme le verre), `Side` = -1 (tombe à gauche) ou 1 (à droite : jamais au centre, l'ouverture reste
--      dégagée), `Wave` = 1 (la porte et la roue, au premier temps) ou 2 (les pans, 0,35 s plus tard). Attributs sur le Model :
--      `PushOut` = true (les morceaux partent vers la rue) et `ClearWidth` = 8 (largeur libre à garder devant l'ouverture, en studs).
--      Le corps (sol, murs, toit, linteau, montants, Front_Top avec l'enseigne, étagères, dépôts) reste en place.
--   2. Folder `BreaksAway` : Front_L, Front_R et Hinge_0 à Hinge_5 y sont rangés (positions inchangées, ancrés) pour que le code les
--      cache à la casse comme il cache déjà `Window`. Sans ce changement de code, ils restent à l'écran (repli propre : la porte seule casse).
--   Triangles : 14 blocs (168) + un moyeu (quelques dizaines) ; rien de visible tant que la vitrine est fermée.
--
-- A lancer en Edit, par l'exécutant Studio, dans le DEV ou le LAB seulement (garde par GameId), APRES le oui de Clément.
-- DRY_RUN = true : ne fait que lister. Sauvegarde : copie du modèle dans ServerStorage/MapBackups/<date>_fortune_vault_casse_avant.
-- Rejouable : relancer refait les morceaux ; MODE = "RESTAURER" remet Front_L, Front_R et les Hinge à leur place et retire
-- WindowFractured et BreaksAway. Annulable (ChangeHistoryService). Aucun script dans le modèle.

local CHS = game:GetService("ChangeHistoryService")
local RS = game:GetService("ReplicatedStorage")
local SS = game:GetService("ServerStorage")

local DRY_RUN = true -- passer à false SEULEMENT après le oui de Clément
local MODE = "CREER" -- "CREER" ou "RESTAURER"
local BACKUP_TAG = "2026-12-13_fortune_vault_casse_avant"

-- Garde : DEV (univers 10774974820) et LAB (10779757060) seulement. Jamais TEST (10778712931) ni PROD.
local ALLOWED_GAME_IDS = { [10774974820] = "DEV", [10779757060] = "LAB" }
local VAULT_PATH = { "Assets", "Events", "ENV_Event_FortuneVault" }
local FRACTURED_NAME = "WindowFractured"
local AWAY_NAME = "BreaksAway"
local AWAY_PARTS = { "Front_L", "Front_R", "Hinge_0", "Hinge_1", "Hinge_2", "Hinge_3", "Hinge_4", "Hinge_5" }

local WALL = { color = Color3.fromRGB(118, 126, 136), material = Enum.Material.Plastic, variant = "Studs", zc = -10.4, t = 1.2 }
local STEEL = { color = Color3.fromRGB(176, 183, 192), material = Enum.Material.DiamondPlate, variant = "", zc = -10.9, t = 1.4 }
local GOLD = Color3.fromRGB(212, 172, 60)

-- Repère du modèle : pivot (0,0,0), identité, face avant vers -Z. Chaque morceau : x0, x1 (gauche à droite), y0, y1 (bas en haut), Side, Wave.
-- Les coupes sont décalées d'un côté à l'autre (pas de symétrie). Les plaques de la porte alternent gauche / droite : rien ne tombe au centre.
local SHARDS = {
	{ "Shard_01", STEEL, -8.0, -1.5, 0.45, 6.2, -1, 1 },
	{ "Shard_02", STEEL, -1.5, 8.0, 0.45, 6.2, 1, 1 },
	{ "Shard_03", STEEL, -8.0, 2.5, 6.2, 13.45, -1, 1 },
	{ "Shard_04", STEEL, 2.5, 8.0, 6.2, 13.45, 1, 1 },
	{ "Shard_05", "HUB", nil, nil, nil, nil, 1, 1 },
	{ "Shard_06", "SPOKE", 0, nil, nil, nil, -1, 1 },
	{ "Shard_07", "SPOKE", 60, nil, nil, nil, 1, 1 },
	{ "Shard_08", "SPOKE", 120, nil, nil, nil, -1, 1 },
	{ "Shard_09", WALL, -16.8, -12.0, 0.45, 6.6, -1, 2 },
	{ "Shard_10", WALL, -12.0, -8.0, 0.45, 6.6, -1, 2 },
	{ "Shard_11", WALL, -16.8, -13.3, 6.6, 19.0, -1, 2 },
	{ "Shard_12", WALL, -13.3, -8.0, 6.6, 19.0, -1, 2 },
	{ "Shard_13", WALL, 8.0, 11.6, 0.45, 7.4, 1, 2 },
	{ "Shard_14", WALL, 11.6, 16.8, 0.45, 7.4, 1, 2 },
	{ "Shard_15", WALL, 8.0, 13.0, 7.4, 19.0, 1, 2 },
	{ "Shard_16", WALL, 13.0, 16.8, 7.4, 19.0, 1, 2 },
}
-- Roue (centre de l'anneau d'origine, z des rayons et du moyeu) : rayons 7,2 x 0,5 x 0,5 ; moyeu : cylindre de 1,8 de diamètre, 1 d'épaisseur.
local WHEEL = { center = Vector3.new(0, 7, -12.05), hubZ = -12.1, spoke = Vector3.new(7.2, 0.5, 0.5), hubDiameter = 1.8, hubThickness = 1.0 }
local CLEAR_WIDTH = 8 -- passage à garder libre devant l'ouverture (demande de la critique du 13/12)

local function log(msg)
	print("[fortune_vault_casse] " .. msg)
end

local function fail(msg)
	error("[fortune_vault_casse] " .. msg, 0)
end

local envName = ALLOWED_GAME_IDS[game.GameId]
if not envName then
	fail(("GameId %d : ni le DEV ni le LAB, rien n'est fait."):format(game.GameId))
end
if game:GetService("RunService"):IsRunning() then
	fail("Lancer en Edit, pas en Play.")
end

local function find(root, path)
	local node = root
	for _, name in path do
		node = node and node:FindFirstChild(name)
	end
	return node
end

local vault = find(RS, VAULT_PATH)
if not (vault and vault:IsA("Model")) then
	fail("ReplicatedStorage/Assets/Events/ENV_Event_FortuneVault introuvable.")
end
local pivot = vault:GetPivot()
log(("%s : %s, %d enfants, MODE=%s, DRY_RUN=%s"):format(envName, vault:GetFullName(), #vault:GetChildren(), MODE, tostring(DRY_RUN)))

-- Remet à leur place les pièces rangées dans BreaksAway (utilisé par RESTAURER et avant de refaire).
local function restoreAway()
	local away = vault:FindFirstChild(AWAY_NAME)
	if away then
		for _, child in away:GetChildren() do
			log("  remis à la racine : " .. child.Name)
			if not DRY_RUN then
				child.Parent = vault
			end
		end
		if not DRY_RUN then
			away:Destroy()
		end
	end
	local old = vault:FindFirstChild(FRACTURED_NAME)
	if old then
		log("  retiré : " .. FRACTURED_NAME)
		if not DRY_RUN then
			old:Destroy()
		end
	end
end

if MODE == "RESTAURER" then
	restoreAway()
	log(DRY_RUN and "DRY_RUN : rien n'a été modifié." or "Restauré.")
	return
elseif MODE ~= "CREER" then
	fail('MODE doit valoir "CREER" ou "RESTAURER".')
end

-- Contrôle : les originaux sont bien ce que le plan suppose (le modèle n'a pas été retouché depuis la lecture du 13/12).
local function expectSize(name, size)
	local part = vault:FindFirstChild(name, true)
	if not (part and part:IsA("BasePart")) then
		fail(name .. " introuvable (déjà rangé dans BreaksAway ? lancer d'abord MODE = RESTAURER).")
	end
	if (part.Size - size).Magnitude > 0.05 then
		fail(("%s a changé de taille (%s au lieu de %s) : refaire le plan de découpe."):format(name, tostring(part.Size), tostring(size)))
	end
end
-- Rejouable : un ancien WindowFractured / BreaksAway est défait d'abord (en DRY_RUN, seulement listé).
restoreAway()
expectSize("Front_L", Vector3.new(8.8, 18.55, 1.2)) -- recherche récursive : trouvé même rangé dans BreaksAway
expectSize("Front_R", Vector3.new(8.8, 18.55, 1.2))
expectSize("Window", Vector3.new(16, 13, 1.4))

-- Contrôle : la somme des surfaces des morceaux = celle de la porte + des deux pans (aucun trou, aucun recouvrement).
local function area(s)
	return (s[4] - s[3]) * (s[6] - s[5])
end
local doorArea, wallArea = 0, 0
for _, s in SHARDS do
	if s[2] == STEEL then
		doorArea += area(s)
	elseif s[2] == WALL then
		wallArea += area(s)
	end
end
local expectDoor, expectWall = 16 * 13, 2 * 8.8 * 18.55
if math.abs(doorArea - (expectDoor - 0)) > 0.01 * expectDoor then
	-- la porte va de y 0,45 à 13,45 : 16 x 13
	fail(("surface de la porte découpée %.2f au lieu de %.2f"):format(doorArea, expectDoor))
end
if math.abs(wallArea - expectWall) > 0.01 * expectWall then
	fail(("surface des pans découpée %.2f au lieu de %.2f"):format(wallArea, expectWall))
end
log(("surfaces : porte %.2f / %.2f, pans %.2f / %.2f : OK"):format(doorArea, expectDoor, wallArea, expectWall))

for _, s in SHARDS do
	if s[2] == "HUB" then
		log(("  %s : moyeu doré (cylindre %.1f)"):format(s[1], WHEEL.hubDiameter))
	elseif s[2] == "SPOKE" then
		log(("  %s : rayon à %d degrés"):format(s[1], s[3]))
	else
		log(("  %s : %.2f x %.2f x %.1f, %s, côté %d, temps %d"):format(s[1], s[4] - s[3], s[6] - s[5], s[2].t, s[2].material.Name, s[7], s[8]))
	end
end

if DRY_RUN then
	log("DRY_RUN : rien n'a été modifié. Mettre DRY_RUN = false après le oui de Clément.")
	return
end

-- Sauvegarde (une copie du modèle avant tout changement).
local backups = SS:FindFirstChild("MapBackups")
if not backups then
	backups = Instance.new("Folder")
	backups.Name = "MapBackups"
	backups.Parent = SS
end
if not backups:FindFirstChild(BACKUP_TAG) then
	local copy = vault:Clone()
	copy.Name = BACKUP_TAG
	copy.Parent = backups
	log("sauvegarde : ServerStorage/MapBackups/" .. BACKUP_TAG)
end

local recording = CHS:TryBeginRecording("fortune_vault_casse")

-- 1. Les morceaux, à la place exacte de ce qu'ils remplacent, invisibles.
local fractured = Instance.new("Model")
fractured.Name = FRACTURED_NAME
fractured:SetAttribute("PushOut", true) -- les morceaux partent vers la rue (la vitrine n'a pas de Bounds)
fractured:SetAttribute("ClearWidth", CLEAR_WIDTH) -- largeur libre devant l'ouverture
for _, s in SHARDS do
	local part = Instance.new("Part")
	part.Name = s[1]
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Transparency = 1
	part:SetAttribute("BrokenTransparency", 0)
	part:SetAttribute("Side", s[7])
	part:SetAttribute("Wave", s[8])
	if s[2] == "HUB" then
		part.Shape = Enum.PartType.Cylinder
		part.Size = Vector3.new(WHEEL.hubThickness, WHEEL.hubDiameter, WHEEL.hubDiameter) -- le cylindre tourne autour de X
		part.Color = GOLD
		part.Material = Enum.Material.SmoothPlastic
		part.CFrame = pivot * CFrame.new(WHEEL.center.X, WHEEL.center.Y, WHEEL.hubZ) * CFrame.Angles(0, math.rad(90), 0) -- axe X vers Z
	elseif s[2] == "SPOKE" then
		part.Size = WHEEL.spoke
		part.Color = GOLD
		part.Material = Enum.Material.SmoothPlastic
		part.CFrame = pivot * CFrame.new(WHEEL.center) * CFrame.Angles(0, 0, math.rad(s[3]))
	else
		local style = s[2]
		part.Size = Vector3.new(s[4] - s[3], s[6] - s[5], style.t)
		part.Color = style.color
		part.Material = style.material
		part.MaterialVariant = style.variant
		part.CFrame = pivot * CFrame.new((s[3] + s[4]) / 2, (s[5] + s[6]) / 2, style.zc)
	end
	part.Parent = fractured
end
fractured.Parent = vault

-- 2. Ce que le code cachera à la casse, comme il cache déjà Window.
local away = Instance.new("Folder")
away.Name = AWAY_NAME
away.Parent = vault
for _, name in AWAY_PARTS do
	local part = vault:FindFirstChild(name)
	if part then
		part.Parent = away
	else
		warn("[fortune_vault_casse] " .. name .. " introuvable (ignoré)")
	end
end

if recording then
	CHS:FinishRecording(recording, Enum.FinishRecordingOperation.Commit)
end
log(("Fait : %d morceaux dans %s, %d pièces dans %s. Sauvegarder la place (save_place)."):format(#fractured:GetChildren(), FRACTURED_NAME, #away:GetChildren(), AWAY_NAME))
