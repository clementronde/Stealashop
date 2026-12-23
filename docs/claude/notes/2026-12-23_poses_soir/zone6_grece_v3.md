# Zone 6 Grèce v3

Posée dans le DEV v2913, textures du sol complètes v2919 (23/12, 18 h 18).

**Ce que la pose change** (`tools/clement/zones/zone6_05_v3_pose.luau`, sauvegarde `ServerStorage/MapBackups/2026-12-23_zone6_v3`, `ACTION = "RETOUR"` remet tout, empreinte comparée) :
- Contrat intact, rien renommé : `Window`, `WindowFractured`, `Shutter`, `Door`, `Bounds`, `Floor` (ShelfSlot, GuardSpawn, ReqSignPoint), `SignPart`, `Interieur`, `NextZoneWall`, `Collision_Fin`, Witnesses, WitnessPaths, tags et attributs. Aucun objet tagué ni script n'est déplacé.
- Décor ancien rangé dans la sauvegarde : `Skyline`, `Retouches/Sol`, `Retouches/Fond`, `Retouches/Facades`, `Retouches_06`, le contenu des dossiers de `Retouches_03` (les dossiers restent), `Facade` et `Roof` des deux magasins, `Sol/Dalle_Sol`, `Sol/Herbe_*`, `Sol/Bord_Or_*`, `Transition/Fondu_*`.
- Ajouts, tous préfixés `Z6R_` : 168 maillages sans collision (68 852 triangles), 2 enseignes, sols de côté `Z6R_Cote_N/S` et 2 raccords (collision), **36 boîtes invisibles `Z6R_Col_*`** (CanCollide, hautes de 40, jusqu'à |z| 90) : plus aucun passage derrière les maisons ni derrière les magasins.
- **`Collision_Coque/Masse_G` et `Masse_D` des deux magasins rétrécies en largeur** au magasin visible (elles faisaient un mur invisible d'environ 10 studs devant les maisons, reculées à |z| 73,6). Taille d'origine gardée dans les attributs `Z6Avant_Taille` et `Z6Avant_CF`. Les autres pièces de la coque ne changent pas.
- `Sol/Chaussee` : couleur et matière changées (Sand, mat), valeurs d'origine en attributs `Z6Avant_*`. Attribut `Z6v3 = true` sur `Zone_6`.

**À regarder côté code après la pose** (noté par le Chef à 13 h 12, pas revérifié par moi dans le code) :
1. `StoreSmash/Decor.luau` et `StoreSmash/Contacts.luau` citeraient des pièces de `Retouches/Facades`, `Retouches_03/Facade_Sparte` et `Temple_Olympus` : elles partent. Les nouvelles façades sont `STORE_Z6_*/Facade/Z6R_facade_*`.
2. Maillages de plus de 22 studs à la casse de la vitrine ; `FilmEaseWalls` à rejouer.
3. Si un système lit `Masse_G` ou `Masse_D` (rien trouvé dans `src/` du dépôt local), prévenir : elles sont plus étroites.

**À jouer par Cantin après la pose** : longer les deux trottoirs de la zone 6 d'un bout à l'autre (aucun mur invisible devant les maisons, aucun passage derrière SPARTA ni OLYMPUS), casser les deux vitrines, fuite avec vigile.

Zone 5, à part : les chevrons au sol (`Zone_5/Retouches_04/Rue/Chevrons`) sont retirés à la demande de Clément (`zone5_05_retire_fleches.luau`, rangés dans `MapBackups/2026-12-23_zone5_05_fleches`). Décor sans collision : rien à adapter.
