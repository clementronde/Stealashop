# ANIM-002 — Passant pirate de la zone 2

- **Statut** : TODO
- **Owner** : animateur ; executant-studio pour les images de Studio
- **Priorité** : P1 (zone 2)
- **Studio requis** : oui, LAB en Edit, jeton LAB, pour les images de contrôle (modèle `PROTO_Passant_Pirate`, `Workspace/_PROTO_PNJ`)
- **Liens** : L-585, L-587, L-589 (passant du marché) ; MAP-002

## Objectif
Les 5 animations du passant pirate (Idle, Walk, Look, Flee, Shout) sont prêtes à publier, contrôlées, au même contrat que le passant du marché.

## Contexte à lire
1. `C:\Users\Charment\AppData\Roaming\Claude\side-session-notes\local_b14426d3-0e04-4bdd-b8e2-0616e2dd8832\passation-chef-anim-2026-12-02.md`, §2 à §4.
2. `paquet-chef-anim-passant-pirate-gilet-2026-12-02.md` (même dossier).
3. Mémoire `anim-check-joints-before-showing` et `guard-anim-pipeline`.

## Étapes
1. Dans `StealAShop-Art/Guards/_scripts/` : `python passants_gen.py Pirate_Idle Pirate_Walk Pirate_Look Pirate_Flee Pirate_Shout`. Vérifier d'abord qu'il ne réécrit pas les données du passant du marché, déjà publiées.
2. Aperçu Blender : `build_anims.py -- Guard video hd dos only=…`, avec `PASSANT=PIRATE`.
3. Images de Studio prises par l'exécutant, les deux épaules en vue.
4. Vidéo de contrôle : 3/4 avant et dos, temps réel puis ralenti ×3, comparaison Studio et aperçu côte à côte (`make_compare.py`, absent de `Guards/_scripts/` au 05/12 : le refaire avec ffmpeg s'il manque).
5. Export `.rbxmx` (groupe Passerby) ; commande de publication pour Clément.

## Contacts déjà acceptés (Chef, 02/12)
- Bretelle `GiletShoulderL` contre la tête : +0,08 sur la vraie forme ronde de la tête R15.
- Racine du bras levé (Flee −0,09, Shout −0,10) : propre à tout bras R15 levé ; à regarder sur les images.

## Livrables
Les 5 `.rbxmx` ; la vidéo ; les images de Studio ; le texte de liaison sans numéro. `Shout` et ses marqueurs (images 8 et 28) ne sont pas au contrat `Animations.Passerby` (Idle, Walk, Look, Flee, L-589) : le demander à Cantin.

## Critères de validation
- Coudes et genoux en flexion seule, poignets à 55° au plus ; pieds au sol, aucun saut d'une image à l'autre.
- Couleurs de l'aperçu lues sur la `HumanoidDescription` (`releve_modele.luau`) ; visage neutre.
- Soudures vers l'extérieur coupées avant tout `PivotTo` d'un clone (`cutOutside`), pivot de l'original vérifié.

## Résultat
_(à remplir par l'agent)_

## Tests
_(texte sans numéro, après la publication et le code)_

## Ressources roblox-ai (05/12)
Note complète : `StealAShop-Art/_Vault/References/roblox-ai/Animation_videos_X_roblox-ai.md` (planches dans `StealAShop-Art/References/roblox-ai/_planches/anim/`). Œuvres à leurs auteurs : technique seulement.

- **Walk** : `2075413164418633932-1.mp4` (Synween, course et marche R15 refaites ; coudes estimés 80-100° en course, buste penché de 10 à 15°, bras opposés aux jambes) ; poses d'un pas dans `motion-references/animation/tutorials--creating-character-animations--LeftStepSequence.png` (Contact, Low, Passing, High). Marche : même squelette, amplitude plus faible.
- **Walk avec le haut du corps à part** : `2078214011770880065-1.mp4` (NOR0i_) : mains jointes devant la poitrine, torse presque immobile, seules les jambes font le cycle (un pas double ≈ 1 s, estimé à 6 i/s). Même principe que `CarryRun`, utile si le passant tient quelque chose.
- **Look et Flee** : `2017377745194405953-1.mp4` (WitheraldZ) : la peur se lit au visage, puis aux mains levées devant la poitrine, coudes écartés ; le regard précède la tête, la tête précède le torse. Ordre à garder : tête, épaules, jambes. Durées non mesurées (vue à 1 i/s).
- **Flee, départ** : `1872626847097475325-1.mp4` (CVswhndja), planche `xanim_1872626847097475325_atterrissage_20ips.jpg` : redressement 6 images, pliage des genoux 3 images, envol 3 images (reconverties à 30 i/s). Un pliage bref avant le départ rend la fuite lisible.
- **Shout** : `2128685430979846608-1.mp4` (lucasda_coolest, expressions) : perso trop petit pour mesurer. Rien à en tirer de chiffré ; garder visage neutre pour l'aperçu (règle du contrat) et poser le marqueur sur l'image de la bouche ouverte au maximum.
- IK : `motion-references/animation/animation--inverse-kinematics--elbow-natural-pose.png` contre `elbow-unnatural-pose.png` pour le contrôle coude en charnière (le Flee et le Shout lèvent un bras : racine du bras à regarder).
- Limites : durées à l'œil, aucune vidéo ne montre un passant R15 de ce type ; à valider sur nos images de Studio.
