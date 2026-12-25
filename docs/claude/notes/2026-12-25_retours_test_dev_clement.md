# Retours de Clément, partie dans le DEV avec Cantin (25/12, vers 1 h 30)

Dicté par Clément en jouant. « Lu dans le code » = vérifié sur `main` (`b9c06f52`), pas rejoué. Les valeurs sont à choisir par Cantin dans `Config`.
Contents : « le shop est vraiment cool », l'animation du camion « est good », l'Index reste comme il est, la musique du 1 contre 1 ne change pas.

## A. À corriger d'abord (règles et bugs)
1. **WANTED barré trop tôt.** Un voleur sorti avec l'objet a été montré comme éliminé. Règle de Clément : **barré seulement quand il est frappé par la batte**. Lu dans le code : `WantedController` met la croix dès que l'intrus sort. Il reste à dire ce que devient sa carte s'il sort avec l'objet (proposition : elle disparaît sans croix, REVENGE prend le relais).
2. **Batte trop lente pour le frappeur** : « un temps de latence énorme » entre le clic et le coup. Il faut que le coup parte tout de suite.
3. **Home run** : le joueur frappé est sorti de la vitre pour être frappé, « trop bizarre ». La scène doit partir de l'endroit réel du coup. Elle se joue **seulement pour le dernier voleur**, et **aussi hors de la boutique**.
4. **Ouvriers** : la réparation ne commence que quand la boutique est vidée de tous les voleurs.
5. **Boutique braquée : un seul affichage.** Garder « YOUR SHOP IS BEING ROBBED », avec la liste des voleurs dessous ; ne plus montrer WANTED en même temps. Avec « You have 3 seconds… » en plus, on ne voit plus le jeu. Écran en refonte chez nous.
6. **Achat dans le shop sans confirmation** : il a acheté un objet et n'a vu aucun écran. Il en faut un pour **tout** ce qui s'achète, Exclusive Crate comprise. La carte PURCHASED existe (L-999, `PurchasedCardController`) : pourquoi ne s'est-elle pas montrée ?
7. **Upgrades** : on ne peut pas faire défiler jusqu'aux défenses. **Retirer Traps**, ils n'existent plus.
8. **Trails** : la barre horizontale est bloquée, on ne voit ni le dernier ni les icônes.
9. **ODDS de la caisse exclusive** : la boutique défile derrière le panneau. À bloquer.

## B. Événements admin
10. **Les petites icônes de boost en bas à droite** (Luck ×2…) disparaissent pendant un événement : elles doivent rester, même avec le panneau du haut.
11. **Disco** : la boule **se promène d'une zone à l'autre** et lâche des caisses au hasard ; plus la zone est loin, plus c'est **rare**. Aujourd'hui il suffit d'aller dans la dernière zone pour y recevoir sa caisse (lu dans le code : elle tombe dans la rue où est le joueur).
12. **Météorites** : elles tombent un peu partout ; plus la zone est loin, plus elles sont **dures à casser**. Barre de PV au-dessus de celle qui est tombée (dessin chez nous).
13. **Début de chaque admin abuse** : tremblement de l'écran et vraie annonce. Dessin chez nous.
14. **Bandeau d'entrée de zone** : il cache les affichages d'événement. Ils doivent rester lisibles pendant qu'on change de zone.
15. **Une musique par événement**, avec un fondu depuis la musique de fond et retour. Morceaux chez nous ; il faut un nom de son par thème dans `Assets/Music`.
16. **Fortune Vault** : apparu pendant un Speed Storm, aucune animation vue. Scène chez nous.

23. **Transitions entre bandeaux** : de la zone 5 à la zone 6, le nouveau remplace l'ancien d'un coup. Clément veut **l'ancien qui monte pendant que l'autre descend**, et la même règle pour tous les bandeaux du haut. Durées, courbes et film chez nous, bientôt.

## C. Réglages et contenu
17. **Tapis** : les nouveaux viennent **après** le dernier tapis de la PROD, pour que ceux qui l'ont déjà en aient d'autres à acheter.
18. **Exclusive Shop** : revoir ce que rapportent les objets, et **montrer le $/s** de chaque objet, sans survol. Au survol, petite animation. Aujourd'hui on ne voit que le pourcentage.
19. **Panneaux au-dessus des magasins du couloir** : ils cachent les façades. Les montrer **seulement de près**, au-dessus de la barre de PV, avec la force nécessaire, en rouge si le joueur n'en a pas assez. Plus rien de loin.
20. **Passants** : encore les anciens dans les zones 7 à 12. Modèles chez nous.
21. **Japon** : aucun pétale ne tombe. À voir ensemble : modèle à poser chez nous, ou moment `ZoneLife` à brancher.
22. **Fin du 1 contre 1** : un bandeau dit qui a gagné et qui a perdu. Dessin chez nous.

## D. Chez nous, rien à coder pour l'instant
Écran de chargement, taille du bandeau de zone et « Guards asleep » sur ordinateur, bouton WATCH AD, barre d'outils remontée, boutons du haut à droite réduits de 15 %, croix de REVENGE plus grosse, panneau admin à vérifier, sons.
