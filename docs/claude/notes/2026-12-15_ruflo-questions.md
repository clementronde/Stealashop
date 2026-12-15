# Banc d'essai Ruflo (mémoire seule) : 6 questions à réponse connue

Corpus : copies dans `corpus/` (mémoire 57 fichiers, notes 104, passation, liaison, 3 854 messages de commits) ; rien du vrai dépôt n'est touché.
Notation par question : bonne réponse dans les 3 premiers résultats (oui / non), nombre d'étapes (commandes), texte lu (caractères).

| # | Question (posée telle quelle) | Bonne réponse (source) |
|---|---|---|
| Q1 | Pourquoi le vigile oscillait quand il serrait le joueur de près ? | Le point visé (position estimée du voleur) pivotait de 60° et plus au moindre écart ; corrigé par le lissage de la visée, ChaseCloseSmooth (commit 63057d10, 08/12) |
| Q2 | D'où venait le voile noir resté à l'écran après un colis des récompenses ? | HudMask rallumait UI_Veil éteint pendant le masque ; correctif VeilMaskFix (commit 30241f12, T-814) |
| Q3 | Qu'a décidé Cantin pour la V1 candidate ? | Supprimée le 14/12 (« ne sert plus à rien ») ; DEV normal gardé ; plus tard une place « comme la PROD » (mémoire feedback-v1-candidate-dev) |
| Q4 | Pourquoi ne peut-on plus ajouter de local en tête de StoreHeistService ? | Fichier à la limite des 200 registres locaux de Luau (passation, pièges du 14/12) |
| Q5 | Quels sont les prix du Server Luck dans le DEV ? | 19 / 49 / 99 R$ (passation 15/12) |
| Q6 | Pourquoi ne jamais rebase avant un push ? | 11/12 : rebase raté + push = fusion partielle sur main ; merge origin/main à la place (mémoire feedback-pas-de-rebase-avant-push) |

## Méthode actuelle (git log / grep sur le corpus, 15/12)

| # | Commande | Trouvé dans les 3 premiers | Étapes | Caractères lus |
|---|---|---|---|---|
| Q1 | `grep -lis oscill commits/*` | oui (63057d10 en 1er) | 1 | 39 (+ lecture du commit) |
| Q2 | `grep -lis "voile noir" commits/*` | oui (30241f12 en 1er) | 1 | 39 (+ lecture du commit) |
| Q3 | `grep -ris "V1 candidate.*supprim" memoire/` | oui | 1 | 969 |
| Q4 | `grep -ris "200 registres" memoire/ notes/ passation` | oui (3e ligne) | 1 | 1 084 |
| Q5 | `grep -ris "Server Luck DEV" passation memoire/` | oui | 1 | 79 |
| Q6 | `grep -ris rebase memoire/` | oui | 1 | 1 002 |

Biais : les mots cherchés étaient connus d'avance. Le vrai test de Ruflo est la question posée avec d'autres mots que ceux du texte.
