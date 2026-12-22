--!strict
-- Équipements « à la Brainrot » (liste de Cantin du 21/12 : vitesse ×1,5, ressorts, invisibilité, main qui gifle, piège,
-- taser, menottes, lasso ; le grappin a été retiré le même jour). Lu par GearService (serveur, décide tout) et GearController
-- (client, panneau gris V0). Interrupteurs Features.Gear / GearDev, coupés tous les deux tant que Clément n'a pas livré les
-- modèles : aucun outil donné, aucun panneau, remotes ignorés.
--
-- Donnés par Cantin : la liste et les deux « × 1,5 ». TOUT LE RESTE EST V0, à valider par lui (durées, recharges, portées,
-- prix, textes anglais). Prix en argent du jeu ; un équipement acheté est gardé (renaissance comprise). Unités : s, studs.
--
-- Prix (Cantin 22/12 : « pas assez cher, faudrait que ça aille jusqu'à des Qa au bout ») : V0 calée au simulateur sim-v1 (jeu
-- DEV, 51 parties, joueur moyen), du moins au plus puissant, de la zone 2 (vers 11 min de jeu) à la zone 6 (après 21 h).
-- Chacun reste sous le prix de l'arme qui ouvre la zone suivante (Config/Economy, WEIGHT_V2_PRICES.ToolPrices).
--
-- Règles communes (GearService) : jamais pendant un tuto (joueur ou cible), jamais sur un débutant protégé, cible choisie par
-- le serveur avec les règles de la batte (BatService), pas d'équipement tenu en main pendant un portage (comme la batte).

local DeepFreeze = require(script.Parent.DeepFreeze)

export type GearId = "Speed" | "Springs" | "Invisible" | "Slap" | "Trap" | "Taser" | "Handcuffs" | "Lasso"

export type Gear = {
	Id: GearId,
	DisplayName: string,
	Price: number, -- $ du jeu
	Cooldown: number, -- s entre deux usages réussis
	-- true : outil tenu en main (Tool gris au nom de Model tant que Clément n'a pas livré), on tape l'écran pour s'en servir.
	-- false : effet sur soi, lancé par son bouton, permis pendant un portage quand l'effet a un sens.
	Hand: boolean,
	Model: string, -- ReplicatedStorage/Assets/Tools
	Color: Color3, -- bloc de repli
	Duration: number?, -- s d'effet
	Multiplier: number?, -- vitesse ou hauteur de saut
	Range: number?, -- studs, à plat, entre les deux HumanoidRootPart
	HalfAngle: number?, -- degrés : cible à cet angle au plus du regard (comme Bat.FrontHalfAngle)
	Throw: number?, -- studs parcourus par la cible projetée (BatService.Fling)
	AirTime: number?, -- s de vol de cette projection
	StopAt: number?, -- studs : lasso, la cible est lancée pour tomber à cette distance de soi
	Radius: number?, -- studs : piège, à plat
	ArmTime: number?, -- s avant que le piège morde
	Lifetime: number?, -- s : piège jamais déclenché, retiré
}

local List: { Gear } = {
	{
		-- × 1,5 sur la marche (StatsService : plafond du jeu, étourdissement et antitriche suivent). Sans effet avec un objet volé
		-- à un joueur (vitesse fixe) : refusé alors, sans consommer la recharge.
		-- Face au vigile de jour (loi de poursuite V3, banc equipements) : l'avance gagnée fond après l'effet, l'écart d'avant revient.
		Id = "Speed",
		DisplayName = "Speed Soda",
		Price = 5e9, -- V0 : zone 4 (vers 1 h 40)
		Cooldown = 30,
		Hand = false,
		Model = "TOOL_Speed",
		Color = Color3.fromRGB(90, 200, 255),
		Duration = 5,
		Multiplier = 1.5, -- Cantin
	},
	{
		-- × 1,5 sur la HAUTEUR du saut : 7,2 → 10,8 studs, sous le seuil de vol de l'antitriche (AntiCheat.FlyHeight, 12).
		Id = "Springs",
		DisplayName = "Spring Boots",
		Price = 50_000, -- V0 : zone 2 (vers 11 min), le premier achat
		Cooldown = 30,
		Hand = false,
		Model = "TOOL_Springs",
		Color = Color3.fromRGB(120, 230, 120),
		Duration = 8,
		Multiplier = 1.5, -- Cantin
	},
	{
		-- L'invisibilité du boost Robux (InvisibleService, InvisibleController), même règle : caché aux joueurs et aux vigiles
		-- tant qu'il ne tient ni ne porte d'objet (d'où le refus pendant un portage) ; plus courte que les 120 s du boost.
		Id = "Invisible",
		DisplayName = "Invisibility Cloak",
		Price = 50e15, -- V0 : zone 6 (après 21 h) ; sous la première renaissance (250Qa) et le MagmaHammer (90Qa)
		Cooldown = 60,
		Hand = false,
		Model = "TOOL_Invisible",
		Color = Color3.fromRGB(200, 200, 230),
		Duration = 10,
	},
	{
		-- Un coup de batte (mêmes cibles, même chute d'objet, même étourdissement) qui envoie trois fois plus loin.
		Id = "Slap",
		DisplayName = "Slap Hand",
		Price = 50e6, -- V0 : zone 3 (vers 45 min)
		Cooldown = 8,
		Hand = true,
		Model = "TOOL_Slap",
		Color = Color3.fromRGB(255, 200, 150),
		Range = 7, -- celle de la batte
		HalfAngle = 60,
		Throw = 30, -- la batte : environ 10
		AirTime = 0.6,
	},
	{
		-- Piège posé à ses pieds, hors zone safe, un seul à la fois ; le premier joueur que la batte accepterait est immobilisé
		-- Duration s. Rien ne tombe. Sauter par-dessus l'évite.
		Id = "Trap",
		DisplayName = "Bear Trap",
		Price = 1e6, -- V0 : fin de la zone 2 (vers 25 min)
		Cooldown = 20,
		Hand = true,
		Model = "TOOL_Trap",
		Color = Color3.fromRGB(150, 150, 150),
		Duration = 2,
		Radius = 3,
		ArmTime = 1,
		Lifetime = 60,
	},
	{
		-- Un coup de batte à distance : mêmes cibles, même chute d'objet, même étourdissement et même projection.
		Id = "Taser",
		DisplayName = "Taser",
		Price = 2e15, -- V0 : fin de la zone 5 (vers 14 h)
		Cooldown = 25,
		Hand = true,
		Model = "TOOL_Taser",
		Color = Color3.fromRGB(255, 230, 60),
		Range = 20,
		HalfAngle = 25, -- plus loin que la batte, donc plus étroit
	},
	{
		-- Au contact : immobile Duration s, debout. Mêmes cibles que la batte, mais rien ne tombe.
		Id = "Handcuffs",
		DisplayName = "Handcuffs",
		Price = 50e12, -- V0 : zone 5 (vers 7 h)
		Cooldown = 25,
		Hand = true,
		Model = "TOOL_Handcuffs",
		Color = Color3.fromRGB(190, 200, 215),
		Range = 7,
		HalfAngle = 60,
		Duration = 3,
	},
	{
		-- Tire la cible vers soi, en ragdoll (BatService.Fling : s'arrête devant un mur). Rien ne tombe.
		Id = "Lasso",
		DisplayName = "Lasso",
		Price = 500e9, -- V0 : zone 4 (vers 3 h)
		Cooldown = 20,
		Hand = true,
		Model = "TOOL_Lasso",
		Color = Color3.fromRGB(190, 140, 80),
		Range = 25,
		HalfAngle = 25,
		AirTime = 0.5,
		StopAt = 5,
	},
}

local ById: { [string]: Gear } = {}
for _, gear in List do
	ById[gear.Id] = gear
end

local Gear = {
	List = List,
	ById = ById,
	-- Un joueur touché par la gifle, le taser, le piège, les menottes ou le lasso ne peut plus l'être par aucun des cinq pendant
	-- ce temps (s, dès le début de l'effet) : pas d'immobilisation en chaîne. La batte garde ses propres règles.
	HoldImmunity = 8,
	TrapTick = 0.1, -- s entre deux contrôles des pièges (le trajet entier est testé, comme Config/Traps)
	TrapHeight = 5, -- studs : HumanoidRootPart plus haut que ça au-dessus du piège, il passe par-dessus
	TrapSweepMax = 30, -- studs : trajet plus long entre deux contrôles (téléport), pas testé
	MissCooldown = 1, -- s : coup dans le vide, la recharge entière n'est pas perdue
	ToolAttribute = "GearId", -- Tool donné par GearService
	OwnedAttribute = "GearOwned", -- Player : Id possédés, séparés par des virgules (absent : profil pas chargé, ou coupé)
	ReadyAttribute = "GearReady_%s", -- Player : heure serveur où l'équipement est de nouveau prêt
	EffectAttribute = "GearEffect", -- Player immobilisé : Id de l'équipement (pour l'animation à venir)
	-- Textes (V0, anglais, L-036).
	Messages = {
		Bought = "%s unlocked!",
		NotEnoughCash = "You need %s for the %s.",
		Caught = "You got caught by a %s!",
		NotHere = "You can't place this here.",
		HandsFull = "You can't use this while carrying an item.",
		NoSpeedStolen = "A stolen item is too heavy to speed up!",
	},
	-- Allumé ? (Shared/LiveFeatures.On : Gear partout, GearDev dans le jeu DEV et TEST)
	On = function(): boolean
		local ok, on = pcall(function(): any
			return (require(script.Parent.Parent.LiveFeatures) :: any).On("Gear")
		end)
		return ok and on == true
	end,
}

return DeepFreeze(Gear)
