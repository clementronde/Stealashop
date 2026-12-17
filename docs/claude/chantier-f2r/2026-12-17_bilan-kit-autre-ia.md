# Chantier F2R : bilan du kit de l'autre IA (« RoundStone-UI-v26 », 17/12)

Branche isolée `chantier-f2r/kit-1712`, partie de `origin/main` `65199e36` ; worktree `C:\StealAShop-chantier-f2r`.

**Non touchés** : boutique v7, DEV de référence, publication, PROD, animations, Studio. Une seule lecture de la PROD en Edit, sans écriture : la structure de la liste v7.

Les fichiers de Clément (`tools/clement/figma2roblox/f2r_plan.py`, `f2r_convert.py`) sont modifiés **sur cette branche seulement**. **Pas de fusion sur `main` sans l'accord de Clément.**

## 1. Le kit relu et rejoué

Les essais du kit (`essais.py`, `grille_test.lua`) ont été rejoués sur une copie de l'archive du 17/12. Résultats reproduits :

| Constat du kit | Reproduit | Retenu |
| --- | --- | --- |
| L'ancien comparateur garde un seul nœud par chemin : un des 169 `Tile` du motif décalé de 100 px → « 0 écart » | **Oui** | Oui : comparateur repris (§ 3) |
| 26 ombres `F2R_Shadow_Preview_*` restent après `--drop-previews` (12 boosts, 6 cash, 5 speed, 3 passes) | **Oui** (recompté) | Oui : même correction que `ombres.patch` (§ 2) |
| `BuyButton1` à `3` de la caisse générés en `Frame` (règle : nom qui finit par « Button ») | **Oui** (`f2r_plan.py:564`) | Oui, autrement (§ 2) |
| `GrilleBoosts.luau` : hauteur de grille selon le nombre de cartes | Calcul juste (15 scénarios) | **Non tel quel** : adapté (§ 4) |

## 2. Corrections du convertisseur (branche ; aucune autre interface touchée)

1. **Ombres des aperçus** : `--drop-previews` retire aussi `F2R_Shadow_Preview_*` (`f2r_convert.py`, même changement que `ombres.patch`, qui s'applique aussi sur `main`).
   - Seules la boutique et l'admin utilisent `--drop-previews`, et l'admin n'a aucune ombre d'aperçu.
   - Les anciennes poses restent compatibles : `boutique_v26_layouts.luau` point 3b ne trouvera simplement plus rien à retirer.
2. **Boutons numérotés** : un nom qui finit par « Button » suivi d'un numéro est un bouton (`f2r_plan.py`, `re.search(r"Button\d*$")`).
   - Relevé de tous les scripts `tools/clement/f2r_ui*.luau` : seuls `BuyButton1` à `3` de la boutique sont concernés.
   - Préféré à `classes-boutique.json` du kit, qui obligeait à passer une table propre à la boutique à chaque conversion et dupliquait la table commune. La correction est durable sans geste de Clément.
3. **Listes qui se referment** : option `--listes <json>`, facultative. Sans elle, la sortie est inchangée.
   - Elle produit **la structure de la boutique v7 de la PROD** :
     - `Content` en `UIListLayout` avec un rapport fixe ;
     - des blocs à rapport fixe, `Crate` et `Featured` enveloppés `{ Shadow, Card }` ;
     - des marges `F2R_Spacer_*` ;
     - `Panel` sorti du flux, posé dans le canevas à rapport fixe ;
     - des grilles en `UIGridLayout`, mesurées sur les aperçus `Preview_n`, avec les modèles enveloppés `{ Shadow, Card }`.
   - Le `RobuxShopController` actuel sait déjà ajuster cette structure (`fitGrid`, `fitContent`, prouvés sur elle par le banc a208) : **aucun nouveau code de jeu**.
   - Réglage d'exemple : `docs/claude/chantier-f2r/listes-boutique.json`.

**Non-régression** :
- Daily 844 et 667, régénérés avec le convertisseur de `main` puis celui de la branche, sans fit, en fenêtre, avec `--drop-previews --canvas-parent` et en bandeau : **5 sorties identiques à l'octet près** (hors nom du fichier de sortie).
- Le Daily est la seule production dont les entrées sont dans le dépôt : les autres écrans ne peuvent pas être régénérés ici (rapport du 17/12, § 2).

## 3. Comparateur (`tools/ironix/f2r/comparaison/`)

**`compare_boites.py`** : celui du kit (identifiants `F2R` pour les homonymes, relevé borné et compté, codes 0, 1 et 2), avec des corrections.

- **Erreur du kit corrigée** : il refusait toute carte dont la racine est cachée (« référence masquée »). Or un `Template` est toujours caché, et c'est **la seule référence qui partage les identifiants d'un clone du jeu**. Avec le kit, aucune carte du jeu n'était comparable.
  - La visibilité se compare maintenant **à l'intérieur de la carte**.
  - Le banc le vérifie : un clone et son `Template` donnent 0 écart.
- **Ajout `--apparier-ordre`**, sur demande : un aperçu de Clément (`Preview_2`, Long Lock) contre un clone du jeu (identifiants différents) est apparié dans l'ordre du relevé, et le rapport le dit. Sans l'option, le résultat reste **INCOMPLET**.
  - Avec l'option, l'icône de Long Lock déplacée (uniformisation, rapport du 17/12, § B.1 n° 3) est repérée.
- Contrôlés :
  - éléments manquants ou en plus ;
  - classe ;
  - visibilité locale et visibilité dans la carte ;
  - texte coupé (`TextFits`) ;
  - géométrie (2 % de la largeur de carte) ;
  - rapport de la carte ;
  - image (entre deux relevés Studio).
- INCOMPLET :
  - carte absente ou ambiguë ;
  - relevé tronqué ou mal compté ;
  - homonymes sans identifiants uniques et concordants ;
  - visibilité d'ancêtres homonymes non décidable.

**`releve_boites_f2r.luau`** : celui du kit (étape et écran choisis avant, aucune bascule silencieuse, écran éteint refusé), qui en plus **renvoie** le bloc par `execute_luau` (la console coupe les longues sorties). Option `CARD` pour relever un seul composant.

**`spec_boxes.py`** (étape B) : inchangé. C'est une estimation : canevas, contraintes de taille et ancrages sous contrainte sont approchés.

**Banc** `tools/ironix/f2r/bancs/comparaison/banc_comparaison.py` : **15 vérifications, 0 échec**. Il couvre les essais du kit et les cas réels du jeu (clone contre `Template` caché, aperçu contre clone).
- **Mutant** (un seul nœud par chemin, l'ancien défaut) : **2 échecs**, dont le `Tile` décalé redevenu invisible.

## 4. Listes dynamiques : `GrilleBoosts.luau` adapté, pas repris

`GrilleBoosts.luau` recalcule en pixels (Offset) la hauteur d'une grille à une colonne d'après sa largeur. Je ne l'ai pas repris tel quel :
- il **double** un calcul que le contrôleur fait déjà (`fitGrid`, `RobuxShopController.luau:1790`, en Scale, indépendant de la largeur, donc sans écouteur de taille ni question d'`UIScale`). Deux responsables du même calcul, c'est ce que le kit lui-même déconseille (« un seul responsable ») ;
- `fitGrid` ne s'appliquait pas à la v26 **faute de structure** (section sans rapport, `Content` sans layout), pas faute de calcul. C'est donc la structure qu'il fallait corriger, à la source : le convertisseur (§ 2.3) ;
- ses constantes sont un peu fausses : écart de **10,7** px au lieu de **10,1** mesuré sur les aperçus (12 cartes : 1321 px au lieu de 1313,5). Elles sont figées sur l'archive, alors que notre calcul les lit sur la maquette à chaque conversion.

**Banc** `tools/ironix/f2r/bancs/listes/banc_listes.py` : **30 vérifications, 0 échec**. Il prend la vraie géométrie v26, la convertit avec le vrai convertisseur et `--listes`, puis contrôle :
- la structure ;
- la hauteur de la grille BOOSTS pour **0, 1, 6, 7, 12, puis 12 → 6 → 0 → 7** cartes ;
- la hauteur de `Content` qui suit ;
- le **Starter Pack caché** (la liste perd exactement carte + un écart, aucun trou) puis revenu (même hauteur).

L'attendu est tiré des aperçus de la maquette, jamais de la sortie.
- **Mutants** : écart vertical mal calculé → 6 échecs ; ombre non enveloppée → 3 échecs.
- **Limite** : le banc applique une copie Python de `fitGrid` et `fitContent`. Le vrai code Luau de ces fonctions est prouvé sur cette structure par le banc a208. **Le moteur de mise en page de Roblox reste à voir dans le LAB.**

## 5. Erreurs ou limites du kit

1. Comparateur : référence `Template` refusée (« référence masquée ») : aucune carte du jeu comparable (§ 3).
2. `essais.py` échoue sous Windows : le sous-processus écrit en cp1252, alors que `-I` ignore `PYTHONUTF8`. Rejoué avec `-X utf8`.
3. `classes-boutique.json` : correction à ne pas oublier à chaque conversion, et copie de la table commune qui divergera (§ 2.2).
4. `GrilleBoosts.luau` : second responsable du calcul de hauteur, en Offset, avec des constantes figées et un écart de 10,7 px au lieu de 10,1 (§ 4).
5. `ombres.patch` : numéros de ligne décalés (894 au lieu de 897), sans conséquence : `git apply --check` passe.
6. `LIRE.md` dit les deux constructeurs touchés par les `BuyButton` en `Frame` : exact (`_v9` et `_v9_code`). Les autres écrans n'ont aucun bouton numéroté.

## 6. Reste à voir dans le LAB (avec l'accord de Clément ; jamais le DEV de référence)

1. Conversion de la **vraie maquette validée** (questions 1 à 4 de Cantin à Clément) avec `--listes`, puis pose dans le LAB.
2. Mise en page réelle :
   - `Content` qui se referme quand le Starter Pack ou la caisse disparaissent ;
   - grille BOOSTS à 0, 1, 6, 7 cartes ;
   - défilement jusqu'à la dernière carte ;
   - `Panel` à rapport fixe (motif coupé si la liste raccourcit, absent sous la liste si elle s'allonge : à juger par Clément) ;
   - écart unique de 13,9 px entre blocs (la maquette varie de 12,9 à 15,6 px : à juger par Clément).
3. **Gamepasses en 2 colonnes** : avec `UIGridLayout`, une 5e carte se pose à gauche de la dernière rangée, pas au centre comme dans la v26. **Question à Clément**. Sinon, `fitGrid` doit apprendre les `UIListLayout` à retour à la ligne (code de jeu, derrière un interrupteur).
4. `BuyButton1` à `3` en `TextButton` : survol et appui (`Motion.Activated`), une seule demande par clic, bon produit (×1, ×3, ×10), **sans paiement réel**.
5. Relevés D et E avec `releve_boites_f2r.luau`, comparaison par composant (`compare_boites.py`), sur PC et téléphone, aux mêmes états.
6. Validation visuelle de Clément.

## 7. Conversion hybride

Gardée comme **seconde étape du pilote**. Elle commence après la structure, et après réception de la vraie maquette validée par Clément.
- On commence par **une seule** composition représentative : la carte de gamepass « Long Lock », fond seul en plaque, sans prix ni libellé dynamique.
- On la compare à la version native, au même état, sur téléphone et PC (fidélité, instances, mémoire, poids des images, temps de production).

## 8. Outillage installé (accord de Cantin, 17/12)

Environnement Python dédié **`C:\Users\ironi\outils\f2r-venv`** (hors dépôt), avec `numpy` 2.5.5 et Pillow 13.0.0, nécessaires au convertisseur (mesure des textes) et au rendu. Le Python du système n'est pas modifié.
- Lancer : `C:\Users\ironi\outils\f2r-venv\Scripts\python.exe -I -X utf8 f2r_convert.py …`.
- Les bancs du chantier n'en ont pas besoin (bibliothèque standard).

## 9. Suite (Cantin, 17/12 soir)

Corrections de la branche et réemploi de `fitGrid` validés par Cantin. Appariement : clé de l'offre, variante, identifiants F2R ; l'ordre seulement sur demande explicite. 5e carte de gamepass : Cantin préfère le centrage, Clément décide, non bloquant. Pilote visuel dans le LAB après l'accord de Clément et la vraie maquette : protocole `pilote-lab-longlock-boosts.md`, demande à Clément en liaison L-961.
