--!strict
-- Quêtes de nuit et alarme en panne (L-1043, L-1024 point 1 ; Clément et Cantin, 24/12 ; Features.NightQuests / NightQuestsDev).
-- La nuit, l'alarme d'une boutique tombe en panne : son verrou gratuit ne marche plus jusqu'à l'aube. À l'aube, son propriétaire a
-- encore, ou a repris, tout ce qu'on lui a volé dans la nuit : une nuit gagnée. Lu par NightQuestService (règles), Config/Titles
-- (titre), NightQuestController et ses modules (écrans et décor). SkillTreeService et ShopLockController lisent PlotAttribute.
-- Écrans, qui voit quoi, mouvements : docs/claude/notes/2026-12-24_alarme_et_batbat_code.md (Clément).
--
-- Le profil ne garde que le nombre de nuits gagnées (NightsSurvived) ; chaque récompense s'en déduit (Has). Une récompense livrée
-- plus tard arrive donc seule à ceux qui l'ont déjà méritée : son contenu posé, passer Live à true et la donner là où elle se porte.
-- Valeurs V0 du chef code et de Cantin (24/12), sauf mention ; textes en anglais.

local DeepFreeze = require(script.Parent.DeepFreeze)
local Tools = require(script.Parent.Tools)

export type RewardKind = "Title" | "Aura" | "Weapon" | "Shop" | "Item"

export type Tier = {
	Kind: RewardKind,
	Name: string, -- dans l'annonce de repli
	Live: boolean, -- false : contenu pas livré, rien n'est donné ni promis à l'écran
}

-- Palier 2 (Features.NightWings, avec NightQuests, lus au chargement) : livré si le modèle des ailes est dans la place. Le client suit
-- l'attribut écrit par le serveur, comme pour Bat Bat (Config/Tools.NightWeapon).
local WINGS_ASSET = "FX_AilesNuit"
local WINGS_ATTRIBUTE = "NightWingsPlaced"
local wingsPlaced = false
pcall(function()
	local features = (require :: any)(script.Parent:FindFirstChild("Features"))
	local dev = (require :: any)(script.Parent:FindFirstChild("GameEnv")).IsDevLike == true
	local function on(name: string): boolean
		return features[name] == true or (dev and features[name .. "Dev"] == true)
	end
	if not (on("NightWings") and on("NightQuests")) then
		return
	end
	local RunService = game:GetService("RunService")
	local isServer = RunService:IsServer()
	local here: any = if isServer then nil else script:GetAttribute(WINGS_ATTRIBUTE)
	if type(here) ~= "boolean" then
		local assets = game:GetService("ReplicatedStorage"):FindFirstChild("Assets")
		local effects = if assets then assets:FindFirstChild("FX") else nil
		local model = if effects then effects:FindFirstChild(WINGS_ASSET) else nil
		here = model ~= nil and model:IsA("Model") and model.PrimaryPart ~= nil
	end
	wingsPlaced = here
	if isServer and (RunService:IsRunning() or not RunService:IsStudio()) then -- jamais en Edit : l'attribut resterait dans la place
		script:SetAttribute(WINGS_ATTRIBUTE, here)
	end
end)

local NightQuests = {
	-- Qui est choisi, à la tombée de la nuit ---------------------------------------------------------------------------------
	MinPlayers = 3, -- présents pour qu'une alarme tombe en panne, et encore à l'aube pour que la nuit compte
	SecondAlarmPlayers = 5, -- deux boutiques à partir de ce nombre de présents
	-- Absent : moins de AfkStuds en AfkSeconds (2 min : L-439). Le serveur ne voit pas les touches : un joueur resté 2 min sur son
	-- tapis compte comme absent, jamais volé par erreur.
	AfkSeconds = 120,
	AfkStuds = 3,
	CheckInterval = 1, -- s entre deux relevés des absents et des présentoirs

	-- Ranger ses objets une fois choisi (relecture du 24/12) : plus de StashShare du revenu exposé au moment de la panne retiré par le
	-- propriétaire lui-même, StashSeconds s en tout dans la nuit (le temps de déplacer un objet), et la nuit ne compte pas.
	StashShare = 0.5,
	StashSeconds = 20,

	-- Récompenses de la 1re à la 5e nuit gagnée (Clément), gardées pour toujours, jamais volables -----------------------------------
	-- Weapon (Bat Bat, Config/Tools.NightWeapon) : la puissance de la meilleure arme du joueur, jamais plus ; livrée dès que son modèle est
	-- dans la place (Features.NightBatBat). Équipée depuis l'inventaire, comme les autres armes.
	-- Aura : les ailes de chauve-souris (Wings, plus bas), portées d'office.
	Tiers = {
		{ Kind = "Title", Name = "NIGHT SURVIVOR", Live = true },
		{ Kind = "Aura", Name = "BAT WINGS", Live = wingsPlaced },
		{ Kind = "Weapon", Name = "BAT BAT", Live = Tools.ById[Tools.NightWeapon.Id] ~= nil },
		{ Kind = "Shop", Name = "SHOP DESIGN", Live = false },
		{ Kind = "Item", Name = "EXCLUSIVE ITEM", Live = false },
	} :: { Tier },
	-- Titre de la première nuit, ajouté à Config/Titles (style BB_PlayerTag/TitleStyles/NightSurvivor).
	Title = { Id = "NightSurvivor", Label = "NIGHT SURVIVOR", Desc = "Survived a night with a broken alarm" },

	-- L'œil de Bat Bat (Clément) : la pièce Part de l'outil se montre au marqueur Impact de chaque coup, pendant Seconds s.
	Eye = { Part = "OeilOuvert", Seconds = 0.4 },

	-- Les ailes (NightWingsController ; Clément, docs/claude/notes/2026-12-26_ailes_nuit.md : ne pas régler ses valeurs ici sans lui).
	Wings = {
		Asset = WINGS_ASSET, -- ReplicatedStorage/Assets/FX
		Point = "Dos", -- Attachment du modèle, posé au dos ; absent : le pivot du modèle
		-- Taille : largeur du buste / Width, entre MinScale et MaxScale. Place : Lift × taille au-dessus du milieu, Gap derrière le dos.
		Width = 1.94,
		MinScale = 0.75,
		MaxScale = 1.1,
		Lift = 0.1,
		Gap = 0.05,
		GlideTime = 0.25, -- s entre l'arrêt et la course
		RunSpeed = 2, -- V0 : studs/s à plat ; au-dessus, il court
		Far = 90, -- V0 : studs de la caméra ; plus loin, ou hors de l'écran, les ailes restent figées
		ScreenMargin = 4, -- V0 : studs autour du buste comptés comme à l'écran
		Interval = 0.25, -- V0 : s entre deux passages (qui les porte, accessoires de dos)
	},

	-- Attributs répliqués, écrits par NightQuestService seul (l'heure de l'aube : NightPhaseEndsAt du Workspace) -----------------
	PlotAttribute = "AlarmBroken", -- parcelle : true pendant la panne, sinon absent
	CountAttribute = "NightsSurvived", -- Player : nuits gagnées
	-- Player : « Holding » la nuit de sa panne (« Void » : objets rangés, elle ne compte plus), puis « Won » ou « Lost » de l'aube à la
	-- nuit suivante ; sinon absent.
	StateAttribute = "NightQuest",
	SpotAttribute = "NightQuestSpot", -- Player en panne : point de sa boutique (Vector3), pour le repère même quand elle est loin

	-- Écrans de Clément (tout est facultatif, chaque élément sert dès qu'il est posé) ---------------------------------------------
	Bands = "UI_AlarmBands", -- Broken, DawnWon, DawnLost ; attribut Seconds de chacun
	Top = "UI_AlarmTop", -- Reminder, Announce, Marker
	BandSeconds = { Broken = 2.6, DawnWon = 2.4, DawnLost = 2 } :: { [string]: number }, -- attribut Seconds absent
	AnnounceSeconds = 2.4,
	WaitSeconds = 20, -- un moment qui n'a pas pu se montrer dans ce délai est perdu
	-- Entrée et sortie (note de Clément) : PopScale 0 → Peak (Back, Out), puis 1 (Quad, Out) ; fondu.
	Pop = { Peak = 1.06, InTime = 0.22, SettleTime = 0.12, FadeTime = 0.6 },
	Marker = {
		Edge = 98, -- px entre le centre du repère et le bord de l'écran, au moins (Clément)
		HideStuds = 15, -- plus près que cela de la boutique, ou dedans : caché (Clément)
		SideHeight = 0.5, -- V0 : hauteur du repère au bord, en part de l'écran
	},
	-- Modèles de ReplicatedStorage/Assets, copiés chez chaque joueur sur les Attachments de la boutique en panne, retirés à l'aube
	-- (noms proposés à Clément).
	Decor = {
		{ Asset = "ENV_Night_AlarmLight", Point = "AlarmLight_%02d", Max = 6 },
		{ Asset = "ENV_Night_RepairWorker_01", Point = "RepairWorker_01", Max = 1 },
		{ Asset = "ENV_Night_RepairWorker_02", Point = "RepairWorker_02", Max = 1 },
	},
	WorkerAnimation = "Repair", -- <modèle>/Animations/Repair, jouée en boucle

	-- Repli tant que les écrans ne sont pas posés : Shared/Announce (phrase, puis petite ligne) ; et messages au propriétaire (Notify).
	Messages = {
		Broken = "%s ALARM IS BROKEN!", -- %s : « MAXBUILDS' »
		BrokenDetail = "No shop lock until dawn",
		YourAlarm = "YOUR ALARM IS BROKEN!",
		YourAlarmDetail = "No shop lock: survive until dawn",
		YouWon = "YOU SURVIVED THE NIGHT!",
		Unlocked = "%s unlocked!",
		YouLost = "ROBBED BEFORE DAWN!",
		Keep = "You keep %s",
		Survived = "%s survived the night!", -- aux autres, écrans posés ou non
		SurvivedDetail = "Broken alarm, nothing lost",
		Stashed = "Too many items put away: put them back, or this night won't count!",
		TooFew = "Not enough players at dawn: this night doesn't count.",
		Forced = "This night was cut short: it doesn't count.",
	},
}

-- Nombre de nuits lisible (profil, attribut) : entier ≥ 0.
function NightQuests.Count(value: any): number
	return if type(value) == "number" and value > 0 and value < math.huge then math.floor(value) else 0
end

-- La récompense `kind` est-elle à un joueur qui a gagné `value` nuits ?
function NightQuests.Has(value: any, kind: RewardKind): boolean
	for index, tier in NightQuests.Tiers do
		if tier.Kind == kind then
			return tier.Live and NightQuests.Count(value) >= index
		end
	end
	return false
end

-- Récompense de la nuit n° `night`, si elle est livrée.
function NightQuests.TierAt(night: number): Tier?
	local tier: Tier? = NightQuests.Tiers[night]
	return if tier and tier.Live then tier else nil
end

-- « 3 OF 5 » ; au-delà de la dernière récompense : « 6 ».
function NightQuests.Progress(count: number): string
	return if count > #NightQuests.Tiers then tostring(count) else `{count} OF {#NightQuests.Tiers}`
end

-- « MAXBUILDS' », « BOB'S » (règle de Clément).
function NightQuests.Possessive(name: string): string
	local upper = string.upper(name)
	return if string.sub(upper, -1) == "S" then upper .. "'" else upper .. "'S"
end

export type NightQuests = typeof(NightQuests)

return DeepFreeze(NightQuests)
