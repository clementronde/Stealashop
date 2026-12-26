---
name: bancs
description: À utiliser pour choisir, lancer, lire ou arrêter des bancs, le typecheck A/B ou une suite complète, ou pour juger un résultat de banc.
---

# Bancs et typecheck

Outils : `tools/ironix/bancs/lanceur/` (`bancs.sh`, `suite.sh`, `recu.pl`, `resume.pl`). Leurs en-têtes font foi.

## Quand ne pas s'en servir

- Ressenti, gameplay, rendu : le Play humain fait foi (Cantin ; Clément pour le visuel).
- Bug dont la cause est inconnue : skill `debugging` d'abord, le banc vient après pour reproduire.
- Ne jamais lancer `run-all-bancs.sh` à la main : tout passe par `bancs.sh` ou `suite.sh`.

## Pièges

- Suite lancée pendant une fusion ou sous charge : les délais s'enchaînent (13 rouges d'a171 le 05/12 étaient des délais). Relancer seul, au calme.
- Plus de 140 scripts de bancs appellent un `coupe.sh` qui remet des interrupteurs à leur valeur d'avant la sortie : vert ne veut pas dire « vert en config PROD » (a27 « prod » ne passe que grâce à lui). Braquage, nuit, tuto, événements : ne pas conclure « marche en PROD » sans un passage sans `coupe.sh`.
- Un banc vert peut laisser passer le défaut (attribut posé mais jamais lu, faux Roblox trop simple, montant recalculé avec la formule du code) : pour un bug, le banc doit d'abord rougir sur le symptôme.
- Banc qui dispense Cantin d'un critère de test (CLAUDE.md « Tests et sortie ») : vrai code, attentes indépendantes, cas limites et refus serveur, reçu SUCCES sur l'arbre `src` du commit, assertion qui nomme ce critère ; règle importante (argent, dégâts, probabilités, accès) : mutant dans une copie temporaire qui le fait rougir, sortie gardée dans le rapport. Forcer un événement prouve son comportement une fois déclenché, pas sa fréquence : la fréquence a son banc à part.
- Typecheck « 0 erreur » sans les 28 de l'ancien solveur = rien vérifié (12/12). Ne pas l'analyser sur `C:\StealAShop` même (même disque : faux « Unknown require ») : copies de `src` dans le scratchpad.
- Jamais de `find /` sous Git Bash (il parcourt /proc et survit au `TaskStop`) ; après un arrêt, vérifier qu'aucun `luau.exe` ni `find.exe` ne tourne.
- Banc lancé directement (`bash <script> <dépôt>`) : il ne reçoit pas la préparation du lanceur (faux luau.exe de a265 `etape.pl`, a412, skiptuto…) et peut rougir à tort (tutov3, a107, a169, a467 le 14/12). Pour juger un rouge, toujours `bancs.sh lancer` ; un agent qui n'a pas le droit au lanceur le dit dans son rapport au lieu de conclure « rouge ancien ».
- Ne recopier aucune commande ou durée de banc en mémoire ni dans un brief (« run-all-bancs.sh, ~140 s » a envoyé un diagnostic sur la mauvaise entrée) : renvoyer à ce skill.

## L'essentiel

1. **Qui lance quoi (Cantin, 25/12, plan A)**
   - **Agent** : typecheck et son banc neuf ou modifié (1 à 3 ids), une fois, après son commit. Il ne lance pas les bancs voisins : il donne leurs ids au chef. Un résultat qui dépasse 5 min ne s'attend pas : il rend son travail.
   - **Chef** : après la fusion d'un groupe de branches, une seule passe sur l'union des ids. Exception : un changement d'argent, d'achat ou de sauvegarde se vérifie avant de fusionner autre chose par-dessus.
   - **Suite complète** : seulement pour une version candidate importante, un changement transversal ou une publication qui l'exige, par le chef, au calme (Cantin 17/12).
2. Un banc n'est vert que si la ligne « Validation » dit OUI **pour l'arbre du commit** testé.
3. Rouge sur un banc existant : jamais l'affaiblir. Lire le verdict (ci-dessous), puis « Un banc rouge » plus bas.
4. Arrêter par `bancs.sh arreter` / `suite.sh arreter`, jamais `TaskStop` seul (il laisse luau.exe et jetons).

## Trouver ses ids, en inscrire un neuf

Le lanceur est `run-all-bancs.finale.sh`, dans le dossier des notes (chemin en tête de `bancs.sh`, variable `BANCS_LANCEUR` ou `NOTES_BANCS`, hors dépôt). Le tableau `BANCS=(` contient des lignes `"id:script:argument"`, par exemple `"l821:$REPO/tools/ironix/bancs/l821-banc/run.sh:$REPO"`. Chercher ses ids : `grep -n 'monfichier' <lanceur>`. Un banc neuf : ajouter une ligne à la fin du tableau (id unique, script dans le dépôt), puis vérifier :

```
bash tools/ironix/bancs/lanceur/bancs.sh planifier <id>
```
Doit afficher `[OK]`, « inconnus du lanceur : aucun » et « Scripts introuvables : aucun ». Un id inconnu est ignoré en silence par le filtre : lire ces lignes.

## Lancer

```
bash tools/ironix/bancs/lanceur/bancs.sh lancer --repo <dépôt ou worktree> id1 id2 …
```
- Sans id : refus (`lancer --tout` seulement exprès). `--jobs N` règle le parallélisme ; au plus 8 bancs tournent à la fois sur la machine, tous agents confondus (`jeton.sh` ; avant 14 ; mesuré le 25/12 sur 16 bancs : 77 s à 8, 75 s à 14, 101 s à 4). Ne pas monter : rien à y gagner. Si Cantin joue sur ce PC : `R1_JETONS=4` devant sa commande (processeur à moitié pris au lieu des trois quarts) ; `F104_DELAI=<s>` (600 par défaut) rallonge le délai d'un banc long.
- Dossier du lancement : `.lancements-bancs/<date>-<commit>[-k]/` ; le relire plus tard : `bancs.sh etat <dossier>`.
- Lancer **après le commit** : le reçu note l'arbre `src` réel (modifications locales comprises). Rien ne doit changer dans `src` pendant le lancement.
- Code de sortie 0 = tout SUCCES ou DESACTIVE, au moins un SUCCES, `src` inchangé.

## Lire le résultat

Ligne `Validation : OUI pour l'arbre src X` ou `NON (raisons)`. Si l'arbre est « DIFFÉRENT du commit » ou « src_change_pendant » : le vert ne vaut rien pour ce commit, relancer.

| Verdict | Sens | Quoi faire |
| --- | --- | --- |
| SUCCES | au moins 1 vérification réelle, 0 échec | rien |
| ECHEC_JEU | assertion fausse, ou erreur Luau dans un module de `src` | le jeu est cassé, ou l'attente doit changer (voir plus bas) |
| ERREUR_BANC | le banc casse (require, faux Roblox incomplet, fichier absent) | corriger le banc ou son faux Roblox, pas le jeu |
| ERREUR_INFRA | script ou commande introuvable (126/127), luau.exe absent | réparer l'outillage, relancer |
| DELAI | code 124 ou 137 | jamais un échec du jeu : relancer seul au calme (`F104_DELAI`) |
| INCOMPLET | arrêté avant la fin, pas de résumé, 0 vérification sans raison | relancer ; si ça persiste, lire `journaux/<id>.log` |
| DESACTIVE | 0 vérification, « SAUTÉ » ou « remplacé », avec raison | vérifier que la raison est encore vraie ; ce n'est pas un vert |

Détail d'un reçu : `<dossier>/recus/` et `journaux/<id>.log` (+ `.trace`).

**Instable** : `bash bancs.sh historique <id>` donne une ligne par lancement (commit, code testé, verdict, durée, motif). Rouge puis vert sur le **même code testé** = INSTABLE : ne pas conclure « vert » sur un seul lancement, chercher la cause (charge, ordre, horloge).

## Arrêter

```
bash tools/ironix/bancs/lanceur/bancs.sh arreter <dossier>     # arbre de processus, luau.exe, jetons
bash tools/ironix/bancs/lanceur/suite.sh arreter <dossier>     # suite : suite.sh, réservation, puis chaque lancement
```
Arrêter seulement ce que l'on a lancé.

## Suite complète

```
bash tools/ironix/bancs/lanceur/suite.sh lancer [--repo D] [--jobs N] [--forcer]
```
- 30 à 45 min au calme (22 à 36 min en machine calme ; 2 à 3,5 h sous charge). Pas de Play ni de fusion pendant.
- Refus (code 2) si `src` diffère d'`origin/main` (poussé d'abord) ou si trop de `luau.exe` tournent hors jetons. `--forcer` seulement en connaissance de cause.
- a171 tourne seul dans une phase 2 réservée. Verdict : VERT, ROUGE (liste donnée) ou INCOMPLET (délais, a171 sans empreinte). Un lancement INCOMPLET se complète : `suite.sh a171`, `suite.sh verdict <suite>`.
- Attendre la fin sans relancer ; ne rien changer dans `src`.

## Un banc rouge (Cantin, 25/12, plan A)

Lire l'échec, puis choisir. Une minute de lecture, pas un chantier.

| Cause | Quoi faire |
| --- | --- |
| Le jeu est cassé | corriger le jeu |
| Une décision a changé la règle, et le banc touche argent, achats, récompenses, sauvegardes, vol, tuto ou droits admin | mettre l'attente à jour dans le banc lui-même |
| Une décision a changé la règle, ailleurs | **archiver** le banc |
| Cause pas claire | le dire au chef ; ne pas archiver |

- **Archiver** : dans le lanceur, mettre `#archive ` devant la ligne du banc, et ajouter une ligne à `tools/ironix/bancs/ARCHIVES.md` (id, date, décision qui l'a périmé). Les fichiers restent. Un banc archivé n'est pas un banc réussi. Le rouvrir : retirer `#archive `.
- Plus aucune enveloppe ni correctif posé autour d'un vieux banc, et plus d'agent chargé d'en réparer une liste.

## Écrire ou changer un banc

- Un banc calcule ses attentes en **littéraux**, jamais avec la formule qu'il teste.
- Une décision change exprès une attente : mettre l'attente à jour (garder une copie `.avant-<id>`), jamais l'affaiblir ni retirer le contrôle.
- Vérifier un résultat (argent, objet, état, refus), jamais le texte du code, la place d'un bloc ni la valeur d'un interrupteur : ce sont ces attentes qui se périment.
- Les mutants se rejouent quand le banc ou la règle change, pas à chaque passage.
- Un banc doit afficher un nombre de vérifications réelles ; « 0 vérification » n'est pas un succès.
- Bancs hors dépôt connus pour tromper : **a181** (ECHEC_JEU : K21 à passer en SAUTÉ), **a96** (ERREUR_BANC : fichiers absents), a92 (`coupe.sh` ligne 57), **a71** (ne vérifie plus rien depuis le 13/11), a540 (compte 1). Les trois premiers rougissent la suite tant qu'ils ne sont pas corrigés : le dire, ne pas les masquer. Rouges anciens connus : liste de la passation, tenue là seulement.

## Typecheck A/B

```
python tools/ironix/verif-types.py <avant> <après>     # commits, branches, ou dossiers contenant src/ ; un seul argument : depuis origin/main
```
- Rien à préparer ni à extraire. Chaque version n'est analysée qu'une fois sur ce PC : le même code redonne son résultat en une seconde, un octet changé relance l'analyse (26/12).
- Code 0 : aucune erreur nouvelle. 1 : erreurs nouvelles, listées. 2, 3 ou 4 : **rien n'a été vérifié**, lire le message.
- Référence au 22/12 : ancien solveur 28, nouveau 1 (`Audio61.luau` de Clément), « require inconnus 0 ».
- Secours, même résultat mais deux à trois fois plus long : `typecheck.sh <A> <B>` du dossier des notes, sur deux copies de `src`. Pas `tools/ironix/bancs/notes/typecheck.sh` ni `typecheck2.sh` : cassés sur ce PC.
