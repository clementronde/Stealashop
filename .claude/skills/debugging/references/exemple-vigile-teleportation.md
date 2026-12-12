# Exemple : le vigile qui « se téléporte » à la capture (07/12 au 11/12)

Sources : `docs/claude/notes/2026-12-10_poursuite-bugs.md`, `docs/claude/notes/2026-12-11_vigile-teleportation.md`, commits cités. Ce qui est vérifié vient de git et des notes ; ce qui est supposé est marqué.

## Ce qui s'est passé

| Date | Commit | Fait |
|---|---|---|
| 27/11 | `349cff39` | Ragdoll à la capture ; depuis le 03/12, le joueur est projeté de 45 à 100 studs. |
| 07/12 | `bd4db932` | Interception à courte distance : le « fantôme » client du vigile est tenu 1,5 s à la capture, écrit pour un joueur immobile. |
| 10/12 | `37349301` | Vidéo de Cantin, journaux **serveur**, 36 interrupteurs allumés, profil à Speed géante. Saut attribué au vrai vigile ; correctif `ChaseResumeCalm` et deux autres. |
| 10/12 soir | `f57e9c77` | « Cause du bond non prouvée » : le relevé serveur est normal. L'hypothèse est réfutée, mais le correctif est déjà fusionné. |
| 11/12 | note du jour | Cantin, encore : « il se téléporte quand il m'attrape ». Cause trouvée côté **client** (`GuardViewController.stepClose`) : le fantôme tenu suit le joueur projeté, puis 30 à 75 studs d'écart fondent en 0,35 s. Deux systèmes justes seuls se contredisent. |
| 11/12 | `ca89afb9` | `ChaseCatchHoldFix` (45e interrupteur de la poursuite) et banc `vigietp` : coupé, il reproduit le saut. T-724 reste à jouer par Cantin. |

## Ce que la méthode aurait changé

- **Étape 1, qui le voit.** Le saut est vu par le client du joueur poursuivi. Des journaux serveur ne pouvaient pas rougir sur ce symptôme. La question « qui le voit, où est-il dessiné ? » menait à `GuardViewController` le 10/12, un jour plus tôt (supposé : les plaintes du 10/12 et du 11/12 décrivent le même saut).
- **Étape 6, réduire.** 36 couches et une Speed anormale dans le Play du 10/12. Couper `ChaseCloseInterceptDev` (passe coupée du banc) était presque gratuit et aurait été le premier pas, pas une preuve après coup.
- **L'essentiel, hypothèse réfutée.** Le relevé serveur normal réfutait l'hypothèse du 10/12 : son correctif ne serait pas parti sur `main` (supposé : `ChaseResumeCalm` peut être utile pour autre chose).
- **Étape 7, retirer avant d'ajouter.** La note du 11/12 proposait aussi une variante plus franche : ne pas tenir le fantôme quand le joueur est projeté. La question « retirer règle-t-il le bug ? » la mettait en tête.
- **Étape 8 et mock drift.** Le banc `vigietp` scripte la projection (80 studs en 0,4 s) : il prouve le mécanisme, pas le saut vu par Cantin. La cause « propriétaire réseau en ligne » n'a aucun point d'accroche hors Studio : c'est la ligne T-724, à dire comme telle.

## Ce que la revue de complexité aurait vu

Interrupteurs `…Dev` de la poursuite (`Chase`, `Guard`, `Catch`) : 6 le 29/11, 16 le 05/12, 34 le 08/12, 40 le 10/12, 44 le 12/12. La distance de poursuite a été retouchée au moins six fois. Chaque correctif était compris, donc l'ancienne règle des 3 essais (échecs incompris) ne s'est jamais déclenchée. Avec la règle « trois tentatives, même comprises » et la revue, on s'arrêtait vers le 08/12 pour proposer à Cantin une loi plus simple, une couche à la fois.
