--!strict
-- UnlockBannerRules (L-905, Clément 14/12 ; UI-018) : règles pures des bandeaux « Next Zone » (TreadmillGoalController) et
-- « Unlock » (UnlockBannerController). Aucun service Roblox, aucune valeur de jeu : les listes, prix et états viennent de
-- l'appelant (Config, attributs posés par le serveur). Testé hors Studio par le banc bandeaux.
--
-- API :
--   Rules.NextZoneMode(boardOn, treadmillOnly, machine, hasBoard) -> "Hidden" | "Billboard" | "Hud"
--       boardOn = Features.TreadmillGoalBoard (ou …Dev) ; treadmillOnly = Features.NextZoneTreadmillOnly (ou …Dev) ;
--       machine = attribut TrainingMachine du joueur ; hasBoard = panneau du tapis trouvé. Coupé : comme avant.
--   Rules.NextUnowned(list, owned) -> Entry?
--       premier article de `list` (ordre Order) ni possédé, ni retiré, ni gratuit.
--   Rules.BestAffordable(list, owned, cash) -> Entry?
--       Cantin 17/12 (Features.BannerBestPick) : dernier article de `list` (Order le plus grand) ni possédé, ni retiré, ni
--       gratuit, que `cash` paie, et meilleur que le meilleur déjà possédé (Order plus grand : « ça ne sert à rien de
--       proposer quelque chose de plus nul que ce qu'on a déjà ») ; nil si aucun.
--   Rules.Pick(input) -> Candidate?
--       article à montrer : l'arme, puis l'amélioration du tapis, puis le trail (UI-018 v4 : la zone, puis l'arme,
--       l'amélioration et le trail ; la zone n'est pas un bandeau Unlock) ; seulement si l'argent le paie et s'il n'a pas
--       déjà été montré dans la séance (`seen`, par clé).
--   Rules.CanShow(state) -> boolean
--       un bandeau peut descendre : interrupteur allumé, aucun bandeau à l'écran, pas sur le tapis, pas de poursuite, pas
--       de portage, pas de tuto, au moins `gap` s depuis la fin du dernier.
--   Rules.BuyAction(kind) -> "Buy" | "Open"
--       BUY du bandeau : « Buy » = achat tout de suite par BuyItem (amélioration du tapis : le serveur l'accepte sur sa
--       parcelle) ; « Open » = la boutique s'ouvre sur l'objet (arme, trail : le serveur n'en vend qu'au comptoir).

local Rules = {}

export type Entry = { Id: string, Order: number, Price: number, Retired: boolean? }
export type Candidate = { kind: string, id: string, price: number, key: string }
export type PickInput = {
	cash: number,
	weapon: Entry?, -- prochaine arme (NextUnowned), prix en jeu
	trail: Entry?, -- prochain trail (NextUnowned)
	upgradeId: string?, -- "Treadmill"
	upgradeCost: number?, -- prix du niveau suivant ; nil = niveau max
	upgradeLevel: number?, -- niveau enregistré (pour la clé : un bandeau par niveau)
	upgradeAllowed: boolean, -- le joueur est dans sa boutique (le serveur n'y vend le tapis que là)
	seen: { [string]: boolean },
}
export type ShowState = {
	on: boolean,
	shown: boolean,
	onTreadmill: boolean,
	chased: boolean,
	carrying: boolean,
	tutorial: boolean,
	sinceLast: number,
	gap: number,
}

function Rules.NextZoneMode(boardOn: boolean, treadmillOnly: boolean, machine: any, hasBoard: boolean): string
	if not boardOn then
		return "Hidden"
	end
	if treadmillOnly then
		return if machine == "Treadmill" then "Hud" else "Hidden"
	end
	return if hasBoard then "Billboard" else "Hidden"
end

function Rules.NextUnowned(list: { Entry }, owned: { [string]: boolean }): Entry?
	local best: Entry? = nil
	for _, entry in list do
		if not owned[entry.Id] and entry.Retired ~= true and entry.Price > 0 then
			if best == nil or entry.Order < (best :: Entry).Order then
				best = entry
			end
		end
	end
	return best
end

function Rules.BestAffordable(list: { Entry }, owned: { [string]: boolean }, cash: number): Entry?
	local floor = -math.huge -- Order du meilleur article déjà possédé
	for _, entry in list do
		if owned[entry.Id] and entry.Order > floor then
			floor = entry.Order
		end
	end
	local best: Entry? = nil
	for _, entry in list do
		if not owned[entry.Id] and entry.Retired ~= true and entry.Price > 0 and entry.Price <= cash and entry.Order > floor then
			if best == nil or entry.Order > (best :: Entry).Order then
				best = entry
			end
		end
	end
	return best
end

function Rules.Pick(input: PickInput): Candidate?
	local cash = input.cash
	local weapon = input.weapon
	if weapon ~= nil and cash >= weapon.Price then
		local key = "Weapon:" .. weapon.Id
		if not input.seen[key] then
			return { kind = "Weapon", id = weapon.Id, price = weapon.Price, key = key }
		end
	end
	local cost = input.upgradeCost
	local upgradeId = input.upgradeId
	if input.upgradeAllowed and upgradeId ~= nil and cost ~= nil and cash >= cost then
		local key = `Upgrade:{upgradeId}:{input.upgradeLevel or 0}`
		if not input.seen[key] then
			return { kind = "Upgrade", id = upgradeId, price = cost, key = key }
		end
	end
	local trail = input.trail
	if trail ~= nil and cash >= trail.Price then
		local key = "Trail:" .. trail.Id
		if not input.seen[key] then
			return { kind = "Trail", id = trail.Id, price = trail.Price, key = key }
		end
	end
	return nil
end

function Rules.CanShow(state: ShowState): boolean
	return state.on
		and not state.shown
		and not state.onTreadmill
		and not state.chased
		and not state.carrying
		and not state.tutorial
		and state.sinceLast >= state.gap
end

function Rules.BuyAction(kind: string): string
	return if kind == "Upgrade" then "Buy" else "Open"
end

return Rules
