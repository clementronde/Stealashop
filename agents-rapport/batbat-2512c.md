# Bat Bat, l'arme de la 3e nuit gagnée (L-1043, palier 3 ; 25/12)

Base `a8ebd3cf3`. Statut : **Codé · Vérifié auto**, pas joué. Rien poussé, liaison pas touchée, place pas ouverte.
Interrupteur : `NightBatBat = false`, `NightBatBatDev = true`, avec `NightQuests` ; lu au chargement du serveur.

## Ce que voit le joueur
- Trois nuits gagnées, modèle posé : BAT BAT arrive dans l'inventaire, sans se reconnecter. Il l'équipe là ; elle prend la case de l'arme dans la barre du bas.
- Un coup, le HUD et la carte montrent la force de sa meilleure arme. Il en achète une meilleure : la force suit tout de suite, Bat Bat reste en main.
- L'œil s'ouvre à l'Impact, se ferme 0,4 s après ; un nouveau coup relance ; caché quand l'arme est rangée.
- Modèle absent (aujourd'hui) : rien n'est donné, montré ni promis.

## Comment
- `Config/Tools.NightWeapon` : jamais dans `List` (boutique, offres, ordre, prix, Robux), dans `ById` seulement si l'interrupteur est allumé et `TOOL_BatBat` (avec `Handle`) dans `Assets/Tools`. `Tools.PowerSource` dit quelle arme donne la puissance.
- `ToolService` : possession = `NightQuests.Has(NightsSurvived, "Weapon")`, jamais dans `Tools.Owned` ; `Grant` la refuse. Aucun changement de format : seul `Tools.Equipped` peut valoir « BatBat ».
- Plus à lui, interrupteur coupé ou modèle absent : sa meilleure arme en main, rien n'est écrit ; elle revient en main quand elle revient en jeu.
- `ShopService`, `RewardService`, `MonetizationService` : une arme reçue ne la remplace que si elle est plus forte, donc jamais.
- `NightWeaponEyeController` (neuf) : l'œil. `ContractChecker`, `Contract/Models` : icône acceptée, œil facultatif, modèle « pas encore livré » en orange.
- Hors de la liste du brief, une fonction chacun : `InventoryController` (la carte), `HotbarController` (le nom), `UnlockBannerController` (force d'avant, arme à proposer).

## Vérifié
- `bash tools/ironix/bancs/batbat-banc/run.sh` : `banc batbat : 265 vérification(s), 0 échec(s)`, 30 mutants rouges compris (puissance 8, possession 7, sauvegarde 6, interrupteur 2, écrans, contrat et œil 7).
- `quetesnuit` (nuits, livre, client, off, prod, profil) : 99 vérifications, 0 échec.
- Typecheck : 28 / 1, aucune différence.

## Un banc existant à mettre à jour par le chef
`armes7a12` : 3 échecs, tous « Config/Tools comme avant ». Deux champs de plus dans la table, `NightWeapon` et `PowerSource` ; les armes elles-mêmes n'ont pas bougé. À écarter comme `Replaced`, `Waiting` et `NewWeapons`, lignes 184 et 226 de `tests.luau`. Pas modifié, comme demandé.

Ligne du lanceur : `"batbat:$REPO/tools/ironix/bancs/batbat-banc/run.sh:$REPO" # 25/12 (L-1043) : Bat Bat, l'arme de la 3e nuit (NightBatBat), mutants compris`

## V0
1. Bat Bat casse les vitres, comme les autres armes. Frapper un joueur reste à la batte de la case 2 : `SwingBat` avec Bat Bat en main n'est pas branché, il faudrait toucher `BatController` et `BatService`.
2. Elle n'est pas équipée toute seule quand il la gagne.
3. À l'arrêt, ses coups restent ceux du haut du corps : Clément n'a nommé que les trois, sans leurs versions `_Full`.
4. Son léger et arrêt court du pied-de-biche, puisque ce sont ses coups.

## Pas vérifiable hors du jeu
Que le marqueur `Impact` des coups d'un AUTRE joueur arrive chez ceux qui regardent. S'il n'arrive pas, l'œil ne s'ouvre que chez le frappeur. À regarder à deux joueurs.

## Clément
Poser `TOOL_BatBat` dans `Assets/Tools` (Tool, `Handle`, `HitPoint`, `OeilOuvert` à `Transparency = 1`) et `ICON_TOOL_BatBat` dans `Assets/Icons`. Il peut le faire dès que ce code est au DEV.

## Essai (DEV, admin)
Pas de commande neuve : `/alarm` puis `/dawn` gagne une nuit à chaque fois, même seul. Risque : P1, une récompense mal donnée ; ni argent ni objet en jeu.
- **Préparer** : modèle posé, serveur neuf. **Faire** : `/alarm`, `/dawn`, trois fois ; équiper BAT BAT ; casser une vitrine ; acheter une arme meilleure ; quitter, revenir.
- **Observer** : rien après deux nuits, l'arme après la troisième ; même Strength que la meilleure arme ; l'œil ; encore en main au retour. **Durée** : 4 min.
