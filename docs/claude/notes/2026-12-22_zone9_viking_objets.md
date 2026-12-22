**Zone 9 Viking : 8 objets 3D prêts. Noms, raretés et dossier à confirmer par Cantin.** 7 objets publiés le 22/12 (ID en bas), pas la Valkyrie, dont le visage est à refaire. Rien n'est posé dans Studio.

Les raretés viennent du plan de zone validé le 21/12 (vault, Plan_zones_7_a_12). La zone 9 n'est pas encore dans Config/Items : les ItemId ci-dessous sont des propositions.

| Modèle | ItemId proposé | Nom affiché proposé | Rareté proposée | Triangles | Taille (studs, X × Y × Z, Z = hauteur) |
| --- | --- | --- | --- | --- | --- |
| ITM_Z9_BouclierRond | Z9_BouclierRond | Round Shield | Épique | 1860 | 4.00 × 1.61 × 4.00 |
| ITM_Z9_CorneABoire | Z9_CorneABoire | Drinking Horn | Épique | 1989 | 3.98 × 1.85 × 2.34 |
| ITM_Z9_PierreRunique | Z9_PierreRunique | Rune Stone | Épique | 1998 | 3.54 × 1.70 × 4.01 |
| ITM_Z9_ChopeDHydromel | Z9_ChopeDHydromel | Mead Tankard | Épique | 1929 | 3.79 × 2.66 × 3.92 |
| ITM_Z9_CasqueViking | Z9_CasqueViking | Viking Helmet | Légendaire | 3954 | 4.60 × 3.69 × 3.84 |
| ITM_Z9_Hache | Z9_Hache | Bearded Axe | Légendaire | 3217 | 5.00 × 0.51 × 2.00 |
| ITM_Z9_Drakkar | Z9_Drakkar | Longship | Mythique | 3864 | 5.50 × 3.03 × 3.46 |
| ITM_Z9_Valkyrie | Z9_Valkyrie | Valkyrie Statue | Mythique | 3994 | 3.51 × 2.35 × 5.00 |

- Chaque objet : un seul MeshPart, 4 cartes 1024 (couleur, métal, rugosité, normales), collision Box, CanCollide coupé, aucun script, pivot en bas au centre (Root invisible).
- La taille d'affichage reste à Config/DisplaySize : les tailles ci-dessus sont celles des modèles.
- À confirmer : les 8 ItemId, les raretés, les prix, et le dossier `ReplicatedStorage/Assets/Items/Zone_9`.
- Les 4 autres objets de la zone (corbeau, serpent de mer, loup, marteau de Thor) arrivent à part. Les 8 icônes sont faites (`ICON_<ItemId>`, Decal dans `ReplicatedStorage/Assets/Icons`, PNG 512, contour #040435) ; elles partent avec le lot et se posent avec `icons_z9_decals_pret.luau`.
- Pose dans Studio seulement après ta réponse : le script `assembler_z9_pret.luau` refuse de poser tant que `ITEMID_CONFIRMES` est à `false`.


## ID publiés au nom du groupe (Clément, 22/12)
```
Type, Nom, Fichier, AssetId, Operation, Moderation
Decal, ICON_Z9_BouclierRond, ICON_Z9_BouclierRond.png, 81544277290879, 01faf026-4f10-4d9a-be5a-0217cd3a628d, Approved
Decal, ICON_Z9_CasqueViking, ICON_Z9_CasqueViking.png, 112467764929117, 5d3fa51e-8c9b-40d7-9c88-a0e4e1805109, Approved
Decal, ICON_Z9_ChopeDHydromel, ICON_Z9_ChopeDHydromel.png, 78041857532892, da18114f-168d-47d0-8f20-220a1f28037e, Approved
Decal, ICON_Z9_CorneABoire, ICON_Z9_CorneABoire.png, 109665193265209, 82d0ed1d-2a6e-4c58-ab5d-7c938c9dbd5e, Approved
Decal, ICON_Z9_Drakkar, ICON_Z9_Drakkar.png, 106662200969058, 10158ebb-1f82-4e90-80de-5fa13704e517, Approved
Decal, ICON_Z9_Hache, ICON_Z9_Hache.png, 92498663662902, fe0136c6-9562-4c9d-9134-aadd7021d9b0, Approved
Decal, ICON_Z9_PierreRunique, ICON_Z9_PierreRunique.png, 135947493051642, c8bdbbe3-2e0d-43bb-9018-c0aed8823f0b, Approved
Decal, vik_Z9_BouclierRond_color, vik_Z9_BouclierRond_color.png, 97861859303942, db6a4533-612c-450b-8454-29a8dc2afed6, Approved
Decal, vik_Z9_BouclierRond_metallic, vik_Z9_BouclierRond_metallic.png, 123205076126233, d65f339f-3c8a-4039-bea4-1a2e4ec74d5e, Approved
Decal, vik_Z9_BouclierRond_normal, vik_Z9_BouclierRond_normal.png, 107481974795732, df814be0-5ec1-4f35-8843-412e0d68cc65, Approved
Decal, vik_Z9_BouclierRond_roughness, vik_Z9_BouclierRond_roughness.png, 134122453470196, d444bfe3-8b0d-4c48-840b-ef29456eebbf, Approved
Decal, vik_Z9_CasqueViking_color, vik_Z9_CasqueViking_color.png, 105911770133531, 5c62ff74-85ff-43aa-89dc-25740a99bcae, Approved
Decal, vik_Z9_CasqueViking_metallic, vik_Z9_CasqueViking_metallic.png, 84537602870289, 07bb64d9-6522-4995-a64a-2033e17ddd00, Approved
Decal, vik_Z9_CasqueViking_normal, vik_Z9_CasqueViking_normal.png, 134948172494986, f9894fe8-6bed-4cf1-9b82-95d8129e89e7, Approved
Decal, vik_Z9_CasqueViking_roughness, vik_Z9_CasqueViking_roughness.png, 106749210481293, feeea29c-b5ca-4cb3-afae-6b54ce563c98, Approved
Decal, vik_Z9_ChopeDHydromel_color, vik_Z9_ChopeDHydromel_color.png, 124124848536151, aa5f7222-9da3-4b18-b1d8-fd3e15d871ac, Approved
Decal, vik_Z9_ChopeDHydromel_metallic, vik_Z9_ChopeDHydromel_metallic.png, 134185935447956, 3a6f40b7-e99f-49fe-a6e6-6f442637411e, Approved
Decal, vik_Z9_ChopeDHydromel_normal, vik_Z9_ChopeDHydromel_normal.png, 71503904267095, 12183cc7-89b6-45e1-8058-01cc908af289, Approved
Decal, vik_Z9_ChopeDHydromel_roughness, vik_Z9_ChopeDHydromel_roughness.png, 122039463188473, 64a913ef-c340-48dc-9457-e8db490b5dd6, Approved
Decal, vik_Z9_CorneABoire_color, vik_Z9_CorneABoire_color.png, 103942324482405, f0ec0ebf-3eac-4831-955c-daa705cbb59b, Approved
Decal, vik_Z9_CorneABoire_metallic, vik_Z9_CorneABoire_metallic.png, 116962362358170, 20b72be1-4a17-4ce8-8df5-9e9f29e5447b, Approved
Decal, vik_Z9_CorneABoire_normal, vik_Z9_CorneABoire_normal.png, 133191469973562, 062992c0-79d8-49d1-9acb-60472fb25803, Approved
Decal, vik_Z9_CorneABoire_roughness, vik_Z9_CorneABoire_roughness.png, 78414336877654, e819051c-5354-43e3-8fdf-34e0ef5fa916, Approved
Decal, vik_Z9_Drakkar_color, vik_Z9_Drakkar_color.png, 96592412750040, 82ce3230-7461-46e5-8ba0-826d6f37921c, Approved
Decal, vik_Z9_Drakkar_metallic, vik_Z9_Drakkar_metallic.png, 81996894278795, af1efb36-e37e-485d-aaf2-9b60066db5e2, Approved
Decal, vik_Z9_Drakkar_normal, vik_Z9_Drakkar_normal.png, 105842634203976, 2fcbbfe8-8ed3-42dd-bd72-808abf25c020, Approved
Decal, vik_Z9_Drakkar_roughness, vik_Z9_Drakkar_roughness.png, 119764736335216, d75c67c8-a090-428c-88b9-91eb2f99ced9, Approved
Decal, vik_Z9_Hache_color, vik_Z9_Hache_color.png, 114007755999444, b96f4fc8-0412-4038-af79-3f741a4dca7e, Approved
Decal, vik_Z9_Hache_metallic, vik_Z9_Hache_metallic.png, 131991787565229, 19009846-a169-4ce2-87c4-c9283d71744b, Approved
Decal, vik_Z9_Hache_normal, vik_Z9_Hache_normal.png, 75295139928452, d82870f0-de11-45be-9516-edabef9a0eb5, Approved
Decal, vik_Z9_Hache_roughness, vik_Z9_Hache_roughness.png, 81905640573324, 57aba2aa-3553-42c7-a762-cf711075cfdb, Approved
Decal, vik_Z9_PierreRunique_color, vik_Z9_PierreRunique_color.png, 136122755293706, 246a605b-1c95-497c-90c3-017d04ea3be2, Approved
Decal, vik_Z9_PierreRunique_metallic, vik_Z9_PierreRunique_metallic.png, 101104931157215, ab590bdb-ec33-468a-b6e9-a5e38cc3fd97, Approved
Decal, vik_Z9_PierreRunique_normal, vik_Z9_PierreRunique_normal.png, 102766030226940, b59ec91a-b51d-4d53-b107-f2d290abef53, Approved
Decal, vik_Z9_PierreRunique_roughness, vik_Z9_PierreRunique_roughness.png, 107611453930721, 84d55f46-9eb2-4b24-b9d6-459890e41253, Approved
Model, ITM_Z9_BouclierRond, ITM_Z9_BouclierRond.fbx, 77589549861809, 8ac164e1-cb21-4f3a-93aa-acb00d366c58, Approved
Model, ITM_Z9_CasqueViking, ITM_Z9_CasqueViking.fbx, 97970497317044, 05aba20b-bbcc-4054-ba61-41de61a94973, Approved
Model, ITM_Z9_ChopeDHydromel, ITM_Z9_ChopeDHydromel.fbx, 82002986974981, 8c60261f-894a-465f-b15a-ad4bad28a9ee, Approved
Model, ITM_Z9_CorneABoire, ITM_Z9_CorneABoire.fbx, 109157515822023, a9fbdb56-61f8-4d1d-9958-69d745095075, Approved
Model, ITM_Z9_Drakkar, ITM_Z9_Drakkar.fbx, 74091429589939, 82647f66-0c8d-43ee-a4b2-1d7a899d9730, Approved
Model, ITM_Z9_Hache, ITM_Z9_Hache.fbx, 98999900527511, 30b762a9-f89f-42d8-8213-e672ef035a46, Approved
Model, ITM_Z9_PierreRunique, ITM_Z9_PierreRunique.fbx, 88958916863593, 48e1f7d8-9e71-40da-8985-3fa0aaa5e697, Approved
```
