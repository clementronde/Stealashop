# L-1055, panneau admin v16 (25/12)

Statut : `Codé`, `Vérifié auto` sur les deux écrans tels qu'ils sont dans la place (relevé DEV v3024, `tools/ironix/bancs/adminv16-banc/place-v3024.txt`). Aucun Play.

## Fait
- `Admin/PanelV16.luau` (neuf), branché par `AdminController` ; `AdminV16 = false`, `AdminV16Dev = true`, lu à chaque ouverture. Serveur inchangé.
- Écran selon `HudDevice.Kind()` : `Phone` → `UI_Admin_V16_Phone` ; tablette, console, ordinateur → `UI_Admin_V16`. Écran absent ou incomplet (`Contract/UI.AdminV16Needed`) : le panneau d'aujourd'hui, et F9 écrit les noms manquants.
- Textes d'exemple remplacés : « Night Owl » partout où Clément l'a écrit = la cible ; `Live: n`, `Clear (n)`, `End poll (0:41)`, `Boost x2`, `To: this server`, niveaux de la base, mutation, EnvChip. RoleChip = le titre équipé de l'admin, caché s'il n'en a pas.
- Étiquettes sans nom à elles, retrouvées par leur texte d'exemple : choix de GIVE (« Selected: … (Rare, Zone 2) », « Nothing selected »), aperçu de l'annonce, titre de la cible (porté, sinon donné par un admin, sinon « no title »). Titre de l'en-tête du téléphone : le nom de la page.
- Choix posés dans l'écran (TESTER, onglet Events) remis selon le vrai choix.
- Boutons sans enfant `Selected` (portée, filtres du journal) : l'habillage du bouton choisi par Clément passe à celui qu'on choisit ; les quatre titres partagent l'anneau de TESTER.
- MEGA : ferme la v16 et ouvre le panneau d'avant sur sa page Mega, même cible (titres de la semaine : son onglet Titles). Fermer et rouvrir rend la v16.
- `HeistFeel.NeverMask` : les deux écrans ajoutés.
- Icônes : celle de Config, sinon vide ; CLOVERFALL garde celle du modèle, c'est la sienne. Couleurs : le modèle de Clément.

## Preuve
`bash tools/ironix/bancs/adminv16-banc/run.sh` → `banc adminv16 : 417 vérification(s), 0 échec(s)` : ordinateur, téléphone, coupé, écran absent, incomplet, passage d'un écran à l'autre, contrat des deux écrans contre le relevé, 14 mutants qui rougissent. Typecheck 28 / 1, rien de neuf.
Ligne du lanceur : `"adminv16:$REPO/tools/ironix/bancs/adminv16-banc/run.sh:$REPO" # 25/12 (L-1055) : panneau admin v16 (AdminV16)`. Il lit aussi `adminf2r-banc/faux.luau` et `tools/clement/f2r_ui_admin_pret.luau`.
Bancs voisins, pas lancés : adminf2r adminv5 adminv6 adminv6coupe adminv6b adminv6bcoupe admin1412 admin1612 admin1612coupe admin-cible adminabuse adminannounce adminannonce adminannoncecoupe adminprod adminonglets l791 l797 l880 prodreset prodresetcoupe petitsecrans pc1712donneesmail publicationpaires controle1612 a126 a167 a227 a245 a290 a312 a316 a317 a459b a470 scenes2412 (lit `HeistFeel.NeverMask`).

## V0 prises
- EventList : thèmes, boosts, événements. Les thèmes partent d'abord : la puissance choisie l'emporte sur celle du thème.
- Durée commune : boosts et thèmes ; un événement garde la sienne, comme aujourd'hui. Puissance : boosts seulement.
- Tous les serveurs : 10,5 s entre deux événements (le serveur en impose 10), compte à rebours dans la ligne d'état ; STOP annule la suite. Deux événements live ensemble : le serveur refuse le second, la ligne d'état garde le refus.
- STOP n'arrête que ce qui tourne ici, sans confirmation. STOP d'un boost ou d'un thème vaut pour tous les serveurs, comme aujourd'hui.
- La sélection reste après LAUNCH. Au repos, `StateLabel` et `ActionLabel` restent vides, comme dans le modèle.
- Téléphone, en-tête : `PlayerMenuButton` sur Give, Player et Reset, `LiveMenuButton` ailleurs. Choisir une sorte ou un joueur, ou toucher le voile, ferme le volet.
- « My next box » : sans poids tapé, un poids au hasard (`ItemWeight.Roll`), d'après « Empty = random ». Le téléphone n'a pas la case : toujours au hasard.

## Ce qui manque encore
- **Annonce sur ce serveur seulement** : la v16 n'a pas de choix de portée (« Send to all servers »), elle part donc à tous, après confirmation. Le panneau d'avant (par MEGA) le permet.
- Cartes Mega et titres de la semaine : à dessiner ; en attendant, MEGA.
- Ordinateur : pas de recherche de joueur ni de tête. Téléphone : pas de Select all, de puissance tapée, de résultats de sondage, ni de compteur de messages.
- Point 4 (confirmer au-dessus de `GiveCaps`) : le serveur n'a aucun argument de confirmation, le refus reste.

## Risque et essai
P2 : outil d'admin, coupé en PROD, droits inchangés. Aucune fiche de test.
À essayer au DEV, sur ordinateur puis sur téléphone : trois événements, LAUNCH, STOP ; choisir un joueur et lui donner un objet ; une annonce, NO puis YES ; MEGA, puis fermer et rouvrir.
