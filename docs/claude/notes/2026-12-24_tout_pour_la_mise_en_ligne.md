# Tout pour Cantin : le DEV exactement comme Clément le veut, puis la mise en ligne

Écrit le 24/12 à 17 h 15 par le Chef de projet. **Demande de Clément, 24/12, 17 h** : « tu envoies tout à Cantin et tu lui dis de faire exactement notre vision sur le DEV, puis après push tout en PROD. »

**Les images de ce dossier font foi** : tailles, places, textes et mouvements. Si le jeu diffère de l'image, c'est le jeu qui se corrige. Une chose impossible ou douteuse : l'écrire dans la ligne, sans choisir une autre version.

## 1. Le DEV : à brancher, dans cet ordre

| Ordre | Quoi | État dans le DEV | Ce que le code doit faire | Image |
| --- | --- | --- | --- | --- |
| 1 | Zones vivantes | Lot 1 posé v2958 ; crabe et traîneau posés v2964 (`Assets/FX/ZoneLife`) | [note](2026-12-24_zone_life_code.md), module `tools/clement/ZoneLife.luau` (à recopier, il a grandi) ; L-1038 | [crabe, traîneau](../captures/2026-12-24_vision/07_crabe_traineau.jpg), [zones 5 à 12](../captures/2026-12-24_vision/08_scenes_zones_5_12.jpg) |
| 2 | Boutique v38 et cartes Cash et Speed ×2 à ×64 | v38 posée, éteinte ; cartes Cash et Speed posées v2963 dans `UI_RobuxShop_v2_F2R` | Allumer la v38. **Ordre : Exclusive Crate, Starter Pack, puis Cash et Speed.** Une seule carte par famille : 1x → 2x, puis 2x → 4x **à la même place** une fois achetée. Les dessins des cartes vont changer, pas leurs noms : [note](2026-12-24_cartes_x2_a_x64.md) ; L-1008, L-1035 | [panneau du hub](../captures/2026-12-24_vision/15_panneau_hub.jpg) |
| 3 | Tuto : barre d'attente, petite ligne, message court | Posé v2960 | [note](2026-12-24_tuto_attente_code.md) ; L-1040, L-1042 (coche) | [image](../captures/2026-12-24_vision/03_tuto_attente.jpg) |
| 4 | HUD aligné et hiérarchie | Posé v2961 | Rien, à vérifier en jeu ; L-1005 | [image](../captures/2026-12-24_vision/01_hud_aligne.jpg) |
| 5 | Barre vers la zone suivante, **version 2** | Prête, deux images à publier avant la pose | [note](2026-12-24_barre_zone_code.md) : les « +speed » volent vers elle ; L-1005 | [image, la 2](../captures/2026-12-24_vision/02_barre_zone_suivante.jpg) |
| 6 | Bouton Speed et son offre | Posé v2959 | L-977 | |
| 7 | Cartes Unlocked, annonces, onglets | Posé, v2962 pour l'annonce admin | Textes restants dans L-1042 | [cartes](../captures/2026-12-24_vision/04_cartes_unlocked.jpg), [annonce](../captures/2026-12-24_vision/05_annonce_admin.jpg) |
| 8 | Cartes WANTED | En place | La carte barrée descend en fondu, puis les suivantes arrivent ; L-1045 | |
| 9 | Écran de duel | Posé v2963, éteint (`UI_LockDuel`) | [note](2026-12-24_ecran_de_duel_code.md), module `tools/clement/duel-v1/DuelBandes.luau` ; L-1036 | [image](../captures/2026-12-24_vision/06_duel.jpg) |
| 10 | Home run et police | **Attend 8 noms dans `Contract/Animations`** (L-982), puis pose | [note](2026-12-24_cutscenes_home_run_police.md), données `docs/claude/cutscenes/cutscenes_donnees.luau` ; L-982 | |
| 11 | Nouvelles armes, toutes à une main sauf le bélier et les baguettes | Nigiri et hache **posés v2967** (`TOOL_*`), leurs icônes attendent les deux armes dans `Config/Tools` ; épée, bélier et baguettes prêtes, à publier | [note](2026-12-24_armes_et_titre_code.md) ; L-1034. Une arme ne s'active qu'avec son modèle **et** ses animations | [zones 7 et 9](../captures/2026-12-24_vision/09_armes_une_main.jpg), [château](../captures/2026-12-24_vision/10_armes_chateau.jpg) |
| 12 | Disco et volcan | Posés v2956 | [note](2026-12-24_evenements_disco_volcan.md) ; L-1023 | |
| 13 | Frapper le casseur à travers sa propre vitrine | Rien à poser | L-1044 | |
| 14 | Nuit : alarmes en panne, faux vigile, titre `NIGHT SURVIVOR` | Faux vigile posé v2957 ; titre **posé v2968** | L-1024, L-1043, [note du titre](2026-12-24_armes_et_titre_code.md) | [titre](../captures/2026-12-24_vision/11_titre_night_survivor.jpg) |
| 15 | « RUN! » et entrée de zone, **tout en haut de l'écran** | **Posés** : RUN! v2969, entrée de zone v2970 | [note](2026-12-24_run_zone_fourgon_code.md) : couleur et emblème de chaque zone (deux lignes de code), un seul bandeau à la fois ; L-1045 | [image](../captures/2026-12-24_vision/17_run_zone_fourgon.jpg) |

## 2. Ce qui arrive encore de chez nous

Rien de tout cela ne doit retarder la mise en ligne : images de la Luck, vue des chances (L-970, [image](../captures/2026-12-24_vision/14_vue_des_chances.jpg)), quêtes de jour et de nuit, serrurier de l'antivol ([le 1](../captures/2026-12-24_vision/13_antivol_serrurier.jpg), L-1046), arme `BAT BAT` ([la 1](../captures/2026-12-24_vision/12_arme_nuit_bat_bat.jpg)), carrosse du hibou ([image](../captures/2026-12-24_vision/16_carrosse_hibou.jpg)), nouvelle ouverture des caisses, Inventaire, boutique de nuit. « RUN! », entrée de zone et fourgon : dessins validés, pose bientôt, **tout en haut de l'écran** (L-1045). Le prêteur sur gages ne change pas. Chaque pose est notée dans sa ligne avec la version du DEV.

## 3. Puis la mise en ligne

**Clément demande que tout parte en PROD une fois le DEV fidèle.** Ce qui reste vrai pour le faire sans casse :
1. **D'abord les essais** T-902, T-904 et T-913 (33 min), puis la zone 7. Dossier : [prochaine publication](../publications/2026-12-23_prochaine-prod.md). Il s'arrête au 23/12 : à compléter avec les lignes ci-dessus.
2. **Tout le code part dans la même publication. Ce qui a été essayé par un humain est allumé ; le reste part éteint**, et se rallume sans republier (règle C2 du 24/11). Ainsi rien n'attend, et rien de cassé n'arrive chez les joueurs.
3. Avant de copier la place : `SpeedOfferNextTier` allumé en même temps que la carte Speed (L-977), aucune carte Luck en vente avant le contrôle d'équilibre à ×64 (L-1035), et les écrans à retirer éteints (L-1045).
4. **Le jour et l'appui final restent à Cantin.** Merci de nous dire dans la ligne ce qui part allumé, ce qui part éteint, et ce qui manque.
