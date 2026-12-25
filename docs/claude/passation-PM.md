# Passation du Chef de projet

Mise à jour : 25/12/2026 vers 22 h. À remplacer à chaque passation, jamais à empiler. L'état du jeu côté visuel est dans `ETAT_ACTUEL.md`.

## Validation visuelle du 17 décembre 2026

Clément confirme ce rappel pour les prochaines livraisons. Il précise les modalités de contrôle du 16 décembre et prime sur les demandes de Play systématique. Les contrats et les exigences de fidélité restent inchangés.

> Vérifier le composant modifié avant remise. Réutiliser les preuves du parcours commun. Signaler immédiatement les écarts qui empêchent ou trompent le joueur. Regrouper les finitions pour la prochaine retouche. Ne demander un Play supplémentaire que pour une observation manquante précise.

Un seul contrôle du composant suffit. Réutiliser le résultat d’Ironix s’il couvre la même racine, la même version sauvegardée et la révision applicable du contrat, y compris les noms et chemins consommés, les classes interactives et les états dynamiques neutres. Indiquer les mesures impossibles. Ironix centralise le tri, les bancs et les preuves techniques. Ne pas créer de seconde liste.

Décrire d’abord la conséquence pour le joueur. En cas de blocage ou d’information trompeuse, prévenir immédiatement Ironix sur la ligne L- existante et suspendre uniquement ce composant jusqu’à correction ou retrait du périmètre. Pour un doute de branchement, comparer l’attendu à l’observé et laisser Ironix vérifier le raccord. Reporter les finitions décoratives sans les déclarer validées.

Réutiliser la capture ou la vidéo de Cantin si elle montre le bon état et la bonne version. Sinon préciser le seul plan manquant. Confier à Ironix le déclenchement des variantes rares. Clément garde la décision artistique.

## Livraison visuelle du 16 décembre 2026

Avant conversion ou pose, vérifier le contrat en vigueur, les classes interactives, les états dynamiques, les décisions antérieures et les noms réellement consommés. Après la pose, relire la racine en Edit, contrôler la livraison et vérifier la version enregistrée. Signaler toute incompatibilité dans la liaison avec l’attendu et l’observé. Une maquette validée, une pose sauvegardée et une intégration jouable sont trois étapes distinctes.

Lire la dernière liaison L- et le journal Studio, la référence visuelle identifiée dans .claude/skills/sas-ui/valide.md et src/shared/Contract/UI.luau à la révision partagée. Les décisions L-943 et L-945 prévalent pour les deux pilotes. Vérifier les consommateurs et le repli, les doublons, les calques variables au repos, en attente, disponibles et récupérés. Préparer sur copie hors chemin actif avec retour arrière. Une seule personne effectue les poses, l’exécutant Studio habituel. Respecter les jetons, ne jamais arrêter le Play de Cantin.

Avant chaque livraison, retrouver dans la liaison à jour la référence du contrôle partagé d’Ironix. Lancer sa commande en Edit sur la racine réellement livrée et consigner sa révision, le PlaceId, les nombres contrôlés, écarts et non mesurés, la preuve de sauvegarde dans l’historique et le retour arrière. Si le contrôle manque, est interrompu ou sans règle, faire le relevé manuel provisoire et écrire INCOMPLET, contrat attendu. Aucune copie du contrôle commun, aucune écriture dans src/. Bloquer le composant touché en cas de champ requis absent, doublon actif, action inutilisable ou faux état avéré. Actualiser la ligne L- existante, sinon noter « non transmis ». Attendre la confirmation du branchement avant d’annoncer un test. Les parcours T-889 et boutique se font en Play autorisé uniquement, sans achat.

Document reçu de Clément, conservé dans le dossier du chef de projet (copie de correspondance, pas une référence commune) · C:\Users\Charment\OneDrive\Documents\ChatGPT\Steal a shop\Direction-Steal-a-Shop\Protocole-recu-16-12-2026.txt

## Démarrer (après un `/compact` ou dans une session neuve)
1. Vérifier l'état du dépôt et lire la révision partagée sans écraser un arbre modifié, puis `bash tools/liaison-sommaire.sh` : lire seulement les lignes utiles.
2. Lire la fin de la note de reprise : `side-session-notes/local_b14426d3-0e04-4bdd-b8e2-0616e2dd8832/reprise_2026-12-22_nuit2.md`. Elle est tenue minute par minute.
3. Lire dans le vault `_Vault/Routeur.md`, puis `_Vault/Savoir/Gouts_de_Clement.md` et `_Vault/A_FAIRE_Checklist.md`.
4. Prendre la première ligne de « En attente de Clément » : un seul sujet par message.

## Règles de travail en vigueur
- Montrer, valider, poser dans le DEV, écrire la liaison : une validation vaut accord pour poser.
- Rien n'est montré avant la note : 9,5/10 pour un visuel, 9/10 pour un son. L'œil de Clément prime sur la note.
- Dire si une vue est un rendu Blender ou une capture du DEV. Dès qu'une zone est au DEV, montrer des captures du DEV.
- Tout ce qu'on fait est noté dans le vault (Clément, 25/12) ; chaque validation ou refus va dans `Gouts_de_Clement.md` et la note de reprise, dans le même tour.
- Au moins 5 agents quand le travail est indépendant, un seul par fichier ou écran, jamais de sous-agent dans un brief. Fable seulement si Clément le demande. Codex pour les critiques et analyses.
- Studio : un seul opérateur, jeton à la ligne 5 du journal de Studio, l'id MCP change à chaque ouverture. Pas de Play ni d'écran pris sans accord.
- Publication Roblox : `tools/clement/a_publier/publier.ps1`, lots dans `lots.psd1`, lots finis dans `faits.txt`. Clément lance et tape la clé. Jamais `publier_tout.ps1`.
- Push : seul le Chef de projet, depuis un worktree à jour, jamais `src/`.

## En cours au 25/12, 22 h
| Sujet | Où en est-on | Prochaine étape |
| --- | --- | --- |
| Mise en ligne | L-1056 envoyée à Cantin : sept écrans et leurs interrupteurs | Convenir de l'heure de la copie et ne rien poser pendant ce temps ; proposer T-907 |
| Décors des zones | 2, 6, 7, 10, 12 et dos du château validés, lots prêts | Clément lance la publication ; poser 12, 11, 7, 6, 10 ; la 2 avec ou après Noël |
| Zones 3, 4 et 5 | 3 et 5 envoyées ; 4 refusée, versions A et B demandées | Réponse de Clément |
| Index v20 | Planche envoyée | Choix 1 ou 2, puis pose entière : elle règle la ligne rouge L-930 |
| Fin du tuto, Hoverboard | Planche envoyée, `besoin_code.md` prêt | Au oui : pose des textes et nouvelle ligne pour Cantin |
| Sons | 32 sons prêts à écouter ; ouverture v3 en réserve | « Go sons » de Clément |
| Ouverture des caisses | Film entier envoyé | Avis de Clément |
| Lancés à 22 h 04 | Lot unique à valider, admin Mega, passe téléphone, performance des zones, vidéo de la page, objets manquants, documents | Relever les livrables, `P/a_valider_2026-12-25_soir` d'abord |
| Étude des gestes « Nintendo » | Lancée à 22 h 06, `P/gestes_nintendo_2026-12-25` | Relever le livrable |

## En attente de Clément, dans l'ordre conseillé
1. Lancer la publication des décors de zones.
2. Zones 3 et 5 en 3D ; zone 4, A ou B.
3. Panneau roux du mammouth : est-ce la « porte » vue en zone 4 ? Affiches de Noël à 3 panneaux : les retirer (conseil : oui).
4. Fin du tuto : écran du Hoverboard.
5. « Go sons », et accord pour 5 packs CC0.
6. Index v20 : 1 ou 2 (conseil : 1).
7. BAT BAT frappe-t-elle les joueurs ? (conseil : non pour la sortie)
8. REVENGE : griser les deux autres boutons pendant un achat ? (conseil : oui)

Les questions suivantes sont dans `avant_mise_en_ligne_2026-12-25.md`, partie B, et `inventaire_restant_2026-12-25.md`, partie 3 (même dossier que la reprise).

## En attente de Cantin
- T-902, T-904, T-913, puis T-907, et le « oui, publie ».
- La ligne rouge `UI_Index.ZonePanel` : l'accepter, ou attendre l'Index v20.
- Les 12 lignes rouges des ouvriers, côté code.

## Repères
- DEV v3042, ContractChecker 13 / 247 / 31. PROD : version du 20/12 (`47120c77`). Mur de la prochaine zone : 02/01/2027, 16 h ; rien à faire le 26/12.
- Derniers numéros sur origin/main (30b4de00) : L-1058 (réserve d’objets temporaires) et T-920. Le Hoverboard de fin de tuto prendra L-1059.
- Documents : `maj_etats_liaison.py` corrige 17 statuts de la liaison ; `journal_decisions_21_25.md` attend d'être collé dans le doc partagé.
- La section 4 de la passation de Cantin (« Attendu de Clément ») est en grande partie dépassée : le signaler.
- `P/` = `StealAShop-Art/A_VOIR_AU_REVEIL_2026-12-22/_pas_encore/`.
