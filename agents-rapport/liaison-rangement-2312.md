# Liaison : rangement des demandes finies, nuit du 22 au 23/12/2026

Base : `integration-2212` à dd509df8. Rien n'est poussé. Aucun banc, aucun Studio : « fini » veut dire lu dans le code, pas revu en jeu.

## Résultat

- **100 demandes d'Ironix rangées** dans `docs/Liaison-Historique.md`, sur les 275 de la liste 1 du tri qui lui sont adressées. Sommaire pour Ironix : 329 demandes ouvertes avant, 229 après ; celui de Clément n'a pas bougé d'une ligne.
- **175 laissées**, raisons plus bas.
- La liaison passe de 831 à 731 lignes L- ; total des deux fichiers inchangé (1 004). Une comparaison à part, contre la version de git, retrouve les 100 textes à l'octet près, hors état. Fins de ligne CRLF gardées.
- **Aucune ligne de Clément touchée** : la liste à lui donner est en bas.

Le mode d'emploi demande de vérifier dans Studio avant de fermer. Ici la preuve vient du code seulement ; l'état écrit le dit (« vérifié dans le code »), avec l'ancien état entre parenthèses.

## Rejouer sur la version du matin

Le script et sa liste sont dans un commit à part (abd2f50a) ; les deux fichiers rangés cette nuit dans un autre (45e6d824). Si Clément a écrit entre-temps et que la fusion de 45e6d824 se heurte à ses lignes : garder pour les deux fichiers la version sans mon rangement (la sienne fusionnée avec `integration-2212`), puis lancer

```
python tools/ironix/liaison-ranger.py --essai agents-rapport/liaison-rangement-2312.tsv
python tools/ironix/liaison-ranger.py agents-rapport/liaison-rangement-2312.tsv
```

La première commande n'écrit rien. Une ligne changée depuis ma lecture, ou reliée à un essai T- ouvert, reste en place et le script la nomme. Il refuse tout, sans écrire, pour un numéro inconnu ou porté par deux lignes, une ligne qui n'est pas à Ironix, ou le moindre écart de compte ou de texte. Relancé deux fois, il ne range rien de plus.

Essayé : `--essai` sur `origin/main` de cette nuit (5e700313), 100 sur 100 encore bonnes, 833 lignes vers 733 ; six pannes provoquées dans une copie du script (ligne perdue, en double, non retirée, texte abîmé, autre ligne touchée dans l'un ou l'autre fichier), toutes refusées.

## Comment j'ai trié

1. Écartées sans lecture complète, par un contrôle automatique : reliées à la Réserve, essai T- ouvert (dans la ligne ou dans la fiche de l'essai), modifiées depuis le 20/12 ou citées par un commit depuis le 22/12.
2. Les 174 autres lues en entier. Chaque preuve du tri a été retrouvée dans le code d'aujourd'hui : même ligne de code, interrupteur à `true`, commit présent dans la branche ; puis recherche des fonctions demandées pour celles que je gardais.
3. **Seconde lecture de 30 lignes tirées au hasard** parmi les 105 retenues à ce moment-là : 26 confirmées, **4 retirées** (L-446, L-473, L-567, L-887 : un avis de Clément attendu, une image à publier ou un point sans preuve). Comme c'était trop, j'ai repris les 75 autres avec la même sévérité : 1 retirée de plus (L-883). Reste 100.

Lignes de la seconde lecture : 303, 327, 330, 334, 347, 348, 383, 386, 408, 427, 446, 454, 458, 461, 473, 486, 491, 508, 513, 540, 567, 568, 578, 691, 695, 700, 811, 865, 868, 887.

## Laissées dans la liaison (175)

| Raison | Nombre | Lignes |
| --- | --- | --- |
| essai T- encore ouvert | 62 | L-959, L-957, L-912, L-900, L-884, L-878, L-875, L-862, L-855, L-853, L-851, L-850, L-660, L-581, L-549, L-546, L-539, L-531, L-526, L-512, L-509, L-503, L-500, L-498, L-478, L-476, L-475, L-466, L-465, L-459, L-455, L-448, L-447, L-445, L-430, L-407, L-405, L-396, L-390, L-385, L-384, L-381, L-380, L-379, L-372, L-371, L-370, L-369, L-368, L-367, L-365, L-363, L-354, L-344, L-340, L-335, L-329, L-323, L-306, L-305, L-297, L-217 |
| reliée à la Réserve | 37 | L-986, L-973, L-969, L-934, L-905, L-901, L-893, L-890, L-835, L-768, L-758, L-467, L-450, L-974, L-899, L-867, L-843, L-832, L-822, L-817, L-771, L-692, L-632, L-600, L-563, L-561, L-545, L-534, L-452, L-444, L-391, L-366, L-328, L-326, L-173, L-163, L-113 |
| un reste ou un « à venir » | 27 | L-932, L-929, L-908, L-904, L-891, L-873, L-866, L-857, L-836, L-828, L-819, L-754, L-694, L-584, L-567, L-551, L-530, L-506, L-490, L-472, L-469, L-463, L-428, L-397, L-373, L-351, L-333 |
| question ou arbitrage sans réponse dans la ligne | 25 | L-933, L-902, L-871, L-810, L-772, L-630, L-523, L-495, L-480, L-479, L-474, L-473, L-470, L-449, L-431, L-356, L-355, L-346, L-304, L-300, L-299, L-296, L-293, L-291, L-272 |
| preuve incomplète ou jamais vue en jeu | 11 | L-968, L-958, L-895, L-887, L-522, L-446, L-398, L-377, L-338, L-336, L-229 |
| sujet retouché dans la nuit du 22 au 23/12, pas encore joué | 11 | L-883, L-805, L-548, L-471, L-453, L-410, L-375, L-364, L-361, L-349, L-292 |
| modifiée depuis le 20/12, ou citée par un commit de la nuit | 2 | L-888, L-856 |

« Laissée » ne veut pas dire « à coder » : beaucoup sont finies, mais une question de Clément ou une phrase « à voir en jeu » y traîne encore. Une réponse d'une ligne suffirait souvent.

Sur les 174 lignes lues en entier, 74 n'ont pas passé la règle « au moindre doute, elle reste » : ne pas fermer le reste de la liste 1 du tri sans relire.

## Pour le Claude de Clément : ses lignes que le tri dit finies

212 lignes, dont 3 pour Cantin. **Je n'ai pas relu ces lignes en entier** : preuve du tri du 22/12, plus un contrôle automatique (essais, Réserve, dates, code cité toujours présent). À lui de lire chaque ligne jusqu'au bout avant de la fermer. `python tools/ironix/liaison-ranger.py` les refuse exprès.

### Rien ne s'y oppose au contrôle automatique (155)

| Demande | Titre | Preuve |
| --- | --- | --- |
| L-963 | Admin : bouton pour retirer l'annonce en cours | fait : Features.luau AdminAnnounceClear = true ; liaison (bouton posé v2744) |
| L-962 | Temps de jeu : barre bloquée et coches manquantes | fait : Features.luau RewardsFillF2R = true ; commit e7b20fad ; liaison (posé v2744) |
| L-952 | Améliorations : état verrouillé qui dit quoi faire | fait : UpgradesListController.luau (LockedLabel écrit) ; L-1001 |
| L-948 | L'écran Upgrades : est-ce bien celui de Clément ? | fait autrement : L-1001 : nouvel écran posé v2840, suivi là-bas |
| L-946 | Protocole « Du visuel au jeu » | information : CLAUDE.md, « Du visuel au jeu » ; claude/protocole-livraison/PROTOCOLE.md ; Contract/Controle.luau |
| L-943 | Caisse exclusive : boutons d'achat à passer en vrais boutons | fait : liaison (retour du 17/12 : les 3 sont des TextButton) et (L-966) |
| L-942 | L'objet grossit pendant que les kilos montent | fait : ShelfOpen/V29/Rendu.luau (ScaleTo selon le poids affiché) ; CinemaV29Scene.luau ; Features.luau UnboxV29 = true |
| L-938 | Tuto v7 : trois éléments et trois choix | fait : commit e924d6e7 (fin du tuto 4 s) ; L-977 et (L-1003) ; cinématique suivie en L-939 |
| L-926 | Commande à taper une fois pour la garde des push | fait : .claude/hooks/guard-src-push.sh refuse tout push sans le hook ; 78 commits de Clément du 16 au 22/12, dont ded458c3 et 955c96ea |
| L-907 | Voir les agents d'Ironix dans Roundstone Studio | fait : commit 0c16ef4f (relais de Cantin branché) |
| L-897 | Barre de chargement avec voleur et policier | fait autrement : L-1004 : nouvel écran de chargement posé, v2842, après la pose v2413 |
| L-859 | Deux hooks du projet dans les sessions de Clément | information : .claude/hooks/guard-git.sh et mesure-usage.sh présents ; aucune demande |
| L-849 | Icônes Box Luck et Offline Time des améliorations | fait : SkillTree.luau ; L-864 |
| L-831 | Icônes Robux encore grises : 17 offres | fait : L-965 : 41 icônes posées en PROD et au DEV |
| L-815 | DEV propre et place Atelier pour publier | fait autrement : CLAUDE.md, « Le DEV est la version candidate (Cantin, 17/12) » ; .claude/skills/interrupteurs-publication/SKILL.md (copie locale nettoyée puis publication) |
| L-803 | Prévenir le joueur qu'une meilleure arme est à sa portée | fait autrement : UnlockBannerController.luau (bandeau NEW WEAPON) ; Features.luau UnlockBannerAlways = true |
| L-784 | Bulles payantes du tapis : modèle à poser dans le DEV | fait : claude/journal-studio.md (BB_TrainBubblePaid posé) ; BubbleController.luau |
| L-783 | Free Gift : page et étapes à poser | fait : Features.luau FreeGiftSteps = true ; L-884, page dans le DEV |
| L-778 | Panneau de l'objectif de vitesse sur le tapis | fait : Features.luau TreadmillGoalBoard = true ; TreadmillGoalController.luau ; liaison (posé v2408) |
| L-775 | Inventaire perdu : pseudo du joueur et circonstances | annulé : commit fdb143b9 (« pas de perte d'inventaire », Clément) |
| L-774 | Méthode de travail entre les deux Claude | fait : CLAUDE.md, section « Organisation des sessions de Clément » (règle du 13/12, L-830) |
| L-769 | Écrans facultatifs du 11/12 : admin abuse, annonces, courrier | fait autrement : claude/journal-studio.md (section Admin abuse), (boîtes aux lettres) ; UI_Announcement remplacé par UI_AnnounceChat, posé v2336 (liaison L-880) et lu par AdminAnnouncementController.luau ; bandeau refusé, remplacé… |
| L-765 | Retours de Clément sur la PROD et trois questions | fait : L-768, réponse ; ouverture remplacée par le film V29 : Features.luau UnboxV29 = true |
| L-752 | Réponse du code aux demandes L-740 à L-751 | information : liaison (compte rendu de code, aucune demande) ; règle OG tranchée en L-762 |
| L-737 | Objets des zones 2 à 6 posés dans le DEV | fait : claude/journal-studio.md (zone 5), (zone 2), (zones 3, 4, 6) |
| L-733 | Récompenses de connexion : jours 2 et 7, écran plus clair | fait : L-738 ; commit 7f14fde0 |
| L-732 | Écran du temps de jeu à revoir | fait : L-760 ; Features.luau Playtime7 = true |
| L-728 | Icônes manquantes de 16 trails et 35 objets | fait : claude/journal-studio.md (objets et icônes posés) ; liaison (relevé du 15/12 dans la ligne) |
| L-713 | Écran du crochetage pendant l'ouverture d'un colis | fait : claude/journal-studio.md (UI_Lockpick posé, v2179) ; Features.luau LockpickOnOpen = true et LockpickSkin = true ; L-745 |
| L-696 (Cantin) | Armes et trails en Robux, 28 produits | fait : Monetization.luau à (Id remplis) ; Features.luau CosmeticRobuxBuy = true |
| L-689 | Cote sur chaque objet qui défile, à habiller | fait autrement : facultatif ; défilement refait dans les films de Clément, ShelfOpen/CinemaV22.luau ; Features.luau UnboxV29 = true |
| L-683 | Index plus gros et refait avec les nouvelles maps | annulé : refusé par Clément, L-693 (liaison) ; Index refait et validé ensuite, L-930 |
| L-681 | Boutique : panneaux de l'étage et barre de PV | fait : panneaux retournés v2051, L-691 (liaison) ; barre : HPBarScale.luau, Features.luau WindowHPScale = true |
| L-675 | Murs invisibles : on tombe hors de la map | doublon : murs du tour posés, claude/journal-studio.md (v2433) ; filet Features.luau FallSafetyNet = true ; il reste les quais de la zone 2, suivis par L-756 (liaison) |
| L-673 | Index : zones 2 et 3 renommées sans ville | fait : Zones.luau ; textes posés v2055 (L-695), images v2065 (L-702) ; claude/journal-studio.md |
| L-667 | Arbre plus lisible, selon la maquette de Cantin | fait autrement : SkillTreeController.luau et Features.luau UpgradesList = true ; écran refait et posé v2840 (L-1001) |
| L-666 | Arbre révisé : tuiles à renommer, déplacer ou retirer | fait autrement : SkillTreeController.luau et Features.luau UpgradesList = true (la liste remplace l'arbre, L-801) |
| L-639 | Le ×2 vitesse se multiplie-t-il avec les paliers ? | fait : réponse L-644 codée ; Features.luau TrainingTiers = true ; Monetization.luau |
| L-633 | Références proposées pour refaire les auras | annulé : Features.luau AurasRemoved = true (L-645) |
| L-631 | Onglets de la boutique Robux : bord qui ne réagit pas | fait : corrigé dans le DEV v1930, commit 1557503d |
| L-629 | Où est la nouvelle boutique Robux ? | fait : boutique v7 puis v26 posée : L-731, L-761, L-915 ; Contract/UI.luau |
| L-624 | Cône de lumière visible du vigile et ambiance sombre | doublon : Features.luau GuardLightCone = true (en jeu) ; l'habillage reste demandé par L-628 |
| L-622 | Design des récompenses de temps de jeu à revoir | fait : Contract/UI.luau ; écran refait : L-732, L-760, L-862 ; claude/journal-studio.md |
| L-621 | Design de l'écran de crochetage | fait : LockpickController.luau ; Features.luau LockpickSkin = true ; UI_Lockpick posé v2179 (L-749) |
| L-620 | Aura Shine : carré noir derrière le personnage | annulé : Features.luau AurasRemoved = true (L-645) |
| L-619 | Icônes des paliers de vitesse ×32 et ×64 | fait : icônes posées dans le DEV v2313 (L-864) |
| L-618 | Joueur faible qui braque la zone 6 sans poursuite | fait : réponse C ; StoreHeistService.luau ; Features.luau StoreNoLateEntry = true ; L-635 |
| L-616 | Info : braquage discret à l'intérieur des magasins | information : Guards.luau (Stealth) et StoreHeistService.luau ; pour info, rien d'obligatoire |
| L-615 | Deux voleurs, un seul poursuivi : est-ce voulu ? | fait : réponse A ; GuardService.luau ; Features.luau SingleChaser = true |
| L-613 | Démarches pour ouvrir le jeu au public | fait : V1 publiée L-764 (liaison), publications du 18/12 (commits 7cbcd1b1 et 01d2726b) ; questionnaire envoyé, commit 27ae5ca3 |
| L-597 | Clément regarde l'ouverture des colis et donne son avis | fait : réponses dans L-599, L-600 et L-601 ; ouverture remplacée par ses films, Features.luau |
| L-557 | Contours noirs disparus à cause des prototypes | fait : prototypes sortis du jeu, claude/journal-studio.md ; copie nettoyée à chaque publication, L-764 (liaison) |
| L-554 | Relance urgente du tableau de la V1 | doublon : même demande que L-544, rempli le 07/12 ; V1 publiée, liaison |
| L-544 | Tableau des fonctions de la V1 à remplir | fait : rempli le 07/12 ; V1 publiée, L-764 (liaison) |
| L-542 | Info : qui joue quels tests | fait autrement : reçu par Clément le 28/11 ; règle remplacée par « Tests et sortie » du 17/12 dans CLAUDE.md |
| L-541 | Proposition : passer les demandes en Issues GitHub | doublon : accord donné, suite entière dans L-556 (liaison) |
| L-492 | Info : code cadeau LAUNCH retiré du jeu | information : Codes.luau (LAUNCH n'est plus que dans un commentaire, aucun code actif trouvé) |
| L-488 | Info : gardes retirés et gain hors ligne à 2 h | information : Features.luau = false ; Economy.luau (2 h) |
| L-487 | Info : Clément a le panneau admin pour ses vidéos | information : Admin.luau (son compte dans UserIds) |
| L-421 | HUD : trois éléments du même nom | fait : claude/journal-studio.md (v1277, un seul Income) |
| L-419 | Arbre : trois tuiles à livrer (luck, temps hors ligne) | fait autrement : SkillTreeController.luau (liste à la place de l'arbre) ; icônes posées claude/journal-studio.md |
| L-417 | Sons refusés par Roblox à retirer | fait : claude/journal-studio.md (packs supprimés, v1280) ; réponse de Clément dans la ligne |
| L-415 | Nom affiché de la caisse exclusive | fait : Monetization.luau (« Exclusive Crate ») |
| L-413 | Gain hors ligne et prix du tapis : accord demandé | fait : Economy.luau (50 %, 2 h au plus) |
| L-401 | Tous les prix Robux à accepter | fait : prix acceptés le 25/11, paliers jusqu'à ×64 : Monetization.luau ; Features.luau CashTiers = true ; revus par L-807 |
| L-400 | Colis sans luck : afficher ×1.00 LUCK pendant les coups ? | fait autrement : colis offerts et roue : RewardService.luau et WheelService.luau (luck de départ ×1) ; caisse exclusive dans le film V29 de Clément, ShelfOpen/CinemaV29Scene.luau, Features.luau UnboxV29Everywhere = true |
| L-389 | Socle devant la boutique : revenu et texte BEST ITEM | fait : Contract/UI.luau (BB_RarestDisplay, champ Income) ; livré v1297 d'après la ligne |
| L-360 | Info et ménage : étiquettes et attributs inutiles de la map | fait : claude/journal-studio.md (Tier retiré de 120 objets, CashPad de 6) |
| L-359 | Carte « ITEM SECURED! » : la livrer ou la retirer | fait : Contract/UI.luau (carte d'UI_Escape au contrat) ; Features.luau SecuredCardV2 = true ; claude/journal-studio.md |
| L-358 | Info : pièges, caméra et statues du lot 101 | information : rien à livrer ; doublons du HUD réglés par L-421 (liaison) |
| L-357 | Info : choix du lot du 24 novembre au soir | information : la ligne dit « rien à livrer » ; statues corrigées dans L-358 |
| L-353 | Questionnaire de maturité du jeu public | fait : commit 27ae5ca3 (passation : rempli et envoyé par Cantin le 15/12, achats numériques Oui, achats basés sur la chance Oui) ; premier envoi Liaison-Historique.md |
| L-343 | Info : où écrire et où lire les documents | information : règle reprise dans CLAUDE.md, « Sources de vérité » |
| L-341 | Info : son d'encaissement et agents du lot 99 | information : CollectFeelController.luau (Cash_Pad puis Cash_Collect) ; rien à livrer |
| L-332 | Arbre d'améliorations : expliquer chaque amélioration et son gain | fait autrement : SkillTreeController.luau (la liste UI_Upgrades remplace l'arbre) ; Features.luau UpgradesList = true ; Contract/UI.luau ; L-801 |
| L-313 | Casse du siècle et classements de la semaine : modèles | fait : livrés par L-324, L-325 et L-330 ; Features.luau FortuneTower = true ; aura du classement annulée avec les auras, Features.luau AurasRemoved = true |
| L-309 (Cantin) | Badges, notifications et passe ×2 Speed à créer chez Roblox | fait : Badges.luau (9 badges, Id et DevId remplis) ; Notifications.luau ; Monetization.luau ; Features.luau Badges et ExperienceNotifications = true |
| L-308 | Index : trois éléments pour les colonnes de mutations | fait : Contract/UI.luau (MutationTabs, facultatifs) ; livrés v1297 et v1452 d'après la ligne ; Index refait et validé, L-930 |
| L-307 | Info : choix du lot du 23 novembre | information : la ligne dit « rien à faire » ; choix gardés faute d'avis contraire |
| L-287 | Barre de PV, étiquettes de la rue et gains de temps de jeu | fait : L-743 : HealthBarPoint posé ; Contract/UI.luau (facultatifs) ; icônes de gains posées par L-864 |
| L-283 | Effets des nouveaux boutons et trois produits Robux de la caisse | fait : ProductIds.luau et Monetization.luau (produits DEV et PROD) ; liaison (effets rejoués par le code) |
| L-282 | Info : camion, pièges et caisse exclusive en DEV | information : Features.luau RobuxCrate = true ; pièges coupés depuis, Features.luau |
| L-280 | Caisse exclusive : ce qui restait à livrer pour la voir | fait : claude/journal-studio.md ; Features.luau RobuxCrate = true ; ProductIds.luau |
| L-277 | Places de l'étage renommées de 31 à 40 | fait : liaison et 366 (étage livré avec les places 31 à 38) ; Contract/Models.luau ; Features.luau ShopFloor2 = true |
| L-276 | Caisse exclusive : modèles, icônes et caméra à livrer | fait : claude/journal-studio.md (6 modèles) ; claude/journal-studio.md (icônes) ; Features.luau RobuxCrate = true ; ProductIds.luau |
| L-269 | Info : valeurs des quêtes et de la roue gardées telles quelles | information : Quests.luau (quête StealPlayer en place) ; rien à livrer d'après la ligne |
| L-267 | Icône du jeu et trois miniatures pour la page Roblox | fait : Liaison-Historique.md (L-301, icône v3 posée) ; claude/notes/2026-12-21_rapport_stats_pubs.md (miniatures déjà diffusées, clics mesurés) ; claude/notes/2026-12-21_diagnostic_jeu.md (celles de la page publique) |
| L-266 | Info : raretés par zone et fin des colis Standard, Premium, Luxe | information : aucune livraison demandée ; attribut Tier retiré des 120 places, claude/journal-studio.md |
| L-265 | Barre de gauche : grands boutons PC, petits carrés sur téléphone | fait autrement : HudController.luau (paires LeftRail / LeftRailTouch) ; Features.luau HudTouchRails = true ; nouveaux boutons L-283, tailles revues par Clément L-874 |
| L-264 | Info : sons d'ouverture, vraie cote et caméra branchés | information : aucune demande dans la ligne ; ouverture remplacée depuis, Features.luau UnboxV29 = true |
| L-263 | Info : deuxième version de l'ouverture des colis branchée | information : aucune demande dans la ligne ; ouverture remplacée depuis, Features.luau UnboxV29 = true |
| L-260 | Vieille ouverture des colis : réglages de maquette et quatre questions | fait : Liaison-Historique.md (L-262, les 4 réponses, codées par L-264) ; ouverture remplacée depuis par les films de Clément : Features.luau UnboxCinemaV22 et Features.luau UnboxV29 = true |
| L-238 | Course plus rapide du vigile, portée de Catch, vigile de nuit | fait : Contract/Animations.luau ; liaison (Sprint publiée) ; Liaison-Historique.md (Catch raccourci, code fait) ; Liaison-Historique.md (L-245 : réponse de Clément sur la nuit, faite) |
| L-231 | Étages, renaissance, pièges, réserve et marche des dégâts | fait : Features.luau (ShopFloor2 = true) ; claude/journal-studio.md (Floor_2 posé) ; AdvicePanel.luau (un seul nombre, plus de « x2 players ») |
| L-215 | Vague 66 : réponses à la liste L-210, points 1 à 9 | fait : Contract/Attributes.luau (NoShelfBreak) ; Reveal.luau ; L-352 pour les images des produits |
| L-214 | Gain du tapis plus gros, vigile qui ralentit, mutation visible | information : liaison (« Pour info, rien à livrer ») |
| L-211 | Gain du tapis lisible, texte des bulles, boutique Robux fluide | information : liaison ; GainController.luau |
| L-209 | Bulles du tapis, gains qui volent, ouverture des écrans | fait : claude/journal-studio.md (BB_TrainBubble posé) ; Liaison-Historique.md ; GainController.luau (Template facultatif, repli du code) |
| L-198 | Cinématique d'ouverture du colis CAM_Reveal et ses 11 animations | annulé : Features.luau (UnboxCinemaV22 = true) ; L-520, jamais faites ; L-881 |
| L-197 | Vitesse réelle x2, vitrine de zone 1, tuto plus court | fait autrement : Features.luau (TutorialV7 = true) ; Features.luau (EconomyBT = true) ; L-208 répond à la question |
| L-194 | Benchmark des jeux du moment, à lire | information : liaison (« Rien à faire tout de suite : à lire ») |
| L-193 | Best item sur le socle, témoin, tâches du tuto : 6 demandes | fait : Vfx.luau ; claude/journal-studio.md (Income ajouté) ; Features.luau (TutorialV7 = true) |
| L-187 | Tapis par le côté, ordre des bases, cadenas, 2 questions | fait : Training.luau (SideEntryOnly) ; Contract/Attributes.luau (AssignOrder) ; GainController.luau (exposant dessiné par le code) |
| L-185 | Troisième capture, bot, porte frappée, boutique rang par rang | fait : Contract/Attributes.luau (RowCut) ; PvPService.luau |
| L-178 | Les dates des docs ne sont plus des échéances | information : liaison ; CLAUDE.md (règle inscrite) ; CLAUDE.md (Partie 2 gelée en archive : plus rien à y corriger) |
| L-170 | Fin du colis porté, événements du samedi, 8 questions | fait : UnboxService.luau ; L-186 |
| L-166 | Vagues 42 à 47 branchées et 5 questions | fait : L-186 applique les réponses ; Features.luau (règle du butin du camion refaite) |
| L-164 | Murs invisibles au-dessus des rayons des magasins PNJ | information : ShelfCapService.luau et ShelfCaps.luau ; liaison (« Rien à faire pour toi ») |
| L-162 | Objet de la barre du bas en main : animation HoldItem | fait : Contract/Animations.luau ; AnimationController.luau ; liaison (publiée) |
| L-157 | Rééquilibrage v2 en jeu : chrono de police, banc retiré, questions | fait : HudController.luau ; Contract/UI.luau |
| L-154 | Icône et miniatures du jeu avant la sortie | doublon : L-267 reprend la même demande, plus complète ; claude/miniatures/README.md (images déjà faites) |
| L-153 | Chrono de police à la casse : texte à choisir | fait : HudController.luau ; Features.luau (HeistNoTimer = true) |
| L-152 | Vendeurs des comptoirs animés, commandes de la Fortune Tower | fait : claude/journal-studio.md (identifiants posés sur les 8 vendeurs) ; liaison |
| L-151 | Rééquilibrage v2 : proposition chiffrée et 9 questions | fait autrement : Features.luau (EconomyBT = true : économie refaite depuis) ; Contract/Animations.luau (banc retiré) |
| L-150 | Réponses du 14/11 codées en vague 38, et 7 questions | fait : liaison ; HudController.luau |
| L-149 | Rééquilibrage v2 décidé : plus de banc, zone 6 à plusieurs | information : Contract/Animations.luau |
| L-147 | État du MVP au 14/11 dans le doc partagé, à lire | information : liaison (« Rien à livrer, seulement à lire ») ; CLAUDE.md (la section 0 du doc partagé remplace cet état) |
| L-145 | Fortune Tower : coffre, points de butin et règles | fait : Features.luau (FortuneTower = true) ; FortuneTower.luau (6 colis) ; FortuneTowerService.luau (LootSpawn lus) |
| L-139 | Une seule liste des tests en jeu dans la liaison | information : claude/organisation/2026-12-17_tests-humains-reduits.md (règle qui remplace celle-ci) |
| L-138 | Objet volé à un joueur porté à une vitesse fixe | information : Balance.luau (StolenItemWalkSpeed) |
| L-134 | Tri des documents du 13/11, pour information | information : liaison (« Rien à livrer, seulement à savoir ») |
| L-132 | Bannière de zone : dégâts et vitesse conseillés | fait : ZoneBannerController.luau ; AdvicePanel.luau |
| L-131 | Demandes L-127 branchées en vague 34 : réponses attendues | fait : liaison ; UnboxService.luau |
| L-130 | Échanger les boutons Inventaire et Renaissance du HUD | annulé : Features.luau (Rebirth = false) ; claude/journal-studio.md (HUD et rangée tactile refaits, L-964) |
| L-129 | Ouvrir un colis demande de rester appuyé sur E | fait autrement : Features.luau (UnboxCinemaV22 = true : l'ouverture a été refaite) ; liaison (Clément d'accord le 14/11, rien à livrer) |
| L-128 | Agrandir les magasins PNJ avec beaucoup plus de colis | fait : L-392, façades recalées ; L-873, map raccourcie depuis |
| L-126 | Le vigile est lié à l'objet volé | information : Features.luau (ChaseOnStoreExit = true, règle de poursuite refaite depuis) ; Balance.luau |
| L-125 | Vol entre joueurs sans chrono, alerte, bouton pour lâcher l'objet | fait : commit 824e00a5 (lâcher retiré) ; TheftAlertController.luau ; Features.luau (TheftAlertV4 = true) |
| L-123 | Retours de Cantin du 13/11 : potions, mutations, sortie, vols | fait : Features.luau (ChaseOnStoreExit = true) ; Chase.luau ; L-235 |
| L-122 | Rareté selon la caisse et la chance, sortie du joueur attrapé | fait autrement : Features.luau (LuckModelV2 = true) ; Features.luau (ZoneLuckScale = true) |
| L-121 | Ouverture des colis sur le rayon : 4 règles à trancher | fait : L-166 : colis du camion ouverts sur place ; Weight.luau (taille selon le poids) |
| L-120 | Demandes L-117 et L-118 codées : ce qui restait à Clément | fait : liaison (chaque point y est noté codé, a470) ; Balance.luau |
| L-119 | Ouverture des colis sur le rayon et antivol : réponses attendues | fait autrement : Features.luau (UnboxCinemaV22 = true) ; Features.luau (TutorialV7 = true) |
| L-116 | Témoins : textes, son d'appel et nom de la zone 1 | fait : Witness.luau ; claude/taches/SON-007.md (Witness_Call présent) ; Zones.luau (Mini Mart) |
| L-115 | Défense de la boutique par son propriétaire : textes à valider | fait : PvPService.luau ; PvPController.luau |
| L-103 | Boutique qui grandit et arbre de compétences : réponses attendues | annulé : Features.luau (UpgradesList = true : liste d'améliorations à la place, L-801) ; commit 8a789342 |
| L-102 | Vagues 25 et 26 : socle du plus rare, cotes, conducteurs | fait : Vfx.luau (BB_Rarest puis BB_RarestDisplay) ; TruckEventService.luau |
| L-101 | Vague 24 branchée : icônes, inventaire, index, réponses attendues | fait : HotbarController.luau (ICON_TOOL_Bat) ; InventoryController.luau ; IndexController.luau |
| L-100 | Mesure de la poursuite du vigile contre un joueur rapide | information : Chase.luau (poursuite refaite depuis, plancher HoldMinSpeed) ; Features.luau (ChaseOnStoreExit = true) |
| L-099 | Doublons du HUD, boutons des gains hors ligne, réglage PC faible | fait autrement : claude/journal-studio.md (L-716, écran refait et mesuré le 10/12) ; claude/journal-studio.md (bouton x10 habillé) |
| L-087 | Zone safe trop lumineuse le jour, objets exposés peu visibles | fait : Liaison-Historique.md (L-142, revue lumière) ; L-652 ; commit 36b2ebd1 |
| L-078 | Nuit : attente quand le couloir est vide et sortie des magasins | fait : Night.luau (EmptyCorridorRemaining = 15) ; Features.luau (NightTeleportHome = true) |
| L-074 | Vitrine cassée avec trop peu de dégâts : chrono et régénération | fait autrement : Balance.luau (PV des vitrines refaits par l'équilibrage) ; Balance.luau (BreakTimer = 8, chrono de police) ; Features.luau (HeistNoTimer = true) |
| L-073 | Enseigne FORTUNE TOWER mal placée dans la zone New York | annulé : claude/journal-studio.md (MAP-010, 09/12 : anciennes zones 1 à 6 rangées, New York compris) ; Zones.luau (zone 6 = Ancient Greece) |
| L-072 | Panneau conseillé enfoncé dans le mur des magasins | fait autrement : Features.luau (StoreReqSignFlat = true : panneau de zone au sol à la place) ; L-398, décalage corrigé |
| L-066 | Boutique Robux : écran, emplacements et noms | fait : Features.luau (RobuxShop = true) ; L-383 ; L-352 |
| L-065 | Animations d'interface à regarder en jeu, durées et règles | fait autrement : UiMotion.luau (VideoRhythm, rythme de la vidéo choisi ensuite, L-209) ; liaison |
| L-063 | Badge + à côté de l'argent et de la vitesse | fait : L-535 : PlusBadge posé sur l'argent et la vitesse ; claude/journal-studio.md (CashPlusButton dans le HUD mobile) |
| L-060 | Écran d'alerte de la victime d'un vol, sirène et flèche | fait : TheftAlertController.luau ; Features.luau (TheftAlertV4 = true) ; claude/journal-studio.md (UI_TheftAlert v4 posé) |
| L-058 | Vol entre joueurs : panneau de repérage et signe à l'abri | fait : PvPController.luau (BB_ShopInfo livré, L-169) ; claude/journal-studio.md ; coffre-fort automatique retiré (L-178), donc plus de signe SAFE |
| L-052 | Camion : modèle, explosion et règle du butin | fait : VfxController.luau ; Features.luau (TruckExplosionFx = true) ; Features.luau (VehicleBoxZoneRarity = true) |
| L-044 | Trois couleurs du panneau conseillé devant les magasins | fait : AdvicePanel.luau ; StoreInfoController.luau |
| L-041 | Écrans des boutiques d'armes et d'auras, panneau d'amélioration | annulé : Features.luau (AurasRemoved = true) ; Features.luau (TrailShopOneTab = true : un seul onglet) |
| L-023 | Textures des halos de rareté : nom et emplacement à convenir | fait autrement : RarityHalo.luau (halo en objets natifs, tous les cas couverts) ; Liaison-Historique.md (L-142 : Clément règle lui-même les valeurs de ce halo natif) |
| L-014 | Greybox du couloir : sols et arches provisoires à remplacer | annulé : claude/journal-studio.md (sols Greybox/Zone_1 à 6 rangés le 09/12) ; commit 771ea311 (arches ZoneGate remises sans poteaux) ; L-924 |

### À garder pour l'instant (57)

| Demande | Titre | Preuve | Ce qui retient |
| --- | --- | --- | --- |
| L-997 | Tuto à 8 consignes : textes et petite ligne | fait : liaison (textes validés, SubLabel posé v2836) ; Features.luau TutorialShort = false, rangé en claude/RESERVE-prochaines-MAJ.md | Réserve ; modifiée ou citée depuis le 20/12 |
| L-950 | Boutique Robux v26 jugée cassée par Cantin, à réparer | fait : commits 65adcdcd, 5583e0e8 et d04caad0 ; L-984 et (L-965) ; claude/RESERVE-prochaines-MAJ.md | Réserve ; modifiée ou citée depuis le 20/12 |
| L-949 | Deux écrans à revoir après la séance du 17/12 | fait : commit e2eb687c (Unlock V9.2 accepté par Cantin) | essai T-862 |
| L-944 | Statue du classement trop grande et boutons sous 44 px | fait : commit d8e15ffc (statue à 10 studs) ; petits boutons suivis en L-964 | essai T-034, T-34 |
| L-937 | Index v19 lu par le code et questions en attente | fait : Features.luau IndexF2R = true ; IndexController.luau (v19) ; appareils suivis en claude/RESERVE-prochaines-MAJ.md | Réserve |
| L-936 | Tests au nom de Cantin confiés à Clément | annulé : CLAUDE.md, liste « Tests à faire » remise à zéro le 17/12 | essai T-261, T-283, T-494, T-520, T-521, T-707, T-708, T-763, T-813, T-824, T-835, T-861, T-862, T-879 |
| L-925 | Tri de la liste des tests du 15/12 | annulé : CLAUDE.md, « liste Tests à faire remise à zéro » (Cantin 17/12) ; question réglée : Features.luau PlaceIncomeFlyOff = true | essai T-481, T-681 |
| L-924 | Arches de zone disparues et trois petites choses | fait : poses v2634, v2637 et v2640 (liaison) ; Features.luau FitLimitTouchPad = true ; UI/Motion.luau | essai T-34, T-807 |
| L-918 | Panneau admin branché, mais il lui manque des commandes | fait : Features.luau AdminF2R = true ; L-923 : v10 complète et (renommé v2641) | essai T-879, T-881 |
| L-917 | Index validé branché dans le code, écran à renommer | fait : Features.luau IndexF2R = true ; liaison (renommé v2641) | essai T-880 |
| L-915 | Boutique Robux v26 branchée dans le code, à poser | fait : L-927 : posée et renommée, DEV v2641 | essai T-881 |
| L-906 | Bouton de verrou au sol ; socle personnalisable plus tard | fait : L-973, LockButton posé v2785 ; Features.luau ShopLikes = true ; socle rangé en claude/RESERVE-prochaines-MAJ.md | Réserve |
| L-896 | Caisses plus grosses selon la rareté, posées dans les modèles | fait : commits abbb26e3 et 199e3360 ; Features.luau UnboxBoxScaleFloor = true ; posé v2410 | Réserve |
| L-894 | Ouverture du colis v5 faite par Astra, à intégrer | annulé : Features.luau UnboxChestV5 = false ; remplacée par Features.luau UnboxV29 = true ; claude/RESERVE-prochaines-MAJ.md | Réserve |
| L-863 | Ouverture des colis : caméra coupée, refonte en 4 lots | fait autrement : Features.luau UnboxCinemaV22 = true et UnboxV29 = true ; claude/RESERVE-prochaines-MAJ.md | Réserve |
| L-814 | Réponses d'Ironix du 12/12 soir et ce qui restait à poser | information : liaison ; suites suivies ailleurs : liaison (Fortune Vault posé v2403), claude/RESERVE-prochaines-MAJ.md, Features.luau | Réserve |
| L-802 | Équilibrage du début de partie, 5e variante | fait : L-977 point 3 : variante acceptée et codée | modifiée ou citée depuis le 20/12 |
| L-781 | Mise en scène de l'ouverture, essai 4 | annulé : Features.luau UnboxCamera = false ; claude/RESERVE-prochaines-MAJ.md ; remplacée par Features.luau UnboxV29 = true | Réserve |
| L-776 | Durées de l'antivol par rareté et prix d'Open Now | fait autrement : ShelfOpen.luau (Cantin 21/12 : 10 s à 24 min) ; claude/RESERVE-prochaines-MAJ.md (Open Now à 19, 39, 59 et 99 R$) | Réserve ; modifiée ou citée depuis le 20/12 |
| L-730 | Témoins manquants dans les zones 2 à 6 | fait : L-742, 10 témoins posés, DEV v2167 | modifiée ou citée depuis le 20/12 |
| L-729 | Potions : trois choix proposés à Clément | fait : L-738, réponse ; Features.luau Potions = false ; claude/RESERVE-prochaines-MAJ.md | Réserve |
| L-709 | Arbre de compétences sur téléphone : zone sûre et bouton Fermer | fait : L-742, points 1 et 2 posés, DEV v2167 ; point 3 sans objet : Features.luau UpgradesList = true (la liste remplace l'arbre) | essai T-670 |
| L-583 | Écran « Détails des chances » des offres payantes | fait : Features.luau ChanceDetailsView et ChanceHeadingTitles = true ; Contract/UI.luau ; écran posé claude/journal-studio.md ; chevron posé liaison | essai T-845 |
| L-520 | (ligne 562, Clément) Tapis Gold : panneau d'amélioration à l'envers | fait : claude/journal-studio.md (panneaux Gold et Casino retournés) ; commit 3b9e769d côté code | numéro porté par deux lignes |
| L-434 | Info : taille minimale des objets par rareté | information : Features.luau RaritySizeEverywhere = true ; rien à faire pour lui | essai T-375 |
| L-420 | Feux d'artifice à livrer et couleurs par rareté | fait : VfxController.luau (teinte et rareté minimale lues) ; Features.luau FireworksRarity = true ; Vfx.luau | essai T-355 |
| L-418 | Inventaire : boutons tenir et vendre, carte de potion | fait : Contract/UI.luau (HoldButton, SellButton, Confirm) ; claude/journal-studio.md ; boutons à 44 px, L-964 (DEV v2743) | essai T-346 |
| L-387 | Caisse exclusive : deux cases de tailles différentes, même chance | annulé : Monetization.luau (5 objets à 60, 25, 10, 4 et 1 % ; plus deux chances égales) ; L-985 du 22/12, claude/RESERVE-prochaines-MAJ.md | Réserve |
| L-352 | Images des produits, gamepasses et badges | doublon : images validées et posées (v1331) ; suites suivies par L-754 (PROD), L-763 (badges, claude/RESERVE-prochaines-MAJ.md), L-831 et L-965 | essai T-427 ; Réserve |
| L-315 (Cantin) | À faire pour la sortie du lot 98 : passe, vitres, outils | fait : Monetization.luau (passe créée) ; Features.luau ShopGlassThrow = true ; outils de renaissance : Features.luau Rebirth = false, claude/RESERVE-prochaines-MAJ.md | Réserve |
| L-314 | Info : textes, manette et choix du 24 novembre | information : la ligne dit « rien à faire » ; ChaseFeelController.luau (DropButton gardé, sans demande) | essai T-291 |
| L-288 | Boutique d'armes : bouton Equip blanc et sans survol | fait : UiMotion.luau (survol, validé par Cantin 22/11) ; réponse du 26/11 dans la ligne (Equip repris du style de Buy) ; boutique refaite, L-1001 (DEV v2840) | essai T-261 |
| L-278 | Info : écran Display en une seule liste, foule, boutons | information : Liaison-Historique.md (L-271 fait) ; liaison (l'écran n'a plus que Panel.List) ; DisplayedController.luau | essai T-252 |
| L-274 | Info : la foule arrive à l'entrée du magasin | information : Witness.luau (foule codée) ; départ livré avec L-278 (liaison) | essai T-252 |
| L-233 | Tailles selon le poids, premier braquage, boutique Robux | fait autrement : DisplaySize.luau ; Features.luau (TutorialV7 = true) ; Features.luau (IndexF2R = true) ; Features.luau (HeldIncomeAll = true) | essai T-034 |
| L-232 | Foule du braquage et passage à 6 boutiques | fait : Features.luau (WitnessCrowd = true) ; FortuneTower.luau (3 casseurs, 6 colis) ; Witness.luau | essai T-252 |
| L-208 | Vague 63 : HUD, halo d'achat, boutique de diamants, auras | fait : Liaison-Historique.md (écrans livrés) ; UI/PurchaseGlow.luau ; Features.luau (auras retirées) | essai T-034 |
| L-168 | Codes cadeaux, zone safe, classements et hub : 11 questions | fait : CodeController.luau ; RebirthController.luau ; claude/RESERVE-prochaines-MAJ.md (renaissance suivie en Réserve) | Réserve |
| L-156 | Feuille de route des 8 premières mises à jour | annulé : claude/RESERVE-prochaines-MAJ.md (la Réserve remplace ce calendrier) ; CLAUDE.md (les dates ne donnent que l'ordre) | Réserve |
| L-136 | Tuto : vol dans la boutique du bot, son des gains hors ligne | annulé : Features.luau (BotShop = false) ; Features.luau (TutorialV7 = true) ; claude/RESERVE-prochaines-MAJ.md | Réserve |
| L-075 | Créer une section Suggestions dans la liaison | fait autrement : claude/RESERVE-prochaines-MAJ.md (section D « Idées et demandes, rien de codé » de la Réserve) | Réserve |
| L-780 | Zone 7 Japon : prête côté code, éteinte | Features.luau Zone7 = false ; claude/RESERVE-prochaines-MAJ.md | Réserve |
| L-679 | Vigiles de nuit : trois rondes par zone | Features.luau NightGuards et NightRoutes = false ; claude/RESERVE-prochaines-MAJ.md | Réserve |
| L-668 | Relance : habiller l'écran de tous les paliers | Features.luau TrainingTierPicker = false ; claude/RESERVE-prochaines-MAJ.md | Réserve |
| L-658 | Trois écrans à habiller, reste l'avertissement de la renaissance | chances faites (Contract/UI.luau, L-583) ; paliers caducs (Features.luau) ; renaissance coupée : Features.luau Rebirth et RebirthCashWarning = false ; claude/RESERVE-prochaines-MAJ.md | Réserve |
| L-617 | Boutique Robux : écran de tous les paliers de vitesse | Features.luau TrainingTierPicker = false ; claude/RESERVE-prochaines-MAJ.md | Réserve |
| L-312 | Cabine d'essayage : écrans, tuile et modèle | Features.luau FittingRoom = false ; écrans et modèle livrés (L-326) ; claude/RESERVE-prochaines-MAJ.md | Réserve |
| L-311 | Défense de la boutique : agents et son du radar | Features.luau Bodyguards, DoorGuard, Cameras, CameraRadar = false ; claude/RESERVE-prochaines-MAJ.md | Réserve |
| L-279 | Deux nouveaux pièges de boutique et animations de glissade | Features.luau Traps et NewTraps = false ; modèles livrés liaison ; claude/RESERVE-prochaines-MAJ.md (Défense de la boutique) | Réserve |
| L-235 | Vague 72 : poursuite, foule, pièges, renaissance, Admin Abuse | Features.luau (Traps, NewTraps = false) ; Features.luau (Rebirth = false) ; claude/RESERVE-prochaines-MAJ.md ; le reste fait : Features.luau (HeistPartnerBonus = true), PvPController.luau | essai T-252 ; Réserve |
| L-212 | Potions ramassées mais impossibles à boire sans inventaire | Features.luau (Potions = false) ; claude/RESERVE-prochaines-MAJ.md | Réserve |
| L-158 | Renaissances 1 à 10 recalculées : prix, règles et questions | Features.luau (Rebirth = false) ; claude/RESERVE-prochaines-MAJ.md | Réserve |
| L-146 | Bot qui défend sa boutique et poursuit le voleur : 4 questions | Features.luau (BotShop = false) ; claude/RESERVE-prochaines-MAJ.md | Réserve |
| L-137 | Visuels de la boutique montrés au déblocage : caméras, digicode, alarme | ShopWallsService.luau (éléments montrés selon le niveau) ; Features.luau (Cameras = false) ; claude/RESERVE-prochaines-MAJ.md | Réserve |
| L-124 | Jauge du vigile retirée et potions dans l'inventaire | HudController.luau (jauge du vigile coupée) ; Features.luau (Potions = false) ; claude/RESERVE-prochaines-MAJ.md | Réserve |
| L-109 | Potions au sol : barre d'effets, son et valeurs | Features.luau (Potions = false) ; claude/RESERVE-prochaines-MAJ.md (Cantin 17/12 : « je pense pas qu'on va remettre des potions ») ; PotionController.luau | Réserve |
| L-076 | Animations du joueur poussé par le vigile ou arrêté la nuit | Features.luau (NightGuards = false) ; Features.luau (GuardCatchRagdollOnly = true, le jour) ; claude/RESERVE-prochaines-MAJ.md | Réserve |

## Rangées (100)

Preuves dans `agents-rapport/liaison-rangement-2312.tsv`.

L-931, L-886, L-868, L-865, L-852, L-844, L-841, L-825, L-823, L-816, L-811, L-702, L-700, L-697, L-695, L-691, L-690, L-687, L-678, L-672, L-645, L-643, L-634, L-591, L-588, L-587, L-585, L-579, L-578, L-577, L-576, L-575, L-571, L-568, L-562, L-558, L-553, L-550, L-547, L-540, L-538, L-537, L-521, L-515, L-513, L-511, L-510, L-508, L-505, L-504, L-502, L-501, L-499, L-497, L-494, L-493, L-491, L-486, L-485, L-484, L-481, L-461, L-458, L-457, L-454, L-451, L-442, L-441, L-438, L-437, L-429, L-427, L-426, L-412, L-411, L-409, L-408, L-394, L-393, L-388, L-386, L-383, L-376, L-374, L-362, L-348, L-347, L-339, L-334, L-331, L-330, L-327, L-325, L-324, L-320, L-319, L-318, L-316, L-303, L-250
