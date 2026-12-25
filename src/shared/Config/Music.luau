--!strict
-- Musique de fond (liaison L-056, demande de Clément du 2026-11-07 ; DEV-051 ; fond unique depuis la
-- demande de Cantin du 2026-11-11). Lu par MusicController (client). Le doc ne fixe aucune de ces valeurs.
--   Noms : ceux de Clément, acceptés par Ironix en L-056 (préfixe MUS_ en 10.3) ;
--   « V0 » : V0 proposé, absent du doc, à régler en jeu.
-- Unités : secondes, studs.

local DeepFreeze = require(script.Parent.DeepFreeze)

-- a477 : module de Config chargé s'il est là (bancs à liste de modules fixe), comme Config/Outlines.
local function optional(name: string): any
	local found, module = pcall(function(): any
		return script.Parent:FindFirstChild(name)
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

local Music = {
	-- Pistes de Clément : des Sound, chacun avec son volume de départ (L-056).
	Folder = { "Assets", "Music" }, -- depuis ReplicatedStorage ; sous-dossiers permis
	-- Demande de Cantin du 2026-11-11 : plus de musique par zone. Partout (zone safe, couloir, toutes
	-- les zones, de jour comme de nuit), une playlist de fond qui ne redémarre pas d'une zone à
	-- l'autre : ces morceaux dans cet ordre, chacun joué une fois, puis retour au premier après le
	-- dernier. Un morceau absent de Studio est sauté. MUS_Z1 à MUS_Z6 ne sont plus jouées.
	AmbientTracks = {
		"MUS_Ambient_MorningMood", -- Grieg, Morning Mood (l'ancien MUS_Ambient)
		"MUS_Ambient_Spring", -- Vivaldi, Le Printemps
		"MUS_Ambient_TurkishMarch", -- Mozart, Marche turque
		"MUS_Ambient_Gymnopedie", -- Satie, Gymnopédie n° 1
		"MUS_Ambient_ClairDeLune", -- Debussy, Clair de lune
		"MUS_Ambient_ClassicEaster", -- APM, Classic Easter
	},
	FallbackTrack = "MUS_Hub", -- fond partout, en boucle, tant qu'aucun morceau de la playlist n'est dans Studio

	FadeTime = 2, -- V0 : durée d'un fondu enchaîné : l'ancienne piste descend pendant que la nouvelle monte
	CheckInterval = 0.25, -- V0 : musiques d'événement revues 4 fois par seconde

	-- Musiques d'événement (liaison L-071, points 6 et 7 ; noms de Clément, Sound en boucle dans le même
	-- dossier). Elles passent avant le fond, dans cet ordre (ordre de Clément, vague 26) : 1. la
	-- poursuite, 2. le braquage, 3. le camion, 4. le fond. Même fondu enchaîné. Une musique d'événement
	-- pas encore livrée ne change rien : la suivante (ou le fond) joue.
	ChaseTrack = "MUS_Chase", -- tant qu'un vigile poursuit le joueur local (ChaseController)
	-- Vague 26 (L-097 point 8, ui-feel2-horsligne-poursuite-barre.md) : tension tant que le chrono du
	-- braquage est affiché chez le joueur (HeistTimer, après la casse d'une vitrine). Avec elle, en
	-- boucle et au même fondu, la respiration Heist_Breath (un son d'effet de Assets/Sounds, donc au
	-- volume SfxVolume). Features.HeistNoTimer (Cantin 05/12) : chrono HEIST caché, MUS_Heist joue du 1er coup sur la
	-- vitrine jusqu'à la sortie du magasin (MusicController, HeistController.InHeist).
	HeistTrack = "MUS_Heist",
	HeistBreath = "Heist_Breath",
	-- Audit copie conforme 15/12 (Features.ProtoFidelityChase / …Dev, lu à chaque revue par MusicController) : fondus de
	-- MUS_Heist du prototype de Clément (la respiration suit la part de MUS_Heist, comme avant). Coupé : FadeTime pour les deux.
	ProtoChase = {
		HeistFadeIn = 0.6, -- tools/clement/feel2_proto.luau:149 (startTension : tween(tension, 0.6, …))
		HeistFadeOut = 0.5, -- tools/clement/feel2_proto.luau:122 (stopLoop : tween(s, 0.5, { Volume = 0 }))
	},
	TruckTrack = "MUS_Truck", -- près du camion de l'événement, ou de ses colis au sol après l'explosion
	TruckRadius = 100, -- V0 : MUS_Truck commence à moins de 100 studs du camion ou d'un de ses colis au sol…
	TruckExitMargin = 10, -- V0 : … et s'arrête au-delà de 110 studs (pas d'aller-retour au bord du cercle)
	-- L-1050 point 15 (Clément 25/12 : « une musique par événement, avec un fondu depuis la musique de fond et retour » ;
	-- Features.EventDisplay) : la musique d'un événement en cours est EventPrefix .. Id, Id du thème (Config/AdminAbuse.Themes :
	-- MUS_Event_Cloverfall, MUS_Event_MoneyRain, MUS_Event_SpeedStorm, MUS_Event_Disco, MUS_Event_MeteorShower, les noms déjà écrits par
	-- Clément sur ses FX_Event_<Id>), sinon de l'événement live (Config/LiveEvents : MUS_Event_ItemRain…). Après le camion, avant le fond.
	EventPrefix = "MUS_Event_",
	-- V0 : une musique d'événement redescendue au silence repart du début au prochain événement, au lieu
	-- de reprendre où elle en était comme le fond.
	RestartEventTracks = true,

	-- a477 (L-377, L-385 ; Clément 25/11 : « quand on vole une boutique, que ce soit NPC ou joueur, il faut que la
	-- musique change » ; bascule nette et rapide). Allumé partout (Features.StealMusic) ou dans le jeu DEV seulement
	-- (Features.StealMusicDev et ProductIds.IsDev). Coupé : tout comme avant. Ordre des musiques allumé :
	-- MUS_Steal > MUS_Victim > MUS_Chase > MUS_Heist > MUS_Truck > fond.
	Steal = {
		Enabled = Features.StealMusic == true or (Features.StealMusicDev == true and ProductIds.IsDev == true),
		-- L-385 (2), (3) : tant que le joueur local porte un objet volé (attribut Carrying de CarryService : rayon d'un
		-- magasin PNJ comme présentoir d'un joueur), avec ou sans vigile ; repart du début à chaque prise.
		StealTrack = "MUS_Steal", -- L-385
		-- L-385 (4) : tant qu'un voleur porte un objet du joueur local (TheftAlertController, avec la sirène), par-dessus
		-- tout sauf MUS_Steal ; fin quand l'objet est rattrapé, rendu ou mis à l'abri chez le voleur.
		VictimTrack = "MUS_Victim", -- L-385
		-- L-385 : montée de ces pistes en TensionFadeIn s au lieu de FadeTime (le retour au calme garde FadeTime).
		TensionTracks = { "MUS_Steal", "MUS_Victim", "MUS_Chase" }, -- L-385
		TensionFadeIn = 0.25, -- L-385 : « environ 0,2 à 0,3 s »
		-- L-385 (2) : à la prise, la piste qui jouait (fond, MUS_Heist, MUS_Chase…) est coupée net, pas recouverte.
		CutOthersOnSteal = true, -- L-385
		-- L-385 (5) : arrivée en zone safe avec l'objet (fin du portage dans une zone `SafeZone`) : MUS_Steal descend en
		-- SafeOutTime s, puis le fond revient SafeReturnDelay s après la fin du portage.
		SafeOutTime = 0.3, -- L-385
		SafeReturnDelay = 0.8, -- L-385
		-- L-385 (1) : 1er coup du joueur local sur la porte d'une boutique de joueur → MUS_Heist (avec Heist_Breath),
		-- tant que son dernier coup date de PlotHeistHold s au plus, ou que la boutique reste ouverte au vol (attribut
		-- StealOpen) et qu'il est à PlotHeistRadius studs au plus de son pivot.
		PlotHeistHold = 6, -- V0
		PlotHeistRadius = 60, -- V0 : une boutique fait environ 80 studs de long au niveau 2
	},

	-- Réglage du volume de la musique : attribut du Player local, de 0 (muet) à 1 (le volume de
	-- Clément) ; absent ou invalide : 1. Posé par SettingsController (UI_Settings) et SettingsService.
	VolumeAttribute = "MusicVolume",

	-- Cantin 08/12 (V0 validée ; fiche son du clip de référence, docs/references/SoundDesign-Clip-2026-12-08.md, recettes 5
	-- et 6) : passe son, interrupteur Features.SoundPass / SoundPassDev, lu à chaque geste par Controllers/UI/SoundPass
	-- (Shared/LiveFeatures). Éteint : la musique et les sons d'aujourd'hui, exactement. Chez le joueur local seulement.
	-- Tous les sons sont ceux déjà livrés, trouvés par leur nom ; un son absent ne fait rien.
	SoundPass = {
		Switch = "SoundPass", -- nom de l'interrupteur dans Config/Features (et SoundPassDev)
		-- Cantin 08/12, après son test (T-627) : « enlève la musique qui baisse avec l'ouverture du colis et la musique
		-- qui se coupe juste avant la casse de la vitrine ; les autres trucs c'est bon ». false : la musique ne baisse plus
		-- pendant l'ouverture (MusicDuck) et n'est plus coupée avant les impacts, colis compris (MusicSilence). true rend
		-- la V0 d'avant.
		MusicDuck = false,
		MusicSilence = false,
		-- Ouverture d'un colis par le joueur local (RevealController : scène de crochetage ou cinématique, jusqu'à la
		-- révélation de l'objet) : la musique baisse et s'étouffe, puis revient. MusicVolume du joueur gardé (multiplié).
		UnboxVolume = 0.32, -- V0 : part du volume de la musique pendant l'ouverture (≈ −10 dB, fiche recette 6)
		UnboxDownTime = 0.5, -- V0 : descente vers UnboxVolume et l'étouffement (s)
		UnboxUpTime = 0.4, -- V0 (Cantin) : retour en douceur quand l'objet est révélé (s)
		-- Étouffement : un EqualizerSoundEffect sur chaque copie de musique (bandes de Roblox : grave sous 400 Hz, médium
		-- de 400 Hz à 4 kHz, aigu au-dessus), au plein de l'ouverture ; coupé (Enabled = false) au repos.
		MuffleHighGain = -30, -- V0 : dB, aigu (fiche : « HighGain −30 dB »)
		MuffleMidGain = -10, -- V0 : dB, médium (coupe-haut vers 2 kHz)
		-- Avant les deux gros impacts (éclatement du colis, casse de la vitrine chez qui y a participé) : la musique est
		-- coupée net, puis revient (au niveau baissé si l'ouverture est en cours). Les sons du jeu ne sont pas coupés.
		ImpactSilence = 0.1, -- V0 (Cantin) : s de coupure
		SilenceUpTime = 0.3, -- V0 : s, retour de la musique après la coupure (fiche recette 5 : 0,5)
		-- Sons d'UI (Controllers/UI/Motion.PlaySound : 2D, groupe SFX, réglage SfxVolume).
		UnlockSound = "Unlock", -- nœud de l'arbre de compétences acheté (à la place de UI_Success ; absent : UI_Success)
		SuccessSound = "UI_Success", -- étape du tuto validée (une fois par étape)
		-- Notifications par genre (Notify) : seules les « Success » ont un son ; « Info » : aucun son discret livré ;
		-- « Alert » : sans son par décision (L-106 point 6) ; « Warning » : UI_Deny comme avant.
		NotifySounds = { Success = "UI_Success" } :: { [string]: string },
		-- V0 : le son d'une notification attend ce temps (s) et ne part pas si un son d'action vient de partir
		-- (UI/Motion, depuis l'arrivée du message ou RepeatGap s avant) : un seul son par geste (achat + message).
		NotifySoundDelay = 0.15,
		-- V0 : ces sons ne se rejouent pas à moins de RepeatGap s (pas de mitraillage : messages en rafale, tuto + achat).
		RepeatGap = 0.35,
		RepeatGuarded = { "UI_Success", "Unlock" },
	},
}

export type Music = typeof(Music)

return DeepFreeze(Music)
