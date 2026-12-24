# Frapper à travers sa vitre le joueur qui la casse (L-1044, 24/12)

Statut : **Codé · Vérifié auto**, pas joué, rien poussé. Interrupteur `HitThroughOwnGlass` : éteint en PROD, allumé au DEV, réglable à chaud. Coupé, la sortie du banc est identique, ligne à ligne, à celle du code d'avant.

## La cause, prouvée
Clément avait raison. Chez le propriétaire, sa porte coulisse quand il approche ; sur le serveur, ses vantaux restent fermés et solides. Le casseur était bien reconnu (usage « Intruder »), puis le rayon du coup butait sur le vantail. Le vrai service rejoué écrit : « Ada frappe dans le vide (Eve : un mur entre eux) ». Vitre cassée, le même coup passe.

## Ce que voit le joueur
- Resté chez lui, le propriétaire touche à la batte le joueur qui casse sa vitre, ou qui y est marqué (10 s après son dernier coup).
- Le voleur est étourdi, interdit de voler cette boutique et projeté dehors, comme pour un coup donné dans la rue.
- La vitre ne prend rien.

## Ce que j'ai trouvé dans la boutique (place DEV, lecture seule)
- **Porte** (`PlotDoor/Window`) : la seule vitre qui se casse. Solide.
- **Façade, côtés, fond** (`Pane_*`) : pas de collision. Un mur invisible plus grand (`PlotBarrier`) bloque juste devant.
- **Étage** (`Floor_2`) : mêmes vitres sans collision, même mur invisible, et une vitre au centre au-dessus de la porte.
La même règle vaut partout : le mur invisible ne laisse passer le coup que là où la ligne traverse une vitre montrée.

## Les règles
| Règle | Où |
|---|---|
| Seulement le propriétaire, dans sa boutique, contre un casseur ou un intrus reconnu par le serveur | `PvPService` (`BatService.GlassPass`) |
| Seulement sa vitre : poteaux, colonnes, sols, meubles, vitres de présentoir et vitres des autres bloquent | `PvP/OwnGlass` |
| Un mur derrière la vitre bloque encore | `CatchReach.Clear` |
| Jugé sur ce que voyait le frappeur quand `BatServerRewind` est allumé | `BatRewind.Clear` |
| Portée, angle, recharge, étourdissement, ouverture d'un colis, écran de duel : inchangés, et lus comme avant | `BatService.candidateFor` |
| Ni le bot, ni les équipements | `BatService.candidateFor` |
| Projeté vers l'extérieur, jamais à travers la boutique | `PvPService.kickOut` |

Le dernier point évite un vrai défaut : le volume de la boutique va plus loin que son mur du fond. Un voleur frappé derrière ce mur aurait été pris pour un intrus et projeté à travers la boutique.

## Choix pris sans question (V0)
- **De l'extérieur vers l'intérieur** : la vitre bloque comme avant. La demande dit « depuis l'intérieur ».
- **Verrou posé** : le coup passe encore ; la grille est un dessin, sans collision.
- **Voleur qui porte l'objet du propriétaire** et encore marqué : le coup passe aussi, et l'objet revient. Comme dans la rue, il n'est alors pas projeté.

## Fichiers
- Neuf : `src/server/Services/PvP/OwnGlass.luau`.
- Modifiés : `BatService`, `PvPService`, `PvP/BatRewind`, `Shared/CatchReach`, `Config/Features` (mon bloc), `Config/LiveFeatures` (réglage à chaud).
- Aucune locale ajoutée au niveau du fichier `PvPService`.
- Bancs neufs : `vitredefense`, `vitredefensemut`, inscrits au lanceur.

## Preuves
- `vitredefense` : 331 contrôles (vitre intacte, fissurée, cassée ; façade, côté, fond, étage ; chaque interdit ; boutique tournée ; avec et sans `BatServerRewind` ; coupé).
- `vitredefensemut` : 17 règles cassées une à une, 17 rouges.
- Typecheck : 28 et 1 avant comme après, 0 require inconnu.
- Voisins, 36 bancs sur 36 verts pour l'arbre `src` du commit `6aef8ed0`, en trois lancements (`.lancements-bancs/`) :
  - `20261224-201216-6aef8ed0` : vitredefense, vitredefensemut, duel2412, duel2412mut, l800, batrewind, pvp2112, bouclierbase, defenses, streakdef, tutodefend, equipements ;
  - `20261224-201621-6aef8ed0` : a146, a177, a503, a315, a316, l605, vitreferme, vitresortie, lockchase, verroupiege, trouexpulsion, ragdollstate ;
  - `20261224-201752-6aef8ed0` : a442, robrules, carrynotlost, chargeprotege, correctifsvol, revenge2212, prime, wanted2212, colline, a468, a483, captureretard.
- Pas joués, ils chargent aussi `BatService` : a99 a147 a151 a421 l786 l801 l801b l824 l842 l898 l1001 bigprompt greedyfix fullguard tutonight nuitmaison lockbutton lockplus5 longlock lockfor lockshoprange portes coteobjet vitrepresentoir menage2212 abuseaction camion2312.
- Le banc remet d'anciens réglages (`coupe.sh`). Rejoué aux réglages réels du fichier, seuls les 3 contrôles de l'objet volé manquent : le faux profil n'y pose pas l'objet sur son présentoir.

## Risque
P1 au plus : au DEV seul, réglable à chaud. Le banc ne montre ni le ressenti du coup, ni l'animation du corps projeté contre la vitre.
