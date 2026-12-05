# État actuel du jeu, côté visuel (05/12/2026)

Tenu par le Chef de projet. Une ligne change quand un fait change ; le détail est dans la liaison (`L-`), les tâches (`docs/claude/taches/`) et le journal de Studio. L'état du jeu qui fait foi reste la section 0 du doc partagé ; les valeurs, `Config` sur origin/main.
Sources : passations des chefs (02/12), du Chef de projet (02/12-d, 03/12), liaison sur origin/main au 05/12 au soir (commit 1d2335c3).

## Objets (ITM_ et PNJ)
- **Fait et validé** : les 54 objets v5.2 sont modélisés (`StealAShop-Art/Items/V5_Meshy_Lots/Z1…Z6` : 11, 11, 9, 8, 10, 5) ; recette « mélange » (couleur Meshy n1 + métal et rugosité à la main, sans normales) ; argent d'origine, pas de gris ; plus de contenu peint sur du verre (bocal et pot de la zone 1 refaits) ; les 22 objets des zones 1 et 2 sont publiés au nom du groupe (`ids_objets_v52.csv`). PNJ : 3 validés le 01/12 ; passant du marché et caddie rangés dans le DEV (L-585).
- **Attend Clément** : lancer `pwsh -File tools\clement\publier_objets_v52.ps1 -Zones Z3,Z4,Z5,Z6` (32 objets, il tape la clé) ; château de la zone 2 (le garder, ou le refaire pour 15 à 18 crédits) ; socles de `ITM_Z5_VaseAncien` et `ITM_Z3_Smartphone` dans le DEV (question du 30/11) ; import des 3 cubes témoins FBX dans le LAB.
- **Manque** : les `ITM_` v5.2 ne sont pas dans `ReplicatedStorage/Assets/Items` ; le code de L-559 (catalogue v5.2, 2 raretés par zone) n'est pas fait ; la règle de taille L-591, validée par Clément, est en pause chez Cantin (L-594) ; dans le LAB, 10 objets en argent sont encore gris (v149). Tâche : OBJ-001.

## Map
- **Fait et validé** : zone 1 « le marché » validée le 02/12 (L-588) : pilote `Workspace/_PROTO_ZONE1_LONG` du DEV (200 × 240 studs, vitrines 77 × 34 centrées, maisons reculées de 18, flancs en mur nu, rien devant les vitres). Cantin a répondu (L-589) : rien à changer côté code, rideau à vitesse constante, `HealthBarPoint` facultatif. Banque validée (29/11).
- **Attend Clément** : accord sur les packs de la zone 2 (Kenney Pirate Kit 2.1 CC0 et les autres fichiers du benchmark `References/Map/Benchmarks/2026-12-02_assets_zone2_pirate/`) ; palmiers du port, ors vifs restants, mer solide ou Terrain Water.
- **Manque** : la zone 1 n'est pas dans la vraie map (MAP-001) ; zone 2 pirate pas commencée (MAP-002) ; zones 3 à 6 à refaire en version longue (L-576) ; L-614 point 6 (titres des classements de la carte trop petits) et point 7 (`Workspace/_PROTO_STUDS`, 4 600 pièces envoyées à tous les joueurs, à ranger dans ServerStorage).

## Animations
- **Fait et validé** : coups de la batte v8, du marteau v2 et des armes (L-580) ; 12 coups sur la vitre de 4 armes nouvelles (L-584) ; passant du marché Idle, Walk, Look, Flee (L-587) ; ouverture v5 et 3 coups par arme lourde (L-573, 17 animations) ; course et outils sur l'épaule (L-562).
- **Attend Clément** : vigile pirate prêt (`Guards/Anims_Vigile_Pirate_2026-12-01/`, vidéo v2), à montrer avec la zone 2 puis à publier par lui ; idle des 14 armes v2 (planche `Guards/renders/toolidle_revue_2026-12-02/`) : 3 poses sûres (ShipOar, Machete, TikiClub) ; pelle, hache de pierre et massue cactus demandent une Grip de 50° (lui, puis Cantin) ; piolet bloqué par son manche.
- **Manque** : passant pirate (poses corrigées, rien de généré : ANIM-002) ; L-599 : « l'animation du colis n'est pas celle qu'on a faite » : comparer les `AnimationId` des `Unbox_*` du DEV au registre (pas encore de tâche).

## Ouverture des colis
- **Fait (aperçus du DEV, interrupteurs `…Dev`)** : ouverture v5, un coup de masse puis une charge selon la rareté (L-593) ; voile de rareté et carte dans l'ordre (L-592) ; luck par paliers (L-599, T-559) ; colis proportionnel à l'objet (L-601, T-560). Le défilé des silhouettes (L-600) a été codé puis éteint par Cantin le 05/12 (« je ne l'aime pas comme ça »).
- **Validé (règles)** : la caisse se casse comme la vitre, en vrais morceaux (L-555) ; VFX 3D, jamais de PNG ni de Highlight (29/11).
- **Attend Clément** : L-597 : regarder l'ouverture et le compteur dans le DEV et répondre sur la ligne, sans rien corriger ; ses choix sur l'aperçu L-593 (silhouettes et flash, son au marqueur `Land`, durées de charge) ; une autre forme pour L-600 s'il veut le reprendre.
- **Manque** : les modèles `BOX_<Rareté>_Fractured` (L-555 ; pilote `PROTO_Rare_Fractured`, `tools/clement/box_fractured_proto.luau`) ; la mise en scène et les effets par rareté (L-553) ; l'écran de repli `UI_UnboxTier` et le correctif du texte du reveal, pas revérifiés dans le LAB. Tâche : BOX-002.

## VFX
- **Fait et validé** : trails ; vitre qui se creuse (L-081) et casse `WIN_M_Fractured` ; éclair fin en planche très brève (14/11).
- **Attend Clément** : accord pour le Play de la traînée v5 contre la v3 (batte v8, marteau v2) ; `Hit_Plunger_Stick` au marqueur `Impact` ou `Release` ; halo des socles (en pause) ; premier essai de la méthode des calques : slash de batte ou anneau d'impact sur la vitre (`_Vault/VFX/Tutos/2026-12-05_VFX_calques.md`, §7).
- **Manque** : les éclats de `_PROTO_VITRE_COUPS` (LAB) jamais vus à l'écran ; l'essai des calques (VFX-001) ; sur l'aperçu L-616, la lampe `AlertLamp` du vigile et l'image sombre (facultatif).

## Sons
- **Fait et validé** : kaching de l'encaissement, Tic_5 du tapis, `Unbox_OddsTick` sans montée (L-386) ; format du kit son (`References/Son/Kits/2026-12-02_kit_son/`, 59 ressources).
- **Attend Clément** : la séance d'écoute à l'aveugle, prête dans le LAB (`Workspace/_ECOUTE_Armes` : 21 armes × 3 candidats et `22_Casse` ; `tools/clement/ecoute_armes_coups.luau`) ; la « morsure » de la tronçonneuse ; quel son est « celui de l'ouverture des caisses après van » (A9, 03/12) ; une autre musique que `MUS_Steal` quand on porte un objet (A8).
- **Manque** : des candidats pour la massue, la ventouse et la hache ; le rangement des sons choisis (`Assets/Sounds/Weapons/<Id>_Hit`) et la ligne pour Cantin ; un son au marqueur `Land` (L-593). Tâche : SON-001.

## UI
- **Fait et validé** : fond noir et contrastes, boutons validés (Index, Upgrade, Shop, violet Robux), polices Luckiest Guy et Montserrat Black, HUD inchangé ; `BB_GlassHealth` (L-610, branché par Cantin) ; colonnes tactiles `LeftRailTouch` et `RightRailTouch`, affichées pour la première fois sur téléphone (L-614).
- **Attend Clément** : son avis sur l'admin panel v2 (Figma, page 49) ; les 25 images d'UI à publier (`Publication/2026-12-01_lot_icones_v7`, il tape la clé) ; quel contour est trop épais (A6) et quel billboard bugge au-dessus des boutiques (B10), questions du 03/12 ; écran `UI_Lockpick` facultatif (L-604).
- **Manque** : l'UI v7 (boutique, Index, inventaire, récompenses, arbre) est dans Figma (page 48) et le LAB, mais ni envoyée à Cantin ni reportée dans le DEV (A7, demandé par Clément le 02/12) ; L-614 points 1 à 5 (rangée du haut sous la barre Roblox, stats sous le joystick, bannière et bulle du tuto sur la barre d'objets, texte d'« Upgrades » sur l'icône) ; « Détails des chances » (L-583, pas commencé) ; l'UI de l'objet porté (A8).

## Colis par zone
- **Aujourd'hui** : un seul jeu de colis, `BOX_<Rareté>`, quelle que soit la zone : serveur `StoreHeistService.makeBoxModel(slot, rarity)`, client `Reveal/Unbox.luau` (`boxTemplate`, `buildBox`, `swapBox`), contrat `Contract/Models.luau` (préfixe `BOX_`). La pastille « ZONE N » existe déjà (L-498, `BoxZoneTagController`).
- **Proposition** : A, `BOX_Z<n>_<Rareté>`, 12 modèles (6 zones × 2 raretés, L-559) ; B, `BOX_Z<n>` recoloré par rareté, 6 modèles.
- **Attend Clément** : le choix A ou B (BOX-001).
- **Manque, côté Cantin, après le choix** : la zone passée au choix du modèle avec repli sur `BOX_<Rareté>`, un attribut de zone, un interrupteur `BoxPerZone`, la vérification par le ContractChecker.

## Hors visuel, en attente de Clément (liaison)
- L-615 et L-618 : un seul vigile par magasin : choisir A, B ou C (L-615) et une piste A à D (L-618), avec Cantin.
- L-613 : démarches de la bêta publique sur la PROD (compte vérifié, double authentification, classification, Kids & Select).
- L-604 : sur quel tirage porterait le bonus du crochetage, et de combien. L-616 : aperçu du braquage sous surveillance (T-580, avec Cantin).
- L-554 : marqué URGENT depuis le 29/11 (tableau de lancement de la V1, L-544), toujours ouvert dans la liaison.
- Tests en jeu pour Clément : T-559 à T-564 pour les plus récents ; liste complète par le sommaire de la liaison.
