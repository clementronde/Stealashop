# Lot R : zone 3 à 300 000, Speed à la première rareté rapportée (Cantin 22/12, L-995 points 1 et 4)

Base : `integ-2212` à 522fbc8c (`main` 155103f6, ce lot et le geste), fusionné. Statut : Codé, Vérifié auto. Rien poussé, rien touché dans Studio, aucun Play.

## A. Zone 3 à 300 000
- `Config/Zones` : `ZONE3_SIGN_SPEED = 300_000`, interrupteur `Zone3Sign` / `Zone3SignDev` = true, table 2 seulement, lu au chargement. `Economy.SpeedRequired` reste à 1,6 M (repère de conversion). Panneau, bandeau, tapis, tuto et barre d'objectif lisent `Config/Zones`. Zone 4 : 170 M.
- Rampe du vigile : aucun réglage changé. Au modèle (`ZONE=3 bash tools/ironix/poursuite/rampe-zone2.sh`), 5 départs :

| Speed | Résultat |
| --- | --- |
| 150 000 | attrapé 4 fois sur 5 |
| 200 000 | attrapé 2 fois sur 5 |
| 225 000 | s'échappe avec 10 à 27 studs ; 0,3 s d'arrêt : attrapé |
| 300 000 (panneau) | s'échappe avec 32 à 35 studs, même avec 0,3 s d'arrêt |
| avant, 1,6 M à son panneau | 35 à 42 studs |

## B. Speed à la première rareté
- Interrupteur `RarityDiscoverySpeed` / `Dev` = true, lu à chaque rangement et à chaque chargement de profil, serveur seulement ; dans `LiveFeatures.Hot` : se coupe sans nouveau serveur (en PROD la clé `RarityDiscoverySpeed` suffit, dans le DEV il faut couper les deux). Montants : `Config/Index.RarityFinds` (150 ; 15 000 ; 300 000 ; 3 M ; 250 M ; 6 B).
- `UnboxService.stowItem` appelle `IndexService.PayRarityFind` seulement quand `StoreHeistService.OriginOf` rend un magasin de la map. Même exécution que l'objet, avant l'Index et avant la sauvegarde immédiate.
- Règle de Cantin (22/12, remplace « volé et ramené par lui ») : la prime va à celui qui range l'objet, quel que soit le chemin entre les mains. Un ami avancé peut donc en offrir une. Un seul versement par objet : celui qui l'a pris ou porté avant n'a rien. Le champ `TakenBy` est retiré ; `CarryService`, `StoreHeistService` et `Types/Carry` sont identiques à `main`.
- `UnboxService.storeZoneOf` écarte seul le reste : préfixe « Truck_ » (camion, fourgon, pluie « Truck_ItemRain »), rayon d'événement en place (`OriginOf` rend `true`), rayon retiré ou inconnu (`nil`). Un objet volé dans une boutique passe par PvPService, jamais par ce rangement. Rien à corriger là.
- Zone du couple : celle de l'objet, au plus celle du magasin ; Secret : celle du magasin.
- Cadeau, admin (don d'objet), vol entre joueurs, camion, fourgon, tour, pluie, caisse Robux : ni prime ni couple pris.
- Profil : `RarityFinds[« zone:rareté »] = true`, facultatif, absent du gabarit. Absent au chargement : rempli depuis l'Index, sans rien verser ; les objets de la caisse Robux (`Exclusive`) et les objets hors tirage (`OutOfDraw`, donnés en cadeau) n'y prennent aucun couple. RESET : tout est à regagner, même avec des objets Robux gardés. Copie et RESTORE : le champ suit le profil entier. Renaissance : gardé, une fois à vie.
- Couple noté avant le versement ; si StatsService refuse, il est rendu.
- Message existant (`Notify`, vert) : « NEW RARITY! +150 Speed », montant × trail. Pendant le tuto, UI_Toast ne montre qu'un message à la fois : il passe après « Item secured! ».
- Tuto : l'étape du tapis compte des secondes de tapis, pas de la Speed ; les 150 du premier vol ne la sautent ni ne la raccourcissent (lu dans TutorialService).

### Simulateur (débutant, 201 parties, zone 2 à 3K, zone 3 à 300K ; joueur qui suit la barre d'objectif / qui ne la suit pas)
| | zone 2 | zone 3 | zone 4 | zone 6 |
| --- | --- | --- | --- | --- |
| sans prime | 3,6 / 7,1 min | 14,3 / 15,2 min | 1 h 30 / 1 h 31 | 27 h 03 / 27 h 05 |
| par rareté (codé) | 3,5 / 6,8 min | 13,7 / 14,1 min | 1 h 29 / 1 h 27 | 27 h 01 / 27 h 11 |
| par objet (étude d'avant) | 3,5 / 6,0 min | 13,2 / 13,6 min | 1 h 25 / 1 h 26 | 27 h |

Les montants restent bons : 5 primes dans la première heure (médiane), un coup de pouce visible au début, aucun effet sur le long terme (les écarts en zone 6 sont du bruit). Non changés.

## Preuves
- `rarete2212` (neuf) : 465 vérifications, 0 échec. Rangement seul : allumé, par `…Dev`, coupé. Partie « prise » : le chemin entier, de la caisse à la zone safe, avec les vrais StoreHeistService, CarryService, UnboxService et IndexService et les vrais remotes : pris et rangé, ramassé par un autre, relais puis repris, dénonciation (`Transfer`), retour au rayon (un seul versement à chaque fois, l'autre joueur n'a rien) ; pluie, camion, tour, tour retirée pendant le portage, objet volé à un joueur (rien). RESET : texte du vrai `keepPurchases` d'AdminService. Achat : vrai reçu Robux de la caisse. Mutants : 21 rouges sur 21, dont pluie payée, objet volé à un joueur payé, premier preneur payé, tous les porteurs payés. Lancé directement, pas encore dans le lanceur.
- `debut2212` : 454, 0 échec, avec la partie `fuite3` (zone 3) et le mutant `seuil3` (rouge). Les 13 anciens mutants n'ont pas été relancés.
- `panneaux1612` adapté à 3K et 300K : 541, 0 échec.
- Voisins (reçu `20261222-173752-0556fe68`, `--jobs 4`) : carrynotlost, stowsave, coteobjet, debut2212 verts. `prodreset` vert au commit 925a5926 (reçu `20261222-170518-925a5926`), pas relancé depuis. `clement1412` y était rouge dans sa seule partie zones : elle attend `Zone1WindowHP5 = false`, `main` a `true` (pas ce lot).
- Voisins du premier rendu (reçu `20261222-163217-36f19191`) : stowsave, indexf2r, firstheist, zone7prep, prodreset, debut2212 verts. `a486` et `zone2easy` rouges aussi sur la base (reçu `20261222-163419-76107217`).
  - `zone2easy` : s'arrête sur la base aussi (il cherche `Zone2Easy = false`). `Zone3Sign` y est maintenant coupé, comme `Zone2Sign` : les lignes de zone 3 ajoutées par ce lot ont disparu.
  - `a486` : 44 échecs sur la base, 50 ici ; modification ci-dessous.
- Typecheck : 28 / 1 des deux côtés, aucune différence.

## À faire par le chef (hors dépôt)
- Lanceur, fin de `BANCS=(` : `"rarete2212:$REPO/tools/ironix/bancs/rarete2212-banc/run.sh:$REPO"`.
- `a527-bancs/a486/tests.modules.luau`, lignes 280 à 282 : `speeds = { 0, 3e3, 300e3, …`, `walks = { 16, 19.98, 25.83, …`, `guards = { 13.4, 19.0, 24.2, …`. Essayé sur une copie : F3, F4, F5 et F11 passent pour les 6 zones. Les autres rouges d'a486 viennent d'avant.

## V0 et choix
- Texte « NEW RARITY! +%s Speed », couleur verte de « Item secured! ».
- Un Secret déjà dans l'Index d'un ancien profil compte pour toutes les zones (l'Index ne dit pas d'où il vient).
- Un objet sorti du tirage que le joueur avait vraiment volé avant laisse payer sa rareté une fois (accepté par le chef).
- Coupure à chaud : un profil qui a déjà `RarityFinds` n'y note rien, donc une rareté rapportée pendant la coupure est payée au prochain objet de cette rareté, une seule fois. Un profil sans le champ, chargé pendant la coupure, est converti depuis l'Index au premier rangement après le rallumage : les raretés volées entre-temps ne paient plus.
- Zone 7 : aucun montant, donc aucune prime ; à fixer avant de l'allumer.

## Fichiers hors « Possède »
- `Config/LiveFeatures.Hot` (2 lignes), confié par le chef.
- Outils : `sim-v1/joueur.luau` et `sim.sh` (prime par rareté au lieu de par objet), `zone2easy-banc/run.sh`.

## Ce que Cantin regarde en jeu (DEV publié)
- Il faut un profil neuf (compte secondaire) : sur un ancien profil, les raretés déjà dans l'Index ne paient pas, c'est voulu.
- Premier vol du tuto : « NEW RARITY! +150 Speed » après « Item secured! », sans gêner la consigne. Deuxième Commun : rien.
- Zone 3 : panneau et barre à 300K ; au panneau, une fuite propre réussit.
- La prime touche la première minute du joueur : à voir par un humain avant la PROD (décision C2).

Demande à Clément : aucune.
