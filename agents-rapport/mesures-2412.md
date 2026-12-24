# Où les nouveaux joueurs partent et ce qui les bloque (L-1048, 24/12)

Base `c2f56fe5`. Statut : **Codé · Vérifié auto**, pas joué. Rien poussé, liaison et place pas touchées.
Interrupteur : `FrictionMeasures = false`, `FrictionMeasuresDev = true`. Mesures seules : rien ne change en jeu, rien n'est écrit dans les profils.

## Le tableau à lire chaque jour
Creator Hub > Steal a Shop > **Analytics > Explore**. Une ligne = un graphique : choisir l'événement, « Count unique users », filtrer `Cohort - New` (première partie du joueur), découper par le champ indiqué, puis l'enregistrer. Les chiffres arrivent environ 24 h après. Tant que l'interrupteur est au DEV seul, c'est la page du jeu **DEV** qui les montre.

| Question | Événement | Filtre | Découper par | Ce qu'on lit |
| --- | --- | --- | --- | --- |
| Qu'est-ce qui les bloque ? | `Blocked` | champ 3 : `Cohort - New` | champ 1 | les trois premières raisons |
| D'où partent-ils ? | `LeaveSpot` | champ 3 : `Cohort - New` | champ 1 | la zone du départ (0 : le hub) |
| Partent-ils juste après un blocage ? | `LeaveSpot` | champ 3 : `Cohort - New` | champ 2 | la raison du dernier refus, `None` sinon |
| Qu'est-ce qu'ils laissent tomber ? | `GaveUp` | champ 3 : `Cohort - New` | champ 1 | vitrine, tapis, fenêtre, objet perdu |
| À quel moment sont-ils perdus ? | `Lost` | champ 3 : `Cohort - New` | champ 2 | l'étape du tuto, ou après |
| Jusqu'où vont-ils ? | `FirstSession` | aucun, déjà les nouveaux seuls | champ 1 | combien arrivent à chaque étape, à comparer à `TutoDone` |

De temps en temps : `EscMenu` (menu ouvert puis parti, ou resté) et `SessionTech` (« Average value » par champ 1 : la partie dure-t-elle moins longtemps quand le jeu rame ?). L'arrivée et le tuto restent dans **Analytics > Funnels**, `FirstSteps` et `ZoneTwo`. Vérifier le jour même que ça arrive : bouton « View Events » de la page.

## Où en est le budget
Limites de Roblox relues le 24/12 (doc « Event types » du 18/12, skill `rbx-instrument-analytics`).

| Limite | Permis | Avant | Après |
| --- | --- | --- | --- |
| Noms d'événements | 100 | 39 | 46 |
| Entonnoirs | 10 | 9 | 9 |
| Champs par événement | 3 | 3 | 3 |
| Requêtes par minute, serveur de 6 | 240 | 66 en moyenne, 121 au pire | 82 en moyenne, 146 au pire |
| Combinaisons de champs, toute l'expérience | 8 000 | 138 vues en une heure | 264 vues ; au plus 1 400 de plus |

- L'heure est simulée : vraies mesures, joueurs scénarisés (un braquage toutes les 75 s, achats, ventes, vols, tuto de trois nouveaux). Le rythme des vrais joueurs reste à lire en ligne.
- Garde-fou : 6 envois neufs par joueur et par minute au plus, plus 3 à son départ. Tout refuse sans arrêt et les six partent : 54 envois neufs sur 240.
- Au-delà d'une limite, Roblox jette les envois sans erreur. Une erreur d'envoi ne remonte jamais au jeu.

## Ce qui part
| Événement | Quand | Valeur | Champs |
| --- | --- | --- | --- |
| `Blocked` | refus, un par joueur et par raison toutes les 60 s | refus depuis l'envoi d'avant | raison, zone, cohorte |
| `GaveUp` | vitrine sans coup depuis 10 s, tapis quitté avant 10 s, fenêtre refermée avant 2 s, objet perdu (attrapé, coup, mort) | secondes | quoi, zone, cohorte |
| `Lost` | 30 s sans action utile, une fois par passage à vide | secondes de partie | zone, étape, cohorte |
| `EscMenu` | menu ouvert, puis parti ou resté 60 s | secondes | parti ou resté, dernière action, cohorte |
| `LeaveSpot` | départ | vols subis | zone, dernier refus (2 min), cohorte |
| `SessionTech` | départ | durée de la partie | images par seconde, ping, cohorte |
| `FirstSession` | première partie, chaque étape une fois | secondes de partie | étape |

Raisons : `NotEnoughCash`, `GlassTooHard`, `DisplaysFull`, `BagFull`, `ShopLocked`, `SpeedTooLow`.
Étapes : `TutoDone`, `Heist2`, `Item2`, `Upgrade1`, `Weapon1`, `Night1`, `Robbed1`, `Steal1`, `Min05`, `Min10`, `Min20`, `Min30`.

## Accroches
- Argent : `CashShort.Refuse`. Vitrine et présentoirs : `MomentOffer.Send`. Vitesse : capture de jour et couleur du panneau (`AdvicePanel`), la règle de l'offre de Speed. Comptés même quand ces offres sont coupées.
- Une ligne protégée dans `StoreHeistService` (colis pas ouvert, sac plein), `CarryService` (objet pas ramassé, sac plein) et `SkillTreeService` (porte verrouillée). `ShopService`, `WindowService` et `InventoryService` : pas touchés.
- Neufs : `Shared/Friction`, `Telemetry/Friction`, `FrictionController`, un remote `Friction`. `Telemetry/Quit` : une lecture d'état en plus (`Peek`).

## Tranché
1. **Pas de dixième entonnoir.** Après le tuto, nuit, vol subi, arme et amélioration viennent dans un ordre différent chez chacun, et Roblox compte comme faites les étapes sautées. Un événement par étape, la 10e place reste libre.
2. **`SessionEnd` inchangé** : ses trois champs sont pris. La zone et les vols subis partent dans `LeaveSpot`.
3. **Technique au départ**, avec la durée en valeur : c'est ce qui relie les saccades au départ. L'appareil est un filtre de Roblox, le chargement est déjà dans `LoadingTime`, le nombre de joueurs du serveur n'est pas envoyé (plus de champ).
4. Objet perdu : `HeistEnded` le compte déjà, sans dire si le joueur est nouveau ; d'où `GaveUp`.
5. V0 : 10 s sans coup pour une vitrine laissée, 2 min pour relier un refus au départ, 6 envois par minute.

## Laissé de côté
- L'écran « avant de partir » : pas dessiné.
- Rue fermée la nuit : le mur arrête le joueur sans qu'aucun service ne refuse rien ; au DEV la rue reste ouverte.
- Sac plein en volant un joueur : le refus est dans `PvPService`, réservé à un autre agent.
- Piste : Roblox a maintenant des « Journeys », faits pour des étapes sans ordre fixe. Il faut les créer à la main dans le Creator Hub ; `FirstSession` donne déjà les étapes.

## Preuves
- Banc `mesures2412` : vrais services pour chaque blocage, abandon et départ, une capture par un vrai vigile et un vrai vol compris ; limite par joueur et par raison ; envois en panne ; une heure à 6 joueurs. Attentes en littéraux.
- Coupé = avant : la même partie rejouée sur le vrai commit de base donne les mêmes envois, à la seconde près (163, 35 et 9), au DEV comme en PROD ; aucun événement neuf en PROD.
- Banc `mesures2412mut` : 80 mutants, un par règle, tous rouges.
- Deux lancements sur `f0aa4e3c`, 23 bancs verts, un déjà retiré (`a407`) : `/c/StealAShop/.lancements-bancs/20261224-203723-f0aa4e3c` et `…/20261224-204344-f0aa4e3c`.
- Typecheck A/B : 28 / 1, aucune erreur neuve.
- Supposé, pas vérifié : la réception chez Roblox (rien ne part depuis Studio) et `MenuOpened` sur téléphone.

## Risque et essai
Pour le joueur : aucun changement (P2). Pas de fiche : ce n'est ni un achat, ni une sauvegarde. Le DEV une fois publié, « View Events » doit montrer `Blocked` après un achat refusé.
