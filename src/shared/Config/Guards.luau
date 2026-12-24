--!strict
-- Vigiles de magasin, réglages d'a518 (27/11, liaison L-437, L-438, L-426). Lus par GuardService et ses modules d'aide
-- Guard/Scale, Guard/DayPatrol et Guard/CatchRagdoll. Chaque bloc a son interrupteur dans Config/Features (X en PROD,
-- XDev dans le jeu DEV et TEST). Valeurs sans mention : demandées par Clément ; « V0 » : V0 proposé (Cantin, 27/11),
-- absent du doc, à régler en jeu. Unités : secondes, studs, studs/s, degrés.

local DeepFreeze = require(script.Parent.DeepFreeze)

-- L-933 (Features.GuardSightRadiusV2) et T-116 (Features.ChasePingRoundTrip) : `X` partout, `XDev` dans le jeu DEV et TEST
-- (Config/ProductIds.IsDev). Lu une fois, au chargement (serveur et client : la même réponse ; un changement par
-- ConfigService est pris au prochain serveur), comme Config/Chase. Modules absents (bancs à liste fixe) : éteint.
local switchOn: (name: string) -> boolean = (function(): (name: string) -> boolean
	local function optional(name: string): any
		local found, module = pcall(function(): any
			return script.Parent:FindFirstChild(name)
		end)
		if not found or module == nil then
			found, module = pcall(function(): any
				return (script.Parent :: any)[name]
			end)
		end
		if found and module ~= nil then
			local ok, result = pcall(require, module :: any)
			if ok and type(result) == "table" then
				return result
			end
		end
		return {}
	end
	local features, ids = optional("Features"), optional("ProductIds")
	return function(name: string): boolean
		return features[name] == true or (features[name .. "Dev"] == true and ids.IsDev == true)
	end
end)()

local Guards = {
	-- L-437 (Features.GuardScale / GuardScaleDev) : taille des vigiles en jeu.
	Scale = {
		-- Clément (27/11) : « 1,5 fois plus gros que les joueurs ». Model:ScaleTo(Size) sur le clone en jeu : un joueur R15
		-- (aucun personnage n'est mis à l'échelle dans ce jeu) vaut 1 ; Guard_Z1 à Z6 sont à environ 1 aujourd'hui.
		Size = 1.5,
		-- V0 : rayon de l'agent du chemin plafonné. La boîte d'un R15 à 1,5, bras compris, donne environ 3 studs de rayon
		-- (6 de large) ; le corps qui heurte (torse) ne fait que 3 de large. 2,5 laisse passer les allées de 5 studs.
		AgentRadiusMax = 2.5,
		Night = true, -- V0 : les vigiles de nuit aussi (false : seulement ceux des magasins)
	},

	-- L-438 (Features.GuardDayPatrol / GuardDayPatrolDev) : ronde du vigile de jour dans son magasin.
	DayPatrol = {
		Speed = 10, -- V0 : marche de la ronde (comme la ronde de nuit, Night.PatrolSpeed, et le retour)
		PauseMin = 1.5, -- V0 : pause à chaque point (Idle, tourné vers la vitrine), tirée entre ces deux bornes (s)
		PauseMax = 3,
		CheckInterval = 2, -- V0 : un vigile de ronde posé dans chaque magasin qui n'en a pas, revu à ce rythme (s)
		-- V0 : points de ronde. Facultatifs, posés par Clément dans le magasin : PointName (Attachment ou pièce), dans
		-- l'ordre des numéros. Sans eux : le GuardSpawn, puis un point devant chaque ShelfSlot, ShelfOffset studs vers le
		-- centre du volume Bounds, gardé à BoundsInset studs de ses bords, à MinSpacing studs au moins l'un de l'autre,
		-- dans l'ordre du tour du magasin.
		PointName = "GuardPatrol_%02d",
		PointMax = 20,
		ShelfOffset = 3.5,
		BoundsInset = 2,
		MinSpacing = 3,
		-- a529 (L-494) : point dans un meuble ou contre lui : place libre cherchée autour du slot, SearchStep studs plus
		-- loin à chaque tour, SearchSteps tours ; le sol et les marches (FootClearance studs au-dessus des pieds) ne
		-- comptent pas.
		SearchStep = 1.5,
		SearchSteps = 3,
		FootClearance = 1,
		LookStep = 0.6, -- V0 : à la pause, un pas de cette longueur vers la vitrine (Window), pour s'y tourner (studs)
	},

	-- Cantin (06/12, Features.GuardPatrolSmooth / GuardPatrolSmoothDev ; Guard/PatrolSmooth) : ronde de jour plus fluide.
	-- Mesuré dans les 12 magasins du DEV : 10 points par tour (≈ 212 studs), un arrêt de 1,5 à 3 s à chacun (la moitié du
	-- tour à l'arrêt), et un demi-tour (jusqu'à 165°) vers la vitrine à 4 points sur 10.
	PatrolSmooth = {
		PauseEvery = 3, -- V0 Cantin 06/12 : pause (DayPatrol.PauseMin à PauseMax) à un point sur 3, les autres passés en marchant (1 : à chacun, comme avant)
		TurnSpeed = 240, -- V0 Cantin 06/12 : pivot sur place à la pause, au plus ce nombre de degrés par seconde (165° en ≈ 0,7 s)
		ResumeTurn = 0.7, -- V0 Cantin 06/12 : les dernières secondes de la pause, il se tourne vers le point suivant (s)
	},

	-- V0 Cantin 06/12 (« reprends le déplacement des vigiles en DEV […] contourne proprement les étagères et les murs en
	-- ronde, en inspection et en poursuite » ; Features.GuardNavV2 / GuardNavV2Dev ; Guard/Nav). Passage du corps avant tout
	-- déplacement direct, détour gardé, déblocage après marche sur place. Loi de vitesse V3, portée de capture, zone safe
	-- et détection (lampe, « ? ») inchangées. Toutes les valeurs sont V0, à régler en jeu.
	Nav = {
		-- Largeur du corps : étendue à plat de ces pièces (taille du vigile comprise ; R15 à l'échelle 1,5 : torse de 3 studs,
		-- ±1,5), plus Margin ; au moins MinHalfWidth, au plus le rayon d'agent du chemin (2,5 en DEV). Les bras d'un R15 ne
		-- heurtent rien (CanCollide coupé par le Humanoid) : ils ne comptent pas.
		BodyParts = { "HumanoidRootPart", "UpperTorso", "LowerTorso", "Torso" },
		Margin = 0.3, -- V0 (studs)
		MinHalfWidth = 1, -- V0 (studs)
		Lanes = 2, -- V0 : rayons de chaque côté (en plus du centre), à ses genoux et à son centre : 10 rayons par test
		ShrinkSides = true, -- V0 : rayons de côté arrêtés une demi-largeur avant le point (joueur collé à un rayon joignable)
		-- V0 : en plus des rayons, une boîte de sa largeur balayée (Workspace:Blockcast) de ses genoux à BoxTop × la hauteur de
		-- son centre (4,5 × 1,45 ≈ 6,5 studs pour le grand vigile : haut du torse) ; elle voit les planches fines des rayons
		-- (Supérette : 2,7 et 5,3 studs du sol), qui passent entre les rayons. 0 : rayons seuls.
		BoxTop = 1.45,
		ClearHold = 0.15, -- V0 : poursuite, revenu en vue pendant un détour : ligne droite après ce temps de passage dégagé (s)
		ProgressWindow = 0.5, -- V0 : fenêtre de mesure de la marche sur place (s)
		ProgressShare = 0.25, -- V0 : bloqué s'il a parcouru moins de cette part de WalkSpeed × fenêtre
		ArriveSlack = 2.5, -- V0 : à moins de ceci du point visé, il n'est pas « censé avancer » (studs)
		RetryDelay = 1, -- V0 : au moins ce temps entre deux recalculs après blocage (s)
		ForceTime = 1.5, -- V0 : après un blocage, pas de ligne droite pendant ce temps, le chemin d'abord (s)
		FailRetry = 0.6, -- V0 : après un calcul de chemin raté, le suivant attend ce temps (s)
		-- Relevé seulement (aucun effet sur le jeu) :
		UTurnAngle = 120, -- demi-tour : le cap tourne de plus de ceci (degrés)…
		UTurnWindow = 0.15, -- … en ce temps (s), en plein détour
		PushReach = 1.5, -- poussée : bloqué avec un obstacle à moins de demi-largeur + ceci devant lui (studs)
	},

	-- L-426 (Features.GuardCatchRagdoll / GuardCatchRagdollDev) : attrapé par un vigile de magasin.
	CatchRagdoll = {
		-- V0 : le voleur part en ragdoll à l'opposé du vigile, à Speed studs/s à l'horizontale, AirTime s en l'air sur sol
		-- plat (≈ Speed × AirTime = 18 studs, puis il glisse un peu) : assez loin pour qu'un autre joueur reprenne l'objet,
		-- qui tombe là où il a été attrapé. Le coup d'avant : 40 studs/s pendant 0,15 à 0,2 s (≈ 7 studs).
		Speed = 30,
		AirTime = 0.6,
		-- V0 : relevé debout Time s après le coup (avant la fin de l'étourdissement, Balance.Guard.CatchStunDuration 2,4).
		Time = 2,
		WallMargin = 2, -- V0 : la poussée s'arrête à 2 studs d'un mur ou d'un plafond (comme la batte, Bat.RagdollWallMargin)
		-- Clément (25/11) : « le garde part de l'objet, il retourne à sa base » : à la fin de Catch, le vigile rentre à son
		-- GuardSpawn au lieu de garder l'objet tombé ; il revient si quelqu'un le reprend. false : il le garde (avant).
		GuardReturns = true,
		-- a600 (02/12, Features.CatchThrowV2 / CatchThrowV2Dev, capture de jour seulement) : V0 d'aperçu (02/12), à juger
		-- avec Clément. La projection suit la vitesse horizontale réelle du vigile au choc (AssemblyLinearVelocity de sa
		-- racine, mesurée par GuardService), rapportée à sa vitesse de poursuite de zone (Zones[zone].GuardSpeed) :
		-- ratio = vitesse ÷ GuardSpeed ; vitesse de projection = interpolation linéaire entre les points de Points (par
		-- ratio croissant), bornée au premier et au dernier ; vers le haut : AirTime s en l'air sur sol plat. La réduction
		-- devant un mur ou sous un plafond (WallMargin) reste la même. Repères visés en terrain dégagé, AirTime 0,5 s :
		-- vigile qui marche ou pousse (ratio 0,3 et moins) ≈ 9 studs en l'air ; poursuite ordinaire (ratio 1) ≈ 18 ;
		-- charge rapide (ratio 1,3 et plus, le seuil de Sprint, Chase.Sprint.FromFactor) ≈ 27,5.
		-- V2 (03/12, demande de Cantin : trajectoire basse et longue, élan du joueur gardé) : horizontale et verticale
		-- réglées à part. Points donne la portée en l'air sur sol plat (Distance, studs) : la vitesse horizontale vaut
		-- Distance ÷ AirTime, si bien que changer AirTime (la hauteur) garde la portée. AirTime 0,3 s : sommet
		-- g × AirTime² ÷ 8 ≈ 2,2 studs (gravité 196,2), contre 6,1 pour 0,5 s. Repères : ≈ 9 studs (ratio 0,3), ≈ 18
		-- (choc ordinaire), ≈ 27 (charge rapide), puis la glissade.
		-- 03/12 (Cantin : « environ 5 fois plus fort, surtout en horizontal ») : portées × 5 (45, 90, 135 studs), hauteur
		-- inchangée (AirTime 0,3) ; vitesse horizontale 150 à 450 studs/s.
		-- 06/12 (Cantin : « ragdoll met 2 fois moins fort ») : portées ÷ 2 (22,5, 45, 67,5 studs), hauteur inchangée ;
		-- vitesse horizontale 75 à 225 studs/s.
		-- Direction : celle du déplacement horizontal réel du porteur juste avant la capture (vitesse de sa racine) s'il
		-- va à RunnerMinSpeed studs/s au moins ; sinon la direction d'arrivée du vigile s'il va à GuardMinSpeed au moins ;
		-- sinon, comme avant, du vigile vers le joueur. La puissance suit toujours la vitesse du vigile au choc.
		V2 = {
			AirTime = 0.3,
			Points = {
				{ Ratio = 0.3, Distance = 22.5 },
				{ Ratio = 1, Distance = 45 },
				{ Ratio = 1.3, Distance = 67.5 },
			},
			RunnerMinSpeed = 4, -- V0 : en dessous, le porteur est « quasiment arrêté »
			GuardMinSpeed = 1, -- V0
			-- Vitesse de zone prise si GuardService n'en donne pas (studs/s réels : GuardSpeed de la zone 2).
			DefaultReference = 41.6,
			-- Bascule du torse dès le choc (rad/s, ≈ 86° en 0,5 s), autour de l'horizontale perpendiculaire à la projection :
			-- le haut du corps part vers l'avant de la projection. Les membres ne tournent pas sur eux-mêmes.
			TipSpeed = 3,
			-- Cantin (05/12, T-457) : « le ragdoll dure jusqu'au bout » : relevé quand la racine va à moins de StillSpeed
			-- studs/s à l'horizontale (glissade finie), jamais avant Time ni après MaxTime secondes après le choc.
			StillSpeed = 3, -- V0
			MaxTime = 8, -- V0
		},
	},

	-- L-602 (Features.GuardAlert / GuardAlertDev ; Guard/DayAlert) : le vigile de ronde en alerte. Clément (03/12) : « pas
	-- de valeur choisie, tout est à toi » : tout est V0 (05/12), à régler en jeu. Le cône se mesure à l'horizontale,
	-- autour de l'avant du vigile (comme la lampe de nuit, Night.DetectionConeAngle), sans mur entre eux.
	Alert = {
		Range = 35, -- V0 : portée de la lampe (studs, depuis son HumanoidRootPart)
		ConeAngle = 40, -- V0 : demi-angle du cône (degrés) ; la nuit : 45 sur 40 studs
		FillTime = 2, -- V0 : de vide à plein en ce temps, tant qu'un joueur est dans le cône (s)
		EmptyTime = 4, -- V0 : de plein à vide en ce temps, quand plus personne n'est dans le cône (s)
		ScanInterval = 0.1, -- V0 : qui est dans le magasin, qui est dans le cône, à ce rythme (s)
		RetryInterval = 1, -- V0 : jauge pleine mais poursuite refusée (plafonds, SingleChaser) : nouvel essai à ce rythme (s)
		-- V0 : un joueur en tutoriel (GuardService.GetSpeedOverride rend une vitesse pour lui) ne fait pas monter la jauge.
		IgnoreTutorial = true,
		-- Bulle : noms dans Shared/WitnessGauge (GuardBillboard, GuardHeadAttachment), lus par WitnessController.
		-- Lampe : tout ce que Clément range dans le vigile sous un objet nommé LampName (Light, Beam, ParticleEmitter :
		-- Enabled) s'allume en alerte et pendant la poursuite, s'éteint sinon. Sans lui : une SpotLight du code dans la Head
		-- (FallbackLight), aux dimensions du cône, comme la lampe de nuit du rig de remplacement.
		LampName = "AlertLamp",
		FallbackLight = true,
		FallbackBrightness = 2, -- comme la lampe de nuit
		FallbackColor = Color3.fromRGB(255, 244, 214), -- comme la lampe de nuit
	},

	-- L-616 (Features.StoreStealth / StoreStealthDev ; Cantin 05/12 : braquage sous surveillance). Valeurs d'APERÇU, à
	-- régler avec Cantin et Clément (teinte, intensité et habillage de la lampe : Clément).
	Stealth = {
		-- Grâce B (Cantin, 05/12) : à la fin de la cinématique d'ouverture, quand le joueur retrouve ses déplacements, le
		-- vigile de jour de ce magasin ne part pas parce qu'il voit ce porteur pendant ce temps ; ensuite la règle du
		-- porteur vu reprend (vu dans le magasin : poursuite ; à couvert ou sorti sans être vu : rien). Réglage d'essai.
		CarryGrace = 0, -- s ; Cantin 06/12 : 1,5 → 0,5 (« mets 0,5 seconde »), puis 0 (« le temps d'attente est trop long après avoir récupéré un item et que le vigile nous course, il faut que ce soit direct ») : poursuite dès la prise (ChaseOnTake), plus de grâce B
		-- Cantin 18/12 (Features.GuardGraceAfterFilm / …Dev ; GuardService.SetCarryGrace) : « après qu'on est sorti de
		-- l'animation du colis, environ 1,5 seconde d'invincibilité » : grâce B d'au moins FilmGrace s à la fin du film de
		-- l'ouvreur (pas repéré par un vigile qui le voit) ; sortir du magasin avec l'objet pendant ce temps fait partir le
		-- vigile tout de suite, comme d'habitude. Coupé : CarryGrace seule.
		FilmGrace = 1.5, -- s
		-- Ouverture d'un colis refusée sous la lampe d'un vigile (Cantin, 05/12) : message, au plus un par NoticeInterval s.
		OpenLitMessage = "The guard's light is on you! Hide before opening.",
		NoticeInterval = 1,
		-- Lampe du code (pas de lampe livrée) : dans le HumanoidRootPart, là d'où part la détection, vers son avant,
		-- portée Alert.Range et angle 2 × Alert.ConeAngle ; ombres pour que les rayons cachent comme ils cachent du regard.
		LampBrightness = 4,
		LampShadows = true,
		-- Image du joueur entré (StealthController, ColorCorrectionEffect sur sa caméra ; le monde ne change pas).
		Darkness = {
			Brightness = -0.18,
			Contrast = 0.2,
			Saturation = -0.35,
			TintColor = Color3.fromRGB(190, 200, 230),
			FadeIn = 1.5, -- s, à l'entrée
			FadeOut = 0.6, -- s, à la sortie, la capture ou la réapparition
		},
		-- Cantin (10/12, Features.StealthZoneDim) : facteur d'intensité de l'image assombrie par zone du magasin d'entrée (Stealth.Darkness et
		-- LightCone.Darkness : luminosité, contraste, saturation × facteur, teinte ramenée de (1 − facteur) vers le blanc ; fondus
		-- inchangés). Zone absente = 1. Zone 2 (pirate, « vraiment sombre de base ») : 0,8 = 20 % moins fort.
		DarknessByZone = { [2] = 0.8 },
	},

	-- Cantin (05/12 : « il faut que le vigile ait une vraie lampe torche lorsqu'il patrouille » ; Features.GuardFlashlight /
	-- GuardFlashlightDev ; Guard/Flashlight). Une lampe torche tenue en main droite par les vigiles de magasin (de jour)
	-- et de nuit ; le vigile de jour la garde allumée pendant toute sa ronde (plus seulement en alerte). Le faisceau du
	-- code part d'un Attachment du HumanoidRootPart posé là où se trouve la lentille quand le bras est au repos, vers
	-- l'avant du vigile (il ne balance pas avec la marche) ; la détection du vigile de jour part du même point (la lampe
	-- dit vrai). Toutes les valeurs sont V0, à régler avec Cantin et Clément.
	Flashlight = {
		-- Lampe de Clément, prise si elle est là : dans le modèle du vigile (alors laissée telle quelle), sinon dans
		-- ReplicatedStorage/Assets/Guards (copiée et soudée à la main) : une pièce ou un Model, Handle (pièce tenue, avant
		-- = −Z) et HitPoint (Attachment à la lentille), comme les autres TOOL_, plus un Attachment Grip facultatif (repère de prise,
		-- avant = −Z) si Handle est tourné autrement. Absente : la version grise ci-dessous.
		ModelName = "TOOL_Guard_Flashlight",
		Hand = "RightHand", -- R15
		-- Pièce tenue (Handle) par rapport à la main : un peu sous la paume, dépassant vers l'avant (studs, avant = −Z).
		Grip = CFrame.new(0, -0.15, -0.45), -- V0
		-- Origine du faisceau si la pose de repos du bras ne se lit pas (Motor6D ou AnimationConstraint) : repère du
		-- HumanoidRootPart (droite, haut, avant = −Z). Sinon : la lentille au repos, mesurée sur le rig (taille comprise).
		LightOffset = Vector3.new(1.5, -1, -1.1), -- V0
		-- L-1049 : un HitPoint à plus de tant de studs de toute pièce de la lampe est mal posé, donc ignoré (bout du Handle).
		LensMaxGap = 2, -- V0 (les lampes justes : 0 ; les quatre mal posées : 2,45 et plus)
		-- Version grise du code (pas de lampe livrée) : corps cylindrique sombre et lentille claire en Neon.
		BodyLength = 1.2, -- V0 (studs)
		BodyDiameter = 0.35, -- V0 (studs)
		BodyColor = Color3.fromRGB(40, 40, 46), -- V0
		LensColor = Color3.fromRGB(255, 244, 214), -- V0 : teinte de la lumière (FallbackColor, lampe de nuit)
		LensThickness = 0.08, -- V0 (studs)
		LensDiameter = 0.42, -- V0 (studs)
		-- Intensité de la SpotLight du vigile de jour : celle d'aujourd'hui (Stealth.LampBrightness, sinon
		-- Alert.FallbackBrightness) ; nuit : celle de la lampe de nuit (2).
	},

	-- V0 Cantin 05/12 (« il faut que la lumière du vigile qui patrouille soit vraiment visible, limite que ça fasse un cône
	-- de lumière pour que les gens comprennent qu'il faut pas aller dans ce cône, rend l'ambiance plus sombre » ;
	-- Features.GuardLightCone / GuardLightConeDev ; GuardLightConeController, Shared/GuardLightCone). Cône de lumière
	-- dessiné chez chaque client pour le vigile de jour en ronde, lampe allumée : il montre la zone où la jauge « ? »
	-- monte (origine DayAlert.Eye, portée Alert.Range, demi-angle Alert.ConeAngle, en 3D avec StoreStealth : lues dans
	-- Alert, jamais recopiées ici). Rien n'est décidé chez le client. Toutes les valeurs sont V0, à régler en jeu.
	LightCone = {
		-- (a) Faisceau doux : deux Beams tournés vers la caméra (halo et cœur), de la lentille à Alert.Range studs devant,
		-- larges au bout de 2 × Range × tan(ConeAngle) ; transparence de la lentille vers 1 au bout.
		LensWidth = 0.6, -- V0 : largeur à la lentille (studs)
		BeamNearTransparency = 0.8, -- V0 : halo, à la lentille
		CoreNearTransparency = 0.55, -- V0 : cœur, à la lentille
		CoreWidth = 0.35, -- V0 : largeur du cœur, en part de celle du halo
		BeamBrightness = 2, -- V0
		-- (b) Tache au sol en éventail : là où le HumanoidRootPart du joueur qui regarde, debout, serait dans le cône, coupée
		-- au premier meuble (rayons de vue vers son HumanoidRootPart et sa tête).
		Rays = 15, -- V0 : directions de l'éventail (14 tranches : 56 WedgeParts par vigile, créées une fois et recyclées)
		UpdateRate = 20, -- V0 : recalculs par seconde ; entre deux, la tache suit le vigile à chaque image
		FloorLift = 0.08, -- V0 : au-dessus du sol (studs)
		FloorThickness = 0.05, -- studs
		FloorTransparency = 0.7, -- V0 (Neon)
		DefaultRootHeight = 3, -- R15 sans personnage : HipHeight 2 + HumanoidRootPart 2 / 2 (studs au-dessus du sol)
		HeadRise = 1.5, -- R15 sans tête : tête à ce nombre de studs au-dessus du HumanoidRootPart
		MaxCameraDistance = 140, -- V0 : plus loin de la caméra, rien n'est dessiné (studs)
		-- Couleur : celle de la lampe (sa SpotLight, sinon Alert.FallbackColor), jusqu'à WarnColor quand la jauge du joueur
		-- qui regarde atteint WarnAt, puis jusqu'à AlertColor pleine ; AlertColor pendant le « ! » (Call).
		WarnAt = 0.5, -- V0
		WarnColor = Color3.fromRGB(255, 150, 40), -- V0 : orange
		AlertColor = Color3.fromRGB(255, 45, 35), -- V0 : rouge
		-- SpotLight du code du vigile de jour (Guard/DayAlert) : au lieu de Stealth.LampBrightness (4) ou de
		-- Alert.FallbackBrightness (2).
		LampBrightness = 6, -- V0
		-- Image assombrie du joueur entré (StealthController) : ces valeurs au lieu de celles de Stealth.Darkness (fondus
		-- FadeIn et FadeOut inchangés). Le monde (Lighting) n'est pas touché.
		Darkness = {
			Brightness = -0.32, -- V0 (Stealth.Darkness : -0,18)
			Contrast = 0.28, -- V0 (0,2)
			Saturation = -0.5, -- V0 (-0,35)
			TintColor = Color3.fromRGB(165, 180, 230), -- V0 (190, 200, 230)
		},
	},

	-- Cantin (05/12 : premier aperçu du vigile intelligent ; Features.GuardInspect / GuardInspectDev, avec GuardAlert et
	-- StoreStealth ; Guard/Inspect). Le vigile de ronde qui a assez aperçu un joueur puis le perd derrière un rayon avant
	-- l'alerte complète va voir sa dernière position vue, y tourne et balaie sa lampe vers l'allée, puis reprend sa
	-- ronde. Valeurs d'aperçu, jusqu'au verdict du Play.
	Inspect = {
		MinFill = 0.3, -- aperçu : jauge du joueur au moment où il le perd, au moins (0,3 = 0,6 s vu avec FillTime 2 s)
		StandOff = 3, -- aperçu : il s'arrête à ce nombre de studs avant le coin, sur la ligne qu'il voyait
		ArriveDistance = 1.5, -- aperçu : arrivé à cette distance de sa destination (studs)
		MaxGoTime = 8, -- aperçu : pas arrivé en ce temps (chemin bouché) : il regarde d'où il est (s)
		LookTime = 3, -- aperçu : durée du regard et du balayage au coin (s)
		SweepAngle = 50, -- aperçu : balayage de la lampe de part et d'autre de l'allée (degrés)
		Rest = 8, -- aperçu : pas de nouvelle inspection pendant ce temps après la fin d'une inspection (s)
		NoiseLookTime = 1.5, -- aperçu : casse de la vitrine : il se tourne vers elle sur place ce temps (s) ; 0 = jamais
		-- L-933 / L-931 (Features.GuardNoTurnOnGlass ; Guard/GlassMark) : à la casse, il ne se tourne plus ; le « ? »
		-- BB_GuardSuspicious reste ce temps au-dessus de sa tête (s). V0 = NoiseLookTime : le temps où il regardait la vitrine.
		NoiseMarkTime = 1.5,
	},

	-- L-933 (Clément 16/12, déjà L-929 point 8 : « on est vu trop vite » ; Features.GuardSightRadiusV2 / …Dev) : portée de
	-- repérage du vigile de jour. Allumé, au chargement (fin du fichier) : Alert.Range = Range (cône dessiné, lampe et
	-- détection du serveur, qui lisent tous Alert.Range) et Notice.Trot2xRange = 2 × Range (règle de Cantin du 07/12 : la zone
	-- de suivi vaut 2 × la portée). Angle du cône, jauge et vigiles de nuit (Night.DetectionRange) inchangés.
	SightRadiusV2 = {
		-- V0 : 35 → 25 studs (− 29 %). Le cône couvre au sol une surface qui suit le carré de la portée : (25 / 35)² ≈ 0,51,
		-- la moitié de la zone où l'on est repéré, sans rendre la lampe inutile (25 studs ≈ 5 personnages de long).
		Range = 25,
	},

	-- L-941 (Cantin 16/12 ; Features.GuardZoneLight / GuardZoneLightDev, lu à chaque pas par Guard/DayAlert.ZoneRange) :
	-- la lampe des vigiles de jour selon la zone de leur magasin. Portée en zone n = Alert.Range × (n − 1) / (LastZone − 1) :
	-- zone 1 sans lampe (ni faisceau, ni tache au sol, ni repérage ; lampe en main rangée, V0), puis 5, 10, 15, 20, 25 studs
	-- avec Alert.Range = 25 (GuardSightRadiusV2), 7, 14, 21, 28, 35 sinon. Zone inconnue : Alert.Range, comme avant. Le
	-- serveur pose la portée sur le vigile (attribut RangeAttribute) ; le cône dessiné la lit (GuardLightConeController) :
	-- visuel et détection, la même portée. Angle, jauge, zone de suivi (Notice.Trot2xRange) et vigiles de nuit inchangés ;
	-- l'objet pris sur le rayon fait toujours partir le vigile (ChaseOnTake), zone 1 comprise.
	ZoneLight = {
		LastZone = 6,
		RangeAttribute = "GuardLightRange",
		-- Cantin (16/12) : la zone 3 un tiers plus loin (10 → 13,3 studs avec Alert.Range = 25).
		Boost = { [3] = 4 / 3 } :: { [number]: number },
	},

	-- V0 Cantin 06/12 (« parfois, je traverse le faisceau de sa lampe sans réaction visible. Vérifie si le cône que je vois à
	-- l'écran correspond à celui que le serveur utilise, notamment quand je frôle le bord, quand je traverse en sprint ou
	-- quand le vigile tourne » ; Features.GuardConeMatch / GuardConeMatchDev, avec GuardAlert et StoreStealth ;
	-- Guard/ConeMatch, Shared/GuardLightCone). Le serveur voit ce que le joueur voit. Écarts mesurés (Alert : portée 35,
	-- demi-angle 40°, un contrôle toutes les 0,1 s plus une image, soit 0,10 à 0,117 s) :
	--   - un point par contrôle : à 32 studs/s (marche de départ) le joueur fait 3,2 à 3,7 studs entre deux contrôles, 4 à
	--     4,7 à 40 studs/s, 8 à 9,4 à 80 ; une corde du cône plus courte tombe entre deux contrôles (bord frôlé sur 1 stud :
	--     manqué 7 fois sur 10 à la marche), et une traversée entière à moins de 2,6 studs (40 studs/s) ou 5,2 studs
	--     (80 studs/s) de la lentille peut l'être aussi (largeur du cône à d studs : 1,68 × d) ;
	--   - le centre du HumanoidRootPart seul : la lumière touche l'épaule ou les pieds 1 à 2 studs avant ;
	--   - le vigile que le joueur voit est en retard (tampons de réplication et ping : 0,34 s + 2 × ping, la mesure de
	--     Chase.ClientView) : pivot de la ronde à 240°/s = cône décalé de 82° et plus (plus que le cône entier), balayage de
	--     l'inspection (105°/s au plus) = 36°, marche à 10 studs/s = 3,4 studs.
	-- Toutes les valeurs sont V0, à régler en jeu avec le relevé [GuardNotice].
	ConeMatch = {
		SweepStep = 1, -- V0 : un sous-contrôle par stud parcouru par le joueur entre deux contrôles (studs)
		SweepTurn = 8, -- V0 : et un par tranche de ce nombre de degrés tournés par la lampe
		SweepMax = 10, -- V0 : sous-contrôles par contrôle et par joueur, au plus (80 studs/s × 0,117 s = 9,4 studs)
		BodyMargin = 1, -- V0 : marge du corps au bord du cône et au bout de la portée (demi-largeur du torse d'un R15, studs)
		-- Cantin 07/12 (Features.GuardConeEdgeFix / GuardConeEdgeFixDev ; relevé joué : à 34,9 studs dans le cône dessiné,
		-- pas vu pendant 0,22 s). Le cône dessiné et Alert.Range ne changent pas.
		RangeMargin = 1, -- V0 : marge de portée, en plus de BodyMargin au bout du cône (le serveur voit jusqu'à Range + BodyMargin + RangeMargin = 37 studs) ; 0 = sans
		ThresholdDepth = 6, -- V0 : seuil du magasin : surveillé jusqu'à cette distance devant la face côté rue de Bounds, magasin ouvert (studs) ; 0 = sans
		-- Retard d'affichage du vigile chez le joueur : LagBase + ping × LagPingFactor, au plus LagMax (mêmes valeurs que
		-- Chase.ClientView.BaseSeconds, Chase.LagPingFactor et Chase.ClientView.MaxSeconds, réglables ici à part).
		LagBase = 0.34, -- V0 (s)
		LagPingFactor = 2, -- V0
		LagMax = 0.6, -- V0 (s)
		-- Trajet entre deux contrôles plus long que WalkSpeed × TravelFactor × temps + TravelSlack studs : téléportation (placé
		-- par le code, réapparu, renvoyé par l'anti-triche), pas de balayage.
		TravelFactor = 1.5, -- V0
		TravelSlack = 2, -- V0 (studs)
		History = 1, -- poses du vigile gardées (s)
		MaxGap = 0.5, -- contrôle précédent plus vieux que ceci : pas de balayage, le point seul (s)
	},

	-- V0 Cantin 06/12 (« dès que le vigile m'aperçoit dans sa lumière, il interrompt sa ronde, se tourne vers moi et commence
	-- à me suivre au petit trot pendant que le ? se remplit. Je dois sentir tout de suite qu'il m'a remarqué. […] Mets la
	-- vitesse du trot dans la configuration : je la jugerai en jouant » ; Features.GuardNoticeTrot / GuardNoticeTrotDev,
	-- avec GuardAlert et StoreStealth ; Guard/Notice). Réglages d'essai, à juger en Play.
	Notice = {
		-- Petit trot : entre sa marche de ronde (DayPatrol.Speed, 10) et la poursuite la plus lente (zone 1 : 26,8), sous la
		-- marche de départ d'un joueur (32) : il suit sans rattraper. 18 = 0,6 × 20 × 1,5, la vitesse où l'animation Run
		-- tourne à son rythme le plus lent (0,6) sans glisser pour le grand vigile (échelle 1,5).
		TrotSpeed = 18, -- V0 (studs/s)
		Gait = "Run", -- V0 : animation du trot (Run au ralenti ; "Walk" : marche rapide)
		TurnSpeed = 360, -- V0 : il se tourne vers le joueur à cette vitesse au plus (degrés/s : 40° en 0,11 s, un demi-tour en 0,5 s)
		ReactTime = 0.25, -- V0 : arrêté et tourné vers le joueur au moins ce temps avant de trotter (s)
		FaceAngle = 10, -- V0 : il part au trot une fois tourné vers le joueur à cet angle près (degrés)
		KeepDistance = 8, -- V0 : il ne s'approche pas plus près au trot (studs, de centre à centre ; aucune capture en ronde)
		SteerInterval = 0.05, -- V0 : visée du trot refaite à ce rythme (s)
		LoseTime = 0.4, -- V0 : plus vu pendant ce temps : il va inspecter le dernier endroit vu (Guard/Inspect), à la marche (s) ; à garder au-dessus de ConeMatch.LagBase (le cône affiché rejoint son demi-tour avec ce retard)
		Sound = "", -- V0 : aucun son ; nom d'un Sound d'Assets/Sounds joué sur le vigile au moment où il remarque un joueur
		-- V0 Cantin 07/12 soir (« le vigile qui fait la ronde doit courir 2 fois plus vite quand on est repéré et doit tenir la
		-- course 2 fois plus longtemps ; on va dire que quand tu es repéré, tu te fais courser jusqu'à ce que tu sortes de 2× la
		-- zone du cône, en prenant toujours en compte que si tu es derrière une ligne de vue, ça coupe », puis « mets un temps
		-- de 1,5 s quand tu es caché avant qu'il s'enlève du mode poursuite, pareil quand tu sors de 70 studs de portée » ;
		-- Features.GuardNoticeTrot2x / GuardNoticeTrot2xDev, avec GuardNoticeTrot ; Guard/Notice.Follow). Allumé, ces quatre
		-- valeurs remplacent TrotSpeed et LoseTime et ajoutent la zone de suivi ; le repérage, la jauge (Alert : portée 35,
		-- demi-angle 40, FillTime, EmptyTime) et la poursuite au « ! » ne changent pas. À juger en Play.
		Trot2xSpeed = 36, -- V0 : vitesse du trot (studs/s) = 2 × TrotSpeed ; au-dessus de la marche de départ d'un joueur (32) : il rattrape jusqu'à KeepDistance
		Trot2xRange = 70, -- V0 : zone de suivi, portée depuis la lentille (studs) = 2 × Alert.Range
		Trot2xAngle = 80, -- V0 : zone de suivi, demi-angle autour de l'avant de la lampe (degrés) = 2 × Alert.ConeAngle
		Trot2xLoseTime = 1.5, -- V0 : repéré puis caché (ligne de vue coupée) ou sorti de la zone de suivi pendant ce temps sans interruption : il va inspecter le dernier endroit vu (s) ; revu avant : le suivi continue
	},

	-- V0 Cantin 08/12 (« quand je me fais repérer et que tout de suite après je me cache derrière une étagère, il arrête de
	-- me suivre. Il faudrait qu'il me suive encore un petit peu, et qu'au bout d'un moment il arrête si vraiment il ne me
	-- trouve plus ; un minimum réaliste. Il faudrait qu'il coure jusqu'à me voir finalement » ; Features.GuardLostSearch /
	-- GuardLostSearchDev, avec GuardNoticeTrot ; Guard/StoreRun, Guard/Notice, Guard/Inspect). Allumé, ces valeurs
	-- remplacent Notice.LoseTime (ou Trot2xLoseTime), Inspect.StandOff et Inspect.LookTime pour un joueur repéré puis perdu ;
	-- la marche de l'inspection devient une course (vitesse du trot, ou de la course de GuardStoreCatch). À juger en Play.
	Search = {
		LoseTime = 0.4, -- V0 : plus vu (ni dans le cône, ni suivi) pendant ce temps : il court au dernier endroit vu (s) ; au-dessus de ConeMatch.LagBase (0,34), comme Notice.LoseTime
		StandOff = 0, -- V0 : il va jusqu'au dernier endroit vu (studs avant lui ; Inspect.StandOff : 3)
		GiveUpTime = 3, -- V0 Cantin 08/12 : arrivé (ou bloqué en route), il cherche sur place ce temps sans le voir, puis reprend sa ronde (s)
		Gait = "Run", -- V0 : animation de la course vers le dernier endroit vu
	},

	-- V0 Cantin 08/12 (Features.GuardSignsV2 / GuardSignsV2Dev ; GuardService._SignsV2, WitnessController) : signes du vigile
	-- de ronde par joueur. Couleurs posées sur la copie de la bulle de Clément (BB_GuardAlert, sinon BB_Witness) : Mark.Back
	-- teinté pour le « ? » gris, FillMark pour le « ? » rouge. À juger en Play.
	Signs = {
		LostSeconds = 3, -- V0 Cantin 08/12 : le « ? » rouge se vide en ce temps après la perte de vue ; vide : il abandonne (s ; remplace Search.GiveUpTime)
		CalmColor = Color3.fromRGB(160, 160, 168), -- V0 : « ? » gris (il ne l'a pas vu)
		LostColor = Color3.fromRGB(235, 45, 40), -- V0 : « ? » rouge (il le cherche)
		-- Cantin 08/12 (« une petite icône de loupe au-dessus de sa tête, pour comprendre qu'il cherche ») : au calme, la loupe
		-- remplace le « ? » gris. SearchName : l'élément de la bulle de Clément (BB_GuardAlert) qui la porte, s'il le livre ;
		-- sinon une version de secours du code (SearchText en CalmColor, à la place et à la taille de Mark).
		SearchName = "Search", -- V0 : nom proposé à Clément (un ImageLabel ou un Frame dans BB_GuardAlert)
		SearchText = "🔍", -- V0 : la loupe de secours (emoji)
	},

	-- V0 Cantin 08/12 (Features.GuardRunUnstick / GuardRunUnstickDev ; GuardService._Unstick) : course vers un joueur repéré.
	Unstick = {
		RepathDistance = 4, -- V0 : la cible s'est éloignée d'autant du but du chemin : chemin refait (studs)
		StuckSeconds = 0.5, -- V0 Cantin 08/12 : immobile ce temps alors qu'il court : bloqué (s)
		StuckDistance = 0.5, -- V0 : « immobile » = moins que ceci parcouru pendant StuckSeconds (studs)
		ForceSeconds = 0.8, -- V0 : bloqué, la ligne droite est interdite ce temps (chemin seulement) (s)
	},

	-- V0 Cantin 08/12 (« quand un vigile revient après nous avoir attrapés dehors, sa marche saccade » ;
	-- Features.GuardReturnSmooth / GuardReturnSmoothDev ; GuardService.walkHome) : retour d'un vigile de jour vers sa réserve.
	ReturnSmooth = {
		KeepSeconds = 0.6, -- V0 : but vu il y a ce temps au plus, ou chemin en calcul : il garde sa marche au lieu de s'arrêter (s)
		DirectSeconds = 0.3, -- V0 : en chemin, il ne repasse tout droit qu'après ce temps de vue continue du but (s)
	},

	-- V0 Cantin 08/12 (« là, s'il nous voit et qu'on n'est pas loin, il attend. Il doit courir direct et essayer de nous
	-- choper. S'il t'attrape, ça te fait sortir du magasin, comme s'il t'attrapait avec l'objet, le même concept » ;
	-- Features.GuardStoreCatch / GuardStoreCatchDev, avec GuardNoticeTrot ; Guard/StoreRun). Vigile de ronde de jour, joueur
	-- repéré sans objet. Vitesse : max(Notice.TrotSpeed courant, base de la poursuite de sa zone (Zones.PanelCarrySpeed en
	-- poursuite V3 avec Chase.V3.PanelBase, sinon Zones.GuardSpeed), marche du joueur) + ExtraSpeed. Contact : portée de
	-- contact de face (Chase.ClientView.ContactReach, sinon Balance.Guard.CatchDistance), corps balayé à l'épaule
	-- (Shared/ChaseClose.SideReach), sur la place où le joueur voit le vigile (Guard/ClientView.Seen), jamais à travers un
	-- mur (CatchReach.CanTouch). À juger en Play.
	StoreCatch = {
		ExtraSpeed = 0, -- V0 : studs/s ajoutés à la vitesse de course (0 : la vitesse de poursuite, comme le duel de Chase.Close)
		SteerInterval = 0.05, -- V0 : visée refaite à ce rythme (s), comme Notice.SteerInterval
		SeenFresh = 0.15, -- V0 : vu au contrôle d'il y a ce temps au plus : il vise la place actuelle du joueur ; sinon le dernier endroit vu (s)
	},

	-- V0 Cantin 07/12 (« je veux pouvoir comprendre trois choses en jouant : il vient de me voir, j'ai cassé sa ligne de vue
	-- mais il me cherche encore, puis il a abandonné la recherche […] Garde les réglages actuels de détection et de
	-- vitesse » ; Features.GuardStateReadable / GuardStateReadableDev, avec GuardAlert et StoreStealth ; Guard/Readable,
	-- WitnessController, Shared/GuardLightCone ; signal au bord de l'écran : Features.SeenEdgeSignal / SeenEdgeSignalDev,
	-- GuardSeenEdgeController). Rien ici ne change la portée, l'angle, la jauge ni les vitesses. Tout est V0, à juger en Play.
	Readable = {
		-- Son discret à la première détection, chez le joueur vu seulement (2D). Sound : nom attendu de Clément dans
		-- ReplicatedStorage/Assets/Sounds ; absent : SoundFallback (livré : Assets/Sounds/Shop, le « ping » court) ; les
		-- deux absents : muet.
		Sound = "Guard_Notice",
		SoundFallback = "CameraRadar_Beep",
		SoundVolume = 0.5, -- V0 : part du volume réglé sur le Sound (discret)
		SoundRearm = 6, -- V0 (s) : pas de nouveau son avant ce délai, par vigile et par joueur (trois détections devant SALE : un seul son)
		-- Gave up : l'état reste posé ce temps (fondu de sortie du « ? » chez le joueur), puis il est retiré (s).
		FadeTime = 0.6, -- V0
		-- « ? » chez le joueur (WitnessController ; UIScale et transparences de la copie, le gabarit de Clément ne change pas).
		SeenPopFrom = 1.35, -- V0 : sursaut à la détection, de cette échelle à 1…
		SeenPopTime = 0.22, -- V0 : … en ce temps (s, Back Out)
		PulseRate = 0.7, -- V0 : Searching, battements par seconde (lent)
		PulseTo = 1.18, -- V0 : échelle au sommet du battement
		PulseFade = 0.45, -- V0 : transparence du contour au creux du battement (0 = toujours plein)
		OutlineName = "Outline", -- élément facultatif de Clément dans Mark : le « ? » en contour ; absent : UIStroke du code sur Mark.Back
		OutlineThickness = 3, -- V0 : UIStroke du code (pixels)
		OutlineColor = Color3.fromRGB(255, 255, 255), -- V0
		MinPixels = 34, -- V0 : hauteur mini du « ? » du vigile à l'écran (lisible de loin) ; 0 = sans
		MaxGrow = 3, -- V0 : agrandissement maximal pour tenir MinPixels
		-- Lampe : au repérage et au trot, la lentille (Attachment du faisceau, à droite du corps) vise le joueur ; false = le
		-- corps seul se tourne vers lui, comme avant (le faisceau passe alors à côté du joueur, de l'écart de la lentille).
		AimLamp = true,
		-- Tache au sol du cône (Shared/GuardLightCone.Fan) : le bord d'un meuble est cherché entre deux rayons voisins dont
		-- la coupe diffère de PatchJump studs ou plus, en PatchRefine divisions de l'angle (15 rayons : 5,7° par tranche ;
		-- 4 divisions : 0,36°, soit 0,2 stud à 30 studs), PatchMaxExtra rayons ajoutés au plus par tache.
		PatchRefine = 4, -- V0 ; 0 = la tache d'avant
		PatchJump = 1.5, -- V0 (studs)
		PatchMaxExtra = 12, -- V0
		-- Signal au bord de l'écran (Features.SeenEdgeSignal ; créé par le code, version grise à habiller par Clément).
		Edge = {
			Color = Color3.fromRGB(255, 244, 214), -- V0 : teinte de la lampe (Alert.FallbackColor)
			Thickness = 0.09, -- V0 : largeur du liseré, en part du petit côté de l'écran
			Transparency = 0.35, -- V0 : au bord de l'écran (fondu vers l'intérieur jusqu'à 1)
			FadeIn = 0.12, -- V0 (s)
			FadeOut = 0.3, -- V0 (s)
			InChase = false, -- V0 : pendant le « ! » de ce joueur, le liseré est éteint (plus de contrôle de vue en poursuite) ; true = allumé
		},
	},

	-- Cantin (05/12, en jouant dans le DEV : « lorsque l'on choppe l'item, le vigile doit nous poursuivre, et là il
	-- continue sa ronde » ; Features.ChaseOnTake / ChaseOnTakeDev ; GuardService._ChaseOnTake) : l'objet sorti d'un colis
	-- d'un magasin PNJ fait toujours partir le vigile de jour de ce magasin, vu ou pas, à la fin de la grâce
	-- Stealth.CarryGrace (comptée depuis la fin de la cinématique ; sans grâce en cours : tout de suite). Plafonds
	-- inchangés (un vigile par voleur, SingleChaser, MaxPerStore, MaxActivePerServer). Pas de réglage propre.

	-- Cantin 14/12 (Features.TutorialGuardNoCatch / …Dev ; Guard/TutoHold) : joueur en tuto (TutorialStep > 0) poursuivi
	-- par un vigile de jour ou de nuit : jamais attrapé ; le vigile court jusqu'à Distance studs de lui, puis tient cette
	-- distance. Lu au chargement de Guard/TutoHold. V0, à juger en Play.
	TutorialHold = {
		-- V0 (studs, à plat, jusqu'à la position du joueur reçue par le serveur) : 2,5 × la portée de capture (4) ; le corps d'un
		-- vigile à 1,5 fait environ 3 studs de large, l'arrêt d'un vigile lancé en coûte 1 à 2 : jamais au contact ni à pousser.
		-- Assez près pour rester « sur ses talons » (environ un corps et demi de vigile entre eux) quand le joueur s'arrête ; en
		-- course, il le voit plus loin, de sa marche × le retard du réseau (banc tutoguard, 67 ms de ping : vu à 19 et 20 studs à 21 et 31 studs/s).
		Distance = 10,
		-- Plus loin, il revient comme dans la poursuite V3 (Chase.V3.ReturnGain, au plus (1 + ReturnSurplusFactor) × la marche du
		-- joueur) : il le rejoint même quand le vigile lent du tuto (Tutorial.GuardSpeed) est moins rapide que lui.
	},

	-- Cantin 18/12 (Features.GuardSafeReturnFade / …Dev ; Guard/SafeReturn) : poursuite finie parce que le voleur est en
	-- zone safe : le vigile de jour (après son essoufflement) marche WalkTime s vers son magasin, s'efface en FadeOut s,
	-- réapparaît à son GuardSpawn en FadeIn s et reprend sa ronde. Il ne repère personne pendant ce temps. V0, à juger en Play.
	SafeReturn = {
		WalkTime = 3, -- s de marche (Cantin : « marcher pendant 3 secondes vers son magasin »)
		FadeOut = 0.4, -- s, fondu de disparition (V0)
		FadeIn = 0.4, -- s, fondu de réapparition dans son magasin (V0)
	},

	-- L-987 (Features.GuardLife / …Dev ; Guard/Life pose l'état, GuardLifeController le montre). Valeurs de la note de Clément
	-- (docs/claude/notes/2026-12-22_vigile_sifflote.md) sauf les lignes « V0 ». Apparence seulement.
	Life = {
		Range = 80, -- studs : au-delà, rien n'est joué ni monté chez ce joueur (MaxDistance des signes)
		RangeKeep = 90, -- V0 : gardé jusque-là une fois monté (pas de clignotement à la limite)
		Fade = 0.3, -- s, marche et pause, endormissement
		HushFade = 0.25, -- s, GuardHush
		WhistleFade = 0.12, -- s
		-- Phrases : Beats battements (une note chacun), Time s avec le son. Sound : objet Sound de Clément dans Assets/Sounds.
		Beat = 0.6, -- s (100 battements par minute)
		Phrases = {
			{ Sound = "Guard_Hum_1", Beats = 4, Time = 2.7 },
			{ Sound = "Guard_Hum_2", Beats = 4, Time = 2.5 },
			{ Sound = "Guard_Hum_3", Beats = 6, Time = 4 },
		},
		SilenceMin = 6, -- s
		SilenceMax = 15,
		-- Son du sifflotement (Features.GuardWhistleSound).
		Muffled = { Frequency = 1100, Volume = 0.6 }, -- vitre pas cassée
		Clear = { Frequency = 20000, Volume = 1 },
		FilterQ = 0.707,
		BreakTime = 0.2, -- s, étouffé → clair
		RepairTime = 0.5, -- s, clair → étouffé
		CutTime = 0.08, -- s, mélodie coupée à Freeze
		SoundRange = 75, -- studs : au-delà, la phrase n'est pas lancée
		Rolloff = { [0] = 1, [15] = 1, [30] = 0.6, [50] = 0.25, [75] = 0 },
		-- Notes de musique (gabarit BB_GuardNote).
		Notes = { Max = 3, Life = 1.6, Rise = 2.5, FreezeHold = 0.2, FallEnd = 1.5 },
		-- « ZZZ » (gabarit BB_GuardSnore), V0 : l'écart et les tailles de signes_v2 ne sont pas dans le dépôt.
		Snore = { Scales = { 0.6, 0.8, 1 }, Every = 0.25, Life = 1.6, Side = 1.2, Step = 0.7, Rise = 0.6, PopTime = 0.15, PopScale = 1.5 },
		SignDistance = 80, -- MaxDistance des notes et des « ZZZ »
		-- Objets en main cachés (nom → caché), rendus en poursuite après le sifflet.
		LeftHand = { "ACC_Z1_Hachoir", "ACC_Z2_Sabre", "ACC_Z4_Massue", "ACC_Z6_Bouclier" },
		Accessories = "Vigile_Accessoires", -- dossier de Assets/Guards
		Whistle = { Name = "Sifflet", ShowAt = 0.1, HideAt = 0.83 }, -- s de WhistleRun
		Chair = { Name = "Chaise", SlideDistance = 2.9, FallFrom = 0.1, FallTo = 0.43, GoneAfter = 2 },
		WakeLead = 0.867, -- s : GuardWake finit avec le boost
	},
}

-- L-933 (Features.GuardSightRadiusV2, ou …Dev dans le jeu DEV) : portée de repérage réduite (SightRadiusV2 plus haut).
-- Remplacé ici, après coup : les lignes plus haut restent les valeurs de l'interrupteur éteint.
if switchOn("GuardSightRadiusV2") then
	Guards.Alert.Range = Guards.SightRadiusV2.Range
	Guards.Notice.Trot2xRange = 2 * Guards.SightRadiusV2.Range
end

-- T-116 (Features.ChasePingRoundTrip, ou …Dev dans le jeu DEV) : GetNetworkPing = aller-retour : × 1 au lieu de × 2,
-- comme Chase.LagPingFactorRoundTrip.
if switchOn("ChasePingRoundTrip") then
	Guards.ConeMatch.LagPingFactor = 1
end

export type Guards = typeof(Guards)

return DeepFreeze(Guards)
