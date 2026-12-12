-- SON-005 : rangement des sons gardés par Clément pour l'ouverture du colis v5, à lancer dans le DEV, en Edit, sans Play, par
-- l'exécutant Studio (jeton DEV). À lancer seulement APRÈS l'écoute à l'aveugle (tools/clement/ecoute_son005.luau, dans le LAB).
--
-- Ce que fait le script :
--   1. il lit CHOIX (plus bas) : pour chaque nom, l'ID du son gardé (le n° de l'ID est dans _G.SON005_CANDIDATS() du LAB) ;
--      un nom laissé à nil n'est pas touché ;
--   2. REGIONS : pour chaque ID gardé, la région mesurée en muet dans le LAB (_G.SON005_REGIONS() donne les lignes toutes prêtes) ;
--      sans région, le son est posé SANS PlaybackRegion et l'essai à blanc le dit ;
--   3. il sauvegarde chaque Sound existant du même nom dans ServerStorage/MapBackups/<date>_SON005_avant (copie) ;
--   4. il pose ou met à jour ReplicatedStorage/Assets/Sounds/<Dossier>/<Nom> : SoundId, Volume, PlaybackRegion, portée 3D.
--      On ne renomme ni ne supprime jamais un son livré : s'il existe déjà, seuls ces réglages changent ;
--   5. il ne crée aucun script et ne touche à rien d'autre. PlaybackSpeed reste à 1 (goût de Clément : pas de note qui monte).
--
-- Mode d'emploi (barre de commande du DEV) :
--   coller le script ; il ne fait rien tout seul ;
--   _G.SON005_RANGER(true)    essai à blanc : liste ce qui serait fait, n'écrit rien ;
--   _G.SON005_RANGER(false)   écrit ; puis save_place, ContractChecker sans ligne rouge, ligne au journal de Studio.
--
-- Volumes (étages de la fiche sound-design) : Unbox_LidRip 1,0 (grand) ; Reveal_GrowStep 0,3 (petit, répété : le code le
-- multiplie par 0,55 à 1,0 selon l'étape) ; Reveal_MilestoneHold 0,5 (moyen ; le code le multiplie par 1,4 à 1 000) ;
-- Reveal_MilestoneBam 1,1 (grand ; le code le multiplie par 1,5 à 1 000) ; Reveal_SizeClass 1,6 (très grand).

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

-- À REMPLIR après l'écoute : nom = ID du son gardé, ou nil pour ne rien poser.
local CHOIX: { [string]: number? } = {
	Unbox_LidRip = nil,
	Reveal_GrowStep = nil,
	Reveal_MilestoneHold = nil, -- nil aussi si Clément dit « rien » : le blocage reste muet, le bam fait le travail
	Reveal_MilestoneBam = nil,
	Reveal_SizeClass = nil,
}

-- À COLLER depuis _G.SON005_REGIONS() (LAB, après la mesure) : [ID] = { début (s), fin (s) }.
local REGIONS: { [number]: { number } } = {
}

local SONS = {
	Unbox_LidRip = { folder = "Unbox", vol = 1.0, moment = "marqueur Impact d'Unbox_Open (le couvercle cède)" },
	Reveal_GrowStep = { folder = "Reveal", vol = 0.3, moment = "chaque étape du poids pendant Grow, volume × 0,55 à 1,0" },
	Reveal_MilestoneHold = { folder = "Reveal", vol = 0.5, moment = "blocage sur 99 ou 999, coupé en fondu au bam" },
	Reveal_MilestoneBam = { folder = "Reveal", vol = 1.1, moment = "bam de 100 (× 1) et de 1 000 (× 1,5)" },
	Reveal_SizeClass = { folder = "Reveal", vol = 1.6, moment = "marqueur Top : classe de taille (Large × 0,6, Colossal × 1)" },
}
local ORDRE = { "Unbox_LidRip", "Reveal_GrowStep", "Reveal_MilestoneHold", "Reveal_MilestoneBam", "Reveal_SizeClass" }

local function folderOf(root: Instance, name: string, create: boolean): Instance?
	local f = root:FindFirstChild(name)
	if f == nil and create then
		f = Instance.new("Folder")
		f.Name = name
		f.Parent = root
	end
	return f
end

_G.SON005_RANGER = function(dry: boolean?)
	local dryRun = dry ~= false
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local sounds = assets and assets:FindFirstChild("Sounds")
	assert(sounds, "ReplicatedStorage/Assets/Sounds introuvable : mauvaise place ?")
	local log = {}
	local backup: Instance? = nil
	for _, name in ORDRE do
		local id = CHOIX[name]
		if id == nil then
			table.insert(log, name .. " : rien (pas de choix)")
			continue
		end
		local def = SONS[name]
		local region = REGIONS[id]
		local existing = sounds:FindFirstChild(name, true)
		if existing and not existing:IsA("Sound") then
			table.insert(log, name .. " : ARRÊT, un objet de ce nom existe et n'est pas un Sound (" .. existing:GetFullName() .. ")")
			continue
		end
		local where = if existing then (existing.Parent :: Instance).Name else def.folder
		table.insert(log, string.format("%s : id %d, volume %.2f, dans %s%s, région %s, joué : %s", name, id, def.vol, where,
			if existing then " (mis à jour, ancien " .. (existing :: Sound).SoundId .. ")" else " (nouveau)",
			if region then string.format("%.3f à %.3f", region[1], region[2]) else "ABSENTE (pas de PlaybackRegion : coller _G.SON005_REGIONS())",
			def.moment))
		if dryRun then continue end
		if existing then
			if backup == nil then
				local ms = folderOf(ServerStorage, "MapBackups", true) :: Instance
				backup = folderOf(ms, os.date("%Y-%m-%d") .. "_SON005_avant", true)
			end
			existing:Clone().Parent = backup
		end
		local s: Sound = (existing :: Sound?) or Instance.new("Sound")
		s.Name = name
		s.SoundId = "rbxassetid://" .. tostring(id)
		s.Volume = def.vol
		s.PlaybackSpeed = 1
		s.Looped = false
		if region then
			s.PlaybackRegionsEnabled = true
			s.PlaybackRegion = NumberRange.new(region[1], region[2])
		else
			s.PlaybackRegionsEnabled = false
		end
		s.RollOffMode = Enum.RollOffMode.Linear -- 3D chez un spectateur ; l'ouvreur l'entend en 2D (le code ne passe pas de position)
		s.RollOffMinDistance = 10
		s.RollOffMaxDistance = 60
		s:SetAttribute("Moment", def.moment)
		if existing == nil then
			s.Parent = folderOf(sounds, def.folder, true)
		end
	end
	local text = (if dryRun then "[ESSAI À BLANC, rien écrit]\n" else "[ÉCRIT]\n") .. table.concat(log, "\n")
	print(text)
	return text
end

print("SON-005 rangement chargé : _G.SON005_RANGER(true) pour l'essai à blanc, (false) pour écrire.")
