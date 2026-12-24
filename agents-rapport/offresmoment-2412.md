# Trois achats proposés au moment où le joueur bloque (Cantin, 24/12)

Base `fc1cd8b5`. Statut : **Codé · Vérifié auto**, pas joué. Rien poussé, liaison et place pas touchées.
Interrupteurs, tous `X = false`, `XDev = true` : `SpeedOfferAllZones`, `WeaponOfferOnFail`, `DisplayOfferOnFull`. Coupés : comme avant.

## Ce que le joueur voit au DEV
| Moment | Ce qui s'affiche |
| --- | --- |
| Attrapé de jour avec une Speed sous celle du panneau, zones 2 à 12 (la zone 1 n'en demande pas) | L'offre du palier Speed suivant de `UI_HelpInvite`, une seule par partie, toutes zones confondues |
| Vitrine pas cassée à temps, force sous celle du panneau | « Too slow! », puis 1 s après le bandeau `UI_NextPurchase` : l'arme, son nom, son image, ses puissances avant et après, son prix, BUY |
| « All your displays are full! », dans sa boutique | 1 s après, le même bandeau : « NEW DISPLAY! », « +1 DISPLAY » (ou « 2ND FLOOR »), son prix, BUY |
| Le même message, tout acheté, étage compris | La boutique Robux s'ouvre, arrêtée sur la carte +4 Displays, si elle est en vente pour lui |
| BUY sans assez d'argent | Le serveur refuse, « Not enough cash… », et la boutique s'ouvre sur l'argent (`CashShortOffer`, inchangé) |

Un joueur assez fort qui a frappé trop lentement garde le message seul. Celui qui possède déjà une meilleure arme que celle en main aussi : l'équiper suffit.

## Comment
1. Serveur : `WindowService` (échéance du chrono) et `InventoryService` (refus « pleins ») envoient `MomentOffer(moment, zone)` juste après leur message d'avant, par `Shared/MomentOffer.Send`. Le serveur ne propose et ne vend rien d'autre qu'avant.
2. Client : `MomentOfferController` choisit l'article et attend le bon moment. Force : `AdvicePanel.levels`, la couleur du panneau.
3. Interdits : `CashShortController.PlayerBusy` (les moments de `CashShort.Blocked`, plus un chrono de vitrine ou de braquage, lu chez `HeistController`). File commune : `OfferGate.WaitTurn` (l'attente de `HelpInviteController`, déplacée là pour servir aux deux), clés `MomentOffer` et `ExtraStands` dans `AutoOffer.Order`. Haut de l'écran : `TopSpace`, par le bandeau.
4. Achat : `BuyItem`, le chemin du bandeau. Aucun prix, produit ni écran nouveau.

« No free display » (`DisplayService`, `UI_Displayed`) n'est pas branché : ce bouton échange avec l'objet exposé le moins rentable, et ce refus n'arrive que si tous les objets exposés sont dans les mains de voleurs.

## Corrections de la relecture (24/12)
1. **Prix périmé** (`UnlockBannerController.outdated`) : niveau ou prix de l'amélioration changé pendant que le bandeau est à l'écran (achat au panneau) : il remonte, et BUY n'envoie rien. Présentoirs et tapis ; le tapis sans interrupteur, c'était un débit à un prix jamais montré.
2. **Offre de Speed pendant un braquage** : elle attend que le joueur soit libre (`PlayerBusy`) et se referme dès qu'il ne l'est plus, carte ou boutique Robux ouverte pour elle. Sous `SpeedOfferAllZones` ; coupé, comme avant.
3. **Offre d'arme perdue** : `HeistTimer(0)` et `MomentOffer` partent au même instant du serveur, et le HUD ne se redessine qu'ensuite. Une image d'attente, et le chrono se lit chez `HeistController`, à jour dès le message : attendre seul dépendait de l'ordre des tâches dans l'image.
4. Trouvé en route : vitrine cassée, chrono caché (`HeistNoTimer`), joueur pas encore entré : compté comme un braquage en cours.

## V0 prises
1. Une fois par partie et par article (`Config/MomentOffers.PerItem`). Un article : une arme, un niveau de présentoir, l'étage, la carte +4.
2. L'arme : la meilleure que son argent paie (règle du bandeau, Cantin 17/12) ; rien de payable : la suivante de sa meilleure, même trop chère, même si elle ne suffit pas à cette vitrine (gardé après la relecture).
3. 1 s entre le message et l'offre (`Delay`) ; bloqué dès le message : rien ; sinon elle attend 20 s au plus, puis elle est abandonnée.
4. Abandonnée, ou coupée dans les 2 premières secondes (il refrappe la vitre) : elle ne compte pas.
5. Le présentoir n'est proposé que dans sa boutique : le serveur ne le vend que là.
6. La carte +4 Displays compte comme les autres offres Robux qui s'ouvrent seules : 3 min d'écart.
7. Textes du bandeau : « NEW DISPLAY! », « +1 DISPLAY », « 2ND FLOOR » ; image `UI_Icon_GP_Displays`.

## Pour Clément (facultatif)
`UI_NextPurchase.Banner.RobuxBuyButton` (bouton) et `UI_NextPurchase.Banner.RobuxBuyButton.Content.RobuxPrice` (TextLabel) : l'achat direct de l'arme en Robux, mêmes noms que sur les cartes de la boutique d'armes. Le code le montre seulement sur l'offre d'une arme en vente en Robux dont le prix est écrit, le cache partout ailleurs. Sans lui, tout marche en argent du jeu.

Lignes à ajouter dans `Contract/UI.luau`, écran `UI_NextPurchase` :
```lua
		{ Path = "Banner.RobuxBuyButton", Class = BUTTON, Optional = true, Note = "pas d'achat direct en Robux de l'arme proposée" },
		{ Path = "Banner.RobuxBuyButton.Content.RobuxPrice", Class = "TextLabel", Optional = true, Note = "sans prix écrit, le bouton reste caché" },
```

## Preuves
- Banc neuf `offresmoment` : `dev` et `prod` (vrais contrôleurs, `Config/Features` lu tel quel), `boutique` (vraie boutique Robux), `serveur` et `serveurprod` (vrais services). Chaque moment, chaque interdit un par un, la limite, « pas assez d'argent », coupé : 348 vérifications, 0 échec.
- Mutants : `bash tools/ironix/bancs/offresmoment-banc/mutants.sh`, 70 sur 70 rouges, un par règle.
- Typecheck A/B : 28 / 1, aucune erreur neuve.
- Bancs voisins : après la relecture (`57c60217`), le banc neuf, ses mutants et sept voisins verts (`20261224-185338`) ; avant elle, 27 verts sur `513ce57f`, dont les neuf demandés, et ceux de `WindowService`, `InventoryService`, `AutoOffer` et du bandeau. Lancements `20261224-165304`, `-165306` et `-180828` : dans les deux premiers, des délais dépassés (machine saturée), tous relancés dans le troisième, vert.
- `p1tuto` rougit sur une seule ligne (T-776 : « les 4 appels buy(card) sont dans un onClick »). Même échec sur la base `fc1cd8b5` : il compte les appels de `RobuxShopController`, que ce lot ne touche pas.

## Risque et essai
- Joueur : une offre au mauvais moment ou trop répétée (P1). Un achat non voulu : aucun chemin sans clic sur un prix.
- PROD : allumer `WeaponOfferOnFail` et `DisplayOfferOnFull` avec `CashShortOffer`, sinon un BUY sans argent finit sur le seul message.

**Fiche d'essai** (DEV, 5 min ; achats de test)
- Préparer : profil neuf après le tuto, admin.
- Faire : frapper une vitrine de la zone 2 avec les poings, attendre « Too slow! » ; puis BUY sans argent. Remplir ses présentoirs, en poser un de plus. Se faire attraper en zone 3 avec peu de Speed.
- Observer : l'arme suivante, la boutique d'argent, « +1 DISPLAY », l'offre de Speed.
- Problème si : une offre arrive en portant, poursuivi ou en frappant ; elle revient pour le même article ; une fenêtre Robux s'ouvre sans clic.
- Déjà vérifié auto : refus du serveur, limites, interdits, coupure. Durée : 5 min.
