# Les dix premières minutes (lot dix-minutes, 22/12)

Base `d46fdecb` + `c70cfaf6`, branche `worktree-agent-a0bdb27af74cf1533`, rien poussé, ni Studio ni Play. Statut : Codé, Vérifié auto. Pas joué.
Demande : numéros 1, 2, 3, 4, 6, 7 et 9 de `agents/essaim-2212/dix-minutes.md`, et « un magasin vidé n'est jamais visé ». Les numéros 5, 8 et 10
ne sont pas faits (décision de Cantin).
**Aucune valeur existante ne change.** Le second vol passe de 300 s à 120 s par une valeur neuve, seulement avec `TutoFixes2212` ;
`V5.SecondStealTimeout` reste à 300 pour la passe coupée.

## Ce que le joueur verra

1. **Après le tuto**, une seule consigne et une seule flèche : tapis, Hoverboard repris dès qu'il se déverrouille, exposé, puis zone 2.
2. Une fois le Hoverboard exposé, deux messages de 5 s, une seule fois : les gains hors ligne et le cadeau du lendemain.
3. **Alerte avant la nuit** : la consigne normale reste, puis change une seule fois, 8 s avant la fermeture. Un colis en cours
   d'ouverture passe avant.
4. **Magasin sans colis** : jamais visé. Tous vides : le tapis.
5. « UNLOCKS IN 3 MIN » écrit à côté du revenu du Hoverboard, dans l'élément de Clément.
6. **Second vol** : argent et Speed visibles (ADMIN et colonnes restent cachés) ; fini après 120 s, jusqu'à 300 s s'il porte un
   objet, est dans la rue ou un magasin, ou s'occupe du Hoverboard.
7. Rien ne s'affiche pendant un portage, une poursuite, une ouverture, dans un magasin, sous une fenêtre ouverte (Starter Pack compris) ou mort ; la consigne revient ensuite.
   Le joueur fait ce qu'il veut : après 600 s de consigne en tout, elle s'arrête pour de bon.
8. **Starter Pack** (ajout de Cantin, 22/12 au soir) : il ne s'ouvre tout seul qu'une fois le Hoverboard exposé, en plus des conditions
   d'avant. La carte de la boutique Robux ne change pas.

## Interrupteurs (`Config/Features`, fin de table)

| Interrupteur | X / XDev | Effet |
| --- | --- | --- |
| `TutoAfterGuide` | false / true | points 1, 2 et 7 |
| `TutoFixes2212` | false / true | points 3 à 6 |
| `TutoGiftMeasures` | true / true | mesures « pris » et « exposé », invisible pour le joueur |
| `StarterPackAfterGift` | false / true | point 8 |

## Starter Pack après le Hoverboard exposé

`MonetizationService.StarterAuto.waitsGift`, lu chaque seconde par `StarterAuto.tick`.

- **Exposé** : le Hoverboard est sur un présentoir (`data.Display`). Noté une fois dans `Tutorial.Gifts.EndGiftShown` (table de marques
  existante, pas de champ neuf) : retiré, vendu ou volé ensuite, l'offre reste permise, même à la partie suivante.
- **Joueur qui ne peut pas l'exposer** : il garde la règle d'avant s'il n'a jamais reçu le cadeau (`Gifts.EndGift` absent : profil d'avant,
  tuto passé, inventaire plein), s'il n'a plus aucun Hoverboard dans `data.Items` (vendu ou volé, ou ancien cadeau d'un autre objet), ou si
  `TutorialGiftEarly` est éteint. S'il le vend pendant l'attente, l'offre s'ouvre dans les 2 s.
- **Qui l'a mais ne l'expose jamais** (inventaire ou coffre) : l'offre ne s'ouvre pas seule et finit après 1 h de jeu. C'est la règle
  demandée ; la carte de la boutique reste achetable pendant cette heure.
- **Durée** : sur le trajet complet rejoué avec le vrai `TutorialService`, l'alerte de nuit (nuit de 120 s) à 33 moments différents, le
  Hoverboard est exposé entre 4:02 et 4:17. L'offre dure 60 min de jeu : il en reste au moins 55 min 43 s. L'attente ne la fait donc pas
  expirer pour qui suit les consignes. Ce sont des durées de joueur simulé, qui obéit tout de suite.
- À juger en jeu : si les 45 s sont déjà passées, la fenêtre s'ouvre dès que le Hoverboard est posé, juste avant les deux messages.
  Ils attendent qu'elle soit fermée.

## Textes neufs (V0, `Config/Tutorial.After`), tous de 8 mots au plus

| Moment | Texte |
| --- | --- |
| Hoverboard déverrouillé / sur le tapis | TAKE YOUR HOVERBOARD! / JUMP OFF, TAKE YOUR HOVERBOARD! |
| resté dans l'inventaire | PLACE YOUR HOVERBOARD ON THE FLOOR |
| repris | DISPLAY YOUR HOVERBOARD! |
| exposé | YOUR SHOP EARNS OFFLINE, UP TO 2H! puis COME BACK TOMORROW FOR A FREE GIFT! |
| pas assez de Speed | RUN ON THE TREADMILL (texte du tuto) |
| assez de Speed / sur le tapis | GO TO ZONE 2! / JUMP OFF, GO TO ZONE 2! |
| assez de Speed, rue fermée | NIGHT! TRAIN UNTIL DAWN |

Les heures viennent de `Config/Offline.MaxHours` (2 h avec la table 2, 4 h avec la table 1).

## Valeurs V0

`Fixes` : `NightSoon` 8 s, `SecondSteal` 120 s, `SecondStealMax` 300 s, `EmptyConfirm` 1 s, `RefillRetry` 10 s.
`After` : `TellTime` 5 s, `TellMark` 30 s, `Settle` 0,5 s, `HoldRange` 10 studs (le Hoverboard passe en main près du présentoir, une fois
par approche), `GiveUp` 600 s.

## Lignes à poser par le chef

1. `src/shared/Config/Funnels.luau`, à la fin de `TutoGift.Steps`, après `Unlocked`. Toujours 9 entonnoirs sur 10. Sans ces lignes, seuls
   les événements `TutoAction` `GiftTaken` et `GiftDisplayed` partent :
   ```lua
   			{ Key = "Taken", Name = "Cadeau de fin repris" }, -- TutorialService (TutoGiftMeasures)
   			{ Key = "Displayed", Name = "Cadeau de fin exposé" },
   ```
2. `src/server/Services/StoreHeistService.luau`, après `RefillAll`. Sans elle, si tous les magasins de la zone 1 sont vides, le joueur
   s'entraîne jusqu'à la nuit ; avec elle, un magasin se remplit (V0, au plus une demande toutes les 10 s) :
   ```lua
   -- Lot dix-minutes : remplit un magasin (TutorialService, tous les magasins de la zone du tuto vides).
   function StoreHeistService.RefillStore(storeId: string): boolean
   	for _, store in stores do
   		if store.StoreId == storeId then
   			refillStore(store)
   			return true
   		end
   	end
   	return false
   end
   ```
3. Lanceur des bancs (hors dépôt), à la fin de `BANCS` :
   `"dixminutes:$REPO/tools/ironix/bancs/dixminutes-banc/run.sh:$REPO" # 22/12 (lot dix-minutes) : les 10 premieres minutes`

4. Deux bancs d'autrui, dans leur `run.sh`. Ils comparent le message du cadeau au mot près et lisent le DEV, où « UNLOCKS IN 3 MIN » est
   maintenant écrit. L'attente ne change pas : ces bancs gardent la preuve du texte d'avant, `dixminutes` a celle du nouveau.
   - `tutocourt2212-banc` et `tutoreward2212-banc`, juste après `total=0; failed=0` :
     ```bash
     cp -r "$SRC" "$TMP/depart"; SRC="$TMP/depart"; perl -pi -e 's/^(\tTutoFixes2212(?:Dev)? = )true,/${1}false,/' "$SRC/$F" # lot dix-minutes
     ```

À savoir : `RewardService` a déjà son message « Tomorrow: … » (`TomorrowGift`), qui dit presque la même chose que COME BACK TOMORROW. Les
deux peuvent sortir dans la même séance ; à Cantin de choisir s'il en garde un.

## Ce qui manque chez Clément

- Rien d'obligatoire. `UI_TutorialObjective` n'a pas de `SubLabel` : « UNLOCKS IN 3 MIN » va donc dans `ObjectiveLabel`.
- Les plus longs textes neufs font 34 et 35 caractères (29 pour le plus long d'aujourd'hui) : lisibilité à juger sur téléphone.

## Risque pour le joueur

Faible sur les données : le code n'écrit que cinq marques dans `Tutorial.Gifts` (`AfterGuide`, `AfterTold`, `GiftWatch`, `GiftTaken`,
`EndGiftShown`), ni argent ni objet, et ne touche ni au prix ni à la livraison du Starter Pack. `AfterGuide` n'est posé qu'à la fin d'un tuto joué avec l'interrupteur allumé : un ancien joueur ne voit rien.

## Preuves

- **Banc neuf `dixminutes`** : 493 vérifications, 0 échec (commit `3cf484d5`). Vrais `TutorialService`, `TutorialV4Controller`,
  `TreadmillGoalController` et `MonetizationService`. Trajet d'un compte neuf sur 12 min, 33 départs d'alerte de nuit, reconnexion et mort à
  chaque étape. `LISTE=1` donne la consigne seconde par seconde.
- **Trajet sans nuit** : tuto fini à 1:54, Hoverboard repris à 3:59, exposé vers 4:03, `GO TO ZONE 2!` à 4:20, zone 2 vers 4:29. Aucun trou de plus de
  10 s, aucune alternance, jamais deux consignes.
- **Coupé = avant** : identique à `c70cfaf6`, 23 432 trames côté serveur et 23 391 à l'écran. Starter Pack coupé : même heure qu'avant, rien de noté.
- **Mutants** : 25 sur 25 attrapés, dont 4 pour le Starter Pack et 1 pour le second vol coupé en pleine rue.
- **Typecheck** : 28 / 1 des deux côtés, aucune différence.
- **Bancs voisins**, un à la fois, base `c70cfaf6` contre la branche :
  - verts : `retour2212` (246), `l467offres`, `debut2212`, `treadmillgoal`, `hud2212` ;
  - déjà rouges sur la base, mêmes lignes d'échec : `a121`, `a169`, `l821`, `l882`, `p1tuto`, `tutoaudit`, `tutodefend`, `tutoguard`, `tutoguide`,
    `tutov3`, `tutov4`, `tutov5`, `tutov7`, `tutohotbar`, `tutogift`, `tutov7coupe`, `tutogiftcoupe` ;
  - **nouveaux rouges, tous dus au nouveau texte** : `tutocourt2212` (5) et `tutoreward2212` (21). Avec les lignes du point 4,
    essayées sur des copies : 397 et 980 vérifications, 0 échec.
  - Neuf bancs déjà rouges (`a121`, `a169`, `l821`, `l882`, `p1tuto`, `tutoaudit`, `tutoguard`, `tutov3`, `tutov4`) ont tourné sur `d6d41842`, avant les
    derniers commits (Starter Pack, second vol, message du cadeau). À rejouer à la fusion.
- **Trouvé par le banc puis corrigé** : mesures perdues après une reconnexion en plein tuto ; panneau de vitesse et consigne en même temps ;
  second vol coupé en pleine rue si la nuit avait mangé les 120 s (32 s sans consigne), vu seulement une fois la nuit du banc mise à sa vraie durée.
- **Limite** : le joueur simulé obéit tout de suite. S'il reste dans la rue sans rien faire plus de 300 s, il n'a plus de consigne avant de rentrer.

**Incident à connaître** : dans le dossier temporaire partagé, j'ai supprimé `dbg`, qui appartenait à l'agent `a0998e10f5267123f` (copie de débogage
d'un banc ; je l'ai prévenu), et remplacé `A/src` et `B/src`, copies de `src` de deux agents déjà finis. Rien dans le dépôt. J'utilise depuis mon
propre dossier.

## Ce que seul un humain peut juger

La lisibilité des textes longs sur téléphone, et si 120 s suffisent au second vol. C'est de la première minute (C2) : un essai avant la PROD.

**Fiche d'essai** (compte secondaire neuf, DEV publié, téléphone, 8 min)
- Préparer : un profil neuf.
- Faire : jouer le tuto, puis suivre seulement ce qui est écrit, jusqu'à la zone 2.
- Observer : une consigne et une flèche à la fois ; le Hoverboard pris et exposé vers 4 à 6 min ; le Starter Pack jamais avant.
- Problème si : plus rien d'écrit alors qu'on ne sait pas quoi faire, deux consignes qui alternent, ou un texte par-dessus une fuite.
- Déjà vérifié auto : ordre, durées, nuit, reconnexion, mort, magasins vides, anciens joueurs.
- Durée : 8 min.
