# Renaissance (RebirthBT) et zone de référence (HeistZoneReference) : chemin de bout en bout

Essai de « code-explorer » demandé par Cantin le 07/12 (plan de sortie), fait le 08/12 en lecture seule sur main. Lignes de `src/`.

## Chemin

1. **Joueur** : bouton du HUD (`client/Controllers/HudController.luau:208`, `REBIRTH_ENABLED` l.97), écran UI_Rebirth, deux appuis sur ConfirmButton (Ready puis Confirm, `RebirthController.luau:332-356`). Le client calcule `canRebirth` (l.225-234) et refuse seul si l'attribut `RebirthZoneReady` est false (indice « zone N », l.310-313) ; sinon `Rebirth(tier.Level)` (l.355). `Rebirths.Enabled` faux : rien n'est branché (l.495).
2. **Remote** : `shared/Net/Definitions.luau:795-799` (`level` entier 1 à 1000, 1 appel/s), relié par `RebirthService.luau:692`.
3. **Décision** (`server/Services/RebirthService.luau:518-607`), refus dans l'ordre, chacun avec un Notify « Warning » :
   - désactivé, sans profil, `level ≠ faites + 1` (silencieux) ;
   - zone (l.535-542) : `BestHeistZone ≥ Rebirths.RequiredHeistZone`, 6 avec la table 2 (`Config/Economy.luau:265`, `Config/Rebirths.luau:87`) ;
   - porte un objet ou un colis, vol en cours, objet au sol ;
   - objet requis absent ;
   - argent + plaques < `tier.Cash` (l.561 ; `Economy.RebirthCash`, `Config/Rebirths.luau:250` : 120T à 55Qa table 2 seule, 250Qa à 300Qi avec WeightIncomeV2).
   Ce qui part : règle d'avant (`commit`, l.358-433) tout sauf 3 objets, l'index, l'arbre et les achats Robux ; règle « seul l'argent part » (`commitKeepAll`, l.439, `RebirthKeepAll`) : l'argent et l'objet requis.
4. **Profil** : `Rebirths = level` (l.428/466), `SpendCash` de tout le solde, `DataService.Save` (l.596). `BestHeistZone` facultatif (`shared/Types/Profile.luau:342`). Champ `Economy` converti au chargement dans les deux sens (`DataService.luau:812-875`).
5. **Après** : Notify « Rebirth N! Income xY », annonce, attribut `Rebirths`, revenu × (1 + 0,5 × renaissances) (`RebirthService.luau:619`, `Config/Rebirths.luau:105`, `296`), titre (`RebirthTitleController.luau:63`).

## Interrupteurs à allumer ensemble en PROD

| Interrupteur | Features.luau | PROD aujourd'hui | Rôle |
| --- | --- | --- | --- |
| `Rebirth` | l.36 | true | la renaissance existe |
| `EconomyBT` | l.717 | false | table 2 (sans elle : table 1, pas de verrou de zone) |
| `RebirthBT` | l.724 | false | montants de la table 2 (`Economy.RebirthAllowed`, l.417) |
| `HeistZoneReference` | l.1315 | false | écrit `BestHeistZone` (sans elle, personne ne peut renaître en table 2) |
| `RebirthKeepAll` | l.1228 | false | « seul l'argent part » (L-545) : les prix 250Qa à 300Qi sont calés pour elle |
| `WeightIncomeV2` | l.763 | false | prix 250Qa à 300Qi (sinon 120T à 55Qa) |
| `ItemsV3` | l.450 | false | catalogue des objets requis : à vérifier |

## Si un interrupteur manque

- `Rebirth` ou `RebirthBT` éteint (table 2) : bouton caché, remote ignoré, aucun message.
- `HeistZoneReference` éteint (table 2) : bouton verrouillé (« zone 6 »), serveur « Rob the zone 6 first! » (`RebirthService.luau:145`) : **personne ne peut renaître**.
- `EconomyBT` éteint : table 1, sans verrou de zone.
- `RebirthKeepAll` éteint : **la règle d'avant efface tout sauf 3 objets** (boîtes, coffre, réserve, présentoirs, outils, auras, trails ; l.390-424).

## `BestHeistZone`

Écrit seulement si `HeistZoneReference` est allumé (`RewardService.luau:1001`, `UnboxService.luau:613-614`). Absent : compté 0 (`RebirthService.luau:195-200`). Vieux profils : initialisé une fois au chargement (`RewardService.luau:964-987`) : plus haute zone des objets NPC sous antivol, sinon `ZonesReached` si `Lifetime.Heists > 0`, sinon 0. Approximation (l.961) : un objet de camion ou de fourgon peut compter comme un braquage. Joueurs connectés : au prochain chargement.

## Risques

- Tout le solde part (`SpendCash(data.Cash)`, l.430/468), pas seulement le coût : c'est la règle « l'argent part » (L-545). À afficher clairement au joueur.
- `RebirthKeepAll` à allumer avec `RebirthBT` : sinon perte d'objets.
- `EconomyBT` allumé en PROD convertit les profils au chargement ; l'éteindre les reconvertit.
- Clés `Feature_` du Creator Hub : prises au prochain serveur seulement (`Features.luau:716`).
