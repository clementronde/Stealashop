--!strict
-- OpenLuck (a476, 25/11 ; liaison L-374 et L-375) : LA formule de la chance d'une ouverture de colis de rayon, commune
-- à tous les chemins du serveur (StoreHeistService : startReveal, cinématique d'un colis de magasin ; startOpening,
-- colis d'un rayon d'événement, camion et Fortune Tower). Le serveur seul la calcule ; le client ne lit que le résultat.
--
--   chance = Table × Event × Server × Skill          (puis l'accroche du tuto, si elle répond, la remplace)
--     Table   chance tirée dans Config/ShelfOpen.LuckTable (×1 à ×10 ; ×1 si Reveal.TableLuck est coupé) ;
--     Event   bonus d'un événement live (attribut LiveEventShelfLuck du Workspace, EventService ; ×1 dans la
--             cinématique tant que Config/ShelfOpen.Reveal.EventLuck est coupé) ;
--     Server  chance du serveur achetée en Robux (attribut ServerLuck du Workspace, MonetizationService : ×2, ×4, ×8) ;
--     Skill   compétence BoxLuck de l'ouvreur (Config/SkillTree, Effects[niveau] : ×1,1 à ×1,5 ; ×1 sans achat ou
--             tuile coupée : Features.SkillBoxLuck / SkillBoxLuckDev). Niveau lu dans l'attribut Skill_BoxLuck du
--             Player, que SkillTreeService seul écrit (un attribut changé par le client ne remonte pas au serveur).
--   Potion : aucune potion de chance n'existe (Config/Potions : Money, Strength, Invisibility) ; PotionLuck de l'arbre
--   rapproche les apparitions des potions et n'entre pas ici.
-- Chaque facteur illisible (nil, NaN, infini, sous son minimum) vaut ×1 ; Table, Server et Skill jamais sous ×1, Event
-- jamais sous ×0,001. Aucun plafond : la plus forte pile possible aujourd'hui est 10 × 8 × 1,5 = ×120 (×3 de plus si un
-- événement LuckRush tourne pendant un colis d'événement). La chance ne force aucune rareté : elle multiplie le poids des
-- raretés au-dessus de la caisse (Config/ShelfBoxes.ContentWeights) et des paliers lourds (Shared/ItemWeight), puis
-- tout est ramené à 100 % ; la caisse et les raretés en dessous gardent leur part, toujours > 0.
-- La cote « 1 IN N » (Shared/ItemOdds) ne compte ni Event, ni Server, ni Skill : c'est la chance de l'objet lui-même.
--
-- API :
--   OpenLuck.Combine(parts) -> number       parts = { Table: any, Event: any, Server: any, Skill: any } (valeurs brutes)
--   OpenLuck.SkillFactor(level: any) -> number   Effects[niveau] de BoxLuck (niveau borné à Coded) ; 1 sinon
--   OpenLuck.SkillFactorOf(player: Player) -> number   SkillFactor de l'attribut Skill_BoxLuck du joueur
--   L-941 (Features.LockpickSkill, Config/SkillTree.LockpickSkill) : la tuile Box Luck devient le crochetage ; SkillFactor
--   vaut alors 1 tant que LockpickOnOpen est en vigueur (lu à l'appel, Shared/LiveFeatures ; le niveau garde son sens :
--   Reveal/OpenPick y lit les zones du crochetage) ; LockpickOnOpen coupé : Effects[niveau], comme avant.

--
-- a486 (Cantin, 25/11 ; note d'a479, section 5) : modèle « R2, sans plafond », allumé par OpenLuck.V2
-- (Features.LuckModelV2 partout, ou LuckModelV2Dev dans le jeu DEV ; coupé : tout ce qui suit est sans effet et la
-- chance est celle d'a476, octet pour octet) :
--   chance achetée = Personal × Skill × Server        Personal : ×3 Luck (attributs PersonalLuck et PersonalLuckEndsAt
--                                                     du Player, Config/ShelfOpen.LuckV2, écrits par le serveur seul)
--   table du ×N    les entrées à partir de ShelfOpen.LuckV2.BoostedMinLuck (×8, ×10) × chance achetée, prises sur ×1
--   chance finale  ×N tiré × Event × chance achetée (Combine avec Personal)
--   chance du serveur, en plus : rareté des colis mis en rayon, mutations d'effet ; serveur × personnelle : la roue
--   (StoreHeistService, Config/Mutations.Roll, WheelService), par la même règle Shift. Aucun plafond.
--   OpenLuck.V2: boolean
--   OpenLuck.PersonalFactor(value, endsAt, now) -> number    value si finie ≥ 1 et endsAt > now ; 1 sinon
--   OpenLuck.PersonalFactorOf(player) -> number              PersonalFactor des attributs du joueur (0 sans V2 : ×1)
--                                                            L-950 : × PassFactorOf(player) (gamepass ×2 Luck permanent)
--   OpenLuck.PassFactorOf(player) -> number                  L-950 : Config/Monetization.DoubleLuck.Factor si le joueur
--                                                            possède le gamepass (attribut PassDoubleLuck, posé par le serveur
--                                                            seul) et si son compte permet les objets payants au hasard
--                                                            (PaidRandomItems = « allowed », comme ServerLuckFor) ; 1 sinon
--   OpenLuck.Bought(parts) -> number                         Personal × Skill × Server (chaque facteur ≥ 1)
--   OpenLuck.ServerLuckFor(player?) -> any                   01/12 (L-583) : la chance du serveur qui pèse sur ce joueur
--        (attribut ServerLuck du Workspace) seulement si la règle Roblox de son compte, lue par le serveur, permet les
--        objets payants au hasard (attribut PaidRandomItems = « allowed ») ; restreint ou règle encore inconnue : nil
--        (chances gratuites). Sans joueur (rayons mis en stock, pluie d'objets) : la chance du serveur.
--   OpenLuck.Shift(weights, base, isRare, factor) -> { number }
--        poids relatifs : ceux d'indice isRare(i) × factor, la hausse prise sur weights[base] (jamais sous 0) ; le
--        tirage ramène le total à 100 %. factor ≤ 1 ou illisible : une copie inchangée.
--   OpenLuck.LuckTable(entries, bought) -> entries           la table du ×N de la règle R2
--   OpenLuck.StockOdds(odds, list, factor) -> odds          rareté des colis en rayon avec la chance du serveur
--   OpenLuck.ShelfOdds(odds, list, factor) -> odds          Luck P3 (18/12) : la même pour les RAYONS seuls : règle par cran allumée, StockOdds coupé
--   Luck P3 ADDITIVE (validation finale de Cantin, 18/12 nuit ; Shared/LuckP3) : DoseFactorOf, P3Event, P3Parts, P3Rule,
--        WheelLuck (plus bas) : chaque ×N lu à part, leur SOMME faite par Shared/LuckP3.Boosts ; ni Skill ni Gift.
--   OpenLuck.Additive: boolean                              a513 : bonus additifs (Features.LuckAdditive, LuckAdditiveDev
--        en DEV et TEST) : Bought = somme des bonus actifs (×1 sans aucun) et Combine = Table × Event × Bought ; coupé : les produits
--
-- Cantin (12/12, Features.GroupGiftClaim) : cadeau du groupe = ×2 de chance personnelle 30 min, « globale » : la part Gift
-- de Combine multiplie TOUT le reste (Table, Event, Server, Skill, Personal ; additif ou non), pour ce joueur seul. Elle
-- n'entre pas dans Bought (table du ×N, rareté du stock, mutations, roue : inchangés). Attributs du Player GiftLuck (facteur)
-- et GiftLuckEndsAt (heure serveur de fin), écrits par GroupGiftService seul ; absents : ×1, Combine octet pour octet.
--   OpenLuck.GiftFactorOf(player) -> number                 PersonalFactor des attributs GiftLuck / GiftLuckEndsAt

local Config = script.Parent:WaitForChild("Config")
local SkillTree = require(Config:WaitForChild("SkillTree"))

-- Config/Features, Config/ProductIds et Config/ShelfOpen chargés s'ils sont là (bancs à liste de modules fixe) ; sans eux,
-- V2 coupé (et sans ShelfOpen.LuckV2 : ×1 personnel, table du ×N inchangée).
local function optional(name: string): any
	local found, module = pcall(function(): any
		return Config:FindFirstChild(name)
	end)
	if found and module ~= nil then
		local ok, result = pcall(require, module :: any)
		if ok and type(result) == "table" then
			return result
		end
	end
	return {}
end
local Features: any = optional("Features")
local ProductIds: any = optional("ProductIds")
local ShelfOpen: any = optional("ShelfOpen")

local OpenLuck = {}

OpenLuck.SkillId = "BoxLuck"
OpenLuck.V2 = Features.LuckModelV2 == true or (Features.LuckModelV2Dev == true and ProductIds.IsDev == true)

export type Parts = { Table: any, Event: any, Server: any, Skill: any, Personal: any?, Gift: any? }

-- Cantin (12/12) : attributs du Player de la chance du cadeau du groupe (GroupGiftService).
OpenLuck.GiftAttribute = "GiftLuck"
OpenLuck.GiftEndsAtAttribute = "GiftLuckEndsAt"

local function factor(value: any, minimum: number): number
	if type(value) == "number" and value == value and value >= minimum and value < math.huge then
		return value
	end
	return 1
end

-- a513 (Cantin, 27/11) : bonus additifs (Features.LuckAdditive partout, ou LuckAdditiveDev en DEV et TEST) : les bonus
-- (serveur, arbre, personnelle) s'additionnent comme le joueur les lit : la somme des bonus actifs (au-dessus de ×1),
-- ×3 et ×2 donnent ×5 (exemple de Cantin), ×1 sans aucun bonus, un bonus seul inchangé ; le ×N tiré (Table) et
-- l'événement (Event) multiplient ensuite ce total (×4 tiré avec ×5 de bonus = ×20). Coupé : le produit d'avant, à
-- l'identique.
OpenLuck.Additive = Features.LuckAdditive == true or (Features.LuckAdditiveDev == true and ProductIds.IsDev == true)

-- Total des bonus achetés ou gagnés (chaque facteur ≥ 1) : leur produit, ou, avec OpenLuck.Additive, la somme de ceux
-- qui sont actifs (> ×1), ×1 s'il n'y en a aucun.
local function stack(server: any, skill: any, personal: any): number
	local a, b, c = factor(server, 1), factor(skill, 1), factor(personal, 1)
	if OpenLuck.Additive then
		local total = 0
		for _, bonus in { a, b, c } do
			if bonus > 1 then
				total += bonus
			end
		end
		return if total > 0 then total else 1
	end
	return c * b * a
end

function OpenLuck.Combine(parts: Parts): number
	local luck: number
	if OpenLuck.Additive then
		luck = factor(parts.Table, 1) * factor(parts.Event, 1e-3) * stack(parts.Server, parts.Skill, parts.Personal)
	else
		luck = factor(parts.Table, 1) * factor(parts.Event, 1e-3) * factor(parts.Server, 1) * factor(parts.Skill, 1)
		if parts.Personal ~= nil then
			luck *= factor(parts.Personal, 1)
		end
	end
	-- 12/12 (cadeau du groupe) : multiplie tout, additif ou non ; absente ou illisible : ×1.
	if parts.Gift ~= nil then
		luck *= factor(parts.Gift, 1)
	end
	return luck
end

function OpenLuck.Bought(parts: { Server: any, Skill: any, Personal: any? }): number
	return stack(parts.Server, parts.Skill, parts.Personal)
end

-- 01/12 (Cantin, avant l'ouverture de la Server Luck : « conserver les probabilités gratuites pour un joueur restreint ou
-- dont la règle est encore inconnue ») : Roblox classe les boosts de luck parmi les modificateurs payants de
-- probabilités ; un joueur restreint ne profite pas de la Server Luck achetée par un autre. Lu par le serveur (tirages)
-- et par le client (chances affichées) : les deux voient la même chose.
function OpenLuck.ServerLuckFor(player: Player?): any
	local value = (workspace :: any):GetAttribute("ServerLuck")
	if player == nil then
		return value
	end
	return if player:GetAttribute("PaidRandomItems") == "allowed" then value else nil
end

function OpenLuck.PersonalFactor(value: any, endsAt: any, now: number): number
	if type(endsAt) ~= "number" or endsAt ~= endsAt or endsAt <= now then
		return 1
	end
	return factor(value, 1)
end

-- L-950 (Cantin 17/12 tard, gamepass ×2 Luck permanent ; Config/Monetization.DoubleLuck, chargé au premier appel : absent d'un
-- banc à liste de modules fixe, ×1). L'effet suit la possession (attribut du serveur), pas l'interrupteur de la vente.
local doubleLuck: any = nil
function OpenLuck.PassFactorOf(player: Player): number
	if doubleLuck == nil then
		local pass = optional("Monetization").DoubleLuck
		doubleLuck = if type(pass) == "table" then pass else false
	end
	if doubleLuck == false or type(doubleLuck.Attribute) ~= "string" then
		return 1
	end
	if player:GetAttribute(doubleLuck.Attribute) ~= true or player:GetAttribute("PaidRandomItems") ~= "allowed" then
		return 1
	end
	return factor(doubleLuck.Factor, 1)
end

-- Luck P3 additive (18/12) : la dose ×3 Luck de 30 min SEULE (×1 sans V2, sans dose ou dose finie), à part du gamepass.
function OpenLuck.DoseFactorOf(player: Player): number
	if not OpenLuck.V2 then
		return 1
	end
	local config = ShelfOpen.LuckV2
	if type(config) ~= "table" then
		return 1
	end
	local now = (workspace :: any):GetServerTimeNow()
	return OpenLuck.PersonalFactor(player:GetAttribute(config.PersonalAttribute), player:GetAttribute(config.PersonalEndsAtAttribute), now)
end

function OpenLuck.PersonalFactorOf(player: Player): number
	if not OpenLuck.V2 then
		return 1
	end
	if type(ShelfOpen.LuckV2) ~= "table" then
		return 1
	end
	-- L-950 : la dose ×3 de 30 min et le gamepass ×2 se multiplient (V0 ; tirage publié. Luck P3 : ils s'additionnent, P3Parts)
	return OpenLuck.DoseFactorOf(player) * OpenLuck.PassFactorOf(player)
end

-- 12/12 : chance du cadeau du groupe de `player` (×1 sans cadeau en cours) ; avec ou sans V2.
function OpenLuck.GiftFactorOf(player: Player): number
	local now = (workspace :: any):GetServerTimeNow()
	return OpenLuck.PersonalFactor(player:GetAttribute(OpenLuck.GiftAttribute), player:GetAttribute(OpenLuck.GiftEndsAtAttribute), now)
end

function OpenLuck.Shift(weights: { number }, base: number, isRare: (index: number) -> boolean, multiplier: any): { number }
	local out = table.clone(weights)
	local f = factor(multiplier, 1)
	if f <= 1 or out[base] == nil then
		return out
	end
	local added = 0
	for index, weight in weights do
		if index ~= base and isRare(index) and weight > 0 then
			out[index] = weight * f
			added += weight * (f - 1)
		end
	end
	out[base] = math.max(0, weights[base] - added)
	return out
end

export type LuckEntry = { Luck: number, Weight: number }

function OpenLuck.LuckTable(entries: { LuckEntry }, bought: any): { LuckEntry }
	local weights: { number } = {}
	local base: number? = nil
	for index, entry in entries do
		weights[index] = math.max(entry.Weight, 0)
		if base == nil and entry.Luck <= 1 then
			base = index
		end
	end
	if base == nil then
		return entries
	end
	local boosted = if type(ShelfOpen.LuckV2) == "table" then ShelfOpen.LuckV2.BoostedMinLuck else nil
	if type(boosted) ~= "number" then
		return entries
	end
	local shifted = OpenLuck.Shift(weights, base, function(index: number): boolean
		return entries[index].Luck >= boosted
	end, bought)
	local out: { LuckEntry } = {}
	for index, entry in entries do
		out[index] = { Luck = entry.Luck, Weight = shifted[index] }
	end
	return out
end

-- L-941 (relecture du chef) : le crochetage de l'ouverture est-il en vigueur MAINTENANT (Features.LockpickOnOpen, ou …Dev dans
-- le jeu DEV) ? Même lecture que StoreHeistService.Pick.On() (Reveal/OpenPick.On) : Shared/LiveFeatures.On, à l'appel
-- (interrupteur chaud) ; module absent (faux arbre d'un banc) : le fichier Config/Features et Config/ProductIds.IsDev.
local function pickOn(): boolean
	local found, module = pcall(function(): any
		return script.Parent:FindFirstChild("LiveFeatures")
	end)
	if found and module ~= nil then
		local okLive, live = pcall(require, module :: any)
		if okLive and type(live) == "table" and type((live :: any).On) == "function" then
			local ok, on = pcall((live :: any).On, "LockpickOnOpen")
			return ok and on == true
		end
	end
	return Features.LockpickOnOpen == true or (Features.LockpickOnOpenDev == true and ProductIds.IsDev == true)
end

function OpenLuck.SkillFactor(level: any): number
	local skill = SkillTree.ById[OpenLuck.SkillId]
	-- L-941 (Features.LockpickSkill) : la tuile Box Luck est le crochetage, plus aucun bonus de chance (×1 partout), mais
	-- seulement tant que le crochetage de l'ouverture est en vigueur (pickOn) ; LockpickOnOpen coupé (PROD, ou coupé à
	-- chaud) : Box Luck s'applique comme avant (Effects de la tuile, gardés).
	if SkillTree.LockpickSkill == true and pickOn() then
		return 1
	end
	if skill == nil or type(level) ~= "number" or level ~= level then
		return 1
	end
	local capped = math.min(math.floor(level), skill.Coded, skill.MaxLevel)
	if capped < 1 then
		return 1
	end
	return factor(skill.Effects[capped], 1)
end

function OpenLuck.SkillFactorOf(player: Player): number
	return OpenLuck.SkillFactor(player:GetAttribute(SkillTree.AttributePrefix .. OpenLuck.SkillId))
end

-- a486 : rareté des colis mis en rayon avec la chance du serveur (`multiplier`) : `odds` = { [rareté] = poids } d'une zone
-- (Config/ShelfBoxes.ZoneOdds), `list` = les raretés dans l'ordre (Config/Rarities.List). Les raretés au-dessus de la plus
-- basse de la zone (poids > 0) × multiplier, prises sur la plus basse (OpenLuck.Shift). multiplier ≤ 1 : une copie.
function OpenLuck.StockOdds(odds: { [string]: number }, list: { any }, multiplier: any): { [string]: number }
	local weights: { number } = {}
	local base: number? = nil
	for index, rarity in list do
		local weight = odds[rarity.Id] or 0
		weights[index] = math.max(weight, 0)
		if base == nil and weight > 0 then
			base = index
		end
	end
	local out: { [string]: number } = table.clone(odds)
	if base == nil then
		return out
	end
	local shifted = OpenLuck.Shift(weights, base, function(_index: number): boolean
		return true
	end, multiplier)
	for index, rarity in list do
		if odds[rarity.Id] ~= nil then
			out[rarity.Id] = shifted[index]
		end
	end
	return out
end

-- Luck P3 (Cantin 18/12 ; Features.LuckP3 / LuckP3Dev, Shared/LuckP3) : rareté des colis MIS EN RAYON sous la chance du
-- serveur, à part de StockOdds (que la caisse exclusive garde seule : Shared/ChanceDetails.CrateWeights, chances d'une offre
-- vendue). Allumé : la règle par cran (chaque cran au-dessus de la plus basse × multiplier ^ 1,1, 2 crans comptés au plus ;
-- la plus basse n'est jamais vidée ; Config/LuckP3.ShelfExponent, ShelfMaxSteps). Coupé, ou Shared/LuckP3 absent (banc à liste de modules fixe) : StockOdds, comme avant.
-- Lu par StoreHeistService.drawRarity (tirage) et Shared/ChanceDetails.ShelfStock (affichage) : mêmes nombres.
function OpenLuck.ShelfOdds(odds: { [string]: number }, list: { any }, multiplier: any): { [string]: number }
	local rule = OpenLuck.P3Rule()
	if rule ~= nil then
		return rule.ShelfOdds(odds, list, multiplier)
	end
	return OpenLuck.StockOdds(odds, list, multiplier)
end

-- Luck P3 additive (validation finale de Cantin, 18/12 nuit) : les ×N d'événement d'un colis de rayon de magasin, À PART
-- l'un de l'autre (ils s'additionnent) : (Luck Rush, boost Luck d'un admin).
--   Luck Rush : l'effet ShelfLuck de l'événement live seul (attribut OwnShelfLuckAttribute du Workspace, EventService ;
--               LiveEventShelfLuck, lui, est déjà multiplié par le boost de l'admin), seulement quand
--               Config/ShelfOpen.Reveal.EventLuck le compte (comme le tirage publié) ;
--   admin     : attribut AdminAbuseShelfLuck du Workspace (AdminAbuseService), toujours.
OpenLuck.OwnShelfLuckAttribute = "LiveEventOwnShelfLuck"
function OpenLuck.P3Event(always: boolean?): (any, any)
	local reveal = ShelfOpen.Reveal
	-- `always` : rayon d'événement (camion, fourgon, Fortune Tower), où le tirage publié compte toujours l'événement.
	local counted = always == true or (type(reveal) == "table" and reveal.EventLuck == true)
	return if counted then (workspace :: any):GetAttribute(OpenLuck.OwnShelfLuckAttribute) else nil, (workspace :: any):GetAttribute("AdminAbuseShelfLuck")
end

-- Luck P3 additive : les ×N qui pèsent sur `player` pour un colis de rayon de magasin (Config/LuckP3.Boosts : chacun
-- compté à part, leur somme est faite par Shared/LuckP3.Boosts) : dose ×3 Luck, gamepass ×2 Luck et Server Luck (ces deux-là :
-- rien pour un compte restreint), Luck Rush, boost d'admin. Ni la tuile Box Luck, ni le cadeau du groupe (Cantin : il ne
-- donne qu'un objet). `events` = false : sans événement ni admin (caisse exclusive, roue) ; `always` = true : rayon
-- d'événement (Luck Rush toujours compté, comme le tirage publié de ces rayons). Le méga tirage d'un admin se
-- pose ensuite dans .Mega (StoreHeistService.startReveal). Les mêmes lectures que Shared/ChanceDetails.PartsOf, sauf une :
-- L-1021 (Clément 23/12, Features.NewPlayerLuck) : la chance cachée d'un nouveau joueur, NewPlayer, comptée seulement quand
-- `events` est absent (colis de rayon de magasin, startReveal) : jamais la caisse exclusive, la roue ni un rayon d'événement ;
-- aucun écran ne la nomme. OpenLuck.NewPlayer est posée côté serveur seul (NewPlayerLuckService) ; nil chez le client.
OpenLuck.NewPlayer = nil :: ((player: Player) -> number)?
function OpenLuck.P3Parts(player: Player, events: boolean?, always: boolean?): any
	local event: any, admin: any = nil, nil
	if events ~= false then
		event, admin = OpenLuck.P3Event(always)
	end
	return {
		Dose = OpenLuck.DoseFactorOf(player),
		Pass = OpenLuck.PassFactorOf(player),
		Server = OpenLuck.ServerLuckFor(player),
		Event = event,
		Admin = admin,
		NewPlayer = if events == nil and OpenLuck.NewPlayer ~= nil then OpenLuck.NewPlayer(player) else nil,
	}
end

-- Shared/LuckP3 si l'interrupteur est allumé (lu maintenant), sinon nil (module absent d'un faux arbre : nil aussi).
function OpenLuck.P3Rule(): any
	local ok, rule = pcall(function(): any
		local module = script.Parent:FindFirstChild("LuckP3")
		return if module ~= nil then (require(module :: any) :: any) else nil
	end)
	return if ok and type(rule) == "table" and rule.On() == true then rule else nil
end

-- Chance de la roue de `player` (WheelService.drawLucky, WheelController) : Luck P3 allumé : la somme de sa dose, de son
-- gamepass et de la Server Luck qui pèse sur lui ; coupé : Bought({ Server, Personal }), comme avant.
function OpenLuck.WheelLuck(player: Player): number
	local rule = OpenLuck.P3Rule()
	if rule ~= nil then
		return rule.Boosts(OpenLuck.P3Parts(player, false))
	end
	return OpenLuck.Bought({ Server = OpenLuck.ServerLuckFor(player), Personal = OpenLuck.PersonalFactorOf(player) })
end

return OpenLuck
