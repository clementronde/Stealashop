--!strict
-- Quêtes de nuit et alarme en panne (L-1043, L-1024 point 1 ; Clément et Cantin, 24/12 ; Features.NightQuests / NightQuestsDev).
-- La nuit, l'alarme d'une boutique tombe en panne : son verrou gratuit ne marche plus jusqu'à l'aube. Son propriétaire tient
-- jusqu'à l'aube sans se faire voler : une nuit gagnée. Lu par NightQuestService (règles), PlayerTitleService par Config/Titles
-- (titre), NightQuestController (écran et décor de Clément). SkillTreeService et ShopLockController lisent PlotAttribute.
--
-- Le profil ne garde que le nombre de nuits gagnées (NightsWon) ; chaque récompense s'en déduit (Has). Une récompense livrée plus
-- tard arrive donc seule à ceux qui l'ont déjà méritée : son contenu posé, passer Live à true et la donner là où elle se porte.
-- Valeurs V0 du chef code et de Cantin (24/12) ; textes en anglais.

local DeepFreeze = require(script.Parent.DeepFreeze)

export type RewardKind = "Title" | "Aura" | "Weapon" | "Shop" | "Item"

export type Tier = {
	Nights: number, -- nuits gagnées qu'il faut
	Kind: RewardKind,
	Name: string, -- affiché sur le palier (RewardLabel)
	Live: boolean, -- false : contenu pas livré, rien n'est donné (« Soon » sur le palier)
}

local NightQuests = {
	-- Qui est choisi, à la tombée de la nuit ---------------------------------------------------------------------------------
	MinPlayers = 3, -- présents pour qu'une alarme tombe en panne, et encore à l'aube pour que la nuit compte
	SecondAlarmPlayers = 5, -- deux boutiques à partir de ce nombre de présents
	-- Absent : moins de AfkStuds en AfkSeconds (2 min : L-439). Le serveur ne voit pas les touches : un joueur resté 2 min sur son
	-- tapis compte comme absent, jamais volé par erreur.
	AfkSeconds = 120,
	AfkStuds = 3,
	AfkInterval = 5, -- s entre deux relevés

	-- Récompenses, gardées pour toujours, jamais volables ----------------------------------------------------------------------
	-- Weapon : la puissance de la meilleure arme du joueur, jamais plus (Cantin, 24/12).
	Tiers = {
		{ Nights = 1, Kind = "Title", Name = "NIGHT SURVIVOR", Live = true },
		{ Nights = 2, Kind = "Aura", Name = "AURA", Live = false },
		{ Nights = 3, Kind = "Weapon", Name = "WEAPON", Live = false },
		{ Nights = 4, Kind = "Shop", Name = "SHOP DESIGN", Live = false },
		{ Nights = 5, Kind = "Item", Name = "EXCLUSIVE ITEM", Live = false },
	} :: { Tier },
	-- Titre du premier palier (Clément, 24/12), ajouté à Config/Titles ; style TitleStyles/NightSurvivor quand il sera posé.
	Title = { Id = "NightSurvivor", Label = "NIGHT SURVIVOR", Desc = "Held a night with a broken alarm" },

	-- Attributs répliqués, écrits par NightQuestService seul (l'heure de l'aube : NightPhaseEndsAt du Workspace) -----------------
	ServerAttribute = "NightQuests", -- Workspace : true si les nuits comptent sur ce serveur ; absent : serveur privé, ou coupé
	PlotAttribute = "AlarmBroken", -- parcelle : true pendant la panne, sinon absent
	WonAttribute = "NightsWon", -- Player : nuits gagnées
	StateAttribute = "NightQuest", -- Player, la nuit de sa panne : « Holding » (il tient) ou « Lost » (volé), sinon absent

	-- Écran et décor de Clément (NightQuestController) : tout est facultatif, chaque élément sert dès qu'il est posé ------------
	Screen = "UI_NightQuests",
	TierFormat = "Tier_%02d",
	-- Modèles de ReplicatedStorage/Assets, copiés chez chaque joueur sur les Attachments de la boutique en panne, retirés à l'aube.
	Decor = {
		{ Asset = "ENV_Night_AlarmLight", Point = "AlarmLight_%02d", Max = 6 },
		{ Asset = "ENV_Night_RepairWorker", Point = "RepairWorker_%02d", Max = 4 },
	},
	WorkerAnimation = "Repair", -- <modèle>/Animations/Repair, jouée en boucle
	Panel = "BB_LockBroken", -- BillboardGui, posé sur le bouton du verrou ; Label (facultatif) = temps avant l'aube
	Texts = {
		Won = "NIGHTS WON: %d",
		Need = "%d NIGHT",
		NeedMany = "%d NIGHTS",
		Holding = "YOUR ALARM IS BROKEN! HOLD UNTIL DAWN",
		Lost = "ROBBED! TRY AGAIN ANOTHER NIGHT",
		Broken = "BROKEN ALARM: %s",
		None = "NO BROKEN ALARM TONIGHT",
	},

	-- Annonces (Shared/Announce : phrase, puis petite ligne) et messages au propriétaire (Notify). %s : nom du joueur -------------
	Messages = {
		Broken = "%s's alarm is BROKEN!",
		BrokenDetail = "No shop lock until dawn",
		YourAlarm = "YOUR ALARM IS BROKEN!",
		YourAlarmDetail = "No lock! Hold until dawn without being robbed",
		Held = "%s held the night!",
		HeldDetail = "Broken alarm, nothing stolen",
		YouHeld = "YOU HELD THE NIGHT!",
		YouHeldDetail = "Nights won: %d",
		Unlocked = "%s unlocked!",
		YouLost = "NIGHT LOST!",
		YouLostDetail = "A thief got away with your item",
		TooFew = "Not enough players at dawn: this night doesn't count.",
		Forced = "This night was cut short: it doesn't count.",
	},
}

-- Nombre de nuits lisible (profil, attribut) : entier ≥ 0.
function NightQuests.Won(value: any): number
	return if type(value) == "number" and value > 0 and value < math.huge then math.floor(value) else 0
end

-- Palier atteint par une nuit gagnée de plus, s'il est livré.
function NightQuests.TierAt(nights: number): Tier?
	for _, tier in NightQuests.Tiers do
		if tier.Live and tier.Nights == nights then
			return tier
		end
	end
	return nil
end

-- La récompense `kind` est-elle à un joueur qui a gagné `value` nuits ?
function NightQuests.Has(value: any, kind: RewardKind): boolean
	local nights = NightQuests.Won(value)
	for _, tier in NightQuests.Tiers do
		if tier.Kind == kind then
			return tier.Live and nights >= tier.Nights
		end
	end
	return false
end

export type NightQuests = typeof(NightQuests)

return DeepFreeze(NightQuests)
