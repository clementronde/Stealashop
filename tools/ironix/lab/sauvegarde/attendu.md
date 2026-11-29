# Essai de sauvegarde du LAB : résultats attendus (écrits avant l'essai, 29/11)

Essai décidé par Cantin le 29/11 : une **ancienne sauvegarde** garde-t-elle ses objets, son solde et nos traces d'achats après la **conversion** (économie `EconomyBT`, catalogue `ItemsV3`), la **sauvegarde**, puis un **deuxième chargement dans une nouvelle session serveur** ? Un objet est-il perdu ou dupliqué ? Le solde est-il converti une deuxième fois ?

Aucun nombre de cette page n'a été obtenu en appelant une fonction de conversion du jeu. Chacun vient d'une table de `Config` (le code fait foi pour les valeurs) et d'une propriété déjà vérifiée par un banc : banc a486 (`tests.profils.luau`, propriétés A5 et B1), banc a429 dans sa version a497 (table `SPOT` des paires de renommage), banc a497 (le Pot de nouilles devient le Jelly Double-Decker).

## 1. Le profil fabriqué (`profil-ancien.json`)

**Format ancien choisi** : un profil tel que la PROD l'écrit aujourd'hui, `EconomyBT` et `ItemsV3` coupés. C'est exactement ce que la V1 trouvera chez un joueur d'avant :

- `Version` = 8 : la version du schéma n'a pas bougé depuis le 09/11 (`CURRENT_VERSION = 8`). `EconomyBT` et `ItemsV3` ne changent pas la version ;
- **pas de champ `Economy`** (absent = table 1, `EconomyProfile.ProfileVersion`), pas d'`EconomyBackup` ;
- `ItemCatalog` = 2 et les **ItemId du catalogue v2** ;
- les champs plus récents que la v8 que le gabarit pose déjà chez tout le monde : `ShopLayout` = 1, `DefensesRetired` = false, `PendingGrants` = {}, `WeeklyBoard`, `IndexMutations`, `Rebirths`, `Diamonds`.

Contenu : 9,9M $ (table 1), Speed 100M (zone 5 ouverte), tapis niveau 12, 6 armes jusqu'à la hache, 4 auras, aucun trail, 8 objets de 6 raretés (2 Trônes en or identiques, la Clé du coffre ultime sur le présentoir 1, le Chat porte-bonheur doré au coffre-fort), 3 reçus Robux déjà traités, 2 gamepass en cache, le pack de départ, 30 s d'« Ouvrir maintenant », 3 100 $ hors ligne en attente du Claim, un record de revenu de 12 000 $/s.

Les nombres ont été choisis pour que l'attendu soit **exact** : le solde vaut le prix de la hache, la Speed le panneau de la zone 5 et l'argent en attente le prix du pied-de-biche, trois repères de la conversion. Aucun trail n'est possédé (multiplicateur 1, sans division). Chaque objet a déjà un poids (rien à peser) et aucune mutation. Pas de nœud `Bodyguards` ni `DoorGuard` dans l'arbre (a515 ne retire rien). `Offline.LastSeenAt` = 0 (aucun gain hors ligne au 1er chargement). `Tutorial.Done` = true (aucun don du tuto).

**Enveloppe ProfileStore** (module du dépôt, version 1.0.3, « Saved profile structure ») : la valeur de la clé est

```
{ Data = <profil-ancien.json>,
  MetaData = { ProfileCreateTime = <maintenant>, SessionLoadCount = 0, LastUpdate = <maintenant>, MetaTags = {} },
  RobloxMetaData = {}, UserIds = { <UserId> }, GlobalUpdates = { 0, {} } }
```

sans `ActiveSession` (aucune session ouverte : le 1er Play la prend tout de suite). `ecrire.luau` l'écrit par `SetAsync(clé, enveloppe, { UserId })`, comme ProfileStore (`UpdateAsync` qui renvoie aussi les UserIds).

**Magasin et clé** : magasin dédié `PlayerData_LABTEST_SAUVEGARDE1_20261126` du jeu LAB, clé `Player_<UserId du compte connecté à Studio>` (la clé que `DataService` lit, `Player_<UserId>`). Le profil LAB habituel (`PlayerData_TEST_20261126`) n'est ni lu ni écrit par l'essai. Le nom finit par les mêmes chiffres que le magasin habituel : `GameEnv.TestDataSuffix` reste `_T20261126`, donc les classements du LAB ne changent pas de nom pendant l'essai.

**Réglage temporaire** (indispensable) : `DataService` lit les profils du LAB dans `GameEnv.TestStoreName`, fixé dans le code. Dans la **place LAB seulement** (pas dans `src/`, pas de Script Sync sur le LAB), `ecrire.luau` remplace dans `ReplicatedStorage.Shared.Config.GameEnv` la ligne `local TEST_STORE_NAME = "PlayerData_TEST_20261126"` par le nom du magasin dédié (avec un commentaire « ESSAI SAUVEGARDE »), par `ScriptEditorService:UpdateSourceAsync`. `nettoyer.luau` remet la ligne d'origine et vérifie la taille du module (3 699 octets à `40036831`). **Ne pas publier le LAB entre les deux.**

## 2. Réglages attendus dans le Play du LAB

| Réglage | Attendu | D'où |
| --- | --- | --- |
| `GameEnv.IsLab`, `GameEnv.IsTest` | true, true | `Config/GameEnv` (LAB traité comme TEST) |
| `DataService.GetStoreName()` | `PlayerData_LABTEST_SAUVEGARDE1_20261126` | réglage temporaire |
| `Features.EconomyBT` / `EconomyBTDev` | false / true → `Economy.Version` = 2 | `Config/Features`, `Config/Economy.versionFor` (LAB = jeu « DEV ou TEST ») |
| `Features.ItemsV3` / `ItemsV3Dev` | false / true → `Items.Version` = 3 | `Config/Features`, `Config/Items` |
| `Features.WeightIncomeV2` / `WeightIncomeV2Dev` | false / true → `Economy.WeightIncomeV2` = true | `Config/Economy` : la table 2 est alors `TABLE_2_WEIGHT_V2` (prix refaits, Speed inchangée) |
| `Features.RobuxShop` | false | la boutique Robux coupée : aucun appel à `UserOwnsGamePassAsync`, le cache des gamepass n'est pas réécrit |
| `ProfileStore.DataStoreState` | `Access` | sinon mode mock : rien n'est sauvegardé, l'essai ne vaut rien (les scripts s'arrêtent) |

Si `session1.luau` relève `WeightIncomeV2` = false, prendre la colonne « sans poids V2 » ci-dessous. Si `Economy.Version` ≠ 2 ou `Items.Version` ≠ 3, l'essai ne teste pas la V1 : l'arrêter.

## 3. Après le 1er chargement (session 1)

| Champ | Ancien | Attendu | D'où vient le nombre |
| --- | --- | --- | --- |
| `Version` | 8 | 8 | aucune migration (`CURRENT_VERSION` = 8) |
| `Economy` | absent (table 1) | **2** | `switchEconomy` écrit la table du serveur |
| `EconomyBackup.From` / `.To` | absent | 1 / 2 | `EconomyProfile.Convert` |
| `EconomyBackup.Before.Cash` | | 9 900 000 | l'ancien solde |
| `EconomyBackup.After.Cash` | | **800 000 000 000 000** (800T) ; sans poids V2 : 160 000 000 000 000 (160T) | 9,9M = prix de la `FireAxe` en table 1 ; `FireAxe` en table 2 poids V2 = 800e12 (table 2 seule : 160e12) dans `Config/Economy.ToolPrices` ; banc a486 A5 : « le prix d'une arme donne exactement le prix de la même arme » |
| `Cash` | 9 900 000 | ≥ `EconomyBackup.After.Cash` (égal, plus ce que les plaques ont pu verser avant le relevé) | le solde ne bouge ensuite que par `AddCash` / `SpendCash` |
| `EconomyBackup.Before.Speed` / `After.Speed` | | 100 000 000 / **19 000 000 000** | 100M = panneau de la zone 5 en table 1 ; 19e9 = panneau de la zone 5 en table 2 (`SpeedRequired`, le même avec ou sans poids V2) ; banc a486 B1 « panneau → panneau exactement » ; aucun trail : ×1 |
| `Stats.Speed` | 100 000 000 | ≥ 19 000 000 000 | |
| `EconomyBackup.Before.OfflinePending` / `After.OfflinePending` | | 3 100 / **1 900 000** ; sans poids V2 : 550 000 | 3 100 = prix du `Crowbar` en table 1 ; `Crowbar` table 2 poids V2 = 1 900 000 (table 2 seule : 550 000) ; A5, puis arrondi vers le bas (entier : inchangé) |
| `Offline.Pending` | 3 100 | = `After.OfflinePending` (aucun gain hors ligne : `LastSeenAt` = 0) | |
| `EconomyBackup.Before.BestIncome` / `After.BestIncome` | | 12 000 / **non prédit**, plus grand que 12 000 | record × rapport des revenus de l'objet exposé dans les deux tables (`Formulas.ItemIncomeIn`) : aucune valeur validée, on ne le calcule pas ; seul contrôle : > 12 000 (s'il reste à 12 000, le rapport n'a pas pu se calculer : à noter, ce n'est pas un écart de sauvegarde), puis identique au 2e chargement |
| `EconomyBackup.*.WeekBestIncome` | | absent | `WeeklyBoard.BestIncome` = 0 n'est pas converti |
| `ItemCatalog` | 2 | **3** | `switchCatalog` |
| Objets (uid → ItemId) | voir ci-dessous | voir ci-dessous | banc a429 (version a497), table `SPOT` |
| nombre d'objets, uid | 8 | **8, les mêmes uid** | `switchCatalog` renomme sur place, sans créer ni retirer |
| `Weight`, `Zone`, `Source`, `At` de chaque objet | | inchangés | ni le catalogue ni l'économie ne les touchent ; poids déjà posés (`ItemWeight.Migrate` ne change rien) |
| `Display` | { "1" = …0007 } | identique | |
| `Vault` | { "1" = …0008 } | identique | |
| `Index` (clés) | 8 ItemId v2 | les 8 ItemId v3 de la table ci-dessous, mêmes dates | `switchCatalog` renomme les clés de l'index |
| `Tools.Owned` / `Equipped` | 6 armes / `FireAxe` | identiques | « objets, armes, auras… ne sont jamais touchés » (`EconomyProfile`) |
| `Cosmetics.Auras` / `EquippedAura` | 4 auras / `Poison` | identiques | |
| `Upgrades.Treadmill` / `DisplaySlots` | 12 / 4 | 12 / 4 | les niveaux ne sont pas convertis |
| `ShopLayout`, `Rebirths`, `Diamonds`, `SkillTree` | 1, 0, 25, { Walls 2, BoxLuck 1 } | identiques | |
| `DefensesRetired` | false | **true** | a515 : posé une fois sur tout profil hors du magasin de PROD (n'arrivera pas en PROD) ; rien à retirer |
| `Purchases` | 3 reçus | **les 3 mêmes PurchaseId, mêmes dates** | `EconomyProfile` : « achats Robux » jamais touchés ; boutique coupée : aucun reçu nouveau |
| `PendingGrants` | {} | {} | |
| `Monetization.Passes` | DoubleCash, DoubleSpeed | **identiques** | `RobuxShop` coupé : le cache n'est pas réécrit |
| `Monetization.StarterPack` / `OpenNowCredit` | true / 30 | true / 30 | |
| `Tutorial.Done` | true | true | |

Renommage des objets (v2 → v3) :

| uid | Rareté | ItemId v2 | ItemId v3 attendu |
| --- | --- | --- | --- |
| …0001 | Commun | `Z1_CanetteDeSoda` | `Z1_ChocolatDeDubai` |
| …0002 | Commun | `Z4_Bague` | `Z4_LunettesDeStar` |
| …0003 | Peu commun | `Z4_LunettesDeStar` | `Z4_MicroDePopStar` |
| …0004 | Rare | `Z3_PcGamer` | `Z3_ProjecteurGalaxie` |
| …0005 | Légendaire | `Z6_TroneEnOr` | `Z6_BilletQuiCourt` |
| …0006 | Légendaire | `Z6_TroneEnOr` | `Z6_BilletQuiCourt` |
| …0007 (présentoir 1) | Mythique | `Z6_CleDuCoffreUltime` | `Z6_CerveauDore` |
| …0008 (coffre-fort) | Secret | `Secret_ChatPorteBonheurDore` | `Secret_ToilettesEnOr` |
| (index seulement) | | `Z1_PotDeNouilles` | `Z2_BusEnGelatine` (banc a497) |

Piège voulu : `Z4_LunettesDeStar` existe dans les deux catalogues. L'objet …0002 (Bague) doit devenir `Z4_LunettesDeStar` et **le rester** ; …0003 doit devenir `Z4_MicroDePopStar`. Un double renommage donnerait deux `Z4_MicroDePopStar`, et un objet en double à la place d'un objet perdu.

Sortie attendue au 1er chargement, pour la clé `Player_<UserId>` : une ligne `catalogue d'objets v2 → v3 (L-327) : 8 objet(s) ou colis et 8 entrée(s) de l'index renommé(s)`, une ligne `économie table 1 → table 2 : 4 montant(s) converti(s), 0 repris de la sauvegarde d'avant`, une ligne `défenses retirées` absente (rien à retirer), puis `profil Player_<UserId> chargé (v8)`, **sans** « mode mock ».

## 4. Entre le 1er chargement sauvegardé et le 2e chargement

La session 1 sauvegarde (sauvegarde demandée, confirmée par `LastSavedData`), puis fait partir le joueur : `DataService` libère le profil comme à toute sortie (écouteurs de départ, puis fin de session ProfileStore, verrou rendu). Le 2e Play est une nouvelle session serveur.

**Doit être identique** entre ce que la session 1 a écrit en dernier (lu brut dans le magasin) et le profil chargé par la session 2 :

- `Economy` = 2 et `ItemCatalog` = 3 (aucune 2e conversion, aucun 2e renommage) ;
- `EconomyBackup` **à l'identique** (même `From`, `To`, `Before`, `After`) ;
- `Cash` **au dollar près** (une reconversion multiplierait le solde par des millions : 800T passerait au-dessus de l'AngleGrinder de la table 1, puis par le rapport de la dernière arme) ;
- `Stats.Speed` ;
- les 8 mêmes uid avec les mêmes ItemId v3 (2 `Z6_BilletQuiCourt` exactement, un seul `Z4_LunettesDeStar`, un seul `Z4_MicroDePopStar`), mêmes poids, zones, sources et dates ; `Display` et `Vault` ;
- armes, auras, niveaux, `SkillTree`, `Rebirths`, `Diamonds`, `DefensesRetired` = true ;
- `Purchases` (les 3 mêmes reçus et dates), `PendingGrants` = {}, `Monetization.Passes`, `StarterPack`, `OpenNowCredit` ;
- les clés de l'index.

Et la sortie du 2e chargement ne contient **aucune** ligne « catalogue d'objets v… » ni « économie table … » pour cette clé.

**Peut bouger, sans être un écart** :

- `Cash` entre le 1er chargement et la fin de la session 1 : l'argent des plaques versé au départ (« Leave ») et ce que le joueur a ramassé ; il ne peut que monter ;
- `Offline.Pending` au 2e chargement : plus grand ou égal à la valeur sauvegardée (gain hors ligne entre les deux Play : la session 1 a noté `LastSeenAt` et le revenu au départ) ;
- `Offline.LastSeenAt`, `Offline.Income`, `Lifetime.PlaySeconds`, `Rewards`, `WeeklyBoard`, `Quests`, `Hotbar`, `ZonesReached`, `IndexMutations` : écrits pendant la partie par leurs services ;
- `Lifetime.BestIncome` : relevé tout seul par le revenu du moment (`LeaderboardService.TrackBest`) ; mais `EconomyBackup.After.BestIncome` ne bouge pas.

## 5. Achats : ce que l'essai vérifie et ce qu'il ne vérifie pas

- **Vérifié par cet essai** : la conservation de **nos données d'achat** dans le profil : les `PurchaseId` déjà traités (`Purchases`, qui rendent un reçu rejoué sans effet), les dons à refaire (`PendingGrants`), le cache des gamepass (`Monetization.Passes`), le pack de départ et le crédit d'« Ouvrir maintenant ».
- **Non vérifié par cet essai** : la **propriété réelle d'un gamepass**, que Roblox seul confirme (`MarketplaceService:UserOwnsGamePassAsync`, lu par `MonetizationService` à l'arrivée quand la boutique Robux est allumée). Le LAB a la boutique coupée et les achats coupés ; le cache `Passes` n'y est jamais relu auprès de Roblox. En PROD, à l'arrivée, la réponse de Roblox remplace ce cache (un gamepass remboursé s'arrête).

## 6. Effets de bord de l'essai sur les données du LAB

- Écrit : la seule clé `Player_<UserId>` du magasin dédié (le profil fabriqué, puis ses sauvegardes normales par ProfileStore) ;
- comme tout Play du LAB : les classements du LAB (suffixe `_T20261126`, inchangé), le test d'accès de ProfileStore (`____PS`), les relevés habituels des services. Avec 800T $ et un Mythique exposé, le joueur peut apparaître en tête des classements du LAB : sans effet sur DEV, TEST ou PROD ;
- `nettoyer.luau` peut effacer la clé de test (`RemoveAsync` : la clé disparaît, ses anciennes versions restent lisibles 30 jours par Roblox), seulement si Cantin le veut.
