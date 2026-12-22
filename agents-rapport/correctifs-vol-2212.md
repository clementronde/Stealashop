# Correctifs du vol (lot correctifs-vol, 22/12)

Base d46fdecb, code final ae402eb5. Statut : `Codé`, `Vérifié auto`. Interrupteur unique `HeistFixes2212` / `HeistFixes2212Dev` = true / true (correction de bug), lu à chaque appel. Coupé = comportement d'avant, prouvé par la passe `off`.

## Ce que le joueur verra

- **Camion, fourgon, Fortune Tower** : un colis qu'il commence à ouvrir juste avant la fin s'ouvre jusqu'au bout et il peut prendre l'objet. Les autres caisses partent à l'heure, comme avant.
- **Attrapé et l'objet repris par le vigile** : s'il retombe en zone safe, l'objet n'est plus rangé chez lui et l'écran d'arrivée réussie ne s'affiche plus.
- **Sorti d'un magasin avant la fin du chrono** : ses coups sur la vitrine suivante ont de nouveau leur son et leurs fissures.

Aucune valeur de jeu nouvelle, aucune valeur changée.

## Lignes à poser par le chef

1. `src/shared/Config/LiveFeatures.luau`, fin de la table `Hot` : `HeistFixes2212 = true, -- 22/12 : StoreHeistService, UnboxService, Heist/HeistStores, à chaque appel` puis `HeistFixes2212Dev = true,`. Sans elles, un changement à distance ne prend qu'au prochain serveur.
2. `run-all-bancs.finale.sh`, tableau `BANCS` : `"correctifsvol:$REPO/tools/ironix/bancs/correctifsvol-banc/run.sh:$REPO"`.

## Bug par bug

Même scénario avant et après, vrai code, attentes en littéraux (`tools/ironix/bancs/correctifsvol-banc/`).

| Bug | Avant (base d46fdecb) | Correctif | Mutant |
| --- | --- | --- | --- |
| B1 | reproduit : ouverture 1 s avant la fin, caisse retirée, objet jamais sorti ; objet déjà sorti et prise en cours : perdue ; pareil avec la vraie Fortune Tower | `StoreHeistService._EndEventStore` (`StoreHeistService.luau:5349`) | attente retirée : attrapé ; plafond retiré : attrapé |
| B2 | reproduit : objet rangé, `ItemSecured` envoyé pendant la capture (sans coup, avec coup, renvoi de nuit à 2,0 s) | `UnboxService._LostToGuard` (`UnboxService.luau:1449`), lu par `stowArrivals` (`:1462`) ; il lit l'attribut posé par `CatchPickUp.luau:194` | attrapé |
| B3 | reproduit : le serveur compte le coup sur B, le client le juge « OneHeist » donc muet | `HeistStores.Ids` lit `HeistStores.IsOut` (`HeistStores.luau:39-42`), branché par `StoreHeistService.luau:5038` | attrapé |
| C3 | reproduit avec une panne provoquée : 2 exemplaires (tête et rayon) | `StoreHeistService.UndoCarry` (`StoreHeistService.luau:940`, appels `:3109` et `:3917`) | attrapé |

**Le rapport de départ se trompe sur la cause de B1.** Un rayon d'événement ne passe ni par le crochetage ni par la cinématique (`singleBoxReveal` rend faux pour lui, `StoreHeistService.luau:3648`) : il garde l'ouverture d'avant, rabats 0,6 s et montée de 2 s au plus, puis l'objet est posé, réservé 5 s, et se prend avec E. La fenêtre exposée est donc les 7 à 8 dernières secondes, pas 20 à 35.

**Règle B1.** À l'heure : caisses fermées et objets libres retirés tout de suite, donc plus aucune ouverture neuve. Restent la caisse en cours d'ouverture, puis l'objet réservé à son ouvreur (une prise commencée pendant la réserve finit). Bornes : ouvreur parti du serveur, retrait au pas suivant ; mort ou objet jamais pris, fin des 5 s ; ouverture bloquée, plafond (montée + réserve + maintien le plus long + 1 s). La nuit retire toujours tout, tout de suite. La fin du coffre et le reste de l'événement ne bougent pas.

## Les trois erreurs « à confirmer »

- **C3, protégée** : aucun déclencheur trouvé, mais la duplication est prouvée par le banc si `StartCarry` plante après avoir inscrit le portage. Le portage est défait avant de reposer l'objet, aux deux endroits (rayon et fin de cinématique).
- **C2, laissée** (`CarryService.PickUpDrop`, `CarryService.luau:1308`, hors de mes fichiers). Lecture seule, pas de banc : si `StartCarry` plante, le modèle reste au sol sans être ramassable, ou reste en fantôme à côté de l'objet porté ; pas de second exemplaire utilisable, l'objet n'étant plus dans `drops`. Aucun déclencheur trouvé.
- **C4, laissée** (`PvPService.luau`, dépôt vers `:1775`, hors de mes fichiers). Lecture seule, pas de banc : entre le retrait chez la victime et l'écriture chez le voleur, il n'y a que `TakeHeld` (ou `TakeFloorItem`), une lecture du catalogue et `Mutations.Sanitize` ; je n'y ai trouvé aucune erreur atteignable. Risque de perte, pas de duplication.

C1 est une règle à trancher par Cantin, pas touchée.

## Vérifié automatiquement

- **Banc neuf** (code final) : 134 vérifications, 0 échec ; passes `on` et `off` vertes, 5 mutants sur 5 attrapés. Sur la base, avant correctif, la passe `on` avait 34 échecs et la passe `off` 0.
- **Typecheck** : 28 / 1 avant et après, aucune différence.
- **29 bancs voisins** lancés sur 8a92631e : 19 verts, 10 rouges. Les 10 ont été relancés sur la base d46fdecb :
  - 9 y sont déjà rouges, avec les mêmes échecs, comparés ligne à ligne : a105, a202, a517, fullguard, fvloot, greedyfix, promesses, vitrepnj, volsimple ;
  - 1 venait de moi : `refusedhit` (3 échecs) compare le texte exact de l'appel à `HeistStores.Publish`. Corrigé dans ae402eb5 : `IsOut` est branché au chargement, l'appel n'a plus changé.
- Relancés sur le code final ae402eb5 : `refusedhit` vert (127), `vitresortie` vert (52), `greedyfix` avec les 7 mêmes échecs que la base. Les 26 autres voisins n'ont pas été relancés après cette retouche, qui ne change que le branchement de `IsOut`.
- La suite complète n'a pas été lancée.

## Limites

- Joueur debout DANS le coffre de la Fortune Tower à son retrait : il est toujours posé devant (`pushOut`) et doit revenir prendre son objet pendant la réserve.
- La capture du banc B2 appelle le vrai `CatchPickUp` avec un faux vigile ; la projection est simulée par un déplacement. La fréquence réelle (distance magasin, zone safe) reste inconnue.
- Risque pour le joueur : B2 lui retire un objet qu'il gardait par erreur ; il peut le ressentir comme une perte, c'est la règle voulue. Rien ne manque chez Clément.
- Rien ne demande de fiche de test : ni achat, ni sauvegarde modifiés. À regarder en jouant : la caisse seule qui reste ouverte une fois le camion ou le coffre parti.
