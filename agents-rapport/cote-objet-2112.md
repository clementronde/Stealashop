# Lot N4 : « 1 IN N » du présentoir, mutations Disco et Meteor (Cantin, 21/12)

Base `6cbd7d10`, branche `worktree-agent-ae2b66e1ced3a2a6b`, rien poussé. Banc : `tools/ironix/bancs/coteobjet-banc` (id `coteobjet`, ajouté au lanceur).

## a) Cote gardée par l'objet (`ItemKeepsOdds` = true, `ItemKeepsOddsDev` = true)

- **Cause** : l'ouverture montre la cote à l'échelle de la zone (`Shared/ZoneLuckScale`), le grand socle « BEST ITEM » la cote brute de
  `Shared/ItemOdds`. Même objet, deux nombres.
- **Correctif** : le serveur note le N que le film va écrire (`Shared/KeptOdds`) : contenu du colis → objet porté → `Items[uid].Odds`
  → attribut `OpenedOdds` du modèle exposé → texte du socle. Suit l'objet au vol ; gardé à la renaissance (même fiche d'objet).
  Colis de zone offerts et caisse exclusive compris. Affichage seulement : ni revenu, ni prix, ni tirage ne le lisent.
- Champ facultatif, sans migration, entier de 2 à 1e15 (V0). Coupé : rien d'écrit ni montré ; une cote déjà gardée reste au profil.
- Cote d'avant : anciens objets, objets donnés par un admin, tuto, camion, fourgon, coffre et pluie (leur ouverture ne montre
  aucun « 1 IN N »).
- Il n'existe aucun don d'objet entre joueurs dans le code (`GiftService` n'offre que des achats Robux) : rien à suivre là.

## b) Mutations d'événement (`EventMutations` = false, `EventMutationsDev` = false)

- Pendant l'admin abuse à thème DISCO ou METEOR SHOWER, un objet sorti d'un rayon (magasin, camion, fourgon, coffre, pluie) peut
  recevoir la mutation. L'effet ordinaire est tiré d'abord, comme avant ; l'événement le remplace sauf s'il rapporte plus.
- **V0** : Disco 5 %, revenu ×3 (Diamond : 1,5 %, ×3) ; Meteor 4 %, revenu ×4 (Glitch : 1 %, ×4). Chance fixe : la Luck n'y change rien.
- Vue des chances avant achat : ligne de l'événement, colonnes à 100 %, mêmes nombres que le tirage. Cote « 1 IN N » d'un objet Disco juste.
- Hors du tirage : colis offerts, roue, caisse exclusive. Hors de l'index (pas de colonne Disco ou Meteor).

### À livrer par Clément avant d'allumer

- `ReplicatedStorage/Assets/FX/Mutations/FX_Mutation_Disco` et `FX_Mutation_Meteor` (Folder, mêmes attributs et enfants que `FX_Mutation_Gold`).
- `ReplicatedStorage/Assets/UI/MutationStyles/Disco` et `Meteor` (Folder : `TagGradient`, `TextGradient`, attributs `LabelColor`,
  `StrokeColor`, `Motion`, `MotionPeriod`). Sans eux : objet et texte normaux, un avertissement.
- À l'allumage : ajouter ces noms à `Contract/Models.luau`.

## Accroches dans des fichiers hors du lot

`UnboxService` (rangement, colis offert), `PvPService` (une ligne au dépôt), `MonetizationService` (caisse), `VfxController` (texte du
socle), `Shared/ItemOdds` (cote d'une mutation d'événement).

PREUVES
