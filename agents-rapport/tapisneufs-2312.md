# Lot `tapisneufs` (L-1016) : les dix tapis de Clément en jeu

Interrupteur `TreadmillNewModels` / `…Dev` = true (visuel seul). Coupé, ou modèle absent : le jeu d'avant. Aucun Play, rien poussé.

## À trancher d'abord : quel tapis à quel niveau (V0)

La règle de Clément, `tapis_regle_25_niveaux.md`, est citée par `effets_tapis.md` mais **n'est pas dans le dépôt**. Répartition V0 :
les paliers d'avant gardent leur premier niveau, les dix neufs vont dans les niveaux où rien ne changeait.

| Niveau | Tapis | Niveau | Tapis | Niveau | Tapis |
| --- | --- | --- | --- | --- | --- |
| 1 | Base | 10 | LaserVault | 19 | **Forge** |
| 2 | Silver | 11 | **MoneyPress** | 20, 21 | Void |
| 3 | **Pizzeria** | 12 | Ice | 22 | Casino |
| 4 | Gold | 13 | **Vault** | 23, 24 | **Castle** |
| 5 | **Bowling** | 14 | Toxic | 25 | **Turtle** |
| 6 | CashRegister | 15 | **Hamster** | 26 | Japan (zone 7) |
| 7 | **Ring** | 16, 17 | Candy | 27 à 31 | PetShop, Viking, Egypt, Knights, Atlantis : pas livrés |
| 8 | Police | 18 | Fire | | |
| 9 | **FireTruck** | | | | |

**Question à Clément** : Hamster, Forge, Castle et Turtle étaient-ils prévus pour les zones 8, 9, 11 et 12 (niveaux 27, 28, 30, 31) ?
Leurs thèmes y ressemblent ; c'est une supposition, rien ne l'écrit. Si oui, déplacer quatre lignes de
`Config/Upgrades` (`TreadmillNewVariants` vers `TreadmillLevelVariants`) ; mais on ne les verrait pas avant ces zones.

## Ce qui change pour le joueur

- Presque chaque niveau de tapis (jusqu'à 25) apporte un nouveau modèle. Prix, Speed et gains inchangés.
- Un joueur existant voit le tapis de son niveau à sa prochaine arrivée ; son profil n'est pas touché.
- En course : pièces mobiles et particules de Clément, chez tous les joueurs proches. Japan a aussi ses pétales.
- La carte Unlocked suit la même règle (une seule fonction, `Upgrades.TreadmillVariantFor`).

## Fidélité

`motion` et `fromAttributes` : code de la note de Clément tel quel, plus deux lignes sans effet visible : le centre du tapis (saut hors
champ) et un essai `motion(a, 0)`, pour qu'un attribut mal posé donne une ligne au départ au lieu d'une erreur à chaque image.

## Modèles lus dans la place (DEV, Edit, 23/12)

Studio annonce la version 2816 de la place ouverte, mais les dix modèles de la v2882 y sont.

- Les dix ont `UsePoint`, `Belt` et sa `BeltTexture`, `UpgradePoint` (même place et même sens que Base), `UseZone`, `<Nom>FX/RunBurst` posé
  éteint ; 13 à 27 pièces, toutes ancrées ; aucun script, aucune lumière. Attributs `Run…` complets.
- Triangles : non mesurés (Studio ne les donne pas par script).
- **Écarts pour Clément** : (1) aucune image `UI_Icon_Treadmill_<Nom>` pour les dix : la carte Unlocked garde l'image de l'écran ;
  (2) `MoneyPress`, émetteur `Bills` : un attribut `Image = "@Bill"` oublié, sans effet ; (3) aucun autre écart.

## Coût téléphone

- Au repos : 0 particule pour les dix (Ice en a 69 et Toxic 68 en permanence).
- En course, particules continues : Turtle 56, FireTruck 44, Castle 30, Vault 28, Pizzeria 25, Hamster 23, MoneyPress 15 ; par coups : Ring,
  Bowling, Forge.
- Pièces déplacées par image : 10 au plus (Bowling). Personne ne court, à plus de 150 studs ou VISUAL EFFECTS sur OFF : 0.
  Tapis hors du champ de la caméra : 0 (avec `MobilePerfLite`) ; ses émetteurs restent allumés, comme pour les autres tapis.

## Contrat

`Contract/Models` : les modèles `PLOT_Treadmill_*` d'Assets sont maintenant vérifiés (`UsePoint`, `Belt`, et `UpgradePoint` facultatif).
Les 23 modèles et les 7 tapis de parcelle posés les ont : aucune ligne attendue (lu par script, ContractChecker pas relancé).

## Preuves

- Banc neuf `tapisneufs` : 603 vérifications, 0 échec ; passes allumée (zones 7 à 12 ouvertes), zones du dépôt, coupée ; 9 mutants sur 9 vus.
  Niveaux 1 à 31, modèle absent ou sans `UsePoint`, arrivée d'un joueur existant, achat, départ, prix et gains ; chaque modèle à 61 instants
  contre la fonction de la note de Clément, et 9 positions écrites à la main ; coups, arrêt, distance, OFF, hors champ, autre joueur.
- Voisins : `unlockv5` 217 (2 contrôles ajoutés), `zone7prep` 384, `zones8a12` 5 796, `fidelitemonde` 72, `mobileperf` 29, `l825` 108,
  `a65` 89 : 0 échec. Validation OUI pour b740dd21 (`.lancements-bancs/20261223-124311-b740dd21`).
- Typecheck : 28 / 1, aucune erreur nouvelle.
- Pas prouvé : le rendu en jeu et un vrai téléphone.

## À regarder en jeu

`workspace:SetAttribute("TreadmillLevelTest", n)` côté serveur, en Studio, montre le tapis du niveau enregistré n (n = niveau affiché − 1).
Regarder surtout Bowling (4), Ring (6), Forge (18) et Turtle (24) en course, et le panneau d'amélioration à côté.
