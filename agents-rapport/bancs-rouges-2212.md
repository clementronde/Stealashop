# Bancs rouges anciens, un par un (lot `bancs-rouges`, 22/12)

Base `fa2a3c9f`. Statut : `Vérifié auto`. Rien dans `src/`, aucun Play, rien poussé, rien écrit dans le dossier des notes.

**Vrai défaut du jeu dans la liste de la section 8 : aucun.** Chaque échec de ces 46 bancs a été lu et rattaché à une décision datée ;
`a312` reste rouge exprès.

**Mais la liste est incomplète** : 81 autres bancs étaient rouges à leur dernier passage sur `main` (du 18 au 22/12), sans y figurer.
Je ne les ai pas jugés : un vrai défaut peut s'y cacher. Leur liste est plus bas, il faut un lot de plus.
Cinq autres, ouverts en route parce qu'ils touchaient mes bancs, étaient aussi des attentes dépassées (corrigés).

- **Ce que le joueur verra** : rien. **V0** : aucune. **Chez Clément** : rien de neuf. **À juger par un humain** : rien.
- **Risque pour le joueur** : aucun. Le risque était pour nous : une cinquantaine de rouges permanents pouvaient cacher un vrai défaut.
- **La cause principale** : le 17/12, « je ne veux plus aucune différence entre dev et prod » (Cantin, `f0cd3ef2`) a mis 210
  interrupteurs à true. Les bancs écrivaient « éteint en PROD » en dur, ou ne coupaient que X en laissant XDev.

## À poser par le chef

**1. Lanceur** (`run-all-bancs.finale.sh`, dossier des notes) : remplacer le chemin de 18 entrées, garder leur commentaire. Sans cela,
ces 18 bancs restent rouges. Après la fusion seulement : les scripts doivent être dans l'arbre testé.

```bash
cd "<dossier des notes>" && cp run-all-bancs.finale.sh run-all-bancs.finale.sh.avant-rouges2212
for id in a08 a284 a09 a41-anim a53 a61 a62 a98 a105 a158 a159 a188 a303 a309 a476 a486 a598 profils; do
  arg='$REPO'; case $id in a08|a284) arg='$SRC' ;; esac
  id="$id" arg="$arg" perl -pi -e 's{^(\s*")\Q$ENV{id}\E:[^"]*"}{$1$ENV{id}:\$REPO/tools/ironix/bancs/notes/bancs-rouges-2212/$ENV{id}.sh:$ENV{arg}"}' run-all-bancs.finale.sh
done
diff run-all-bancs.finale.sh.avant-rouges2212 run-all-bancs.finale.sh | grep -c '^>'   # attendu : 18
```

**2. Lanceur, à retirer** (accord du chef) : `lockpicktiming`, `lockpicktimingcoupe`, `testprep` (lignes 1027, 1028, 1082).

**3. Passation**, section 8 : le texte proposé en bas de ce rapport.

**4. Rapatrier les bancs hors dépôt**, en trois temps. Une enveloppe corrige, elle ne rapatrie pas : le banc d'origine reste dans les notes.
Constat : `tools/ironix/bancs/notes/` est une copie partielle et en retard (17/12). `prodmode-banc`, `a486-banc`, `a584-bancs`,
`c0612-bancs`, `l941-bancs` et `a598-banc` n'y sont pas ; `a105-banc` y a 46 fichiers différents ou absents.
- un commit à part recopie le dossier des notes dans `tools/ironix/bancs/notes/`, sans les copies `.avant*` (taille à mesurer avant) ;
- `NOTES_BANCS` et `BANCS_LANCEUR` pointent vers cette copie, puis une suite complète doit donner les mêmes verdicts que l'ancienne ;
- alors seulement, les `.pl` de `bancs-rouges-2212/` s'écrivent dans les bancs eux-mêmes et le dossier disparaît.

## Verdicts

`PROD = DEV` : décision de Cantin du 17/12, `f0cd3ef2`. « Passes » : allumée (fichier tel quel) et coupée (X et XDev à false).
Sauf mention contraire, le verdict est **attente dépassée**, banc corrigé et vert (vérifications / échecs).

### Bancs du dépôt, corrigés sur place

| Banc | Ce qui criait | Décision qui a changé la règle | Aujourd'hui |
| --- | --- | --- | --- |
| l801, l800, tutodefend | « éteint en PROD » en dur | PROD = DEV | 87/0, 49/0, 26/0 |
| l605 | même cause, vitre fermée | PROD = DEV | 34/0 |
| adminjournal (4) | clés du journal d'avant l'effacement des données | droit à l'effacement, audit 15/12, `4507bd6f` | 37/0 |
| grosobjets, tailleminimum, etiquettetaille | tailles d'avant | gros objets divisés par 1,5, Cantin 21/12, `ec4c1021` | 53/0, 23/0, 60/0 |
| cinemav22 | passe « prod éteint » | PROD = DEV | 1895/0 |
| foule1612, a590 | passe « prod éteint » | PROD = DEV | 85/0, 231/0 |
| v22fixes | passe « prod éteint » | PROD = DEV | 110/0 |
| crochetage | LockpickOnOpen éteint en PROD ; luck de départ ×2 tirée au hasard ; tirage d'avant le recalage | PROD = DEV ; LuckP3, Cantin 18/12 ; LuckRecalLockpick, Cantin 17/12, `58fddcf9` | 439/0 |
| crochetarbre | Box Luck comptée dans le tirage | Luck additive, Cantin 18/12 : elle n'y entre plus | 291/0 |
| lotl1612 | deux fichiers des invites E non déclarés | L-996, Cantin 22/12 : « sans ton modèle, il garde le dessin de Roblox » | 192/0 |
| tutov4, tutov5, tutov7, tutogift | paliers plus récents du tuto allumés dans les passes d'avant | PROD = DEV ; cadeau tôt, L-977, Cantin 22/12 | 401/0, 241/0, 161/0, 112/0 |
| vitres889, fideliteb1 (13) | « éteint en PROD » ; faux Roblox sans `ViewportSize` ni `SizeOffset` | PROD = DEV ; barre sur la vitre, L-889 | 84/0, 57/0 |
| zone2easy, clement1412 | vitrine de zone 1 à 15 PV | 5 PV, Clément 14/12 ; PROD = DEV | 247/0, 139/0 |
| promesses | inventaire plein : objet perdu | CarryNeverLost, Cantin 14/12 : rangé au-delà du plafond | 116/0 |
| l884 | jour 7 en colis | Dragon Egg, L-904, Clément 14/12 | 121/0 |

### Bancs hors du dépôt, corrigés par une enveloppe

| Banc | Ce qui criait | Décision qui a changé la règle | Aujourd'hui |
| --- | --- | --- | --- |
| a08, a284 | vitrine à 15 PV, coup à 15,3 studs refusé tout de suite, module `AnimFeel` absent du faux arbre | 5 PV, Clément 14/12 ; WindowHitSmooth, Cantin 21/12 ; L-988, `a6d2c6ce` | 124/0, 129/0 |
| a09 (1) | une entrée de son par marqueur | 7 marqueurs sans entrée, nommés un par un : Collect, Sleep (`2cba9513`), Pushed ×4 (L-986), LoadingBreak (L-1004) | 90/0 |
| a41-anim | module absent du faux arbre | `Shared/CarryVisualFind`, 18/12, `9ed9cd06` | 57/0 |
| a53, a303, a309 | textes et lots d'avant ; roue avec potions ; onglets lus dans l'instant du clic | L-904, Clément 14/12 ; WheelNoPotions, Cantin 17/12 ; ProtoFidelityUi, Cantin 15/12 | 191/0, 50/0, 167/0 |
| a61 | onglets lus dans l'instant du clic | ProtoFidelityUi, Cantin 15/12 : ils sortent puis rentrent (trouvé par dichotomie sur les 210 interrupteurs) | 79/0 |
| a62 | « +$X » au ramassage | retiré, L-816, Cantin 14/12 | 43/0 |
| a98 (1) | 25 commandes d'admin | 26 avec GiveWeapon, `f737664a`, 16/12 | 89/0 |
| a105 | antivol de 30 s, taille ×160, pose à la main, Quick Lock | antivol allongé (`b09cd17e`) et tailles / 1,5, Cantin 21/12 ; AutoFloorPlace, Cantin 18/12 ; Long Lock, L-901 | 160/0 |
| a158 (cause non cherchée avant) | plante en cherchant l'objet porté dans le personnage | CarryVisualOutside, Cantin 18/12, `9ed9cd06` : il est rangé dans `Workspace/CarryVisuals` | 69/0 |
| a159 | verrou refusé porte cassée ; durées | LockBrokenDoor, L-800 ; LockPlusFive, Cantin 14/12 ; LockShopServerRange, audit 15/12 | 65/0 |
| a188 | chances de la pluie, chute vue du serveur | LuckP3 et ItemRainClientFall, Cantin 18/12 | 146/0 |
| a486 (38) | passe « chance » plantée (potions retirées de la roue) ; photo de 16 modules du 25/11 ; Reinforced Door | WheelNoPotions, Cantin 17/12 ; LuckP3, 18/12 ; porte à 40 PV au plus, Cantin 21/12. **La passe « chance » se garde** : 95 contrôles sur les chances achetées | 1090/0 |
| a598 (5) | jour 7 en colis | Dragon Egg, L-904, Clément 14/12 | 76/0 |
| profils (12) | deux exclusions levées, un objet « en trop », messages inattendus | LockpickOnOpen, 17/12 ; RobuxCrate, 18/12 ; cadeau tôt, L-977 ; essais de gamepasses, `e99d73f3` | 958/0 |

**profils, regardé de près** (anciens profils de la PROD) : aucun objet perdu ni dupliqué, argent et achats intacts. L'objet « en trop » est le
cadeau du tuto, reçu une seule fois. Le banc l'exige maintenant : ni zéro, ni deux.

### Laissés rouges ou à retirer

| Banc | Verdict |
| --- | --- |
| a312 (2) | Photo du contrat de novembre. Écrans en trop : `UI_GiftPicker` (Cantin 18/12) et `UI_LockTrap` (Cantin 17/12), facultatifs. Laissé rouge : la passation dit « ne pas adapter ». |
| lockpicktiming, lockpicktimingcoupe, testprep | Scripts jamais fusionnés dans `main` (`b8682df8` et `7a61482b` du 15/12, `73b141b0` du 17/12). **Retrait proposé** : la fonction testée n'existe pas dans le jeu. |

### Trouvés en route, hors de la liste

| Banc | Ce qui criait | Décision | Aujourd'hui |
| --- | --- | --- | --- |
| a476 | prix de Server Luck 149 / 399 / 999 R$ | 19 / 49 / 99 R$, L-888, Clément 14/12 | 76/0 |
| l816 | un « +$X » créé à l'encaissement | petit « +$X » voulu, qui monte de la plaque : L-935 point 15, Clément 16/12 (HudFixes1612) | 6/0 |
| longlock, lockplus5, lockfor | aucun verrou posé | verrou seulement près de sa porte : LockShopServerRange, audit 15/12, `9e752d85` ; ici personne n'a de corps devant la boutique | 122/0, 84/0, 34/0 |

### Autres rouges sur `main`, non jugés (81)

Dernier reçu de chaque banc sur un commit de `main` antérieur à la base, depuis le 18/12. Certains ont pu être corrigés depuis.

a112, a126, a135, a14, a154, a157, a16, a177, a208, a247, a254, a285, a29, a290, a293, a294, a296, a31, a319, a32, a38, a412,
a432, a44, a443, a446, a462, a465, a471, a485, a487, a504, a512, a517, a520, a584, a599, a70, a85, adminannonce, auras,
boutiquev26, catalogue950, chaseexit, echecsilencieux, evdecisions, fidelitechase, fidelitemonde, freegift, fullguard, fvloot,
greedyfix, l440, l467level, l602, l610, l616, l772, l786, l796, l796v3, l882, l885, l894, l953casse, l953film, nav, oddsfix,
opennowsync, p1tuto, pc1712donneesachats, tenuinfos, trails21, tutoguide, tutohotbar, unevitrine, vigile0812, vitrepnj,
vitrine1612, volsave, volsimple

## Remarques, sans défaut prouvé

- **Free Gift** : un joueur refusé au CLAIM parce qu'il n'est pas dans le groupe, puis qui le rejoint, garde ce refus au plus 10 s
  (`GroupGiftService.luau:65-67`, choix écrit de l'audit du 13/12). P2, rien à faire.
- **Cadeau du tuto** (Hoverboard) : rangé sans poids, puis pesé 10 kg au chargement suivant. Sans effet : sans poids, le jeu compte déjà
  10 kg partout (`ItemWeight.Effective`, `ItemWeight.luau:326`).
- **`GiftController`** (cadeau Robux) : repli gris non branché sur `FallbackSignal`. Sans effet tant que `RobuxGift` est coupé ; le banc
  `lotl1612` devient rouge si on le rallume sans l'écran de Clément (L-972).

## Preuves

- **Bancs relancés par le lanceur** (les trois derniers de la liste « en route » : à la main), un à la fois, sur mon arbre (`src/` identique à la base) : reçus dans
  `C:\StealAShop\.lancements-bancs\` (`20261222-212845-5cc7c41f`, `20261222-213501-5cc7c41f`, `20261222-215739-b17dfd72`,
  `20261222-221032-b17dfd72`, `20261222-223428-42da11ee` et ceux d'avant). Pour les 18 enveloppes : une copie du lanceur où seul leur chemin change.
- **Ce que fait une enveloppe** : elle copie `src`, coupe les interrupteurs nommés, corrige l'attente au vol, puis lance le vrai banc.
  Interrupteur introuvable ou correctif sans effet : elle échoue.
- **Portée** : une passe coupée ne prouve pas la règle du jour, c'est le banc de la fonction qui la tient. Verts chez moi : `zone2easy`,
  `l800`, `promesses`, `l816`, `longlock`, `lockplus5`. Pas relancés, dernier reçu vert (21 ou 22/12, parfois sur la branche d'un autre lot) :
  `perf3`, `recompenses1412`, `wheelnopotions`, `fideliteui`, `vitrecoups`, `luckp3`, `luckrecal`, `lockshoprange`, `poseauto`, `bigprompt`,
  `boutique1412`.
- **Attentes assouplies, deux** : a486 comparait le texte entier de 16 modules à une photo du 25/11 ; il compare clé par clé : une valeur
  d'avant changée ou retirée échoue, une clé neuve n'échoue plus (aucun prix, gain ni niveau de la table 1 n'a bougé). a09 exempte 7
  marqueurs nommés.
- **Pas fait** : la suite complète, ni le typecheck (aucune ligne de `src/`).

Mutants (faute mise exprès dans une copie du jeu) :

| Banc | Faute | Résultat |
| --- | --- | --- |
| promesses | inventaire plein : objet perdu de nouveau | attrapé (2 échec(s)) |
| l884 | le refus du Free Gift n'est plus gardé 10 s | attrapé (1 échec(s)) |
| a98 | commande GiveWeapon retirée | attrapé (1 échec(s)) |
| a09 | un coup de poing perd son son | attrapé (1 échec(s)) |
| profils | le cadeau du tuto n'est plus marqué comme donné | attrapé (6 échec(s)) |
| a105 | gros objets plus divisés par 1,5 | attrapé (5 échec(s)) |
| a08 | coup « trop loin » accepté | attrapé (2 échec(s)) |
| a159 | porte cassée ignorée par le verrou | attrapé (2 échec(s)) |
| a486 | un prix de compétence + 1 $ | attrapé (6 échec(s)) |
| a476 | Server Luck ×2 à 29 R$ | attrapé (1 échec(s)) |
| l816 | gros « +$X » revenu | attrapé (1 échec(s)) |
| zone2easy | vitrine de zone 1 à 6 PV | attrapé (8 échec(s)) |
| longlock | Long Lock ne double plus le verrou | attrapé (22 échec(s)) |

## Section 8 proposée pour la passation

> ## 8. Bancs rouges anciens
>
> Les 46 bancs de l'ancienne liste relus un par un le 22/12 (`agents-rapport/bancs-rouges-2212.md`) : aucun vrai défaut du jeu, attentes
> mises à jour. **S'ils rougissent, c'est à examiner.** Reste rouge, exprès :
> - **a312** : 2 échecs, `UI_GiftPicker` et `UI_LockTrap`, écrans ajoutés depuis la photo du contrat de novembre. Un troisième est à examiner.
>
> **À trier** : 81 autres bancs rouges sur `main` entre le 18 et le 22/12, jamais jugés (liste dans le rapport).
>
> Nouveau rouge après une décision : l'attente se corrige dans le même lot que la règle, avec la date de la décision. Un interrupteur
> neuf à `X = true` rougit les bancs d'avant : couper X **et** XDev dans leur copie (`notes/bancs-rouges-2212/enveloppe.sh`).
> Bancs hors dépôt : leurs attentes à jour sont dans `tools/ironix/bancs/notes/bancs-rouges-2212/`.
