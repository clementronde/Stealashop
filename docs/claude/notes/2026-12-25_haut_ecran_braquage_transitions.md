# Haut de l'écran : boutique braquée d'abord, transitions ensuite (Clément, 25/12)

> **Transitions et entrée de zone : remplacées par `2026-12-25_annonces_haut_ecran_v4.md` (L-1053).** Ici, seuls les points 5, 6, 7 et 9 sur la boutique braquée restent valables.

**Ordre.** Clément a accepté la **boutique braquée** : fais d'abord les points 5, 6, 7 et 9, on pose l'écran juste après.
**Remplacé ce matin par Clément** : l'événement ne reste plus en place 1 pendant toute sa durée. Son annonce reste environ 6 s, puis glisse en bas à droite en petite icône (`2026-12-25_evenements_disco_contour_glissement.md`, point 3). Tout ce qui suit sur « l'événement toujours visible en haut » (règle, points 1 et 8) ne vaut donc que pendant ces 6 s.
**Transitions** (l'ancien monte, le nouveau descend) : demande de Clément, point 23. Le dessin de l'entrée de zone est refait, mais le mouvement ne change pas.

HAUT DE L'ÉCRAN, 25/12 : ÉCART AVEC LE CODE D'AUJOURD'HUI (origin/main, L-1045), pas une réécriture
Film : 4_transitions.mp4. Règle : 3_tout_en_meme_temps.jpg.

RÈGLE
- Place 1, tout en haut : événement (UI_EventTop, ou UI_EventBanner pour le fourgon). Place 2, dessous : ROBBED (UI_TheftAlert + UI_Wanted.List, avec le décompte), sinon entrée de zone, sinon offres.
- Deux blocs au plus. Bas du dernier bloc : 40 % de la hauteur au téléphone, 25 % sur ordinateur (150 px sur 390, 249 sur 1080 au pire). Sans événement, la place 2 monte tout en haut.
- ROBBED à l'écran : l'entrée de zone n'est pas montrée, ni gardée pour après. RUN! et l'annonce admin gardent leur priorité actuelle.

MOUVEMENT (tous les blocs du haut)
- Sortie : monte hors de l'écran, 0,28 s, Quad In, depuis sa position du moment.
- Entrée : descend de derrière le bord, 0,36 s, Back Out léger (dépassement 1,2 ; Enum Back Out = 1,7, un peu plus fort, acceptable).
- Remplacement : l'entrée part 0,12 s après le début de la sortie, donc 0,16 s de mouvement commun. Total 0,48 s.
- Bloc du dessous quand la place 1 apparaît ou part : glisse 0,22 s, Quad Out. Jamais un saut.
- La place 2 passe derrière la place 1 (DisplayOrder plus bas) : elle sort de dessous la carte de l'événement.
- Mouvements réduits (Motion.IsReduced) : fondu 0,15 s, sans déplacement.

CAS LIMITES
- Zone affichée seulement après 0,25 s passées dedans. Mesuré sur la partie de Clément du 25/12 (journal Studio) : 93 bandeaux, 60 passages sur 90 à moins de 3,95 s du précédent, écarts de 0,21 à 0,62 s au plus serré.
- Pas de file : le dernier gagne. La copie qui sort part d'où elle est.
- Aller-retour : une zone montrée il y a moins de 10 s ne redescend pas ; le bandeau en cours monte. Simulé sur la même partie : 74 bandeaux au lieu de 93.
- Mort, téléportation, retour au lobby : le bandeau monte, l'attente est annulée.

ÉCART DANS LE CODE
1. EventTopController, show() : « and TopSpace.Banner() == nil » cache l'événement pendant l'entrée de zone. Ne plus le cacher quand Banner() vaut "Zone" ; garder "Run" et "Admin". Même ligne dans EventBannerController (setEnabled(gui, space == nil or space.Banner() == nil)).
2. EventTop/Under, ligne 66 : retirer l'exception « zoneOnTop and Icon_Zone1 » ; Under sait déjà descendre UI_ZoneBanner.Banner sous la rangée. place() écrit la position d'un coup : glissement 0,22 s.
3. ZoneBannerController.display() : si shownZone ~= nil, dress() change le bandeau sur place. C'est le remplacement sec que Clément a vu. Cloner Banner, faire monter la copie, habiller l'original et le faire descendre. startGrow (UIScale 0 -> 1,06 -> 1) est remplacé par la descente.
4. ZoneBannerController.hide() quand une alerte arrive : montée 0,28 s au lieu d'une extinction. blocked() : la zone reste bloquée par ROBBED, plus par un événement.
5. WantedController : les cartes n'apparaissent qu'avec ROBBED (même bloc), 6 px dessous. Croix seulement si frappé, voleur sorti avec l'objet : sa carte part sans croix (déjà L-1050, A1). Une carte pour CHAQUE voleur, même sans intrusion : le bandeau n'écrit plus le pseudo.
6. LockTrapController, état Hunt : écrire « 12s » dans UI_TheftAlert.Banner.TimerPlate.Timer, allumer TimerPlate, ne pas montrer UI_LockTrap. TimerPlate est éteint au repos.
7. LockTrapController, états de l'intrus : UI_LockTrap.Banner prend la place 2. En attendant, il est posé sous les cartes (101 px au téléphone) pour ne rien chevaucher.
8. LockTrap.Chase.HideScreens : en retirer UI_EventTop, l'événement reste toujours visible.
9. Pseudo très long (plus de 12 lettres) : pour qu'il soit coupé « … » au lieu de rapetisser à 11 px sur ordinateur, mettre UITextSizeConstraint.MinTextSize de PlayerName à 90 % de sa hauteur en px (environ 11 au téléphone, 18 à 1920).

NOMS NOUVEAUX, à ajouter en facultatif au contrat : UI_TheftAlert.Banner.TimerPlate et .TimerPlate.Timer (TextLabel). UI_LockTrap.Banner.Message : nom déjà au contrat (Message, cherché en profondeur). Tous les autres noms sont inchangés. Retirés de l'écran (facultatifs) : ThiefName, Arrow, Hint, ItemChip, Holding.ItemRate.
