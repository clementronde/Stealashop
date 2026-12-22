# Lot petits-sons (22/12) : L-953 musique, L-532, L-464, L-404, L-432

Base : `e163f6cf` (branche locale `integration-2212`). Statut : Codé, Vérifié auto ; rien n'a été écouté.

## Ce que le joueur entendra et verra

1. **L-953** : la musique de braquage ne s'arrête plus quand il ouvre un colis. Elle tient du crochetage à la fuite et ne repart pas du début. Une alerte (poursuite, vol) garde la priorité.
2. **L-532, L-464** : le son de réussite d'un achat ou d'une récompense part à la réponse du serveur. Au clic, seulement le son de clic. Achat annulé ou refusé : aucun son de réussite.
3. **L-404** : la barre du bas se cache aussi sous la fenêtre Display.
4. **L-432** : un tic doux quand la liste des réglages défile, 12 par seconde au plus.

Quatre interrupteurs, tous true / true ; coupé = comme avant : `OpeningHeistMusic`, `SuccessOnConfirm`, `DisplayHidesHotbar`, `SettingsScrollTick`. Aucun son neuf.

## À savoir avant de fusionner

- **`SuccessOnConfirm` touche des boutons d'achat, true en PROD comme demandé.** Seuls le son et le saut du bouton changent : ni prix, ni demande envoyée, ni reçu. Au chef de dire si la règle « achats : DEV seul jusqu'au test joué » s'y applique ; dans ce cas `SuccessOnConfirm = false`.
- **L-953 vaut pour toutes les ouvertures** du joueur (caisse exclusive, colis offert, tuto), comme le patch de Clément. Hors braquage, MUS_Heist monte donc en 0,18 s à la place du fond.
- **L-404 vaut aussi sur PC.** L-404 (25/11) disait « sur PC, ne change rien » ; L-430 (26/11), plus récente, demande que toute fenêtre cache le reste. J'ai suivi L-430.

## Comment

- **L-953** : `HeistController.InHeist` rend faux dès que `RevealProtected` est posé, d'où la coupure. `MusicController.OpeningHeist` (`MusicController.luau:827`) tient MUS_Heist pendant la scène, puis jusqu'à ce que le serveur lève `RevealProtected` ; sans cette attente, elle retombait entre le film et la fuite. `RevealController` prévient par `musicDuck` (`:464`). La respiration `Heist_Breath` se tait pendant l'ouverture. Film, `Rendu` et `Audio61` non touchés.
- **L-532, L-464** : `Motion.SuccessMode` (`UI/Motion.luau:1171`) décide, `Motion.Confirmed` (`:2486`) joue la réussite. `UiFeelController` écoute les attributs du joueur et la fin de la fenêtre d'achat de Roblox. Réglages : `Config/UiMotion.luau:246`.

| Boutons | Réponse attendue |
| --- | --- |
| Acheter une arme, une aura | `OwnedTools`, `OwnedCosmetics` ; `Shop_Buy` de la boutique remplace `UI_Success` |
| Améliorations | `Skill_…` |
| Récompenses, quêtes | `RewardDailyClaimed`, `RewardPlayClaimed`, `GroupGiftClaimed`, `Quest<n>Claimed` |
| Robux (boutique, pack de départ, tapis) | `PromptProductPurchaseFinished`, `PromptGamePassPurchaseFinished` |
| Bandeau d'achat, renaissance, gains hors ligne | l'écran joue déjà sa propre réussite : au clic, le son de clic seul |
| Equip, Place, Equip Best, autres Confirm | inchangés, réussite au clic : ni achat ni gain |

- **L-404** : la barre restait parce que son bouton fermait Display. Depuis `InventoryScreen`, il ouvre l'inventaire. Inventaire coupé : la barre reste (`Config/UiMotion.luau:30` et `:853`).
- **L-432** : `SettingsController.luau:252`, son `UI_SliderTick`. Rien à l'ouverture ni écran fermé.

## Valeurs

- V0 : `Success.OnConfirm.Wait` = 5 s, comme `BUY_SOUND_WAIT` des boutiques ; au-delà, le clic est oublié.
- De Clément : fondu d'ouverture 0,18 s (patch ; en constante dans `MusicController.luau:230`, `Config/Music` n'étant pas à ce lot) ; tic à 0,6 fois le volume, 12 par seconde.
- Aucune valeur existante changée.

## Preuves

- `petitssons-banc` : 122 vérifications, 0 échec, dont 10 mutants attrapés. Sur la base, les quatre passes allumées rougissent (4, 21, 2 et 4 échecs), les quatre passes coupées sont vertes.
- Typecheck : 28 / 1 avant et après, aucune différence.
- Bancs voisins : @@VOISINS@@

## Lignes à poser par le chef

- Lanceur : `"petitssons:$REPO/tools/ironix/bancs/petitssons-banc/run.sh:$REPO"`
- `WeaponShopController.luau:200` et `AuraShopController.luau:312` : le commentaire « UI_Success, lui, reste au clic » n'est plus vrai que si `SuccessOnConfirm` est coupé.
- Rien à poser dans `PanelFocus`, `HudMask`, `RobuxShopController` ni `MonetizationService`.

## Incident pendant le lot

J'ai utilisé `scratchpad/A`, `B` et `tc`, qui servaient déjà à d'autres agents. Entre 20:55 et 21:07 environ j'ai écrit dans `A` et `tc`, et à 21:04 j'ai supprimé puis remplacé `B/src` en le croyant à moi. Ce sont des copies refaisables, aucun worktree touché, mais un typecheck fait là par un autre agent à ces heures est à refaire. Mes chiffres viennent de mon propre dossier, `petits-sons-2212`.

## À juger à l'oreille, en jouant

- MUS_Heist sous le film d'ouverture : trop forte face aux sons du film ? Entrée en 0,18 s hors braquage : trop sèche ?
- Achat : le délai entre le clic et la réussite.
- Tic des réglages : assez doux, au doigt comme à la molette.

Chez Clément : rien à livrer. Risque pour le joueur : faible ; au pire un son manquant ou de trop.
