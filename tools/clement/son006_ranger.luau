-- SON-006 : rangement des sons gardés par Clément après l'audit des sons manquants, à lancer dans le DEV, en Edit, sans Play, par
-- l'exécutant Studio (jeton DEV). À lancer seulement APRÈS l'écoute à l'aveugle (tools/clement/ecoute_son006.luau, dans le LAB).
--
-- Ce que fait le script :
--   1. il lit CHOIX (plus bas) : pour chaque nom, l'ID du son gardé (le n° de l'ID est dans _G.SON006_CANDIDATS() du LAB) ;
--      un nom laissé à nil n'est pas touché (c'est aussi la réponse « rien » de Clément) ;
--   2. REGIONS : pour chaque ID gardé, la région mesurée en muet dans le LAB (_G.SON006_REGIONS() donne les lignes toutes prêtes) ;
--      les ambiances n'ont pas de région ; sans région, un autre son est posé SANS PlaybackRegion et l'essai à blanc le dit ;
--   3. il sauvegarde chaque Sound existant du même nom dans ServerStorage/MapBackups/<date>_SON006_avant (copie) ;
--   4. il pose ou met à jour ReplicatedStorage/Assets/Sounds/<Dossier>/<Nom> : SoundId, Volume, PlaybackRegion, portée 3D.
--      On ne renomme ni ne supprime jamais un son livré : s'il existe déjà (Catch_Slam, Cash_Pad), seuls son SoundId, son volume et
--      sa région changent (l'ancien SoundId est gardé dans l'attribut AncienSoundId) ;
--   5. les deux ambiances (Amb_Z1_Jour, Amb_Night) ne vont PAS dans Assets/Sounds : AmbienceController lit les Sound du Workspace qui
--      portent l'attribut PlayAt. Elles sont posées dans Workspace/Map/Ambiances (dossier créé s'il manque ; Sound global, joué partout
--      chez le joueur). Pour les poser en 3D sur une pièce de la zone 1 : donner son chemin à AMBIANCE_PIECE ci-dessous ;
--   6. il ne crée aucun script et ne touche à rien d'autre. PlaybackSpeed reste à 1 (goût de Clément : pas de note qui monte).
--
-- Mode d'emploi (barre de commande du DEV) :
--   coller le script ; il ne fait rien tout seul ;
--   _G.SON006_RANGER(true)    essai à blanc : liste ce qui serait fait, n'écrit rien ;
--   _G.SON006_RANGER(false)   écrit ; puis save_place, ContractChecker sans ligne rouge, ligne au journal de Studio.
--
-- Volumes (étages de la fiche sound-design) : petits 0,25 (Wheel_Tick), moyens 0,5 à 0,7 (Store_Enter, Reward_Claim, Night_Warning,
-- Zone_Enter, Cash_Pad), grands 0,8 à 0,9 (Heist_Alarm, Guard_Notice, Catch_Slam, Heist_Safe), ding 0,4 (Heist_ServerWin),
-- ambiances 0,2 à 0,25 (très bas : on ne doit jamais les entendre couvrir un son de geste).

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local Workspace = game:GetService("Workspace")

-- À REMPLIR après l'écoute : nom = ID du son gardé, ou nil pour ne rien poser.
local CHOIX: { [string]: number? } = {
	Amb_Z1_Jour = nil,
	Store_Enter = nil,
	Heist_Alarm = nil,
	Guard_Notice = nil,
	Catch_Slam = nil, -- remplace le SoundId du son existant (même nom)
	Heist_Safe = nil,
	Reward_Claim = nil,
	Wheel_Tick = nil,
	Heist_ServerWin = nil,
	Night_Warning = nil,
	Amb_Night = nil,
	Zone_Enter = nil,
	Cash_Pad = nil, -- remplace le SoundId du kaching mis en ligne par un joueur, seulement si Clément le veut
}

-- À COLLER depuis _G.SON006_REGIONS() (LAB, après la mesure) : [ID] = { début (s), fin (s) }.
local REGIONS: { [number]: { number } } = {
}

-- Chemin d'une pièce de la zone 1 où poser l'ambiance du jour en 3D (ex. "Workspace.Map.Zone_Marche.Sol"), ou nil : Sound global.
local AMBIANCE_PIECE: string? = nil

-- folder : dossier de Assets/Sounds ; vol : Volume ; roll : { min, max } de portée 3D (Linear), ou nil = 2D (portée par défaut, le
-- code joue en 2D) ; loop : en boucle ; playAt : ambiance du Workspace (attribut PlayAt) ; moment : ce que le joueur fait ou voit.
local SONS = {
	Amb_Z1_Jour = { vol = 0.25, loop = true, playAt = "Day", moment = "couloir de la zone 1, de jour : fond de foule et de rue, en boucle" },
	Store_Enter = { folder = "Shop", vol = 0.5, moment = "tu passes la porte d'un magasin (même son à la sortie, × 0,6, ou rien)" },
	Heist_Alarm = { folder = "Heist", vol = 0.8, moment = "la vitrine d'un magasin vient d'être cassée : l'alarme du magasin, une fois, fondu à 3 s" },
	Guard_Notice = { folder = "Chase", vol = 0.8, moment = "un vigile te repère (2D chez le joueur vu ; le code le multiplie déjà par 0,5)" },
	Catch_Slam = { folder = "Chase", vol = 0.8, moment = "le vigile t'attrape : le seul son de la prise" },
	Heist_Safe = { folder = "Heist", vol = 0.9, moment = "arrivée à l'abri avec l'objet volé : remplace Heist_SafeFlash + Heist_Escape" },
	Reward_Claim = { folder = "UI", vol = 0.6, moment = "récompense réclamée : jour, temps de jeu, cadeau, lot de la roue" },
	Wheel_Tick = { folder = "UI", vol = 0.25, moment = "la roue : un tic par case, de plus en plus lents" },
	Heist_ServerWin = { folder = "Heist", vol = 0.4, roll = { 30, 350 }, moment = "un autre joueur ramène un objet à sa boutique : un ding" },
	Night_Warning = { folder = "Night", vol = 0.7, moment = "« NIGHT FALLS IN 30s » : un seul signal de fermeture" },
	Amb_Night = { vol = 0.2, loop = true, playAt = "Night", moment = "couloir fermé, la nuit : fond de ville vide, en boucle" },
	Zone_Enter = { folder = "UI", vol = 0.5, moment = "le bandeau d'entrée d'une nouvelle zone" },
	Cash_Pad = { folder = "Cash", vol = 0.5, moment = "l'encaissement : le kaching (licence : remplace la version d'un joueur)" },
}
local ORDRE = { "Amb_Z1_Jour", "Store_Enter", "Heist_Alarm", "Guard_Notice", "Catch_Slam", "Heist_Safe", "Reward_Claim", "Wheel_Tick",
	"Heist_ServerWin", "Night_Warning", "Amb_Night", "Zone_Enter", "Cash_Pad" }

local function folderOf(root: Instance, name: string, create: boolean): Instance?
	local f = root:FindFirstChild(name)
	if f == nil and create then
		f = Instance.new("Folder")
		f.Name = name
		f.Parent = root
	end
	return f
end

local function resolve(path: string): Instance?
	local current: Instance = game
	for part in string.gmatch(path, "[^%.]+") do
		if part ~= "game" then
			local nxt = current:FindFirstChild(part)
			if nxt == nil then return nil end
			current = nxt
		end
	end
	return current
end

_G.SON006_RANGER = function(dry: boolean?)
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
		local region = if def.playAt then nil else REGIONS[id]
		local isAmbience = def.playAt ~= nil
		local searchRoot: Instance = if isAmbience then (Workspace :: Instance) else sounds
		local existing = searchRoot:FindFirstChild(name, true)
		if existing and not existing:IsA("Sound") then
			table.insert(log, name .. " : ARRÊT, un objet de ce nom existe et n'est pas un Sound (" .. existing:GetFullName() .. ")")
			continue
		end
		local where = if existing then (existing.Parent :: Instance):GetFullName() else (if isAmbience then "Workspace.Map.Ambiances" else "Assets/Sounds/" .. def.folder)
		table.insert(log, string.format("%s : id %d, volume %.2f, dans %s%s, région %s, joué : %s", name, id, def.vol, where,
			if existing then " (mis à jour, ancien " .. (existing :: Sound).SoundId .. ")" else " (nouveau)",
			if isAmbience then "aucune (boucle entière)" elseif region then string.format("%.3f à %.3f", region[1], region[2]) else "ABSENTE (pas de PlaybackRegion : coller _G.SON006_REGIONS())",
			def.moment))
		if dryRun then continue end
		if existing then
			if backup == nil then
				local ms = folderOf(ServerStorage, "MapBackups", true) :: Instance
				backup = folderOf(ms, os.date("%Y-%m-%d") .. "_SON006_avant", true)
			end
			existing:Clone().Parent = backup
		end
		local s: Sound = (existing :: Sound?) or Instance.new("Sound")
		if existing then
			s:SetAttribute("AncienSoundId", s:GetAttribute("AncienSoundId") or s.SoundId)
		end
		s.Name = name
		s.SoundId = "rbxassetid://" .. tostring(id)
		s.Volume = def.vol
		s.PlaybackSpeed = 1
		s.Looped = def.loop == true
		if region then
			s.PlaybackRegionsEnabled = true
			s.PlaybackRegion = NumberRange.new(region[1], region[2])
		else
			s.PlaybackRegionsEnabled = false
		end
		if def.roll then
			s.RollOffMode = Enum.RollOffMode.Linear
			s.RollOffMinDistance = def.roll[1]
			s.RollOffMaxDistance = def.roll[2]
		end
		s:SetAttribute("Moment", def.moment)
		if isAmbience then
			s:SetAttribute("PlayAt", def.playAt) -- AmbienceController : Day joue le jour (livré en lecture), Night la nuit (livré arrêté)
			s.Playing = def.playAt == "Day"
		end
		if existing == nil then
			if isAmbience then
				local piece = if AMBIANCE_PIECE and def.playAt == "Day" then resolve(AMBIANCE_PIECE) else nil
				if piece then
					s.RollOffMode = Enum.RollOffMode.Linear
					s.RollOffMinDistance = 60
					s.RollOffMaxDistance = 260
					s.Parent = piece
				else
					local map = Workspace:FindFirstChild("Map")
					assert(map, "Workspace/Map introuvable : mauvaise place ?")
					s.Parent = folderOf(map, "Ambiances", true)
				end
			else
				s.Parent = folderOf(sounds, def.folder, true)
			end
		end
	end
	local text = (if dryRun then "[ESSAI À BLANC, rien écrit]\n" else "[ÉCRIT]\n") .. table.concat(log, "\n")
	print(text)
	return text
end

print("SON-006 rangement chargé : _G.SON006_RANGER(true) pour l'essai à blanc, (false) pour écrire.")
