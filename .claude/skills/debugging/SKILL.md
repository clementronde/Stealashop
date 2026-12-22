---
name: debugging
description: À utiliser pour un bug de Steal a Shop dont la cause n'est pas évidente, dès la 2e tentative sur un même problème, pour diagnostiquer un retour de joueur ou de testeur, ou quand le jeu fait autre chose que ce que dit le code.
---

# Débogage (méthode validée par Cantin)

## Quand ne pas s'en servir

- La cause se lit tout de suite (faute de frappe, nom du contrat, valeur de `Config`) : corriger, banc, fini.
- Un réglage de ressenti sans défaut (« trop lent », « trop dur ») : c'est une valeur de jeu, question à Cantin.
- Une liste « Points à tester » : la méthode de test est dans le skill `retours-testeurs` ; ce skill ne sert qu'au diagnostic d'un point reproduit.

## Pièges

- `execute_luau` a sa propre copie des modules : pour toucher les vrais services, créer un `Script` à l'exécution côté serveur (il disparaît au Stop). Après une modification de `src/`, relancer le Play.
- Jamais de `require` de Net depuis la barre serveur pendant un Play : cela recrée `Remotes` et coupe les services. Un attribut posé côté Client ne va pas au serveur.
- PC verrouillé ou Studio réduit : 0 image par seconde, ProximityPrompts morts, `screen_capture` en échec ; seule la logique se teste (compter les `RenderStepped` côté Client).
- Un Play ou un Team Test déjà ouvert (mode Play dans `list_roblox_studios`) : n'y rien faire, attendre ou s'arrêter et le dire (incident a423).
- Deux systèmes justes seuls mais faux ensemble : un correctif de plus aggrave ; chercher d'abord à retirer une couche (revue de complexité).

## L'essentiel

- Pas de correctif sans cause trouvée. Une hypothèse réfutée ne part pas sur `main`.
- **Trois tentatives ratées sur le même problème, même comprises : stop.** On réévalue, on propose à Cantin.
- Ce que le faux Roblox des bancs ne voit pas (physique, réseau, rendu) : une ligne T- seulement si le risque relève d'une catégorie obligatoire (`docs/claude/organisation/2026-12-17_tests-humains-reduits.md`), sinon une question directe à Cantin (ressenti) ou à Clément (rendu) dans la conversation ; le Play de Cantin juge le ressenti, Clément le visuel et les animations.

## La méthode en 8 étapes

1. **Le symptôme exact.** Les mots de la personne, le moment, et **qui le voit** : le serveur, le client du joueur, les autres joueurs. Le jeu (DEV, TEST, PROD) et sa version publiée, le profil (admin, Speed géante), les interrupteurs allumés.
2. **Reproduire.** Lecture du code et de la place par MCP, logs existants, banc. Un Play seulement à la demande : c'est Cantin qui joue.
3. **Un banc qui échoue sur ce symptôme**, quand c'est de la logique : les vrais modules dans le faux Roblox, du côté où le symptôme se voit. Le lancer une fois et garder la sortie rouge.
4. **Les causes possibles.** D'abord `git log -i --grep=<mot du symptôme>` : un bug déjà vu y a sa cause, ses fausses pistes et son banc (section « Le commit »). Puis `git log` du système (correctifs récents), notes d'enquête de `docs/claude/notes/`, couches et interrupteurs qui touchent le même moment.
5. **Jusqu'à 3 hypothèses classées**, chacune avec sa prédiction : « si X est la cause, couper Y fait disparaître le symptôme ».
6. **Les preuves.** Réduire la repro : retirer les conditions anormales, couper les interrupteurs un à un (passe coupée du banc ; `/feature X off` pour un interrupteur de `LiveFeatures.Hot`). Des logs balisés `[TAG]` seulement s'ils départagent deux hypothèses : côté du symptôme, limités à la décision en cause, retirés ou coupés à la fin.
7. **Corriger la cause profonde.** Une modification à la fois, derrière un interrupteur (coupé = comme avant). Avant d'ajouter un interrupteur ou un paramètre, se demander si en **retirer** un règle le bug.
8. **Vérifier.** Le banc de l'étape 3 passe du rouge au vert ; les bancs des systèmes voisins restent verts ; le reste (ce qui est déjà vérifié et comment) va dans le compte rendu : une ligne T- seulement si le risque relève d'une catégorie obligatoire (`docs/claude/organisation/2026-12-17_tests-humains-reduits.md`), sinon une question directe à Cantin (ressenti) ou à Clément (rendu) dans la conversation.

## Visuel, animations, poursuites, bugs qui se reproduisent mal

- Un Play de Cantin, sa vidéo ou une observation dans Studio valent mieux qu'un banc artificiel.
- Un banc qui scripte le moteur (ragdoll, projection, réseau) prouve le mécanisme, pas le symptôme vu : le dire dans le commit et dans le compte rendu.
- Test complexe : préparer un parcours court et des logs temporaires limités à la décision en cause ; Cantin joue ; lire la sortie au mot « fini » et répondre écart par écart. Un test de ressenti se joue sans logs.
- Image ou animation : les tests vont à Clément.

## Règle des trois tentatives

- Compter les tentatives par problème, comprises ou non.
- Au 3e essai raté : s'arrêter. Réévaluer l'approche et l'architecture : les hypothèses, le rôle de chaque système, les couches qui se contredisent.
- Proposer à Cantin, en court : ce qui a été tenté, ce qui a été vu, trois options (correctif local, couche à retirer, loi plus simple). Pas de 4e essai sans son choix.
- Un agent rend BLOQUÉ ; le chef suit l'escalade du skill `lot-agents`.

## Revue de complexité

Quand plusieurs correctifs **réussis** s'accumulent sur un même système (exemple : 55 interrupteurs `Chase`, `Guard`, `Catch` pour la poursuite au 22/12, `GuardService.luau` passé de 5 224 à 8 585 lignes depuis le 29/11).

Mesurer : `git log` du système sur 7 jours, interrupteurs par préfixe dans `Config/Features`, taille des fichiers. Puis chercher :

- responsabilités qui se chevauchent ;
- fonctions qui se contredisent (deux systèmes justes seuls, faux ensemble) ;
- paramètres inutiles, anciens comportements gardés ;
- correctifs empilés sur le même moment ;
- calculs dupliqués ;
- interrupteurs obsolètes ;
- simplifications possibles.

La revue ne bloque rien et ne lance aucune refonte sans l'accord de Cantin : elle finit par une note à Cantin avec les options.

## Le commit

Il nomme le symptôme avec les mots de la personne (pour le retrouver par `--grep`), l'hypothèse confirmée, les hypothèses écartées, le banc qui empêche le retour, l'interrupteur, et le sort des logs (retirés ou gardés derrière un attribut).

Exemple rejoué pas à pas : [references/exemple-vigile-teleportation.md](references/exemple-vigile-teleportation.md).
