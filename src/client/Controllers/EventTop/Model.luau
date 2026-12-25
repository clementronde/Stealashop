--!strict
-- EventTop/Model (client ; L-1030, Features.EventTop) : ce qui tourne en ce moment, prêt à montrer en haut de l'écran, et la forme de
-- la rangée. Lecture seule : attributs du Workspace et du joueur que le jeu applique déjà ; aucun effet, aucune durée de jeu, aucun
-- remote. Module d'aide de EventTopController.
--
--   Un effet = une entrée, même avec plusieurs sources ; seules celles qui ont une fin comptent (les passes permanents : jamais).
--   SPEED, CASH, WEAK GLASS et TRUCKS se multiplient, LUCK s'additionne (Shared/LuckP3, comme le tirage).
--   Temps d'une entrée = sa source qui finit en premier. Thème (DISCO…) : sa carte porte ses boosts ; la carte d'un de ces effets ne
--   vient que s'il a une autre source, avec le total des deux.
--
--   Model.Collect(workspace, player, now) -> { Entry }   dans l'ordre : à faire (camion, fourgon, coffre), événements, boosts ;
--                                                        celui qui finit en premier d'abord
--   Model.Launches(workspace, now) -> { Launch }         ce qu'un admin (ou le planning) a lancé et qui tourne : à annoncer
--   Model.Targets(workspace, now) -> { Launch }          L-1053 : camion, fourgon en route et coffre, à annoncer aussi
--   Model.Row(entries, maxWidth, widths) -> { Slot }     forme de la rangée (carte, courte, tuile, « +N »)
--   Model.FactorText(n) -> "×1.5"

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local AdminAbuse = require(Config:WaitForChild("AdminAbuse")) :: any
local FortuneTower = require(Config:WaitForChild("FortuneTower")) :: any
local ArmoredVan = require(Config:WaitForChild("ArmoredVan")) :: any
local LiveEvents = require(Config:WaitForChild("LiveEvents")) :: any
local Monetization = require(Config:WaitForChild("Monetization")) :: any
local Settings = require(Config:WaitForChild("EventTop")) :: any
local ShelfOpen = require(Config:WaitForChild("ShelfOpen")) :: any
local EventMutations = require(Shared:WaitForChild("EventMutations")) :: any
local LuckP3 = require(Shared:WaitForChild("LuckP3")) :: any
local OpenLuck = require(Shared:WaitForChild("OpenLuck")) :: any

export type Source = { Text: string, Factor: number?, EndsAt: number, Theme: boolean, Slot: string? }
export type Part = { Look: string, Text: string, Name: string }
export type Entry = {
	Key: string,
	Rank: number, -- 1 à faire, 2 événement, 3 boost
	Look: string, -- dossier de Looks
	Event: string?, -- événement live sans effet chiffré : Id (Settings.Events)
	Factor: string?, -- « ×4 »
	EndsAt: number,
	Last: boolean, -- plus qu'une source : elle rougit à la fin
	Sources: { Source },
	Parts: { Part }?, -- thème : les boosts qu'il donne encore
	Mutation: { Name: string, Factor: string }?,
	Theme: string?,
	Zone: number?,
	HP: number?,
	MaxHP: number?,
	Progress: number?, -- fourgon, de 0 à 1
}
export type Launch = {
	Key: string,
	Kind: string, -- "Theme", "Event", "Boost", "Target" (Targets), ou "Given" : boost parti avec le thème en cours, qui l'annonce
	Id: string,
	EndsAt: number,
	Effects: { { Effect: string, Factor: number } }, -- "Boost" : les effets à montrer
	Zone: number?, -- "Target"
	HP: number?,
	MaxHP: number?,
	Here: boolean?, -- "Target" : déjà posé ; faux : le coffre est annoncé, il arrive
}
export type Slot = { Template: string, Width: number, Entry: Entry?, More: number? }

-- Effets dans l'ordre d'écriture ; Look : Looks.Boost_<Effet>. Live : effet de Config/LiveEvents ; Invert : le facteur montré est 1 / N.
local EFFECTS = { "Speed", "Luck", "Cash", "Glass", "Trucks", "SleepGuards" }
local LIVE: { [string]: { Effect: string, Invert: boolean } } = {
	TrainingGain = { Effect = "Speed", Invert = false },
	ShelfLuck = { Effect = "Luck", Invert = false },
	Income = { Effect = "Cash", Invert = false },
	WindowHealth = { Effect = "Glass", Invert = true },
	TruckDelay = { Effect = "Trucks", Invert = true },
}

local Model = {}

local function finite(value: any): number?
	return if type(value) == "number" and value == value and value > -math.huge and value < math.huge then value else nil
end

function Model.FactorText(factor: number): string
	return AdminAbuse.FactorText(factor)
end

-- Heure de fin encore à venir dans un attribut, sinon nil.
local function ending(holder: Instance, attribute: any, now: number): number?
	local endsAt = if type(attribute) == "string" then finite(holder:GetAttribute(attribute)) else nil
	return if endsAt and endsAt > now then endsAt else nil
end

local function liveFormat(workspace: Instance, now: number): (any, number?)
	local id = workspace:GetAttribute(LiveEvents.IdAttribute)
	local format = if type(id) == "string" then LiveEvents.ById[id] else nil
	local endsAt = ending(workspace, LiveEvents.EndsAtAttribute, now)
	if format == nil or endsAt == nil then
		return nil, nil
	end
	return format, endsAt
end

-- Effets chiffrés d'un événement live, dans l'ordre d'EFFECTS.
local function liveEffects(format: any): { { Effect: string, Factor: number } }
	local list: { { Effect: string, Factor: number } } = {}
	for name, factor in format.Effects do
		local known = LIVE[name]
		if known then
			table.insert(list, { Effect = known.Effect, Factor = if known.Invert then 1 / factor else factor })
		end
	end
	table.sort(list, function(a, b): boolean
		return (table.find(EFFECTS, a.Effect) or 0) < (table.find(EFFECTS, b.Effect) or 0)
	end)
	return list
end

-- Boost d'admin parti avec le thème en cours, à son facteur et à sa durée.
local function ofTheme(theme: any, item: any): boolean
	if theme == nil or math.abs(item.EndsAt - theme.EndsAt) > Settings.ThemeGap then
		return false
	end
	for _, given in theme.Theme.Boosts do
		if given.Boost == item.Boost.Id and math.abs(given.Factor - item.Factor) < 0.005 then
			return true
		end
	end
	return false
end

local function boostSources(workspace: Instance, player: Instance, now: number, theme: any): { [string]: { Source } }
	local sources: { [string]: { Source } } = {}
	for _, effect in EFFECTS do
		sources[effect] = {}
	end
	local texts = Settings.Texts
	-- slot : place de la source dans la somme de Luck (Config/LuckP3.Boosts).
	local function add(effect: string, factor: any, endsAt: number?, text: string, slot: string?, fromTheme: boolean?)
		local number = finite(factor)
		if endsAt and (effect == "SleepGuards" or (number ~= nil and number > 0 and number ~= 1)) then
			table.insert(sources[effect], { Text = text, Factor = number, EndsAt = endsAt, Theme = fromTheme == true, Slot = slot })
		end
	end
	for _, item in AdminAbuse.ReadActive(workspace, now) do
		add(item.Boost.Id, item.Factor, item.EndsAt, texts.Event, "Admin", ofTheme(theme, item))
	end
	local format, liveEnds = liveFormat(workspace, now)
	local live: { { Effect: string, Factor: number } } = if format then liveEffects(format) else {}
	for _, effect in live do
		add(effect.Effect, effect.Factor, liveEnds, texts.Event, "Event")
	end
	local luck = Monetization.ServerLuck
	add("Luck", OpenLuck.ServerLuckFor(player :: any), ending(workspace, luck.EndsAtAttribute, now), texts.Server, "Server")
	local server = Monetization.ServerBoosts
	for _, kind in server.Kinds do
		add(kind, workspace:GetAttribute(server[kind].Attribute), ending(workspace, server[kind].EndsAtAttribute, now), texts.Server)
	end
	add("Luck", player:GetAttribute(ShelfOpen.LuckV2.PersonalAttribute), ending(player, ShelfOpen.LuckV2.PersonalEndsAtAttribute, now), texts.Boost, "Dose")
	-- LiveEvents.BoostPills : vigiles endormis (tout le serveur), ×2 Cash et ×2 Speed de 30 min (facteur fixe).
	for _, boost in LiveEvents.BoostPills do
		local factor = if boost.Factor then tonumber((string.gsub(boost.Factor, "×", ""))) else nil
		if boost.Holder == "Workspace" then
			add("SleepGuards", nil, ending(workspace, boost.EndsAt, now), texts.Boost)
		elseif factor then
			add(if boost.Short == "SPEED" then "Speed" else "Cash", factor, ending(player, boost.EndsAt, now), texts.Boost)
		end
	end
	add("Cash", Monetization.CashBoost.Multiplier, ending(player, "CashBoostEndsAt", now), texts.Boost)
	add("Speed", Monetization.TreadmillAd.Multiplier, ending(player, Monetization.TreadmillAd.Attribute, now), texts.Ad)
	return sources
end

-- Ce que le jeu applique avec ces sources : somme pour LUCK (règle du tirage, Shared/LuckP3), produit pour le reste.
local function total(effect: string, sources: { Source }): number?
	if effect == "SleepGuards" then
		return nil
	end
	local product = 1
	local parts: { [string]: number } = {}
	for _, source in sources do
		product *= source.Factor or 1
		if source.Slot then
			parts[source.Slot] = source.Factor or 1
		end
	end
	return if effect == "Luck" and LuckP3.On() then LuckP3.Boosts(parts) else product
end

local function soonest(sources: { Source }): number
	local first = math.huge
	for _, source in sources do
		first = math.min(first, source.EndsAt)
	end
	return first
end

local function sorted(sources: { Source }): { Source }
	table.sort(sources, function(a: Source, b: Source): boolean
		return a.EndsAt < b.EndsAt
	end)
	return sources
end

-- Camion et coffre (PV), fourgon (chemin fait) : attributs du Workspace ; un seul absent = pas de carte.
local function addTargets(list: { Entry }, workspace: Instance, now: number)
	for _, name in { "Truck", "Vault" } do
		local endsAt = ending(workspace, name .. "EndsAt", now)
		local hp, maxHP = finite(workspace:GetAttribute(name .. "HP")), finite(workspace:GetAttribute(name .. "MaxHP"))
		if endsAt and hp and maxHP and hp > 0 and maxHP > 0 then
			table.insert(list, {
				Key = name, Rank = 1, Look = name, EndsAt = endsAt, Last = true, Sources = {},
				Zone = finite(workspace:GetAttribute(name .. "Zone")), HP = hp, MaxHP = maxHP,
			})
		end
	end
	local vanEnds = if Settings.VanCard then ending(workspace, ArmoredVan.EndsAtAttribute, now) else nil
	if vanEnds and workspace:GetAttribute(ArmoredVan.StateAttribute) == "Road" then
		table.insert(list, {
			Key = "Van", Rank = 1, Look = "Van", EndsAt = vanEnds, Last = true, Sources = {},
			Progress = math.clamp(1 - (vanEnds - now) / ArmoredVan.TravelTime, 0, 1),
		})
	end
end

function Model.Collect(workspace: Instance, player: Instance, now: number): { Entry }
	local list: { Entry } = {}
	addTargets(list, workspace, now)
	local theme = AdminAbuse.ReadTheme(workspace, now)
	local sources = boostSources(workspace, player, now, theme)
	if theme then
		local parts: { Part } = {}
		local mine: { Source } = {}
		for _, effect in EFFECTS do
			for _, source in sources[effect] do
				if source.Theme then
					local text = Model.FactorText(source.Factor :: number)
					table.insert(parts, { Look = "Boost_" .. effect, Text = text, Name = AdminAbuse.ById[effect].Name })
					table.insert(mine, { Text = AdminAbuse.ById[effect].Name, Factor = source.Factor, EndsAt = source.EndsAt, Theme = true })
				end
			end
		end
		local mutation = EventMutations.Current()
		table.insert(list, {
			Key = "Theme_" .. theme.Theme.Id, Rank = 2, Look = "Theme_" .. theme.Theme.Id, Theme = theme.Theme.Id,
			EndsAt = theme.EndsAt, Last = true, Sources = mine, Parts = parts,
			Mutation = if mutation then { Name = mutation.DisplayNameUpper, Factor = Model.FactorText(mutation.IncomeMultiplier) } else nil,
		})
	end
	local format, liveEnds = liveFormat(workspace, now)
	if format and liveEnds and #liveEffects(format) == 0 then
		table.insert(list, { Key = "Live_" .. format.Id, Rank = 2, Look = "Event_" .. format.Id, Event = format.Id, EndsAt = liveEnds, Last = true, Sources = {} })
	end
	for _, effect in EFFECTS do
		local found = sources[effect]
		local other = false
		for _, source in found do
			other = other or not source.Theme
		end
		local value = if other then total(effect, found) else nil
		if other and value ~= 1 then
			table.insert(list, {
				Key = "Boost_" .. effect, Rank = 3, Look = "Boost_" .. effect, Factor = if value then Model.FactorText(value) else nil,
				EndsAt = soonest(found), Last = #found == 1, Sources = sorted(found),
			})
		end
	end
	table.sort(list, function(a: Entry, b: Entry): boolean
		if a.Rank ~= b.Rank then
			return a.Rank < b.Rank
		elseif a.EndsAt ~= b.EndsAt then
			return a.EndsAt < b.EndsAt
		end
		return a.Key < b.Key
	end)
	return list
end

function Model.Launches(workspace: Instance, now: number): { Launch }
	local list: { Launch } = {}
	local theme = AdminAbuse.ReadTheme(workspace, now)
	if theme then
		table.insert(list, { Key = "Theme_" .. theme.Theme.Id, Kind = "Theme", Id = theme.Theme.Id, EndsAt = theme.EndsAt, Effects = {} })
	end
	local format, liveEnds = liveFormat(workspace, now)
	if format and liveEnds then
		local effects = liveEffects(format)
		table.insert(list, { Key = "Live_" .. format.Id, Kind = if #effects == 0 then "Event" else "Boost", Id = format.Id, EndsAt = liveEnds, Effects = effects })
	end
	for _, item in AdminAbuse.ReadActive(workspace, now) do
		table.insert(list, {
			Key = "Abuse_" .. item.Boost.Id, Kind = if ofTheme(theme, item) then "Given" else "Boost", Id = item.Boost.Id,
			EndsAt = item.EndsAt, Effects = { { Effect = item.Boost.Id, Factor = item.Factor } },
		})
	end
	return list
end

-- L-1053 : VaultZone et VaultPosition arrivent une seconde avant le coffre (FortuneTowerService), VaultEndsAt et ses PV avec lui
-- (EventTopService).
function Model.Targets(workspace: Instance, now: number): { Launch }
	local list: { Launch } = {}
	for _, name in { "Truck", "Vault" } do
		local endsAt = ending(workspace, name .. "EndsAt", now)
		local zone, hp = finite(workspace:GetAttribute(name .. "Zone")), finite(workspace:GetAttribute(name .. "HP"))
		local coming = name == "Vault" and zone ~= nil and workspace:GetAttribute("VaultEndsAt") == nil
		if (endsAt or coming) and (hp == nil or hp > 0) then
			table.insert(list, {
				Key = name, Kind = "Target", Id = name, EndsAt = endsAt or now + FortuneTower.Lifetime, Effects = {},
				Zone = zone or (if name == "Vault" then FortuneTower.Zone else nil), Here = endsAt ~= nil,
				HP = hp, MaxHP = finite(workspace:GetAttribute(name .. "MaxHP")),
			})
		end
	end
	local vanEnds = ending(workspace, ArmoredVan.EndsAtAttribute, now)
	if vanEnds and workspace:GetAttribute(ArmoredVan.StateAttribute) == "Road" then
		table.insert(list, { Key = "Van", Kind = "Target", Id = "Van", EndsAt = vanEnds, Effects = {}, Here = true })
	end
	return list
end

-- widths : largeurs des modèles (CardShort, Tile, CardMore), écart (Gap) et Full(entrée) = largeur de sa carte complète.
export type Widths = { CardShort: number, Tile: number, CardMore: number, Gap: number, Full: (Entry) -> number }
function Model.Row(entries: { Entry }, maxWidth: number, widths: Widths): { Slot }
	local slots: { Slot } = {}
	local small = if #entries > Settings.ShortCards then "Tile" else "CardShort"
	for index, entry in entries do
		local template = small
		if entry.Rank == 1 and index == 1 then
			template = "CardTarget" -- la première à faire reste complète : elle a les PV
		elseif #entries <= Settings.FullCards then
			template = "CardFull"
		end
		local width = if template == "Tile" then widths.Tile elseif template == "CardShort" then widths.CardShort else widths.Full(entry)
		table.insert(slots, { Template = template, Width = width, Entry = entry })
	end
	local function wide(): number
		local sum = widths.Gap * math.max(#slots - 1, 0)
		for _, slot in slots do
			sum += slot.Width
		end
		return sum
	end
	if wide() > maxWidth then
		for _, slot in slots do
			if slot.Template == "CardShort" then
				slot.Template, slot.Width = "Tile", widths.Tile
			end
		end
	end
	local hidden = 0
	while wide() > maxWidth and #slots > (if hidden == 0 then 1 else 2) do
		if hidden > 0 then
			table.remove(slots) -- la carte « +N », refaite plus bas
		end
		table.remove(slots)
		hidden += 1
		table.insert(slots, { Template = "CardMore", Width = widths.CardMore, More = hidden })
	end
	return slots
end

return table.freeze(Model)
