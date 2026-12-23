# Lot gestese : les trois gestes du bouton E (L-996, 23/12)

Statut : Codé · Vérifié auto (hors Studio) · Validé : non, aucun Play · En PROD : non (`PromptDynamic` éteint, DEV seul). Rien n'est poussé.

## Ce qui change pour le joueur (DEV)

- Le bouton E grossit en entrant (0,6 → 1 en 0,15 s), s'écrase tant qu'on tient l'appui (× 0,92), sursaute quand l'action part (× 1,15 → 1), toujours depuis son centre.
- La taille du billboard, la zone à toucher et le départ de l'action ne changent pas.
- Pas de nouvel interrupteur : `PromptDynamic` coupe tout, comme avant.

## Valeurs

Clément a répondu « avec ces durées » ; celles qui manquaient dans la liaison sont dans ses aperçus `tools/clement/uifx/uifx_prompt.luau` et `uifx_hold.luau`, reprises telles quelles dans `Config/PromptDynamic.Gestures`. Rien n'a été pris dans `Config/UiMotion`.

| Geste | Valeur | Durée, courbe |
| --- | --- | --- |
| Entrée | 0,6 → 1 | 0,15 s, Back Out |
| Appui | × 0,92 | 0,05 s, Quad Out |
| Relâché trop tôt | → 1 | 0,1 s, Back Out |
| Action partie | 1,15 → 1 | 0,15 s, Quad Out |

## V0 à annoncer

- Aspect de Roblox (tant que `BB_Prompt` n'est pas posé), clavier et manette : la touche ne grandit plus de 33 % pendant l'appui, sinon l'écrasement ne se verrait pas. Au doigt elle grandit toujours de 60 %, pour que l'anneau dépasse du doigt.
- Invite sans maintien (`HoldDuration` 0) : de mémoire de l'API, à voir en jeu, Roblox n'annonce pas de début d'appui ; seul le sursaut se joue.
- Invite montrée de nouveau pendant sa sortie, ou changement de manette : elle finit depuis sa taille du moment, sans regrossir.
- La sortie reste le fondu de 0,18 s ; la sortie en rapetissant de l'aperçu (→ 0 en 0,08 s) n'a pas été demandée.

## Comment

`Look` met tout le dessin dans un cadre `Stage` plein billboard, ancré au centre, avec un `UIScale` ; la zone à toucher reste dehors. L'échelle est recalculée à chaque image par la fonction qui tournait déjà, sans tween : rien ne peut rester bloqué. Coût : un calcul de courbe par invite pendant 0,05 à 0,15 s, aucune écriture d'échelle au repos.

## Preuves

- Banc `boutone2212` complété : 116 vérifications, 0 échec (allumé 100, coupé 5, 11 mutants rouges dont 5 nouveaux : entrée, échelle bloquée, sursaut, zone à toucher, largeur). Cas joués : maintien long, appuis rapides, appui et relâchement dans la même image, joueur qui s'éloigne, invite cachée pendant l'appui, cible qui change, doigt, manette.
- Voisins verts : bigprompt, manette1812, centreui, feedback, perfclient2212, lotl1612. Typecheck 28 / 1, aucune erreur nouvelle.
- Non vérifié : Studio n'avait aucune place ouverte. Ni le rendu réel, ni la présence de `BB_Prompt` dans la place, ni la netteté du texte pendant le geste.

## À regarder en jeu

Avec T-903, rien de plus : tenir puis lâcher trop tôt, tenir jusqu'au bout, de près et de loin.

## Pour Clément

Son `BB_Prompt` reçoit les gestes sans rien ajouter. `Card` doit être au centre du billboard : c'est de là que le dessin grossit.
