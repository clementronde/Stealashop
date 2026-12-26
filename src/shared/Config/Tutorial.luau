--!strict
-- Tutoriel de départ (Partie 1, sections 3, 5.11, 5.12, 6.4 et 14.2 ; TutorialService et
-- TutorialController, DEV-046).
-- Guidage par flèche au sol et bulle courte (`UI_Tutorial`), jamais de mur de texte.
-- L'étape est sauvegardée (Tutorial.Step, 9.5 : 0 = pas commencé) : un joueur qui
-- part au milieu reprend au même endroit.
--
-- Origine des valeurs, notée en commentaire : « doc » = Partie 1 (section citée) ; « V0 » = V0
-- proposé, absent du doc, à régler en playtest.

local DeepFreeze = require(script.Parent.DeepFreeze)
local PvP = require(script.Parent.PvP) -- AnyoneCanRob lit le nombre de coups de la porte (PvP.DoorHits)
local Tools = require(script.Parent.Tools) -- vague 61 : prix de la clé à molette (don de l'étape 7)
local Cosmetics = require(script.Parent.Cosmetics) -- vague 61 : prix de l'aura la moins chère (don de l'étape 8)

-- a429 (L-327 point 3) : objet du tuto du catalogue actif (Config/Items.TutorialItemId : Pot de nouilles en v2 ; a497 :
-- Jelly Double-Decker en v3, le meilleur Peu commun de la zone 1, qui se tire aussi normalement) ; Config/Items lu s'il
-- est là (bancs à liste de modules fixe : le Pot de nouilles, comme avant).
local TUTORIAL_ITEM_ID: string = (function(): string
	local ok, id = pcall(function(): any
		local module = script.Parent:FindFirstChild("Items")
		return if module ~= nil then (require(module :: any) :: any).TutorialItemId else nil
	end)
	return if ok and type(id) == "string" then id else "Z1_PotDeNouilles"
end)()

-- Vague 61 (a199 ; Cantin : « le tuto, il est trop long […] Quitte à leur donner l'argent […] maximum dans son
-- entièreté 2 à 3 minutes ») : le tuto entier en 3 min au plus (cible 2 à 2 min 30, durées des étapes dans les At
-- plus bas). Trois leviers, V0 :
--   - l'étape 10 n'attend plus la fin du bouclier débutant (10 min de jeu cumulées) : on passe de la zone 2 au vol
--     sur le bot, ou à la fin sans bot. false → true : l'ancienne règle (attente, message ShieldEndMessage) ;
--   - dons d'argent aux étapes 7 et 8 (GiftCash) : le prix de la clé à molette puis de l'aura, une seule fois par
--     profil (Tutorial.Gifts), plus d'attente de 300 $ puis de 500 $ à 5 $/s ;
--   - TrainDuration : 10 s de tapis au lieu de 30.
local WAIT_SHIELD_END = false

export type Step = {
	Index: number,
	Id: string,
	At: number, -- moment visé depuis l'arrivée, en secondes (section 3) : repère d'équilibrage, pas un minuteur
	Goal: string, -- ce qui se passe à cette étape (section 3) ; note pour l'équipe, jamais affichée
	Bubble: string?, -- texte de la bulle, en anglais (L-036), 8 mots au plus ; V0 proposé, absent du doc
}

-- Vague 60 (a197, liste des tâches) : ce qu'il faut faire à une étape (Do) et, quand le serveur envoie une
-- progression (have < need, remote TutorialStep), le texte affiché à sa place (Need : {have}, {need} et {left} =
-- need - have, écrits au format NeedFormat). Anglais, V0 proposés, absents du doc.
export type Todo = {
	Do: string,
	Need: string?,
	NeedFormat: ("Money" | "Short" | "Seconds" | "Time")?,
}

-- Vague 60 (a197) : une tâche de la liste = une ou plusieurs étapes qui se suivent (Steps, dans l'ordre du jeu :
-- l'étape 14 se joue entre 12 et 13), avec son but (Goal) et sa raison (Why). Anglais, V0 proposés, absents du doc.
export type Task = {
	Id: string,
	Steps: { number },
	Goal: string,
	Why: string,
}

-- Vague 52 (a169, lot C de la vague 48 ; décision de Cantin du 2026-11-14 : plus de colis ramené en zone safe) :
-- le tuto ne parle plus que d'objets. Mêmes numéros et mêmes Id (GrabBox, PlaceBox gardés : un Tutorial.Step
-- sauvegardé garde son sens), aucune étape retirée ; les bulles des étapes 3 et 4 sont celles de l'ouverture
-- sur le rayon (l'ancien champ ShelfBubble, retiré).
-- Vague 61 (a199) : At = moment visé depuis l'arrivée dans le tuto court (V0, calcul du rapport d'a199 : marche à
-- 32 studs/s avec le ×2 d'a198, vitrine de la zone 1 à 15 PV, dons des étapes 7 et 8, 10 s de tapis, pas d'attente du
-- bouclier ; fin vers 2 min 10 avec le message ProtectShop). Avant : 0, 15, 25, 45, 60, 120, 180, 240, 300, 600, 630,
-- 660, 690 et 675 s (plus de 11 min jusqu'au bout).
local Steps: { Step } = {
	{ Index = 1, Id = "ArriveAtPlot", At = 0, Goal = "Arrivée sur sa parcelle, flèche au sol vers la Supérette", Bubble = "Smash the Mini Mart window!" },
	{ Index = 2, Id = "HitWindow", At = 8, Goal = "Premiers coups aux poings sur la vitre (15 PV depuis la vague 61, environ 3,5 s)", Bubble = "Hit the glass again and again!" },
	{ Index = 3, Id = "GrabBox", At = 13, Goal = "Casse et chrono du braquage ; ouvrir un colis sur le rayon (chance ×1,5), le Pot de nouilles sort, le prendre ; vigile lent", Bubble = "Open a box on the shelf!" },
	{ Index = 4, Id = "PlaceBox", At = 21, Goal = "Ramener l'objet en zone safe (rangé sous antivol dans l'inventaire), le poser au sol de sa boutique", Bubble = "Bring the item back to your shop!" },
	{ Index = 5, Id = "DisplayItem", At = 29, Goal = "Antivol de 5 s, reprendre l'objet (en main), le poser sur un présentoir (5 $/s), premier encaissement", Bubble = "Display your item to earn cash!" },
	{ Index = 6, Id = "Train", At = 49, Goal = "Le tapis s'allume, TrainDuration (10 s, vague 61) d'entraînement guidé (plus de banc, v2)", Bubble = "Train on the treadmill" },
	{ Index = 7, Id = "BuyTool", At = 62, Goal = "Le jeu donne le prix de la clé à molette (ToolGift, vague 61), flèche vers la boutique d'armes, l'acheter", Bubble = "Buy the Wrench!" },
	{ Index = 8, Id = "BuyAura", At = 72, Goal = "Le jeu donne le prix de la première aura (AuraGift, vague 61), flèche vers la boutique d'auras, l'acheter", Bubble = "A trail boosts your speed!" },
	{ Index = 9, Id = "GoToZone2", At = 82, Goal = "Objectif affiché : la zone 2 (Speed 3K, Strength 10), passer son arche", Bubble = "Next goal: Zone 2!" },
	-- Étape 10 : message de fin du bouclier débutant (texte du doc, voir ShieldEndMessage). Vague 61 : sans
	-- WaitShieldEnd, elle ne se joue plus (passage immédiat à l'étape 11, ou fin sans bot) ; gardée pour Tutorial.Step.
	{ Index = 10, Id = "ShieldEnd", At = 92, Goal = "Fin du bouclier débutant : l'objet qu'il porte peut tomber à la batte (vague 61 : plus attendue)", Bubble = nil },
	-- Vague 36 (L-085 point 4, a121) : le vol entre joueurs, sur la boutique du bot (BotService). Ajoutées à la
	-- fin, sans changer les numéros ni les Id d'avant (un Tutorial.Step sauvegardé garde son sens). Sautées
	-- sans bot sur le serveur : le tuto finit alors à l'étape 10, comme avant. V0 proposés, absents du doc
	-- (étapes, At, bulles). Vague 37 : le bot défend sa boutique (bulle BotChase des Hints) ; vague 38 : étape 14.
	{ Index = 11, Id = "GoToBotShop", At = 92, Goal = "Flèche vers la porte de la boutique du bot", Bubble = "Steal from another shop!" },
	{ Index = 12, Id = "StealFromBot", At = 102, Goal = "Casser la porte du bot et lui prendre un objet exposé", Bubble = "Break in and grab an item!" },
	{ Index = 13, Id = "BringStolenHome", At = 118, Goal = "Ramener l'objet volé dans sa boutique (dépôt PvPService), fin du tuto", Bubble = "Bring it back to your shop!" },
	-- Vague 38 (L-085 point 4, L-136 (a), a126) : « le bot défend ». Elle se joue ENTRE 12 et 13 (objet du bot pris
	-- pendant que le bot le poursuit, BotService.IsChasing), mais elle est ajoutée à la fin pour ne changer ni les
	-- numéros ni les Id d'avant (un Tutorial.Step sauvegardé garde son sens). Le bot semé (il ne le poursuit plus,
	-- objet toujours en main) : étape 13 ; frappé, l'objet revole chez le bot : étape 12. V0 proposés, absents du
	-- doc (At, bulle).
	{ Index = 14, Id = "EscapeBot", At = 114, Goal = "Le bot poursuit le joueur qui tient son objet : le semer avec l'objet, ou se le faire reprendre (retour à 12)", Bubble = "The bot fights back: escape with it!" },
}

-- Textes écrits dans le doc, traduits en anglais (L-036). ShieldEndMessage dépasse les 8 mots
-- d'une bulle. Depuis le 2026-11-12 (Cantin, doc 6.4), la boutique est braquable dès le départ : le
-- bouclier ne protège plus que le colis porté. Texte V0 d'Ironix, à valider par Clément (L-115).
local SHIELD_END_MESSAGE = "Beginner protection is over: keep your bat close!"
-- 5.12, pour les nouveaux joueurs : bulle de la nuit, montrée par l'indice Hints.Night (TutorialService, phases Warning
-- et Night, joueur du tuto dans le couloir).
local NIGHT_BUBBLE = "Night is falling: hurry home!"

-- Vague 60 (a197, T-099 : « je savais pas qu'est-ce qu'il fallait qu'on fasse, où on en était et pourquoi ») :
-- textes de la liste des tâches (TutorialController, Shared/TutorialTasks). Anglais, V0 proposés, absents du doc.
local TOOL_NAME = "Wrench" -- Tools.ById[ToolToBuy].DisplayName (étape 7 : la clé à molette, 300 $)
-- Vague 61 (a199) : dons des étapes 7 et 8 = le prix de la clé à molette et celui de l'aura la moins chère (Spark),
-- relus dans Config/Tools et Config/Cosmetics (300 $ et 100 $ depuis la vague 68). V0.
local WRENCH: Tools.Tool? = Tools.ById.Wrench
local TOOL_GIFT = if WRENCH then WRENCH.Price else 0
local AURA_GIFT = math.huge
local FIRST_AURA = "" -- vague 73 (a256) : Id de l'aura la moins chère (carte visée par UI_TutorialFocus à l'étape 8)
for _, aura in Cosmetics.Auras do
	if aura.Price < AURA_GIFT then
		AURA_GIFT = aura.Price
		FIRST_AURA = aura.Id
	end
end
-- L-645 (Features.AurasRemoved, Config/AuraMerge) : don de l'étape 7 quand les auras sont retirées = le prix compensé de la
-- clé à molette (son prix + celui de l'aura de son kit, Spark : 300 + 100 $ en table 1), texte de l'indice ToolGiftMerged.
-- Config/AuraMerge lu s'il est là (bancs à liste de modules fixe : le don d'avant).
local TOOL_GIFT_MERGED = TOOL_GIFT
do
	local found, module = pcall(function(): any
		return script.Parent:FindFirstChild("AuraMerge")
	end)
	if found and module ~= nil and WRENCH ~= nil then
		local ok, merge = pcall(require, module :: any)
		local kitAura: any = if ok and type(merge) == "table" then (merge :: any).KitAura(WRENCH.Id) else nil
		local extra: any = if type(kitAura) == "table" then kitAura.Price else nil
		if type(extra) == "number" then
			TOOL_GIFT_MERGED = TOOL_GIFT + extra
		end
	end
end
local Todos: { [number]: Todo } = {
	[1] = { Do = "Smash the Mini Mart window" },
	[2] = { Do = "Keep hitting until the glass breaks" },
	[3] = { Do = "Open a box on the shelf, grab the item" },
	[4] = { Do = "Run back to your shop with it" },
	[5] = { Do = "Display it, then step on the green pad" },
	[6] = { Do = "Stand on the treadmill", Need = "Train {have} / {need}", NeedFormat = "Seconds" },
	[7] = { Do = "Go to the Weapon Shop and buy it", Need = "Earn cash: {have} / {need} to buy the " .. TOOL_NAME, NeedFormat = "Money" },
	[8] = { Do = "Go to the Trail Shop and buy one", Need = "Earn cash: {have} / {need} to buy a Trail", NeedFormat = "Money" },
	-- Vague 61 (a199) : plus de « Speed: 12 / 3K » à l'étape 9, lu comme une Speed à atteindre avant d'y aller (l'arche ne
	-- bloque pas). Avant : Need = "Speed: {have} / {need} to outrun Zone 2 guards", NeedFormat = "Short".
	[9] = { Do = "Walk through the Zone 2 gate" },
	[10] = { Do = "Keep stealing and earning cash", Need = "Beginner protection ends in {left}", NeedFormat = "Time" },
	[11] = { Do = "Go to the bot's shop" },
	[12] = { Do = "Break its door, grab an item" },
	[13] = { Do = "Run back to your shop with it" },
	[14] = { Do = "Run home, the bot is chasing you!" },
}
local Tasks: { Task } = {
	{ Id = "RobStore", Steps = { 1, 2, 3 }, Goal = "Rob the Mini Mart", Why = "Stolen items earn you cash" },
	{ Id = "BringHome", Steps = { 4 }, Goal = "Bring the item home", Why = "Items earn cash in your shop" },
	{ Id = "Display", Steps = { 5 }, Goal = "Display your item", Why = "Displayed items earn cash every second" },
	{ Id = "Train", Steps = { 6 }, Goal = "Train your Speed", Why = "Speed helps you escape the guards" },
	{ Id = "BuyTool", Steps = { 7 }, Goal = "Buy the " .. TOOL_NAME, Why = "A better tool breaks windows faster" },
	{ Id = "BuyAura", Steps = { 8 }, Goal = "Buy a Trail", Why = "A trail boosts your speed" },
	{ Id = "Zone2", Steps = { 9 }, Goal = "Reach Zone 2", Why = "Zone 2 stores have better items" },
}
-- Vague 61 (a199) : sans attente du bouclier, l'étape 10 ne se joue plus : pas de tâche « Get ready for PvP ».
if WAIT_SHIELD_END then
	table.insert(Tasks, { Id = "Shield", Steps = { 10 }, Goal = "Get ready for PvP", Why = "Soon other players can bonk you" })
end
table.insert(Tasks, { Id = "RobBot", Steps = { 11, 12, 14 }, Goal = "Rob another shop", Why = "Anyone can rob anyone" })
table.insert(Tasks, { Id = "BringStolen", Steps = { 13 }, Goal = "Bring the stolen item home", Why = "Then it's yours!" })

-- Tuto v3 (décision de Cantin du 05/12 ; Features.TutorialV3, TutorialV3Dev dans le jeu DEV ; voir V3 plus bas) : l'arme
-- de l'étape 7 est la ventouse (Plunger : 81 $ en table 1, 110 $ en table 2, prix lu dans Config/Tools), payée avec
-- l'argent de son objet exposé (plus de ToolGift). Elle n'est en vente qu'avec les 21 armes (Features.WeaponsV2, WeaponsV2Dev : Config/Tools la retire sinon) : sans
-- elle, la v3 ne s'allume pas (la clé à molette et son don, comme avant).
local PLUNGER: Tools.Tool? = Tools.ById.Plunger
local V3_TOOL_NAME = if PLUNGER then PLUNGER.DisplayName else "Plunger"
-- Textes v3 (anglais, V0) : ceux qui changent ; les autres sont ceux d'aujourd'hui (Todos, Steps.Bubble).
local TodosV3: { [number]: Todo } = {
	[3] = { Do = "Sneak in, open a box, grab the item" },
	[7] = { Do = "Go to the Weapon Shop and buy it", Need = "Earn cash: {have} / {need} to buy the " .. V3_TOOL_NAME, NeedFormat = "Money" },
}
-- Tâches v3 : celles d'aujourd'hui sans « Reach Zone 2 » (étape 9 retirée), l'outil à acheter est la ventouse.
local TasksV3: { Task } = {}
for _, task in Tasks do
	if task.Id == "Zone2" then
		continue
	elseif task.Id == "BuyTool" then
		local buyTool: Task = { Id = task.Id, Steps = task.Steps, Goal = "Buy the " .. V3_TOOL_NAME, Why = task.Why }
		table.insert(TasksV3, buyTool)
	else
		table.insert(TasksV3, task)
	end
end

-- Tuto v3 allumé ? Features.TutorialV3 (partout) ou TutorialV3Dev (jeu DEV, TEST, LAB : Config/ProductIds.IsDev), relu à
-- chaque appel (surcharges sans republier de Shared/LiveFeatures), et la ventouse en vente. Features et ProductIds lus
-- à la demande et protégés (bancs à liste de modules fixe : sans eux, éteint).
local features: any = nil
local isDev: boolean? = nil
local function optionalSibling(name: string): any
	local found, module = pcall(function(): any
		return script.Parent:FindFirstChild(name)
	end)
	if found and module ~= nil then
		local ok, result = pcall(require, module :: any)
		if ok and type(result) == "table" then
			return result
		end
	end
	return nil
end
-- L-977 point 1 (Cantin, 22/12 ; Features.TutorialGiftEarly / TutorialGiftEarlyDev, lu au chargement : pris au prochain
-- serveur) : le cadeau de fin arrive au premier vol fini ; voir V5.Gift et TutorialService (« Cadeau tôt »).
local GIFT_EARLY: boolean = (function(): boolean
	local f = optionalSibling("Features") or {}
	if f.TutorialGiftEarly == true then
		return true
	end
	return f.TutorialGiftEarlyDev == true and (optionalSibling("ProductIds") or {}).IsDev == true
end)()
-- Cantin (24/12 ; Features.TutoHoverboardEnd / …Dev) : le Hoverboard, posé tout seul, mais à la fin du tuto. Vrai aussi pour le cadeau tôt.
local GIFT_HOVERBOARD: boolean = GIFT_EARLY or (function(): boolean
	local f = optionalSibling("Features") or {}
	return f.TutoHoverboardEnd == true or (f.TutoHoverboardEndDev == true and (optionalSibling("ProductIds") or {}).IsDev == true)
end)()
-- Clément (26/12 ; Features.TutoGiftShown / …Dev, avec TutoHoverboardEnd et TutoRewardScreen) : le Hoverboard de la fin se voit comme une
-- récompense (V5.Gift.Shown). Jamais avec le cadeau tôt.
local GIFT_SHOWN: boolean = not GIFT_EARLY and (function(): boolean
	local f = optionalSibling("Features") or {}
	local dev = (optionalSibling("ProductIds") or {}).IsDev == true
	for _, name in { "TutoGiftShown", "TutoHoverboardEnd", "TutoRewardScreen" } do
		if not (f[name] == true or (dev and f[name .. "Dev"] == true)) then
			return false
		end
	end
	return true
end)()
local function v3On(): boolean
	if PLUNGER == nil then
		return false
	end
	if features == nil then
		features = optionalSibling("Features") or {}
	end
	if isDev == nil then
		local ids = optionalSibling("ProductIds")
		isDev = ids ~= nil and ids.IsDev == true
	end
	return features.TutorialV3 == true or (features.TutorialV3Dev == true and isDev == true)
end

-- Cantin (10/12 au soir, Features.BotShop) : la boutique du bot existe-t-elle dans ce jeu ? Absent de Features (bancs à
-- liste de modules fixe, ancien Features) : oui, comme avant. Pas de variante Dev (le DEV garde le bot).
local function botShopOn(): boolean
	if features == nil then
		features = optionalSibling("Features") or {}
	end
	return features.BotShop ~= false
end

-- Cantin (11/12, Features.ShopLock) : verrou de la boutique éteint (V1 candidate) : l'indice ProtectShop ne cite plus
-- « Lock ». Lu au chargement ; absent de Features (bancs à liste de modules fixe) : allumé, comme avant.
local SHOP_LOCK_ON: boolean = (function(): boolean
	if features == nil then
		features = optionalSibling("Features") or {}
	end
	return features.ShopLock ~= false
end)()

local Tutorial = {
	-- V0 : interrupteur. false = aucun tutoriel : TutorialService ne pose aucune accroche, ne
	-- change aucun profil et n'envoie rien (ni bulle, ni flèche, ni funnel).
	Enabled = true,

	Steps = Steps,
	SkipFromStep = 5, -- bouton Passer à partir de l'étape 5 (TutorialSkip, 9.4)
	-- Vague 60 (a197, Cantin) : Passer saute UNE étape (la suivante devient l'étape en cours), plus tout le tuto.
	-- false = l'ancienne règle (Passer finit le tuto). V0.
	SkipOneStep = true,
	-- Vague 60 (a197, Cantin : « il ne faut pas que la flèche mène jusqu'à la vitrine ») : la flèche vise toujours la
	-- cible exacte de l'étape. true = l'ancienne règle (d'abord la porte de sa boutique quand on est de l'autre côté
	-- de ses murs). V0.
	ArrowViaDoor = false,

	-- Vague 60 (a197) : liste des tâches (TutorialController, Shared/TutorialTasks ; textes plus haut).
	-- false = pas de liste (ni panneau Tasks, ni ligne sous la bulle) : la bulle seule, comme avant. V0.
	TaskList = true,
	Todos = Todos,
	Tasks = Tasks,
	TasksAhead = 1, -- V0 : tâches à venir montrées après la tâche en cours
	TasksMax = 5, -- V0 : lignes au plus dans la liste (les plus anciennes tâches faites partent d'abord)
	SkipReplyTimeout = 3, -- V0 : s après Passer sans réponse du serveur, la bulle revient (client)

	-- 5.11 : résultats garantis
	-- Vague 76 : plus de FirstBoxTier (les colis des rayons n'ont plus de type ; zone 1 : colis Communs, l'objet
	-- imposé reste le Pot de nouilles, Rare ; a497 : en v3, Jelly Double-Decker, Peu commun).
	GuardSpeed = 12, -- vigile lent du tuto
	-- Objet du premier colis (catalogue v2, L-045) : le Pot de nouilles, Rare de la zone 1, marqué
	-- TutorialOnly dans Config/Items : il ne sort d'aucun tirage, Items.Pick(1, "Rare") ne le donne
	-- pas. TutorialService le passe en ItemId à StoreHeistService.SetContentOverride (une Rarity
	-- seule tirerait dans la zone, où aucun Rare n'est tirable).
	-- a429 puis a497 (Cantin, 26/11) : catalogue v3 (Features.ItemsV3, ItemsV3Dev) : Z2_BusEnGelatine (Jelly Double-Decker),
	-- le meilleur Peu commun de la zone 1 (≈ 30 $/s avec la table 2), un objet ordinaire qui sort aussi des colis ; le
	-- contenu imposé n'a pas de mutation (StoreHeistService.contentFor). Plus d'objet Rare ni d'objet à part dans le tuto.
	GuaranteedItemId = TUTORIAL_ITEM_ID,
	-- Vague 31 (L-112 ; a107). Le Pot de nouilles est l'objet SORTI du premier colis ouvert
	-- sur le rayon (SetContentOverride, appliqué à la sortie ; contenu imposé : aucun cran de rareté).
	-- V0 : chance imposée à l'ouverture du tuto (StoreHeistService.SetLuckOverride). ×1,5 plutôt que ×1 :
	-- le compteur « ×N LUCK » monte 1,4 s (rabats compris : 2 s), assez pour voir la mécanique et le « ? »
	-- des témoins bouger, jamais assez pour la police (×8 et plus) ; ×1 sortirait l'objet sans rien montrer.
	ShelfLuck = 1.5,
	-- L-882 (Clément 13/12 soir ; Features.TutorialSecondBoxLuck, TutorialSecondBoxLuckDev) : chance imposée au 2e colis
	-- ouvert (le premier après l'objet garanti, celui de « STEAL ANOTHER ITEM »), en zone du tuto, une seule fois par
	-- profil ; l'objet est tiré, pas garanti. V0 : ×10, le haut de ShelfOpen.LuckTable (la meilleure chance sans achat) :
	-- zone 1, Peu commun 2,7 % à ×1 → 6,9 %, poids de 250 kg et plus (HUGE) 5 % → 16 %.
	SecondBoxLuck = 10,
	-- V0 : antivol de l'objet du tuto posé au sol (UnboxService.GetAntiTheftDelay ; 20 s pour un Rare,
	-- ShelfOpen.AntiTheft) : les 5 s de l'attente raccourcie du premier colis d'avant (5.11).
	AntiTheftDelay = 5,

	-- Étapes 1 à 4 (section 3) : le braquage de la Supérette, en zone 1 (zone tuto, L-033).
	TutorialZone = 1, -- doc : tout magasin de cette zone compte (la Supérette ou le Kiosque)
	TargetStoreId = "Superette", -- doc : flèche vers la Supérette (STORE_Z1_Superette, Zones[1].StoreIds)
	-- V0 : un joueur des étapes 1 et 2 à cette distance (studs) d'une vitrine de la zone 1 ouverte passe
	-- à l'étape 3, même si c'est un autre joueur qui l'a cassée (même rayon que le chrono HeistTimer).
	StoreNearRadius = 60,
	-- Doc, section 3, étape 6 : « 30 s d'entraînement guidé » (au tapis ; plus de banc, v2). Vague 61 (a199, Cantin : tuto
	-- de 3 min au plus) : 10 s, V0 (on voit la Speed monter ; 30 avant).
	TrainDuration = 10,
	-- Vague 61 (a199, V0) : voir l'en-tête. WaitShieldEnd = false : l'étape 10 passe tout de suite (11 avec un bot, sinon
	-- fin) ; GiftCash : dons d'argent des étapes 7 et 8 (ToolGift, AuraGift), versés une seule fois par profil
	-- (Tutorial.Gifts), seulement s'il manque de quoi payer ; false = plus de don (l'attente d'avant).
	WaitShieldEnd = WAIT_SHIELD_END,
	GiftCash = true,
	ToolGift = TOOL_GIFT,
	AuraGift = AURA_GIFT,
	ToolToBuy = "Wrench", -- doc, étape 7 : la clé à molette (300 $, table 7.2) ; un outil plus fort compte aussi
	-- L-645 (Features.AurasRemoved) : l'étape « acheter une aura », sautée quand les auras sont retirées (TutorialService),
	-- et sa tâche retirée de la liste (Shared/TutorialTasks).
	AuraStep = 8,
	GoalZone = 2, -- doc, étape 9 : objectif la zone 2 (Speed 3K, Strength 10 : Wrench × Spark)
	MessageDuration = 8, -- V0 : secondes d'affichage de ShieldEndMessage avant la fin du tuto, puis de l'indice ProtectShop (vague 52)
	Tick = 0.5, -- V0 : secondes entre deux contrôles de TutorialService (seuils, zone 2, bouclier, nuit)
	-- Vague 36 (L-085 point 4, a121), étapes 11 à 13 (vol sur la boutique du bot), V0 proposés, absents du doc :
	BotShopRadius = 15, -- studs : à cette distance de la porte du bot (ou dans sa boutique), étape 11 → 12
	-- Secondes au début d'une session (reprise à l'étape 11 à 13) pendant lesquelles un bot absent est attendu
	-- avant de finir le tuto : un serveur neuf le fait venir Bot.ArriveDelay (5) s plus tard, revu chaque
	-- Bot.CheckInterval (1) s ; marge de 2 s.
	BotWait = 8,

	-- Textes écrits dans le doc, traduits en anglais (L-036)
	ShieldEndMessage = SHIELD_END_MESSAGE,

	-- Indices de phase : TutorialService choisit l'indice (remote TutorialStep), TutorialController
	-- affiche son texte à la place de la bulle de l'étape. En anglais (L-036), 8 mots au plus ; V0
	-- proposés, absents du doc, sauf Night et ShieldEnd (textes du doc ci-dessus).
	Hints = {
		EquipFists = "Equip your Fists, then hit!", -- étapes 1 et 2, près de la vitrine sans outil en main (client)
		WindowRebuilding = "Wait, the window is coming back!", -- étape 2 : vitrine cassée, rideau baissé
		-- étape 5 (L-089) : objet libre dans l'inventaire (pas en main), rien d'exposé
		PlaceItem = "Open your inventory, then place your item!",
		CollectCash = "Step on the green pad to collect!", -- étape 5 (objet exposé), 7 et 8 (pas assez d'argent) ; V0 proposé (L-091 : plaques CollectPad_xx)
		-- étape 6, flèche vers le tapis : il n'a plus d'invite, on s'entraîne en s'arrêtant dessus (L-071)
		StandOnTreadmill = "Stand on the treadmill to train!",
		NightClosed = "The street opens again at dawn!", -- nuit, étapes 1 à 3 et 9, côté zone safe
		Night = NIGHT_BUBBLE, -- 5.12 : alerte et nuit, joueur dans le couloir
		ShieldEnd = SHIELD_END_MESSAGE, -- 6.4 : fin du bouclier débutant
		-- Vague 31 (L-112 ; a107), V0 proposés, absents du doc :
		WaitReveal = "Watch your luck go up!", -- étape 3 : son colis s'ouvre sur le rayon (flèche : le colis)
		GrabItem = "Grab your item and run!", -- étape 3 : son objet est sorti (flèche : l'objet)
		PlaceFloorItem = "Open your inventory, place it on the floor!", -- étapes 4 et 5 : objet sous antivol dans l'inventaire
		WaitUnlock = "Guard it until it is UNLOCKED!", -- étape 5 : objet au sol, antivol en cours (volable)
		-- Vague 52 (a169, V0 proposés, absents du doc) : depuis a152, l'objet repris du sol (« Take ») va en main ;
		-- TakeUnlocked : antivol fini, objet encore au sol (flèche : l'objet) ; DisplayUnlocked : objet en main
		-- (attribut HeldItem), à poser sur un présentoir libre (invite « Display » ; flèche : le présentoir).
		TakeUnlocked = "UNLOCKED! Take your item!",
		DisplayUnlocked = "Put it on a display!",
		-- Vague 37 (a124, V0 proposé, absent du doc) : étape 12, le bot poursuit le joueur (BotService.IsChasing) ; vague 38 :
		-- poursuivi avec l'objet, il passe à l'étape 14 (sa bulle), plus à 13 avec celle-ci
		BotChase = "The bot is chasing you: run!",
		-- Vague 52 (a169, L-163 : n'importe qui peut braquer n'importe qui ; textes V0, Clément valide ; plus de
		-- 8 mots, comme ShieldEndMessage). AnyoneCanRob : étape 12, porte du bot pas encore cassée (le nombre de
		-- coups est celui de la porte d'une boutique de joueur, PvP.DoorHits d'a159 : 40). ProtectShop : à la fin
		-- du tuto (bot volé et ramené, ou fin sans bot), affiché MessageDuration s avant de tout cacher. Sans Cameras
		-- depuis a467 (L-373 : caméras « Soon » en PROD ; texte tranché par Cantin le 25/11).
		AnyoneCanRob = `Anyone can rob anyone: every shop door breaks in {PvP.DoorHits} hits!`,
		-- Cantin 11/12 : sans « Lock » quand Features.ShopLock est éteint (texte V0, 7 mots).
		ProtectShop = if SHOP_LOCK_ON
			then "Protect your shop: Reinforced Door and Lock!"
			else "Protect your shop with a Reinforced Door!",
		-- Cantin 14/12 (Features.TutorialBatOutro) : message de fin du tuto à la place de ProtectShop, affiché quand la batte
		-- arrive. Sa seule utilité : taper les autres joueurs ; pas de coups dans la zone safe, sauf pour défendre sa boutique.
		BatOutro = "Your bat is only for hitting players! No hits in the safe zone, except to defend your shop.",
		-- Vague 61 (a199, Cantin : « expliquer qu'on te donne de l'argent pour ce tuto ») : étapes 7 et 8, le don versé
		-- (Tutorial.Gifts) et assez d'argent pour payer ; flèche vers la boutique. V0, 8 mots.
		ToolGift = `Here's ${TOOL_GIFT} for the tutorial: buy the {TOOL_NAME}!`,
		AuraGift = `Here's ${AURA_GIFT} for the tutorial: buy a Trail!`,
		-- L-645 (Features.AurasRemoved) : le même indice, avec le don compensé (clé à molette + l'aura de son kit).
		ToolGiftMerged = `Here's ${TOOL_GIFT_MERGED} for the tutorial: buy the {TOOL_NAME}!`,
		-- Tuto v3 (Cantin 05/12 ; Features.TutorialV3), étape 3 avec le braquage sous surveillance (L-616, StoreStealth). V0,
		-- 8 mots au plus. SneakIn : vitrine cassée, pas encore entré (flèche : la vitrine) ; GuardLight : dedans, dans la
		-- lumière d'un vigile de jour (l'ouverture d'un colis y est refusée ; flèche : le colis).
		SneakIn = "Sneak into the store!",
		GuardLight = "Stay out of the guard's light!",
		-- Tuto v4 (Cantin 14/12, Features.TutorialV4 ; voir V4) : indices envoyés seulement tuto v4 allumé. Ici pour qu'un
		-- client au tuto d'avant (interrupteur éteint en route) ait un texte ; le v4 écrit ceux de V4.Texts.
		FindOpenStore = "FIND AN OPEN STORE", -- étape 3 : entrée fermée pour lui, un autre magasin de la zone 1 ouvert ou intact
		WaitWindow = "WAIT FOR THE WINDOW", -- étapes 2 et 3 : aucune vitrine de la zone 1 attaquable ni magasin ouvert pour lui
		StealAgain = "STEAL ANOTHER ITEM", -- étapes 5 et 7 : plus aucun objet (volé, vendu) : nouveau vol, sans second cadeau
		BreakFaster = "BREAK WINDOWS FASTER", -- fin du tuto (TutorialBatLater), puis StealAnother
		StealAnother = "STEAL ANOTHER ITEM",
	} :: { [string]: string },

	-- Flèche au sol de Clément (UI-006, pas encore livrée) : noms proposés, pas encore au contrat. Cherchés
	-- dans ReplicatedStorage/Assets (sous-dossiers compris) ; tant qu'ils manquent, TutorialController
	-- fait une flèche V0. ArrowAsset : un Beam (texture, couleur, largeurs, défilement de Clément),
	-- copié entre les pieds du joueur et la cible. MarkerAsset : un Model ou une pièce, pivot en bas au
	-- centre, posé sur la cible.
	ArrowAsset = "FX_Tutorial_Arrow",
	MarkerAsset = "FX_Tutorial_Marker",
	-- Vague 73 (a256, L-242 point 5) : le repère de Clément rebondit comme le repère V0 (MarkerBob studs d'amplitude,
	-- période MarkerPeriod s ; V0 proposés, absents du doc, ceux du repère V0).
	MarkerBob = 0.5,
	MarkerPeriod = 1.2,
	MarkerBobClement = true, -- false : le repère de Clément reste posé sur la cible (comme avant la vague 73)

	-- L-827 (Clément 12/12 : les nouveaux joueurs ne comprennent pas qu'il faut casser la vitre ; Features.TutorialSmashHint,
	-- TutorialSmashHintDev dans le jeu DEV ; TutorialGuideController). Aux étapes 1 et 2, sans indice du serveur (ni nuit, ni
	-- vitrine en reconstruction), un repère rebondit sur la vitrine visée par la flèche : copie du billboard Asset de Clément
	-- (ReplicatedStorage/Assets/UI, facultatif, Contract/UI ; le code n'y écrit rien, il le pose sur la vitre et le fait
	-- rebondir par StudsOffsetWorldSpace), sinon un repli V0 qui écrit Text. V0 proposés, absents du doc.
	SmashHint = {
		Asset = "BB_SmashHint",
		Text = "SMASH!",
		Bob = 0.6, -- studs d'amplitude du rebond
		Period = 0.7, -- s
		MaxDistance = 400, -- repli : studs, visible de loin
		Size = Vector2.new(7, 2.5), -- repli : studs (largeur, hauteur)
	},

	-- L-826 (décision de Clément du 12/12 : « on garde le geste, mais on le montre » ; Features.TutorialPlaceGuide,
	-- TutorialPlaceGuideDev dans le jeu DEV ; TutorialGuideController). Indice Hint du serveur (étapes 4 et 5 : objet sous
	-- antivol dans l'inventaire, à poser au sol de sa boutique) : anneau qui pulse au point Point de sa boutique (le point que
	-- vise déjà la flèche du tuto), copie de RingAsset de Clément (ReplicatedStorage/Assets, Model ou pièce, pivot en bas au
	-- centre ; facultatif) sinon un anneau V0 ; dans sa boutique, grosse invite (écran Screen de Clément, facultatif, Contract/UI,
	-- sinon un repli gris) : Title et le vrai geste (Gesture : touche de sa case de la barre sur PC, la case sur téléphone, ou
	-- l'inventaire ; {key} = numéro de la case). Textes en anglais (L-036). V0 proposés, absents du doc, sauf Title (Clément).
	PlaceGuide = {
		Hint = "PlaceFloorItem",
		Point = "SpawnPoint", -- Attachment de la parcelle (contrat 10.4) : sol près de l'entrée, cible de la flèche (TutorialService.shopTarget)
		RingAsset = "FX_Tutorial_PlaceRing",
		Pulse = 0.15, -- l'anneau grossit de 15 % puis revient
		Period = 1, -- s
		RingRadius = 3, -- repli : studs
		RingWidth = 0.6, -- repli : studs
		RingColor = Color3.fromRGB(255, 197, 46), -- repli : l'or de la flèche V0 (#FFC52E)
		Screen = "UI_PlaceHint",
		Title = "Put it down to unlock it!",
		Gesture = {
			PcPlacing = "Click the floor to put it down",
			PhonePlacing = "Tap the floor to put it down",
			PcSlot = "Press {key}, then click the floor",
			PhoneSlot = "Tap your item in the bar, then tap the floor",
			PcInventory = "Open your inventory, press Place, then click the floor",
			PhoneInventory = "Open your inventory, tap Place, then tap the floor",
		},
	},

	-- Vague 73 (a256, L-242 point 5, UI_TutorialFocus de Clément ; Throw a Seed, section 6 de
	-- docs/claude/notes/2026-11-17_throw-a-seed-a-reprendre.md) : à l'étape où il faut cliquer un bouton d'une
	-- boutique, ce bouton est mis en avant (Focus posé sur lui, Margin px autour ; son UIStroke Veil, l'ancien voile, suit
	-- Veil), Ring l'entoure, et Pointer arrive après HesitateTime s sans clic. Écran absent ou bouton introuvable
	-- (carte pas visible, autre onglet) : rien. Enabled = false : jamais.
	Focus = {
		Enabled = true,
		Screen = "UI_TutorialFocus",
		HesitateTime = 1.2, -- note de Clément (L-242) : « 1,2 s dans la note »
		-- Vague 75 (L-262 point 2, Clément : « on ne grise pas les autres boutons », un encadré met en avant le bouton) :
		-- false = le UIStroke Focus.Veil de Clément est éteint, rien n'assombrit le reste. true : le voile de la vague 73.
		Veil = false,
		Margin = 6, -- V0 proposé, absent du doc : px entre le bouton et le bord de Focus
		-- Étape → écran, fin du nom de la carte (Tool_02_Wrench, Item_Spark) et bouton visé dans la carte. V0.
		Targets = {
			[7] = { Screen = "UI_WeaponShop", CardSuffix = "_Wrench", Button = "BuyButton" },
			[8] = { Screen = "UI_AuraShop", CardSuffix = "_" .. FIRST_AURA, Button = "BuyButton" },
		},
	},

	-- L-603 (Clément, 03/12 : « horrible […] incompréhensible » ; paquet du chef UI du 30/11, d'après « Casser et
	-- Voler » ; Clément le 30/11 : « top » pour l'encadré). Lu seulement avec Features.TutorialV2 (PROD) ou TutorialV2Dev
	-- (jeu DEV) ; éteint : tout le tuto d'avant (Focus.Veil, liste Tasks, bulle). Client seulement (TutorialController) :
	-- étapes, cibles du serveur et textes inchangés (les textes réécrits par le chef UI viendront dans une autre ligne).
	V2 = {
		-- (1) Voile (remplace L-262 point 2) : le UIStroke Focus.Veil d'UI_TutorialFocus allumé (environ 40 % dans l'écran
		-- du chef UI du 30/11 ; sa transparence reste celle de Clément), autour du bouton à cliquer comme autour d'une
		-- cible du monde.
		Veil = true,
		-- Cibles du monde : Focus encadre le rectangle à l'écran de l'objet visé par la flèche (boîte englobante projetée),
		-- à chaque image. Valeurs du paquet du 30/11 : marge 12 px, respiration 1 → 1,06 → 1 en 0,8 s.
		WorldMargin = 12,
		Breath = 0.06,
		BreathPeriod = 0.8,
		-- V0 : cadre plus large ET plus haut que cette part de l'écran (arche vue de près) : pas de cadre ni de voile.
		MaxScreenShare = 0.8,
		-- V0 : studs entre le point visé par le serveur et l'objet trouvé (boîte englobante) pour le reconnaître.
		MatchRadius = 8,
		-- V0 : boîte encadrée autour du point visé quand l'objet est un point (présentoir : DisplaySlot_xx) ou qu'une pièce
		-- cherchée par son préfixe est introuvable, posée sur le point (studs). Objet taggé introuvable : pas de cadre.
		PointSize = Vector3.new(4, 4, 4),
		-- V0 : à cette distance (studs) de la cible, le cadre se cache (comme la flèche, ARRIVE_RADIUS du contrôleur),
		-- sauf pour un objet marqué KeepNear (colis, objet : on y est, et il faut savoir lequel).
		HideNear = 6,
		-- Ce qui est encadré : clé = l'indice envoyé par le serveur (Hints), sinon « Step<n> » quand l'étape n'a pas
		-- d'indice. Tag : l'objet taggé le plus proche du point visé (à MatchRadius studs au plus) ; Prefix : la pièce dont
		-- le nom commence ainsi, près du point ; Point : la boîte PointSize. Absent : pas de cadre (vitrine, boutique, comptoirs, bot : la flèche seule).
		World = {
			Step3 = { Tag = "ShelfBox", KeepNear = true }, -- « Open a box on the shelf! » : le colis fermé le plus proche
			WaitReveal = { Tag = "ShelfBox", KeepNear = true }, -- son colis s'ouvre
			GrabItem = { Tag = "ShelfItem", KeepNear = true }, -- l'objet sorti
			WaitUnlock = { Tag = "FloorItem", KeepNear = true }, -- l'objet posé au sol, sous antivol
			TakeUnlocked = { Tag = "FloorItem", KeepNear = true },
			DisplayUnlocked = { Point = true }, -- présentoir libre
			PlaceItem = { Point = true },
			Step5 = { Point = true },
			CollectCash = { Prefix = "CollectPad_" }, -- plaque verte (étapes 5, 7 et 8)
			Step6 = { Tag = "Treadmill" }, -- tapis
			StandOnTreadmill = { Tag = "Treadmill" },
			Step9 = { Tag = "ZoneGate" }, -- arche de la zone 2
		} :: { [string]: { Tag: string?, Prefix: string?, Point: boolean?, KeepNear: boolean? } },
		-- (2) Objectif en une ligne (Bubble.Label ; le chef UI l'a posé en haut au centre) : l'indice, sinon la bulle de
		-- l'étape, sinon la tâche (Todos.Do), avec la progression entre parenthèses tant qu'elle n'est pas finie ; la
		-- liste Tasks de Clément est cachée.
		OneLine = true,
		-- « Done! » en vert DoneTime s à chaque étape passée (et à la fin du tuto), puis l'objectif suivant. Couleur V0 (vert
		-- de la coche du repli) ; la couleur de Clément revient après.
		DoneText = "Done!",
		DoneColor = Color3.fromRGB(80, 220, 100),
		DoneTime = 0.6,
	},

	-- Tuto v3 (décision de Cantin du 05/12 : « on ne va plus donner d'argent pour aider à acheter l'arme car il va devoir
	-- acheter "plunger" et tu retires l'étape 9 et refaire l'étape 3 en conséquence »). Lu seulement quand V3On() est
	-- vrai (Features.TutorialV3, TutorialV3Dev dans le jeu DEV, et la ventouse en vente) ; éteint : tout ce qui précède,
	-- intact. Mêmes numéros d'étapes (un Tutorial.Step sauvegardé garde son sens) :
	--   - étape 7 : ToolToBuy (la ventouse) au lieu de la clé à molette, sans don (ni ToolGift ni son indice) : l'argent
	--     vient de l'objet exposé (CollectCash tant qu'il manque) ; l'étape 8 (aura, AuraGift) ne change pas ;
	--   - étape 9 (zone 2) plus jouée, comme l'étape 10 depuis la vague 61 : l'aura achetée, 8 → 10 → 11 avec un bot,
	--     sinon fin ; un profil sauvegardé à l'étape 9 passe tout de suite à 10. Plus de tâche « Reach Zone 2 » ;
	--   - étape 3, avec le braquage sous surveillance (L-616, StoreStealth et GuardAlert allumés) : SneakIn tant qu'il
	--     n'est pas entré, GuardLight dans la lumière d'un vigile (gardé LightHintHold s), puis la bulle « Open a box on
	--     the shelf! », WaitReveal et GrabItem comme avant. Sans braquage sous surveillance : l'étape 3 d'avant.
	-- Le vigile du tuto reste lent (GuardSpeed) et Config/Guards.Alert.IgnoreTutorial reste vrai (V0) : sa jauge ne monte
	-- pas pour un joueur du tuto, mais sa lampe refuse quand même l'ouverture d'un colis (c'est ce que l'étape apprend).
	V3 = {
		ToolToBuy = "Plunger",
		ToolName = V3_TOOL_NAME,
		Bubbles = { [7] = `Buy the {V3_TOOL_NAME}!` } :: { [number]: string }, -- V0, remplace « Buy the Wrench! »
		Todos = TodosV3, -- remplace ces lignes de Todos
		Tasks = TasksV3, -- remplace Tasks
		FocusTargets = { -- remplace ces lignes de Focus.Targets
			[7] = { Screen = "UI_WeaponShop", CardSuffix = "_Plunger", Button = "BuyButton" },
		},
		SkippedSteps = { [9] = true } :: { [number]: boolean },
		LightHintHold = 1, -- V0 : s pendant lesquelles GuardLight reste affiché après la sortie de la lumière (pas de clignotement)
	},
	-- Tuto v3 allumé (voir V3 ; relu à chaque appel).
	V3On = v3On,

	-- Tuto v4 (Cantin 14/12 : « tu fais tout ce qu'il te dit », document docs/claude/notes/2026-12-14_tuto-retour-autre-ia.md,
	-- sections 03 à 12 ; Features.TutorialV4, TutorialV4Dev dans le jeu DEV). Mêmes étapes 1 à 14, mêmes événements et même
	-- validation serveur ; seule la consigne change : une ligne (verbe + cible, 6 mots au plus, anglais, majuscules), calculée
	-- à chaque image depuis l'état réel par Shared/TutorialV4.Resolve (client), avec le geste de l'entrée utilisée
	-- (UserInputService.PreferredInput) et une seule cible (coins dorés). Textes : V0 du document, cités tels quels.
	V4 = {
		-- Section 06 : « Loin, au-delà de 30 studs » (GO TO THE …) ; en deçà, hors portée : GET CLOSER TO THE GLASS.
		FarDistance = 30,
		-- Section 06 : aide graduée après un coup accepté : deux gestes à 1,5 s, « … AGAIN » à 4 s ; section 12 : aide après 4 s
		-- d'inaction près de la cible, revalidée à 8 s.
		AidFirst = 1.5,
		AidSecond = 4,
		IdleAid = 4,
		-- Aide graduée (section 14 V2, tranche 2) : démonstration après MissRepeat erreurs identiques (coup refusé pour le même
		-- motif, maintien relâché trop tôt, pose refusée, appui sans les poings) ou IdleAid s d'inaction à AidNear studs au plus
		-- de la cible (ou sur un élément d'écran) ; toutes les IdleRevalidate s sans progrès : cible et invite revalidées, la
		-- cible pulse. Réarmée par un progrès réel (consigne, étape, coup accepté, progression, ou AidCloser studs gagnés vers
		-- la cible) ; suspendue pendant chargement, ouverture, nuit et attente imposée. V0 du document (4 s, 8 s, deux erreurs).
		MissRepeat = 2,
		IdleRevalidate = 8,
		AidNear = 12, -- V0 proposé, absent du document
		AidCloser = 2, -- V0 proposé
		-- L-883 (guidage v4 validé par Clément, DEV v2368) : à la fin de l'antivol, le cadenas fermé passe à l'image LockOpen
		-- (l'anse monte et se décale) en LockOpenTurn s, puis le vert tient LockOpenHold s et le cadenas part. Image LockOpen :
		-- ID d'image donné par Clément dans la liaison (le cadenas fermé est son LockIcon).
		LockOpenTurn = 0.18,
		LockOpenHold = 0.35,
		LockOpenImage = "rbxassetid://130618930545293",
		-- L-883 (1) : la main (Hand au tactile, Cursor à la souris, même image ; bout du doigt à AnchorPoint) tape : repos TapRest s,
		-- descente de TapDepthTouch px (TapDepthMouse sur PC) à l'échelle TapScale en TapDown s, contact TapContact s (HandClick
		-- s'il est livré), retour TapBack s : une boucle de 0,75 s. Sur la caisse, la main s'efface en HoldHandFade s dès l'appui,
		-- HoldRing suit le maintien (départ à midi, sens horaire) et revient à zéro en RingReset s si on relâche.
		TapRest = 0.40,
		TapDown = 0.09,
		TapContact = 0.14,
		TapBack = 0.12,
		TapDepthTouch = 5,
		TapDepthMouse = 8,
		TapScale = 0.94,
		HoldHandFade = 0.08,
		RingReset = 0.12,
		-- L-883 (5) : changement de consigne : l'ancienne s'efface en TextOut s, puis la nouvelle apparaît en TextIn s (100 à
		-- 150 ms en tout), jamais les deux ensemble.
		TextOut = 0.06,
		TextIn = 0.06,
		-- L-893, déroulé v5.1 validé par Clément (TUT-002, « Couches à couper / à allumer », mesures sur 844 × 390, en parts de
		-- la hauteur de l'écran) : aux consignes de déplacement, la flèche rouge (EdgeArrow) au centre du bord haut de la cible
		-- à l'écran, pointe vers le bas, son centre ArrowLift au-dessus du bord (flèche de 44 px : 0,11) ; bord haut sous la
		-- consigne (plus haut qu'ArrowTop, 92 px) : dans le rectangle, centre ArrowInside sous le bord (10 px + la demi-flèche).
		-- À ArrowArrive studs au plus de la cible : ni flèche ni ligne. ArrowRedImage : l'ID d'image de UI_Tuto_ArrowRed (pointe
		-- vers le haut) quand Clément l'aura publiée ; vide : l'image d'EdgeArrow posée par Clément (pointe vers la droite).
		ArrowLift = 0.065,
		ArrowTop = 0.236,
		ArrowInside = 0.08,
		ArrowArrive = 6,
		ArrowRedImage = "rbxassetid://101161860039872", -- UI_Tuto_ArrowRed publiée par Clément (L-893, 13/12 soir)
		-- Ligne au sol (v5.1, c) : l'image de FX_Tutorial_Arrow (le chevron jaune B, pointe vers le haut), en UI au-dessus du
		-- voile, du pied du joueur à la cible : une marque toutes les PathStep (46 px), PathCount au plus, la dernière à
		-- PathEndGap (8 px) de la cible ; largeur PathNear (40 px) près du joueur, PathFar (27 px) près de la cible ; hauteur
		-- PathFlat × largeur (aplatie dans le plan du sol).
		PathStep = 0.118,
		PathCount = 5,
		PathEndGap = 0.0205,
		PathNear = 0.1026,
		PathFar = 0.0692,
		PathFlat = 0.6,
		-- L-883 (4), E : à ShopNear studs au plus du seuil de sa porte, la consigne s'efface (« près ») ; l'enseigne BB_YourShop et
		-- les chevrons restent. V0 (polish de ChatGPT, « environ 8 studs »).
		ShopNear = 8,
		-- L-893 (Clément 13/12 au soir, décision de Cantin du 14/12 : « mets le voile sombre de Clément ») : sans
		-- Features.TutorialV4Marks, le cadre de UI_TutorialFocus (voile sur tout l'écran, rectangle sobre qui ne respire pas)
		-- se pose sur la cible du monde de V2.World, et en plus sur celles-ci (règle de V2.World ; Name : la pièce de ce nom
		-- près du point visé) : la vitrine des étapes 1 et 2, le comptoir de la boutique d'armes à l'étape 7.
		World = {
			Step1 = { Name = "Window", KeepNear = true },
			Step2 = { Name = "Window", KeepNear = true },
			Step7 = { Tag = "WeaponShop" },
			-- v5.1 : la brèche (06), un autre magasin (FindOpenStore), la vitrine de la fin (29), la porte de sa boutique (13 ; dans
			-- la boutique, le point de pose, 17) : la vitre près du point visé, sinon une boîte autour du point.
			SneakIn = { Name = "Window", KeepNear = true },
			FindOpenStore = { Name = "Window", KeepNear = true },
			StealAnother = { Name = "Window", KeepNear = true },
			PlaceFloorItem = { Name = "Window", KeepNear = true },
			-- L-934 (8, tuto v7) : la nuit pendant un vol du tuto, le tapis (indice NightTrain de TutorialService).
			NightTrain = { Tag = "Treadmill" },
		} :: { [string]: { Tag: string?, Name: string?, KeepNear: boolean? } },
		-- Décision 5 (section 10 V2, ITEM SECURED) : la vignette de l'objet vole jusqu'à sa case (barre ou sac) en FlyTime s.
		FlyTime = 0.6, -- V0 proposé
		-- Décision 11 (section 09 V2, GET OUT OF THE LIGHT) : point hors du faisceau cherché sur des cercles autour du joueur
		-- (ShelterRadii studs, ShelterDirections directions), dans le magasin (à ShelterWall studs de ses bords), atteignable en
		-- ligne droite, à ShelterMargin studs de plus que la marge du corps du serveur (Guards.ConeMatch.BodyMargin). V0 proposés.
		ShelterRadii = { 3, 5, 7, 9, 12, 15 } :: { number },
		ShelterDirections = 16,
		ShelterWall = 1.5,
		ShelterMargin = 1,
		ShelterRefresh = 0.3, -- s entre deux recherches (le point gardé tant qu'il reste hors lumière)
		-- Section 15 V2 (mesure ShopOpened) : la boutique d'armes ouverte n'est crue qu'à ShopOpenRange studs au plus d'un
		-- comptoir WeaponShop (l'écran se ferme à 14 studs, WeaponShopController). V0 proposé.
		ShopOpenRange = 20,
		-- V0 : s pendant lesquelles « ITEM SECURED » reste après le rangement à la ligne SAFE (section 08), puis la suite.
		SecuredTime = 1.5,
		-- V0 : s de la coche (remplace « Done! », décision 14).
		CheckTime = 0.6,
		-- V0 : s de « KEEP HOLDING UNTIL FULL » après un maintien relâché trop tôt sur le colis (section 07).
		ReleasedTime = 2.5,
		-- Fin (décision 11.3, Features.TutorialBatLater) : BREAK WINDOWS FASTER pendant OutroFirst s, puis STEAL ANOTHER ITEM
		-- jusqu'à MessageDuration (8 s), flèche vers une vitrine de la zone 1.
		OutroFirst = 3,
		-- Décision 10 (Features.TutorialTrain5) : 5 s cumulées sur le tapis au lieu de TrainDuration.
		TrainDuration = 5,
		-- Décision 8 : après la casse, le repère passe au-delà du seuil : BreachDepth studs derrière la vitre, vers le magasin.
		BreachDepth = 5,
		-- Décision 11.2 (Features.TutorialSpawnSafe) : point d'apparition à SpawnBack studs de l'arche de la zone 1 côté zone safe,
		-- décalé vers la vitrine visée sans s'approcher à moins de SpawnSideMargin studs des bords de l'arche.
		SpawnBack = 12,
		SpawnSideMargin = 10,
		-- Nom réel des magasins de la zone 1 (enseignes ; STORE_Z1_<Id>), section 06 : « GO TO THE MINI MART », « GO TO THE KIOSK ».
		StoreNames = { Superette = "MINI MART", Kiosque = "KIOSK" } :: { [string]: string },
		ShopName = "TOOL SHOP", -- section 09 : enseigne de la boutique d'armes
		-- Section 13 : « Second vol autonome » compté (TutorialTelemetry) jusqu'à AutonomyWindow s après la fin du tuto.
		AutonomyWindow = 300,
		-- Invites natives (ProximityPrompt, par leur nom dans les contrôleurs) → le geste qu'elles portent (Resolve, promptShown).
		Prompts = {
			GrabPrompt = "OpenBox", -- HeistController : ouvrir le colis du rayon (maintien, Rarities.GrabTime)
			ShelfItemPrompt = "TakeShelf", -- HeistController : prendre l'objet sorti (« Steal », maintien)
			UnboxPrompt = "TakeFloor", -- UnboxController : reprendre l'objet déverrouillé (« Take »)
			DisplayHeldPrompt = "Display", -- DisplayController : poser l'objet en main sur un présentoir (« Display »)
			WeaponShopPrompt = "Shop", -- WeaponShopController : ouvrir la boutique d'armes (« Shop »)
		} :: { [string]: string },
		-- Section 12 (téléphone) : zones réservées au joystick (bas gauche) et au saut (bas droite), en part de l'écran : aucune
		-- démonstration ni flèche de bord n'y est posée (TutorialV4.SafePosition). V0, d'après les contrôles tactiles de Roblox.
		ReservedBottom = 0.55, -- au-dessous de cette hauteur…
		ReservedLeft = 0.32, -- …à gauche de cette largeur (joystick)
		ReservedRight = 0.68, -- …à droite de cette largeur (saut)
		EdgeMargin = 0.06, -- part de l'écran entre la flèche de bord et le bord
		Texts = {
			GoToStore = "GO TO THE {store}",
			GetCloser = "GET CLOSER TO THE GLASS",
			SelectFists = "SELECT YOUR FISTS",
			Smash = "SMASH THE WINDOW!",
			KeepHitting = "KEEP HITTING THE GLASS",
			WaitWindow = "WAIT FOR THE WINDOW",
			GoInside = "GO INSIDE",
			FindOpenStore = "FIND AN OPEN STORE",
			GoToBox = "GO TO THE BOX",
			OutOfLight = "GET OUT OF THE LIGHT",
			OpenBox = "OPEN THE BOX",
			KeepHolding = "KEEP HOLDING UNTIL FULL",
			Opening = "OPENING...",
			TakeItem = "TAKE YOUR ITEM",
			RunToSafety = "RUN TO SAFETY!",
			ItemSecured = "ITEM SECURED",
			GoToShop = "GO TO YOUR SHOP",
			SelectItem = "SELECT YOUR ITEM",
			OpenInventory = "OPEN YOUR INVENTORY",
			PlaceFloor = "PLACE IT ON THE FLOOR",
			TryRing = "TRY THE GOLD RING",
			Unlocking = "WAIT FOR IT TO UNLOCK", -- L-883 (2) : phase passive, ni main ni coins
			DisplayItem = "DISPLAY YOUR ITEM",
			StepOnPad = "STEP ON THE GREEN PAD",
			StepOnTreadmill = "STEP ON THE TREADMILL",
			StayOnTreadmill = "STAY ON THE TREADMILL",
			BackOnTreadmill = "GET BACK ON THE TREADMILL",
			CollectMore = "COLLECT MORE CASH",
			GoToToolShop = "GO TO THE {shop}",
			OpenShop = "OPEN THE SHOP",
			BuyTool = "BUY THE {tool}",
			BreakFaster = "BREAK WINDOWS FASTER",
			StealAnother = "STEAL ANOTHER ITEM",
			StreetOpens = "STREET OPENS IN {time}",
			BatTip = "BAT: FOR HITTING PLAYERS",
		} :: { [string]: string },
		-- Lignes secondaires (facultatives, plus petites).
		Subs = {
			Distance = "{store} · {meters} m",
			Entry = "{seconds}s LEFT",
			SpeedHelps = "SPEED HELPS YOU ESCAPE",
			ToolHelps = "BREAKS WINDOWS FASTER", -- L-1032 (Features.TutoWhy) : sous GO TO THE WEAPON SHOP
			SecondsLeft = "{seconds} SECONDS LEFT",
			Speed = "SPEED {speed}",
			Ready = "${amount} READY",
			Earning = "EARNING CASH",
			Money = "${have} / ${need}",
			MoneyReady = "${have} / ${need} · ${ready} READY",
			Unlock = "{seconds}s",
			Item = "{rarity} · {name}",
			DisplayToEarn = "${income}/s · DISPLAY IT TO EARN",
			Next = "NEXT • {tool}",
			ThenPlace = "THEN PLACE",
			BatTip = "SAFE ZONE: ONLY TO DEFEND YOUR SHOP",
			LightEdge = "STEP OUT OF THE BEAM", -- sous la lampe, sans point hors lumière fiable : la limite (tache au sol)
		} :: { [string]: string },
		-- L-1040 (textes et couleurs de Clément ; Features.TutoWaitBar) : les mêmes avec un mot en couleur, seulement si SubLabel
		-- est en RichText ; sinon ceux de Subs, sans balise.
		RichSubs = {
			SpeedHelps = '<font color="#E996FF">SPEED</font> HELPS YOU ESCAPE',
			ToolHelps = 'BREAKS <font color="#FFB82E">WINDOWS</font> FASTER',
		} :: { [string]: string },
		-- Section 10 : gestes selon l'entrée (Keyboard = souris et clavier, Touch, Gamepad). {key} : touche réelle de l'invite
		-- ou de la case (lue dans le jeu), {action} : texte de l'invite. Absent : aucun geste écrit (« ne jamais afficher un
		-- bouton supposé »).
		Gestures = {
			-- Manette (tranche 2) : {key} = le nom du bouton lu sur la manette branchée (Shared/Gamepad.KeyText) : activation de
			-- l'outil (ButtonR2), case suivante de la barre (Config/Gamepad.HotbarNext, R1) et pose (Config/Gamepad.Place, R2),
			-- seulement avec Features.Gamepad (sinon aucun geste écrit).
			HitRepeat = { Keyboard = "CLICK REPEATEDLY", Touch = "TAP REPEATEDLY", Gamepad = "PRESS {key} REPEATEDLY" },
			HitAgain = { Keyboard = "CLICK AGAIN", Touch = "TAP AGAIN", Gamepad = "PRESS {key} AGAIN" },
			Hold = { Keyboard = "HOLD {key}", Touch = "HOLD {action}", Gamepad = "HOLD {key}" },
			Press = { Keyboard = "PRESS {key}", Touch = "TAP {action}", Gamepad = "PRESS {key}" },
			SelectSlot = { Keyboard = "PRESS {key}", Touch = "TAP YOUR ITEM", Gamepad = "PRESS {key}" },
			SelectFists = { Keyboard = "PRESS {key}", Touch = "TAP YOUR FISTS", Gamepad = "PRESS {key}" },
			PlaceFloor = { Keyboard = "CLICK THE FLOOR", Touch = "TAP THE FLOOR", Gamepad = "PRESS {key}" },
			OpenBag = { Keyboard = "CLICK THE BAG", Touch = "TAP THE BAG", Gamepad = "PRESS SELECT, THEN THE BAG" }, -- 21/12 : manette (Select entre dans les boutons du HUD)
		} :: { [string]: { [string]: string } },
	},

	-- Tuto v5 (L-905 ; Clément a joué le tuto du DEV le 14/12 : « nette amélioration, presque fini » ; Features.TutorialV5,
	-- TutorialV5Dev dans le jeu DEV, avec le tuto v4 allumé). Mêmes étapes et mêmes événements que le v4 ; voir l'en-tête de
	-- TutorialService (« Tuto v5 ») et de TutorialV4Controller. V0 proposés, sauf les textes de Clément (« Tutorial complete! »).
	V5 = {
		Texts = {
			RunToShop = "RUN TO YOUR SHOP!", -- (2) objet sur la tête : où courir (la flèche vise la sortie, puis sa boutique)
			Complete = "TUTORIAL COMPLETE!", -- (8) Clément : « Tutorial complete! »
			-- L-941 (a, Cantin 16/12 ; Features.TutorialGiftMessage) : message du cadeau après TUTORIAL COMPLETE! ; {article} : « AN »
			-- devant une voyelle, sinon « A » ; {name} : nom affiché de V5.Gift.ItemId en majuscules.
			Gift = "YOU GOT {article} {name}!",
		} :: { [string]: string },
		Subs = {
			Gift = "GIFT: {name} · UNLOCKS IN {minutes} MIN", -- (8) l'objet offert, sous la consigne de fin
			-- L-941 (a) : sous YOU GOT … ! : {income} (GiftIncome, en vert comme ObjectiveBonus), puis les minutes de l'antivol.
			-- Retour à la ligne : V0 (une ligne par information).
			GiftEnd = "{income}\nUNLOCKS IN {minutes} MIN",
			GiftUnlock = "UNLOCKS IN {minutes} MIN", -- L-941 (a) : revenu inconnu (objet absent du catalogue)
		} :: { [string]: string },
		-- L-941 (a) : revenu de base de l'objet offert (Formulas.ItemIncome, M global 1, arrondi RoundIncome), chiffres groupés
		-- par trois avec une virgule (« +$91,506/s ») ; message GiftTime s (V0 : comme CompleteTime), entré par un pop
		-- (Controllers/UI/Motion.Pop, UIScale de GiftPop.From à 1, Back Out, GiftPop.Time s ; V0 : celui de la carte du tapis).
		GiftIncome = "+${n}/s",
		GiftTime = 4,
		GiftPop = { From = 0.6, Time = 0.35 },
		-- L-1003 (Clément, écran validé ; Cantin 22/12 ; Features.TutoRewardScreen) : UI_TutoReward à la place de ce message
		-- (Controllers/UI/TutoReward ; docs/claude/notes/2026-12-22_ecran_cadeau_tuto.md). Durées en s depuis l'ouverture, px au
		-- repère Width × Height de la note. V0 (absents de la note) : Settle, WaitMax, PopTime, Rays.
		Reward = {
			Screen = "UI_TutoReward",
			OkButton = "OkButton", -- à confirmer par Clément ; absent : le seul bouton de l'écran
			Band = "Band", -- à confirmer par Clément ; absent : le parent de BandRays
			Titles = { Early = "YOUR FIRST HEIST!", End = "TUTORIAL COMPLETE!" },
			Bonus = { "Separator", "BonusLabel", "CashPill", "SpeedPill" }, -- jamais montrés : le cadeau ne donne que l'objet
			Seconds = 8,
			OkAt = 2,
			BandTime = 0.24,
			PopTime = 0.35, -- rebond de l'objet
			CountTime = 0.55,
			Width = 844,
			Height = 390,
			Float = { Pixels = 7, Turn = 3.5, Period = 2.6 },
			Rays = { BandRays = 10, ObjectRays = 10 } :: { [string]: number }, -- degrés par seconde
			Films = { FilmTop = -1, FilmBottom = 1 } :: { [string]: number }, -- sens de Tiles : -1 vers la gauche
			FilmSpeed = 22,
			UnlockHint = "Unlocks in %d minutes!", -- V5.Gift.Shown : Stage.UnlockHint, d'après V5.Gift.LockSeconds
			MaskKey = "TutoReward", -- Controllers/UI/HudMask
			Settle = 0.25, -- le bandeau de l'objet ramené, envoyé au même moment, passe d'abord
			WaitMax = 60, -- place jamais libre : abandonné
			WaitMasks = { "Reveal", "RevealFocus", "CinemaV22Reference", "Catch", "Chase", "PurchaseGlow" }, -- scènes (clés de HudMask)
			WaitScreens = { "UI_Escape", "UI_Obtained", "UI_StarterPack", "UI_NextPurchase", "UI_HelpInvite" },
		},
		-- (3) et (5) : règles du rectangle sur la cible du monde, par consigne (clé de V4.Texts), avant V4.World et V2.World.
		-- Whole : la boîte du Model entier (hauteur plafonnée à WholeHeight studs), jamais cachée parce qu'elle remplit l'écran ;
		-- un coin derrière la caméra : l'écran entier moins WholeMargin de chaque bord.
		World = {
			GoToShop = { Tag = "PlayerPlot", KeepNear = true, Whole = true },
			DisplayItem = { Point = true, KeepNear = true },
			GoToBox = { Tag = "ShelfBox", KeepNear = true },
			OpenBox = { Tag = "ShelfBox", KeepNear = true },
		} :: { [string]: { Tag: string?, Name: string?, Point: boolean?, KeepNear: boolean?, Whole: boolean? } },
		WholeHeight = 14, -- TUT-002 v6, règle 1 : studs (plus lu avec Features.TutorialV5Fix : la hauteur réelle du Model)
		WholeMargin = 0.04, -- TUT-002 v6 : part de l'écran
		-- Correctif du 14/12 soir (Features.TutorialV5Fix ; TUT-002, « Résultat v6 » et « Chevrons au sol : plus gros, plus
		-- serrés ») : (1) chevrons jaunes au sol, copies de Chevron de ReplicatedStorage/Assets/FX/<Asset> dans un dossier de la
		-- caméra, du pied du joueur vers la cible : pointe du chevron i (0, 1…) à Lead + Spacing × i studs du joueur, sans
		-- dépasser (distance − EndGap) ; count = clamp(floor((distance − Lead − EndGap) / Spacing) + 1, 1, Max) ; la pointe du
		-- dessin est à TipOffset studs devant le centre de Face ; posé au sol par un rayon de RayUp studs au-dessus vers le bas
		-- sur RayDown studs (rien touché : caché), Lift studs au-dessus ; vague de clarté (WaveSpeed chevrons par seconde, du
		-- joueur vers la cible, sur max(count, 6)).
		Ground = {
			Asset = "FX_Tuto_GroundArrows",
			Max = 14,
			Lead = 3,
			Spacing = 4,
			EndGap = 5,
			TipOffset = 1.38,
			WaveSpeed = 2,
			Lift = 0.05,
			RayUp = 6,
			RayDown = 20,
		},
		-- (1) flèche rouge du monde (ReplicatedStorage/Assets/FX/<Asset>, son Anchor) : Hover studs au-dessus du haut de la cible
		-- (sa boîte englobante, sinon PointHeight studs au-dessus du point visé), rebond de Bounce studs en Period s.
		Arrow3D = {
			Asset = "FX_Tuto_Arrow3D",
			Hover = 3.5,
			Bounce = 0.8,
			Period = 0.9,
			PointHeight = 2,
		},
		-- (4) pendant le tuto (étape > 0), masque Key de Controllers/UI/HudMask : dans l'écran Screen, ces éléments cachés (tous
		-- ceux de ce nom), rien d'autre ; rendus à la fin du tuto. ADMIN et les colonnes de boutons (contrat UI_HUD, UI.Twins) :
		-- aucun ne sert pendant le tuto.
		Mask = {
			Key = "Tutorial",
			Screen = "UI_HUD",
			Hide = { "AdminButton", "LeftRail", "LeftRailTouch", "RightRail", "RightRailTouch" },
		},
		-- (3) TUT-002 v6 : transparence du voile de Focus (UIStroke Veil de Clément) pendant GO TO YOUR SHOP, au lieu de la sienne
		-- (0,22) : le reste de l'écran plus sombre, la boutique claire dans le rectangle. Sa valeur revient ensuite.
		ShopVeil = 0.12,
		-- (6) flèche Focus.Pointer vers le bouton d'achat (TUT-002 v6, règle 5) : PointerGap px entre la pointe et le bouton,
		-- rebond de PointerBob px en PointerPeriod s.
		PointerGap = 6,
		PointerBob = 6,
		PointerPeriod = 0.5,
		-- (7) second vol guidé après l'achat de l'arme : au plus SecondStealTimeout s (V0 : la fenêtre d'autonomie de la section
		-- 15, V4.AutonomyWindow), puis la fin quand même (la protection du tuto ne dure pas pour un joueur qui fait autre chose).
		SecondStealTimeout = 300,
		-- (8) message de fin : CompleteTime s, puis tout est caché.
		CompleteTime = 4, -- Clément (16/12, L-938) : 4 s
		-- (8) objet offert à la fin (une fois par profil, Tutorial.Gifts.EndGift), dans l'inventaire sous antivol, déverrouillé
		-- LockSeconds s après le don (l'antivol de la pose au sol ne le raccourcit pas). Cantin (16/12, L-940) : le Galaxy
		-- Projector, Rare de la zone 3 hors tirage (91 506 $/s sans poids ; avant : la Capybara orange, 250 $/s), 15 min ;
		-- absent du catalogue actif : pas de don. Entonnoir TutoGift (Config/Funnels) : reçu, posé, déverrouillé.
		-- L-977 (Cantin, 22/12 ; TutorialGiftEarly) : Early = donné dès le premier encaissement ; le Hoverboard (Rare hors tirage de
		-- la zone 2, 6 250 $/s sans poids) et 180 s : un palier Open Now de 3 min le couvre en entier.
		Gift = {
			ItemId = if GIFT_HOVERBOARD then "Z3_Hoverboard" else "Z3_ProjecteurGalaxie",
			LockSeconds = if GIFT_HOVERBOARD then 180 else 900,
			Early = GIFT_EARLY,
			AutoPlace = GIFT_HOVERBOARD, -- posé tout seul au sol de sa boutique (TutorialService.placeEndGift)
			-- s avant cette pose : à la fin, UI_TutoReward s'ouvre tant que l'objet est encore dans l'inventaire (Controllers/UI/TutoReward).
			-- V5.Gift.Shown : Reward.Seconds + 1, l'objet arrive une fois l'écran fermé (Clément 26/12, valeur proposée).
			PlaceDelay = if GIFT_EARLY then 0 elseif GIFT_SHOWN then 9 else 3,
			Shown = GIFT_SHOWN,
			-- Attribut du Player (TutorialService), lu par EventTop/Gift : « uid|UnlockAt|New » tant que le cadeau est à lui, ni exposé ni au
			-- coffre ; New : donné pendant cette partie.
			Attribute = "TutoGift",
			Label = "Your reward", -- bulle de sa case
			Promised = { Z3_Hoverboard = true, Z3_ProjecteurGalaxie = true } :: { [string]: boolean }, -- 22/12 : les deux cadeaux donnés jusqu'ici gardent leur heure promise à la pose
		},
	},

	-- Tuto v7 (L-934, validé par Clément le 16/12 ; TUT-002 section v7 ; Features.TutorialV7, TutorialV7Dev dans le jeu DEV,
	-- par-dessus le tuto v5 et son correctif). Une action par consigne, 2 à 5 mots, aucune sous-ligne (sauf « $X / $110 » et le
	-- cadeau), tout le reste de l'écran caché, coche et tic à chaque consigne réussie. Textes de la planche v7 de Clément ;
	-- les autres valeurs sont des V0 (dites dans le rapport du lot).
	V7 = {
		Texts = {
			BreakWindow = "BREAK THE WINDOW", -- étape 2 : SMASH, KEEP HITTING et SELECT YOUR FISTS fusionnés, « WINDOW » partout
			OpenBox = "OPEN THE BOX", -- étape 3 : GO TO THE BOX et KEEP HOLDING fusionnés
			TakeShelf = "TAKE THE ITEM", -- étape 4 : l'objet sorti du colis
			RunToShop = "RUN TO YOUR SHOP!", -- étape 5 : RUN TO SAFETY, ITEM SECURED et GO TO YOUR SHOP fusionnés
			PlaceFloor = "PLACE IT ON THE FLOOR", -- étape 6 : TRY THE GOLD RING fusionné
			WaitSeconds = "WAIT {n} SECONDS", -- étape 7 : décompte dans la consigne
			WaitOne = "WAIT 1 SECOND",
			Treadmill = "RUN ON THE TREADMILL", -- étape 11 : STEP ON, STAY ON et BACK ON fusionnés
			GetCash = "GET ${price}", -- étape 12 : COLLECT MORE CASH
			-- Cantin (18/12, Features.TutoJumpHint) : l'étape du tapis finie et le joueur encore dessus : on en sort en sautant.
			JumpOff = "JUMP TO GET OFF THE TREADMILL",
		} :: { [string]: string },
		-- Cantin (18/12, Features.TutoJumpHint) : sous RUN ON THE TREADMILL, en petit : ce qu'il faudra faire ensuite.
		JumpSub = "THEN JUMP TO GET OFF",
		-- Cantin (18/12, Features.TutoHotbarOnSafe) : dans sa boutique, avant PLACE IT ON THE FLOOR, toucher l'objet dans la
		-- barre du bas (flèche du tuto sur sa case). {key} : la touche de la manette (Config/Gamepad.HotbarNext). V0.
		TapItem = {
			Keyboard = "CLICK YOUR ITEM BELOW",
			Touch = "TAP YOUR ITEM BELOW",
			Gamepad = "PRESS {key} FOR YOUR ITEM",
		} :: { [string]: string },
		-- Cantin (18/12, Features.TutoHotbarOnSafe) : la barre du bas montrée dès l'arrivée en zone safe avec l'objet du premier
		-- braquage (étape 4, objet rangé), puis jusqu'à la fin du tuto ; ces cases toujours cachées (la batte).
		SafeBar = {
			HideSlots = { "Slot_Bat" } :: { string },
		},
		-- L-934 (8) : consigne pendant un test de crochetage de l'ouverture (UI_Lockpick ouvert, LockpickController) ; V0 de
		-- 4 mots, absente de la planche. {key} : le bouton de la manette lu sur la manette branchée (ButtonX).
		Lockpick = {
			Keyboard = "PRESS E IN THE ZONE",
			Touch = "TAP IN THE ZONE",
			Gamepad = "PRESS {key} IN THE ZONE",
		} :: { [string]: string },
		-- L-934 (5) : ordre des consignes (clés de Resolve) : une consigne plus loin dans cet ordre (à la même étape, ou à une
		-- étape suivante) est une étape réussie : coche (V4.CheckTime s) et tic, la nouvelle consigne seulement après. Clés
		-- absentes et indices de nuit : jamais de coche.
		Order = {
			GoToStore = 1, StealAnother = 1, FindOpenStore = 1, WaitWindow = 1, Smash = 2, GoToBox = 3, OpenBox = 3,
			OutOfLight = 3, Lockpick = 4, Opening = 4, TakeItem = 5, RunToSafety = 6, GoToShop = 6, SelectItem = 6.5, PlaceFloor = 7,
			Unlocking = 8, TakeUnlocked = 9, DisplayItem = 10, StepOnPad = 11, StepOnTreadmill = 12, StayOnTreadmill = 12, JumpOff = 12,
			CollectMore = 13, GoToToolShop = 14, OpenShop = 14, BuyTool = 15, TutorialComplete = 99,
		} :: { [string]: number },
		-- Tic de la coche : le premier son d'Assets/Sounds qui existe (UI_Tuto_Check s'il est livré, sinon UI_Click, le tic
		-- court du jeu). V0 : la fiche laisse le choix à Cantin.
		CheckSounds = { "UI_Tuto_Check", "UI_Click" } :: { string },
		-- L-934 (3) : dans sa boutique, l'objet du tuto (sous antivol) est mis en main et le mode pose démarre
		-- (InventoryController.HoldItem) ; un objet libre sans présentoir (PlaceItem) est mis en main. Relancé au plus toutes
		-- les AutoHoldRetry s (mode pose quitté, réponse du serveur pas encore là). V0.
		AutoHoldRetry = 2,
		-- L-934 (6, validé) : « +$X » (le gain réel du premier encaissement, attribut CashGainAttribute posé par
		-- TutorialService) dans ObjectiveBonus de Clément (UI_TutorialObjective, facultatif : absent, rien), posé sur la plaque,
		-- BonusTime s, sans trajet vers le compteur.
		BonusTime = 1,
		CashGainAttribute = "TutorialCashGain",
		-- L-934 (1) et L-932 (a, d) : pendant le tuto, masque de Controllers/UI/HudMask (clé V5.Mask.Key) : ces écrans entiers
		-- cachés (HUD, annonces, bandeaux, offres, pubs), rendus à la fin ; la barre d'objets (Hotbar) aussi, sauf quand la
		-- consigne l'éclaire (case de l'outil ou de l'objet). Les écrans de HeistFeel.NeverMask ne sont jamais touchés.
		Mask = {
			Hotbar = "UI_Hotbar",
			Screens = {
				"UI_HUD", "UI_EventPills", "UI_EventPills_F2R", "UI_EventTop", "UI_EventBanner", "UI_ZoneBanner", "UI_Announce",
				"UI_Announcement", "UI_AnnounceChat", "UI_AdminAbuseBanner", "UI_TreadmillAd", "UI_TreadmillAd_F2R",
				"UI_StarterPack", "UI_Rewards", "UI_Offline", "UI_NextPurchase", "UI_Quests", "UI_Poll", "UI_HelpInvite",
				"UI_Wheel", "UI_RobuxShop", "UI_RobuxShop_v2", "UI_TrainingTiers", "UI_TrainingTiersFallback",
			} :: { string },
		},
	},

	-- Tuto à 8 consignes (L-995 point 5, L-997 ; Cantin 22/12 : « Oui, fusionne » ; Features.TutorialShort, par-dessus le tuto v7 ;
	-- docs/claude/notes/2026-12-22_tuto-8-consignes.md). TOUS les textes qui changent sont ici : V0, à valider par Clément
	-- (anglais, majuscules, une ligne au téléphone : 21 caractères pour la plus longue des 8). Les étapes, clés internes, flèches et
	-- conditions ne bougent pas. Les textes de circonstance (WAIT FOR THE WINDOW, GET OUT OF THE LIGHT, STEAL ANOTHER ITEM…)
	-- restent ceux de V4 et V7.
	Short = {
		Texts = {
			BreakWindow = "BREAK THE WINDOW", -- 1 : aller à la vitrine et la casser (et le second vol)
			StealItem = "STEAL THE ITEM", -- 2 : ouvrir le colis et prendre l'objet
			RunToShop = "RUN TO YOUR SHOP!", -- 3
			PlaceFloor = "PLACE IT ON THE FLOOR", -- 4 : toucher sa case, puis le sol
			DisplayItem = "DISPLAY YOUR ITEM", -- 5 : l'antivol, reprendre l'objet, l'exposer
			CollectCash = "COLLECT YOUR CASH", -- 6 : la dalle verte (aussi à l'étape 7 s'il manque de l'argent)
			Treadmill = "RUN ON THE TREADMILL", -- 7
			BuyTool = "BUY THE {tool}", -- 8 : aller au comptoir et acheter ; {tool} : nom de l'arme
			JumpOff = "JUMP TO GET OFF THE TREADMILL", -- secours de la 7 : encore sur le tapis JumpDelay s après la fin
		} :: { [string]: string },
		-- Lignes secondaires (SubLabel d'UI_TutorialObjective, facultatif : absent, rien ne s'affiche). « $X / $110 » : V4.Subs.Money.
		JumpSub = "THEN JUMP TO GET OFF", -- sous RUN ON THE TREADMILL, sur le tapis
		UnlockSub = "UNLOCKS IN {n}s", -- sous DISPLAY YOUR ITEM, pendant l'antivol
		JumpDelay = 2, -- s, Cantin 22/12
		-- Rang des consignes (rôle de V7.Order) : une coche quand la consigne change, jamais entre deux gestes de la même. Le tapis
		-- avant l'argent : à l'étape 7, on en descend d'abord. Clés absentes (circonstances, ouverture) : jamais de coche.
		Order = {
			GoToStore = 1, StealAnother = 1, Smash = 1, GoToBox = 2, OpenBox = 2, TakeItem = 2, RunToSafety = 3, GoToShop = 3,
			SelectItem = 4, PlaceFloor = 4, Unlocking = 5, TakeUnlocked = 5, DisplayItem = 5, StepOnTreadmill = 5.5,
			StayOnTreadmill = 5.5, JumpOff = 5.5, StepOnPad = 6, CollectMore = 6, GoToToolShop = 8, OpenShop = 8, BuyTool = 8,
			TutorialComplete = 99,
		} :: { [string]: number },
	},

	-- Lot dix-minutes (22/12) : corrections du tuto (Features.TutoFixes2212). V0.
	Fixes = {
		NightSoon = 8, -- s avant la nuit : la consigne passe à « rentre » (couloir) ou au tapis (zone safe), puis ne bouge plus
		SecondSteal = 120, -- s : second vol guidé (V5.SecondStealTimeout sans les corrections)
		SecondStealMax = 300, -- s : la même limite tant qu'il porte un objet, est dans le couloir ou un magasin, ou reprend l'objet offert
		EmptyConfirm = 1, -- s : magasin ouvert resté sans colis ni objet pour lui avant d'en viser un autre
		RefillRetry = 10, -- s entre deux demandes de colis quand tous les magasins de la zone du tuto sont vides
	},
	-- Lot dix-minutes (22/12) : la consigne après le tuto (Features.TutoAfterGuide). TutorialStep reste à 0 : le serveur pose ces
	-- attributs du Player (clé de Texts, point visé, messages à dire), TutorialV4Controller les montre dans ObjectiveLabel. Tous
	-- les textes et valeurs sont des V0 (8 mots au plus, à valider par Clément). {name} : l'objet offert ; {hours} :
	-- Config/Offline.MaxHours ; {zone} : GoalZone.
	After = {
		KeyAttribute = "TutoAfter",
		TargetAttribute = "TutoAfterTarget",
		TellAttribute = "TutoAfterTell",
		Texts = {
			TakeGift = "TAKE YOUR {name}!",
			TakeGiftJump = "JUMP OFF, TAKE YOUR {name}!", -- sur le tapis, TutoNoJump coupé : seul un saut en fait descendre
			PlaceGift = "PLACE YOUR {name} ON THE FLOOR", -- jamais posé, resté dans l'inventaire
			DisplayGift = "DISPLAY YOUR {name}!",
			Train = "RUN ON THE TREADMILL",
			NightTrain = "NIGHT! TRAIN UNTIL DAWN", -- assez de Speed, mais la rue est fermée
			GoZone = "GO TO ZONE {zone}!",
			GoZoneJump = "JUMP OFF, GO TO ZONE {zone}!",
		} :: { [string]: string },
		Tell = { "YOUR SHOP EARNS OFFLINE, UP TO {hours}H!", "COME BACK TOMORROW FOR A FREE GIFT!" } :: { string },
		TellTime = 5, -- s à l'écran pour chaque message (le temps caché ne compte pas)
		TellMark = 30, -- s après l'envoi : dits une fois pour toutes (parti avant : redits à son retour)
		Settle = 0.5, -- s : une consigne nouvelle attend (l'annonce « ZONE 2 OPEN » passe d'abord)
		HoldRange = 10, -- studs du présentoir : l'objet offert est mis en main, une fois par approche
		GiveUp = 600, -- s de consigne en tout : il a choisi autre chose, plus rien
	},

	-- L-1037 (Clément 24/12) : coche d'une consigne réussie (CheckIcon), à droite du texte, sur la même ligne. En px.
	Check = { Size = 24, Gap = 19 },

	-- L-1037 (Clément 24/12 ; Features.TutoNoJump) : plus aucune consigne « JUMP » ; sur le tapis, dès que la consigne envoie
	-- ailleurs, avancer suffit pour en descendre (TutorialV4Controller). Un déplacement tenu depuis la montée (il passait en
	-- marchant) compte seulement après HeldTime s. V0.
	WalkOff = { HeldTime = 1 },

	-- L-1040 (validé par Clément le 24/12 ; Features.TutoWaitBar ; docs/claude/notes/2026-12-24_tuto_attente_code.md) : l'attente
	-- de l'antivol se voit (ProgressBar et ses cadenas) ; à la fin, Unlocked au moins DoneTime s, barre pleine et cadenas ouvert.
	-- Pop : apparition de la barre et de la carte UI_Explain (Controllers/UI/Motion.Pop, Back Out ; Time : V0, celui de GiftPop).
	WaitBar = { Unlocked = "UNLOCKED!", DoneTime = 0.5, Pop = { From = 0.6, Time = 0.35 } },
	-- L-1040 : explication en grand (UI_Explain.Card.Message, Controllers/UI/Explain), Hold s. Bat : la batte prise en main la
	-- première fois après le tuto ; la règle de la zone safe reste dans la sous-ligne V4.Subs.BatTip. L'autre : Config/Bat.UseToolExplain.
	Explain = { Screen = "UI_Explain", Hold = 3, Bat = 'BAT: ONLY FOR HITTING <font color="#FF786E">PLAYERS!</font>' },

	-- Cantin (10/12 au soir : « refais le tuto comme s'il n'existait plus ») : Features.BotShop = false, plus de boutique du
	-- bot. Les étapes du vol sur le bot (BotSteps : 11, 12, 13 et 14) ne se jouent jamais : le tuto finit au même moment
	-- qu'aujourd'hui sans bot sur le serveur (après l'aura, ou l'outil quand les auras sont retirées ; TutorialService), sans
	-- attendre un bot à la reprise (BotWait). Mêmes numéros d'étapes et de funnel (un Tutorial.Step sauvegardé garde son
	-- sens ; les étapes 11 à 14 du funnel ne sont jamais envoyées, comme sans bot). Liste des tâches (Shared/TutorialTasks) :
	-- sans les tâches faites seulement de ces étapes (« Rob another shop », « Bring the stolen item home »), donc numéros
	-- resserrés (« (6/6) » au lieu de « (6/8) »). Relu à chaque appel ; ne change pas sur un serveur lancé (pas à chaud).
	BotShopOn = botShopOn,
	BotSteps = { [11] = true, [12] = true, [13] = true, [14] = true } :: { [number]: boolean },

	-- 14.2 : étapes du funnel d'onboarding, envoyées une seule fois par joueur avec
	-- AnalyticsService:LogOnboardingFunnelStepEvent (index = numéro d'étape). En français : l'équipe
	-- les lit dans le Creator Dashboard, le joueur ne les voit pas (L-036). Jamais de virgule, de
	-- guillemet ni d'apostrophe : Roblox refuse alors l'étape (« Event field stepName is invalid »,
	-- vu en Studio le 2026-11-07) ; les étapes 6 et 10 du doc sont donc reformulées.
	FunnelSteps = {
		"Arrivée sur sa parcelle",
		"Premier coup sur une vitrine",
		"Première vitrine cassée",
		"Premier colis volé",
		"Arrivée en zone safe avec le colis",
		"Colis posé sur un établi", -- nom gardé (L-089 : le colis se pose au sol de la boutique) pour ne pas couper le funnel du Creator Dashboard
		"Premier objet révélé",
		"Premier objet exposé",
		"Premier encaissement",
		"Premier outil acheté",
		-- Vague 36 (a121, V0 proposés) : étapes 11 à 13 du tuto, envoyées seulement pendant le tuto, avec un bot.
		"Boutique du bot atteinte",
		"Premier objet pris au bot",
		"Objet du bot ramené chez soi",
		-- Vague 38 (a126, V0 proposé) : étape 14 du tuto, envoyée quand le joueur sème le bot avec son objet (14 → 13),
		-- donc avant le 13 : l'ordre des numéros ne suit pas celui du jeu (ajoutée à la fin, comme l'étape).
		"Bot semé avec son objet",
	},
}

export type Tutorial = typeof(Tutorial)

return DeepFreeze(Tutorial)
