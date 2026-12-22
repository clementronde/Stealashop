# Pièges des magasins PNJ, zones 7 à 12 (Cantin, 18/12)

Base `fa2a3c9f`, rien poussé, aucun Play. Statut : Codé, Vérifié auto. Interrupteur `StoreHazards` : `false` / `false`.
**Aucune valeur existante ne change.** Les zones 1 à 6 ne sont jamais touchées, même si des pièces y étaient posées.

## Ce que le joueur verra

- **Caméra** : elle tourne, son cône est dessiné au sol. Elle garde un rayon : on n'ouvre pas un colis sous son cône. Vu 0,8 à 0,9 s d'affilée, le cône devient net, puis le vigile part.
- **Rayon** : éteint, puis il bat pâle (0,8 à 1 s d'annonce, on passe encore), puis net : le toucher fait partir le vigile. Un rayon bas se saute.
- **Dalle** : visible en permanence, à contourner ou à sauter. Bruyante : elle réveille le vigile. Lente : marche × 0,6 pendant 1,2 s.
- Jamais de mort ni de perte d'argent. Aucun bouton : même jeu au doigt, à la manette et au clavier.
- Une seule peine à la fois : rien ne compte 1,5 s après l'entrée, 12 s après une alerte, 4 s après un ralentissement, ni quand on est poursuivi, pendant le film d'ouverture, invisible, ou vigiles endormis. Les rayons et les cônes s'effacent alors chez lui.
- Conséquence à connaître : **les pièges servent à l'aller**. Objet pris, le vigile part déjà : ils sont au repos pendant la fuite.

## Répartition proposée (V0)

| Zone | Magasin nord | Magasin sud | Niveau |
| --- | --- | --- | --- |
| 7 Japon | Shogun's Armory : dalles bruyantes (parquet rossignol) | Nine Tails Shrine : dalles lentes (gravier ratissé) | 1 |
| 8 Animalerie | Pet Palace : caméra | Exotic Pets : caméra | 1 |
| 9 Viking | Longhouse Traders : rayon (rideau de runes) | Rune Forge : rayon (jet de braises) | 1 |
| 10 Égypte | Pharaoh's Bazaar : dalles | Tomb Treasures : caméra (Œil d'Horus) | 2 |
| 11 Chevalier | Royal Armory : caméra (heaume de guet) | Dragon's Roost : rayons (souffle du dragon) | 3 / 2 |
| 12 Atlantide | Pearl Vault : rayons et dalles | Coral Palace : caméra et rayon | 3 |

Une famille par magasin des zones 7 à 11, apprise seule (7, 8, 9), puis reprise plus dure (10, 11) ; deux ensemble seulement en zone 12.
Le magasin est reconnu par la fin de son nom (`STORE_Z7_ShogunsArmory`). Les noms des zones 8 à 12 viennent du plan du 21/12 : à aligner sur `Config/Zones` quand elles y entrent.

## Temps de vol, avec et sans (banc, vrai service, 120 entrées par cas)

Trajet de 60 studs à 40 studs/s + maintien de 1 s (Légendaire ou Mythique). Le temps de casse, le film et le retour ne changent pas.

| Magasin type | Foncer : temps | Foncer : alerté | Prudent : temps moyen (pire) | Prudent : alerté |
| --- | --- | --- | --- | --- |
| Sans piège | 2,50 s | 0 % | 2,50 s (2,5) | 0 % |
| Z7, 2 dalles lentes | 3,10 s | 0 %, ralenti 1 fois | 2,70 s (2,7) | 0 % |
| Z7, 2 dalles bruyantes | 2,50 s | 100 % | 2,70 s (2,7) | 0 % |
| Z8, 1 caméra | 2,50 s | 25 % | 3,65 s (5,5) | 0 % |
| Z9, 1 rayon | 2,50 s | 38 % | 3,59 s (5,5) | 0 % |
| Z10, 1 caméra | 2,50 s | 35 % | 3,93 s (5,8) | 0 % |
| Z11, 2 rayons | 2,50 s | 49 % | 3,80 s (5,8) | 0 % |
| Z11, 1 caméra | 2,50 s | 42 % | 4,20 s (6,1) | 0 % |
| Z12, 2 rayons + dalle | 2,50 s | 100 % | 3,98 s (5,8) | 0 % |
| Z12, caméra + rayon | 2,50 s | 61 % | 5,08 s (9,4) | 0 % |

- Recoupement à la main du rayon Z9 : touché 1,7 s sur 4,4 = 39 % ; attente moyenne 3² ÷ (2 × 4,4) = 1,02 s.
- Le joueur prudent du banc voit juste et réagit sans délai : un humain attendra plus. La disposition des pièces est la mienne, pas celle de Clément. La ronde du vigile n'est pas dans ce calcul.
- Un premier réglage (cône de 20 de large, balayage plus vif au niveau 3) n'alertait que 0 à 10 % de ceux qui fonçaient : corrigé.

## V0 (toutes dans `Config/StoreHazards`)

| Niveau | Caméra : balayage, aller-retour, vu | Rayon : éteint, annonce, allumé |
| --- | --- | --- |
| 1 | ±50°, 9 s, 0,9 s | 1,4 / 1 / 2 s |
| 2 | ±45°, 8 s, 0,8 s | 1,2 / 0,9 / 2,3 s |
| 3 | ±40°, 8 s, 0,8 s | 1 / 0,8 / 2,4 s |

Aussi V0 : la répartition ; `STAGGER` 0,6 s entre deux pièces ; `AnnounceTime` 1,5 ; `SlowMultiplier` 0,6 et `SlowTime` 1,2 ; `SlowCooldown` 4 ; `AlertCooldown` 12 ; `LoseTime` 0,3 ; tolérances (`LagBase` 0,1, `LagMax` 0,35, `EdgeTime` 0,15, `EdgeMargin` 1, `PadMargin` 0,5, `BodySlack` 0,6, `BodyUp` 1,2, `MaxStep` 12) ; `ShowDistance` 60 ; transparences de `Look` ; le texte « The alarm woke the guard! ».

## Comment c'est branché

- Présence : attribut `StealthStore`, déjà posé par `StoreHeistService` (`StealthStep`). Donc `StoreStealth` et `GuardAlert` doivent rester allumés ; sinon les pièges sont inertes.
- Alerte : `GuardService.ChaseIntruder` (`StoreHazardService.luau:131`), le chemin de la jauge pleine et de la fin du chrono. Poursuite de 10 s, un seul vigile par magasin, plafonds : inchangés. Refusé (vigile déjà sorti) : pas de message.
- Ralentissement : `StatsService.SetSpeedModifier`, rendu à la fin, à la sortie, à la coupure.
- Réseau : aucun remote neuf. Serveur et clients calculent le même cycle sur l'heure serveur. La position reçue est jugée contre le piège d'il y a 0,1 s + un aller simple (0,35 s au plus).
- Coût : un contrôle toutes les 0,1 s pour les seuls joueurs dans un magasin piégé, un rayon de vue par joueur dans un cône. Le client ne travaille par image qu'à moins de 60 studs d'un tel magasin. Coupé : une lecture d'interrupteur par seconde côté serveur, toutes les 0,5 s côté client.

## Lignes à poser par le chef

1. `Contract/Models.luau`, `Store.Parts`, après le bloc `CeilingFractured` :
   `{ Name = "Hazards", Class = "Folder", Optional = true, Silent = true, Note = "facultatif : pièges des zones 7 à 12, Config/StoreHazards" },`
2. `Contract/Attributes.luau`, liste « Posé par le code, lu par le client » :
   - `{ Name = "HazardArmedAt", On = "Player dans un magasin piégé : heure serveur où ses pièges comptent, −1 au repos", By = "StoreHazardService, StoreHazardController" },`
   - `{ Name = "HazardSeenAt", On = "Player : heure serveur où une caméra a commencé à le voir", By = "StoreHazardService, StoreHazardController" },`
   - `{ Name = "HazardHitAt", On = "pièce d'un dossier Hazards : heure serveur du dernier déclenchement", By = "StoreHazardService, StoreHazardController" },`
3. `docs/claude/RESERVE-prochaines-MAJ.md`, section A :
   ``| **Pièges des magasins, zones 7 à 12** : caméra, rayon, dalle | `StoreHazards` : éteint | Cantin 18/12 | Zones 7 à 12, dossiers `Hazards` de Clément, accord sur la répartition et les V0 | banc `pieges-magasins` |``
4. Lanceur des bancs (hors dépôt), fin de `BANCS=(` : `"pieges-magasins:$REPO/tools/ironix/bancs/pieges-magasins-banc/run.sh:$REPO"`. Pas fait : le banc n'est donc pas encore dans la suite.

## Fiche des modèles pour Clément (à passer par Cantin)

Dans le modèle du magasin, un dossier **`Hazards`**. Chaque pièce y est un Model à deux chiffres, numéroté de l'entrée vers le fond. Pièces ancrées, sans script, `ModelStreamingMode = Atomic`.

| Pièce | Enfants obligatoires | Règles |
| --- | --- | --- |
| `Camera_01` | `Head` : pièce ou Model, pivot sur l'axe de rotation. `Cone` : une seule MeshPart plate au sol | `Cone` : triangle vu du dessus, pointe au milieu de sa face arrière (+Z), base sur sa face avant (−Z), sous la tête. **Sa boîte est la zone de détection.** V0 : 28 de large, 22 de long, 0,2 d'épaisseur. `Head` à 10 à 12 studs du sol. Le rayon gardé dans l'axe au repos, à 14 studs de la pointe |
| `Laser_01` | `Beam` : une seule pièce droite, en travers du passage | V0 : 0,4 d'épaisseur ; 6 de haut (se traverse éteint) ou dessus à 2 studs (se saute). Bornes ou gueules de dragon autour : libres |
| `NoisePlate_01` | `Pad` : une pièce à plat | V0 : 6 × 6, dessus à 0,4 au plus. Aspect qui tranche sur le sol, visible depuis l'entrée |
| `SlowPlate_01` | `Pad` : pareil | Aspect différent de la dalle bruyante |

- `Cone` et `Beam` : livrés avec `Transparency = 1`, `CanCollide`, `CanTouch` et `CanQuery` coupés. Le code ne change que leur transparence ; formes, couleurs et matières restent les siennes.
- Sons facultatifs, n'importe où dans la pièce : `WarnSound` (le rayon va s'allumer), `HitSound` (déclenché).
- Placement : un endroit sûr pour attendre avant chaque piège ; aucun piège dans les 12 premiers studs ; environ 24 studs entre deux rayons ; toujours un passage à côté d'une dalle ; pas de cône sur l'entrée.
- Pièce absente, incomplète ou d'une autre famille que celle du magasin : ignorée sans erreur.

## Preuves

- `tools/ironix/bancs/pieges-magasins-banc` : vrais `StoreHazardService`, `StoreHazardController`, `Config/StoreHazards`, `Guard/Switch`. 198 vérifications, 0 échec (`38c00102`) :
  - bord du cône, du rayon et de la dalle au dixième de stud ; saut ; trajet balayé ; ping 0, 400 ms et 5 s ;
  - alerte unique pendant 12 s ; annonce de 1,5 s ; 7 états protégés ; vigile refusé ;
  - zones 1 à 6 avec toutes les pièces : aucun appel, aucun attribut ; coupé (4 combinaisons d'interrupteurs, puis coupé en route) : inerte, vitesse rendue.
- `mutants.sh` : 12 mutants sur 12 rouges (code de `e38cfd48` ; ensuite : annotations de type et deux conditions réécrites à l'identique dans le client, mutants pas relancés) (deux, `trajet` et `lent`, arrêtent le banc juste après leur assertion ratée).
- Typecheck A/B : 28 / 1 avant, 28 / 1 après, aucune différence, require inconnus 0.
- **Pas prouvé** : le vrai `GuardService`, `StatsService` et `StoreHeistService` sont des témoins dans ce banc ; le départ du vigile par `ChaseIntruder` est lu dans le code, pas rejoué ici. Roblox réel (streaming, `PivotTo` sur les modèles de Clément) : jamais essayé.

## Risque pour le joueur, et ce que seul un humain peut juger

- Une alerte peut finir en capture : sorti du magasin, fermé pour lui jusqu'à la réouverture (règle existante). Une alarme injuste coûterait donc le braquage : les tolérances jouent toutes en sa faveur.
- À juger en jouant, quand une zone est prête : lit-on le cône et l'annonce du rayon sur un téléphone, avec l'image assombrie du magasin ? La caméra ajoutée à la ronde du vigile, est-ce trop ? L'attente est-elle tendue ou ennuyeuse ?

## Choix pour Cantin

- **Pièges au repos pendant la fuite** (V0) : recommandé, un rayon traversé avec le vigile aux trousses ferait perdre l'objet sans vrai choix.
- **Dalles bruyantes dès la zone 7** : marcher dessus réveille le vigile à coup sûr. Plus doux : dalles lentes dans les deux magasins, il suffit que Clément pose des `SlowPlate`.
