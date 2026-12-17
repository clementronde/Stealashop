# Chantier prioritaire : stock de tests et de tâches (Cantin, 16/12/2026)

## Remise à zéro des tests humains (17/12 tard, décision permanente de Cantin) : à lire en premier

**Nouvelle règle** : la liste « Tests à faire » de la liaison ne garde, pour Cantin, que les parcours critiques des cinq catégories obligatoires (achats et monétisation ; récompenses ; sauvegardes et données ; transactions et économie critique ; sécurité et fonctionnement indispensable), seulement quand le risque n'est pas déjà démontré par un banc vert, chacun avec une phrase « Pourquoi » (conséquence concrète pour le joueur). Les validations artistiques de Clément sont gardées à part, dans sa sous-liste, et ne se retirent pas sans son accord. Le visuel, le son, le confort, le ressenti et les réglages ne font plus de fiche pour Cantin. Rien n'est marqué validé par cette remise à zéro.

**Bilan (base `5cd89b48`)** :
- 310 fiches avant, toutes dans la liaison. Hors de la liste, rien d'actif : les tests cités par la Réserve (T-570, T-571, T-605, T-635, T-869, T-701, T-700, T-686, T-618, T-650, T-757) avaient déjà été retirés et archivés, et restent cités dans la colonne « Tests » pour le jour où leur fonction revient ; les 38 ID du reclassement du 17/12 et les 70 de l'inventaire du 16/12 absents de la liste étaient déjà passés, fusionnés ou retirés avant ce passage (trace dans git et les notes).
- 137 retirées, statut « retiré le 17/12 (remise à zéro, non critique) » : 36 gameplay non critique, 13 confort, 46 visuel, 8 son, 6 animation, 8 performance non bloquante, 4 version ancienne, 7 Réserve, 9 catégorie obligatoire déjà démontrée par banc.
- 60 fiches de Cantin regroupées en 18 parcours critiques (17 têtes + T-901, nouvelle, partie de Cantin de T-875), environ 142 min en tout (T-376 seulement avant un test communautaire sur TEST).
- 116 fiches de Clément gardées (113 seules, plus la partie rendu de T-813, T-520 et T-879 ; 14 réduites à leur partie rendu, 18 avec « Qui » remis à son nom).
- Texte d'origine de chaque fiche retirée, regroupée ou réécrite : `docs/Liaison-Historique.md`, section « Tests retirés le 17/12 ». Anomalies, demandes de correction, arbitrages et bancs à écrire relevés : `docs/claude/chantier-tests/anomalies-connues.md`.
- Site RoundStone : classement dans `docs/claude/notes/2026-12-17_plan_tests_remise-a-zero.md` (le collecteur lit la note « plan_tests » la plus récente) ; compteurs vérifiés en local sans rien envoyer : 134 fiches, Cantin 18, Clément 116 (112 à jouer, 4 classées bloquées par le mot « raté »).

**Suite** : les parcours de Cantin se jouent au fil des sorties ; un test passé se retire tout de suite. Les lots du tri du 16/12 et du reclassement du 17/12 (ci-dessous) ne sont plus à reprendre pour la liste : ils restent comme trace.

## Avant la remise à zéro (17/12 tard)

> **17/12, décision de Cantin (CLAUDE.md « Tests et sortie », texte `docs/claude/organisation/2026-12-17_mission-tests-prioritaires.md`)** : ce chantier sert désormais la prochaine sortie. On part de la version visée et de ses risques (P0 d'abord), puis les fiches restantes par système ; chaque fiche est rapprochée de sa preuve, de son parcours ou de la raison du report (identifiants et verdicts gardés). Plus de course « jusqu'au bout » pour elle-même ; ne pas relancer les études déjà faites.

**À lire en premier par tout chef code qui reprend.** Ce chantier continue jusqu'à son terme : aucune fiche oubliée.
Demande de Cantin : `agents/tests-1612/mission.md` (copie de « RoundStone-Mission-Claude.md », préparé par l'autre IA) et son message du 16/12 (ci-dessous).

## Règles du chantier
- Lecture seule sur le jeu : aucune suppression de fiche, aucune validation fictive, aucune modification de PROD, aucune publication sans l'accord de Cantin. Une vérification automatique ne remplace jamais une validation humaine nécessaire. Ne jamais transformer « partiel » en « validé ».
- Lots de 10 fiches au plus ; un point de reprise écrit après chaque lot (fichier `agents/tests-1612/lots/<lot>.md` + ce tableau).
- Un lot bloqué n'arrête pas les autres. Avancement chiffré régulier à Cantin (fiches traitées, ID restants, blocages).
- Fin : un relecteur indépendant vérifie que l'union des lots = l'inventaire initial, sans oubli ni doublon.
- Règles durables liées : tests par paquets de 10 (CLAUDE.md, 16/12) ; chaque nouvelle fonctionnalité rejoint un parcours de test existant quand c'est possible (16/12).

## Inventaire figé (16/12, ~18 h)
- Tests de Cantin : **290** = 102 à jouer (16 groupes de la mission) + 188 en attente (23 bloqués, 133 sortie automatique, 10 contrôle Claude, 4 arbitrages, 18 retraits proposés). Liste : `agents/tests-1612/inventaire-initial.json`.
- Le site (collecteur `tools/clement/roundstone/collect.py full`) n'en montre plus que 258 au nom de Cantin à 18 h : 32 ID de l'inventaire ne sont plus « Cantin » (passés à Clément ou retirés le 16/12) ; ils restent dans l'inventaire et seront tracés.
- Tâches : 330 à faire + 329 en attente (+ 16 en cours), `agents/tests-1612/taches-initial.json`.
- Interrupteurs : 146 DEV seulement, 327 PROD, 52 sans test : `agents/tests-1612/interrupteurs-16h.json`.

## Avancement
| Partie | Lots | Fiches | Traitées | Restantes | Blocages |
| --- | --- | --- | --- | --- | --- |
| Tri des 290 tests | 39 | 290 | 26 lots sur 39 écrits | 13 lots | — |
| Audit des 659 tâches | 22 | 659 | 0 lots sur 22 | 22 lots | — |
| Séance 1 (fourgon) | 1 | 4 (T-834, T-824, T-835, T-781) | prête : `agents/tests-1612/seance-01.md` | — | à jouer par Cantin |
| Mode de préparation des tests en DEV | 1 | — | étude faite : `agents/tests-1612/mode-preparation-dev.md` | — | — |
| Vue DEV seulement (146 / 96) | 1 | — | étude faite : `agents/tests-1612/dev-seulement.md` | — | — |
| Contrôle final indépendant | 1 | — | après les lots | — | — |
| **Reclassement par critère (Cantin, 17/12)** : AUTO / INTÉGRATION / HUMAIN / CRITIQUE, preuve existante et manquante, préparation, parcours, minutes avant / après | 8 | 348 (liste du 17/12, `agents/tests-1712-criteres/ids.txt`) | lancé le 17/12 ~10 h 45 (8 agents) | — | — |
| **Mode TESTS du panneau admin, pilote (lot TESTPREP-1)** : bulles du tapis, ouvertures de colis, récompenses ; DEV et Studio seulement | 1 | — | lancé le 17/12 ~10 h 45 (agent en worktree, base ebfc1b35) | — | relecture profonde à la fin |

## Point de reprise
- **17/12 soir, bancs à faire suivre (pas avant la publication, décision de Cantin)** : `bulle7`, `l467level`, `offlinex2` rougissent seulement sur la ligne « XDev = true » de leur fonction, mise en Réserve (monétisation reportée) ; toutes leurs passes allumé / coupé / test sont vertes. Les 127 rouges de la suite candidate du 17/12 (attentes périmées, outillage) : `agents/sortie-1712/triage-suite.md`.
- **17/12 après-midi** : critères techniques sans preuve sortis des fiches de Cantin (sa décision) → `suivi-technique.tsv` / `.md` (ici) : 299 critères, 14 critiques P0 à prouver d'abord (12 sur des fonctions déjà en PROD), 173 P1, 112 P2, 10 lots de vérification. Liste « Tests à faire » : 312 lignes (153 fiches réduites et 33 retirées dans ce passage ; 9 retraits limites gardés : T-534, T-675, T-676, T-684, T-829, T-430, T-663, T-664, T-833). Prochain : prouver les 14 critiques, puis les lots P1 au fil des sorties.
- **17/12 ~10 h 45 : nouvelle règle permanente de Cantin** (CLAUDE.md « Humain ou banc », demande exacte `agents/tests-1712-criteres/demande-cantin.md`). Reclassement par critère des 348 fiches : brief `agents/tests-1712-criteres/brief-commun.md`, lots `lot-0` à `lot-7` (`.ids` en entrée, `.tsv` et `.md` en sortie). Pilote du mode TESTS : brief `agents/testprep/brief-pilote.md`, rapport attendu `agents/testprep/pilote-rapport.md`. Si la conversation change : compter les `lot-N.tsv` présents, relancer seulement les lots manquants avec le même brief ; puis contrôle indépendant (union = `ids.txt`, sans oubli ni doublon), bilan chiffré à Cantin, application des réductions dans la liaison.
- 16/12 ~18 h : inventaire figé ; workflow de tri lancé (lots dans `agents/tests-1612/lots/`). Si la conversation change : relire ce fichier, compter les fichiers de lots présents, relancer seulement les lots manquants (le workflow se reprend par son runId : voir la ligne suivante).
- Workflow du tri : run `wf_dc5da60b-246` (script `chantier-tests-1612`, arguments dans `agents/tests-1612/args-workflow.json`). Reprise : Workflow({scriptPath: le script, resumeFromRunId: "wf_dc5da60b-246"}) avec les mêmes arguments ; les lots finis sont gardés.
