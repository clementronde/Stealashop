# Anomalies connues et demandes encore utiles, relevées dans les fiches de test (remise à zéro du 17/12)

Remise à zéro des tests humains (décision permanente de Cantin, 17/12 tard). Une fiche retirée ou regroupée ne perd pas ce qu'elle signalait : chaque anomalie connue, demande de correction, arbitrage ou banc à écrire qui y figurait est repris ici, en une ligne, avec l'ID d'origine. Texte complet de la fiche : `docs/Liaison-Historique.md`, section « Tests retirés le 17/12 ». Une ligne réglée se retire d'ici.

| ID d'origine | Fiche | Anomalie, demande ou arbitrage | À suivre |
| --- | --- | --- | --- |
| T-292 | regroupée dans T-733 | Bug connu non corrigé : à la manette, l'invite Y « Unlock display » apparaît quand le prochain achat est l'étage. | Correctif code ; T-733 le revoit |
| T-547 | retirée | Bug PROD connu : portail (mur de nuit) entrouvert. | Correctif code |
| T-417 | gardée (Clément) | Raté le 16/12 (Clément, Play DEV) : aucune icône Robux ne part au clic d'un achat ; pas de survol sur les boutons de l'Exclusive Crate ; Exclusive Crate et VIP pas achetables au clic. Depuis : T-858 passé le 17/12 (un vrai achat validé) et caisse en Réserve. | Le clic sur le VIP est revu dans T-761 |
| T-867 | retirée (Réserve : `AdminPollsTab`) | Retour de Clément du 16/12 : aucune fenêtre de vote chez le non-admin ; correctif prouvé seulement sur un faux écran. | À rejouer quand les sondages sortent de la Réserve (`UI_Poll`) |
| T-602 | retirée | La fiche nomme encore un réglage « OTHERS' AURAS » (il coupe les traînées des autres) alors que les auras sont retirées depuis le 07/12 et que T-684 demandait plus aucun texte « Aura » : à vérifier dans le DEV ; les V0 de HUD SIZE et PERFORMANCE MODE n'ont pas été validées par Cantin. | Texte du réglage (Clément ou code) ; V0 à Cantin |
| T-799 | regroupée dans T-649 | À trancher : `ShopGlassExit.Locked` reste faux si `ShopLock` est coupé à chaud. | Arbitrage code (Ironix) |
| T-803 | regroupée dans T-857 | Point connu : après une descente du tapis, console puis bande, le joueur remonte (règle d'avant). | Décider si c'est voulu |
| T-750 | regroupée dans T-863 | La fiche disait « la case 1 h donne un objet fixe (Flying Saucer) : fiche à corriger » ; T-863 l'écrit désormais. | Fait dans T-863 |
| T-501 | retirée | Limite connue : un vieux profil arrêté à l'étape 5 ou plus du tuto (flèche du tuto). | Rien tant qu'aucun joueur ne le signale |
| T-513 | retirée | Un 2e joueur arrivé à plus de 300 studs pendant une ouverture ne reçoit pas la scène (`RevealController.luau:1455`) : il peut voir l'autre frapper le vide. | Correctif seulement si un joueur le signale |
| T-848 | retirée | Le bouton de verrou au sol attend la pose de `LockButton` par Clément (aussi noté « BLOQUÉ » dans T-877). | Liaison, côté Clément |
| T-248 | retirée | Coffre de la semaine : la fiche attendait `WeeklyChest` dans `UI_Rewards` (Clément). | Vérifier qu'il est livré |
| T-249 | retirée | Quêtes : la fiche attendait `UI_Quests`, `QuestsButton` et `WheelButton` (Clément). | Vérifier qu'ils sont livrés |
| T-584 | retirée | Animation de la lampe torche du vigile attendue de Clément (L-623). | L-623 |
| T-544 | retirée | Bords de l'écran teintés à l'éclatement Rare+ : rien à voir tant que l'image de Clément n'est pas publiée. | Liaison, côté Clément |
| T-087 | retirée | Raté le 15/11 (témoin qui filme la casse), corrigé en partie le 15/11, flash et téléphone refaits par Clément le 16/11 ; jamais revu depuis. | À remarquer en jouant |
| T-606 | retirée | Arbitrage de Cantin jamais rendu : un objet offert rapporte en moyenne ×11,6 (médiane ×1,26) ; est-ce voulu ? | Cantin (économie) |
| T-355 | partie rendu gardée (Clément) | Arbitrage de Cantin : gerbe à la couleur de rareté, crépitement dès Légendaire, confettis, son (non codés) : coder ou Réserve ; seuil de 25 000 $/s périmé dans le banc a475, à réécrire. | Cantin, puis code |
| T-601 | retirée | Arbitrage : cacher la jauge du fourgon derrière les murs ? | Cantin |
| T-579 | retirée | Arbitrage de réglage : streaming à 512 studs (actuel) ou V0 de L-839. | Cantin |
| T-550 | retirée | Question à Clément (L-615) : à deux voleurs dans le même magasin, le 2e n'est poursuivi par personne : voulu ou non ? | L-615 |
| T-888 | retirée | Réglage de l'aiguille du crochetage à décider (L-951) ; Cantin veut que réussir les 4 tests soit vraiment dur, sans descendre sous 0,2 s. | L-951 |
| T-565 | retirée | Banc `fourgonseuils` à écrire (seuils du fourgon blindé par zone). | Banc à écrire |
| T-844 | retirée | Bornes 70 / 71 signes de l'annonce admin : banc à écrire. | Banc à écrire |
| T-875 | gardée (Clément) | La fiche juge le film v22b ; le film V29 est allumé au DEV depuis le 17/12 (c4966aed) : la fiche est peut-être à refaire pour la V29. | Clément confirme |
| T-303 | gardée (Clément) | Le site RoundStone classe la fiche « bloquée » à cause du mot « raté » dans ses critères (« flash raté »), sans raté réel ; L-959 demande en plus si les chevrons du braquage doivent encore s'afficher. | L-959 |
