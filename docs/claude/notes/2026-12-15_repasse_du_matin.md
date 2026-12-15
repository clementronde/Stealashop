# Repasse du matin, 15/12 (Chef de projet)

## 1. Ce qui est fait cette nuit

**Écrans d’UI (téléphone et PC), dans le DEV v2542**
- Les 10 écrans sont posés et envoyés à Cantin (liaison L-900, L-818) : boutique, récompenses, alerte de vol, pastilles d'events, admin, feedback, odds, améliorations, Unlocked, Index (neuf).
- Tes règles de taille sont appliquées :
  - fenêtres à 75 % × 80 % au plus au téléphone, 1000 px au plus en PC, toujours sous la barre Roblox ;
  - alerte de vol, Unlocked et ruban d'event dans la barre Roblox, en haut au centre ;
  - pastilles d'events en bas à droite, au-dessus de « Night in… ».
- Contrôle dans Studio : 0 texte coupé à 844 × 390, 844 × 421 et 1920 × 1022 ; ombres de texte conformes.
- Icônes du HUD (cadeau, invite, paramètres) passées de 44 à 30 px.
- Planches finales :
  - `StealAShop-Art/Captures/2026-12-15_Tailles_ecran_v11/planche_telephone.jpg`
  - `StealAShop-Art/Captures/2026-12-15_Tailles_ecran_v11/planche_pc.jpg`
- Le convertisseur Figma → Roblox mesure maintenant les textes comme Roblox. Il vérifie aussi les ombres, les écarts de 3 px et les positions perdues. Une seule commande publie toutes les images manquantes.

**Sons**
- Analyse du jeu à 60 000 joueurs par Astra :
  - ouverture cible : Common 4,2 s, Legendary 6,4 s, Secret 8,2 s ;
  - conducteur image et son dans `docs/claude/vfx/VFX-011_analyse_jeu_60k.md`.
- 4 packs de sons gratuits CC0 téléchargés et vérifiés : `StealAShop-Art/Son/Packs_CC0_2026-12-14/`.
- Sons des 15 plus grands jeux Roblox : 108 sons publics de la bibliothèque Roblox vérifiés, classés par moment (`_Vault/Son/Sons_des_grands_jeux_Roblox_2026-12-14.md`).
- **Écoute à l'aveugle prête** : 40 candidats pour les 10 moments de l'ouverture du colis.

**VFX**
- Tes 10 packs des Downloads (3,5 Go) sont rangés dans `StealAShop-Art/Packs/VFX_SFX_2026-12-14/`.
- 6 packs gratuits du Notion de Simon Schreibt + Kenney Smoke sont rangés dans `Packs/VFX_Textures_Notion_2026-12-14/`.
- Note : `_Vault/VFX/Packs_et_ressources_VFX_SFX_2026-12-14.md`.
- Tes 2 vidéos sont transcrites par Gemini. Leurs leçons sont dans le skill aura-vfx et dans `_Vault/VFX/Transcription_*`.

**Autres**
- Ollama : modèle supprimé, rien ne tourne. Google AI Studio retiré du vault et de la mémoire.
- Tuto : les 4 défauts du code sont envoyés à Cantin (L-905) :
  - chevrons 2D au lieu de nos flèches au sol ;
  - rectangle décalé de 58 px ;
  - rectangle de la boutique trop bas ;
  - trop d'éléments à l'écran.

## 2. À revoir ensemble (une chose à la fois)

1. **Écoute à l'aveugle** :
   - Studio : `_G.ECOUTE(1)` à `_G.ECOUTE(20)`, `_G.ECOUTE_MOMENT(n)`, `_G.ECOUTE_STOP()` ;
   - page : `StealAShop-Art/Son/Ecoute_aveugle_2026-12-14/ecoute.html`.
   - Tu me redonnes les numéros choisis par moment.
2. **Les planches v11, téléphone et PC** : à valider écran par écran.
3. **Index : la taille des icônes est à arbitrer** (DEV v2542).
   - La grille est passée de 4 à 3 colonnes pour avoir des noms lisibles.
   - Dans une carte de cette taille, nom sur 2 lignes + icône + rareté ne tiennent qu'avec une petite icône : 22 px au téléphone. En v11, l'icône faisait 39 px mais les noms la mordaient.
   - Pour des icônes plus grandes, au choix :
     - **A.** Cartes plus hautes : icônes d'environ 45 px, mais on ne voit plus qu'une rangée entière à la fois, et la liste défile.
     - **B.** 2 colonnes plus larges : noms sur une ligne, icônes d'environ 33 px, 4 objets visibles.
     - **C.** Garder les petites icônes actuelles.
   - Capture : `StealAShop-Art/Captures/2026-12-15_Tailles_ecran_v12/index_tel.png`.
4. **Lisibilité en PC** : fenêtres plafonnées à 1000 px, certains textes font 11-12 px sur un écran 1920. Monter le plafond à 1250 px ?
5. **Ouverture du colis v13 par Astra** : à lancer après ton choix de sons, avec le conducteur de l'analyse.
6. **Miniature « grand vigile, petit voleur, gros diamant »** : ton verdict.

## 3. Petits défauts connus, non bloquants

- **Index** : « Brass Compass » et « Brass Spyglass » sur 2 lignes en PC mordent un peu leur icône ; au téléphone, « Pirate Tricorn » frôle son icône.
- **Boutons de moins de 44 px au téléphone** (croix, onglets) depuis la réduction : à arbitrer si tu veux les grossir.
- **Packs de sons** :
  - dopekit et UR.FASTEDITOR sont interdits (sons extraits de jeux) ;
  - Oprelia, YouTubeSFX, T_Noise, 1MAFX et FreeSampleVFX ont une licence à vérifier.

## 4. Ce qui attend Cantin

- Brancher les 10 écrans F2R (L-900, L-818) ; les icônes de l'alerte, de l'Unlocked, des cartes d'Index et l'avatar de l'admin sont remplis par son code.
- Corriger les 4 défauts du tuto (L-905).
