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
