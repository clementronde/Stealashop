--!strict
-- BubbleService (vague 64, a214) : les bulles ×N du tapis, côté serveur (décisions de Cantin du 2026-11-16 ; fiche
-- docs/claude/notes/2026-11-16_video-bulles-multiplicateur.md ; valeurs : Config/Bubbles).
--
-- Rôle (serveur autoritaire, rien de sensible ne vient du client) :
--   - pour chaque joueur en séance sur le tapis (TrainingService.IsTraining), une bulle toutes les Bubbles.SpawnMin à
--     SpawnMax s (au hasard), au plus Bubbles.MaxAtOnce à la fois ; une bulle due alors qu'il y en a déjà MaxAtOnce
--     est sautée. Sa valeur est tirée dans Bubbles.Chances. Le serveur garde son id, sa valeur et son heure de fin
--     (Bubbles.Lifetime) et l'envoie au seul joueur concerné (BubbleSpawn) ;
--   - ClaimBubble(id) : accepté seulement si la bulle est à ce joueur, pas expirée, pas déjà prise, s'il est toujours
--     sur le tapis et si son dernier ClaimBubble date d'au moins Bubbles.ClaimMinGap s (débit, en plus de Net).
--     Rythme du tapis allumé (Features.TreadmillRhythm / TreadmillRhythmDev, Cantin 09/12) : bonus de crédits,
--     TrainingService.BubbleBoost(N, Bubbles.BoostCredits, ou BoostCreditsBig si la bulle gardée vaut ×BigFrom ou plus) :
--     ces crédits suivants du tapis sont × N, entiers, une fois par seconde ; le client reçoit BubbleGone(id,
--     "Claimed") sans gain et montre le bonus par le rythme (N fois plus d'apparitions, foulées, éclair, « ×N »).
--     Rythme coupé (comme avant) : gain = TrainingService.GainPerSecond × N, versé par StatsService.AddSpeed (le chemin
--     du tapis : stats et profil), une seule fois ; le client reçoit BubbleGone(id, "Claimed", gain), juste avant la
--     hausse de Speed (vague 65, a215 : il l'affiche alors « +X Speed », sans « /s ») ;
--   - bulle pas prise à temps : BubbleGone(id, "Expired") ; joueur descendu du tapis (ou parti) : toutes ses bulles
--     sont retirées (BubbleGone(id, "Cleared")), et le compte repart de zéro à la séance suivante.
--   Bubbles.Enabled = false : aucune bulle (celles en cours sont retirées).
--   Bulles payantes (12/12, décision de Cantin, demande de Clément ; Features.BubblesPaid / BubblesPaidDev, lus par
--   Config/Monetization.BubblesPaid.Live) : allumé, la valeur est tirée dans Bubbles.PaidChances, sans les bulles dont
--   le produit n'est pas en vente dans ce jeu (Id 0, achats coupés : chances des autres remises à l'échelle) ; une bulle
--   payante part avec son prix (BubbleSpawn, 4e argument). ClaimBubble sur elle : mêmes contrôles, puis la fenêtre
--   d'achat de SON produit est ouverte ici (MarketplaceService, au plus une par Bubbles.PaidPromptGap s) ; la bulle
--   reste, rien n'est donné. Le reçu (MonetizationService, idempotent) note le boost dans le profil
--   (PaidBubbleBoosts = { { Multiplier, At } }, le plus ancien d'abord) et appelle PaidGranted : la bulle payante de ce
--   multiplicateur encore à l'écran part (« Claimed »). Chaque passage, un joueur en séance sur le tapis sans bonus de
--   bulle en cours (TrainingService.BubbleMultiplier = 1) reçoit le plus ancien boost payé : mêmes crédits qu'une bulle
--   gratuite (BoostCreditsBig dès ×BigFrom), ou rythme coupé, le gain d'un coup (BubbleGone « Claimed » à un id P<n>
--   puis StatsService.AddSpeed). V0 du chef code (rien n'est jamais perdu après un paiement) : descendu du tapis, parti
--   ou bulle disparue entre le clic et le reçu, le boost attend dans le profil la prochaine seconde de tapis, sans
--   limite de temps ; un boost payé pendant un bonus en cours attend sa fin (jamais écrasé). Coupé : comme avant.
--   Audit du 13/12 (Features.PaidBubbleKeep / PaidBubbleKeepDev, lu à chaque fin de séance) : le boost payé appliqué est
--   suivi ici tant que le bonus du tapis est le sien (même ×N, relance par une bulle gratuite comprise) ; si la séance
--   finit avant ses derniers crédits (saut, mort, TrainingService.Stop, départ : TrainingService.BoostCut), son entrée
--   revient en tête de PaidBubbleBoosts avec Credits = ce qui reste, versé à la séance suivante (jamais plus que les
--   crédits d'une bulle). Coupé : le reste est perdu, comme avant.
--   Audit du 13/12 (Features.FreeBubbleWaitsPaid / FreeBubbleWaitsPaidDev, lu à chaque prise ; décision de Cantin n° 8) :
--   une bulle gratuite prise pendant un boost payé qui tourne ne le relance plus : elle est prise (BubbleGone « Claimed »)
--   mais attend la fin du boost payé, puis s'applique normalement (state.waiting ; la plus forte si deux ; perdue si la
--   séance finit avant). Coupé : la plus forte garde la place et le compte repart, comme avant.
--
-- API (côté serveur ; bancs) :
--   BubbleService.Draw(roll) -> (number, string?)
--                                                multiplicateur pour un tirage roll dans [0, 100[ (Bubbles.Chances ;
--                                                bulles payantes allumées : PaidChances en vente, remises à l'échelle),
--                                                et ProductKey d'une bulle payante
--   BubbleService.Claim(player, id) -> (boolean, string | number)
--                                                ce que fait ClaimBubble : (true, gain) ou (false, raison) ; gain = 0
--                                                pour un bonus de durée (rythme allumé) ; raisons :
--                                                « NotTraining », « Rate », « Unknown » (pas à lui, déjà prise,
--                                                inconnue), « TooSoon » (a275 : apparue il y a moins de
--                                                Bubbles.ClaimMinAge s, elle reste à prendre), « Expired » ; bulle
--                                                payante : « Prompted » (fenêtre d'achat ouverte), « PromptGap »,
--                                                « NotForSale », « PromptFailed » (jamais true : rien n'est donné)
--   BubbleService.PaidGranted(player, multiplier)  12/12 : appelé par MonetizationService après avoir noté un boost
--                                                payé dans le profil (sans yield)
--   BubbleService.GetBubbles(player) -> { { id, multiplier, expiresAt, product?, price? } }   copie des bulles en cours
--   BubbleService.Step(now)                     un passage de la boucle (Heartbeat), pour les bancs
--   BubbleService.ForceNext(player, multiplier?) -> boolean
--                                                lot BULLE-1 (commande /bubble seule, DEV et Studio) : la prochaine bulle
--                                                de ce joueur vaut ×multiplier au lieu du tirage, prise dans la table en
--                                                vigueur (une bulle payante garde son produit et son prix) ; elle sort dès
--                                                qu'une bulle peut sortir (séance sur le tapis, place libre, pas de bonus
--                                                en cours avec BubbleNoneDuringBoost), sans attendre l'intervalle ; prise,
--                                                gains et expiration : le vrai code. false (rien de posé) : ×N absent de
--                                                la table, ou bulle payante pas en vente. nil efface. Jamais appelé : comme
--                                                avant.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Bubbles = require(ReplicatedStorage.Shared.Config.Bubbles)
local Net = require(ReplicatedStorage.Shared.Net.Net)
local StatsService = require(script.Parent.StatsService)
local TrainingService = require(script.Parent.TrainingService)

-- 12/12 (BubblesPaid) : product = ProductKey d'une bulle payante (nil : gratuite), price = son prix en Robux.
export type Bubble = { id: string, multiplier: number, expiresAt: number, product: string?, price: number? }

type State = {
	bubbles: { Bubble },
	nextSpawnAt: number,
	lastClaimAt: number,
	lastPromptAt: number, -- 12/12 : os.clock() de la dernière fenêtre d'achat ouverte (bulle payante)
	waiting: number, -- audit du 13/12 (FreeBubbleWaitsPaid) : 0 = rien ; sinon ×N d'une bulle gratuite prise pendant un boost payé, en attente
}

type Chance = { Multiplier: number, Percent: number, ProductKey: string? }

local BubbleService = {}

local states: { [Player]: State } = {}
local forcedNext: { [Player]: number } = {} -- lot BULLE-1 : ×N de la prochaine bulle (ForceNext)
local serial = 0
local rng = Random.new()

-- 12/12 (BubblesPaid) : boosts payés pas encore appliqués, champ du profil (créé par MonetizationService).
local OWED_FIELD = "PaidBubbleBoosts"
local OWED_MAX_MULTIPLIER = 1000 -- borne d'une entrée relue (valeur abîmée), celle de BubbleSpawn

-- Config/Monetization et DataService, cherchés au premier besoin (bancs à liste de modules fixe : absents = aucune
-- bulle payante, rien à appliquer).
local optionals: { [string]: any } = {}
local function optional(parent: Instance, name: string): any
	local found = optionals[name]
	if found == nil then
		local ok, result = pcall(function(): any
			local module = parent:FindFirstChild(name)
			return if module ~= nil and module:IsA("ModuleScript") then (require :: any)(module) else nil
		end)
		found = if ok and type(result) == "table" then result else false
		optionals[name] = found
	end
	return if found ~= false then found else nil
end
local function monetization(): any
	return optional(ReplicatedStorage.Shared.Config, "Monetization")
end
local function dataService(): any
	return optional(script.Parent, "DataService")
end

-- Audit du 13/12 : un interrupteur de Config/Features en vigueur (Shared/LiveFeatures ; absent d'un banc : coupé).
local function liveOn(name: string): boolean
	local live = optional(ReplicatedStorage.Shared, "LiveFeatures")
	if live == nil then
		return false
	end
	local ok, on = pcall(live.On, name)
	return ok and on == true
end
local function keepOn(): boolean
	return liveOn("PaidBubbleKeep")
end

-- Bulles payantes allumées dans ce jeu (Config/Monetization.BubblesPaid.Live).
local function paidLive(player: Player?): boolean
	local config = monetization()
	local paid = if config then config.BubblesPaid else nil
	if paid == nil or paid.Live ~= true then
		return false
	end
	-- L-821 : pas de bulle payante pendant le tuto (Features.TutorialNoPaidOffers) ; elles reviennent à la fin du tuto.
	local gate: any = config.TutorialNoPaidOffers
	if player ~= nil and gate ~= nil then
		local ok, blocked = pcall(gate, player)
		if ok and blocked == true then
			return false
		end
	end
	return true
end

-- Offre de la bulle payante `key` en vente maintenant dans ce jeu (allumé, Id ≠ 0, achats pas coupés), ou nil.
local function paidOffer(key: string?, player: Player?): any
	if key == nil or not paidLive(player) then
		return nil
	end
	local config = monetization()
	local offer = config.BubblesPaid.ByKey[key]
	if offer == nil or type(offer.Id) ~= "number" or offer.Id == 0 then
		return nil
	end
	local ok, blocked = pcall(config.PurchasesBlocked)
	if not ok or blocked == true then
		return nil
	end
	return offer
end

local function interval(): number
	return rng:NextNumber(Bubbles.SpawnMin, Bubbles.SpawnMax)
end

-- Table du tirage en vigueur : Bubbles.Chances (bulles payantes coupées, comme avant), ou Bubbles.PaidChances sans les
-- bulles payantes pas en vente dans ce jeu.
local function drawTable(player: Player?): { Chance }
	if not paidLive(player) then
		-- L-821 (Cantin, 13/12) : bulles payantes allumées mais joueur dans son tuto (TutorialNoPaidOffers) : ni bulle
		-- payante, ni ×10 ou ×20 gratuites ; seulement les bulles gratuites de PaidChances (sous ×PaidFrom).
		if player ~= nil and paidLive(nil) then
			local free: { Chance } = {}
			for _, chance in Bubbles.PaidChances do
				if chance.ProductKey == nil then
					table.insert(free, chance)
				end
			end
			return free
		end
		return Bubbles.Chances :: any
	end
	local list: { Chance } = {}
	for _, chance in Bubbles.PaidChances do
		if chance.ProductKey == nil or paidOffer(chance.ProductKey, player) ~= nil then
			table.insert(list, chance)
		end
	end
	return list
end

function BubbleService.Draw(roll: number, player: Player?): (number, string?)
	local list = drawTable(player)
	-- Coupé : roll tel quel (total 100, comme avant) ; allumé : remis à l'échelle des bulles en vente.
	local scaled = roll
	if list ~= (Bubbles.Chances :: any) then
		local sum = 0
		for _, chance in list do
			sum += chance.Percent
		end
		scaled = roll * sum / 100
	end
	local total = 0
	for _, chance in list do
		total += chance.Percent
		if scaled < total then
			return chance.Multiplier, chance.ProductKey
		end
	end
	local last = list[#list]
	return last.Multiplier, last.ProductKey
end

-- Lot BULLE-1 : la ligne ×multiplier de la table du tirage en vigueur pour ce joueur (trouvée, et son ProductKey).
local function chanceOf(player: Player, multiplier: number): (boolean, string?)
	for _, chance in drawTable(player) do
		if chance.Multiplier == multiplier then
			return true, chance.ProductKey
		end
	end
	return false, nil
end

local function spawnBubble(player: Player, state: State, now: number, forced: number?)
	local multiplier: number, key: string?
	if forced ~= nil then
		-- Lot BULLE-1 : ×N imposé (ForceNext), relu dans la table du moment (sinon sautée, rien ne sort).
		local found, forcedKey = chanceOf(player, forced)
		if not found then
			warn(`[BubbleService] bulle ×{forced} imposée à {player.Name} absente de la table du tirage : sautée`)
			return
		end
		multiplier, key = forced, forcedKey
	else
		multiplier, key = BubbleService.Draw(rng:NextNumber(0, 100), player)
	end
	local offer = paidOffer(key, player)
	if key ~= nil and offer == nil then
		return -- plus en vente (ne devrait pas arriver : le tirage les a écartées) : sautée
	end
	serial += 1
	local price: number? = if offer then math.clamp(math.floor(tonumber(offer.Price) or 1), 1, 100000) else nil
	local bubble: Bubble = {
		id = `B{serial}`,
		multiplier = multiplier,
		expiresAt = now + Bubbles.Lifetime,
		product = if offer then key else nil,
		price = price,
	}
	table.insert(state.bubbles, bubble)
	if price ~= nil then
		Net.Server.BubbleSpawn:Fire(player, bubble.id, bubble.multiplier, Bubbles.Lifetime, price)
	else
		Net.Server.BubbleSpawn:Fire(player, bubble.id, bubble.multiplier, Bubbles.Lifetime)
	end
end

-- 12/12 (BubblesPaid) : boosts payés de ce joueur pas encore appliqués (liste du profil, la plus ancienne d'abord), ou
-- nil (aucun, profil pas chargé, DataService absent).
local function owedOf(player: Player): { any }?
	local service = dataService()
	local data = if service then service.Get(player) else nil
	local list = if data then (data :: any)[OWED_FIELD] else nil
	return if type(list) == "table" and list[1] ~= nil then list else nil
end

-- Audit du 13/12 (PaidBubbleKeep) : entrée du boost payé dont le bonus tourne sur le tapis de ce joueur (retirée du profil
-- par applyOwed), tant que ce bonus est le sien.
local paidRunning: { [Player]: any } = {}

-- Oublie le boost payé suivi s'il ne tourne plus : séance finie (rendu déjà fait par boostCut, appelé pendant la fin de
-- séance), crédits tous versés, ou remplacé par une bulle plus forte.
local function settlePaid(player: Player)
	local entry = paidRunning[player]
	if
		entry ~= nil
		and (not TrainingService.IsTraining(player) or TrainingService.BubbleMultiplier(player) ~= entry.Multiplier)
	then
		paidRunning[player] = nil
	end
end

-- TrainingService.BoostCut (fin de séance) : un bonus ×multiplier garde `left` crédits pas versés. Boost payé suivi et
-- interrupteur allumé : son entrée revient en tête du profil avec Credits = left. Sans yield.
local function boostCut(player: Player, multiplier: number, left: number)
	local entry = paidRunning[player]
	paidRunning[player] = nil
	if entry == nil or entry.Multiplier ~= multiplier or not keepOn() then
		return
	end
	local service = dataService()
	local data: any = if service then service.Get(player) else nil
	if data == nil then
		warn(`[BubbleService] {player.Name} : boost payé ×{multiplier}, {left} crédit(s) pas versé(s), profil plus chargé`)
		return
	end
	if type(data[OWED_FIELD]) ~= "table" then
		data[OWED_FIELD] = {}
	end
	-- Revue du 13/12 : jamais plus que le reste payé (relances par une bulle gratuite, interrupteur d'attente coupé).
	local owedLeft = math.floor(left) - math.floor(entry.Extra or 0)
	entry.Extra = nil
	if owedLeft < 1 then
		return
	end
	entry.Credits = owedLeft
	table.insert(data[OWED_FIELD], 1, entry)
end

-- 12/12 (BubblesPaid) : applique le plus ancien boost payé si le joueur est en séance sur le tapis et qu'aucun bonus de
-- bulle ne tourne (sinon il attend : jamais écrasé). Sans yield. true : une entrée retirée (appliquée ou illisible).
local function applyOwed(player: Player): boolean
	if not TrainingService.IsTraining(player) then
		return false
	end
	local list = owedOf(player)
	if list == nil or TrainingService.BubbleMultiplier(player) > 1 then
		return false
	end
	local entry = table.remove(list, 1)
	local multiplier = if type(entry) == "table" then entry.Multiplier else nil
	if not (type(multiplier) == "number" and multiplier >= 1 and multiplier <= OWED_MAX_MULTIPLIER) then
		warn(`[BubbleService] {player.Name} : boost payé illisible ({tostring(multiplier)}) retiré de {OWED_FIELD}`)
		return true
	end
	local credits = if multiplier >= Bubbles.BigFrom then Bubbles.BoostCreditsBig else Bubbles.BoostCredits
	-- Audit du 13/12 (PaidBubbleKeep) : entrée rendue à une fin de séance : seulement ses crédits pas versés.
	local left = entry.Credits
	if type(left) == "number" and left < 1 then
		return true -- Credits à 0 ou négatif : rien à donner, l'entrée est retirée
	end
	if type(left) == "number" and left < credits then
		credits = math.floor(left)
	end
	if TrainingService.BubbleBoost(player, multiplier, credits) then
		paidRunning[player] = entry
		return true
	end
	-- Rythme coupé : le gain d'un coup, comme une bulle gratuite (annoncé avant la hausse de Speed, à un id à part).
	local gain = TrainingService.GainPerSecond(player) * multiplier
	if not (gain == gain and gain > 0 and gain < math.huge) then
		table.insert(list, 1, entry) -- gain illisible : gardé, réessayé au passage suivant
		return false
	end
	serial += 1
	Net.Server.BubbleGone:Fire(player, `P{serial}`, "Claimed", gain)
	if StatsService.AddSpeed(player, gain) == nil then
		table.insert(list, 1, entry)
		return false
	end
	return true
end

-- Audit du 13/12 (FreeBubbleWaitsPaid) : la bulle gratuite qui attendait la fin d'un boost payé s'applique dès que le
-- tapis n'a plus de bonus (un autre boost payé dû passe avant, applyOwed). Rythme coupé entre-temps : son gain d'un coup.
local function applyWaiting(player: Player, state: State)
	local multiplier = state.waiting
	if multiplier == 0 then
		return
	end
	settlePaid(player)
	if TrainingService.BubbleMultiplier(player) > 1 then
		return
	end
	state.waiting = 0
	paidRunning[player] = nil
	local credits = if multiplier >= Bubbles.BigFrom then Bubbles.BoostCreditsBig else Bubbles.BoostCredits
	if TrainingService.BubbleBoost(player, multiplier, credits) then
		return
	end
	local gain = TrainingService.GainPerSecond(player) * multiplier
	if gain == gain and gain > 0 and gain < math.huge then
		serial += 1
		Net.Server.BubbleGone:Fire(player, `P{serial}`, "Claimed", gain)
		StatsService.AddSpeed(player, gain)
	end
end

-- Retire toutes les bulles du joueur (descendu du tapis, parti, bulles coupées).
local function clear(player: Player)
	local state = states[player]
	if state == nil then
		return
	end
	states[player] = nil
	if player.Parent == Players then
		for _, bubble in state.bubbles do
			Net.Server.BubbleGone:Fire(player, bubble.id, "Cleared")
		end
	end
end

local function stepPlayer(player: Player, now: number)
	if not (Bubbles.Enabled and TrainingService.IsTraining(player)) then
		clear(player)
		return
	end
	local state = states[player]
	if state == nil then
		-- Début de séance : la première bulle vient après un intervalle, comme les suivantes.
		state = { bubbles = {}, nextSpawnAt = now + interval(), lastClaimAt = -math.huge, lastPromptAt = -math.huge, waiting = 0 }
		states[player] = state
	end
	local current = state :: State
	for index = #current.bubbles, 1, -1 do
		local bubble = current.bubbles[index]
		if now >= bubble.expiresAt then
			table.remove(current.bubbles, index)
			Net.Server.BubbleGone:Fire(player, bubble.id, "Expired")
		end
	end
	if
		liveOn("BubbleNoneDuringBoost")
		and (TrainingService.BubbleMultiplier(player) > 1 or current.waiting ~= 0 or owedOf(player) ~= nil)
	then
		-- Cantin 14/12 : jamais deux bulles à la fois : aucune pendant le bonus d'une bulle (gratuite ou payée) ni quand un
		-- boost payé attend ; la suivante vient un intervalle après la fin du bonus.
		current.nextSpawnAt = now + interval()
	elseif forcedNext[player] ~= nil and #current.bubbles < Bubbles.MaxAtOnce then
		-- Lot BULLE-1 (ForceNext) : la bulle imposée sort tout de suite ; la suivante, un intervalle plus tard.
		local forced = forcedNext[player]
		forcedNext[player] = nil
		spawnBubble(player, current, now, forced)
		current.nextSpawnAt = now + interval()
	elseif now >= current.nextSpawnAt then
		if #current.bubbles < Bubbles.MaxAtOnce then
			spawnBubble(player, current, now)
		end
		current.nextSpawnAt = now + interval()
	end
	applyOwed(player) -- 12/12 (BubblesPaid) : un boost payé en attente, s'il y en a un
	applyWaiting(player, current)
end

function BubbleService.Step(now: number)
	for _, player in Players:GetPlayers() do
		stepPlayer(player, now)
	end
	-- Joueurs partis entre deux passages (PlayerRemoving les retire aussi).
	for player in states do
		if player.Parent ~= Players then
			states[player] = nil
		end
	end
	-- Audit du 13/12 : boosts payés suivis qui ne tournent plus (joueurs partis compris, après leur fin de séance).
	for player in paidRunning do
		settlePaid(player)
	end
end

function BubbleService.Claim(player: Player, id: string): (boolean, string | number)
	local state = states[player]
	if state == nil or not TrainingService.IsTraining(player) then
		return false, "NotTraining"
	end
	local now = os.clock()
	if now - state.lastClaimAt < Bubbles.ClaimMinGap then
		return false, "Rate"
	end
	state.lastClaimAt = now
	local found: number? = nil
	for index, bubble in state.bubbles do
		if bubble.id == id then
			found = index
			break
		end
	end
	if found == nil then
		return false, "Unknown"
	end
	-- a275 (audit a272 F3) : bulle trop jeune pour un clic humain : refusée, elle reste à prendre.
	local fresh = state.bubbles[found] :: Bubble
	if now < fresh.expiresAt - Bubbles.Lifetime + Bubbles.ClaimMinAge then
		return false, "TooSoon"
	end
	if fresh.product ~= nil and now < fresh.expiresAt then
		-- 12/12 (BubblesPaid) : bulle payante : la fenêtre d'achat de SON produit (prix et Id du serveur) ; elle reste,
		-- rien n'est donné ici (seulement au reçu, MonetizationService).
		local offer = paidOffer(fresh.product, player)
		if offer == nil then
			return false, "NotForSale"
		end
		if now - state.lastPromptAt < Bubbles.PaidPromptGap then
			return false, "PromptGap"
		end
		state.lastPromptAt = now
		local ok, err = pcall(function()
			-- Cherché ici (bancs dont le faux Roblox n'a pas MarketplaceService : jamais appelé sans bulle payante).
			game:GetService("MarketplaceService"):PromptProductPurchase(player, offer.Id)
		end)
		if not ok then
			warn(`[BubbleService] fenêtre d'achat de {fresh.product} : {err}`)
			return false, "PromptFailed"
		end
		return false, "Prompted"
	end
	local bubble = table.remove(state.bubbles, found) :: Bubble
	if now >= bubble.expiresAt then
		Net.Server.BubbleGone:Fire(player, bubble.id, "Expired")
		return false, "Expired"
	end
	-- Cantin (09/12) : rythme du tapis allumé : les BoostCredits crédits suivants du tapis × N (BoostCreditsBig pour la
	-- plus forte à partir de ×BigFrom), versés une fois par seconde par TrainingService ; rien d'un coup.
	-- BubbleGone sans gain : le client ne montre pas de « +X », l'effet de rythme le remplace.
	settlePaid(player) -- audit du 13/12 : un boost payé déjà fini n'est plus suivi (avant que celle-ci prenne la place)
	if paidRunning[player] ~= nil and liveOn("FreeBubbleWaitsPaid") then
		-- Audit du 13/12 (P3, Cantin n° 8) : un boost payé tourne : la bulle est prise mais attend sa fin (la plus forte si
		-- deux), sans le relancer : il donne exactement ce qui est vendu.
		state.waiting = math.max(state.waiting, bubble.multiplier)
		Net.Server.BubbleGone:Fire(player, bubble.id, "Claimed")
		return true, 0
	end
	local kept = math.max(bubble.multiplier, TrainingService.BubbleMultiplier(player))
	local credits = if kept >= Bubbles.BigFrom then Bubbles.BoostCreditsBig else Bubbles.BoostCredits
	local tracked = paidRunning[player]
	local paidLeft = if tracked ~= nil then TrainingService.BubbleLeft(player) else 0
	if TrainingService.BubbleBoost(player, bubble.multiplier, credits) then
		if tracked ~= nil then
			-- Revue du 13/12 (PaidBubbleKeep, interrupteur d'attente coupé) : la relance donne `Extra` crédits de plus que le
			-- reste payé ; à la fin de séance, le reste rendu au profil les retranche (jamais plus que ce qui est payé).
			tracked.Extra = (tracked.Extra or 0) + math.max(0, credits - paidLeft)
		end
		Net.Server.BubbleGone:Fire(player, bubble.id, "Claimed")
		return true, 0
	end
	local gain = TrainingService.GainPerSecond(player) * bubble.multiplier
	if not (gain == gain and gain > 0 and gain < math.huge) then
		gain = 0 -- gain invalide : rien de versé, la bulle est quand même prise
	end
	-- Vague 65 (a215) : annoncé AVANT la hausse de Speed (remotes et attributs arrivent dans l'ordre) : le client sait
	-- que cette hausse vient d'une bulle et l'affiche « +X Speed », sans « /s » (GainController.NoteBubble).
	Net.Server.BubbleGone:Fire(player, bubble.id, "Claimed", gain)
	if gain > 0 and StatsService.AddSpeed(player, gain) == nil then
		gain = 0 -- profil plus chargé : rien de versé (le client oublie l'annonce après Hud.BubbleGain.Window)
	end
	return true, gain
end

-- 12/12 (BubblesPaid) : un boost ×multiplier payé vient d'être noté dans le profil (MonetizationService, après le
-- PurchaseId) : la bulle payante de ce multiplicateur encore à l'écran part (« Claimed »), puis le boost est appliqué
-- tout de suite si c'est possible (sinon au passage où il le devient). Sans yield.
function BubbleService.PaidGranted(player: Player, multiplier: number)
	local state = states[player]
	if state ~= nil then
		for index, bubble in state.bubbles do
			if bubble.product ~= nil and bubble.multiplier == multiplier then
				table.remove(state.bubbles, index)
				Net.Server.BubbleGone:Fire(player, bubble.id, "Claimed")
				break
			end
		end
	end
	applyOwed(player)
end

-- Lot BULLE-1 (voir l'en-tête) : ×multiplier pour la prochaine bulle de ce joueur ; nil efface. Sans yield.
function BubbleService.ForceNext(player: Player, multiplier: number?): boolean
	if multiplier == nil then
		forcedNext[player] = nil
		return true
	end
	local found, key = chanceOf(player, multiplier)
	if not found or (key ~= nil and paidOffer(key, player) == nil) then
		return false
	end
	forcedNext[player] = multiplier
	return true
end

function BubbleService.GetBubbles(player: Player): { Bubble }
	local state = states[player]
	local copy: { Bubble } = {}
	if state then
		for _, bubble in state.bubbles do
			table.insert(copy, table.clone(bubble))
		end
	end
	return copy
end

function BubbleService.Init()
	TrainingService.BoostCut = boostCut -- audit du 13/12 (PaidBubbleKeep) : fin de séance pendant un boost payé
	Net.Server.ClaimBubble:Connect(function(player: Player, id: string)
		BubbleService.Claim(player, id)
	end)
	RunService.Heartbeat:Connect(function()
		BubbleService.Step(os.clock())
	end)
	Players.PlayerRemoving:Connect(function(player: Player)
		states[player] = nil
		forcedNext[player] = nil
	end)
end

return BubbleService
