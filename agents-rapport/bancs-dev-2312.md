# Bancs après l'allumage au DEV du 23/12 (lot `bancs-dev2312`)

Base `889cbe4f`, `integration-2212` fusionnée jusqu'à `8e9bf144`. Statut : `Vérifié auto`. Rien dans `src/`, aucun Play, rien poussé, lanceur hors dépôt non touché.

## Le vrai défaut : le Magma Hammer était vendu 96 Qa au lieu de 90 Qa (corrigé par le chef, `b0d62432`)

- **Cause** : les auras retirées, l'arme du kit d'une zone paie aussi l'aura de ce kit (`Config/AuraMerge`). La zone 7 garde l'aura Royal, déjà payée
  avec l'Angle Grinder de la zone 6 : 6 Qa payés deux fois. Les armes des zones 8 à 12 auraient eu le même défaut. La décision du 22/12 dit « prix inchangé ».
- **Contrôle ajouté** à `zone7prep` : prix et force en jeu des 21 armes, zone 7 éteinte puis allumée, identiques ; Angle Grinder 12 Qa et Magma Hammer 90 Qa en littéraux.
  Rouge avant le correctif (2 échecs), vert après ; mutant `arme` (correctif retiré) rouge.

Rien d'autre trouvé pour la zone 7 :

| Sujet | Constat |
| --- | --- |
| Tapis | un 26e niveau à 13 Qa ; les 24 prix d'avant ne bougent pas |
| « Zone suivante » (récompenses, camion, fourgon) | en zone 6, donne la zone 7, avec étiquette « ZONE 7 » et objet de la zone 7 |
| Annonces de valeur | seuil à 9,8 T $/s au lieu de 977 B : voulu (Cantin 22/12). Un Mythique de base de la zone 6 n'est donc plus annoncé au DEV |
| Au-delà de 2^53 | `BigMoneySafe` garde le reste ; rien de neuf |
| Renaissance | éteinte avec cette économie ; elle demande toujours la zone 6 |
| Mesures | l'entonnoir s'arrête à la zone 6 (`FunnelService`), déjà connu |

## 1. Rouges de la suite `c691f16b`

Suite finie : 9 rouges, dont `l699` et `l736` déjà réglés. Tous viennent de la zone 7.
Les enveloppes coupent les zones 7 à 12 d'un coup (la zone 8 s'ouvre dans l'heure) ; a490, a497, a517 et trails21 essayés verts sur une copie aux six zones ouvertes.

| Banc | Ce qui criait | Réglage | Zone 7 ouverte prouvée par |
| --- | --- | --- | --- |
| a486 | nombre de zones, chances, seuil des annonces, déguisement borné à 7 | zone 7 coupée dans l'enveloppe | zone7, zone7prep |
| a490 | 25 achats de tapis au lieu de 24 | pareil, enveloppe neuve | zone7prep |
| a497 | 84 objets à l'Index au lieu de 72, seuil des annonces | pareil, enveloppe neuve | zone7prep |
| auras | une zone de plus dans chaque liste ; **un des 10 échecs (C6) montrait le vrai défaut** | pareil | zone7prep (contrôle neuf), armes812 |
| trails21 | 22 trails au lieu de 21 | pareil | zone7prep |
| a517 | « zone 6 = dernière zone » | deux passages : zone 7 coupée (la PROD) et ouverte (`a517z7.pl`) | lui-même |
| invisible | `ZoneMapService` cité à tort | le banc cherchait `_Invisible` et trouvait le nom du dossier `Bounds_Invisible` ; il cherche `._Invisible` (l'appel) | lui-même |

## 2. Bancs que `889cbe4f` pouvait rougir

| Banc | Résultat | Attente |
| --- | --- | --- |
| vedette | rouge, corrigé | fichier : éteint en PROD, allumé au DEV ; la passe coupée le coupe elle-même |
| decompte | rouge, corrigé | pareil |
| offresuncoup | rouge, corrigé | jeu DEV : allumé ; PROD : éteint ; rien à vendre dans les deux |
| prime | rouge, corrigé | 3 par jour au lieu de 10 : la 3e est payée, la 4e refusée ; six complices : 7 primes, au plus 25 % d'une heure de revenu (avant 15 et 41,7 %) |
| quetesplus, wanted2212, batrewind, streakdef, prodmode, pc1712jeuA, a19, a266, pvp2112, nuitmaison, nuitnettoie, fileannonces, hudappareil, hud2212, menage2212 | verts sans changement | |

Voisins lancés en plus : a127, a129, revenge2212, coups2212, refusedhit, questretry, offres984, l6catalogue, publicationpaires, admin1612, retour2212, defenses, promesses, vitrepresentoir, evdecisions, rtbf : verts.

**Mutants** : « zone suivante » mise à la même zone (a517 ouvert, 11 échecs) ; 4 primes par jour (prime, 3 échecs) ; `arme` (zone7prep, 2 échecs).

## À poser par le chef

1. **Lanceur**, après la fusion, deux entrées (commentaires gardés) :

```bash
cd "<dossier des notes>" && cp run-all-bancs.finale.sh run-all-bancs.finale.sh.avant-dev2312
perl -pi -e 's{^(\s*")(a490|a497):[^"]*"}{$1$2:\$REPO/tools/ironix/bancs/notes/bancs-rouges-2212/$2.sh:\$REPO"}' run-all-bancs.finale.sh
diff run-all-bancs.finale.sh.avant-dev2312 run-all-bancs.finale.sh | grep -c '^>'   # attendu : 2
```

2. **Porte, vitrine d'un coup et Quick Grab : allumés, mais invisibles au DEV.** Aucun produit n'existe (Id 0), et Vitrine et Quick Grab n'ont pas de prix (0 R$).
   Pour les tester, il faut les prix de Cantin et les produits créés.
3. **Commentaires de `src/` dépassés**, sans effet : « éteint » dans l'en-tête de `Config/Bounty`, `Config/Countdown`, `Config/ContextOffers`.

4. **Zone 8** : `zone7`, `zone7prep`, `zone7dev`, `zones8a12` et `armes812` rougiront quand `Zone8Dev` passera à true (essayé, zones 8 à 12 ouvertes) ; laissés au lot `zone8dev`.

## Limites

- Zones 7 à 12 coupées dans a486, a490, a497, auras, trails21, l699 et l736 : ils prouvent les zones 1 à 6 (la PROD), pas l'état du DEV ; colonne de droite pour le DEV.
- `quetesplus` joue deux fois le bonus de 5 min (sa passe `cinq` répète maintenant la passe principale) ; 10 min n'est plus joué.
- Pas fait : suite complète sur la tête actuelle, typecheck (aucune ligne de `src/`).
- a490 et a497 lancés par une copie du lanceur avec les deux lignes ci-dessus (dans le scratchpad).

**Reçus**, « Validation : OUI » : `20261223-145946-96474c36` (33 bancs, offresuncoup et zone7dev compris) et, après la dernière fusion, `20261223-152625-6222b7a3`
(22 bancs : les corrigés sauf offresuncoup, plus luckp3, chancesvraies, nuitnettoie, lockchase, colline, coteobjet, evdecisions, prodmode, pc1712jeuA).
