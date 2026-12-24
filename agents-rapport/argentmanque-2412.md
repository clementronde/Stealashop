# Pas assez d'argent : la boutique Robux s'ouvre sur les packs d'argent (Cantin, 24/12)

Base `32ba0b03`. Statut : **Codé · Vérifié auto**, pas joué. Rien poussé, liaison pas touchée, place seulement lue (Edit).
Interrupteur : `CashShortOffer = false`, `CashShortOfferDev = true` (achat Robux proposé : DEV seul jusqu'à l'essai de Cantin). Coupé : le message seul, comme avant.

## Ce que le joueur voit au DEV
Il veut acheter quelque chose en argent du jeu et n'a pas assez. Le message d'avant (« Not enough cash… ») et son son restent. Juste après, la boutique Robux s'ouvre sur BUY CASH, arrêtée sur le plus petit pack qui couvre ce qui lui manque. Aucun pack ne couvre : elle s'arrête sur le haut de la section. Rien ne s'achète sans son clic sur une offre.

## Tout ce qui s'achète en argent du jeu
Le serveur ne débite l'argent qu'à cinq endroits (`DataService.SpendCash`), dans trois services. Les cinq passent par la même règle, `CashShort.Refuse` (`src/shared/CashShort.luau`).

| Achat | Refus côté serveur | Boutons côté client |
| --- | --- | --- |
| Armes | `ShopService.luau:470` (`buyTool`) | `WeaponShopController.luau:421` ; bandeau « Unlock » `UnlockBannerController.luau:732` |
| Trails (et auras, retirées) | `ShopService.luau:577` (`buyCosmetic`) | `AuraShopController.luau:389` ; bandeau « Unlock » |
| Tapis (niveaux), présentoirs et étage (`DisplaySlots`) | `ShopService.luau:543` (`buyUpgrade`) | panneaux `UpgradeController.luau:593` et `:923`, `DisplayedController.luau:979` (« +1 DISPLAY »), bandeau « Unlock » (tapis) |
| Compétences de l'arbre : porte renforcée, réparation, casse-porte, verrou, Luck Pick, temps hors ligne, déguisement, pièges | `SkillTreeService.luau:473` | `SkillTreeController.luau:636`, `UpgradesListController.luau:365`, `DisguiseController.luau:272` |
| Équipements (`Gear`, éteint aujourd'hui) | `GearService.luau:212` | `GearController.luau:49` |

Pas des achats en argent du jeu, donc hors de la règle :
- renaissance : tout le solde part, le refus dit ce qui manque en argent et en objet (`RebirthService`) ;
- roue, tours, potions, paliers Speed et Cash, bouclier, verrou 10 min : Robux ou gratuits ;
- bouton au sol du verrou (`LockButton`) : gratuit ;
- receleur et plaques de la boutique : ils donnent de l'argent.

**Aucun achat ne se fait aujourd'hui par une plaque au sol.** La règle des plaques est codée et prouvée par le banc (`CashShort.Refuse(player, price, name, pad)`), mais aucun service ne l'appelle encore avec une plaque.

## Règles prises (V0)
1. Le serveur envoie `CashShort(missing, itemName)` juste après son message ; le client n'envoie rien.
2. Bouton : à chaque refus. Plaque : une fois par passage, et au plus une fois par 30 s. Un passage finit après 3 s sans refus de cette plaque (V0, `CashShort.PadGap`).
3. Rien ne s'ouvre pendant le tuto, en portant un objet, poursuivi, dans un magasin, pendant une ouverture de colis ou une scène qui masque la boutique (`HudMask`), ni si les achats sont fermés (jeu TEST, état du serveur pas reçu ou profil qui coupe les achats, boutique en vitrine). Pas de garde de compte restreint : un pack d'argent n'est pas un objet payant au hasard.
4. Pack mis en avant : le plus petit dont le montant affiché sur sa carte couvre ce qui manque. La boutique défile jusqu'à lui, sans nouveau dessin.
5. Une autre fenêtre ouverte (Upgrades, boutique d'armes) n'empêche pas l'ouverture : la boutique Robux la remplace, comme le « + » du HUD.
6. **La fenêtre d'où vient l'achat ne revient pas quand la boutique Robux se ferme** : le jeu ne sait pas le faire (`UI/Motion` ferme les autres fenêtres du groupe et ne garde pas la précédente).
7. La boutique s'ouvre tout de suite, sans délai après le message.

## Pour Clément : la carte `UI_CashOffer` (facultative)
ScreenGui `UI_CashOffer`, éteint dans StarterGui, aucun script. Noms exacts lus par le code :

| Élément | Classe | Le code y écrit |
| --- | --- | --- |
| `Card.Message` | TextLabel (facultatif) | « Not enough cash! » |
| `Card.ItemName` | TextLabel (facultatif) | le nom de l'achat refusé (« Plunger ») |
| `Card.Missing` | TextLabel (facultatif) | « You need $7K more » |
| `Card.BuyButton` | bouton | achète le plus petit pack qui couvre (fenêtre d'achat de Roblox) |
| `Card.BuyButton.Price` | TextLabel (facultatif) | le prix du pack en Robux lu chez Roblox, « Buy » en attendant |
| `Card.MoreButton` | bouton | ferme la carte, ouvre la boutique sur l'argent |
| `Card.CloseButton` | bouton | ferme la carte |

- Présente avec ses trois boutons : elle s'affiche à la place de l'ouverture directe, seulement quand un pack couvre ce qui manque. Sinon, ou sans elle : ouverture directe.
- Le code ne construit aucun écran et ne touche à aucune taille, couleur ni position.
- La carte passe par-dessus la fenêtre de l'achat (Upgrades, boutique d'armes), qui reste derrière : `"UI_CashOffer"` est dans `UiMotion.PanelFocus.Keep`.
- Prix du pack : celui lu chez Roblox (L-617) ; « Buy » tant qu'il n'est pas lu, écrit dès qu'il arrive.
- Carte encore ouverte et nouveau refus qu'aucun pack ne couvre : la carte se ferme, la boutique s'ouvre.

## Fichiers
- Neufs : `src/shared/CashShort.luau` (la règle), `src/client/Controllers/CashShortController.luau`, `tools/ironix/bancs/argentmanque-banc/`.
- Touchés à l'endroit du refus : `ShopService.luau`, `SkillTreeService.luau`, `GearService.luau`.
- `Net/Definitions.luau` (remote `CashShort`), `Contract/UI.luau` (`UI_CashOffer`), `Config/Features.luau` (bloc de fin), Réserve (section B).
- `RobuxShopController.luau` : **plus que « l'ouverture sur une section »**, à valider par le chef. `openOn` prend une offre et s'arrête sur sa carte ; trois fonctions : `OpenOnOffer(tab, key)`, `CashPacks()` (packs en vente, montant et prix, avec les gardes de la boutique) et `BuyOffer(key, button)` (l'achat d'une carte, par le `buy` existant). Les deux dernières évitent de recopier dans le contrôleur neuf les gardes d'achat de la boutique.
- Pas touchés : `ChanceView`, `UnlockBannerController`, `OfferGate`, `TopSlot`, `HelpInviteController`. Aucun n'a besoin de changer.

## Vérifié automatiquement
- Banc `argentmanque` (vrais modules, attentes en littéraux), 176 contrôles : chaque achat de la liste refusé faute d'argent envoie le montant qui manque et le nom, après son message ; les autres refus et un achat réussi n'envoient rien ; boutique ouverte sur CashSection et arrêtée sur le bon pack pour quatre montants ; six moments interdits ; jeu TEST et achats bloqués ; plaques une fois par passage et par 30 s ; carte présente (BUY, MORE, CLOSE, « Buy » puis prix reçu de Roblox, fermée avant la boutique, visible par-dessus UI_WeaponShop avec le vrai masque PanelFocus), absente ou incomplète ; coupé = avant ; aucune fenêtre d'achat sans clic, rien envoyé au serveur.
- Mutants : 44, tous rouges, un par règle (`mutants.sh`).
- Voisins verts : `boutique1612`, `boutiquev38`, `boutique1412`, `catalogue950`, `achats1312`, `equipements`, `bandeau2212`, `lockbutton`, `armes812`, `l801`, `correctifsecrans`, `eventtop`, `l881`, `l885`.
- **Validation : OUI pour l'arbre src 8ea8ef5556311a16d5a35b68883ab8a37f0dad44 = commit 317fd074 (16 SUCCES)**, dossier `/c/StealAShop/.lancements-bancs/20261224-150923-317fd074`.
- Typecheck A/B contre la base : 28 / 1 avant et après, aucune nouvelle erreur.
- Place DEV lue en Edit : `UI_RobuxShop_v2` a sa `CashSection`, `CashPlusButton` est dans le HUD, pas de `UI_CashOffer`.

## Supposé, pas vérifié
- Le rendu et le ressenti (la boutique qui s'ouvre tout de suite après le message).
- Les Ids DEV des packs : les bancs prennent les Ids PROD.

## Fiche d'essai (achat Robux proposé : catégorie obligatoire)
- **Préparer** : DEV publié avec ce commit, hors tuto, peu d'argent, à la boutique d'armes.
- **Faire** : cliquer BUY sur une arme trop chère ; puis fermer, et recommencer sur le panneau du tapis.
- **Observer** : le message « Not enough cash », puis la boutique Robux ouverte sur BUY CASH, arrêtée sur un pack qui suffit ; aucune fenêtre d'achat de Roblox sans clic ; un clic sur le pack ouvre la bonne fenêtre.
- **Problème si** : une fenêtre d'achat s'ouvre seule, la boutique s'ouvre pendant le tuto ou en portant un objet, ou on reste bloqué dans une fenêtre.
- **Déjà vérifié auto** : montants, pack choisi, moments interdits, coupure. **Durée** : 3 min.
