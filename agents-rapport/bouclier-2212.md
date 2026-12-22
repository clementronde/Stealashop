# Bouclier de base (L-981) : phase 1

Base 1f7fa224. Statut : `Codé`, `Vérifié auto` pour la phase 1 seule. **Ne pas publier sans la phase 2** : le DEV a `BaseShieldDev = true`, la porte est protégée, mais les prises au présentoir et au sol, et la sortie des intrus, attendent `PvPService` et `ShopGlassExit`.

## Ce qui est en place

- `src/shared/Config/BaseShield.luau` : attribut de parcelle `BaseShieldUntil` (heure serveur de fin, absent sans bouclier ; c'est ce que lira le dôme), essai 600 s, offres 1 h / 24 h / 72 h à 49 / 99 / 199 R$, textes, `FormatTime`, `Left(plot, now)`.
- `src/server/Services/BaseShieldService.luau` : fin en heures réelles dans le profil (`BaseShieldUntil`), essai une seule fois (`BaseShieldTrial`), `GrantFor(player, secondes)` pour le reçu, coups refusés, chute, reprise au retour, un seul `task.delay` par bouclier, aucune boucle.
- Panneau de la boutique : « SHIELDED 23h 59m » (`PvPController`). `RefusedHit` : raison « Shielded », donc pas d'impact.
- `Features` : `BaseShield` false / Dev true, `BaseShieldShop` false / Dev false. Rien n'est ajouté aux interrupteurs à chaud : un changement par Configs vaut au prochain serveur.
- Commande de chat admin sur soi-même, sur le modèle de `/bubble` : `/shield trial`, `/shield reset`, `/shield <secondes>`. Jeu DEV et Studio (place DEV ou non publiée) ; en PROD, TEST et LAB la commande n'est pas créée. Aucun changement d'`AdminService` ni du panneau n'est donc nécessaire pour les essais.

## V0 prises (changeables)

- Le premier coup sur la porte d'un autre joueur est **retenu** et affiche l'avertissement ; le suivant compte. L'avertissement revient après 30 s sans frapper cette porte. Sans ça, une porte presque cassée ferait tomber le bouclier avant le message.
- Vol subi alors qu'un bouclier est déjà actif (vol commencé avant) : l'essai n'est pas consommé, il reste pour un vol suivant.
- Seul celui qui casse la porte perd son bouclier. Un joueur sous bouclier qui vole par une porte cassée par un autre le garde (mots de Cantin : « casse la porte »).
- Vol fini après le départ de la victime : pas d'essai pour ce vol, il viendra au suivant.
- Bouclier fini pendant l'absence : un message au retour. Il part au chargement du profil, donc il peut passer sous l'écran de chargement.

## Façons d'ouvrir ou de vider une boutique

| Entrée | Phase 1 | Phase 2 |
| --- | --- | --- |
| Coups sur la porte (toute arme, coup spécial : tous passent par `WindowService.HitWindow`) | bloqué, au banc | |
| Présentoir (`StealItem`), y compris porte déjà ouverte ou intrus déjà dedans | **pas encore** | `shopRefusal` |
| Objet au sol (`StealFloorItem`) | **pas encore** | `shopRefusal` (même fonction) |
| Intrus dedans à l'activation | porte refaite, **pas encore sortis** | `ShopGlassExit.LetsWalkOut` |
| Crochetage | sans effet : n'ouvre que son propre objet ou un colis PNJ | |
| Équipements (gifle, taser, piège, menottes, lasso, ressorts) | sans effet : visent des joueurs, jamais porte ni objet | |
| `StoreHeistService`, `StoreSmashService` | sans effet : magasins PNJ seulement | |
| `AdminTargetService` (méga force) | sans effet : vitrines PNJ seulement | |
| Robot, agent de sécurité | sans effet : défendent, ne volent pas ; la boutique du bot n'a jamais de bouclier | |
| Mini-jeu du verrou (intrus enfermé 15 s) | **pas encore** : il peut prendre | `shopRefusal` |
| Vitre traversée ou trouée | sans effet : boutique non ouverte au vol | |
| Vol déjà parti avec l'objet | continue, comme demandé | |

Seule la première ligne est prouvée au banc ; les autres viennent de la lecture du code.

## Lignes prévues en phase 2

1. `src/server/Services/PvPService.luau`
   - à côté de `local PvP = require(Shared.Config.PvP)` : chargement protégé de `Config/BaseShield` (absent des anciens bancs) dans `BaseShieldCfg` ;
   - `shopRefusal`, juste après le bloc `beginnerSafe(victim)` :
     ```lua
     local shield = if victim and BaseShieldCfg then BaseShieldCfg.Left(plot, Workspace:GetServerTimeNow()) else 0
     if shield > 0 then
     	return "boutique sous bouclier (L-981)", "BaseShield", string.format(BaseShieldCfg.Messages.Refused, BaseShieldCfg.FormatTime(shield))
     end
     ```
   - `canBeHit` : rien, la porte est déjà refusée par l'accroche du service.
2. `src/shared/ShopGlassExit.luau` (pas dans la liste du brief) : `ShopGlassExit.Shielded(plot, now)`, et `LetsWalkOut` = `On() and not Locked(plot, now) and not Shielded(plot, now)`. C'est ce qui fait sortir les intrus comme sous le verrou.
3. `src/client/Controllers/ShopGlassExitController.luau` (pas dans la liste) : `local barred = … or ShopGlassExit.Shielded(plot, now)`.
4. `src/shared/Types/Profile.luau`, après `BrokePlayerDoor` : `BaseShieldUntil: number?` et `BaseShieldTrial: boolean?`, facultatifs, absents de `TEMPLATE`, sans changement de version.
5. `src/shared/Config/Monetization.luau`
   - `ProductKey` : `"BaseShield1h" | "BaseShield24h" | "BaseShield72h"` ; type `Product` : `ShieldSeconds: number?` ;
   - `local SHIELD_SHOP = switchOn("BaseShield") and switchOn("BaseShieldShop")` ;
   - 3 lignes dans `Products` : `Id = 0`, `Ready = SHIELD_SHOP`, `Tab = "Boosts"`, prix et durée lus dans `Config/BaseShield.Offers` ;
   - après `product.Id = ProductIds.Pick(…)` : une offre à `ShieldSeconds` et Id 0 passe à `Ready = false`, donc ni carte ni achat (sinon la carte dirait « Soon »). Pas de version cadeau.
6. `src/shared/Config/ProductIds.luau`, table `Dev` : les 3 clés à 0.
7. `src/server/Services/MonetizationService.luau`, sur le modèle de `Lock10`
   - `MonetizationService.BaseShield.problem(player, product)` : durée mal réglée, service absent ou coupé → reçu laissé à Roblox ;
   - `MonetizationService.BaseShield.grant(player, product)` : `GrantFor(player, product.ShieldSeconds)`, erreur si refusé (`PendingGrants`) ; pas de message ici, `GrantFor` le fait ;
   - une branche `elseif sale.product.ShieldSeconds ~= nil` à côté de chacune des deux branches `LockMinutes`.
8. `src/server/Services/AdminService.luau` (pas dans la liste) : `"BaseShieldUntil"` dans `PURCHASE_FIELDS`, et la même valeur gardée dans l'ancien chemin du RESET (`old.Purchases = purchases` …). Sans ça, un RESET efface du temps payé.

`Net/Definitions` et `WantedService` : rien à changer.

## Preuves

Banc `bouclierbase` (inscrit au lanceur, `planifier` : `[OK]`), sur les vrais `BaseShieldService`, `PvPService`, `WindowService`, `PlotService`, `CarryService` et `PvPController`. Bouchons : profil (copié au départ du joueur), tuto, temps de jeu, bot. Les heures et les jours sont simulés en avançant l'heure du serveur.

- `on` : essai jamais donné en tuto, en protection débutant ou sur un vol raté ; donné une seule fois, y compris après reconnexion ; aucune sauvegarde avec l'essai sans sa fin ; 200 coups refusés ; panneau ; fin à l'heure ; achats ajoutés (1 h + 24 h = 90 000 s), sans yield ; déconnexion de 80 000 s puis retour sur une autre parcelle avec la même date ; fin pendant l'absence ; parcelle suivante sans bouclier ; joueur en attente de parcelle ; avertissement puis chute ; bot sans effet ; ancien profil ; durées invalides.
- `off` : profil avec un bouclier → ni attribut, ni refus, ni message, ni écriture.
- `dev` et `prod` : valeurs du dépôt telles quelles ; allumé au DEV, `/shield` inerte en PROD.
- 13 mutants, tous attrapés, dont « une seule fois » (deux façons).

Non prouvé : le reçu rejoué, les prises et la sortie des intrus (phase 2) ; la reprise dans un autre serveur est simulée par un nouveau joueur avec le profil copié, pas par deux serveurs réels.

Lancements (lanceur, `--jobs 2`) :

- commit 78693c5a : `bouclierbase` et `a442` SUCCES, `Validation : OUI pour l'arbre src 10b4ec70` ;
- commit 63058414 : `pvp2112`, `refusedhit`, `wanted2212`, `verroupiege` SUCCES, `lockfor` ECHEC_JEU. Entre ces deux commits, seul `BaseShieldService.luau` a changé dans `src` ; ces bancs ne le chargent pas, je ne les ai pas relancés.
- `lockfor` est un rouge ancien : même échec, « verrou normal de 40 s (trouvé 0) », rejoué sur la base 1f7fa224.

Typecheck base / 78693c5a : ancien solveur 28 / 28, nouveau 1 / 1, require inconnus 0, aucune différence.

## Risque pour le joueur

- Temps payé perdu (RESET, ligne 8), ou bouclier tombé sans comprendre : d'où le coup retenu et le message.
- Bouclier payé qui laisse voler : c'est l'état actuel par une porte déjà ouverte, tant que la phase 2 manque.

## À jouer par un humain, après la phase 2 (DEV, 2 comptes, environ 10 min)

- Préparer : sur le compte A (admin), `/shield reset`, tuto et protection débutant finis.
- Faire : B vole un objet à A ; B retape sur la porte de A ; A quitte 2 min et revient ; A frappe la porte de B jusqu'à la casser.
- Observer : message « FREE shield » chez A ; porte refusée et temps restant chez B ; au retour, 2 min de moins ; avertissement au premier coup de A, puis bouclier perdu.
- Problème si : B prend encore un objet, le temps repart à 10 min, un second vol redonne un essai.
- Raccourcis : `/shield trial` sans vol, `/shield 60` pour voir la fin.
