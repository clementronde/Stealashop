# Objet gratuit à 10 minutes : besoin code (pour Cantin)

Demande de Clément du 25/12. Planche : `planche.jpg`, vues seules dans `vues/`.
**EN PAUSE (Clément, 26/12) : ne rien coder, il ne voit pas la différence avec le Hoverboard.** Aucun nom existant ne change. Rien n'est posé dans Studio.

## Ce qui existe déjà (origin/main `28a0b281`, 25/12)

- `Rewards.PlaytimeV2` : 7 paliers (1, 10, 15, 20, 30, 45 et 60 min). **Celui de 10 min donne 5 min de revenus**, celui de 60 min un objet fixe.
- Il faut ouvrir UI_Rewards pour les voir. Aucun compte à rebours sur le HUD.
- Ce compteur repart à zéro à minuit UTC, et chaque palier revient chaque jour.
- `RewardService.Grant` sait déjà donner un objet précis (`Kind = "Item"`), une seule fois si on lui passe une marque.
- `TelemetryService.GetPlaySeconds` compte le temps de jeu total, gardé d'une visite à l'autre.

**On ne crée donc pas de système.** On ajoute un don unique avec ces deux fonctions. Les paliers du jour ne changent pas.
Mettre l'objet dans la case de 10 min serait plus court, mais il reviendrait chaque jour, remplacerait l'argent, et le temps serait perdu à minuit.

## Ce qu'il faut (derrière un interrupteur, DEV d'abord)

**1. Le don (serveur)**
- À 600 s de temps de jeu total, tuto fini : `Grant` avec `{ Kind = "Item", ItemId = "Z3_RobotChien" }` (ou `Z4_BasketsLumineuses`).
- Une fois par profil. La marque s'écrit avec le don.
- Inventaire plein : rien n'est noté ni perdu. L'objet reste devant la boutique avec « Make room! », et le don se refait dès qu'il y a de la place, sans répéter l'alerte.
- Jamais sous antivol : donc pas d'« Open Now », **aucun achat ne saute l'attente**, et personne ne peut le voler avant.

**2. L'ordre : un seul compte à rebours de cadeau**
1. Hoverboard, dès la fin du tuto.
2. Hoverboard débloqué : l'objet de 10 min apparaît et prend la case.
3. Si les 10 min sont passées pendant l'attente du Hoverboard : aucun compte à rebours. Le don part 30 s après l'annonce du Hoverboard (valeur proposée).
- Un événement en cours garde sa case ; le cadeau se met à sa gauche. « Night in » ne bouge pas.

**3. Devant la boutique (client seulement)**
- Copie du modèle `ITM_`, visible par son joueur seul, sans collision, avec sa boucle si elle existe. Ce n'est pas encore un objet du profil.
- Au-dessus : `BB_AntiTheft`, cadenas caché. Nom, gain (`Format.income`), « Free in 4:12 ».
- Place : un point facultatif `GiftSpot` dans `PLOT_Shop`, que Clément posera après ton accord sur le nom. Absent : une place libre au sol, comme `PlaceLocked`.

**4. Rappel sur le HUD**
- Même case que le Hoverboard : icône et temps, sans cadenas.
- Toucher : « Robot Dog » / « Your play time is saved. »
- Le temps avance seulement en jeu et reprend au même point au retour.

**5. À 10 minutes**
- Annonce du haut, style L-1053, 6 s : « ROBOT DOG UNLOCKED! » / « Display it now! » + gain. Elle remplace le message « Uncommon Item: Robot Dog » de `Grant`.
- Poursuite, ouverture de colis ou fenêtre ouverte : l'annonce attend. Le don, lui, est déjà fait.
- La copie devant la boutique et la case disparaissent.

Toute animation part du centre.

## Deux conflits à régler
- **`FreeGiftAutoOpen` ouvre la page Free Gift à 10 min de séance**, pile au même moment. La faire attendre 60 s après l'annonce (valeur proposée).
- En PROD, `TutoHoverboardEnd` est éteint : le joueur y reçoit le Galaxy Projector, verrouillé 15 min. L'ordre ci-dessus ne marche qu'avec le Hoverboard. À allumer ensemble.

## Choix de l'objet (ton simulateur, débutant guidé, 31 parties)

| | 10 min | Zone 3 | Zone 4 | Premier vol en zone 3 utile (≥ +10 %) |
|---|---|---|---|---|
| Sans objet | 8,1K $/s | 13,3 min | 62 min | 58 % |
| **A. Robot Dog, 3 300 $/s** | 11,4K $/s | 12,9 min | 62 min | 58 % |
| B. Light-Up Sneakers, 33 000 $/s | 41,1K $/s | 12,5 min | 56 min | 35 % |
| Écarté : Overheating Gaming PC, 83 188 $/s | 91,3K $/s | 12,5 min | 50 min | 16 % |

Objet ajouté 8 min après l'objet du tuto, dans une copie du simulateur : `sim-v1` ne gère qu'un cadeau. À refaire chez toi avec 201 parties.

## À décider par Cantin
- Les anciens joueurs ont déjà plus de 10 min : leur donner l'objet à la première visite (proposé), ou le garder aux nouveaux profils.
- Mesure : part des nouveaux qui atteignent 10 min, avant et après. Entonnoir ou événement, selon ton budget.

## Pas vérifié
Aucun Play. Modèle, taille réelle et boucle des deux objets non relus dans le DEV. 667 × 317, console et bulle de la case non dessinés.
