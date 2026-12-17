# L-953 · QTE et ouverture V29

Candidat du 17 décembre 2026 pour Ironix. Révision lue `d6d8c02d`. Aucun changement dans les sources du jeu. L’ouverture et la casse du DEV actuel ne sont pas validées par cet essai.

## Décision de rythme

Une seule série de crochetage. À chaque réussite confirmée, le cumul de chance de la zone monte en 240 ms et la caisse gagne 8 % de sa taille initiale, jusqu’à +32 %. Un raté laisse le cumul et la taille intacts. Le serveur garde le tirage, la mutation et les bonus. La valeur de chance est distincte du « 1 IN » des silhouettes.

Le film commence à la sortie du crochetage. Laisser le dernier gain se lire pendant le retour de la roue. À 0,32 s, le colis rejoint le plancher. Le couvercle pivote à partir de 0,414 s. Au premier rang, quatre passages à 0,680 / 0,963 / 1,329 / 1,861 s utilisent de vrais modèles de la zone avant la révélation à 2,64 s. Une zone avec un seul modèle réemploie sa silhouette. La séquence ne crée aucune entrée dans la collection.

| Poids | Durée du film, hors QTE |
|---|---:|
| Moins de 10 kg | 4,00 s |
| 10 kg | 4,75 s |
| Plus de 10 à 100 kg | 6,05 s |
| Plus de 100 à moins de 10 000 kg | 8,60 s |
| 10 000 kg et plus | 14,40 s |

## Raccord attendu

- Dans `LockpickController.openView`, après résolution de la vraie copie de `UI_Lockpick`, appliquer `local restore = CadranPC(resolved.screen)` une fois pour le crochetage d’ouverture. Appeler `restore()` dans `close` avant de libérer la vue. Préserver le câblage de la touche E, du bouton, de Motion et de LockpickSkin. La géométrie revient à son état initial au tactile, à la manette et à la fermeture.
- Pour la phase Pick de l’ouvreur, employer `Rendu.pick` à la place du rendu de caisse de `Unbox` lorsque V29 est actif. Garder la gestion de scène, des masques, du QTE et des remotes existants. Une seule caméra et un seul compteur de chance. Précharger les modèles de la zone et le kit arcade dès Pick, sans bloquer la première image. Une première présentation du tricorne en copie locale a affiché le matériau blanc. Les passages suivants ont retrouvé ses couleurs.
- Réutiliser les champs de vue V29 `parent, gui, camera, colors` et ajouter `short = Lockpick.Short`. Transmettre la vraie caisse et le même pied au sol, orienté vers l’allée, aux deux phases. La chance de départ et les mises à jour viennent de RevealPick. Ne jamais déduire le nombre de succès du numéro de l’étape.
- Exemple de raccord côté client, avec les variables du contrôleur hôte. Sur les mises à jour conserver la dernière paire confirmée. L’appel par image anime le cumul entre deux messages.

```luau
view.short = Lockpick.Short
local pick = Rendu.pick(view, {ShelfBox = box, Base = base}, reduced)
local ratio = 1
-- À chaque image pendant Pick, avant le tirage
local shown = Lockpick.OpenShown(baseLuck, confirmedLuck, zone) or confirmedLuck
ratio = pick.step(elapsedPick, confirmedHits, shown)
-- À la transition handOverPick, dans la même image
pick.close()
result.PickScale = ratio
local film = Rendu.play(view, result, reduced)
film.step(0)
```

- Porter le ratio dans `Handed` puis `CinemaV29Scene.Options` et son résultat. En l’absence de Pick, notamment pour le tutoriel, le ratio vaut 1. Ne pas rejouer le crochetage. Fermer chaque session en cas d’annulation. Le chronomètre du film repart de zéro.
- Remplacer ensemble les modules `ShelfOpen/V29/Rendu` et `PartitionArcade`, conserver les 25 URI de `Sons`. Utiliser le même Rendu pour `Shared/StoreSmash/Film`, le maintien serveur et la sortie. La durée s’obtient par `Rendu.timeline(result).duration`. Abandonner les anciennes durées de 1,74 et 2,85 s. Ne pas avancer la casse au moment de la chute du colis. Sur le 10 000 kg, impacts à 3,66 / 4,96 / 7,12 / 8,85 / 10,47 / 12,65 s. La pose lit désormais le bon indicateur de gros poids pour l’impulsion.
- `Donnees`, `Tests` et `Demo` sont réservés aux essais. Les trois prises Demo démarrent au début du film, sans QTE.

## Preuves et limites

246 chronologies Luau, six cadences, six seuils et scénarios de premier rang avec un à six modèles. Les 25 identifiants et 49 repères de la partition ont été contrôlés. Play local sans profil, copie de la carte, contrôleur de crochetage et règle partagée avec transport local et appuis synchronisés. Résultat de démonstration imposé au premier rang de la boutique pirate. Quatre réussites donnent un affichage de ×100, ×250, ×400, ×550 et ×700. Un raté au deuxième appui conserve ×250. Durée mesurée de 4,001 s dans les deux parcours, puis 4,003 s en 487 pas après la retouche d’ombre. Le fond de caisse est à 0,001 stud du plancher au contact. Sur la petite fenêtre au clavier, le cadran passe de 130 à 104 px et le bouton de 142 à 112 px.

Aucun test serveur, multijoueur, écoute du mix ni validation artistique. Contrôle commun L-953 INCOMPLET, aucune fiche. Réutiliser le parcours commun après raccord. Le plan utile montre le dernier appui, le contact, les quatre silhouettes et le départ en fuite en continu sur le premier rang, avec le son.
