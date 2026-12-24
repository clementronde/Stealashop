# Nouvelles armes et titre de nuit : ce que le code doit faire (validés par Clément, 24/12)

## Épée et bouclier, bélier, et les autres armes des zones 10 à 12

Validés : **Sword & Shield** et **Battering Ram**. Poing de momie, sceptre, pince et requin-marteau : encore en retouche, ne pas les activer.

Armes des zones 10 à 12 (dessins validés par Clément le 24/12). À brancher une fois la 3D posée dans le DEV et les animations publiées.

| Zone | DisplayName | Id (Config/Tools) | Asset (Assets/Tools) | Icône (Assets/Icons) | Attente et coups (animations neuves) |
| 10 | Mummy Fist | MummyFist | TOOL_PoingMomie | ICON_TOOL_MummyFist | ToolIdle_MummyFist ; Hit_Mummy_Punch, Hit_Mummy_Hammerfist, Hit_Mummy_Backfist |
| 10 | Jackal Sceptre | JackalSceptre | TOOL_SceptreChacal | ICON_TOOL_JackalSceptre | ToolIdle_JackalSceptre ; Hit_Jackal_Smash, Hit_Jackal_Bite, Hit_Jackal_Sweep |
| 11 | Sword & Shield | SwordAndShield | TOOL_EpeeEtBouclier | ICON_TOOL_SwordAndShield | ToolIdle_SwordAndShield ; Hit_Knight_* |
| 11 | Battering Ram | BatteringRam | TOOL_BelierDeSiege | ICON_TOOL_BatteringRam | ToolIdle_BatteringRam ; Hit_Ram_Ram, Hit_Ram_Swing, Hit_Ram_Heave |
| 12 | Lobster Claw | LobsterClaw | TOOL_PinceDeHomard | ICON_TOOL_LobsterClaw | ToolIdle_LobsterClaw ; Hit_Lobster_Smash, Hit_Lobster_Pinch, Hit_Lobster_Side |
| 12 | Hammerhead | Hammerhead | TOOL_RequinMarteau | ICON_TOOL_Hammerhead | ToolIdle_Hammerhead ; Hit_Shark_Swing, Hit_Shark_Dive, Hit_Shark_Ram |

- Contrat : Tool, Handle (MeshPart + SurfaceAppearance), Attachment HitPoint dans Handle, Grip réglée, CanBeDropped coupé, aucun script.
- Battering Ram : tenu à DEUX bras (validé par Clément le 24/12). La main droite tient la première boucle (Grip de l'outil), la main gauche la deuxième, 1,13 stud plus loin vers la tête : ce sont l'attente et les coups qui posent la main gauche, rien à souder. L'attente doit donc jouer en boucle dès que l'arme est en main, course comprise.
- Sword & Shield : une 2e pièce, Shield, reliée au Handle par le Motor6D « Shield ». Ce sont l'attente et les coups qui la portent sur la main gauche, comme les vertèbres du Fish Bone : rien à coder, prepareParts la laisse tranquille. Condition : une animation de cette arme doit toujours jouer quand elle est en main (attente en boucle, y compris en courant), sinon le bouclier revient sur la main droite, dans l'épée.
- Puissance, prix et ordre : à toi, rien n'est fixé côté visuel.

## Baguettes, une dans chaque main (validées)

GiantChopsticks (TOOL_BaguettesGeantes) : une baguette dans chaque main (validé par Clément, 24/12). Aucun code à écrire pour la main gauche.

- Handle : la baguette de la main droite, Tool.Grip habituel (50 degrés).
- Baguette_2 : la baguette de la main gauche. Motor6D « Baguette_2 » sous le Handle (Part0 = Handle, Part1 = Baguette_2, repères confondus sur la prise). Décalage : aucun, il est dans nos animations, image par image, comme « Shield » pour l'épée et bouclier.
- Une seule condition : une de nos animations joue toujours quand l'arme est en main (ToolIdle_GiantChopsticks en boucle, à l'arrêt comme en marche). Sinon Baguette_2 revient sur la baguette droite et on n'en voit qu'une.
- ToolService ne doit pas souder Baguette_2 : elle a déjà son Motor6D.
- Coups : Hit_Chopsticks_Right, Hit_Chopsticks_Left, Hit_Chopsticks_Both, si possible dans cet ordre. Les dégâts partent toujours du HitPoint du Handle.

## Titre NIGHT SURVIVOR (validé, sans coulures)

Côté Clément : `BB_PlayerTag/TitleStyles/NightSurvivor`, posé après publication de l'étoile. En plus des attributs habituels, il contient un cadre `Layout` : `Outer` (contour noir), `Letters` (lettres et contour lilas), `Gleam/Band` (reflet), `Star_1` à `Star_5`. Aucun script.

À coder, trois choses :
1. **Config/Titles** : `{ Id = "NightSurvivor", Label = "NIGHT SURVIVOR", Desc = "Survived a night with a broken alarm" }` (Desc à ta main), derrière un interrupteur. Possédé seulement quand le serveur a compté une nuit tenue ; gardé pour toujours. Personne d'autre ne doit l'avoir : à exclure aussi de GIVE TITLE.
2. **PlayerTitleController** : si le style a un `Layout`, en poser une copie dans `Tag` et cacher `TitleLabel`, au lieu d'appeler `StyleTextWith`. Sinon rien ne change. Sans ce code, le titre s'affiche quand même en version simple (attributs et `TextGradient`).
3. **Le mouvement** : la fonction `animer(layout, t)` de `tools/clement/titre_night_survivor_dev.luau`, à copier telle quelle, avec `t = workspace:GetServerTimeNow()`. Elle bouge le reflet (toutes les 3 s) et les cinq étoiles. À appeler seulement pour les titres à moins de 40 studs environ ; plus loin, le titre reste fixe. Aucun remote.

Taille : inchangée, 0,68 stud. Si on la trouve petite de loin, une variante ajoute 6 pixels : `Layout.Size = UDim2.new(1, 6 * 9.385 / 1.219, .4, 6)`.

À vérifier en jeu : l'onglet TITLES de l'inventaire (il lit le même style), et le titre à 7, 15 et 30 studs sur un vrai téléphone.
