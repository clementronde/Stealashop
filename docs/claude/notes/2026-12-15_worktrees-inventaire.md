# Inventaire des worktrees de C:\StealAShop (lecture seule, 15/12/2026 vers 19 h 40)

## Résumé chiffré

- `git worktree list` : **334 entrées** = dépôt principal + **333 worktrees** : 294 sous `.claude/worktrees/`, 38 sous `C:\StealAShop\agents\` (worktrees de fusion/lots du chef code), 1 hors dépôt (`...\scratchpad\mainwt`, scratchpad d'une autre session). **Aucun orphelin** (tous les dossiers de `.claude/worktrees/` sont dans la liste), **aucun « prunable »** selon git, aucun dossier manquant, aucun stash.
- **Taille réelle totale : ~270 Go** (somme des tailles de fichiers ; mesure Python `scandir`, pas `du`, pour une seule passe ; taille apparente, l'allocation NTFS est au plus quelques % au-dessus). Détail : worktrees 241 Go + dépôt principal hors worktrees 29.3 Go (dont `.lancements-bancs/` 18,7 Go ignoré, ~0,6 Go de vidéos suivies). Disque C: : 953 Go, 460 Go utilisés, 493 Go libres.
- **Chaque worktree pèse ~0,74 à 0,78 Go** : c'est une copie complète de l'arbre suivi (dont ~150 Mo de vidéos suivies par git, ~0,47 Mo de copies `.avant-*` suivies). Le contenu propre (non suivi ou ignoré, hors `.claude/settings.local.json`) ne représente que **2.9 Mo** au total sur les 333 : le reste est reconstituable depuis git.
- Répartition : cat. 1 = 6 ; cat. 2 = 182 ; cat. 3 = 59 ; cat. 4 = 3 ; cat. 5 = 82 ; cat. 6 = 0 ; cat. 7 = 1.
- **Verrous** : 3 worktrees verrouillés (`claude agent ... (pid 60848)`, pid = le `claude.exe` en cours) : exactement les 3 agents actifs. Les 330 autres ne sont pas verrouillés.
- **Balayage natif (cleanupPeriodDays = 30 par défaut ; aucun réglage trouvé dans `.claude/settings*.json` ni `~/.claude/settings.json`)** : 248 worktrees sous `.claude/worktrees/` seraient éligibles (184 Go), à partir du 2027-01-03 (supposé : âge = dernière modification de l'arbre), les 46 autres sont gardés par la règle « travail dedans ». 76 d'entre eux contiennent des rapports `agents/` ignorés (1.1 Mo) qui seraient perdus.

## Catégories : définitions, effectifs, espace

Un worktree relevant de plusieurs catégories est classé dans la plus prudente (ordre : 1 > 3 > 4 > 5 > 7 > 2) ; les catégories secondaires sont dans la colonne « aussi ».

| Cat. | Sens | Nb | Taille (Go) | Récupérable sans perte | Récupérable après tri |
|---|---|---|---|---|---|
| 1 | Travail actif (3 agents verrouillés + bougé depuis 2 h) | 6 | 4.7 | 0 | 0 (ne pas toucher) |
| 2 | Terminé et intégré (ancêtre de main, rien de non commité ni de notable) | 182 | 133.5 | 134 Go (réf. git suffit) | - |
| 3 | Commits locaux absents de main/origin/main | 59 | 39.7 | 0 | 40 Go |
| 4 | Modifications non commitées | 3 | 0.8 | 0 | 1 Go |
| 5 | Non suivis / ignorés notables (rapports `agents/`, copies `.avant-*`, notes) | 82 | 61.4 | 0 | 61 Go |
| 6 | Manifestement inutiles (orphelins vides, caches seuls) | 0 | 0.0 | 0 | 0 |
| 7 | Incertain | 1 | 0.8 | 0 | 1 Go |

Notes sur la récupération : pour la catégorie 2, rien à perdre (rien de non commité, branche ancêtre de `main`) ; la branche locale `worktree-agent-*` peut rester ou être supprimée ensuite. Pour 3/4/5, « après tri » : la plupart des 58 branches avec commits sont probablement des essais fusionnés autrement (cherry-pick/squash) ou abandonnés, mais cela ne se voit pas par git seul. Le gros du poids (~0,74 Go par worktree) est de l'arbre suivi, donc récupérable sans perte de données dès que les commits et les quelques fichiers non suivis sont mis à l'abri.

## Le détail utile par catégorie (hors catégorie 2)

### Catégorie 1 : Travail actif (3 agents verrouillés + bougé depuis 2 h)

| Dossier | Branche | Commit | Dernier commit | Dernier fichier | Go | hors main | sur remote | modif. | non suivis | ignorés | exemples | aussi |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| agent-a72cc2c4049bf178d | worktree-agent-a72cc2c4049bf178d | 718f9085 | 2026-12-15 | 2026-12-15 19:22 | 0.78 | 0 | non | 0 | 0 | 1 | agents (0.0 Mo) | 5 |
| agent-a7a653056fbf95276 | worktree-agent-a7a653056fbf95276 | d4d9fe1e | 2026-12-15 | 2026-12-15 18:19 | 0.78 | 0 | non | 0 | 0 | 1 | agents (0.0 Mo) | 5 |
| agent-abd32ca56b4773547 | worktree-agent-abd32ca56b4773547 | 1de69f3e | 2026-12-15 | 2026-12-15 19:13 | 0.78 | 0 | non | 0 | 0 | 1 | agents (0.0 Mo) | 5 |
| agent-af506dc7475401065 | worktree-agent-af506dc7475401065 | 1e3a7bdd | 2026-12-15 | 2026-12-15 18:26 | 0.78 | 0 | non | 0 | 0 | 1 | agents (0.0 Mo) | 5 |
| agent-af94adfa5b864eaf5 | worktree-agent-af94adfa5b864eaf5 | ee731c9d | 2026-12-15 | 2026-12-15 19:22 | 0.78 | 0 | non | 0 | 0 | 1 | agents (0.0 Mo) | 5 |
| agent-aff1a1788e5c30171 | worktree-agent-aff1a1788e5c30171 | 1a01ca73 | 2026-12-15 | 2026-12-15 19:23 | 0.78 | 2 | non | 0 | 0 | 1 |  | agents (0.0 Mo) | 3,5 |

### Catégorie 3 : Commits locaux absents de main/origin/main

| Dossier | Branche | Commit | Dernier commit | Dernier fichier | Go | hors main | sur remote | modif. | non suivis | ignorés | exemples | aussi |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a313 | agents/a313 | 62d26884 | 2026-11-23 | 2026-12-04 18:19 | 0.47 | 1 | non | 0 | 0 | 0 | Code : audit L-293 (boutiques en éventail, tournées d'un angle quelcon |  |  |
| a433 | agents/a433 | cd314869 | 2026-11-24 | 2026-12-04 18:19 | 0.56 | 3 | non | 0 | 0 | 0 | Merge remote-tracking branch 'origin/main' into agents/a433 |  |  |
| a455 | agents/a455 | 05962114 | 2026-11-25 | 2026-12-04 18:19 | 0.60 | 1 | non | 0 | 0 | 0 | Code : onglets de MUTATIONS de l'Index de nouveau au contrat (L-333) |  |  |
| a456 | agents/a456 | 5e2fe958 | 2026-11-25 | 2026-12-04 18:19 | 0.60 | 1 | non | 0 | 0 | 0 | Code : le propriétaire ne traverse plus que sa porte, ses murs invisib |  |  |
| a457 | agents/a457 | 6f88c633 | 2026-11-25 | 2026-12-04 18:19 | 0.60 | 2 | non | 0 | 0 | 0 | Code : annonce de l'aube 5 s puis sortie qui défile, les autres annonc |  |  |
| a458 | agents/a458 | a72d039d | 2026-11-25 | 2026-12-04 18:19 | 0.60 | 1 | non | 0 | 0 | 0 | Code : bulles de la caisse exclusive, rayons sans retour à 0, reflets  |  |  |
| a460 | agents/a460 | b0e33c1b | 2026-11-25 | 2026-12-04 18:19 | 0.60 | 2 | non | 0 | 0 | 0 | Code : EPIC BOX de la roue ouverte par la même scène que MYSTERY BOX e |  |  |
| a461 | agents/a461 | 2b07e194 | 2026-11-25 | 2026-12-04 18:19 | 0.60 | 1 | non | 0 | 0 | 0 | Code : trails éteints à l'arrêt (L-355) |  |  |
| a463 | agents/a463 | c605a25f | 2026-11-25 | 2026-12-04 18:19 | 0.60 | 1 | non | 0 | 0 | 0 | Code : retour du bot à la mesure de sa course dans le hub agrandi (L-3 |  |  |
| a464 | agents/a464 | 98986e43 | 2026-11-25 | 2026-12-04 18:19 | 0.60 | 1 | non | 0 | 0 | 0 | Code : la déco du hub balance au vent (L-322 b) et un seul avertisseme |  |  |
| a469 | agents/a469 | b6bcbba9 | 2026-11-25 | 2026-12-04 18:19 | 0.60 | 1 | non | 0 | 0 | 0 | Code : revenu de l'objet tenu en main vu par tous les joueurs (a469, d |  |  |
| a479 | agents/a479 | 9a7f2018 | 2026-11-25 | 2026-12-04 18:19 | 0.60 | 6 | non | 0 | 0 | 0 | Code : simulateur de l'économie « B/T », variante hors ligne à 50 % (q |  |  |
| a504 | agents/a504 | 6fe1bd79 | 2026-11-27 | 2026-12-04 18:19 | 0.68 | 1 | non | 0 | 0 | 0 | Code : a504, barres de PV des vitrines refaites au retour du streaming |  |  |
| a506 | agents/a506 | 149f2422 | 2026-11-27 | 2026-12-04 18:19 | 0.68 | 1 | non | 0 | 0 | 0 | Code : a506, Clément admin sur le jeu TEST ; GivePotion, GiveGamepass  |  |  |
| agent-a010aad901b1397d2 | risques-remotes-inertes | 2b02226d | 2026-11-29 | 2026-12-04 18:19 | 0.68 | 1 | non | 0 | 0 | 0 | Docs : inventaire des remotes client → serveur (script tools/ironix/in |  |  |
| agent-a021674f24de2082f | worktree-agent-a021674f24de2082f | 4ee897be | 2026-12-07 | 2026-12-07 20:32 | 0.70 | 1 | non | 0 | 0 | 0 | Code : (en cours) poursuite d'interception à courte distance, étape 1 |  |  |
| agent-a066e81c85bc76626 | sortie/lot1 | 1dc706a8 | 2026-12-09 | 2026-12-09 20:39 | 0.71 | 3 | oui | 0 | 0 | 0 | Docs : note de sortie, résultat de la suite complète sur le lot 1 (rou |  |  |
| agent-a197c04714518165f | worktree-agent-a197c04714518165f | a2140bd7 | 2026-12-05 | 2026-12-05 14:45 | 0.70 | 1 | non | 0 | 0 | 0 | Code : L-617, carte Training de la boutique Robux (« Treadmill gains:  |  |  |
| agent-a1b72e5c14096f5ac | sortie/lot1-v2 | e04f232a | 2026-12-10 | 2026-12-10 15:17 | 0.73 | 8 | non | 0 | 0 | 0 | Code : sortie lot1-v2, fusion de main (L-440 compris) et RagdollCap al |  |  |
| agent-a26c4c97c872d9080 | worktree-agent-a26c4c97c872d9080 | 1cb6028c | 2026-11-28 | 2026-12-04 18:19 | 0.68 | 1 | non | 0 | 0 | 0 | Docs : propositions chiffrées de luck et de cote « 1 IN N » croissante |  |  |
| agent-a271bc03de806a155 | worktree-agent-a271bc03de806a155 | 5d95b38b | 2026-12-05 | 2026-12-05 12:47 | 0.70 | 2 | non | 0 | 0 | 0 | Code : L-604, effet du crochetage décidé par Clément (Cantin 05/12) :  |  |  |
| agent-a348c174d45beeded | worktree-agent-a348c174d45beeded | 52134df3 | 2026-12-02 | 2026-12-04 18:19 | 0.70 | 1 | non | 0 | 0 | 0 | Code : audit fps L-561 et L-563, trafic réseau répétitif, chaque point |  |  |
| agent-a4478385a7357049b | worktree-agent-a4478385a7357049b | 5686202d | 2026-11-28 | 2026-12-04 18:19 | 0.68 | 1 | non | 0 | 0 | 0 | Code : EN PAUSE, travail inachevé, non vérifié (outillage des bancs (i |  |  |
| agent-a474b54c82b7d3c56 | worktree-agent-a474b54c82b7d3c56 | ac42bc61 | 2026-12-09 | 2026-12-09 19:29 | 0.71 | 1 | non | 0 | 0 | 0 | Docs : fiche de publication PROD remise à jour pour la sortie du 11/12 |  |  |
| agent-a526813b761b8b60f | worktree-agent-a526813b761b8b60f | b5ce6e08 | 2026-12-02 | 2026-12-04 18:19 | 0.70 | 2 | non | 0 | 0 | 0 | Code : a598, abonnement à UnboxService.OnItemStowed protégé par pcall  |  |  |
| agent-a5ab40d4cfc51f6ab | worktree-agent-a5ab40d4cfc51f6ab | 6c679b89 | 2026-12-02 | 2026-12-04 18:19 | 0.70 | 2 | non | 0 | 0 | 0 | Code : L-545, interrupteur RebirthKeepAll lu par RebirthService et Reb |  |  |
| agent-a63ccf30a33c1f9bb | worktree-agent-a63ccf30a33c1f9bb | d7a501e5 | 2026-12-09 | 2026-12-09 20:58 | 0.71 | 1 | non | 0 | 0 | 0 | Docs : A9, banc des anciens profils PROD (lot 1 allumé, éteint, retour |  |  |
| agent-a6e37ac6b33ed04f0 | worktree-agent-a6e37ac6b33ed04f0 | d56fd7c0 | 2026-11-28 | 2026-12-04 18:19 | 0.68 | 1 | non | 0 | 0 | 0 | Merge branch 'worktree-agent-a48d0a4fdf3635b54' into worktree-agent-a6 |  |  |
| agent-a7235b72ff996cb42 | worktree-agent-a7235b72ff996cb42 | baf3707c | 2026-12-02 | 2026-12-04 18:19 | 0.70 | 1 | non | 0 | 0 | 0 | Code : a600, premier aperçu de la projection à la capture de jour (Cat |  |  |
| agent-a80feb4feafe9eaa9 | worktree-agent-a80feb4feafe9eaa9 | 75c21be3 | 2026-12-05 | 2026-12-05 10:48 | 0.70 | 2 | non | 0 | 0 | 0 | Code : L-609, l'objet du socle « BEST ITEM » de la boutique du joueur  |  |  |
| agent-a8beea61e3f6a4220 | worktree-agent-a8beea61e3f6a4220 | 1f306eec | 2026-12-05 | 2026-12-05 10:50 | 0.70 | 1 | non | 0 | 0 | 0 | Code : L-608, tapis en cercle (Clément 03/12) : zone de montée = cercl |  |  |
| agent-a9495d4b14e69d1df | dossier-vigile | cb326f2d | 2026-11-29 | 2026-12-04 18:19 | 0.68 | 1 | non | 0 | 0 | 0 | Docs : dossier complet de la poursuite du vigile pour un conseiller ex |  |  |
| agent-a94d8284b71ae06a5 | worktree-agent-a94d8284b71ae06a5 | e6363da8 | 2026-12-05 | 2026-12-05 11:01 | 0.70 | 1 | non | 0 | 0 | 0 | Code : L-605, défense de la boutique (Clément 03/12) : qui frappe la p |  |  |
| agent-a976225b6c3c449bd | worktree-agent-a976225b6c3c449bd | 90b8f1f0 | 2026-11-28 | 2026-12-04 18:19 | 0.68 | 1 | non | 0 | 0 | 0 | Code : EN PAUSE, travail inachevé, non vérifié (objets x10 a 10 000 kg |  |  |
| agent-a987a3dea9d108763 | worktree-agent-a987a3dea9d108763 | 55666798 | 2026-12-05 | 2026-12-05 11:03 | 0.70 | 2 | non | 0 | 0 | 0 | Code : L-610, barre de vie BB_GlassHealth sur la porte des boutiques d |  |  |
| agent-aa461979d033fcdb3 | worktree-agent-aa461979d033fcdb3 | bc3cd4fd | 2026-12-02 | 2026-12-04 18:19 | 0.70 | 1 | non | 0 | 0 | 0 | Code : carte de révélation BB_Reveal v2 (L-568), derrière Features.Rev |  |  |
| agent-aa97730ba67d4739d | worktree-agent-aa97730ba67d4739d | 3f82afbc | 2026-12-02 | 2026-12-04 18:19 | 0.70 | 2 | non | 0 | 0 | 0 | Code : a595, réglages des rideaux et du remplissage de nuit sur la tab |  |  |
| agent-abf5a3733d1efc5ad | worktree-agent-abf5a3733d1efc5ad | 927beeb9 | 2026-12-10 | 2026-12-10 16:15 | 0.73 | 2 | non | 0 | 0 | 0 | Code : caméra de l'ouverture dans une allée serrée (Features.UnboxAisl |  |  |
| agent-ac10ecc220c173e69 | fix-vigile-capture | 1dcc3b63 | 2026-11-28 | 2026-12-04 18:19 | 0.68 | 1 | non | 0 | 0 | 0 | Code : EN PAUSE, travail inachevé, non vérifié (vigile qui attrape de  |  |  |
| agent-ac8bdc579bb400cec | worktree-agent-ac8bdc579bb400cec | e0860bec | 2026-12-05 | 2026-12-05 12:47 | 0.70 | 1 | non | 0 | 0 | 0 | Code : L-600, révélation : en zone N ≥ 2, les silhouettes noires sont  |  |  |
| agent-acb2cc18b356d2be2 | (detached) | 5cc431a1 | 2026-12-14 | 2026-12-13 22:34 | 0.77 | 1 | non | 0 | 0 | 0 | Code : bancs du panneau Admin, interrupteurs Admin* à true en PROD (dé |  |  |
| agent-acce514dcdd188f43 | tri-demandes | 380db4e4 | 2026-11-29 | 2026-12-04 18:19 | 0.68 | 1 | non | 0 | 0 | 0 | Docs : tri des 87 demandes de code de la liaison (codé, en partie, pas |  |  |
| agent-ace3c8db8ffc5fd8e | worktree-agent-ace3c8db8ffc5fd8e | 9c6edd56 | 2026-12-02 | 2026-12-04 18:19 | 0.70 | 1 | non | 0 | 0 | 0 | Code : aperçu de l'ouverture v5 (L-553, L-573 point 2), derrière Featu |  |  |
| agent-ad0477defe62b2ce2 | worktree-agent-ad0477defe62b2ce2 | ed42a460 | 2026-12-02 | 2026-12-04 18:19 | 0.70 | 2 | non | 0 | 0 | 0 | Code : compteur de luck v2, mesures d'interface lues sous pcall (L-567 |  |  |
| agent-ad3b604870ecff448 | worktree-agent-ad3b604870ecff448 | 9b38095d | 2026-12-02 | 2026-12-04 18:19 | 0.70 | 1 | non | 0 | 0 | 0 | Code : tenue des outils et coup de pied en mouvement (L-562, suite de  |  |  |
| agent-ad9f805e3f9557eb6 | worktree-agent-ad9f805e3f9557eb6 | b89daf5d | 2026-12-05 | 2026-12-05 12:46 | 0.70 | 1 | non | 0 | 0 | 0 | Code : L-602, discrétion (décision de Clément, 05/12, sous Features.Gu |  |  |
| agent-ae2ec50d8d15e1961 | sortie/v1-candidate | 9e4e5c86 | 2026-12-10 | 2026-12-10 23:43 | 0.73 | 1 | non | 0 | 0 | 0 | Code : sortie V1 candidate (Cantin 10/12 soir) sur main f84fe3bb : Con |  |  |
| agent-ae62bcb65085baeec | worktree-agent-ae62bcb65085baeec | 1747adb7 | 2026-12-02 | 2026-12-04 18:19 | 0.70 | 1 | non | 0 | 0 | 0 | Code : a599, vigiles à travers le rideau (GuardThroughShutter), un seu |  |  |
| agent-aea910d013de0f0e5 | worktree-agent-aea910d013de0f0e5 | 92e719cd | 2026-12-05 | 2026-12-05 11:05 | 0.70 | 1 | non | 0 | 0 | 0 | Code : L-603, tuto plus lisible derrière Features.TutorialV2 (PROD fal |  |  |
| agent-af323c4cec9741a1a | worktree-agent-af323c4cec9741a1a | 3b64567d | 2026-11-28 | 2026-12-04 18:19 | 0.68 | 1 | non | 0 | 0 | 0 | Merge branch 'fix-fleche-tuto' into worktree-agent-af323c4cec9741a1a |  |  |
| agent-af5f750e52dcab336 | worktree-agent-af5f750e52dcab336 | 8031de6a | 2026-12-05 | 2026-12-05 10:47 | 0.70 | 1 | non | 0 | 0 | 0 | Code : L-598, le fourgon blindé ne s'annonce plus dans la bannière d'é |  |  |
| dossier-equilibrage | dossier-equilibrage | c8186f01 | 2026-12-01 | 2026-12-04 18:19 | 0.68 | 1 | non | 0 | 0 | 0 | Docs : dossier du rééquilibrage pour la conseillère externe (boucle en |  |  |
| fiche-inter | agents/fiche-inter | 8d1d9079 | 2026-11-27 | 2026-12-04 18:19 | 0.68 | 1 | non | 0 | 0 | 0 | Docs : fiche des interrupteurs pour le jeu TEST |  |  |
| fusion-z6 | agents/fusion-z6 | b81a82dd | 2026-11-28 | 2026-12-04 18:19 | 0.68 | 1 | non | 0 | 0 | 0 | Merge branch 'worktree-agent-a77964c99dfb7b5eb' into agents/fusion-z6 |  |  |
| sortie | sortie/v1-1112 | d3727a33 | 2026-12-11 | 2026-12-11 16:25 | 0.74 | 1 | oui | 0 | 0 | 0 | Code : sortie V1 candidate refaite sur main fe39241d (11/12, avec Serv |  |  |
| z6-etape-b | (detached) | 573f681b | 2026-11-28 | 2026-12-04 18:19 | 0.68 | 2 | non | 0 | 0 | 0 | Merge branch 'worktree-agent-a48d0a4fdf3635b54' into agents/fusion-z6 |  |  |
| z6-etape-c | (detached) | 89799e80 | 2026-11-28 | 2026-12-04 18:19 | 0.68 | 3 | non | 0 | 0 | 0 | Merge branch 'fix-ouverture-recompense' into agents/fusion-z6 |  |  |
| z6-etape-d | (detached) | bfd5daff | 2026-11-28 | 2026-12-04 18:19 | 0.68 | 4 | non | 0 | 0 | 0 | Merge branch 'fix-prise-objet' into agents/fusion-z6 |  |  |
| z6-etape-e | (detached) | 0b13f446 | 2026-11-28 | 2026-12-04 18:19 | 0.68 | 5 | non | 0 | 0 | 0 | Merge branch 'fix-fleche-tuto' into agents/fusion-z6 |  |  |

### Catégorie 4 : Modifications non commitées

| Dossier | Branche | Commit | Dernier commit | Dernier fichier | Go | hors main | sur remote | modif. | non suivis | ignorés | exemples | aussi |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a157 | agents/a157 | ced236df | 2026-11-15 | 2026-12-04 18:19 | 0.02 | 0 | non | 1 | 0 | 0 | src/shared/SafeZone.luau |  |  |
| a183b | agents/a183b | 64c9c671 | 2026-11-15 | 2026-12-04 18:19 | 0.02 | 0 | non | 3 | 0 | 0 | src/client/Controllers/SkillTreeController.luau; src/server/Services/SkillTreeService.luau |  |  |
| agent-a4aa479190937c15d | worktree-agent-a4aa479190937c15d | 8feffc82 | 2026-12-11 | 2026-12-11 20:54 | 0.74 | 0 | non | 1 | 0 | 0 | tools/ironix/bancs/vitresortie-banc/run.sh |  |  |

### Catégorie 5 : Non suivis / ignorés notables (rapports `agents/`, copies `.avant-*`, notes)

| Dossier | Branche | Commit | Dernier commit | Dernier fichier | Go | hors main | sur remote | modif. | non suivis | ignorés | exemples | aussi |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a497 | agents/a497 | 69e65f3c | 2026-11-26 | 2026-12-04 18:19 | 0.67 | 0 | non | 0 | 1 | 0 | .a497-sim (1.3 Mo) |  |
| agent-a07f1f5e3ecdb6466 | worktree-agent-a07f1f5e3ecdb6466 | 64bfb755 | 2026-12-13 | 2026-12-13 17:57 | 0.76 | 0 | non | 0 | 0 | 1 | agents (0.0 Mo) |  |
| agent-a15e427df85c837fc | worktree-agent-a15e427df85c837fc | 89609a76 | 2026-12-14 | 2026-12-14 19:33 | 0.77 | 0 | non | 0 | 0 | 1 | agents (0.0 Mo) |  |
| agent-a175c58365333f271 | worktree-agent-a175c58365333f271 | ce6064d5 | 2026-12-13 | 2026-12-13 02:21 | 0.75 | 0 | non | 0 | 0 | 1 | agents (0.0 Mo) |  |
| agent-a1a2bcc8298b0d307 | worktree-agent-a1a2bcc8298b0d307 | 62da5cb2 | 2026-12-14 | 2026-12-14 15:40 | 0.77 | 0 | non | 0 | 0 | 1 | agents (0.0 Mo) |  |
| agent-a1b4d443ac516e492 | worktree-agent-a1b4d443ac516e492 | c7476599 | 2026-12-13 | 2026-12-13 11:02 | 0.75 | 0 | non | 0 | 0 | 1 | agents (0.0 Mo) |  |
| agent-a20faf96e7233780b | worktree-agent-a20faf96e7233780b | 4493816a | 2026-12-13 | 2026-12-13 13:06 | 0.76 | 0 | non | 0 | 0 | 1 | agents (0.0 Mo) |  |
| agent-a25cd64ac1fe9ceeb | worktree-agent-a25cd64ac1fe9ceeb | 384ec36f | 2026-12-13 | 2026-12-13 16:31 | 0.76 | 0 | non | 0 | 0 | 1 | agents (0.0 Mo) |  |
| agent-a282277cea71bc0b0 | worktree-agent-a282277cea71bc0b0 | 36524842 | 2026-12-13 | 2026-12-13 10:17 | 0.75 | 0 | non | 0 | 0 | 1 | agents (0.0 Mo) |  |
| agent-a2cf40c9a9e98402c | worktree-agent-a2cf40c9a9e98402c | 9b574972 | 2026-12-13 | 2026-12-13 12:16 | 0.76 | 0 | non | 0 | 0 | 1 | agents (0.0 Mo) |  |
| agent-a303c2fb13f81daf6 | worktree-agent-a303c2fb13f81daf6 | 706d394c | 2026-12-12 | 2026-12-12 11:50 | 0.74 | 0 | non | 0 | 4 | 0 | tools/ironix/bancs/adminabuse-banc/run.sh.avant-1212 (0.0 Mo); tools/ironix/bancs/adminabuse-banc/tests.luau.avant-1212 (0.0 Mo); tools/ironix/bancs/adminannounce-banc/run.sh.avant-1212 (0.0 Mo) |  |
| agent-a3268dd7608879fd6 | worktree-agent-a3268dd7608879fd6 | f27eecb0 | 2026-12-13 | 2026-12-13 16:23 | 0.76 | 0 | non | 0 | 0 | 1 | agents (0.0 Mo) |  |
| agent-a33764cdb6babc235 | worktree-agent-a33764cdb6babc235 | 3fe63804 | 2026-12-13 | 2026-12-13 19:45 | 0.76 | 0 | non | 0 | 0 | 1 | agents (0.0 Mo) |  |
| agent-a38ae9e92171ead1d | worktree-agent-a38ae9e92171ead1d | 8fe8a4dc | 2026-12-14 | 2026-12-14 16:14 | 0.77 | 0 | non | 0 | 0 | 1 | agents (0.0 Mo) |  |
| agent-a3baa790c44b50cc0 | worktree-agent-a3baa790c44b50cc0 | 4911226b | 2026-12-14 | 2026-12-14 15:24 | 0.77 | 0 | non | 0 | 0 | 1 | agents (0.0 Mo) |  |
| agent-a3ce9f31cdf50c23c | worktree-agent-a3ce9f31cdf50c23c | fc1570a1 | 2026-12-13 | 2026-12-13 21:47 | 0.77 | 0 | non | 0 | 0 | 1 | agents (0.0 Mo) |  |
| agent-a3f1c2efecda826ca | worktree-agent-a3f1c2efecda826ca | 5cfd3373 | 2026-12-13 | 2026-12-13 14:00 | 0.76 | 0 | non | 0 | 0 | 1 | agents (0.0 Mo) |  |
| agent-a4458afebdc8269e9 | worktree-agent-a4458afebdc8269e9 | 5bd59811 | 2026-12-12 | 2026-12-12 11:37 | 0.74 | 0 | non | 0 | 5 | 0 | src/server/Services/PlayerTitleService.luau.avant-1212 (0.0 Mo); src/shared/Config/Feedback.luau.avant-1212 (0.0 Mo); src/shared/Config/Titles.luau.avant-1212 (0.0 Mo) |  |
| agent-a45a2b30eea7db467 | worktree-agent-a45a2b30eea7db467 | 3e6381e7 | 2026-12-14 | 2026-12-14 15:51 | 0.77 | 0 | non | 0 | 0 | 1 | agents (0.0 Mo) |  |
| agent-a46b198f9d5b36919 | worktree-agent-a46b198f9d5b36919 | 86caa78c | 2026-12-13 | 2026-12-13 01:45 | 0.75 | 0 | non | 0 | 0 | 1 | agents (0.0 Mo) |  |
| agent-a4e69cad9aeb0b691 | worktree-agent-a4e69cad9aeb0b691 | c68ea96a | 2026-12-13 | 2026-12-13 01:42 | 0.75 | 0 | non | 0 | 0 | 1 | agents (0.0 Mo) |  |
| agent-a55dfcf75ae183eb0 | worktree-agent-a55dfcf75ae183eb0 | c41859bf | 2026-12-13 | 2026-12-13 10:29 | 0.75 | 0 | non | 0 | 0 | 1 | agents (0.0 Mo) |  |
| agent-a563a01c7fb09b278 | worktree-agent-a563a01c7fb09b278 | ea14b667 | 2026-12-13 | 2026-12-13 01:38 | 0.75 | 0 | non | 0 | 0 | 1 | agents (0.0 Mo) |  |
| agent-a58ae0b71e3ef9036 | worktree-agent-a58ae0b71e3ef9036 | 7d02627d | 2026-12-13 | 2026-12-13 19:57 | 0.76 | 0 | non | 0 | 0 | 1 | agents (0.0 Mo) |  |
| agent-a5ab551b65e4ebc5c | worktree-agent-a5ab551b65e4ebc5c | cc82edc2 | 2026-12-13 | 2026-12-13 12:45 | 0.76 | 0 | non | 0 | 0 | 1 | agents (0.0 Mo) |  |
| agent-a5b1ea0e15c985436 | worktree-agent-a5b1ea0e15c985436 | 8228f86e | 2026-12-14 | 2026-12-14 15:58 | 0.77 | 0 | non | 0 | 0 | 1 | agents (0.0 Mo) |  |
| agent-a5f26fd62040cd9b6 | worktree-agent-a5f26fd62040cd9b6 | 2b0b616d | 2026-12-13 | 2026-12-13 00:37 | 0.75 | 0 | non | 0 | 0 | 1 | agents (0.0 Mo) |  |
| agent-a5fc6f1348d9e3cda | worktree-agent-a5fc6f1348d9e3cda | f2085e1b | 2026-12-13 | 2026-12-13 01:56 | 0.75 | 0 | non | 0 | 0 | 1 | agents (0.0 Mo) |  |
| agent-a61e3bbe6fe01fd9d | worktree-agent-a61e3bbe6fe01fd9d | b3dc9e14 | 2026-12-13 | 2026-12-13 10:09 | 0.75 | 0 | non | 0 | 0 | 1 | agents (0.0 Mo) |  |
| agent-a631bafc740e0970f | worktree-agent-a631bafc740e0970f | a2a8c375 | 2026-12-15 | 2026-12-15 15:35 | 0.78 | 0 | non | 0 | 0 | 1 | agents (0.0 Mo) |  |
| agent-a677b240417a6e373 | worktree-agent-a677b240417a6e373 | dba5bf04 | 2026-12-12 | 2026-12-12 19:32 | 0.75 | 0 | non | 0 | 0 | 1 | tools/ironix/bancs/notes/typecheck-cache (0.5 Mo) |  |
| agent-a67db2d9ee736ed1b | worktree-agent-a67db2d9ee736ed1b | 76c62f9e | 2026-12-13 | 2026-12-13 11:37 | 0.76 | 0 | non | 0 | 0 | 1 | agents (0.0 Mo) |  |
| agent-a67de5d6147bcadf2 | worktree-agent-a67de5d6147bcadf2 | f048d9d5 | 2026-12-13 | 2026-12-13 01:00 | 0.75 | 0 | non | 0 | 0 | 1 | agents (0.0 Mo) |  |
| agent-a6de446c492a42503 | worktree-agent-a6de446c492a42503 | cf3381a1 | 2026-12-13 | 2026-12-13 10:30 | 0.75 | 0 | non | 0 | 0 | 1 | agents (0.0 Mo) |  |
| agent-a732274a7152b42f7 | worktree-agent-a732274a7152b42f7 | 9171fadc | 2026-12-13 | 2026-12-13 20:17 | 0.76 | 0 | non | 0 | 0 | 1 | agents (0.0 Mo) |  |
| agent-a753e442d454e5ab8 | worktree-agent-a753e442d454e5ab8 | 9e9f133e | 2026-12-13 | 2026-12-13 20:57 | 0.76 | 0 | non | 0 | 0 | 1 | agents (0.0 Mo) |  |
| agent-a7c1be55b72492fc4 | worktree-agent-a7c1be55b72492fc4 | b10dc112 | 2026-12-14 | 2026-12-14 16:11 | 0.77 | 0 | non | 0 | 0 | 1 | agents (0.0 Mo) |  |
| agent-a7cfbb1a6ca8b31c4 | worktree-agent-a7cfbb1a6ca8b31c4 | 388580fa | 2026-12-14 | 2026-12-14 15:46 | 0.77 | 0 | non | 0 | 0 | 1 | agents (0.0 Mo) |  |
| agent-a7e70a26eb9e181ab | worktree-agent-a7e70a26eb9e181ab | bf9a5e17 | 2026-12-13 | 2026-12-13 18:03 | 0.76 | 0 | non | 0 | 0 | 1 | agents (0.0 Mo) |  |
| agent-a819e1f77474feb55 | worktree-agent-a819e1f77474feb55 | 21748850 | 2026-12-13 | 2026-12-13 10:29 | 0.75 | 0 | non | 0 | 0 | 1 | agents (0.0 Mo) |  |
| agent-a8ac06df2f493d290 | worktree-agent-a8ac06df2f493d290 | 21d8ad04 | 2026-12-13 | 2026-12-13 20:50 | 0.76 | 0 | non | 0 | 0 | 1 | agents (0.0 Mo) |  |
| agent-a8b2dd7ea79db9fa2 | fourgon1412 | 75eb6c44 | 2026-12-13 | 2026-12-13 20:23 | 0.76 | 0 | non | 0 | 0 | 1 | agents (0.0 Mo) |  |
| agent-a936f7048e42b72ae | worktree-agent-a936f7048e42b72ae | 9a1d184d | 2026-12-13 | 2026-12-13 13:05 | 0.76 | 0 | non | 0 | 0 | 1 | agents (0.0 Mo) |  |
| agent-a9561adfe0a5f926e | worktree-agent-a9561adfe0a5f926e | a9d550f0 | 2026-12-13 | 2026-12-13 10:46 | 0.75 | 0 | non | 0 | 0 | 1 | agents (0.0 Mo) |  |
| agent-a9d2de0ae543ecfc2 | worktree-agent-a9d2de0ae543ecfc2 | 9f92d66b | 2026-12-14 | 2026-12-14 18:59 | 0.77 | 0 | non | 0 | 0 | 1 | agents (0.0 Mo) |  |
| agent-a9d922023cde1450d | worktree-agent-a9d922023cde1450d | 61c4a36e | 2026-12-14 | 2026-12-14 19:18 | 0.77 | 0 | non | 0 | 0 | 1 | agents (0.0 Mo) |  |
| agent-aa4f55c10d4b88715 | worktree-agent-aa4f55c10d4b88715 | e0d08198 | 2026-12-13 | 2026-12-13 10:20 | 0.75 | 0 | non | 0 | 0 | 1 | agents (0.0 Mo) |  |
| agent-aac7aac4dea1eefc1 | worktree-agent-aac7aac4dea1eefc1 | dbed484a | 2026-12-13 | 2026-12-13 19:00 | 0.76 | 0 | non | 0 | 0 | 1 | agents (0.0 Mo) |  |
| agent-aacc6e16b6947b55d | worktree-agent-aacc6e16b6947b55d | 835bfc12 | 2026-12-13 | 2026-12-13 10:24 | 0.75 | 0 | non | 0 | 0 | 1 | agents (0.0 Mo) |  |
| agent-aad1b6f1226e31fbf | worktree-agent-aad1b6f1226e31fbf | 845bd0cd | 2026-12-14 | 2026-12-14 19:29 | 0.77 | 0 | non | 0 | 0 | 1 | agents (0.0 Mo) |  |
| agent-aaf408191d78ab44a | worktree-agent-aaf408191d78ab44a | 6e170ec7 | 2026-12-14 | 2026-12-14 18:58 | 0.77 | 0 | non | 0 | 0 | 1 | agents (0.0 Mo) |  |
| agent-ab1555822d1d1da32 | (detached) | 9fd0d8bf | 2026-12-14 | 2026-12-14 15:46 | 0.77 | 0 | non | 0 | 0 | 1 | agents (0.0 Mo) |  |
| agent-ab4a017e59b4639f9 | worktree-agent-ab4a017e59b4639f9 | a8f4a374 | 2026-12-13 | 2026-12-13 13:03 | 0.76 | 0 | non | 0 | 0 | 1 | agents (0.0 Mo) |  |
| agent-ab6f8426a40c35c03 | worktree-agent-ab6f8426a40c35c03 | b46daf67 | 2026-12-13 | 2026-12-13 01:38 | 0.75 | 0 | non | 0 | 0 | 1 | agents (0.0 Mo) |  |
| agent-abf2c4b040add0ccb | worktree-agent-abf2c4b040add0ccb | ee009981 | 2026-12-13 | 2026-12-13 12:23 | 0.76 | 0 | non | 0 | 0 | 1 | agents (0.0 Mo) |  |
| agent-ac118856bfb8c1735 | worktree-agent-ac118856bfb8c1735 | ecb0cd38 | 2026-12-12 | 2026-12-12 13:16 | 0.74 | 0 | non | 0 | 1 | 0 | tools/ironix/bancs/playtime7-banc/tests.luau.avant-1212b (0.0 Mo) |  |
| agent-ac228e35e1ec65e0e | worktree-agent-ac228e35e1ec65e0e | c983f974 | 2026-12-14 | 2026-12-14 19:15 | 0.77 | 0 | non | 0 | 0 | 1 | agents (0.0 Mo) |  |
| agent-ac304c12d6aa9bdb1 | worktree-agent-ac304c12d6aa9bdb1 | 77670d38 | 2026-12-13 | 2026-12-13 01:30 | 0.75 | 0 | non | 0 | 0 | 1 | agents (0.0 Mo) |  |
| agent-accf03f65b6f26e71 | worktree-agent-accf03f65b6f26e71 | 0b5b28e8 | 2026-12-13 | 2026-12-13 16:28 | 0.76 | 0 | non | 0 | 0 | 1 | agents (0.0 Mo) |  |
| agent-ace545e07928f460b | worktree-agent-ace545e07928f460b | 0259f4a6 | 2026-12-13 | 2026-12-13 14:30 | 0.76 | 0 | non | 0 | 0 | 1 | agents (0.0 Mo) |  |
| agent-ad03f3ec9f5756667 | worktree-agent-ad03f3ec9f5756667 | 1aa8cd92 | 2026-12-13 | 2026-12-13 13:29 | 0.76 | 0 | non | 0 | 0 | 1 | agents (0.0 Mo) |  |
| agent-ad0ae7d46bf95e396 | worktree-agent-ad0ae7d46bf95e396 | b78f76cf | 2026-12-14 | 2026-12-14 19:03 | 0.77 | 0 | non | 0 | 0 | 1 | agents (0.0 Mo) |  |
| agent-ad1a32a5aaa5091a6 | worktree-agent-ad1a32a5aaa5091a6 | 6af4e771 | 2026-12-13 | 2026-12-13 01:45 | 0.75 | 0 | non | 0 | 0 | 1 | agents (0.0 Mo) |  |
| agent-ad58232fbb11dcbbf | worktree-agent-ad58232fbb11dcbbf | 99393b04 | 2026-12-13 | 2026-12-13 01:05 | 0.75 | 0 | non | 0 | 0 | 1 | agents (0.0 Mo) |  |
| agent-ad849f3b7e39a8dcf | worktree-agent-ad849f3b7e39a8dcf | d09569b8 | 2026-12-13 | 2026-12-13 19:14 | 0.76 | 0 | non | 0 | 0 | 1 | agents (0.0 Mo) |  |
| agent-ada89035cde62ad2f | worktree-agent-ada89035cde62ad2f | c70d061a | 2026-12-14 | 2026-12-14 16:25 | 0.77 | 0 | non | 0 | 0 | 1 | agents (0.0 Mo) |  |
| agent-adacf5f6582b199e9 | worktree-agent-adacf5f6582b199e9 | bcbf4901 | 2026-12-12 | 2026-12-12 14:02 | 0.74 | 0 | non | 0 | 2 | 0 | tools/ironix/bancs/adminabuse-banc/tests.luau.avant-1212g (0.0 Mo); tools/ironix/bancs/vitreferme-banc/tests.luau.avant-1212g (0.0 Mo) |  |
| agent-add0763a1bab068d1 | worktree-agent-add0763a1bab068d1 | 35df2634 | 2026-12-08 | 2026-12-08 19:31 | 0.70 | 0 | non | 0 | 4 | 0 | src/client/Controllers/SkillTreeController.luau.avant-arbre (0.0 Mo); src/shared/Config/Features.luau.avant-arbre (0.2 Mo); src/shared/Config/LaunchProfile.luau.avant-arbre (0.0 Mo) |  |
| agent-adf35756a7c3dbd6b | worktree-agent-adf35756a7c3dbd6b | 22a347d2 | 2026-12-13 | 2026-12-13 18:10 | 0.76 | 0 | non | 0 | 0 | 1 | agents (0.0 Mo) |  |
| agent-ae1d4b9c4cac7722b | worktree-agent-ae1d4b9c4cac7722b | 4f35c5e1 | 2026-12-13 | 2026-12-13 20:28 | 0.76 | 0 | non | 0 | 0 | 1 | agents (0.0 Mo) |  |
| agent-ae289051e57ab9e7d | worktree-agent-ae289051e57ab9e7d | e4c27b78 | 2026-12-14 | 2026-12-14 15:39 | 0.77 | 0 | non | 0 | 0 | 1 | agents (0.0 Mo) |  |
| agent-ae50a590344a2d21b | worktree-agent-ae50a590344a2d21b | eaaaa9a7 | 2026-12-15 | 2026-12-15 15:50 | 0.78 | 0 | non | 0 | 0 | 1 | agents (0.0 Mo) |  |
| agent-aeb0dc90e0b55f742 | worktree-agent-aeb0dc90e0b55f742 | 2d94a021 | 2026-12-13 | 2026-12-13 21:32 | 0.77 | 0 | non | 0 | 0 | 1 | agents (0.0 Mo) |  |
| agent-aeb9250859c7b81cc | worktree-agent-aeb9250859c7b81cc | e7909089 | 2026-12-14 | 2026-12-14 16:39 | 0.77 | 0 | non | 0 | 0 | 1 | agents (0.0 Mo) |  |
| agent-aeead2731830c0929 | worktree-agent-aeead2731830c0929 | 7d77850f | 2026-12-15 | 2026-12-15 15:31 | 0.78 | 0 | non | 0 | 0 | 1 | agents (0.0 Mo) |  |
| agent-aeee9c1ff6cd749f5 | worktree-agent-aeee9c1ff6cd749f5 | 2746e3f0 | 2026-12-13 | 2026-12-13 11:07 | 0.75 | 0 | non | 0 | 0 | 1 | agents (0.0 Mo) |  |
| agent-af1fd11a3b135da10 | worktree-agent-af1fd11a3b135da10 | 00f90073 | 2026-12-13 | 2026-12-13 20:28 | 0.76 | 0 | non | 0 | 0 | 1 | agents (0.0 Mo) |  |
| agent-af6de64924c5eb8de | worktree-agent-af6de64924c5eb8de | 12cc6ccc | 2026-12-13 | 2026-12-13 01:02 | 0.75 | 0 | non | 0 | 0 | 1 | agents (0.0 Mo) |  |
| agent-afeb4efe382a5d24d | worktree-agent-afeb4efe382a5d24d | e26a1c5e | 2026-12-13 | 2026-12-13 01:24 | 0.75 | 0 | non | 0 | 0 | 1 | agents (0.0 Mo) |  |
| lot100 | agents/lot100 | 2793b7b2 | 2026-11-24 | 2026-12-04 18:19 | 0.56 | 0 | non | 0 | 1 | 0 | LOT100.md (0.0 Mo) |  |
| pc3 | agents/lot97 | 868edb96 | 2026-11-23 | 2026-12-04 18:19 | 0.47 | 0 | non | 0 | 1 | 0 | LOT97.md (0.0 Mo) |  |
| pc3-lot98 | agents/lot98 | da92e529 | 2026-11-23 | 2026-12-04 18:19 | 0.47 | 0 | non | 0 | 1 | 0 | LOT98.md (0.1 Mo) |  |

### Catégorie 7 : Incertain

| Dossier | Branche | Commit | Dernier commit | Dernier fichier | Go | hors main | sur remote | modif. | non suivis | ignorés | exemples | aussi |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| mainwt | (detached) | 3bc39c64 | 2026-12-13 | 2026-12-13 13:01 | 0.76 | 0 | non | 0 | 0 | 0 |  |  |

### Catégorie 2 : résumé

182 worktrees (134 Go) : liste complète en annexe (TSV). Dont 11 hors `.claude/worktrees` (dossiers `agents/*` du chef code, non touchés par le balayage natif) et 1 en HEAD détaché.

### Dépôt principal (hors catégories)

`C:/StealAShop`, branche `main` (d1d1d959), 1 fichier suivi modifié (`docs/Liaison-Code-Visuel.md`, travail en cours du chef), 20 non suivis (dont `.cache-bancs/`, `.jetons-bancs/`, notes `docs/`), ignorés : `.claude/settings.local.json`, `.claude/worktrees/`, `.lancements-bancs/` (**18,7 Go** de reçus de bancs), `agents/` (32,8 Go = les 38 worktrees listés ci-dessus, sans compter doublon), `.cache-bancs` 0,5 Mo. `main` local (ca8155b) est en retard sur `origin/main` (c2d752b).

## Balayage natif de Claude Code : ce que dit la doc, ce qui est supposé

**Doc officielle** (code.claude.com/docs/en/worktrees.md, section « Clean up subagent and background-session worktrees », et claude-directory.md « Cleaned up automatically », lues le 15/12) :
- Un balayage périodique retire les worktrees que Claude a créés pour des sous-agents et des sessions d'arrière-plan « once they are older than your cleanupPeriodDays setting » (défaut 30, minimum 1, 0 refusé). Même seuil d'âge que pour les transcriptions.
- Il laisse en place un worktree qui contient du travail : fichiers modifiés ou non suivis, ou commits non poussés (« unpushed commits ») ; sous-module modifié ; worktree créé par `git worktree add` hors de `.claude/worktrees/` ; erreurs de config git. **« Your gitignored files don't count »** : les fichiers ignorés sont perdus (ex. `agents/` rapports, `.env`).
- Verrous : Claude Code pose un `git worktree lock` à la création d'un worktree d'agent ; pour une session d'arrière-plan, le verrou dure tant que la session tourne, et le balayage garde alors le worktree. Le balayage libère un verrou posé par Claude Code si son process est mort, et **ne libère jamais un verrou posé par l'utilisateur avec `git worktree lock`**. `git worktree remove` refuse un worktree verrouillé (il faut `unlock` d'abord).
- Le balayage est sauté en mode `--bare`, ou si la période ne peut pas être déterminée sûrement.
- Pas dit dans la doc : la mesure exacte de l'« âge » (création ? dernière modification ?), si la branche `worktree-*` est supprimée avec un worktree balayé (la doc le dit pour la sortie d'une session : worktree propre = worktree et branche retirés), si les branches renommées (`risques-remotes-inertes`…) sont reconnues comme créées par Claude, ni si « unpushed » signifie « absent de tout remote » ou « absent de l'upstream ».

**Application à ce dépôt (supposé, à partir des mesures)**
- Âge pris comme la date du dernier fichier modifié de l'arbre (tous créés entre le 04/12 et aujourd'hui ; la migration de PC date du 04/12). Remarque : les fichiers git internes (HEAD, index) de 319 worktrees portent tous la date du 14/12 16 h 12 (opération globale sur le dépôt) ; si le balayage se basait sur ces fichiers, les dates ci-dessous glisseraient au 13-14/01/2027. Dates de première éligibilité : 04/12 + 30 j = **03/01/2027** ; aucun n'est éligible aujourd'hui. Si l'âge est pris sur la date du commit de base (le plus ancien : 15/11/2026), 2 worktrees seraient déjà éligibles, mais c'est improbable.
- Calendrier des retraits possibles (worktrees éligibles, par date) :

| Date | Nb |
|---|---|
| 2027-01-03 | 1 |
| 2027-01-06 | 10 |
| 2027-01-07 | 13 |
| 2027-01-08 | 24 |
| 2027-01-09 | 30 |
| 2027-01-10 | 34 |
| 2027-01-11 | 34 |
| 2027-01-12 | 70 |
| 2027-01-13 | 21 |
| 2027-01-14 | 11 |

- Total éligibles : **248** sur 294 sous `.claude/worktrees/` ; gardés par la règle « travail dedans » : 46 (commits non poussés : 38; modifiés : 1; non suivis : 5; verrouillés : 3).
- Perdu en cas de retrait d'un éligible : le dossier (reconstituable depuis git) et **les fichiers ignorés** : 76 worktrees ont un `agents/` (rapports d'agent, 1.1 Mo) qui disparaîtrait. Branche : probablement supprimée avec le worktree (supposé, par analogie avec la sortie de session), mais comme ils sont ancêtres de `main`, aucun commit ne serait perdu.
- Hors balayage : les 38 worktrees de `C:\StealAShop\agents\*` et celui du scratchpad (créés par `git worktree add`, hors `.claude/worktrees/`).
- **Risque principal** : les 58 + 2 branches avec des commits « hors main » sont protégées seulement tant que ces commits restent « non poussés » (sauf 2, aucun n’est sur un remote : voir colonne « sur remote »). Si le chef les pousse ou les fusionne sous un autre hash (squash), le garde-fou disparaît sans que le contenu soit forcément sur main.
- Autre risque : la doc lie le retrait à `cleanupPeriodDays`, le même réglage que la rétention des transcriptions (`~/.claude/projects/...`). Baisser le réglage pour libérer les transcriptions accélérerait aussi le retrait des worktrees.

## Protéger par `git worktree lock`

- **Oui, la doc dit que le verrou est respecté** par le balayage et par `git worktree remove` : le balayage « never releases a lock you set yourself ». Elle dit explicitement que Claude Code garde (ne retire pas) le worktree d'une session d'arrière-plan verrouillée ; pour un verrou utilisateur sur un worktree de sous-agent, la doc n'écrit pas mot pour mot « le balayage saute les worktrees verrouillés par l'utilisateur », mais `git worktree remove` (sans `-f -f`) refuse un worktree verrouillé, et la phrase sur les verrous utilisateur n'a de sens que dans ce but : **à vérifier sur un cobaye avant de s'y fier** (supposé).
- Le verrou protège le dossier et la branche contre la suppression ; il n'empêche pas de continuer à modifier le contenu.
- **À verrouiller (ne rien verrouiller maintenant)**, par ordre de priorité, parmi les worktrees sous `.claude/worktrees/` : tous ceux des catégories 3 (commits locaux), 4 (modifiés) et 5 (rapports/notes non suivis) = 117 worktrees ; plus ceux de la catégorie 1 déjà verrouillés par Claude Code (les verrous Claude se libèrent seuls à la mort du process). Les 38 `agents/*` et le scratchpad n'ont pas besoin de verrou (hors balayage).
- Alternative plus simple : mettre à l'abri ce qui compte (pousser ou fusionner les branches, copier les rapports `agents/` utiles dans `docs/`), puis laisser le balayage retirer les cat. 2.

## Annexe : liste complète

La liste complète (334 lignes, une par worktree, avec toutes les colonnes) est dans `worktrees-inventaire.tsv` à côté de ce fichier. Extrait ci-dessous : catégorie 2 en bref.

| Dossier | Branche | Commit | Dernier commit | Dernier fichier | Go |
|---|---|---|---|---|---|
| agent-a0032b4788038dacc | worktree-agent-a0032b4788038dacc | 6a613581 | 2026-12-12 | 2026-12-12 19:12 | 0.75 |
| agent-a040f63e59b66613f | worktree-agent-a040f63e59b66613f | 7bffdbb1 | 2026-12-09 | 2026-12-09 22:42 | 0.72 |
| agent-a05d190463c255156 | worktree-agent-a05d190463c255156 | c7eafa51 | 2026-12-11 | 2026-12-11 19:44 | 0.74 |
| agent-a07a21ce909f0f8dd | vigile-0812-oscillation | f93e819e | 2026-12-08 | 2026-12-08 19:08 | 0.70 |
| agent-a08ae36a47963ae9b | worktree-agent-a08ae36a47963ae9b | d573c473 | 2026-12-08 | 2026-12-08 19:51 | 0.70 |
| agent-a0b688ebb3420a22b | worktree-agent-a0b688ebb3420a22b | 94c5fbaf | 2026-12-12 | 2026-12-12 23:10 | 0.75 |
| agent-a0c7c731597a5e3cb | worktree-agent-a0c7c731597a5e3cb | 9d7168d9 | 2026-12-10 | 2026-12-10 21:48 | 0.73 |
| agent-a0e1dd9426d5ff0e8 | l648-zone2-pirate | 7b3571b9 | 2026-12-08 | 2026-12-08 16:44 | 0.70 |
| agent-a154ab5b076760d3b | worktree-agent-a154ab5b076760d3b | a0e617bf | 2026-12-12 | 2026-12-12 14:10 | 0.74 |
| agent-a15d815af889cc692 | worktree-agent-a15d815af889cc692 | 31ba2eb2 | 2026-12-11 | 2026-12-11 20:19 | 0.74 |
| agent-a189e45f49378d00b | worktree-agent-a189e45f49378d00b | c04002e9 | 2026-12-09 | 2026-12-09 22:35 | 0.72 |
| agent-a19bd46501ab6de7e | worktree-agent-a19bd46501ab6de7e | 6b1b57fc | 2026-12-12 | 2026-12-12 18:46 | 0.75 |
| agent-a1c7d9bca5209add3 | worktree-agent-a1c7d9bca5209add3 | 6e606c00 | 2026-12-11 | 2026-12-11 19:56 | 0.74 |
| agent-a1cb40b1070edb7af | worktree-agent-a1cb40b1070edb7af | 5584c107 | 2026-12-09 | 2026-12-09 19:33 | 0.71 |
| agent-a201301c0e627f087 | worktree-agent-a201301c0e627f087 | 56b7f6c5 | 2026-12-12 | 2026-12-12 21:37 | 0.75 |
| agent-a211a121c045d47a2 | worktree-agent-a211a121c045d47a2 | 25839820 | 2026-12-13 | 2026-12-13 00:36 | 0.75 |
| agent-a21bb357677093093 | worktree-agent-a21bb357677093093 | 152467bc | 2026-12-10 | 2026-12-10 21:41 | 0.73 |
| agent-a222f93cbb4e477bd | worktree-agent-a222f93cbb4e477bd | ff3c7223 | 2026-12-08 | 2026-12-08 19:42 | 0.70 |
| agent-a230076468167c3a0 | worktree-agent-a230076468167c3a0 | 25e3d637 | 2026-12-10 | 2026-12-10 15:47 | 0.73 |
| agent-a23c3a58a5a8b679e | worktree-agent-a23c3a58a5a8b679e | d7fc727b | 2026-12-13 | 2026-12-13 00:21 | 0.75 |
| agent-a2561d80a5921b016 | worktree-agent-a2561d80a5921b016 | e7531229 | 2026-12-13 | 2026-12-13 00:24 | 0.75 |
| agent-a272c1ee1d6b55690 | worktree-agent-a272c1ee1d6b55690 | 5fe90a1a | 2026-12-10 | 2026-12-10 20:58 | 0.73 |
| agent-a27780c768cebfc57 | worktree-agent-a27780c768cebfc57 | 407d4039 | 2026-12-13 | 2026-12-13 13:20 | 0.76 |
| agent-a28dcb1c6a0524513 | worktree-agent-a28dcb1c6a0524513 | c32d19f8 | 2026-12-11 | 2026-12-11 18:17 | 0.74 |
| agent-a2ad2c3eed84ca360 | worktree-agent-a2ad2c3eed84ca360 | ca89afb9 | 2026-12-11 | 2026-12-11 15:36 | 0.74 |
| agent-a2e087871e6d94fe5 | worktree-agent-a2e087871e6d94fe5 | 8962c1f8 | 2026-12-09 | 2026-12-09 21:06 | 0.71 |
| agent-a2f6406ee42ca91c7 | worktree-agent-a2f6406ee42ca91c7 | 04d89fd1 | 2026-12-09 | 2026-12-09 22:37 | 0.72 |
| agent-a2f8d4610b0c08608 | worktree-agent-a2f8d4610b0c08608 | 36bb6c19 | 2026-12-11 | 2026-12-11 20:10 | 0.74 |
| agent-a2fe01f16e67e9983 | worktree-agent-a2fe01f16e67e9983 | 038799c7 | 2026-12-07 | 2026-12-07 17:55 | 0.70 |
| agent-a30a572bd3b39eb38 | worktree-agent-a30a572bd3b39eb38 | 805afbf7 | 2026-12-10 | 2026-12-10 20:46 | 0.73 |
| agent-a314ef466e8729050 | worktree-agent-a314ef466e8729050 | 21cc90df | 2026-12-12 | 2026-12-12 11:42 | 0.74 |
| agent-a31ef803d83bd53d8 | worktree-agent-a31ef803d83bd53d8 | 7f14fde0 | 2026-12-10 | 2026-12-10 22:15 | 0.73 |
| agent-a365111c87ee57695 | worktree-agent-a365111c87ee57695 | 26516a50 | 2026-12-15 | 2026-12-15 17:13 | 0.78 |
| agent-a367364421ecd31f6 | worktree-agent-a367364421ecd31f6 | 4ce8486c | 2026-12-12 | 2026-12-12 17:32 | 0.75 |
| agent-a383a5d397427d0ba | worktree-agent-a383a5d397427d0ba | 530a1d40 | 2026-12-11 | 2026-12-11 15:41 | 0.74 |
| agent-a38f1b322d58339e6 | worktree-agent-a38f1b322d58339e6 | d9c4e629 | 2026-12-11 | 2026-12-11 17:22 | 0.74 |
| agent-a3ad0ea38ed7ace90 | worktree-agent-a3ad0ea38ed7ace90 | 61f07557 | 2026-12-08 | 2026-12-08 16:44 | 0.70 |
| agent-a3d0bbeaa29f53412 | worktree-agent-a3d0bbeaa29f53412 | e5346a9f | 2026-12-10 | 2026-12-10 17:01 | 0.73 |
| agent-a3e782c5310c100bb | worktree-agent-a3e782c5310c100bb | c7dc167a | 2026-12-12 | 2026-12-12 19:19 | 0.75 |
| agent-a3ef5876e8f46eeb2 | worktree-agent-a3ef5876e8f46eeb2 | 97623d28 | 2026-12-14 | 2026-12-14 16:52 | 0.77 |
| agent-a40c5c8991f05742e | worktree-agent-a40c5c8991f05742e | d589bfbb | 2026-12-11 | 2026-12-11 17:54 | 0.74 |
| agent-a41599c7298abf1fb | worktree-agent-a41599c7298abf1fb | cd75037d | 2026-12-09 | 2026-12-09 17:53 | 0.71 |
| agent-a421ebcc4862c2329 | worktree-agent-a421ebcc4862c2329 | 4c998f0c | 2026-12-10 | 2026-12-10 22:03 | 0.73 |
| agent-a46ac803a7b5c2f7e | worktree-agent-a46ac803a7b5c2f7e | 9a7bea6a | 2026-12-13 | 2026-12-13 00:37 | 0.75 |
| agent-a48c696b4852ac612 | worktree-agent-a48c696b4852ac612 | 3131ded0 | 2026-12-10 | 2026-12-10 16:04 | 0.73 |
| agent-a49da727a73e4e07d | worktree-agent-a49da727a73e4e07d | 9b1dffa1 | 2026-12-08 | 2026-12-08 19:52 | 0.70 |
| agent-a49df4712c3d32620 | worktree-agent-a49df4712c3d32620 | 81dcd198 | 2026-12-12 | 2026-12-12 23:06 | 0.75 |
| agent-a4a5c8e168588a7a1 | worktree-agent-a4a5c8e168588a7a1 | 7beeb54a | 2026-12-09 | 2026-12-09 19:50 | 0.71 |
| agent-a4cc12e69eef34177 | worktree-agent-a4cc12e69eef34177 | 8af1d838 | 2026-12-11 | 2026-12-11 17:05 | 0.74 |
| agent-a4d4e08fee547f405 | worktree-agent-a4d4e08fee547f405 | 4f6e609d | 2026-12-12 | 2026-12-12 17:49 | 0.75 |
| agent-a4d7d0c0a4fe35e10 | worktree-agent-a4d7d0c0a4fe35e10 | b40701ee | 2026-12-14 | 2026-12-14 19:15 | 0.77 |
| agent-a4dc464f57ea105c3 | worktree-agent-a4dc464f57ea105c3 | 0ac73d1d | 2026-12-08 | 2026-12-08 18:48 | 0.70 |
| agent-a4e4850e2a0be092e | worktree-agent-a4e4850e2a0be092e | 8b74b7e6 | 2026-12-12 | 2026-12-12 14:15 | 0.74 |
| agent-a4ee648d19ace9da0 | worktree-agent-a4ee648d19ace9da0 | c67b1700 | 2026-12-07 | 2026-12-07 18:47 | 0.70 |
| agent-a53d95a4ede3e2ad7 | worktree-agent-a53d95a4ede3e2ad7 | c9a1bf5e | 2026-12-07 | 2026-12-07 22:13 | 0.70 |
| agent-a543bf9b17c64e1a9 | worktree-agent-a543bf9b17c64e1a9 | b8481973 | 2026-12-11 | 2026-12-11 18:10 | 0.74 |
| agent-a59512ceef1887c01 | worktree-agent-a59512ceef1887c01 | 7c5498e4 | 2026-12-08 | 2026-12-08 18:54 | 0.70 |
| agent-a5979bc1695999682 | worktree-agent-a5979bc1695999682 | 01ab30fa | 2026-12-10 | 2026-12-10 17:07 | 0.73 |
| agent-a5a09010dafdd1ae1 | worktree-agent-a5a09010dafdd1ae1 | e67ecea1 | 2026-12-10 | 2026-12-10 15:39 | 0.73 |
| agent-a5be6d3a5e9a3b5f3 | worktree-agent-a5be6d3a5e9a3b5f3 | 6eec0b00 | 2026-12-15 | 2026-12-15 16:49 | 0.78 |
| agent-a5f3c86d29a1a0606 | worktree-agent-a5f3c86d29a1a0606 | 591a1041 | 2026-12-13 | 2026-12-13 00:57 | 0.75 |
| agent-a5f9764963993c658 | worktree-agent-a5f9764963993c658 | 11298321 | 2026-12-10 | 2026-12-10 22:10 | 0.73 |
| agent-a61d3a11cbb1ce2b9 | worktree-agent-a61d3a11cbb1ce2b9 | 182fda89 | 2026-12-15 | 2026-12-15 17:25 | 0.78 |
| agent-a629b464626518dd0 | worktree-agent-a629b464626518dd0 | 7489141d | 2026-12-15 | 2026-12-15 16:39 | 0.78 |
| agent-a68582e3129bb1802 | worktree-agent-a68582e3129bb1802 | 829fb186 | 2026-12-09 | 2026-12-09 16:13 | 0.71 |
| agent-a69f750a4fdc95afa | worktree-agent-a69f750a4fdc95afa | 796f10bb | 2026-12-13 | 2026-12-13 01:03 | 0.75 |
| agent-a6c7fb92b13dac513 | worktree-agent-a6c7fb92b13dac513 | 7a824d53 | 2026-12-11 | 2026-12-11 18:20 | 0.74 |
| agent-a7341f3b97abf395a | worktree-agent-a7341f3b97abf395a | af228355 | 2026-12-11 | 2026-12-11 15:26 | 0.74 |
| agent-a74151885d201d4ea | worktree-agent-a74151885d201d4ea | fb46398a | 2026-12-10 | 2026-12-10 20:45 | 0.73 |
| agent-a747ecd8e451f8cb8 | worktree-agent-a747ecd8e451f8cb8 | 523e4fb8 | 2026-12-11 | 2026-12-11 18:10 | 0.74 |
| agent-a75edf6fde5d1a503 | worktree-agent-a75edf6fde5d1a503 | 1d1a0892 | 2026-12-13 | 2026-12-13 00:34 | 0.75 |
| agent-a793fd6f30035bf51 | worktree-agent-a793fd6f30035bf51 | 9619b91c | 2026-12-12 | 2026-12-12 11:44 | 0.74 |
| agent-a7a732e6bf627dbab | worktree-agent-a7a732e6bf627dbab | 1d192164 | 2026-12-13 | 2026-12-13 00:25 | 0.75 |
| agent-a7cd62a667f86d98a | worktree-agent-a7cd62a667f86d98a | d5ce20ee | 2026-12-11 | 2026-12-11 15:43 | 0.74 |
| agent-a7efa90f76af853e0 | worktree-agent-a7efa90f76af853e0 | b75e363f | 2026-12-11 | 2026-12-11 15:14 | 0.74 |
| agent-a7ff1c6b2f5e34fee | worktree-agent-a7ff1c6b2f5e34fee | 5f1bdeae | 2026-12-11 | 2026-12-11 18:09 | 0.74 |
| agent-a80e4e97f1ae3fcb2 | worktree-agent-a80e4e97f1ae3fcb2 | 9d9928e6 | 2026-12-11 | 2026-12-11 18:38 | 0.74 |
| agent-a8708fedece4bcd96 | worktree-agent-a8708fedece4bcd96 | 9023a291 | 2026-12-13 | 2026-12-13 00:25 | 0.75 |
| agent-a870f42e05b698061 | worktree-agent-a870f42e05b698061 | 7d1f2729 | 2026-12-12 | 2026-12-12 21:57 | 0.75 |
| agent-a89f01917c6cd2bcc | worktree-agent-a89f01917c6cd2bcc | 55e55387 | 2026-12-11 | 2026-12-11 15:09 | 0.74 |
| agent-a89f62d38173b1ef9 | worktree-agent-a89f62d38173b1ef9 | 76701091 | 2026-12-10 | 2026-12-10 23:16 | 0.73 |
| agent-a8a8c989468be0c80 | worktree-agent-a8a8c989468be0c80 | bd4db932 | 2026-12-07 | 2026-12-07 21:47 | 0.70 |
| agent-a8d9f5384d90682f9 | worktree-agent-a8d9f5384d90682f9 | cb2d71fb | 2026-12-13 | 2026-12-13 00:22 | 0.75 |
| agent-a8dfd611ea3687d87 | worktree-agent-a8dfd611ea3687d87 | ccbfcf81 | 2026-12-10 | 2026-12-10 16:07 | 0.73 |
| agent-a8f195aabc255a815 | worktree-agent-a8f195aabc255a815 | cb1c3118 | 2026-12-12 | 2026-12-12 13:24 | 0.74 |
| agent-a910d27b56a1130db | worktree-agent-a910d27b56a1130db | 18639bab | 2026-12-07 | 2026-12-07 20:26 | 0.70 |
| agent-a9184495527fe4b14 | worktree-agent-a9184495527fe4b14 | 20ded6cb | 2026-12-12 | 2026-12-12 13:40 | 0.74 |
| agent-a9349956ea80ce0ce | worktree-agent-a9349956ea80ce0ce | 98bacb44 | 2026-12-11 | 2026-12-11 18:17 | 0.74 |
| agent-a94ee66d1153cad32 | worktree-agent-a94ee66d1153cad32 | e712eb07 | 2026-12-10 | 2026-12-10 15:46 | 0.73 |
| agent-a9659848eb805b82b | worktree-agent-a9659848eb805b82b | cfc92c00 | 2026-12-10 | 2026-12-10 16:03 | 0.73 |
| agent-a96c0e571b7f28c0c | worktree-agent-a96c0e571b7f28c0c | bb41d969 | 2026-12-09 | 2026-12-09 16:43 | 0.71 |
| agent-a990c4149f08d63b0 | worktree-agent-a990c4149f08d63b0 | 27d06019 | 2026-12-12 | 2026-12-12 21:35 | 0.75 |
| agent-a9a05724c2ea3ffa6 | worktree-agent-a9a05724c2ea3ffa6 | 82834722 | 2026-12-11 | 2026-12-11 18:20 | 0.74 |
| agent-a9ad6abc6d77ec193 | worktree-agent-a9ad6abc6d77ec193 | ec16039c | 2026-12-13 | 2026-12-13 10:05 | 0.75 |
| agent-a9c3b725bd37ac306 | worktree-agent-a9c3b725bd37ac306 | a5275651 | 2026-12-07 | 2026-12-07 19:40 | 0.70 |
| agent-a9d19fe768ff49b5d | worktree-agent-a9d19fe768ff49b5d | 4c05c952 | 2026-12-12 | 2026-12-12 22:44 | 0.75 |
| agent-a9e1d9f07a3d420cf | worktree-agent-a9e1d9f07a3d420cf | 052bfc25 | 2026-12-12 | 2026-12-12 21:39 | 0.75 |
| agent-a9f4c83f362387ecd | worktree-agent-a9f4c83f362387ecd | 5ccced7c | 2026-12-13 | 2026-12-13 10:02 | 0.75 |
| agent-a9f9841b28184a657 | worktree-agent-a9f9841b28184a657 | b38cc22c | 2026-12-10 | 2026-12-10 21:22 | 0.73 |
| agent-aa78dc3b12f7d9a62 | worktree-agent-aa78dc3b12f7d9a62 | 4b21b379 | 2026-12-08 | 2026-12-08 19:40 | 0.70 |
| agent-aa8ac28cefa455081 | worktree-agent-aa8ac28cefa455081 | a7e8868d | 2026-12-15 | 2026-12-15 17:20 | 0.78 |
| agent-aa93e72e513e3829d | simulateur-v1 | c3c358e5 | 2026-12-01 | 2026-12-04 18:19 | 0.68 |
| agent-aac8eeed3a3ac4282 | worktree-agent-aac8eeed3a3ac4282 | 24c10b56 | 2026-12-12 | 2026-12-12 16:45 | 0.75 |
| agent-aae902bc3e24ade3f | worktree-agent-aae902bc3e24ade3f | 37cb0a72 | 2026-12-11 | 2026-12-11 15:19 | 0.74 |
| agent-aaf72220083dadfc4 | worktree-agent-aaf72220083dadfc4 | 729c1a26 | 2026-12-11 | 2026-12-11 18:25 | 0.74 |
| agent-ab012a7c011a57e9f | worktree-agent-ab012a7c011a57e9f | 00a865b3 | 2026-12-12 | 2026-12-12 22:12 | 0.75 |
| agent-ab0387f2c144d9bcf | worktree-agent-ab0387f2c144d9bcf | 1c60a623 | 2026-12-09 | 2026-12-09 22:05 | 0.72 |
| agent-ab17e9a5d8826d644 | worktree-agent-ab17e9a5d8826d644 | 0e9829d3 | 2026-12-09 | 2026-12-09 20:57 | 0.71 |
| agent-ab241aef48d397bbf | worktree-agent-ab241aef48d397bbf | 84a18b15 | 2026-12-13 | 2026-12-13 00:37 | 0.75 |
| agent-ab3a5e68f0e87e90c | worktree-agent-ab3a5e68f0e87e90c | de8a2f67 | 2026-12-10 | 2026-12-10 21:54 | 0.73 |
| agent-ab655898ee4c4500f | worktree-agent-ab655898ee4c4500f | 610156d0 | 2026-12-09 | 2026-12-09 21:25 | 0.71 |
| agent-ab6a31fa6b56555f5 | worktree-agent-ab6a31fa6b56555f5 | 4a2e45f7 | 2026-12-09 | 2026-12-09 15:45 | 0.71 |
| agent-ab84e81b4b77a82da | worktree-agent-ab84e81b4b77a82da | 8bcb61a7 | 2026-12-10 | 2026-12-10 16:02 | 0.73 |
| agent-abb1f1f17f5318cc1 | worktree-agent-abb1f1f17f5318cc1 | d2f9fcd8 | 2026-12-11 | 2026-12-11 18:25 | 0.74 |
| agent-abc652d5dc9f01331 | worktree-agent-abc652d5dc9f01331 | 094edf16 | 2026-12-08 | 2026-12-08 19:43 | 0.70 |
| agent-abe7b5ca40102f459 | worktree-agent-abe7b5ca40102f459 | 05252c29 | 2026-12-10 | 2026-12-10 22:10 | 0.73 |
| agent-abe92e6580a6bd154 | worktree-agent-abe92e6580a6bd154 | 326a4ab8 | 2026-12-11 | 2026-12-11 19:26 | 0.74 |
| agent-abebad3b3a1f65492 | worktree-agent-abebad3b3a1f65492 | e69e43ea | 2026-12-09 | 2026-12-09 18:01 | 0.71 |
| agent-abf37ca2490717e55 | worktree-agent-abf37ca2490717e55 | 857b6f83 | 2026-12-11 | 2026-12-11 15:12 | 0.74 |
| agent-ac10b537ec579b703 | worktree-agent-ac10b537ec579b703 | 749cdd0c | 2026-12-09 | 2026-12-09 22:45 | 0.72 |
| agent-ac1b689ce97b2efb9 | worktree-agent-ac1b689ce97b2efb9 | 9953df5f | 2026-12-12 | 2026-12-12 19:03 | 0.75 |
| agent-ac1f4f724e17475ea | worktree-agent-ac1f4f724e17475ea | 33d16b56 | 2026-12-11 | 2026-12-11 19:42 | 0.74 |
| agent-ac36b73d0d94217e7 | worktree-agent-ac36b73d0d94217e7 | dac5a057 | 2026-12-10 | 2026-12-10 21:21 | 0.73 |
| agent-ac3a2f72cdf818793 | worktree-agent-ac3a2f72cdf818793 | 247fa02b | 2026-12-10 | 2026-12-10 20:56 | 0.73 |
| agent-ac3f2cc78d74a6771 | worktree-agent-ac3f2cc78d74a6771 | fc45fca6 | 2026-12-13 | 2026-12-13 00:36 | 0.75 |
| agent-ac4f7e0f5fbe5d970 | worktree-agent-ac4f7e0f5fbe5d970 | 68d93900 | 2026-12-10 | 2026-12-10 16:41 | 0.73 |
| agent-ac5471ce9c33f55bc | worktree-agent-ac5471ce9c33f55bc | 548574f7 | 2026-12-10 | 2026-12-10 18:05 | 0.73 |
| agent-acac1eaea0ff5131d | worktree-agent-acac1eaea0ff5131d | 37d267f9 | 2026-12-07 | 2026-12-07 18:14 | 0.70 |
| agent-acbede172ec1a391c | worktree-agent-acbede172ec1a391c | a2db9658 | 2026-12-10 | 2026-12-10 16:54 | 0.73 |
| agent-ace012c3fe3638ab1 | worktree-agent-ace012c3fe3638ab1 | 2a049a63 | 2026-12-12 | 2026-12-12 22:05 | 0.75 |
| agent-acf2ae45dc1f75b79 | worktree-agent-acf2ae45dc1f75b79 | f57e9c77 | 2026-12-10 | 2026-12-10 21:09 | 0.73 |
| agent-ad18b9ac49061de40 | worktree-agent-ad18b9ac49061de40 | 98781a80 | 2026-12-10 | 2026-12-09 23:31 | 0.72 |
| agent-ad1a2c24a5bbc7864 | worktree-agent-ad1a2c24a5bbc7864 | 20c3ba8c | 2026-12-14 | 2026-12-14 18:52 | 0.77 |
| agent-ad20503c57075a523 | worktree-agent-ad20503c57075a523 | 45318cf1 | 2026-12-11 | 2026-12-11 15:24 | 0.74 |
| agent-ad242ae3b267f9426 | worktree-agent-ad242ae3b267f9426 | e140f590 | 2026-12-09 | 2026-12-09 21:18 | 0.71 |
| agent-ad249bfeecc641b6d | worktree-agent-ad249bfeecc641b6d | e1a4c31b | 2026-12-11 | 2026-12-11 15:11 | 0.74 |
| agent-ad28a5c8116144de8 | worktree-agent-ad28a5c8116144de8 | 8a789342 | 2026-12-12 | 2026-12-12 19:19 | 0.75 |
| agent-ad2f4d2031b2b5094 | worktree-agent-ad2f4d2031b2b5094 | fc7b1a71 | 2026-12-12 | 2026-12-12 18:52 | 0.75 |
| agent-ad333951d4512187f | worktree-agent-ad333951d4512187f | 0cf94ff7 | 2026-12-12 | 2026-12-12 19:29 | 0.75 |
| agent-ad3fdefd410ca145b | worktree-agent-ad3fdefd410ca145b | 2786b4ab | 2026-12-12 | 2026-12-12 16:52 | 0.75 |
| agent-ad8886ebec0ec3163 | worktree-agent-ad8886ebec0ec3163 | 96c313ad | 2026-12-13 | 2026-12-13 11:20 | 0.76 |
| agent-adbd14905c889f2b5 | worktree-agent-adbd14905c889f2b5 | d335b66c | 2026-12-11 | 2026-12-11 19:29 | 0.74 |
| agent-adebe3cf5f73402aa | worktree-agent-adebe3cf5f73402aa | 1f4f9798 | 2026-12-09 | 2026-12-09 19:33 | 0.71 |
| agent-ae03d924f840d71e2 | worktree-agent-ae03d924f840d71e2 | 01bcf5c8 | 2026-12-11 | 2026-12-11 15:21 | 0.74 |
| agent-ae2158a9e0ca4fd9d | worktree-agent-ae2158a9e0ca4fd9d | 3360f802 | 2026-12-12 | 2026-12-12 13:42 | 0.74 |
| agent-ae535341e218bb689 | worktree-agent-ae535341e218bb689 | 64860ca6 | 2026-12-12 | 2026-12-12 18:47 | 0.75 |
| agent-ae59a2df45a2fc2ab | worktree-agent-ae59a2df45a2fc2ab | 79187980 | 2026-12-12 | 2026-12-12 23:08 | 0.75 |
| agent-ae71aebe7034cfc9e | worktree-agent-ae71aebe7034cfc9e | 08bea9a2 | 2026-12-07 | 2026-12-07 19:14 | 0.70 |
| agent-ae7fbae258072ea65 | (detached) | 0683ddc4 | 2026-12-13 | 2026-12-13 19:15 | 0.76 |
| agent-ae8a01bdf3bdf9e5c | worktree-agent-ae8a01bdf3bdf9e5c | 39ccb44e | 2026-12-12 | 2026-12-12 13:28 | 0.74 |
| agent-ae940b8f01092b18c | worktree-agent-ae940b8f01092b18c | c0ddfc9d | 2026-12-12 | 2026-12-12 23:06 | 0.75 |
| agent-ae962cf044c41df41 | worktree-agent-ae962cf044c41df41 | b1478e26 | 2026-12-08 | 2026-12-08 19:19 | 0.70 |
| agent-aeb0d8f3d8b32bedd | worktree-agent-aeb0d8f3d8b32bedd | 575984ae | 2026-12-11 | 2026-12-11 18:05 | 0.74 |
| agent-aeb320ef252139b01 | worktree-agent-aeb320ef252139b01 | 4fce5657 | 2026-12-09 | 2026-12-09 17:05 | 0.71 |
| agent-aec0214dda236e140 | worktree-agent-aec0214dda236e140 | f7a1824e | 2026-12-07 | 2026-12-07 21:14 | 0.70 |
| agent-af510dd9c9312e474 | worktree-agent-af510dd9c9312e474 | d62fd4d4 | 2026-12-11 | 2026-12-11 15:23 | 0.74 |
| agent-af5b74d395cc326cc | worktree-agent-af5b74d395cc326cc | 7b0d0d9e | 2026-12-13 | 2026-12-13 11:43 | 0.76 |
| agent-af67b0541c5578fa7 | worktree-agent-af67b0541c5578fa7 | f4b3f26d | 2026-12-09 | 2026-12-09 19:32 | 0.71 |
| agent-af793ba2308d733a5 | worktree-agent-af793ba2308d733a5 | 55b88543 | 2026-12-09 | 2026-12-09 16:19 | 0.71 |
| agent-af80cd2b9f60e4270 | worktree-agent-af80cd2b9f60e4270 | d73cc718 | 2026-12-09 | 2026-12-09 20:38 | 0.71 |
| agent-af825c62c0a75d7e0 | worktree-agent-af825c62c0a75d7e0 | bb3fd898 | 2026-12-11 | 2026-12-11 17:00 | 0.74 |
| agent-af85ed69912baeea3 | worktree-agent-af85ed69912baeea3 | ec9952f2 | 2026-12-08 | 2026-12-08 20:01 | 0.70 |
| agent-af97bc2ef7105d149 | worktree-agent-af97bc2ef7105d149 | d40dc4b8 | 2026-12-07 | 2026-12-07 17:43 | 0.70 |
| agent-af9aedce64cc1bf0d | worktree-agent-af9aedce64cc1bf0d | 8a9db41c | 2026-12-12 | 2026-12-12 18:50 | 0.75 |
| agent-af9d39544ae0fa62b | worktree-agent-af9d39544ae0fa62b | d171d07a | 2026-12-13 | 2026-12-13 13:21 | 0.76 |
| agent-af9dfe411558edade | worktree-agent-af9dfe411558edade | 9824a34c | 2026-12-12 | 2026-12-12 22:19 | 0.75 |
| agent-afa76e4f0680c12e4 | worktree-agent-afa76e4f0680c12e4 | 7393cbff | 2026-12-08 | 2026-12-08 18:48 | 0.70 |
| agent-afb7bf58d3e7c66eb | worktree-agent-afb7bf58d3e7c66eb | 6febca14 | 2026-12-10 | 2026-12-10 21:50 | 0.73 |
| agent-afcb2cffd1a1748fa | worktree-agent-afcb2cffd1a1748fa | 856689c7 | 2026-12-10 | 2026-12-10 21:11 | 0.73 |
| agent-afe3b5e84ab329e7d | worktree-agent-afe3b5e84ab329e7d | 81212c34 | 2026-12-09 | 2026-12-09 22:32 | 0.72 |
| autocollect | agents/autocollect | ac61541c | 2026-12-11 | 2026-12-11 15:25 | 0.74 |
| devprod | agents/devprod | 7ffc5699 | 2026-12-11 | 2026-12-11 20:55 | 0.74 |
| fusion-0912 | agents/fusion-0912 | 55b88543 | 2026-12-09 | 2026-12-09 16:22 | 0.71 |
| fusion-0912b | agents/fusion-0912b | 82485636 | 2026-12-09 | 2026-12-09 17:56 | 0.71 |
| fusion-0912c | agents/fusion-0912c | 1acf95de | 2026-12-09 | 2026-12-09 18:10 | 0.71 |
| fusion-1212b | agents/fusion-1212b | da4f40e5 | 2026-12-12 | 2026-12-12 13:22 | 0.74 |
| fusion-1212d | agents/fusion-1212d | ad2be0f6 | 2026-12-12 | 2026-12-12 14:23 | 0.74 |
| fusion2 | agents/fusion2 | 17e9c1ae | 2026-12-11 | 2026-12-11 16:02 | 0.74 |
| l699-l701 | l699-l701-catalogue | a063229e | 2026-12-10 | 2026-12-10 15:58 | 0.73 |
| lc | agents/lc | 39cb50fe | 2026-12-11 | 2026-12-11 17:31 | 0.74 |
| sl | agents/sl | fe39241d | 2026-12-11 | 2026-12-11 16:23 | 0.74 |
| zone2-chances | agents/zone2-chances | 950ddb6d | 2026-12-09 | 2026-12-09 15:43 | 0.71 |