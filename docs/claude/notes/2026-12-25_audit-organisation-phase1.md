# Optimisation de l'organisation RoundStone Studio : phase 1

Étude en lecture seule du 25/12. Plan A accepté par Cantin le jour même ; ce qui a été posé est en section 17. **[M]** = mesuré, **[E]** = estimé.

## Première page

**Oui, nous en faisons trop, surtout autour des bancs.** Écrire du code n'est pas le goulot : c'est vérifier, attendre la vérification, puis réparer les vérifications périmées.

| Constat | Chiffre |
| --- | --- |
| Temps des agents passé à lancer ou attendre bancs et typecheck, depuis le 18/12 | **121 h sur 239 h (51 %)** [M], dont 24 h d'attentes que je n'ai pas pu rattacher à coup sûr à un banc |
| Temps des agents passé à écrire des fichiers | 4,4 h (2 %) ; réflexion et rédaction du modèle : 39,6 h (17 %) [M] |
| Bancs rouges examinés un par un les 22 et 23/12 | **197 jugés, 1 vrai défaut visible en jeu** (l'éclat de la pose, P2), plus au moins 2 défauts sans effet aujourd'hui [M, d'après les rapports] |
| Taille des bancs du dépôt | **1,20 million de lignes, pour 356 000 lignes de jeu** [M] |
| Depuis le 18/12, lignes ajoutées | bancs 123 000, jeu 65 000 [M] |
| Écritures de cache des agents refaites après plus de 5 min d'attente | **109 millions de tokens sur 219** [M] |

**Les cinq décisions qui rapportent le plus**
1. Garder un petit noyau de bancs (argent, achats, sauvegardes, vol, tuto) et **archiver** les autres, au lieu de les réparer.
2. Les agents ne lancent plus que leur banc neuf, une fois. Le chef lance les bancs communs, une fois pour plusieurs branches.
3. Ne plus surcharger le PC : le même banc met de 1 à 7 fois plus de temps selon le moment (médiane de 865 bancs) [M].
4. Compacter la conversation du chef vers 400 000 tokens au lieu d'un million.
5. Une demande de Clément = un petit fichier, au lieu d'une liaison de 2 Mo.

**Gain visé [E]** : une tâche de code ordinaire environ 2 fois plus courte, une vérification avant publication 3 à 5 fois plus courte, environ un quart de tokens en moins. Je ne vois aucune preuve d'un gain de 10 fois sur l'ensemble ; il n'est plausible que sur la maintenance des vieux bancs, parce qu'on la supprimerait.

**À faire vite, pour la sécurité** : 284 des 900 bancs du lanceur et une partie des faux Roblox vivent dans un dossier hors Git (1,1 Go de Luau). Je n'y ai trouvé aucun suivi Git, et je n'ai pas vérifié s'il existe une sauvegarde ailleurs.

---

## 1. Où part le temps

Sources : 626 historiques de sessions et d'agents, 57 395 reçus de bancs (28/11 au 25/12). Le détail ci-dessous porte sur les 262 agents lancés depuis le 18/12 à midi.

```
AGENTS, 239 h                                                        [M]
Attendre un banc ou un typecheck  ████████████████████████████  32 %  (77 h)
Lancer un banc                    ████████████                  14 %  (33 h)
Lancer le typecheck               ████                           4 %  (11 h)
Réfléchir et rédiger              ███████████████               17 %  (40 h)
Lire et chercher                  ██████                         7 %  (17 h)
Écrire les fichiers               ██                             2 %   (4 h)
Git, Studio, divers               ██                             2 %   (4 h)
Inactif (attend un message)       ███████████████████           22 %  (52 h)
```

Les agents tournent en parallèle : ces heures s'additionnent, ce n'est pas la durée ressentie par Cantin.

| Type de tâche | Agents | Durée médiane | Vérification et attente | Réflexion | Lecture |
| --- | --- | --- | --- | --- | --- |
| Fonctionnalité | 111 | 29 min | 45 % | 16 % | 5 % |
| Interface | 51 | 54 min | 62 % | 19 % | 6 % |
| Intégration d'une production de Clément | 20 | 36 min | 57 % | 18 % | 15 % |
| Correction de bug | 8 | 55 min | 77 % | 12 % | 6 % |
| Réglage, configuration | 7 | 49 min | 56 % | 18 % | 11 % |
| Bancs et outillage | 9 | 133 min | 66 % | 10 % | 6 % |
| Préparation de publication (relectures) | 8 | 14 min | 16 % | 33 % | 41 % |
| Audit, relecture | 48 | 8 min | 13 % | 19 % | 11 % |

Classement par mots du titre de la tâche, donc approximatif ; le reste est surtout de l'inactivité. Je n'ai pas pu séparer bug simple et bug complexe : huit cas seulement.

**Exemple** : « Correctif gamepass pendant une panne », 75 min, dont 63 en bancs, typecheck et attente, 6 de réflexion [M].

**Le chef** (deux conversations) est inactif 158 h sur 188, nuits et week-end compris ; environ 19 h de cette inactivité se terminent par la fin d'un agent. Ses heures actives : réflexion 19 h, bancs 5 h, Studio 1,7 h, Git 1,5 h [M].

**Ce qui n'est pas un vrai problème** : les commandes refusées. 91 refus en une semaine, sur environ 25 000 appels d'outils, dont une quarantaine pour un ajout Git en bloc. La garde fait son travail et coûte peu.

### Les principales pertes de temps

1. Attendre des bancs et des typechecks : 77 h d'agents [M].
2. Lancer les bancs, souvent plus que nécessaire. Depuis le 21/12, en durée cumulée : agents 209 h, chef 74 h, suites complètes 98 h [M].
3. La surcharge du PC. Si chaque passage vert avait pris sa durée minimale observée, il aurait fallu 104 h au lieu de 296. C'est un plafond : certains passages courts étaient peut-être partiels ou plus anciens [M pour les durées, E pour le gain].
4. Réparer des bancs périmés : 7 agents, 19,5 h, pour un défaut visible trouvé [M].
5. Quelques bancs géants : ceux de plus de 5 min font 8 % des passages et 49 % des heures [M].
6. Les registres que tout le monde touche : `Features.luau` ou `LiveFeatures` changent dans 137 des 241 changements de code depuis le 21/12 [M].
7. La documentation : 354 des 975 commits (hors fusions) du compte Ironix depuis le 18/12 ne touchent ni le jeu ni les bancs [M].
8. Le démarrage de session : le sommaire de la liaison fait 64 000 caractères, pour 515 demandes ouvertes [M].

Je m'arrête à huit : au-delà, je n'ai pas de mesure solide.

## 2. Où partent les tokens

Unité : « équivalent entrée », avec les tarifs officiels du cache (écriture 5 min ×1,25, écriture 1 h ×2, lecture ×0,1) et une sortie comptée ×5. C'est une mesure de coût relatif, pas une facture. Total depuis le 18/12 : environ 1 020 M, dont 741 pour les agents et 279 pour le chef.

| Poste | Part du total | Nature |
| --- | --- | --- |
| 1. Le chef relit sa longue conversation : 509 000 tokens en moyenne à chaque appel | 22 % | [M] |
| 2. Cache des agents expiré pendant une attente de plus de 5 min, donc contexte réécrit | 13 % | [M] |
| 3. Socle de départ des agents (74 000 tokens médians), relu à chaque appel | 11 % | [M] |
| 4. Agents « juger les vieux bancs rouges » | 6 % | [M] |
| 5. Socle de départ du chef (107 000 tokens), déjà compris dans le poste 1 | 5 % | [M] |

Les postes se recouvrent : ne pas les additionner. S'y ajoutent, sans part calculée :

6. Les grosses lectures : 92 millions de caractères reçus par les agents en commandes de lecture, 9 660 par commande [M].
7. `Features.luau` : 5 866 lignes, dont 4 264 de commentaires, cité par 241 des 262 agents [M].
8. `CLAUDE.md` : 38 000 caractères, chargé par chaque agent [M]. La doc officielle conseille moins de 200 lignes ; il en a 234.
9. 122 skills jamais appelés en décembre, dont 85 d'un module de chasse aux failles web, sans rapport avec Roblox [M].

Ce qui va bien : les briefs (1 800 caractères médians) et les réponses finales au chef sont courts.

## 3. Les bancs

### Pourquoi c'est lent

- **Ce n'est pas surtout le démarrage.** Lire les 100 000 lignes assemblées prend 0,5 s, copier `src` 2 s. Sur `fvloot`, lancé seul en 22 s, le moteur Luau joue pendant environ 11 s [M].
- **Le raccourci Rokit** coûte 98 ms par lancement de Luau contre 11 ms en appelant le moteur directement [M]. Facile à corriger, mais petit.
- **Les options du moteur** (`-O2`, code natif) ne donnent rien de net : de 24 % plus rapide à deux fois plus lent sur trois bancs, PC chargé [M]. À écarter.
- **Trop à la fois** : jusqu'à 14 bancs en parallèle, et certains lancent eux-mêmes 14 moteurs, sur 16 fils de calcul. Le processeur était à 100 % pendant l'étude [M]. **Ajout du 25/12 au soir** : à 16 h 18, un jeu ouvert sur le PC en prenait la moitié et l'antivirus environ 2 fils sur 16 ; la charge ne vient donc pas des seuls bancs, et les durées relevées ce jour-là en souffrent.
- **Trop de passes** : un gros banc rejoue tout pour chaque réglage et chaque défaut volontaire. Les 42 bancs « mutants » séparés prennent à eux seuls 39 h sur 381 [M].

### Pourquoi ils deviennent périmés

- Ils figent des détails : texte du code source, « éteint en PROD », nombre d'appels, place d'un bloc dans une table.
- L'alignement DEV = PROD du 17/12 a rougi 264 bancs d'un coup. Pour 189, remettre les anciens réglages suffisait à les reverdir.
- On les corrige par couches. `a123` passe par 11 scripts répartis dans 6 dossiers avant de tourner ; la trace la plus longue compte 63 scripts [M].
- Pour garder un vieux banc vert, on coupe la règle récente. Il vérifie alors un jeu qui n'existe plus.

Le constat du chef sur « 14 fichiers de jeu et une quinzaine de bancs » pour deux boutiques n'a pas été vérifié : je n'ai pas identifié le changement dans l'historique Git.

### Ce que valent les idées courantes

| Idée | Verdict |
| --- | --- |
| Réutiliser un résultat quand tout `src` est identique | **Inutile seul** : 1,6 % des heures [M] |
| Choisir les bancs d'après les modules vraiment lus | **Moyen aujourd'hui** : sur 17 bancs, 70 % des changements obligent encore à relancer. 45 % si les registres d'interrupteurs ne comptaient pas ; 2 à 13 % pour les quatre bancs qui lisent moins de 25 modules [M] |
| Embarquer seulement les modules lus | Bon pour la sélection (environ 100 lus sur 300), peu pour la vitesse |
| Archiver | **Le plus gros gain, le plus simple** |

La sélection automatique a un risque connu : elle peut manquer des régressions. Il faut donc garder un passage complet du noyau avant publication.

### Les quatre niveaux proposés

| Niveau | Quand | Contenu | Durée visée [E] |
| --- | --- | --- | --- |
| 1. Immédiat | l'agent, pendant le travail | typecheck, contrôle de la configuration et du contrat | moins de 1 min |
| 2. Ciblé | l'agent, une fois à la fin | son banc neuf ou modifié, 1 à 3 bancs | moins de 3 min |
| 3. Sensible | le chef, après fusion d'un groupe | noyau argent, achats, sauvegardes, vol | moins de 10 min |
| 4. Candidate | avant une publication | tout le noyau, PC calme | 15 à 20 min, contre 66 à 114 min pour les 8 suites depuis le 23/12 [M] |

**Règles simples**
- Noyau : 40 à 60 bancs, tous dans Git, un seul faux Roblox. Un banc y entre si son échec signifie une perte pour le joueur.
- Un banc de fonctionnalité prouve la livraison, puis part aux archives après la publication suivante, sauf s'il entre au noyau.
- Un défaut volontaire se rejoue quand le banc ou la règle change, pas à chaque passage.
- On vérifie un résultat visible, jamais le texte du code.
- Une décision change une règle : on change ou on supprime son banc. Jamais d'enveloppe de plus.
- Zéro vérification n'est jamais un succès. Les verdicts actuels (jeu, banc, outil, délai) sont bons : les garder.

**Ce que les bancs apportent vraiment.** Ils ont attrapé de vraies erreurs pendant l'écriture, dont un achat déclenché sans clic, des mesures perdues à la reconnexion et un calcul de la série du crochetage. Leur valeur est là, pas dans la répétition des anciens.

## 4. Tests humains

Déjà bien réduits le 17/12 : 17 parcours pour Cantin, environ 1 h 45, dont 33 min avant la PROD. **À garder tel quel.**

Reste une centaine de validations artistiques pour Clément, sur 120 lignes. Proposition : une séance unique où Clément joue, puis dit seulement ce qui ne va pas. Le reste est archivé « non validé », jamais « réussi ».

## 5. Claude, contexte et agents

**Trop complexe ? Oui** : `CLAUDE.md`, 9 règles, 17 skills, 19 agents, 36 fichiers de mémoire, une passation, une Réserve de 65 Ko, une liaison de 2 Mo et un journal Studio de 673 Ko.

**Contradictions trouvées**
- `CLAUDE.md` : Cantin teste le DEV publié. Passation : ne plus jamais lui demander de publier le DEV.
- `CLAUDE.md` : Cantin lance les Play. Mémoire du 24 et du 25/12 : Claude en lance aussi, sauf quand Cantin est là.
- `CLAUDE.md` : la liaison dépasse 500 Ko. Elle fait 2 Mo.
- Mémoire : aucun plafond d'agents, vitesse avant tokens. Ce chantier demande l'inverse.
- Une version courte de `CLAUDE.md` (198 lignes, 27 000 caractères) attend depuis le 22/12.

**Fonctions natives utiles** (doc officielle)
- `autoCompactWindow` : seuil de compaction. Le nôtre est réglé à 1 000 000 ; la valeur normale est 400 000.
- `omitClaudeMd`, `tools`, `model` et `effort` dans un fichier d'agent : socle plus léger pour les agents simples.
- Commande en arrière-plan avec notification de fin : remplace les boucles « attendre 3 min puis regarder ».
- `cleanupPeriodDays` : nettoie les vieux worktrees d'agents sans travail en cours.
- Cache d'une heure pour les agents (`subagentPromptCacheTtl`) : gain d'environ 4 % seulement [E], car l'écriture coûte plus cher. Mieux vaut supprimer l'attente.

| Situation | Choix conseillé |
| --- | --- |
| Petite correction, réglage, question | le chef seul |
| Travaux indépendants, fichiers différents | 2 à 4 agents, selon la place sur le PC |
| Argent, sauvegardes, achats, sécurité | un auteur et `relecteur-profond` |
| Chercher dans beaucoup de fichiers | `Explore`, sans `CLAUDE.md` |
| Inventaire, tri, renommage | script, sinon modèle moins cher |
| Workflow dynamique | seulement sur demande |

Les 10 % d'agents les plus chers font 35 % du coût des agents [M] : un agent qui dépasse 400 000 tokens de contexte devrait rendre son travail et s'arrêter.

## 6. Outils et procédures

| Outil | Avis |
| --- | --- |
| Gardes Git et `src/`, reçus et verdicts des bancs, ContractChecker, `relecteur-profond`, skill `bancs` (142 appels) | **Garder** |
| Module de chasse aux failles (85 skills) | **Supprimer** : jamais utilisé |
| Module `agent-skills` (26 skills, 22 interdits à la main) | **Supprimer** : son seul agent utile, l'auditeur de sécurité (7 lancements), est couvert par `relecteur-profond` |
| 144 copies du lanceur, enveloppes et correctifs en chaîne | **Supprimer** après archivage |
| Chasse aux vieux bancs rouges | **Supprimer** |
| Script de fusion de la liaison | **Supprimer** quand la liaison sera découpée |
| Mise à jour du Studio, empreintes sur 14 groupes | **Automatiser** en une commande avec un seul verdict |
| `Features.luau` | **Simplifier** : une ligne par interrupteur, l'histoire dans Git |
| Passation, Réserve, `ETAT_ACTUEL`, mémoire d'état | **Fusionner** en une page « où on en est » |
| Mesure des refus et de l'usage des skills | **Arrêter** après ce chantier |

**À confier à un script plutôt qu'à l'IA** : fusion puis bancs concernés puis résumé en 10 lignes ; comparaison Studio et disque ; liste des interrupteurs à retirer ; vérification d'une livraison de Clément (noms, classes, nombre).

## 7. Travail avec Clément

- **Cause principale des frictions : la liaison.** 2 Mo, 212 lignes de plus de 3 000 caractères, la plus longue en a 23 354. Clément y a fait 187 commits en une semaine [M]. L-1050 regroupe à elle seule plus de vingt retours.
- **Proposition** : un fichier par demande, avec cinq champs : quoi, où dans Studio, référence validée, qui agit, état. Quatre états : à faire, posé, branché, validé. Presque plus de conflits, et chacun ne lit que ses lignes.
- **Une livraison est complète** quand un script a vérifié noms, classes et nombre. Sinon elle n'est pas annoncée.
- **Écarts maquette et jeu** : l'audit du 15/12 conclut que la plupart étaient voulus et datés. Garder la règle « le module de la démo est celui du jeu » et raccourcir le protocole.
- **Les anciennes demandes** : 515 ouvertes. Fermer en lot celles de plus d'une semaine, sauf achats et sauvegardes, avec l'accord des deux.
- Les rôles ne changent pas : Clément décide de l'art, Cantin de la technique et de la publication.

Limite : je n'ai vu que les sessions du PC de Cantin, pas celles de Clément.

## 8. Git, interrupteurs et publications

- **Worktrees** : 241 enregistrés. Sur 234 branches contrôlées, 226 sont déjà dans `origin/main` [M]. Chaque copie pèse environ 840 Mo, dont 747 de documents : de l'ordre de 190 Go au total [E]. Les retirer demande ton accord et un contrôle des fichiers non commités.
- **Médias** : les sortir du dépôt de code allégerait chaque nouvelle copie d'environ 90 %.
- **Interrupteurs** : environ 805, dont 663 allumés partout, 57 éteints partout et 85 au DEV seulement [M]. Proposition : une fois une fonction en PROD et stable depuis deux publications, retirer l'interrupteur et l'ancien code. Garder ceux des achats et des événements.
- **DEV et PROD** : la règle « DEV = version candidate » est bonne. Les 85 écarts restants devraient tenir sur une seule liste avant publication.
- **Publication** : la copie locale est nettoyée à la main de 16 à 18 objets. À mettre dans un script.
- **Retour arrière** : garder l'historique des versions Roblox, noté à chaque publication. C'est simple et fiable.

## 9. Socle commun RoundStone

**Pertinent, à condition de rester petit.** Il ne faut pas copier l'organisation de Steal a Shop.

| Niveau | Contenu minimal |
| --- | --- |
| Studio | une page de principes, rôles, modèle de demande, gardes Git, `relecteur-profond` |
| Roblox | noms du contrat et son contrôle, faux Roblox unique, lanceur de bancs, comparaison Studio et disque, liste de publication |
| Jeu | règles du jeu, valeurs, goûts artistiques, bancs du noyau |

Départ d'un nouveau jeu : `CLAUDE.md` de moins de 100 lignes, 3 à 5 skills, 2 ou 3 agents, zéro banc hérité. À extraire **après** la simplification, sinon on copie le problème.

## 10. Pratiques extérieures

| Pratique | Pour nous |
| --- | --- |
| Nx : cache et sélection selon les entrées | L'idée est bonne, l'outil est trop lourd. Utile seulement avec un petit noyau |
| Sélection par impact (Datadog, Microsoft) | Garder un passage complet de sécurité : ces outils peuvent sauter un test nécessaire |
| Claude Code : `CLAUDE.md` court, savoir-faire dans les skills | À appliquer, le texte est prêt |
| Lune (Luau hors Roblox) | Pas de raison de changer : notre moteur actuel suffit |
| Tests Luau par Open Cloud dans un vrai serveur Roblox | Piste pour quelques essais de sauvegarde, à étudier plus tard |

## 11. Toutes les propositions

| # | Proposition | Gain | Confiance | Coût | Risque | Priorité |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Arrêter de réparer les vieux bancs, archiver hors noyau | 20 h d'agents et 6 % des tokens par semaine comme la dernière [M] ; suites 3 à 5 fois plus courtes [E] | Haute | 1 jour | Moyen : perdre un contrôle utile | 1 |
| 2 | Bancs communs lancés par le chef, par groupe | une bonne part des 209 h cumulées des agents [E] | Haute | Faible | Faible : défaut vu un peu plus tard | 1 |
| 3 | Limiter le nombre de moteurs Luau, pas le nombre de bancs | jusqu'à 2 à 3 fois sur la durée d'un banc [E] | Moyenne | Faible | Faible | 1 |
| 4 | Compaction du chef vers 400 000 | environ 10 % des tokens [E] | Moyenne | Un réglage | Moyen : oubli de détails | 1 |
| 5 | Fin des attentes de plus de 5 min chez les agents | jusqu'à 12 % des tokens [E] | Haute | Faible, suit le n° 2 | Faible | 1 |
| 6 | Mettre dans Git ce dont le noyau dépend | évite une perte totale | Haute | Demi-journée | Faible | 1 |
| 7 | `CLAUDE.md` court et contradictions réglées | 1 à 2 % des tokens, moins d'erreurs [E] | Haute | 1 h | Faible | 1 |
| 8 | Retirer les deux modules inutiles | faible | Haute | 10 min | Très faible | 1 |
| 9 | Liaison découpée en fichiers | moins de conflits et de lecture, non chiffré | Moyenne | 1 jour | Moyen : le site RoundStone la lit | 2 |
| 10 | `Features.luau` allégé, interrupteurs retirés | sélection plus efficace, non chiffré | Moyenne | 2 à 3 jours, étalés | Moyen : ancien code retiré | 2 |
| 11 | Agents à socle léger | jusqu'à 6 % des tokens [E] | Moyenne | Demi-journée | Faible | 2 |
| 12 | Une commande « à jour dans Studio » et une « prépare la publication » | non chiffré | Moyenne | 1 jour | Moyen | 2 |
| 13 | Nettoyage des worktrees | environ 190 Go [E] | Haute | 1 h | Moyen : vérifier avant | 2 |
| 14 | Sélection automatique des bancs | faible tant que 1 et 10 ne sont pas faits | Moyenne | 2 à 3 jours | Moyen | 3 |

Les gains en tokens se recouvrent en partie. Les durées de mise en place sont des estimations en temps de travail de l'équipe, relectures comprises.

## 12. Expériences avant et après

1. **Noyau contre suite complète.** Introduire 20 défauts volontaires (achat non livré, objet doublé, sauvegarde perdue, tuto bloqué, coup refusé…). Lancer les deux. Le noyau doit attraper tous les défauts graves ; sinon on l'agrandit.
2. **Charge du PC.** Les mêmes 30 bancs avec 6, 10 et 14 moteurs à la fois. Comparer durée totale et délais dépassés.
3. **Agent sans bancs communs.** Six tâches semblables, trois à l'ancienne, trois avec la nouvelle règle. Comparer durée, tokens, défauts vus à la fusion.
4. **Compaction à 400 000.** Deux jours. Compter tokens, relectures et oublis signalés par Cantin.
5. **Demande de Clément en fichier court.** Cinq demandes. Compter les allers-retours et les livraisons incomplètes.

Arrêt d'une expérience : un défaut d'argent, d'achat ou de sauvegarde manqué.

## 13. À conserver absolument

- L'oui explicite de Cantin avant toute PROD, et le passage humain sur achats et sauvegardes.
- Le serveur autoritaire et le contrat de noms avec son contrôleur.
- Les bancs sur le vrai code, avec attentes en dur, et les défauts volontaires sur les règles d'argent.
- Les verdicts séparés et « zéro vérification n'est pas un succès ».
- Un worktree par agent, les gardes Git, un seul chef qui fusionne.
- La liste courte de tests de Cantin.
- Les rôles de Clément et de Cantin, et la copie conforme de ses modules.

## 14. Les trois plans

**Plan A : gains immédiats, 1 à 2 jours [E]**
1. Règle : agent = son banc une fois ; chef = bancs communs par groupe.
2. Plus aucun agent sur les vieux bancs rouges. Un rouge hors noyau va aux archives, avec sa raison.
3. Limite de moteurs Luau (expérience 2) et appel direct du moteur.
4. Compaction à 400 000, `CLAUDE.md` court, retrait des deux modules.
5. Sauvegarde du dossier hors Git.

**Plan B : structure, une à deux semaines, entre deux mises à jour [E]**
1. Choisir le noyau, le regrouper sur un seul faux Roblox, le valider par l'expérience 1, archiver le reste.
2. Découper la liaison, fermer les vieilles demandes.
3. Alléger `Features.luau`, retirer les interrupteurs stables par petits lots.
4. Deux commandes : Studio à jour, publication préparée.
5. Sortir les médias du dépôt de code, nettoyer les worktrees.

**Plan C : en repartant de zéro**
- Cantin, Clément, un Claude chacun. Des agents seulement pour des travaux vraiment indépendants.
- Une page de règles, une page « où on en est », un fichier par demande. Rien d'autre à tenir à jour.
- 40 à 60 bancs au plus, moins de 10 minutes. Un banc ajouté au noyau oblige à se demander lequel sort.
- Un interrupteur naît avec sa date de retrait, exprimée en nombre de publications.
- Le DEV est la candidate, publiée par une commande, avec retour arrière noté.
- Le socle commun tient dans un petit dépôt, copié au départ d'un jeu.

## 15. Questions pour Cantin

1. **Archiver les bancs hors noyau, si l'expérience 1 réussit ?** Recommandé : oui. Rien n'est effacé, Git garde tout.
2. **Lancer le plan A maintenant ?** Recommandé : oui, dès que le chef a fini son lot en cours.
3. **Compaction du chef à 400 000 ?** Recommandé : essai de deux jours.
4. **Retirer les worktrees déjà fusionnés ?** Recommandé : oui, après contrôle des fichiers non commités.
5. **Découper la liaison ?** Recommandé : oui, après l'accord de Clément.

## 16. Limites

- Je n'ai pas pu regarder la vidéo : Instagram ne montre que les commentaires sans connexion. Je me suis appuyé sur la description de la demande.
- Les catégories de tâches viennent des titres ; les attentes sont classées d'après le texte des commandes.
- Les reçus donnent une durée, pas un temps de processeur. Mes chronométrages ont été faits sur un PC déjà chargé.
- Les modules lus ont été relevés sur 17 bancs, surtout courts : tendance, pas moyenne de tous les bancs.
- Les verdicts des 197 bancs rouges viennent des rapports d'agents ; je ne les ai pas rejugés.

**Sources** : [mémoire et `CLAUDE.md`](https://code.claude.com/docs/en/memory) · [cache dans Claude Code](https://code.claude.com/docs/en/prompt-caching) · [coûts](https://code.claude.com/docs/en/costs) · [agents](https://code.claude.com/docs/en/sub-agents) · [réglages](https://code.claude.com/docs/en/settings) · [worktrees](https://code.claude.com/docs/en/worktrees) · [tarifs du cache](https://platform.claude.com/docs/en/build-with-claude/prompt-caching) · [cache Nx](https://nx.dev/docs/concepts/how-caching-works) · [sélection de tests, Datadog](https://docs.datadoghq.com/tests/test_impact_analysis/) · [sélection de tests, Microsoft](https://learn.microsoft.com/en-us/vsts/build-release/test/test-impact-analysis) · [Luau hors Studio](https://devforum.roblox.com/t/run-roblox-code-without-studio-for-unit-and-other-testing/3215695). Dans le dépôt : `agents-rapport/bancs-rouges-2212.md`, `rouges-a` à `rouges-e-2312.md`, `tri-bancs.md`, `docs/claude/notes/2026-12-13_audit-skills-agents.md`, `2026-12-15_audit-copie-conforme.md`.

## 17. Plan A, posé le 25/12

| Point | État |
| --- | --- |
| Agent : son banc une fois ; chef : bancs communs par groupe | Écrit : `CLAUDE.md`, skills `bancs` et `lot-agents`, gabarit de brief |
| Plus d'agent sur les vieux bancs rouges, archivage | Écrit : skill `bancs`, `tools/ironix/bancs/ARCHIVES.md`. Aucun banc archivé pour l'instant |
| Limite de bancs | 8 à la fois au lieu de 14, mesuré le 25/12 PC libre (tableau dessous) : gardé |
| Appel direct du moteur Luau | Posé dans le lanceur, essayé sur 16 bancs verts et sur trois casses volontaires, toutes trois rouges |
| Compaction à 400 000, deux modules retirés | Posé dans les réglages de Claude sur ce PC |
| `CLAUDE.md` court | 200 lignes au lieu de 234, 27 800 octets au lieu de 38 400 |
| Dossier hors Git | Archive de 70 Mo dans `Documents/RoundStone-Sauvegardes`, copiée dans OneDrive (sha256 identique). Photo du 25/12 : elle ne suit pas les changements suivants |

Mesure de la limite (25/12, PC libre, Studio et Discord ouverts, mêmes 16 bancs tirés au sort, tous verts à chaque passe, dans cet ordre) :

| Bancs à la fois | Durée | Processeur moyen | Relevés à 95 % ou plus |
| --- | --- | --- | --- |
| 8 (1re passe, `a204` à 89 s contre 22 à 39 ensuite) | 91 s | 77 % | 36 % |
| 4 | 101 s | 48 % | 0 % |
| 14 | 75 s | 78 % | 58 % |
| 8 (2e passe) | 77 s | 71 % | 30 % |

À 14, chaque banc dure en moyenne 45 s au lieu de 29 : presque rien n'est gagné sur ce lot. Une seule passe à 4 et à 14, donc un écart de quelques secondes ne prouve rien ; sur une suite complète, 14 gagnerait au plus une douzaine de pour cent (estimation par le calcul, pas mesurée). Cantin joue sur le PC : 4 à la fois.

Casses volontaires, sur une copie jetable de `src` : récompense payée deux fois (`rarete2212`), erreur de syntaxe (`zoneslife`), module qui plante (`chancesvraies`) : trois rouges ; `pastilles`, non touché, et `zoneslife` sur une copie saine : verts. `lanceur/tests/rejouer.sh` : 31 cas sur 31.

Retour arrière : `git revert` du commit ; copies `.avant-plan-a` à côté du lanceur et de `jeton.sh` ; anciens réglages dans le dossier des sauvegardes.
