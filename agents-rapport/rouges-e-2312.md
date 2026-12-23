# Bancs verts le 17/12, rouges dans la suite du 23/12 (lot `rouges-e`)

Base `727554eb`. Statut : `Vérifié auto`. Rien dans `src/`, aucun Play, rien poussé, rien écrit dans le dossier des notes.

**22 bancs jugés : 1 vrai défaut, visuel (P2). Aucun dans l'argent, les achats ou les sauvegardes.** 20 bancs portaient une attente dépassée
et sont verts ; a524 reste rouge exprès, sur le défaut ; l725 attend un nombre à changer dans un commentaire de `src/`.
`profils` : réglé par un autre agent, ma version est abandonnée.

- **Chez Clément** : l'éclat de la pose est son effet (L-466, L-503). Rien à refaire de son côté.

## Le vrai défaut : poser un objet ne fait plus ni éclat blanc ni étoiles (P2)

- **Ce que voit le joueur** : il pose un objet sur un présentoir, l'objet apparaît sans éclat blanc ni étoiles. C'est l'effet que Clément a demandé
  (L-466) et fait agrandir après le retour de Cantin (L-503).
- **Cause** : `PlaceIncomeFlyOff` (L-905 point 9, Clément 14/12) ne devait retirer que le gros « +$X/s » qui vole ; Config/Features dit « les
  particules de la pose et tout le reste ne changent pas ». Mais l'éclat est lancé depuis la fonction de ce vol
  (`GainController.luau:1678`), et `onInventory` sort avant (`:1743`). Allumé au DEV depuis le 14/12, partout dans le code depuis le 17/12.
- **Correctif conseillé** : dans `onInventory`, retirer `or GainController._placeIncomeFlyOff()` ; dans `incomeFly`, juste après l'appel à
  `placeMoment` et la fin de son `if`, ajouter `if GainController._placeIncomeFlyOff() then active.IncomeFlies -= 1 return end`.
  Essayé sur une copie : a524 passe à 24/0 et 12/0.
- **À suivre avec lui** : `tutov5-banc/pure.luau:250` cherche l'ancienne ligne mot pour mot, il rougira ; relancer aussi a219.
- **Banc qui rougit** : a524, 6 échecs (P1a, P1b, P1d, P1e, P1f, P1h).

## À poser par le chef

1. `src/shared/Contract/Animations.luau:26` : « 76 animations du joueur » → « 209 animations du joueur » (commentaire). l725 passe alors à 64/0, essayé
   sur une copie. Le compte a monté avec les armes de Clément (L-998, L-1008).
2. Lanceur, après la fusion : 21 entrées, commentaires gardés.

```bash
cd "<dossier des notes>" && cp run-all-bancs.finale.sh run-all-bancs.finale.sh.avant-rougese
for id in l699 l736 poids arbrebonus arbrelisible sonpass a531 a535 a597 a20 a227 a231 a259 a431 a467 a469 a483 a506 a513 a522 a524; do
  id="$id" perl -pi -e 's{^(\s*")\Q$ENV{id}\E:[^"]*"}{$1$ENV{id}:\$REPO/tools/ironix/bancs/notes/bancs-rouges-2212/$ENV{id}.sh:\$REPO"}' run-all-bancs.finale.sh
done
diff run-all-bancs.finale.sh.avant-rougese run-all-bancs.finale.sh | grep -c '^>'   # attendu : 21
```

## Verdicts

Vérifications / échecs, par le lanceur.

| Banc | Ce qui criait | Décision qui a changé la règle | Aujourd'hui | Règle du jour jouée par |
| --- | --- | --- | --- | --- |
| l699, l736 | revenus Commun ×3 et Peu commun ×1,2 ; modèles des zones 8 à 12 tolérés | EarlyPrices (Commun 3, Peu commun 30), L-977 point 3, Cantin 22/12 ; zones 8 à 12, Cantin 22/12, `c9b30175` | 1386/0, 8510/0 | debut2212 ; eux-mêmes |
| a513 | prix, revenus et poids du début | EarlyPrices | 80/0 | debut2212 |
| poids, a522 | objet pas porté ; plante | CarryWeightPhysics, Cantin 21/12, DEV seulement : le faux personnage n'a pas de saut, la prise plantait | 254/0, 150/0 | portes |
| a483 | pareil ; contour cherché dans le personnage | pareil ; CarryVisualOutside, Cantin 18/12 | 265/0 | portes, perf3 |
| a467 | pareil ; 3 niveaux de pièges au lieu de 4, 6 lectures au lieu de 5 | pareil ; TrapsThiefOnly, Cantin 22/12, `c5dc9c86` | 60/0, 42/0 | portes, defenses |
| arbrebonus, a431 | tuile Box Luck en mots | LockpickSkill (Luck Pick), L-941, Cantin 16 et 17/12 | 272/0, 208/0 | crochetarbre |
| arbrelisible | pareil ; porte à 40 PV au lieu de 50 | pareil ; porte 30 à 40 PV, Cantin 21/12, `a98a8295` | 1802/0 | crochetarbre ; lui-même |
| sonpass | son d'étape du tuto ; retour de la musique | tuto v4, `UI_Tuto_Check` de Clément (L-796) ; L-953, Clément 18/12 : trois retours, dont deux de fin | 69/0 | tutov4 ; lui-même |
| a531, a469 | pas de fiche sur l'objet tenu | HeldItemInfo, Cantin 17/12 | verts | tenuinfos |
| a535 | inventaire plein : objet refusé | CarryNeverLost, Cantin 14/12 : rangé quand même | 10/0 | carrynotlost |
| a597 | 7e jour ; gamepass gardé boutique coupée | DailyDragonEgg, L-904, Clément 14/12 ; PaidEffectKept, Cantin 13/12 | 97/0 | recompenses1412, pc1712donneesachats |
| a20 | trail équipé tout seul | AutoEquipFastestTrail, L-935 point 27, Cantin 17/12 | 187/0 | trailrapide |
| a227 | un élément facultatif de plus | ItemViewport, 22/12, `72811020` | 10/0 | lui-même |
| a231 | neuf animations de vigile de plus | GuardLife, L-987, Clément 22/12 | 40/0 | lui-même |
| a259 | hauteur du son jeté absente | UnboxSoundScale, F-019, `e9e3fcec` : multipliée ; le faux son n'avait pas sa valeur 1 de Roblox | 191/0 | lui-même |
| a506 | 25 commandes d'admin | 26 avec GiveWeapon, `f737664a` | 75/0 | lui-même |
| a524 | argent hors ligne qui vole ; « +$X/s » de la pose ; **éclat et étoiles** | HudFixes1612, L-935 point 10 ; PlaceIncomeFlyOff ; **aucune décision : vrai défaut** | 24/6, 12/0 | hud1612 ; lui-même |
| l725 | total écrit dans un commentaire | voir plus haut | 64/1 | lui-même |

La prise qui plante ne vient que du faux Roblox : un vrai personnage a toujours `JumpHeight`. Pour poids, `HeistFixes2212` (22/12) l'a rendue
visible : une prise plantée est maintenant défaite en entier, au lieu de rester à moitié inscrite.

## Mutants

Faute mise exprès dans une copie du jeu ; ceux marqués « L » par le lanceur, les autres par l'enveloppe seule.

| Banc | Faute | Résultat |
| --- | --- | --- |
| l736 | revenu Commun à 2 | attrapé (73) |
| a513 | prix du Hammer à 7 M | attrapé, L (1) |
| poids | objet pris sans son poids | attrapé, L (10) |
| a483 | alerte jamais éteinte | attrapé, L (32) |
| a467 | alerte de caméra envoyée au voleur | attrapé, L (1) |
| arbrelisible | porte à 42 PV | attrapé (6) |
| sonpass | musique pas rendue à la fin | attrapé (1) |
| a535 | inventaire jamais plein | attrapé, L (1) |
| a597 | premier jour à 6 min | attrapé (1) |
| a20 | trail sans effet sur la vitesse | attrapé, L (13) |
| a227, a231 | élément de trop ; animation renommée | attrapé (2 ; 1) |
| a259 | hauteur du son hors plage | attrapé, L (1) |
| a506 | GiveWeapon renommée | attrapé (1) |

**Non attrapé** : a513 ne voit pas le revenu d'un Rare passé de 625 à 620. **Sans mutant** : a522, a531, a469, arbrebonus, a431, l699 (mêmes coupes
que poids, a142, arbrelisible et l736). Un premier essai sur a20 ne provoquait pas de faute : remplacé.

## Limites

- Une passe coupée ne prouve pas la règle du jour : c'est le banc de la dernière colonne, que je n'ai pas relancé.
- **Attentes assouplies** : aucune. **Remplacées** dans a524 : P1g et P1k exigent maintenant que rien ne vole et qu'Income ne saute pas.
- a467 : le compte des lectures est fait en bash dans le banc ; l'enveloppe le refait, exact, et nomme la sixième.
- `prodmode` est rouge aussi dans la suite (8 échecs) ; il n'était pas dans ma liste, pas regardé.
- Pas fait : suite complète, typecheck (aucune ligne de `src/`).

Reçu final, 21 enveloppes, une à la fois : `20261223-025100-a917f342`, 20 SUCCES et a524 rouge, comme prévu.
