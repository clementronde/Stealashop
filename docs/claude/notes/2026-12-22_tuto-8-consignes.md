# Tuto : passer à 8 consignes (L-995 point 5)

Étude du 22/12, sur `main` à `d2b16e08`. Aucun code changé, aucun banc lancé, aucun Play. Tout vient de la lecture du code, plus une lecture en Edit de la place DEV pour les écrans du tuto. Le déroulé joué cité est celui du test du 21/12 (`2026-12-21_playtest_nouveau_joueur.md`).

## En bref

- **Oui, on peut descendre à 8 sans toucher aux étapes du serveur.** Le serveur connaît 7 étapes jouées ; les consignes sont des textes calculés par-dessus. On fusionne des textes, on garde les flèches, les rectangles et la main de chaque geste.
- **Je compte 17 consignes différentes aujourd'hui, pas 13**, plus 2 messages (cadeau et fin). Avec le second vol, le joueur voit 21 consignes à la suite. Je n'ai pas trouvé la liste de 13 dans le dépôt. Hypothèse : c'est la chronologie du test du 21/12, dont le tableau cite 12 consignes et TUTORIAL COMPLETE!, sans TAKE THE ITEM, WAIT, DISPLAY YOUR ITEM, GET $110 ni BUY THE PLUNGER. À confirmer par Clément.
- **Après : 8 consignes différentes, 11 à la suite** (12 si le joueur doit reprendre de l'argent avant l'achat).
- **Un seul retrait peut vraiment bloquer un joueur : JUMP TO GET OFF THE TREADMILL.** Sur le tapis, bouger ne fait rien, seul un saut fait descendre. Il faut garder ce texte en secours.
- **Découvert en route** : l'écran du tuto du DEV n'a pas de ligne secondaire (`SubLabel`). Donc « THEN JUMP TO GET OFF » (demandé par Cantin le 18/12) et le montant « $3 / $110 » ne s'affichent jamais. Clément doit poser cet élément.

## 1. Ce que voit un nouveau joueur aujourd'hui

Interrupteurs actuels : tuto v7, barre d'objets en zone safe, indice du saut, cadeau tôt et dalle d'argent, tous allumés ; boutique du bot et auras retirées. « Étape » est le numéro du serveur, sauvegardé dans le profil. « Clé » est le nom interne de la consigne (`Shared/TutorialV4`).

| N° | Étape | Texte | Clé | Apparaît quand | Passe quand |
| --- | --- | --- | --- | --- | --- |
| 1 | 1 | GO TO THE MINI MART (ou THE KIOSK si le Mini Mart n'est pas attaquable) | `GoToStore` | arrivée en jeu, vitrine hors de portée | le joueur est à portée de la vitre |
| 2 | 1 puis 2 | BREAK THE WINDOW | `Smash` | à portée de la vitre | vitre cassée (l'étape 1 passe à 2 au premier coup, le texte ne change pas) |
| 3 | 3 | OPEN THE BOX | `GoToBox`, `OpenBox` | magasin ouvert | le colis commence à s'ouvrir ; aucun texte pendant le film |
| 4 | 3 | TAKE THE ITEM | `TakeItem` | l'objet est sorti | l'objet est sur sa tête |
| 5 | 4 | RUN TO YOUR SHOP! | `RunToSafety`, `GoToShop` | l'objet est sur sa tête | le joueur est dans sa boutique, objet rangé |
| 6 | 4 | TAP YOUR ITEM BELOW (CLICK sur PC) | `SelectItem` | dans sa boutique, objet dans la barre du bas | l'objet est choisi, la pose commence |
| 7 | 4 | PLACE IT ON THE FLOOR | `PlaceFloor` | la pose a commencé | l'objet est au sol |
| 8 | 5 | WAIT 5 SECONDS (décompte) | `Unlocking` | objet au sol, antivol en cours | antivol fini (5 s) |
| 9 | 5 | TAKE YOUR ITEM | `TakeUnlocked` | antivol fini | l'objet est en main |
| 10 | 5 | DISPLAY YOUR ITEM | `DisplayItem` | objet en main | l'objet est sur un présentoir |
| 11 | 5 | STEP ON THE GREEN PAD | `StepOnPad` | un objet est exposé | premier encaissement, même de 1 $ |
| – | 6 | *Message* : YOU GOT A HOVERBOARD! (4 s) | `TutorialGift` | premier encaissement | tout seul |
| 12 | 6 | RUN ON THE TREADMILL | `StepOnTreadmill`, `StayOnTreadmill` | après le message | 5 s de tapis au total |
| 13 | 7 | JUMP TO GET OFF THE TREADMILL | `JumpOff` | 5 s faites, encore sur le tapis | le joueur saute |
| 14 | 7 | GET $110 | `CollectMore`, `StepOnPad` | moins de 110 $ en poche ; sinon jamais vue | 110 $ en poche |
| 15 | 7 | GO TO THE TOOL SHOP | `GoToToolShop`, `OpenShop` | 110 $ en poche | la boutique d'armes est ouverte |
| 16 | 7 | BUY THE PLUNGER | `BuyTool` | la boutique est ouverte | la ventouse est achetée |
| 17 | fin | STEAL ANOTHER ITEM | `StealAnother` | ventouse achetée | à portée d'une vitrine |
| – | fin | 2, 3, 4 et 5 une seconde fois | mêmes clés | second vol | second objet rangé, ou 300 s passées |
| – | fin | *Message* : TUTORIAL COMPLETE! (4 s) | `TutorialComplete` | second vol fini | tout seul |

Textes de circonstance, qu'un joueur voit seulement si la situation arrive. **Ils ne comptent pas dans les 17 et je propose de tous les garder** :

| Texte | Situation |
| --- | --- |
| WAIT FOR THE WINDOW | aucune vitrine de la zone 1 attaquable |
| FIND AN OPEN STORE | entrée fermée, un autre magasin est possible |
| GET OUT OF THE LIGHT | dans la lampe d'un vigile |
| STEAL ANOTHER ITEM (étapes 5 et 7) | son objet a été volé ou vendu, il n'a plus rien |
| RUN TO YOUR SHOP!, RUN ON THE TREADMILL | la nuit tombe pendant un vol |
| PRESS E IN THE ZONE | crochetage pendant l'ouverture (d'après son commentaire, jamais sur un colis du tuto) |
| BAT: FOR HITTING PLAYERS | après le tuto, première fois batte en main |

## 2. Proposition à 8

| Nouvelle consigne | Étape | Remplace | Pourquoi |
| --- | --- | --- | --- |
| **1. BREAK THE WINDOW** | 1 et 2 | 1 et 2, et 17 pour le second vol | Même cible du début à la fin : la vitrine. Marcher se comprend avec la flèche et les chevrons. |
| **2. STEAL THE ITEM** | 3 | 3 et 4 | Deux maintiens à la suite au même endroit. « Steal » est déjà le mot du bouton pour prendre l'objet, et le nom du jeu. |
| **3. RUN TO YOUR SHOP!** | 4 | 5, gardée telle quelle | Seul moment de tension, action claire. |
| **4. PLACE IT ON THE FLOOR** | 4 | 6 et 7 | Un seul but. La flèche montre d'abord la case, puis le sol. |
| **5. DISPLAY YOUR ITEM** | 5 | 8, 9 et 10 | Attendre n'est pas une action. Reprendre l'objet ne sert qu'à l'exposer. |
| **6. COLLECT YOUR CASH** | 5, et 7 s'il manque de l'argent | 11 et 14 | Même geste, même dalle. Dit aussi où est l'argent, ce que GET $110 ne disait pas (L-979 point 4). |
| **7. RUN ON THE TREADMILL** | 6 | 12 et 13 | Le saut devient une ligne secondaire pendant la course, et un texte de secours ensuite. |
| **8. BUY THE PLUNGER** | 7 | 15 et 16 | La flèche mène au comptoir. Règle aussi l'écart « TOOL SHOP » / enseigne « WEAPONS » relevé le 21/12. |

Puis le second vol réutilise les consignes 1, 2 et 3. Les deux messages restent et ne demandent rien au joueur.

Sort de chacune des 17 : **8 gardées, dont 2 réécrites** (2, 3 → STEAL THE ITEM, 5, 7, 10, 11 → COLLECT YOUR CASH, 12, 16) ; **9 disparaissent dans une voisine** (1, 4, 6, 8, 9, 13, 14, 15, 17). Aucun geste du joueur n'est supprimé.

Trois variantes écartées :

- **Poser l'objet au sol à la place du joueur** : possible (le cadeau le fait déjà), mais il n'apprendrait pas à poser, et l'étape « Colis posé » de l'entonnoir ne serait plus envoyée telle quelle.
- **Garder le joueur sur la dalle jusqu'à 110 $** : éviterait un aller-retour, mais change la condition de passage de l'étape 5 à 6. À revoir si les joueurs coincent encore là.
- **Supprimer le second vol** : ramènerait le tuto à 8 consignes à la suite, tout court. Le cadeau n'en dépend plus depuis ce matin. Mais Clément l'a demandé (L-905) : c'est à lui et Cantin de le dire.

## 3. Si le joueur ne comprend pas

Dans tous les cas restent la flèche rouge, les chevrons au sol, le rectangle éclairé, et la main ou l'anneau. L'aide automatique montre le geste après 4 s sans rien faire près de la cible.

| Texte retiré | Blocage possible ? | Ce qui se passe et ce qui guide encore |
| --- | --- | --- |
| GO TO THE MINI MART | Non | La vitrine est éclairée, la caméra la regarde à l'arrivée, chevrons et flèche y mènent. |
| TAKE THE ITEM | Non | L'objet est éclairé avec l'anneau de maintien. Il est réservé au joueur 5 s, puis libre pour tous. S'il le perd et que le magasin se ferme, il revient à BREAK THE WINDOW et l'objet garanti l'est de nouveau. |
| TAP YOUR ITEM BELOW | **Risque de confusion, pas de blocage** | Le texte parle du sol alors qu'il faut toucher la case. La case est éclairée ; la main doit y apparaître **tout de suite**, pas après 4 s. Si la case n'est pas à l'écran, le jeu met déjà l'objet en main seul. |
| WAIT 5 SECONDS | Non | 5 s où rien n'est possible. Le cadenas et son décompte sont sur l'objet ; la ligne secondaire peut dire « UNLOCKS IN 3s ». |
| TAKE YOUR ITEM | Non | L'objet est éclairé, main dessus, bouton « Take ». Une fois en main, la flèche passe au présentoir. |
| JUMP TO GET OFF | **Oui** | Le joueur est figé sur le tapis. Donc « THEN JUMP TO GET OFF » en petit pendant la course, puis le texte entier revient s'il est encore dessus 2 s après (V0). |
| GET $110 | Non | La flèche montre la dalle dès qu'elle porte 1 $, et rester dessus paie en continu. La barre montre l'avancée. Si l'objet a été volé : STEAL ANOTHER ITEM. |
| GO TO THE TOOL SHOP | Non | Flèche de bord puis comptoir éclairé ; la boutique s'ouvre aussi en marchant sur sa plaque. Ensuite la flèche va sur le bouton d'achat. |
| STEAL ANOTHER ITEM (second vol) | Non | Flèche vers la vitrine. Au bout de 300 s le tuto finit de toute façon. |

Le texte STEAL ANOTHER ITEM doit **rester en secours aux étapes 5 et 7** : là, il couvre tout un vol, vitrine déjà cassée comprise. BREAK THE WINDOW y serait faux.

## 4. Ce que le code devra changer

**Ne bouge pas** : les étapes 1 à 14, leurs numéros, leurs conditions de passage, `TutorialService` (sauf une étiquette de mesure), le cadeau, la chance du second colis, la protection pendant le tuto.

1. **Interrupteur neuf**, par exemple `TutorialShort`, par-dessus le tuto v7. Coupé : les 17 textes d'aujourd'hui, exactement.
2. **`Config/Tutorial`** : un bloc avec les 8 textes, les 2 lignes secondaires et le délai de secours du saut.
3. **`Shared/TutorialV4`** : les consignes fusionnées prennent le même texte, **mais gardent leurs clés internes**. Flèches, rectangle, main et aide sont choisis d'après la clé : les fusionner aussi casserait le guidage.
4. **`TutorialV4Controller`** : main tout de suite sur la case (consigne 4) et heure de fin du tapis pour le secours du saut.
5. **Coche** : elle suit le changement de texte, donc une seule coche par consigne fusionnée. Exception déjà présente aujourd'hui : elle s'allume aussi au premier coup sur la vitre, alors que BREAK THE WINDOW continue. À retirer en même temps.
6. **Manette** : garder « PRESS R1 FOR YOUR ITEM », car le nom du bouton ne se devine pas.

**Mesures**

- L'entonnoir d'arrivée (10 étapes), les actions et délais du tuto, le temps par étape et l'entonnoir du cadeau partent des **faits** (vitre cassée, objet posé, argent encaissé) ou du numéro d'étape, jamais des textes. Aucune courbe n'est coupée.
- Pour comparer avant et après : une étiquette neuve sur les actions du tuto (aujourd'hui toutes marquées « V4 »). L'entonnoir d'arrivée n'a pas d'étiquette : il se compare par date de publication.
- À regarder : pose en boutique (−10,3 % aujourd'hui) et premier outil (−14,8 %), chiffres du diagnostic du 21/12.
- Sortir ce changement **dans une autre version** que le cadeau tôt et les prix du début, sinon on ne saura pas lequel a fait bouger les courbes.

**Profils en cours de tuto** : rien à convertir. Le profil garde le numéro d'étape, et la consigne est recalculée en continu : le joueur revient à la même étape avec le nouveau texte. Même chose si l'interrupteur change pendant qu'il joue.

**Bancs** : un banc neuf (les 8 textes dans l'ordre, les clés inchangées, le secours du saut, passe coupée). À relancer : `tutov7`, `tutohotbar`, `tutojump`, `tutogift`, `preuves1-tuto`, `debut2212`, `hud2212`, `publication-paires`.

**Avant la PROD** : c'est la première minute du joueur, donc un passage humain sur un profil neuf, au téléphone. À observer : la consigne 4 (touche-t-il la case ?) et la descente du tapis.

## 5. Ce que Clément livre

**Textes** : anglais, majuscules, une ligne au téléphone. Repère : « PLACE IT ON THE FLOOR » (21 caractères) est le plus long des 8.

| Clé proposée | Texte V0 | Image de la planche |
| --- | --- | --- |
| `BreakWindow` | BREAK THE WINDOW | vitrine éclairée, de loin puis de près avec la main |
| `StealItem` | STEAL THE ITEM | colis éclairé avec l'anneau, puis l'objet sorti |
| `RunToShop` | RUN TO YOUR SHOP! | inchangée |
| `PlaceFloor` | PLACE IT ON THE FLOOR | la main sur la case du bas, puis sur le sol |
| `DisplayItem` | DISPLAY YOUR ITEM | objet au sol avec son cadenas, puis le présentoir |
| `CollectCash` | COLLECT YOUR CASH | la dalle verte ; seconde image avec « $3 / $110 » et la barre |
| `Treadmill` | RUN ON THE TREADMILL | le tapis, avec la petite ligne du saut |
| `BuyTool` | BUY THE {tool} | le comptoir, puis la carte de la ventouse |
| `JumpOff` (secours) | JUMP TO GET OFF THE TREADMILL | facultative |

`{tool}` est rempli par le code. Lignes secondaires : « THEN JUMP TO GET OFF », « UNLOCKS IN {n}s » (nouvelle ; la v7 n'en voulait aucune à cet endroit, à Clément de dire), et « $X / $110 ».

**Dans Studio (DEV)**

- **À poser : `SubLabel`** (TextLabel) dans `StarterGui/UI_TutorialObjective/Root`, sous `ObjectiveLabel`, lisible au téléphone. Il est déjà prévu au contrat. **Attention** : dès qu'il est posé, les lignes secondaires s'affichent aussi dans le tuto actuel, et le revenu du cadeau passe de la consigne à cette ligne.
- Rien d'autre : flèches, main, anneau, barre et coche sont en place. Aucune image n'est attachée à une consigne dans le jeu ; celles du tableau servent à valider la planche.

L'explication du vol entre joueurs, de la batte et du verrou (L-971) reste à part et ne compte pas dans les 8.

## À décider

1. **Cantin** : la proposition absorbe deux textes qu'il a demandés le 18/12, TAP YOUR ITEM BELOW et JUMP TO GET OFF. Recommandation : d'accord, à condition que la main soit tout de suite sur la case et que le texte du saut revienne en secours.
2. **Clément** : les textes neufs, STEAL THE ITEM et COLLECT YOUR CASH, et sa liste de 13 si elle diffère de la mienne.
3. **Cantin et Clément** : garder le second vol guidé ? Recommandation : oui pour cette version, puis trancher avec les courbes.
