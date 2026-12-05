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
_(à remplir par l'agent)_

## Tests
_(texte sans numéro)_ Clément, PC, jeu DEV : prends tour à tour la rame, la machette et la massue tiki, reste immobile → l'arme repose sur l'épaule et ne traverse ni la tête ni le buste.
