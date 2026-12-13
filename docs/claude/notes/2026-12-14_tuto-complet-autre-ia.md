# Le tuto de Steal a Shop, tel qu'il est dans le code (14/12/2026)

Document pour « l'autre IA », qui n'a accès ni au dépôt ni au jeu. Il décrit le tutoriel tel que le code le joue au commit `341db1d7` de la branche principale, et finit par ce qu'on attend de toi (section 7).

Conventions :
- **DEV** = le jeu de travail. C'est la version qui partira en PROD (règle de Cantin, le décideur du projet). Tout ce document décrit le tuto du DEV, sauf mention contraire.
- **PROD** = le vrai jeu public. Ce qui diffère encore en PROD est signalé en une ligne.
- Les textes affichés au joueur sont en anglais et cités **exactement**, entre guillemets « ».
- Un chiffre sans source n'existe pas ici : chaque valeur vient du code ou d'un document de l'équipe. « V0 » = valeur provisoire, posée sans mesure.
- Rien de ce qui suit n'a été mesuré en jeu pour ce document : c'est une lecture du code.

---

## 1. Le jeu en bref, et le but du tuto

**Steal a Shop** est un jeu Roblox du genre « Steal a … » (serveurs de 6 joueurs), mélangé avec du braquage.

- Chaque joueur a une **boutique** (sa parcelle) dans une **zone safe** (le hub).
- Devant le hub, un **couloir** de 6 zones de **magasins PNJ**, de plus en plus rares et durs.
- La boucle : casser la **vitrine** d'un magasin PNJ → entrer → ouvrir sur place un **colis** du rayon (le perso s'acharne dessus, une jauge de chance « ×N LUCK » monte, la rareté peut monter) → prendre l'**objet** qui en sort et le porter sur la tête → semer le **vigile** → rentrer dans la zone safe → **poser** l'objet par terre dans sa boutique (un **antivol** le verrouille quelques secondes) → l'**exposer** sur un présentoir → il rapporte des **$/s** → on **encaisse** sur une plaque verte → on achète de meilleures **armes** (pour casser les vitres plus vite) et on gagne de la **Speed** sur un **tapis** (pour fuir les vigiles et ouvrir les zones suivantes).
- On peut aussi braquer la boutique d'un autre joueur (casser sa porte, voler un objet exposé).
- Une **batte** sert à frapper les autres joueurs (dans le couloir, tout le monde frappe tout le monde ; dans la zone safe, seulement pour défendre sa boutique). Elle ne casse pas les vitres.
- **Cycle jour/nuit** : 8 min de jour (dont 30 s d'alerte), 2 min de nuit. La nuit, un mur ferme le couloir. Aujourd'hui, à la tombée de la nuit, tout joueur resté dans le couloir est téléporté chez lui et perd ce qu'il porte.
- Raretés : Common, Uncommon, Rare, Epic, Legendary, Mythic, Secret.

**But du tuto** : amener un tout nouveau joueur, sans texte long, au bout d'une première boucle complète : premier braquage, premier objet exposé, premier argent encaissé, premier entraînement, première arme achetée. Cantin a demandé un tuto de **2 à 3 minutes au plus** (« maximum dans son entièreté 2 à 3 minutes »). Le tuto ne doit pas être sautable (« un tuto ne doit pas être skip », Cantin, 14/12).

**Principe technique** : le serveur décide tout. Une étape avance sur un événement de jeu (un coup, une vitre cassée, un objet pris…), jamais sur un minuteur. Le client ne fait qu'afficher une bulle, une flèche et des repères.

---

## 2. Déroulé étape par étape (DEV)

### 2.1 Vue d'ensemble

Le code numérote 14 étapes. Les numéros ne changent jamais (ils sont sauvegardés dans le profil et suivis par l'entonnoir d'analytique de Roblox). Dans le DEV, **7 étapes se jouent** ; les autres sont sautées.

| N° | Id | Jouée dans le DEV ? | Pourquoi |
| --- | --- | --- | --- |
| 1 | ArriveAtPlot | Oui | |
| 2 | HitWindow | Oui | |
| 3 | GrabBox | Oui | |
| 4 | PlaceBox | Oui | |
| 5 | DisplayItem | Oui | |
| 6 | Train | Oui | |
| 7 | BuyTool | Oui | |
| 8 | BuyAura | Non | Les auras sont retirées du jeu (décision du 07/12) |
| 9 | GoToZone2 | Non | Retirée par le « tuto v3 » (décision de Cantin, 05/12) |
| 10 | ShieldEnd | Non (passage instantané) | Le tuto n'attend plus la fin du bouclier débutant (10 min) depuis la demande « tuto de 2 à 3 min » |
| 11 à 14 | Vol sur la boutique d'un bot | Non | La boutique du bot est retirée du jeu (Cantin, 10/12 : « refais le tuto comme s'il n'existait plus ») |

Donc : **1 → 2 → 3 → 4 → 5 → 6 → 7 → message de fin.**

**Temps visés** (repères écrits dans la config, jamais mesurés) : étape 1 à 0 s, 2 à 8 s, 3 à 13 s, 4 à 21 s, 5 à 29 s, 6 à 49 s, 7 à 62 s. L'étude de la première minute (section 5) estime la fin « ≈ 95 s ».

### 2.2 Les étapes jouées

Chaque étape a une **bulle** (son texte de base) et, selon la situation, un **indice** qui remplace la bulle. Le client affiche un seul texte à la fois, sur **une ligne en haut au centre**, suivi d'une progression entre parenthèses quand il y en a une (par exemple « (4s / 10s) »).

#### Étape 1 — ArriveAtPlot (casser la vitrine)

- **Où est le joueur** : il apparaît dans **sa boutique**, dans le hub (pas devant le magasin).
- **Texte** : « Smash the Mini Mart window! »
- **Flèche** : au sol, des pieds du joueur jusqu'à la **vitrine du Mini Mart** (le premier magasin de la zone 1). Elle va droit à la vitrine, sans passer d'abord par la porte de sa boutique.
- **Repère « SMASH! »** (DEV seulement) : un panneau « SMASH! » rebondit sur la vitre visée, visible de loin (jusqu'à 400 studs pour la version de repli) et en faisant le tour du magasin. Il disparaît quand la vitre casse.
- **Indice « Equip your Fists, then hit! »** : choisi par le client, à 20 studs de la vitrine ou moins, si le joueur n'a pas son outil de casse en main. Le nouveau joueur casse avec ses **poings** (Fists, 1 dégât par coup).
- **Passe à l'étape 2** : au premier coup « plausible » du joueur sur la vitrine d'un magasin de la zone 1 (outil en main, vivant, à portée). N'importe quel magasin de la zone 1 compte (Mini Mart ou Kiosque).
- **Raccourci** : si un magasin de la zone 1 est déjà ouvert (vitrine cassée par un autre joueur) et que le joueur est à 60 studs ou moins de sa vitrine, il saute directement à l'étape 3.

#### Étape 2 — HitWindow (continuer à frapper)

- **Texte** : « Hit the glass again and again! »
- **Indice possible** : « Wait, the window is coming back! » (vitrine cassée, rideau baissé : le magasin s'est refermé).
- **Durée** : la vitrine de la zone 1 a **15 PV**, fixés exprès pour le tuto. Avec les poings (1 dégât) et le plafond de 5 coups par seconde, environ 3 s (3,3 s avec la régénération de la vitre, d'après le commentaire du code).
- **Passe à l'étape 3** : un magasin de la zone 1 est ouvert (vitrine cassée) et le joueur est à 60 studs ou moins de sa vitrine.
- Quand la vitrine casse, un **chrono de 10 s** démarre : il sert seulement à **entrer**. Une fois dedans, on prend son temps. Après les 10 s, plus personne de nouveau n'entre dans ce magasin.

#### Étape 3 — GrabBox (entrer, ouvrir un colis, prendre l'objet)

Le magasin est sous surveillance : un vigile de jour fait sa ronde avec une lampe torche. On ne peut pas ouvrir un colis dans le faisceau de sa lampe. L'écran du joueur entré s'assombrit (jusqu'à ce qu'il porte un objet).

Les indices s'enchaînent :
1. « Sneak into the store! » tant qu'il n'est pas entré (flèche : la vitrine).
2. Dedans : la bulle « Open a box on the shelf! » (flèche : le colis fermé le plus proche, encadré à l'écran).
3. « Stay out of the guard's light! » s'il est dans la lumière d'un vigile (affiché encore 1 s après en être sorti ; flèche : le colis).
4. « Watch your luck go up! » pendant que son colis s'ouvre (flèche : le colis).
5. « Grab your item and run! » quand l'objet est sorti (flèche : l'objet).

**Résultats garantis pendant le tuto** (seulement pour ce joueur) :
- **Objet imposé** : le premier objet qui sort d'un colis de la zone 1 est l'objet du tuto, le **Jelly Double-Decker** (rareté **Uncommon**, le meilleur Uncommon de la zone 1, un objet normal qui sort aussi des colis ; « ≈ 30 $/s » d'après un commentaire du code, non vérifié en jeu). Sans mutation. Une fois par braquage.
- **Chance imposée** ×1,5 à l'ouverture : la jauge « ×N LUCK » monte un peu (environ 1,4 s, 2 s avec l'animation des rabats), assez pour voir la mécanique, jamais assez pour déclencher la police.
- **Vigile lent** : vitesse 12 pour ce joueur en zone 1, aux étapes 1 à 4.
- **Le vigile ne « remarque » pas le joueur du tuto** : sa jauge d'alerte « ? » ne monte pas pour lui (V0). Mais sa lampe refuse quand même l'ouverture d'un colis : c'est ce que l'étape apprend.
- **Passe à l'étape 4** : l'objet est sur sa tête (porté), ou déjà rangé dans son inventaire.
- **Retour en arrière** : magasin refermé sans objet pris → retour à l'étape 2 (l'objet garanti sera de nouveau garanti au braquage suivant). Une ouverture lancée va au bout même après le chrono, et l'objet reste réservé au joueur un moment : l'étape attend.

#### Étape 4 — PlaceBox (ramener l'objet et le poser par terre)

- **Texte** : « Bring the item back to your shop! » (flèche : le sol de sa boutique, près de l'entrée).
- À l'entrée de la zone safe, l'objet porté est **rangé automatiquement dans l'inventaire**, verrouillé par l'antivol.
- **Indice ensuite** : « Open your inventory, place it on the floor! »
- **Guide de pose** (DEV seulement) : un **anneau doré qui pulse** au sol, à l'entrée de sa boutique (là où pointe la flèche). Dans sa boutique, une **grosse invite** au milieu de l'écran : « Put it down to unlock it! », avec le vrai geste selon l'appareil :
  - PC, objet dans la barre : « Press {key}, then click the floor » ({key} = numéro de la case) ;
  - téléphone, objet dans la barre : « Tap your item in the bar, then tap the floor » ;
  - en mode pose : « Click the floor to put it down » / « Tap the floor to put it down » ;
  - sinon : « Open your inventory, press Place, then click the floor » / « Open your inventory, tap Place, then tap the floor ».
- **Passe à l'étape 5** : l'objet est posé au sol de sa boutique.
- **Retour en arrière** : objet perdu (rattrapé par le vigile, mort, déconnexion) → étape 3 si un magasin de la zone 1 est encore ouvert près de lui, sinon étape 2.

#### Étape 5 — DisplayItem (antivol, exposer, encaisser)

Indices successifs :
1. « Guard it until it is UNLOCKED! » pendant l'antivol. Pendant le tuto, l'antivol de l'objet du tuto dure **5 s** (au lieu de la durée normale). Le temps restant est écrit sur l'objet.
2. « UNLOCKED! Take your item! » quand l'antivol est fini (flèche : l'objet ; invite « Take »). Repris, l'objet va **en main**.
3. « Put it on a display! » (flèche : un présentoir libre ; invite « Display »).
4. Si l'objet est libre dans l'inventaire au lieu d'être en main : « Open your inventory, then place your item! ».
5. Objet exposé : « Step on the green pad to collect! » (flèche : la plaque verte qui porte le plus d'argent).
- **Passe à l'étape 6** : premier encaissement sur une plaque verte.

#### Étape 6 — Train (le tapis)

- **Texte** : « Stand on the treadmill to train! » tant qu'il n'est pas sur le tapis (flèche : le tapis de sa boutique), puis « Train on the treadmill » une fois dessus. Progression : « (Ns / 10s) ».
- **Durée** : **10 s** cumulées sur le tapis (descendre ne remet pas le compteur à zéro). On s'entraîne en s'arrêtant sur la bande, sans invite.
- **Fin d'étape** (DEV seulement) : petite fête « +X Speed! » avec la Speed gagnée pendant l'étape.
- **Passe à l'étape 7** : les 10 s atteintes.

#### Étape 7 — BuyTool (acheter la ventouse)

- **Arme à acheter** : la **ventouse** (« Plunger »), **110 $**, puissance 2 (les poings : 1). C'est l'arme la moins chère après les poings.
- **Pas de don d'argent** : depuis le tuto v3, le joueur paie avec l'argent de son objet exposé.
- **Tant qu'il manque de l'argent** : « Step on the green pad to collect! » (flèche : la plaque verte), avec la progression « ($X / $110) ».
  - Cas particulier (DEV seulement) : s'il n'a **rien d'exposé** (objet resté au sol, ou volé), l'étape 7 reprend le guidage de l'étape 5 au lieu d'envoyer vers une plaque vide.
- **Assez d'argent** : « Buy the Plunger! » (flèche : le comptoir de la boutique d'armes). Le comptoir ouvre la boutique par une invite de proximité.
- **Boutique ouverte** : la bulle et la flèche se cachent. Le bouton **Buy** de la carte « Plunger » est encadré (cadre qui respire) et le reste de l'écran est assombri (« voile »).
- **Passe à la fin** : il possède la ventouse, ou une arme au moins aussi forte.

#### Fin du tuto

- « Done! » en vert 0,6 s, puis le **message de fin**, affiché **8 s** :
  - DEV : « Your bat is only for hitting players! No hits in the safe zone, except to defend your shop. » La **batte arrive dans la barre au même moment**.
  - PROD : « Protect your shop: Reinforced Door and Lock! » (ou « Protect your shop with a Reinforced Door! » si le verrou de boutique est éteint, ce qui est prévu pour la sortie).
- Puis tout se cache : bulle, flèche, repères. Plus aucune flèche du tuto ni chevron de braquage ne reviendra.
- Le profil est marqué « tuto fini » dès le début du message (un départ pendant le message ne fait pas rejouer la fin).

### 2.3 Étapes sautées ou retirées (textes encore dans la config, jamais montrés dans le DEV)

- **Étape 8 BuyAura** : « A trail boosts your speed! » ; don de l'aura la moins chère. Sautée : auras retirées du jeu.
- **Étape 9 GoToZone2** : « Next goal: Zone 2! », passer l'arche de la zone 2. Retirée par le tuto v3.
- **Étape 10 ShieldEnd** : attendait la fin du bouclier débutant (10 min de jeu cumulées) avec « Beginner protection is over: keep your bat close! ». Ne s'attend plus.
- **Étapes 11 à 14** (vol sur la boutique d'un bot, qui se défendait) : « Steal from another shop! », « Break in and grab an item! », « Bring it back to your shop! », « The bot fights back: escape with it! », « Anyone can rob anyone: every shop door breaks in 30 hits! » (30 avec l'amélioration de porte actuelle). Bot retiré du jeu.
- **Dons d'argent** (« Here's $… for the tutorial: buy the Wrench! ») : retirés par le tuto v3. L'ancienne version donnait le prix de la clé à molette (Wrench, 300 $ en table 1).
- **Bouton Skip** : il existait (« Skip », une étape à la fois, à partir de l'étape 5). Supprimé dans le DEV depuis le 14/12 ; le serveur refuse aussi la demande.
- **Liste des tâches** (panneau « Rob the Mini Mart / Stolen items earn you cash »…) : encore dans le code, cachée depuis la version « une ligne » (V2).

---

## 3. Cas particuliers

**Nuit pendant le tuto.** La nuit vaut pour tout le serveur ; le tuto ne l'arrête pas.
- Pendant l'alerte (30 dernières secondes du jour) ou la nuit, un joueur du tuto qui est **dans le couloir** voit « Night is falling: hurry home! », flèche vers sa boutique.
- À la tombée de la nuit, tout joueur resté dans le couloir est **téléporté chez lui** et **perd ce qu'il porte** (l'objet retourne au magasin) ; une ouverture de colis en cours est annulée. Message : « Night has fallen: back to your shop! ». Le tuto revient alors à l'étape 2 ou 3.
- La nuit, côté zone safe, aux étapes 1 à 3 : « The street opens again at dawn! », sans flèche. Le joueur attend.
- La nuit dure 2 min, mais elle est raccourcie (15 s restantes) quand le couloir est vide.

**Mort ou capture par le vigile.** Aux étapes 3 et 4, l'objet porté est perdu : retour à l'étape 2 ou 3, et l'objet garanti est de nouveau garanti au braquage suivant. Après l'étape 4, la mort ne change pas l'étape.

**Vigile.** Lent (12) et aveugle à la jauge pour le joueur du tuto (voir l'étape 3). Je n'ai pas établi s'il peut quand même partir en poursuite par un autre déclencheur pendant le tuto ; l'équipe parle de « vigile lent » pour la fuite.

**Inventaire.** L'objet ramené est rangé tout seul dans l'inventaire à l'entrée de la zone safe, sous antivol. Pendant le tuto, un seul message à la fois s'affiche dans la zone des notifications (les suivants attendent).

**Déconnexion et reprise.**
- Sauvegardé : l'étape la plus avancée atteinte, « tuto fini » oui/non, et les dons déjà versés.
- Pas sauvegardé : la vitrine cassée, le magasin ouvert, l'objet porté. Ils sont relus à la reprise : un joueur parti avec l'objet sur la tête reprend à l'étape 2 (l'objet est retourné sur son rayon).
- Une étape déjà remplie à la reprise s'enchaîne aussitôt avec la suivante.
- Un profil sauvegardé sur une étape aujourd'hui sautée (8, 9, 10, 11 à 14) passe tout de suite à la suite ou à la fin.

**Bouclier débutant.** Les 10 premières minutes de jeu cumulées, l'objet PNJ porté ne tombe pas à la batte. Le tuto ne l'explique plus. Son message de fin (« Beginner protection is over: keep your bat close! ») peut encore s'afficher 8 s si le bouclier finit pendant un tuto en cours : c'est rare avec un tuto court.

**Batte.**
- DEV : **pas de batte pendant le tuto** (case 2 de la barre vide, rien dans l'inventaire). Elle arrive au message de fin, qui l'explique.
- Partout : un joueur encore dans son tuto **ne peut pas être frappé** à la batte par les autres. Exception, DEV seulement : le propriétaire d'une boutique peut frapper un joueur en tuto qui le vole ou qui est entré chez lui.
- DEV, pour tous les joueurs : un coup de batte dans le vide devant une vitrine intacte de magasin PNJ affiche « Use your tool to break windows! » (au plus une fois toutes les 5 s).

**Boutique protégée** (DEV seulement) : personne ne peut braquer la boutique d'un joueur en tuto (porte, présentoirs, objets au sol). Le voleur lit « This player is still in the tutorial! ».

**Plus de Skip** (DEV, depuis le 14/12) : ni bouton, ni demande acceptée par le serveur. Le tuto se joue jusqu'au bout.

**Studio (tests de l'équipe).** Un réglage peut faire sauter le tuto à un profil neuf dans Studio seulement (sans rien donner). **Il est éteint au commit décrit** : dans Studio aussi, un profil neuf joue le tuto. Un crochet de test relance le tuto d'un joueur depuis l'étape 1. Aucun effet dans les jeux publiés.

**Joueur ancien.** Un profil qui a déjà joué (au moins un objet, un colis, un braquage ou un vol réussi, une arme achetée, une aura ou un trail, ou une amélioration) est marqué « tuto fini » sans rien voir. L'argent, les stats et le temps de jeu seuls ne comptent pas : un joueur qui n'a fait que s'entraîner a encore le tuto. Un tuto resté ouvert sur un profil qui a déjà exposé un objet (aux étapes 1 à 4), volé un joueur ou fait une renaissance est fermé sans message.

**Ce qui attend la fin du tuto.** La récompense du jour (« Finish the tutorial to claim your daily reward! ») et le cadeau du groupe (« Finish the tutorial to claim your group gift! ») ne se réclament qu'après le tuto. Le message d'aperçu de la récompense du jour attend la fin de l'étape 5 (au plus 45 s).

**Ce que voient les autres joueurs.** Rien du tuto : bulle, flèche, anneau et repères sont dessinés chez le seul joueur concerné. Ils le voient jouer normalement ; il peut casser la même vitrine qu'eux. Ils ne peuvent pas le frapper ; dans le DEV, ils ne peuvent pas non plus braquer sa boutique.

---

## 4. Ce que le joueur voit à l'écran

- **Objectif en une ligne**, en haut au centre : l'indice, sinon la bulle de l'étape, suivi de la progression « (4s / 10s) » ou « ($60 / $110) ». À chaque étape passée, « Done! » en vert 0,6 s. Un son de réussite à chaque étape passée (si le réglage de son correspondant est allumé ; non vérifié ici).
- **Flèche au sol** : un faisceau à chevrons jaunes détourés, des pieds du joueur à la cible, plus un repère qui rebondit au-dessus de la cible et un contour jaune sur l'objet visé. Elle se cache à 6 studs de la cible.
- **Cadre sur la cible du monde** : un rectangle qui suit à l'écran le colis, l'objet sorti, l'objet au sol, le présentoir, la plaque verte ou le tapis, avec une marge de 12 px et une « respiration » (1 → 1,06 → 1 en 0,8 s). Le reste de l'écran est assombri (voile). Pas de cadre aux étapes 1 et 2 sur la vitrine aujourd'hui (demandé, voir section 6). Pas de cadre trop grand (plus de 80 % de l'écran), derrière la caméra ou tout près de la cible (sauf colis et objet).
- **Bouton à cliquer mis en avant** dans une boutique : le bouton Buy de la carte de la ventouse est encadré, avec le même voile.
- **« SMASH! »** qui rebondit sur la vitre aux étapes 1 et 2 (DEV).
- **Anneau de pose** et grosse invite « Put it down to unlock it! » avec le geste (DEV).
- **Temps de l'antivol** écrit sur l'objet posé.
- **« +X Speed! »** à la fin du tapis (DEV).
- **Offres payantes cachées pendant le tuto** (DEV) : plus de bulles payantes du tapis, ni des bulles gratuites ×10 et ×20 ; boutons ×2 Speed et ×N du tapis cachés ; boosts du HUD cachés ; la fenêtre d'achat de la caisse exclusive ne s'ouvre plus seule en passant devant. Le bouton de la boutique Robux du menu reste. Tout revient à la fin du tuto.
- **Bulle et flèche cachées** pendant l'écran de chargement et quand la boutique d'armes est ouverte.
- **Pas de bouton « Next »** ni « Skip » (DEV).

Éléments d'interface utilisés (pour info) : l'écran du tuto (bulle et son texte), l'écran du cadre (cadre, voile, pointeur, ce dernier jamais montré aujourd'hui), l'écran d'invite de pose, le panneau « SMASH! », la flèche, le repère, le contour, l'anneau de pose. Chaque élément visuel a une version de repli grise faite par le code si le visuel de l'artiste manque.

---

## 5. Ce qui est mesuré, et les chiffres connus

**Entonnoir d'onboarding de Roblox** (allumé partout). Chaque étape est envoyée une seule fois par joueur :
1 « Arrivée sur sa parcelle » · 2 « Premier coup sur une vitrine » · 3 « Première vitrine cassée » · 4 « Premier colis volé » (objet soulevé) · 5 « Arrivée en zone safe avec le colis » · 6 « Colis posé sur un établi » (objet posé au sol) · 7 « Premier objet révélé » (antivol fini) · 8 « Premier objet exposé » · 9 « Premier encaissement » · 10 « Premier outil acheté ». Les étapes 11 à 14 (bot) ne partent plus. Les noms sont anciens et gardés pour ne pas couper l'historique. Le premier entraînement au tapis n'a pas d'étape d'entonnoir.

**Analytique de départ** (DEV seulement, éteinte en PROD) : le temps passé à chaque étape du tuto et comment on la quitte (finie, passée, ou joueur parti pendant l'étape), la fin de session (durée, dernière action, phase dont « Tuto<n> »), le temps depuis le dernier moment fort, le premier objet ouvert (son $/s et sa rareté), le retour du joueur, et un battement toutes les 30 s.

**Don d'argent compté** (ancienne version) : chaque don du tuto était envoyé comme événement d'économie. Plus de don dans le DEV.

**Chiffres connus** :
- **Aucune mesure n'est disponible pour l'équipe code** : l'entonnoir de la PROD se lit dans le tableau de bord de Roblox, que seul Cantin regarde ; l'analytique de départ est éteinte en PROD. Aucun chiffre de l'entonnoir n'est donné dans les documents.
- **Observations de Clément** (le graphiste, qui regarde des joueurs en PROD le 12/12) :
  - deux nouveaux joueurs quittent juste après le premier vol (objet jugé trop faible : « ça fait pitié ») ;
  - un nouveau joueur quitte en montant sur le tapis (étape 6), le 3e départ précoce de la journée ;
  - un nouveau joueur se fait braquer en plein tuto, sort sa batte, puis essaie de casser la vitre avec la batte ; un 2e cas le même soir ;
  - un nouveau joueur ne comprend pas qu'il faut poser l'objet par terre pour lancer l'antivol ;
  - les nouveaux joueurs ne comprennent pas qu'il faut casser la vitre et font le tour du magasin pour chercher une entrée.
- **Étude de la première minute** (14/12, calcul et non mesure) :
  - cycle réel en PROD : environ 450 s de jour, 30 s d'alerte, 15 à 20 s de nuit, soit **≈ 500 s** ;
  - probabilité que l'alerte ou la nuit tombe pendant les 90 premières secondes (le braquage) : **≈ 28 %** ; pendant un tuto entier d'environ 3 min : **≈ 45 %** ; dans les 5 premières minutes : **≈ 70 %** ;
  - le vrai dégât pour un nouveau est de **perdre son premier objet en pleine fuite**, pas l'attente ;
  - déroulé estimé du tuto actuel : fin vers **95 s**.
- **Délais visés par l'équipe** (plan d'après deux jeux concurrents jugés « bien meilleurs », note de l'équipe 5,5 à 6 sur 10 contre 7,5 à 8,5) : première action en moins de 10 s, colis ouvert en moins de 25 s, objet en sécurité en moins de 40 s, exposé en moins de 60 s, deuxième vol en moins de 90 s.

---

## 6. Points faibles connus et questions ouvertes

**Ce que l'équipe sait déjà** :
1. **Apparition dans sa boutique** : le joueur doit d'abord sortir et marcher jusqu'au Mini Mart. Clément demande qu'un tout nouveau joueur apparaisse **sur la ligne « SAFE ZONE »** au bord du hub, tourné vers la vitrine du Mini Mart, vitrine visible dès la première image. Pas encore codé (prioritaire).
2. **Pas de cadre sur la vitrine** aux étapes 1 et 2 ; Clément veut un rectangle sur la cible à **toutes** les étapes, y compris un cadre sans voile sur la ligne SAFE ZONE pendant la fuite. Pas encore codé.
3. **Textes jugés « vraiment IA »** par Clément ; il avait trouvé l'ancien tuto « horrible […] incompréhensible ». Sa maquette (validée le 13/12) demande des textes en majuscules, 6 mots au plus, sans explication, sans « ! » sauf « SMASH » et « RUN », par exemple « SMASH THE WINDOW! », « GO TO THE MINI MART » (à plus de 30 studs), « RUN BACK TO SAFETY! », et une ligne secondaire facultative (distance à la cible, « Mini Mart · 42 m » ; ou le geste de pose). Pas encore codé.
4. **Le premier objet est faible** (Uncommon). Clément a décidé qu'il serait un **Legendary**, assez rentable pour accéder à la zone 2, avec une ouverture spectaculaire. Valeur pas encore fixée, pas codé.
5. **Pas d'objectif clair après le tuto** : aucune barre « NEXT: ZONE 2 … / … » dans le HUD. Proposée, pas codée. La fin du tuto pourrait enchaîner sur le cadeau du jour (question 3 ci-dessous).
6. **Fuite peu lisible** : demandé un « ! » rouge sur le vigile, des bords rouges selon la distance, un seul son à la ligne de sécurité et « ITEM SECURED! ».
7. **Poings à équiper** : l'indice « Equip your Fists, then hit! » est un geste de trop ; proposé : équiper les poings d'office aux étapes 1 et 2.
8. **Le tapis** : 10 s sans rien à comprendre, au moment où un joueur est parti. Offres payantes cachées et « +X Speed! » faits dans le DEV ; la médiane du temps passé n'est pas mesurée.
9. **La ligne d'objectif est en haut de l'écran**, alors que la règle d'interface du projet dit « rien d'important en haut de l'écran » (choix à Clément).
10. **Pas d'invite de coup sur téléphone** près de la vitre (on touche l'écran) : question posée, sans réponse.
11. **La batte** : le message de fin l'explique depuis le 14/12 ; il fait 17 mots, alors que les autres bulles visent 8 mots au plus.

**Questions ouvertes à Cantin** (étude de la première minute, avec la proposition par défaut) :
1. **La nuit attend le tuto** pour tout le serveur, par tranches de 15 s, au plus 180 s par cycle, et un joueur en tuto n'est jamais téléporté chez lui à la tombée de la nuit (il garde son objet). Au pire, les rayons se remplissent 27 % moins souvent. Proposition : oui.
2. **Réapparition** sur SAFE ZONE aux étapes 1 à 3, dans sa boutique ensuite. Proposition : oui.
3. **Fin du tuto** qui enchaîne sur le cadeau du jour et la barre NEXT, sans retirer d'étape (la ventouse reste). Proposition : oui, plus tard.
4. **Mesurer en PROD** : allumer l'analytique de départ après un test humain. Proposition : oui.

**Ce qui diffère encore en PROD (une ligne)** : en PROD aujourd'hui, le joueur a sa batte pendant le tuto et peut être braqué, voit les offres payantes, a un bouton « Skip » dès l'étape 5, n'a ni « SMASH! », ni anneau de pose, ni « +X Speed! », ni guidage de secours à l'étape 7, et finit sur « Protect your shop: … » ; tout cela est allumé dans le DEV et prévu pour la sortie, après un test humain.

---

## 7. Ce qu'on attend de toi (l'autre IA)

Tu connais les jeux Roblox du genre « Steal a … » (Steal a Brainrot et ses suites) et les bons tutoriels de Roblox en général. Fais un **retour critique** du tuto décrit plus haut, celui du DEV, pour Cantin.

Regarde en particulier :
- **la clarté** : à chaque étape, le joueur sait-il quoi faire, où, et pourquoi ?
- **la durée et le rythme** : 7 étapes, environ 95 s estimées ; temps morts (antivol de 5 s, 10 s de tapis, encaissement avant l'achat) ;
- **les moments où le joueur se perd** : sortir de sa boutique, trouver l'entrée du magasin, la lampe du vigile, poser l'objet par terre, reprendre l'objet puis l'exposer, encaisser, la nuit qui tombe ;
- **ce qui manque** : récompense forte, objectif après le tuto, deuxième boucle, son, émotion du premier objet ;
- **ce qui est en trop** : gestes, textes, étapes qu'un jeu du genre ferait automatiquement (pose automatique, encaissement automatique, équipement automatique…) ;
- **la comparaison** avec les tutos des jeux du genre qui marchent sur Roblox (ce qu'ils font en 30 s, en 1 min, ce qu'ils ne montrent jamais) ;
- **les risques** : la nuit qui tombe pendant le tuto, les autres joueurs, le téléphone (la majorité des joueurs Roblox).

**Contraintes à respecter dans tes propositions** :
- Les numéros d'étapes ne changent pas (ils sont sauvegardés et suivis). On peut sauter une étape, changer son contenu, ses textes et ses conditions.
- La ventouse à acheter à l'étape 7 est une décision de Cantin du 05/12. Le premier objet en Legendary est une décision de Clément.
- Les textes affichés restent en anglais.
- Pas de « pose automatique » de l'objet : Clément a choisi le 12/12 de garder le geste et de le montrer. Tu peux contester ce choix, mais dis-le clairement.
- Ce qui se règle par une valeur de configuration ou un petit changement passe en premier.

**Format de réponse demandé** : une **liste numérotée**, classée par **priorité** (la plus importante en premier), **une proposition par ligne**, chacune avec :
- la proposition (concrète : quoi changer, à quelle étape, avec quel texte ou quelle valeur si besoin) ;
- « pourquoi » (en une phrase, avec la comparaison au genre si elle aide) ;
- « effort estimé » : **config** (une valeur ou un texte), **petit** (quelques heures de code), **moyen** (un jour), **gros** (plus).

Ajoute à la fin, en 5 lignes au plus, ce que tu ne peux pas juger sans voir le jeu, et ce qu'il faudrait mesurer en premier.

---

*Notes pour l'équipe (sources, lecture seule) : `src/shared/Config/Tutorial.luau`, `src/server/Services/TutorialService.luau`, `src/client/Controllers/TutorialController.luau`, `src/client/Controllers/TutorialGuideController.luau`, `src/shared/TutorialArrows.luau`, `src/shared/TutorialTasks.luau`, `src/shared/Config/Features.luau` (TutorialV2/V3, TutorialArrowModel, TutorialArrowsCleanup : allumés en PROD et DEV ; TutorialSafe, TutorialNoPaidOffers, TutorialTrainCheer, TutorialSmashHint, TutorialPlaceGuide, TutorialDefendAllowed, TutorialStep7Guide, TutorialStoreClosedSkip, TutorialBatOutro, TutorialNoSkip, BatGlassHint, QuitAnalytics : `X = false`, `XDev = true` ; TutorialSkipInStudio = false, sans variante ; AurasRemoved, StoreStealth, GuardAlert, StoreNoLateEntry, WeaponsV2, EconomyBT : allumés partout ; BotShop = false partout ; NightTeleportHome = true), `src/shared/Config/LaunchProfile.luau` (V1 candidate : tous ces interrupteurs du DEV y sont), `ToolService`, `BatService`, `PvPService`, `GuardService`, `Config/Tools` et `Config/Economy` (Plunger 110 $ en table 2), `Config/Items` (objet du tuto v3), `Config/Night`, `Config/Zones` (15 PV), `Config/Rewards`, `Telemetry/Quit` ; `agents/fix-1412/etude-premiere-minute-rapport.md` ; liaison L-603, L-616, L-810, L-821, L-824, L-826, L-827, L-836, L-840, L-870, T-809. « PROD » = valeurs `X` du code au commit `341db1d7`, pas forcément la version publiée ; une valeur peut aussi être changée sans republier.*
