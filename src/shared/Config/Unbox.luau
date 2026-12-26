--!strict
-- Réglages des colis (UI-004, DEV-050 ; liaison L-046, L-089, L-236). Lu par UnboxService (serveur : amélioration du
-- colis offert, portée, colis posés au sol), InventoryService, StoreHeistService (annonces, nouvelle ouverture),
-- UnboxPlan et Announce, et côté client par UnboxController, InventoryController, DisplayController, RevealController
-- et Controllers/Reveal/Unbox (la nouvelle ouverture, table New).
-- a437 (lot 3 du check-up a417, R7) : les réglages de l'ancienne ouverture v2 (rouleau, couvercle, faisceau, confettis,
-- ralenti, textes et boutons) sont retirés : plus rien ne les lisait depuis la nouvelle ouverture (vague 73, New).
--
-- Origine de chaque valeur, notée en commentaire :
--   spec  spec Clément 2026-11-07 (prototype v5) ;
--   V0    V0 proposé, absent de la spec et du doc, à régler en jeu.
-- Unités : secondes, studs ; probabilités de 0 à 1.

local DeepFreeze = require(script.Parent.DeepFreeze)

-- Une action de la nouvelle ouverture (New.Actions, vague 73).
export type Action = {
	Id: string,
	Anim: string,
	Tool: string?,
	Fx: string?,
	RunFx: string?,
	Sound: string?,
	React: string,
	Duration: number,
	Impacts: { number },
	Junk: boolean?,
	Mark: boolean?,
}

-- Vague 75 (a259, L-261) : les sons d'une action (New.Sounds.Actions). Start : joués au lancement, l'un après l'autre
-- (le suivant à la fin du précédent) ; Top : au marqueur Top (en repli : à TopAt × la durée) ; Impacts : au 1er Impact,
-- au 2e…, le dernier pour les suivants ; Stop : les sons de Start arrêtés en fondu au 1er Impact (« Impact ») ou à la fin
-- de l'action (« End » ; sans Stop : ils finissent seuls) ; Smoke = false : pas de Unbox_Smoke aux Impacts.
export type ActionSounds = {
	Start: { string }?,
	Top: string?,
	TopAt: number?,
	Impacts: { string }?,
	Stop: string?,
	Smoke: boolean?,
}

local Unbox = {
	-- Amélioration du colis, tirée par le serveur (UnboxService : colis offert ; UnboxPlan : nouvelle ouverture) --
	UpgradeMax = 2, -- spec : 2 crans au plus
	UpgradeChance = 0.10, -- spec : chaque cran réussit à 10 % × chance du joueur ; 0 coupe la règle

	-- Portée (V0, absents du doc ; déplacés d'UnboxService et d'UnboxController, mêmes valeurs) --
	PromptDistance = 8, -- V0 : portée (studs) des invites (colis posé au sol, présentoir libre)
	ReachTolerance = 4, -- V0 : marge du serveur ; PlaceBox et OpenBox acceptés à 8 + 4 = 12 studs

	-- Colis dans l'inventaire et posés au sol de sa boutique (L-089 ; V0 proposés, absents du doc) --
	-- PlaceBox(boxUid, point) : le serveur cherche le sol sous le point visé, dans le volume Bounds de
	-- SA boutique, à PromptDistance + ReachTolerance studs au plus du personnage.
	FloorRayUp = 3, -- V0 : le rayon vers le sol part de cette hauteur (studs) au-dessus du bas de Bounds
	FloorTolerance = 0.5, -- V0 : écart (studs) permis entre le sol trouvé et le bas de Bounds (au-delà : pas le sol)
	FloorMinNormalY = 0.7, -- V0 : sol assez plat (composante verticale de la normale)
	BoxFootprint = Vector3.new(2, 2, 2), -- V0 : volume (studs) d'un colis posé, sans autre pièce solide dedans
	BoxSpacing = 3, -- V0 : écart (studs) au moins entre deux colis posés
	StandClearance = 2.5, -- V0 : écart (studs, à plat) au moins entre un colis posé et un présentoir
	EdgeMargin = 1, -- V0 : marge (studs) entre le colis et le bord de Bounds
	MaxPlacedBoxes = 8, -- V0 : colis posés au sol en même temps, au plus
	-- a432 (Cantin, 24/11 : « plus de carré ») : pendant la pose d'un objet sous antivol, aucun aperçu au sol (le
	-- fantôme BoxGhost d'InventoryController) ; un clic, un appui ou R2 pose au point visé, le serveur revérifie tout
	-- (PlaceBox) et répond par un Notify « Warning » (toast et son UI_Deny) en cas de refus.
	PlaceGhost = false, -- V0 proposé (Cantin, 24/11) : interrupteur ; true = l'aperçu vert ou rouge d'avant
	-- Cantin 18/12 (Features.AutoFloorPlace / AutoFloorPlaceDev, Shared/AutoFloorSpot) : dans SA boutique, un clic ou un appui
	-- n'importe où pose l'objet sous antivol au sol du rez-de-chaussée, à la place libre la plus proche du point visé (sinon
	-- de l'entrée), choisie par le serveur. Studs ; tout V0.
	Auto = {
		Cell = 1, -- V0 : côté d'une case de la grille du sol
		Gap = 1, -- V0 : écart entre deux objets posés (les boîtes ne se collent pas)
		Lift = 0.1, -- V0 : un décor plus bas que ça au-dessus du sol (tapis de sol, dalle) ne gêne pas
		ClearHeight = 5, -- V0 : un décor solide qui descend sous cette hauteur gêne (mur, meuble, présentoir, échelle)
		GlassClearance = 1, -- V0 : écart avec une vitre ShopGlass (celles que l'on traverse quand on est projeté)
		DoorMargin = 1, -- V0 : passage de la porte élargi de chaque côté
		DoorClearance = 6, -- V0 : passage de la porte prolongé vers l'intérieur
		EntranceDepth = 3, -- V0 : visée de repli (clic hors boutique) : au-delà du passage, vers l'intérieur
	},

	-- Annonce à tout le serveur (5.7, étape 6 : Légendaire et plus, Rarities.Announce) -----------
	AnnounceKind = "Announce", -- V0 : catégorie du Notify envoyé aux autres joueurs
	-- Vague 71 (a239, L-216 point 4) : annonce à tout le serveur quand un colis de NightBoxMinRarity ou plus APPARAÎT
	-- sur un rayon la nuit (StoreHeistService : remplissage de la nuit, ou magasin rempli à sa fermeture pendant la
	-- nuit), avec le même Notify (AnnounceKind). Les colis apparus en NightBoxGroupDelay s partent en une seule
	-- annonce (pas de rafale). Rayons d'événement exclus. Textes en anglais : {rarity} = la plus rare (capitales),
	-- {store} = son magasin (Config/Zones.Stores, sinon « Zone N »), {count} = nombre de colis. Tout V0.
	NightBoxAnnounce = true, -- interrupteur ; false = aucune annonce (comme avant)
	NightBoxMinRarity = "Legendary", -- V0 : comme ShelfOpen.AnnounceMinRarity
	NightBoxGroupDelay = 1, -- V0 : s ; un remplissage de nuit (un magasin par image) tient dans ce délai
	NightBoxText = "A {rarity} box just appeared at {store}!", -- V0 : un seul colis
	NightBoxesText = "{count} rare boxes just appeared! Best: {rarity} at {store}", -- V0 : plusieurs colis

	-- Verrou de l'antivol (a178, Cantin 15/11) -------------------------------------------------------
	-- BB_AntiTheft (UnboxController) se montre selon la distance entre le PERSONNAGE local et l'objet, pas
	-- la caméra : MaxDistance du billboard de Clément ignorée, quel que soit le zoom.
	LockShowDistance = 40, -- V0 : studs
	LockedText = "LOCKED", -- V0 (anglais) : TimeLabel d'un objet tenu sous antivol pas encore lancé (sans UnlockAt)

	-- Vague 73 (a251 ; liaison L-236, L-237, L-246, validé par Clément le 2026-11-17 sur son prototype) : la nouvelle
	-- ouverture du colis sur un magasin PNJ. Le colis saute du rayon au sol de l'allée (L-234), le perso s'acharne
	-- dessus (ActionsByRarity actions, la dernière est toujours FinalAction), la cote monte, le colis s'améliore, il éclate,
	-- les silhouettes montent jusqu'à la rareté gagnée, puis l'objet se révèle. Le serveur tire tout d'avance
	-- (StoreHeistService, Shared/UnboxPlan : actions, rareté montrée après chaque action, cote finale) et l'envoie dans
	-- RevealStarted (argument plan) ; RevealController joue le plan (Controllers/Reveal/Unbox), puis sa croissance et sa
	-- fin comme avant. Origine : L-236 = écrit dans la liaison ; V0 = proposé, absent de la liaison, à régler en jeu.
	New = {
		Enabled = true, -- interrupteur ; false = la cinématique d'avant (Open<Rareté>, Config/Reveal), rien d'autre ne change
		-- Vague 74 (a257, L-253 point 1) : le nombre d'actions suit le résultat (la dernière comprise, 1 à 12) : la valeur de
		-- la rareté gagnée, plus ActionsPerUpgrade par amélioration du colis ; une amélioration demande une action avant
		-- et une après (au moins 2 + améliorations). Commun sans amélioration = la masse seule ; Peu commun = une action
		-- puis la masse (L-253). Tout V0, à régler par Clément.
		-- a287 (2026-11-21, Cantin en jeu : « on tombe tout de suite sur l'objet, on n'a pas cet effet de casser
		-- plusieurs fois la boîte ») : un Commun aussi se casse en plusieurs coups. V0 proposée le 2026-11-21 : la table
		-- d'avant + 2 (Commun 3 = deux actions puis la masse), l'ordre de L-253 gardé (plus rare = plus de coups).
		ActionsByRarity = { Common = 3, Uncommon = 4, Rare = 5, Epic = 6, Legendary = 7, Mythic = 8, Secret = 9, Divine = 10 } :: { [string]: number },
		ActionsPerUpgrade = 1, -- V0
		ActionSpeed = 1, -- L-236, curseur « Vitesse des actions » : animations, durées de repli et pauses ÷ cette valeur
		FinalAction = "Hammer", -- L-236 : la dernière action, celle qui casse le colis ; jamais tirée avant (V0)
		-- Les 7 actions (L-237). Anim = animation du joueur (Contract/Animations) ; Tool = modèle tenu en main
		-- (ToolFolder, facultatif) ; Fx = effet à chaque Impact (L-246) ; RunFx = effet pendant toute l'action jusqu'à son
		-- moment fort (rythme : attribut EmitEvery du modèle) ; sons : Sounds.Actions plus bas (vague 75, L-261) ;
		-- React = réaction du colis (React plus bas).
		-- Duration et Impacts (parts de la durée) : repli codé seulement, quand l'animation manque et chez les spectateurs
		-- (durées indicatives du prototype, L-237) ; avec l'animation, ce sont ses marqueurs Impact et sa fin qui comptent,
		-- et le dernier Impact attendu (#Impacts) est le moment fort.
		Actions = {
			{ Id = "Hammer", Anim = "Unbox_Hammer", Tool = "TOOL_Unbox_Sledgehammer", Fx = "FX_Unbox_Hit", React = "Squash", Duration = 0.6, Impacts = { 0.7 } },
			{ Id = "Saw", Anim = "Unbox_Saw", Tool = "TOOL_Unbox_Saw", Fx = "FX_Unbox_Sawdust", React = "Slide", Duration = 1.25, Impacts = { 0.25, 0.45, 0.65, 0.85 } },
			{ Id = "Crowbar", Anim = "Unbox_Crowbar", Tool = "TOOL_Unbox_Crowbar", Fx = "FX_Unbox_Hit", React = "Lid", Duration = 1.25, Impacts = { 0.5, 0.85 } },
			{ Id = "Drill", Anim = "Unbox_Drill", Tool = "TOOL_Unbox_Drill", Fx = "FX_Unbox_Hit", RunFx = "FX_Unbox_Chips", React = "Spin", Duration = 1.2, Impacts = { 0.85 } },
			{ Id = "Kick", Anim = "Unbox_Kick", Fx = "FX_Unbox_Hit", React = "Push", Duration = 0.8, Impacts = { 0.6 } },
			{ Id = "Search", Anim = "Unbox_Search", Junk = true, React = "Tilt", Duration = 1.4, Impacts = { 0.4, 0.75 } },
			{ Id = "Inspect", Anim = "Unbox_Inspect", Tool = "TOOL_Unbox_Magnifier", Mark = true, React = "Jump", Duration = 1.35, Impacts = { 0.8 } },
		} :: { Action },
		ActionMaxFactor = 1.5, -- V0 : une action est coupée à Duration × ce facteur (animation plus longue ou bloquée)
		ActionGap = 0.25, -- V0 : pause entre deux actions à la même place (le colis tremble)

		-- Vague 75 (a259, L-261 ; sons de Clément dans Assets/Sounds/Unbox, trouvés par MarkerSounds.find, absent = muet) :
		-- les sons de l'ouverture, du lancement de chaque action à l'éclatement. Aucun son de téléportation (Clément,
		-- 19/11 : seuls les nuages FX_Unbox_Puff la marquent). Chez l'ouvreur en 2D, chez les autres sur le colis.
		Sounds = {
			Actions = {
				Hammer = { Start = { "Unbox_Windup" }, Top = "Unbox_Swing", TopAt = 0.52, Impacts = { "Unbox_HammerHit" } }, -- L-261 ; TopAt : V0 (Top 0,37 s pour l'Impact à 0,50 s)
				Saw = { Start = { "Unbox_Saw" }, Stop = "End", Smoke = false }, -- L-261 : aux Impacts, rien de plus
				Crowbar = { Start = { "Unbox_CrowbarWedge" }, Impacts = { "Unbox_CrowbarCreak", "Unbox_CrowbarCrack" } }, -- L-261
				Drill = { Start = { "Unbox_Drill" }, Stop = "Impact", Impacts = { "Unbox_DrillThrough" } }, -- L-261
				Kick = { Start = { "Unbox_KickWhoosh" }, Impacts = { "Unbox_Kick" } }, -- L-261 (+ Unbox_BoxSlide : Slide plus bas)
				Search = { Start = { "Unbox_Rummage" }, Stop = "End", Impacts = { "Unbox_Toss" } }, -- L-261 (+ son de l'objet jeté)
				Inspect = { Start = { "Unbox_InspectHmm", "Unbox_InspectScan" }, Stop = "Impact", Impacts = { "Unbox_InspectDing" } }, -- L-261
				Stomp = { Impacts = { "Unbox_Kick" } }, -- V0 (absent de L-261) : le pied qui frappe le couvercle
				Slam = { Start = { "Unbox_Windup" }, Top = "Unbox_Swing", TopAt = 0.6, Impacts = { "Unbox_HammerHit" } }, -- V0 : comme la masse
			} :: { [string]: ActionSounds },
			StopFade = 0.1, -- L-261 : un son arrêté baisse à 0 en ce temps (s)
			ChainMax = 1, -- V0 : s ; un son de Start part au plus tard ce temps après le précédent (longueur inconnue : tout de suite)
			Burst = { "Unbox_Burst", "Unbox_Smoke" }, -- L-261 : au coup final qui casse le colis, en plus de son coup
			Smoke = "Unbox_Smoke", -- L-261 : quand la fumée (émetteur SmokeEmitter de l'effet de l'Impact) apparaît…
			SmokeEmitter = "Smoke", -- L-254
			SmokeAgainVolume = 0.3, -- L-261 : … puis à chaque Impact où elle revient, à ce Volume au plus (sauf à l'éclatement)
			Slide = "Unbox_BoxSlide", -- L-261 : quand le colis est poussé…
			SlideReacts = { "Push" }, -- V0 : … réactions du colis qui le font glisser (« Slide », la scie : rien de plus, L-261)
			JunkSqueak = "Unbox_JunkSqueak", -- L-261 : objet jeté dont le nom commence par un de SqueakJunk…
			SqueakJunk = { "ENV_Unbox_Junk_Duck" },
			JunkBoing = "Unbox_JunkBoing", -- L-261 : … les autres
			JunkPitch = { 0.9, 1.15 }, -- L-261 : PlaybackSpeed au hasard du son de l'Impact et de l'objet jeté
			Rattle = "Unbox_Rattle", -- L-261 : entre deux actions (le colis tremble), en boucle, arrêté en fondu…
			RattleVolumeStep = 0.15, -- V0 : … Volume × (1 + ceci × (actions faites − 1))…
			RattlePitchStep = 0.04, -- V0 : … PlaybackSpeed 1 + ceci × (actions faites − 1)…
			RattleMax = 2, -- V0 : … facteur de Volume au plus
		},

		-- Vague 74 (a257, L-258) : le perso change de place à chaque action, en se téléportant (ni marche ni saut) :
		-- Cycle (Side = la place de L-236, à côté du colis ; Other = de l'autre côté, réactions du colis dans l'autre
		-- sens ; Top = debout sur le couvercle), la dernière action toujours sur le colis (une seule action : il s'y
		-- téléporte d'abord). Sur le colis : Stomp au lieu de l'action tirée, Slam au lieu de la masse finale ; leur
		-- animation absente (Contract/Animations, facultatives) : l'action tirée et la masse, à la place du cycle à côté
		-- du colis (Side ou Other). Enabled = false : toujours à la même place, comme en vague 73.
		Places = {
			Enabled = true, -- interrupteur
			Cycle = { "Side", "Other", "Top" }, -- L-258
			Teleport = 0.34, -- L-258 : durée d'une téléportation (au lieu d'ActionGap)
			Vanish = 0.1, -- L-258 : disparition dans un nuage (FX_Unbox_Puff au torse) de 0 à cette valeur…
			Appear = 0.19, -- L-258 : … réapparition d'un coup à la nouvelle place (second nuage), puis le rebond
			Bounce = 0.35, -- V0 : studs, hauteur du petit rebond à la réapparition (de Appear à Teleport)
			CameraLift = 0.7, -- L-258 : la caméra monte de 0,7 × la hauteur des pieds au-dessus du sol
			CameraLiftSpeed = 8, -- V0 : 1/s, la caméra rattrape cette hauteur sans à-coup
			OddsSlide = 3.4, -- L-258 : studs, BB_UnboxOdds glisse sur le côté quand le perso est sur le colis…
			OddsSlideSpeed = 8, -- V0 : 1/s, … puis revient
			-- Les deux actions sur le colis (L-258 ; durées et marqueurs du prototype, repli codé seulement comme Actions).
			Stomp = { Id = "Stomp", Anim = "Unbox_Stomp", Fx = "FX_Unbox_Hit", React = "Stomp", Duration = 1.1, Impacts = { 0.45, 0.95 } } :: Action,
			Slam = { Id = "Slam", Anim = "Unbox_Slam", Tool = "TOOL_Unbox_Sledgehammer", Fx = "FX_Unbox_Hit", React = "Squash", Duration = 1.35, Impacts = { 0.8 } } :: Action,
		},

		-- a593 (Cantin 02/12 ; L-553, L-573 point 2 ; Features.UnboxV5 / UnboxV5Dev) : ouverture v5. Sans bond sur le
		-- couvercle (Places : ni Stomp, ni Slam, ni téléportation sur le colis ; les places Side et Other restent) ; la
		-- dernière action (FinalAction, la masse) est jouée en entier, ses effets au repère Impact ; une fois le geste fini,
		-- l'outil quitte la main et la charge commence : ChargeBrace (fondu BraceFade), puis ChargeHold en boucle à
		-- AdjustSpeed(1 + HoldSpeedUp × k), k de 0 à 1 sur la durée Charge[rareté gagnée] ; à sa fin, l'éclatement : ChargeHold
		-- arrêté, Burst joué (le colis éclate, la scène continue comme avant : silhouettes, flash, révélation), et à la fin de
		-- Burst le HumanoidRootPart recule de BackStep studs.
		V5 = {
			-- V0 proposé (02/12), d'après L-553 : durée de la charge (s) selon la rareté gagnée.
			Charge = { Common = 0.9, Uncommon = 1.2, Rare = 1.6, Epic = 2.0, Legendary = 2.2, Mythic = 2.5, Secret = 3.8, Divine = 4.5 } :: { [string]: number },
			BraceAnim = "Unbox_ChargeBrace", -- L-573 : 0,4 s, marqueur Land à 0,2 s
			BraceTime = 0.4, -- L-573 : repli (animation absente ou pas encore chargée)
			BraceFade = 0.1, -- L-573 : fondu d'entrée de ChargeBrace (et de la masse vers elle)
			HoldAnim = "Unbox_ChargeHold", -- L-573 : 0,5 s, en boucle, sans marqueur
			HoldFade = 0.1, -- V0 : de ChargeBrace à ChargeHold
			HoldSpeedUp = 1.5, -- L-573 : AdjustSpeed(1 + HoldSpeedUp × k)
			BurstAnim = "Unbox_Burst", -- L-573 : 0,6 s, marqueur Land à 0,2 s
			BurstTime = 0.6, -- L-573 : repli (animation absente)
			BurstFade = 0.1, -- V0 : de ChargeHold à Burst
			BackStep = 0.8, -- L-573 : studs, recul du HumanoidRootPart à la fin de Burst
			-- V0 : son joué au marqueur Land de ces animations (nom d'un Sound d'Assets/Sounds) ; vide = muet, en attendant
			-- les noms du chef VFX (son, L-553).
			LandSounds = {} :: { [string]: string },
			-- L-573 : repli codé de la masse et de la perceuse quand l'animation manque (et chez les spectateurs), à la place
			-- de Duration et Impacts d'Actions. Impacts en PARTS de la durée (comme Actions) : masse Impact à 0,500 s sur
			-- 0,767 s (Top à 0,367 s) ; perceuse Impacts à 0,367, 0,6, 0,833 et 1,233 s sur 1,433 s.
			Actions = {
				Hammer = { Duration = 0.767, Impacts = { 0.5 / 0.767 } },
				Drill = { Duration = 1.433, Impacts = { 0.367 / 1.433, 0.6 / 1.433, 0.833 / 1.433, 1.233 / 1.433 } },
			} :: { [string]: { Duration: number, Impacts: { number } } },
		},

		-- L-725 (Clément 10/12, V0 validée par Cantin le 10/12 au soir ; Features.UnboxOpenSequence / UnboxOpenSequenceDev ;
		-- Shared/UnboxPlan, Controllers/Reveal/Unbox) : la séquence d'ouverture de Clément. Les actions d'outils (Actions,
		-- V5) sont mises de côté : le perso joue une seule animation, Unbox_Open (ANIM-003) ; à son marqueur Impact (le
		-- couvercle cède), le colis s'excite et grandit par étapes jusqu'à sa taille annoncée (une rareté du plan par étape,
		-- colonnes FX_Unbox_TierColumn de L-706), pendant que seule la luck « ×N LUCK » monte ; puis il s'ouvre (l'éclatement
		-- d'avant) et les objets défilent en noir, le « 1 IN N » montant, jusqu'à l'objet gagné, révélé en couleur.
		OpenSequence = {
			-- ANIM-003 (registre de la liaison) : 41 images, 1,33 s à 30 i/s, Impact à l'image 20 (0,667 s). Duration et
			-- Impacts : repli codé seulement (animation pas encore chargée, et chez les spectateurs), comme Actions.
			-- React = Lid : le couvercle du colis se soulève quand il cède (V0, une réaction de New.React).
			Action = { Id = "Open", Anim = "Unbox_Open", React = "Lid", Duration = 40 / 30, Impacts = { 0.5 } } :: Action,
			-- V0 : étapes de croissance = actions du plan (une rareté montrée chacune), au plus Unbox.RevealVfx.Steps (7),
			-- une toutes les Unbox.RevealVfx.StepGap s (0,85 s, le rythme de VFX-005) ; chacune monte d'un cran vers la taille
			-- annoncée (même hauteur visée qu'avant : OPEN_BOX_HEIGHT × UpgradeGrow par amélioration, BoxFit), avec le rebond
			-- GrowBounce, pendant que le colis tremble de plus en plus (React.Tremble, comme la charge v5).
		},

		-- Temps (s). Vague 74 : objet révélé vers 2,1 s (Commun, la masse seule), 6,1 s (Rare) et 9,9 s (Légendaire) ;
		-- a287 (ActionsByRarity de 3 à 10) : 5,2 s (Commun), 9,0 s (Rare) et 13,0 s (Légendaire) ; sans
		-- amélioration, actions moyennes, en repli (UnboxPlan.typical) ; chaque amélioration ajoute une action.
		Intro = 0.6, -- V0 : le colis saute du rayon au sol de l'allée, le perso se place, la caméra arrive
		BurstHold = 0.35, -- V0 : du coup de masse final (le colis éclate, le perso recule) à la première silhouette
		SilhouetteStep = 0.45, -- V0 : une silhouette (0,4 à 0,5 s chez Throw a Seed)
		Suspense = 0.6, -- V0 : la dernière silhouette (le vrai objet en noir) tremble (0,4 à 0,7 s)
		Overexpose = 0.1, -- V0 : l'objet tout blanc avant ses couleurs
		AfterReveal = 0.3, -- V0 : de la révélation au début de la croissance (Config/Reveal, étape Grow)
		ClientMargin = 1.5, -- V0 : le client coupe sa scène à la durée la plus longue possible + cette marge
		ServerMargin = 3, -- V0 : le serveur finit la phase (sans RevealDone) à la durée la plus longue possible + cette marge

		-- Place du colis, du perso et de la caméra (L-234 : au sol dans l'allée, caméra côté allée, jamais dans un mur).
		BoxOut = 4.5, -- V0 : studs entre l'emplacement du rayon et le colis posé au sol, vers l'allée
		BoxOutMin = 2, -- V0 : allée bouchée plus près que cela dans toutes les directions essayées : on prend la plus dégagée
		BoxClear = 1.2, -- V0 : marge (studs) entre le colis et ce qui bouche l'allée
		BoxHop = 2, -- V0 : hauteur (studs) du saut du rayon au sol
		FloorProbe = 8, -- V0 : le sol est cherché jusqu'à cette distance sous l'emplacement du rayon
		StandSide = 3.2, -- V0 : le perso se tient à cette distance du colis, sur le côté (le long du rayon), face à lui
		Recoil = 2, -- V0 : recul (studs) du perso quand le colis éclate
		RecoilTime = 0.25, -- V0
		-- a536 (L-502, L-504, recette du chef animation du 28/11 ; Features.UnboxSpacingV2 / UnboxSpacingV2Dev) :
		-- espacement v2. Pendant les actions, le colis garde la taille de son BOX_ ; le perso se tient à
		-- max(StandSide ; demi-largeur du colis dans son axe + StandFaceGap) du centre.
		StandFaceGap = 2.0, -- V0 (L-502) : studs entre la face du colis et le HumanoidRootPart
		-- "TopTeleport" : le colis grossit (jusqu'à Config/DisplaySize.Trophies.OpenBoxHeight × UpgradeGrow par
		-- amélioration) dans le nuage de la téléportation sur le couvercle qui précède Unbox_Slam (de Places.Vanish à
		-- Places.Appear) ; autre valeur : grossi dès le départ, comme a491.
		GrowAt = "TopTeleport", -- V0 (L-502)
		GrowBounce = 1.08, -- V0 (L-502) : rebond du grossissement, revenu à 1 à la fin de Places.Teleport ; 1 : aucun
		-- L-601 (Features.BoxFitsItem / BoxFitsItemDev ; Clément 02/12 : « la boîte doit être proportionnelle à l'item »),
		-- avec l'espacement v2 (UnboxSpacingV2, le colis grossit avant la dernière action) : la hauteur visée du colis
		-- grossi = plus grand côté de l'objet qui en sort, à sa taille de révélation, × Ratio ; jamais plus haut qu'avant
		-- (OPEN_BOX_HEIGHT × UpgradeGrow par amélioration) ni plus bas que le colis du rayon.
		BoxFit = {
			Ratio = 1.0, -- V0 (L-601)
		},
		-- À l'éclatement, plus de Recoil : le perso va au sol dans un nuage (Places), à D = max(EndStandMin ; demi-largeur
		-- de l'objet à sa taille finale + EndStandGap) du centre de l'objet, tourné vers lui ; sans place : la plus grande
		-- possible, au moins demi-largeur + EndStandMinGap.
		EndStandMin = 4.5, -- V0 (L-504)
		EndStandGap = 2.0, -- V0 (L-504)
		EndStandMinGap = 1.0, -- V0 (L-504)
		-- Cantin 28/11, variante A (Features.HugeWeightSize) : D au plus EndStandMax studs du centre de l'objet (un objet
		-- de 10 000 kg fait environ 400 studs : sinon le perso irait à plus de 100 studs, hors du magasin, et le saut
		-- dépasserait AntiCheat.TeleportDistance) ; un objet géant n'a pas de collision, le perso se tient dedans.
		EndStandMax = 20, -- V0 (Cantin 28/11, variante A)
		AnimEndFade = 0.3, -- V0 (f70c4) : s ; la dernière action (la masse) n'est pas arrêtée à son coup : elle finit en
		-- fondu vers la pose d'attente du perso au lieu de s'arrêter net à sa dernière image
		Camera = {
			Distance = 11, -- V0 : studs entre le colis et la caméra, côté allée
			Height = 4.5, -- V0 : au-dessus du sol
			LookHeight = 2, -- V0 : hauteur du point visé (entre le colis et le perso)
			MinDistance = 5, -- V0 : un mur plus près que cela ne rapproche plus la caméra : il devient transparent
			Margin = 0.6, -- V0 : écart gardé devant un mur
			MaxHidden = 12, -- V0 : pièces rendues transparentes au plus entre la caméra et le colis
			-- a449 (testeur 1, 24/11) : rayon (studs) de la sphère qui suit aussi le trajet du point visé à la caméra (ouverture
			-- et révélation) : la caméra s'arrête devant un meuble au lieu d'entrer dedans. 0 : le rayon seul, comme avant.
			Room = 1.2, -- V0
			-- Vague 75 (a259, T-222) : de la caméra du joueur à celle de l'ouverture en fondu (départ et arrivée en douceur)
			-- en ce temps (s), au lieu du lissage du repli qui partait d'un coup (3 images de 3,4 à 2,2 studs à 15 images/s).
			BlendIn = 0.6, -- V0 : la durée de l'Intro
			-- L-772 (Clément 12/12 : colis agrandis) : la caméra recule (jusqu'à Max studs) si le haut du colis montré + Room
			-- studs (la cote au-dessus) dépasse Share de la moitié haute de l'image (champ de vision Fov) ; sinon Distance.
			FitTop = { Room = 1.5, Share = 0.8, Fov = 70, Max = 24 }, -- V0
		},

		-- Réactions du colis à chaque Impact : aller et retour en Time s (un coup de pied le pousse, puis il revient).
		React = {
			Time = 0.28, -- V0
			Before = 0.5, -- V0 : force d'un Impact avant le moment fort de l'action
			Jump = 0.6, -- V0 : saut (studs)
			Tilt = 0.22, -- V0 : inclinaison (radians)
			Squash = 0.14, -- V0 : écrasement (part de la taille)
			Spin = 0.5, -- V0 : rotation (radians)
			Slide = 0.35, -- V0 : glissement (studs)
			Push = 1.6, -- V0 : poussée du coup de pied (studs)
			LidLift = 0.3, -- V0 : le couvercle (Lid) se soulève (studs)…
			LidTilt = 0.35, -- V0 : … et bascule (radians)
			Tremble = 0.02, -- V0 : tremblement entre deux actions (studs)…
			TrembleStep = 0.03, -- V0 : … plus fort à chaque action
		},

		-- Cote « 1 IN N » de BB_UnboxOdds.Odds (L-236, plages proposées par rareté ; Divine : V0). Au moment fort de
		-- chaque action, elle défile jusqu'à un nombre de la plage de la rareté montrée, toujours plus haut ; la cote
		-- finale s'affiche à la révélation. Vague 75 (a259, L-262 point 1, Clément : « la vraie probabilité ») : la cote
		-- finale est la vraie chance d'avoir cet objet, calculée par le serveur (Formulas.UnboxOdds : table de la caisse
		-- ShelfOpen.BoxRarityOdds, chance comprise, puis un objet parmi ceux de sa rareté dans la zone) ; RealOdds = false
		-- (ou contenu imposé du tuto) : tirée dans la plage de la rareté gagnée, comme avant.
		RealOdds = true, -- interrupteur
		OddsRanges = {
			Common = { 2, 4 },
			Uncommon = { 5, 12 },
			Rare = { 15, 45 },
			Epic = { 60, 190 },
			Legendary = { 300, 950 },
			Mythic = { 1200, 4800 },
			Secret = { 12000, 60000 },
			Divine = { 150000, 900000 },
		} :: { [string]: { number } },
		OddsText = "1 IN %s", -- L-236 (anglais)
		-- a462 (L-376, Features.UnboxLuckClimb / UnboxLuckClimbDev) : pendant les coups, BB_UnboxOdds.Odds montre la chance
		-- de l'ouvreur qui monte, au même format que BB_ShelfOpen.Row.Luck (ShelfOpen/Logic.luckText).
		LuckText = "×%.2f LUCK",
		OddsRoll = 0.35, -- V0 : durée du défilement d'une cote à la suivante
		OddsTick = 0.07, -- V0 : un changement de chiffre toutes les 67 à 100 ms (Throw a Seed)
		OddsTickSound = "Unbox_OddsTick", -- L-386 (Clément, 25/11 : plus de « bulles ») : les tics du compteur, à la hauteur du son de Clément (avant : UI_Click, L-229)
		OddsTickPitch = 0, -- L-386 : plus de montée par tic (avant : 0,06, + 6 % par tic) ; 0 = le PlaybackSpeed du son de Clément gardé
		OddsPop = 1.25, -- V0 : le texte gonfle à cette échelle au moment fort (créé : UIScale « UnboxPop »)
		-- L-537 (Clément 28/11 : « juste l'UI avec le trèfle », « des petits smooth pop ») : avec les gains des coups
		-- (HitLuck, plus bas), la chance ne se montre que dans le compteur « ×N LUCK » ; à chaque tic qui monte :
		-- Unbox_OddsTick et un petit pop doux (UIScale « UnboxPop » de BB_UnboxOdds.Odds, From → 1 en Time s, Quad Out,
		-- sans rebond), comme la bulle de BB_ShelfOpen.Row (ShelfOpen/Logic.RowPopFrom 1,12, RowPopTime 0,1 s).
		-- Passage d'un palier (L-442, Controllers/ShelfOpen/LuckTierStyle) adouci : le rebond Pop de Tier_NN est
		-- ramené entre 1 / TierMax et TierMax, revient à 1 en TierTime s, Quad Out (avant : Pop tel quel, 0,35 s Back Out).
		LuckPop = {
			From = 1.12,
			Time = 0.1, -- s
			TierMax = 1.08,
			TierTime = 0.3, -- s
		},
		-- L-567 point 2 (Features.UnboxCounterV2 / UnboxCounterV2Dev) : compteur v2 de BB_UnboxOdds pendant les coups. Le
		-- trèfle Odds.<CounterIcon> (Halo et Rays compris) colle au début du texte, à CounterIconGap × la hauteur d'Odds ;
		-- le compteur grossit avec la caisse : UIScale × (1 + (croissance − 1) × CounterGrow).
		CounterGrow = 0.5,
		CounterIcon = "LuckIcon",
		CounterIconGap = 0.06,
		-- L-599 (Features.UnboxCounterSteps / UnboxCounterStepsDev) : montée du compteur par paliers. Les arrêts sont les
		-- seuils MinLuck des Tier_NN franchis (sans paliers chargés : aucun), puis au moins Min et au plus Max arrêts, le
		-- dernier sur la valeur finale (un manque : l'écart le plus grand coupé en deux, à mi-chemin géométrique ; un trop :
		-- des seuils gardés à intervalles réguliers, le plus haut compris). La durée de la montée se partage à parts égales
		-- entre les arrêts : chacun monte (Quad Out) sur (1 − Hold) de sa part, puis s'arrête sur Hold.
		CounterSteps = {
			Min = 3, -- V0 (L-599)
			Max = 6, -- V0 (L-599)
			Hold = 0.45, -- V0 (L-599) : part de chaque palier passée à l'arrêt
		},
		-- L-567 point 1 (Features.RarityVeil / RarityVeilDev ; Controllers/Reveal/RarityVeil) : à l'éclatement du colis, chez
		-- l'ouvreur, UI_RarityVeil.Veil (ImageLabel plein écran de Clément) à la couleur de la rareté : ImageTransparency de
		-- 1 à Peak en In s (Quad Out), tenu Hold s, de retour à 1 en Out s (Quad In). Seulement à partir de la rareté From ;
		-- l'attribut VeilFrom (nom d'une rareté) de l'écran UI_RarityVeil, s'il est posé, la remplace (réglé par Clément
		-- dans Studio, sans code).
		RarityVeil = {
			From = "Rare",
			Peak = 0.45,
			In = 0.2, -- s
			Hold = 0.5, -- s
			Out = 0.4, -- s
			Screen = "UI_RarityVeil",
			Image = "Veil",
			FromAttribute = "VeilFrom",
		},
		FinalOddsAbove = 1.6, -- V0 : à la révélation, la cote finale se place à cette hauteur (studs) au-dessus de BB_Reveal
		FinalOddsHold = 1.6, -- V0 : … et y reste ce temps
		-- a287 (2026-11-21, Cantin en jeu : la chance qui augmente au-dessus de la boîte à chaque coup, puis pendant le
		-- défilement des silhouettes « 1 sur 2, 1 sur 5, 8… », jamais une cote qui redescend) : la cote de
		-- BB_UnboxOdds.Odds monte d'un bout à l'autre, de Start à la vraie cote du plan (UnboxPlan.climb, Offset plus bas) :
		-- un pas à chaque Impact des actions (HitsShare de la montée à l'éclatement du colis), puis un pas par silhouette
		-- (le reste), la vraie cote à la révélation (celle aussi écrite dans BB_Reveal.Odds). Les plages OddsRanges ne
		-- servent plus que si Enabled = false (la cote d'avant : plage de la rareté montrée, cachée pendant les
		-- silhouettes) et pour la cote finale tirée sans vraie cote (RealOdds = false, contenu imposé du tuto).
		OddsClimb = {
			Enabled = true, -- interrupteur
			Start = 2, -- Cantin, 21/11 : « une chance sur 2 » au départ (la vraie cote si elle est plus basse)
			HitsShare = 0.5, -- V0 (2026-11-21) : part de la montée faite par les coups (le reste : les silhouettes)
			-- V0 (2026-11-21) : la courbe monte d'un facteur égal sur (cote + Offset) : une petite vraie cote monte de pas
			-- presque égaux (2, 3, 4… 6 à l'éclatement, 8 à la silhouette, 10), une grande d'un facteur égal ; 0 = géométrique
			Offset = 20,
		},

		-- Améliorations (L-236 : au moment fort, sauf à la première et à la dernière action). Vague 74 (a257, L-253 point 2) :
		-- tirées à part de l'objet, avec les probabilités de l'ouverture v2 (UpgradeChance × chance du joueur par cran,
		-- UpgradeMax crans, jamais jusqu'à Secret), en partant de la rareté du colis du rayon ; elles ne changent pas
		-- l'objet (tiré par les règles de la caisse) : un colis resté Commun peut donner un Légendaire, et les silhouettes
		-- montent jusqu'à la vraie rareté. Un cran = une rareté de plus.
		StartRarity = "Common", -- V0 : rareté de départ d'un colis de rareté inconnue
		UpgradeGrow = 1.16, -- L-236 : le colis grossit à chaque amélioration
		UpgradeShow = 0.9, -- V0 : durée d'affichage de BB_UnboxOdds.Upgrade (« UPGRADE! »)
		UpgradeSound = "Unbox_TierNote", -- L-386 (Clément, 25/11) : la note du palier (avant : Unbox_Tier, cloche aiguë, L-229)
		TapeNames = { "Tape", "Tint" }, -- V0 : pièces du colis qui prennent la couleur de la rareté (le scotch)

		-- Zoom (FieldOfView × (1 − valeur)) et fondu des bords UI_Unbox.EdgeGlow (ImageTransparency), chez l'ouvreur.
		ZoomStep = 0.06, -- L-236 : amélioration et silhouette, × (1 + ZoomRank × rang de la rareté)
		ZoomRank = 0.3, -- L-236
		ZoomReveal = 0.12, -- L-236, × (1 + ZoomRank × rang) aussi (V0 : toujours plus fort que la silhouette)
		ZoomMax = 0.35, -- V0 : jamais plus de 35 % de zoom
		ZoomIn = 0.12, -- V0 : s
		ZoomHold = 0.25, -- V0
		ZoomOut = 0.5, -- V0
		EdgeStep = 0.45, -- V0 : ImageTransparency au plus fort d'une amélioration ou d'une silhouette
		EdgeReveal = 0.15, -- V0 : … à la révélation (plus marqué, L-236)
		EdgeIn = 0.1, -- V0
		EdgeHold = 0.25, -- V0
		EdgeOut = 0.6, -- V0
		EdgeScreen = "UI_Unbox", -- L-246
		EdgeGlow = "EdgeGlow",

		-- Silhouettes (L-236) : un objet de la zone par rareté, en noir, du plus petit au plus gros ; la dernière est le
		-- vrai objet. Sans modèle : un bloc noir.
		SilhouetteFit = 2.4, -- V0 : plus grand côté (studs) de la première silhouette
		SilhouetteGrow = 0.12, -- V0 : + 12 % par silhouette
		SilhouetteShake = 0.07, -- V0 : tremblement (studs) de la dernière pendant le suspense
		-- L-600 (Features.UnboxSilhouettesPrevZone / UnboxSilhouettesPrevZoneDev ; Clément 02/12, Cantin 05/12) : en zone
		-- N ≥ 2, défilé de tous les objets de la zone N − 1, du plus courant au plus rare, puis l'objet gagné. Un pas =
		-- SilhouetteStep, raccourci pour que le défilé tienne en MaxSpan s au plus ; le « 1 IN » monte vers la cote de
		-- chaque objet en RollShare du pas, puis s'y arrête ; la taille va de SilhouetteFit à SilhouetteFit × (1 + Grow) et
		-- la hauteur du son de 1 à 1 + Pitch sur tout le défilé.
		PrevZone = {
			MaxSpan = 6, -- V0 (Cantin 05/12 : « 6 s au plus »)
			RollShare = 0.6, -- V0
			Grow = 0.6, -- V0 (avant : + 12 % par silhouette, jusqu'à + 84 % pour 8 raretés)
			Pitch = 0.42, -- V0 (avant : + 6 % par silhouette, jusqu'à + 42 %)
		},
		-- Cantin 06/12, suite de L-600 (Features.UnboxItemRoll / UnboxItemRollDev ; Shared/UnboxPlan.roll, Reveal/Unbox) :
		-- V0 Cantin 06/12, valeurs d'aperçu (rythme et fréquence des feintes à choisir en Play). Colis de rayon de magasin
		-- PNJ seulement : à la place des silhouettes, des objets pris parmi ceux des zones d'avant (zone 1 : ceux de la
		-- zone 1), de plus en plus vite, puis l'objet gagné (celui du serveur). Tout tient dans le temps des silhouettes
		-- (UnboxPlan.rollWindow : même durée, même instant de révélation), sauf avec la règle Slow plus bas (Cantin 07/12 :
		-- la phase s'allonge là où ce temps ne suffit pas à 8 objets lisibles).
		-- Retour de Cantin (06/12, « il faut que ça garde l'animation de base ») : tout le reste est l'animation des
		-- silhouettes, avec leurs réglages (SilhouetteFit, SilhouetteGrow, SilhouetteShake, SilhouetteSound, SuspenseSound,
		-- Fx.Silhouette, Fx.Puff, Fx.Overexpose, Zoom…, Edge…) : le colis éclate et disparaît, les objets passent à la
		-- place des silhouettes, le dernier (l'objet gagné) tremble puis devient blanc. Seuls changent : les objets et leur
		-- rythme (ci-dessous), les objets en couleurs (pas noirs), ni cote ni nom de rareté avant la révélation, et la
		-- feinte : un objet reste posé FeintPause s, les sons se coupent, il sursaute (FX_Unbox_Puff, zoom et bords comme
		-- à un « UPGRADE! »), puis FeintAfter objets défilent vite avant l'objet gagné.
		-- Panneau admin (RollSection) : Natural, Normal ou Feint.
		ItemRoll = {
			Count = 8, -- objets du défilement, le dernier compris (l'objet gagné, ou celui de la feinte)
			MinCount = 4, -- temps trop court (Commun : 0,6 s) : objets retirés jusqu'à ce nombre, puis tout accéléré d'autant
			FirstInterval = 0.32, -- s, entre le 1er et le 2e objet
			LastInterval = 0.09, -- s, entre les deux derniers, et entre les objets qui suivent la feinte
			Curve = 1.5, -- forme : 1 = la vitesse monte régulièrement ; plus grand = les premiers restent lents plus longtemps
			Land = 0.33, -- Cantin 10/12 : 20 % plus rapide (09/12 : 0.4, doublé ; avant 0.2) ; s, l'objet gagné tremble (SilhouetteShake), puis la surexposition (Overexpose) et la révélation
			-- s, temps en trop (Légendaire et plus) : le premier objet reste jusqu'à ceci de plus, le reste passe avant lui,
			-- scène vide. 10 : tout le temps en trop va au premier objet, qui apparaît dès la fin de l'éclatement comme la
			-- première silhouette (avant : 0,5, le colis ouvert attendait seul ; il disparaît maintenant à l'éclatement).
			FirstHoldMax = 10,
			FeintChance = 0.25, -- V0 proposée, à choisir en Play : part des ouvertures avec feinte (tirage local décoratif)
			FeintPause = 0.58, -- Cantin 10/12 : 20 % plus rapide (09/12 : 0.7, doublé ; avant 0.35) ; s, l'objet de la feinte reste posé, sans les sons du défilement (sursaut compris)
			FeintAfter = { 2, 3 }, -- objets rapides après le sursaut (tirage local entre les deux)
			FeintCutDelay = 0, -- s après la pose de l'objet de la feinte, les sons du défilement se coupent (net, sans fondu)
			JoltHop = 0.35, -- studs, sursaut de l'objet posé de la feinte…
			JoltTime = 0.2, -- Cantin 10/12 : 20 % plus rapide (09/12 : 0.24, doublé ; avant 0.12) ; s, … monté et retombé en ce temps, à la fin de sa pause (au plus la moitié de la pause)
			JoltSound = "Unbox_Kick", -- au sursaut
			-- V0 Cantin 07/12 (« l'animation des items qui défilent : on ne voit pas bien tous les items qui pop, c'est trop
			-- rapide » ; choix B : la révélation dure un peu plus longtemps, 8 objets bien lisibles). Règle de durée du
			-- défilement, sous Features.UnboxItemRoll / UnboxItemRollDev (UnboxPlan.rollSlow, UnboxPlan.roll) ; interrupteur :
			-- Slow.Enabled (false : le défilement d'avant, exactement, tout dans le temps des silhouettes).
			-- Allumé : toujours Count objets (aucun retiré, MinCount ne sert plus, plus rien d'accéléré) ; le premier reste au
			-- moins FirstInterval, chaque autre au moins MinInterval (les objets d'après la feinte : MinInterval), l'objet gagné
			-- Land ; entre les deux, la même accélération (Curve), de FirstInterval à MinInterval ; la feinte garde sa pause
			-- entière (FeintPause). La phase dure max(temps des silhouettes, temps nécessaire) : elle ne s'allonge que là où
			-- le temps des silhouettes ne suffit pas, et tout ce qui suit (surexposition, révélation, carte, cote, son de
			-- récompense, fin, RevealDone) est décalé d'autant ; les plafonds du serveur et du client montent du plus long
			-- allongement (UnboxPlan.longest). Temps en trop (Légendaire et plus) : au premier objet, comme avant.
			-- Squeeze = true : quand le temps des silhouettes est plus court que la courbe entière (0,40 → 0,15 s : 1,96 s
			-- + Land), les intervalles du milieu se resserrent d'abord vers MinInterval, et la phase ne s'allonge que s'ils y
			-- sont tous : sans feinte, + 0,90 s en Commun, + 0,45 s en Peu commun, rien à partir de Rare (0,40 s puis
			-- 6 × 0,15 s en Commun, Peu commun et Rare). false : la courbe entière partout, la phase s'allonge d'autant
			-- (sans feinte : + 1,56 s en Commun, + 1,11 s en Peu commun, + 0,66 s en Rare, + 0,21 s en Épique).
			-- Cantin 09/12 (« beaucoup trop rapide », « au moins le double ») : FirstInterval, MinInterval, Land, FeintPause et
			-- JoltTime doublés, Squeeze coupé (la courbe entière partout) ; les chiffres d'au-dessus sont ceux d'avant.
			Slow = {
				Enabled = true, -- interrupteur de la règle (V0 Cantin 07/12)
				FirstInterval = 0.67, -- Cantin 10/12 : 20 % plus rapide (09/12 : 0.80, doublé ; avant 0.40) ; s, le premier objet reste au moins ceci (avant : 0,32, accéléré en Commun)
				MinInterval = 0.25, -- Cantin 10/12 : 20 % plus rapide (09/12 : 0.30, doublé ; avant 0.15) ; s, plus aucun intervalle en dessous (avant : 0,09 ou moins)
				Squeeze = false, -- Cantin 09/12 : doublé (avant true, V0) ; resserrer la courbe avant d'allonger la phase (voir plus haut)
			},
			-- Retour de Cantin (08/12, « garde l'impact au moment de l'éclatement, puis dégage le centre dès le premier
			-- objet ») : Features.UnboxSmokeClear / UnboxSmokeClearDev, Reveal/SmokeClear (son en-tête dit tout). Avec le
			-- défilement seulement. L'impact garde ses émetteurs ; sa fumée vit au plus jusqu'au premier objet. Ensuite, la
			-- fumée des effets Fx posés sur l'objet part sur les côtés (vu de la caméra), basse, vers l'extérieur.
			SmokeClear = {
				Names = { "Smoke", "Dust", "DustRing", "TopDust", "SawPuff", "Puff", "Cloud" }, -- V0 : émetteurs de fumée (L-246, L-254)…
				MinSize = 1.5, -- V0 : … et tout émetteur dont la taille atteint ceci (studs)
				Fx = { "FX_Unbox_Puff", "FX_Unbox_Silhouette" }, -- effets posés à chaque objet (et au sursaut de la feinte)
				SideShare = 0.5, -- V0 : part des particules de l'émetteur d'origine à chaque côté
				Height = 0.4, -- V0 : studs au-dessus du pied de l'objet, points d'émission des côtés
				Lift = 10, -- V0 : degrés, la fumée part vers l'extérieur un peu vers le haut (Lift + Spread × 1,42 < 90)
				Spread = 20, -- V0 : degrés (SpreadAngle)
				SpeedMin = 2, -- V0 : studs/s
				SpeedMax = 5, -- V0 : studs/s
				Drag = 3, -- V0
				LifeMin = 0.5, -- V0 : s
				LifeMax = 0.9, -- V0 : s
				MaxSize = 2.5, -- V0 : studs, taille la plus grande d'une particule des côtés (Size ramenée à ceci)
				Gap = 0.3, -- V0 : studs entre la zone et le bord d'une particule des côtés
				MinRadius = 1.2, -- V0 : studs, rayon de la zone au moins (objet sans modèle)
				Margin = 0.2, -- V0 : studs ajoutés à la plus large des copies du défilement
			},
		},
		SilhouetteSound = "Unbox_Silhouette", -- L-229
		SuspenseSound = "Unbox_Suspense", -- L-229

		-- Modèles et effets de Clément, tous facultatifs (absent : rien, ou le repli du code).
		ToolFolder = { "Assets", "Unbox" }, -- L-237 : TOOL_Unbox_* (poignée Handle) et ENV_Unbox_Junk_*
		ToolHand = "RightHand",
		ToolGrip = "RightGripAttachment",
		-- L-255, L-257 : Handle posé sur RightGripAttachment comme un Tool à Grip neutre (manche le long de +Y du Handle).
		-- Sans RightGripAttachment (rig sans prise) : la main, tournée de ces angles (degrés), comme la prise R6 de Roblox.
		ToolGripAngles = { -90, 0, 0 },
		HitPoint = "HitPoint", -- L-255 : Attachment de Handle, ce qui touche le colis : les effets de l'Impact y sont posés
		JunkPrefix = "ENV_Unbox_Junk_",
		JunkSpeedUp = 16, -- V0 : studs/s
		JunkSpeedBack = 9, -- V0 : studs/s, par-dessus l'épaule du perso
		JunkGravity = 60, -- V0
		JunkSpin = 8, -- V0 : radians/s
		JunkLife = 1.2, -- V0 : s
		Fx = {
			Burst = "FX_Unbox_Burst", -- L-246 : colis de taille normale
			GiantBurst = "FX_RevealSmash", -- L-236 : objet géant (classe Large ou Colossal, L-220)
			Tier = "FX_Unbox_Tier",
			Silhouette = "FX_Unbox_Silhouette",
			Puff = "FX_Unbox_Puff",
			Overexpose = "FX_Unbox_Overexpose",
			Reveal = "FX_Unbox_Reveal",
		},
		FxTopAttachments = { "Top", "Contact" }, -- L-246 : Attachments posés au point touché (les autres restent au pied)
		FxEmit = 12, -- V0 : particules d'un émetteur sans attribut EmitCount
		FxLife = 2, -- V0 : s, effet sans attribut Duration
		OddsBoard = "BB_UnboxOdds", -- L-246 : Odds, Rarity, Upgrade (absent : billboard du code, mêmes noms)
		OddsBelowTop = 0.8, -- V0 : le billboard s'accroche à cette distance sous le haut du colis ou de la silhouette
		MarkBoard = "BB_UnboxMark", -- L-246 : Mark (« ? » puis « ! »)
		MarkStart = "?",
		MarkImpact = "!",

		-- a523 (L-462, Features.UnboxHitLuck / UnboxHitLuckDev ; Clément 26/11, paquet H idée 1) : la chance qui monte
		-- pendant les coups d'un colis de rayon. Le serveur tire Hits gains d'avance (Shared/UnboxPlan.hitsDraw), après
		-- l'objet (a526 : visuel, le tirage garde la chance de base, Cantin 28/11) : chaque gain vaut Step × la chance tirée (la base) × le niveau de série (1 à StreakMax : « x2 STREAK »),
		-- ou SuperGain × la base pour « SUPER LUCK! » ; le total des gains reste sous MaxBonus × la base ; le compteur
		-- finit sur base × (1 + total), affichage seulement (l'objet est tiré avec la base). Le client répartit les Hits gains sur les Impacts
		-- de la scène avant le coup final (plusieurs gains sur un Impact s'il y en a moins). Valeurs : V0 proposé (a523, 28/11).
		HitLuck = {
			Hits = 6, -- V0 : nombre de gains tirés (à peu près les Impacts d'un colis Rare avant la masse)
			Step = 0.2, -- V0 (exemple de la fiche, « +0.2 LUCK ») : gain d'un coup, en part de la base
			StreakChance = 0.35, -- V0 : chance qu'un coup prolonge la série (niveau + 1), sinon retour au niveau 1
			StreakMax = 3, -- V0 : « x3 STREAK » au plus
			SuperChance = 0.04, -- V0 : chance d'un « SUPER LUCK! » à chaque coup (un seul par ouverture)
			SuperGain = 2, -- V0 (fiche : « +2.0 ») : gain du « SUPER LUCK! », en part de la base
			MaxBonus = 3, -- V0 : total des gains ≤ 3 × la base (chance finale ≤ 4 × la base)
			-- L-537 (Clément 28/11) : les gains ne se montrent que dans le compteur (LuckPop, plus haut) ; plus de
			-- BB_UnboxLuckGain (« +0.2 LUCK », « x2 STREAK », « SUPER LUCK! »), de FX_Unbox_SuperLuck ni de son à part.
		},
	},

	-- Bug de Cantin du 28/11 (Features.RevealSpotOutside / RevealSpotOutsideDev ; server/Services/Reveal/Spot) :
	-- l'ouverture d'un colis offert (récompenses, roue) ou de la caisse exclusive se joue devant le perso (le colis à
	-- environ 8,5 studs devant lui, RevealController.frameOf puis Reveal/Unbox.place). Réclamée dans le gros cadeau
	-- (pièce RewardsZone de ENV_Hub_FreeGift), elle se jouait DANS son modèle, invisible. Avant l'ouverture, le serveur
	-- regarde la bande devant le perso ; si elle touche le modèle d'une zone RewardsZone ou une pièce qui bloque, il
	-- pose le perso sur un sol libre hors du modèle (devant le cadeau, selon son orientation, puis vers le perso, puis
	-- les autres côtés), tourné vers l'extérieur. Valeurs : V0 proposé (28/11).
	RevealSpot = {
		Gap = 3, -- V0 : studs entre le bord du modèle du cadeau et le perso posé dehors
		Ahead = 13, -- V0 : longueur (studs) de la bande libre devant le perso (colis à ~8,5 studs, objet grossi compris)
		Width = 9, -- V0 : largeur (studs) de la bande (le perso se met à côté du colis, StandSide / StandFaceGap)
		Height = 7, -- V0 : hauteur (studs) de la bande, au-dessus du sol
		Lift = 0.5, -- V0 : la bande commence à cette hauteur au-dessus du sol (le sol lui-même ne la bouche pas)
		FloorProbe = 10, -- V0 : le sol est cherché jusqu'à cette distance au-dessus et au-dessous du point essayé
		FloorMinNormalY = 0.7, -- V0 : pente la plus forte acceptée comme sol
		MaxShift = 25, -- V0 : déplacement le plus long du perso (sous AntiCheat.TeleportDistance, 30 studs)
		AllowSeconds = 1, -- V0 : AntiCheatService.Allow autour du déplacement
	},
}

-- Décision de Cantin (09/12, V0 validée ; Features.UnboxRollOdds / UnboxRollOddsDev ; Reveal/Unbox, Shared/UnboxPlan
-- .rollRise) : « 1 IN N » de chaque objet du défilement d'objets (New.ItemRoll), au format de la carte de révélation
-- (UnboxPlan.oddsText). Texte de Clément : BB_UnboxOdds.RollOdds (Contract/UI, facultatif) ; absent : un texte V0 du
-- code, posé dans BB_UnboxOdds à la place d'Odds (caché pendant le défilement), à Size fois sa hauteur. Valeurs V0.
Unbox.RollOdds = {
	Label = "RollOdds", -- nom de l'élément dans BB_UnboxOdds (Contract/UI)
	Size = 0.8, -- V0 : hauteur du texte V0, en part de celle d'Odds (« petit texte »), centré sur sa place
	-- L-755 point 1 (Clément 11/12, validé par Cantin le 11/12 ; Features.UnboxOddsCountUp / UnboxOddsCountUpDev ;
	-- Shared/UnboxPlan.countAnchors et countAt) : le « 1 IN N » monte en continu, de la cote de l'objet le plus courant
	-- du défilement à la cote exacte de l'objet gagné (atteinte à son apparition), sur l'échelle de Formulas.UnboxOdds
	-- (entier sous 100, 2 chiffres significatifs au-delà ; écrit « 1.2K », « 60K », « 1.5M »… comme la carte).
	CountUp = {
		-- V0 proposé (Cantin, 11/12) : forme de la montée dans le temps du défilement, en échelle logarithmique (chaque
		-- chiffre de plus compte autant) : 1 − (1 − u)^Ease. 1 = régulière ; 2 = rapide au début puis de plus en plus
		-- lente vers la cote gagnée ; plus grand = ralentit plus tôt. Deux objets qui se suivent gardent toujours deux
		-- cotes différentes (un cran de l'échelle au moins), tant que l'échelle en a assez sous la cote gagnée.
		Ease = 2,
	},
}

-- L-706 (VFX-005, essai 4 du LAB validé par Clément le 10/12 ; Features.UnboxRevealGrow / UnboxRevealGrowDev ;
-- Controllers/Reveal/RevealGrow et GrowPlan) : la révélation « façon œuf » après l'ouverture du colis. Valeurs du chef VFX
-- (docs/claude/vfx/revelation-VFX-005.md, qui fait foi), sauf celles marquées V0. Tout est décoratif et local : le poids
-- et la rareté montrés sont ceux que le serveur a envoyés (RevealStarted).
Unbox.RevealVfx = {
	-- Effets de Clément (ReplicatedStorage/Assets/FX, tous facultatifs : absent = rien).
	Fx = {
		Ambient = "FX_Unbox_Ambient", -- continu : Rate = RateBase × rythme (AmbientRhythm)
		TierColumn = "FX_Unbox_TierColumn", -- chaque montée de la rareté montrée, avec FX_Unbox_Tier
		RevealColumn = "FX_Unbox_RevealColumn", -- marqueur Reveal, avec FX_Unbox_Reveal
		WeightStep = "FX_Unbox_WeightStep", -- étapes paires du poids
		WeightFlash = "FX_Unbox_WeightFlash", -- étapes impaires du poids, et chaque palier (bam)
		WeightMilestone = "FX_Unbox_WeightMilestone", -- bam des paliers 100 et 1 000 kg, avec WeightFlash
		SideColumns = "FX_Unbox_SideColumns", -- accent des dernières étapes
		SizeClass = "FX_Unbox_SizeClass", -- marqueur Top : la classe de taille
		RadialGlow = "FX_Unbox_RadialGlow", -- halo or derrière l'objet, de la 1re étape à la classe de taille
	},
	AmbientRhythm = { Odds = 0.5, Tier = 0.8, Reveal = 1.4, SizeClass = 2, Land = 0 },
	StepBurst = 0.45, -- durée d'une rafale du compteur (s)
	-- V0 (essai 4 : 7 étapes entre Grow et Top, une toutes les 0,87 s ; sans marqueur Step dans Grow<Classe>, les étapes
	-- sont réparties également) : au plus Steps étapes, et au moins StepGap s entre deux (la durée d'un ressort), au moins 1.
	Steps = 7,
	StepGap = 0.85,
	-- L-759, V0 proposé (Cantin, 11/12) : durée de Grow à Top (s) par classe de taille quand la révélation joue sans
	-- animation Grow<Classe> (jamais faite, L-520). Le repli de Config/Reveal.Fallback.GrowTime (0,8 / 1,6 / 2,4 s) ne
	-- laissait qu'1 ou 2 étapes (ni paliers, ni ressorts visibles). Ici 3, 4 et 6 étapes (essai 4 : 7 en 6,1 s) ; la
	-- croissance de l'objet s'étire d'autant. Gardé sous le budget de la fin de scène (Config/Reveal.MaxSeconds −
	-- Fallback.OpenEnd, avec LandHold ; Colossal aussi sous celui de Small + ServerMargin, plafond d'un colis offert).
	GrowWindow = { Small = 2.6, Large = 3.5, Colossal = 5.2 },
	-- V0 (essai 4 : le compteur part de 1 kg à la révélation) : poids montré au Reveal, puis monté par étapes jusqu'au poids
	-- du serveur (le poids lui-même s'il est plus léger).
	StartWeight = 1,
	-- Ressort de l'objet : { s depuis l'étape, écart hauteur/largeur } ; hauteur gardée, largeur / (1 + écart).
	Spring = {
		{ 0, 0 }, { 0.03, 0.10 }, { 0.07, 0.16 }, { 0.13, 0.19 }, { 0.20, 0.23 }, { 0.27, 0.22 }, { 0.33, 0.16 }, { 0.40, 0.06 },
		{ 0.45, 0 }, { 0.50, -0.09 }, { 0.57, -0.14 }, { 0.60, -0.15 }, { 0.65, -0.11 }, { 0.70, -0.04 }, { 0.77, -0.02 }, { 0.85, 0 },
	},
	WeightSpring = { { 0, 1 }, { 1 / 24, 1.25 }, { 0.23, 1 }, { 0.54, 1.10 }, { 0.83, 1 } }, -- attaque linéaire, puis cosinus
	-- Paliers 99 → 100 et 999 → 1 000 (seulement si la montée les franchit). Amp : fraction de la hauteur de l'écran.
	Milestones = {
		{ At = 100, Hold = 0.25, Hz = 9, Amp = 0.022, Crush = 2 / 24, CrushY = 0.05, CrushX = 0.03, Freeze = 1 / 24, Show = 0.17 },
		{ At = 1000, Hold = 0.375, Hz = 7, Amp = 0.028, Crush = 3 / 24, CrushY = 0.09, CrushX = 0.06, Freeze = 2 / 24, Show = 0.25 },
	},
	-- Couleurs en hexadécimal (Color3.fromHex côté client).
	-- Couleurs de la ligne du poids (BB_Reveal.Weight : son UIGradient, haut / milieu / bas ; sans UIGradient, le texte prend
	-- le milieu) à partir de From kg ; Pulse : la ligne gonfle de tant au changement de couleur, sur PulseTime s (v4).
	WeightColors = {
		{ From = 0, Top = "F6F1FF", Mid = "E9EAFB", Bottom = "E0E4F8", Pulse = 0 },
		{ From = 10, Top = "CDFFB1", Mid = "B8FB9B", Bottom = "9EF888", Pulse = 0 },
		{ From = 100, Top = "F6F396", Mid = "F8EA80", Bottom = "F3E16C", Pulse = 0.31 },
		{ From = 250, Top = "FFD098", Mid = "F4B474", Bottom = "E99750", Pulse = 0.27 },
		{ From = 1000, Top = "F59E86", Mid = "F38270", Bottom = "F2625E", Pulse = 0.35 },
		{ From = 2500, Top = "F993DF", Mid = "F874D1", Bottom = "FB56C3", Pulse = 0.43 },
	},
	PulseTime = 0.3, -- s (v4 : impulsion de 0,3 s)
	PulseOverSpring = 0.23, -- s : une étape qui change de couleur saute l'attaque de son ressort (essai 4)
	Halo = { Width = 1.9, Color = "FFD25A", Base = 0.35, Pulse = 0.30, PulseTime = 0.5, FadeIn = 0.3, Max = 0.97 },
	SideColumnsAfter = 0.46, -- s après le bam de 1 000 kg (ou la 5e étape sans palier)
	SideColumnsStep = 5,
	LastAccent = { After = 0.24, Color = "DF69FF", Core = "FFD6F5", Bolts = 2 },
	SizeClass = { RarityScale = 0.78, RarityTime = 0.15 },
	CoreWhite = 0.7, -- cœur d'une colonne RarityColor : la couleur mêlée à 70 % de blanc
	ColumnHold = 1 / 30, -- s : la colonne reste pleine, puis s'efface en FadeTime
	RefCameraDistance = 6.77, -- studs : distance caméra-objet pour laquelle les effets sont réglés
	ScaleStep = 0.02, -- V0 : écart relatif d'échelle des effets sous lequel ils ne sont pas re-dimensionnés (téléphone)
	BoardScale = "RevealGrowScale", -- UIScale posé par le code sur Weight ou Rarity de BB_Reveal s'ils n'en ont pas
	SizeLabel = "SizeClass", -- élément facultatif de BB_Reveal (Contract/UI) : le mot de la classe de taille
}

-- L-768 (VFX-005, essai 4 validé par Clément le 10/12 ; Features.UnboxCamera / UnboxCameraDev ; Reveal/UnboxCinema ;
-- fiche docs/claude/vfx/camera-eclairs-VFX-005.md) : la mise en scène de l'ouverture chez l'ouvreur seul : rapprochement
-- sous un halo blanc, orbite autour de l'objet, taille de l'objet à l'écran qui pulse à chaque étape du poids, barres
-- noires, flashs d'écran teintés, secousses aux coups, assombrissement. Toutes les valeurs sont les V0 de la fiche (essai 4).
-- Temps en s ; Screen = hauteur de l'objet à l'écran (part de la hauteur de l'écran) ; amplitudes en part de la hauteur.
Unbox.Cinema = {
	Camera = {
		Fov = 70, -- champ de vision de référence du cadrage (le zoom de l'ouverture s'y ajoute, il n'est pas compensé)
		-- Rapprochement : After s après Burst, en Time s (Cubic InOut), fini au plus tard au début du défilement ; si le
		-- défilement arrive plus tôt (New.BurstHold), After et Time sont raccourcis, jamais sous MinTime (le halo le cache).
		PushIn = { After = 0.25, Time = 1.1, MinTime = 0.35, AfterShare = 0.3 },
		Elevation = { Start = 14, End = 26 }, -- degrés ; Sine InOut de la 1re étape du poids jusqu'à Top
		-- Vitesse d'orbite (°/s, sens inverse des aiguilles vu de dessus), rampes linéaires : défilement RollFrom → RollTo
		-- en RollRamp ; révélation → RevealTo en RevealRamp ; Top → TopTo en TopRamp.
		Orbit = { RollFrom = 15, RollTo = 25, RollRamp = 2.8, RevealTo = 22, RevealRamp = 1.5, TopTo = 13, TopRamp = 0.55 },
		-- Magasin étroit (un mur à moins de TightShare × la distance voulue, sondé au début du défilement) : balayage
		-- borné à ±OrbitMaxDeg autour du cap de départ (aller-retour en douceur). À l'air libre : pas de borne.
		OrbitMaxDeg = 70,
		TightShare = 0.7,
		TightProbes = 12,
		Distance = { Min = 4, Max = 60 }, -- studs (distance = hauteur de l'objet / (2 · tan(Fov/2) · Screen))
		-- L-843 (UnboxCinemaV2) : ces Screen sont repris tels quels par la V2 (V0, à remesurer par le chef VFX).
		Screen = {
			RollStart = 0.098, Odds = 0.088, OddsAt = 0.6, RollEnd = 0.070, RollEndTime = 2.2,
			Reveal = 0.068, PopDip = 0.048, PopDipFrom = 0.13, PopDipTo = 0.30, PopBack = 0.084, PopBackAt = 0.70,
			Settle = 0.096, SettleAt = 1.30,
			StepRest = { 0.103, 0.133, 0.161, 0.180, 0.201, 0.212 }, -- niveau avant chaque étape du poids
			StepPeak = 1.22, StepPeakAt = 0.27, StepBack = 0.6, -- pic à chaque étape (× le niveau), puis retour
			Top = 0.24, TopSettle = 0.203, TopSettleTime = 0.37, Hold = 0.200, HoldAt = 0.8,
		},
		-- Point visé au-dessus de l'objet (place du texte) : part de la hauteur de l'écran.
		AimAbove = { Odds = 0.075, OddsTime = 0.6, Late = 0.117, LateTime = 0.78, Reveal = 0.14, RevealFrom = 0.73, RevealTo = 1.73 },
	},
	-- Barres noires : épaisseur (part de la hauteur), entrée à Burst en In s (Quad Out), sortie à Land en Out s, largeur
	-- Wide × l'écran (le roulis ne montre pas leurs bouts). Bump : Amount (épaississement), Time (s).
	Bars = {
		Top = 0.082,
		Bottom = 0.085,
		In = 0.25,
		Out = 0.57,
		Wide = 1.2,
		Bump = {
			Tier = { Amount = 0.011, Time = 0.4 },
			Reveal = { Amount = 0.019, Time = 0.6 },
			Step = { Amount = 0.010, Time = 0.33 },
			Top = { Amount = 0.016, Time = 0.6 },
		},
	},
	-- Flashs plein écran : Alpha (opacité), Tint (nil : couleur de la rareté ou de la ligne du poids), Fall (descente, s) ; la
	-- teinte est mêlée à White de blanc ; tenue Hold s (TopHold à Top) ; au plus PerSecond flashs par seconde (au-delà,
	-- opacité / 2) ; jamais au-dessus de Max.
	Flash = {
		Burst = { Alpha = 0.15, Tint = "F4FFE1", Fall = 0.6 },
		Tier = { Alpha = 0.36, Fall = 0.2 },
		Reveal = { Alpha = 0.5, Tint = "FFD75A", Fall = 0.35 },
		Step = { Alpha = 0.29, Fall = 0.17 },
		Side = { Alpha = 0.12, Tint = "F38270", Fall = 0.22 },
		Accent = { Alpha = 0.14, Tint = "F874D1", Fall = 0.30 },
		Top = { Alpha = 0.42, Tint = "FFE36A", Fall = 0.45 },
		Hold = 0.04, TopHold = 0.08, White = 0.5, PerSecond = 3, Max = 0.5,
	},
	-- Secousses : décalage de la caméra en parallèle (aucune rotation), carré à Hz, amplitude qui décroît à zéro ;
	-- Time (s), Amp (amplitude verticale, part de la hauteur), Roll (roulis des barres seules, °) ; l'horizontale = Across
	-- × la verticale.
	Shake = {
		Hz = 12,
		Across = 0.5,
		Tier = { Time = 0.25, Amp = 0.042, Roll = 0.6 },
		Reveal = { Time = 0.28, Amp = 0.052, Roll = 0.7 },
		Step = { Time = 0.18, Amp = 0.022, Roll = 0.35 },
		Top = { Time = 0.28, Amp = 0.044, Roll = 0.7 },
	},
	-- Assombrissement (ColorCorrectionEffect local sous la caméra) : niveau 0 à 1 (Odds = le plus sombre), monté en
	-- OddsTime ; Brightness et teinte au niveau Odds ; rendu d'un coup à Top. Late : aux deux tiers de la croissance.
	Dim = { Odds = 0.44, OddsTime = 0.75, Reveal = 0.38, Grow = 0.40, GrowAfter = 0.2, Late = 0.35, LateShare = 2 / 3,
		Brightness = -0.12, Tint = "D6DCFF" },
	-- Halo blanc à Burst (cache le rapprochement) : opacité Max en In s, tenu, effacé en Out s à la fin du rapprochement ;
	-- diamètre Size × la hauteur de l'écran ; Rings anneaux empilés (dégradé radial).
	Halo = { Color = "F4FFE1", Max = 0.9, In = 0.5, Out = 0.12, Size = 0.9, Rings = 12 },
	-- Téléphone (PreferredInput tactile) : secousses, flashs, roulis et orbite adoucis (facteurs).
	Phone = { Shake = 0.5, Flash = 0.6, Roll = 0.5, Orbit = 0.7 },
	-- « Réduire les mouvements » (Settings.VfxReduced ou GuiService.ReducedMotionEnabled) : la caméra ne bouge pas (ni
	-- rapprochement, ni orbite, ni pulsation, ni secousse), barres fixes, flashs et halo à ReducedFlash au plus.
	ReducedFlash = 0.15,
	-- Écrans : éléments facultatifs de UI_Unbox (Contract/UI) ; absents : dessinés par le code dans FallbackScreen, juste
	-- au-dessus de UI_Unbox (DisplayOrder + 1, sinon FallbackOrder).
	Ui = { Screen = "UI_Unbox", Flash = "Flash", BarTop = "BarTop", BarBottom = "BarBottom", FallbackScreen = "UnboxCinema", FallbackOrder = 20 },
	HotCheck = 0.5, -- s : l'interrupteur est relu tant que la scène joue (coupé à chaud : tout est retiré, caméra d'avant)
	-- Garde-fou : l'ouvreur à plus de TeleportCut studs (+ 2 × la largeur finale de l'objet) du colis avant Land
	-- (téléporté) : la cinématique finit, caméra rendue.
	TeleportCut = 40,
	-- L-843 point 1 (retours PROD de Clément du 12/12 : caméra trop loin, objet qui bouge de gauche à droite, sphères ;
	-- Features.UnboxCinemaV2 / UnboxCinemaV2Dev, lu au début de chaque ouverture). Ce qui change, le reste de Cinema est
	-- gardé (Screen compris). Toutes les valeurs : V0 chef code, à caler avec Clément.
	V2 = {
		-- Distance caméra-centre visé (studs) : jamais au-delà de Max (60 en V1).
		Distance = { Min = 4, Max = 18 },
		-- Part de la hauteur de l'écran au-delà de laquelle la caméra recule (caisse qui grandit, gros objet), bornée à Max.
		ScreenMax = 0.5,
		-- Caisse cadrée tant qu'elle vit (avant l'éclatement) : Screen = sa hauteur à l'écran à sa taille de départ (elle
		-- grandit ensuite à l'écran, jusqu'à ScreenMax) ; cadrage pris en In s (Cubic InOut) dès le début de l'ouverture ;
		-- caméra côté allée (où sort l'objet). À l'éclatement, passage de la caisse à l'objet en PushIn (After, Time).
		Crate = { Screen = 0.25, In = 0.8 },
		-- Orbite : un seul sens, au plus OrbitMax ° au total (approche en douceur, jamais de retour) ; magasin étroit
		-- (Camera.TightShare) : pas d'orbite du tout. L'objet ne tourne plus sur lui-même pendant la mise en scène.
		OrbitMax = 40,
		-- Secousses verticales seules, en sinus (Hz), plus courtes que la V1 (Shake) ; mêmes amplitudes.
		Shake = {
			Hz = 10,
			Tier = { Time = 0.15, Amp = 0.042, Roll = 0.6 },
			Reveal = { Time = 0.17, Amp = 0.052, Roll = 0.7 },
			Step = { Time = 0.11, Amp = 0.022, Roll = 0.35 },
			Top = { Time = 0.17, Amp = 0.044, Roll = 0.7 },
		},
		-- Plus de halo à disques à l'éclatement : un flash plein écran (Flash, tenu BurstHold s ; borné à Flash.Max).
		BurstFlash = { Alpha = 0.5, Tint = "F4FFE1", Fall = 0.45 },
		BurstHold = 0.12,
	},
}

-- L-789 (retour de Clément du 12/12 sur L-781, accord de Cantin ; Features.RevealOnCrate / RevealOnCrateDev ; Shared/
-- UnboxPlan.crate*, Reveal/Unbox, RevealController) : c'est la caisse qui grandit, pas l'objet. Avec la séquence de L-725
-- (Unbox_Open) et la révélation de L-706, la montée du poids par étapes (ressort, paliers, éclairs, halo, flashs et
-- secousses de L-768) se joue sur le colis pendant sa croissance, avant l'éclatement ; son texte (poids, classe de taille,
-- « 1 IN X ») est sur BB_RevealCrate posé sur le colis (la luck reste sur BB_UnboxOdds) ; le colis blanchit en montant.
-- Puis l'éclatement, le défilement et la révélation d'avant ; l'objet révélé passe à sa taille finale en ItemGrow s, sans
-- étapes. Toutes les valeurs sont V0 (Clément n'en a pas donné). Temps en s.
Unbox.Crate = {
	-- Taille : hauteur visée du colis = plus grand côté de l'objet à sa taille finale × Ratio, jamais sous sa hauteur sur
	-- le rayon (×1) ni au-dessus de MaxScale × cette hauteur.
	Ratio = 1.0, -- V0 (comme New.BoxFit.Ratio, L-601)
	MaxScale = 3, -- V0 : un colis de 3 studs monte au plus à 9 studs (plafond d'un magasin)
	-- Tout petit objet (plus grand côté final sous TinySide studs) : la montée est coupée à Cut s, sans tenue de fin.
	TinySide = 1.5, -- V0
	Cut = 0.9, -- V0 : 1 étape du poids
	-- Durée de la montée = Min + (Max − Min) × (Mix.Weight × w + Mix.Size × s + Mix.Rarity × r), chaque part de 0 à 1 :
	-- w = log10(poids) / log10(HeavyKg) ; s = (taille visée sans plafond − 1) / (MaxScale − 1) ; r = rang de la rareté
	-- (Commun 0, la plus haute 1). Une étape du poids toutes les RevealVfx.StepGap s (0,85).
	Min = 1.7, -- V0 : 2 étapes
	Max = 6.0, -- V0 : 7 étapes (essai 4 : 6,1 s)
	HeavyKg = 1000, -- V0
	Mix = { Weight = 0.4, Size = 0.3, Rarity = 0.3 }, -- V0
	-- Tenue de fin : la classe de taille (« COLOSSAL! ») reste TopHold s sur le colis avant l'éclatement ; sans classe de
	-- taille, PlainHold s.
	TopHold = 0.6, -- V0
	PlainHold = 0.25, -- V0
	ItemGrow = 0.4, -- V0 : de la taille de révélation à la taille finale (Config/Reveal.Fallback.GrowTime d'avant)
	-- Billboard du texte sur le colis (Contract/UI, facultatif ; absent : une copie de BB_Reveal, sinon le billboard du
	-- code, lignes de l'objet cachées), BoardLift studs au-dessus du haut du colis (BB_UnboxOdds reste dessous).
	Board = "BB_RevealCrate",
	BoardLift = 2.5, -- V0
	-- Blanchiment (Highlight local sur le colis, ni contour ni LowEnd) : opacité = Base × avancement de la montée + Pulse
	-- à chaque étape du poids (effacé en PulseTime s), au plus Max.
	White = { Color = "FFFFFF", Base = 0.45, Pulse = 0.35, PulseTime = 0.35, Max = 0.85 }, -- V0
}

-- L-1057 (Clément 26/12 : « un cran plus haut par rareté ») : le son de la révélation, dans Assets/Sounds, sur le repère Prize du film
-- V29 (ShelfOpen/CinemaV29Scene). Vitesse du son × Step ^ (Order de la rareté − 1) : Commun tel quel, Secret 6 crans plus haut.
Unbox.RevealSound = {
	Name = "Unbox_Reveal",
	Step = 2 ^ (1 / 12), -- V0 : un demi-ton par rareté, comme les pièces de la boutique (ShopBuild.PitchStep)
}

export type Unbox = typeof(Unbox)

return DeepFreeze(Unbox)
