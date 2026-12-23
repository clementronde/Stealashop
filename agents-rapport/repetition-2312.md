# Répétition de fusion des six travaux gardés à part (23/12)

Statut : répétition faite dans le worktree `worktree-agent-afcb7ef1a8626248d` seulement. Rien n'est fusionné dans `integration-2212` ni `main`, rien n'est poussé, rien n'est écrit dans Studio, les branches d'origine n'ont pas bougé.

Base : `6fc735ac`. `integration-2212` a reçu `b65b9b72` pendant la répétition : un document seulement, même `src`.

## Résultat

**Les six se fusionnent, ensemble et chacune seule.** Seul fichier en conflit : `src/shared/Config/Features.luau`, et `fusion-lot.sh` le règle sans aide.

| Branche | Seule sur la base | Conflit et résolution | Bancs à inscrire | À faire avant d'allumer |
| --- | --- | --- | --- | --- |
| 1. Trois demandes de Clément, `a37423dd4e870e583` (`3bb600a0`) | Oui, sans conflit | Aucun | `boxcard`, `unlockv5` | **Rien à allumer : elle est active dès la fusion** (`BoxAnnounceCard` et `UnlockCardsV5` à true / true ; la caméra du crochetage n'a pas d'interrupteur). Le « oui » de Cantin vaut donc pour la prochaine publication |
| 2. Magasin vedette, `ac4d21f80b2e7d85c` (`69768575`) | Oui | `Features`, fin de table : les deux blocs gardés | `vedette` | `FeaturedStore` false / false. Oui de Cantin, puis DEV seul (argent) ; zone 3 à +72 % au plus |
| 3. Décompte du Nouvel An, `aa96df86664b6e40f` (`d6d01462`) | Oui | `Features`, fin de table : les deux blocs gardés | `decompte` | `CelebrationCountdown` false / false. Nom et titre validés, essai de 2 min au DEV (le titre s'écrit au profil), clé `Countdown_UnixTimes`, publication avant le 31/12 |
| 4. Quêtes élargies, `a536ba7220a3c08a1` (`eade77d6`) | Oui, sans conflit | Seule : aucun. Après 2, 3 ou 5 : `Features`, fin de table, les deux blocs gardés | `quetesplus`, `quetesplusmut` | `QuestsPlus` false / false. **Attendre les corrections en cours** (triche entre amis), puis choix du bonus (10 min codées, 5 conseillées), essai au DEV |
| 5. Prime sur le voleur, `a48411475eec705de` (`e962ff68`) | Oui | `Features`, fin de table : les deux blocs gardés | `prime`, `primemut` | `ThiefBounty` false / false. **Attendre les corrections en cours**, puis choix du plafond (10 primes par jour codées, 3 conseillées), essai à deux au DEV |
| 6. Quatre offres Robux, `a9890a93b7bb7f174` (`9a08b1d2`) | Oui, sans conflit | Aucun | `offresuncoup` | Dix interrupteurs, tous à false. Relecture profonde **avant la fusion** (achats et sauvegardes), carte de Clément, prix et limites, produits créés, un essai par achat |

Pourquoi garder les deux blocs : chaque branche ajoute le sien à la fin de la table, là où la base en a ajouté d'autres (zones 8 à 12, `MoneyFixes2212`). Aucune ligne n'est modifiée des deux côtés. Vérifié : le diff de `Features` après chaque fusion seule est exactement celui de la branche, et l'ensemble n'a que des lignes ajoutées.

## Dépendances

- **Aucune branche n'en demande une autre.** Les 30 enchaînements de deux branches ont été essayés : jamais d'autre conflit que `Features`.
- **Quêtes et prime** : seule rencontre qui casse quelque chose, et c'est le banc. `QuestService` écoute aussi les coups de batte (même éteint), et `prime` comptait les écouteurs avec un nombre fixe : 4 échecs sur 132. Le jeu n'est pas en cause. Corrigé par `2fb80b67` (banc seulement) : 132 et 0 échec sur l'ensemble et avec la prime seule ; les mutants `ordre`, `deuxfois` et `coupe` restent rouges.
- **Vedette et carte des caisses rares** : pas de mélange, lu dans le code. L'annonce du magasin vedette porte une icône de caisse, mais son texte ne correspond à aucun des modèles de la carte : elle reste dans le bandeau. À l'aube, une caisse rare et la vedette peuvent donc passer l'une après l'autre dans deux présentations différentes. Ce choix visuel revient à Clément.
- **Quêtes et offres** : une vitrine cassée d'un coup compte pour les quêtes « vitrine », et un vol Quick Grab pour la quête de vol. Lu dans le code, pas joué ensemble allumés.
- **Prime et quêtes** : la prime passe par `Prize/Grant`, que la quête « gagner de l'argent » ignore. Elle n'est donc pas comptée deux fois.
- **Profil** : trois champs facultatifs distincts (`Quests.Plus`, `BountyDay`, `Monetization.PaidUses`), sans collision.

## Vérifications

| Contrôle | Résultat |
| --- | --- |
| Typecheck, base contre ensemble | 28 / 1 des deux côtés, aucune différence, 0 require inconnu |
| Typecheck de chaque fusion seule | 28 / 1 pour les six |
| Bancs propres, ensemble | `boxcard` 182, `unlockv5` 211, `vedette` 316, `decompte` 96, `quetesplus` 162, `prime` 132 (après la correction du banc), `offresuncoup` 236 : 0 échec |
| Bancs propres, chaque fusion seule | Mêmes nombres, 0 échec (`vedette` 314 : son total varie selon les tirages) |
| 15 voisins par le lanceur | **15 SUCCES, « Validation : OUI »**, arbre `src` `9d7afbc9a0c6`, dossier `.lancements-bancs/20261223-034416-b693f114` |

Voisins : grandeannonce, fileannonces, panneaux1612, v29selection, l953casse, achats1312, bouclierachat, revenge2212, pvp2112, streakdef, lockfor, vitrine2112, nuitmaison, adminabuse, publicationpaires.

Limites :
- les bancs propres ont été lancés directement, donc sans reçu, car ils ne sont pas inscrits dans le lanceur ;
- `quetesplusmut`, `primemut` et les mutants de `vedette` n'ont pas été relancés en entier ;
- aucun essai avec plusieurs fonctions allumées ensemble, aucun Play ;
- la présence dans la place des écrans de Clément (branche 1) n'a pas été contrôlée.

**Ces résultats valent pour les commits du tableau.** Si une branche avance (les corrections des quêtes et de la prime sont en cours), refaire sa fusion, son banc propre et le typecheck.

## Recette commune

Dans le dépôt de fusion, sur `integration-2212`, arbre propre :

```
git log --oneline -1 <branche>          # comparer au commit du tableau
git merge --no-ff --no-commit <branche>
bash .claude/skills/lot-agents/fusion-lot.sh
git rev-parse --short=12 HEAD:src       # comparer à l'empreinte ci-dessous
```

- « Automatic merge failed » sur `Features` est attendu pour 2, 3 et 5, et pour 4 après l'une d'elles : `fusion-lot.sh` le règle et commit. S'il s'arrête, lire son message et ne pas forcer.
- L'empreinte n'est valable que pour une branche fusionnée seule sur un `src` inchangé depuis `6fc735ac`. Les six dans l'ordre : `9d7afbc9a0c6`.
- Inscrire les bancs juste après la fusion : lignes à ajouter à la fin de `BANCS=(` dans `run-all-bancs.finale.sh`, puis `bancs.sh planifier <ids>`.
- Allumer au DEV (garde les fins de ligne CRLF) : `perl -pi -e 's/^(\t<Nom>Dev = )false/${1}true/' src/shared/Config/Features.luau`, puis un commit.
- Revenir en arrière : `git revert -m 1 <commit de fusion>`.

## Recette par branche

### 1. Trois demandes de Clément · empreinte `c7643456e79a`

1. `git merge --no-ff --no-commit worktree-agent-a37423dd4e870e583`, puis `fusion-lot.sh`.
2. Lanceur :
   ```
   	"boxcard:$REPO/tools/ironix/bancs/boxcard-banc/run.sh:$REPO" # 23/12 (L-1013) : carte des caisses rares
   	"unlockv5:$REPO/tools/ironix/bancs/unlockv5-banc/run.sh:$REPO" # 23/12 (L-1014) : cartes Unlocked v5
   ```
3. Bancs : boxcard, unlockv5, v29selection, l953casse, grandeannonce, fileannonces, panneaux1612.
4. Une demande refusée : `BoxAnnounceCard` ou `UnlockCardsV5` et leur `…Dev` à false. Pour la caméra : `git revert f9847dde`.

### 2. Magasin vedette · empreinte `7e2fe585cd3f`

1. `git merge --no-ff --no-commit worktree-agent-ac4d21f80b2e7d85c`, puis `fusion-lot.sh` (conflit attendu).
2. Lanceur : `"vedette:$REPO/tools/ironix/bancs/vedette-banc/run.sh:$REPO"`
3. Bancs : vedette, nuitmaison, nuitnettoie, fileannonces.
4. Réserve, section B : une ligne. Allumer : `FeaturedStoreDev`. Zone 3 : `BoxesByZone` dans `Config/FeaturedStore`.

### 3. Décompte du Nouvel An · empreinte `e5a03379a318`

1. `git merge --no-ff --no-commit worktree-agent-aa96df86664b6e40f`, puis `fusion-lot.sh` (conflit attendu).
2. Lanceur : `"decompte:$REPO/tools/ironix/bancs/decompte-banc/run.sh:$REPO"`
3. Bancs : decompte, adminabuse, l797, l804.
4. Réserve, section B : une ligne, périmée après le 31/12. Allumer : `CelebrationCountdownDev`, puis `CelebrationCountdown` une fois l'essai passé. Mode d'emploi : `agents-rapport/idee-decompte-2312.md`.

### 4. Quêtes élargies · empreinte `d7a2a96cf472`

1. Attendre la fin des corrections, puis `git merge --no-ff --no-commit worktree-agent-a536ba7220a3c08a1` et `fusion-lot.sh`.
2. Lanceur :
   ```
   	"quetesplus:$REPO/tools/ironix/bancs/quetesplus-banc/run.sh:$REPO"
   	"quetesplusmut:$REPO/tools/ironix/bancs/quetesplus-banc/mutants.sh:$REPO"
   ```
   Les mutants prennent plus de 10 min : `F104_DELAI=1800`.
3. Bancs : quetesplus, a266 (2 échecs anciens d'après le rapport de la branche), et `prime` si elle est déjà fusionnée.
4. Réserve, section B : une ligne. Bonus à 5 min : `Bonus = { Kind = "Cash", Minutes = 10 }` dans `Config/Quests`, à passer à 5 avec les attentes du banc. Allumer : `QuestsPlusDev`.

### 5. Prime sur le voleur · empreinte `7b1954742250`

1. Attendre la fin des corrections, puis `git merge --no-ff --no-commit worktree-agent-a48411475eec705de` et `fusion-lot.sh` (conflit attendu).
2. **Correction du banc, dans tous les cas** (juste aussi sans les quêtes) : `git cherry-pick 2fb80b67`. En cas de conflit avec les corrections en cours, trois lignes à refaire dans `prime-banc/tests.profil.luau` : `QUESTS` vaut 1 si `QuestService` écoute les coups, puis `+ QUESTS` au nombre d'écouteurs, et `BAT_HIT[2 + QUESTS]`.
3. Lanceur :
   ```
   	"prime:$REPO/tools/ironix/bancs/prime-banc/run.sh:$REPO" # 23/12 (idée 3 du 22/12, Features.ThiefBounty, éteinte) : prime sur le voleur en série
   	"primemut:$REPO/tools/ironix/bancs/prime-banc/mutants.sh:$REPO" # 23/12 : 21 mutants du banc prime
   ```
4. Bancs : prime, streakdef, pvp2112.
5. Réserve, section B : une ligne. Plafond à 3 par jour : `MaxPairsPerDay` dans `Config/Bounty`, avec les attentes du banc. Allumer : `ThiefBountyDev`.

### 6. Quatre offres Robux · empreinte `28a15cb2ffe0`

1. D'abord `relecteur-profond` sur `9cae4bd3..9a08b1d2`.
2. `git merge --no-ff --no-commit worktree-agent-a9890a93b7bb7f174`, puis `fusion-lot.sh`.
3. Lanceur : `"offresuncoup:$REPO/tools/ironix/bancs/offresuncoup-banc/run.sh:$REPO"`
4. Bancs : offresuncoup, achats1312, bouclierachat, revenge2212, lockfor, vitrine2112, pvp2112.
5. Réserve, section B : une ligne. Rien à allumer pour l'instant : les limites conseillées (une fois par boutique, une zone au-dessus au plus, un seul Lock à la fois) ne sont pas codées.
