# Steal a Shop • Refonte du tutoriel • V2 avec analyse mobile

Document de conception pour Cantin, Clément et Claude • base DEV 341db1d7. Les valeurs proposées sont à vérifier en Play.


## 01 · Où les débutants s’arrêtent


> Sur 207 arrivées, 68 joueurs sont comptés au premier outil acheté. Trois passages concentrent 106 des 139 pertes entre ces deux jalons, soit 76,3 %.

| Jalon | Joueurs | Conversion totale | Perte | Perte relative |
|---|---:|---:|---:|---:|
| Arrivée | 207 | 100,00 % | 0 | 0,00 % |
| Premier coup | 151 | 72,95 % | 56 | 27,05 % |
| Vitre cassée | 139 | 67,15 % | 12 | 7,95 % |
| Objet porté | 130 | 62,80 % | 9 | 6,47 % |
| Zone SAFE | 128 | 61,84 % | 2 | 1,54 % |
| Pose | 109 | 52,66 % | 19 | 14,84 % |
| Antivol levé | 109 | 52,66 % | 0 | 0,00 % |
| Exposition | 101 | 48,79 % | 8 | 7,34 % |
| Encaissement | 99 | 47,83 % | 2 | 1,98 % |
| Achat | 68 | 32,85 % | 31 | 31,31 % |

### Trois questions à résoudre en premier

**56 joueurs avant le premier coup** — Est-ce qu’ils ont vu la bonne entrée, atteint la vitre, sélectionné leurs poings et tenté un coup ? Mesurer la nuit et le temps avant de pouvoir agir. La répétition du geste arrive plus tard.

**31 joueurs entre collecte et achat** — C’est la plus forte perte relative, 31,31 % des 99 arrivés à la collecte. Le tapis est invisible dans cet entonnoir. Le trajet, le solde, le bouton Buy ou un Skip dans la version publique peuvent aussi intervenir.

**19 joueurs entre SAFE et pose** — Le porteur perd l’objet de vue. Avant d’ajouter une phrase, montrer la case où il vient d’arriver, puis activer l’anneau uniquement une fois le mode pose confirmé.

**Deux pourcentages différents** — Le tableau compte 68 / 207, soit 32,85 %. La courbe affiche 23,80 % de moyenne par cohorte sur la période. Les effectifs quotidiens manquent pour réconcilier ces agrégats. Ne pas traiter les jours à 0 % comme des jours avec des joueurs sans vérifier leur volume.

**Le deuxième coup reste à observer** — 151 joueurs au premier coup et 139 à la vitre cassée, soit un écart de 12. Une vitre ouverte par autrui peut faire avancer le parcours. Seul un événement direct permet de compter les frappes personnelles [6].

_Source • capture fournie, axe du 7 au 13 décembre. L’expérience, les filtres et la version ne sont pas visibles. Chaque perte désigne un jalon suivant non compté à la lecture. Elle ne prouve ni un départ du jeu, ni sa cause._

## 02 · Le premier vol creuse l’écart


> 158 des 207 arrivées sont sur mobile si les deux captures portent sur le même groupe. Après le premier coup, 92 des 112 joueurs mobiles atteignent la prise de l’objet, contre 38 sur 39 sur les autres appareils.

### Les dix jalons • taux de passage depuis la ligne précédente

| Jalon atteint | Mobile | Baisse mobile | Autres appareils estimés |
|---|---|---|---|
| Arrivée | 158 | — | 49 |
| Premier coup | 112 · 70,89 % | 46 | 39 · 79,59 % |
| Vitre cassée | 101 · 90,18 % | 11 | 38 · 97,44 % |
| Premier objet porté | 92 · 91,09 % | 9 | 38 · 100 % |
| Retour en SAFE | 90 · 97,83 % | 2 | 38 · 100 % |
| Objet posé | 76 · 84,44 % | 14 | 33 · 86,84 % |
| Antivol levé | 76 · 100 % | 0 | 33 · 100 % |
| Objet exposé | 70 · 92,11 % | 6 | 31 · 93,94 % |
| Premier encaissement | 69 · 98,57 % | 1 | 30 · 96,77 % |
| Premier achat | 46 · 66,67 % | 23 | 22 · 73,33 % |

**Le volume** — Avant le premier coup, 46 joueurs mobiles manquent au jalon suivant. Avec les 11 puis les 9 suivants, 66 sur 158 ne sont pas comptés au premier butin. Cela représente 59 % de la baisse totale de 112 joueurs sur mobile.

**La différence entre appareils** — Du premier coup au premier objet, le passage atteint 82,14 % sur mobile et 97,44 % ailleurs. Entre le retour SAFE et l’achat, il atteint 51,11 % et 57,89 %. Le second passage reste difficile sur les deux groupes.

**Lire les chiffres avec prudence** — Le taux global mobile au premier achat vaut 46 / 158, soit 29,11 %. Le 13,61 % sous le tableau est la moyenne affichée par cohorte. La comparaison hors mobile (22 / 49, soit 44,90 %) repose sur la soustraction des effectifs des deux tableaux.

_Source • deux captures Creator Hub fournies par Cantin. Vérifier même expérience, mêmes dates, mêmes filtres hors appareil et segmentation exclusive. Les 49 autres joueurs peuvent utiliser différents appareils. Le petit effectif limite la portée des écarts. Une étape manquante n’établit ni un départ ni sa cause._

## 03 · Vérifier le geste qui manque


> Cantin joue sur un profil neuf au tactile. Claude prépare les jalons et examine les résultats. Clément observe la lisibilité à taille réelle. Garder les mêmes réglages économiques sur les deux parcours.

### Quatre essais courts, sans indication orale

| Situation à provoquer | Réponse attendue du guide | Ce que Claude doit distinguer |
|---|---|---|
| 1 · Rester loin de la vitre puis la longer | Montrer le verre du bon magasin et le chemin vers sa face accessible. À portée, remplacer le chemin par le geste. | Contrôle disponible, nuit, cible visible, portée atteinte, tentative puis impact accepté. Un contact tactile ne garantit pas une perte de PV. |
| 2 · Frapper une fois, attendre puis recommencer | Conserver le contour et la jauge. Montrer le geste répété sur la vraie zone active. Masquer l’aide à la casse. | Aucun deuxième essai, deuxième essai refusé, portée perdue ou vitre déjà cassée par un autre joueur. Distinguer l’appui bref du maintien. |
| 3 · Laisser la vitre casser puis hésiter | Déplacer le repère à travers la brèche. Montrer le vrai délai d’entrée. Si le rideau est fermé, recalculer la cible. | Droit d’entrée, seuil franchi, expiration du délai et vitrine déjà ouverte au premier contact. Le cas assisté reste à part. |
| 4 · Entrer, passer sous la lampe et ouvrir | Guider vers le couvert. À l’abri, afficher le vrai geste Open. Après l’ouverture, montrer Take si nécessaire. | Lampe bloquante, colis indisponible, maintien interrompu, ouverture finie, objet réellement porté. Le compteur de prises seul ne suffit pas. |

### Choisir une correction selon l’observation

**Peu de joueurs arrivent à portée** — Tester en premier le point de départ, la visibilité de la vitre, le trajet et l’arrivée de nuit. Un plus gros bouton n’aide que les joueurs déjà proches.

**Les tentatives arrivent, les impacts manquent** — Vérifier l’équipement, la zone tactile, les superpositions d’interface et la validation serveur avant de réécrire les textes. Éviter les traces par image et les coordonnées tactiles brutes.

**Les impacts passent, la prise reste basse** — Séparer l’entrée, la lampe et l’ouverture. Faire une correction à la fois. Comparer les résultats à version, temps d’observation et appareil équivalents, avec effectifs visibles.

_Ne modifier ni les statistiques historiques ni l’économie pour ce test. Conserver un seul signal par jalon et résumer les refus par motif. Mesurer aussi la seconde tentative autonome et la fin du tutoriel sans Skip._

## 04 · Où vont les 31 joueurs après la plaque ?


> Un joueur peut quitter la plaque avec quelques dollars, gagner de la Speed et devoir immédiatement faire demi-tour pour encaisser le reste. Testons ce détour avant de conclure que le tapis est trop long.

### Suivre le même objectif du début à la fin

**Dès le premier crédit** — Montrer brièvement la silhouette de la ventouse avec « $X / $110 » si ce prix est confirmé. Les pièces créditées rejoignent la jauge. Montrer NEXT • PLUNGER en rappel discret, sans ajouter une deuxième flèche.

**Pendant l’entraînement** — Monter la Speed à l’écran avec un compteur de temps cumulé. Si le joueur sort du tapis, montrer le temps restant, par exemple « 3 SECONDS LEFT ». Ne rien remettre à zéro. Masquer les offres concurrentes.

**À la descente** — Si le solde suffit, viser immédiatement le magasin d’outils. Sinon, montrer le montant réellement prêt sur la plaque. Quand le cumul en poche et sur la plaque suffit, faire pulser la plaque. Seul le solde encaissé paie la ventouse.

### Les transitions que Claude doit distinguer

| Dernier jalon atteint | Hypothèse à vérifier | Premier essai conseillé |
|---|---|---|
| Plaque, aucun tapis | J’ignore où m’entraîner ou pourquoi. | Chemin visible vers la bande et bénéfice explicite. |
| Tapis commencé | Je descends avant la fin. | Temps restant, progression conservée, essai 5 s contre 10. |
| Tapis terminé | Je n’ai pas assez d’argent ou je ne retrouve pas la plaque. | Montrer le manque exact et la somme disponible. Distinguer « prêt » de « en poche ». |
| Solde suffisant | Je ne trouve pas le comptoir. | Viser le point d’interaction réel. Vérifier la distance et l’enseigne. |
| Boutique ouverte | Carte invisible, fermeture, clic refusé ou achat déjà acquis. | Rendre Buy visible. Vérifier le résultat serveur et la possession de l’outil. |

**Ne pas conclure trop vite** — Dans la capture, 128 des 130 porteurs atteignent SAFE et les 109 poses atteignent le déverrouillage. Garder la fuite et les 5 s d’antivol pour le premier essai. Traiter les risques de perte sans affaiblir d’emblée le vigile.

## 05 · Le premier braquage


> Le débutant doit savoir où aller, quel geste faire et ce que ce geste a changé. Le premier défi est d’obtenir un coup volontaire, puis de le faire répéter.

**Recommandation pour Cantin et Clément** — Tester tout le premier vol au tactile, puis l’achat et la pose. Garder les 7 étapes, l’achat de la ventouse et la pose manuelle. Séparer le test de compréhension du changement de valeur du Legendary.

### Priorités dans l’ordre de réalisation

| Décision | Action et raison | Effort estimé |
|---|---|---|
| 1 · Départ, 1 | Placer le nouveau côté sûr de la ligne SAFE, face à la vitre jouable, poings prêts. Il voit la vitrine à casser. Indice « STEAL ITEMS TO EARN CASH ». | petit |
| 2 · Vitrine, 1–2 | Après le premier coup accepté, afficher KEEP HITTING THE GLASS et répéter le geste près du vrai contrôle. Le novice voit qu’il faut répéter. | petit |
| 3 · Achat, 7 | Afficher ce qui manque et le solde de la plaque, puis cadrer Buy sur la ventouse. Un retour à vide casse le rythme. | petit |
| 4 · Pose, 4 | Montrer d’abord où sélectionner l’objet, puis le sol avec son aperçu. L’anneau seul ne montre pas le premier geste. | moyen |
| 5 · Retour, 4 | À la confirmation SAFE, faire voyager la vignette vers sa vraie case. Le joueur comprend qu’il possède toujours l’objet. | petit |
| 6 · Mesure | Compter le deuxième coup réel, la pose, l’entrée sur tapis et le second vol autonome. L’entonnoir historique ne permet pas de les isoler. | moyen |
| 7 · Cible, 1–3 | Stabiliser le magasin visé et vérifier le droit d’entrer. À 60 studs, une vitre cassée peut être fermée au joueur. | moyen |
| 8 · Brèche, 3 | Dès la casse, déplacer le repère au-delà du seuil avec GO INSIDE et le vrai délai restant. L’action attendue change aussitôt. | petit |

_Estimations de conception au commit 341db1d7, hors création d’assets et validation. Config = valeur ou libellé · petit = quelques heures · moyen = environ un jour · gros = plusieurs jours. Aucun changement appliqué._

## 06 · Enlever les blocages


> Activer les protections et les mesures dès le premier lot DEV. Les réglages de durée se choisissent après observation, une variable à la fois.

| Décision | Action et raison | Effort estimé |
|---|---|---|
| 9 · Exposition, 5 | Une fois l’objet repris, guider vers le présentoir libre puis sa propre plaque. On voit quel objet produit l’argent. | petit |
| 10 · Tapis, 6 | Tester 5 s cumulées au lieu de 10 et montrer le gain réel. Le joueur apprend l’entraînement dès son premier gain. | config |
| 11 · Lampe, 3 | Sous le faisceau, suspendre la cible colis et indiquer un abri accessible. La consigne et la flèche ne se contredisent plus. | moyen |
| 12 · Nuit, 1–4 | Protéger localement la première fuite. Préserver un objet déjà attribué et guider les nouveaux à l’aube. Éviter de retarder le cycle des six joueurs. | moyen à gros |
| 13 · Attente, 5 | Pendant les 5 s d’antivol, montrer le cadenas qui s’ouvre et le futur présentoir. Le joueur sait qu’aucun geste n’est nécessaire. | petit |
| 14 · Visibilité | N’afficher qu’une action principale. Remplacer le grand Done! par une coche discrète afin de libérer l’écran dès que le geste change. | petit |
| 15 · Fin | Proposer immédiatement un second vol à la ventouse. Une action libre vérifie mieux la compréhension que le seul achat. | petit |
| 16 · Récompense | Donner un Legendary débutant identifié et calibré en zone 1. Un cadeau d’une zone avancée peut rendre inutiles les prochains vols. | moyen |
| 17 · Reprise | Résoudre la prochaine action depuis l’état réel après décès ou reconnexion. Un numéro d’étape avancé ne garantit pas la présence du butin. | moyen |
| 18 · Protection | Vérifier ensemble les protections DEV, le retrait de la batte, les offres masquées et l’absence de Skip. Les retours PROD portent sur un autre ensemble de réglages. | petit |

**Ordre de test** — Construire le premier essai sur profil DEV neuf. Traiter les risques de perte ou de blocage avant d’exposer la variante à un joueur public. Toute modification du cycle, de l’économie ou des contrôles reste à valider.

## 07 · De la vitre au premier gain


> Le rapport estime 95 secondes sans chronométrage. La cible de 90 secondes pour un deuxième vol arrive donc avant la fin estimée du tuto actuel.

### Un budget de temps à tester, depuis la prise de contrôle

| Temps cumulé | Résultat visé | Ce qu’on vérifie |
|---|---|---|
| 0–10 s | Premier impact accepté | La bonne vitre se voit. Le joueur sait frapper de nouveau, même sans lire. |
| 10–25 s | Entrée et colis ouvert | Après la casse, la brèche attire le regard. Le maintien éventuel a une fin visible. |
| 25–40 s | Objet porté puis sécurisé | La sortie du magasin et la ligne SAFE sont deux cibles successives. La vignette aboutit dans la barre. |
| 40–60 s | Objet posé puis exposé | Les 5 s de déverrouillage sont incluses. Le joueur voit le revenu par seconde. |
| 60–90 s | Collecte, tapis et ventouse | Une seconde collecte peut être nécessaire. Mesurer le détour au lieu de le supposer gratuit. |
| 90–180 s | Deuxième boucle libre | Viser d’abord une nouvelle tentative autonome. Chronométrer séparément le deuxième retour réussi. |

### Ce que les autres jeux permettent vraiment de conclure

**Steal a Brainrot [2]** — Le guide illustré montre un premier achat précis, un transfert vers la base et la collecte. Pour nous, rendre le trajet objet → présentoir → plaque évident. Le vol PvP peut attendre.

**Grow a Garden [3]** — L’achat de graines mène à une parcelle précise. Une carotte pousse en quelques secondes avec un compte à rebours. Reprendre cette lisibilité sur l’anneau de pose et l’antivol.

**Roblox [1]** — Faire vivre rapidement la boucle, expliquer sa valeur et laisser un prochain objectif. À 30 s, viser un butin que l’on veut sauver. À 60 s, faire voir qu’il produit de l’argent.

**Limite de la comparaison** — Les guides documentent les gestes. Les repères à 30 et 60 s ci-dessus sont des objectifs Steal a Shop. Aucun chrono comparable de comptes neufs n’a été vérifié chez les concurrents. La zone 2 reste un objectif libre.

## 08 · Un coup, puis un autre


> « SMASH! » identifie une cible. Pour enseigner la répétition, faire réagir la vitre à chaque coup accepté et montrer immédiatement le geste suivant.

**Repère visuel** — SMASH THE WINDOW! → KEEP HITTING THE GLASS. Garder la même cible, actualiser la jauge et répéter le geste.

### Consignes de jeu • choisir une seule ligne principale

| État observé | Texte à afficher | Cible et comportement |
|---|---|---|
| Loin, au-delà de 30 studs | GO TO THE MINI MART | Nom réel du magasin. Chevrons vers la face de verre accessible. Si la cible est le kiosque, GO TO THE KIOSK. |
| Près, hors portée | GET CLOSER TO THE GLASS | Repère au sol devant la vitre. Ne pas demander une frappe que le serveur refuserait. |
| À portée, avant impact | SMASH THE WINDOW! | Contour sur la vitre uniquement. Afficher le geste réel. Si les poings ne sont pas équipés, SELECT YOUR FISTS et surligner la case. |
| Après le premier impact | KEEP HITTING THE GLASS | Main ou souris en boucle, PV réels, fissure et impact bref. Aucun Done! entre le premier et le deuxième coup. |
| Casse confirmée | GO INSIDE | La main s’efface. Chevrons dans le passage et vrai temps d’entrée restant. Aucun voile pendant le déplacement. |

**Après 1,5 s sans deuxième coup** — Montrer deux gestes espacés. Après 4 s, ajouter TAP AGAIN ou CLICK AGAIN près de la zone réellement active. Si le joueur recule, GET CLOSER reprend la priorité.

**Si la vitre est déjà ouverte** — Faire entrer immédiatement si c’est possible. Enregistrer « entrée assistée » et remontrer le geste en contexte à la prochaine vitre intacte. Aucune répétition fictive.

_Schéma tactile indicatif. Les 15 PV de base ne garantissent pas 15 gestes. La régénération, les coups des autres et les coups refusés modifient le total. Afficher l’état serveur de la vitre. Vérifier qu’un débutant lent peut effectivement finir._

## 09 · De la brèche au butin


> Une fois à l’intérieur, retirer le compte à rebours. Le novice peut prendre son temps. Le danger et le geste à faire doivent rester distincts.

| Situation | Texte principal | Guidage et validation |
|---|---|---|
| Délai expiré | FIND AN OPEN STORE | Viser une entrée encore autorisée ou une vitre attaquable. Si aucune cible n’existe, afficher WAIT FOR THE WINDOW avec la reconstruction réelle. |
| Entré, hors lampe | GO TO THE BOX | Un seul colis fermé, atteignable et disponible. Conserver la cible tant qu’elle reste valide et que le joueur ne change pas de choix. |
| Dans la lampe | GET OUT OF THE LIGHT | Interrompre le guidage du colis. Viser un couvert validé hors faisceau. Sans abri fiable, montrer la limite à franchir, sans flèche trompeuse. |
| Sur le bon côté du rayon | OPEN THE BOX | Si maintien, HOLD TO OPEN + anneau autour du bouton. S’il relâche, KEEP HOLDING UNTIL FULL. Respecter l’invite réelle [5]. |
| Ouverture engagée | OPENING… | Cacher les gestes et les notifications. Présenter l’objet dégagé de la fumée. Aucun clic ne semble nécessaire pour augmenter la Luck. |
| Objet sorti et réservé | TAKE YOUR ITEM | Encadrer l’objet et l’invite Take. Si le portage est automatique dans la version testée, sauter cet indice. |
| Portage confirmé | RUN TO SAFETY! | Viser d’abord la sortie praticable, puis l’arche SAFE. Si le vigile poursuit vraiment ce joueur, signe ! et bord discret modulé par la distance. |

### Le premier Legendary doit rester mémorable

**La récompense** — Afficher LEGENDARY, son nom court, puis le vrai revenu prévu « $X/s » et DISPLAY IT TO EARN. Ne pas annoncer un revenu déjà encaissé. Garder la silhouette et le revenu visibles ensemble.

**La lisibilité** — Viser 2 à 3 s pour l’ouverture d’essai, sans feinte au premier colis. Repousser la fumée à la périphérie. Un bref bruit de déverrouillage suffit. Ne pas présenter un tirage garanti comme une cote aléatoire.

**À trancher dans le code** — Vérifier les déclencheurs de poursuite malgré la jauge neutralisée. Si aucun ne part, garder l’instruction de fuite sans alarme mensongère. Sous la lampe, retirer le blocage visuel dès que l’ouverture est permise.

## 10 · L’objet doit rester reconnaissable


> À la ligne SAFE, le nouveau voit son trésor disparaître. Son icône, sa couleur et son nom court doivent rester les mêmes jusqu’à l’encaissement.

**Repère visuel** — SELECT YOUR ITEM → PLACE IT ON THE FLOOR. De la case sélectionnée à l’anneau, garder la même miniature.

| État observé | Texte principal | Seule cible active |
|---|---|---|
| Dépôt serveur confirmé | ITEM SECURED | Son bref unique et vignette vers la case réelle. Si l’objet est dans le sac, viser Inventory. Si le rangement échoue, garder le butin et proposer une reprise. |
| Hors de sa boutique | GO TO YOUR SHOP | Enseigne locale YOUR SHOP et chemin par la porte du joueur. Conserver le rappel de l’icône, sans inviter à poser dehors. |
| Objet dans la barre | SELECT YOUR ITEM | Encadrer sa case actuelle. Touche de la case sur PC, appui sur la case au tactile, sélection réelle sur manette. |
| Objet dans le sac | OPEN YOUR INVENTORY | Une fois ouvert, SELECT YOUR ITEM puis CHOOSE PLACE si cette action existe pour l’objet verrouillé. |
| Mode pose confirmé | PLACE IT ON THE FLOOR | Silhouette sur l’anneau, puis repère du geste. Seule la pose serveur valide compte. Toute autre position valide de la boutique doit être acceptée. |
| Zone de pose invalide | TRY THE GOLD RING | Montrer l’emplacement libre le plus proche. Accepter une autre pose autorisée. Garder le mode pose si le serveur le permet. |

**Aide après 4 s** — Montrer deux gestes successifs en démonstration, d’abord sur la bonne case puis sur l’anneau. N’afficher la seconde action interactive qu’une fois la première accomplie. Le joueur pose lui-même.

_Schémas d’intention pour Clément. Les positions et les chiffres sont illustratifs. Respecter l’interface et les contrôles réellement actifs. Aucun déplacement de la caméra après la prise de contrôle._

## 11 · Faire comprendre le premier dollar


> La plaque verte sert à récupérer l’argent produit. Le tapis augmente la vitesse. La ventouse permet de casser la prochaine vitrine plus vite. Chaque bénéfice doit être visible au moment utile.

| Condition | Texte principal | Détail ou effet |
|---|---|---|
| Objet posé | UNLOCKING… | Cadenas et secondes restantes sur l’objet. Montrer le futur socle en fond discret. Attendre la confirmation de déverrouillage. |
| Objet libre au sol | TAKE YOUR ITEM | Cadenas qui s’ouvre, geste sur Take. Si l’objet est libre dans le sac, guider vers la commande qui le remet en main. Éviter la boucle de pose. |
| Objet en main | DISPLAY YOUR ITEM | Un seul socle libre, silhouette de l’objet et invite Display. Quand il est exposé, un montant réel apparaît sur la plaque associée. |
| Plaque créditée | STEP ON THE GREEN PAD | Icône de pas et « $X READY ». À l’encaissement, le montant rejoint le portefeuille. Si la plaque est vide, montrer EARNING CASH et le premier crédit. |
| Tapis à rejoindre | STEP ON THE TREADMILL | Pas sur la bande, sans bouton d’interaction. Indice « SPEED HELPS YOU ESCAPE ». |
| Sur la bande | STAY ON THE TREADMILL | Durée cumulée et gain réel de Speed. Si le joueur descend, GET BACK ON THE TREADMILL. Conserver les secondes déjà acquises. |
| Argent insuffisant | COLLECT MORE CASH | Afficher solde / prix réel. Si la plaque est vide, montrer l’argent qui s’accumule. Si rien n’est exposé, reprendre le guidage de récupération. |
| Assez d’argent | GO TO THE TOOL SHOP | Indiquer le comptoir réel en reprenant le nom de l’enseigne. À portée, OPEN THE SHOP avec l’invite native. |
| Boutique ouverte | BUY THE PLUNGER | Amener la carte à l’écran, garder Buy et son prix visibles. Si fermeture prématurée, guider vers le comptoir. Valider sur possession réelle. |

**À tester avant de réduire le tapis** — Avec 0 $ et un prix de 110 $, il faut en théorie 22 $/s pendant 5 s pour produire 110 $. Ce calcul suppose 5 s créditées sans délai ni dépense. Vérifier les arrondis, le second passage sur plaque et le temps de trajet réel.

_Si une autre arme admissible est déjà possédée, respecter la règle existante. Si l’encaissement automatique est actif, reconnaître le crédit réel et enseigner la plaque sans y bloquer le joueur._

## 12 · Une cible, un geste, un résultat


> Conserver l’identité de Steal a Shop. La priorité se lit à la forme, au mouvement et au texte, y compris sans son ou en niveaux de gris.

### Hiérarchie de l’écran

**Objectif court** — Un verbe et une cible, en anglais, six mots maximum. Essayer une ligne centrée au-dessus de la barre d’objets dans la zone sûre, avec repli si une interface occupe la place. Éviter un bandeau opaque sur la trajectoire.

**Repère de déplacement** — Chevrons vers le prochain passage et balise de destination. Si la cible sort du champ, indicateur de bord. Au contact, remplacer la flèche par le geste. Ne jamais laisser un intervalle vide à 6 studs.

**Cible interactive** — Quatre coins dorés autour de l’élément atteignable. Si la vitre remplit l’écran, utiliser son contour et sa jauge. Réserver le voile à la sélection dans un menu fixe. Aucun voile sur la ligne SAFE ni par-dessus l’obscurité du magasin.

**État confirmé** — Brève coche sur la cible, effet de réponse et prochain objectif immédiat. Un cercle pour attendre, une main répétée pour frapper, des pas pour marcher. Le pointeur de démonstration laisse passer les entrées.

### Variantes de geste selon l’entrée utilisée

| Geste | Souris et clavier | Tactile | Manette |
|---|---|---|---|
| Frapper en série | CLICK REPEATEDLY | TAP REPEATEDLY | PRESS [bouton] REPEATEDLY |
| Ouvrir si maintien | HOLD [touche] | HOLD OPEN | HOLD [bouton] |
| Prendre ou exposer | [touche] + action | Invite Take / Display | [bouton] + action |
| Choisir puis poser | PRESS [case] puis CLICK THE FLOOR | TAP YOUR ITEM puis TAP THE FLOOR | Sélection puis confirmation réelles |

**Sur téléphone [4]** — Vérifier les commandes avec les deux pouces. Réserver les zones du joystick et du saut. Tester une cible de 48 px comme point de départ. Si toucher la vitre ne fonctionne pas, ne pas dessiner une main dessus avant d’avoir une vraie commande reliée au même coup.

**Son et effets** — Impact court par coup accepté, verre à la casse, clic de serrure, pièce à l’encaissement. Limiter les doublons. Remplacer les pulsations par un contour fixe si les mouvements sont réduits.

_Les valeurs entre crochets représentent des glyphes à récupérer du jeu. Adapter à la dernière entrée. Ne jamais afficher un bouton supposé. Tester le plus petit écran disponible, l’encoche et les textes longs._

## 13 · Protéger la première victoire


> Le risque majeur de la nuit est de reprendre au joueur un butin qu’il a déjà vu sortir. Ma recommandation privilégie une exception locale, à valider avant développement.

### Quatre arbitrages pour Cantin

**1 · Nuit** — Éviter le report global de 180 s. Garder la fermeture commune. Pendant l’alerte, guider un porteur vers SAFE. Si la nuit le rattrape, proposer de le rapatrier avec son premier objet déjà acquis, via la transaction normale et une seule fois.

**2 · Réapparition** — Étapes 1 à 3 du côté sûr, face à une vitrine accessible. Dès qu’un objet sécurisé ou un état de boutique existe, réapparaître chez soi. En 4, résoudre d’abord le portage perdu ou conservé puis choisir le point d’apparition.

**3 · Après l’achat** — Finir sur BREAK WINDOWS FASTER puis STEAL ANOTHER ITEM. La ventouse est surlignée, une nouvelle cible est suggérée sans obligation. Cadeau du jour accessible en discret. Reporter la batte au premier équipement et la défense au premier besoin.

**4 · Mesure** — Valider en DEV, puis activer l’analytique approuvée sur une version PROD identifiée. Vérifier ce qui est réellement publié et les valeurs effectives des interrupteurs avant toute comparaison.

### Cas qui demandent un chemin de secours

| Cas | Décision proposée |
|---|---|
| Nuit sans objet | Afficher STREET OPENS IN [temps] selon le serveur. Montrer le Mini Mart à travers la fermeture si visible. À l’aube, réévaluer la cible. Mesurer l’attente réelle, potentiellement 120 s. |
| Nuit pendant l’ouverture | Si le serveur a attribué et réservé l’objet, terminer une seule transition de récupération. Sinon, annuler sans consommer le droit au premier cadeau. Ne jamais créer une copie depuis le client. |
| Serveur à six joueurs | Si les deux vitrines sont inaccessibles ou le stock épuisé, ne viser aucune porte condamnée. Mesurer les blocages. Si fréquents, étudier une entrée ou un stock d’initiation isolé avant généralisation. |
| Objet perdu ou sac plein | Rechercher l’instance avant de redonner quoi que ce soit. Prévoir une place garantie ou une réservation récupérable. Si plus aucun objet n’existe, proposer un nouveau vol guidé sans double récompense. |

_Un raccourci de nuit ne peut s’appliquer qu’à un premier objet de tuto identifié, sans duplication, ni extension au PvP. À défaut de garantie technique, tester cette règle séparément en DEV._

## 14 · Un guide qui suit l’état réel


> Conserver les identifiants persistés 1 à 14 et les dix événements historiques. Les consignes intermédiaires sont calculées à partir de la situation présente.

### Répartition proposée, à confirmer au commit de travail

**TutorialService et services métier** — Vérifier les événements réellement acceptés, la cible, le propriétaire et l’identifiant du butin. Relire le statut d’entrée du magasin, le contenu du sac et la possession de l’outil. Un minuteur déclenche seulement une aide visuelle, hors mécaniques de jeu existantes.

**TutorialController et TutorialGuideController** — Construire une consigne unique avec action, cible, geste, état de blocage et progression. Texte, cadre et flèche lisent cette même consigne. Annuler les anciens repères et sons dès que l’état change.

**TutorialArrows et configuration** — Prévoir des points de passage à la brèche, au seuil du magasin et à la porte de la boutique. Conserver la cible pendant l’approche. La remplacer si elle devient invalide ou si le serveur confirme une autre action légitime.

### Quatre protections contre les régressions

| Point de contrôle | Condition de validation |
|---|---|
| Premier coup | Comparer le premier coup « plausible » au premier impact accepté. Mesurer prise de contrôle, vue de la vitre, portée, tentative, refus et premier impact, en séparant attente nocturne et entrée assistée. Préserver le suivi des anciennes étapes. |
| Aide graduée | Réarmer après progrès réel. Après deux erreurs identiques ou 4 s d’inaction près de la cible, démontrer le geste. Après 8 s, revalider la cible et l’invite. Suspendre cette aide pendant chargement, animation, nuit ou attente imposée. |
| Reprise | Recalculer depuis l’objet au sol, en main, au sac, exposé, déjà encaissé ou absent. Sauvegarder la progression sans distribuer de nouveau butin. Vérifier les anciens profils aux étapes sautées et la clôture automatique du tutoriel. |
| Priorité | D’abord la sécurité et la validité de l’action, puis la cible, puis le rappel. Une action confirmée efface les indices périmés. Une ouverture engagée masque les gestes jusqu’à restitution du contrôle. |

**Ne pas figer la seconde boucle** — Reprendre les aides seulement si le joueur les demande ou s’il n’a jamais eu l’occasion d’apprendre le geste. La progression vers Pirate Port doit refléter les vrais prérequis. Une arche libre ne prouve pas qu’un braquage est possible.

## 15 · Vérifier l’apprentissage réel


> Un bon indicateur de compréhension est le nombre de nouveaux qui repartent, cassent une vitre et sécurisent un deuxième objet de leur propre initiative.

### Legendary de départ • arbitrage économique

**Conserver la décision artistique** — Séparer rareté et revenu de départ. Utiliser une variante reconnaissable de zone 1 avec revenu annoncé exact. Vérifier le traitement des cadeaux, de l’index, de la revente, du vol, des doublons et de la zone de référence.

**Calibrer avant le passage public** — Comparer l’actuel et plusieurs valeurs avec les mêmes parties simulées, sans achat Robux. Mesurer le temps avant 110 $, le temps du premier braquage réussi en zone 2, la part des prochains vols qui améliorent le revenu et les temps des profils les plus lents. Vérifier si le gain permet de sauter le tapis ou des achats.

### Mesures proposées • conserver l’entonnoir historique

| Signal | Définition exploitable |
|---|---|
| Deuxième coup | Parmi les novices ayant frappé une vitre encore debout après l’impact, part donnant un deuxième coup accepté sur la même vitre sous 3 s. Isoler les casses par autrui, les pertes de cible et les entrées déjà ouvertes. |
| Passage SAFE → sol | Parmi les premiers rangements confirmés, part avec une pose valide en 15 s. Distinguer barre, sac, sélection et placement refusé. Suivre séparément le temps de retour à la boutique. |
| Sol → présentoir | Depuis le déverrouillage effectif, part exposée sous 10 s. Distinguer Take et Display. Les 5 s obligatoires sont mesurées à part. |
| Tapis et achat | Entrées, premières secondes créditées, sorties avant la fin, retours, achat confirmé et temps de collecte supplémentaire. Comparer 5 et 10 s à revenu identique. |
| Autonomie | Parmi les profils neufs ayant pris le contrôle, part sécurisant un deuxième butin distinct en 5 min, hors aide forcée et rapatriement de nuit. Montrer aussi ce taux parmi les seuls finissants. |

**Collecte [6, 7]** — Choisir des jalons réels, par exemple TutoAction (action, variante, parcours) et TutoDelay (secondes, mêmes champs). Suivre séparément Skip et reprise. Aucun envoi par image. Prévoir des tranches de durée pour les distributions. Éviter de déduire une médiane d’une moyenne.

_L’entonnoir Roblox peut compter les étapes intermédiaires sautées comme acquises. Distinguer événements directs et jalons imputés. Afficher les effectifs et les départs. Comparer uniquement des cohortes à temps d’observation égal._

## 16 · Le test décisif se fait sans coach


> Inviter le joueur à essayer le jeu avec une seule phrase. « Joue comme si tu venais de trouver ce jeu sur Roblox. » Observer ses gestes avant de lui demander ce qu’il a compris.

### Premier essai • qualitatif, sans promesse statistique

**Cantin** — Sur profil DEV neuf, faire un essai à froid puis provoquer les cas difficiles. Pour juger la clarté, observer aussi cinq novices si possible, dont au moins trois au tactile. Conserver les essais interrompus. Ne pas souffler la réponse.

**Clément** — Vérifier la lisibilité à taille réelle, le chemin vu des différentes boutiques et le rendu sans son. Observer où le joueur regarde lors du premier coup, du rangement et de la seconde collecte.

**Questions après l’essai** — « Comment es-tu entré ? Où est passé l’objet en rentrant ? Qu’est-ce qui donne de l’argent ? À quoi servent le tapis et la ventouse ? Que ferais-tu maintenant ? »

### Tests de rupture à faire avant la publication

| Parcours | Résultat requis |
|---|---|
| Un seul coup puis arrêt | L’aide revient sans intervention. Le second impact fait progresser la vitre. Essayer aussi une cadence lente et un clic maintenu. |
| Un autre joueur casse | Le novice entre si autorisé. Une entrée fermée à 10 s ne déclenche jamais une consigne impossible. Tester aussi le Kiosque. |
| Lampe puis abri | Aucun indicateur d’ouverture si la lampe bloque. Une fois hors lampe, l’action utile réapparaît sans attente trompeuse. |
| Changement de contrôle | L’invite suit le clavier, le tactile ou la manette. Les boutons saut et mouvement restent libres. Essayer un téléphone étroit et une tablette. |
| Reconnexion et nuit | Tester avant le ramassage, pendant le portage, au rangement, pendant l’antivol et après exposition. Un seul objet à chaque étape, progression récupérable. |
| Achat et sortie | Fermer la boutique avant Buy, revenir, tester un solde insuffisant et un outil déjà possédé. Sortir du tuto sans doublon ni écran parasite. |

**Critère de décision proposé** — Un blocage sans issue ou un objet perdu par le guide interdit de valider le lot. Si deux novices bloquent au même geste, le retravailler avant d’ajouter des consignes ailleurs. Un petit panel sert à trouver les défauts, pas à annoncer un taux de rétention.

## 17 · Le premier lot à confier à Claude


> Référence de travail • rapport fourni sur le DEV, commit 341db1d7. Les comportements réels de la version publiée et les durées restent à confirmer. Les propositions de ce document sont à tester.

### Message prêt à transmettre

**Mission** — Relis le code actuel et compare-le au rapport. En DEV, prépare une première variante qui rend la frappe répétée, l’entrée, la pose et le premier achat compréhensibles sur téléphone et PC. Conserve les sept étapes, les identifiants, la validation serveur, le geste manuel de pose, l’achat de la ventouse et l’absence de Skip.

**Premier lot** — Traite les priorités 1 à 8 et teste tout le parcours mobile jusqu’à la prise du butin (pages 2 et 3). Instrumente aussi tout le passage entre encaissement et achat. Distingue coups tentés et acceptés, entrée assistée et casse personnelle. Compare les mêmes profils avant et après. Prépare les variantes de nuit, du Legendary et du tapis séparément pour arbitrage.

**Livraison** — Fournis à Clément les cibles et états nécessaires, ajoute des tests de régression et prépare un Play court pour Cantin. Signale les écarts entre le code et cette proposition. Aucun changement de PROD, d’achat réel ou de données de joueurs.

### Questions à résoudre par lecture du code avant implémentation

- Sur écran tactile, quel geste produit un impact accepté ? Quel est le résultat d’un appui maintenu ? Quelles touches et durées effectives commandent chaque invite, sur chaque appareil ?

- Quelle condition de détection peut encore déclencher la poursuite en tutoriel ? Quelle fonction serveur détermine si l’entrée est valide et où se trouve un butin réservé à l’arrivée de la nuit ?

- Quelle commande remet un objet déverrouillé du sac en main ? Que se passe-t-il si la barre, le sac ou les présentoirs sont pleins ? Quel revenu le futur Legendary donne-t-il réellement sur profil neuf ?

### Sources à consulter • liens actifs

- [1 · Roblox Creator Hub · Onboarding](https://create.roblox.com/docs/production/game-design/onboarding)

- [2 · All Things How · Steal a Brainrot, premier achat et collecte](https://allthings.how/how-the-money-loop-works-in-steal-a-brainrot-belt-base-and-tool-shop/)

- [3 · All Things How · Grow a Garden, première plantation](https://allthings.how/how-to-play-grow-a-garden-beginners/)

- [4 · Roblox Creator Hub · Commandes et zones réservées](https://create.roblox.com/docs/ui/position-and-size)

- [5 · Roblox Creator Hub · ProximityPrompt](https://create.roblox.com/docs/reference/engine/classes/ProximityPrompt)

- [6 · Roblox Creator Hub · Étapes sautées et répétées](https://create.roblox.com/docs/production/analytics/funnel-events)

- [7 · Roblox Creator Hub · Événements personnalisés](https://create.roblox.com/docs/production/analytics/custom-events)

_Sans Play ni vidéo, la taille réelle, le cadrage, le ressenti et les causes des départs restent inconnus. Mesurer d’abord le premier vol, le trajet de la plaque à l’achat et la pose. Confirmer les filtres des deux captures._
