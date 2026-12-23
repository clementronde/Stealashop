# Trois demandes de Clément de la nuit (L-1009 point 1, L-1013, L-1014)

Branche `worktree-agent-a37423dd4e870e583`, partie de c1189f93. Rien de poussé ni de fusionné : à présenter à Cantin d'abord.
Chaque commit de code se fusionne seul (vérifié par `git merge-tree` pour le 2e et le 3e, sans conflit). Ce rapport a son commit `Docs :` à part.

| Demande | Commit | Statut | Interrupteur |
| --- | --- | --- | --- |
| L-1009 (1), caméra du crochetage | f9847dde | Codé · Vérifié auto | aucun (module de Clément) |
| L-1013, carte « caisse rare » | 080dbbdc | Codé · Vérifié auto | `BoxAnnounceCard` true / true |
| L-1014, cartes Unlocked v5 | afded799 | Codé · Vérifié auto | `UnlockCardsV5` true / true |

## 1. Caméra du crochetage

- `ShelfOpen/V29/Rendu.luau` remplacé tel quel. Empreinte du dépôt : 255ed4a9…, celle annoncée ; ancien fichier : 98ba0246….
- Le diff ne touche que `paintPick` et le début de `paint` : 2 lignes remplacées, 6 ajoutées, toutes sur le recul.
- Ancien et nouveau module joués côte à côte (crochetage 3 s, puis film de 1,6 kg), « sommet » = haut de la caisse, 1 = bord de l'écran :

| Hauteur de la caisse | Images différentes | Sommet avant → après | Distance avant → après |
| --- | --- | --- | --- |
| 1 à 2,7 studs | 0 | inchangé | 7,4 → 7,4 |
| 3,5 studs | crochetage, puis film jusqu'à 0,9 s | 1,28 → 0,87 | 7,4 → 9,5 |
| 5,4 studs | crochetage, puis film jusqu'à 0,9 s | 2,40 → 0,87 | 7,4 → 14,7 |

- **Deux bancs changent d'attente** : `v29selection` compare Rendu à V29-Camera, contrôle l'empreinte annoncée et que seul le recul change ; `l953casse` connaît la nouvelle empreinte.
- Pas d'interrupteur : revenir en arrière = annuler le commit.
- Pas prouvé : les vrais murs autour d'une grande caisse, vus de 14 studs. `filmease` est vert, mais sa scène ne contient pas ce cas.

## 2. Carte « caisse rare »

- Légendaire, Mythique et Secret : `BoxCard` à la place de `Banner`, même file, seuils, durées (4 s ; aube 5 s), entrée et sortie. La carte n'a pas d'attribut `Appear` : le code lui prête celui du bandeau, puis le retire.
- Divin, une image ou un élément manquant : le bandeau.
- La rareté et la zone ne sont pas envoyées à part par le serveur : le client les relit dans l'icône et le texte reçus, avec les modèles de `Config/Announce`. Zone illisible : le bandeau. Un argument de plus au remote serait plus direct, mais `Shared/Announce` était hors de mon périmètre.
- Choix V0 : à l'aube, `Message` et `Detail` défilent ensemble, et leur contour s'efface aussi.
- Vu au passage, pas touché : le bandeau n'efface pas le contour de son texte à cette sortie. À regarder en jeu.

## 3. Cartes Unlocked v5

- Les six points de la note sont codés. L'écran de Clément est remis comme posé avant chaque carte.
- **Deux écarts avec sa note, à valider** :
  - arme : la puissance montrée est celle de la boutique d'armes (bonus des anciennes auras compris), pas `Tools.Power`. Wrench : 10, comme en boutique, au lieu de 5 ;
  - tapis : le gain est × trail × gamepasses, comme le panneau du tapis, au lieu du gain brut. Sans trail ni gamepass : « +6/s », son exemple.
- Pas fait : le facultatif (nom en capitales, « LEVEL 2 »).
- **Complément** (note corrigée le 23/12, seul changement : le nom des icônes de tapis) : la carte du tapis prend le Decal `UI_Icon_Treadmill_<Variante>` du niveau proposé, avec la règle de `MachineVariantService`. Pas encore dans le DEV : l'image de l'écran reste, sans message ni ligne rouge. Les niveaux 27 à 31 (zones 8 à 12, fermées) n'ont pas d'icône dans la liste de Clément : même repli.
- `unlockv5` après ce complément : 211 vérifications, 0 échec, 14 mutants vus ; niveaux 2 à 25 aujourd'hui, 26 à 31 avec les zones 7 à 12 ouvertes dans une copie.

## Bancs et typecheck

- Commit 1 : v29selection, filmease, l953casse, l953film, crochetfilm, audio61, v29qte : 7 SUCCES, « Validation : OUI » (`.lancements-bancs/20261223-011640-f9847dde`).
- Bancs neufs, lancés directement : `boxcard` 182 vérifications, 0 échec, 11 mutants vus ; `unlockv5` 135 vérifications, 0 échec, 13 mutants vus. Passes on, prod et coupé.
- Voisins sur afded799 (`20261223-013550-afded799`) : 11 SUCCES sur 14 (grandeannonce, fileannonces, panneaux1612, retour2212, dixminutes, a254, l880, poses2417, adminf2r, protocole1612, cassecolis), donc « Validation : NON ». Les 3 rouges existaient avant ma branche :
  - a312 : les mêmes 17 écarts de contrat sur 05841475, un ancêtre de ma base. Le banc compare à un ancien contrat ; `UI_Announce` y était déjà rouge et compte maintenant aussi les 6 noms de `BoxCard` ;
  - a475 : son faux StatsService s'arrête sur `SetJumpFactor`, déjà rouge sur 05841475 ;
  - bandeaux : 1 contrôle de texte (« Next Zone : descend ») sur TreadmillGoalController, que je n'ai pas touché ; la ligne qu'il cherche n'existe déjà plus dans c1189f93 (panneau par appareil, L-1005).
- Typecheck : 28 / 1 avant et après, aucune nouvelle erreur, 0 require inconnu.
- **À la fusion**, ajouter à la fin de `BANCS=(` dans le lanceur (pas fait : la suite en cours ne trouverait pas les scripts) :

```
	"boxcard:$REPO/tools/ironix/bancs/boxcard-banc/run.sh:$REPO" # 23/12 (L-1013) : carte des caisses rares
	"unlockv5:$REPO/tools/ironix/bancs/unlockv5-banc/run.sh:$REPO" # 23/12 (L-1014) : cartes Unlocked v5
```

## À regarder en jouant (aucune fiche T-)

- Crocheter une Mythique de zone 6 : caisse entière, pas de mur devant, passage au film sans saut.
- Une annonce de l'aube : la carte entre, le texte défile, elle part.
- Acheter une arme, un trail et un niveau de tapis depuis le bandeau.

## Questions

1. Cantin : les nombres du bandeau sont ceux de la boutique d'armes et du panneau du tapis. Je recommande de les garder, sinon le joueur lit deux valeurs différentes pour la même chose. D'accord ?
2. Clément : `BoxCard` est posée à 42 % de la hauteur, donc au milieu de l'écran pendant 4 à 5 s, alors que le bandeau est tout en haut. C'est voulu ?
3. Clément : quand plusieurs caisses arrivent ensemble, la carte ne dit pas leur nombre, comme prévu dans L-1013. On garde ?

## Pour Clément

Tes trois demandes sont codées, pas encore dans le jeu : Cantin doit d'abord les voir. Ta caméra est importée telle quelle : une caisse de 2,7 studs ou moins donne exactement les mêmes images, et les grandes tiennent dans l'écran au crochetage. La carte des caisses rares remplace le bandeau pour Légendaire, Mythique et Secret, avec la même entrée et la même sortie. Les cartes Unlocked montrent la valeur d'avant et la nouvelle, prennent la couleur du trail et passent à « OWNED! » à l'achat. Deux nombres diffèrent de ta note : la puissance de l'arme est celle de la boutique d'armes, et le gain du tapis celui de son panneau, pour que le joueur lise partout la même valeur. Une question : ta carte `BoxCard` est posée au milieu de l'écran (42 % de la hauteur), alors que le bandeau est en haut ; c'est voulu ? Les icônes de tapis sont branchées sous le nom `UI_Icon_Treadmill_<Variante>` : elles apparaîtront dès que tu les auras posées dans le DEV.
