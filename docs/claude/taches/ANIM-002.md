# ANIM-002 — Passant pirate de la zone 2

- **Statut** : READY_FOR_REVIEW (10/12 soir : tout livré ; reste le test humain T-667 et la réponse de Cantin sur `Shout`, L-705)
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
Fait le 10/12 (rien publié, rien commité, `src/` intact ; Studio non connecté à la session, aucune image de Studio prise).
- `passants_data.py` régénéré pour les 5 Pirate. Avant/après : les 4 `Marche_*` publiées et `Pirate_Idle`/`Pirate_Walk` identiques ; `Pirate_Look`, `Pirate_Flee`, `Pirate_Shout` changent (poses du 02/12). Sauvegarde : `Guards/_scripts/passants_data_avant_anim002.py`.
- Contrôles image par image (30 i/s) : coudes 96° au plus, poignets 0°, genoux 110° au plus, torsion coude/genou 0°, pieds au sol (Flee : petit vol de 0,08 comme le passant du marché), sauts 42° au plus, boucles propres. Contacts restants : ceux acceptés le 02/12 (bretelle/tête, racine du bras levé Flee −0,09 et Shout −0,10).
- Aperçu Blender (`PASSANT=PIRATE`) 720 × 840, 3/4 avant et dos ; planches 15 i/s en pleine taille dans `Guards/renders/anim002_planches/`, regardées : aucun vide ni chevauchement aux coudes et aux genoux.
- 5 `.rbxmx` : `StealAShop-Art/Guards/Anims_Passant_Pirate_2026-12-10/Passant_Pirate_{Idle,Walk,Look,Flee,Shout}.rbxmx` (Shout : marqueurs `Shout` aux images 8 et 28).
- Vidéo : `StealAShop-Art/Guards/renders/passant_pirate_apercu_2026-12-10.mp4` (42 s, 3/4 avant et dos, temps réel puis ralenti ×3, contrôles à l'écran).
- Script pour l'exécutant : `tools/clement/anim002_passant_pirate_images.luau` (6 prises Walk image 6 et Shout image 8 : avant, avant gauche, dos ; `cutOutside` et contrôle du pivot de l'original).
- Commande de publication et texte de liaison : paquet `paquet-anim-002-passant-pirate.md` (dossier de notes de la session).
- Reste : images de Studio (jeton LAB), comparaison côte à côte (`make_compare.py` absent, à refaire avec ffmpeg), oui de Clément, publication.
- Question pour Cantin : `Shout` et ses marqueurs ne sont pas dans `Animations.Passerby`.


### Suite du 10/12 (après-midi et soir)
- Images de Studio prises par l'exécutant (6 prises du LAB) : script `anim002_passant_pirate_images.luau` corrigé pour les accessoires reliés par `AccessoryRigidConstraint`. Comparaison côte à côte : `Guards/renders/passant_pirate_apercu_vs_studio_2026-12-10.jpg`, identique à l'aperçu.
- Choix de Clément « B » : tête du `Shout` renversée de 22° à 12° (barbe en bec). Coude au repos ramené de 60° à 40°, sinon l'avant-bras entrait dans la tête. Seul le `Shout` est réexporté, timing et marqueurs inchangés. Planche avant/après : `Guards/renders/passant_pirate_shout_tete12_avant_apres_2026-12-10.jpg` ; vidéo à jour `passant_pirate_apercu_2026-12-10_shout12.mp4`.
- Publiées par Clément au nom du groupe (CSV `Guards/anim_ids_passant_pirate_2026-12-10.csv`) :

  | Animation | ID |
  | --- | --- |
  | Idle | 107772907246982 |
  | Walk | 100560622879572 |
  | Look | 102642191753442 |
  | Flee | 75463302969872 |
  | Shout | 83759965714825 |

- Modèle porté dans le DEV (v2073) : `ReplicatedStorage/Assets/Passersby/Models/NPC_Passerby_Z2_01`, au contrat du Z1 (Humanoid, Animator, 5 accessoires `ACC_Pirate_*`, dossier `Animations` avec les 5 objets, aucun script). Le modèle est rebâti par `tools/clement/pnj_z2_passant_pirate_dev_ranger.luau`, en DRY_RUN par défaut, avec les valeurs exactes du prototype du LAB (relevé `anim002_signature_LAB_2026-12-10.txt`). Signature de la tenue identique au LAB : 282276984.
- Le prototype du LAB a des accessoires redimensionnés par Roblox (gilet 1,94 × 1,72 au lieu de 2,0 × 1,62, etc.). `Guards/_scripts/passants_model.txt` est mis à jour avec ces valeurs ; l'ancien est gardé dans `_avant_shout12_2026-12-10/passants_model_v119.txt`.
- Contacts refaits sur ce modèle :
  - le seul contact nouveau est le bord haut du gilet sur la nuque, quand la tête part en arrière : Look −0,03, Flee −0,04, Shout −0,07 (Idle et Walk : aucun) ;
  - c'est la moitié du Shout à 22° des images du LAB, où rien ne se voyait ;
  - les animations restent publiées telles quelles. Si ce bord se voit en jeu, c'est le gilet qu'on retouche, pas l'animation.
- ContractChecker : une ligne « `Shout` hors contrat 2.4 », qui partira quand Cantin aura répondu (L-705).
- Liaison : L-705 ; test : T-667.

## Tests
- Clément regarde la vidéo d'aperçu (puis la comparaison avec Studio) et dit oui ou non.
- Après la publication et le code, en jeu dans la zone 2 : le passant tangue en marchant, les pieds au sol ; au bruit de la vitre il se tourne et montre du doigt ; en fuite il lève les bras sans que le bras levé traverse visiblement le gilet ; si `Shout` est joué, un son tombe sur chaque poing levé.

## Ressources roblox-ai (05/12)
Note complète : `StealAShop-Art/_Vault/References/roblox-ai/Animation_videos_X_roblox-ai.md` (planches dans `StealAShop-Art/References/roblox-ai/_planches/anim/`). Œuvres à leurs auteurs : technique seulement.

- **Walk** : `2075413164418633932-1.mp4` (Synween, course et marche R15 refaites ; coudes estimés 80-100° en course, buste penché de 10 à 15°, bras opposés aux jambes) ; poses d'un pas dans `motion-references/animation/tutorials--creating-character-animations--LeftStepSequence.png` (Contact, Low, Passing, High). Marche : même squelette, amplitude plus faible.
- **Walk avec le haut du corps à part** : `2078214011770880065-1.mp4` (NOR0i_) : mains jointes devant la poitrine, torse presque immobile, seules les jambes font le cycle (un pas double ≈ 1 s, estimé à 6 i/s). Même principe que `CarryRun`, utile si le passant tient quelque chose.
- **Look et Flee** : `2017377745194405953-1.mp4` (WitheraldZ) : la peur se lit au visage, puis aux mains levées devant la poitrine, coudes écartés ; le regard précède la tête, la tête précède le torse. Ordre à garder : tête, épaules, jambes. Durées non mesurées (vue à 1 i/s).
- **Flee, départ** : `1872626847097475325-1.mp4` (CVswhndja), planche `xanim_1872626847097475325_atterrissage_20ips.jpg` : redressement 6 images, pliage des genoux 3 images, envol 3 images (reconverties à 30 i/s). Un pliage bref avant le départ rend la fuite lisible.
- **Shout** : `2128685430979846608-1.mp4` (lucasda_coolest, expressions) : perso trop petit pour mesurer. Rien à en tirer de chiffré ; garder visage neutre pour l'aperçu (règle du contrat) et poser le marqueur sur l'image de la bouche ouverte au maximum.
- IK : `motion-references/animation/animation--inverse-kinematics--elbow-natural-pose.png` contre `elbow-unnatural-pose.png` pour le contrôle coude en charnière (le Flee et le Shout lèvent un bras : racine du bras à regarder).
- Limites : durées à l'œil, aucune vidéo ne montre un passant R15 de ce type ; à valider sur nos images de Studio.
