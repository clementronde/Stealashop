--!strict
-- CovetedService (L-1007, 22/12) : compte les vols réussis entre joueurs sur l'objet lui-même (Items[uid].Coveted, champ
-- facultatif). Interrupteur Features.CovetedItems / CovetedItemsDev, lu à chaque vol ; paliers et attributs : Config/Coveted.
--   Vol : PvPService.AfterSteal (dépôt chez le voleur, vrai joueur volé seulement ; ni magasin PNJ, ni bot, ni objet rendu), même
--     exécution que le transfert, avant le présentoir et les sauvegardes. L'accroche n'a qu'une place : posée dans Start, après
--     tous les Init, elle rappelle celle d'avant (RevengeService). PvPService copie le champ de la victime au voleur.
--   Un vol compté par voleur, par objet et par jour UTC : la mémoire (Day, By) voyage avec l'objet, donc vaut sur tout serveur
--     et après un aller-retour. Au plus Coveted.MaxThieves voleurs ; vidée au premier vol d'un autre jour, ou au chargement
--     du profil. By porte des UserId : jamais envoyé au client (seuls le nombre et le palier sortent, Coveted.Mark).
--   Montré : objet exposé, au sol ou en main (DisplayService, Coveted.Mark), objet porté par un voleur (ici, OnCarryStarted).
-- Coupé : rien n'est compté, montré ni nettoyé ; un champ existant reste et suit l'objet.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local CarryVisualFind = require(Shared.CarryVisualFind)
local Coveted = require(Shared.Config.Coveted)

local CarryService = require(script.Parent.CarryService)
local DataService = require(script.Parent.DataService)
local PvPService = require(script.Parent.PvPService)

local DAY = 86400

local CovetedService = {}
CovetedService.Priority = 175 -- après RevengeService (170)

local function today(): number
	return os.time() // DAY
end

-- Voleurs déjà comptés aujourd'hui pour cet objet ; nil : aucun. Un jour en avance (horloge d'un autre serveur) compte encore.
local function thievesOf(mark: any): { [string]: boolean }?
	if type(mark) ~= "table" or type(mark.By) ~= "table" or type(mark.Day) ~= "number" or mark.Day < today() then
		return nil
	end
	return mark.By
end

-- `entry` = l'objet, déjà dans le profil du voleur, avec le champ de la victime. Sans yield.
local function onSteal(thief: Player, entry: any)
	if not Coveted.On() then
		return
	end
	local key = tostring(thief.UserId)
	local kept = thievesOf(entry.Coveted)
	local by: { [string]: boolean } = kept or {}
	local known = 0
	for _ in by do
		known += 1
	end
	if by[key] or known >= Coveted.MaxThieves then
		return
	end
	by[key] = true
	entry.Coveted = {
		Count = Coveted.CountOf(entry) + 1,
		Day = if kept then entry.Coveted.Day else today(),
		By = by,
	}
end

-- Objet volé soulevé : le nombre suit sur le modèle porté.
local function onCarryStarted(player: Player, payload: any)
	if type(payload) ~= "table" or payload.Kind ~= "PlayerItem" then
		return
	end
	local victim = Players:GetPlayerByUserId(payload.VictimUserId)
	local data = if victim then DataService.Get(victim) else nil
	local item = if data then data.Items[payload.ItemUid] else nil
	local visual = if item then CarryVisualFind.Find(player.Character) else nil
	if visual then
		Coveted.Mark(visual, item)
	end
end

-- Mémoire des voleurs d'un jour passé, effacée ; le nombre reste.
local function forgetThieves(player: Player)
	local data = DataService.Get(player)
	if data == nil or not Coveted.On() then
		return
	end
	for _, item in data.Items :: { [string]: any } do
		local mark = if type(item) == "table" then item.Coveted else nil
		if type(mark) == "table" and mark.By ~= nil and thievesOf(mark) == nil then
			mark.By = nil
			mark.Day = nil
		end
	end
end

function CovetedService.Init()
	CarryService.OnCarryStarted(onCarryStarted)
	DataService.OnProfileLoaded(forgetThieves)
end

function CovetedService.Start()
	local previous = PvPService.AfterSteal
	PvPService.AfterSteal = function(thief: Player, victim: Player, entry: any)
		local ok, err = pcall(onSteal :: any, thief, entry)
		if not ok then
			warn(`[CovetedService] vol de {thief.Name} non compté : {err}`)
		end
		if previous then
			previous(thief, victim, entry)
		end
	end
end

return CovetedService
