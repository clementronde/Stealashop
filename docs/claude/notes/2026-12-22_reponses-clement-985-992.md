# Réponses à Clément : L-985 (caisse à 5 objets) et L-992 (dix colis sur trois marches)

Étude du 22/12 (lot H), lecture seule : aucun code de jeu changé, rien posé dans Studio, aucun Play.
Lignes relevées au commit `a51521b2` ; mesures de la place DEV lues en Edit. « À voir en jeu » = non prouvé ici.

## L-985 : la caisse exclusive passe de 6 à 5 objets

### Réponse courte

- **Gramophone Légendaire : ×25 sur le $/s de tous ceux qui en ont déjà un**, tout de suite, sans rien convertir.
- La fusée déjà possédée reste entière (exposée, vendable, volable, même $/s). Elle ne sort plus d'aucune caisse.
- 60 / 25 / 10 / 4 / 1 garde exactement les totaux par rareté, avec ou sans bonus de chance.
- Tout doit partir dans la même version : liste plus bas.

### Le $/s des gramophones

Le revenu n'est jamais enregistré : il est recalculé depuis la rareté de `Config/Items` (`DisplayService.luau:796`,
`Formulas.luau:72-96`). Règle : revenu de la rareté (`Economy.luau:223`) × 10 par zone, la caisse comptant pour la zone 5,5
(`Economy.luau:225`), table 2 allumée partout (`Features.EconomyBT`).

| Un Golden Gramophone de base (sans poids ni mutation) | Épique (aujourd'hui) | Légendaire |
| --- | --- | --- |
| $/s | environ 494 M | environ 12,35 Md |
| Prix au rachat (120 s de revenu, `Pawn.luau:14`) | environ 59 Md | environ 1,48 T |

- Poids, mutation, renaissance et aura multiplient par-dessus : le rapport reste ×25.
- C'est le revenu actuel de la fusée. Un objet Légendaire de zone 5 fait 3,9 Md, de zone 6 39 Md : l'ordre reste cohérent.
- Hors ligne : la première absence après la sortie est payée à l'ancien revenu (photo `Offline.Income`), les suivantes au neuf.
- C'est un cadeau aux possesseurs, jamais une perte. L'alternative (garder l'Épique pour les anciens) demanderait un second
  ItemId : déconseillé.

### Ce qui arrive aux objets déjà possédés

| Sujet | Fusée (retirée de la caisse) | Gramophone (devient Légendaire) |
| --- | --- | --- |
| Inventaire, présentoir, vente, vol | inchangés, **si** sa ligne reste dans `Items.EXCLUSIVES` (`Items.luau:442`) | inchangés |
| $/s | inchangé | ×25 |
| Poids, mutation | gardés (écrits sur l'objet, `MonetizationService.luau:1484`) | gardés |
| Cote « 1 IN N » | celle de l'achat (champ `Odds`, objets d'après le 21/12) ; avant : aucune | pareil : 1 IN 3 gardé, 1 IN 4 pour les nouveaux |
| Index | rien : les exclusifs n'y sont pas montrés (`Items.luau:1366-1384`) ; la découverte reste notée | pareil |
| Badges | rien : les exclusifs n'en donnent pas (`BadgeService.luau:91`) | rien |
| Couleur, halo, étiquette | inchangés | ceux d'un Légendaire ; taille minimale 5 studs comme avant |
| Échange entre joueurs | n'existe pas dans le jeu | n'existe pas |

Si la ligne de la fusée était supprimée de `Items`, elle deviendrait invisible, ni exposable ni vendable
(`DataService.luau:815-847`) : **ne jamais la supprimer**, ni son modèle `ITM_Exclusive_GoldenRocket`, ni son icône.

### Les chances

| Rareté | Aujourd'hui | Proposé |
| --- | --- | --- |
| Épique | 30 + 30 = 60 % | Disco Ball 60 % |
| Légendaire | Fusée 25 % | Gramophone 25 % |
| Mythique | 10 % | Crystal Skull 10 % |
| Secret | 4 % | Neon Jukebox 4 % |
| Divin | 1 % | Golden Planet 1 % |

- Les bonus de chance agissent sur les totaux par rareté, puis se partagent dans la rareté (`ChanceDetails.luau:805-863`) :
  totaux identiques à toute chance. Exemple ×2 : 20 / 50 / 20 / 8 / 2 ; dès ×2,5 la Disco Ball tombe à 0 % et le Gramophone
  passe à 62,5 % (aujourd'hui, les deux Épiques tombent à 0 de la même façon).
- Conséquence à dire à Cantin : la Disco Ball devient le résultat de 6 caisses sur 10.
- Cotes montrées à l'ouverture (100 / chance) : Disco Ball 1 IN 2, Gramophone 1 IN 4, Skull 1 IN 10, Jukebox 1 IN 25, Planet 1 IN 100.

### Ce qui doit sortir ensemble

1. `src/shared/Config/Items.luau` : ligne 441, Gramophone en `Legendary` ; la fusée reste (commentaire « plus dans la caisse »).
2. `src/shared/Config/Monetization.luau` : lignes 969 et 970-979, `Odds = { 60, 25, 10, 4, 1 }` et 5 `Items` dans l'ordre.
   Les deux listes doivent garder la même longueur, sinon la chance du joueur n'est plus appliquée au tirage.
3. Maquette v33 (Clément) : cases `Odd_1` à `Odd_5` dans l'ordre Disco Ball, Gramophone, Skull, Jukebox, Planet, **avec leurs
   icônes et couleurs de rareté** (le code n'écrit que nom, revenu et chance), et `Odd_6` retirée. Le code n'écrit que
   5 cases : une `Odd_6` oubliée garderait son ancien texte, donc une fausse chance.
4. Même chose dans le billboard de la caisse du hub, `BB_ExclusiveShowcase` (`Root.Odds.Odd_1` à `_5`, bulles comprises).
5. `src/shared/Contract/UI.luau:1486` : 6 cases → 5 (elles sont facultatives : aucune ligne rouge entre-temps).
6. Commentaire de `Features.CrateLuck` et six bancs à mettre à jour : `robuxcrate`, `odds2`, `oddsfix`, `v29selection`,
   `l894`, `a413`.
7. Textes et images de la page Roblox ou des produits qui montrent la fusée : à vérifier par Clément.

Le film d'ouverture prend l'Index des objets de la caisse (`CinemaV29Scene.luau:460-499`) : 5 objets suffisent. En V0, un
interrupteur n'est pas utile (une version = une caisse) ; si Cantin en veut un, il doit couvrir les deux fichiers de `Config` et
l'écran à la fois, sinon les chances montrées seraient fausses.

**À trancher par Cantin** : 60 / 25 / 10 / 4 / 1, et le ×25 offert aux possesseurs de gramophones.

## L-992 : dix colis sur trois marches d'environ 1,45 stud

### Réponse courte

**Oui, à quatre conditions** : marches **solides**, points de ronde posés par Clément, place au sol devant les marches pour le colis
qu'on ouvre, et des colis qui tiennent sur leur marche. La prise des colis marche sans changer le code ; la pose du colis au
sol et la casse demandent un petit réglage de notre côté.

### 1. `StoreHeistService` accepte-t-il trois hauteurs ? Oui

- Un rayon est trouvé par son nom, sans règle de hauteur (`StoreHeistService.luau:4876-4878`) ; colis et objet se posent sur
  l'Attachment (`:1646`, `:1891`). Les magasins du DEV ont déjà deux hauteurs dès la zone 2 (1,3 à 2,4 studs).
- La portée est une distance en 3D entre le milieu du perso et l'Attachment, 8 studs au plus (`:2868-2874`) ; l'invite s'allume à
  7,5 studs (`HeistController.luau:523`).
- Pire cas : perso au pied des marches (son milieu à 1 stud du bord, 3 studs du sol), colis à 3,4 studs du bord et 4,35 de
  haut : 4,6 studs. Il reste environ 5,9 studs de décalage de côté. Aucun changement.
- Ligne de vue (`ShelfSight.luau`) : elle part aussi de la tête (environ 4,5 studs), au-dessus de la 2e marche (2,9), et ignore les
  colis et le dernier 1,5 stud : la marche du haut reste prenable. Un rebord ou une vitre solide devant un colis bloquerait.

### 2. `DayPatrol` : le vigile monte-t-il ou bute-t-il ? Ni l'un ni l'autre, mais sa ronde se vide

- Les points sont tous ramenés à la hauteur du GuardSpawn (`DayPatrol.luau:134`) : jamais sur une marche. Un point qui tombe dans une
  marche (plus haute que `FootClearance` = 1, `Guards.luau:68`) est déplacé vers une place libre ou sauté (`DayPatrol.luau:167`).
- **Le vrai problème** : deux points sont gardés à 4 studs au moins l'un de l'autre (`DayPatrol.luau:155`, `GuardService.luau:5293`).
  Aujourd'hui les rayons sont à 15 studs au moins ; dix colis groupés ne donnent plus que quelques points devant les
  marches. Le vigile ferait les cent pas au même endroit.
- **À faire (Clément)** : poser `GuardPatrol_01`, `GuardPatrol_02`… (Attachments, 4 à 8 par magasin, au sol, dans l'ordre du
  tour). Le code les prend à la place des rayons (`DayPatrol.luau:146`) ; la Superette et le Kiosque en ont déjà.

### 3. `ShelfCapService` : un chapeau sur les marches ? Oui, et c'est ce qu'il faut

- Marche solide : un mur invisible part de 3,2 studs au-dessus du colis (`ContentHeight` 3 + `Gap` 0,2 ; `ShelfCapService.luau:216-242`)
  jusqu'au haut de `Bounds`. Un perso de 5 studs ne tient pas dessous : personne ne se perche ni ne marche sur les colis.
- Il ne gêne ni la prise, ni la vue, ni la caméra (`CanQuery` faux, `:313`). Une ou plusieurs pièces par marche : les deux vont.
- Marche sans collision : aucun chapeau, et dix lignes « aucun meuble solide sous l'emplacement » par magasin (`:213`).
- Ne pas mettre `NoShelfCap` sur les marches. Garder le haut de `Bounds` à plus de 7,6 studs du sol, sinon pas de chapeau (`:247`).

### 4. Le joueur peut-il monter ? Non, et les marches doivent rester solides

- Avec le chapeau, il s'arrête au pied des marches : il prend tout depuis le sol (question 1). Rien à grimper.
- Sans collision, joueurs et vigile traverseraient les marches et les colis. Déconseillé.
- Le vigile non plus n'y monte pas : moins de 5 studs libres, son chemin l'évite (`GuardService.luau:1513`).
- À voir en jeu : le contact avec le chapeau (la tête touche avant les pieds) quand on longe les marches en courant.

### Deux points que Clément n'a pas demandés

**a. Le colis ouvert atterrit dans la première marche.** Au moment d'ouvrir, le colis se pose au sol à 4,5 studs de son rayon, dans la
direction où regarde l'Attachment (`Unbox.luau:3277-3312`, `BoxOut` dans `Config/Unbox.luau:257` ; même règle pour le crochetage et le
film V29, `RevealController.luau:2750` et `:2892`). Pour le colis du fond (3,4 studs), cela fait **1,1 stud devant la première marche** :
moins que la demi-profondeur d'un Épique (1,35) ou d'un Légendaire (1,6), avant même qu'il grandisse. Il entrerait dans la marche.
- Clément : l'avant (LookVector) des 10 `ShelfSlot` vers l'allée, et environ 6 studs de sol libre devant les marches.
- Ironix, proposition V0 : pour ces magasins, reculer la pose jusqu'à ce que le colis soit entier hors des marches (6,5 studs au lieu
  de 4,5 pour la marche du fond). Un seul endroit à changer (`place`), à prouver par un banc et un Play.

**b. Les colis sont plus gros que les marches.** Le code les pose à la taille du modèle, sans les réduire. Mesurés dans le DEV
(largeur × hauteur × profondeur, en studs) :

| Colis | Taille |
| --- | --- |
| Z4 Rare / Épique | 3,2 × 1,9 × 2,5 / 3,2 × 3,1 × 2,5 |
| Z5 Épique / Légendaire | 3,1 × 3,1 × 2,6 / 3,6 × 3,9 × 3,1 |
| Z6 Légendaire / Mythique | 3,3 × 4,1 × 3,2 / 4,1 × 5,1 × 3,7 |
| Secret / Divin (toutes zones) | 6,9 × 4,1 × 4,9 / 5,0 × 2,6 × 2,3 |

Trois rangées dans 3,4 studs laissent environ 1,4 stud de profondeur par marche : les colis rares s'enfonceraient dans la marche
de derrière et cacheraient la rangée du fond. Quatre colis côte à côte demandent environ 17 studs en zone 6 (Mythique).
- À choisir par Clément : des marches plus profondes (3 à 4 studs), ou des colis de vitrine plus petits. **Mais** plus profond veut dire
  plus loin : au-delà d'environ 6 studs entre le bord et le colis du fond, l'invite ne s'allume plus. Trois marches de 2,5 studs
  (fond à environ 6,2 studs) est déjà la limite : V0 proposée, 2 studs par marche et colis réduits.
- Un gros objet sorti ne pose pas de problème de prise : il part dans les mains après le film ; s'il reste au rayon, l'invite suit sa boîte
  dès 8 studs (`BigItemPrompt`). La marche du haut a 3 studs de plafond en moins : un peu plus d'objets « Colossal » qui cassent le
  plafond.

### Autres effets à savoir

- **Casse de la vitrine** : les pièces d'un présentoir sont protégées si elles font 8 studs au plus et sont à 4 studs au plus du rayon
  (`Config/StoreSmash.luau:33-36`). Une marche d'un seul tenant, plus longue, pourrait casser et laisser les colis en l'air : la couper
  en morceaux de 8 studs au plus.
- **Invites** : dix colis à portée en même temps, une seule invite montrée à la fois. Choisir le bon colis au téléphone est à voir en jeu.
- **Braquage plus rapide** : tout est à portée d'un même endroit, on ne parcourt plus le magasin pendant les 10 s. À dire à Cantin.
- **Zones 7 à 12** : le jeu n'en connaît que 6 (`Config/Zones`, attribut `Zone` de 1 à 6). Poser des magasins 7 à 12 demande un
  autre lot de code.

### Ce qu'on propose

| Qui | Quoi |
| --- | --- |
| Clément | marches solides, en pièces de 8 studs au plus ; avant des `ShelfSlot` vers l'allée ; `GuardPatrol_01…` ; 6 studs de sol libre ; taille des colis |
| Ironix | pose du colis ouvert plus loin des marches (après accord de Cantin), banc |
| Ensemble | **un seul magasin d'essai dans le DEV** avant les autres, puis Cantin y joue un braquage complet (haut, milieu, bas) |
