# Allumage au DEV du 23/12 : ce qui se voit, ce qui ne se voit pas

Demande de Cantin, 23/12 : « tu peux allumer tout ce qu'on a produit récemment. Tant que je t'ai pas dit l'inverse, tu allumes tout en dev ».
Base 618e1851. Place DEV lue en Edit le 23/12, rien écrit. Rien n'a été joué : « se voit » veut dire lu dans le code et dans la place.
PROD : rien ne change (`X = false` partout). Il faut publier le DEV avec ce code pour voir quoi que ce soit en ligne.

## Pour Cantin

| Fonction | Ce qu'on voit | Comment la provoquer | Seul ou à deux | Durée |
|---|---|---|---|---|
| **Liseré du vigile** (neuf) | Les bords de l'écran s'éclairent tant que le vigile te voit | Entrer dans un magasin et passer dans sa lampe. Gênant : `/feature SeenEdgeSignalDev off` | Seul | 1 min |
| **Compte à rebours de fête** | « NEW YEAR IN 1:00 », 30 s, 10 s, « 5... 1... », feux d'artifice, pluie d'objets, titre « MIDNIGHT CREW » gardé | Panneau Admin, événements, « NEW YEAR COUNTDOWN ». Reste dans le hub pour les feux. Dans les 5 min avant une heure ronde, il vise l'heure pile | Seul | 2 min |
| **Magasin vedette** | Au lever du jour : « … has 2 guaranteed UNCOMMON boxes! », et ces colis dans le magasin nommé | En ligne : attendre l'aube (jour de 8 min ; la nuit dure 15 s si la rue est vide). Studio, barre serveur : `workspace:SetAttribute("NightSkipTo", "Night 5")` | Seul | 9 min, 30 s dans Studio |
| **Aura de série** | Étincelles jaunes à 3 vols, orange à 5, rouges à 10 | 3 vols de magasin de suite sans être touché ni attrapé. Studio, barre serveur : `game.Players:GetPlayers()[1]:SetAttribute("StealStreakTier", 3)` | Seul | 5 min, 10 s dans Studio |
| **Roi de la colline** (neuf) | Un carré jaune et un drapeau dans la rue, après la sortie du hub ; messages du meneur ; un objet au gagnant | Panneau Admin, événements, « KING OF THE HILL ». Rester seul sur le carré, sortir l'autre à la batte. Refusé à moins d'une minute de la nuit | À deux | 3 min |
| **Mini-jeu du verrou** (neuf) | Grand compteur, « Escape through the window! », boutons du HUD cachés pendant le jeu et 10 s après | L'un casse la porte de l'autre et entre ; le propriétaire verrouille | À deux | 1 min |
| **WANTED** | L'affiche de l'intrus, puis la croix rouge quand il sort | L'un casse la porte de l'autre, entre, prend un objet, sort | À deux | 1 min |
| **Prime** | « BOUNTY on Bob: 5 steals in a row! », montant pour l'autre joueur, puis « BOUNTY! You stopped Bob » | 5 vols de magasin de suite sans être touché ; l'autre le frappe dans la rue pendant qu'il porte un objet. Le voleur doit avoir plus de 15 min de jeu | À deux | 10 min |
| **Batte** | Pas d'image : tes coups vus touchent plus souvent ; la victime peut te voir loin | Se courir après dans la rue et se taper, chacun son tour | À deux | 3 min |
| **Quêtes élargies** | **Rien** : aucun écran de quêtes dans la place | — | — | — |
| **Offres porte, vitrine et vol d'un coup** | **Rien** : aucun produit, aucun bouton | — | — | — |

Pour gagner du temps à deux : WANTED et le mini-jeu du verrou se jouent dans la même entrée ; l'aura (3 vols) mène à la prime (5 vols).

## Les dix fonctions encore éteintes

| Fonction | Verdict | Raison |
|---|---|---|
| `SeenEdgeSignal` | **allumée au DEV** | Le code dessine le liseré, il n'attend aucun écran |
| `LockChase` | **allumée au DEV** | Phrase et compteur du code tant que `UI_LockTrap` manque. Elle ne cache ni la barre d'objets, ni l'alerte, ni WANTED |
| `HillEvent` | **allumée au DEV** | Zone provisoire ajoutée, 52 lignes. Sans `UI_Hill`, le joueur ne voit pas son propre temps, seulement les messages |
| `EventMutations` | éteinte | Un objet muté marcherait (étiquette « DISCO », revenu × 3) mais aurait l'air normal. Clément prépare les deux visuels et a écrit en L-1023 qu'il dira quand allumer. Manque : `FX_Mutation_Disco`, `FX_Mutation_Meteor`, `MutationStyles/Disco`, `MutationStyles/Meteor`. Si Cantin veut la voir avant : `EventMutationsDev = true`, thème DISCO du panneau, 5 % des colis |
| `DisplayGlass` | éteinte | Un ancien serveur efface le niveau acheté. Procédure plus bas |
| `StoreHazards` | éteinte | Aucun dossier `Hazards` dans les 12 magasins des zones 7 à 12 : rien à voir. Pour la zone 7 : `NoisePlate_01` dans `STORE_Z7_ShogunsArmory`, `SlowPlate_01` dans `STORE_Z7_NineTailsShrine`, chacun un Model avec une pièce `Pad` |
| `GuardWhistleSound` | éteinte | Rien à entendre : ni les sons `Guard_Hum_1` à `_3`, ni les animations de L-987, ni `BB_GuardNote` ne sont dans la place |
| `TopItems` | éteinte | `UI_TopItems` et `UI_HUD.TopItemsButton` absents : rien ne s'affiche, mais le serveur écrirait déjà dans un store |
| `UpdateLogTab` | éteinte | `UI_UpdateLog` et `UpdatesButton` absents |
| `Gear` | éteinte | Demande de Cantin du 21/12 : pas avant les modèles. Aucun des 5 `TOOL_…` n'est dans la place |

**Allumer `DisplayGlass` au DEV.** Une bulle du code remplace le modèle de Clément.
1. Publier le DEV éteint, avec le code du 23/12 (il garde un niveau même coupé).
2. Fermer tous les serveurs du DEV depuis le Creator Hub.
3. Creator Hub, jeu DEV, Configs : `Feature_DisplayGlass` = `true`, puis un serveur neuf.
4. Ne plus republier une version d'avant le 23/12 : elle effacerait les niveaux achetés.

## Les onze déjà allumées : ce qui ne va pas

1. **WANTED couvre l'alerte de vol.** Les deux sont en haut au centre et WANTED passe devant. En 1080p, l'alerte va de 11 à 148 px et les affiches de 62 à 191 px (calculé d'après les tailles posées) : elles cachent une partie du nom du voleur et « HIT THEM! ». À descendre par Clément (`UI_Wanted.List`), sous l'alerte.
2. **WANTED, objet pris** : l'écran de Clément a une icône (`Holding.ItemIcon`) et un revenu (`Holding.ItemRate`) que le code ne remplit pas, et un « +N » (`List.More`) jamais montré. L'affiche passe au doré avec une pastille vide. `WantedController` et le remote sont à compléter.
3. **Téléphone, propriétaire** : le texte du mini-jeu du verrou tombe derrière les affiches WANTED (texte à 86 px, compteur à 121 px, affiches de 62 à 148 px sur 390). L'intrus n'est pas gêné. Réglé avec le point 1, ou par `UI_LockTrap`.
4. **Quêtes** : `UI_Quests` et `QuestsButton` ne sont pas dans la place. C'est vrai aussi pour les 6 quêtes d'avant, allumées partout : le joueur peut lire « Quest complete! Claim your reward. » sans aucun endroit où la réclamer. À trancher : écran de Clément, ou message coupé en attendant.
5. **Offres d'un coup** : quatre choses manquent. Les produits (Ids à 0, DEV et PROD), les prix de la vitrine et du vol rapide (à 0), la carte `UI_ContextOffer` avec son contrôleur, et les achats du DEV publié (`DevPublishedPurchases` coupé). Allumées, elles ne changent rien d'autre.

**Ce qui ne se gêne pas**
- Aube : l'annonce de la caisse la plus rare et celle du magasin vedette passent l'une après l'autre, 5 s chacune. Si l'aube tombe à la fin d'un compte à rebours, « HAPPY NEW YEAR! » peut arriver jusqu'à 10 s en retard ; feux et titre restent à l'heure.
- Prime et série : à un coup reçu, la prime est lue et payée avant que la série retombe à zéro.
- Colline et compte à rebours : un seul événement à la fois. Si la colline tourne, le décompte a lieu par les annonces, sans pluie d'objets.

## Zone provisoire de la colline (`HillService`)

- Carré de 18 × 18 studs et drapeau, au milieu de la rue de la zone 1 (x = 60), à 36 studs de la zone safe. Sol plat et rue vide à cet endroit, vérifiés dans la place.
- Posée au départ de la manche, retirée à la fin ou à l'arrêt. Aucune collision, aucun rayon bloqué : ni vigile, ni lampe, ni camion gênés.
- Dès qu'un objet de la map porte le tag `HillZone`, elle n'est plus jamais posée. Tag posé sans pièce `Bounds` : événement refusé, avec la raison.
- V0 : place, taille, couleur. Quatre pièces, rien par image.
- Le repli n'est pas inscrit dans `FallbackSignal` (fichier hors de ce lot).

## Preuves

Statut : Codé, Vérifié auto. Pas joué.

- Arbre `src` 3b0c0950, un banc à la fois : `colline`, `lockchase`, `etats`, `adminv6`, `publicationpaires`, `a442` : 6 succès.
- `colline` : 81 vérifications, 11 mutants rouges, dont 3 pour la zone provisoire (elle reste après la manche ; posée malgré la zone de Clément ; placée dans la zone safe). La place y est jouée avec les mesures relevées : zone safe jusqu'à x = 24, mur de nuit à x = 27.
- `etats` : 9 échecs au premier passage, tous la même attente, « `SeenEdgeSignalDev` éteint même en DEV ». Attente changée avec la décision (`bancs-rouges-2212/etats.pl`), vert ensuite. Le signal coupé reste joué par les autres passes.
- Typecheck A/B : 28 / 1 des deux côtés, aucune différence.
- Les bancs des onze fonctions déjà allumées n'ont pas été relancés : leur code n'a pas changé, seulement des commentaires.
- Pas prouvé : le rendu, les superpositions à l'écran (calculées seulement), la zone provisoire vue en jeu.

## Réserve

Une ligne par fonction passée au DEV. Les 37 noms de `xdev-sans-prod.sh` y sont tous ; cinq manquaient avant ce lot : `BubbleTrigger`, `FallbackSignal`, `UnboxAudio61`, `PurchasedCard`, `TutoRewardScreen`.
