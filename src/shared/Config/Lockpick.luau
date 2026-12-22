--!strict
-- Crochetage du cadenas (L-604, idée de Clément du 03/12 ; Features.Lockpick / LockpickDev). Lu par Shared/Lockpick
-- (la règle, pure), LockpickService (serveur : il tire les zones et juge chaque appui) et LockpickController (client :
-- invite, roue, touche E et bouton à l'écran). Le « cadenas » est l'antivol d'un objet posé au sol de SA boutique
-- (UnboxService, ShelfOpen.AntiTheft) : invite « Pick Lock » sur cet objet tant que son antivol court.
--
-- Une partie : Steps appuis. Une aiguille tourne sur la roue (un tour en TurnSeconds[étape] s) ; une zone de
-- WindowDegrees degrés est posée devant elle ; appuyer sur E (ou le bouton) quand l'aiguille est dans la zone. Réussi :
-- étape suivante, nouvelle zone, aiguille plus rapide ; raté (hors de la zone, ou aucun appui en MaxTurns tours) : la
-- partie s'arrête. Toutes les étapes réussies : le cadenas est crocheté, et Effect s'applique.
--
-- Toutes les valeurs sont des V0 proposés (agent L-604, 05/12), absentes du doc.

local DeepFreeze = require(script.Parent.DeepFreeze)

-- Effet d'une partie gagnée (décision de Clément, qui prime ; Cantin, 05/12 : « ça décrocherait le cadenas ») :
-- "Unlock" : le cadenas saute, l'antivol de l'objet est levé tout de suite (UnboxService.SkipWait de tout le temps
--            restant : « UNLOCKED! », l'objet devient prenable comme à la fin de son attente) ;
-- "None"   : aucun effet de jeu (le petit jeu seul).
-- QUESTION OUVERTE pour Clément : « ça améliorerait la chance d'avoir un bon item ». L'objet sous antivol est déjà tiré :
-- sur quel tirage porterait ce bonus (le prochain colis ouvert ?) ? Rien de codé ; Features.UnboxHitLuck n'est pas touché.
export type Effect = "None" | "Unlock"

-- L-604, crochetage pendant l'ouverture d'un colis (OnOpen, plus bas) : façon d'ajouter son bonus à la luck de l'ouverture.
export type CombineMode = "Add" | "Multiply"

local Lockpick = {
	Steps = 3, -- V0 : appuis réussis pour crocheter (au plus 10 : borne du remote LockpickPress)
	TurnSeconds = { 1.6, 1.35, 1.1 }, -- V0 : durée d'un tour de l'aiguille à chaque étape (la dernière valeur au-delà)
	WindowDegrees = 46, -- V0 : largeur de la zone dessinée (degrés) ; l'arc de Clément (UI_Lockpick.Dial.Zone) a cette largeur
	GraceDegrees = 6, -- V0 : marge comptée en plus de chaque côté de la zone (jamais dessinée)
	LeadIn = 0.8, -- V0 : s avant que l'aiguille parte, au début de la partie
	MinAheadDegrees = 120, -- V0 : la zone tombe au moins à cet angle devant l'aiguille (le temps de la voir)…
	MaxAheadDegrees = 270, -- … et au plus à celui-ci
	MaxTurns = 4, -- V0 : tours sans appui avant l'échec (« Too slow! »)
	MaxLag = 0.3, -- V0 : s ; l'heure d'appui que le client annonce est bornée à [réception − MaxLag, réception]
	MaxAttempts = 3, -- Cantin 05/12 : parties par objet et par antivol (en mémoire du serveur, pas sauvegardé)
	Cooldown = 1, -- V0 : s entre la fin d'une partie et la suivante (moins que ResultHold : l'invite revient après)
	Effect = "Unlock" :: Effect, -- décision de Clément (Cantin, 05/12), voir plus haut
	PromptKey = "F", -- V0 : touche de l'invite « Pick Lock » (E reste à « Take » / « Open Now » et à l'appui de la roue)
	PromptText = "Pick Lock", -- V0
	ResultHold = 1.2, -- V0 : s pendant lesquelles le résultat reste à l'écran avant que la roue se ferme

	-- V0 Cantin 07/12 : crochetage PENDANT l'ouverture d'un colis de rayon de magasin PNJ (Features.LockpickOnOpen /
	-- LockpickOnOpenDev ; décision de Clément du 07/12 : « lors de l'ouverture du colis pour avoir plus de chance lors de
	-- l'ouverture, pas après avoir l'item »). Allumé, il remplace le crochetage de l'objet sous antivol (tout ce qui est
	-- au-dessus), coupé. Lu par Shared/Lockpick (OpenSteps, OpenBonus, OpenLuck, OpenSettings : la règle), Reveal/OpenPick
	-- (serveur : il tire chaque test et juge chaque appui), StoreHeistService (l'objet est tiré APRÈS la série, avec la
	-- luck finale) et LockpickController (client : la roue, la même que plus haut).
	-- La série : au plus OpenSteps tests à la suite (le nombre de réussites qui atteint LuckMax : 4). Un test = une aiguille
	-- qui tourne et une zone posée devant elle, comme plus haut. Test réussi : + LuckStep, puis le test suivant, plus dur
	-- (TurnSeconds et WindowDegrees de son rang). Test raté (hors de la zone, ou aucun appui en MaxTurns tours) : la série
	-- s'arrête, ce qui est gagné reste.
	OnOpen = {
		-- Cantin 07/12 (« +1,5 à chaque réussite », « jusqu'à +6x, additionné pas multiplié ») : bonus du crochetage après n
		-- tests réussis = LuckStep × n, au plus LuckMax (+1,5 ; +3 ; +4,5 ; +6).
		LuckStep = 1.5,
		LuckMax = 6,
		-- Luck P3 additive (validation finale de Cantin, 18/12 nuit : « chaque réussite au crochetage ajoute 1 point de Luck »,
		-- 4/4 = +4) : tant que Features.LuckP3 / LuckP3Dev est en vigueur, ces deux valeurs remplacent LuckStep et LuckMax
		-- (Shared/Lockpick : compteur, textes « +1 LUCK » … « +4 LUCK MAX! » ; même nombre de tests). Le tirage, lui, prend les
		-- coefficients de Config/LuckP3 (Shared/LuckP3.Lucks). Coupé : jamais lu.
		P3 = { LuckStep = 1, LuckMax = 4 },
		-- Cantin 07/12 : "Add" = luck de l'ouverture + bonus (joueur à ×1 : ×2,5 / ×4 / ×5,5 / ×7 ; joueur à ×10 : ×11,5 /
		-- ×13 / ×14,5 / ×16). "Multiply" (gardé en option, pas la règle de Cantin) = luck de l'ouverture × bonus dès la 1re
		-- réussite (×1,5 / ×3 / ×4,5 / ×6 ; sans réussite : rien ne change).
		CombineMode = "Add" :: CombineMode,
		-- L-912 (Cantin 15/12 : « si en moyenne dans la zone on gagne des millions de chances, il faut que ça augmente de 1
		-- million à 6 millions » ; « artificiellement, juste visuel ») : la VRAIE luck gagne LuckStep par réussite (au plus
		-- LuckMax), dans toutes les zones (×1 → ×7). Seul le gain MONTRÉ (textes de la roue, pop, compteur de la série) est à
		-- l'échelle de la zone, avec Features.ZoneLuckScale en mode "Add" : bonus × ZoneUnits[zone] (le bas de la plage de la
		-- zone, Config/ShelfOpen.ZoneDisplay.LuckBounds ; à garder pareil). Zone 4 : +1,5M, +3M, +4,5M, +6M ; zone 1 : +1,5 …
		-- +6. Le compteur de la série montre la luck de la base dans la zone + ce gain rond : toujours sous ou égal à la luck
		-- montrée de la vraie luck (que montre la cinématique qui suit), jamais plus belle. V0 (agent L-912, 15/12).
		ZoneUnits = { 1, 100, 10_000, 1_000_000, 100_000_000, 10_000_000_000, 1_000_000_000_000, 1e14, 1e16, 1e18, 1e20, 1e22 },
		-- V0 proposé (07/12) : « plus les tests de précision passent, plus c'est dur ». Durée d'un tour de l'aiguille au
		-- test 1, 2, 3, 4 (la dernière valeur au-delà). Avec WindowDegrees plus bas, la zone comptée (zone + GraceDegrees de
		-- chaque côté : 58°, 54°, 50°, 46°) est traversée en 0,26 s, 0,20 s, 0,15 s puis 0,11 s. L-912 (Cantin 15/12 : « une
		-- légère accélération au fur et à mesure qu'on appuie bien sur le vert ») : c'est déjà le cas, l'aiguille va environ
		-- 23 % plus vite à chaque réussite (×1,23, ×1,24, ×1,24) ; gardé, Cantin jugera en jouant.
		-- Cantin (16/12) : réglée sur les zones du niveau 1 de l'arbre (25° au 4e test, + 3° de grâce de chaque côté) pour que
		-- la zone jugée dure 0,35 s, 0,30 s, 0,25 s puis 0,20 s au niveau 1 ; plus large aux niveaux suivants, donc plus longue.
		-- Cantin (17/12, séance de tests : « il y avait une accélération au fur et à mesure qu'on appuyait, là il n'y a plus ;
		-- les 4 c'est très facile » ; « essaie l'accélération comme avant ») : le tour accélère de nouveau d'environ ×1,23 à
		-- chaque réussite, à partir du même 1er tour (2,43 s). Zone jugée au niveau 1 : 0,35 / 0,25 / 0,17 / 0,11 s ; au niveau
		-- 5 (52° à chaque test) : 0,35 / 0,29 / 0,23 / 0,19 s. Avant (16/12) : { 2.43, 2.4, 2.37, 2.33 }, presque sans accélération.
		TurnSeconds = { 2.43, 1.98, 1.6, 1.3 },
		-- Largeur de la zone dessinée (degrés) : un nombre (la même à chaque test) ou une liste par test (la dernière valeur
		-- au-delà). L-912 (Cantin 15/12 : « plus on passe de lock, plus les boutons verts ils se rétrécissent ») : V0 46°,
		-- 42°, 38°, 34°. La version grise du code redessine son arc à la largeur de chaque test ; sur l'écran de Clément, dont
		-- l'arc (UI_Lockpick.Dial.Zone) est une image de 46° (Lockpick.WindowDegrees, plus haut), un test d'une autre largeur
		-- est tracé par le code à ses couleurs (LockpickController, drawArc). Zone jugée = zone tracée + la grâce.
		WindowDegrees = { 46, 42, 38, 34 },
		-- L-941 (Cantin 16/12, lot L ; Features.LockpickSkill / LockpickSkillDev) : crochetage débloqué et amélioré dans
		-- l'arbre (tuile Box Luck, niveau sauvegardé Skill_BoxLuck). Allumé, SkillWindows[niveau] remplace WindowDegrees pour
		-- la série de ce joueur (largeurs dessinées aux 4 tests) ; niveau 0 : aucune série. Coupé : jamais lu.
		SkillWindows = {
			{ 46, 39, 32, 25 },
			{ 46, 41, 35, 30 },
			{ 46, 42, 39, 35 },
			{ 46, 44, 42, 40 },
			{ 46, 46, 46, 46 },
		},
		GraceDegrees = 3, -- marge comptée en plus de chaque côté de la zone (jamais dessinée) ; Cantin 16/12 : 6 → 3, plus dur
		LeadIn = 0.8, -- V0 : s avant que l'aiguille parte, au 1er test (le colis saute du rayon, la caméra arrive : 0,6 s)
		MinAheadDegrees = 150, -- V0 : la zone tombe au moins à cet angle devant l'aiguille (0,35 s au test le plus rapide)…
		MaxAheadDegrees = 300, -- … et au plus à celui-ci
		-- L-912 (Cantin 15/12 : « si la personne n'a pas appuyé alors que ça fait un tour complet, il a échoué, et ça s'arrête
		-- ici ») : un tour sans appui = test raté (« Too slow! »), la série s'arrête, ce qui est gagné reste. 1,6 s au 1er test
		-- (après LeadIn), 0,85 s au 4e. La zone tombe au plus à 300° + 23° devant l'aiguille : elle passe dans ce tour.
		MaxTurns = 1,
		-- L-912 (Cantin 15/12 : « l'aiguille qui bouge, ça doit faire dans le sens horaire. Et dès qu'on appuie au bon moment
		-- dans le vert, ça doit faire sens anti-horaire ») : l'aiguille part dans le sens des aiguilles d'une montre au 1er
		-- test et change de sens à chaque test réussi (test 2 : anti-horaire, test 3 : horaire…), sans saut d'angle ; la
		-- zone suivante est posée devant elle dans son nouveau sens (Shared/Lockpick.Dir). false : toujours horaire.
		Reverse = true,
		MaxLag = 0.3, -- V0 : s ; l'heure d'appui que le client annonce est bornée à [réception − MaxLag, réception]
		-- Cantin 21/12 (Features.LockpickSnap : « on appuie sur E et l'aiguille continue de partir ») : le joueur est jugé sur
		-- l'angle qu'il voyait. Coupé : ce bloc n'est jamais lu. V0 (agent, 21/12).
		Snap = {
			-- s ; remplace MaxLag : retard d'affichage du test (MaxShift au plus) + trajet de l'appui + une image. Tient un aller de
			-- 250 ms avec de la gigue. Annoncer une vieille heure ne donne rien de plus qu'appuyer au bon moment : la zone et
			-- l'aiguille sont déjà connues du client ; jamais dans le futur, jamais avant le début du test.
			MaxLag = 0.7,
			-- s ; le test suivant démarre chez le joueur quand il le reçoit (aiguille repartie de l'angle figé, sans saut) : ce
			-- décalage au plus ; au-delà, l'aiguille rejoint l'heure du serveur.
			MaxShift = 0.35,
			-- s ; un appui aussi près du départ d'un test est ignoré (double appui, rebond) : la zone n'y est jamais (elle commence
			-- à 30 % du tour, 0,39 s au test le plus rapide).
			PressGuard = 0.15,
		},
		ResultHold = 1.2, -- V0 : s pendant lesquelles le dernier résultat reste à l'écran avant que la roue se ferme
		-- Textes montrés au joueur sur la roue (anglais, L-036), V0. %s = le bonus gagné (« 1.5 », « 3 », « 4.5 », « 6 » ;
		-- L-912 : à l'échelle de la zone, « 150 », « 15K », « 1.5M »…).
		Texts = {
			HitAdd = "+%s LUCK", -- après un test réussi, mode "Add"
			HitMultiply = "×%s LUCK", -- après un test réussi, mode "Multiply"
			Max = " MAX!", -- ajouté au texte de la dernière réussite (le plafond est atteint)
			Miss = "Missed!",
			Late = "Too slow!",
			Kept = " %s kept.", -- ajouté à Miss ou Late quand un bonus est gagné (%s = le texte de la dernière réussite)
		},
		-- Sons existants d'Assets/Sounds (absents : muet), joués chez l'ouvreur seulement. V0.
		HitSound = "UI_Success", -- test réussi
		FailSound = "UI_Deny", -- test raté ou trop lent
		-- Colis de la scène à chaque test réussi : une réaction existante de Config/Unbox.New.React (« Jump » : petit saut). V0.
		HitReact = "Jump",
		-- L-932 / L-935 point 1 (Clément, 16/12 ; Features.UnboxV22Fixes / UnboxV22FixesDev ; chantier de fidélité, lot A,
		-- passe A0, F-006) : corrections fonctionnelles de l'ouverture. Coupé : rien de ce bloc n'est lu (réglages au-dessus,
		-- exactement comme avant).
		V22Fixes = {
			-- (a) Clément : « la zone à toucher ne doit jamais tomber au tout début de la course ; vers 30 à 60 % ». La zone
			-- tracée (sans la grâce) tient entière entre ces parts du tour de l'aiguille, devant elle dans son sens ; remplace
			-- MinAheadDegrees et MaxAheadDegrees (150° à 300°, soit 42 à 83 % : une zone à 300° tombait juste DERRIÈRE
			-- l'aiguille). Tour = MaxTurns (1) : un test dure au plus un tour.
			AheadShare = { 0.3, 0.6 },
			-- (d) Clément (L-935 : « grosse latence entre E et le QTE ») ; V0 (16/12) : s avant que l'aiguille parte au 1er test
			-- (0,8 coupé). La roue s'ouvre à la réception du 1er test ; 0,35 s couvre le réseau et l'arrivée de l'écran.
			LeadIn = 0.35,
			-- (e) Clément (16/12) : un test raté ou trop lent ne coupe plus rien : test suivant (sans gain), et la série finit
			-- après le dernier test (OpenSteps), puis l'ouverture se joue avec les réussites gagnées.
			-- Cantin (17/12, séance de tests : « quand quelqu'un rate le test dans le crochetage, il faut que tout s'arrête […] ça
			-- lui donne la chance qu'il a eue, mais ça arrête, il peut plus continuer ») : false, un raté ou un tour sans appui
			-- finit la série (ce qui est gagné reste), comme avant (e). Le reste de V22Fixes ne change pas.
			KeepGoing = false,
			-- (h) plafond du serveur d'une ouverture quand la cinématique v22b est allumée (UnboxPlan.serverMaxSeconds) : son
			-- film le plus long (« Grosse », mesuré par le banc cinemav22 : 24,65 s), l'attente de
			-- ses sons au départ (6 s au plus, dans le film) et une marge (V0 : 8 s).
			FilmSeconds = 24.7,
			SoundSeconds = 6,
			CapMargin = 8,
		},
	},

	-- L-745 / L-749 (Features.LockpickSkin / LockpickSkinDev ; Controllers/UI/LockpickSkin) : habillage du crochetage de
	-- Clément (UI_Lockpick, BB_UnboxLuckGain) : ombres, dégradés, cercle recoloré, textes animés, écran qui tremble.
	Skin = {
		-- Valeurs de la fiche de Clément (L-745, tirées de l'ouverture v5 validée) :
		EntryFrom = 2.4, -- entrée d'un texte : ×2,4…
		EntryHold = 1 / 60, -- … tenu une image…
		EntryTime = 0.2, -- … puis Cubic Out jusqu'à ×1 en 0,2 s
		CountTime = 0.45, -- Amount compte pendant 0,45 s, puis fait le ressort
		-- Ressort après le compte : { secondes après la fin du compte, échelle }.
		Spring = { { 0, 1.25 }, { 0.23, 1 }, { 0.54, 1.1 }, { 0.83, 1 } },
		SuperFrom = 1.7, -- SuperLuck.Label : Back Out de ×1,7 à ×1…
		SuperTime = 0.33, -- … en 0,33 s, sans l'entrée ×2,4
		FadeTime = 0.2, -- sortie : fondu de 0,2 s
		-- V0 proposé (Cantin, 11/12) : absent de la fiche et de la liaison.
		CountEase = "Linear", -- courbe du compte de Amount (« Linear » ou « CubicOut »)
		SpringEase = "SineInOut", -- courbe entre deux clés du ressort
		GainHold = 1.6, -- s entre l'apparition du pop BB_UnboxLuckGain et son fondu (le ressort finit à 1,28 s)
		GainAbove = 2.6, -- studs : le pop est posé au-dessus du compteur « ×N LUCK » (BB_UnboxOdds, 2,6 studs de haut)
		StreakFrom = 2, -- réussites d'affilée à partir desquelles le cercle passe au doré et « x2 STREAK » s'affiche
		StreakText = "x%d STREAK",
		SuperText = "SUPER LUCK!", -- toute la série réussie : cadre SuperLuck (Total = le bonus gagné, jamais le maximum)
		PressKeys = "PRESS E", -- PressButton.Label (et LabelShadow) au clavier et à la manette
		PressTouch = "TAP!", -- au tactile (UserInputService.PreferredInput = Touch)
		-- Cercle recoloré selon le résultat (Color des UIGradient de Dial.Track et Dial.Zone.Fill ; haut, bas ; hexadécimal) ; les
		-- couleurs de Clément sont remises au test suivant et à la fermeture.
		Colors = {
			Fail = { Track = { "A62B2B", "5E1212" }, Fill = { "FF7A5C", "F2262E" } },
			Streak = { Track = { "A6802B", "5E4212" }, Fill = { "FFE45C", "F4B400" } },
		},
		-- Écran qui tremble au raté (L-745) : l'ouverture du colis n'a pas de secousse de caméra ; celle de la casse de la
		-- vitrine (Config/Shatter) sert de modèle, en plus doux. Réglage CAMERA SHAKE du joueur respecté.
		Shake = { Duration = 0.25, Amplitude = 0.2, Angle = 0.8, Frequency = 18 }, -- s, studs, degrés, oscillations/s
	},
}

return DeepFreeze(Lockpick)
