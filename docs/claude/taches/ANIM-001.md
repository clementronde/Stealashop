# ANIM-001 — Idle des 14 armes nouvelles (v2)

- **Statut** : TODO (planche prête, attend Clément)
- **Owner** : animateur ; modeles-objets pour la Grip et le piolet ; executant-studio pour poser les ID
- **Priorité** : P2
- **Studio requis** : oui, DEV en Edit, jeton DEV, seulement après la publication par Clément
- **Liens** : L-579, L-581, L-586 ; refus de la v1 par Clément : « certaines ne sont pas sur les épaules »

## Objectif
À l'arrêt, chaque arme nouvelle repose sur l'épaule, sans traverser le corps.

## Contexte à lire
1. `C:\Users\Charment\AppData\Roaming\Claude\side-session-notes\local_b14426d3-0e04-4bdd-b8e2-0616e2dd8832\paquet-chef-anim-idle-14-armes-2026-12-02.md`.
2. Planche `C:\Users\Charment\Documents\StealAShop-Art\Guards\renders\toolidle_revue_2026-12-02\planche_idle_14_armes_2026-12-02.jpg`.
3. Mémoire `anim-tool-body-clearance` et `r15-ik-coudes-poignets`.

## Étapes
1. Le Chef montre la planche : 3 poses sûres, `ToolIdle_ShipOar`, `ToolIdle_Machete`, `ToolIdle_TikiClub`.
2. Pelle, hache de pierre, massue cactus : elles ne se posent qu'avec une Grip de 50° au lieu de 90°, ce qui change aussi leurs coups. Décision de Clément, puis texte de liaison pour Cantin ; contrôle des coups avec `tools/clement/armes_x3_marge_coups.luau`.
3. Piolet : bloqué par son manche courbé de 45° ; question pour modeles-objets (redresser le modèle ou changer la poignée). Son idle ne change pas en attendant.
4. Au oui : export `.rbxmx`, commande de publication pour Clément (dans le paquet), puis ID posés dans les objets `Animation` existants (on remplace l'`AnimationId`, on ne supprime ni ne renomme rien) et registre de la liaison.

## Livrables
Les fichiers `.rbxmx` ; la commande de publication ; le texte de liaison sans numéro (noms, Grip, ID pour le registre).

## Critères de validation
- Manche à 0,02 à 0,12 stud du haut de l'épaule, arme penchée vers l'arrière d'au moins 30°.
- Coudes de 103 à 120°, poignets à 55° au plus, arme à 0,2 stud au moins du buste, du bassin, de la tête, des jambes et du bras gauche.
- Boucle de 2 s, priorité Action, bras droit seul, sans marqueur ; les 6 `ToolIdle` existantes inchangées.

## Résultat
10/12 : choix de Clément « A, the 3 ». On publie seulement `ToolIdle_ShipOar`, `ToolIdle_Machete` et `ToolIdle_TikiClub`. La pelle, la hache de pierre et la massue cactus gardent leur Grip de 90° et leurs coups. Le piolet ne change pas.

Les exports sont relus : boucle, Action, 61 images sur 2 s, aucun marqueur.

Le paquet `paquet-anim-001-idle-3-armes-2026-12-10.md` (dossier des notes) contient :
- la commande de publication ;
- la liaison pour Ironix (contrat, `Config/Tools.IdleFamily`) ;
- le registre, avec les ID à remplir ;
- le test.

**Publiées le 10/12** par Clément, au nom du groupe. Les ID sont dans `StealAShop-Art\Guards\anim_ids_toolidle_epaule_2026-12-10.csv`, au registre de la liaison et dans L-698 (commit 45218ccd) :

| Animation | ID |
| --- | --- |
| `ToolIdle_ShipOar` | 83934583974671 |
| `ToolIdle_Machete` | 103930472025267 |
| `ToolIdle_TikiClub` | 99735752914094 |

**Statut** : la publication est faite. Il reste la pose dans le DEV, par l'exécutant, avec le jeton, dès que Studio sera rouvert :
- créer 3 objets `Animation` neufs dans `ReplicatedStorage/Assets/Animations/Player/`, en remplaçant et en supprimant rien d'autre ;
- vérifier qu'ils se chargent ;
- écrire une ligne au journal de Studio.

Ensuite viennent le code d'Ironix (L-698) et le test de Clément.

## Tests
_(texte sans numéro)_ Clément, PC, jeu DEV : prends tour à tour la rame, la machette et la massue tiki, reste immobile → l'arme repose sur l'épaule et ne traverse ni la tête ni le buste.

## Ressources roblox-ai (05/12)
Note complète : `StealAShop-Art/_Vault/References/roblox-ai/Animation_videos_X_roblox-ai.md` (planches dans `StealAShop-Art/References/roblox-ai/_planches/anim/`). Œuvres à leurs auteurs : on prend la technique, on ne copie rien.

- **À suivre : `x-refs/media/animation/2126042554898719025-1.mp4`** (NothingS_ecial, jeu « arme tenue », batte sur l'épaule). Planche `xanim_2126042554898719025_idle_batte_epaule.jpg`.
  - Main au niveau de l'épaule, avant-bras presque vertical, coude estimé à 105-120° (colle avec 103-120°), bras un peu écarté du flanc.
  - Idle quasi immobile sur 2 s (respiration de ±1° au torse) : une boucle de 2 s sans geste suffit.
  - Vue de face seulement : l'inclinaison de l'arme vers l'arrière n'est pas lisible, à contrôler de profil chez nous.
  - Piège : sa batte touche le casque et la nuque ; chez nous 0,2 stud de marge, donc le manche s'appuie sur le haut de l'épaule.
- **Course avec l'arme** (même vidéo, `…course_batte_8ips.jpg`) : le poing porteur reste collé à l'épaule dans toutes les images, seuls le bras libre, les jambes et le rebond du torse travaillent. Même règle que `CarryRun`.
- **Retour « arme basse → épaule »** (même vidéo, `…pose_batte_vers_epaule_15ips.jpg`, lecture à 15 i/s, durées reconverties à 30 i/s) : descente 14 images, balayage vers l'extérieur 8, montée de l'avant-bras 6, pose sur l'épaule 6, calage avec dépassement de 1 à 2° puis retour 8. Environ 0,9 s de la main basse à l'épaule. Un arc, pas une ligne droite.
- **Épéiste « n'importe quel objet »** (`2079585267808125019-1.mp4`) : poses fondées sur la position de la main, pas sur la forme de l'arme ; avant-bras vertical, objet loin du visage. Bon modèle pour 14 armes avec une Grip chacune.
- Limites : durées estimées à l'œil sur des vidéos compressées (±2 images à 30 i/s) ; aucune vidéo ne donne un angle d'épaule mesuré. Les critères de validation ci-dessus restent la référence.

## Résultat exécutant Studio (10/12, DEV, Edit sans Play)
Statut : READY_FOR_REVIEW. 3 Animation neuves posées dans ReplicatedStorage/Assets/Animations/Player : ToolIdle_ShipOar, ToolIdle_Machete, ToolIdle_TikiClub (IDs de la tâche). Chacune se charge (KeyframeSequenceProvider : 61 images clés, 2,00 s, boucle, priorité Action). ContractChecker : 3 lignes orange « hors contrat 2.4 », 0 rouge. Place v2065.
