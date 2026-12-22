# Lot H, 22/12 : offres de serveur retirées de la boutique Robux (L-984), études L-985 et L-992

Base `a51521b2`, branche `worktree-agent-aa36d38e804aa3752`, rien poussé, aucun Play, aucune écriture dans Studio (lectures en Edit
seulement), rien changé chez Roblox.

## L-984 : fait (statut : Codé, Vérifié auto)

Interrupteur neuf `ServerOffersHidden` / `ServerOffersHiddenDev`, à `true` (DEV et PROD), coupable à chaud
(`/feature ServerOffersHidden off`, ou clé Configs `Feature_ServerOffersHidden`). À `false`, tout revient comme avant.

| Endroit | Effet |
| --- | --- |
| Boutique Robux | les cartes Server Luck, Server Cash et Server Speed (×2, ×4, ×8) ne sont plus créées ; un clic tardif sur une carte ne fait rien |
| Vue des chances | ne s'ouvre plus pour ces offres, se ferme si elle était ouverte à la bascule |
| Demande au serveur | `PromptServerLuck` d'un client modifié est refusé, sans fenêtre |
| Tapis, offres automatiques | elles n'y proposaient pas ces offres : rien à retirer |
| Admin, cadeaux du serveur, samedi | inchangés |
| Déjà payé | reçu payé ou en attente livré ; tranche en cours ou gardée (`ServerLuckKeep`) appliquée et affichée en pastille |

`Ready` des 9 produits reste vrai exprès : à faux, un reçu déjà payé serait refusé.
Aucun trou : dans la place DEV, `BoostsSection.Grid` a une seule colonne et seulement des gabarits invisibles. La section BOOSTS garde ses
autres cartes (×2 Cash, ×2 Speed, ×3 Luck, Lock 10, Sleep Guards), son titre n'est pas vide. Rien déplacé (attente de la v32).

### Fichiers

- Possédés : `src/shared/Config/Features.luau` (bloc de fin), `src/shared/Config/Monetization.luau` (`ServerOfferHidden`),
  `src/client/Controllers/RobuxShopController.luau`, `src/client/Controllers/RobuxShop/ChanceView.luau`. `ChanceDetails` : non touché (calcul pur).
- **Accroches hors du lot** : `src/shared/Config/LiveFeatures.luau` (2 lignes : à chaud) ;
  `src/server/Services/MonetizationService.luau` (1 ligne dans `onPromptServerLuck`, fichier du lot C).
- Bancs : `tools/ironix/bancs/offres984-banc/` (neuf) ; `offres984` et `offres984mut` ajoutés à la fin du lanceur hors dépôt.
- Bancs alignés : `catalogue950`, `boutique1412`, `cadeau`, `achats1312`, `robuxbulles`, `oddsfix`, `l885` testent les offres de serveur ; ils les
  remettent sur leur copie. Aucune attente changée ; copies `.avant-l984`.

### Preuves

| Contrôle | Résultat |
| --- | --- |
| `offres984` | SUCCES : 116 vérifications, passes retirée et coupée, serveur et boutique |
| `offres984mut` | SUCCES : 7 mutants, 8 passes, toutes rouges |
| Typecheck A/B (`scratchpad/tc-H`, jamais `scratchpad/tc`) | 28 / 1 des deux côtés, aucune erreur nouvelle |
| `boutique1412`, `robuxbulles`, `achats1312` | SUCCES après alignement |
| `l885` (6), `oddsfix` (12), `catalogue950` (3) | rouges, échecs identiques à ceux de la base `a51521b2` rejouée (textes et chances d'avant ce lot) |
| `a247` | rouge ancien : même échec au commit `980e8aed` (compte des produits en vente) |
| `cadeau` | SUCCES après alignement : 988 vérifications (premier lancement : DELAI) |

**À voir par le chef** : `serverluckstairs` (banc hors dépôt, partie boutique et serveur) va sans doute rougir pour la même raison ;
non lancé (limite de 8 voisins). Correction : la même mise à `false` de `ServerOffersHidden` et `…Dev` sur sa copie.

## À décider par Cantin : mettre aussi les 9 produits hors vente chez Roblox

**Oui, je le recommande**, après la publication PROD. Le jeu ne peut pas empêcher un client modifié d'ouvrir lui-même la fenêtre d'achat de
Roblox avec l'Id du produit, et la doc Roblox dit qu'un produit « Listed » peut aussi se vendre hors du jeu. S'il achetait quand
même, il serait livré : pas de perte pour lui, mais l'offre resterait achetable. La doc ne dit pas noir sur blanc qu'un reçu en
attente est encore livré une fois le produit hors vente (attendu, non confirmé) : laisser quelques jours entre les deux.

| Offre ×2 / ×4 / ×8 | PROD | DEV |
| --- | --- | --- |
| Server Luck | 3743231933 / 3743231953 / 3743231976 | 3743231996 / 3743232055 / 3743232069 |
| Server Cash | 3747321003 / 3747321011 / 3747321025 | 3747321341 / 3747321355 / 3747321367 |
| Server Speed | 3747321040 / 3747321050 / 3747321054 | 3747321386 / 3747321397 / 3747321407 |

## L-985 et L-992 : études, aucun code

Note : `docs/claude/notes/2026-12-22_reponses-clement-985-992.md`.

- **L-985** : gramophones déjà possédés ×25 en $/s (environ 494 M à 12,35 Md). Fusées inchangées si leur ligne reste dans `Items`. 60 / 25 / 10 / 4 / 1
  garde les totaux par rareté. `Items`, `Monetization`, maquette v33 et billboard du hub sortent ensemble ; case `Odd_6` à retirer.
- **L-992** : oui, marches solides. (1) hauteurs et portée bonnes ; (2) le vigile ne monte pas mais sa ronde se réduit : `GuardPatrol_NN` à poser ;
  (3) chapeau posé, voulu ; (4) le joueur reste au sol. Deux alertes neuves : le colis ouvert se pose à 1,1 stud de la première marche (il y
  entre), et les colis de zones 4 à 6 sont plus gros que les marches.

## V0 (à redire si besoin)

- Interrupteur à `true` en PROD aussi (retrait demandé partout).
- Refus silencieux côté serveur : aucun message au joueur.
- L-992 : 2 studs par marche avec des colis réduits, `GuardPatrol` 4 à 8 points, colis ouvert posé à 6,5 studs pour la marche du fond.

## Pour les docs du chef (pas à moi)

- Réserve : « Offres de serveur Robux (Server Luck, Cash, Speed), retirées le 22/12 (L-984) ; retour : `ServerOffersHidden` et `…Dev` à `false`, produits
  remis en vente ».
- Liaison : L-984 codée ; L-985 et L-992 répondues (lien vers la note) ; journal du doc partagé, section 0 : boutique sans offres de serveur.

## Ce que Cantin regarde en jeu (pas de fiche : rien de payant à tester)

Boutique Robux, section BOOSTS, sur PC et téléphone : plus aucune carte SERVER, pas de trou, le titre et les autres cartes sont là.
