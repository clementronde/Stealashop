# Bouclier de base (L-981) : phases 1 et 2

Base de la phase 2 : 5f27496f. Statut : `Codé`, `Vérifié auto` ; ni joué ni relu par un autre. DEV seulement (`BaseShieldDev = true`), aucun produit Roblox créé, aucune offre visible (`BaseShieldShop` false / false, Ids à 0).

## Ce qui est en place

- `src/shared/Config/BaseShield.luau` : attribut de parcelle `BaseShieldUntil` (heure serveur de fin, absent sans bouclier ; c'est ce que lira le dôme), essai 600 s, offres 1 h / 24 h / 72 h à 49 / 99 / 199 R$, textes, `FormatTime`, `Left(plot, now)`.
- `src/server/Services/BaseShieldService.luau` : fin en heures réelles dans le profil (`BaseShieldUntil`), essai une seule fois (`BaseShieldTrial`), `GrantFor(player, secondes)` pour le reçu (n'écrit que le temps, ne sauvegarde pas : le reçu et le temps partent ensemble), coups refusés, chute, reprise au retour, un seul `task.delay` par bouclier, aucune boucle.
- Panneau de la boutique : « SHIELDED 23h 59m » (`PvPController`). `RefusedHit` : raison « Shielded », donc pas d'impact.
- `Features` : `BaseShield` false / Dev true, `BaseShieldShop` false / Dev false. Coupé en route, le bouclier déjà posé ne protège plus (`BaseShield.Left` relit l'interrupteur).
- Commande de chat admin sur soi-même, sur le modèle de `/bubble` : `/shield trial`, `/shield reset`, `/shield <secondes>`. Jeu DEV et Studio (place DEV ou non publiée) ; en PROD, TEST et LAB la commande n'est pas créée. Le panneau admin ne change pas.
- `PvPService` : aucune prise, au présentoir ni au sol, dans une boutique sous bouclier (`shopRefusal`) ; la fenêtre de vol gardée pour ceux qui sont restés dedans se ferme (`sealedStep`), sinon ils volaient à la fin du bouclier sans recasser la porte.
- `MonetizationService`, `Config/Monetization`, `Config/ProductIds`, `Types/Profile` : trois produits (onglet Boosts), branchés sur le chemin commun des reçus. Une offre à Id 0 n'a ni carte ni achat. Pas de version cadeau.
- `AdminService` : `BaseShieldUntil` gardé par le RESET (nouveau et ancien chemin) ; RESTORE garde le temps du jour, ni celui de la copie ni la somme.

## V0 prises (changeables)

- Le premier coup sur la porte d'un autre joueur est **retenu** et affiche l'avertissement ; le suivant compte. L'avertissement revient après 30 s sans frapper cette porte. Sans ça, une porte presque cassée ferait tomber le bouclier avant le message.
- Vol subi alors qu'un bouclier est déjà actif (vol commencé avant) : l'essai n'est pas consommé, il reste pour un vol suivant.
- Seul celui qui casse la porte perd son bouclier. Un joueur sous bouclier qui vole par une porte cassée par un autre le garde (mots de Cantin : « casse la porte »).
- Vol fini après le départ de la victime : pas d'essai pour ce vol, il viendra au suivant.
- Icône et couleur des offres : celles de Lock 10 min, en attendant Clément.
- Bouclier fini pendant l'absence : un message au retour. Il part au chargement du profil, donc il peut passer sous l'écran de chargement.

## Écarts au plan de la phase 1

- **`ShopGlassExit` et `ShopGlassExitController` ne changent pas.** Le plan faisait éjecter les intrus comme sous le verrou. Or la vitre se traverse déjà de l'intérieur vers dehors, sans retour, porte intacte : sous bouclier seul, l'intrus sort à pied, sans être téléporté. Verrou en plus : ce sont ses règles (piège de 15 s, puis vitres ouvertes). `ShopGlassExitThrough` coupé : l'éjection d'avant.
- **Achat avec le bouclier coupé** : le reçu reste chez Roblox, qui le rappelle, comme Lock 10 min. Rien n'est noté ni perdu.
- **« Ses amis entrent comme avant »** : je n'ai trouvé aucune règle d'entrée pour les amis dans le code (ils ne comptent que pour des bonus). Un ami est donc traité comme tout visiteur, avec ou sans bouclier.

## Façons d'ouvrir ou de vider une boutique

| Entrée | Sous bouclier | Preuve |
| --- | --- | --- |
| Coups sur la porte (toute arme, coup spécial) | refusés | banc |
| Présentoir, objet au sol, y compris porte restée ouverte | refusés | banc |
| Prise commencée avant le bouclier | refusée à la fin du maintien | banc |
| Intrus dedans, bouclier seul | ne prend rien, sort à pied, ne rentre pas | banc |
| Intrus dedans, bouclier puis verrou, ou l'inverse | ne prend rien pendant le mini-jeu, sort par les vitres, ou à pied si le verrou finit avant | banc |
| Intrus resté jusqu'à la fin du bouclier | doit recasser la porte | banc |
| Vol déjà parti avec l'objet | continue jusqu'au dépôt | banc |
| Crochetage, gifle, taser, piège, menottes, lasso, ressorts, `StoreHeistService`, `StoreSmashService`, méga force, robot, agent | sans effet sur une boutique de joueur | lecture |

## Preuves

- `bouclierbase` (vrais `BaseShieldService`, `PvPService`, `WindowService`, `PlotService`, `CarryService`, et pour les passes `vol` : `LockTrapService`, `GlassThrowService`, `SkillTreeService`, `RevengeService`, `ShopGlassExitController`). Bouchons : profil, tuto, objets au sol, bot. Passes `on`, `off`, `dev`, `prod`, `vol`, `vol-revenge` (Revenge allumé), `vol-off` ; 17 mutants.
- `bouclierachat` (vrais `MonetizationService`, `DataService`, `BaseShieldService`, `Config`) : reçu rejoué ; deux achats de suite, puis en même temps ; erreur avant l'écriture (dette, donnée une fois) et après (aucune dette) ; départ avant la confirmation ; serveur perdu ; autre serveur ; bouclier coupé puis rallumé ; Id 0, vente coupée, bouclier coupé, dépôt tel quel. 9 mutants. Bouchons : porte, vol.
- `prodreset` : temps payé gardé par le RESET (deux chemins), pas doublé par RESTORE ; 3 mutants de plus.

Lancement du commit 96fea879 (lanceur, 34 bancs, deux à la fois) :

- verts : `bouclierbase` 212 vérifications, `bouclierachat` 137, `prodreset`, `prodresetcoupe`, `pvp2112`, `refusedhit`, `verroupiege`, `wanted2212`, `vitreferme`, `vitresortie`, `l823`, `l824`, `trouexpulsion`, `lockchase`, `robrules`, `a442`, `achats1312`, `achatsdecisions`, `boutique1412`, `robuxweek`, `robuxcrate`, `offres984`, `l911`, les quatre `pc1712achats…` ; `cadeau` (988) au second lancement, délai porté à 1800 s ;
- rouges, rejoués sur 5f27496f avec exactement les mêmes échecs : `lockfor` 1, `l440` 2, `longlock` 59, `catalogue950` 3, `volsave` 6 ;
- `cadeaumut` : 16 mutants attrapés, au second lancement aussi (le premier avait dépassé 600 s, machine chargée) ;
- `revenge2212` (pas inscrit au lanceur, lancé à la main) : 142 vérifications, 0 échec.

Typecheck 5f27496f / phase 2 : ancien solveur 28 / 28, nouveau 1 / 1, require inconnus 0, aucune différence.

Non prouvé : deux vrais serveurs (simulés par un départ puis un retour avec le profil sauvegardé) ; la physique réelle de la vitre et des portes (faux Roblox) ; un vrai achat Roblox (aucun produit créé).

Limite connue : l'essai offert (`BaseShieldTrial`) n'est pas gardé par un RESET. Un joueur remis à zéro par un admin peut donc recevoir un nouvel essai de 10 min.

## Risque pour le joueur

- Temps payé perdu ou donné deux fois : couvert au banc ; un achat réel reste à jouer avant d'ouvrir la vente.
- Bouclier tombé sans comprendre : d'où le coup retenu et le message.

## À jouer par un humain, (DEV, 2 comptes, environ 10 min)

- Préparer : sur le compte A (admin), `/shield reset`, tuto et protection débutant finis.
- Faire : B vole un objet à A ; B retape sur la porte de A ; A quitte 2 min et revient ; A frappe la porte de B jusqu'à la casser.
- Observer : message « FREE shield » chez A ; porte refusée et temps restant chez B ; au retour, 2 min de moins ; avertissement au premier coup de A, puis bouclier perdu.
- Problème si : B prend encore un objet, le temps repart à 10 min, un second vol redonne un essai.
- Raccourcis : `/shield trial` sans vol, `/shield 60` pour voir la fin.
