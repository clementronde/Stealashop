# Lot Q « tuto court » (22/12) : tuto à 8 consignes (L-995 point 5, L-997)

Base 8a2363f1, code à d4fc64ee. Statut : Codé, Vérifié auto. Éteint partout : `TutorialShort = false`, `TutorialShortDev = false`. Rien poussé, rien écrit dans Studio, aucun Play.

## Ce qui est codé

- **8 textes V0 dans un seul bloc**, `Config/Tutorial.Short` : Clément les change là, sans toucher au code. Le bloc contient aussi le texte de secours du saut, les 2 lignes secondaires neuves, le délai de 2 s et l'ordre des coches.
- **Étapes du serveur, clés internes, flèches, rectangles, conditions de passage : inchangés.** Seul le texte est remplacé, d'après la clé (`Shared/TutorialV4`, `shorten`).
- **Consigne 4** : la main est tout de suite sur la case. Manette : « PRESS R1 FOR YOUR ITEM » reste.
- **Saut** : RUN ON THE TREADMILL reste 2 s après la fin des 5 s, puis JUMP TO GET OFF THE TREADMILL jusqu'à la descente. Un joueur qui remonte exprès sur le tapis à l'étape 7 voit le texte du saut tout de suite.
- **Une coche par consigne**, 12 sur le parcours complet. Plus de coche au premier coup sur la vitre ; celle du tapis vient à la descente.
- **STEAL ANOTHER ITEM** reste aux étapes 5 et 7 quand il n'a plus d'objet. Au second vol, c'est BREAK THE WINDOW. Les autres textes de circonstance ne changent pas.
- **Mesures** : les actions du tuto portent « V4Short » au lieu de « V4 » (tapis : « V4Short5s »). `HitTried` et `HitAccepted` n'envoient jamais leur étiquette, avant comme après : ces deux-là se comparent par date.

**Hors de mes fichiers** : une ligne (et son commentaire) dans `TutorialController.cheerStep`. Sans elle, le son d'étape sonnait au premier coup et à la fin des 5 s de tapis, alors que la consigne continue.

L'interrupteur a besoin du tuto v7. Le secours du saut dépend de `TutoJumpHint`, et la consigne « touche ta case » de `TutoHotbarOnSafe` : les deux sont allumés aujourd'hui.

## Preuves

- **Banc neuf `tutocourt2212`** (ajouté au lanceur) : 397 vérifications, 0 échec. Il joue le vrai `TutorialV4Controller` image par image dans un faux Roblox. Attendus écrits à la main.
  - Allumé : parcours complet au tactile, à la souris et à la manette ; avec et sans `SubLabel` (la souris : sans seulement) ; secours du saut ; reprise aux étapes 1 à 7 et au second vol ; 8 cas de circonstance.
  - Coupé : les textes d'aujourd'hui.
- **12 mutants sur 12 rouges** (`MUTANTS=1`).
- **Coupé comparé à la base** : 68 lignes de relevé (textes, clés, main, case, barre, coches, sons) identiques entre 8a2363f1 et ce lot.
- **Voisins verts** : tutojump 50, debut2212 422, hud2212 190, publicationpaires.
- **Voisins rouges, journaux identiques à la base** : tutov4 (44 échecs), tutov7 (5), tutogift (5), p1tuto (15), tutohotbar (1). Les deux derniers ne sont pas dans la liste des rouges anciens de `commun.md`, mais l'étaient déjà sur la base.
- **Typecheck** : 28 / 1 des deux côtés, aucune différence.

**Ce que le banc ne montre pas** : les étapes et indices du serveur y sont rejoués à la main, d'après `TutorialService` ; le vrai serveur ne tourne pas avec l'interrupteur allumé. Personne n'a vu le rendu, ni la main sur la vraie barre au téléphone.

## V0 à confirmer

| Valeur | Raison |
| --- | --- |
| STEAL THE ITEM, COLLECT YOUR CASH | textes neufs de la note, à valider par Clément |
| « UNLOCKS IN {n}s » sous DISPLAY YOUR ITEM | proposée par la note ; le tuto v7 n'avait pas de ligne à cet endroit |
| Étiquette « V4Short » | courte, distincte de « V4 » |
| Remonté sur le tapis à l'étape 7 : texte du saut sans attendre 2 s | RUN ON THE TREADMILL y serait faux, c'est déjà fait |
| Pas de coche autour d'un texte de circonstance | le joueur n'a rien fini de plus |

## Demande à Clément

1. Valider ou changer les textes de `Config/Tutorial.Short.Texts` (21 caractères au plus pour les 8).
2. Poser `SubLabel` (TextLabel) dans `StarterGui/UI_TutorialObjective/Root`, sous `ObjectiveLabel`. Facultatif : sans lui, le secours du saut suffit. Dès qu'il est posé, le tuto actuel montre aussi « THEN JUMP TO GET OFF » et « $3 / $110 ».

## Reste

- Allumer `TutorialShortDev`, puis `TutorialShort`, dans la mise à jour suivante, après l'accord de Clément. Pas dans la même version que le cadeau tôt et les prix du début, sinon les courbes ne se comparent pas.
- Réserve (`docs/claude/RESERVE-prochaines-MAJ.md`) : ligne `TutorialShort` à ajouter par le chef, fichier hors de mon lot.
- C'est la première minute du joueur : un passage humain sur un profil neuf, au téléphone, avant la PROD. À regarder : touche-t-il la case à la consigne 4, et descend-il du tapis ?
