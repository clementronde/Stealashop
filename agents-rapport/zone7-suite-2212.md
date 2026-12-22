# Lot « zone7-suite » (22/12)

Base `fa2a3c9f`. Statut : `Codé` · `Vérifié auto`. `Zone7` et `Zone7Dev` restent **false**. Aucun Play, rien poussé, rien écrit dans Studio.
Page pour Cantin (les cinq choix) : `docs/claude/notes/2026-12-22_zone7-cinq-choix.md`.

## En tête

- **Ce que le joueur verra** : rien tant que la zone 7 est éteinte. Allumée : le bandeau dit « First heist: x9 Speed forever! » en zone 7 (avant : x3), donc
  le même chiffre que le message, la pastille du HUD et le panneau du tapis ; la première rareté rapportée de la zone 7 donne de la Speed.
- **Valeurs existantes changées** : aucune.
- **V0** : (1) prime de première rareté de la zone 7 = **100 B** de Speed de base (2,5 T au HUD avec Void ×25) ; (2) le bandeau montre le total et non le ×3 de l'étape.
- **À poser par le chef** : bloc A avant d'allumer la zone 7 ; bloc B avant la zone 8. Les deux s'appliquent sur ce lot avec `git apply --ignore-whitespace` (vérifié avec `--check`).
- **Il manque chez Clément** : la liste de la Réserve (map, 2 magasins, 12 objets, colis, `PLOT_Treadmill_Japan`, `FX_Trail_Sakura`, `ICON_Trail_Sakura`,
  `Advice.SpeedBonus`, 3 couleurs d'Index). À ajouter : **`UI_Icon_Zone7`** (`IndexController.luau:2145`) et, facultatif, le tag `StoreSmashDecor` sur le décor
  extérieur des deux magasins (`Config/StoreSmash.luau:17`), sinon il ne bouge pas à la casse.
- **Risque pour le joueur** : nul zone 7 éteinte. Sans le bloc A, zone 7 allumée : faux « Zone 6 robbed! » pour certains vieux profils, et une ouverture en zone 7 qui
  affiche « 1 IN 240 » pour le renard juste après des milliards en zone 6.
- **Seul un humain peut juger** : la poursuite au panneau de la zone 7 (aucune rampe réglée pour elle, comme les zones 4 et 5).

## Ce qui est codé

| Fichier | Changement |
| --- | --- |
| `src/shared/Config/Index.luau` | Récompense d'une zone = une ligne de données (zone fermée ignorée, zone ouverte sans ligne : refus au chargement) ; prime de la zone 7, présente seulement zone ouverte |
| même fichier, `FindsFromIndex` | Un vieux profil qui a les Toilettes en or ne perd plus la prime du renard : un Secret sans zone n'est plus compté dans une zone qui range le sien |
| `src/client/Controllers/ZoneBannerController.luau` | Bandeau au total : ×3 en zone 6, ×9 en zone 7 ; déjà gagné : le total actuel du joueur |
| `tools/ironix/bancs/zone7prep-banc/` | 4 cas neufs, 5 mutants neufs, vrai `IndexService` |

`IndexService`, `NextZoneService` et `NextZoneController` : lus, rien n'y suppose six zones, non modifiés.

**Prime de 100 B, le calcul** : même règle que les zones 1 à 6 (`agents-rapport/seuils-2212.md`, C : une minute du tapis qu'on a en milieu de zone).
Tapis niveau 26, le plus haut avec la zone 7 : 360 × 2^25 = 12,08 B par minute, × 9 du record = 108,7 B, arrondi à 100 B, soit 0,08 % du panneau (120 T).
Vérification de la règle : zone 6, niveau 25, 360 × 2^24 = 6,04 B pour 6 B en jeu. La prime de la zone 6 ne bouge pas ; zone 7 allumée elle ne vaut plus que 20 s de tapis (× 3).

**Les 4 cas** : leur liste n'est écrite nulle part (docs, git, anciennes sessions) ; je les ai donc choisis.
1. Vieux profil sans record : pas de faux « Zone 6 robbed! », le vrai braquage suivant est annoncé une fois.
2. Bandeau, message, pastille et panneau du tapis disent le même chiffre aux records 5, 6 et 7.
3. Prime de première rareté, zones 1 à 7, versée une fois ; profil avec les Toilettes ; objet de zone 7 sorti d'un magasin de zone 6.
4. Index de la zone 7 : rien à réclamer avant 11 sur 11, un seul message, renard ensuite sans second message, récompense donnée une fois.

## A. À poser avant d'allumer la zone 7

Le faux message vient de `TrainingService.luau:335` : l'attribut est posé à 1 tant que `BestHeistZone` est absent, puis passe à 3 quand `RewardService.initHeistZone` le
remplit. Correctif : attendre que le record soit connu. **Pas encore dans `src/`** : le banc le pose sur sa copie et le dit à chaque lancement ; il prendra le vrai fichier ensuite.
Les échelles d'affichage de la chance s'arrêtent à la zone 6 : une ligne de plus chacune, même pas de ×100 (V0). Zone 7 éteinte, ces lignes ne sont jamais lues.

```diff
diff --git a/src/server/Services/TrainingService.luau b/src/server/Services/TrainingService.luau
index 8ea9a0a..ca552c1 100644
--- a/src/server/Services/TrainingService.luau
+++ b/src/server/Services/TrainingService.luau
@@ -334,3 +334,4 @@ local function publishZoneBonus()
 		local data = DataService.Get(player)
-		if data ~= nil then
+		-- Record pas encore connu (vieux profil, rempli par RewardService) : rien, sinon un faux « Zone 6 robbed! ».
+		if data ~= nil and type((data :: any).BestHeistZone) == "number" then
 			local bonus = zoneBonusOf(player)
diff --git a/src/shared/Config/Lockpick.luau b/src/shared/Config/Lockpick.luau
index 19ec6a3..24a3df0 100644
--- a/src/shared/Config/Lockpick.luau
+++ b/src/shared/Config/Lockpick.luau
@@ -74,3 +74,3 @@ local Lockpick = {
 		-- montrée de la vraie luck (que montre la cinématique qui suit), jamais plus belle. V0 (agent L-912, 15/12).
-		ZoneUnits = { 1, 100, 10_000, 1_000_000, 100_000_000, 10_000_000_000 },
+		ZoneUnits = { 1, 100, 10_000, 1_000_000, 100_000_000, 10_000_000_000, 1_000_000_000_000 },
 		-- V0 proposé (07/12) : « plus les tests de précision passent, plus c'est dur ». Durée d'un tour de l'aiguille au
diff --git a/src/shared/Config/ShelfOpen.luau b/src/shared/Config/ShelfOpen.luau
index cc672eb..78e8775 100644
--- a/src/shared/Config/ShelfOpen.luau
+++ b/src/shared/Config/ShelfOpen.luau
@@ -198,2 +198,3 @@ local ShelfOpen = {
 			{ 10_000_000_000, 1_000_000_000_000 },
+			{ 1_000_000_000_000, 100_000_000_000_000 },
 		} :: { { number } },
@@ -207,2 +208,3 @@ local ShelfOpen = {
 			{ 5_000_000_000, 500_000_000_000 },
+			{ 500_000_000_000, 50_000_000_000_000 },
 		} :: { { number } },
```

Reste, non corrigé : un vieux profil dont les seules traces sont « a marché jusqu'en zone 6 » (`RewardService.luau:1402-1405`, `ZonesReached`) reçoit le record 6, donc le ×3
sans avoir braqué. Déjà le cas pour les cadeaux ; à laisser, sauf avis de Cantin.

## B. À poser avant la zone 8 (ensuite, une zone = des lignes de données)

```diff
diff --git a/src/shared/BoxModel.luau b/src/shared/BoxModel.luau
index fa3db74..31d21de 100644
--- a/src/shared/BoxModel.luau
+++ b/src/shared/BoxModel.luau
@@ -56,3 +56,3 @@ local ZONE_COUNT: number = (function(): number
 		if ok and type(result) == "table" and type((result :: any).ZoneOdds) == "table" and (result :: any).ZoneOdds[7] ~= nil then
-			return 7
+			return #(result :: any).ZoneOdds
 		end
diff --git a/src/shared/Config/Cosmetics.luau b/src/shared/Config/Cosmetics.luau
index 4fc7cd1..1296671 100644
--- a/src/shared/Config/Cosmetics.luau
+++ b/src/shared/Config/Cosmetics.luau
@@ -188,6 +188,11 @@ end
 local ZONE7: boolean = TRAILS_21 and ECO ~= nil and type(optional("Rarities").ZoneOdds) == "table" and optional("Rarities").ZoneOdds[7] ~= nil
-local ZONE7_TRAIL_ID = "Sakura"
+local ZONE_TRAIL_IDS: { [string]: boolean } = {}
 if ZONE7 then
-	local sakura: Cosmetic = { Id = ZONE7_TRAIL_ID, Kind = "Trail", Order = 22, DisplayName = "Sakura", Multiplier = 40, Price = 20_000_000_000_000_000, TargetZones = { 7, 7 }, Texture = "FX_Trail_Sakura", Color = Color3.fromRGB(255, 160, 205) }
-	table.insert(Trails, sakura)
+	local zoneTrails: { Cosmetic } = { -- [zone − 6] : un trail de plus par zone ouverte
+		{ Id = "Sakura", Kind = "Trail", Order = 22, DisplayName = "Sakura", Multiplier = 40, Price = 20_000_000_000_000_000, TargetZones = { 7, 7 }, Texture = "FX_Trail_Sakura", Color = Color3.fromRGB(255, 160, 205) },
+	}
+	for index = 1, #optional("Rarities").ZoneOdds - 6 do
+		table.insert(Trails, zoneTrails[index])
+		ZONE_TRAIL_IDS[zoneTrails[index].Id] = true
+	end
 end
@@ -212,3 +217,3 @@ for _, list in { Auras, Trails, retired } do
 		-- équivalente). Les multiplicateurs ne dépendent pas de la table.
-		if ECO ~= nil and cosmetic.Id ~= ZONE7_TRAIL_ID then
+		if ECO ~= nil and not ZONE_TRAIL_IDS[cosmetic.Id] then
 			-- L-661 : les 16 trails ajoutés ont leurs prix à part (Config/Economy, Trails21Prices), lus seulement allumé.
diff --git a/src/shared/Config/Items.luau b/src/shared/Config/Items.luau
index e8f33bc..31f5241 100644
--- a/src/shared/Config/Items.luau
+++ b/src/shared/Config/Items.luau
@@ -1259,3 +1259,3 @@ for zone, categories in CATALOG do
 		for _, entry in category.Items do
-			assert(string.sub(entry.Id, 1, 3) == `Z{zone}_`, `Config.Items : {entry.Id} écrit en zone {zone}`)
+			assert(string.sub(entry.Id, 1, #`Z{zone}_`) == `Z{zone}_`, `Config.Items : {entry.Id} écrit en zone {zone}`)
 			assert(written[entry.Id] == nil, `Config.Items : ItemId en double {entry.Id}`)
diff --git a/src/shared/Config/Upgrades.luau b/src/shared/Config/Upgrades.luau
index a25206e..e8e4418 100644
--- a/src/shared/Config/Upgrades.luau
+++ b/src/shared/Config/Upgrades.luau
@@ -92,3 +92,3 @@ end
 local ZONE7: boolean = ECO ~= nil and type(optional("Rarities").ZoneOdds) == "table" and optional("Rarities").ZoneOdds[7] ~= nil
-local ZONE7_TREADMILL_COST = 13_000_000_000_000_000
+local ZONE_TREADMILL_COSTS: { number } = { 13_000_000_000_000_000 } -- [zone − 6] : un niveau de plus par zone ouverte
 
@@ -105,3 +105,3 @@ if ECO ~= nil then
 				local costs: { number } = table.clone(ECO.TreadmillCosts)
-				table.insert(costs, ZONE7_TREADMILL_COST)
+				table.move(ZONE_TREADMILL_COSTS, 1, #optional("Rarities").ZoneOdds - 6, #costs + 1, costs)
 				upgrade.Costs = costs
diff --git a/src/shared/Net/Definitions.luau b/src/shared/Net/Definitions.luau
index 95b8546..c41df6a 100644
--- a/src/shared/Net/Definitions.luau
+++ b/src/shared/Net/Definitions.luau
@@ -1588,3 +1588,3 @@ do
 					if (arg.Name == "scaleZone" or (def.Name == "Disguise" and arg.Name == "zone")) and arg.Max == 6 then
-						arg.Max = 7
+						arg.Max = #odds
 					end
```

Essayé en mémoire : sans le bloc B, un monde à 12 zones est refusé au chargement (« Z10_… écrit en zone 10 ») ; avec lui et des lignes de données, `Config`, `Net` et `BoxModel` se
chargent à 8 et à 12 zones (12 zones, 145 objets, 38 colis, tapis 31, 27 trails, remotes jusqu'à 12). Zones 1 à 7 : aucune différence sur 10 543 et 11 327 lignes comparées.

**Les lignes à écrire pour chaque zone de plus** : `Rarities.ZONE_ODDS[z]` · objets, `CATALOG_V3[z]`, `LAYOUT_V3[z]` (`Items.luau:1106`) · la zone (`Zones.luau:285`) · prix du tapis et
modèle (`Upgrades`, `TreadmillLevelVariants`) · trail (`Cosmetics`) · arme (`Tools`, `Economy`) · récompense et prime (`Index`, `REWARDS` et `FIND_SPEED`) · `BoxModel.ByZone` ·
`ShelfOpen.ZoneDisplay` (2 lignes) et `Lockpick.ZoneUnits` · couleurs d'Index. Un interrupteur par zone reste à créer : `Rarities.luau:50` n'en connaît qu'un.

## C. Tout ce qui suppose encore six zones

**Gêne la zone 7** (rien n'empêche de l'allumer, mais c'est visible)

| Où | Effet | Suite |
| --- | --- | --- |
| `TrainingService.luau:335` | Faux message d'un vieux profil | Bloc A |
| `ShelfOpen.luau:192-208`, `Lockpick.luau:75` | Chances affichées sans échelle en zone 7 | Bloc A |
| `IndexController.luau:2151-2158` | 6 couleurs d'en-tête : la zone 7 garde celles de la maquette | `[7] = { fond, haut, bas }`, couleurs de Clément |
| `Badges.luau:115` | « End of the Street » pour la zone 6, qui n'est plus la fin | Le badge marche ; nom à revoir par Cantin |

**Bloque ou fausse la zone 8**

| Où | Effet | Suite |
| --- | --- | --- |
| `Net/Definitions.luau:1589` | Remotes bornés à 7 | Bloc B |
| `BoxModel.luau:57` | Colis de zone comptés jusqu'à 7 | Bloc B |
| `Upgrades.luau:93, 106` ; `Cosmetics.luau:189-193, 213` | Un seul niveau de tapis et un seul trail en plus | Bloc B |
| `Items.luau:1260` | Refuse `Z10_…` (zone 10) | Bloc B |
| `Contract/Attributes.luau:9` | `Zone` au plus 7 | `Max = 8` (ou 12) quand Clément commence la map |
| `KeptOdds.luau:21` | Cote gardée plafonnée à 1e15 ; la zone 8 monte à 5e15 | `Max = 9e15` pour la zone 8 ; au-delà, l'échelle ×100 dépasse les entiers exacts dès la zone 9 : à revoir |
| `LuckTiers.luau:11`, `UnboxPlan.luau:1513` | Pas de suffixe au-delà de T : « 5000T » | Ajouter Qa, Qi |
| `Rewards.luau:227`, `WeeklyLeaderboard.luau:81-82`, `ArmoredVan.luau:76` | Excluent Secret, pas Divin | Zone 12 : `Exclude = { "Secret", "Divine" }` |

**Sans effet** (volontaire, ou suit déjà `Config/Zones`)

- Voulu : `Formulas.luau:148` (bonus à partir de la 6), `Zones.luau:301` et `AdvicePanel.luau:70` (zone 6 à deux), `Economy.luau:227` (Toilettes au revenu de la zone 6).
- Événements qui ignorent la zone 7, V0 à garder tant qu'elle est neuve : camion `TruckEvent.luau:44`, pluie `ItemRain.luau:25`, tour `FortuneTower.luau:110`, fourgon `ArmoredVan.luau:205`.
- Réglages avec repli : lampe des vigiles `Guards.luau:328` (zone 7 = 25 studs, comme la 6), `DarknessByZone`, passants `Passerby.luau:28`, rampe `Chase.luau:389, 401`, décor `StoreSmash/Decor.luau`.
- Mesures : `FunnelService.luau:96` et `Funnels.luau:62-68` s'arrêtent à la zone 6 ; `TelemetryService` suit déjà la zone 7.
- Renaissance, éteinte : `Economy.luau:316`, `Rebirths.luau:143-224`.
- Anciens écrans d'Index : `Contract/UI.luau:298, 1433` ; l'écran actif suit `Index.ZoneCount`.
- Textes et commentaires « 1 à 6 » : `Admin.luau:128`, `GuardService.luau:6054` (avertissement de la sortie), `Types/*`, `Telemetry.luau:90`, `Tags.luau:7`, `Disguise.luau:121`.

À savoir : zone 7 allumée, un joueur au record 6 reçoit des colis de zone 7 par les cadeaux « zone suivante » (Épique 60, Légendaire 30, Mythique 10), le fourgon et le classement de la semaine.
Le plus petit objet de la zone 7 rapporte 15,6 B$/s, dix fois l'Armure spartiate.

## Preuves

- **Lanceur**, commit `3459adca`, `src` `d3082a7f` : « Validation : OUI », 7 SUCCES. `zone7prep` 400 vérifications (280 avant), `rarete2212` 465, `indexf2r` 419, `zone7` 135,
  `hudmaskintent` 62 (deux fois), `indextool` 13 ; 0 échec. Une seule attente existante changée, exprès : le bandeau de la zone 7, x3 → x9.
- **À lire avec** : le vert de `zone7prep` sur le faux message porte sur la copie corrigée par le banc, pas encore sur `src/` (bloc A).
- **Mutants** : 14 sur 14 rouges, dont 5 neufs (`prime`, `vieux`, `fermee`, `bandeau`, `faux`). `bonus` et `fermee` échouent sur des vérifications puis arrêtent le banc avant la fin.
- **Zones 1 à 6 identiques** : 12 tables de `Config` (dont `Index`, `Items`, `Zones`, `Economy`), couples de première rareté de chaque objet et textes du bandeau, base contre lot : 10 543 lignes, 0 différence, zone 7 éteinte, jeu DEV et autre jeu.
  Zone 7 allumée : les textes du bandeau (zone 7 ; et zone 6 pour un joueur au record 7), la prime et les couples de la zone 7.
- **Blocs A et B posés sur une copie** : seules différences, les 5 nombres de la zone 7 du bloc A. Échelles de la zone 7 avec le bloc A : renard « 1 IN 1,7T » (17 B pour la même cote en zone 6).
- **Typecheck** : 28 / 1, require inconnus 0, aucune différence, base contre lot puis lot contre lot + A + B.
- **Simulateur** : étude `zones712-2212`, 101 parties. Elle ne se lance plus sur `src` d'aujourd'hui (`monde.luau` cherche un texte de `Items` changé par la zone 7) ; jouée sur le `src` de `a51521b2`,
  elle redonne les chiffres de la note de calage (zone 7 à 23 h 11, étape de 3 h 40). Variantes : ×3 dès le départ ; panneau de la zone 7 à 30,5 T.
- **Supposé, non prouvé** : l'affichage réel de l'ouverture en zone 7 (calcul seul, pas de rendu) ; la poursuite.
