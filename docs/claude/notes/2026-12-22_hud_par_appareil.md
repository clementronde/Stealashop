# L-1005 : HUD par appareil, places validées par Clément le 22/12

Image : `docs/claude/captures/2026-12-22_hud/telephone_v2.jpg`

Clément → Cantin : HUD par appareil (22/12). Places validées (« la HUD est nice »). Pas encore posé.

Ce qui change. Haut : panneau de zone compact au centre ; cadeau, invitation, réglages en haut à droite. Droite : pub x2 Speed, x2 Speed en Robux juste dessous (les deux ensemble), puis Display. Bas : force, vitesse, argent hors du joystick ; barre d'objets au centre ; « Night in » tout en bas à droite.

Aucun code pour : les trois boutons en haut à droite (la pose met FollowTopbarInset = false), les deux offres (déjà indépendantes), leur taille et leur place, la place de la barre d'objets, « Night in » sur PC.

À faire dans le code :
1. Tactile (téléphone et tablette) : appliquer l'attribut PhonePosition à UI_HUD.BottomLeft et DropButton, comme pour NightCountdown.
2. Tactile : remonter « +$/s » sur la ligne de la vitesse (UIPadding sur CashRow.Income, haut -2,45, bas +2,45).
3. Téléphone (petit côté < 500) : cases de la barre d'objets 44 px (MinSize 44), espace 2.
4. Téléphone : « Night in » 120 × 24, texte 13 px fixe sans retour à la ligne, sans UIPadding, Position (1,-6,1,6) ; lune 12 px à gauche du texte.
5. Panneau de zone : taille à lui (plus la largeur du bandeau d'achat), UIScale 1 au téléphone, 1,2 tablette, 1,27 PC ; dans la barre de Roblox (y = -inset + 8 ; console 4) ; plus de réduction à 0,7 hors du tapis. Son dessin change encore : Clément choisit.
6. Cartes WANTED ou intrus affichées : cacher le panneau de zone (elles passent devant).
7. Liste des joueurs de Roblox (PC, tablette) : elle s'ouvre en haut à droite et peut recouvrir les trois boutons. Proposition : SetCoreGuiEnabled(PlayerList, false), le jeu n'a pas de leaderstats. Sinon, à dire et on descend les boutons.

Par appareil :
- Tablette : points 1, 2, 5, 6, 7. « Night in » : PhonePosition est lu aussi par la tablette, c'est voulu.
- PC : points 5, 6, 7.
- Console : marges télé de L-980 à garder. La marge de -100 sur F2R_RailPC décale la carte de pub à gauche de la colonne : la retirer si ça gêne.

Pose : tools/clement/hud_v2_pose_2026-12-22.luau (DRY_RUN = true par défaut, sauvegarde, REVERT). À poser avec ces points : sans eux, la barre d'objets recouvre les compteurs et « Night in » sur téléphone.
Vérifié sur des copies à 5 tailles (667 × 375, 844 × 390, 1180 × 820, 1920 × 1080, console). Pas testé en Play ni sur un vrai appareil. Le script de pose n'a pas encore été lancé.
