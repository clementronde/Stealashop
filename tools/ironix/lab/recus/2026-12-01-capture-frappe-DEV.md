# Reçu : capture-frappe, DEV, 01/12/2026

- Place DEV 131580149465482 (jeu 10774974820), scripts égaux à main 687fd688 (tailles vérifiées), Play lancé par le chef code avec l'accord de Cantin (01/12 : « tu peux le faire sur dev »).
- Script : `tools/ironix/lab/capture-frappe.luau` (version de ce commit) ; magasin STORE_Z1_Superette, joueur 6 studs devant la vitrine cassée, marche 16 imposée et Speed lue à 0 en mémoire (la sauvegarde DEV, entraînée, empêchait le vigile de se rapprocher), cible d'événement de 1e12 PV, 40 000 de dégâts par coup.

| Config | C0 (dernier coup avant la capture) | C1 (même image, après) | C2 (+1 s) | C3 (fin d'étourdissement, ~+3 s) | Ragdoll |
| --- | --- | --- | --- | --- | --- |
| PROD (NoHitWhenCaught vrai, V2) | compté, t = −0,001 s | refusé « joueur attrapé » | refusé | compté | non |
| DEV (V3, ragdoll) | compté, t = −0,002 s | refusé | refusé | compté | oui |
| OFF (règle d'avant) | compté, t = −0,002 s | compté | compté | compté | non |

Conforme à l'attendu (règle de Cantin du 29/11 : l'ordre des événements côté serveur tranche). Étourdissement : 2,73 à 2,77 s. Capture « coincé, il n'avance plus » dans les trois cas.

Sortie brute : lignes « [LAB capture-frappe] » du Play (gardées dans la conversation du chef code du 01/12).
