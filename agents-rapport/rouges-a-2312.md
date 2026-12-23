# Bancs rouges jamais jugés, liste A (lot `rouges-a`, 23/12)

Base `a9ae3f26`. Statut : `Vérifié auto`. Rien dans `src/`, aucun Play, rien poussé, rien écrit dans le dossier des notes.

**27 bancs jugés dans cette première partie, puis 22 dans la suite (en bas) : aucun vrai défaut du jeu** (argent, achats et sauvegardes compris). 1 était déjà vert, 26 portaient une attente dépassée :
chacune est rattachée à une décision datée, et le banc est corrigé.

- **Ce que le joueur verra** : rien. **V0** : aucune. **Chez Clément** : rien. **À juger par un humain** : rien.

## À poser par le chef

Après la fusion, dans `run-all-bancs.finale.sh` (dossier des notes), changer le chemin de 20 entrées, commentaire gardé :

```bash
cd "<dossier des notes>" && cp run-all-bancs.finale.sh run-all-bancs.finale.sh.avant-rougesa
for id in volsave echecsilencieux l440 a487 a485 a504 a512 a517 a520 a584 a599 a126 a135 a14 a16 a208 a247 a254 a285 a29; do
  id="$id" perl -pi -e 's{^(\s*")\Q$ENV{id}\E:[^"]*"}{$1$ENV{id}:\$REPO/tools/ironix/bancs/notes/bancs-rouges-2212/$ENV{id}.sh:\$REPO"}' run-all-bancs.finale.sh
done
diff run-all-bancs.finale.sh.avant-rougesa run-all-bancs.finale.sh | grep -c '^>'   # attendu : 20
```

Les 7 autres (`pc1712donneesachats`, `freegift`, `catalogue950`, `oddsfix`, `opennowsync`, `l885`, `boutiquev26`) sont dans le dépôt : rien à changer.

## Verdicts

Chiffres : vérifications / échecs, au lanceur. « Coupé » : X et XDev à false sur une copie de `src`. La dernière colonne nomme le banc qui
joue la règle du jour, allumée.

### Argent, achats, sauvegardes

| Banc | Ce qui criait | Décision qui a changé la règle | Corrigé | Règle du jour jouée par |
| --- | --- | --- | --- | --- |
| volsave (6), a29 (2) | contour et étiquette de l'objet volé cherchés dans le personnage | CarryVisualOutside, Cantin 18/12, `9ed9cd06` : il est dans `Workspace/CarryVisuals` | coupé ; 1642/0, 528/0 | perf3 |
| pc1712donneesachats | le banc remplaçait 5 attentes que `achatsdecisions` porte déjà lui-même depuis le 17/12 | L-886, Clément 14/12 (VIP +15 %) | remplacement retiré, présence des 3 attentes exigée ; 66/0 | lui-même |
| echecsilencieux (11) | le secteur 4 de la roue ne donne plus de potion | WheelNoPotions, Cantin 17/12 | coupé ; 76/0 | wheelnopotions |
| freegift (12) | le cadeau du groupe ne donne plus ×2 de chance | LuckP3, Cantin 18/12 : « le cadeau de groupe n'apporte aucune Luck » | coupé ; 94/0 | luckp3 |
| catalogue950 (3) | texte du gamepass ×2 Luck | LuckP3, Cantin 18/12 : « … adds up » | texte exact mis à jour ; 377/0 | lui-même |
| oddsfix (12) | ×3 Luck compté dans le mauvais champ, 8 lignes de mutation au lieu de 13 | LuckP3, Cantin 18/12 | passes `on` et `notint` à la règle du jour, passe `avantp3` ajoutée ; 170/0 | lui-même |
| opennowsync | rien | | vert d'office, 24/0 | |
| l885 (6) | colonnes « Now » / « After buying » | OddsWithoutWith, Cantin 18/12 : « WITHOUT » / « WITH » | passe `clement` à jour, passe `clementavant` ajoutée ; 835/0 | lui-même |
| boutiquev26 (plante) | ×16 Cash n'est plus le dernier palier | RobuxCatalogL950, Cantin 17/12 : ×64 | passe `on` avec ×64, passe `avant950` ajoutée ; 126/0 | lui-même |
| l440 (2) | le trail acheté s'équipe | AutoEquipFastestTrail, L-935 point 27, Cantin 17/12 | coupé ; 181/0 | trailrapide |
| a485 (12, puis plante) | Open Now à 2 paliers ; Quick Lock ; VIP + 10 s ; caisse éteinte ; pastilles ; effet payé coupé avec la boutique | Open Now 19 / 39 / 59 / 99 R$, Cantin 21/12, `b09cd17e` ; L-901 et L-886, Clément 14/12 ; RobuxCrate, Cantin 18/12 ; HudFixes1612, Clément 16/12 ; PaidEffectKept, Cantin 13/12 | 4 paliers en littéraux (prix, durées, Ids, crédit des reçus), le reste coupé ; 255/0 | opennowsync, boutique1412, longlock, l816, pc1712donneesachats |
| a520 (26) | antivol plus long, taille ×160, pose à la main, inventaire plein, Quick Lock | les cinq décisions d'a105 (même patron), et Légendaire 60 s → 6 min, Cantin 21/12 | comme a105 ; 186/0 | opennowsync, poseauto, promesses |
| a584 (3) | chance de la roue ×6 au lieu de ×5, rayons | LuckP3, Cantin 18/12 : ×2 + ×3 = ×5 | coupé ; texte source `ShelfOdds` ; 56/0 | luckp3 |
| a208 (16) | caisse éteinte attendue, cartes en trop, bouton du hub, faux Roblox sans `ViewportSize` | RobuxCrate, Cantin 18/12 ; L-886, L-901 ; RobuxShopFixes1612, Clément 16/12 ; L-950 et ShowcaseOpensShop, Cantin 17/12 | coupé ; repère de source de la caisse ; 143/0 | caisse5, boutique1612, vitrine1712, mobileperf |
| a247 (1), a285 (10) | 40 et 37 produits reliés, au lieu de 16 et 13 | 18 cadeaux (Cantin 18/12), 5 « +1 LEVEL » (L-467), ×2 hors ligne (Cantin 17/12), listés un par un | nombre exact ; a285 : EventPillsV4 (L-851) et ProtoFidelityUi (Cantin 15/12) coupés ; 34/0, 119/0 | l851, fideliteui |

### Le reste

| Banc | Ce qui criait | Décision qui a changé la règle | Corrigé | Règle du jour jouée par |
| --- | --- | --- | --- | --- |
| a487 (12) | croisière du vigile à 13 studs, plus 24 | map courte, L-873, 13/12, `807a9322` | nombre exact (les autres contrôles passaient déjà) ; 329/0 | lui-même |
| a504 (3), a16 (22, puis plante) | une barre de PV par vitre ; 5 PV ; coup local | L-889, Clément 13/12 ; Zone1WindowHP5, Clément 14/12 ; WindowHitSmooth, Cantin 21/12 | coupé ; 32/0, 140/0 | vitres889, zone2easy, vitrecoups |
| a512 (1) | texte source du tirage de mutation | LuckP3, `eccffe6d` : un argument de plus | relu dans le vrai fichier ; 124/0 | lui-même |
| a517 (2) | VehicleBoxZoneRarity « éteint en PROD » | PROD = DEV, Cantin 17/12, `f0cd3ef2` | allumé, et lecteur vérifié dans 6 cas au lieu de 4 ; 153/0 | lui-même |
| a599 (2) | la vitrine aussi se traverse par les vigiles | NpcWindowRegen, Cantin et Clément 14/12, `c70d061a` | coupé ; 85/0 | vitrepnj, vigilevitre |
| a126 (5) | étapes 13 et 14 du vieux tuto | tuto v4, v5, v7, cadeau tôt ; PROD = DEV | coupé (même liste que tutov4) ; 67/0 | tutov4, tutov5, tutov7, tutogift |
| a135 (4) | « POLICE IN 9s » sur une ligne | TheftAlertV4, L-898, Clément 13/12 | coupé ; 47/0 | l898 |
| a14 (1, puis plante) | attribut `CashRegister` de la parcelle plus écrit | RegisterAttributeOff, Cantin 21/12 ; relu : aucun écran ne le lit | coupé ; 190/0 | reseau2112 |
| a254 (1) | sous-ligne de l'annonce de Server Luck | LuckP3, Cantin 18/12 : « more mutations » | texte exact ; 40/0 | lui-même |

## Mutants

Faute mise exprès dans une copie du jeu.

| Banc | Faute | Résultat |
| --- | --- | --- |
| a485 | palier 3 d'Open Now à 49 R$ | attrapé (1) |
| a520 | le reçu d'Open Now ne vise plus l'objet de E | attrapé (+5) |
| a247 | Server Luck ×4 pas relié | attrapé, puis arrêt |
| a285 | lot de 1 de la caisse pas relié | attrapé (10) |
| a208 | chances de la caisse 30 / 30 / 24 / 11 / 4 / 1 | attrapé (5 passes arrêtées : repère absent) |
| a584 | Server Luck pour un compte restreint | attrapé (5) |
| l440 | armes et trails en Robux jamais reliés | attrapé (44) |
| volsave, a29 | objet volé gardé par la victime (dupliqué) | attrapé (+19, +4) |
| echecsilencieux | tour de roue en erreur plus rendu | attrapé (8) |
| freegift | cadeau pris pas noté dans le profil | attrapé (1) |
| pc1712donneesachats | effet payé perdu quand la vente est coupée | attrapé (10) |
| catalogue950 | Server Cash ×4 à 59 R$ | attrapé (3) |
| oddsfix | ses 7 mutants, rejoués | 7 sur 7 attrapés |
| l885 | colonne WITHOUT mal titrée | attrapé (3) |
| boutiquev26 | dernier palier sans « MAX » | attrapé (10) |
| a512 | mutation tirée perdue | attrapé (1) |
| a517 | règle de zone coupée en PROD | attrapé (2) |
| a487 | croisière à 18 studs | attrapé (12) |
| a14 | caisse à 1 $ au départ | attrapé (+2) |
| a16, a504 | un PV de trop à l'écran ; vitre plus suivie à son retour | attrapé (3 ; 14) |
| a126, a135 | étape 14 renommée ; chrono de police faux d'une seconde | attrapé (1 ; 4) |
| a254 | ancien texte de la Server Luck | attrapé (1) |
| a599 | rideau plus traversé par les vigiles | attrapé (5) |

« + » : échecs en plus de ceux que ce banc a toujours quand on le lance sans le lanceur. a487 : seul le nombre rougit, pas la poursuite.
Quatre premières fautes (a16, a254, a247, a504) étaient mal choisies ou ne compilaient pas ; remplacées par celles du tableau.

## Preuves et limites

- Premier passage, tel quel : `C:\StealAShop\.lancements-bancs\20261222-224550-a9ae3f26` (26 rouges, 1 vert). Après correction, par le
  lanceur, avec une copie du lanceur où seuls les 20 chemins changent : `20261222-235430-a9ae3f26`, 26 SUCCES, « Validation : OUI » pour l'arbre `src` `a344e5d3`.
- **Une passe coupée ne prouve pas la règle du jour** : c'est le banc de la dernière colonne. Je ne les ai pas relancés, sauf ceux de ma
  liste. `vitrepnj` était dans la liste des 81 : à lire dans le rapport de l'autre lot.
- **Attentes assouplies** : aucune. **Contrôle remplacé** : a485 « jamais un palier coupé » n'a plus d'objet (plus de palier coupé) ; il
  vérifie maintenant que le palier choisi couvre toute l'attente.
- a247 et a285 rougiront au prochain produit Robux créé : c'est voulu (nombre exact), la liste est en tête de `a247.pl`.
- Une enveloppe lancée à la main, sans le lanceur, peut rougir à tort (a29, a247, a285, a520) : passer par `bancs.sh lancer`.
- Pas fait : suite complète, typecheck (aucune ligne de `src/`).

# Suite : les rouges hors de la liste des 81

Base `105fc3fb` (`integration-2212` fusionnée). 19 noms donnés, plus `profils`, `v22hote` et `v22partout`, trouvés rouges en route
(`ref1712rtbf` rejoue le premier, `ref1712exist` les deux autres).

**Aucun vrai défaut.** 1 déjà vert (`a485`), 1 déjà retiré du lanceur (`chancesvue`, remplacé par `l885` le 14/12), 20 attentes dépassées,
corrigées. Un défaut d'argent se cachait derrière `arbrev2` : Offline Time niveau 4 à 890 Qa au lieu de 290. **Il était déjà corrigé** par
`8bf4ab99` (22/12 au soir), avant cette base ; le banc le garde maintenant (mutant ci-dessous).

## Lanceur, suite

Même commande qu'en tête du rapport, avec cette liste (attendu : 8) :
`l617 adminprod a84 arbrev2 a593 a440 prodmode serverluckkeep`. Les 12 autres sont dans le dépôt ou déjà branchés (`profils`).

## Verdicts, suite

| Banc | Ce qui criait | Décision qui a changé la règle | Corrigé | Règle du jour jouée par |
| --- | --- | --- | --- | --- |
| serverluckkeep (4) | 9 lectures au lieu de 3, crédits pris par une autre offre | RobuxCatalogL950, Cantin 17/12 : Server Cash et Server Speed ont chacune leur sauvegarde ; le faux DataStore du banc les mélangeait, pas le jeu | coupé ; 66/0 | catalogue950 (une table par nom, arrêt et reprise) |
| l860 (13) | cadeau « pas donné » ; ancien ×2 pas repris | refus gardé 10 s pour un non-membre (audit 13/12) : le banc le faisait entrer dans le groupe aussitôt ; LuckP3, Cantin 18/12 | passe `on` à la règle du jour, passe `avantp3` ajoutée ; 63/0 | lui-même, freegift (refus de 10 s) |
| j2j7 (95) | jour 7 vide, textes, titres | Dragon Egg, L-904, Clément 14/12 (absent du vieux catalogue de ce banc, pas du jeu) ; RewardCashSpeed ; VIP | coupé ; 232/0 | l884, a598, recompenses1412, l804 |
| a440 (22) | jour 7 ; camion à 4 colis | L-904 ; EventBoxesTop4, Cantin 17/12 | coupé ; 227/0 | l884, eventloot |
| arbrev2 (1) | Offline Time niveau 1 à 98 M | 10 M, prix du début, L-977 point 3, Cantin 22/12 | littéral ; 151/0 | lui-même |
| p1boutique (3) | place 31 à 6,2 M | 1,6 M, même décision | littéral ; 208/0 | lui-même |
| p1eco (14) | revenu d'un Commun | 3 au lieu de 1, même décision | littéraux 3 000, 3 450, 4 800 ; 150/0 | lui-même |
| p1divers (23) | 15 PV ; passes « éteintes » ; produits « pas créés » | 5 PV, Clément 14/12 ; PROD = DEV, Cantin 17/12 ; produits de L-886 et L-901 créés | 5 PV, 5 et 3 coups ; passes coupées pour de bon ; 110/0 | lui-même (passes allumées) |
| l821 (1) | bornes du tirage des bulles au tuto | ×7 payante, BubbleSevenPaid, 14/12, partout le 17/12 | bornes 58,38 / 81,86 / 93,60 ; passe `avant7` ajoutée ; 37/0 | lui-même |
| l821tier (1), v22hote (13) | passe « coupée » qui laissait X allumé | PROD = DEV, Cantin 17/12 ; v22hote : FilmEaseWalls, Cantin 18/12 | X et XDev coupés, texte source à jour ; 6/0, 78/0 | eux-mêmes |
| v22partout (4) | liste de la caisse illisible | deux listes, L-985, Cantin 22/12 | les 5 et les 6 objets vérifiés ; 440/0 | lui-même |
| l617 (2) | effet payé gardé ; prix lus boutique coupée | PaidEffectKept, Cantin 13/12 ; RobuxCrate, Cantin 18/12 | coupé ; 133/0 | pc1712donneesachats, caisse5 |
| adminprod (8) | clés du journal admin | droit à l'effacement, audit 15/12, `4507bd6f` | coupé ; 142/0 | rtbf, adminjournal |
| a84 (5) | verrou à 35 et 40 s | LockPlusFive, Clément précisé par Cantin 14/12 | coupé ; 118/0 | lockplus5 |
| a593 (plante) | fonction `burstBoard` absente du banc | L-941, 16/12, `6bddc46d` | la vraie fonction est lue ; 73/0 | lui-même |
| prodmode (8) | UserService absent du faux Roblox ; panneau de la zone 4 | TopItemsService, `c3a49bea` ; 60 M, Cantin 22/12, `9eefa173` | faux Roblox complété, littéral ; 103/0 | lui-même |
| profils (nouveau rouge) | UserService ; repère `GiftWatch` | `c3a49bea` ; mesures du cadeau, `6d5f942d`, 22/12 | `profils.pl` complété ; 958/0 | lui-même |
| ref1712rtbf (14) | rejoue `profils` sans ses attentes à jour | les mêmes | prend `profils.pl` ; 836/0 | |
| ref1712exist (17) | rejoue `v22hote` et `v22partout` | les mêmes | rien à changer dedans ; 3601/0 | |

## Mutants, suite

| Banc | Faute | Résultat |
| --- | --- | --- |
| serverluckkeep | crédit rendu mais pas effacé (rendu deux fois) | attrapé (7) |
| arbrev2 | Offline Time : niveaux 2 et 4 déduits du prix du début (niveau 4 à 890 Qa) | attrapé (1) |
| l860 | cadeau donné sans être noté (repris à l'infini) | attrapé (10) |
| j2j7 | colis du jour 2 de la zone 2 | attrapé (14) |
| a440 | jour 7 en colis Rare | attrapé (12) |
| p1boutique | place 31 à 1,7 M $ | attrapé (3) |
| p1eco | ami à +10 % | attrapé (14) |
| p1divers | vitrine de zone 1 à 6 PV | attrapé (4) |
| l821, l821tier | offres payantes pendant le tuto | attrapé (10 ; 2) |
| l617 | prix de la Config montré quand Roblox n'a pas répondu | attrapé (2) |
| adminprod | journal admin jamais raccourci | attrapé (2) |
| a84 | améliorations gratuites | attrapé (+11) |
| a593 | compteur laissé à l'éclatement | attrapé (1) |
| prodmode | panneau de la zone 4 à 170 M | attrapé (4) |
| v22hote | film sourd au réglage du joueur | attrapé (2) |
| v22partout | objet ordinaire dans la caisse exclusive | attrapé (4) |

Pas de mutant pour `profils`, `ref1712rtbf` et `ref1712exist` (longs ; `profils` a eu le sien au premier lot).
Fautes que ces bancs ne voient pas, vues en cherchant : `adminprod` ne fixe pas la limite de 1 000 lignes ; `a440` ne voit pas un TopBoost de 3 au
lieu de 1,5 (il calcule son attente avec la Config) ; `p1divers` et `l617` ne tiennent pas les prix et les multiplicateurs.

## Preuves, suite

- Premier passage : `20261223-010455-105fc3fb`. Après correction, par le lanceur : `20261223-014405-fe801429`, 19 SUCCES sur 20, puis
  `20261223-021445-fe801429` pour `profils`, après sa règle `GiftWatch` (arbre `src` `cefcffc2` les deux fois).
- `profils` : aucun objet, argent ni achat perdu. `GiftWatch` est un repère de mesure, admis pour ce seul profil et au retour seulement.
