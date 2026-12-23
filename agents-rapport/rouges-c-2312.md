# Bancs rouges jamais jugés, liste C : écrans, tuto, divers (lot `rouges-c`, 23/12)

Base `a9ae3f26`. Statut : `Vérifié auto`. Rien dans `src/`, aucun Play, rien poussé, rien écrit dans le dossier des notes.

**29 bancs jugés, aucun vrai défaut du jeu.** Tous étaient encore rouges ; chaque échec est rattaché à une décision datée. Tous sont verts maintenant.

- **Ce que le joueur verra** : rien. **V0** : aucune. **Chez Clément** : rien de neuf. **À juger par un humain** : rien.
- **Causes** : PROD = DEV (Cantin 17/12, `f0cd3ef2`) surtout, puis des règles de jeu plus récentes que le banc.

## À poser par le chef : lanceur

`run-all-bancs.finale.sh` (dossier des notes), après la fusion seulement : 17 entrées, commentaires gardés.

```bash
cd "<dossier des notes>" && cp run-all-bancs.finale.sh run-all-bancs.finale.sh.avant-rougesc
for id in a44 a70 a85 a412 a432 a443 a446 a451 a462 a465 a471 a473 auras l602 l610 l616 trails21; do
  id="$id" perl -pi -e 's{^(\s*")\Q$ENV{id}\E:[^"]*"}{$1$ENV{id}:\$REPO/tools/ironix/bancs/notes/bancs-rouges-2212/$ENV{id}.sh:\$REPO"}' run-all-bancs.finale.sh
done
diff run-all-bancs.finale.sh.avant-rougesc run-all-bancs.finale.sh | grep -c '^>'   # attendu : 17
```

## Bancs du dépôt, corrigés sur place

Verdict de toutes les lignes : attente dépassée. « Aujourd'hui » : vérifications / échecs.

| Banc | Ce qui criait | Décision qui a changé la règle | Aujourd'hui |
| --- | --- | --- | --- |
| tutoguide, l796, adminannonce | « éteint en PROD » en dur | PROD = DEV | 72/0, 13/0, 67/0 |
| tenuinfos, l796v3 | passe coupée = fichier tel quel | PROD = DEV ; faux Roblox sans la barre sur la vitre (L-889) pour l796v3 | 72/0, 71/0 |
| l467level | Ids à 0 et passe PROD éteinte | produits créés le 17/12, `d6d8c02d` ; PROD = DEV. Prix et paliers inchangés | 299/0 |
| l882 | éteint en PROD ; tuto qui ne finit plus à l'achat de l'arme | PROD = DEV ; tuto v7 (second vol) ; cadeau tôt, Cantin 22/12 | 80/0 |
| p1tuto | passe « coupée » plus coupée ; 3 fenêtres d'achat jamais relues | PROD = DEV. Les 3 fenêtres relues, voir plus bas | 173/0 |
| tutohotbar | bloc plus « en fin de table » | interrupteurs du 22/12 ajoutés après | 78/0 |
| l772 | propriété `MaxDistance` absente du faux Roblox | StoreInfoFar, Cantin 14/12 | 43/0 |
| l786 | aucun verrou posé ; plus de trou de 30 s | LockShopServerRange, audit 15/12, `9e752d85` ; LockNoGap, L-901 point 2, Clément 14/12 | 23/0 |
| l894 | Kraken « 1 IN 560 » au lieu de 550 ; UnboxChestV5 et CrateEachReveal | LuckP3, Cantin 18/12 (550 recalculé à la main : 1 sur 554,9) ; v5 en Réserve, `cae6bbca` 17/12 ; caisse rallumée, `ded7b422` 18/12 | 212/0 |

## Bancs hors du dépôt, corrigés par une enveloppe

| Banc | Ce qui criait | Décision qui a changé la règle | Aujourd'hui |
| --- | --- | --- | --- |
| a44, l610 | barre de PV posée sur la vitre, inconnue du faux Roblox | WindowHPOnGlass, L-889 ; Zone1WindowHP5, Clément 14/12 | 108/0, 61/0 |
| a70 | un coup casse la vitrine de zone 1 | Zone1WindowHP5, Clément 14/12 | 10/0 |
| a85, a471 | Lock « 30s ▶ 45s » | LockPlusFive, Cantin 14/12 | 178/0, 206/0 |
| a412 | tirage forcé : signature de `drawCrate` changée | CrateLuck, Cantin 18/12, `cd0d6836` | 11/0 |
| a432 | clic : pose au point visé | ClickToPlace, Cantin 14/12 ; AutoFloorPlace, Cantin 18/12 | 40/0 |
| a443 | distance de croisière 24 studs | 13 studs, map courte, L-873, `807a9322` 13/12 | 415/0 |
| a446, a451, a473 | « ShelfOpenState absent de Shared » | vrai module ajouté au faux arbre : lu par ShelfBoxController depuis `e924d6e7`, 16/12 | 159/0, 185/0, 73/0 |
| a462 | chance ×3 / ×10 tirée au hasard | LuckP3, Cantin 18/12 | 637/0 |
| a465 | chevrons dès qu'on porte un objet | StealReturnChevrons, L-959, Clément 18/12 ; SingleGuideArrow, L-933 | 91/0 |
| auras | PV et dégâts des zones 1 et 2 ; bouton Passer ; prix de la première aura | Zone1WindowHP5, Zone2Easy, TutorialNoSkip, 14/12 ; EarlyPrices, Cantin 22/12 (la récompense de l'Index ne baisse pas) | 279/0 |
| l602 | vigile de zone 1 aveugle | GuardZoneLight, L-941, Cantin 16/12 : pas de lampe en zone 1 ; GuardSightRadiusV2, L-933 | 99/0 |
| l616 | pareil ; magasin refermé après la casse ; poursuite dès la prise | les deux d'avant ; NpcWindowRegen 14/12, StoreReentryFree 16/12, GuardGraceAfterFilm 18/12 | 360/0 |
| trails21 | passe coupée : trail équipé remplacé | AutoEquipFastestTrail, L-935 point 27, Cantin 17/12 | 1257/0 |

## Fenêtres d'achat pendant le tuto (p1tuto)

Le banc relève chaque appel de fenêtre d'achat du jeu. Trois neufs, relus :

- **Offre ×2 Speed** (`HelpInviteController.luau:170`) : au clic de son bouton ; la carte ne s'ouvre jamais au tuto (`UI/OfferGate.luau:57`).
- **Cadeau Robux** (`GiftService.luau:616`, coupé) : au clic d'une ligne de `UI_GiftPicker`.
- **Copie d'un objet volé** (`RevengeService.luau:409`, coupé) : seulement sur demande du client, dont l'écran n'est pas encore branché.
  **À faire avant d'allumer L-1002** : le serveur ne regarde pas si la victime est dans son tuto ; l'écran ou lui doit s'en charger.

## Attentes assouplies, deux

- **tutohotbar** : le bloc doit être après `CrateLuck` et dans la table, plus forcément le dernier.
- **a443** : le rapprochement se mesure jusqu'à 4 studs au lieu de 9 : à 13 studs de départ, il n'y avait plus une seconde de mesure.

## Preuves

- **Avant** : 17 bancs hors dépôt rouges par le lanceur (`20261222-224413-a9ae3f26-2`, arrêté avant la fin). Les 12 du dépôt : rouges lancés à
  la main, sauf tenuinfos (dernier reçu, sur un commit d'avant). Dans ce premier lancement, 7 d'entre eux sont verts : je les avais déjà corrigés.
- **Après, par le lanceur** : `20261222-234229-98af9515` (14 enveloppes vertes ; a473, l616 et auras encore rouges) puis
  `20261223-001743-a0e948a6` (ces 3 et les 12 bancs du dépôt, tous verts, code 0). Enveloppes : une copie du lanceur où seul leur chemin change.
- **Portée** : une enveloppe coupe la règle récente ; c'est le banc de cette règle qui la prouve. Son nom est en tête de chaque enveloppe. Je ne
  les ai pas relancés ; `vitrepnj` est lui-même dans la liste des rouges à juger.
- **Pas fait** : suite complète, typecheck (aucune ligne de `src/`).

Mutants (faute mise exprès dans une copie du jeu) :

| Banc | Faute | Résultat |
| --- | --- | --- |
| tutoguide | repère SMASH! éteint en PROD | attrapé (3 échecs) |
| l467level | premier palier jusqu'au niveau 7 | attrapé (16) |
| tenuinfos | fiche de l'objet tenu coupée | attrapé (38) |
| l882 | second colis du tuto ×2 au lieu de ×10 | attrapé (2) |
| l894 | plus de Rares en zone 2 | attrapé (1) |
| adminannonce | retrait d'annonce qui ne lit plus son interrupteur | attrapé (12) |
| p1tuto (6 mutants du banc) | vitrine sans garde du tuto, fenêtre d'achat neuve, gain faux, SneakIn après la casse (2), vieux profils | tous attrapés |
| a443 | croisière à 16 studs | attrapé (13) |
| a451 | 50 contours au lieu de 60 | attrapé (16) |
| a412 | mauvais article dans le message de la caisse | attrapé (6) |
| trails21 | Sweat à 41 $ | attrapé |
| l602 | jauge pleine en 3 s | attrapé (6, par la valeur de Config seulement : le temps mesuré suit Config) |
| a70 | refus du coup ignoré | attrapé (6) |

## Second lot, 19 bancs (23/12, branche remise à `105fc3fb`)

**18 bancs jugés, aucun vrai défaut du jeu ; a171 pas encore jugé.** Un banc à la fois, une suite complète tournant à côté.

- **Verts d'office** : a85, tutov7coupe (642/0), tutogiftcoupe (402/0) : corrigés par les fusions d'avant.
- **À confirmer par la suite** : a171, voir plus bas.

### Lanceur : 12 entrées à changer (a60 y pointe déjà)

```bash
cd "<dossier des notes>" && cp run-all-bancs.finale.sh run-all-bancs.finale.sh.avant-rougesc2
for id in a121 a123 a124 a129 a169 a230 a266 a411 a475 a59 a67 tutov3; do
  id="$id" perl -pi -e 's{^(\s*")\Q$ENV{id}\E:[^"]*"}{$1$ENV{id}:\$REPO/tools/ironix/bancs/notes/bancs-rouges-2212/$ENV{id}.sh:\$REPO"}' run-all-bancs.finale.sh
done
diff run-all-bancs.finale.sh.avant-rougesc2 run-all-bancs.finale.sh | grep -c '^>'   # attendu : 12
```

### Verdicts

| Banc | Ce qui criait | Décision qui a changé la règle | Aujourd'hui |
| --- | --- | --- | --- |
| a121, a124, a169, tutov3 | tuto v2/v3 joué avec les paliers v4 à v7 allumés | PROD = DEV, 17/12 ; cadeau tôt, Cantin 22/12 | 88/0, 115/0, 97/0, 87/0 |
| tutoaudit (dépôt) | pareil | pareil | 16/0 |
| tutoguard (dépôt) | croisière 24 studs ; passe coupée plus coupée | map courte, L-873, 13/12 ; PROD = DEV | 109/0 |
| a123 | caisses de la Fortune Vault ; 4 colis au camion au lieu de 12 | FortuneVaultLootMix, Cantin 14/12 ; EventBoxesTop4, Cantin 17/12 | 80/0 |
| a59, a129 | attribut `CashRegister` absent | RegisterAttributeOff, Cantin 21/12 : aucun écran ne le lit. L'argent des plaques n'est pas touché | 223/0, 225/0 |
| a60 (G4b) | « +$1.2K » au ramassage | CollectCashFlyOff, L-816, Cantin 14/12 | 125/0 |
| a67 | bouton rond × 1,18 | ProtoFidelityUi, Cantin 15/12 | 146/0 |
| a230 | VIP +10 % ; bonus rangés ailleurs | VipAndX2Boosts, L-886, Clément 14/12 ; HudFixes1612, L-929, Clément 16/12 | 58/0 |
| a266 | roue avec potions ; message en trop | WheelNoPotions, Cantin 17/12 ; TomorrowGift, Cantin 22/12 | 112/0 |
| a411 | remotes plus en fin de liste | liste allongée depuis ; Net les trouve par leur nom | 103/0 |
| a475 | plante : saut du faux joueur inconnu | CarryWeightPhysics, Cantin 21/12, DEV seulement | 128/0 |

L'erreur « `TutorialService:866`, appel d'une valeur nil » vue dans a169 et tutov3 vient du faux magasin de ces bancs, qui n'a pas `NoLateEntry` ; le vrai
service l'a.

**Attente assouplie** : a411. Elle exigeait la toute fin de la liste (dix suites écrites à la main) ; elle exige maintenant Disguise et Denounce, une
fois chacun, dans leur ordre.

### a171 : pas relancé

Il attend sa phase réservée de la suite. Pistes tirées de son dernier reçu (17/12), non vérifiées :

- **a38/off** (7 échecs, effets des gamepasses boutique coupée) : `PaidEffectKept`, Cantin 13/12, un gamepass payé garde son effet.
- **a38/client** (1) : liste des boosts, cinq produits ajoutés du 14 au 18/12 (`VipAndX2Boosts`, `LockOffersL901`, `RobuxCatalogL950`).
- **a30/guard** (3) : vrai défaut, dormant ; corrigé depuis (`ba33ccc2`), voir le troisième lot.
- **a74/use** (1) : échec non affiché dans le journal.

### Preuves

Reçus : `20261223-010834-105fc3fb` (16 bancs, code 0) et `20261223-013030-1e4afefd` (tutoaudit, tutoguard).

| Banc | Faute mise exprès | Résultat |
| --- | --- | --- |
| tutoaudit | magasin fermé : l'interrupteur n'est plus lu | attrapé (1 échec) |
| tutoguard | le vigile attrape un joueur en tuto | attrapé (9) |
| tutov3 | mauvais indice après la casse | attrapé (18) |
| a411 | remote Denounce renommé | attrapé (2) |
| a59 | montant affiché faux de 1 $ | attrapé (5) |
| a230 | pastille des amis cachée à 0 | attrapé (2) |
| a266 | gros lot de la roue à 50 min au lieu de 60 | attrapé (2) |

**Limite d'a266** : changer le plancher de revenu par minute (`Rewards.MinCashPerMinute`) ne le fait pas rougir, il relit cette valeur dans Config.

a30 (T26), vu rouge dans la suite : traité dans le troisième lot.

## Troisième lot (23/12, code `ba33ccc2`)

### a30/guard : un vrai défaut, dormant (P2), corrigé par le chef

- **Ce qui arrivait** : un joueur sorti d'un magasin avec son objet, frappé à la batte pendant le chrono, lâchait l'objet, et un second vigile partait
  l'attraper.
- **Cause** : sortie libre (`StoreReentryFree`, Cantin 16/12, avec `NpcWindowRegen`), allumée partout le 17/12. Le joueur sorti restait noté
  « entré » ; l'objet tombé, le code croyait à une sortie les mains vides. Trouvé par dichotomie sur 131 interrupteurs.
- **En PROD** : jamais vu avec les réglages du code. Cet envoi est sauté quand `StoreStealth` et `GuardAlert` sont allumés, et ils l'étaient dans les
  publications des 18 et 20/12. Rejoué sur le code du 20/12 avec tous les vrais interrupteurs : Bob n'est pas attrapé. Les clés Configs en ligne n'ont pas pu
  être lues.
- **Correctif** `ba33ccc2` : tenu, `StoreStealth` coupé et allumé (G2f, G2g, G3c verts).
- **Reste** : dans ce lancement direct, avec les coupes du banc, G4a, G5a et G7a sont rouges. G4a : le bon vigile poursuit bien Chloé, le banc en regarde un
  autre. G5a et G7a pas expliqués : à lire avec a171 complet.

### 19 bancs verts le 17/12, rouges dans la suite : aucun vrai défaut

| Banc | Ce qui criait | Décision qui a changé la règle | Aujourd'hui |
| --- | --- | --- | --- |
| a28, a107, a197, a199, l603, botshop | tuto v2/v3 joué avec les paliers v4 à v7 | PROD = DEV, 17/12 ; cadeau tôt, Cantin 22/12 | 217/0, 52/0, 70/0, 43/0, 43/0, 169/0 |
| a30 (T26) | vitrine de zone 1 à 15 PV | Zone1WindowHP5, Clément 14/12 | 125/0 |
| a64 | argent qui vole à l'encaissement hors ligne | HudFixes1612, L-935 point 10, Clément 16/12 | 89/0 |
| a71, autopop | « +$X » du ramassage ; son de l'encaissement automatique | CollectCashFlyOff, L-816, Cantin 14/12 ; PassiveIncomeSilent, L-887, Clément 13/12 | 24/0, 27/0 |
| a118 | mode pose ; badge à la face avant | AutoFloorPlace, Cantin 18/12 ; ProtoFidelityWorld, Cantin 15/12 | 86/0 |
| a142 | pas de fiche sur l'objet tenu | HeldItemInfo, Cantin 17/12 | 149/0 |
| a189 | son de réussite au clic | SuccessOnConfirm, L-532, 23/12 | 87/0 |
| a209 | angle des rayons | SmallScreens2212, L-337, 22/12 : 349° au lieu de −11°, la même image | 71/0 |
| a216 | 14 cartes | trois produits de plus, L-886 et L-901, Clément 14/12 | 34/0 |
| a219 | revenu qui vole à la pose | PlaceIncomeFlyOff, L-905 | 155/0 |
| a526 | « 1000000T » ; zone 7 sans échelle ; chance ×N tirée | format jusqu'à Sp, 23/12, `e6746ad1` ; zones 7 à 12 préparées, 22/12 ; LuckP3, Cantin 18/12 | 225/0 |
| adminonglets | 22 commandes | 26, comme a98 | 89/0 |
| f70c1 | barre gardée sous Display | DisplayHidesHotbar, L-404, 23/12 | 27/0 |

### Lanceur : 19 entrées à changer

```bash
cd "<dossier des notes>" && cp run-all-bancs.finale.sh run-all-bancs.finale.sh.avant-rougesc3
for id in a28 a30 a64 a71 a107 a118 a142 a189 a197 a199 a209 a216 a219 a526 adminonglets autopop botshop f70c1 l603; do
  id="$id" perl -pi -e 's{^(\s*")\Q$ENV{id}\E:[^"]*"}{$1$ENV{id}:\$REPO/tools/ironix/bancs/notes/bancs-rouges-2212/$ENV{id}.sh:\$REPO"}' run-all-bancs.finale.sh
done
diff run-all-bancs.finale.sh.avant-rougesc3 run-all-bancs.finale.sh | grep -c '^>'   # attendu : 19
```

### Preuves

Reçus `20261223-014828-ba33ccc2` (19 bancs, 14 verts), `20261223-015704-ba33ccc2` (les 5 autres, verts sauf a526), `20261223-015907-ba33ccc2` (a526, vert).

| Banc | Faute mise exprès | Résultat |
| --- | --- | --- |
| a209 | rayons tournés à l'envers | attrapé (4 échecs) |
| a526 | zone illisible acceptée | attrapé (1) |
| a142 | fiche posée sur l'objet tenu | attrapé (1) |
| a28 | indice du tuto renommé | attrapé |
| a30 | portée de la batte ignorée | attrapé (1) |

**Limite d'a30** : passer la durée d'un objet au sol de 90 à 45 s ne le fait pas rougir.
