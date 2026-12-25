# Lot BATTE (25/12) : coup vu = coup compté, coup sans attente

Statut : **Codé, Vérifié auto**. DEV seul : `BatSeenHit = false`, `BatSeenHitDev = true` (il faut `BatServerRewind`, déjà allumé au DEV). Rien poussé, aucun Play.
Interrupteur coupé : gestes, envois, sons et coups comptés identiques à `8b0dda89` sur 1 050 essais.

## 1. « Le son comme si on l'avait tapé, sauf que ça le tape pas » (Cantin)

**Cause.** Au DEV, le client joue le son de choc dès que son écran montre la touche (`BatServerRewind`, 23/12), avant l'avis du serveur. Le serveur, lui, estime où étaient les deux joueurs avec deux retards fixes (0,22 s et 0,12 s). Ces retards ne sont vrais qu'à 0,1 s près :
à 140 studs/s, 0,1 s fait 14 studs, le double de la portée (7). Un frappeur qui vient de tourner est aussi cherché au mauvais endroit. Le serveur refuse alors « trop loin », et le son est déjà parti.

Deuxième source, plus rare : un refus de règle (bouclier débutant, zone safe) que le client ne regardait pas.

Établi par le banc sur le vrai code, avec un réseau simulé ; pas mesuré en jeu. `BatServerRewind` corrigeait déjà une partie du retard (85 % de refus avant lui, dans son propre banc).

| Joueurs en course, 50 à 200 ms | Avant | Après |
| --- | --- | --- |
| Son de choc sans coup compté | 27,6 % | 0,3 % |
| Vus touchés à l'Impact, refusés | 39,0 % | 1,0 % |
| … à 170 studs/s | 53,2 % | 2,1 % |
| Vus manqués (plus de 8 studs), comptés | 16,8 % | 0 % |

**Correctif.**
- Serveur : un coup refusé pour sa seule place est gardé (0,10 à 0,34 s après son arrivée), le temps que la vraie place du frappeur à son clic arrive, puis rejugé contre la même image de la cible. L'anti-triche est relu avant d'accepter. Écart total : 24 studs au plus, aucun à l'arrêt ; un mur arrête toujours.
- Client : un coup vu manqué de peu n'est plus envoyé (le serveur pouvait le compter).
- Son de choc : seulement si le serveur a confirmé, ou si la touche est sûre (pas de tuto, de zone safe, de bouclier annoncé ; réponse pas encore due). Sinon, le souffle seul.

## 2. « Un temps de latence énorme » (Clément)

Moyennes à 50, 100 et 200 ms de ping, dans le banc.

| Depuis le clic | Avant | Après |
| --- | --- | --- |
| Geste | tout de suite (fondu 0,03 s) | pareil |
| Souffle | 0,167 s (marqueur Impact) | **tout de suite** |
| Envoi au serveur | 0,167 s | **au clic**, si quelqu'un est déjà à portée à l'écran |
| Son de choc | 0,219 s en moyenne | 0,171 s, à l'arrivée de la batte |
| Réponse du serveur, joueurs arrêtés | 0,289 s | **0,122 s** |
| Réponse du serveur, en course | 0,302 s | 0,278 s |

Animation, arrêt sur image et recharge de 0,8 s inchangés. Les animations étaient déjà préchargées ; les sons de la batte le sont maintenant aussi. Un clic pendant la recharge reste ignoré.

## Preuves

- Banc neuf `tools/ironix/bancs/batte2512-banc` : 179 vérifications, 0 échec au lanceur (deux séries allumées, une série aux retards mal estimés, une passe coupée identique à `8b0dda89`, 15 mutants rouges).
- `coups2212` : scénario `souffle` et mutant `muet` ajoutés, avec le vrai `AnimationController` (le marqueur ne rejoue pas le souffle).
- Voisins au lanceur, commit `33ca3070` : `batrewind`, `coups2212`, `pvp2112`, `a503`, `equipements`, `vitredefense`, `duel2412`, `scenes2412`, `a146` : 9 SUCCES, arbre `src` f79b0963.
- Typecheck A/B : 28 / 1 des deux côtés, aucune erreur nouvelle.

Limite : les retards du réseau sont supposés (0,12 à 0,32 s et 0,07 à 0,17 s, autour d'une seule mesure du 24/11). Bien au-delà (0,05 à 0,42 s et 0,03 à 0,25 s) : 8 % de faux chocs et 11 % de refus.

## Relecture du 25/12, corrigée

- **Plusieurs frappeurs en même temps.** Chaque coup gardé ajoutait un relevé de plus au chemin de la cible à chaque image ; l'historique devenait trop court et la cible était jugée sur une place fausse. Dans le banc, le code d'avant touchait une cible vue à 40 studs avec 2 frappeurs, à 52 avec 3 ou 4. Maintenant : un relevé par image et par joueur, quel que soit le nombre de coups ; et si l'historique ne couvre pas l'instant demandé (joueur téléporté depuis), le coup est refusé.
- **Capture pendant l'attente.** Un coup gardé est perdu si le frappeur est entre-temps attrapé, projeté, assommé ou protégé (ouverture d'un colis, scène du camion).
- Banc : cas à 1, 2, 3 et 4 frappeurs, cible téléportée, trois captures, 3 mutants. Code d'avant (`bcdbbced`) : 8 contrôles ratés sur 53.

## V0 (`Config/Bat.SeenHit`)

`UpSlack` 0,12 s · `ViewSlack` 0,08 s · `MaxStuds` 24 · `CooldownSlack` 0,42 s (un coup peut arriver plus tôt, la cadence moyenne ne change pas) · `AnswerSeconds` 0,1 s.

## À savoir

- La victime peut tomber un peu avant de voir la batte arriver : le coup part au clic, plus 0,167 s après.
- Un client truqué, à 170 studs/s, peut toucher jusqu'à 24 studs de plus que la portée, sur le trajet réel des deux joueurs ; rien à l'arrêt.
- Reste possible : un faux choc sur un débutant qui a cassé une porte (son bouclier n'est pas annoncé au client), avec un ping élevé.

## Pour le chef

- Fichier hors de la liste du brief : `src/server/Services/PvP/BatRewind.luau`, le module d'aide de `BatService` où vit `BatServerRewind`.
- Facultatif : `BatSeenHit` et `BatSeenHitDev` dans `Config/LiveFeatures.Hot` (fichier hors de mon périmètre) ; sans cela, un changement en ligne attend le prochain serveur.
- `docs/claude/RESERVE-prochaines-MAJ.md` : ligne à ajouter, « Coup de batte vu = coup compté », DEV seul, essai à deux joueurs avant la PROD, avec `BatServerRewind`.
