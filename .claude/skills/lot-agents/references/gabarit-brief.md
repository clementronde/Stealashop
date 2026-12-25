# Gabarit de brief de lot (à copier dans `C:\StealAShop\agents\brief-<date>-<lot>.md`)

Tiré du brief réel du lot du tuto (`agents/brief-1312-tuto.md`, 13/12), complété des champs du skill. Remplacer les `<…>`. Ce qui ne s'applique pas se retire.

---

# Règles communes : lot <nom> (<date>, demandes de <qui>, accord de Cantin)

Tu codes pour le jeu Roblox « Steal a Shop » (Luau `--!strict`, serveur autoritaire).

## Base

Ton worktree part de `main` à `<commit>`. Lance d'abord `git rev-parse HEAD` : s'il ne donne pas `<commit>`, arrête-toi et rends BLOQUÉ (« base différente »). Ce qui n'est pas commité chez le chef ne suit pas dans ton worktree. Reste dans ton worktree : chemins relatifs, jamais `cd C:/StealAShop`, `git -C C:/StealAShop` ni `--repo C:/StealAShop` (refusés) ; bancs : `bancs.sh lancer --repo "$(git rev-parse --show-toplevel)"`.

## Avant de coder

- Lis tes lignes de la liaison : `grep -m1 "^| L-NNN |" docs/Liaison-Code-Visuel.md`. Jamais tout le fichier (2 Mo).
- Un point flou : prends la V0 (les mots de Clément, sinon ce que propose la ligne). Note chaque V0 et chaque question dans ton rapport ; ne bloque pas dessus.
- Cherche d'abord ce qui existe (`Grep`). Les valeurs viennent de `src/shared/Config` ; une valeur inventée est écrite « V0 » dans le rapport.
- Écris tes critères « Fini quand » avant de coder s'ils manquent.

## Règles de code

- Fonction nouvelle ou comportement changé : derrière un interrupteur neuf, bloc **en fin de table** de `Config/Features`, `X = true` / `XDev = true`, sauf argent, achats, sauvegardes et première minute : `X = false` / `XDev = true` (skill `interrupteurs-publication`).
- Fichiers de `src/` en CRLF : outil Edit, jamais sed, awk ni `grep -v` pour écrire.
- `<pièges connus du lot : fichier à 0 locale de marge, module à ne pas toucher…>`
- Aucun visuel (couleurs, tailles, positions). S'il manque un élément d'UI, repli simple et rapport « ce que Clément doit poser » (noms dans `src/shared/Contract/UI.luau`).
- Ne touche à aucun fichier d'un autre lot (liste en bas).

## Vérifier (après ton commit)

- Typecheck A/B : `git archive <commit de base> src | tar -x -C <A>` et `cp -r src <B>`, puis `bash /c/Users/ironi/AppData/Local/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3/typecheck.sh <A> <B>` : aucune erreur nouvelle (référence dans le skill `bancs`). Jamais typecheck2 sur le dépôt.
- Banc de la demande : `tools/ironix/bancs/<id>-banc/run.sh` (modèle : un banc récent, `l806-banc`, `l807-banc`), interrupteur allumé = nouveau comportement, coupé = comme avant ; attentes en littéraux, jamais recalculées par la formule testée.
- Lance seulement ce banc (et ceux que tu as modifiés), une fois : `bash tools/ironix/bancs/lanceur/bancs.sh lancer --repo "$(git rev-parse --show-toplevel)" <ids>`. Plus de 5 min d'attente : rends ton travail et dis ce qui reste.
- Bancs voisins : cherche leurs ids par grep de tes fichiers dans le lanceur (`run-all-bancs.finale.sh`, cité en tête de `bancs.sh`) et donne-les dans ton rapport ; c'est le chef qui les lance.
- Un banc existant qui rate seulement parce que ta demande change exprès son attente : dis lequel et quelle attente, ne le modifie pas.
- Pas de Studio, pas de Play, rien sur Roblox (ni produit, ni publication).
- 3 essais ratés sur le même point : arrête-toi (statut BLOQUÉ, ce que tu as tenté).

## Rendre

- Un commit par demande : `Code : L-NNN, <résumé>` + ligne `Co-Authored-By: …`. `git add` de fichiers nommés. Ne pousse rien, ne touche ni à la liaison ni à `main`.
- Rapport complet dans `C:\StealAShop\agents\<lot>\<id>-rapport.md` :
  - branche et commits, fichiers touchés, interrupteurs ;
  - critères « Fini quand » et leur preuve (`fichier:ligne`, dossier du lancement de bancs) ;
  - V0 prises et questions pour Cantin ou Clément (une ligne chacune, avec ta V0) ;
  - ce que Clément doit poser ;
  - outils prévus et indisponibles ;
  - par demande (CLAUDE.md « Tests et sortie ») : le risque pour le joueur et sa priorité (P0, P1, P2), ce que les bancs prouvent (ids, mutant pour un cas à fort enjeu), ce qui demande vraiment un humain, comment provoquer la situation tout de suite (commande admin, `ForceNextUnbox`, `/bubble`, crochet `…Test`), puis, seulement s'il reste de l'humain **dans une catégorie obligatoire** (achats, récompenses, sauvegardes, économie critique, sécurité et fonctionnement indispensable : `docs/claude/organisation/2026-12-17_tests-humains-reduits.md`), la fiche courte (Préparer · Faire · Observer · Problème si · Déjà vérifié auto · Durée) avec sa conséquence pour le joueur ; un ressenti ou un rendu : une question à poser dans la conversation, pas de fiche.
- Réponse au chef, 4 lignes : `FAIT` | `FAIT AVEC RÉSERVES` | `BESOIN DE CONTEXTE` | `BLOQUÉ` ; commits ; dossier du lancement ; une question au plus.

## Lots (qui touche quoi)

<Comment le système commun se lit (ex. `TutorialService.IsActive`, attribut `TutorialStep`) et ce qu'aucun lot ne retouche.>

1. **<nom>** (L-NNN)
   - Objectif (résultat vu par le joueur) : …
   - Références (motif existant à suivre) : …
   - Éléments originaux (vidéos, captures, mots exacts) : …
   - À préserver : …
   - Mesure : …
   - Possède : …
   - Lit : …
   - Outils et compétences : …
   - Bloqué par : aucun
   - Fini quand : …
   - Vérifie toi-même (commande et sortie à rendre) : …
   - Modèle : …
2. …

## Journal du lot (tenu par le chef, survit à la compaction)

- `<lot> : fait (commits)` · `Décision : quoi — pourquoi — coût si faux` · `Reste : …`
