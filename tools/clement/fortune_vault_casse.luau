--!nonstrict
-- fortune_vault_casse.luau (OBJ-019 v3, 13/12 soir ; demande de Clément : « la casse du vault doit casser tous les murs, le plafond et les
-- portes. Il ne reste que le sol et les étagères », pour qu'on voie les caisses au sol ; suite de L-796 point 2 et L-814).
-- Remplace la v2 (jamais lancée). Prépare la casse de la Fortune Vault dans ReplicatedStorage/Assets/Events/ENV_Event_FortuneVault :
-- quand elle s'ouvre, TOUT ce qui l'enferme se casse en 40 morceaux qui tombent vers l'extérieur ; il reste le sol, les étagères, les dépôts,
-- les lingots et les caisses.
--
-- Ce que le script pose (rien du contrat ne change de nom) :
--   1. Model `WindowFractured` (le nom que lit ShatterController, comme les magasins, au plus 40 morceaux) avec `Shard_01` à `Shard_40` :
--      40 Parts simples, invisibles (Transparency 1), ancrées, sans collision ni requête, EXACTEMENT à la place de ce qu'elles remplacent,
--      matière, couleur et MaterialVariant d'origine :
--        Shard_01 à _08  la porte `Window` (4 plaques d'acier) et la roue (moyeu et 3 rayons dorés ; l'anneau et les boulons partent avec la porte) ;
--        Shard_09 à _24  la façade : les deux pans `Front_L` et `Front_R` (8), `Front_Top` (2), l'enseigne `VaultSign` (2), les montants
--                        `Jamb_L` et `Jamb_R` (2), le linteau `Lintel` (2) ;
--        Shard_25 à _34  les murs : `Wall_L` (3), `Wall_R` (3), `Wall_Back` (4) ;
--        Shard_35 à _40  le toit `Roof` (4 quarts) et la bande d'or `GoldBand` (2 moitiés).
--      Attributs par morceau : `BrokenTransparency` = 0 (le code le montre plein), `Dir` (Vector3 horizontal, norme 1, dans le repère du
--      modèle : pivot, face avant vers -Z) = direction de chute, toujours vers l'EXTERIEUR (jamais sur les étagères ni les caisses),
--      `Lift` (0 à 1) = part de la vitesse montante (le toit est lancé, les murs basculent), `Wave` (1 à 4) = temps de la casse :
--      1 porte et roue, 2 façade, 3 murs, 4 toit. Attribut du Model : `UseDir` = true (le code suit `Dir` au lieu de pousser vers l'intérieur).
--   2. Folder `BreaksAway` : tout ce que le code doit cacher à la casse (Transparency 1, sans collision, sans requête) : Wall_L, Wall_R,
--      Wall_Back, Roof, GoldBand, Front_L, Front_R, Front_Top, Jamb_L, Jamb_R, Lintel, VaultSign, Hinge_0 à Hinge_5, CeilingLight_1 et _2
--      et les 40 casiers Deposit_<i>_<j> collés au mur du fond (ils flotteraient sans lui) (positions inchangées, ancrés). `Window` reste où il
--      est : le code le cache déjà.
--   RESTE EN PLACE : Floor, HazardStep_0 à _9 (bandes au sol), les étagères (RackBoard, RackPost, RackTop), GoldBar_*, les
--   LootSpawn_01 à _08, HealthBarPoint, OutlineHighlight. Les caisses sont posées par le code au lancement de l'événement.
--   Triangles : 39 blocs (468) + un moyeu (environ 60) : environ 530, invisibles tant que la vitrine est fermée.
--
-- A lancer en Edit, par l'exécutant Studio, dans le DEV ou le LAB seulement (garde par GameId), APRES le oui de Clément.
-- DRY_RUN = true : ne fait que lister et contrôler. Sauvegarde : copie du modèle dans ServerStorage/MapBackups/<BACKUP_TAG>.
-- Rejouable : relancer refait les morceaux ; MODE = "RESTAURER" remet tout dans le modèle et retire WindowFractured et BreaksAway.
-- Annulable (ChangeHistoryService). Aucun script dans le modèle. Table des morceaux générée par tools/clement/fortune_vault_v3_pieces.py.

local CHS = game:GetService("ChangeHistoryService")
local RS = game:GetService("ReplicatedStorage")
local SS = game:GetService("ServerStorage")

local DRY_RUN = true -- passer à false SEULEMENT après le oui de Clément
local MODE = "CREER" -- "CREER" ou "RESTAURER"
local BACKUP_TAG = "2026-12-13_fortune_vault_casse_v3_avant"

-- Garde : DEV (univers 10774974820) et LAB (10779757060) seulement. Jamais TEST (10778712931) ni PROD.
local ALLOWED_GAME_IDS = { [10774974820] = "DEV", [10779757060] = "LAB" }
local VAULT_PATH = { "Assets", "Events", "ENV_Event_FortuneVault" }
local FRACTURED_NAME = "WindowFractured"
local AWAY_NAME = "BreaksAway"
local AWAY_PARTS = {
	"Wall_L", "Wall_R", "Wall_Back", "Roof", "GoldBand", "Front_L", "Front_R", "Front_Top", "Jamb_L", "Jamb_R", "Lintel", "VaultSign",
	"Hinge_0", "Hinge_1", "Hinge_2", "Hinge_3", "Hinge_4", "Hinge_5", "CeilingLight_1", "CeilingLight_2",
}
local MAX_SHARDS = 40 -- comme les vitrines des magasins (Shard_01 à Shard_40)

-- Tailles lues dans le DEV le 13/12 : le script refuse d'agir si le modèle a changé depuis.
local EXPECTED = {
	Wall_L = Vector3.new(1.2, 18.55, 22), Wall_R = Vector3.new(1.2, 18.55, 22), Wall_Back = Vector3.new(33.6, 18.55, 1.2),
	Roof = Vector3.new(36.8, 1.2, 22.8), GoldBand = Vector3.new(37, 0.5, 23.2), Front_L = Vector3.new(8.8, 18.55, 1.2),
	Front_R = Vector3.new(8.8, 18.55, 1.2), Front_Top = Vector3.new(16, 5.55, 1.2), Jamb_L = Vector3.new(1.6, 14.15, 2),
	Jamb_R = Vector3.new(1.6, 14.15, 2), Lintel = Vector3.new(19.2, 1.15, 2), VaultSign = Vector3.new(22, 3.2, 0.35),
	Window = Vector3.new(16, 13, 1.4), Floor = Vector3.new(36, 0.45, 22),
}

local STYLES = {
	STEEL = { color = Color3.fromRGB(176, 183, 192), material = Enum.Material.DiamondPlate, variant = "" },
	STONE = { color = Color3.fromRGB(118, 126, 136), material = Enum.Material.Plastic, variant = "Studs" },
	DARK = { color = Color3.fromRGB(66, 72, 82), material = Enum.Material.Plastic, variant = "Studs" },
	SIGN = { color = Color3.fromRGB(30, 32, 38), material = Enum.Material.SmoothPlastic, variant = "" },
	GOLD = { color = Color3.fromRGB(212, 172, 60), material = Enum.Material.SmoothPlastic, variant = "" },
	HUB = { color = Color3.fromRGB(212, 172, 60), material = Enum.Material.SmoothPlastic, variant = "" },
	SPOKE = { color = Color3.fromRGB(212, 172, 60), material = Enum.Material.SmoothPlastic, variant = "" },
}

-- nom, style, centre, taille, Dir x, Dir z, Lift, Wave, repère (repère du modèle : pivot, face avant vers -Z)
local SHARDS = {
	{ "Shard_01", "STEEL", Vector3.new(-4.750, 3.325, -10.900), Vector3.new(6.500, 5.750, 1.400), -0.50, -0.87, 0.35, 1, "door" },
	{ "Shard_02", "STEEL", Vector3.new(3.250, 3.325, -10.900), Vector3.new(9.500, 5.750, 1.400), 0.50, -0.87, 0.35, 1, "door" },
	{ "Shard_03", "STEEL", Vector3.new(-2.750, 9.825, -10.900), Vector3.new(10.500, 7.250, 1.400), -0.50, -0.87, 0.35, 1, "door" },
	{ "Shard_04", "STEEL", Vector3.new(5.250, 9.825, -10.900), Vector3.new(5.500, 7.250, 1.400), 0.50, -0.87, 0.35, 1, "door" },
	{ "Shard_05", "HUB", Vector3.new(0.000, 7.000, -12.100), Vector3.new(1.000, 1.800, 1.800), 0.50, -0.87, 0.35, 1, "wheel" },
	{ "Shard_06", "SPOKE", Vector3.new(0.000, 7.000, -12.050), Vector3.new(7.200, 0.500, 0.500), -0.50, -0.87, 0.35, 1, "spoke0" },
	{ "Shard_07", "SPOKE", Vector3.new(0.000, 7.000, -12.050), Vector3.new(7.200, 0.500, 0.500), 0.50, -0.87, 0.35, 1, "spoke60" },
	{ "Shard_08", "SPOKE", Vector3.new(0.000, 7.000, -12.050), Vector3.new(7.200, 0.500, 0.500), -0.50, -0.87, 0.35, 1, "spoke120" },
	{ "Shard_09", "STONE", Vector3.new(-14.400, 3.525, -10.400), Vector3.new(4.800, 6.150, 1.200), -0.80, -0.60, 0.25, 2, "pan" },
	{ "Shard_10", "STONE", Vector3.new(-10.000, 3.525, -10.400), Vector3.new(4.000, 6.150, 1.200), -0.80, -0.60, 0.25, 2, "pan" },
	{ "Shard_11", "STONE", Vector3.new(-15.050, 12.800, -10.400), Vector3.new(3.500, 12.400, 1.200), -0.80, -0.60, 0.25, 2, "pan" },
	{ "Shard_12", "STONE", Vector3.new(-10.650, 12.800, -10.400), Vector3.new(5.300, 12.400, 1.200), -0.80, -0.60, 0.25, 2, "pan" },
	{ "Shard_13", "STONE", Vector3.new(9.800, 3.925, -10.400), Vector3.new(3.600, 6.950, 1.200), 0.80, -0.60, 0.25, 2, "pan" },
	{ "Shard_14", "STONE", Vector3.new(14.200, 3.925, -10.400), Vector3.new(5.200, 6.950, 1.200), 0.80, -0.60, 0.25, 2, "pan" },
	{ "Shard_15", "STONE", Vector3.new(10.500, 13.200, -10.400), Vector3.new(5.000, 11.600, 1.200), 0.80, -0.60, 0.25, 2, "pan" },
	{ "Shard_16", "STONE", Vector3.new(14.900, 13.200, -10.400), Vector3.new(3.800, 11.600, 1.200), 0.80, -0.60, 0.25, 2, "pan" },
	{ "Shard_17", "STONE", Vector3.new(-4.000, 16.225, -10.400), Vector3.new(8.000, 5.550, 1.200), -0.70, -0.70, 0.25, 2, "top" },
	{ "Shard_18", "STONE", Vector3.new(4.000, 16.225, -10.400), Vector3.new(8.000, 5.550, 1.200), 0.70, -0.70, 0.25, 2, "top" },
	{ "Shard_19", "SIGN", Vector3.new(-5.500, 16.800, -11.175), Vector3.new(11.000, 3.200, 0.350), -0.70, -0.70, 0.25, 2, "sign" },
	{ "Shard_20", "SIGN", Vector3.new(5.500, 16.800, -11.175), Vector3.new(11.000, 3.200, 0.350), 0.70, -0.70, 0.25, 2, "sign" },
	{ "Shard_21", "DARK", Vector3.new(-8.800, 7.525, -10.800), Vector3.new(1.600, 14.150, 2.000), -0.80, -0.60, 0.15, 2, "jamb" },
	{ "Shard_22", "DARK", Vector3.new(8.800, 7.525, -10.800), Vector3.new(1.600, 14.150, 2.000), 0.80, -0.60, 0.15, 2, "jamb" },
	{ "Shard_23", "DARK", Vector3.new(-4.800, 14.025, -10.800), Vector3.new(9.600, 1.150, 2.000), -0.70, -0.70, 0.25, 2, "lintel" },
	{ "Shard_24", "DARK", Vector3.new(4.800, 14.025, -10.800), Vector3.new(9.600, 1.150, 2.000), 0.70, -0.70, 0.25, 2, "lintel" },
	{ "Shard_25", "STONE", Vector3.new(-17.400, 9.725, -7.250), Vector3.new(1.200, 18.550, 7.500), -1.00, -0.25, 0.15, 3, "wallL" },
	{ "Shard_26", "STONE", Vector3.new(-17.400, 9.725, 0.250), Vector3.new(1.200, 18.550, 7.500), -1.00, 0.00, 0.15, 3, "wallL" },
	{ "Shard_27", "STONE", Vector3.new(-17.400, 9.725, 7.500), Vector3.new(1.200, 18.550, 7.000), -1.00, 0.25, 0.15, 3, "wallL" },
	{ "Shard_28", "STONE", Vector3.new(17.400, 9.725, -7.250), Vector3.new(1.200, 18.550, 7.500), 1.00, -0.25, 0.15, 3, "wallR" },
	{ "Shard_29", "STONE", Vector3.new(17.400, 9.725, 0.250), Vector3.new(1.200, 18.550, 7.500), 1.00, 0.00, 0.15, 3, "wallR" },
	{ "Shard_30", "STONE", Vector3.new(17.400, 9.725, 7.500), Vector3.new(1.200, 18.550, 7.000), 1.00, 0.25, 0.15, 3, "wallR" },
	{ "Shard_31", "STONE", Vector3.new(-12.600, 9.725, 10.400), Vector3.new(8.400, 18.550, 1.200), -0.25, 1.00, 0.15, 3, "back" },
	{ "Shard_32", "STONE", Vector3.new(-4.200, 9.725, 10.400), Vector3.new(8.400, 18.550, 1.200), -0.10, 1.00, 0.15, 3, "back" },
	{ "Shard_33", "STONE", Vector3.new(4.200, 9.725, 10.400), Vector3.new(8.400, 18.550, 1.200), 0.10, 1.00, 0.15, 3, "back" },
	{ "Shard_34", "STONE", Vector3.new(12.600, 9.725, 10.400), Vector3.new(8.400, 18.550, 1.200), 0.25, 1.00, 0.15, 3, "back" },
	{ "Shard_35", "DARK", Vector3.new(-9.200, 19.600, -5.700), Vector3.new(18.400, 1.200, 11.400), -0.70, -0.70, 0.90, 4, "roof" },
	{ "Shard_36", "DARK", Vector3.new(-9.200, 19.600, 5.700), Vector3.new(18.400, 1.200, 11.400), -0.70, 0.70, 0.90, 4, "roof" },
	{ "Shard_37", "DARK", Vector3.new(9.200, 19.600, -5.700), Vector3.new(18.400, 1.200, 11.400), 0.70, -0.70, 0.90, 4, "roof" },
	{ "Shard_38", "DARK", Vector3.new(9.200, 19.600, 5.700), Vector3.new(18.400, 1.200, 11.400), 0.70, 0.70, 0.90, 4, "roof" },
	{ "Shard_39", "GOLD", Vector3.new(-9.250, 18.850, 0.000), Vector3.new(18.500, 0.500, 23.200), -1.00, 0.00, 0.90, 4, "band" },
	{ "Shard_40", "GOLD", Vector3.new(9.250, 18.850, 0.000), Vector3.new(18.500, 0.500, 23.200), 1.00, 0.00, 0.90, 4, "band" },
}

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

-- Remet à leur place les pièces rangées dans BreaksAway (utilisé par RESTAURER et avant de refaire) et retire WindowFractured.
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

-- Rejouable : un ancien WindowFractured / BreaksAway est défait d'abord (en DRY_RUN, seulement listé).
restoreAway()

-- Contrôle 1 : les originaux sont bien ce que le plan suppose (le modèle n'a pas été retouché depuis la lecture du 13/12).
for name, size in EXPECTED do
	local part = vault:FindFirstChild(name, true) -- récursif : trouvé même rangé dans BreaksAway
	if not (part and part:IsA("BasePart")) then
		fail(name .. " introuvable (déjà rangé ailleurs ? lancer d'abord MODE = RESTAURER).")
	end
	if (part.Size - size).Magnitude > 0.05 then
		fail(("%s a changé de taille (%s au lieu de %s) : refaire le plan de découpe."):format(name, tostring(part.Size), tostring(size)))
	end
end
for _, name in AWAY_PARTS do
	if not vault:FindFirstChild(name, true) then
		warn("[fortune_vault_casse] " .. name .. " introuvable (ignoré)")
	end
end

-- Contrôle 2 : nombre de morceaux, temps, directions vers l'extérieur (aucune chute vers les étagères ni les caisses).
if #SHARDS > MAX_SHARDS then
	fail(("%d morceaux, au plus %d."):format(#SHARDS, MAX_SHARDS))
end
local perWave = { 0, 0, 0, 0 }
local blocks = 0
for _, s in SHARDS do
	local center, dx, dz, wave = s[3], s[5], s[6], s[8]
	if wave < 1 or wave > 4 then
		fail(s[1] .. " : temps hors de 1 à 4.")
	end
	perWave[wave] += 1
	local len = math.sqrt(dx * dx + dz * dz)
	if len < 0.5 then
		fail(s[1] .. " : direction nulle.")
	end
	if center.X * dx + center.Z * dz < -0.001 then
		fail(s[1] .. " : la direction va vers le centre du coffre (étagères et caisses) : refaire la table.")
	end
	blocks += if s[2] == "HUB" then 5 else 1
end
log(("%d morceaux (porte et roue %d, façade %d, murs %d, toit %d), directions toutes vers l'extérieur : OK."):format(#SHARDS, perWave[1], perWave[2], perWave[3], perWave[4]))
local deposits = 0
for _, child in vault:GetChildren() do
	if child:IsA("BasePart") and child.Name:match("^Deposit_%d+_%d+$") then
		deposits += 1
	end
end
log("reste en place : Floor, HazardStep_*, étagères (Rack*), GoldBar_*, LootSpawn_*, OutlineHighlight ; caché à la casse : " .. #AWAY_PARTS .. " pièces + " .. deposits .. " casiers Deposit_* (BreaksAway) + Window")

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

local recording = CHS:TryBeginRecording("fortune_vault_casse_v3")

-- 1. Les morceaux, à la place exacte de ce qu'ils remplacent, invisibles.
local fractured = Instance.new("Model")
fractured.Name = FRACTURED_NAME
fractured:SetAttribute("UseDir", true) -- le code suit Dir (vers l'extérieur) au lieu de pousser vers l'intérieur
for _, s in SHARDS do
	local style = STYLES[s[2]]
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
	part.Color = style.color
	part.Material = style.material
	part.MaterialVariant = style.variant
	if s[2] == "HUB" then
		part.Shape = Enum.PartType.Cylinder
		part.Size = s[4] -- (épaisseur, diamètre, diamètre) : le cylindre tourne autour de X
		part.CFrame = pivot * CFrame.new(s[3]) * CFrame.Angles(0, math.rad(90), 0) -- axe X vers Z
	elseif s[2] == "SPOKE" then
		part.Size = s[4]
		part.CFrame = pivot * CFrame.new(s[3]) * CFrame.Angles(0, 0, math.rad(tonumber(s[9]:match("spoke(%d+)")) or 0))
	else
		part.Size = s[4]
		part.CFrame = pivot * CFrame.new(s[3])
	end
	part:SetAttribute("BrokenTransparency", 0)
	part:SetAttribute("Dir", Vector3.new(s[5], 0, s[6]).Unit)
	part:SetAttribute("Lift", s[7])
	part:SetAttribute("Wave", s[8])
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
	end
end
-- Les 40 casiers Deposit_<i>_<j> sont collés au mur du fond (z 9,65) : ils partent avec lui, sinon ils flotteraient.
for _, child in vault:GetChildren() do
	if child:IsA("BasePart") and child.Name:match("^Deposit_%d+_%d+$") then
		child.Parent = away
	end
end

if recording then
	CHS:FinishRecording(recording, Enum.FinishRecordingOperation.Commit)
end
log(("Fait : %d morceaux dans %s, %d pièces dans %s. Sauvegarder la place (save_place)."):format(#fractured:GetChildren(), FRACTURED_NAME, #away:GetChildren(), AWAY_NAME))
