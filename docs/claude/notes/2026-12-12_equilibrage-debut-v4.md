# Équilibrage du début, v4 : l'objet du tuto (L-810) et les variantes 6 (L-802)

Suite de [2026-12-12_equilibrage-debut-v3.md](2026-12-12_equilibrage-debut-v3.md), demandée par Cantin le 12/12 au soir. Étude seulement : rien n'a changé dans `src/`, rien n'est poussé. Code lu : `6dcdc985` ; les combinaisons clés, relancées sur `main` à `a783c2fd` (L-801 compris), donnent les mêmes chiffres. Mêmes 101 parties (graines 1 à 101), profil débutant sans Robux.

Décisions de Cantin à respecter : pas de Légendaire (la zone 2 n'en a aucun) ; rien de ce qui coûte plus de 10M ne change ; Speed des panneaux et vigiles inchangés.

## 1. Deux corrections avant les chiffres

### 1.1 L'objet du tuto n'est pas le Pot de nouilles

L-810 parle de `Z1_PotDeNouilles` (Rare). C'est l'objet du **catalogue v2**. La PROD joue le catalogue v3 (`Features.ItemsV3 = true`). Dans ce catalogue, l'objet du tuto est le meilleur Peu commun tiré de la zone 1 (`Items.luau`, `TUTORIAL_V3`) : **`Z2_BusEnGelatine`, « Jelly Double-Decker », Peu commun**.

Le tuto le donne sans mutation et à 10 kg (`StoreHeistService`, contenu imposé, `ShelfOpen.Reveal.TutorialWeight = 10`). Il rapporte donc toujours la même chose :
- aujourd'hui : **30 $/s** (25 × 1,1², rang 3) ;
- avec la 5e variante (Peu commun à 30) : **36 $/s**.

Les « environ 30 $/s » de Clément sont justes.

### 1.2 Le simulateur surestimait l'objet du tuto

Les études v2 et v3 tiraient une mutation et un poids pour l'objet du tuto : 60 $/s en médiane (Q1 36 ; Q3 166), au lieu de 36. Le simulateur sait maintenant faire comme le jeu (`TUTO=jeu`). Avec le vrai objet, la 5e variante (joueur v3, avec armes) donne :

| | v3 (objet tiré) | v4 (objet du jeu) |
| --- | --- | --- |
| Zone 2 | 11,5 min | 11,5 min |
| Zone 3 | 43,1 min | 43,0 min |
| Creux de plus de 5 min | 17 % | 12 % |
| +25 % de revenu en 2 braquages de zone 2 | 77 % | **85 %** |

Les temps ne bougent pas. Le seuil de 80 % de la v3 (compromis n° 1) est en fait tenu.

## 2. Ce que montre le simulateur : sans objectif à l'écran, l'objet ne raccourcit pas la zone 2

Dans le simulateur, le débutant remplit d'abord tous ses présentoirs libres en braquant la zone 1, environ 5 braquages de 1,2 min. Il achète au passage les présentoirs 1 et 2, qu'il remplit aussi. Ensuite seulement, il s'entraîne.

La nuit tombe à 8 min (jour de 8 min, nuit de 2 min). Le couloir est alors fermé, et le premier braquage de zone 2 n'arrive qu'après le lever du jour, vers 11,3 min. Le revenu de l'objet du tuto ne change presque rien :

| Objet du tuto (5e variante, joueur v3 avec armes, sans objectif) | 36 $/s | 182 $/s | 363 $/s | 6 250 $/s |
| --- | --- | --- | --- | --- |
| Premier braquage en zone 2 | 11,5 | 11,4 | 11,3 | 11,2 |
| Zone 2 ouverte (Speed et kit) | 10,0 | 9,4 | 8,9 | 8,5 |

Le jeu pousse dans ce sens : la dernière étape du tuto dit « Keep stealing and earning cash » (`Tutorial.luau`, étape 10). L'**objectif clair à l'écran** de L-810 (point 2) est donc la condition pour que l'objet serve. Je l'ai simulé par un **joueur guidé** (`GUIDE=true`) :
- en zone 1, il ne braque plus pour remplir ses présentoirs. Il braque seulement pendant sa part de temps habituelle (25 %, 40 % quand l'argent manque) ;
- il ne braque pas pour remplacer l'objet du tuto.

Le joueur guidé est une hypothèse de comportement. Aucune mesure ne la confirme.

**Lecture des tableaux** :
- « ind » = `ACHATS=indispensables`, la convention demandée ;
- « armes » = `ACHATS=armes`, le joueur v3 des chiffres de L-802 ;
- « non guidé » = le débutant de la v3 ; « guidé » = avec l'objectif à l'écran.

Sauf mention contraire, les valeurs sont des médianes de 101 parties, en minutes, comptées depuis l'objet du tuto exposé :
- **Z2** et **Z3** : premier braquage réussi dans la zone ;
- **< 60** : part des joueurs en zone 3 avant 60 min ;
- **Creux** : part des parties avec plus de 5 min sans progrès dans les 30 premières minutes ;
- **+25 %** : part des joueurs qui gagnent au moins 25 % de revenu en 2 braquages de zone 2 ;
- **Z4** : premier braquage en zone 4, en heures.

### Références (objet du tuto du jeu, sans changement d'objet)

| Économie | Joueur | Z2 | Z3 | < 60 | Creux | +25 % | Z4 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Aujourd'hui (Jelly 30 $/s) | non guidé, ind | 15,2 | 54,6 | 57 % | 61 % | 79 % | 3h02 |
| | non guidé, armes | 14,3 | 51,8 | 65 % | 54 % | 80 % | 2h49 |
| | guidé, ind | 11,6 | 47,9 | 66 % | 33 % | 89 % | 2h59 |
| | guidé, armes | 11,4 | 48,8 | 67 % | 25 % | 87 % | 2h49 |
| 5e variante (Jelly 36 $/s) | non guidé, ind | 13,0 | 47,6 | 100 % | 17 % | 81 % | 2h22 |
| | non guidé, armes | 11,5 | 43,0 | 100 % | 12 % | 85 % | 2h17 |
| | guidé, ind | 8,5 | 37,7 | 99 % | 44 % | 98 % | 2h18 |
| | guidé, armes | 8,8 | 36,3 | 99 % | 29 % | 97 % | 2h12 |

Le joueur guidé a plus de creux : il braque moins en zone 1, et ses hausses de revenu y sont plus rares.

## 3. L-810 : trois objets pour le tuto (5e variante)

### P1 : un objet existant d'une rareté plus haute, un Rare de zone 2

**`Z2_CoffreAuTresor`, « Treasure Chest », Rare** (rang 1 des Rares de la zone 2), à 10 kg : **6 250 $/s**, aujourd'hui comme avec la 5e variante (le revenu des Rares ne change pas).

C'est déjà ce que donne le jeu pour un Rare tiré en zone 1. Cette zone n'a aucun Rare, et l'objet vient alors de la zone la plus proche, la zone 2 (`ShelfOpen`, « zone + 1 »). En zone 2, un Rare sort 1,2 fois sur 100. La ligne « 2 kg » est une version bridée du même objet (1 250 $/s).

| Objet | Joueur | Z2 | Z3 | < 60 | Creux | +25 % | Z4 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 10 kg, 6 250 $/s | non guidé, ind | 11,6 | 31,8 | 100 % | 88 % | 13 % | 1h55 |
| | non guidé, armes | 11,2 | 25,4 | 100 % | 79 % | 13 % | 1h43 |
| | guidé, ind | **3,2** | **23,1** | 100 % | 62 % | 9 % | 1h47 |
| | guidé, armes | **2,8** | **21,7** | 100 % | 61 % | 9 % | 1h38 |
| 2 kg, 1 250 $/s | guidé, ind | 3,6 | 31,7 | 100 % | 77 % | 44 % | 2h03 |
| | guidé, armes | 3,5 | 27,3 | 100 % | 70 % | 44 % | 1h55 |

- **Ressenti** : le vrai coup de chance. Une rareté au-dessus de tout ce que donne la zone 1, cohérente avec la règle des colis. Mais ensuite, plus rien ne compte : 9 à 13 % seulement des joueurs gagnent +25 % de revenu en zone 2. La zone 2 devient un couloir sans intérêt.
- **Risques** :
  - la zone 2 est sautée en pratique : zone 3 en 22 à 32 min, zone 4 une demi-heure plus tôt (1h38 à 1h55, contre 2h12 à 2h22) ;
  - au départ, le revenu vaut 170 fois celui d'aujourd'hui ;
  - le nouveau joueur expose un objet que les anciens volent en zone 2 à 1,2 %, ce qui fait une cible de PvP dès la fin du bouclier débutant ;
  - les anciens joueurs ont eu le Jelly à 30 $/s.
- **Bridé à 2 kg** : un Rare minuscule, ce qui est un drôle de message. La zone 2 reste peu intéressante (44 %).

### P2 : l'objet du tuto revalorisé, avec un poids imposé

**`Z2_BusEnGelatine`, « Jelly Double-Decker », Peu commun, donné à 50 kg au lieu de 10** : ×5, soit **182 $/s** avec la 5e variante (151 $/s avec les revenus d'aujourd'hui).

- C'est une seule valeur. Comme `ShelfOpen.Reveal.TutorialWeight` sert aussi de poids de repli (`StoreHeistService`, `Prize/Weigh`), il vaut mieux une clé à part, par exemple `Tutorial.GuaranteedWeight`.
- Avec la 6c (Peu commun à 50), le même revenu demande 30 kg.

| Objet | Joueur | Z2 | Z3 | < 60 | Creux | +25 % | Z4 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 50 kg, 182 $/s | non guidé, ind | 11,7 | 47,0 | 99 % | 36 % | 73 % | 2h20 |
| | non guidé, armes | 11,4 | 41,8 | 100 % | 21 % | 70 % | 2h17 |
| | guidé, ind | **5,8** | **34,7** | 100 % | 66 % | 85 % | 2h10 |
| | guidé, armes | **6,6** | **33,0** | 100 % | 46 % | 81 % | 2h10 |
| 100 kg, 363 $/s | guidé, ind | 5,2 | 33,3 | 100 % | 68 % | 78 % | 2h12 |
| | guidé, armes | 6,2 | 31,8 | 100 % | 54 % | 73 % | 2h08 |

- **Ressenti** :
  - un objet énorme qui pèse 50 kg, quand 1 objet volé sur 6 pèse 50 kg ou plus (`Weight.TiersV2`) ;
  - la séquence VFX-005 peut faire grimper le poids et la taille ;
  - aucune incohérence de rareté : la zone 1 donne déjà des Peu communs (3 %) ;
  - il faut 250 kg pour l'étiquette « HUGE » (`Weight.HugeFrom`). À 908 $/s, la zone 2 perd déjà son intérêt (54 % à +25 %).
- **Risques** :
  - la zone 2 garde son intérêt (81 à 85 % à +25 %) ;
  - zones 4 à 6 : moins de 5 % d'écart ;
  - les anciens joueurs ne gagnent rien (le tuto est joué une fois par profil) ;
  - doubler le poids (100 kg) ne fait presque rien gagner sur la zone 2, et ajoute des creux.

### P3 : un objet de la zone 2

**`Z2_LongueVue`, « Brass Spyglass », Peu commun de la zone 2** (rang 1), à 10 kg : **300 $/s** avec la 5e variante (250 $/s aujourd'hui).

| Objet | Joueur | Z2 | Z3 | < 60 | Creux | +25 % | Z4 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 10 kg, 300 $/s | non guidé, ind | 11,6 | 44,5 | 100 % | 37 % | 65 % | 2h22 |
| | non guidé, armes | 11,4 | 41,8 | 100 % | 25 % | 65 % | 2h17 |
| | guidé, ind | **6,9** | **34,9** | 100 % | 64 % | 76 % | 2h16 |
| | guidé, armes | **5,3** | **31,8** | 100 % | 61 % | 78 % | 2h04 |

- **Ressenti** : un avant-goût de la zone pirate (la longue-vue montre le chemin). Mais c'est un Peu commun, et il ne se distingue pas à l'écran d'un objet ordinaire ; seul le revenu surprend.
- **Risques** :
  - l'Index compte un objet de la zone 2 avant toute visite ;
  - la zone 2 perd un peu d'intérêt : 65 à 78 % à +25 %, contre 81 à 85 % pour P2 ;
  - un objet tiré de zone 2 qui sort d'un colis de zone 1 contredit la règle des colis pour un Peu commun : la zone 1 en a, ses Peu communs devraient sortir avant.

**À revenu proche (182 à 363 $/s), P2 et P3 donnent les mêmes temps**. Ce qui compte est le revenu, pas l'objet. P2 est l'objet le plus sûr : rareté inchangée, une seule valeur, et la zone 2 garde son intérêt. **Meilleure proposition : P2, avec environ 180 $/s.**

## 4. L-802 : les variantes 6 (zones 2 et 3)

Les trois variantes partent de la 5e (`v5gb`). De a à c, elles ajoutent des baisses (valeurs de `Config/Economy`, table `WEIGHT_V2_PRICES` ; entre parenthèses, la PROD d'aujourd'hui) :

| Clé | Aujourd'hui | 5e | 6a | 6b | 6c |
| --- | --- | --- | --- | --- | --- |
| Tapis, niveaux 5 à 10 (`TreadmillCosts[4..9]`) | 70K, 150K, 480K, 970K, 1,4M, 2,9M | 25K, 60K, 200K, 450K, 900K, 1,6M | **10K, 30K, 100K, 250K, 500K, 1M** | = 6a | = 6a |
| Kit de la zone 3 (Crowbar + Fire et Flame) | 1,9M + 1,1M = 3M | 1,1M + 650K = 1,75M | = 5e | **600K + 400K = 1M** | = 6b |
| Présentoirs 3 et 4 (`DisplaySlotCosts[3..4]`) | 34K, 68K | 12K, 40K | = 5e | **6K, 20K** | = 6b |
| Revenu de base Commun et Peu commun (`Income`) | 1 et 25 | 3 et 30 | = 5e | = 5e | **5 et 50** |

Le reste de la 5e est inchangé partout :
- tapis 4 à 6K ;
- étage à 900K + 1,6M ;
- arbre ;
- poids des objets volés.

Rien de ce qui coûte plus de 10M ne bouge : le tapis 11 reste à 5,3M, la Shovel à 4,7M. Speed et vigiles ne changent pas. **La Speed n'est pas le seul levier** : le prix du tapis et le revenu suffisent.

Contrôles :
- la Crowbar (600K) reste au-dessus de la Hache de pierre (210K) et sous la Shovel (4,7M) ;
- 6c garde l'écart ×10 entre Commun et Peu commun. Un Commun de zone 2 vaut toujours un Peu commun de zone 1.

### Chaque variante avec P2 (objet du tuto à environ 180 $/s : 50 kg en 6a et 6b, 30 kg en 6c)

| Variante | Joueur | Z2 | Z3 | < 60 | Creux | +25 % | Z4 | Z6 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| **6a** | non guidé, ind | 11,6 | 43,3 | 100 % | 48 % | 72 % | 2h23 | 28h33 |
| | non guidé, armes | 11,4 | 39,8 | 100 % | 31 % | 71 % | 2h17 | 29h04 |
| | guidé, ind | 5,9 | 31,8 | 100 % | 61 % | 87 % | 2h15 | 27h48 |
| | guidé, armes | **4,5** | **31,7** | 100 % | 55 % | 82 % | 2h05 | 27h58 |
| **6b** | non guidé, ind | 11,6 | 43,1 | 100 % | 50 % | 71 % | 2h22 | 29h19 |
| | non guidé, armes | 11,4 | 37,6 | 100 % | 27 % | 69 % | 2h14 | 28h48 |
| | guidé, ind | 5,9 | 31,7 | 100 % | 63 % | 87 % | 2h06 | 27h48 |
| | guidé, armes | **4,5** | **28,6** | 100 % | 45 % | 82 % | 1h55 | 27h48 |
| **6c** | non guidé, ind | 11,6 | 39,5 | 100 % | 44 % | 76 % | 2h09 | 29h19 |
| | non guidé, armes | 11,4 | 33,3 | 100 % | 30 % | 77 % | 1h58 | 28h34 |
| | guidé, ind | 5,1 | 26,6 | 100 % | 54 % | 91 % | 1h53 | 27h54 |
| | guidé, armes | **4,7** | **24,7** | 100 % | 37 % | 90 % | 1h44 | 27h48 |

Pour comparer, la 5e avec P2 (section 3) donne, guidé : zone 2 en 5,8 à 6,6 min, zone 3 en 33 à 35 min.

Les variantes 6 sans changer l'objet du tuto (Jelly, 36 $/s ; 61 $/s en 6c), joueur guidé :

| Variante | Z2 (ind / armes) | Z3 (ind / armes) | Creux (ind / armes) |
| --- | --- | --- | --- |
| 6a | 8,9 / 8,8 | 36,0 / 34,8 | 46 % / 38 % |
| 6b | 8,9 / 8,8 | 33,4 / 32,9 | 45 % / 34 % |
| 6c | 7,7 / 7,5 | 31,7 / 28,6 | 41 % / 14 % |

### Ce que disent les chiffres

- **Zone 2** : avec P2, le tapis moins cher (6a) fait tomber la zone 2 de 6,6 à **4,5 min** pour le joueur avec armes ; pour le joueur « ind », rien ne change (5,8 puis 5,9 min). La zone est ouverte (Speed et kit) vers 3 à 3,5 min. Le kit de la zone 3 et le revenu n'y ajoutent presque rien.
- **Zone 3** : chaque marche compte.
  - 6a : environ 32 min ;
  - 6b, kit à 1M : 29 à 32 min ;
  - 6c, revenus bas plus forts : 25 à 27 min.
- **Zone 4** : elle avance avec la zone 3. En 6c, elle arrive jusqu'à 20 % plus tôt (1h44 à 1h53, contre 2h10 avec la 5e et P2). Le prochain mur passe donc entre les zones 3 et 4 : près de 1h20 de jeu entre les deux. Zone 6 : moins de 5 % d'écart partout (27h48 à 29h19 ; bruit du simulateur).
- **Creux** : c'est le prix d'un début plus riche. Un joueur guidé avec P2 a un creux de plus de 5 min dans 37 à 63 % des parties. Le creux tombe vers 17 à 21 min, quand le joueur a le tapis 10 et attend la Speed de 1,6M et le kit de la zone 3 (lecture du rapport `creux` pour la 6c). La 6c le réduit le plus, parce que les objets de zone 2 y montent plus souvent le revenu de 25 %.
- **Profils existants** :
  - aucune conversion ;
  - les prix baissent, sans remboursement ;
  - en 6c, les Communs exposés rapportent ×5 et les Peu communs ×2 par rapport à aujourd'hui ;
  - le prix de la Crowbar sert de repère à `EconomyProfile` : les bancs de conversion a486 sont à relancer, comme en v3.

## 5. Limites du simulateur (pour lire ces chiffres)

- **La nuit** : chaque partie commence à l'aube. Un vrai joueur arrive à n'importe quelle heure du serveur. Le saut de 8 à 11 min pour la zone 2 est donc net ici, et flou en vrai. C'est pourquoi le rapport donne aussi « zone ouverte » (Speed et kit), sans l'attente du jour.
- **Le joueur guidé** est une hypothèse (l'objectif à l'écran de L-810). Le joueur non guidé, celui de la v3, remplit sa boutique de la zone 1 avant de s'entraîner. Le vrai débutant est entre les deux.
- **La durée du tuto** n'est pas simulée. Les temps partent de l'objet du tuto exposé (le tuto dure 2 à 3 min). Les dons d'argent du tuto (`GiftCash`, clé à molette et aura) ne sont pas comptés.
- **Le bruit** : deux réglages voisins peuvent différer d'une à deux minutes sur la zone 3. Exemple : 25 et 30 kg en 6b, zone 3 à 31,7 et 29,6 min. Seuls les écarts de plus de 2 à 3 min sont sûrs.
- **Ce qui n'est pas simulé** : bulles, cadeaux du temps de jeu, roue, camion, fourgon, effets de l'arbre, PvP. Les creux sont donc surestimés.
- **`MODE=cadeau` ne tourne toujours pas** (« Rewards.Daily[J7] n'est plus un colis de rareté », vérifié le 12/12). `MODE=tout` non plus.
- Le simulateur achète au mieux. Les temps absolus sont optimistes ; les écarts entre variantes sont plus fiables.

## 6. Ce qui a été ajouté au simulateur (outil seulement)

- `TUTO=jeu` : l'objet du tuto comme le jeu le donne (sans mutation, à `ShelfOpen.Reveal.TutorialWeight` kg). Le défaut `TUTO=tire` reproduit les études v2 et v3 (sortie de `v5gb` avec armes identique, ligne par ligne).
- `TUTO_ID=<ItemId>` remplace l'objet du tuto ; `TUTO_KG=<kg>` impose son poids.
- `GUIDE=true` : le joueur guidé de la section 2. Avec `TUTO=jeu` ou `GUIDE`, le joueur ne braque plus pour remplacer l'objet du tuto ; sans quoi un objet fort retardait la zone 3, à tort (jusqu'à 7 min).
- Rapport `rythme` : lignes « ZONE 2 OUVERTE » et « ZONE 3 OUVERTE ».
- Variantes `v6a`, `v6b`, `v6c` dans `etudes/variantes-2026-12-12.luau`.

Exemple :

```bash
MODE=rythme VARIANTE=v6b PROFIL=debutant ACHATS=armes TUTO=jeu TUTO_KG=50 GUIDE=true bash tools/ironix/equilibrage/sim-v1/sim.sh
```

## 7. Recommandation

1. **L-810 : P2.** Le Jelly Double-Decker (Peu commun) donné à un poids fixe, pour environ **180 $/s** (×5 ; 50 kg avec la 5e ou la 6b). Le P1 (Rare de zone 2, 6 250 $/s) fait sauter la zone 2.
2. **L-802 : la 6b.** Tapis 5 à 10 à 10K…1M, kit de la zone 3 à 1M, présentoirs 3 et 4 à 6K et 20K. Avec P2 : **zone 2 en 4,5 à 6 min, zone 3 en 29 à 32 min**, 100 % en zone 3 avant 60 min, zone 6 inchangée.
3. **La 6c** (Communs 5, Peu communs 50 ; zone 3 en 25 à 27 min, zone 4 jusqu'à 20 % plus tôt) reste en réserve si Clément veut encore plus vite.
4. **Condition** : l'objectif à l'écran de L-810, qui remplace « Keep stealing » à la fin du tuto. Sans lui, la zone 2 reste vers 11 min, quel que soit l'objet.
5. **Prix à payer** : 45 à 63 % de creux de plus de 5 min vers 17 à 21 min (cible de la v3 : 25 %). À combler ensuite par un achat dans cette période, puis à vérifier sur les données ZoneReached de la PROD.
