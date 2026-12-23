# Lot ecransvol (23/12) : UI_Wanted, UI_Revenge et UI_StealWin branchés au DEV

Statut : Codé, Vérifié auto. Pas joué. PROD : rien ne change (`Revenge`, `StealWin`, `WantedList` à false).

## Ce qui change pour le joueur (DEV)

- **Victime d'un vol** : 1 s après la fin de l'alerte de vol, `UI_Revenge` (« GET IT BACK ») tombe du haut 12 s : avatar 3D du voleur, objet, rareté, $/s, prix prévu (19, 49 ou 99). Le bouton dit « COMING SOON » ; un toucher affiche « Buying a copy isn't open yet. » et n'envoie rien.
- **Voleur** : « YOU STOLE IT! » (`UI_StealWin`) 2,5 s ou jusqu'au toucher, à la place de la carte ITEM SECURED. Le flash, les sons et `FX_Escape` restent, les messages du bas passent après. Vol au bot, tuto ou écran absent : la carte d'avant.
- **WANTED** : l'affiche d'un intrus qui porte un objet passe en large, avec l'icône et le revenu de cet objet ; « +N » si toutes ne tiennent pas (les porteurs d'abord). Pendant l'alerte de vol, les affiches passent sous le bandeau.

## Quand UI_Revenge attend ou se range

Alerte de vol, cartes WANTED (même place), tuto, objet porté, dans un magasin, ouverture, poursuite, capture, autre fenêtre, arrivée d'un objet, offre automatique, annonce du haut. Rangé, il revient pour le temps qui lui reste (3 s au moins, sinon il est abandonné). Plusieurs vols : le plus fort en $/s d'abord. Plus de 10 min après le vol : oublié. La rangée du haut du HUD (`UI_HUD.TopLeftRow`) est cachée pendant ces deux écrans.

## Noms lus dans la place (Edit, lecture seule)

Tous ceux de L-1002 sont là. `UI_Wanted` a en plus `Holding.ItemIcon`, `RatePill`, `ItemRate`, `List.More.Label` et les attributs `NormalSize`, `WideSize`, `NormalPosition`, `WidePosition` : tous lus. `Holding.ArrowDisc` et `Arrow` restent tels que Clément les a posés (pas tournés).

## Produits à créer (au nom du groupe, avec l'accord de Cantin ; aucun créé ici)

| Clé | Nom | Prix | Raretés | Id du DEV | Id de la PROD |
|---|---|---|---|---|---|
| `Revenge1` | Stolen Item Copy (Common to Rare) | 19 R$ | Commun, Peu commun, Rare | `Config/ProductIds.luau`, table Dev, `Revenge1` | `Config/Monetization.luau`, `RevengeOffers`, 1re ligne, `Id` |
| `Revenge2` | Stolen Item Copy (Epic, Legendary) | 49 R$ | Épique, Légendaire | `Revenge2` | 2e ligne |
| `Revenge3` | Stolen Item Copy (Mythic and above) | 99 R$ | Mythique, Secret, Divin | `Revenge3` | 3e ligne |

Six produits (trois par jeu). Puis `REVENGE_READY = true` (`Config/Monetization.luau`) : le bouton devient « GET IT BACK » sans autre code. `REVENGE_READY` vaut pour les deux jeux ; en PROD, `Revenge` reste à false jusqu'à l'essai de Cantin.

## Achats fermés

`Shared/TheftScreens` : au DEV seulement, `RevengeService` envoie l'offre quand même, avec un identifiant qui commence par `Closed_`. Aucune fiche dans le profil, et `RevengeBuy` avec cet identifiant ne fait rien. Un objet de la caisse exclusive n'est jamais proposé, comme dans la vraie offre. En PROD, une offre qui ne se vend pas n'est jamais montrée. La limite d'une copie par jour reste dans `RevengeService` : elle ne joue pas tant que rien ne se vend, donc au DEV l'écran revient à chaque vol.

## Fichiers hors de la liste (accroches)

- `UiFeelController.escapeScreen` : 2 lignes (`CoverEscape`).
- `RevengeService` : 1 appel et 1 require. `WantedService` : 1 envoi changé et 1 require.
- `Net/Definitions` : `Wanted` a un argument facultatif de plus (`itemId`).
- `Contract/Animations` : `RevengeDance`, `VictimSad` (demandés par L-1002).
- Neufs : `Shared/TheftScreens`, `Controllers/UI/PlayerView` (avatar 3D).
- Bancs : `wanted2212` (taille de `List` absente du faux Roblox) ; `revenge2212` (l'attente « éteint partout » devient « DEV seul », décision du 23/12).
- Lanceur des bancs (hors dépôt) : lignes `ecransvol` et `ecransvolmut`. Leur script n'est introuvable depuis un autre arbre que tant que la branche n'est pas fusionnée.

## À dire à Clément

- **WANTED cachait une partie du nom du voleur et « HIT THEM! »** : rien n'est déplacé dans la place. Pendant l'alerte, `List` descend 6 px sous le bandeau, puis revient à 62 px. Hauteurs calculées sur ses tailles : 79 px (667 × 375), 97 px (844 × 390), 136 px (1180 × 820), 154 px (1920 × 1080 et console). Elle tient au-dessus du milieu de l'écran dans les cinq cas ; sinon elle attendrait la fin de l'alerte.
- **`ItemRarity`** a un dégradé vert d'exemple : le code le coupe et met la couleur animée de la rareté, comme partout.
- **À juger** : cadrage de l'avatar (V0 : corps entier de face, champ 30°), « COMING SOON » sur le bouton, hauteur 60 px si un bouton de Roblox est à moins de 12 px.
- Le revenu de l'affiche WANTED est celui de l'alerte de vol (revenu de base) ; celui des deux autres écrans compte la mutation et le poids.

## Pas fait

- Le message « Bob stole your … » part toujours au moment du vol, alors que L-1002 veut que `UI_Revenge` le remplace. Il est envoyé par `PvPService`, et l'écran peut attendre longtemps. À trancher.
- Manette : ButtonB ne ferme pas `UI_Revenge` et la sélection n'y va pas (une entrée dans `Config/Gamepad.Popups` prendrait les commandes pendant le jeu).
- Une grande annonce déjà à l'écran quand on dépose un objet volé peut se superposer à « YOU STOLE IT! » 2,5 s.
- Ligne de la Réserve (`RESERVE-prochaines-MAJ.md`) : à mettre à jour par le chef.

## Coût téléphone

Une copie d'avatar au plus, détruite à la fermeture ; portrait 2D sur appareil faible (`ShatterController.IsLowEnd`). Pas de travail par image, sauf le dégradé animé d'une rareté Légendaire ou plus. Une boucle à 10 passages par seconde seulement tant qu'une carte est là ou attend, une autre tant qu'un intrus est affiché. Coût réel de l'avatar sur appareil : pas mesuré.

## Ce qu'il faut regarder à deux joueurs

1. B casse la porte de A, entre, prend un objet : chez A, l'affiche de B sous l'alerte, puis large avec l'objet. Le nom et « HIT THEM! » restent lisibles.
2. B dépose chez lui : « YOU STOLE IT! » avec A qui pleure, sans carte ITEM SECURED dessous.
3. Chez A : 1 s après l'alerte et le départ des affiches, « REVENGE! » avec B qui danse, le bon prix, « COMING SOON ». Toucher le bouton : un message, aucune fenêtre d'achat.
4. Deux vols de suite : l'objet le plus fort d'abord.

L'avatar 3D (tenue, animation en boucle, cadrage) est ce que les bancs ne prouvent pas.

## Preuves

Commit 264e25a8, « Validation : OUI », 9 bancs verts :

| Banc | Résultat |
|---|---|
| `ecransvol` (neuf : écrans, coupé, affiches, serveur DEV, serveur PROD) | 180 vérifications, 0 échec |
| `ecransvolmut` | 30 mutants sur 30 rouges |
| `revenge2212`, `wanted2212`, `bandeau2212` | 216, 61, 214, 0 échec |
| `a32` (alerte de vol), `bouclierbase`, `convoite`, `correctifsecrans` | 251, 284, 312, 206, 0 échec |
| Typecheck | 28 / 1, comme la base |

`integration-2212` a été fusionnée une seconde fois après ce lancement : `ecransvol`, `wanted2212` et `revenge2212` rejoués ensuite (voir la réponse finale).
