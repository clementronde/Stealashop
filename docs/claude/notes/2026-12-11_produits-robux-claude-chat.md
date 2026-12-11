# 28 produits Robux à créer : armes et trails (L-440, L-696, L-708)

Liste préparée le 11/12 pour Cantin, à donner à Claude Chat qui crée les produits sur le Creator Hub.

**Ce qui est prêt :**
- tous les prix sont dans le code (`Config/Monetization.ItemRobuxOffers`, prix de L-687) ;
- les 28 icônes existent dans le DEV (`ReplicatedStorage/Assets/Icons`, vérifié le 11/12).

**Icônes livrées par Clément (L-754)** : les 28 PNG sont dans `docs/claude/produits-robux/icones_28/`, sous les noms de la colonne « Icône ».

**Ce qui manque :**
- **les Ids**, qu'on récupère après la création.

---

## Consigne à coller dans Claude Chat

> Tu vas créer 56 produits développeur (Developer Products) sur le Creator Hub de Roblox (create.roblox.com) :
> - les 28 produits de la liste ci-dessous, **dans deux expériences** du groupe Roblox du studio ;
> - d'abord le **jeu DEV** (universe 10774974820, « Voler un magasin [DEV] »), puis le **jeu PROD** (universe 10774998269, place 121215476173365).
>
> **Chemin** : Creator Hub > Creations > l'expérience > Monetization > Developer Products > Create a Developer Product.
>
> Pour chaque produit, remplis exactement :
> - **Name** : la colonne « Nom » ;
> - **Description** : la colonne « Description » ;
> - **Price** : la colonne « Prix (Robux) » ;
> - **Icon** : le fichier PNG de la colonne « Icône » (dossier `icones_28` joint).
>
> **Règles :**
> - ne modifie, ne supprime et ne réutilise aucun produit qui existe déjà ;
> - ne touche à aucun autre réglage de l'expérience ;
> - si un produit du même nom existe déjà, ne le recrée pas : note son Id.
>
> **À la fin**, rends un tableau `Clé | Id DEV | Id PROD` avec les 28 clés de la liste, sans en oublier une.

| # | Clé (pour le code) | Nom | Description | Prix (Robux) | Icône (fichier) |
|---|---|---|---|---|---|
| 1 | WeaponCrowbar | Crowbar | Unlocks the Crowbar weapon forever. Hit harder, break windows faster. | 19 | ICON_TOOL_Crowbar.png |
| 2 | WeaponShovel | Shovel | Unlocks the Shovel weapon forever. Hit harder, break windows faster. | 29 | ICON_TOOL_Shovel.png |
| 3 | WeaponCactusClub | Cactus Club | Unlocks the Cactus Club weapon forever. Hit harder, break windows faster. | 29 | ICON_TOOL_CactusClub.png |
| 4 | WeaponPickaxe | Pickaxe | Unlocks the Pickaxe weapon forever. Hit harder, break windows faster. | 49 | ICON_TOOL_Pickaxe.png |
| 5 | WeaponShipOar | Ship Oar | Unlocks the Ship Oar weapon forever. Hit harder, break windows faster. | 49 | ICON_TOOL_ShipOar.png |
| 6 | WeaponHammer | Hammer | Unlocks the Hammer weapon forever. Hit harder, break windows faster. | 79 | ICON_TOOL_Hammer.png |
| 7 | WeaponAnchor | Anchor | Unlocks the Anchor weapon forever. Hit harder, break windows faster. | 79 | ICON_TOOL_Anchor.png |
| 8 | WeaponIcePick | Ice Pick | Unlocks the Ice Pick weapon forever. Hit harder, break windows faster. | 99 | ICON_TOOL_IcePick.png |
| 9 | WeaponSledgehammer | Sledgehammer | Unlocks the Sledgehammer weapon forever. Hit harder, break windows faster. | 99 | ICON_TOOL_Sledgehammer.png |
| 10 | WeaponFireAxe | Fire Axe | Unlocks the Fire Axe weapon forever. Hit harder, break windows faster. | 149 | ICON_TOOL_FireAxe.png |
| 11 | WeaponObsidianAxe | Obsidian Axe | Unlocks the Obsidian Axe weapon forever. Hit harder, break windows faster. | 149 | ICON_TOOL_ObsidianAxe.png |
| 12 | WeaponAngleGrinder | Angle Grinder | Unlocks the Angle Grinder weapon forever. Hit harder, break windows faster. | 199 | ICON_TOOL_AngleGrinder.png |
| 13 | WeaponChainsaw | Chainsaw | Unlocks the Chainsaw weapon forever. Hit harder, break windows faster. | 299 | ICON_TOOL_Chainsaw.png |
| 14 | WeaponMagmaHammer | Magma Hammer | Unlocks the Magma Hammer weapon forever. Hit harder, break windows faster. | 499 | ICON_TOOL_MagmaHammer.png |
| 15 | TrailWind | Wind Trail | Unlocks the Wind trail forever: x3 speed. | 49 | ICON_Trail_Vent.png |
| 16 | TrailSnow | Snow Trail | Unlocks the Snow trail forever: x3.3 speed. | 49 | ICON_Trail_Neige.png |
| 17 | TrailFootprints | Footprints Trail | Unlocks the Footprints trail forever: x3.7 speed. | 79 | ICON_Trail_Empreintes.png |
| 18 | TrailCandyCane | Candy Cane Trail | Unlocks the Candy Cane trail forever: x4 speed. | 79 | ICON_Trail_CanneSucre.png |
| 19 | TrailAurora | Aurora Trail | Unlocks the Aurora trail forever: x4.5 speed. | 99 | ICON_Trail_Aurore.png |
| 20 | TrailTurbo | Turbo Trail | Unlocks the Turbo trail forever: x5 speed. | 99 | ICON_Trail_Turbo.png |
| 21 | TrailLightningTrail | Lightning Trail | Unlocks the Lightning trail forever: x6 speed. | 149 | ICON_Trail_Eclair.png |
| 22 | TrailRainbow | Rainbow Trail | Unlocks the Rainbow trail forever: x7 speed. | 149 | ICON_Trail_ArcEnCiel.png |
| 23 | TrailComet | Comet Trail | Unlocks the Comet trail forever: x8 speed. | 199 | ICON_Trail_Comete.png |
| 24 | TrailLava | Lava Trail | Unlocks the Lava trail forever: x10 speed. | 199 | ICON_Trail_Lave.png |
| 25 | TrailHyperspace | Hyperspace Trail | Unlocks the Hyperspace trail forever: x12 speed. | 199 | ICON_Trail_Hyperespace.png |
| 26 | TrailGalaxyTrail | Galaxy Trail | Unlocks the Galaxy trail forever: x16 speed. | 299 | ICON_Trail_Galaxie.png |
| 27 | TrailPhoenix | Phoenix Trail | Unlocks the Phoenix trail forever: x20 speed. | 299 | ICON_Trail_Phenix.png |
| 28 | TrailBlackHole | Void Trail | Unlocks the Void trail forever: x25 speed. | 299 | ICON_Trail_TrouNoir.png |

---

## Notes pour Cantin (pas pour Claude Chat)

- **Noms et descriptions** : V0 du chef code. Les noms sont ceux du jeu ; les multiplicateurs des trails sont ceux de `Config/Cosmetics`. Les descriptions sont en anglais, comme tous les textes du jeu.
- **Icônes déjà dans le jeu.** Asset ID de l'image, au cas où Clément n'a plus le PNG :

  | Armes | Asset ID | Trails | Asset ID |
  |---|---|---|---|
  | Crowbar | 109096500262207 | Vent | 86966267282784 |
  | Shovel | 123283405290441 | Neige | 82637592101774 |
  | CactusClub | 82576497416607 | Empreintes | 109913678528067 |
  | Pickaxe | 106815231412122 | CanneSucre | 72007593165666 |
  | ShipOar | 101981996335860 | Aurore | 79196324926526 |
  | Hammer | 103484440763586 | Turbo | 122430342248668 |
  | Anchor | 115817873136774 | Eclair | 104436760465892 |
  | IcePick | 131138719817259 | ArcEnCiel | 115160569392686 |
  | Sledgehammer | 74500642147030 | Comete | 84850151471310 |
  | FireAxe | 104368891687960 | Lave | 126546788082317 |
  | ObsidianAxe | 88665773891908 | Hyperespace | 99735612788711 |
  | AngleGrinder | 73318251480510 | Galaxie | 123228185235157 |
  | Chainsaw | 86210567077049 | Phenix | 138215562356839 |
  | MagmaHammer | 105995405416711 | TrouNoir | 118866865430957 |

- **Après la création**, donne le tableau des Ids au chef code. Il pose :
  - l'Id PROD dans le champ `Id` de chaque ligne de `Config/Monetization.ItemRobuxOffers` ;
  - l'Id DEV sous la même clé dans `Config/ProductIds.Dev`.

  Ensuite le contrôle PROD (`prod-check`) repasse au vert. Règle : un Id posé ne se supprime ni ne se réutilise jamais.
- **Autre voie** : le chef code peut créer ces produits lui-même par Open Cloud, avec l'outil Roblox Studio. Il faut ton accord, puisque c'est la PROD, et une clé d'API du groupe avec le droit « developer products ».
- **Rappel des V0 de L-696** :
  - les 7 premiers rangs de chaque famille ne sont pas vendus en Robux, donc pas de produit ;
  - un objet déjà possédé à l'arrivée du reçu n'est pas redonné, et Roblox garde l'achat en attente (`NotProcessedYet`).

---

## Deuxième consigne pour Claude Chat : icônes et noms des gamepasses et produits déjà en PROD (L-754)

Clément a vérifié le 11/12 que, dans le jeu PROD, ces gamepasses et produits ont encore l'icône grise par défaut de Roblox. Les images sont dans `docs/claude/produits-robux/icones_gamepasses_produits/`.

> Dans le jeu **PROD** (universe 10774998269), sur le Creator Hub (Monetization > Passes, puis Developer Products) :
> - remplace l'icône de chaque objet ci-dessous par le fichier indiqué ;
> - pour les 5 gamepasses marqués « renommer », remplace aussi le nom ;
> - ne change ni les prix, ni les descriptions, ni rien d'autre ;
> - à la fin, dis ce qui a été fait, objet par objet.

| Type | Id PROD | Nom actuel | Nouveau nom | Icône (fichier) |
|---|---|---|---|---|
| Gamepass | 2098559046 | ×2 Cash | (inchangé) | GP_DoubleCash.png |
| Gamepass | 2099849032 | ×2 Training | **×4 Speed** (à confirmer, voir plus bas) | GP_DoubleTraining.png |
| Gamepass | 2101984255 | ×2 Speed | (inchangé) | GP_DoubleSpeed.png |
| Gamepass | 2099027027 | Auto Collect | (inchangé) | GP_AutoCollect.png |
| Gamepass | 2099039016 | Fast Open | (inchangé) | GP_FastOpen.png |
| Gamepass | 2099033063 | +4 Displays | (inchangé) | GP_ExtraStands.png |
| Gamepass | 2109367253 | ×8 Training | **×8 Speed** | GP_TrainingTier8.png |
| Gamepass | 2108941461 | ×16 Training | **×16 Speed** | GP_TrainingTier16.png |
| Gamepass | 2109745236 | ×32 Training | **×32 Speed** | GP_TrainingTier32.png |
| Gamepass | 2108738091 | ×64 Training | **×64 Speed** | GP_TrainingTier64.png |
| Produit | 3735788614 | Starter Pack | (inchangé) | DP_StarterPack.png |
| Produit | 3735788763 | 10 Minutes of Cash | (inchangé) | DP_Cash10.png |
| Produit | 3735788830 | pack d argent 30 min | (inchangé) | DP_Cash30.png |
| Produit | 3735788938 | pack d argent 60 min | (inchangé) | DP_Cash60.png |
| Produit | 3735789144 | pack d argent 180 min | (inchangé) | DP_Cash180.png |
| Produit | 3735789195 | pack d argent 300 min | (inchangé) | DP_Cash300.png |
| Produit | 3735789566 | pack d argent 720 min | (inchangé) | DP_Cash720.png |
| Produit | 3736589743 | ×3 Luck | (inchangé) | DP_Luck3.png |

Notes pour Cantin :
- **« Nom actuel »** : c'est le nom du jeu. Celui du Creator Hub peut être écrit autrement : Claude Chat retrouve chaque objet par son **Id**.
- **Produits « Open Now »** (4 paliers, `DP_OpenNow.png`) : leurs Ids ne sont pas dans la table des offres. Le script de Clément les trouve (`tools/clement/poser_icones_creator_hub.ps1 -Jeu PROD`, qui demande une clé API du groupe avec game-pass:write et developer-product:write). À la main : chercher « Open Now » dans Developer Products.
- **×2 Training → ×4 Speed** : dans le jeu, avec l'échelle de Speed (`TrainingTiers`), ce gamepass vaut ×4 et s'affiche « ×4 Speed ». Si cette échelle n'est pas allumée à la sortie, il faut garder « ×2 Speed ».
- Les autres images du dossier (VIP, Hydraulic Gloves, Revenge, Instant Shutter, Server Luck) servent aux produits qui ne sont pas encore créés.
