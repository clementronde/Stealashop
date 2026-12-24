--!strict
-- Gamepad (a419, demande de Cantin du 23/11 : jouable à la manette Xbox, PlayStation ou sur PC, sans rien changer pour le
-- clavier, la souris et le tactile). Lu par Shared/Gamepad (aide commune), GamepadController (menus),
-- HotbarController (L1 / R1), InventoryController (pose au sol), PawnShopController, UpgradeController, RebirthController
-- et SettingsController. Interrupteur : Features.Gamepad. Toutes les valeurs : V0 proposé (Cantin, 23/11).

local DeepFreeze = require(script.Parent.DeepFreeze)

local Gamepad = {
	-- Un menu = un ScreenGui allumé qui porte cet attribut (le groupe « Menu » de Clément, le même que Controllers/UI/Motion).
	-- Ouvert à la manette : son premier bouton utile est choisi (le plus haut, puis le plus à gauche) ; ButtonB le ferme
	-- comme sa croix (Motion.Dismiss) ; fermé, la sélection est rendue (le perso remarche).
	MenuAttribute = "ScreenGroup",
	-- Jamais choisis d'office : la croix (ButtonB la remplace).
	-- L-974 (Cantin 18/12) : NoThanksButton, la croix rouge d'UI_StarterPack (L-928).
	Skip = { "CloseButton", "CloseArrowButton", "NoThanksButton", "Hit_Close" },
	-- Menus que ButtonB ne ferme pas : UI_Offline n'a pas de croix (choix de Clément), il se ferme par Claim.
	KeepOnBack = { "UI_Offline" },
	-- Sous-fenêtre d'un menu (Visible) : la sélection y va tant qu'elle est montrée (la confirmation YES / NO d'UI_Displayed).
	Modals = { "Confirm" },
	-- s : la sélection est revue (menu ouvert, bouton caché, liste remplie après coup, sélection sortie du menu).
	Tick = 0.2,
	-- px : deux boutons à moins de cet écart de hauteur sont sur la même ligne (le plus à gauche d'abord).
	RowTolerance = 8,
	-- Boutons (KeyCode) : retour, case précédente et suivante de la barre du bas, pose au sol, réglage d'un curseur.
	Back = Enum.KeyCode.ButtonB,
	HotbarPrev = Enum.KeyCode.ButtonL1,
	HotbarNext = Enum.KeyCode.ButtonR1,
	Place = Enum.KeyCode.ButtonR2,
	SliderLess = Enum.KeyCode.DPadLeft,
	SliderMore = Enum.KeyCode.DPadRight,
	SliderStep = 0.1, -- part du volume par appui (Music, Sound)
	BubblePop = Enum.KeyCode.ButtonR2, -- 23/12 : éclate une bulle gratuite du tapis (BubbleController) ; V0
	-- Textes (en anglais) ; %s = le nom du bouton A de la manette (« A » sur Xbox, « Cross » sur PlayStation).
	-- a443 (Cantin, 24/11 : « qu'on ne puisse pas être ralenti », pareil sur PC, téléphone et manette ; Shared/FullStick,
	-- FullStickController ; interrupteur Features.FullSpeedStick ou FullSpeedStickDev, et non Features.Gamepad) : une
	-- direction de marche plus longue que DeadZone est remise à longueur 1 (pleine WalkSpeed), sinon à 0 (arrêt). Vaut pour
	-- la manette et pour le stick virtuel du téléphone ; le clavier ne change pas.
	FullStick = {
		DeadZone = 0.2, -- V0 proposé (Cantin, 24/11) : part de la course du stick (la zone morte de la manette chez Roblox : 0,2)
	},
	Texts = {
		RebirthConfirm = "Press %s again to rebirth", -- au lieu de « Tap again to rebirth »
		-- Cantin 18/12 (Features.GamepadSupport) : bouton du crochetage (PressButton) à la manette, au lieu de « PRESS E » ;
		-- %s = le bouton de LockpickController (ButtonX : « X » sur Xbox, « Square » sur PlayStation). V0.
		LockpickPress = "PRESS %s",
		BubbleHint = "Press %s to pop the bubbles!", -- 23/12 : dit une fois par séance, à la première bulle gratuite ; V0
		GiftReady = "Ready! Press CLAIM.", -- 23/12 : au lieu de « Ready! Tap CLAIM. » ; V0
	},
	-- Cantin 18/12 (Features.GamepadSupport) : vues ouvertes par-dessus une fenêtre (boutique Robux) sans fermeture de Motion :
	-- comptées comme fenêtres (la sélection y va, elle ne retourne plus dans la boutique dessous) ; ButtonB appelle la
	-- fermeture de leur module (chemin sous Controllers, fonction), comme leur croix.
	-- Calm (23/12) : peut s'ouvrir à tout moment ; joueur occupé (objet porté, magasin, vigile aux trousses, outil en main) : une
	-- simple carte (Cards) jusqu'à sa fermeture, sans prendre la sélection.
	Popups = {
		UI_TrainingTiers = { Module = "RobuxShop/TrainingTiers", Close = "Close" },
		UI_TrainingTiersFallback = { Module = "RobuxShop/TrainingTiers", Close = "Close" },
		UI_ChanceDetails = { Module = "RobuxShop/ChanceView", Close = "Close" },
		UI_ChanceDetailsFallback = { Module = "RobuxShop/ChanceView", Close = "Close" },
		UI_GiftPicker = { Module = "GiftController", Close = "Close" },
		-- L-974 (Clément 18/12, v2783 / v2784) : offre Starter Pack et sondage, ouverts seuls par-dessus le jeu ; ButtonB les
		-- ferme comme leur croix (NoThanksButton : refus sans achat ; CloseButton : fermé jusqu'au sondage suivant, closedId).
		UI_StarterPack = { Module = "StarterPackOfferController", Close = "Close" },
		UI_Poll = { Module = "PollController", Close = "Close", Calm = true },
		UI_Poll_F2R = { Module = "PollController", Close = "Close", Calm = true },
		UI_Obtained = { Module = "PurchasedCardController", Close = "Close" }, -- L-999 (22/12) : carte d'un pack d'argent acheté
		-- L-980 (24/12) : Fixes = seulement avec Features.PadFixes2412. Boîte aux lettres, et carte « pas assez d'argent » (L-1039).
		UI_Feedback = { Module = "FeedbackController", Close = "Close", Fixes = true },
		UI_CashOffer = { Module = "CashShortController", Close = "Close", Fixes = true },
	} :: { [string]: { Module: string, Close: string, Calm: boolean?, Fixes: boolean? } },
	-- L-980 (24/12, Features.PadFixes2412 ; GamepadController) : aides des touches de Clément, facultatives, cachées (Visible = false)
	-- dans sa place. À la manette seulement : montrées, avec l'image de la touche de la manette branchée (KeyIcon, un ImageLabel, ou
	-- l'élément lui-même s'il en est un). PadPrev et PadNext : tant que le joueur est à la manette ; PadBack : tant que ButtonB ferme une
	-- fenêtre ouverte. Key = la ligne de cette table qui donne la touche.
	Hints = {
		PadPrev = { Screen = "UI_Hotbar", Key = "HotbarPrev" },
		PadNext = { Screen = "UI_Hotbar", Key = "HotbarNext" },
		PadBack = { Screen = "UI_PadHints", Key = "Back" },
	} :: { [string]: { Screen: string, Key: string } },
	HintIcon = "KeyIcon",
	-- 23/12 (Features.GamepadSupport) : cartes posées seules sur le jeu, sans l'arrêter : jamais de sélection prise. ButtonB les
	-- ferme si rien d'autre ne s'en sert (Close peut rendre false : rien à fermer, l'appui passe) ; Select (Roblox) va d'abord
	-- à leur premier bouton.
	Cards = {
		UI_Revenge = { Module = "TheftScreensController", Close = "Close" },
		UI_StealWin = { Module = "TheftScreensController", Close = "Close" },
		UI_NextPurchase = { Module = "UnlockBannerController", Close = "Close" },
		UI_HelpInvite = { Module = "HelpInviteController", Close = "Close" },
		UI_TreadmillAd = { Module = "TreadmillAdController", Close = "Close" },
		UI_TreadmillAd_F2R = { Module = "TreadmillAdController", Close = "Close" },
	} :: { [string]: { Module: string, Close: string } },
}

export type Gamepad = typeof(Gamepad)

return DeepFreeze(Gamepad)
