# Panneau admin de Steal a Shop : récapitulatif (09/12/2026)

## Contexte du jeu (pour une IA qui ne le connaît pas)

« Steal a Shop » est un jeu Roblox de braquage à 6 joueurs (Luau). On s'entraîne sur un tapis de course (la vitesse monte, des bulles
de gain apparaissent), on casse la vitrine d'un magasin PNJ, on ouvre sur place un colis du rayon, on prend l'objet qui en sort, on
sème le vigile, puis on l'expose dans sa boutique (parcelle) pour encaisser des $/s ; on améliore, on braque plus loin ou un autre
joueur. Six zones à thème dans un couloir (marché, port pirate, village de Noël…), de plus en plus rares et dures ; cycle jour/nuit
(la nuit, mur et vigiles de nuit). Un arbre de compétences donne des bonus. Le jeu n'est pas encore sorti : le panneau admin sert
surtout à tester en DEV (donner de l'argent ou un objet, sauter à une zone, lancer un événement) sans rejouer des heures.
Serveur autoritaire : le client n'envoie que des Id et des nombres, le serveur décide.

## Accès et ouverture

- Qui est admin (décidé par le serveur seul, `AdminService.IsAdmin`, `Config/Admin`) : (1) en Studio, tout le monde
  (`StudioEveryone`) ; (2) un UserId de la liste `UserIds` (Ironix 296770611, le compte vidéo de Clément 5011925897) ;
  (3) un membre du groupe du studio de rang 255 (propriétaire seul), `GroupId = 0` = groupe propriétaire du jeu.
- Le rang est relu toutes les 300 s et avant une commande s'il date de plus de 60 s : un rétrogradé perd ses droits sans reconnexion.
- Ouverture : le serveur pose l'attribut `IsAdmin = true` sur le joueur ; le client montre alors `UI_HUD.AdminButton`, qui
  ouvre ou ferme l'écran `UI_Admin` (`AdminController`). Le bouton est caché pendant le dialogue du receleur.
- Écran : colonne d'onglets à gauche (`Root.Tabs`), une section à la fois dans `Root.Body`, `StatusLabel` en bas (réponse du serveur).
- Remote unique : `AdminCommand(commandId, target?, value?, text?, text2?)`, réponse `AdminResult(commandId, ok, message)`.

## Catégories et commandes (16)

Légende : « Sauvegarde » = écrit dans le profil ProfileStore (persiste si le profil est sauvé) ; « Mémoire » = état du serveur seulement.
Toutes visent un joueur (liste Joueurs), sauf mention. Studio = Studio seulement, Dev+ = Studio et jeux DEV/TEST, jamais PROD.

**Joueurs** (`TargetSection`) : choisit la cible de toutes les actions (soi par défaut). Aucune commande.

**Stats**
- `GiveCash` : ajoute de l'argent ; value = montant (1 à `MaxAmount`, 1e30 en économie table 2). Sauvegarde.
- `GiveSpeed` : ajoute de la vitesse ; value = montant. Sauvegarde.

**Base**
- `SetTreadmill` : fixe le niveau du tapis ; value = 0 à MaxLevel. Sauvegarde (Upgrades).
- `SetShopLevel` : fixe le niveau de boutique ; value = 1 à 5 (présentoirs minimum pour k rayons). Sauvegarde.
- `SetRayons` : k rayons pleins ; value = 1 à 5 (4 x (k-1) présentoirs achetés). Sauvegarde.
- `SetSkill` (Dev+, pas d'écran) : niveau d'une compétence ; text = Id, value = niveau. Sauvegarde.

**Give** (sorte au choix : Item, Box, Aura, Trail, Potion, Gamepass ; recherche ; liste de mutations pour un objet)
- `GiveItem` : donne un objet ; text = ItemId, text2 = mutation (facultative), value = zone (objets Secret). Sauvegarde. Refusé si inventaire plein.
- `GiveBox` : donne un objet de la rareté choisie (plus de colis rangé) ; text = rareté, value = zone facultative. Sauvegarde.
- `GiveAura`, `GiveTrail` : donne et équipe ; text = Id. Sauvegarde. Auras refusées (`Features.AurasRemoved`).
- `GivePotion` (Dev+) : text = Id de potion. Sauvegarde ou état de session selon PotionService.
- `GiveGamepass` (Dev+) : drapeau de possession pour la session ; text = clé (VIP…). Mémoire : ni achat, ni reçu, ni PurchaseId.

**Force** (a527, pour les vidéos)
- `ForceNextUnbox` (soi seulement) : le prochain colis ouvert donne tel objet, poids et mutation ; text = ItemId ou `Clear`, value = kg,
  text2 = mutation d'effet. Mémoire, une seule fois, effacé au départ. Refusé si `Features.AdminForceUnbox` / `…Dev` coupé.
  Section absente de l'écran de Clément : le code construit un repli gris.

**Events** (liste cliquable ; sans cible)
- `StartEvent` : text = Truck (value = zone), Van (fourgon blindé), Night/Day (value = durée en s), Fortune, FortuneOpen, FortuneSeal,
  un Id de `Config/LiveEvents`, ou `StopLive`. Mémoire (état du serveur). Studio seulement sauf les événements live et `StopLive`.

**Teleport** (liste de zones) : `Teleport` : value = 0 (sa boutique) ou zone 1 à 6, pose au sol, prévient l'anti-triche. Mémoire.

**Reset** (`DangerSection`) : `ResetProfile` : text = `RESET`. Double clic (second clic sous 5 s). Renvoie le joueur (kick) et vide son
profil juste avant la sauvegarde, en gardant Purchases et Monetization. Sauvegarde : irréversible.

**Roll** (local, DEV ou Studio, `Features.UnboxItemRoll`) : trois boutons choisissent la variante du défilement d'ouverture
(natural, normal, feint). Purement décoratif, rien n'est envoyé au serveur.

## Garde-fous

- Le serveur revalide tout : admin, commande connue, cible présente, bornes et Id connus ; un argument faux = refus, rien ne change.
- Journal : chaque commande (acceptée ou refusée) imprime une ligne `[AdminService]` dans la sortie ; télémétrie `AdminCommand`
  seulement pour les commandes acceptées ; un non-admin qui tente est journalisé en `warn` sans réponse.
- Confirmation : seulement `ResetProfile` (deux clics et mot `RESET`). Aucune pour GiveCash ou un énorme montant.
- Restriction DEV : seules les commandes `StudioOnly` (événements, potion, gamepass, skill) sont coupées en PROD ; `DevOnline` les
  ouvre sur DEV et TEST. Le débit des remotes est limité par `Net`.
- Pas de nouvel interrupteur pour le panneau lui-même ; seul `ForceNextUnbox` en a (`AdminForceUnbox`, `…Dev`).

## Limites connues et manques visibles

- **Les onglets de gauche ne faisaient rien** jusqu'au 09/12 : l'écran de Clément avait des onglets (attribut `Page`) que le code ne
  branchait pas ; corrigé dans `AdminController.bindTabs` (commit de la branche du jour).
- Les commandes d'argent, d'objets, de niveaux et de reset (non `StudioOnly`) restent utilisables en PROD par un admin : le panneau
  n'est pas coupé en PROD, seule la liste des admins protège. À décider avant la sortie (couper en PROD ? journal persistant ?).
- Journal seulement dans la sortie du serveur : rien de durable ni de consultable en jeu, pas de pseudo de cible dans la télémétrie.
- Pas d'annulation (undo) ni de sauvegarde avant `ResetProfile` ou `GiveCash`.
- Pas d'écran pour `SetSkill` ; pas de commande pour retirer un objet, un gamepass, une aura ou de l'argent (valeurs négatives refusées).
- Pas de commande pour la nuit seule sans événement, pour la renaissance, la roue, les récompenses ou l'index.
- Le champ nombre accepte « 1.5M », « 2B » ; pas d'aperçu du résultat ni d'état actuel du joueur visé (argent, niveau).
- La cible hors serveur est impossible (aucun profil hors ligne) ; une seule cible à la fois.
- La mise en page téléphone n'est pas vérifiée (boutons de 44 px prévus seulement pour les replis construits par le code).
- Tests : banc a98 (88 vérifications, faux arbre), banc `admin-onglets` ; aucun test en vrai Play des onglets par un humain.
