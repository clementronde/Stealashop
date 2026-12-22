# Zone 7 : les cinq choix de Cantin

Chiffres du simulateur `sim-v1` (étude `zones712-2212`, joueur moyen sans Robux, 101 parties) et de `Config`. Rien n'est changé en jeu : la zone 7 reste éteinte.

**Choix 1 réglé par Cantin le 22/12 au soir** : pas de ×3 de Speed, seulement la prime fixe par rareté. Le reste attend.

| Choix | Je recommande | Si tu ne dis rien |
| --- | --- | --- |
| 1. ×3 gagné avec un objet volé par un autre | L'accepter | C'est ce que fait le code |
| 2. Le pack à 399 R$ passe le panneau | L'accepter | C'est ce que fait le code |
| 3. Récompense de l'Index | De l'argent : 6 Qa au lieu de Void | Void, que tout le monde a déjà |
| 4. Cartes Speed de la boutique | Le gamepass seul (×4) | C'est ce que fait le code |
| 5. Japan et Sakura | Les garder | Les noms du code |

**1. ×3 de Speed à vie en ramenant l'objet d'un autre : l'accepter.**
Raison : c'est la règle que tu as choisie le 22/12 pour la prime de première rareté, « la personne qui ramène l'objet ».
En jeu : un débutant à qui on offre le ×3 dès le départ arrive en zone 4 à 1 h 02 au lieu de 1 h 41, en zone 6 à 15 h 46 au lieu de 19 h 31, en zone 7 à 18 h 35 au lieu de 23 h 11. L'objet offert compte déjà bien plus : le moins cher de la zone 6 rapporte 62,5 M$/s, contre 30 $/s pour un objet de zone 2. Pour l'empêcher, il faudrait noter qui a ouvert le colis, et voler l'objet d'un rival ne donnerait plus le ×3.

**2. Pack de Speed à 399 R$ : l'accepter.**
Raison : la Speed n'est qu'une des deux serrures, il reste la vitrine et son Magma Hammer à 90 Qa.
En jeu : après un braquage de la zone 6, le pack donne 217 T (tapis 25, trail ×25) pour un panneau à 120 T. Avec le panneau déjà passé, l'étape dure encore 1 h 56 au lieu de 3 h 40 : le pack fait gagner environ 1 h 45, pas la zone. Le même pack passe déjà le panneau de la zone 6 aujourd'hui (72 T pour 30 T).

**3. Récompense de l'Index : 6 Qa d'argent au lieu de la traînée Void.**
Raison : dans les 101 parties, le joueur possède déjà Void ×25, et aussi Sakura ×40, avant son premier braquage de la zone 7 ; les donner ne donne rien.
En jeu : l'Index se complète en 37 braquages environ (de 23 à 64), le joueur touche 6 Qa, soit environ 4 minutes de revenu à l'arrivée en zone 7. La zone 5 fait déjà pareil (330 T, 10 minutes de revenu). Une ligne à changer dans `Config/Index`, sans code neuf (l'aura Royal, payée en argent depuis le retrait des auras). Quand la zone 8 sortira, on pourra mettre sa traînée ×64 à la place ; ceux qui auront déjà réclamé garderont l'argent.

**4. Cartes Speed de la boutique : le gamepass seul, « ×4 → ×8 ».**
Raison : la carte doit dire ce que l'on achète ; le ×3 de la zone 6 est déjà au joueur et ne vient pas des Robux.
En jeu : la pastille du HUD montre le total (×12 avec le ×4 et la zone 6, ×36 avec la zone 7), la carte montre l'achat. Dans les deux cas, l'achat double le gain.

**5. Noms Japan et Sakura : les garder.**
Raison : deux mots courts, compris partout, et Sakura va avec les cerisiers de la map et la couleur rose du trail.
En jeu : « Japan » sur le bandeau et dans l'Index, « Sakura » pour le trail ×40 à 20 Qa. Un nom affiché se change ensuite sans risque ; l'identifiant `Sakura`, lui, entre dans les sauvegardes dès le premier achat.
