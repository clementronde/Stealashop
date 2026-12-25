--!strict
-- Poursuite du vigile (Cantin, 2026-11-14, vague 45, a153). a443 (24/11) : l'interrupteur Features.GuardChaseV2 est
-- retiré (toujours allumé depuis le 14/11) ; la poursuite « V3 » de la refonte est dans le bloc V3 (Features.ChaseV3).
-- Lu par GuardService. Toutes les valeurs : V0 proposé, absent du doc.
--
-- Déroulé, pour un poursuivant qui suit cette règle (Apply) :
--   1. Ruée : après le délai de réaction, il court à RushWalkFactor × la marche du voleur, au moins
--      RushMinSpeed studs/s, droit sur lui, jusqu'à être à HoldDistance studs (distance horizontale ;
--      la capture reste à Balance.Guard.CatchDistance). Une seule ruée par départ de poursuite.
--   2. Poursuite à distance : sa vitesse = la marche que le SERVEUR donne au voleur (Humanoid.WalkSpeed
--      posée par StatsService, colis compris ; jamais une vitesse venue du client) + le rapprochement :
--        r = Speed effective du voleur (voir plus bas, lue côté serveur) / SpeedRequired de la zone
--        rapprochement = ClosingSpeedMax × (1 − r), r borné entre 0 et 1
--      À 50 % du minimum : 4 studs/s ; à 99 % : 0,08 ; à 100 % : 0 (la distance ne bouge pas tant que le
--      voleur court tout droit ; s'il tourne, ralentit ou s'arrête, le vigile gagne du terrain).
--      Jamais moins de HoldMinSpeed (un voleur immobilisé, WalkSpeed 0, est quand même rattrapé).
--   3. Au-dessus du minimum (r > 1), AboveRequired :
--        "Hold" : rapprochement 0, la distance ne bouge pas ;
--        "Gain" : le voleur s'éloigne, le vigile perd ClosingSpeedMax × min(r − 1, 1) studs/s.
--   4. SpeedRequired = 0 (zone 1) : rapprochement 0, quel que soit AboveRequired. Zone1SpeedRequired
--      donne un minimum à la zone 1 (0 = aucun).
--   5. Vigile de nuit et policier (Cantin, 2026-11-14) : même ruée, même rapprochement, mais leur minimum
--      vaut la Speed effective actuelle du voleur × NightGuardRequiredFactor (PoliceRequiredFactor) : r = 1/2,
--      rapprochement 4 studs/s, ils attrapent toujours (environ 2,5 s après la ruée : 14 − 4 studs à 4 studs/s, a174), sauf si la poursuite
--      finit avant (zone safe ; policier : durée de WitnessService).
--   6. Conducteur du camion : même ruée, puis la marche du voleur × (1 + DriverGrowthPerSecond × secondes
--      depuis la fin de la ruée), au plus × DriverMaxFactor : il rattrape de plus en plus vite.
-- Speed effective = Speed du profil × multiplicateur du trail (StatsService.GetTrailMultiplier), celle du
-- HUD et de Formulas.WalkSpeed (Cantin : un trail ×2 double la Speed).
-- Vitesse imposée par le tutoriel (GuardService.GetSpeedOverride) : l'ancienne règle, sans ruée.
-- Apply.<X> = false : la vitesse d'avant (Zones[zone].GuardSpeed,
-- Night.ChaseSpeed, vitesse fixe du policier, × la marche de sa cible pour le conducteur).

-- Vague 61 (a198, Cantin : vitesse réelle × Balance.Stats.RealSpeedScale, k) : les vitesses (studs/s) sont écrites à
-- l'échelle 1 puis × k ; le freinage (studs/s²) × k², pour freiner sur la même distance ; la croissance du
-- conducteur (par seconde) × k, pour qu'il rattrape sur la même distance. Les distances (HoldDistance, LagMaxStuds,
-- LagContactReach), les durées (LagMaxSeconds), le rappel HoldRecallGain (un temps de réponse) et les rapports de
-- Speed affichée (RushWalkFactor, *RequiredFactor, DriverMaxFactor) ne changent pas. Conséquence : un rapprochement
-- × k sur la même distance prend 1/k du temps (vigile de nuit, policier : 14 − 4 studs en ~1,25 s au lieu de 2,5 s),
-- comme le trajet jusqu'à la zone safe, qui se fait aussi en 1/k du temps.

local DeepFreeze = require(script.Parent.DeepFreeze)
local Balance = require(script.Parent.Balance)

-- a486 : table de l'économie à appliquer par-dessus les nombres de ce fichier (Config/Economy.Override : la table 2
-- quand elle est active). nil avec la table 1, ou sans le module (bancs à liste de modules fixe, comme dans
-- Config/Items) : les nombres écrits dans ce fichier, qui SONT la table 1, ne sont jamais remplacés.
local ECO: any = (function(): any
	local found, module = pcall(function(): any
		return script.Parent:FindFirstChild("Economy")
	end)
	if found and module ~= nil then
		local ok, result = pcall(require, module :: any)
		if ok and type(result) == "table" and type(result.Override) == "table" and type(result.Override.Version) == "number" then
			return result.Override
		end
	end
	return nil
end)()

local K = Balance.Stats.RealSpeedScale

-- 28/11 (Cantin : « le vigile court sur le joueur environ 1 seconde puis l'attrape, même s'il n'est pas encore tout
-- près » ; la capture seulement au contact) : portée de contact ClientView.ContactReach et écarts resserrés (StandOff,
-- Contact.AnnounceMax, Display.MinGap, V3.ContactHold.Reach), allumés par Features.ChaseContactReach (partout) ou
-- Features.ChaseContactReachDev (jeu DEV seulement, Config/ProductIds.IsDev) ; décision C2 : éteint en PROD tant qu'un
-- test humain ne l'a pas validé. Lu une fois, au chargement de ce module (serveur et client : la même réponse ; un
-- changement par ConfigService est pris au prochain serveur). Éteint : les valeurs d'avant, rien d'autre ne change.
-- Modules chargés s'ils sont là (bancs à liste de modules fixe, comme Config/Rebirths) ; sans eux, éteint.
-- T-116 (Features.ChasePingRoundTrip / …Dev) : même lecture, au chargement (LagPingFactorRoundTrip plus bas).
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
local CONTACT: boolean = switchOn("ChaseContactReach")
local ROUND_TRIP: boolean = switchOn("ChasePingRoundTrip")

export type AboveRequired = "Hold" | "Gain"

local Chase = {
	RushWalkFactor = 3.9, -- ruée : × la marche du voleur (a174, Cantin 2026-11-15 : +30 %, 3 → 3,9)
	RushMinSpeed = 78 * K, -- ruée : au moins (studs/s) (a174 : +30 %, 60 → 78 ; vague 61 : × k)
	HoldDistance = 14, -- fin de la ruée, à l'horizontale (studs) (a174, Cantin 2026-11-15 : 10 → 14)
	-- a174 : freinage de la fin de ruée (studs/s²) : sa vitesse ne dépasse pas la marche du voleur +
	-- √(2 × RushBrake × (distance − HoldDistance)), pour que l'élan du Humanoid ne le porte pas trop près. 0 = sans.
	RushBrake = 250 * K * K, -- V0 (vague 61 : × k²)
	-- Vague 67 (a224, Cantin : « il va tellement vite que parfois il nous attrape d'un coup ») : en arrivant, tout
	-- poursuivant de cette règle ralentit en continu. Sa vitesse ne dépasse pas la part de la vitesse du voleur qui
	-- l'éloigne + max(√(2 × RushBrake × (d − HoldDistance)⁺ + 2 × ApproachBrake × (d − capture)⁺), ApproachMinClosing).
	-- Voleur immobile : ≈ 10 studs/s à 10 studs de la capture, puis de moins en moins vite, les 10 derniers studs en
	-- ≈ 1,5 à 1,7 s (banc a224) ; jamais moins de ApproachMinClosing (il est toujours attrapé). En studs/s² et studs/s RÉELS, sans × k :
	-- Cantin veut voir arriver le vigile pendant une durée réelle. ApproachBrake = 0 : sans ce plafond (avant a224).
	ApproachBrake = 5, -- V0, absent du doc (studs/s²) ; Cantin 2026-11-16 : ralentir davantage en arrivant (10 → 5)
	ApproachMinClosing = 3, -- V0 proposé, absent du doc (studs/s)
	-- f70c3b (Cantin, 2026-11-18 : « pour la poursuite enleve le ralentissement quand le vigil est tres proche du joueur
	-- car sinon c'est bete car le joueur peut sarreter et le vigil ralenti enormement ») : false : le plafond d'arrivée
	-- ci-dessus compte toujours le voleur à sa marche, comme s'il courait encore (avant : la part de sa vitesse qui
	-- l'éloigne, 0 s'il s'arrête, d'où ≈ 3 studs/s au contact) ; et en poursuite à distance, un voleur qui s'éloigne
	-- moins vite que sa marche − HoldRecallMax (arrêté, ou qui ralentit) n'est plus tenu à distance : le vigile garde au
	-- moins sa marche + le rapprochement et l'attrape. Un voleur qui court tout droit : rien ne change (tenue à
	-- HoldDistance, retour doux, capture à CatchDistance). true : l'approche lente d'a224 (la règle d'avant).
	ApproachSlowNear = false, -- V0 (décision de Cantin du 18/11)
	ClosingSpeedMax = 8 * K, -- rapprochement à 0 % du minimum (studs/s ; vague 61 : × k)
	HoldMinSpeed = 12 * K, -- plancher de la poursuite à distance (studs/s), sous toute marche d'un voleur qui court (× k)
	AboveRequired = "Hold" :: AboveRequired, -- Cantin, 2026-11-14 : au-dessus, « ça garde toujours la même distance »
	-- Minimum de la zone 1 pour cette règle. a249 (Cantin, 2026-11-17, L-235 décision 3 : « zone 1 : capture possible »,
	-- petit minimum au lieu de 0) : V0 proposé, absent du doc = la Speed que donne l'étape « Train » du tutoriel
	-- (Tutorial.TrainDuration 10 s × Training.Treadmill.GainPerSecond 1, sans taper) : un joueur qui a fait le tutoriel
	-- est au minimum (gardé à distance), un joueur à 0 est rattrapé. Le premier braquage du tutoriel ne suit pas cette
	-- règle (GetSpeedOverride : vigile lent, Tutorial.GuardSpeed). 0 = sans minimum (avant a249).
	Zone1SpeedRequired = 10,
	NightGuardRequiredFactor = 2, -- vigile de nuit : minimum = Speed effective actuelle du voleur × ceci (Cantin)
	PoliceRequiredFactor = 2, -- policier : minimum = Speed effective actuelle du voleur × ceci (Cantin)
	DriverGrowthPerSecond = 0.02 * K, -- conducteur : + 2 % de la marche du voleur par seconde depuis la fin de la ruée (× k)
	DriverMaxFactor = 2, -- conducteur : au plus × la marche du voleur
	-- a173 (2026-11-15, Play de fusion48) : en poursuite à distance, rappel vers la distance prévue (la fin de
	-- ruée tombe 1 à 3 studs trop près quand les images n'ont pas la même durée, ou par l'élan du Humanoid) :
	-- vitesse + clamp(HoldRecallGain × (distance − distance prévue), −HoldRecallMax, +HoldRecallMax). Distance
	-- prévue = HoldDistance, qui baisse au rythme du rapprochement (vigile de nuit, policier : 4 studs/s), au
	-- moins la distance de capture. Pas pour le conducteur du camion.
	HoldRecallGain = 2, -- par seconde (V0)
	HoldRecallMax = 4 * K, -- studs/s (V0 ; vague 61 : × k)
	-- a174 (Cantin, 2026-11-15) : à la N-ième capture d'un porteur du même objet sorti d'un rayon (vigile du
	-- magasin, vigile de nuit, policier, conducteur du camion ; quel que soit le porteur, l'objet tombé puis
	-- ramassé par un autre compte toujours), l'objet ne tombe pas : il revole tel quel sur son rayon, comme une
	-- capture dans son magasin (GuardService). Compteur effacé quand l'objet est rangé en zone safe ou revient
	-- au rayon. 0 = jamais : l'objet tombe au sol à chaque capture hors de son magasin (Cantin, 25/12 : « à chaque fois il tombe
	-- par terre » ; avant : 3).
	ReturnToShelfAfterCatches = 0,
	-- a193 (Cantin, 2026-11-15, T-069 : « plus on est rapide, plus on a l'impression que le vigile est loin de
	-- nous », « il nous attrape de loin ») : le personnage appartient au client, le serveur reçoit sa position
	-- en retard (l'aller), et le client voit le vigile en retard (le retour). Pour tous les poursuivants
	-- (GuardService.chaseStep), la distance gardée (ruée, HoldDistance, rappel), le point visé et la capture se
	-- mesurent sur la position estimée du voleur : position reçue + sa vitesse au sol (bornée à sa WalkSpeed,
	-- donnée par le serveur) × min(player:GetNetworkPing() × LagPingFactor, LagMaxSeconds), au plus
	-- LagMaxStuds studs devant, et jamais à travers un mur (sinon la position reçue).
	-- false : la règle d'avant (position reçue seulement).
	LagCompensation = true, -- V0
	-- GetNetworkPing ≈ l'aller simple (comme AntiCheat.AllowPingFactor) : × 2 = l'aller-retour, ce que le
	-- joueur voit. Si un Play montre que GetNetworkPing donne déjà l'aller-retour (Shift+F3), mettre 1.
	LagPingFactor = 2, -- V0
	-- T-116 (Features.ChasePingRoundTrip / …Dev) : la doc Roblox dit que Player:GetNetworkPing() donne l'aller-retour (pas
	-- l'aller simple) : allumé, LagPingFactor prend cette valeur (fin du fichier), ici et dans Guards.ConeMatch.
	LagPingFactorRoundTrip = 1,
	LagMaxSeconds = 0.3, -- V0 : plafond du retard compensé (s) ; au-delà, un client qui se met en retard exprès ne gagne rien de plus
	-- V0 : plafond de l'avance (studs). Sur le serveur, le vigile bute sur la copie du voleur (collisions) :
	-- à 14 studs de l'estimation, il reste ainsi au moins HoldDistance − LagMaxStuds (6) studs derrière elle.
	-- math.huge : sans plafond.
	LagMaxStuds = 8,
	-- V0 : capture aussi à LagContactReach studs de la copie du voleur sur le serveur (à l'horizontale, comme
	-- CatchReach.InRange ; corps qui se touchent, gros vigile compris) : un vigile bloqué derrière elle par les
	-- collisions attrape quand même. Dès que l'avance dépasse CatchDistance − LagContactReach (1 stud), c'est
	-- cette règle qui attrape en ligne droite : la capture se fait 1 stud plus près qu'avant, pas plus (le
	-- vigile ne peut pas doubler la copie du serveur).
	LagContactReach = 3,
	-- a416 (Cantin, 2026-11-23 : « le vigile attrape de hyper loin le joueur », « surtout dans les zones rapides ») :
	-- la capture vue par le joueur (server/Services/Guard/ClientView). Cause : le serveur mesure entre SON vigile et la
	-- COPIE du voleur, qu'il reçoit en retard (réseau + tampon de réplication de la physique, même à ping 0) ; l'écran du
	-- joueur montre son personnage à sa vraie place et le vigile en retard lui aussi. À la capture, le joueur voyait donc
	-- le vigile à 3 studs + sa vitesse × retard montant + celle du vigile × retard descendant. Banc a416 (retard simulé :
	-- 0,25 s de tampons + 67 ms de ping), avec l'objet : 12,5 studs en zone 1 (29 studs/s), 16,1, 19,7, 23,2, 26,7, puis
	-- 30,2 en zone 6 (83 studs/s) et 44,1 au plafond de la marche (126) ; avec cette règle : 3,5 à toutes les vitesses.
	-- La compensation d'a193 n'y changeait presque rien : elle ne compte que le ping (≈ 0 en Studio), plafonne l'avance à
	-- LagMaxStuds, et le vigile butait sur la copie (LagContactReach : capture à 3 studs de la copie).
	-- Avec Enabled, pour un voleur que les vigiles traversent (groupes de collision, plus bas), tous les poursuivants :
	--   1. retard = min(BaseSeconds + GetNetworkPing × LagPingFactor, MaxSeconds) : BaseSeconds = les deux tampons de
	--      réplication (personnage vers le serveur, vigile vers le client), qui restent à ping 0 ;
	--   2. position estimée du voleur = position reçue + vitesse au sol (bornée à sa WalkSpeed) × retard, sans plafond en
	--      studs, arrêtée WallMargin studs avant un mur : distance gardée et point visé s'y mesurent (comme a193). Le
	--      vigile se tient donc là où ce joueur le verra à la bonne distance, souvent DEVANT la copie du serveur ;
	--   3. capture seulement quand ce joueur a VU le vigile le toucher : distance entre la position reçue du voleur et la
	--      place du vigile `retard` s plus tôt (son relevé de positions, côté serveur) ≤ la portée, sans mur entre ces
	--      deux points (CatchReach). Rien ne vient du client ; une position estimée ne déclenche jamais une capture
	--      (demi-tour, départ arrêté : pas de capture de loin). Plus de capture au contact de la copie ;
	--   4. le vigile ne heurte plus les joueurs : groupe « Guards » sans collision avec « Players » (PlayerCollisionService)
	--      et « NightPass » (mur de nuit) ; un personnage poursuivi encore en « Default » passe en « Players ». Sans cela
	--      il bute sur la copie et ne peut pas se tenir devant elle. Tant qu'un voleur heurte encore les vigiles (groupes
	--      indisponibles), la règle d'avant s'applique pour lui (LagCompensation, LagContactReach) : jamais inoffensif ;
	--   5. sur un voleur à l'arrêt, il s'arrête net à StandOff studs (son élan le porterait dans le joueur), puis la
	--      capture vient dès que le serveur sait que le joueur l'a vu arriver (≈ un aller-retour plus tard) ;
	--   6. autour de la capture : dès qu'elle est attendue dans DisplaySeconds s (même mesure, avancée d'autant), le
	--      vigile s'arrête net : le joueur le voit s'arrêter au moment où il est immobilisé, sans le dépasser. Ensuite,
	--      pendant SettleSeconds s, il rejoint à SettleSpeed le joueur qui glisse encore sur son élan, jusqu'à StandOff.
	-- Un retard mal estimé décale seulement le vigile à l'écran, de vitesse × erreur (0,05 s : 4 studs à 83 studs/s) ; le
	-- moment de la capture ne change pas (distance prévue du serveur) : gonfler son ping ne fait rien gagner.
	-- Enabled = false : la règle d'avant (a193) pour tous.
	ClientView = {
		Enabled = true, -- V0 proposé (Cantin, 23/11), à confirmer
		-- V0 proposé (Cantin, 23/11), à confirmer en Play (recette T-1560 : distance vue en ligne droite − distance prévue,
		-- divisée par la vitesse, à ajouter ici). Vu en Play le 14/11 pour le seul trajet montant : 0,12 à 0,37 s à ping 0
		-- (Balance.Heist.ReachLatencyPad).
		-- Fusion98 (24/11, accord du grand chef) : 0,25 → 0,34, mesuré en Studio le 24/11 (ping ≈ 0, 46 studs/s : vigile vu
		-- à 18 studs au lieu de 14) ; à confirmer avec un vrai ping (T-1564).
		BaseSeconds = 0.34,
		-- V0 proposé (Cantin, 23/11), à confirmer en Play : la part de BaseSeconds due à l'affichage du vigile chez le
		-- client (le reste : le trajet du personnage vers le serveur). Le vigile dépasse le joueur à la capture : plus ;
		-- il s'arrête trop tôt, puis fait un pas : moins. Jamais plus que la moitié du retard.
		DisplaySeconds = 0.12,
		MaxSeconds = 0.6, -- V0 proposé (Cantin, 23/11), à confirmer : plafond du retard compensé (s), ping compris
		WallMargin = 1, -- V0 proposé (Cantin, 23/11), à confirmer (studs)
		StandOff = 3, -- V0 proposé (Cantin, 23/11), à confirmer (studs ; sous la portée de capture, 4) ; ChaseContactReach : 2
		-- 28/11 (Features.ChaseContactReach ; Cantin : « le vigile court sur le joueur environ 1 seconde puis l'attrape,
		-- même s'il n'est pas encore tout près » ; la capture seulement au contact) : portée de la capture d'un voleur que
		-- les vigiles traversent (règle ci-dessus : entre la position reçue du voleur et la place où il voyait le vigile ;
		-- capture « croisé » de la V3 et arrêt Imminent compris). Avant : Balance.Guard.CatchDistance (4) ou
		-- Night.CatchDistance (4), qui se voyait à 3 à 5 studs à l'écran (l'image tenue à Display.MinGap = 3), soit 1,75 à
		-- 3,75 studs d'air devant un vigile 1,5 fois plus grand (Guards.Scale) ; le ragdoll seul (a537), qui part à la
		-- décision sans plan de capture, le montrait tel quel. Au plus la portée du vigile (min des deux). Inchangés : la
		-- capture « coincé » (StuckCatch, un vigile bloqué derrière un mur ou un rayon reste à ≈ 3,1 studs), la règle
		-- d'avant (vigiles qui heurtent le voleur) et le reste. nil (interrupteur éteint) : la portée du vigile. Valeurs
		-- posées en fin de fichier, avec les écarts resserrés.
		ContactReach = nil :: number?,
		StillSpeed = 2, -- V0 proposé (Cantin, 23/11), à confirmer : voleur « à l'arrêt » sous cette vitesse reçue (studs/s)
		SettleSeconds = 0.4, -- V0 proposé (Cantin, 23/11), à confirmer (s)
		SettleSpeed = 16 * K, -- V0 proposé (Cantin, 23/11), à confirmer (studs/s : la marche d'un joueur neuf, × k)
		-- a420 (Cantin, 24/11 : à l'écran du joueur, le vigile ne traverse jamais le joueur, n'attrape jamais de loin, et la
		-- capture ressemble à un contact, à 3 à 5 studs ; Play du lot 98, petit chef 2, trois défauts) :
		--   1. arrêt net : le serveur n'apprend l'arrêt qu'un retard plus tard ; le vigile continuait vers son point
		--      d'interception (encore devant le joueur) et finissait de l'autre côté. Maintenant, à chaque pas, un vigile à
		--      StandOff studs au plus de la position estimée du voleur, ou qui s'éloigne d'un voleur arrêté qu'il a dépassé,
		--      s'arrête net, et sur un voleur arrêté il vise StandOff studs avant lui (Guard/ClientView.Brake, StandOff).
		--      Reste ce que le retard impose : pendant ce retard, l'image du vigile avance encore de vitesse × retard ; au
		--      delà de HoldDistance (14) studs, elle passe le joueur quoi que fasse le serveur (Studio, retard 0,34 s : au-
		--      dessus d'environ 41 studs/s ; avec 100 ms de ping, d'environ 26). Seul un affichage du vigile par le client
		--      (son image freinée quand le joueur freine) l'empêcherait : refonte, pas faite ici ;
		--   2. voleur immobile : la capture « coincé » (StuckCatch) se mesurait sur la vraie place du vigile, 0,3 s après
		--      son arrêt, avant que le joueur le voie arriver (serveur 5,6 à 6,1 studs, client 3,6 à 3,9). Elle attend
		--      maintenant, elle aussi, que le joueur ait vu le vigile à portée (Guard/ClientView.StuckSeen) ;
		--   3. capture au passage : un vigile vu à portée pendant qu'il traverse vite le joueur (demi-tour raté, joueur qui
		--      fonce sur lui, arrêt net à grande vitesse) attrapait, et la capture arrivait chez le joueur quand le vigile
		--      était déjà 7 à 14 studs plus loin. Maintenant, capture seulement si le joueur verra encore le vigile à
		--      AnnounceMax studs au plus quand elle lui arrivera (Guard/ClientView.Announced) : le vigile revient et
		--      attrape au contact. Un joueur qui fonce sur un vigile à grande vitesse le traverse (il n'y a plus de
		--      collision depuis a416) sans être attrapé au passage ; le vigile se retourne et le poursuit.
		-- Enabled = false : la règle d'a416 telle quelle.
		Contact = {
			Enabled = true, -- V0 proposé (Cantin, 24/11)
			AnnounceMax = 5, -- V0 proposé (Cantin, 24/11) : studs à l'écran du joueur quand la capture lui arrive, au plus ; ChaseContactReach : 4
		},
		-- a433 (Cantin, 24/11 : oui à la refonte, « freiner l'image du vigile côté client ») : ce qui restait du défaut 1
		-- d'a420. Le serveur n'apprend l'arrêt net qu'un retard plus tard ; à l'écran du joueur, le vigile le dépassait de
		-- vitesse × retard − HoldDistance studs (≈ 2 à 46 studs/s, 13 à 80, 29 à 126). Maintenant le client du joueur
		-- poursuivi affiche son vigile freiné (client/Controllers/GuardViewController, calcul : shared/GuardView) :
		--   1. l'image suit la vraie place du vigile (celle que Roblox réplique) : en ligne droite, aucun écart ;
		--   2. elle n'entre jamais, par son propre mouvement, à moins de MinGap studs du joueur (à plat, même étage :
		--      HeightMax) : elle s'arrête net au bord, du côté d'où elle vient, tournée vers le joueur ; et à moins de
		--      SideRange studs du joueur elle ne passe jamais devant lui, ni à travers, ni à côté ;
		--   3. Cantin, 24/11 : jamais de contournement, « il doit rester bien derrière lui ». Tant que le vrai vigile est
		--      devant le joueur (il l'a dépassé), l'image se tient à MinGap studs derrière lui ; s'il repart, elle le suit,
		--      toujours derrière (au plus max(ReturnSpeed, distance × ReturnRate) studs/s) ;
		--   4. elle ne rejoint la vraie place que quand le vrai vigile est revenu derrière le joueur, ou quand le joueur a
		--      traversé l'image (poussé par la capture, ou de lui-même) : sans saut, l'écart fond de
		--      max(ReturnSpeed, écart × ReturnRate) studs/s, sans passer devant le joueur ;
		--   5. Cantin, 24/11 : l'image qui attend garde l'animation qui vient du serveur (Run) ; aucune animation n'est
		--      jouée par le client.
		-- Ce n'est que de l'affichage : seul le corps du vigile est décalé chez ce joueur (le joint de son
		-- HumanoidRootPart, qui reste à la vraie place) ; le serveur ne reçoit rien et juge comme avant (a416, a420). Les
		-- autres joueurs voient le vigile comme avant. Aucune instance créée ; rien à chaque image hors poursuite.
		-- Un joueur qui fonce lui-même sur le vigile le traverse encore (a420) : l'image ne recule pas devant lui.
		-- Enabled = false : l'état d'a420 (le vigile affiché à sa place répliquée).
		-- a443 : ne s'applique qu'avec la poursuite V3 (Features.ChaseV3 ou ChaseV3Dev ; Shared/ChaseV3). Jamais joué en
		-- Play avant a443.
		Display = {
			Enabled = true, -- V0 proposé (Cantin, 24/11)
			MinGap = 3, -- V0 proposé (Cantin, 24/11) : studs, à plat (= StandOff ; la capture se voit entre 3 et 5 studs) ; ChaseContactReach : 2
			HeightMax = 6, -- V0 proposé (Cantin, 24/11) : studs d'écart de hauteur au plus (au-delà : un autre étage, image libre)
			SideRange = 8, -- V0 proposé (Cantin, 24/11) : studs ; plus près du joueur, l'image ne passe pas devant lui
			ReturnSpeed = 24, -- V0 proposé (Cantin, 24/11) : studs/s réels, en plus du mouvement du vigile
			ReturnRate = 6, -- V0 proposé (Cantin, 24/11) : par seconde (un grand écart fond plus vite)
			FaceBlend = 2, -- V0 proposé (Cantin, 24/11) : studs d'écart à partir desquels elle est tournée vers le joueur
			ActiveRange = 80, -- V0 proposé (Cantin, 24/11) : studs ; plus loin, aucune règle (image = vraie place)
		},
	},
	-- a443 (Cantin, 2026-11-24 : « sur la poursuite, on a un énorme problème, on repart de zéro » ; fiche
	-- docs/references/Poursuite.md, mécanique mesurée dans un autre jeu, jamais son look) : poursuite « V3 », allumée par
	-- Features.ChaseV3 (partout) ou Features.ChaseV3Dev (jeu DEV seulement ; Shared/ChaseV3). Éteinte : tout ce fichier
	-- s'applique comme avant (retour doux, ruée, rappel) et rien de ce bloc n'est lu.
	-- Une seule loi de vitesse, à chaque image (server/Services/Guard/ChaseLaw, calcul pur) :
	--   D      = max(HoldDistance, HoldSeconds × marche du voleur)                      (règles 1 et 2)
	--   retour = marche du voleur + ReturnGain × (écart − D)                            (règle 4, sans palier)
	--            (le surplus d'un écart en trop s'efface à mesure que le voleur revient vers le vigile : face à face, il
	--            court à la marche du voleur, pas à 3,5 × ; ils se croisent à 2 × la marche au plus)
	--   v      = clamp(max(plancher, retour), 0, max(base, marche × (1 + ReturnSurplusFactor)))
	--   plancher = base si le voleur fuit (la part de sa vitesse reçue qui l'éloigne ≥ FleeHigh × sa marche) : un vigile
	--              plus lent retombe à sa vitesse et l'écart perdu dans un virage revient (règle 6) ;
	--              max(base, marche) s'il ne fuit plus (part ≤ FleeLow × sa marche : arrêté, demi-tour, il ralentit) :
	--              le vigile ne freine pas et l'attrape (règle 5) ; entre les deux, en continu.
	-- « marche » = Humanoid.WalkSpeed du voleur, posée par le serveur (objet porté compris) : jamais une vitesse du client.
	-- « base » = la vitesse du poursuivant : vigile de magasin, Zones[zone].GuardSpeed sans autre multiplicateur
	-- (règle 3 : plus rapide que le voleur, il se rapproche à base − marche, constant, sans ruée) ; vigile de nuit et
	-- policier : marche du voleur + leur rapprochement d'avant (ClosingSpeedMax × (1 − 1 / facteur) : ils attrapent
	-- toujours, décision de Cantin du 14/11).
	-- « écart » = distance à plat jusqu'à la position estimée du voleur (ClientView.Estimate : là où il se voit). Le
	-- vigile vise le voleur tout droit (pas un point devant lui) : il reste derrière lui et coupe les virages. a487 : sur
	-- un voleur qui avance, le point visé est au-delà de lui sur cette même droite (AimLeadSeconds, plus bas).
	-- Pas pour le conducteur du camion (sa règle d'avant), ni pour la vitesse imposée par le tutoriel.
	-- Capture : toujours décidée par le serveur, au contact vu par le joueur (ClientView.Seen : positions reçues et relevé
	-- du vigile, rien d'estimé).
	-- Croisement (Cantin, 24/11 : « quand tu fais un demi-tour vers le vigile, t'es censé être attrapé ») : un voleur qui
	-- croise le vigile est attrapé, quelle que soit leur vitesse. Test balayé (GuardService._LawCross) : l'approche la plus
	-- proche entre le pas d'avant et celui-ci, à la portée de capture, et non le seul relevé du moment ; la règle
	-- « Announced » d'a420 (pas de capture au passage) ne s'applique plus en V3. Une erreur sur le retard déplace le moment
	-- du croisement, jamais l'écart de côté : pas de capture à distance (défaut du Play de fusion99 : capture annoncée à 10
	-- et 14 studs). Le serveur n'apprend le croisement qu'un retard après le joueur (0,2 s à 67 ms de ping, 0,33 s à
	-- 200 ms), et un demi-tour à D se croise en 0,25 s : pour que la capture arrive au contact et non 20 à 30 studs plus
	-- loin, le client du joueur poursuivi retient sa marche dès qu'il touche l'image du vigile (ContactHold, plus bas).
	-- Le joueur attrapé est éjecté tout de suite
	-- (Eject), sans attendre le marqueur Impact de Catch, pour cacher le retard du réseau ; le vigile s'arrête derrière
	-- lui, il ne le traverse pas. Chez le joueur poursuivi, l'image du vigile reste derrière lui (ClientView.Display, a433).
	V3 = {
		HoldDistance = 24, -- V0 proposé (Cantin, 24/11) : distance de croisière (studs), à toutes les zones
		-- L-873 (Balance.ShortCorridor, map courte) : 24 × 0,5418 (couloir 1 320,8 au lieu de 2 437,6) = 13 ; posé plus bas.
		-- HoldSeconds ne change pas (plancher de temps contre le retard du réseau) : D = max(13, 0,5 × marche) ne baisse
		-- que sous 48 studs/s (porteur de la zone 1 au panneau : 24 → 20,2) ; au-dessus, l'écart tenu reste le même.
		HoldSeconds = 0.5, -- V0 proposé (Cantin, 24/11) : jamais moins que ce temps de course du voleur (s)
		ReturnGain = 1.5, -- V0 proposé (Cantin, 24/11) : par seconde (mesuré à 1,55 : l'écart en trop fond de moitié en 0,46 s)
		-- V0 proposé (Cantin, 24/11) : le surplus du retour vaut au plus 2,5 × la marche du voleur (vigile à 3,5 × au plus ;
		-- chez eux, 3,5 à 3,7 × sans plafond visible).
		ReturnSurplusFactor = 2.5,
		FleeLow = 0.5, -- V0 proposé (Cantin, 24/11) : part de sa marche sous laquelle le voleur « ne fuit plus »
		FleeHigh = 0.9, -- V0 proposé (Cantin, 24/11) : part de sa marche au-dessus de laquelle il « fuit »
		-- a487 (Cantin, 25/11 : « on n'arrive pas à se faire attraper par un vigile qui est plus rapide que nous » ; Play du
		-- 25/11 : vigile à 68,7 contre 60,7, 9 s de course sans capture). Le vigile visait le voleur lui-même
		-- (Humanoid:MoveTo sur sa position estimée) : il « arrivait » à son point entre deux visées (0,1 s), freinait,
		-- repartait, et sa vitesse moyenne ne dépassait donc jamais celle du voleur. Sur un voleur qui avance, il vise
		-- maintenant ce temps de course du voleur au-delà de lui, sur la même droite vigile → voleur (il reste derrière lui
		-- et coupe les virages comme avant) : AimLeadSeconds × la part de la vitesse du voleur qui l'éloigne du vigile
		-- (Guard/ChaseLaw.Lead ; à 60 studs/s : 30 studs), jamais en zone safe ni derrière un mur (moitié, quart, puis le
		-- voleur lui-même). Voleur arrêté ou qui revient vers lui : rien ne change. V0 proposé, absent du doc ; il faut plus
		-- que vitesse du vigile ÷ marche du voleur × le temps entre deux visées (0,1 à 0,3 s selon les images/s du
		-- serveur). Comme plus rien ne l'arrête alors à la place où le joueur se voit, sa vitesse y est bornée
		-- (Guard/ChaseLaw.Approach) : au plus la vitesse à laquelle le voleur s'éloigne + écart ÷ retard compensé
		-- (ClientView.Lag). Il arrive de moins en moins vite sur cette place et n'y passe jamais avant la capture, que le
		-- serveur décide un retard après son arrivée à portée ; à plus de quelques studs, rien ne change.
		-- 0 : la visée et la vitesse d'avant (le défaut revient).
		AimLeadSeconds = 0.5,
		-- Le client du joueur poursuivi retient sa marche au contact de l'image du vigile en poursuite V3 (attribut ChaseLaw
		-- du modèle ; client/Controllers/GuardViewController) : à Reach studs au plus à plat, même étage (ClientView.Display.
		-- HeightMax), sa direction de marche est mise à zéro (Humanoid:Move après le pas du ControlModule) pendant Seconds s au
		-- plus, le temps que la capture du serveur arrive ; sans capture, il repart, et rien ne le retient de nouveau avant
		-- Cooldown s. Ce n'est que de l'affichage : le serveur ne reçoit rien et décide seul ; un client qui l'enlève est
		-- attrapé quand même (au croisement), il voit seulement la capture arriver plus loin.
		ContactHold = {
			Enabled = true, -- V0 proposé (Cantin, 24/11) ; false : rien n'est retenu
			Reach = 3.25, -- V0 proposé (Cantin, 24/11) : studs (l'image s'arrête à Display.MinGap = 3 du joueur) ; ChaseContactReach : 2,25
			Seconds = 0.6, -- V0 proposé (Cantin, 24/11) : retenue au plus (s ; le retard compensé est plafonné à 0,6 s)
			Cooldown = 1, -- V0 proposé (Cantin, 24/11) : s avant une nouvelle retenue quand la capture n'est pas venue
		},
		-- Éjection du joueur attrapé, à la capture : LinearVelocity posée par le serveur (comme le coup d'avant), à
		-- l'opposé du vigile. Environ 0,5 s en l'air (0,2 s de poussée, puis la chute).
		Eject = {
			Enabled = true, -- V0 proposé (Cantin, 24/11) ; false : le coup d'avant, au marqueur Impact
			Speed = 40, -- V0 proposé (Cantin, 24/11) : studs/s à l'horizontale (le coup d'avant : 40)
			Up = 22, -- V0 proposé (Cantin, 24/11) : studs/s vers le haut
			Seconds = 0.2, -- V0 proposé (Cantin, 24/11) : durée de la poussée (s)
		},
		-- Option A (Cantin, 29/11) : la base du vigile de magasin de jour en V3 est Zones[zone].PanelCarrySpeed, la marche
		-- d'un porteur exactement au panneau, objet compris (zone 1 : à Speed 0), au lieu de Zones[zone].GuardSpeed (0,9 ×
		-- marche au panneau + 1, arrondi ; zone 1 : 26,8). En ligne droite, à pleine allure, avec l'objet : sous le panneau,
		-- il réduit l'écart (base − marche) ; au panneau et au-dessus, il le tient (D, le retour de Guard/ChaseLaw) ; arrêt
		-- ou demi-tour : capture (inchangé). Seulement la V3 du vigile de magasin : la V2 (PROD), le vigile de nuit, le
		-- policier, le conducteur, le témoin et le tutoriel ne changent pas. false : GuardSpeed comme avant.
		PanelBase = true,
		-- 01/12 (Cantin et le conseiller ; essai DEV, Features.ChaseRamp / ChaseRampDev, Guard/ChaseRamp) : sous le panneau
		-- seulement (r = Speed affichée ÷ panneau < 1, zones de Zones, jamais la zone 1), le vigile de magasin de jour
		-- ajoute une rampe de rapprochement après le début de la croisière stable : porteur à pleine course (Flee = 1), loi
		-- à LawSlack studs/s au plus au-dessus de sa base, vigile lancé (vitesse au sol ≥ marche − SpeedSlack). Sa vitesse
		-- monte alors en Seconds s jusqu'à la marche du porteur + Gain × (1 − r) (0,5 × : + 7,5 studs/s). Valeurs de
		-- l'essai, à trancher après (valeur et autres zones) ; simulation : tools/ironix/poursuite/traces-zone3.py.
		Ramp = {
			Zones = { [3] = true, [6] = true } :: { [number]: boolean }, -- zone 3 : référence (Cantin, 01/12) ; zone 6 : Play ciblé de la carte actuelle (01/12)
			Gain = 15, -- studs/s de rapprochement total à r = 0 (0,5 × : 7,5 ; 0,75 × : 3,75 ; 0,9 × : 1,5)
			Seconds = 1, -- montée de la rampe (s)
			LawSlack = 1.5, -- studs/s au-dessus de la base du vigile, au plus, pour le déclenchement
			SpeedSlack = 5, -- studs/s sous la marche du porteur, au plus, pour la vitesse au sol du vigile
			-- 01/12 (Cantin, zone 6 du DEV : « le panneau doit représenter le minimum pratique pour réussir une fuite
			-- propre ») : marge visée au lieu du rapprochement fixe (Guard/ChaseRamp). Le vigile règle son rapprochement
			-- pour arriver à AtPanel − Slope × (1 − r) studs d'écart au bord de la safe (r = Speed affichée ÷ panneau, tous
			-- les r) : au panneau, la safe de justesse (~5 à 6 studs d'écart, 2 à 3 au-delà de la portée de capture,
			-- simulé) ; 0,75 × et 0,5 × attrapés avant. Réglage gardé par Cantin le 01/12 (DEV ; PROD à décider ; rapport : docs/claude/poursuite/
			-- rampe-zones-simulation.md, tools/ironix/poursuite/rampe-zone6.py).
			Margin = {
				[6] = { AtPanel = 3.8, Slope = 120 },
			} :: { [number]: { AtPanel: number, Slope: number, LawSlack: number? } },
		},
		-- 03/12 (Cantin, Features.ChaseCloseFactor / …Dev) : sous le panneau, le vigile de magasin de jour se rapproche
		-- CloseFactor fois plus vite à même écart de Speed (vitesse = marche du porteur + CloseFactor × (loi et rampe −
		-- marche)) : attrapé environ 2 fois plus tôt. Exemple de Cantin : zone 6, 20T pour un panneau à 30T.
		CloseFactor = 2,
		-- Qui suit la V3 (false : sa règle d'avant, Apply plus bas).
		Apply = {
			StoreGuard = true, -- vigile de jour d'un magasin PNJ
			NightGuard = true, -- vigile de nuit
			Police = true, -- policier appelé par un témoin
		},
	},
	-- V0 Cantin 07/12 (« quand je fais demi-tour, je veux qu'il vienne à ma rencontre […] il doit réagir dès que mon
	-- changement de direction est confirmé, avancer vers l'endroit où nos trajectoires vont se croiser et m'attraper au
	-- passage. Si je reviens légèrement sur sa gauche, je veux le voir faire les quelques pas de côté qui me ferment le
	-- passage […] Un crochet assez large pour le contourner doit rester une vraie esquive ») : Features.ChaseIntercept /
	-- ChaseInterceptDev ; Shared/ChaseIntercept (calcul, serveur et client), Guard/Intercept (serveur),
	-- GuardViewController (client). Poursuite V3 du vigile de magasin de jour seulement.
	-- Causes lues dans le code (banc intercept, scénarios « …off ») : à la première image où le serveur apprend le
	-- demi-tour, la position estimée du voleur recule de 2 × sa marche × le retard compensé (68 studs à 100 studs/s) :
	-- dès que cette longueur dépasse la distance de croisière (toujours au-dessus de 36 studs/s en Studio), elle passe
	-- DERRIÈRE le vigile avant le croisement ; il visait ce point (et même au-delà : AimLeadSeconds) et la loi le croyait
	-- en fuite, écart sous D : il se retournait à sa vitesse de base. La capture « croisé » ne comptait qu'à ContactReach
	-- (3) studs entre centres, pour un vigile de 6 studs de large bras compris. Et le croisement vu par le joueur a lieu
	-- D ÷ (2 × marche) = 0,25 s après son demi-tour, avant que la réaction du vrai vigile puisse s'afficher chez lui
	-- (retard compensé : 0,34 s + 2 × ping) : seule son image, chez le joueur, peut réagir à temps.
	-- Allumé :
	--   1. le voleur « revient » quand sa course (au moins MinSpeedShare × sa marche) fait au plus TurnAngle degrés avec
	--      la droite qui va de lui au vigile tel qu'il le voit ; confirmé après ConfirmSeconds s de suite (une
	--      interception) ; fini ReleaseSeconds s après qu'il ne revient plus (croisé, reparti, arrêté). Entre la première
	--      image où il revient et la confirmation, le vrai vigile garde son point visé et sa vitesse (il ne se retourne
	--      plus vers une position estimée déjà passée derrière lui) ;
	--   2. pendant l'interception, le vrai vigile vise le point de rendez-vous à vitesses connues (lui : sa vitesse de la
	--      loi ; le voleur : sa course, depuis sa position estimée), au plus AimMaxSeconds s devant ; jamais derrière lui
	--      (la part en arrière du point est retirée : il reste un pas de côté, ou il s'arrête sur place), jamais plus loin
	--      que ce qu'il atteint avant le croisement ; la loi compte le voleur « qui revient » (vitesse max(base, marche),
	--      pas de retombée à la base avant le croisement) ;
	--   3. pas de côté : la place où le serveur juge le vigile vu, et son image chez le joueur poursuivi, se décalent
	--      vers la course du voleur de l'écart de côté, SideStepMax studs au plus, à SideSpeed studs/s, jamais à travers
	--      un mur (WallMargin) ; plus de décalage à FreezeGap studs du voleur ; l'écart refond à SideSpeed après ;
	--   4. capture au croisement mesurée sur le corps : de face, la portée de contact (ClientView.ContactReach, sinon la
	--      portée du vigile : inchangée) ; à l'épaule, la demi-largeur réelle du vigile, bras compris (mesurée sur son
	--      modèle : torse ÷ 2 + bras ; sinon GuardHalfWidth × son échelle) + ThiefHalfWidth, au moins la portée de face,
	--      au plus SideReachMax : 4 studs pour le vigile 1,5 fois plus grand du DEV, 3 à l'échelle 1 ; entre les deux, une
	--      ellipse le long du mouvement relatif. Chez le joueur, la retenue au contact (V3.ContactHold) suit la même
	--      forme, HoldSlack studs plus large à l'épaule ; le voleur ainsi retenu (arrêté contre le corps du vigile) est
	--      attrapé dans cette forme, 2 × HoldSlack plus large à l'épaule (sans cela il resterait retenu sans capture).
	--      Hors interception, toutes les portées restent celles d'avant.
	-- Un crochet reste une esquive s'il passe à plus de SideStepMax + la portée d'épaule + HoldSlack (6 + 4 + 0,25 : 10
	-- studs environ) de là où le joueur voit le vigile, s'il laisse au vigile moins de temps que ses pas de côté
	-- (SideSpeed), ou si sa course fait plus de TurnAngle degrés avec la droite vers le vigile (il n'est alors pas compté
	-- « qui revient »). Banc intercept : demi-tours décalés de 3,5 à 9,5 studs attrapés au passage, crochets de 11,5 studs
	-- et plus (ou partis à 45°) passés.
	Intercept = {
		TurnAngle = 45, -- V0 Cantin 07/12 (degrés) : sa course fait au plus cet angle avec la droite vers le vigile
		MinSpeedShare = 0.3, -- V0 Cantin 07/12 : part de sa marche ; plus lent, il ne « revient » pas (arrêt : StopCatch)
		ConfirmSeconds = 0.06, -- V0 Cantin 07/12 (s) : il revient depuis ce temps = demi-tour confirmé (environ 2 pas)
		ReleaseSeconds = 0.15, -- V0 Cantin 07/12 (s) : fin de l'interception après ce temps sans revenir
		AimMaxSeconds = 1, -- V0 Cantin 07/12 (s) : le rendez-vous est cherché au plus aussi loin dans sa course
		SideStepMax = 6, -- V0 Cantin 07/12 (studs) : pas de côté le plus grand
		SideSpeed = 40, -- V0 Cantin 07/12 (studs/s) : vitesse du pas de côté (6 studs en 0,15 s)
		FreezeGap = 4, -- V0 Cantin 07/12 (studs) : plus de pas de côté quand le voleur est aussi près
		WallMargin = 1.5, -- V0 Cantin 07/12 (studs) : le pas de côté s'arrête aussi loin d'un mur (demi-torse du grand vigile)
		ThiefHalfWidth = 1, -- demi-largeur du torse d'un joueur R15 (studs)
		GuardHalfWidth = 2, -- demi-largeur d'un R15 à l'échelle 1, bras compris, si le modèle ne se mesure pas (studs)
		SideReachMax = 5, -- V0 Cantin 07/12 (studs) : portée d'épaule la plus grande, quel que soit le modèle
		HoldSlack = 0.25, -- V0 Cantin 07/12 (studs) : la retenue chez le joueur dépasse d'autant la portée d'épaule
	},
	-- V0 Cantin 07/12 (« quand je m'arrête, je veux qu'il termine sa charge. En terrain dégagé, il doit arriver sur moi et
	-- m'attraper au contact visible. Aujourd'hui, il peut sembler collé à mon personnage alors que je peux encore
	-- repartir ») : Features.ChaseStopCatch / ChaseStopCatchDev ; Guard/StopCatch. Poursuite V3 du vigile de magasin de
	-- jour seulement.
	-- Cause lue dans le code (banc intercept, « arretoff ») : ni freinage (il court à au moins la marche du voleur jusqu'à
	-- ClientView.StandOff studs, puis s'arrête net) ni chemin : la capture « vue » attend que la place du vigile d'il y a
	-- tout le retard compensé (ClientView.Lag : 0,34 s + 2 × ping) soit à portée, alors que son image arrive au contact
	-- chez le joueur DisplaySeconds (0,12 s) + un aller après le vrai vigile : 0,22 s + 2 × ping « collé » sans capture.
	-- Allumé :
	--   1. voleur à l'arrêt (vitesse reçue sous ClientView.StillSpeed) depuis StillSeconds s : capture dès que la place du
	--      vigile d'il y a ClientView.DisplaySeconds s est à la portée de contact (inchangée), sans mur entre eux : elle
	--      arrive chez le joueur quand il voit le vigile au contact. Le serveur la décide sur l'état du joueur d'un
	--      retard plus tôt : chez lui (GuardViewController, Shared/ChaseIntercept.Committed), sa marche est donc retenue
	--      dès que cette capture est jouée, c'est-à-dire quand l'image du vigile, qui vient sur lui sans rien entre eux
	--      (ni mur, ni rayon, ni meuble bas), sera à portée dans moins de (retard compensé − DisplaySeconds) s : 0,22 s
	--      + 2 × ping. Repartir plus tôt reste une vraie fuite ;
	--      repartir dans ce dernier instant ne sauve plus (un client sans cette retenue est attrapé quand même) ;
	--   2. près d'un rayon : du même côté que lui (les deux rayons de vue libres), à DirectRange studs au plus, le vigile
	--      finit son approche tout droit même si toute sa largeur ne passe pas (Guard/Nav.Clear), sauf juste après une
	--      marche sur place (Nav.Forced : le chemin d'abord) ; séparés par le meuble : le contournement de GuardNavV2 ;
	--   3. sa vitesse horizontale est relevée à chaque pas : la plus haute des dernières ChargeMemory s (au moins
	--      ChargeMinSpeed studs/s) est écrite dans la sortie à la capture (« élan avant le freinage ») ; avec
	--      ThrowWithCharge, elle remplace la vitesse au choc (0 : il est déjà arrêté net) pour la projection du ragdoll
	--      (Guards.CatchRagdoll.V2, CatchThrowV2).
	StopCatch = {
		StillSeconds = 0.1, -- V0 Cantin 07/12 (s) : à l'arrêt depuis ce temps (le passage par zéro d'un demi-tour ne compte pas)
		DirectRange = 14, -- V0 Cantin 07/12 (studs) : approche finie tout droit quand il le voit, à cette distance au plus
		ChargeMinSpeed = 1, -- V0 Cantin 07/12 (studs/s ; comme Guards.CatchRagdoll.V2.GuardMinSpeed) : en dessous, pas d'élan
		ChargeMemory = 1, -- V0 Cantin 07/12 (s) : l'élan relevé est la plus haute vitesse de ce temps avant la capture
		-- V0 Cantin 07/12 : false = relevé seulement (demande : « pour qu'on connaisse son élan réel au moment de régler le
		-- ragdoll »). true : une capture à l'arrêt projette selon l'élan (45 à 67,5 studs au lieu de 22,5, le réglage du
		-- 06/12 « 2 fois moins fort » ayant été jugé sur des captures à vitesse 0).
		ThrowWithCharge = false,
	},
	-- V0 Cantin 07/12 soir (« je veux qu'il cherche systématiquement à me couper la route dès que je tourne, quelle que
	-- soit la largeur de mon virage. Si je passe, c'est parce que j'ai réussi à garder assez d'avance pour franchir le
	-- point d'interception avant lui. Aucun type de crochet ne doit garantir l'esquive […] La capture se produit au
	-- contact. Je veux voir le vigile entrer dans ma trajectoire et comprendre pourquoi il m'a eu ») :
	-- Features.ChaseCloseIntercept / ChaseCloseInterceptDev ; Shared/ChaseClose (calcul, serveur et client), Guard/Close
	-- (serveur), GuardViewController (client). Poursuite V3 du vigile de magasin de jour seulement. Allumé, ce bloc
	-- remplace Chase.Intercept (le pas de côté plafonné), qui reste la base de repli.
	-- Causes lues dans le code (banc close, scénarios « …off ») : à courte distance, le vrai vigile vise la position
	-- estimée du voleur en LIGNE DROITE (position reçue + sa course × le retard compensé : 11 studs à 32 studs/s, 34 à
	-- 100), et encore au-delà (V3.AimLeadSeconds). Pour un voleur qui tourne, ce point est dehors de sa courbe : le vigile,
	-- même plus rapide, court sur un cercle plus grand que celui du joueur et tourne autour de lui sans jamais venir à
	-- portée (vidéo de Cantin : 5,5 s et quatre tours devant la Confiserie, image du vigile à 8 à 10 studs). Le pas de
	-- côté de Chase.Intercept ne comptait que pour un voleur qui revient à 45° au plus de la droite vers le vigile, et
	-- plafonnait à 6 studs. Voleur arrêté : le vrai vigile, qui court là où le joueur le verra un retard plus tard, a déjà
	-- dépassé la position reçue quand le serveur apprend l'arrêt (de sa course × le retard − l'écart affiché : 8 à 23
	-- studs relevés) ; il est arrêté net là-bas, revient, et la capture attend ce retour (0,2 à 1,5 s).
	-- Allumé : le vigile que le joueur poursuivi VOIT est un « fantôme » calculé de la même façon chez lui (avec sa
	-- position du moment) et sur le serveur (avec la position reçue : la même suite un retard montant plus tard), et
	-- c'est lui que jugent les règles de capture :
	--   1. portée : RangeFactor × la distance de croisière D de la loi V3 (max(V3.HoldDistance, V3.HoldSeconds × marche) :
	--      30 studs jusqu'à 48 studs/s de marche, 62,5 à 100) ; au-delà, et pour un voleur qui fuit tout droit, la loi V3
	--      seule, inchangée (C'est sous cette distance que la ligne droite cède la main, et seulement si le voleur tourne) ;
	--   2. il s'engage après ConfirmSeconds s quand le voleur, à portée et sans rien entre eux, ne s'éloigne presque plus du
	--      vigile (il court de travers, revient ou s'arrête : la part de sa marche qui l'éloigne est sous EngageSide), ou
	--      vient de tourner : sa course a changé de plus de TurnJump degrés d'un coup il y a TurnMemory s au plus, ou a
	--      tourné d'au moins EngageTurn degrés depuis qu'il ne court plus droit (rotation d'au moins TurnMin rad/s, relevée
	--      sur TurnWindow s). Ce test ne regarde que la course du voleur : celui qui court tout droit garde la loi V3.
	--      Il reste engagé tant que le voleur tourne encore ou ne fuit pas droit devant lui (part sous EngageAway) ; il
	--      lâche ReleaseSeconds s après (ou au-delà de RangeRelease × la portée, ou dès qu'un mur les sépare) et rejoint
	--      le vrai vigile à ReturnSpeed studs/s (au moins ReturnRate × l'écart par seconde) ;
	--   3. engagé, il court vers le point d'interception : le plus tôt où, à la vitesse du duel, il touche le voleur sur
	--      sa course prévue (cap, vitesse et rotation du moment ; l'arc est prolongé TurnHorizon s au plus, puis tout droit ;
	--      recherche sur MeetSeconds s, par pas de MeetStep s). Il prend donc l'intérieur des courbes. Sans rencontre
	--      possible (voleur aussi rapide qui s'éloigne), il vise LeadSeconds s devant le voleur ; c'est la course qui
	--      décide : aucun seuil de largeur ;
	--   4. ses moyens sont ceux du vigile : la vitesse du duel (celle de la loi V3 pour un voleur qui ne fuit plus :
	--      max(sa base, la marche du voleur), CloseFactor compris sous le panneau ; publiée par le serveur dans l'attribut
	--      ChaseCloseSpeed du modèle) et une accélération bornée à vitesse ÷ AccelSeconds dans toutes les directions (pas en
	--      travers compris : à 50 studs/s, 417 studs/s² ; il tourne sans ralentir sur un rayon de vitesse × AccelSeconds, 6 studs à
	--      50 studs/s, et fait demi-tour en freinant puis en repartant, en 0,24 s) ;
	--      son corps tourne d'au plus TurnRate degrés par seconde (affichage) ;
	--   5. il n'entre jamais de lui-même à moins de ClientView.Display.MinGap studs du voleur (il s'y arrête net : le
	--      contact), ne traverse ni mur ni rayon (il s'arrête WallMargin studs avant), ne s'écarte jamais du vrai vigile de
	--      plus de max(OffsetMin, OffsetSeconds × sa vitesse) studs (sauf pour ne pas traverser le joueur en revenant vers
	--      lui : il reste alors au contact) ni de l'autre côté d'un mur vu de lui ;
	--   6. le vrai vigile court à la vitesse du duel vers la place où le fantôme sera dans le retard compensé + AimAhead s
	--      (voleur supposé garder sa course) : dès que le joueur garde sa course un retard durant, les deux se
	--      confondent ; ni distance de croisière ni arrêt net anticipé (ClientView.Imminent, Brake) tant qu'il est engagé ;
	--   7. capture : les règles d'avant, jugées sur la place du fantôme rejoué par le serveur (portée de contact de face
	--      ClientView.ContactReach ; au croisement, le corps : portée d'épaule mesurée, Chase.Intercept.ThiefHalfWidth,
	--      SideReachMax), jamais sans ligne libre (CatchReach.CanTouch). Chez le joueur, sa marche est retenue au contact
	--      du fantôme, HoldSlack studs plus tôt que la portée du serveur, jusqu'à l'arrivée de la capture ; le voleur ainsi
	--      retenu est attrapé dans cette forme, 2 × HoldSlack plus large. Voleur à l'arrêt depuis StillSeconds s : la capture
	--      est décidée quand le fantôme est à un retard compensé du contact (elle arrive au contact visible), et chez le
	--      joueur sa marche est retenue dès ce moment (repartir plus tôt reste une vraie fuite).
	Close = {
		RangeFactor = 1.25, -- V0 Cantin 07/12 soir : × la distance de croisière de la loi V3 (portée de l'interception)
		RangeRelease = 1.2, -- V0 Cantin 07/12 soir : × la portée ; engagé, il ne lâche qu'au-delà
		EngageSide = 0.5, -- V0 Cantin 07/12 soir (= V3.FleeLow) : part de sa marche qui l'éloigne sous laquelle il « ne fuit plus »
		EngageAway = 0.9, -- V0 Cantin 07/12 soir (= V3.FleeHigh) : part au-dessus de laquelle il « fuit droit devant lui »
		EngageTurn = 25, -- V0 Cantin 07/12 soir (degrés) : sa course a tourné d'autant = « il vient de tourner »
		ConfirmSeconds = 0.06, -- V0 Cantin 07/12 soir (s) : conditions réunies depuis ce temps (environ 4 images)
		ReleaseSeconds = 0.25, -- V0 Cantin 07/12 soir (s) : il lâche après ce temps de fuite droite
		TurnWindow = 0.15, -- V0 Cantin 07/12 soir (s) : la rotation de sa course est relevée sur ce temps
		TurnMinSpan = 0.03, -- s : en dessous, pas encore de rotation mesurée
		TurnMin = 0.5, -- V0 Cantin 07/12 soir (rad/s, 29°/s) : en dessous, il ne « tourne » pas
		TurnMax = 10, -- rad/s : borne de la rotation relevée
		TurnJump = 60, -- V0 Cantin 07/12 soir (degrés) : changement de cap d'un pas à l'autre compté comme un demi-tour
		TurnMemory = 0.4, -- V0 Cantin 07/12 soir (s) : un demi-tour compte comme « il vient de tourner » pendant ce temps
		TurnHorizon = 0.5, -- V0 Cantin 07/12 soir (s) : sa courbe est prolongée au plus ce temps, puis tout droit
		MeetSeconds = 1.5, -- V0 Cantin 07/12 soir (s) : l'interception est cherchée au plus aussi loin dans sa course
		MeetStep = 1 / 30, -- s : pas de cette recherche
		LeadSeconds = 0.35, -- V0 Cantin 07/12 soir (s) : sans interception possible, il vise aussi loin devant le voleur
		AccelSeconds = 0.12, -- V0 Cantin 07/12 soir (s) : temps pour prendre sa vitesse (accélération = vitesse ÷ ce temps)
		TurnRate = 540, -- V0 Cantin 07/12 soir (degrés/s) : rotation de son corps à l'écran
		WallMargin = 1.5, -- V0 Cantin 07/12 soir (studs) : il s'arrête aussi loin d'un mur (demi-torse du grand vigile)
		OffsetMin = 10, -- V0 Cantin 07/12 soir (studs) : écart permis entre le fantôme et le vrai vigile, au moins
		OffsetSeconds = 0.4, -- V0 Cantin 07/12 soir (s) : ou ce temps de sa course (40 studs à 100 studs/s)
		ReturnSpeed = 40, -- V0 Cantin 07/12 soir (studs/s) : retour du fantôme sur le vrai vigile
		ReturnRate = 6, -- V0 Cantin 07/12 soir (par seconde) : un grand écart fond plus vite
		HoldSlack = 0.25, -- V0 Cantin 07/12 soir (studs) : la retenue chez le joueur dépasse d'autant la portée du serveur
		StillSeconds = 0.1, -- V0 Cantin 07/12 soir (s) : voleur à l'arrêt depuis ce temps (comme StopCatch.StillSeconds)
		AimAhead = 0.2, -- V0 Cantin 07/12 soir (s) : le vrai vigile vise la place du fantôme dans le retard compensé + ceci
		ForecastStep = 1 / 30, -- s : pas du calcul de cette place
		ArriveSlack = 1.5, -- V0 Cantin 07/12 soir (studs) : fantôme au contact, vrai vigile aussi près de lui : arrêt net
		-- Le vrai vigile, parti là où la ligne droite le menait, court plus vite que la vitesse du duel pour revenir sous
		-- son fantôme : + CatchupGain × l'écart à la place où il devrait être (par seconde), au plus CatchupMax × la vitesse
		-- du duel. Ce surplus ne déplace pas le fantôme (la course se joue à la vitesse du duel) : il réduit seulement
		-- l'écart entre ce que voient le joueur poursuivi et les autres.
		CatchupGain = 1.5, -- V0 Cantin 07/12 soir (par seconde ; comme V3.ReturnGain)
		CatchupMax = 0.5, -- V0 Cantin 07/12 soir : part de la vitesse du duel
		-- Chez le joueur attrapé, le fantôme finit sa charge et reste au contact HoldSeconds s (l'image ne repart pas vers le
		-- vrai vigile : c'est lui qui la rejoint, Guard/Close.Settle) ; puis ce qui reste d'écart fond comme d'habitude.
		HoldSeconds = 1.5, -- V0 Cantin 07/12 soir (s)
		-- Cantin 11/12 (Features.ChaseCatchHoldFix : « il se téléporte quand il m'attrape ») : après la capture, chez le joueur
		-- attrapé, l'image rejoint le vrai vigile à au plus ce nombre de studs/s (au lieu de max(ReturnSpeed, écart ×
		-- ReturnRate), 180 à 450 studs/s pour 30 à 75 studs d'écart) ; = ReturnSpeed : un petit écart fond comme avant.
		CatchReturnSpeed = 40, -- V0 proposé (Cantin, 11/12) : studs/s, une course de vigile
		-- Relevé [ChaseLog] (temporaire) : une ligne par contact ou quasi-contact, quand le voleur passe à LogNear × la
		-- portée d'épaule de la place jugée (ou est attrapé).
		LogNear = 1.5,
		-- V0 Cantin 08/12 (Features.ChaseCloseSmooth / ChaseCloseSmoothDev : « sur la route dégagée, de petits changements
		-- gauche-droite font pivoter le vigile et donnent l'impression qu'il freine puis repart […] je veux qu'un petit écart
		-- entraîne une correction fluide ») : un écart de cap n'engage le fantôme que s'il tient ; le retour vers lui et le
		-- demi-tour engagent tout de suite, comme avant ; au lâcher, le vrai vigile ne retombe pas d'un coup à la vitesse de la loi.
		Smooth = {
			HoldSeconds = 0.3, -- V0 : écart d'au moins EngageTurn degrés, du même côté, tenu ce temps avant d'engager (s)
			StraightSeconds = 0.3, -- V0 : son cap de référence ne suit sa course qu'après ce temps sans tourner (s)
			Decel = 40, -- V0 : après un engagement, la vitesse du vrai vigile baisse d'au plus autant par seconde (studs/s²)
			DecelSeconds = 1, -- V0 : pendant ce temps après le dernier pas engagé (s)
			AimSeconds = 0.25, -- V0 : position estimée du voleur et direction de sa course lissées avec cette constante de temps pour le point visé de la loi V3 (s)
		},
	},
	-- Vague 72 (a241, L-219 point 2, Clément : « je casse la boutique, je rentre, je ressors : pas de poursuite ») :
	-- un intrus (entré dans Bounds après la casse) qui en ressort SANS objet avant la fin du chrono « HEIST » est
	-- poursuivi tout de suite par le vigile du magasin (GuardService.ChaseIntruder, depuis le GuardSpawn), comme
	-- l'intrus resté dedans à la fin du chrono : Balance.Guard.IntruderChaseTime s de poursuite, sans fin s'il prend un
	-- objet. false : la règle d'avant (Cantin, 2026-11-13 : sorti sans rien, c'est fini pour lui, aucun vigile).
	-- Le casseur resté dehors (jamais entré) n'est pas concerné. V0 proposé, absent du doc.
	ChaseOnEmptyExit = true,
	-- a249 (Cantin, 2026-11-17, L-235 décision 1 : garder « Hold », mais une ruée nettement moins forte, sans l'effet
	-- « très vite puis très lent », et le vigile ne lâche jamais prise). Play du 17/11 : la ruée (RushWalkFactor × la
	-- marche, ≥ RushMinSpeed : 156 à 329 studs/s) freinait à RushBrake (1 000 studs/s²) alors que le Humanoid ne freine
	-- qu'à ≈ 700 : il finissait à 8 à 9 studs au lieu de 14, jusqu'à 2,4 studs (capture) si le voleur ralentissait.
	-- SpringReturn = true : le vigile du magasin (Apply.StoreGuard) ne fait plus de ruée. Sa vitesse est toujours
	--   marche du voleur + rapprochement + un surplus selon l'écart à la distance prévue (GuardService.springSpeed) :
	--   loin, au plus (SpringMaxFactor − 1) × la marche ; en arrivant, il freine à SpringBrake, puis le rappel
	--   (HoldRecallGain, HoldRecallMax) sur les 4 derniers studs, sans à-coup ; au-dessus du minimum, il garde
	--   HoldDistance studs et revient dès que le voleur s'éloigne (jamais d'abandon). Sur un voleur qui ralentit ou
	--   s'arrête, le plafond d'arrivée (ApproachBrake) freine à SpringBrake au lieu de RushBrake.
	--   false : la ruée d'avant. Vigile de nuit, policier, conducteur : la ruée, inchangée (ils attrapent toujours).
	SpringReturn = true,
	SpringMaxFactor = 1.5, -- V0 proposé, absent du doc : au plus × la marche du voleur (ruée d'avant : 3,9)
	SpringBrake = 20 * K * K, -- V0 proposé, absent du doc (studs/s², × k² : 80), bien sous ce que freine un Humanoid
	-- a249 (Cantin, 2026-11-18 : « plus vite de loin ») : Play de fusion68, 10 à 11 s entre la prise et le vigile à
	-- 14 studs (zone 1 : 11,15 s ; zone 5 : 10,11 s ; profil rapide, 76 studs/s avec l'objet), le vigile ne regagnant
	-- que (SpringMaxFactor − 1) × la marche = 38 studs/s. SpringFar = true (en retour doux) : loin du voleur, au plus
	-- SpringFarFactor × la marche, atteint à SpringFarDistance studs et au-delà ; en approchant, il redescend en continu
	-- (au plus SpringFarBrake studs/s²) jusqu'à SpringMaxFactor × la marche, puis le freinage SpringBrake et la tenue à
	-- HoldDistance d'avant : ni à-coup, ni longue approche au ralenti. Si un freinage plus doux que SpringFarBrake suffit
	-- pour atteindre SpringFarFactor à SpringFarDistance, il le prend ; sinon il ne l'atteint qu'un peu plus loin (profil
	-- rapide : ≈ 63 studs). false : au plus SpringMaxFactor × la marche, à toute distance.
	SpringFar = true,
	SpringFarFactor = 2.5, -- V0 (Cantin : ≈ 2,5 × la marche, de loin)
	SpringFarDistance = 40, -- V0 (Cantin : au-delà d'≈ 40 studs)
	SpringFarBrake = 40 * K * K, -- V0 proposé, absent du doc (studs/s², × k² : 160), toujours sous ce que freine un Humanoid
	-- a249 (Plays du 18/11 : le vigile mettait ≈ 3,3 à 4 s à sortir du magasin, autour de Shelf_A_Spine ; il allait de
	-- point en point du chemin, tous les 4 studs, à ≈ 40 studs/s réels pour 114 de WalkSpeed). Derrière un
	-- obstacle, le vigile vise le plus loin des PathLookahead points suivants du chemin qu'il peut joindre tout droit
	-- (rayons au centre, aux genoux et sur ses flancs, même hauteur de sol, jamais au-delà d'un saut ni par la zone
	-- safe) : il coupe les coins au lieu de s'arrêter à chaque point. 0 : point par point, la règle d'avant.
	PathLookahead = 8, -- V0 proposé, absent du doc
	-- a249 (L-235 décision 2) : le vigile du magasin part StartDelay s après la prise (apparition, objet ramassé au
	-- sol ; avant : 0,5 s, toujours le délai du vigile de nuit, du policier et du conducteur). WaitAfterReveal : après
	-- la cinématique d'ouverture (RevealProtected), tout poursuivant figé repart StartDelay s plus tard, sans capture
	-- avant (false : il repartait tout de suite).
	StartDelay = 1, -- V0 (Cantin : 1 s)
	WaitAfterReveal = true,
	-- a249 (Play de fusion67, petit chef 2 : le vigile de nuit attrape, puis le vigile de jour « rattrape » 1,3 s
	-- après) : un joueur attrapé (immobilisé par une capture, ou attrapé la nuit et pas encore renvoyé) n'est plus
	-- poursuivi ; les autres poursuivants abandonnent. false : la règle d'avant (deux captures possibles).
	OneCatchAtATime = true,
	-- a249 (Play de fusion68 : à la Supérette, un voleur coincé contre un rayon n'a jamais été attrapé, plus de 40 s ;
	-- le vigile était à 2,2 studs, à portée, mais le bout du rayon (Shelf_A_EndA, 0,3 stud) coupait chaque rayon de
	-- CatchReach.CanTouch, et le chemin ne menait pas plus près). StuckCatch = true : un voleur à portée de capture
	-- (CatchReach.InRange, sa position sur le serveur) qui n'a pas bougé de StuckMoveMax studs à l'horizontale depuis
	-- StuckCatchTime s est attrapé même sans ligne de vue (« coincé ») ; il pousse contre l'obstacle mais n'avance pas,
	-- il est approché et attrapé comme un voleur arrêté (le plafond d'arrivée compte sa vitesse lue pour 0). Sans ligne
	-- de vue, seulement si le vigile est bloqué lui aussi (pas bougé de StuckMoveMax studs depuis StuckCatchTime s), au
	-- même étage (StuckHeightMax studs d'écart au plus) et derrière un panneau mince : la ligne entre eux ne traverse pas
	-- plus de StuckWallMax studs de pièces qui bloquent (bout de rayon 0,3, dos 0,45 ; jamais un mur de 1 stud ni un
	-- plancher : banc a146). Vigile du magasin, policier, conducteur ; le vigile de nuit garde la ligne
	-- de vue. false : la règle d'avant (ligne de vue exigée).
	StuckCatch = true,
	StuckCatchTime = 0.3, -- V0 proposé, absent du doc (s)
	StuckMoveMax = 1, -- V0 proposé, absent du doc (studs)
	StuckWallMax = 0.75, -- V0 proposé, absent du doc (studs)
	StuckHeightMax = 3, -- V0 proposé, absent du doc (studs, entre les deux HumanoidRootPart)
	-- a250 (Play de fusion68, Confiserie : attrapé « coincé » à travers la porte vitrée DoorGlass_L, 0,3 stud) : le
	-- panneau mince doit être un rayon des deux côtés, c.-à-d. la pièce touchée par chaque rayon (ou un de ses parents)
	-- a un nom qui commence par StuckThinPrefix ; une porte, une vitrine, un mur, un frigo ou un comptoir reste un mur,
	-- quelle que soit son épaisseur. "" : tout panneau de StuckWallMax studs au plus (la règle d'avant).
	StuckThinPrefix = "Shelf", -- V0 proposé, absent du doc (rayons des magasins : Shelf_A_EndA, Shelf_WallL_Back…)
	-- a250 (Play de fusion68 : un vigile qui marchait encore à 3 studs/s vers un voleur arrêté passait pour bloqué) ;
	-- a250b (Play de fusion69 : le voleur coincé derrière Shelf_A_EndA attendait 1,4 s de plus) : en terrain ouvert
	-- (la ligne entre eux ne touche rien), le vigile n'est bloqué que si, sur les dernières StuckCatchTime s (fenêtre
	-- glissante), il a parcouru au plus StuckMoveMax studs et au plus StuckProgressShare de ce que sa marche (au moins
	-- ApproachMinClosing) lui ferait parcourir ; derrière un panneau de rayon (StuckThinPrefix), StuckMoveMax studs
	-- suffisent (il longe le rayon). 0 : seulement StuckMoveMax depuis son dernier mouvement (la règle d'avant).
	StuckProgressShare = 0.25, -- V0 proposé, absent du doc
	-- a250 (Play de fusion68, Supérette : voleur coincé derrière Shelf_A_EndA attrapé 3,3 à 3,4 s après l'arrivée du
	-- vigile, qui contournait le rayon à 3-10 studs/s) : quand le vigile suit un chemin, le plafond d'arrivée
	-- (ApproachBrake) mesure d sur la longueur du chemin qui reste, jamais moins que la ligne droite : il ne freine plus
	-- dans le détour comme s'il était déjà arrivé. false : d en ligne droite (la règle d'avant).
	ApproachAlongPath = true, -- V0
	-- a250b (Play de fusion69, Supérette : le même voleur attrapé 4,2 s après les 14 studs, le vigile freinant à
	-- ApproachBrake tout le détour) : voleur arrêté (StuckMoveMax en StuckCatchTime s) et hors de vue du vigile (son
	-- dernier pas de pilotage passait par un chemin) : il ne voit pas arriver le vigile, le plafond d'arrivée freine à
	-- ApproachBrakeHidden (studs/s² réels) au lieu d'ApproachBrake, sauf s'il l'a vu arrêté depuis son dernier
	-- mouvement ; et sur un voleur arrêté, le plafond ne remonte plus (chemin recalculé). 0 : ApproachBrake partout
	-- et plafond libre (la règle d'avant).
	ApproachBrakeHidden = 20, -- V0 proposé, absent du doc (studs/s²)
	-- a250b (même Play : sauté 4,5 studs avant la table Promo_A, retombé à son pied, 0,7 s à s'y hisser) : au point de
	-- saut d'un chemin, le vigile saute quand l'obstacle à hauteur de genou est à moins de WalkSpeed × PathJumpLead
	-- + 1 stud devant lui, ou à 2 studs du point. 0 : dès qu'il vise le point (la règle d'avant).
	PathJumpLead = 0.3, -- V0 proposé, absent du doc (s)
	-- a252 (Play de fusion69 b, Supérette : sauté 3,9 à 4 studs avant Promo_A, 0,5 s en l'air, car WalkSpeed 14,4 × 0,3
	-- = 4,3 studs) : l'avance WalkSpeed × PathJumpLead est plafonnée à PathJumpLeadMax studs (le « + 1 stud » reste).
	-- 0 ou absent : sans plafond (la règle d'avant).
	PathJumpLeadMax = 1.5, -- V0 proposé, absent du doc (studs)
	-- f70c3 (Play de diagnostic de fusion70, Supérette : le chemin du vigile passait toujours par-dessus la table basse
	-- Promo_A, 5,4 × 1,9 × 2,2 ; il y montait, sautait à +7 studs, et le voleur qui pousse derrière Shelf_A_EndA était
	-- attrapé en 2,02 s pour 2) : server/Services/Guard/PathAvoid pose au démarrage un PathfindingModifier (Label) sur
	-- chaque pièce d'un magasin PNJ (tag NPCStore) dont le nom, ou celui d'un parent, commence par un des Prefixes ;
	-- l'agent des vigiles paie Cost fois plus cher chaque stud dessus : il contourne ces présentoirs bas et n'y monte
	-- que s'il n'y a pas d'autre passage ; en coupant les coins d'un chemin, il teste aussi ses flancs à hauteur des
	-- genoux (il ne rogne plus le coin d'une table basse). Enabled = false : rien de tout ça (la règle d'avant).
	-- JumpMargin : un saut de chemin monte de la marche à franchir (point d'arrivée moins point de saut) + JumpMargin
	-- studs, au moins JumpMin, jamais plus que le saut du rig ; saut sans marche à monter : le saut du rig.
	-- 0 : toujours le saut du rig (7,2 studs, la règle d'avant).
	-- f70c3b (Play de rejeu de fusion71 : 24 pièces marquées, mais le vigile sautait encore sur Promo_A depuis 2 studs
	-- de son bord ; le modificateur posé sur la pièce ne couvre pas son dessus) : chaque pièce marquée reçoit aussi un
	-- volume invisible (ni collision, ni rayon, ni contact) de son empreinte, de son bas jusqu'à Headroom studs au-dessus
	-- d'elle, avec le même Label ; Cost = math.huge : l'agent ne passe jamais par là (ni dessus ni par un saut). En plus,
	-- aucun saut de chemin dont le point de saut ou le suivant est à moins de JumpNear studs d'une pièce marquée.
	PathAvoid = {
		Enabled = true, -- V0 : contournement des présentoirs bas
		Prefixes = { "Promo_" }, -- V0 proposé, absent du doc (question à Clément : d'autres présentoirs bas ?)
		Label = "GuardAvoid", -- nom de la zone pour PathfindingService (Costs de l'agent)
		Cost = math.huge, -- V0 proposé, absent du doc (× le coût d'un stud de sol ; math.huge : interdit)
		Headroom = 4, -- V0 proposé, absent du doc (studs au-dessus de la pièce couverts par le volume)
		JumpNear = 3, -- V0 proposé, absent du doc (studs ; 0 : pas d'interdiction de saut)
		JumpMargin = 2, -- V0 proposé, absent du doc (studs)
		JumpMin = 3, -- V0 proposé, absent du doc (studs)
	},
	-- f70c3b (T-217, Play de rejeu de fusion71, Kiosque : en poursuite directe dans la rue, le vigile percutait le
	-- lampadaire Lamp_S1, 1,35 stud de large, et passait de 93 à 49 studs/s en une image) : en vue, avant chaque MoveTo
	-- vers le point visé (GuardService chaseInSight), server/Services/Guard/Sidestep tire des rayons le long de ses
	-- flancs (à hauteur du centre et des genoux). Si l'un touche un obstacle fin (pièce qui collisionne, au plus ThinMax
	-- studs en X et en Z), il vise d'abord un point Beyond studs après l'obstacle, décalé de son côté libre du plus petit
	-- multiple de ShiftStep (au plus ShiftMax) qui laisse son couloir libre. Murs et gros obstacles : rien ne change.
	-- Enabled = false : droit sur le point visé (la règle d'avant).
	Sidestep = {
		Enabled = true, -- V0 : contournement des poteaux en poursuite directe
		ThinMax = 3, -- V0 proposé, absent du doc (studs)
		Beyond = 1.5, -- V0 proposé, absent du doc (studs)
		ShiftStep = 0.5, -- V0 proposé, absent du doc (studs)
		ShiftMax = 4, -- V0 proposé, absent du doc (studs)
	},
	-- a252 (L-244, Clément, 2026-11-18 : « on voit notre personnage tomber, et après le vigile récupère l'objet ») : quand
	-- l'objet porté revole sur son rayon après une capture par le vigile d'un magasin PNJ (capture dans son magasin, ou
	-- Chase.ReturnToShelfAfterCatches-ième capture), il passe d'abord par la main du vigile (server/Services/Guard/
	-- CatchPickUp) : au coup (marqueur Impact de Catch), l'objet tombe au sol entre les deux, le vigile joue PickUp et le
	-- prend en main au marqueur Grab, le tient, puis l'objet revole sur son rayon depuis sa main ; le joueur reste au sol
	-- (Knockdown arrêtée sur son marqueur Land, ChaseController) jusque-là, puis joue GetUp. Rien ne change aux règles
	-- (étourdissement, pertes) ; l'objet revient sur son rayon au plus MaxAfterImpact s plus tard qu'avant.
	CatchPickUp = {
		Enabled = true, -- V0 : interrupteur (false : l'objet revole dès la capture, comme avant)
		-- V0 false (question à Clément) : true = le vigile ramasse à CHAQUE capture d'un objet de magasin PNJ, dans la rue
		-- aussi, et l'objet revole toujours sur son rayon (aujourd'hui, dans la rue, il reste au sol, gardé par le
		-- vigile, et n'importe qui peut le reprendre : décision de Cantin du 13/11).
		Always = false,
		Reach = 2.5, -- V0 : l'objet tombe à 2,5 studs devant le vigile, vers le joueur (studs)
		FallTime = 0.3, -- V0 : durée de la chute (s)
		FallArc = 1.5, -- V0 : hauteur de l'arc de la chute (studs)
		PickUpDelay = 0.2, -- V0 : le vigile se baisse 0,2 s après le coup (s)
		GrabFallback = 0.5, -- V0 : PickUp absente (ou sans marqueur Grab) : en main 0,5 s après le début du geste (s)
		HoldTime = 0.4, -- V0 : il le tient 0,4 s, puis l'objet revole (s)
		HandMaxSize = 3, -- V0 : un objet plus grand est réduit à 3 studs (plus grand côté) dans sa main
		MaxAfterImpact = 1.6, -- V0 : l'objet revole au plus tard 1,6 s après le coup (étourdissement : 2,4 s)
		MaxAfterCatch = 2.2, -- V0 : sans coup (joueur protégé par sa cinématique), au plus tard 2,2 s après la capture
	},
	-- a252 (L-244) : la caméra de la capture (CatchSceneController) : plan large de côté qui montre le joueur et celui qui
	-- l'attrape en entier, puis retour. Toujours en deçà d'un mur s'il le peut ; sinon derrière, et tout ce qui reste
	-- entre la caméra et les deux corps devient transparent pour ce joueur (LocalTransparencyModifier), puis revient.
	-- Enabled = false : le plongeon d'avant (HeistFeel.Catch.Dive*).
	CatchShot = {
		Enabled = true, -- V0
		MoveTime = 0.35, -- V0 : la caméra glisse vers le plan large (s)
		Margin = 3, -- V0 : marge autour des deux corps (studs)
		BodyHeight = 7, -- V0 : hauteur à cadrer (vigile jusqu'à 1,4 × un R15) (studs)
		FocusRise = 0.5, -- V0 : point visé au-dessus du milieu des deux HumanoidRootPart (studs)
		Rise = 1.5, -- V0 : caméra au-dessus du point visé (studs)
		MinDistance = 9, -- V0 (studs)
		MaxDistance = 30, -- V0 (studs)
		SideAngle = 25, -- V0 : en plus du plein côté, essais à ± 25° (degrés)
		WallPad = 0.6, -- V0 : distance gardée devant un mur (studs)
		Fade = 0.8, -- V0 : LocalTransparencyModifier des pièces qui gênent
		MaxHidden = 40, -- V0 : pièces cachées au plus
		Recheck = 0.1, -- V0 : nouveau test des gêneurs toutes les 0,1 s
	},
	-- a252 (L-245 et L-238 c ; Clément, 2026-11-18 : « le vigile de nuit renvoie vers la base ») : le vigile de nuit renvoie
	-- déjà à la boutique après Arrest (NightCycleService.SendHome). La reprise 5,9 s plus tard vue au Play du 17/11 suivait
	-- une capture par le VIGILE DU MAGASIN, la nuit, qui laissait le joueur dans le couloir. V0 (question à Clément) : true =
	-- une capture par le vigile d'un magasin la nuit, dans le couloir, renvoie aussi à la boutique, DayCatchAtNightDelay s
	-- après le coup (pertes inchangées) ; false = relâché sur place (la règle d'avant).
	DayCatchAtNightSendsHome = true,
	DayCatchAtNightDelay = 2, -- V0 (s ; après le ramassage de l'objet, avant la fin de l'étourdissement, 2,4 s)
	-- a249 : diagnostic de la poursuite dans la sortie (aussi hors Studio) : chaque seconde, la distance, la phase,
	-- la distance prévue et les parts de la vitesse du vigile ; à chaque capture, la distance, le temps depuis
	-- l'apparition et dedans/dehors. En Studio, workspace:SetAttribute("ChaseDebug", true) fait de même.
	Debug = false,
	-- a277 (L-249, L-238 a, Clément : « Run est faite pour une course normale ») : course du vigile de magasin
	-- (server/Services/Guard/Gait). Au-dessus de FromFactor × sa course normale (la vitesse de poursuite de sa zone), il
	-- joue Sprint au lieu de Run ; il revient à Run sous BackFactor × (écart pour ne pas alterner sans cesse). Vitesse de
	-- lecture de Sprint = WalkSpeed / (Reference × échelle du modèle), bornée de RateMin à RateMax (comme Run). Sprint
	-- absente du modèle (pas encore livrée : orange au ContractChecker) ou Enabled = false : Run, comme avant.
	Sprint = {
		Enabled = true, -- V0
		FromFactor = 1.3, -- V0 proposé (Cantin, 23/11), absent du doc
		BackFactor = 1.15, -- V0 proposé (Cantin, 23/11), absent du doc
		-- V0 proposé (Cantin, 23/11), à confirmer par Clément : la vitesse au sol (studs/s, échelle 1) pour laquelle Sprint
		-- est faite (Run : ~20, Walk : ~10).
		Reference = 30,
		RateMin = 0.6, -- comme Run (GuardService GAIT_SPEED_MIN)
		RateMax = 1.6 * K, -- comme Run (GuardService GAIT_SPEED_MAX)
		Fade = 0.2, -- V0 proposé (Cantin, 23/11) : fondu entre Run et Sprint (s)
	},
	-- Cantin 10/12 (Features.ChaseResumeCalm / …Dev, Guard/ChaseResume ; bug 2 de docs/claude/notes/2026-12-10_poursuite-bugs.md :
	-- « poursuite V3 de … à 139.1 studs/s (écart 80.2, distance de croisière 37.8, sa marche 75.5) »). Le 139 vient du
	-- retour de la loi V3 (Guard/ChaseLaw.Speed) : marche + ReturnGain × (écart − D) = 75,5 + 1,5 × (80,2 − 37,8) = 139,1,
	-- plafonné seulement à 3,5 × la marche (264). À la reprise d'un objet tombé (GuardService.retarget), l'écart vient de la
	-- projection en ragdoll (45 à 100 studs, Guards.CatchRagdoll.V2) : le vigile le rattrapait d'un bond.
	-- Allumé, vigile de magasin de jour en poursuite V3 :
	--   1. reprise : la loi compte l'écart au plus à la distance de croisière D tant qu'il ne l'a pas retrouvée (pas de
	--      surplus du retour) ; il repart à sa vitesse normale de poursuite (max(base, marche) si le voleur s'arrête ou
	--      revient, sa base ou la marche du voleur s'il fuit) ; D retrouvée une fois : la loi d'avant ;
	--   2. toute la poursuite (fantôme d'interception engagé excepté, inchangé) : WalkSpeed au plus ZoneCapFactor ×
	--      Zones[zone].GuardSpeed (la « vitesse de zone » du relevé [CatchThrowV2]), et, avec KeepUpWithThief, jamais
	--      moins que la marche du voleur (il le tient encore à D au panneau et au-dessus : option A du 29/11).
	-- Coupé : la loi d'avant, exactement.
	Resume = {
		-- V0 : 1,3, le haut de la plage prévue pour le vigile dans le code : Sprint.FromFactor (« au-dessus de 1,3 × la vitesse
		-- de poursuite de sa zone, il sprinte ») et le dernier point de Guards.CatchRagdoll.V2.Points (Ratio 1,3 : la
		-- projection plafonne au-delà). Zone 2 : 1,3 × 41,6 = 54 studs/s ; au panneau (marche 39,6) le surplus de retour
		-- garde 14 studs/s. À régler par Cantin.
		ZoneCapFactor = 1.3,
		-- V0 : true (garde l'option A : jamais plus lent que le voleur plus rapide que le plafond) ; false : plafond strict.
		KeepUpWithThief = true,
	},
	-- Qui suit cette règle (false : la vitesse d'avant, voir l'en-tête).
	Apply = {
		StoreGuard = true, -- vigile de jour d'un magasin PNJ
		NightGuard = true, -- vigile de nuit
		Police = true, -- policier appelé par un témoin
		TruckDriver = true, -- conducteur du camion
	},
}

-- a486 (économie « B/T », Config/Economy) : avec la table 2, le minimum de la zone 1 vaut 60 (le tapis y donne 6
-- crédits par seconde : 10 s de tapis au niveau 1 = 60). Remplacé ici, après coup : la ligne Zone1SpeedRequired plus
-- haut reste la table 1.
if ECO ~= nil then
	assert(type(ECO.Zone1SpeedRequired) == "number", "Config/Chase : Zone1SpeedRequired absent de Config/Economy")
	Chase.Zone1SpeedRequired = ECO.Zone1SpeedRequired
end

-- 28/11 (Features.ChaseContactReach, ou ChaseContactReachDev dans le jeu DEV ; CONTACT plus haut) : capture seulement au
-- contact. V0 de Cantin (28/11), à confirmer en Play. Remplacé ici, après coup : les lignes plus haut restent les
-- valeurs de l'interrupteur éteint.
if CONTACT then
	local view = Chase.ClientView
	view.ContactReach = 3 -- studs : capture « vue », croisement V3 et arrêt Imminent (au plus la portée du vigile, 4)
	view.StandOff = 2 -- studs : sous ContactReach
	view.Contact.AnnounceMax = 4 -- studs à l'écran du joueur quand la capture lui arrive, au plus
	view.Display.MinGap = 2 -- studs (= StandOff ; la capture se voit entre 2 et 3 studs, ContactReach)
	Chase.V3.ContactHold.Reach = 2.25 -- studs (l'image s'arrête à Display.MinGap = 2 du joueur)
end

-- T-116 (Features.ChasePingRoundTrip, ou …Dev dans le jeu DEV ; ROUND_TRIP plus haut) : GetNetworkPing = aller-retour,
-- retard compensé = ping × 1 (GuardService, Guard/ClientView, Shared/ChaseIntercept et ChaseClose). Éteint : × 2.
if ROUND_TRIP then
	Chase.LagPingFactor = Chase.LagPingFactorRoundTrip
end

-- L-979 (Cantin, 22/12 ; Features.Zone2Sign / Zone2SignDev, table 2 seulement, comme le seuil de Config/Zones.ZONE2_SIGN) :
-- la rampe couvre aussi la zone 2, avec une marge visée comme la zone 6. LawSlack propre à la zone : le trajet dure
-- 4 s, le vigile n'y atteint presque jamais sa croisière stable ; il règle donc sa course dès qu'il est lancé. V0 réglés au
-- modèle (tools/ironix/poursuite/rampe-zone2.sh) : au panneau, la zone safe avec une vingtaine de studs d'avance au
-- pire départ mesuré ; aux 9/10 du panneau, attrapé si le vigile sort en 1 s. Réglé pour le panneau à 3 000 (L-995).
if ECO ~= nil and switchOn("Zone2Sign") then
	Chase.V3.Ramp.Zones[2] = true
	Chase.V3.Ramp.Margin[2] = { AtPanel = 18, Slope = 260, LawSlack = 1_000 }
end

-- L-873 (Features.ShortCorridor / ShortCorridorDev, Balance.ShortCorridor) : map courte ; voir V3.HoldDistance plus haut.
if Balance.ShortCorridor == true then
	Chase.V3.HoldDistance = 13
end

export type Chase = typeof(Chase)

return DeepFreeze(Chase)
