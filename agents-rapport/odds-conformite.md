# Vue des chances conforme (OddsConform, Cantin 18/12) — rapport d'agent

Base `bb560dea`. Statut : **Codé · Vérifié auto** (bancs ci-dessous) · Validé T- : sans objet (affichage seul) · En PROD : non (republication par Cantin).
Interrupteur `Features.OddsConform = true` / `OddsConformDev = true` (coupé = comme avant). Aucune règle de tirage changée.

## Fait
1. **C1, ×2 Luck permanent** : `ChanceDetails.OfferKind("DoubleLuck") = "PersonalLuck"` ; After = dose en cours × gamepass (comme
   `OpenLuck.PersonalFactorOf`) ; déjà possédé : After = Now ; compte restreint : After = Now (le gamepass est sans effet pour lui).
   Le bouton Odds apparaît sur la carte (`ChanceView.Concerns`). Note « Only you · forever », colonne « With ×2 Luck ».
2. **C2, crochetage** : `ChanceDetails.LockpickOf(player)` (règle d'`OpenPick.Windows` : `LockpickOnOpen`, tuile Box Luck ≥ 1) ;
   `Parts.Picks` applique à chaque ×N `LuckRecal.DrawLuck(base, Lockpick.OpenLuck(base, k))`, exactement la composition de
   `startReveal` / `Pick.Resolve`. `ForOffer(key, now, zone, picks?)` : 0/4 par défaut, toutes les colonnes au même résultat.
   Vue : onglets « Lockpick 0/4 » … « 4/4 » clonés du Template des onglets de caisse de Clément (`BoxTabs…Template`, dans sa liste
   `Choices`, après les caisses ; noms `Pick_<n>`, attribut Selected, PressedState), note « Lockpick result k/4 (…) » ; sans
   compétence : note « No lockpick skill: these are your odds » (la vue est alors déjà le vrai tirage).
3. **Mutations (ajout du coordinateur)** : `ChanceDetails.Mutations(parts)` = règle de `drawMutation` / `Mutations.Roll`
   (Server Luck seule, chaque effet × elle, plafonné à 100 %) ; `view.Mutations` (Now / After / Active) pour les Server Luck
   seulement (×3 Luck et ×2 Luck ne changent pas les mutations). Vue : 8 lignes « Mutation: Shiny »… « No mutation » sous les
   raretés, clonées du Template de Rarities (`Mutation_<Id>`), textes arrondis à part (somme 100 %).
4. **Texte ×3 Luck** : `Config/Monetization` Effect « Better items for 30 min » (au lieu de « Rarer boxes for 30 min »).
   Non touché (hors périmètre) : bandeau `Config/LiveEvents` Boost_Luck3 « Rarer boxes for you » (même inexactitude).

Fichiers : `src/shared/ChanceDetails.luau`, `src/client/Controllers/RobuxShop/ChanceView.luau`, `src/client/Controllers/RobuxShopController.luau`
(DoubleLuck compté comme offre de Luck pour `LuckOddsHidden`), `src/shared/Config/Features.luau`, `src/shared/Config/Monetization.luau` ;
bancs `oddsconform-banc` (neuf : run.sh, tests.luau, mutants.sh), `odds2-banc/tests.luau` (DoubleLuck a maintenant une vue),
`oddsfix-banc/tests.luau` (lignes de mutation comptées à part, 8 pour Server Luck, 0 pour ×3 Luck).
Lanceur des notes (hors dépôt) : entrées `oddsconform` et `oddsconformmut` ajoutées après `odds2mut`.

## Vérifié automatiquement
- Banc `oddsconform` : on 745 / off 674 vérifications, 0 échec. Attente calculée à part (table du ×N et Combine des vrais modules,
  règle base + 1,5 k puis base × finale ÷ (base + 6) écrite dans le banc) : toutes zones, toutes caisses, 6 états, 0/4 à 4/4 ;
  vrai tirage extrait de StoreHeistService après une série = vue (6 cas, 20 000 tirages) ; vues d'achat ×3 Luck, Server ×2/×4/×8,
  ×2 Luck (dont possédé, restreint) pour 0/4 à 4/4, défaut, sans compétence, niveau 0 ; mutations = vrai `drawMutation`
  (balayage exact) à ×1, ×2, ×4, ×8, restreint ; Now / After / Active ; coupé = comme avant.
- 8 mutants rouges (`oddsconformmut`).
- Lanceur (`/c/StealAShop/.lancements-bancs/20261218-140042-bb560dea`) : 7 SUCCES (oddsconform, oddsconformmut, odds2, odds2mut, oddsfix, robuxcrate, catalogue950 ; `oddsfixmut` n existe pas dans le lanceur), src inchangé pendant, arbre src e980274e = celui du commit.
- Typecheck A/B : 28 / 1 des deux côtés, aucune erreur nouvelle, require inconnus 0.

## Supposé / à voir
- Rendu dans l'écran de Clément (DEV) : 5 onglets de plus dans la colonne des caisses (elle défile) et 10 lignes dans Rarities
  pour les Server Luck (resserrées par `placeRows`) : lisible a priori, non vu.
- **Demande pour Clément** (à écrire dans la liaison par le chef) : (a) une rangée d'onglets dédiée « Lockpick result »
  (`Root.PickTabs.Template` + `PickName`) au lieu du repli dans `BoxTabs` ; (b) une section `Root.Mutations` (Heading,
  ColNow/ColAfter/ColWhenActive, `Template` avec `MutationName`, Now, After, WhenActive) au lieu des lignes sous les raretés.
  Le code les lira s'ils sont livrés (à brancher alors).
- Non traité (hors brief) : poids non montré, effet des boosts sur la caisse exclusive et les camions, description Roblox du gamepass.
- Rien à jouer en test humain (affichage, catégorie non obligatoire) ; un coup d'œil de Clément sur l'écran.
