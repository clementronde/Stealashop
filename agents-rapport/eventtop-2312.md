# Événements, boosts, camion et coffre en haut de l'écran (L-1030, `EventTop`)

`EventTop = false`, `EventTopDev = true` : DEV seulement. Coupé, écran absent ou incomplet : exactement l'affichage d'aujourd'hui.

## Ce qui change pour le joueur

- Tout ce qui a une durée est dans `UI_EventTop`, une rangée en haut au centre : carte complète (1), courtes (2 ou 3), tuiles (4 et plus), « +N » si c'est trop large. Le camion et le coffre viennent en premier, avec leurs PV.
- Une annonce de 3 s par lancement, même avec cinq boosts. Pendant un vol, une poursuite, une ouverture ou une alerte de vol : aucune annonce, pas de dernières secondes ni de bilan ; une annonce commencée sort. Elle n'est pas rattrapée après.
- Dernières secondes en grand quand un événement est seul ; bilan à la fin d'un thème (argent gagné, objets sortis avec sa mutation).
- Un appui sur la rangée ouvre la liste, avec les sources (« ×2 AD · ×2 EVENT »).
- **Bonus permanents** (amis, VIP, ×N Cash, ×N Speed) : leurs pastilles restent en bas à droite, sans ruban. Le ×2 argent à durée passe en haut ; en bas ne reste que le facteur du pass.

## Ce que le code lit

- Rien de nouveau dans les règles du jeu : attributs du Workspace et du joueur déjà posés. SPEED, CASH, WEAK GLASS et TRUCKS se multiplient ; LUCK passe par `Shared/LuckP3`.
- Camion : `TruckZone`, `TruckEndsAt`, `TruckHP`, `TruckMaxHP` (lot camion2312). Un seul absent : pas de carte.
- Coffre : son modèle n'est chargé que près de lui. `EventTopService` (serveur, neuf) recopie `VaultZone`, `VaultEndsAt`, `VaultHP`, `VaultMaxHP` sur le Workspace, au plus deux fois par seconde, tant qu'il est fermé.
- Bilan : côté client seul (hausses de l'attribut `Cash`, remote `RevealStarted` déjà envoyé à tous). Rien dans le profil, aucun remote ajouté.
- Coût : rien par image. Une lecture par lancement, une par seconde pendant un effet, aucune sans effet (mesuré au banc).

## Écarts avec la note de Clément

1. **RUN!** : pendant la poursuite, la rangée est cachée. `UI_Chase.RunBanner` occupe la même place ; les anciennes pastilles étaient déjà cachées à ce moment. Le reste du vol (casse, crochetage, portage), elle reste.
2. **Hauteurs sous la rangée** : la note compte sans la barre de Roblox (58 px). Mesuré en px de l'écran entier : HeistTimer est déjà à 89 sur un téléphone, il ne bouge pas ; l'alerte de vol passe de 4 à 62 ; la barre de zone (`NextZoneGoal`) de 8 à 60. Sur PC et télé, la même règle : 8 px (fois l'échelle) sous la rangée.
3. `Row.UIListLayout` est retiré de la copie du joueur : la rangée est placée par le code (mêmes 6 px, centrée), sinon les cartes sautent au lieu de glisser.
4. Les cartes neuves entrent après l'annonce : les deux ont la même place.

## Choix pris (V0)

- Un thème écrit ses boosts un par un sur le serveur : la demi-seconde repart à chaque arrivée, 2 s au plus. Sans cela, DISCO faisait deux annonces.
- Boost acheté : sa carte, sans annonce (décision de Cantin du 17/12). Déjà en cours à l'arrivée, ou relancé : sans annonce.
- Annonces dans la file du haut (`TopSlot`) avec celles des achats et des admins.
- Rendez-vous du samedi : « CASH ×2 et TRUCKS ×4 ». Luck Rush et Sale Night : LUCK ×3, WEAK GLASS ×2.
- ITEM RAIN, KING OF THE HILL, compte à rebours : pas d'apparence dans `Looks`, donc couleurs neutres de `CardFull` et image de l'ancienne pastille.
- Titre d'un boost dans `StartEvent` (pas de `TitleWidth`) : 25 px par lettre, 254 au plus.
- Échelles entre deux tailles d'écran : en ligne droite. Liste : se referme après 5 s. Battement : 0,3 s.
- Cadeau de groupe (`GiftLuck`) : plus montré, la règle de Luck actuelle ne le compte pas.

## Fichiers des autres, touchés de quelques lignes

`TheftAlertController` (4 lignes), `TreadmillGoalController` (`showHud`), `UnlockBannerController` (5 lignes) : ils lisent un attribut du joueur qui donne le bas de la rangée ; attribut absent, rien ne change. Listes d'écrans cachés (tuto, révélation, verrou) : `UI_EventTop` ajouté.

## Pour Clément

- Fourgon : code prêt, éteint (`Config/EventTop.VanCard`). **Veut-il la carte ?**
- `Looks.Event_ItemRain`, `Event_HillKing`, `Event_Countdown` (Face, Title, Icon, Title, Effect, WidthFull, TitleWidth) : posés, le code les prend sans changement.
- `TitleWidth` sur les `Boost_*`, s'il veut régler leur titre.
- RUN! : s'il veut la rangée pendant la poursuite, `RunBanner` doit descendre.
- Bilan avec un seul compteur : il garde sa place (l'argent à gauche ou les objets à droite). À recentrer ?
- `UI_Poll` sur PC commence à 64 px : il touche la rangée (elle finit à 84).

## Preuves

- Banc `eventtop` : 191 vérifications, 0 échec ; `eventtopmut` : 27 mutants sur 27 attrapés. Vrai code et écran relevé dans le DEV ; la mise en page de Roblox n'est pas simulée : tailles et recouvrements à voir en jeu.
- Voisins verts, un à la fois : `pillsf2r`, `pastilles`, `l851`, `rubanachats`, `hudmaskintent`, `manette1812`, `barrezone8`, `treadmillgoal`, `l898`, `fileannonces`, `hud1612`, `centreui`, `lotl1612`, `unlockv5`, `l791`, `a120`. Attentes mises à jour exprès : `a312` (écran neuf au contrat), `lotl1612` (47 replis au lieu de 46), `centreui` (faux joueur local).
- `a312` compris (18 reçus verts, 17 bancs, arbre du commit fc67555c). La liste de `UI_EventTop` dans `a312.pl` vient du contrat écrit ici : elle protège les changements suivants, elle ne prouve pas la pose ; l'écran, lui, a été relevé dans le DEV.
- Typecheck : 28 / 1, aucune erreur de plus.
- À inscrire dans `BANCS` du lanceur :
  - `"eventtop:$REPO/tools/ironix/bancs/eventtop-banc/run.sh:$REPO"`
  - `"eventtopmut:$REPO/tools/ironix/bancs/eventtop-banc/mutants.sh:$REPO"`

## Essai dans Studio (5 min, place DEV)

Préparer : Play, attendre 5 s dans la boutique, ouvrir le panneau admin, onglet ABUSE, portée THIS SERVER.

1. **DISCO**, durée `1`. Attendu : une seule annonce (DISCO, 1 MIN, ×1.5 SPEED et ×1.5 CASH), puis une carte en haut au centre. En bas à droite : seulement amis, VIP et passes.
2. Pendant DISCO, **Speed ×2**, durée `5`, puis STOP de Speed. Attendu : une carte SPEED à côté de DISCO, puis elle sort et DISCO revient au milieu.
3. Laisser DISCO finir en ramassant de l'argent. Attendu : « DISCO ENDS IN 10…1 », puis le bilan avec l'argent gagné.
4. Cocher les 5 boosts, durée `5`, lancer. Attendu : un seul panneau SERVER BOOST! à cinq cartes, puis cinq tuiles ; un appui dessus ouvre la liste.
5. Casser une vitrine pendant ce temps et relancer un thème. Attendu : aucune annonce ; la rangée reste, HeistTimer dessous. Refaire l'étape 1 en vue téléphone (844 × 390).

Problème si : deux annonces de suite, deux affichages du même boost, une carte qui reste à 0:00, un texte coupé, ou quelque chose posé sur la rangée.
