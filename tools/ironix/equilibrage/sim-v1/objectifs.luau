--!nocheck
-- sim-v1 : objectifs de DESIGN, à part du jeu. Rien ici n'est lu dans src/ ni recalculé depuis le jeu : ce sont des
-- cibles écrites par des humains (ou des repères historiques), auxquelles le rapport compare ce qu'il simule.
-- Changer une cible = changer ce fichier, jamais le simulateur.

return {
	-- Temps de jeu (s) du joueur moyen pour atteindre chaque zone, gardés comme référence depuis a513 v2 (27/11) :
	-- « ne pas toucher au début » (Cantin, 27/11) ; zone 6 « ~20 h » (contrainte 6 du dossier du rééquilibrage).
	-- Ce sont les médianes historiques du simulateur a513 v2 (101 parties), définition « premier braquage réussi dans la
	-- zone » : à ne jamais ajuster pour retomber dessus (Cantin, 01/12).
	Zones = {
		[2] = 9 * 60,
		[3] = 41 * 60,
		[4] = 1 * 3600 + 51 * 60,
		[5] = 6 * 3600 + 34 * 60,
		[6] = 22 * 3600 + 31 * 60,
	},
	ZoneSixCible = "environ 20 h de jeu (≈ 2 semaines à 1 h 30 par jour)",
	Source = "a513v2-rapport.md (101 parties, médianes) ; dossier du rééquilibrage, contraintes 5.6",
}
