--!strict
-- Contrat : attributs posés par Clément et lus par le code (doc, sections 2.1 et 10.4).

local Attributes = {
	-- Numéro de zone d'un magasin PNJ ou d'une arche : entier de 1 à 6 ; 7 depuis L-771 (12/12 : zone 7 « Japan »,
	-- Features.Zone7). Le contrat accepte 7 tout de suite, pour que Clément pose la zone 7 avant qu'on l'allume : tant que
	-- l'interrupteur est éteint, le code ignore ce qui porte Zone = 7 (Config/Zones[7] absent) et le ContractChecker ne le
	-- compte pas. Pareil pour les zones 8 à 12 (22/12, Features.Zone8 à Zone12).
	Zone = { Name = "Zone", Min = 1, Max = 12 },
	-- Passants (L-1008 point 2, 22/12) : facultatifs, sur le modèle NPC_Passerby_Z<n>_<NN>. WalkSpeed : sa vitesse de balade ;
	-- WalkAnimSpeed : la vitesse au sol pour laquelle sa Walk est faite. Studs/s ; hors bornes : ramenés (Config/Passerby.Life).
	WalkSpeed = { Name = "WalkSpeed", Min = 1.5, Max = 10 },
	WalkAnimSpeed = { Name = "WalkAnimSpeed", Min = 1.5, Max = 10 },
	-- Vague 76 (Cantin et Clément, 19/11) : plus d'attribut Tier (Standard, Premium, Luxe) au contrat : les colis des
	-- rayons n'ont plus de type, seulement une rareté (attribut BoxRarity, posé par le code).
	-- Identifiant de catalogue d'un objet exposé ITM_* (texte non vide) : le nom du modèle sans
	-- le préfixe ITM_ (10.3), un ItemId de Config/Items.
	ItemId = { Name = "ItemId" },
	-- Animation idle d'un objet ITM_* (liaison L-045, proposition de Clément validée par Ironix le
	-- 2026-11-07), posé sur le modèle lui-même, jouée côté client (ItemIdleController) : Spin = le
	-- modèle tourne sur l'axe Y de son pivot, Bob = il monte et descend doucement, SpinBob = les
	-- deux ; absent = immobile. Les pièces Spin_<Nom> tournent avec ou sans lui (Contract/Models).
	Idle = { Name = "Idle", Values = { "Spin", "Bob", "SpinBob" } },
	-- Numéro d'une parcelle taggée PlayerPlot : entier de 1 à 6, chaque numéro une seule
	-- fois, égal au numéro écrit sur la parcelle (« Parcelle 2 » = 2). Ajouté le 2026-11-06
	-- (liaison L-015 et L-017). Max = 6 depuis a436 (6 boutiques, L-228 ; check-up a417 I6).
	PlotIndex = { Name = "PlotIndex", Min = 1, Max = 6 },
	-- Ordre d'attribution d'une parcelle PlayerPlot (L-174, 2026-11-15) : entier de 1 à 6 (8 avant a436 : 6 boutiques,
	-- L-228), 1 = la plus en face du point d'arrivée, donnée au premier joueur. Facultatif (sans lui : ordre des PlotIndex).
	AssignOrder = { Name = "AssignOrder", Min = 1, Max = 6 },
	-- Animations d'UI (L-182 point 1, vague 59, a189 ; noms proposés par Clément, validés par Ironix) : posés par
	-- Clément sur un GuiObject de ses écrans (ou sur un Template : ses copies les gardent), lus par le client
	-- (Controllers/UI/Appear, Motion ; durées dans Config/UiMotion). Tous facultatifs ; une autre valeur est ignorée
	-- (une ligne dans la sortie, en Studio).
	--   Appear : à l'ouverture de l'écran (Enabled) ou de l'élément (Visible), et sa fermeture courte par Motion.Close
	--            ou Motion.Hide. Pop = le cadre grossit ; Cascade = ses enfants entrent l'un après l'autre ; Stamp = un
	--            titre tamponné ; SlideRight = un panneau qui glisse depuis le bord droit ; DropIn (L-188) = un décor qui
	--            tombe à sa place puis se balance.
	--   Hover  : Pop = bouton plus grand au survol ; sur une carte (cadre qui n'est pas un bouton), elle penche et son
	--            Icon grossit.
	--   Press  : Squash = bouton écrasé à l'appui, puis il rebondit au relâché (seulement sur un GuiButton).
	Appear = { Name = "Appear", Values = { "Pop", "Cascade", "Stamp", "SlideRight", "DropIn" } },
	Hover = { Name = "Hover", Values = { "Pop" } },
	Press = { Name = "Press", Values = { "Squash" } },
	-- Meuble qui ne casse jamais sous un objet trop gros pendant l'ouverture d'un colis (L-210 point 3, vague 66, a220 ;
	-- Controllers/Reveal/Shelf, Config/Reveal.Shelf) : vrai (booléen) sur une pièce ou un Model d'un magasin PNJ. Facultatif.
	NoShelfBreak = { Name = "NoShelfBreak" },
	-- Boîte où l'objet exposé doit tenir (L-216 point 2, L-217 ; a234) : Vector3 en studs, posé par Clément sur chaque
	-- Attachment DisplaySlot_xx, dans son repère : X le long de RightVector, Y vers le haut depuis le point, Z le long du
	-- LookVector ; centrée sur le point en X et Z, bas sur le point. DisplayService réduit seulement l'échelle d'affichage
	-- pour y tenir (jamais plus grand). Celui du Model RarestDisplay n'est pas lu (L-220 : vraie taille sur le socle).
	-- Facultatif (absent ou illisible : l'objet garde la taille de son poids).
	FitSize = { Name = "FitSize" },
	-- Son d'ambiance d'une zone (L-221, vague 71, a237 ; AmbienceController) : sur un Sound du Workspace, « Day » = joue le
	-- jour (alerte comprise), « Night » = joue la nuit, avec un fondu (Config/Night.AmbienceFade). Facultatif : sans lui, le
	-- son joue comme il est livré.
	PlayAt = { Name = "PlayAt", Values = { "Day", "Night" } },
	-- Looks de résistance de la boutique (a280, vague GC2 ; L-294 Q3 ; ShopWallsService, Config/SkillTree.HideFromSkill) : sur
	-- une pièce de la parcelle (Look_0 à Look_4), "<Id>" ou "<Id> <niveau>" d'une compétence de Config/SkillTree
	-- (ex. "GlassThickness 1") : la pièce est cachée dès ce niveau (borne haute exclue de ShowFromSkill). Facultatif.
	HideFromSkill = { Name = "HideFromSkill" },
	-- Côté d'une vitre de boutique taguée ShopGlass (a315, L-291) : Front (la rue), Left, Right ou Back, dans le repère de la
	-- boutique. Facultatif : sans lui, GlassThrowService le déduit du nom (Pane_L…, Pane_R…, Pane_F…, Pane_B…) ou de la
	-- place de la vitre dans Bounds ; absent ou faux, ContractChecker le signale en orange.
	-- Pose à plat du panneau de zone (L-772, 12/12 ; StoreReqSignController, SignPose.placeFlat ; Features.StoreReqSignFlat) :
	-- booléen posé sur l'Attachment ReqSignPoint d'un magasin PNJ. true = le panneau « Strength … / Speed … » est couché au
	-- sol, face du dessus en haut, haut du texte vers la vitre (le LookVector du point pointe vers la rue), à 0,05 stud
	-- au-dessus du sol sous le point ; BB_StoreInfo n'est plus affiché pour ce magasin. Facultatif : absent = debout.
	Flat = { Name = "Flat" },
	GlassSide = { Name = "GlassSide", Values = { "Front", "Left", "Right", "Back" } },
	-- Vigile propre à un magasin PNJ (L-1017) : texte, un modèle d'Assets/Guards. Facultatif : sans lui, Guard_Z<zone>, puis Guard.
	GuardModel = { Name = "GuardModel" },
	-- Rondes nommées des vigiles de nuit (Cantin 09/12, Features.NightRoutes ; server/Services/Guard/NightRoutes), sur un
	-- point taggé NightPatrol (avec Zone, comme avant). Tous facultatifs : sans eux, la ronde d'avant. Le ContractChecker
	-- signale en orange une valeur fausse, jamais un absent.
	--   Route : nom de la ronde (texte non vide, ex. « Z1_MagasinA ») ; un vigile par route ; points triés par nom.
	--   Mode  : sur le premier point de la route ; Loop (boucle, défaut dès 3 points), PingPong (aller-retour, défaut à
	--           2), Post (poste fixe, un seul point).
	--   Pause : secondes de pause à ce point (0 à 30) ; sans lui, tirée entre Config/Night.RoutePauseMin et Max.
	--   Look  : cap du regard pendant la pause, en degrés, comme l'Orientation Y d'une pièce tournée de ce côté.
	NightPatrol = {
		Route = { Name = "Route" },
		Mode = { Name = "Mode", Values = { "Loop", "PingPong", "Post" } },
		Pause = { Name = "Pause", Min = 0, Max = 30 },
		Look = { Name = "Look" },
	},
	-- a436 (lot101, check-up a417 P4) : attributs qui ne sont plus au contrat, avec ce qui les a retirés. Le
	-- ContractChecker signale en orange ceux qui restent sur un objet de la map jouée (à retirer quand Clément veut).
	Retired = {
		Tier = "plus de type Standard, Premium ou Luxe sur les colis depuis la vague 76 (20/11) : une rareté (BoxRarity)",
	} :: { [string]: string },
	-- a436 (lot101, check-up a417 I6) : les autres attributs que Clément pose et que le code lit, relevés dans le code le
	-- 24/11, pour qu'un nom ne se cherche plus dans 40 fichiers. Pas vérifiés par le ContractChecker (sauf ceux du haut) ;
	-- leurs valeurs et leur effet sont dans le fichier cité. Un nouvel attribut lu va ici (ou plus haut s'il est vérifié).
	Read = {
		-- Map et modèles
		{ Name = "AccentColor", On = "parcelle PlayerPlot (Color3)", By = "ShopStageService" },
		{ Name = "RiseHeight", On = "mur de nuit NightWall (studs)", By = "NightCycleService" },
		{ Name = "SwayAngle", On = "modèle WindSway du hub (degrés, L-322)", By = "WindSwayController" },
		{ Name = "ReferenceSize", On = "modèle FX_Coveted_1 à _3 (studs, facultatif, L-1007)", By = "CovetedFxController" },
		{ Name = "SurEtiquette", On = "Attachment de FX_Coveted_1 à _3 (avec Hauteur, ou CoteObjet et HauteurObjet ; Texte* sur le modèle, L-1007)", By = "CovetedFxController" },
		{ Name = "HauteurObjet", On = "modèle FX_AuraObjet_<ItemId> (studs : hauteur de l'objet pour laquelle l'aura est dessinée, L-1054)", By = "ObjectAuraController" },
		{ Name = "Orbite", On = "pièce d'une aura d'objet (0 à 3 : sa place sur le cercle, L-1054)", By = "ObjectAuraController" },
		{ Name = "RowCut", On = "gabarit PLOT_Shop (booléen, L-190)", By = "Config/ShopGrowth, ShopStageService" },
		{ Name = "LabelColor", On = "LabelPoint d'un comptoir du hub (Color3, L-165)", By = "Config/Hub, HubController" },
		{ Name = "Stat", On = "panneaux et statues de classement du hub", By = "Config/Leaderboard, Config/WeeklyLeaderboard" },
		{ Name = "Side", On = "pancartes (Accessory) de la foule, For ou Against", By = "Config/Witness, WitnessCrowdController" },
		{ Name = "SinkDepth", On = "plaque d'un présentoir (enfoncement, studs)", By = "DisplayController" },
		{ Name = "EmitCount", On = "ParticleEmitter d'un FX_", By = "Config/Vfx, VfxController, DisplayController, GlassThrowController" },
		{ Name = "EmitEvery", On = "effet de l'ouverture d'un colis", By = "Reveal/Unbox" },
		{ Name = "FadeTime", On = "lumière de FX_Escape", By = "Config/Vfx, GlassThrowController" },
		{ Name = "Duration", On = "modèle FX_ (FX_Escape, FX_TruckDust…)", By = "Config/Vfx, GlassThrowController" },
		{ Name = "Delay", On = "ParticleEmitter d'un FX_ en gerbe (s avant son Emit, a475 : FX_Fireworks)", By = "Config/Vfx, VfxController" },
		{ Name = "Contact", On = "modèle FX_Hit_<ToolId> (Vector3, repère de la Handle ; aussi EmitCountLow, OnGlass, Peak, Time, Flicker, L-993)", By = "WeaponHitFx" },
		{ Name = "WeldTo", On = "pièce d'un FX_ de cosmétique (nom d'une pièce R15, L-206)", By = "CosmeticService" },
		{ Name = "ReferenceSize", On = "dossier des effets de mutation (Assets/FX)", By = "MutationFxController" },
		{ Name = "KeepColor", On = "fantôme d'un style de mutation", By = "MutationFxController" },
		{ Name = "Offset", On = "fantôme d'un style de mutation", By = "MutationFxController" },
		{ Name = "StrokeColor", On = "style de mutation (Color3)", By = "MutationFxController" },
		-- UI
		{ Name = "TvPosition", On = "GuiObject d'un écran UI_* (UDim2, facultatif) : sa place sur console, donnée pour 1920 × 1080 (L-980)", By = "TvPositionController" },
		{ Name = "ScreenGroup", On = "ScreenGui UI_* (une seule fenêtre ouverte par groupe)", By = "UI/Motion" },
		{ Name = "Focus", On = "ScreenGui UI_* : fenêtre qui cache le reste de l'UI (booléen, L-430, L-425)", By = "UI/PanelFocus" },
		{ Name = "Gleam", On = "GuiObject : Loop ou Hover (L-272)", By = "UI/UiAttrFx" },
		{ Name = "IconHover", On = "bouton ou carte : Jump, Lean ou Spring (L-272)", By = "UI/UiAttrFx, UI/Motion" },
		{ Name = "Idle", On = "GuiObject : Wiggle ou Fall (pas les valeurs d'un ITM_, plus haut)", By = "UI/UiAttrFx" },
		{ Name = "Figma*", On = "attributs du plugin Framewisp (FigmaSpin, FigmaGleam, FigmaSmooth, FW_Owned…)", By = "UI/FramewispFx" },
		{ Name = "CardColor", On = "carte de la boutique Robux v2 (L-204)", By = "RobuxShopController" },
		{ Name = "Columns", On = "Grid de la boutique Robux v2 (L-204)", By = "RobuxShopController" },
		{ Name = "IconAsset", On = "Icon de la boutique Robux v2", By = "RobuxShopController" },
		{ Name = "OwnedColor", On = "ItemRequirement.Status de la renaissance (Color3, L-168)", By = "RebirthController" },
		{ Name = "TrailIconRotation", On = "List.Template de la boutique d'auras (L-176)", By = "AuraShopController" },
		{ Name = "SlotCount", On = "barre UI_Hotbar (TouchSlotCount sur téléphone)", By = "HotbarController" },
		{ Name = "Q", On = "tuile de UI_SkillTree (avec R : coordonnées hexagonales)", By = "SkillTreeController" },
		{ Name = "RarityColor", On = "palier Assets/UI/ShopCardBg/<Rareté> (avec BorderColor, IconScale…)", By = "Shared/ShopCardTier" },
		-- Posé par le code, lu par le client
		{ Name = "BaseShieldUntil", On = "parcelle PlayerPlot sous bouclier de base (et Player de son propriétaire) : heure serveur de fin (Workspace:GetServerTimeNow()) ; absent = pas de bouclier (L-981)", By = "BaseShieldService, PvPService, PvPController, RefusedHit, dôme de Clément" },
		{ Name = "BaseShieldTier", On = "parcelle PlayerPlot sous bouclier de base : 1 (1 h, essai offert), 2 (24 h) ou 3 (72 h), couleur du dôme ; absent = pas de bouclier (L-981)", By = "BaseShieldService, dôme de Clément" },
		{ Name = "ContextOffer", On = "Player : clé de l'offre Robux de l'endroit où il est (ShopLock30, DoorSmash, WindowSmash, QuickGrab) ; absent = aucune (L-817, L-905)", By = "ContextOfferService, future carte UI_ContextOffer" },
		{ Name = "PaidDoorSmash", On = "Player : portes d'un coup payées, pas encore utilisées ; absent = aucune (L-817)", By = "ContextOfferService, future carte UI_ContextOffer" },
		{ Name = "PaidWindowSmash", On = "Player : vitrines d'un coup payées, pas encore utilisées ; absent = aucune (L-905)", By = "ContextOfferService, future carte UI_ContextOffer" },
		{ Name = "PaidQuickGrab", On = "Player : prises Quick Grab payées qui restent ; absent = aucune (L-905)", By = "ContextOfferService, PvPController, UnboxController, future carte UI_ContextOffer" },
		{ Name = "OneHitDoor", On = "parcelle PlayerPlot dont la porte a été cassée par une porte d'un coup (booléen, jusqu'à la casse suivante ; L-817)", By = "ContextOfferService, PvPController, UnboxController" },
		{ Name = "HazardArmedAt", On = "Player dans un magasin piégé : heure serveur où ses pièges comptent, −1 au repos", By = "StoreHazardService, StoreHazardController" },
		{ Name = "HazardSeenAt", On = "Player : heure serveur où une caméra a commencé à le voir", By = "StoreHazardService, StoreHazardController" },
		{ Name = "HazardHitAt", On = "pièce d'un dossier Hazards : heure serveur du dernier déclenchement", By = "StoreHazardService, StoreHazardController" },
		{ Name = "BoxZone", On = "Model d'un colis (tag ShelfBox), posé par le serveur : zone écrite « ZONE N » (a517)", By = "Shared/BoxZoneTag, BoxZoneTagController, RevealController" },
		{ Name = "BoxModelZone", On = "Model d'un colis (tag ShelfBox), posé par le serveur quand le modèle BOX_Z<n>_<Rareté> de la zone est pris (L-758) : le client reprend le même à l'ouverture", By = "Shared/BoxModel, StoreHeistService, Reveal/Unbox" },
		{ Name = "TutorialSpawnLook", On = "personnage à l'apparition du tuto (Vector3, direction du regard ; L-956, Features.TutorialSpawnCamera)", By = "TutorialService, SpawnCameraController" },
		-- L-1029 : le camion d'événement, posés sur Workspace par TruckEventService (Features.TruckCutscene ou TruckGuide), retirés
		-- quand il part ou explose : lisibles même quand son modèle n'est pas chargé chez le joueur.
		{ Name = "TruckZone", On = "Workspace : zone du camion, dès l'annonce (1 s avant qu'il soit posé) ; absent = pas de camion", By = "TruckEventService, TruckSceneController" },
		{ Name = "TruckPosition", On = "Workspace : place du repère TruckSpawn (Vector3), dès l'annonce", By = "TruckEventService, TruckSceneController" },
		{ Name = "TruckEndsAt", On = "Workspace : heure serveur du départ du camion, à sa pose (apparition = TruckEndsAt − Config/TruckEvent.Lifetime)", By = "TruckEventService, TruckSceneController" },
		{ Name = "TruckHP", On = "Workspace : PV du camion, republiés au plus 2 fois par seconde", By = "TruckEventService, future carte de UI_EventTop (L-1030)" },
		{ Name = "TruckMaxHP", On = "Workspace : PV max du camion", By = "TruckEventService, future carte de UI_EventTop (L-1030)" },
		{ Name = "TruckSceneSafe", On = "Player protégé pendant la scène du camion ou du coffre (booléen) : ni coup, ni capture", By = "Services/Truck/SceneSafe, BatService, GuardService" },
		-- L-1050 point 16 : le coffre de la Fortune Tower, posés sur Workspace par FortuneTowerService 1 s avant qu'il arrive, retirés dès
		-- qu'il est cassé, refermé ou parti (VaultZone aussi par EventTopService, même valeur).
		{ Name = "VanPosition", On = "Workspace : place de départ du fourgon blindé (Vector3), dès l'annonce", By = "ArmoredVanService, TruckSceneController" },
		{ Name = "VanSpawnedAt", On = "Workspace : heure serveur du départ du fourgon", By = "ArmoredVanService, TruckSceneController" },
		{ Name = "VaultPosition", On = "Workspace : place du coffre (Vector3), posé ou sur le point d'arriver", By = "FortuneTowerService, TruckSceneController" },
		{ Name = "VaultZone", On = "Workspace : zone du coffre (attribut Zone de son repère FortuneVaultSpawn)", By = "FortuneTowerService, EventTopService" },
		{ Name = "VaultSpawnedAt", On = "Workspace : heure serveur de l'apparition du coffre, seulement si la scène est allumée (Features.VaultCutscene)", By = "FortuneTowerService, TruckSceneController" },
		{ Name = "GuardStunned", On = "Player attrapé, pendant l'étourdissement de capture (booléen, GuardService ; seulement Features.NoHitWhenCaught allumé, 29/11)", By = "HitController, ShatterController" },
		-- L-1043 (24/12, Features.NightQuests) : alarme en panne et nuits gagnées.
		{ Name = "AlarmBroken", On = "parcelle PlayerPlot dont l'alarme est en panne cette nuit (true) ; absent sinon (L-1043)", By = "NightQuestService, SkillTreeService, ShopLockController, NightQuest/Decor" },
		{ Name = "NightsSurvived", On = "Player : nuits gagnées avec une alarme en panne (L-1043)", By = "NightQuestService, NightQuestController" },
		{ Name = "NightQuest", On = "Player : Holding pendant sa panne (Void : elle ne compte plus), puis Won ou Lost jusqu'à la nuit suivante ; absent sinon (L-1043)", By = "NightQuestService, NightQuestController" },
		{ Name = "NightQuestSpot", On = "Player en panne : haut de la porte de sa boutique (Vector3, L-1043)", By = "NightQuestService, NightQuestController" },
		{ Name = "CutsceneSafe", On = "Player dans une scène « home run » ou « police » (booléen, L-982) : ni coup, ni capture, ni vol, ni prise", By = "CutsceneService, GuardService, CarryService, StoreHeistService" },
	} :: { { Name: string, On: string, By: string } },
}

return Attributes
