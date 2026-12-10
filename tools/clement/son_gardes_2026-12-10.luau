-- Sons gardés par Clément à la séance d'écoute du 10/12 (bulles du tapis L-674 et peau de banane SON-002).
-- À lancer dans le DEV, en Edit, sans Play, par l'exécutant Studio (jeton DEV).
--
-- Choix de Clément (10/12) : bulle attrapée A1, grosse bulle B2, tic « +1 » D1, pas de son de fin (E), peau de banane 3.
-- Le départ de l'éclair (C) n'est pas choisi : Treadmill_BoostStart n'est pas posé ici.
--
-- Ce que fait le script :
--   1. il sauvegarde chaque Sound existant du même nom dans ServerStorage/MapBackups/<date>_SonsGardes_avant (copie) ;
--   2. il pose ou met à jour ReplicatedStorage/Assets/Sounds/<Dossier>/<Nom> : SoundId, Volume, PlaybackSpeed, région,
--      portée 3D. On ne renomme ni ne supprime jamais un son livré : s'il existe, seuls ces réglages changent ;
--   3. il ne crée aucun script et ne touche à rien d'autre (les dossiers _ECOUTE_* restent).
--
-- Mode d'emploi (barre de commande du DEV) :
--   coller le script ; il ne fait rien tout seul ;
--   _G.SONS_GARDES(true)    essai à blanc : liste ce qui serait fait, n'écrit rien ;
--   _G.SONS_GARDES(false)   écrit ; puis save_place, ContractChecker sans ligne rouge, ligne au journal de Studio.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

-- { nom, dossier, id, volume, PlaybackSpeed, région (début, fin) ou nil, portée 3D (min, max) ou nil }
local SONS = {
	-- A1 « BoinkPopCreux » : pop creux et grave, 0,04 s (L-674, n° 1)
	{ "Bubble_Pop", "Training", 9113537815, 0.5, 1, nil, nil },
	-- B2 : le même pop que l'ancien Bubble_Pop (BalloonPop3), joué plus lentement = plus gros (L-674, n° 2)
	{ "Bubble_PopBig", "Training", 9113263649, 0.9, 0.85, nil, nil },
	-- D1 : le tic du tapis déjà validé (même ID que Train_Tick) : le boost donne « plus du même tic » (L-674, n° 4)
	{ "Treadmill_BoostTick", "Training", 15675032796, 0.25, 1, nil, nil },
	-- Peau de banane n° 3 « Body_Impact_3 » (SON-002, région mesurée en muet), portée courte des pièges
	{ "Trap_Slip", "Traps", 9113524242, 0.6, 1, { 0.277, 1.643 }, { 8, 45 } },
}

local function folderOf(root: Instance, name: string, create: boolean): Instance?
	local f = root:FindFirstChild(name)
	if f == nil and create then
		f = Instance.new("Folder")
		f.Name = name
		f.Parent = root
	end
	return f
end

_G.SONS_GARDES = function(dry: boolean?)
	local dryRun = dry ~= false
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local sounds = assets and assets:FindFirstChild("Sounds")
	assert(sounds, "ReplicatedStorage/Assets/Sounds introuvable : mauvaise place ?")
	local log = {}
	local backup: Instance? = nil
	for _, d in SONS do
		local name, folder, id, vol, speed, region, roll = d[1], d[2], d[3], d[4], d[5], d[6], d[7]
		local existing = sounds:FindFirstChild(name, true)
		if existing and not existing:IsA("Sound") then
			table.insert(log, name .. " : ARRÊT, un objet de ce nom existe et n'est pas un Sound (" .. existing:GetFullName() .. ")")
			continue
		end
		local where = existing and existing.Parent.Name or folder
		table.insert(log, string.format("%s : id %d, volume %.2f, vitesse %.2f, dans %s%s", name, id, vol, speed, where,
			existing and " (mis à jour, ancien " .. (existing :: Sound).SoundId .. ")" or " (nouveau)"))
		if dryRun then continue end
		if existing then
			if backup == nil then
				local ms = folderOf(ServerStorage, "MapBackups", true) :: Instance
				backup = folderOf(ms, os.date("%Y-%m-%d") .. "_SonsGardes_avant", true)
			end
			existing:Clone().Parent = backup
		end
		local s: Sound = (existing :: Sound?) or Instance.new("Sound")
		s.Name = name
		s.SoundId = "rbxassetid://" .. tostring(id)
		s.Volume = vol
		s.PlaybackSpeed = speed
		s.Looped = false
		if region then
			s.PlaybackRegionsEnabled = true
			s.PlaybackRegion = NumberRange.new(region[1], region[2])
		else
			s.PlaybackRegionsEnabled = false
		end
		if roll then
			s.RollOffMode = Enum.RollOffMode.Linear
			s.RollOffMinDistance = roll[1]
			s.RollOffMaxDistance = roll[2]
		end
		if existing == nil then
			s.Parent = folderOf(sounds, folder, true)
		end
	end
	local text = (dryRun and "[ESSAI À BLANC, rien écrit]\n" or "[ÉCRIT]\n") .. table.concat(log, "\n")
	print(text)
	return text
end

print("Sons gardés du 10/12 chargés : _G.SONS_GARDES(true) pour l'essai à blanc, (false) pour écrire.")
