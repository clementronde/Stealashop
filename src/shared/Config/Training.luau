--!strict
-- Entraînement sur sa parcelle : le tapis (Vitesse) (Partie 1, sections 5.1, 7.5 et 9.4).
-- Rééquilibrage v2 (Cantin, 2026-11-14) : plus de banc ni de Force. Gain du tapis par seconde =
-- GainPerSecond × GainGrowth^(niveau affiché − 1), niveau affiché de 1 à 20 = niveau enregistré de
-- Upgrades.Treadmill + 1 (calcul dans Formulas.TreadmillGain) : 1, 2, 4… 524 288 par seconde.

local DeepFreeze = require(script.Parent.DeepFreeze)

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

local Training = {
	-- Tapis sans invite depuis L-071 (2026-11-08), par sa zone depuis L-093 (TrainingService).
	Treadmill = {
		GainPerSecond = 1, -- Cantin, 2026-11-14 : le niveau 1 rapporte 1 de Vitesse par seconde…
		GainGrowth = 2, -- … multiplié par 2 à chaque niveau du tapis
		-- Cantin, 28/11 (bug « chaque clic donne un ×2 ») : plus de bonus au tap, un clic sur le tapis ne rapporte rien
		-- de plus ; le seul multiplicateur au clic est une bulle ×N que le serveur a créée (BubbleService). Avant : 0.5
		-- (+50 % sur la seconde qui suit un TrainTap). Remettre 0.5 rallume l'ancien bonus.
		TapBonus = 0,
		TapBonusWindow = 1, -- V0 proposé, absent du doc : durée du bonus après un tap (sans effet à TapBonus = 0)
		MaxTapsPerSecond = 6, -- TrainTap au tapis (9.4)
		-- a180 (Cantin, 2026-11-15) : on ne monte qu'arrivé sur la bande par un de ses grands côtés (passer
		-- devant ou derrière ne déclenche rien ; Shared/TrainingZone.track). Interrupteur : false = règle
		-- d'avant (on monte dès l'entrée dans la zone), gardée pour les bancs qui la vérifient.
		SideEntryOnly = true,
		-- a310 : V0, demande de Cantin, 22/11 (« il suffit d'arriver contre un grand côté ») : marge (studs) dont
		-- l'emprise d'entrée déborde de la bande, en travers seulement (les deux grands côtés ; les bouts avant
		-- et arrière restent stricts). 0 = règle d'a180 (au-dessus de la bande elle-même).
		-- a311 : V0, demande de Cantin, 22/11 ; 1,5 → 2,25 après le Play f91 (perso lent arrêté par Collision_Base
		-- à 1,7) : un perso à WalkSpeed 16 qui arrive sans élan bute contre le rebord du châssis (0,78 stud au-delà
		-- de la bande) et garde le centre de son HumanoidRootPart à 1,67-1,73 stud du bord de la bande. 2,25 =
		-- 0,78 de rebord + ~1 stud de demi-épaisseur du perso + une demi-stud de jeu (arrivée en biais). Emprise
		-- des tapis de Clément : 5,16 + 2 × 2,25 = 9,66 studs en travers, dans leur UseZone de 12,8.
		SideEntryMargin = 2.25,
		-- a454 (Cantin, 25/11 : « pour le tapis, tu acceptes aussi qu'on puisse monter par derrière ») : bords de
		-- la bande par lesquels on monte. "Side" = les deux côtés (le long de la course), "Back" = l'arrière (dans
		-- le dos du coureur : à l'opposé du LookVector du UsePoint, lu du modèle ; le bout qui fait face à la
		-- boutique), "Front" = l'avant (la console). Chaque bord de la liste s'élargit de la marge ci-dessus, sur
		-- sa seule longueur, rognée à la UseZone (arrière des tapis de Clément : 1,82 stud) ; les coins et les
		-- bords absents ne déclenchent rien. { "Side" } = règle d'a310 et a311 (côtés seulement).
		EntryEdges = { "Side", "Back" },
		-- a200 (Cantin, 2026-11-15 : « quand on l'améliore, parfois ça nous arrête […] il faudrait que ça
		-- continue ») : quand MachineVariantService remplace le tapis (nouveau palier), la séance passe sur le
		-- nouveau tapis de la même parcelle sans s'arrêter. V0 proposé, absent du doc : délai (s) pendant
		-- lequel une séance dont le tapis vient d'être retiré attend son remplaçant avant de finir.
		SwapGrace = 0.5,
		-- L-608 (Clément, 03/12 ; Features.TreadmillLock / TreadmillLockDev) : rayon (studs, à l'horizontale) du cercle de
		-- montée autour du centre de la bande. V0 proposé, absent du doc : 6, un peu moins que la demi-largeur de la
		-- UseZone des tapis de Clément (12,8 / 2 = 6,4) et au-delà de l'emprise d'entrée d'a310 (9,66 / 2 = 4,83).
		LockRadius = 6,
		-- L-608 : V0 proposé, absent du doc : délai (s) après la montée pendant lequel un saut ne fait pas descendre (un
		-- joueur qui arrive en sautant, touche de saut tenue, n'est pas aussitôt relâché à l'atterrissage).
		LockJumpSettle = 0.25,
		-- Cantin (24/12 ; Features.TreadmillMoveExit / TreadmillMoveExitDev) : bouger ou sauter fait descendre, à côté du tapis
		-- (TrainingController). V0 proposés : HeldTime, déplacement déjà tenu à la montée, compté seulement après ce délai (s ;
		-- comme Tutorial.WalkOff) ; Margin, studs entre le bord de la zone de montée et le joueur posé ; Time, durée (s) du
		-- passage du tapis au sol, sans téléportation (la caméra suit) ; Hop, hauteur (studs) du petit bond qu'il fait.
		MoveExit = { HeldTime = 1, Margin = 1, Time = 0.25, Hop = 1.5 },
	},
}

-- a486 (économie « B/T », Config/Economy) : avec la table 2, 6 crédits par seconde au niveau 1 (et 25 niveaux
-- affichés, Config/Upgrades) : 6, 12, 24… 100M par seconde. Remplacé ici, après coup : la ligne GainPerSecond plus
-- haut reste la table 1. Le serveur garde un seul versement par seconde (TrainingService) ; les 6 apparitions par
-- seconde sont un affichage (Config/TreadmillFX.GainPops, Shared/GainPops).
if ECO ~= nil then
	assert(type(ECO.TreadmillGainPerSecond) == "number", "Config/Training : TreadmillGainPerSecond absent de Config/Economy")
	Training.Treadmill.GainPerSecond = ECO.TreadmillGainPerSecond
end

export type Training = typeof(Training)

return DeepFreeze(Training)
