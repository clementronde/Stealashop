# Bouclier de base : nouveaux prix, Lock 10 min retiré de la vente (L-981, 23/12)

Base : 01b94714. Statut : `Codé`, `Vérifié auto`. Aucun produit créé chez Roblox, `BaseShieldShop` toujours éteint : rien ne change en jeu aujourd'hui.

## Ce qui change pour le joueur

- Quand le bouclier sera en vente : 1 h à 19 R$, 24 h à 59 R$, 72 h à 119 R$ (avant : 49, 99, 199). Durées inchangées.
- Le même jour, la carte « Lock 10 min » (30 R$) sort seule de l'onglet Boosts, et n'est plus proposée en cadeau. Même règle en DEV et en PROD.
- Un Lock 10 min payé, un reçu en attente ou rejoué, un don à refaire et un cadeau payé sont toujours livrés. Verrou en cours, verrou gratuit et Long Lock : pas touchés.
- Bouclier pas en vente (interrupteur coupé, ou produits pas créés dans ce jeu) : boutique identique.

## Comment

- `Config/BaseShield.Offers` : les trois prix.
- `Monetization.OfferHidden(key)` : offre de serveur retirée (L-984), ou `Lock10` quand une durée du bouclier au moins est vraiment en vente (`BaseShield` et `BaseShieldShop` allumés, Id créé). Lue par les cartes (`RobuxShopController.offersOf`) et par les cadeaux (`GiftProposed` : bouton et demande au serveur). `Ready` de `Lock10` ne bouge pas : c'est lui qui livre les reçus.
- Commentaires seuls hors de ma liste : une ligne de `Features.luau`, une de `ProductIds.luau`.

## Chemins qui proposent Lock 10 min

| Chemin | Bouclier en vente |
| --- | --- |
| Carte de la boutique Robux | retirée |
| Cadeau (bouton et demande au serveur) | retiré (`RobuxGift` est de toute façon en Réserve) |
| Admin | ne vend rien ; l'essai de Studio (`MonetizationTest`) marche encore |
| Offres selon l'endroit, HUD | n'en proposent pas |
| Page Roblox du jeu | hors du code : mettre Lock 10 min et son cadeau hors vente chez Roblox, à la main, le jour où le bouclier est mis en vente. Un achat fait par là serait livré |

## Palier pour la couleur du dôme

`BaseShieldTier` existe sur la parcelle (1 = 1 h et 10 min offertes, 2 = 24 h, 3 = 72 h), posé juste avant `BaseShieldUntil`, sauvegardé, retiré avec lui. Il garde le plus grand palier reçu tant que le bouclier dure. Un seul écart avec les mots de Clément : les achats s'additionnent en une seule durée, donc 72 h puis 1 h reste violet rose pendant les 73 heures, dernière heure comprise. Pas changé.

## Preuves

- Lanceur, commit beca0b1a, « Validation : OUI », 9 bancs, 0 échec : `bouclierachat` 264, `bouclierbase` 284, `offres984` 151, `offres984mut` 11, `boutique1412` 264, `boutiquev26` 126, `lockfor` 34, `p1divers` 110, `cadeau` 988 (dossier `.lancements-bancs/20261223-123007-beca0b1a`).
- Bouclier en vente (`offres984` passe vente, `bouclierachat` passe on) : Lock 10 min caché, reçu livré une fois, rejoué sans second verrou, don à refaire et cadeau payé livrés.
- Pas en vente (vente coupée ; produits pas créés) : même liste de cartes, dans le même ordre. Les deux passes donnent le même résultat sur le code d'avant (01b94714).
- Mutants neufs, tous rouges : carte gardée (2), Lock 10 min caché sans vente (4), reçu perdu, cadeau encore proposé, ancien prix.
- Typecheck 01b94714 / beca0b1a : ancien solveur 28 / 28, nouveau 1 / 1, require inconnus 0, aucune différence.
- Pas fait : relecture par un autre agent (argent réel, à faire avant la fusion), aucun essai en jeu. Le prix montré sur la carte vient de Roblox : pas vérifiable sans les produits.

## Reste à faire, hors de ce lot

- `docs/claude/passation-chef-code-2026-11-28.md` ligne 41 et `docs/claude/topos/2026-12-23_topo.md` ligne 119 portent encore 49, 99 et 199 R$.
- Réserve, L-817 : « Lock 30 min à 19 R$ » fait le même doublon avec 1 h de bouclier à 19 R$. À revoir avec Cantin avant de le coder.
- Produits à créer à 19, 59 et 119 R$ (accord de Cantin), DEV et PROD, puis leurs Ids.
- Un vrai achat reste à jouer avant d'ouvrir la vente (argent réel).
