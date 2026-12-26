# Vérification de la version de sortie (nuit du 25 au 26/12/2026)

Branche locale `sortie-2612` : `main` avec 77 interrupteurs passés à `true` pour la PROD. Suite complète, 926 bancs, commit `e3e2c9be` : 691 verts, 16 sans objet, 219 rouges. Les bancs jouent un faux Roblox ; rien ici ne remplace les sept essais.

**Preuve** : les 219 rouges, rejoués sur `main` (`35c23e78`, `854e43cf`), sont verts. Huit demandaient d'abord un accord à une décision de la nuit : un seul son d'arrivée (L-1057 : a75, a154, ecransvol), produits de la PROD créés (a38, a285, armes7a12), copies du dôme et des ailes (pc-steal), film et contour du coffre (a171, vieille copie d'a123). Seuls les réglages changent donc le résultat.

**Causes, par essais séparés** (interrupteurs coupés un groupe à la fois) :

| Cause | Bancs |
|---|---|
| Pièces absentes du faux Roblox (`Humanoid.JumpHeight` pour le poids porté, `ProximityPrompt.TriggerEnded`) : présentes dans le vrai | plus de 90, verts une fois complétées |
| `CarryWeightPhysics` : voleur chargé à 15,95 au lieu de 16, les bancs comptent ses pas | a32, a36, a49, a408, a423, a426, a443, close, intercept… |
| `NightStreetOpen` : plus de renvoi à la maison la nuit | a36, a197, nuitmaison, tutonight |
| Zones 7 à 12 : attentes à 6 zones, 73 objets, 21 armes | zone7, zone7dev, zone7prep, zones8a12, zone2easy, giftvan, odds2, indexf2r, l885, armes14, p1divers |
| Hoverboard à la place du Galaxy Projector en fin de tuto | tutogift, tutov5, tutov7 et leurs « coupe », finale1712cadeau, profils, ref1712rtbf |
| Panneau d'une boutique remplacé, `BB_ShopInfo` attendu | a29, a96, a99, a159, a177, a185, a316, doorbreaker, volsave |
| Caisse à cinq objets : cachée si l'écran n'a que quatre cases | boutique1612, caisseraccords, vitrine1712, protocole1612 |
| Carte PURCHASED à la place du message | a38, achats1312, achatsdecisions, pc1712donneesachats |
| `BatSeenHit`, `LockDuelIntro` | batrewind, trouexpulsion |
| Règles neuves attendues, lues dans les échecs sans essai séparé (duel, liste WANTED, tuto sans l'étape du magasin fermé, tapis à 30 niveaux) | lockchase, verroupiege, wanted2212, a28, a107, a169, l882, tutoaudit, tutov4, l467level, streakdef |

**Un défaut mineur trouvé et corrigé** (`76143e0dc`, offresuncoup) : la carte d'achat partait avec un message vide, d'où un avertissement dans Studio à chaque achat ; aucun effet pour le joueur.

**Sauvegardes** : dans `profils`, un ancien joueur à qui le cadeau de fin de tuto était dû reçoit un Hoverboard, une seule fois, et la dette s'efface. Argent, Speed, achats et autres objets relus tels quels.

**À regarder le jour J** : la caisse exclusive a besoin de ses cinq cases `Odd_1` à `Odd_5` dans la copie de la place ; `Zone_7` à `Zone_12` doivent être dans `ServerStorage/_ZonesAVenir`, sinon la zone ne s'ouvre pas.
