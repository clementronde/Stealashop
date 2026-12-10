-- SON-002 : rangement des sons choisis par Clément (L-651), à lancer dans le DEV, en Edit, sans Play, par l'exécutant Studio
-- (jeton DEV). À lancer seulement APRÈS l'écoute à l'aveugle (tools/clement/son002_ecoute.luau, dans le LAB).
--
-- Ce que fait le script :
--   1. il lit CHOIX (plus bas), à remplir avec les numéros k choisis par Clément (1, 2 ou 3) ; un nom laissé à nil n'est pas touché ;
--   2. il sauvegarde chaque Sound existant du même nom dans ServerStorage/MapBackups/<date>_SON002_avant (copie) ;
--   3. il pose ou met à jour ReplicatedStorage/Assets/Sounds/<Dossier>/<Nom> : SoundId, Volume, PlaybackRegion, Looped,
--      portée 3D. On ne renomme ni ne supprime jamais un son livré : s'il existe déjà, seuls ces réglages changent ;
--   4. il ne crée aucun script et ne touche à rien d'autre. PlaybackSpeed reste 1 (goût de Clément : pas de note qui monte).
--
-- Mode d'emploi (barre de commande du DEV) :
--   coller le script ; il ne fait rien tout seul ;
--   _G.SON002_RANGER(true)    essai à blanc : liste ce qui serait fait, n'écrit rien ;
--   _G.SON002_RANGER(false)   écrit ; puis save_place, ContractChecker sans ligne rouge, ligne au journal de Studio.
--
-- Les ID viennent de la tâche docs/claude/taches/SON-002.md (« Liste des candidats » et « Reprise des n° 1 et 3 », LAB v176
-- et v178). Les régions (s) sont celles mesurées en muet : PlaybackRegion coupe le silence du début et la fin du fichier.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

-- À REMPLIR après l'écoute : nom = k choisi (1, 2 ou 3), ou nil pour ne rien poser.
local CHOIX: { [string]: number? } = {
	Heist_ServerWin = nil,
	Guard_Notice = nil, -- nil = on garde le voisin CameraRadar_Beep (repli déjà codé)
	Trap_Slip = nil,
	Trap_Door = nil,
	Unbox_ChargeBrace = nil,
	Unbox_ChargeHold = nil,
	UI_TextBlip = nil,
	UI_TextBlip_B = nil, -- facultatif : un second bip si Clément en veut deux qui alternent (k parmi ceux de UI_TextBlip)
	Store_Enter = nil,
	Store_Exit = nil,
}

-- Candidats : { id, début de région, fin de région }. Dossier, volume (étages de la fiche) et réglages par nom.
local SONS = {
	Heist_ServerWin = {
		folder = "Heist", vol = 0.8,
		-- 3D chez les autres joueurs ; la portée (30 à 350 studs) est réglée par le code (Config/Announce.ServerWin)
		k = { { 9113728042, 0.261, 1.852 }, { 12222253, 0.019, 1.208 }, { 1846251193, 0.496, 1.893 } },
	},
	Guard_Notice = {
		folder = "Chase", vol = 0.6, -- le code joue à × 0,5
		k = { { 9126138068, 0.023, 0.436 }, { 16480578737, 0.019, 0.889 }, { 16480579431, 0.020, 0.999 } },
	},
	Trap_Slip = {
		folder = "Traps", vol = 0.6, roll = { 8, 45 },
		k = { { 118955062593032, 0.217, 0.905 }, { 9118737268, 0.087, 0.383 }, { 9113524242, 0.277, 1.643 } },
	},
	Trap_Door = {
		folder = "Traps", vol = 0.6, roll = { 8, 45 },
		k = { { 9114460235, 0.158, 0.617 }, { 9120850868, 0.108, 1.461 }, { 9120918417, 0.023, 1.085 } },
	},
	Unbox_ChargeBrace = {
		folder = "Unbox", vol = 0.8,
		k = { { 9125565386, 0.019, 0.331 }, { 9113477342, 0.021, 0.614 }, { 9114523629, 0.019, 0.108 } },
	},
	Unbox_ChargeHold = {
		folder = "Unbox", vol = 0.5, looped = true, -- boucle : pas de région (le fichier entier boucle)
		k = { { 9113200194 }, { 9126100301 }, { 9116300501 } },
	},
	UI_TextBlip = {
		folder = "UI", vol = 0.25,
		k = { { 9116158927, 0.021, 0.197 }, { 9113856861, 0.019, 0.106 }, { 9113872379, 0.044, 0.256 } },
	},
	Store_Enter = {
		folder = "Shop", vol = 0.5,
		k = { { 9118165956, 0.221, 1.007 }, { 9126147797, 0.715, 1.973 }, { 9119571766, 0.246, 1.331 } },
	},
	Store_Exit = {
		folder = "Shop", vol = 0.5,
		k = { { 9120915771, 0.019, 0.425 }, { 9114135961, 0.091, 0.595 }, { 9114150468, 0.019, 0.304 } },
	},
}
SONS.UI_TextBlip_B = SONS.UI_TextBlip

local ORDRE = { "Heist_ServerWin", "Guard_Notice", "Trap_Slip", "Trap_Door", "Unbox_ChargeBrace", "Unbox_ChargeHold",
	"UI_TextBlip", "UI_TextBlip_B", "Store_Enter", "Store_Exit" }

local function folderOf(root: Instance, name: string, create: boolean): Instance?
	local f = root:FindFirstChild(name)
	if f == nil and create then
		f = Instance.new("Folder")
		f.Name = name
		f.Parent = root
	end
	return f
end

_G.SON002_RANGER = function(dry: boolean?)
	local dryRun = dry ~= false
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local sounds = assets and assets:FindFirstChild("Sounds")
	assert(sounds, "ReplicatedStorage/Assets/Sounds introuvable : mauvaise place ?")
	local log = {}
	local backup: Instance? = nil
	for _, name in ORDRE do
		local k = CHOIX[name]
		if k == nil then
			table.insert(log, name .. " : rien (pas de choix)")
			continue
		end
		local def = SONS[name]
		local cand = def.k[k]
		assert(cand, name .. " : k = " .. tostring(k) .. " n'existe pas (1 à " .. #def.k .. ")")
		local existing = sounds:FindFirstChild(name, true)
		if existing and not existing:IsA("Sound") then
			table.insert(log, name .. " : ARRÊT, un objet de ce nom existe et n'est pas un Sound (" .. existing:GetFullName() .. ")")
			continue
		end
		local where = existing and existing.Parent.Name or def.folder
		table.insert(log, string.format("%s : k%d, id %d, volume %.2f, dans %s%s", name, k, cand[1], def.vol, where,
			existing and " (mis à jour, ancien " .. (existing :: Sound).SoundId .. ")" or " (nouveau)"))
		if dryRun then continue end
		if existing then
			if backup == nil then
				local ms = folderOf(ServerStorage, "MapBackups", true) :: Instance
				backup = folderOf(ms, os.date("%Y-%m-%d") .. "_SON002_avant", true)
			end
			existing:Clone().Parent = backup
		end
		local s: Sound = (existing :: Sound?) or Instance.new("Sound")
		s.Name = name
		s.SoundId = "rbxassetid://" .. tostring(cand[1])
		s.Volume = def.vol
		s.PlaybackSpeed = 1
		s.Looped = def.looped == true
		if cand[2] and cand[3] then
			s.PlaybackRegionsEnabled = true
			s.PlaybackRegion = NumberRange.new(cand[2], cand[3])
		else
			s.PlaybackRegionsEnabled = false
		end
		if def.roll then
			s.RollOffMode = Enum.RollOffMode.Linear
			s.RollOffMinDistance = def.roll[1]
			s.RollOffMaxDistance = def.roll[2]
		end
		if existing == nil then
			s.Parent = folderOf(sounds, def.folder, true)
		end
	end
	local text = (dryRun and "[ESSAI À BLANC, rien écrit]\n" or "[ÉCRIT]\n") .. table.concat(log, "\n")
	print(text)
	return text
end

print("SON-002 rangement chargé : _G.SON002_RANGER(true) pour l'essai à blanc, (false) pour écrire.")
