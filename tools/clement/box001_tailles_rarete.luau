--!nonstrict
-- box001_tailles_rarete.luau (BOX-001, 13/12 soir ; demande de Clément : « des tailles crescendo de box pour que la mythique soit beaucoup
-- plus grosse qu'une commune »).
-- Met chaque colis de ReplicatedStorage/Assets/Boxes (BOX_Z<n>_<Rareté> et BOX_<Rareté> de repli) à une taille qui MONTE avec la rareté,
-- par Model:ScaleTo autour du pivot bas-centre (le colis reste posé sur son ShelfSlot), même méthode que assembler_caisses_zones.luau
-- (ECHELLE_SEULEMENT). La taille d'un colis = son « taille moyenne » S, racine cubique de large x profond x haut, en studs. Même S pour
-- une même rareté dans toutes les zones : un cageot plat de la zone 4 et un cadeau haut de la zone 3 se lisent aussi gros l'un que l'autre.
-- Aucun triangle ne change (ScaleTo). Noms, Body, CarryAttachment, LabelPoint, Lid, Tint, Inside : intacts.
--
-- v2 (13/12 soir, retour de Clément : « réduire la taille de la plus petite boîte et partir de ça ») : la base est le Commun à 75 % de la
-- première proposition (S 1,8 au lieu de 2,4), la progression ne change pas.
-- Table (S en studs ; facteur par rapport au Commun) :
--   Common 1.8 (x1.00), Uncommon 2.106 (x1.17), Rare 2.484 (x1.38), Epic 2.934 (x1.63), Legendary 3.528 (x1.96), Mythic 4.284 (x2.38), Secret 5.184 (x2.88).
--   Plancher MIN_SIDE : la plus petite dimension d'un colis ne descend jamais sous 1,5 stud (lisible et cliquable à côté d'un R15 de 5 studs) ;
--   il ne joue que pour les Communs plats (le Commun de repli passe de S 1,8 à 1,9).
--   Divine : non touché (des ailes de 3,15 de large à l'échelle 1 ; aucun objet encore).
--   Standard, Premium, Luxe : non touchés.
-- Plafond de profondeur par zone (DEPTH_CAP) : la zone 1 a des étagères de 3 studs de profondeur (MAP-032) : profondeur 2,9 au plus.
--
-- À lancer en Edit, par l'exécutant Studio, dans le DEV ou le LAB seulement (garde par GameId), APRES le oui de Clément.
-- DRY_RUN = true : ne fait que lister (échelle actuelle -> cible, tailles avant -> après) et contrôler les rayons des magasins :
--   pour chaque magasin, l'écart au plus proche voisin (ShelfSlot à ShelfSlot) et la hauteur libre au-dessus de chaque ShelfSlot (rayon vers
--   le haut), comparés aux plus gros colis prévus pour la zone (ZONE_RARITIES). Une ligne ATTENTION dit ce qui ne tient pas : ne rien écrire
--   avant de l'avoir lue avec Clément.
-- Sauvegarde : copie du dossier Boxes dans ServerStorage/MapBackups/<BACKUP_TAG> ; aussi l'attribut BoxScaleAvant (échelle d'avant, posé
-- une seule fois) : MODE = "RESTAURER" remet chaque colis à son échelle d'avant. Rejouable (ScaleTo est absolu : relancer ne cumule pas).
-- Annulable (ChangeHistoryService). Aucun script dans un modèle.

local CHS = game:GetService("ChangeHistoryService")
local RS = game:GetService("ReplicatedStorage")
local SS = game:GetService("ServerStorage")

local DRY_RUN = true -- passer à false SEULEMENT après le oui de Clément
local MODE = "TAILLER" -- "TAILLER" ou "RESTAURER"
local BACKUP_TAG = "2026-12-13_BOX001_tailles_avant"

-- Garde : DEV (univers 10774974820) et LAB (10779757060) seulement. Jamais TEST (10778712931) ni PROD.
local ALLOWED_GAME_IDS = { [10774974820] = "DEV", [10779757060] = "LAB" }

local TARGET_S = { Common = 1.8, Uncommon = 2.106, Rare = 2.484, Epic = 2.934, Legendary = 3.528, Mythic = 4.284, Secret = 5.184 }
local MIN_SIDE = 1.5 -- plus petite dimension minimale d'un colis (studs)
local DEPTH_CAP = { [1] = 2.9 } -- zone -> profondeur maximale (studs)
local ZONE_RARITIES = { -- L-643 : raretés tirées par zone (le plus gros colis d'une zone sert aux contrôles)
	[1] = { "Common", "Uncommon", "Rare" },
	[2] = { "Common", "Uncommon", "Rare", "Epic" },
	[3] = { "Uncommon", "Rare", "Epic", "Legendary" },
	[4] = { "Common", "Uncommon", "Rare", "Epic" },
	[5] = { "Uncommon", "Rare", "Epic", "Legendary" },
	[6] = { "Rare", "Epic", "Legendary", "Mythic" },
}
local MARGIN_XZ = 1.0 -- écart à garder entre deux colis voisins (studs)
local MARGIN_Y = 0.1 -- écart à garder sous un plafond ou une étagère (studs)

local function log(msg)
	print("[box001_tailles_rarete] " .. msg)
end

local function fail(msg)
	error("[box001_tailles_rarete] " .. msg, 0)
end

local envName = ALLOWED_GAME_IDS[game.GameId]
if not envName then
	fail(("GameId %d : ni le DEV ni le LAB, rien n'est fait."):format(game.GameId))
end
if game:GetService("RunService"):IsRunning() then
	fail("Lancer en Edit, pas en Play.")
end
if MODE ~= "TAILLER" and MODE ~= "RESTAURER" then
	fail('MODE doit valoir "TAILLER" ou "RESTAURER".')
end

local assets = RS:FindFirstChild("Assets")
local folder = assets and assets:FindFirstChild("Boxes")
if not folder then
	fail("ReplicatedStorage/Assets/Boxes introuvable.")
end

local function parts(model)
	local list = {}
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") then
			table.insert(list, d)
		end
	end
	return list
end

local function aabb(list)
	local mn, mx = Vector3.one * 1e9, Vector3.one * -1e9
	for _, p in list do
		local h = p.Size / 2
		for _, sx in { -1, 1 } do
			for _, sy in { -1, 1 } do
				for _, sz in { -1, 1 } do
					local w = p.CFrame:PointToWorldSpace(Vector3.new(h.X * sx, h.Y * sy, h.Z * sz))
					mn = mn:Min(w)
					mx = mx:Max(w)
				end
			end
		end
	end
	return mn, mx
end

-- Charnière du couvercle (bas du couvercle, bord arrière +Z), refaite après un ScaleTo (comme assembler_caisses_zones.luau).
local function fixLidPivot(model)
	local lid = model:FindFirstChild("Lid")
	if not (lid and lid:IsA("Model") and model.PrimaryPart) then
		return
	end
	local _, mx = aabb(parts(model))
	local lidMn = (aabb(parts(lid)))
	lid.WorldPivot = CFrame.new(Vector3.new(model:GetPivot().Position.X, lidMn.Y, mx.Z))
end

-- Nom -> zone, rareté (zone nil pour un repli BOX_<Rareté>). nil si le colis n'est pas concerné.
local function parseName(name)
	local zone, rarity = name:match("^BOX_Z(%d)_(%a+)$")
	if zone then
		return tonumber(zone), rarity
	end
	rarity = name:match("^BOX_(%a+)$")
	if rarity then
		return nil, rarity
	end
	return nil, nil
end

-- 1. Plan : échelle actuelle -> cible pour chaque colis concerné.
local plan = {} -- nom -> { model, zone, rarity, cur, new, before = Vector3, after = Vector3, capped }
local lines = {}
for _, m in folder:GetChildren() do
	if m:IsA("Model") then
		local zone, rarity = parseName(m.Name)
		local target = rarity and TARGET_S[rarity]
		if target then
			local mn, mx = aabb(parts(m))
			local d = mx - mn -- X large, Y haut, Z profond
			local cur = m:GetScale()
			local s = (d.X * d.Y * d.Z) ^ (1 / 3)
			local k = target / s
			local capped = false
			if math.min(d.X, d.Y, d.Z) * k < MIN_SIDE then
				k = MIN_SIDE / math.min(d.X, d.Y, d.Z)
			end
			local cap = zone and DEPTH_CAP[zone]
			if cap and d.Z * k > cap then
				k = cap / d.Z
				capped = true
			end
			if MODE == "RESTAURER" then
				local before = m:GetAttribute("BoxScaleAvant")
				if type(before) == "number" then
					k = before / cur
					capped = false
				else
					k = 1
				end
			end
			plan[m.Name] = { model = m, zone = zone, rarity = rarity, cur = cur, new = cur * k, k = k, before = d, after = d * k, capped = capped, s = s }
		end
	end
end
local names = {}
for name in plan do
	table.insert(names, name)
end
table.sort(names)
for _, name in names do
	local p = plan[name]
	table.insert(
		lines,
		("  %-18s S %.2f -> %.2f ; échelle %.2f -> %.2f ; %.2f x %.2f x %.2f -> %.2f x %.2f x %.2f (large x profond x haut)%s"):format(
			name,
			p.s,
			p.s * p.k,
			p.cur,
			p.new,
			p.before.X,
			p.before.Z,
			p.before.Y,
			p.after.X,
			p.after.Z,
			p.after.Y,
			if p.capped then " [plafond de profondeur]" else ""
		)
	)
end
for _, l in lines do
	print(l)
end
log(("%s, MODE=%s, DRY_RUN=%s : %d colis concernés (Divine, Standard, Premium, Luxe non touchés)."):format(envName, MODE, tostring(DRY_RUN), #names))

-- 2. Contrôle des magasins (lecture seule) : voisins et hauteur libre, avec les plus gros colis prévus par zone.
local function biggestFor(zone)
	local bigW, bigH = 0, 0
	local who = ""
	for _, rarity in ZONE_RARITIES[zone] or {} do
		local p = plan[("BOX_Z%d_%s"):format(zone, rarity)] or plan["BOX_" .. rarity]
		if p then
			local w = math.max(p.after.X, p.after.Z)
			if w > bigW then
				bigW, who = w, p.model.Name
			end
			bigH = math.max(bigH, p.after.Y)
		end
	end
	return bigW, bigH, who
end

local warnings = 0
if MODE == "TAILLER" then
	local map = workspace:FindFirstChild("Map")
	local rayParams = RaycastParams.new()
	rayParams.FilterType = Enum.RaycastFilterType.Exclude
	rayParams.FilterDescendantsInstances = {}
	if map then
		for _, store in map:GetDescendants() do
			local zone = store:IsA("Model") and tonumber(store.Name:match("^STORE_Z(%d)_"))
			if zone then
				local slots = {}
				for _, d in store:GetDescendants() do
					if d:IsA("Attachment") and d.Name:match("^ShelfSlot_%d+$") then
						table.insert(slots, d)
					end
				end
				local minGap, minClear = math.huge, math.huge
				for i, a in slots do
					local pa = a.WorldPosition
					for j = i + 1, #slots do
						local pb = slots[j].WorldPosition
						local gap = Vector3.new(pa.X - pb.X, 0, pa.Z - pb.Z).Magnitude
						minGap = math.min(minGap, gap)
					end
					local hit = workspace:Raycast(pa + Vector3.new(0, 0.1, 0), Vector3.new(0, 60, 0), rayParams)
					if hit then
						minClear = math.min(minClear, hit.Position.Y - pa.Y)
					end
				end
				local bigW, bigH, who = biggestFor(zone)
				local gapOk = minGap - bigW >= MARGIN_XZ
				local clearOk = minClear == math.huge or bigH + MARGIN_Y <= minClear
				if not (gapOk and clearOk) then
					warnings += 1
				end
				log(
					("  %-24s %2d slots ; voisin le plus proche %.1f, plus gros colis %.1f (%s) : %s ; hauteur libre mini %s, plus haut colis %.1f : %s"):format(
						store.Name,
						#slots,
						if minGap == math.huge then 0 else minGap,
						bigW,
						who,
						if gapOk then "OK" else "ATTENTION (se touchent)",
						if minClear == math.huge then "libre" else ("%.2f"):format(minClear),
						bigH,
						if clearOk then "OK" else "ATTENTION (traverse l'étagère ou le plafond)"
					)
				)
			end
		end
	else
		log("Workspace/Map introuvable : contrôle des magasins sauté.")
	end
	log(("%d magasin(s) en ATTENTION. Lire avec Clément avant d'écrire."):format(warnings))
end

if DRY_RUN then
	log("DRY_RUN : rien n'a été modifié. Mettre DRY_RUN = false après le oui de Clément.")
	return
end

-- 3. Écriture : sauvegarde, puis ScaleTo + charnière + attributs.
local backups = SS:FindFirstChild("MapBackups")
if not backups then
	backups = Instance.new("Folder")
	backups.Name = "MapBackups"
	backups.Parent = SS
end
if MODE == "TAILLER" and not backups:FindFirstChild(BACKUP_TAG) then
	local copy = folder:Clone()
	copy.Name = BACKUP_TAG
	copy.Parent = backups
	log("sauvegarde : ServerStorage/MapBackups/" .. BACKUP_TAG)
end

local recording = CHS:TryBeginRecording("Modèle : tailles des colis par rareté (BOX-001)")
local changed, kept = 0, 0
for _, name in names do
	local p = plan[name]
	if math.abs(p.k - 1) < 0.005 then
		kept += 1
	else
		changed += 1
		if MODE == "TAILLER" and p.model:GetAttribute("BoxScaleAvant") == nil then
			p.model:SetAttribute("BoxScaleAvant", p.cur)
		end
		p.model:ScaleTo(p.new)
		if p.zone then
			fixLidPivot(p.model)
		end
		p.model:SetAttribute("BoxScale", p.new)
		if MODE == "RESTAURER" then
			p.model:SetAttribute("BoxScaleAvant", nil)
		end
	end
end
if recording then
	CHS:FinishRecording(recording, Enum.FinishRecordingOperation.Commit)
end
log(("Fait : %d colis mis à l'échelle, %d déjà à la cible. Sauvegarder la place (save_place)."):format(changed, kept))
