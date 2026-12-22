# Lot A « début » (Cantin 22/12) : cadeau de fin de tuto, prix 6b, panneau de la zone 2

Base `a51521b2`. Statut des trois sujets : `Codé` · `Vérifié auto` ; aucun Play, rien poussé. Trois interrupteurs neufs,
`X = XDev = true`, lus au démarrage du serveur : `TutorialGiftEarly`, `EarlyPrices`, `Zone2Sign`. Coupés : le jeu d'avant.

## 1. Cadeau (L-977 point 1)

- Donné au **premier encaissement** (étape 5 → 6 : le premier vol est vraiment fini), sans attendre le second vol ni les 300 s.
- **Hoverboard**, antivol **180 s**, 6 250 $/s sans poids (Galaxy Projector : 91 506 $/s, 900 s).
- Posé tout seul au sol de sa boutique dès qu'il y est (`UnboxService.PlaceLocked`) : le compte à rebours `BB_AntiTheft`
  existant se voit au-dessus. Hors de sa boutique ou sol plein : essai toutes les 2 s jusqu'au déverrouillage, et le joueur
  peut toujours le poser lui-même.
- Message « YOU GOT A HOVERBOARD! » 4 s à ce moment ; il n'est pas répété à la fin.
- Le cadeau verrouillé n'attire aucune consigne : objet du tuto volé, le tuto dit de revoler ; déverrouillé, il dit de le prendre.
- Inventaire plein : nouvel essai toutes les 2 s, puis à la fin, puis à la reprise. Départ : une seule fois par profil
  (`Gifts.EndGift`). Ancien Galaxy Projector verrouillé : gardé, sans second don. Tuto fini sans cadeau attendu : rien, comme avant.
- Open Now : 180 s = palier de 3 min (39 R$) ; à 60 s ou moins, 19 R$. Rien à changer.

## 2. Prix du début, variante 6b (L-977 point 3, L-802)

Valeurs de l'étude du 12/12, telles quelles (`Config/Economy.EARLY_PRICES`) : tapis 4 à 10 = 6K, 10K, 30K, 100K, 250K, 500K, 1M ;
présentoirs 3 et 4 = 6K, 20K ; étage 900K puis 1,6M ; Crowbar 600K + aura fusionnée 400K = 1M en boutique (avant 3M) ;
GlassThickness 1K, 15K ; GlassRegen 1,5K, 60K ; BoxLuck 5K, 250K ; OfflineTime1 10M ; revenus Commun 3, Peu commun 30 ;
poids 1-2 kg 2 %, 2-5 kg 8 %, 10-20 kg 34 %.
Profils existants : aucun converti ; prix seulement en baisse, revenus seulement en hausse. La conversion des très vieux profils
rend exactement la même somme qu'avant (repères `ProfileTables` inchangés).
Le poids d'un objet déjà obtenu ne bouge pas ; les nouveaux tirages sont en moyenne plus lourds.

## 3. Panneau de la zone 2 (L-979 point 1)

Le panneau dit **Speed 5K** (`Config/Zones.ZONE2_SIGN_SPEED`) et la rampe du vigile couvre la zone 2 (`Config/Chase`). Zones 3 à 6
inchangées. **Ceci remplace les 15K que Cantin avait donnés le 17/12** (décision de tâche du 22/12). Panneaux, tapis, IA, tuto et offres
lisent tous `Zones[2].SpeedRequired`.

Simulateur sim-v1, débutant, 101 parties, cadeau et 6b compris, joueur qui suit la barre d'objectif. t = 0 : l'objet du tuto
est exposé, soit environ 2 à 4 min après l'arrivée (4 min dans le parcours joué le 21/12) ; à ajouter aux temps.

| Panneau | Zone 2, 1er braquage | soit après l'arrivée | Zone 3, 1er braquage | Revenu 5 / 10 / 15 min | Plus long creux (30 min) |
| --- | --- | --- | --- | --- | --- |
| 3 000 | 3,5 min | 5,5 à 7,5 | 17,6 min | 6,4K / 7,8K / 9,9K | 4,6 min |
| **5 000 (codé)** | **4,3 min** | **6,3 à 8,3** | **18,5 min** | **6,3K / 7,5K / 9,8K** | **4,8 min** |
| 7 500 | 5,7 min | 7,7 à 9,7 | 19,1 min | 6,2K / 7,2K / 9,3K | 5,4 min |
| 15 000 (panneau d'avant) | 5,9 min | 7,9 à 9,9 | 21,5 min | 6,2K / 7K / 9,3K | 5,2 min |
| Jeu d'avant (ni cadeau, ni 6b) | 11,2 min | 13 à 15 | 47 min | 31 / 47 / 833 $/s | 3,7 min |
| Jeu d'avant, ancien cadeau exposé à 20 min | 11,2 min | 13 à 15 | 26,5 min | 31 / 47 / 833 $/s | 2,6 min |

Recommandation : **5 000**. C'est le seul des trois entièrement dans la cible de 6 à 9 min, et 58 % des premiers vols de zone 2
rapportent encore au moins 10 % de revenu en plus (83 % à 3 000, 19 % à 7 500).

Fuite (vrais `ChaseLaw` et `ChaseRamp`, course droite, départs mesurés le 21/12 : vigile à 66 à 99 studs, 1 à 3 s de retard ;
`tools/ironix/poursuite/rampe-zone2.sh`) : écart à l'arrivée, ou studs qui restaient quand il est pris.

| Speed | avant (15K affiché) | maintenant (5K affiché) |
| --- | --- | --- |
| 420 | pris ou 6 à 31 d'avance | pris, à 15 à 63 studs de la zone safe ; passe (17) seulement si le vigile part à 99 studs avec 3 s de retard |
| 3 000 | s'échappe (14 à 70) | pris si le vigile sort vite, sinon 4 à 5 d'avance |
| 5 000 | s'échappe (20 à 93) | s'échappe (23 à 123) ; 30 avec 0,3 s d'arrêt |

## Ce que Cantin doit savoir

- **Le creux s'allonge après 11 min.** Le Hoverboard arrive tôt et vaut plus que les objets de zone 2 : le plus long creux des 30
  premières minutes passe de 3,7 à 4,8 min (creux de plus de 5 min : 16 % des parties avant, 46 % maintenant). Joueur qui ne suit pas la
  barre d'objectif : 7,7 min (4,0 avant) et zone 2 à 11 min quel que soit le panneau. Sans aucun cadeau, à 5 000 : 4,9 min. Un cadeau
  plus faible, ou un palier d'achat entre 10K et 100K, serait le réglage suivant ; je n'ai rien changé de plus.
- La zone 3 arrive vers 18 min au lieu de 47 (26 avec l'ancien cadeau exposé à 20 min) ; zone 4 vers 1 h 33 (2 h 32) ; zone 6 inchangée (27 h).

## V0 à valider

- Moment du don = premier encaissement (et non l'arrivée en zone safe) : l'objet du tuto est alors exposé, la boutique connue.
- Pose automatique au sol ; essai toutes les 2 s ; message sans répétition à la fin.
- Panneau 5 000 ; rampe `AtPanel 18, Slope 180, LawSlack 1 000`, réglés au modèle pour laisser environ 20 studs au panneau dans le pire départ.

## Fichiers d'un autre lot (une ligne chacun)

- `Config/Weight.luau` (lot E) : une ligne qui lit `Economy.WeightTierChances`.
- `Controllers/TutorialV4Controller.luau` (lot B) : `step = if hint == "TutorialGift" then 10 else step` dans le contexte, pour montrer
  le message existant pendant l'étape du tapis.

## Preuves

- Banc neuf `debut2212` : **414 vérifications, 0 échec** (valeurs allumées et coupées, fuite, tuto allumé et coupé, pose au sol).
  Lancé directement, pas par le lanceur (il n'y est pas inscrit) : pas de reçu.
- Mutants (`mutants.sh`) : les 8 rougissent (prix, conversion, rampe, avance, double don, attente du second vol, consigne bloquée par le
  cadeau, heure raccourcie). Au premier passage, « consigne bloquée » restait vert : scénario D3 ajouté au banc, il rougit depuis.
- 8 bancs voisins, base puis lot (`20261222-152314-a51521b2`, `20261222-153451-2830d93f`) : poseauto et finale1712cadeau verts ;
  tutogift, tutov5, tutov7, zone2easy et a443 rouges à l'identique de la base. a486 : 35 échecs sur la base, 41 ici ; les 6 neufs
  sont l'ancien seuil 15K de la zone 2 (F3 à F5, DEV et PROD), changement voulu ; attente du banc à remettre à jour par le chef.
- tutogift, tutov5, tutov7, finale1712cadeau et zone2easy vérifiaient l'ancien cadeau ou les 15K : j'ai ajouté à chaque `run.sh` une ligne
  qui coupe mon interrupteur. Ils prouvent donc l'ancien réglage, et `debut2212` le nouveau. **finale1712cadeau (anciens profils sur
  le vrai ProfileStore) ne couvre plus le cadeau tôt** ; mes cas d'anciens profils passent sur un faux DataService.
- Trois interrupteurs coupés sur une copie (`20261222-153549-2830d93f`) : tutogift, finale1712cadeau, zone2easy, a486 et a443 donnent
  exactement les échecs de la base.
- Typecheck : 28 / 1 des deux côtés, aucune erreur nouvelle. **Refait** dans `scratchpad/tc-A` : mon premier passage utilisait le dossier
  commun `scratchpad/tc`, son résultat ne compte pas.
- Suite complète non lancée : d'autres bancs peuvent encore attendre les anciens prix, le 15K ou les 900 s.

## Reste

- Inscrire au lanceur des bancs (hors dépôt, non fait) : `"debut2212:$REPO/tools/ironix/bancs/debut2212-banc/run.sh:$REPO"`.
- Liaison et section 0 du doc partagé (panneau, cadeau, prix) : au chef.
- Fiche humaine (C2, économie et première minute) : un compte neuf, le tuto jusqu'au premier encaissement.
- La course réelle (virages, foule, téléphone) n'est pas simulée.

Demande à Clément : rien à livrer. `BB_AntiTheft`, le message et le modèle du Hoverboard existent déjà.
