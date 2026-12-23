# Lot `tapisneufs` (L-1016) : les dix tapis de Clément en jeu

Interrupteur `TreadmillNewModels` / `…Dev` = true (visuel seul). Coupé, ou modèle absent : le jeu d'avant. Aucun Play, rien poussé.

## Quel tapis à quel niveau : le tableau de Clément (23/12 au soir)

Source : `docs/claude/notes/2026-12-23_valide_matin/tapis_regle_25_niveaux.md`. Il remplace la V0 du matin. **En gras**, les neufs.
1 Base · 2 Silver · **3 Supermarket** · 4 Gold · **5 Ring** · 6 CashRegister · **7 Pizzeria** · 8 Police · **9 Bowling** · 10 LaserVault ·
**11 Garage** · 12 Ice · **13 Sorting** · 14 Toxic · **15 FireTruck** · 16 Candy · **17 Cinema** · 18 Fire · **19 Concert** · 20 Void ·
**21 UFO** · 22 Casino · **23 MoneyPress** · **24 Vault** · **25 SkyMall**.
Zones 7 à 12 : 26 Japan · **27 Hamster** · **28 Forge** · **29 Egypt** · **30 Castle** · **31 Turtle**. Zone fermée : pas de niveau en plus.

Pas encore posé : le tapis du niveau d'avant. Il manque (place lue le 23/12 au matin) les modèles `PLOT_Treadmill_` Supermarket, Garage,
Sorting, Cinema, Concert, UFO, SkyMall et Egypt, et les 18 images `UI_Icon_Treadmill_` de tous les neufs (Japan a la sienne).
Aucun alias : PetShop, Viking, Knights et Atlantis n'ont jamais été posés, et le profil n'enregistre que le niveau.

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

- (Lot du matin ; le tableau de Clément a ensuite porté `tapisneufs` à 681 vérifications et 10 mutants.) Banc neuf `tapisneufs` : 603 vérifications, 0 échec ; passes allumée (zones 7 à 12 ouvertes), zones du dépôt, coupée ; 9 mutants sur 9 vus.
  Niveaux 1 à 31, modèle absent ou sans `UsePoint`, arrivée d'un joueur existant, achat, départ, prix et gains ; chaque modèle à 61 instants
  contre la fonction de la note de Clément, et 9 positions écrites à la main ; coups, arrêt, distance, OFF, hors champ, autre joueur.
- Voisins : `unlockv5` 217 (2 contrôles ajoutés), `zone7prep` 384, `zones8a12` 5 796, `fidelitemonde` 72, `mobileperf` 29, `l825` 108,
  `a65` 89 : 0 échec. Validation OUI pour b740dd21 (`.lancements-bancs/20261223-124311-b740dd21`).
- Typecheck : 28 / 1, aucune erreur nouvelle.
- Pas prouvé : le rendu en jeu et un vrai téléphone.

## À regarder en jeu

`workspace:SetAttribute("TreadmillLevelTest", n)` côté serveur, en Studio, montre le tapis du niveau enregistré n (n = niveau affiché − 1).
Regarder surtout Ring (4), Bowling (8), FireTruck (14) et Vault (23) en course, et le panneau d'amélioration à côté.
