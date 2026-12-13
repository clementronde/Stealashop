# Repasse du matin (nuit du 12 au 13/12) — Chef de projet, pour Clément

Règle de la nuit (Clément) : tout faire, polir, faire critiquer par ChatGPT, **ne rien publier ni valider** ; on valide ensemble ce matin.
Rien n'a été publié, rien n'a été posé dans le DEV après le nettoyage (v2295), aucun script lancé (tous en DRY_RUN). Rien n'a été envoyé à Cantin depuis L-858 : les lignes de liaison sont prêtes dans chaque fiche, j'écris celles que tu valides.

## 1. À regarder ensemble (une planche par sujet, dans l'ordre conseillé)

| # | Sujet | Planche à ouvrir | Ce qui a changé | Tes décisions attendues |
| --- | --- | --- | --- | --- |
| 1 | Récompenses (temps de jeu, cadeau du groupe) v6 | `StealAShop-Art/Captures/2026-12-13_UI015_v6/` | Gros objet en 3D, barre carrée style PV au prorata, CLAIM 47 px, « GIFT READY! », groupe = grande carte JOIN vert lime (débloque seul), LIKE et FAVORITE en invitations, Golden Graphics Card | Valider ; à 667 × 317 les boutons tombent vers 43-44 px |
| 2 | Index v4 | `Captures/2026-12-13_IDX001_v4/` | Onglets = colis de zone, zone 2 = 12 vrais objets pirates, zone 1 = catalogue actif (v3), prix de zone avec cadenas, vitesse par objet visible, CLAIM ALL sur la zone affichée, plus de « · » | Anneau doré ? CLAIM ALL (retiré le 21/11, L-213) ? Prix de zone 2 = 4,7 K$ (plus petit qu'un objet à 25 K$) : à faire vérifier par Cantin |
| 3 | Panneau Admin v6 (10 nouveaux onglets) | `Captures/2026-12-13_UI019_v6/` | Confirmation avant tout ce qui est global ou destructif (couleurs du v5 validé), THIS SERVER par défaut, KICK/BAN écartés, vrai statut (« Player kicked »), rien sous 13 px | Préréglage : remplit ou lance ? Codes = boîtes seulement (L-481) ? |
| 4 | Alerte de braquage + bloc police v2 | `Captures/2026-12-13_UI021/` | Bandeau rouge, « HIT THEM! » en tête, nom du voleur, objet pris ; bloc « 9s » qui tique, rouge à 2 s, impact à 0 | **Bug trouvé** : dans l'alerte actuelle, `ThiefName`, `ItemName` et `Arrow` sont cachés dans `Banner.Unused` (le code les écrit, on ne les voit pas) |
| 5 | Toutes les barres façon PV v2 | `Captures/2026-12-13_UI022/` + `_Vault/UI/Barres_style_PV.md` | Une seule recette (coins droits, bleu nuit, vert lime, « x/y PV »), Rebirth en « x / y » d'argent | Barre du temps de l'antivol : on la crée ? Fourgon orange → lime ? Couleur selon les PV (conseil ChatGPT) ou vert lime partout ? |
| 6 | Bandeau « tu peux acheter » v2 | `Captures/2026-12-13_UI018/` | 3 variantes (trail, arme, zone), vrais noms et prix, 6 s, BUY 48 px ; règles : 30 s entre deux, caché en vol ou poursuite | NEXT ZONE : une zone s'ouvre à la Speed, pas à l'argent (proposé : le niveau de tapis qui y mène) ; icône de zone = BOX_Z2 au lieu de la chaussure ? |
| 7 | Écran des améliorations v3 | `Captures/2026-12-13_UPG001_v3/` (la v2 à côté) | Liste en 3 onglets, Attack + Bat Stun et Quick Grab (« PROPOSAL », prix à caler), niveaux style PV lisibles (« LV » 14 px), voile « trop cher » plus léger, ton argent dans l'en-tête | Argent dans l'en-tête : oui ? + les questions de `UPG-001.md` |
| 8 | Boutique Robux v8.1 | `Captures/2026-12-13_Boutique_v8/planche_v7_v8.png` et `v8_1/` | VIP pleine largeur en tête, gros packs en grandes tuiles avec « +N% MORE » calculés, section BUY SPEED (« SPEED FROM N MINUTES »), cotes de la caisse lisibles (règle Roblox), coût cumulé sous les verrous ×4/×8, une seule forme de carte, aucune carte coupée | 8 questions dans `UI-023.md` (dont les étiquettes de rareté de 7-9 px venues de la v7) |
| 9 | Fortune Vault qui se casse (v2) | `Captures/2026-12-13_FortuneVault/` | 16 morceaux, casse en 3 temps (porte, pans, poussière, 1,5 s), ouverture dégagée de 8 studs (la roue part en morceaux sur les côtés), effet en vraies particules, un seul son | Les caisses sont derrière les pans : casser aussi les pans ? Façade et taille des caisses : on garde ? |
| 10 | Boutique de joueur sans plaque | `Captures/2026-12-12_UI020/plaque_retiree_13-12.png` | Plaque cachée (pas détruite : le code y écrit le pseudo) | Garder le mur de couleur au-dessus de la porte ? |
| 11 | Faux halos de lumière (VFX-008) | `docs/claude/taches/VFX-008.md` | ~215 pièces en 13 groupes ; le script ne remplace par défaut que les 14 cercles de l'ouverture | Tapis Or, lueurs au sol des tapis, disque du trou noir zone 5 (~150 blocs Neon), lampes zones 4 et 5 : on remplace ? |
| 12 | Icônes manquantes (ICO-001) | `StealAShop-Art/Icons/Manquantes_2026-12-13/planche_icones_manquantes.png` | 18 icônes faites à partir de nos icônes validées : ×4 à ×64 Speed et Cash, packs Speed 10 min à 8 h, récompenses colis / argent / ×2, Box Luck (colis + vrai trèfle), Offline Time (lune + argent) ; jamais « Training » visible | Valider ; puis tu lances `tools/clement/publier_icones_manquantes.ps1` (prêt, non lancé) |
| 13 | Sons (SON-009) | `docs/claude/taches/SON-009.md` | 52 moments : ce que font les jeux qui marchent, mots-clés Roblox ; mixage du DEV à l'envers (clic +8 dB sur la musique, arrivée à l'abri −10 dB) | Voix « Hey ! » du vigile ? $/s silencieux ? Ronflement à 12-15 studs ? |

## 2. Propositions sur des écrans que tu as déjà validés (rien changé sans toi)
- **Événements v4** : temps restant sous la pastille (tu l'avais dit le 12/12) ; pastille un peu plus loin du bouton de saut sur téléphone ; plusieurs boosts côte à côte.
- **Admin v5** : déjà repris dans le v6 (confirmation, statut utile).
- **Boîte aux lettres** : BUG / IDEA choisi plus lisible, zone de texte plus haute (clavier ouvert), merci plus visible.

## 3. Fait cette nuit, sans décision à prendre
- Analyse de ta 2e vidéo d'animations (même jeu que le 3k CCU) : 5 animations à reprendre, fiches dans `_Vault/Videos/Benchmarks/2026-12-12_animations_vfx_a_garder/`.
- Analyse de la boutique VIP de référence : `_Vault/Videos/Benchmarks/2026-12-13_boutique_VIP_reference/`.
- 18 icônes manquantes, alerte de braquage, barres, bandeau d'achat, Admin v6, récompenses v6, Index v4, améliorations v3, boutique v8.1, Fortune Vault v2 : tous revus par ChatGPT puis corrigés.
- 3 passes de critique ChatGPT 6.3, retenues et écartées selon tes goûts : `docs/claude/notes/2026-12-13_critique_chatgpt_maquettes_nuit.md`.
- Vault : fiches d'auras archivées, liens corrigés, recette des barres, index des miniatures, benchmark sons.

## 4. Reste à faire (après tes validations)
- Écrire les lignes de liaison pour Cantin des écrans validés, puis l'exécutant lance les scripts dans le LAB ou le DEV (DRY_RUN, puis écriture), mesure les 5 tailles et capture.
- SON-009 étape 2 : chercher et mesurer en muet les candidats Roblox, puis écoute à l'aveugle avec toi.
- Publication des icônes manquantes (commande prête, à lancer par toi).
- Campagne de pub phase 1 : à relire ; phase 2 (48 $) seulement sur ton accord.
- Les ~19 Go de vidéos sur le disque : à toi de décider.
- Pour Cantin : le segment « STRENGTH POTION » est encore dans `Config/Wheel` (potions retirées) ; DoorBreaker n'a pas d'`Icon` dans `Config/SkillTree`.
- Question de Cantin L-847 : ajouter `omitClaudeMd: true` aux agents `veilleur-benchmark` et `analyste-video` ?
