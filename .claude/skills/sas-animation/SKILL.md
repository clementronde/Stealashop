---
name: sas-animation
description: Règles durables de Clément pour les animations R15 de Steal a Shop (joueur, outils et armes, vigiles, passants, ouverture des colis, objets exposés) : articulations, outil qui ne traverse pas le corps, marqueurs, priorités, publication au nom du groupe. À utiliser dès qu'on prépare, génère, vérifie, filme ou publie une animation, ou qu'on écrit un brief pour Cantin sur le moment où elle se joue.
---

# Animations R15 : ce que Clément regarde et refuse

Il regarde le détail du mouvement, image par image. Source : `StealAShop-Art/_Vault/Savoir/Gouts_de_Clement.md` (section « Animation » et lignes ANIM-001 à ANIM-003 de l'UI), `_Vault/Animation/Regles_animation.md` (timing, poses, checklist), `Stealashop/CLAUDE.md` (règles d'animation du jeu, contrat `src/shared/Contract/Animations.luau`) et les mémoires du Chef de projet. **Clément fait toutes les animations dans l'éditeur ; Ironix décide quand elles se jouent ; Claude prépare les rigs, les poses, les contrôles et les objets `Animation`**, il ne retouche pas une animation de Clément.

## Mise à jour

Chaque retour de Clément sur ce domaine s'ajoute ici dans le même tour (Toujours / Jamais / Validé, daté), en plus de sa ligne dans Gouts_de_Clement.md. Une nouvelle règle qui en contredit une ancienne la remplace.

## Références

- **Règles et checklist** : `_Vault/Animation/Regles_animation.md` (§ 1 timing, § 2 poses et courbes, § 3 marqueurs, § 5 rig et chaîne, § 6 checklist), `_Vault/Savoir/Recette_Animation.md`, `Pieges_Animation.md`, `_Vault/Animation/Tutos/` (15 fiches), `Benchmark_attaques.md`, `Boucles_objets.md`.
- **Registre des animations publiées** : section 2 de `docs/Liaison-Code-Visuel.md` (nom, emplacement, ID) ; noms, boucles, priorités et marqueurs qui font foi : `src/shared/Contract/Animations.luau`.
- **Chaîne Blender → Studio** : `StealAShop-Art/Guards/_scripts/anim_defs.py` (poses clés partagées), `build_anims.py`, `unbox_gen.py` (IK des mains), `unbox_ik.py`, `worker_gen.py` ; Studio : `tools/clement/guard_anims_import.luau`, `tools/clement/guards_builder.luau` ; brouillons en `ServerStorage/RBX_ANIMSAVES` (jamais supprimés) ; rigs en `ServerStorage/AnimRigs`.
- **Animations validées** : `Unbox_Open` publiée 77342955189651 (ANIM-003) ; passant pirate (Idle, Walk, Look, Flee, Shout, ANIM-002) ; vigiles remixés `Captures/2026-12-10_vigiles_remix/`.
- **Références de mouvement aimées** : `Videos/Benchmarks/2026-12-12_animations_vfx_a_garder/video_2310.mp4` et la vidéo du jeu à 3 000 joueurs (**VFX de l'épée et animation du début**, 12-13/12).
- **Mémoires** : `anim-check-joints-before-showing`, `r15-ik-coudes-poignets`, `anim-tool-body-clearance`, `roblox-bone-anim-top-pose`, `roblox-bone-rename-breaks-anim`, `guard-anim-pipeline`.

## Toujours

### Contrôles mesurés (chaque image, pas seulement aux clés)
- **Coude entre 0 et 125°**, **poignet ≤ 55°**, **mains ≤ 0,08 stud de la prise**, pieds calés, rien sous le sol (26/11) ; coude et genou R15 = une seule rotation (flexion), la torsion passe par l'épaule ou la hanche.
- **Direction du coude** : la pointe va vers le bas et l'extérieur, jamais « coude à l'envers » ni avant-bras détaché du bras (26/11).
- **L'outil et les mains ne traversent jamais le corps** : au moins **0,2 stud** de marge avec buste, bassin, tête, **et les bras** (sauf le manche dans le poing) (26/11, 01/12). La batte « doit aller vers l'avant ». Vue de dessus ou de profil en plus.
- **Sens de l'outil** : marteau, batte, épée : Grip à l'identité ; tournevis, planche, objet dans l'axe du bras : `Tool.Grip = CFrame.Angles(rad(90), 0, 0)`, sinon le poignet casse de 80° ; changer un Grip oblige à relancer le générateur.
- **Contrôle du profil du visage aux poses extrêmes** : une tête trop renversée fait saillir barbe et nez (passant pirate : le cri passe de 22° à 12°, 10/12).
- **Marqueurs et priorités** conformes à `Contract/Animations.luau` ; le marqueur d'impact sur l'image du contact ; aucun marqueur dans la `Boucle` d'un objet ; `CarryIdle` et `CarryRun` en haut du corps, priorité Action.
- **Aperçu avant envoi** : au moins **720 × 840**, vrai trois-quarts avant, **visage visible**, extraction à plus de 10 i/s (`fps=12.5,tile=5x2`) en pleine taille sur chaque boucle, zoom sur chaque coude et genou ; un mur semi-transparent s'il cache les mains. Une planche de petites vignettes ne suffit pas (26/11).
- **Mesurer le brouillon sur une copie du rig en Edit** (`RegisterKeyframeSequence`, `StepAnimations`), accroupi : option `soles` (pieds qui flottent de 0,15 stud).

### Timing et pose
- On compte en **images à 30 i/s** ; coup répété du joueur : contact à l'image 4, récupération longue, image 6 ≈ image 0 ; coup lourd : Impact à 5 ; batte : jusqu'à 23 images ; PNJ qui se voit venir : armé tenu 8 images au moins ; idle d'objet : 4,6 à 5,6 s ; `Walk` 24 images, `Run` 12.
- **Anticipation, contact, dépassement de 1 à 2° puis retour, récupération plus longue que l'armé**, bras 1 à 2 images derrière le buste ; arcs de la main et du bout d'outil sans angle ; atterrissages raides ; centre de gravité au-dessus des pieds ; jamais de pose recopiée immobile au contact.
- **Chaque attaque d'une arme part de la pose où la précédente s'arrête.** Le timing des jeux de combat (M1 de 30 images) est trop lent pour nos coups répétés (veille B).
- **On se retrouve avec Ironix sur un nom** (animation et marqueurs), jamais sur un timing en secondes ; le code charge par nom, jamais par ID.
- **Un coup d'arme n'est jamais changé pour une pose d'attente** : ANIM-001 choix A (10/12) : seulement la rame, la machette et la massue tiki passent sur l'épaule avec la nouvelle idle ; pelle, hache de pierre, massue cactus et piolet ne changent pas.
- **Ouverture d'un colis** (10/12) : on met de côté les animations d'outils (scie, masse…) **sans les supprimer** ; **une seule animation où le perso ouvre le colis** : `Unbox_Open`, il arrache le couvercle à deux mains, 1,3 s, marqueur Impact à l'image 20, mains sur le couvercle ; **il ouvre la caisse, il ne la frappe pas** (14/12). L'animation de la caisse elle-même se fait avec le chef VFX (voir `sas-ouverture`).

### Publication et fichiers
- **Publication au nom du groupe RoundStone Studio** (jamais un compte perso : « Failed to load animation ») ; **sans `Optimize Keyframes`** ; **remplacer l'`AnimationId` de l'objet existant**, jamais le supprimer ni le renommer ; jamais d'objet `Animation` vide (ligne orange du ContractChecker).
- **Modèle animé** : un Humanoid avec un Animator et un dossier `Animations`, **aucun script dedans** ; rig R15 standard pour tout ; **ne jamais renommer un MeshPart ni un os** d'un objet animé sans refaire l'animation ; la pose du haut porte le nom du MeshPart ; FBX à 100× → `ScaleTo` puis nouveau Model.
- **Animations en `.rbxmx` par Open Cloud** quand elles sont générées, mais **Clément publie lui-même** avec la commande donnée (chemin complet entre guillemets) ; chaque animation publiée va au registre de la liaison.
- **Mettre le plan dans la liaison** : « publié par Clément » = la ligne indique nom, emplacement et ID ; le « ça se joue » reste à Cantin.

## Jamais

- **Jamais de coude « buggé »** : avant-bras détaché, coude à l'envers, poignets tordus, 168° / 173° (ouvriers Marteau et Visser, 26/11).
- **Jamais un outil qui traverse le corps, la tête ou le bras** (batte v3, manche de Unbox_Hammer v3, 26/11 ; anciens `Hit_Heavy_*`, 01/12).
- **Jamais envoyer une vidéo d'animation sans avoir regardé chaque articulation** en pleine taille (26/11).
- **Jamais changer les coups d'une arme pour une pose d'attente** (10/12).
- **Jamais un script dans un modèle animé** ; jamais un ID dans le code ; jamais une publication sur un compte perso.
- **Jamais contact « figé »** (pose de l'Impact recopiée immobile, `Unbox_Hammer` v3d, `Unbox_Drill` v4b) ; **jamais un arrêt écrit dans l'animation** pour un coup du joueur (réservé aux PNJ).
- **Jamais supprimer `ServerStorage/AnimRigs` ni `RBX_ANIMSAVES`**.
- **Jamais lancer un Play** sans l'accord de Clément (règle du projet).
- **Jamais de figurants immobiles** : les pirates PROTO, lutins et pingouin immobiles ont été retirés (12/12) ; un PNJ joue ses animations.

## Validé

- **10/12** : **`Unbox_Open`** (ANIM-003, « Yes, publish », publiée au nom du groupe 77342955189651) ; **passant pirate** (ANIM-002) choix B : cri à 12°, 5 animations publiées après l'avant/après ; idle des armes sur l'épaule (choix A d'ANIM-001) ; vigiles remixés (« Yes, put them in »).
- **14/12** : l'animation de la boîte de l'ouverture d'Astra v7 (« animation de la boîte OK » : deux mains, couvercle qui résiste, bonds, fragments).
- **Références aimées** : VFX de l'épée et animation du début du jeu à 3 000 joueurs (12/12) ; `video_2310.mp4` (13/12).
- Les règles déduites (coude 0-125°, poignet ≤ 55°, 0,2 stud) sont dans `Savoir/Recette_Animation.md`.

## Check-list avant d'envoyer à Clément

1. Durée, `Impact` et tenue conformes à `Regles_animation.md` § 1 et à `Config` ; priorité, boucle et marqueurs conformes à `Contract/Animations.luau`.
2. **Coudes 0-125° et genoux** vérifiés à chaque image (script) et à l'œil sur les images extraites à plus de 10 i/s ; pointe du coude vers le bas et l'extérieur.
3. **Poignets ≤ 55°**, mains ≤ 0,08 stud de la prise, Grip dans le bon sens, rendu avec le vrai outil.
4. **Outil à 0,2 stud au moins** du buste, du bassin, de la tête et des bras ; vue de dessus ou de profil jointe.
5. Pieds calés, rien sous le sol, centre de gravité au-dessus des pieds.
6. Pose finale = début (boucle) ou pose qui reprend ; chaque attaque part de la pose d'arrivée de la précédente.
7. Profil du visage vérifié aux poses extrêmes (tête, barbe, nez).
8. Vidéo ≥ 720 × 840, trois-quarts avant, visage visible, image du marqueur signalée, extraction image par image jointe.
9. Aucune animation d'outil supprimée ; aucun coup d'arme changé pour une pose d'attente.
10. Nom de l'objet `Animation`, dossier, `AnimationId` à remplacer (pas de suppression) et registre de la liaison prêts ; commande de publication au nom du groupe donnée à Clément.
11. Ce qui n'est pas vérifié (rendu en Play, rendu à la vraie vitesse) est dit.
