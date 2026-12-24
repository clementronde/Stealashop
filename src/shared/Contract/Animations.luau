--!strict
-- Contrat d'animations (doc, section 2.4 ; liaison, section 3.2) : 21 animations, plus l'Idle facultatif des
-- conducteurs du camion (Animations.Driver, L-071) ; témoins, foule (Animations.Witness, Animations.Crowd).
-- Le code cherche chaque objet Animation par son nom, jamais par un ID.
--
-- Où : joueur dans ReplicatedStorage/Assets/Animations/Player/<Nom> ; modèle animé
-- (vigile, vigile de nuit, vendeur) dans <Modèle>/Animations/<Nom>.
-- Priority = nom d'un Enum.AnimationPriority. Marker = marqueur posé par Clément sur
-- l'image clé concernée, auquel le code accroche sons et effets.

export type Anim = {
	Name: string,
	Loop: boolean,
	Priority: string,
	Marker: string?,
	Start: string?, -- marqueur facultatif du début du contact (L-989) ; absent de l'animation : comportement d'avant
	UpperBodyOnly: boolean?, -- n'anime que le haut du corps (ContractChecker : rouge si une Pose de jambe a un poids > 0)
}

local Animations = {}

-- Dossier d'un modèle animé, et chemin du dossier du joueur depuis ReplicatedStorage.
Animations.FolderName = "Animations"
Animations.PlayerFolder = { "Assets", "Animations", "Player" }

-- 231 animations du joueur (lot B2 : + Sleep et Collect de L-526 ; 10/12 : + Unbox_Open de L-725, et les 3 ToolIdle_* de L-698 ; 02/12 : + les 4 ToolIdle_* de L-562 ; + Unbox_ChargeBrace, Unbox_ChargeHold et Unbox_Burst de L-573, a593 ; + les 10 coups lourds de L-573 ; 01/12 : + les 12 coups de L-584 ; les 14 Hit_* de L-505, a538 ; 15 avant le retrait d'Unbox et de Celebrate, vague 52 ; BenchLift et BenchIdle
-- retirés en v2 ; HoldItem ajoutée en vague 56 ; TrapStuck et TrapNetted en vague 72 ; les 7 Unbox_* de L-237 ;
-- Unbox_Stomp et Unbox_Slam en vague 74 ; TrapSlip, a286).
Animations.Player = {
	{ Name = "HitWindow", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "HitWindowHeavy", Loop = false, Priority = "Action", Marker = "Impact" },
	-- a538 (L-505, Clément 27/11, livrées dans Studio v1476 à v1499) : coups variés, une série par arme (Config/Tools.HitAnimations),
	-- tirée au hasard à chaque frappe par HitController (Features.HitVariants / HitVariantsDev) ; Action, sans boucle, 0,4 s,
	-- Impact à 0,133 s. Absente : HitWindow ou HitWindowHeavy à sa place.
	{ Name = "Hit_Fists_Jab", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Fists_Hook", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Fists_Kick", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Light_Overhead", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Light_Side", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Light_Backhand", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Crowbar_Overhead", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Crowbar_Thrust", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Crowbar_Side", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Grinder_Cut", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Grinder_Sweep", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Heavy_Overhead", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Heavy_Side", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Heavy_Rising", Loop = false, Priority = "Action", Marker = "Impact" },
	-- 01/12 (L-584, Clément) : coups sur la vitre de 4 armes nouvelles de L-579 (ventouse, poêle, ancre, tronçonneuse), joués comme les autres (Config/Tools.HitAnimations) ; Action, sans boucle, haut du corps seul, Impact à 0,133 s (0,267 s pour l'ancre). Marqueurs en plus, posés par Clément et pas encore lus par le code : SwingStart et SwingEnd (traînée de L-580, pas validée), Stick (0,167 s) et Release (0,267 s) sur Hit_Plunger_Stick, pour un son ou un effet seulement.
	{ Name = "Hit_Plunger_Stick", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Plunger_Jab", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Plunger_Swat", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Pan_Flat", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Pan_Overhead", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Pan_Backhand", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Anchor_Overhead", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Anchor_Side", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Anchor_Rising", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Chainsaw_Cut", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Chainsaw_Sweep", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Chainsaw_Rise", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	-- 02/12 (L-573, Clément) : 3 coups par arme lourde (Marteau 0,3 s, Impact à 0,1 ; Masse 0,6 s, 0,267 ; Hache 0,4 s, 0,167)
	-- et un 3e coup de disqueuse (0,4 s, 0,133). Les Hit_Heavy_* restent pour les autres armes lourdes.
	{ Name = "Hit_Hammer_Chop", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Hammer_Side", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Hammer_Backhand", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Sledge_Overhead", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Sledge_Side", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Sledge_Rising", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Axe_DiagDown", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Axe_DiagBack", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Axe_DiagUp", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Grinder_Rise", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Grab", Loop = false, Priority = "Action", Marker = "Grab", Start = "Lift" }, -- L-989 : les mains touchent l'objet
	{ Name = "CarryIdle", Loop = true, Priority = "Action", UpperBodyOnly = true },
	{ Name = "CarryRun", Loop = true, Priority = "Action", UpperBodyOnly = true },
	{ Name = "Place", Loop = false, Priority = "Action", Marker = "Release", Start = "Lower" }, -- L-989 : l'objet quitte la tête
	{ Name = "TreadmillRun", Loop = true, Priority = "Movement" },
	-- Rééquilibrage v2 (Cantin, 2026-11-14) : plus de banc. BenchLift (marqueur Top) et BenchIdle sortent du
	-- contrat : le code ne les charge plus ; les objets Animation de Clément peuvent rester dans le dossier.
	-- Vague 52 (a170) : Unbox (marqueur Open) et Celebrate sortent du contrat avec l'ouverture des colis en base
	-- (écran UI_Unbox) : le code ne les joue plus (Animations.Retired).
	{ Name = "SwingBat", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Stunned", Loop = true, Priority = "Action" },
	{ Name = "Knockback", Loop = false, Priority = "Action", Marker = "Land" },
	-- Chute et arrestation (Clément, liaison L-076, livrées le 2026-11-10 ; réglages relevés dans Studio) :
	-- jouées par ChaseController (Knockdown puis GetUp à la chute, Arrested à l'arrestation).
	{ Name = "Knockdown", Loop = false, Priority = "Action", Marker = "Land" },
	{ Name = "GetUp", Loop = false, Priority = "Action" },
	{ Name = "Arrested", Loop = false, Priority = "Action", Marker = "Grab" },
	-- Vague 56 (a181, L-162, Clément) : objet Big, Huge ou Colossal tenu à deux mains (HeldItemService), haut du
	-- corps seulement. Livrée par Clément (dans Studio au 23/11, check-up a417 R15) ; absente, orange au ContractChecker et
	-- la pose « outil » de Roblox reste.
	{ Name = "HoldItem", Loop = true, Priority = "Action", UpperBodyOnly = true },
	-- Vague 72 (a243, L-218, noms proposés par Clément) : joueur pris par un piège de boutique (TrapController),
	-- en boucle tant que l'effet dure. Pas encore livrées : orange au ContractChecker, Stunned se joue à leur place.
	{ Name = "TrapStuck", Loop = true, Priority = "Action" },
	{ Name = "TrapNetted", Loop = true, Priority = "Action" },
	-- a286 (L-268 point 4, nom de Clément) : glissade sur la peau de banane (TRAP_BananaPeel, Features.NewTraps).
	-- Facultative : pas encore livrée, orange au ContractChecker, Stunned se joue à sa place. Sans boucle (V0 du 21/11 :
	-- une glissade, une fois, sur les 1,5 s de l'effet).
	{ Name = "TrapSlip", Loop = false, Priority = "Action" },
	-- Chantier de fidélité, lot B2 (F-029, L-439 et L-526, Clément 28/11 ; livrées et posées dans le DEV v1544, IDs au registre de la
	-- liaison, section 2) : Sleep, joueur AFK depuis 2 min hors tapis (AfkController, Features.PlayerAnimsL526), boucle 4 s, Idle,
	-- marqueur Snore à 0,133 s et 2,467 s (pour les ZZZ de FX_AfkZzz, en attente de Clément) ; Collect, encaissement sur la plaque
	-- CollectPad (DisplayController), 0,6 s, Action, haut du corps, marqueur Collect à 0,333 s. Facultatives : absentes, orange
	-- au ContractChecker et rien ne se joue.
	{ Name = "Sleep", Loop = true, Priority = "Idle", Marker = "Snore" },
	{ Name = "Collect", Loop = false, Priority = "Action", Marker = "Collect", UpperBodyOnly = true },
	-- L-237 (Clément, livrées pour la nouvelle ouverture du colis, L-236) : corps entier, sans boucle, marqueur Impact à
	-- chaque moment fort (Unbox_Hammer : Top, masse en l'air, puis Impact). Jouées par la nouvelle ouverture du
	-- colis (Controllers/Reveal/Unbox, plan de Shared/UnboxPlan et Config/Unbox).
	{ Name = "Unbox_Hammer", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Unbox_Saw", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Unbox_Crowbar", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Unbox_Drill", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Unbox_Kick", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Unbox_Search", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Unbox_Inspect", Loop = false, Priority = "Action", Marker = "Impact" },
	-- Vague 74 (a257, L-258, noms proposés par Clément) : debout sur le colis. Unbox_Stomp : deux sauts à pieds joints,
	-- Impact à chaque atterrissage ; Unbox_Slam, le coup final : Top en haut du bond, Impact au coup qui casse le colis.
	-- Pas encore livrées : orange au ContractChecker, l'action tirée et Unbox_Hammer se jouent à côté du colis.
	{ Name = "Unbox_Stomp", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Unbox_Slam", Loop = false, Priority = "Action", Marker = "Impact" },
	-- a593 (L-573 point 2, Clément 29/11, publiées et posées dans le DEV) : ouverture v5 (Features.UnboxV5), corps entier.
	-- Après le coup de masse : Unbox_ChargeBrace (0,4 s, Land à 0,2 s), Unbox_ChargeHold en boucle pendant la charge, puis
	-- Unbox_Burst à l'éclatement (0,6 s, Land à 0,2 s). Absentes : la charge et l'éclatement se jouent sans elles.
	{ Name = "Unbox_ChargeBrace", Loop = false, Priority = "Action", Marker = "Land" },
	{ Name = "Unbox_ChargeHold", Loop = true, Priority = "Action" },
	{ Name = "Unbox_Burst", Loop = false, Priority = "Action", Marker = "Land" },
	-- L-725 (ANIM-003, Clément 10/12, publiée au nom du groupe et posée dans le DEV) : la seule animation de l'ouverture
	-- (Features.UnboxOpenSequence) : le perso saisit le couvercle à deux mains, force et l'arrache ; 1,33 s, corps entier,
	-- marqueur Impact (image 20) quand le couvercle cède : le colis commence à grandir. Absente : l'ouverture d'avant.
	{ Name = "Unbox_Open", Loop = false, Priority = "Action", Marker = "Impact" },
	-- L-510, L-562 (Clément, publiées et posées dans le DEV ; Features.ToolIdle) : tenue d'un outil ou d'un petit objet en
	-- main, hors coups, jouée par le script Animate de Roblox à la place de sa pose toolnone (AnimationController,
	-- Shared/Anim/ToolIdle ; famille de chaque arme : Config/Tools.Idle). Bras droit seul, boucle, aucun marqueur.
	-- Absente : toolnone, comme avant.
	{ Name = "ToolIdle_Shoulder", Loop = true, Priority = "Action", UpperBodyOnly = true },
	{ Name = "ToolIdle_ShoulderGrinder", Loop = true, Priority = "Action", UpperBodyOnly = true },
	{ Name = "ToolIdle_ShoulderBar", Loop = true, Priority = "Action", UpperBodyOnly = true },
	{ Name = "ToolIdle_Item", Loop = true, Priority = "Action", UpperBodyOnly = true },
	-- L-698 (Clément 10/12, Features.ToolIdleOwnPoses ; publiées, pas encore posées dans le DEV) : tenue sur l'épaule de la rame, de
	-- la machette et de la massue tiki. Absentes (ou interrupteur coupé) : la famille d'avant (Config/Tools.IdleFallback).
	{ Name = "ToolIdle_ShipOar", Loop = true, Priority = "Action", UpperBodyOnly = true },
	{ Name = "ToolIdle_Machete", Loop = true, Priority = "Action", UpperBodyOnly = true },
	{ Name = "ToolIdle_TikiClub", Loop = true, Priority = "Action", UpperBodyOnly = true },
	-- Cantin (12/12, Features.GroupGiftClaim) : FACULTATIVE, à faire par Clément : jouée une fois par RewardsController quand le
	-- joueur prend le cadeau du groupe (CLAIM de UI_Rewards.GiftPage) ; corps entier, sans boucle, aucun marqueur lu.
	-- Absente : rien ne se joue (orange au ContractChecker).
	{ Name = "ClaimGift", Loop = false, Priority = "Action" },
	-- Lot I (Cantin 22/12). L-988 (Clément) : coups corps entier (Config/Tools.HitAnimationsFull) et coup qui casse suivi de la joie
	-- (FinishAnimation ; marqueurs CheerStart à 0,50 s et Cheer à 0,633 s en plus). Shared/Anim/BodyHits, Features.FullBodyHits.
	-- Absentes : la série d'avant.
	{ Name = "Hit_Fists_Jab_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Fists_Hook_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Plunger_Stick_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Plunger_Jab_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Plunger_Swat_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Fists_Finish", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Plunger_Finish", Loop = false, Priority = "Action", Marker = "Impact" },
	-- L-986 (Clément) : coup de batte reçu en zone safe, sans bouger (BatController, Features.SafeHitInPlace) ; 0,40 s, Hit à
	-- 0,033 s. Absentes : l'effet et le son seulement.
	{ Name = "Pushed", Loop = false, Priority = "Action", Marker = "Hit", UpperBodyOnly = true },
	{ Name = "Pushed_Mirror", Loop = false, Priority = "Action", Marker = "Hit", UpperBodyOnly = true },
	{ Name = "Pushed_Hands", Loop = false, Priority = "Action", Marker = "Hit", UpperBodyOnly = true },
	{ Name = "Pushed_Hands_Mirror", Loop = false, Priority = "Action", Marker = "Hit", UpperBodyOnly = true },
	-- L-998 (Clément 22/12, validées ; Features.WeaponOwnAnims) : les 64 noms neufs de onze armes. `_Full` : corps entier, à l'arrêt ;
	-- sans `_Full` : haut du corps, en marche (coups : Shared/Anim/BodyHits ; attentes : Shared/Anim/ToolIdle, jouées sous les
	-- coups, voir AnimationController). `_Full` absente : le nom sans `_Full` ; attente ou coups absents : ceux d'avant.
	-- attentes par arme, en marche : haut du corps
	{ Name = "ToolIdle_FryingPan", Loop = true, Priority = "Action", UpperBodyOnly = true },
	{ Name = "ToolIdle_Sledgehammer", Loop = true, Priority = "Action", UpperBodyOnly = true },
	{ Name = "ToolIdle_Chainsaw", Loop = true, Priority = "Action", UpperBodyOnly = true },
	{ Name = "ToolIdle_Wrench", Loop = true, Priority = "Action", UpperBodyOnly = true },
	{ Name = "ToolIdle_StoneAxe", Loop = true, Priority = "Action", UpperBodyOnly = true },
	{ Name = "ToolIdle_Crowbar", Loop = true, Priority = "Action", UpperBodyOnly = true },
	{ Name = "ToolIdle_Plunger", Loop = true, Priority = "Action", UpperBodyOnly = true },
	-- attentes par arme, à l'arrêt : corps entier
	{ Name = "ToolIdle_FryingPan_Full", Loop = true, Priority = "Action" },
	{ Name = "ToolIdle_Sledgehammer_Full", Loop = true, Priority = "Action" },
	{ Name = "ToolIdle_Chainsaw_Full", Loop = true, Priority = "Action" },
	{ Name = "ToolIdle_Machete_Full", Loop = true, Priority = "Action" },
	{ Name = "ToolIdle_Wrench_Full", Loop = true, Priority = "Action" },
	{ Name = "ToolIdle_TikiClub_Full", Loop = true, Priority = "Action" },
	{ Name = "ToolIdle_StoneAxe_Full", Loop = true, Priority = "Action" },
	{ Name = "ToolIdle_Crowbar_Full", Loop = true, Priority = "Action" },
	{ Name = "ToolIdle_Plunger_Full", Loop = true, Priority = "Action" },
	-- coups propres à la machette, à la massue tiki et à la hache de pierre
	{ Name = "Hit_Machete_DiagDown", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Machete_DiagUp", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Machete_Slice", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Tiki_Smash", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Tiki_Swing", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Tiki_Uppercut", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_StoneAxe_Chop", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_StoneAxe_Side", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_StoneAxe_Wild", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	-- coups à l'arrêt : corps entier
	{ Name = "Hit_Pan_Backhand_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Pan_Flat_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Pan_Overhead_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Sledge_Overhead_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Sledge_Rising_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Sledge_Side_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Chainsaw_Cut_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Chainsaw_Rise_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Chainsaw_Sweep_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Machete_DiagDown_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Machete_DiagUp_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Machete_Slice_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Light_Backhand_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Light_Overhead_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Light_Side_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Tiki_Smash_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Tiki_Swing_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Tiki_Uppercut_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_StoneAxe_Chop_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_StoneAxe_Side_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_StoneAxe_Wild_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Crowbar_Overhead_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Crowbar_Side_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Crowbar_Thrust_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	-- pioche et rame (complément du 22/12)
	{ Name = "ToolIdle_Pickaxe", Loop = true, Priority = "Action", UpperBodyOnly = true },
	{ Name = "ToolIdle_Pickaxe_Full", Loop = true, Priority = "Action" },
	{ Name = "ToolIdle_ShipOar_Full", Loop = true, Priority = "Action" },
	{ Name = "Hit_Pickaxe_Dig", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Pickaxe_Side", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Pickaxe_Rip", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Pickaxe_Dig_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Pickaxe_Side_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Pickaxe_Rip_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Oar_Row", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Oar_Slap", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Oar_Push", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Oar_Row_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Oar_Slap_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Oar_Push_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	-- L-1004 (Clément, 22/12) : arrivée dans le jeu, le joueur casse l'écran de chargement (note
	-- docs/claude/notes/2026-12-22_arrivee_casse_chargement.md). Marqueurs Impact, Grab et Release, répétés, comptés dans l'ordre.
	{ Name = "LoadingBreak", Loop = false, Priority = "Action", Marker = "Impact" },
	-- L-1002 (Clément, 22/12) : l'avatar 3D des écrans de vol (UI/PlayerView) : le voleur dans UI_Revenge, la victime dans UI_StealWin.
	{ Name = "RevengeDance", Loop = true, Priority = "Action" },
	{ Name = "VictimSad", Loop = true, Priority = "Action" },
	-- L-1008 (Clément 22/12, validées ; Features.WeaponOwnAnims) : les 57 noms des neuf dernières armes, mêmes règles que L-998
	-- (note docs/claude/notes/2026-12-22_armes_9_dernieres.md). Absents : l'attente et les coups d'avant.
	-- pelle, massue cactus, piolet, marteau de lave
	{ Name = "ToolIdle_Shovel", Loop = true, Priority = "Action", UpperBodyOnly = true },
	{ Name = "ToolIdle_Shovel_Full", Loop = true, Priority = "Action" },
	{ Name = "ToolIdle_CactusClub", Loop = true, Priority = "Action", UpperBodyOnly = true },
	{ Name = "ToolIdle_CactusClub_Full", Loop = true, Priority = "Action" },
	{ Name = "ToolIdle_IcePick", Loop = true, Priority = "Action", UpperBodyOnly = true },
	{ Name = "ToolIdle_IcePick_Full", Loop = true, Priority = "Action" },
	{ Name = "ToolIdle_MagmaHammer", Loop = true, Priority = "Action", UpperBodyOnly = true },
	{ Name = "ToolIdle_MagmaHammer_Full", Loop = true, Priority = "Action" },
	{ Name = "Hit_Shovel_Slap", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Shovel_Side", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Shovel_Scoop", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Shovel_Slap_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Shovel_Side_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Shovel_Scoop_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Cactus_Slam", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Cactus_Swipe", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Cactus_Uppercut", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Cactus_Slam_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Cactus_Swipe_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Cactus_Uppercut_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_IcePick_Stab", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_IcePick_Hook", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_IcePick_Cross", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_IcePick_Stab_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_IcePick_Hook_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_IcePick_Cross_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Magma_Meteor", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Magma_Sweep", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Magma_Erupt", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Magma_Meteor_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Magma_Sweep_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Magma_Erupt_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	-- meuleuse, marteau, ancre, hache d'incendie, hache d'obsidienne
	{ Name = "ToolIdle_Anchor", Loop = true, Priority = "Action", UpperBodyOnly = true },
	{ Name = "ToolIdle_Anchor_Full", Loop = true, Priority = "Action" },
	{ Name = "ToolIdle_AngleGrinder", Loop = true, Priority = "Action", UpperBodyOnly = true },
	{ Name = "ToolIdle_AngleGrinder_Full", Loop = true, Priority = "Action" },
	{ Name = "ToolIdle_FireAxe", Loop = true, Priority = "Action", UpperBodyOnly = true },
	{ Name = "ToolIdle_FireAxe_Full", Loop = true, Priority = "Action" },
	{ Name = "ToolIdle_Hammer", Loop = true, Priority = "Action", UpperBodyOnly = true },
	{ Name = "ToolIdle_Hammer_Full", Loop = true, Priority = "Action" },
	{ Name = "ToolIdle_ObsidianAxe", Loop = true, Priority = "Action", UpperBodyOnly = true },
	{ Name = "ToolIdle_ObsidianAxe_Full", Loop = true, Priority = "Action" },
	{ Name = "Hit_Anchor_Overhead_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Anchor_Rising_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Anchor_Side_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Axe_DiagBack_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Axe_DiagDown_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Axe_DiagUp_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Grinder_Cut_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Grinder_Rise_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Grinder_Sweep_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Obsidian_Cleave", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Obsidian_Cleave_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Obsidian_Reap", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Obsidian_Reap_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Obsidian_Rise", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Obsidian_Rise_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	-- L-993 (Clément 23/12, publiées ; note docs/claude/notes/2026-12-23_armes_zones_8_a_12.md) : les 20 noms neufs des armes des zones 8
	-- à 12 (Config/Tools). Toujours au contrat, zones éteintes comprises : pas encore posées, orange au ContractChecker.
	{ Name = "Hit_Trident_Stab", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Trident_Stab_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Trident_Sweep", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Trident_Sweep_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_Trident_Thrust", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Trident_Thrust_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "ToolIdle_GoldTrident", Loop = true, Priority = "Action", UpperBodyOnly = true },
	{ Name = "ToolIdle_GoldTrident_Full", Loop = true, Priority = "Action" },
	{ Name = "Hit_FishBone_Flick", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_FishBone_Flick_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_FishBone_Lash", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_FishBone_Lash_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_FishBone_Slap", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_FishBone_Slap_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "ToolIdle_FishBone", Loop = true, Priority = "Action", UpperBodyOnly = true },
	{ Name = "ToolIdle_FishBone_Full", Loop = true, Priority = "Action" },
	{ Name = "Hit_Khopesh_Slice", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_Khopesh_Slice_Full", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Hit_MorningStar_Erupt", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true },
	{ Name = "Hit_MorningStar_Erupt_Full", Loop = false, Priority = "Action", Marker = "Impact" },
} :: { Anim }

-- L-1034 (24/12) : les 14 armes neuves des zones 7 à 12 (Config/Tools, NeedsModel ; une arme se vend quand son modèle, ses trois coups et
-- son attente sont dans la place). Huit noms chacune : ses trois coups, l'attente ToolIdle_<Id>, et leurs versions corps entier _Full.
-- Noms de Clément (note 2026-12-24_armes_et_titre_code.md) pour les baguettes et les zones 10 à 12 ; V0 pour les autres et pour les
-- trois coups de l'épée. Toujours au contrat, comme les 20 de L-993.
Animations.ZoneWeapons3 = {
	{ Id = "MochiMallet", Hits = { "Hit_MochiMallet_Overhead", "Hit_MochiMallet_Side", "Hit_MochiMallet_Rising" } },
	{ Id = "GiantNigiri", Hits = { "Hit_GiantNigiri_Overhead", "Hit_GiantNigiri_Side", "Hit_GiantNigiri_Rising" } },
	{ Id = "GiantChopsticks", Hits = { "Hit_Chopsticks_Right", "Hit_Chopsticks_Left", "Hit_Chopsticks_Both" } },
	{ Id = "CatPaw", Hits = { "Hit_CatPaw_Overhead", "Hit_CatPaw_Side", "Hit_CatPaw_Rising" } },
	{ Id = "RopeToy", Hits = { "Hit_RopeToy_Overhead", "Hit_RopeToy_Side", "Hit_RopeToy_Rising" } },
	{ Id = "BeardedAxe", Hits = { "Hit_BeardedAxe_Overhead", "Hit_BeardedAxe_Side", "Hit_BeardedAxe_Rising" } },
	{ Id = "BeerTankard", Hits = { "Hit_BeerTankard_Overhead", "Hit_BeerTankard_Side", "Hit_BeerTankard_Rising" } },
	{ Id = "VikingShield", Hits = { "Hit_VikingShield_Overhead", "Hit_VikingShield_Side", "Hit_VikingShield_Rising" } },
	{ Id = "MummyFist", Hits = { "Hit_Mummy_Punch", "Hit_Mummy_Hammerfist", "Hit_Mummy_Backfist" } },
	{ Id = "JackalSceptre", Hits = { "Hit_Jackal_Smash", "Hit_Jackal_Bite", "Hit_Jackal_Sweep" } },
	{ Id = "SwordAndShield", Hits = { "Hit_Knight_Overhead", "Hit_Knight_Side", "Hit_Knight_Rising" } },
	{ Id = "BatteringRam", Hits = { "Hit_Ram_Ram", "Hit_Ram_Swing", "Hit_Ram_Heave" } },
	{ Id = "LobsterClaw", Hits = { "Hit_Lobster_Smash", "Hit_Lobster_Pinch", "Hit_Lobster_Side" } },
	{ Id = "Hammerhead", Hits = { "Hit_Shark_Swing", "Hit_Shark_Dive", "Hit_Shark_Ram" } },
}
for _, weapon in Animations.ZoneWeapons3 do
	for _, hit in weapon.Hits do
		table.insert(Animations.Player, { Name = hit, Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true })
		table.insert(Animations.Player, { Name = `{hit}_Full`, Loop = false, Priority = "Action", Marker = "Impact" })
	end
	table.insert(Animations.Player, { Name = `ToolIdle_{weapon.Id}`, Loop = true, Priority = "Action", UpperBodyOnly = true })
	table.insert(Animations.Player, { Name = `ToolIdle_{weapon.Id}_Full`, Loop = true, Priority = "Action" })
end

-- 5 animations dans chaque modèle de vigile, de jour comme de nuit (mêmes noms) ; plus PickUp pour les vigiles de
-- magasin (a252, plus bas).
Animations.Guard = {
	{ Name = "Idle", Loop = true, Priority = "Idle" },
	{ Name = "Walk", Loop = true, Priority = "Movement" },
	{ Name = "Run", Loop = true, Priority = "Movement" },
	{ Name = "Catch", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "Tired", Loop = false, Priority = "Action" },
} :: { Anim }

-- Vigile de nuit (modèle NightGuard) : celles des vigiles, plus Arrest (L-076, livrée le 2026-11-10 ; jouée par
-- GuardService à l'arrestation de nuit).
Animations.NightGuard = table.clone(Animations.Guard)
table.insert(Animations.NightGuard, { Name = "Arrest", Loop = false, Priority = "Action", Marker = "Grab" })

-- a252 (L-244, Clément, 2026-11-18) : vigiles de magasin seulement (pas les vigiles de nuit) : après la capture, il
-- ramasse l'objet tombé au sol ; au marqueur Grab, l'objet passe dans sa main (Guard/CatchPickUp). Pas encore livrée :
-- orange au ContractChecker, l'objet passe dans sa main Chase.CatchPickUp.GrabFallback s après le début du geste.
table.insert(Animations.Guard, { Name = "PickUp", Loop = false, Priority = "Action", Marker = "Grab" })

-- a277 (L-249, L-238 a, Clément) : vigiles de magasin seulement (pas les vigiles de nuit) : course rapide, jouée au lieu
-- de Run au-dessus de Chase.Sprint.FromFactor × sa course normale (Guard/Gait). Pas encore livrée : orange au
-- ContractChecker, Run se joue à sa place. Boucle et priorité comme Run.
table.insert(Animations.Guard, { Name = "Sprint", Loop = true, Priority = "Movement" })

-- L-1017 (Clément, 24/12 ; livrée par L-526) : sursaut du vigile de magasin (pas les vigiles de nuit), 0,5 s, marqueur Alert à
-- 0,167 s. Au contrat pour que le ContractChecker la vérifie ; aucun code ne la joue depuis L-931 (le vigile ne réagit plus à
-- la casse).
table.insert(Animations.Guard, { Name = "Alert", Loop = false, Priority = "Action", Marker = "Alert" })

-- L-987 (Clément, validées et publiées le 22/12 ; Features.GuardLife) : vie du vigile de magasin (pas les vigiles de nuit) :
-- il sifflote, sursaute, siffle au départ de la poursuite et dort sur une chaise. Jouées par GuardLifeController (client).
-- Pas encore posées dans les modèles : orange au ContractChecker, le vigile fait comme avant. GuardStroll et Whistle ne
-- sont pas jouées (variante neutre du 22/12 : ronde à 10 avec Walk, départ sans arrêt avec WhistleRun).
for _, anim in {
	{ Name = "GuardStroll", Loop = true, Priority = "Movement", Marker = "Beat" },
	{ Name = "GuardStrollIdle", Loop = true, Priority = "Idle", Marker = "Beat" },
	{ Name = "GuardHuh", Loop = false, Priority = "Action", Marker = "Freeze" }, -- aussi Question et Resume
	{ Name = "GuardHush", Loop = true, Priority = "Action" }, -- visage seul
	{ Name = "Whistle", Loop = false, Priority = "Action", Marker = "Whistle" }, -- aussi Go
	{ Name = "WhistleRun", Loop = false, Priority = "Action", Marker = "Whistle", UpperBodyOnly = true },
	{ Name = "WhistleGiant", Loop = false, Priority = "Action", Marker = "Whistle", UpperBodyOnly = true },
	{ Name = "GuardDoze", Loop = true, Priority = "Idle", Marker = "Snore" }, -- aussi Startle et Asleep
	{ Name = "GuardWake", Loop = false, Priority = "Action", Marker = "Wake" }, -- aussi Stand
} :: { Anim } do
	table.insert(Animations.Guard, anim)
end

-- 2 animations dans chaque vendeur (Vendor_* des comptoirs du hub). Jouées par VendorService (vague 39) :
-- Idle en boucle, Wave quand un joueur approche (Config/Vendors).
Animations.Vendor = {
	{ Name = "Idle", Loop = true, Priority = "Idle" },
	{ Name = "Wave", Loop = false, Priority = "Action" },
} :: { Anim }

-- Témoins NPC_Witness_Z<n>_0<k> (Clément, liaison L-111, publiées le 2026-11-12 ; réglages relevés dans Studio) :
-- jouées par WitnessService. CallPolice revient en boucle, le code ne réagit qu'au premier marqueur Call.
Animations.Witness = {
	{ Name = "Idle", Loop = true, Priority = "Idle" },
	{ Name = "Walk", Loop = true, Priority = "Movement" },
	{ Name = "Look", Loop = true, Priority = "Action" },
	{ Name = "CallPolice", Loop = true, Priority = "Action", Marker = "Call" },
	-- L-118 point 10 (Clément, livrée : dans Studio au 23/11) : course paniquée à la casse. Boucle et priorité V0, comme Run des vigiles.
	{ Name = "Flee", Loop = true, Priority = "Movement" },
	-- L-172 (Clément, 2026-11-15, livrée : dans Studio au 23/11 ; orange si elle manque) : photos au flash après l'appel ;
	-- à chaque marqueur Flash, WitnessService fait partir le flash de FX_Witness_Flash. Sans elle, le témoin garde
	-- sa pose et le flash part toutes les Witness.Photo.Interval s.
	{ Name = "TakePhoto", Loop = true, Priority = "Action", Marker = "Flash" },
} :: { Anim }

-- Conducteurs du camion de l'événement (liaison L-071, point 7 ; a42) : des modèles avec un Humanoid,
-- rangés par Clément dans ENV_Event_Truck. Idle, jouée en boucle par TruckEventService tant que le
-- camion est là ; sans elle, le conducteur reste immobile. Walk, Run et Catch (livrées par Clément le
-- 2026-11-10, liaison L-083 point 3) : pour la poursuite des conducteurs à la fin du chrono du camion
-- (GuardService.StartDriverChase : Run en poursuite, Catch et son marqueur Impact à la capture ; Walk
-- n'est pas jouée en V0) ; mêmes réglages que les vigiles.
Animations.Driver = {
	{ Name = "Idle", Loop = true, Priority = "Idle" },
	{ Name = "Walk", Loop = true, Priority = "Movement" },
	{ Name = "Run", Loop = true, Priority = "Movement" },
	{ Name = "Catch", Loop = false, Priority = "Action", Marker = "Impact" },
} :: { Anim }

-- Vague 70 (a231, L-223, Clément, publiées le 2026-11-17) : la foule qui regarde le braquage,
-- ReplicatedStorage/Assets/Crowd/Models/NPC_Crowd_01 à _12, <Modèle>/Animations/<Nom>. Toutes en boucle, priorité
-- Action. Marqueur Shout : le cri (son de foule) ; TakePhoto : celle des témoins (même ID, marqueur Flash). Rôles :
-- pour le voleur Cheer, ou HoldSign avec une pancarte Side = "For" ; contre Boo, ou HoldSign avec une pancarte
-- "Against" ; crieur Shout ; photographe TakePhoto. Jouées par WitnessCrowdController (Config/Witness.Crowd).
Animations.Crowd = {
	{ Name = "Cheer", Loop = true, Priority = "Action", Marker = "Shout" },
	{ Name = "Boo", Loop = true, Priority = "Action", Marker = "Shout" },
	{ Name = "Shout", Loop = true, Priority = "Action", Marker = "Shout" },
	{ Name = "HoldSign", Loop = true, Priority = "Action" },
	{ Name = "TakePhoto", Loop = true, Priority = "Action", Marker = "Flash" },
} :: { Anim }

-- 01/12 (L-585, L-587, Clément) : passants du marché de la zone 1, ReplicatedStorage/Assets/Passersby/Models/
-- NPC_Passerby_Z<n>_<NN>, <Modèle>/Animations/<Nom>, chacun avec son caddie soudé (Assets/Passersby/Props/ENV_Z<n>_Caddie :
-- les mains restent sur la poignée dans chaque animation). Aucun marqueur. Look : il se retourne vers le bruit du
-- braquage ; Flee : il s'enfuit avec son caddie. Jouées par PasserbyService.
Animations.Passerby = {
	{ Name = "Idle", Loop = true, Priority = "Idle" },
	{ Name = "Walk", Loop = true, Priority = "Movement" },
	{ Name = "Look", Loop = true, Priority = "Action" },
	{ Name = "Flee", Loop = true, Priority = "Movement" },
	-- Facultative (passant pirate de la zone 2, L-705 ; Cantin, 11/12) : il crie vers la vitrine cassée, marqueur Shout aux
	-- images 8 et 28 (son). Absente : le passant s'enfuit comme avant, sans erreur.
	{ Name = "Shout", Loop = true, Priority = "Action", Marker = "Shout" },
	-- Facultatives (L-1008 point 2, 22/12) : un geste pendant un arrêt ; aucune dans le modèle : Idle.
	{ Name = "Pause_Window", Loop = true, Priority = "Action" },
	{ Name = "Pause_Phone", Loop = true, Priority = "Action" },
	{ Name = "Pause_Wave", Loop = false, Priority = "Action" },
} :: { Anim }

-- Animations du joueur sorties du contrat : le code ne les lit plus. Laissées dans le dossier de Clément, le
-- ContractChecker les signale en note, pas en problème ; il peut les retirer quand il veut (liaison L-157).
Animations.Retired = {
	BenchLift = "banc retiré du jeu (rééquilibrage v2, 2026-11-14)",
	BenchIdle = "banc retiré du jeu (rééquilibrage v2, 2026-11-14)",
	Unbox = "ouverture des colis en base retirée (fin du colis porté, 2026-11-15)",
	Celebrate = "ouverture des colis en base retirée (fin du colis porté, 2026-11-15)",
	ToolIdle_Low = "pied-de-biche tenu sur l'épaule (ToolIdle_ShoulderBar, L-562)",
	ToolIdle_Hip = "disqueuse tenue sur l'épaule (ToolIdle_ShoulderGrinder, L-562)",
} :: { [string]: string }

-- Vague 62 (a204, L-198 ; noms proposés à Clément, tous facultatifs) : la cinématique d'ouverture d'un colis, jouée
-- par RevealController sur une copie locale du rig de caméra ReplicatedStorage/Assets/Cinematics/CAM_Reveal (un
-- AnimationController et son Animator, les pièces CameraPart et ItemAnchor, son dossier Animations ; Config/Reveal).
-- D'abord Open<Rareté> (une par Id de Config/Rarities : OpenCommon … OpenSecret, OpenDivine ; une rareté ajoutée =
-- une ligne ici), puis Grow<Classe>
-- (classe de taille du serveur). Marqueurs, chacun sur son image clé : Open (le colis s'ouvre), Reveal (l'objet
-- apparaît), Grow et Top (début et fin de la croissance : le code agrandit l'objet entre les deux), Explode (le plafond
-- saute : GrowLarge et GrowColossal), Land (fin). Un marqueur absent tombe à la fin de son animation (Explode : à Top) ;
-- une animation absente = repli codé, mêmes étapes. La caméra est animée pour un objet de taille 1 : le code multiplie
-- l'écart CameraPart ↔ ItemAnchor par la taille de l'objet. Priorité Action, sans boucle.
Animations.RigPath = { "Assets", "Cinematics", "CAM_Reveal" }
Animations.RevealMarkers = { "Open", "Reveal", "Grow", "Top", "Explode", "Land" }
Animations.Reveal = {
	{ Name = "OpenCommon", Loop = false, Priority = "Action", Marker = "Reveal" },
	{ Name = "OpenUncommon", Loop = false, Priority = "Action", Marker = "Reveal" },
	{ Name = "OpenRare", Loop = false, Priority = "Action", Marker = "Reveal" },
	{ Name = "OpenEpic", Loop = false, Priority = "Action", Marker = "Reveal" },
	{ Name = "OpenLegendary", Loop = false, Priority = "Action", Marker = "Reveal" },
	{ Name = "OpenMythic", Loop = false, Priority = "Action", Marker = "Reveal" },
	{ Name = "OpenSecret", Loop = false, Priority = "Action", Marker = "Reveal" },
	{ Name = "OpenDivine", Loop = false, Priority = "Action", Marker = "Reveal" },
	{ Name = "GrowSmall", Loop = false, Priority = "Action", Marker = "Land" },
	{ Name = "GrowLarge", Loop = false, Priority = "Action", Marker = "Explode" },
	{ Name = "GrowColossal", Loop = false, Priority = "Action", Marker = "Explode" },
} :: { Anim }

-- a408 (vague GC6, MAJ 5) : agents de sécurité des boutiques (modèles NPC_Bodyguard et NPC_DoorGuard de
-- ReplicatedStorage/Assets/Guards, Contract/Models.ShopGuards). Mêmes noms que les vigiles, jouées par
-- ShopDefenseService : Idle au poste, Run pendant la poursuite (agent), Catch pour la capture ou la poussée (garde de
-- la porte), dont l'effet part au marqueur Impact. Absentes : animations de l'avatar par défaut (Idle, Run), et l'effet
-- part au plus tard Config/ShopDefense.Bodyguard.ImpactMaxWait (ou DoorGuard.ImpactMaxWait) s après le début du geste.
Animations.ShopGuard = {
	{ Name = "Idle", Loop = true, Priority = "Idle" },
	{ Name = "Run", Loop = true, Priority = "Movement" },
	{ Name = "Catch", Loop = false, Priority = "Action", Marker = "Impact" },
	-- a539 (L-506, proposition du chef animation, 27/11) : posées par Clément dans les deux gardes (Walk : celle des
	-- vigiles), pas encore jouées par ShopDefenseService (gardes retirés de la V1, L-488). Réglages V0 comme les vigiles.
	{ Name = "Walk", Loop = true, Priority = "Movement" },
	{ Name = "Hit", Loop = false, Priority = "Action" },
} :: { Anim }

-- a429 (L-339, Clément 24/11) : petite animation en boucle des objets du catalogue v3, ITM_<ItemId>/Animations/Boucle,
-- jouée par l'Animator de l'AnimationController du modèle (ItemLoopController, client) sur l'objet exposé et l'objet
-- porté. Elle ne bouge que des os : elle tourne en même temps que l'idle d'ItemIdleController. Facultative (un objet
-- sans elle reste immobile, sans message). Ne jamais renommer le MeshPart d'un objet animé (la pose porte son nom).
Animations.ItemLoop = { Name = "Boucle", Loop = true, Priority = "Idle" } :: Anim

-- L-982 : scènes « home run » et « police » (Clément, 24/12), jouées sur des copies locales pendant la cutscene.
for _, anim in {
	{ Name = "HomeRunHitter", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "HomeRunThiefSeen", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "HomeRunVictim", Loop = false, Priority = "Action", Marker = "Impact" },
	{ Name = "HomeRunSpace", Loop = false, Priority = "Action", Marker = "Space" },
	{ Name = "HomeRunCrash", Loop = false, Priority = "Action", Marker = "Land" },
	{ Name = "PoliceCaught", Loop = false, Priority = "Action", Marker = "Grab" },
	{ Name = "PoliceHome", Loop = false, Priority = "Action", Marker = "Land" },
} :: { Anim } do
	table.insert(Animations.Player, anim)
end
-- NPC_Police : celles des vigiles (Catch et son marqueur Impact ne changent pas), plus la capture de la scène.
Animations.Police = table.clone(Animations.Guard)
table.insert(Animations.Police, { Name = "PoliceCatchScene", Loop = false, Priority = "Action", Marker = "Grab" })

return Animations
