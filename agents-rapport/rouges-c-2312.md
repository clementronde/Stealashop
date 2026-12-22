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
