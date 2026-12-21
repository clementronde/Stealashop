# N10 : la poursuite jugée par le serveur, est-ce que ça vaut le coup ? (Cantin 21/12)

Base `6cbd7d10`. Aucun fichier de `src/` changé. Rien poussé.

## Verdict

**Non, rien à coder : c'est déjà le cas.** Le serveur juge déjà la capture sur l'image que le joueur voyait. `GuardCatchRewind` aurait été une seconde copie de la même règle : interrupteur non créé.

## Qui calcule quoi aujourd'hui

- Joueur : sa position est simulée par son client ; le serveur la reçoit en retard.
- Vigile : simulé par le serveur (`GuardService`) ; le client l'affiche en retard, freiné ou en « fantôme » d'interception (`GuardViewController`, `Shared/GuardView`, `Shared/ChaseClose`). Affichage seulement.
- Capture : le serveur seul. `Guard/ClientView.Seen` (23/11) reprend la place du vigile un retard plus tôt : 0,34 s de tampons + ping mesuré par Roblox, 0,6 s au plus. `Guard/Close.Seen` (07/12) rejoue en plus le fantôme affiché au client. Rien ne vient du client.

## Mesure (banc neuf `captureretard`)

Vrai `GuardService` + image du client, vitesses de marche réelles des 6 zones avec l'objet (40 à 125 studs/s), 5 gestes par zone (arrêt, demi-tour, cercle serré tenu, quart de tour, large esquive), soit 30 courses par latence. « Injuste » : la capture arrive alors que le joueur n'a pas encore vu le vigile à 5 studs ou moins. « Fuite injuste » : l'image touche le joueur et aucune capture n'arrive dans les 0,6 s.

| Aller-retour | Jeu : captures injustes | Jeu : fuites injustes | Jeu : attente max après le contact | Sans retour en arrière : captures injustes | Sans retour : fuites injustes |
| --- | --- | --- | --- | --- | --- |
| 0 ms | 0 sur 24 | 0 | 150 ms | 6 sur 24 | 0 |
| 66 ms | 0 sur 24 | 0 | 283 ms | 9 sur 27 | 0 |
| 133 ms | 0 sur 24 | 0 | 417 ms | 30 sur 30 | 0 |
| 266 ms | 3 sur 24 | 0 | 500 ms | 2 sur 4 | 22 sur 24 |

- « Sans retour » est jugé sur les mêmes courses, où le vrai vigile vise déjà en avance : c'est une comparaison, pas un jeu complet sans compensation.
- Contre-épreuve dans le vrai code : retour en arrière neutralisé dans une copie (`ClientView.Seen`), 133 ms, zones 1, 3 et 6 : le banc rougit (21 échecs), le voleur est attrapé en ligne droite avant même son geste.
- Les 3 cas à 266 ms : cercle serré tenu, dans les zones rapides ; le joueur avait vu le vigile à 8,3 studs au pire. Le fantôme rejoué par le serveur s'écarte un peu de celui du client. Un second retour en arrière n'y changerait rien.
- L'attente après le contact est masquée par la retenue au contact (`Chase.V3.ContactHold`) : le joueur ne repart pas.

## Ce qui peut encore se voir en jeu

Le réglage, pas l'architecture : `Chase.ClientView.BaseSeconds` = 0,34 s a été mesuré dans Studio, à ping presque nul, jamais avec un vrai ping. Si les tampons réels sont 100 ms plus courts, 2 captures sur 12 deviennent injustes (cercles, zones 3 et 6, image encore à 13 et 22 studs) ; 100 ms plus longs : 0 sur 12, mais jusqu'à 350 ms d'attente. Prochaine étape utile si Cantin voit encore des captures de trop loin : le mesurer sur le DEV publié (recette dans `Config/Chase`, T-1560 / T-1564), puis changer ce seul nombre. Rien changé ici.

Limites du banc : retard constant (ni gigue ni perte), zones du banc toutes avec le magasin de la zone 1, entrée en zone safe et vigile de nuit pas mesurés. Le contrôle `Chase.V3` du harnais (anciennes distances) est retiré de la copie : ses valeurs ont été réglées depuis. À 266 ms, le banc accepte la limite connue ci-dessus (une par zone, 10 studs au plus).

Lanceur officiel, commit `1f312c8b` : `captureretard`, `a416`, `a433` SUCCES, validation OUI (`/c/StealAShop/.lancements-bancs/20261221-232011-1f312c8b`). Le tableau (6 zones) vient du même banc lancé directement avec `RETARD_ZONES="1 2 3 4 5 6"`. Pas de typecheck : `src/` inchangé.

## Server Authority complet (pas codé)

Ce qu'il apporterait : la position du joueur calculée par le serveur (plus de triche de vitesse ou de vol sur le personnage), et un joueur et un vigile prédits au même instant chez le client, donc sans fantôme ni retour en arrière si le vigile est prédit lui aussi. Il ne supprime pas la latence : les autres joueurs restent vus un peu dans le passé, et une capture décidée par le serveur seul arrive encore un trajet plus tard.

Ce qu'il impose (doc Roblox du 18/12, skill `rbx-server-authority`) :
- six réglages de la place entière : `AuthorityMode`, réplication nouvelle génération, signaux différés, simulation à pas fixe, streaming, scripts joueur en Input Action System ;
- toute la logique de jeu dans des fonctions rejouables (`BindToSimulation`), état dans des attributs, pas de `os.clock`, `task.wait` ni hasard sans graine ;
- `Tool` pas encore pris en charge entièrement (nos armes et outils à vérifier un par un) ;
- un client ne peut plus déplacer son personnage hors de la simulation.

Surface chez nous (recherche de texte, ordre de grandeur) : 135 fichiers avec une boucle par image, 34 avec `UserInputService`, 18 qui écrivent une vitesse physique, 14 qui écrivent `WalkSpeed`, 10 avec `PlatformStand` (ragdoll), 10 avec un changement de propriétaire réseau. `GuardService` seul fait 8 570 lignes.

Risques : à 125 studs/s, une prédiction fausse de 0,1 s fait un recul visible d'environ 12 studs ; quand l'appareil ne suit pas (téléphone lent, fort ping), Roblox retarde les commandes du joueur ; ragdoll, projection, tapis, antitriche, retenue au contact et vigile décalé sont à revoir, et leurs bancs avec.

Plan si Cantin le veut un jour, chaque étape pouvant arrêter le projet :
1. copie isolée de la place, réglages allumés, relevé de ce qui casse (marche, tapis, armes, ragdoll) ;
2. un joueur et un vigile dans un couloir vide, vitesses des zones 1, 3 et 6, ping simulé de 0 à 250 ms, PC et téléphone, comparés au jeu actuel ;
3. seulement si c'est nettement mieux : marche et vitesse, puis vigile, puis batte et ragdoll, puis outils ;
4. nouvelle antitriche, bancs refaits, Play complet.

Durée : non chiffrée. L'étape 1 donnera la vraie taille du reste ; les étapes 3 et 4 refont le déplacement et le combat. Avis : pas avant la sortie. C'est aussi la décision du 10/12 (passation, « Pistes après la V1 ») : ne ressortir la piste que si les testeurs signalent régulièrement des captures de trop loin.
