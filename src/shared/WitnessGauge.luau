--!strict
-- Jauge d'un témoin (L-111) : ce que le serveur pose sur le modèle du témoin et la façon de le lire,
-- commune à WitnessService (serveur) et WitnessController (client). Aucun remote : le serveur écrit
-- quatre attributs à chaque changement de pente, le client calcule le remplissage entre deux écritures
-- (Workspace:GetServerTimeNow des deux côtés), donc sans flux réseau pendant que le « ? » monte.
--
-- Posé par le code sur chaque témoin en jeu (hors du contrat de la section 2.1, jamais enregistré dans
-- la place) :
--   tag WitnessGauge.Tag            le client retrouve les témoins par ce tag ;
--   WitnessState (texte)            "Stroll" (balade), "Watch" (regarde, le « ? » bouge), "Call" (« ! ») ;
--   WitnessFill (nombre, 0 à 1)     remplissage à l'instant WitnessAt ;
--   WitnessRate (nombre, par s)     pente : > 0 il monte, < 0 il se vide, 0 il est figé ;
--   WitnessAt (nombre)              heure du serveur de cette écriture.
--   WitnessFlash (nombre)           L-172 : compteur des flashs du témoin qui filme ; à chaque hausse, le client
--                                   joue le flash de FX_Witness_Flash (WitnessController).

local Witness = require(script.Parent:WaitForChild("Config"):WaitForChild("Witness"))

export type State = "Stroll" | "Watch" | "Call"

local WitnessGauge = {}

WitnessGauge.Tag = "WitnessNpc"
WitnessGauge.StateAttribute = "WitnessState"
WitnessGauge.FillAttribute = "WitnessFill"
WitnessGauge.RateAttribute = "WitnessRate"
WitnessGauge.AtAttribute = "WitnessAt"
WitnessGauge.FlashAttribute = "WitnessFlash"
-- L-602 (Features.GuardAlert) : le vigile de ronde en alerte porte les mêmes attributs (Guard/DayAlert), sous ce tag à
-- part (pas WitnessNpc : la foule ne doit pas le copier ni l'éviter comme un témoin). WitnessController suit les deux.
WitnessGauge.GuardTag = "GuardAlert"
-- L-602 : la bulle du vigile, BB_GuardAlert de Clément dans ReplicatedStorage/Assets/UI (mêmes éléments que BB_Witness :
-- Mark, Mark.Fill, Mark.Fill.FillMark, Alert), sinon BB_Witness (son Alert.PhoneIcon caché) ; accrochée à l'Attachment
-- GuardAlertHead du vigile, s'il y en a un, sinon comme sur un témoin.
WitnessGauge.GuardBillboard = "BB_GuardAlert"
WitnessGauge.GuardHeadAttachment = "GuardAlertHead"

local function finite(value: any): boolean
	return type(value) == "number" and value == value and math.abs(value) < math.huge
end

-- Remplissage à l'instant `now`, d'après la dernière écriture (fill à l'instant at, pente rate), de 0 à 1.
function WitnessGauge.valueAt(fill: number, rate: number, at: number, now: number): number
	return math.clamp(fill + rate * math.max(now - at, 0), 0, 1)
end

-- Temps qu'il reste avant que la jauge atteigne 1 (rate > 0) ou 0 (rate < 0) ; math.huge si elle est figée.
function WitnessGauge.timeLeft(fill: number, rate: number): number
	if rate > 0 then
		return math.max(1 - fill, 0) / rate
	elseif rate < 0 then
		return math.max(fill, 0) / -rate
	end
	return math.huge
end

-- Rang de la couleur du « ? » pour ce remplissage (1 = jaune, 2 = orange dès 50 %, 3 = rouge dès 80 %).
function WitnessGauge.stage(value: number): number
	local stage = 1
	for index, entry in Witness.Colors do
		if value >= entry.From then
			stage = index
		end
	end
	return stage
end

function WitnessGauge.color(value: number): Color3
	return Witness.Colors[WitnessGauge.stage(value)].Color
end

-- L-616 (braquage sous surveillance, Guard/DayAlert.StepPlayers) : la jauge propre d'un joueur sur un vigile de ronde,
-- trois attributs du vigile suffixés de son UserId (WitnessFill_<UserId>, WitnessRate_<UserId>, WitnessAt_<UserId>).
function WitnessGauge.PlayerAttributes(userId: number): (string, string, string)
	local suffix = "_" .. tostring(userId)
	return WitnessGauge.FillAttribute .. suffix, WitnessGauge.RateAttribute .. suffix, WitnessGauge.AtAttribute .. suffix
end

-- Cantin 07/12 (Features.GuardStateReadable, Guard/Readable) : l'état du vigile de ronde pour UN joueur, deux attributs
-- du vigile suffixés de son UserId, posés par le serveur seulement et lus par ce joueur (WitnessController,
-- GuardSeenEdgeController) :
--   GuardSign_<UserId> (texte)   "Seen" (le serveur le voit, sa jauge monte), "Searching" (ligne de vue cassée, il le
--                                cherche encore), "GaveUp" (ronde reprise : le « ? » s'efface), "Chase" (« ! », il le
--                                poursuit) ; absent : rien pour ce joueur ;
--   GuardCue_<UserId> (nombre)   compteur du son de détection : à chaque hausse, ce joueur joue le son (le délai de
--                                réarmement est tenu par le serveur).
function WitnessGauge.SignAttributes(userId: number): (string, string)
	local suffix = "_" .. tostring(userId)
	return "GuardSign" .. suffix, "GuardCue" .. suffix
end

-- L'état et le remplissage d'un témoin à l'instant `now`, lus sur ses attributs. Attributs absents ou
-- faux : "Stroll", 0. L-616 : `viewer` (UserId du joueur qui regarde) : sa propre jauge si le vigile en porte une, sauf
-- pendant le « ! » (Call, commun à tous).
function WitnessGauge.read(model: Instance, now: number, viewer: number?): (State, number)
	local state = model:GetAttribute(WitnessGauge.StateAttribute)
	local fill = model:GetAttribute(WitnessGauge.FillAttribute)
	local rate = model:GetAttribute(WitnessGauge.RateAttribute)
	local at = model:GetAttribute(WitnessGauge.AtAttribute)
	if viewer ~= nil and state == "Watch" then
		local fillName, rateName, atName = WitnessGauge.PlayerAttributes(viewer)
		local own = model:GetAttribute(fillName)
		if finite(own) then
			fill, rate, at = own, model:GetAttribute(rateName), model:GetAttribute(atName)
		end
	end
	if (state ~= "Watch" and state ~= "Call") or not finite(fill) or not finite(rate) or not finite(at) then
		return "Stroll", 0
	end
	return state :: State, WitnessGauge.valueAt(fill :: number, rate :: number, at :: number, now)
end

return WitnessGauge
