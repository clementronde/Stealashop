# L-817 et L-905 : quatre offres Robux selon l'endroit, en Réserve (23/12)

Statut : Codé, Vérifié auto (banc `offresuncoup`). Pas joué, éteint partout, aucun produit créé chez Roblox. Base : `9cae4bd3`.
Relecture profonde faite le 23/12 : ses quatre points sont corrigés, voir « Après la relecture ».

## Ce qui existe

| Offre | Clé, produit | Proposée où | Effet |
|---|---|---|---|
| Lock 30 min | `ShopLock30`, 19 R$ | dans sa boutique | `SkillTreeService.LockFor`, comme Lock 10 min : s'ajoute à la fin du verrou en cours |
| Porte d'un coup | `DoorSmash`, 19 R$ | à 15 studs d'une porte intacte et permise (bot compris) | un coup accepté casse cette porte |
| Vitrine d'un coup | `WindowSmash`, prix à fixer | à 15 studs d'une vitrine PNJ intacte, là où un coup serait accepté | un coup accepté casse cette vitrine |
| Quick Grab | `QuickGrab`, prix et nombre de prises à fixer | dans une boutique ouverte au vol | l'objet est pris dès l'appui (présentoir et sol) |

- Fichiers neufs : `Config/ContextOffers.luau`, `Services/ContextOfferService.luau`, `tools/ironix/bancs/offresuncoup-banc`.
- Interrupteurs, tous à `false` avec leur `…Dev` : `ContextOffers` (l'effet et la proposition), puis une vente par offre : `ContextShopLock30`, `ContextDoorSmash`, `ContextWindowSmash`, `ContextQuickGrab`.
- Ce qui est payé et pas utilisé est au profil, dans `Monetization.PaidUses`. Cette table est déjà gardée en changeant de serveur et par une remise à zéro : `AdminService` n'a pas été touché.
- Accroches : `MonetizationService` (`Sale.context`, `problem`, `grant`, boucle de `buildSales`), `WindowService` (`TakeOneHit`, `NearestIntact`, `WouldRefuse`), `StoreHeistService` (`BusyElsewhere`), les invites de vol de `PvPController` et `UnboxController`, `PvPService` (`QuickGrab` à la fin des deux prises, `Refusal`).
- `SkillTreeService` : rien à changer.
- Hors de la liste du brief, ajouts seulement : `Net/Definitions` (remote `PromptContextOffer`), `Types/Profile` (`PaidUses`), `Contract/Attributes` (cinq attributs).

## Règles

- **Vente coupée** : un reçu payé est livré et sert. **Effet coupé** : le reçu reste à Roblox, ce qui est déjà payé attend.
- **Un coup** : l'achat part dans la même exécution que la casse. Les refus existants passent avant (verrou, bouclier, débutant, tuto du propriétaire, boutique interdite, zone safe, un seul braquage à la fois) : achat gardé. Gardé aussi si le coup cassait déjà, sur le camion et le fourgon, et pendant son propre tuto.
- **Cible visée** : l'achat ne part que sur la porte ou la vitrine devant laquelle l'offre a été cliquée. Cible perdue (autre serveur, propriétaire parti) : l'offre revient devant une cible permise, et le clic la vise sans rien acheter.
- **Presque cassée** : sous la moitié des PV (`MinTargetHP`, V0), ni proposée ni utilisée.
- **Quick Grab** : retiré seulement quand l'objet est vraiment pris. Aucune autre règle du vol ne change.
- **Lock 30 min** : au départ, le reste payé est gardé et reverrouillé sur le serveur suivant ; il ne s'écoule pas hors du jeu. Lock 10 min, lui, perd son reste au départ, comme avant.
- **Proposition** : le serveur pose l'attribut `ContextOffer` du joueur (une clé, ou rien), relevé chaque seconde. Le clic refait le contrôle avant d'ouvrir la fenêtre d'achat.

## Après la relecture

1. Lock 30 min n'est plus proposé sous un bouclier de base actif ni pendant la protection débutant.
2. La fin payée du verrou est gardée à part de la parcelle. Un méga lock plus court, ou retiré, ne mange plus de temps payé : la boutique est reverrouillée pour le reste. Couper puis rallumer `ContextOffers` à chaud ne redonne rien, même si le joueur part pendant la coupure.
3. Cible visée et seuil des PV (règles ci-dessus). La vitrine n'est plus proposée quand le coup serait refusé : autre vitrine commencée, autre braquage en cours, joueur attrapé ou déguisé. Avec une prise Quick Grab active, l'invite n'a plus de maintien, au présentoir comme au sol.
4. Limites V0 dans `ContextOffers.Limits`, une valeur chacune, 0 = sans limite. Elles attendent la décision de Cantin.

| Limite | Valeur | Effet |
|---|---|---|
| A19 `OneLock` | 1 | Lock 30 min pas proposé si la boutique est déjà verrouillée, même par le verrou gratuit |
| A20 `DoorShopCooldown` | 600 s | une porte d'un coup par boutique, tous voleurs confondus |
| A21 `WindowZonesAbove` | 1 | vitrine d'un coup : au plus une zone au-dessus de la meilleure braquée ; sans braquage, zone 1 |
| A22 `NoQuickGrabAfterSmash` | 1 | dans une boutique ouverte par une porte d'un coup, il faut rester appuyé |

Sous une limite, l'achat est gardé et le coup compte normalement.

## Quick Grab : forme choisie

**N prises par achat**, pour deux raisons :
- c'est le même compteur que les deux « un coup » ;
- c'est la forme réversible : passer plus tard au permanent ne lèse personne, alors qu'un achat permanent vendu ne se retire plus.

Le nombre se règle en une ligne (`Uses` dans `Config/ContextOffers`), à 0 pour l'instant : rien ne se vend tant qu'il n'est pas fixé. Un achat permanent demanderait un gamepass et quelques lignes.

Il ne touche que le vol à un joueur ou au bot. Sur un rayon de magasin, l'appui dure 0,3 à 1 s : une prise payée y serait gaspillée.

## Est-ce trop facile, sans les limites ?

Durées lues dans `Config` (valeurs du dépôt) : 5 coups par seconde, porte de 30 à 40 PV, dégâts de 1 à 2, prise de 1 s.

**Lock 30 min : oui, trop fort à 19 R$.**
- 30 min coûtent 19 R$, alors que Lock 10 min en coûte 30 : plus personne n'achèterait Lock 10 min.
- Deux achats donnent 1 h pour 38 R$, moins que le bouclier de base 1 h (49 R$, pas encore en vente). Et le verrou reste quand son propriétaire va voler les autres, alors que le bouclier tombe.
- A19 empêche d'en empiler, pas d'en racheter un dès la fin : une boutique peut rester fermée des heures. Le prix reste donc à revoir.

**Porte d'un coup : oui, nettement plus facile.**
- La porte passe de 6 s (3 à 8 s selon les améliorations) à un seul coup.
- Le propriétaire présent n'a presque plus le temps de réagir avant la première prise. Il peut encore verrouiller juste après la casse, ce qui referme la porte.
- Acceptable à l'unité, dur pour une victime visée plusieurs fois.

**Quick Grab : seul, effet modéré.** Il retire 1 s par objet. Avec la porte d'un coup, le temps minimal avant la première prise passe d'environ 7 s à moins de 1 s, hors marche. C'est ce duo qui est trop fort.

**Vitrine d'un coup : oui, trop facile dans les hautes zones, tel quel.**

| Situation | Calcul |
|---|---|
| Joueur au niveau de la zone 2 | 5,4 s de casse évitées : confort |
| Zone 6 | 101,7 M PV ; l'arme conseillée demande 10,2 s, plus que les 8 s permises : deux joueurs voulus. Un achat suffit à un joueur seul |
| Débutant en zone 6, vigiles éveillés | il porte à 40 studs/s, le vigile court à 127, retour de 442 studs : il est rattrapé |
| Même débutant, vigiles endormis (79 R$, 60 s, tout le serveur) | retour en 11 s : ça passe. Un objet Rare de zone 6 rapporte 62,5 M$/s, contre 3 $/s pour un Commun de zone 1 |

Aujourd'hui, ouvrir la zone 6 seul demande le Magma Hammer (4 M de dégâts, 5,1 s ; en argent du jeu ou à 499 R$). L'offre viderait aussi la vente des armes en Robux.

## Produits à créer, plus tard, sur ton accord

Au nom du groupe, DEV et PROD, hors vente, sans prix régional. Ids PROD : `prodIds` dans le bloc « offres proposées selon l'endroit » de `Config/Monetization` ; Ids DEV : `Config/ProductIds`.

| Clé | Nom | Description (V0) | Prix |
|---|---|---|---|
| `ShopLock30` | Lock 30 min | Locks your shop for 30 minutes. Unused time is saved when you leave. | 19 R$ (à revoir, voir plus haut) |
| `DoorSmash` | One-Hit Door | Break a player's shop door in one hit. One use. | 19 R$ |
| `WindowSmash` | One-Hit Window | Break a store window in one hit. One use. | à fixer |
| `QuickGrab` | Quick Grab | Steal from players' shops without holding the button. N steals. | à fixer, avec N |

## Ce qui manque avant de vendre

1. **La carte** : l'écran de Clément, puis un contrôleur client qui la branche. Sans elle, rien ne s'achète, même allumé et créé. Elle a deux états : à acheter, ou déjà payé (attribut `Paid…` présent) où le clic vise la cible sans rien acheter. Noms proposés, déjà dans L-817 : `UI_ContextOffer` avec `Card`, `Title`, `Icon`, `EffectLabel`, `PriceLabel`, `BuyButton`, `CloseButton`. Facultatif : `UsesLabel` pour ce qui reste (attributs `PaidDoorSmash`, `PaidWindowSmash`, `PaidQuickGrab`). Icônes : `ICON_SKILL_QuickGrab` existe ; à faire, `UI_Icon_DP_ShopLock30`, `UI_Icon_DP_DoorSmash`, `UI_Icon_DP_WindowSmash`.
2. **Le rythme des cartes** (délais, fermetures, nombre par séance ; L-817 point 3) : à coder avec la carte.
3. Un test humain de chaque achat (C2).

## Questions pour Cantin

1. **Lock 30 min** : quel prix ? Conseil : plus cher que Lock 10 min (30 R$). Limite A19 : oui ?
2. **Porte d'un coup** : contre tous les joueurs ou seulement les bots (L-817) ? Conseil : tous, avec A20.
3. **Vitrine d'un coup** : quel prix, et A21 à une zone ?
4. **Quick Grab** : prises ou permanent, combien, quel prix, et A22 ?

## Vérifications

- **Banc `offresuncoup`** : 328 vérifications, 0 échec. Neuf passes sur les vrais services et le vrai `PvPController`, vrai méga lock compris, et 64 mutants tous rouges. Lancé directement, pas par le lanceur : son fichier est hors de mon worktree. Ligne à y ajouter : `"offresuncoup:$REPO/tools/ironix/bancs/offresuncoup-banc/run.sh:$REPO"`. Le banc entier dure plus de 5 min sur machine chargée, proche du délai de 600 s.
- **Typecheck A/B** contre `integration-2212` : 28 et 1 des deux côtés, aucune différence.
- **23 bancs voisins** par le lanceur, tous verts sur l'arbre du commit : bouclierachat, bouclierbase, lockfor, lockbutton, lockshoprange, pvp2112, vitrepnj, vitrine2112, vitrecoups, vitreferme, vitrepresentoir, portes, achats1312, achatsdecisions, a53, a520, revenge2212, volsimple, publicationpaires, admin-cible, greedyfix, convoite, verroupiege.
- **cadeau** : vert avant ces corrections, pas relancé depuis.

Pas vérifié : un vrai écran, un vrai achat Roblox, le ressenti. « Un autre braquage en cours », « déguisé » et « attrapé » : les deux premiers sont testés avec des bouchons de `StoreHeistService` et `DisguiseService`, le troisième n'est que relu. L'invite au sol (`UnboxController`) est relue, pas rejouée ; celle du présentoir l'est. La remise à zéro d'un profil est lue dans le code (`Monetization` gardé entier).
