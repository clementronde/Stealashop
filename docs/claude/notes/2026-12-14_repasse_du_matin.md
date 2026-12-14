# Repasse du matin — 14/12 (Chef de projet, pour Clément)

Tout ce qui s'est passé dans la nuit du 13 au 14/12, ce qui attend ta validation (un sujet à la fois, dans cet ordre) et ce qui reste. Le plan complet, une case par point : `docs/claude/taches/PLAN-001.md`.

## 0. À faire en arrivant (2 minutes)

- **Réveiller l'écran et garder Studio (DEV) visible** : depuis 23 h 20 le PC était verrouillé, Studio ne pouvait plus faire de captures ; tout ce qui demande une image a été gardé pour ce matin (rien n'a été modifié à l'aveugle).

## 1. Fait cette nuit

- **Plan d'action PLAN-001** : tous tes retours du test PROD + DEV, environ 45 cases (panneau Admin, offres selon l'endroit, écrans, carte, jeu, méthode), dans le repo, le vault (en tête de la checklist) et ma mémoire.
- **Cause trouvée « PROD ≠ DEV »** : 96 fonctions allumées dans le DEV et éteintes en PROD (règle de Cantin : rien sans test humain) et 526 tests en attente. Liste tenue à jour : `docs/claude/DEV_SEULEMENT.md` (`python -I tools/clement/dev_seulement.py`).
- **Cause « DEV ≠ maquettes »** : écrans jamais posés, écrans réécrits à la main qui dérivent, code qui change l'écran en jeu, validation sur maquette. Audit en Play avec planche maquette | jeu (AUD-002).
- **Rapport + avis de ChatGPT 6.3** (`docs/claude/notes/2026-12-13_rapport_ecarts_organisation.md`, `…_avis_chatgpt_organisation.md`) : diagnostic juste (8/10) ; ses 5 changements : vue « DEV seulement » (faite), ménage des tests en 12 parcours, TEST comme préproduction, tickets GitHub, outil Figma en dernier.
- **Envoyé à Cantin** : L-900 (écarts du code : boutique vide, reflets du CLAIM, READY!, fenêtre hors ligne, HUD visible), L-901 (tout ton test : Long Lock, verrou sans délai et manuel, PROD en retard, panneau Admin fusionné, offres selon l'endroit avec Lock 10 min à 30 R$, Free Gift, croix des améliorations, admin abuse à l'écran, ouverture v5 refusée, boîte aux lettres), L-902 (ta proposition d'organisation).
- **Carte, écrite dans le DEV** : magasins plus petits zones 3 à 6 (v2429 : 205, 220, 235, 250 studs, 0 chevauchement) ; murs invisibles refermés (v2433, 0 trou sur 7 622 rayons, le mur de fin manquait) ; PNJ vérifiés (rien à déplacer).
- **Outil Figma → Roblox (prototype)** sur le Daily : lit la maquette Figma et génère l'écran (`tools/clement/figma2roblox/`, script `f2r_ui015_daily.luau`) ; 0 boîte décalée de plus de 1 px sur 177 aux deux tailles ; reste à le voir rendu dans Roblox.
- **Ouverture v6 par ChatGPT (Astra)** : cause de la v5 trop rapide trouvée (trop peu de temps aux silhouettes, et les pauses calculées dessus : 37 ms pour la 1re silhouette d'un Secret ; Cantin l'a reproduit fidèlement). v6 : Commun 5,7 s, Légendaire 8,7 s, Secret 10,7 s ; frappes avec le couvercle qui saute, chance qui monte, caisse qui blanchit et casse, silhouettes, faux arrêts à 99 et 999, temps laissé à l'objet ; minutage exact pour Cantin dans `docs/claude/vfx/VFX-011_ouverture_astra.md` (pas encore envoyé : attend ta validation). Planche du rythme : `StealAShop-Art/Captures/2026-12-13_VFX011/v6_planche.png`.
- **Thèmes d'admin abuse** : Money Rain, Disco, Meteor, Speed Storm posés en aperçu et captés (planche `Captures/2026-12-13_EVT002_themes/planche_5_themes.png`) ; Disco réussi ; Money Rain (vert au lieu d'or), Meteor (pas assez rouge) et Speed Storm (trop discret) **réglés à nouveau** (V4, à recapter).
- **Corrections de carte prêtes** (`tools/clement/map/plan001_corrections.luau`, non lancées faute de captures) : 10 poteaux des arches retirés, zone pirate allégée d'environ un tiers (6 groupes), bonhomme de neige reposé (il flottait à 4,4 studs), soucoupe de la zone Espace réduite et reculée, panneaux des zones au sol et tournés de 22°, les 4 classements descendus avec leurs statues (personne ne les avait descendus).
- **Long Lock** : 2 icônes (A cadenas + sablier + ×2, B cadenas-cadran + ×2), nom et texte ; **erreur rattrapée** : le réglage que j'avais indiqué à Cantin (`DelayFactor`) règle l'antivol des objets, pas le verrou ; corrigé dans L-901.
- **Panneau Admin v7** (maquette Figma) : GIVE regroupe tout (Mega Luck/Lock/Force), plus de kg, plus de défilement horizontal, TITLES = titres, POLL (choix en carrés + pourcentages), STATS clair, ABUSE + EVENTS + THEMES fusionnés avec Ce serveur / Tous les serveurs, colonne d'onglets sur toute la hauteur.

## 2. Ce que je te montrerai, un sujet à la fois

1. **Ouverture v6** : l'exécutant la filme d'abord (Commun, Légendaire, Secret) ; si tu valides, j'envoie le minutage à Cantin.
2. **Thèmes V4** (Money Rain doré, Meteor rouge, Speed Storm visible), à côté de Cloverfall et Disco.
3. **Corrections de carte** : appliquées avec sauvegardes, captures avant / après pour chaque point.
4. **Zones 3 à 6 raccourcies** (captures depuis la rue ; la zone 6 est à juger).
5. **Panneau Admin v7** (planche aux 3 tailles) ; 3 points à trancher : rail d'onglets qui défile, icônes provisoires, une seule rangée d'objets à 667.
6. **Long Lock** : icône A ou B, puis une question : l'avantage de l'ancien Quick Lock (objets protégés 2 fois plus vite) disparaît-il, ou part-il dans un autre pass ?
7. **Outil Figma → Roblox** : 4 images à publier (motif, rayons, matelassé, sélection), puis l'écran de test rendu dans Roblox, comparé à Figma.

## 3. Ce qui attend Cantin

- L-900, L-901, L-902 (voir plus haut), et la séance de test groupée pour allumer en PROD ce qui est prêt dans le DEV.
- Le code du POLL, des onglets Admin fusionnés (noms dans UI-019, section v7), des offres selon l'endroit, du Free Gift, de l'admin abuse à l'écran, de la croix des améliorations, de la boîte aux lettres, du Long Lock (corrigé).

## 4. Pas encore commencé (dans PLAN-001)

- Pixel perfect de la boutique Robux, du Temps de jeu, du Daily, du Free Gift et des améliorations : à refaire avec l'outil Figma → Roblox dès qu'il est validé dans Roblox.
- Index à refaire (références d'abord).
- Caisse exclusive (code, DEV seulement aujourd'hui).
