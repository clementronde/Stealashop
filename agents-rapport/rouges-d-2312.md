# 19 bancs verts le 17/12, rouges dans la suite : vol, vigiles, poursuite, lampes (lot `rouges-d`, 23/12)

Base `727554eb` (tête d'`integration-2212`). Statut : `Vérifié auto`. Rien dans `src/`, aucun Play, rien poussé, rien écrit dans le dossier des notes.

**19 bancs jugés, aucun défaut neuf du jeu.** 18 attentes dépassées ; `a173` était rouge à cause du défaut dormant d'`a30/guard`, déjà corrigé (`ba33ccc2`).

- **Ce que le joueur verra** : rien. **V0** : aucune. **Chez Clément** : rien. **À juger par un humain** : rien.
- **Référence** : le « vert le 17/12 au soir » est un essai fait sur la copie d'avant PROD = DEV (`f0cd3ef2`), pas sur le commit affiché. Tous les
  interrupteurs du 17/12 comptent donc parmi les causes.

## À poser par le chef : lanceur, 18 entrées, après la fusion

```bash
cd "<dossier des notes>" && cp run-all-bancs.finale.sh run-all-bancs.finale.sh.avant-rougesd
for id in a109 a114 a116 a127 a149 a241 a25 a27 a300 a34 a527 a81 a82 a89 cone etats safeline trot; do
  id="$id" perl -pi -e 's{^(\s*")\Q$ENV{id}\E:[^"]*"}{$1$ENV{id}:\$REPO/tools/ironix/bancs/notes/bancs-rouges-2212/$ENV{id}.sh:\$REPO"}' run-all-bancs.finale.sh
done
diff run-all-bancs.finale.sh.avant-rougesd run-all-bancs.finale.sh | grep -c '^>'   # attendu : 18
```

`a173` ne change pas.

## Verdicts

« Coupé » : l'enveloppe coupe la règle récente. « Complété » : la règle d'aujourd'hui reste allumée, l'attente ou le faux Roblox est mis à jour.

| Banc | Ce qui criait | Décision qui a changé la règle | Correction | Aujourd'hui |
| --- | --- | --- | --- | --- |
| a109 | tirage ×10 pas plus haut | LuckP3, Cantin 18/12 | coupé | 21/0 |
| a114, a127 | un vigile encore là après 60 s | objet au sol 90 s au lieu de 15, Cantin 18/12, `c331e405` : son vigile le garde tout ce temps | complété, attente de 120 s | 64/0, 63/0 |
| a116, a241 | magasin jamais refermé | NpcWindowRegen, Cantin et Clément 14/12 ; StoreReentryFree, Cantin 16/12 | coupé | 41/0, 39/0 |
| a149 | « POLICE » sur deux lignes | TheftAlertV4, L-898, Clément 13/12 | coupé | 67/0 |
| a173 | vigile de nuit qui ne court pas | aucune : voir plus bas | rien | 88/0 |
| a25 | retours de zone ; 5 PV ; panneau vu de plus loin | map courte, L-873, 13/12 (complété) ; Zone1WindowHP5, 14/12 ; StoreInfoFar, Cantin 14/12 (coupés) | les deux | 122/0 |
| a27 | coup de trop loin sans refus immédiat | WindowHitSmooth, Cantin 21/12 | coupé | 104/0 |
| a34 | même cause ; barre sur la vitre ; 5 PV | WindowHitSmooth ; WindowHPOnGlass, L-889, 13/12 ; Zone1WindowHP5 | coupé | 102/0 |
| a300 | propriété de la barre inconnue du faux Roblox | WindowHPOnGlass, L-889 | coupé | 37/0 |
| a527 | objet de 10 000 kg pas porté | faux Humanoid sans hauteur de saut, lue depuis CarryWeightPhysics (Cantin 21/12, DEV) | complété | 106/0 |
| a81 | freins du camion à 1,27 s | map courte, L-873 : 49 studs à la même vitesse | complété | 39/0 |
| a82, a89 | `PerfLite` absent du faux Roblox | MobilePerfLite, Cantin 18/12, `e40b7f35` | vrai module ajouté | 84/0, 60/0 |
| cone, etats | pas de lampe en zone 1 | GuardZoneLight, L-941, Cantin 16/12 ; GuardSightRadiusV2, L-933, Clément 16/12 | coupé | 115/0, 254/0 |
| trot | pareil ; ping compté une fois ; vitrine refaite devant le vigile | les deux d'avant ; ChasePingRoundTrip, T-116 ; NpcWindowRegen | coupé | 610/0 |
| safeline | croisière à 24 studs | 13 studs, map courte, L-873 | complété | 89/0 |

### Trois rouges suivis jusqu'au bout

- **a114, a127** : rouges même avec tous les interrupteurs coupés, donc cherchés commit par commit : `c331e405`, une valeur de Config changée exprès.
- **a173** : le même vigile en trop qu'`a30/guard` (`StoreStealth` coupé) attrapait un autre joueur pendant la mesure, qui s'arrêtait là. Le vigile de nuit
  n'a rien. Rouge à `05841475`, vert depuis la base de ce lot, sans rien changer au banc.
- **a527** : la prise de l'objet plantait dans le faux Roblox ; HeistFixes2212 défait un portage planté, ce qui a rendu la panne visible. Dans le vrai jeu,
  un Humanoid a toujours ces deux propriétés.

## Preuves

- **Reçu** : `20261223-024329-aaf301b5`, 19 SUCCES sur 19, code 0, `src/` identique à la base (copie du lanceur où seuls les 18 chemins changent).
  Les 18 rouges d'avant : `20261223-010009-05841475`, commit de peu antérieur à la base.
- **Bancs des règles coupées**, verts dans cette même suite : luckp3, vitrepnj, volsimple, l898, vitrecoups, zone2easy, l772, vitres889, zonelight.
- **Lampe par zone allumée** : `cone`, `etats` et `trot` ne jouaient que l'ancienne règle, et aucun banc du dépôt ne teste « te cherche » et « a abandonné ».
  Sonde : `GuardZoneLight` allumé, la zone 1 du banc éclairée comme la zone 6 : **115/0, 254/0, 610/0**. La portée de 25 studs n'y est pas jouée
  (les distances de ces bancs sont écrites pour 35), et la sonde n'est pas gardée comme banc.
- **Attente assouplie, une** : a114 et a127, 120 s au lieu de 60 avant l'étape suivante. La règle vérifiée ne change pas.
- **Pas fait** : suite complète, typecheck (aucune ligne de `src/`).

Mutants (faute mise exprès dans une copie du jeu) :

| Banc | Faute | Échecs |
| --- | --- | --- |
| a109 | chance imposée par le tuto ignorée | 1 |
| a114 | un vigile part pour un colis du camion | 3 |
| a116 | plus d'avance du casseur | 1 |
| a127 | objet au sol 400 s | 1 |
| a149 | « POLICE 8s » au lieu de « POLICE IN 8s » | 3 |
| a241 | le vigile ne sort plus pour qui part les mains vides | 5 |
| a25 | retour de la zone 4 à 243 studs | 1 |
| a27, a34 | portée du coup à 13 studs | 3, 1 |
| a300 | barre pas centrée | 2 |
| a527 | choix de poids de l'admin refusé | 15 |
| a81 | freins à 2,34 s | 1 |
| a82 | rouleaux 5 fois trop vite | 6 |
| a89 | ramassage envoyé à chaque image | 3 |
| cone | cône dessiné plus large que celui du serveur | 3 |
| etats | jauge pleine en 3 s | 11 |
| safeline | le vigile s'arrête avant la ligne | 6 |
| trot | suivi lâché après 0,6 s | 27 |

Mutants d'`a25`, `a81` et `a127` : ils touchent la valeur que le banc lit, pas une règle calculée.
