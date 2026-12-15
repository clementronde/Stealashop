# Audit « copie conforme » des prototypes de Clément (lecture seule, 15/12)

Périmètre : les 36 fichiers de `tools/clement/` dont le nom contient demo, proto, apercu, preview ou casse, sauf `colis_ouverture_v22_demo.luau` (déjà en cours de copie conforme). Rien n'a été modifié dans le dépôt ; pas de Play ; pas de MCP Studio.
Méthode : 5 relectures en parallèle (A1, A2, B, C, D), chacune avec fichier:ligne des deux côtés ; leurs rapports complets suivent ce résumé. Deux constats repris ici ont été revérifiés à la main : `Motion.Swap` n'est appelé nulle part (`src/client/Controllers/UI/Motion.luau:712`, seule occurrence), et les objets posés sont en `CanQuery = false` (`src/server/Services/UnboxService.luau:786-792` et `931-933`), alors que le prototype du badge le remettait à `true` (`tools/clement/antivol_tag_proto.luau:188`).

Un constat de fond : **la plupart des écarts sont voulus et datés**. Après chaque prototype, Clément ou Cantin ont redécidé des valeurs (L-182, L-210, L-224, L-230, L-259, L-405, L-430, a212, a304, a422…). Recopier aujourd'hui l'un de ces anciens prototypes défairait ces décisions. La « grosse différence » vue en jeu vient surtout de trois choses :
1. **des effets jamais branchés** : `Motion.Swap` aux onglets, l'éclat et la pièce du tapis Gold, le halo du curseur, les retours d'action de l'inventaire, FX_AfkZzz ;
2. **quelques valeurs mal reprises** : l'inclinaison de RUN!, la musique de tension, les paillettes de la vitre, le balancement F2R, le rond du curseur ;
3. **un bug de pose** : le badge antivol ne colle jamais à l'objet.

La seule vraie copie conforme qui reste à faire est celle déjà en cours : l'ouverture v22b.

## Tableau résumé (du plus visible au moins visible)

| # | Prototype | Vu par le joueur | Écarts prouvés (dont non voulus) | Verdict |
| --- | --- | --- | --- | --- |
| 1 | ui_feel_proto | Permanent : toute l'UI (ouverture, fermeture, survol, onglets) | 21 (4) : `Motion.Swap` aux onglets jamais appelé (oubli connu depuis L-101, le 11/11) ; pop de ChoiceLabel ; clic au lâcher du curseur ; survol des cartes 1,12 / −6° contre 1,1 / −5° | CORRIGER (3 points) + À DEMANDER (survol des cartes) |
| 2 | feel2_proto | Permanent et souvent : barre du bas, messages, chrono, poursuite | 41 (7 + 1 ambigu) : inclinaison de RUN! (≈ 2,2 allers-retours/s dans le proto, 0,83 en jeu), retour 1,18 → 1 en Back au lieu de Quad ; MUS_Heist monte en 2 s au lieu de 0,6 et descend en 2 s au lieu de 0,5 ; « COME HERE! » devenu « COME BACK HERE! » ; écran hors ligne sans cascade ni balancement de CashIcon | CORRIGER LA VALEUR (3) + À DEMANDER (écran hors ligne, `Vignette.Edge`) |
| 3 | contours_preview | Permanent : contours des éléments interactifs | 0 | GARDER |
| 4 | collect_motion_proto | Permanent : mouvement des objets exposés | 1 (enfoncement de la plaque, V0 a401) | GARDER |
| 5 | collect_text_preview | Permanent : texte des CollectPad | 0 (écran posé par Clément) ; OfflineLabel jamais rempli par le code | GARDER (signaler OfflineLabel) |
| 6 | antivol_tag_proto | Souvent : badge sur chaque objet volé posé | 1 non voulu, le plus visible : le badge flotte devant la face avant de la boîte au lieu de coller à l'objet (rayon sur des pièces en CanQuery = false) ; clignotement et fin sont des V0 du code | CORRIGER (pose) + À DEMANDER (clignotement, T-633) |
| 7 | vitre_creuse_prototype | Souvent : chaque casse de vitrine | 16 (12) : creux identique ; paillettes (vitesse 8–18 → 6–16, dégradé → couleur unique, gravité −45 → −58,9, sans Drag, fondu ajouté…) ; éclats en simulation ancrée au lieu de la vraie physique ; les 15 % « intérieurs » tombent au pied de la vitre | CORRIGER (paillettes) + À DEMANDER (physique des éclats) |
| 8 | cash_flash_demo | Souvent : plaques d'argent | 9 (presque tous voulus : a422, L-365, L-794, L-816) ; non tracés : flash blanc et élargissement de la plaque (V0 a401) | GARDER + À DEMANDER (plaque, courbe du compteur) |
| 9 | gain_proto | Souvent : gains d'argent et de vitesse | 8 (1) : CounterPop s'efface en 1,82 s au lieu de 1,6 s | CORRIGER LA VALEUR (1) |
| 10 | inventory_proto | Souvent : inventaire | 9 : aucun retour d'action après une pose (pop des pastilles, sursaut du compteur Displays, secousse au refus, cascade d'Equip Best, pop de l'outil) ; survol | CORRIGER (survol) + À DEMANDER (retours d'action, V0 = valeurs du proto derrière un …Dev) |
| 11 | tapis_gold_proto | Souvent, pour qui court sur le tapis Gold | 3 : éclat et pièce d'or jamais affichés, faute de code qui lise StepEmit, RunOnly, RunRate et PulseOnStep (L-460 « À faire ») ; néon en sinus permanent au lieu d'un flash à chaque gain | CORRIGER (coder L-460 point 2) + À DEMANDER (PulseOnStep) |
| 12 | luck_tiers_apercu | Souvent : chance pendant l'ouverture | 8 : Shine et Pulse suivent L-442, pas le proto ; « 1.0K » au lieu de « 1K » ; Rays sans dégradé ; rebond adouci voulu (L-537) | GARDER + À DEMANDER (Shine, Pulse, format) |
| 13 | mutations_proto | Souvent : objets mutés | 6, tous des adaptations écrites en en-tête ; formules identiques ; aucun effet au-delà de 80 studs (V0 de performance) | GARDER |
| 14 | shop_tiers_proto | Souvent : cartes de boutique | 5 (2 mineurs) : étoiles 10 % plus petites (0,108–0,198 au lieu de 0,12–0,22), phase décalée d'une carte à l'autre | GARDER |
| 15 | shop_ref_proto | Souvent : boutiques (auras retirées le 07/12) | 6, tous remplacés par L-182 et L-259 ; défilement lissé à la molette fait nulle part, sans décision | GARDER + À DEMANDER (défilement) |
| 16 | pawnshop_preview | Souvent : receleur | 3 (1) : les choix ne réapparaissent pas un par un au passage à Deal / No way (`PawnShopController.luau:308`) | CORRIGER (1) |
| 17 | f2r_apercu_animations | Souvent : écrans F2R (récompenses) | 9 : en jeu, le balancement fait 1 aller-retour sans amorti au lieu de 3 amortis (`UiAttrFx.luau:341`) ; l'aperçu lui-même n'a pas les valeurs du jeu (reflet, étoiles L-904) | CORRIGER (balancement en jeu, et aligner l'aperçu) |
| 18 | settings_proto + 2 maquettes de réglages | Rare : écran Réglages | 7 (3) : rond tenu ×1,18 au lieu de ×1,35 ; `Knob.Halo` jamais montré (L-432 « À faire ») ; son du curseur non codé | CORRIGER LA VALEUR |
| 19 | fx_afk_escape_proto | Souvent (arrivée en zone safe) et rare (AFK) | FX_AfkZzz reproduit nulle part (L-439 à faire) ; FX_Escape_v3 jamais validé (pas de teinte RarityColor, canons en plus des feux de L-371) | À DEMANDER |
| 20 | tuto_focus_casser_voler | Une fois : première minute | 2, voulus (tuto v5.1, TUT-002 v6) ; Pointer peut-être encore jaune (à voir dans Studio) | GARDER |
| 21 | open_counter_antitheft_preview | Rare : rayons d'événement seulement (camion, fourgon, Fortune Tower) | ≈ 10, majeurs voulus (L-118, L-202, a178) ; grossissement en log(chance) au lieu d'un ×1,6 linéaire, plus de tremblement ; la règle du 15/12 (+25 % au plus) contredit les deux | GARDER + À DEMANDER (2 valeurs) |
| 22 | ui_rarityveil_apercu | Rare : voile de rareté | 0 (vérifier dans Studio que le PNG est publié) | GARDER |
| 23 | fortune_vault_casse | Rare : événement, éteint en PROD (FortuneVaultBreak false) | 0 : Dir, Lift, Wave, UseDir, BrokenTransparency et BreaksAway tous lus (ShatterController, FortuneTowerService) | GARDER (modèle, conforme par nature) |
| 24 | antitheft_proto (chaînes) | Plus vu : remplacé par le badge (L-546, 28/11) | 2, voulus | GARDER (sans objet) |
| 25 | skilltree_proto | Plus vu : arbre retiré (L-801, 12/12 ; UpgradesList en PROD) | 2 mineurs | GARDER (sans objet) |
| 26 | colis_creuse_prototype | Pas dans le jeu (aucun FragmentAsync sur un colis) | sans objet | NE PAS PORTER (remplacé par la v22b) |
| 27 | colis_ouverture_v11_demo | DEV seulement (Reveal/Chest, UnboxChestV5Dev true, UnboxChestV5 false en PROD) | non audité | Remplacée par la v22b (pas encore d'interrupteur v22b dans Features) |
| 28 | colis_ouverture_v12_demo | Nulle part (non citée) | sans objet | Remplacée par la v22b |
| 29 | colis_ouverture_v16_demo | Nulle part (non citée) | sans objet | Remplacée par la v22b |
| 30 | box_zones_proto_setup | Caisses par zone, rangées par Clément ; le code lit `BOX_Z<n>_<Rareté>` (L-758) | sans objet | Conforme par nature |
| 31 | box_fractured_proto | Modèle d'essai BOX_Rare_Fractured, jamais rangé dans Assets | sans objet | Sans objet (suivait colis_creuse) |
| 32 | studs_magasin_proto | Essais de textures à tenons sur un magasin, dans `_PROTO_STUDS` | sans objet | Conforme par nature (modèle de Clément) |
| 33 | proto_video_map (dossier : immeuble_arbre_v1, v2) | Constructions de décor | sans objet | Conforme par nature |
| 34 | preview_objets_par_zone | Aucun : vitrine d'aperçu en Edit | sans objet | Sans objet |
| 35 | fortune_vault_apercu.py | Aucun : rendu Blender schématique | sans objet | Sans objet |

### Décompte des verdicts (verdict principal, le plus exigeant)

- **COPIE CONFORME** : 0. Aucun ancien prototype ne la justifie. Elle défairait des décisions datées et se heurterait à de vrais obstacles : copies d'écrans en CoreGui, structures d'écrans changées depuis (inventaire refait le 25/11, L-380), états retirés (colis porté, chrono HEIST, sirène). Seule la v22b est en copie conforme, et c'est déjà en cours.
- **CORRIGER** : 10 (ui_feel, feel2, antivol_tag, vitre_creuse, gain, tapis_gold, pawnshop, f2r, réglages, et inventory pour son survol). Plusieurs portent aussi une question à Clément.
- **À DEMANDER À CLÉMENT** comme verdict principal : 2 (inventory pour les retours d'action, fx_afk_escape). En plus, des questions secondaires sur 9 autres : survol des cartes, écran hors ligne, `Vignette.Edge`, clignotement du badge, physique des éclats, plaque de l'argent, PulseOnStep, Shine/Pulse/format de la chance, défilement de boutique, grossissement du colis aux rayons d'événement.
- **GARDER** : 14, dont 2 sans objet (chaînes, arbre).
- **Sans objet** (remplacé, ou simple aperçu ou modèle) : 9.
- Total : 35 fichiers (36 moins v22).

### Ce qu'une correction ou une copie demanderait

- Les corrections sont des valeurs ou des branchements dans le code existant : Swap, RUN!, MUS_Heist, paillettes, CounterPop, rond du curseur et halo, balancement F2R, pose du badge, L-460.
- Pour l'éclat et la pièce du tapis Gold, et pour le halo du curseur, il faut d'abord vérifier dans Studio que les attributs et objets sont bien posés dans Assets.
- Pour le badge antivol, il faut un rayon dédié qui inclue les pièces de l'objet (filtre Include, ou CanQuery remis le temps du rayon). La pose ne touche pas au serveur.

### Non vérifié (il faut lire la place dans Studio, ou jouer)

- les attributs Hover, Press, Appear et IconHover sur les éléments d'UI, et les SoundId ;
- les attributs du tapis Gold dans Assets, et la version de FX_Escape en place ;
- le rognage de BB_ShelfOpen aux grands paliers, et le Tag dans le kit en DEV et en PROD ;
- la teinte de Pointer ;
- la publication du PNG du voile de rareté.

---

# Rapports détaillés



# Partie A2 : écarts entre trois prototypes de Clément et le jeu (lecture seule, 15/12)

Fait en lisant le code et les docs, sans Studio ni Play. « Prouvé » = les deux lignes sont citées. « Supposé » = il faudrait lire la place (attributs `Hover`, `Press`, `Appear`, `IconHover` posés par Clément, `UIScale` déjà présents), ce que ce travail ne fait pas.

Valeurs effectives de `Config/UiMotion` : `VIDEO_RHYTHM = true` (l. 20), `WINDOW_TAS = true` (l. 28), `WINDOW_E = true` (l. 43). Toutes les branches `if WINDOW_E …` ci-dessous sont donc celles qui jouent.

Trace de validation :
- `ui_feel_proto` et `inventory_proto` : validés par Clément. Note `docs/claude/notes/ui-motion-skilltree.md` l. 20 : « validées par Clément sur l'inventaire et en Play », 10/11. Voir aussi L-094 et L-101.
- `skilltree_proto` : en-tête « à valider par Clément » (proto l. 2, note l. 3). Clément a ensuite choisi ses lignes dans `docs/claude/notes/ui-skilltree-pour-ironix.md` (11/11). « T.n » y renvoie à la ligne n de la note de motion. Il retient T.54 (bop), T.28 (fermeture), T.30-32 (boutons) et T.55-61. Il ne retient ni T.10 (panneaux qui glissent) ni T.17 (texte flottant).

---

## 1. `tools/clement/ui_feel_proto.luau` (ressenti de toute l'UI, en Play)

**Vu par le joueur : en permanent (boutons, cartes, fenêtres) / Verdict : GARDER pour l'essentiel (décisions plus récentes et datées) ; CORRIGER 3 petits points ; À DEMANDER À CLÉMENT pour le survol des cartes ; pas de copie conforme.**

### 1.1 Ce qu'il montre (8 effets)
| # | Effet | Fréquence |
|---|---|---|
| A | Une fenêtre s'ouvre (Root 0,55 → 1) puis ses cartes entrent une par une ; elle se ferme ; une seule fenêtre à la fois | souvent |
| B | Changement d'onglet : les cartes sortent de droite à gauche, puis rentrent (`swap`) | souvent |
| C | Boutons : survol, appui, relâché, calque Shade ; son de survol, son de clic ; réussite (Buy, Equip, Claim…) | permanent |
| D | Bouton sans Shade : son icône (`TabIcon`/`Icon`) grossit et penche (l. 135, 143-146) | souvent |
| E | Carte : l'Icon grossit, penche et se décale ; HoverOutline | permanent |
| F | Réglages : curseurs, interrupteur, choix du son de clic | rare |
| G | Victoire en zone safe (FX_Escape, UI_Escape, Celebrate) | souvent |
| H | Arrivée du camion (roule 90 studs, freine, le nez plonge) | rare |

### 1.2 Code du jeu et interrupteur
- A : `Controllers/UI/Motion.luau` (Open l. 966, enter l. 783, staggerIn l. 652, leave l. 831). Toujours actif, sans interrupteur. Une seule fenêtre à la fois : `closeGroup` (l. 911), plus `Features.PanelFocus = true`.
- B : `Motion.Swap` (l. 712). **N'est appelé par aucun contrôleur** : un grep de `Swap(` dans `src/client` et `src/shared` ne trouve que sa définition. `InventoryController.selectTab` (l. 1828-1837) change de section d'un coup. C'était déjà noté en L-101, question (7), le 11/11 : « pas encore appelée par les onglets ».
- C : `UiFeelController.luau` l. 207-233 → `Motion.Button` (l. 2121) et `Motion.Success` (l. 2274). Toujours actif.
- D : **pas reproduit**. `Motion.Button` (l. 2147-2165) ne touche que l'échelle du bouton et Shade. Seul l'attribut `IconHover` de Clément (UiAttrFx, `Features.UiAttrFx = true`) fait bouger une icône.
- E : `Motion.HoverCard` (l. 2446). Toujours actif.
- F : `SettingsController.luau` et `Config/Settings.Motion` (l. 122-136). `Features.Settings = true`.
- G : `UiFeelController.Escape` et `Escape/SecuredCard`, avec `Features.SecuredCardV2 = true` et `SafeLineFlash = true`.
- H : `TruckController` et `Config/TruckEvent` (l. 90-128). `Features.TruckEvent = true`.

### 1.3 Écarts prouvés
| Valeur | Proto | Jeu | Voulu ? source |
|---|---|---|---|
| Ouverture : départ | 0,55 (l. 41, 466) | 0,5 (`UiMotion` l. 63) | Oui : L-259 (a), Clément, 19/11 |
| Ouverture : courbe | 0,14 s Back Out, un seul tween (l. 41, 468) | 0,5 → 1,055 en 0,17 s Quad Out, puis → 1 en 0,16 s Quad InOut (`UiMotion` l. 65-71) | Oui : L-259 (a), 19/11 (« Back seul dépasse d'environ 10 %, c'est trop ») |
| Fermeture | 1 → 0 en 0,09 s Quad In (l. 42, 476) | 1 → 1,04 en 0,06 s, puis → 0,5 en 0,1 s Quad In, puis éteint (`UiMotion` l. 98-106) | Oui : L-259 (a), 19/11 |
| Cartes : départ | 0,08 s (l. 41, 286) | 0 (`UiMotion` l. 83) | Oui : a304, Cantin, 21/11 |
| Cartes : écart / durée / plafond | 0,035 / 0,14 / 14 (l. 41) | 0,022 / 0,13 / 8 (`UiMotion` l. 82-85) | Oui : vague 64 (a212, Cantin, 16/11, vidéo de référence) ; L-259 : « OpenStagger ne change pas » |
| Cartes : courbe | Back Out (l. 287) | Quad Out (`UiMotion` l. 86) | Oui : vague 64, 16/11 |
| Carte qui a déjà un UIScale de Clément | animée depuis sa valeur (`scaleOf` l. 74-83) | **pas animée** (`Motion` l. 625-628) | Pas de décision trouvée (choix technique). Effet en jeu : supposé |
| HUD pendant une fenêtre | reste visible (l. 488-528) | tout caché (`UiMotion` l. 743-753, PanelFocus) | Oui : L-230, 17/11 ; L-430, 26/11 ; sas-ui l. 69 |
| Flou et voile derrière | aucun | flou 10 + `UI_Veil` (`UiMotion` l. 662-693) | Oui : L-259 (b), 19/11 |
| Onglet : sortie des cartes puis entrée | joué (l. 294-306, 308-326) | **jamais joué** (Swap non appelé) | **Non** : oubli connu depuis le 11/11 (L-101, question 7) |
| Survol d'une icône de bouton (D) | ×1,1, −5°, 0,1 s Back (l. 45, 143-146) | rien (`Motion` l. 2147-2165) | En partie : L-272 (21/11), Clément pose `IconHover` (Jump) sur 7 boutons du HUD. Rien pour les autres boutons (onglets avec `TabIcon`) |
| Survol d'une carte : échelle de l'Icon | 1,1 (l. 45) | 1,12 (`UiMotion` l. 206) | **Incertain** : le tableau du 10/11 dit 1,12 (note l. 34), mais `inventory_proto` l. 31, du même commit ddceb82b, dit 1,1 « réduit (« ils montent trop haut ») » |
| Survol d'une carte : inclinaison | −5° (l. 45) | −6° (`UiMotion` l. 207) | Incertain : même cas |
| Survol d'une carte : décalage Y | −0,015 (l. 45) | −0,03 (`UiMotion` l. 209) | Incertain : même cas (c'est la valeur réduite « ils montent trop haut ») |
| Survol d'une carte : la carte elle-même | ne grossit pas | ×1,03 en 0,133 s (`UiMotion` l. 158-159 ; `Motion` l. 2540) | Oui : L-224 point 2 (a286), Clément, 17/11 |
| Son de clic sur un bouton de réussite | clic puis UI_Success 0,12 s après (l. 166-168) | UI_Success seul (`Motion.Click` l. 1123-1133) | Oui : L-182, Clément, 15/11 (« un seul son par action ») |
| Réussite dans une carte de liste | ×1,22 sans limite (l. 169) | ×1,22 plafonné au bord de la carte (`Motion` l. 2279 ; `UiMotion` l. 735-736 et 789-792) | Oui : L-210 point 9, 16/11 |
| Réglages : ChoiceLabel quand le clic change | 1,25 → 1 en 0,25 s Back (l. 412-413) | texte seul (`SettingsController` l. 403-406) | Non : aucune décision trouvée |
| Réglages : son au lâcher d'un curseur | clic (l. 357) | aucun (`SettingsController` l. 585-599) | Non : aucune décision trouvée |
| Réglages : curseur saisi / interrupteur | 1,18 en 0,08 s Back ; 0,16 s Back (l. 47, 373, 396) | identiques (`Settings` l. 124-136) | Conforme |
| Victoire | Banner, Title −14°, BoxIcon/Subtitle, rayons 40°/s, Celebrate (l. 532-598) | autre écran : carte ITEM SECURED 3D, flash à la couleur de la rareté (`Features` l. 677-690) | Oui : feel2_proto (11/11), puis L-405 (25-26/11) et L-465 (26/11) |
| Camion : arrivée | Quad Out sur 3 s, freins à 78 % de la course (≈ 1,59 s), nez −2,5° (l. 49, 693, 699-704) | vitesse constante 2,34 s, dérapage 0,7 s, se couche sur le côté (`TruckEvent` l. 20, 96, 108-114) | Oui : L-105 point 2, Clément, 12/11 (vidéo de référence). Les freins à 0,78 × 3 s ne sont pas les 78 % de la course du proto : écart mineur, sans effet (le comportement a changé) |
| Sons d'UI | objets Sound d'`Assets/Sounds` par leur nom (l. 101-118) | idem (`Motion.PlaySound`, MarkerSounds) | Conforme |

### 1.4 Ce qu'on garde, ce qu'on change
- On garde : ouverture, fermeture, cascade, flou, voile, HUD caché, carte ×1,03, son unique, victoire, camion. Chaque écart suit une décision plus récente et datée (L-182, L-210, L-224, L-230, L-259, L-405, L-430 ; a212 et a304 de Cantin).
- À corriger (petit et sûr) :
  1. Brancher `Motion.Swap` sur les onglets. `InventoryController.selectTab` est prouvé ; pour l'Index et les boutiques, c'est supposé, rien d'autre n'appelle Swap.
  2. Ajouter le pop de ChoiceLabel des réglages.
  3. Jouer le clic au lâcher d'un curseur.
- À demander à Clément : survol des cartes, 1,1 / −5° / −0,015 (prototypes, « réduit ») ou 1,12 / −6° / −0,03 (tableau) ? Les deux sont datés du 10/11 dans le même commit. Le commentaire du prototype laisse penser que la réduction est la dernière volonté : c'est une supposition.
- Copie conforme : **déconseillée**. Le fichier travaille sur des copies `_PROTO_Feel_*` de StarterGui. Il garde le HUD visible et dessine la victoire et le camion d'avant. La recopier défairait L-230, L-259, L-405, L-430 et L-105. Un adaptateur devrait viser les vrais écrans du PlayerGui, lier la réussite au serveur, utiliser le remote ItemSecured au lieu de l'attribut Carrying et le tag du camion : il ne resterait presque rien du fichier.

---

## 2. `tools/clement/skilltree_proto.luau` (arbre de compétences hexagonal)

**Vu par le joueur : plus du tout / Verdict : GARDER (sans objet). L'arbre a été remplacé ; ne rien recopier.**

### 2.1 L'arbre existe-t-il encore ?
**Non pour le joueur.**
- Décision de Clément du 12/12 (L-801, UPG-001) : « une liste en 3 onglets remplace l'arbre » ; voir aussi `.claude/skills/sas-ui/valide.md` l. 3 et l. 18.
- `Features.UpgradesList = true` (l. 2644), allumé en PROD par le commit 4af4d394 (13/12). Le commentaire de `Features` l. 2643, « Éteint en PROD », est périmé.
- `SkillTreeController` l. 1091-1093 : l'arbre ne s'ouvre plus. Le bouton du HUD ouvre `UI_Upgrades` (`UpgradesListController`), qui n'appelle aucun effet de `SkillTree/Fx` : seuls `Motion.Open` (l. 623) et `Motion.Close` (l. 388).

### 2.2 Effets, code, interrupteur (pour mémoire)
| # | Effet | Code du jeu (arbre éteint par UpgradesList) |
|---|---|---|
| A | Ouverture : fond en fondu, tuiles « bop » de la tuile centrale vers les anneaux, panneau, argent et Close qui glissent | `SkillTreeController` l. 1095-1138, `Fx.bop` (l. 156) |
| B | Survol, appui, relâché d'une tuile ; boutons BUY, NEED, Close | `Fx.hover/press/release` (l. 132-152) ; `Motion.Button` |
| C | Contour de sélection qui se déplace ; le panneau sursaute | `Fx.moveGlow` (l. 220) ; `SkillTreeController` l. 609-617 |
| D | Achat : la tuile gonfle et revient (Elastic), éclat, étincelles, voisine découverte, badge NEW!, argent qui défile, CashPill qui sursaute | `Fx.punch/flash/sparks/reveal/badge` ; `SkillTreeController` l. 556-577, 719-738 |
| E | Refus : secousse | `Fx.shake` (l. 406) |
| F | Glisser, molette, pincement, zoom de départ | `SkillTree/Nav.luau` |
| G | « +$350K » / « −$X » qui flotte | **absent** (aucun texte flottant dans `SkillTreeController`) |
| H | Fermeture en cascade inverse | `Fx.shrink` (l. 177) |

### 2.3 Écarts prouvés (s'appliqueraient si l'arbre revenait)
| Valeur | Proto | Jeu | Voulu ? source |
|---|---|---|---|
| Bop : durée, écart, départ, courbe | 0,38 / 0,055 / 0,12 / Back (l. 19-20, 497) | idem (`UiMotion` l. 442-445 ; `Fx` l. 157-171) | Conforme |
| Ordre du bop | anneau puis angle (l. 474-479) | idem (`SkillTreeController` l. 780-785, 970-974) | Conforme |
| Ouverture : fond, panneau, argent, Close | fondu 0,25 ; glissés de 0,42 s Back, départs 0,1 / 0,05 / 0,25 (l. 493-506) | `Motion.Open` de tout l'écran, 0,5 → 1,055 → 1 (l. 1110) ; flou et voile | Oui : Clément ne retient que T.54 pour l'ouverture (note pour Ironix l. 8), puis L-259 (19/11) |
| Fermeture des tuiles | 0,14 s Quad In, cascade inverse de 0,012 (l. 44, 509-515) | toutes ensemble vers 0,5 en 0,1 s Quad In (`Fx` l. 177-186 ; `UiMotion` l. 98, 104) | Oui : T.28 choisie par Clément (note pour Ironix l. 8), puis L-259 |
| Tuile survolée : durée | 0,12 (l. 22) | 0,08 (`Fx` l. 136 ; `UiMotion` l. 147) | Oui : T.30-32 (note pour Ironix l. 22, 11/11) |
| Tuile appuyée : durée | 0,07 (l. 23) | 0,05 (`Fx` l. 143 ; `UiMotion` l. 176) | Oui : T.31 |
| Tuile relâchée : durée | 0,3 Back (l. 24) | 0,2 Back (`Fx` l. 151 ; `UiMotion` l. 183) | Oui : T.32 |
| Échelles des tuiles | 1,07 / 0,88 (l. 22-23) | 1,07 / 0,88 (`UiMotion` l. 447-448) | Conforme |
| Boutons BUY, NEED, Close | survol 1,05 / appui 0,92 / 0,12 / 0,07 / 0,3 (l. 25, 469-470, 518) | 1,06 / 0,95 / 0,08 / 0,05 / 0,2 ; Close 1,07 en 0,133 (`UiMotion` l. 146-184, 156-159) | Oui : T.30-32 ; L-224 point 2 (17/11) |
| Secousse : retour à la place | 0,06 s (l. 281) | step/2 = 0,0375 s (`Fx` l. 415-416, 431) | Non daté, mineur |
| Refus : son | aucun (l. 274-282) | UI_Deny (`SkillTreeController` l. 626) | Oui : L-097 point 8 et L-106 point 6 (11-12/11) |
| Étincelles : distance | 0,9 × (0,7 à 1,2) = 0,63 à 1,08 tuile (l. 234-235) | 0,9 × (0,75 à 1,25) = 0,675 à 1,125 (`Fx` l. 294 ; `UiMotion` l. 467-468) | Non : lecture « ± 25 % » de la note (l. 89) au lieu du code du proto ; mineur |
| Texte flottant de l'argent | ±$X, monte de 6 % en 0,9 s (l. 42, 203-213) | absent | Oui : T.17 non retenue par Clément (note pour Ironix l. 20 : seulement T.15 et T.16) |
| Punch, éclat, découverte, badge, contour, panneau, navigation | l. 26-39 | identiques (`UiMotion` l. 451-499) | Conforme ; zoom téléphone ajouté (L-475, Clément, 26/11) |

### 2.4 Verdict
**GARDER, sans objet** : le joueur ne voit plus cet écran depuis le 13/12. Si Clément le rouvrait, le code est déjà proche du prototype pour tout ce qu'il a retenu (T.54-61, navigation). Les seuls écarts non voulus sont mineurs : retour de la secousse, plage des étincelles.

Copie conforme : inutile. Elle demanderait aussi un gros adaptateur : CoreGui → PlayerGui, Edit → Play, hexagones dessinés par EditableImage remplacés par `UI_Hex_Fill`, données de démo `D` remplacées par `Config/SkillTree` et le serveur, achat local remplacé par `BuySkill`.

Hors périmètre, à signaler : `UI_Upgrades` ne secoue pas un refus et ne fait sauter aucune ligne achetée, alors que l'arbre le faisait. Personne ne l'a demandé.

---

## 3. `tools/clement/inventory_proto.luau` (inventaire, en Edit)

**Vu par le joueur : souvent (écran Inventaire) / Verdict : CORRIGER LA VALEUR (survol des cartes, à trancher avec le §1) + À DEMANDER À CLÉMENT (retours d'action manquants) ; copie conforme impossible (l'écran a changé).**

### 3.1 Ce qu'il montre
| # | Effet | Fréquence |
|---|---|---|
| A | Ouverture, contenu un élément à la fois (titres, pastilles, EquipBest, cartes), fermeture | souvent |
| B | Survol, appui, relâché des boutons, avec Shade | permanent |
| C | Survol d'une carte : l'Icon (ou BoxView) grossit, penche, sort du cadre (ZIndex 30) | permanent |
| D | Poser un objet : UnequipButton et DisplayedBadge poppent, le compteur Displays sursaute, son de réussite, toast vert | souvent |
| E | Refus (présentoirs pleins) : secousse de PlaceButton, UI_Deny, toast | rare |
| F | Equip Best : les cartes se posent une par une (0,08 s) | rare |
| G | Équiper un outil : EquippedPill poppe, la carte sursaute | rare |
| H | Colis au sol, minuteur, ReadyPill | **section retirée** (a170, vague 52) |

### 3.2 Code du jeu et interrupteur
- `InventoryController.luau`, avec `Features.InventoryScreen = true` (l. 660). Ouverture et fermeture par `Motion.Open` (l. 2018) et `Motion.Close` (l. 1846). Boutons et cartes par UiFeelController et Motion.
- Textes des messages : `InventoryService` l. 123-128 (« placed on a display! », « All your displays are full! » : ceux du prototype).
- **D (pops, sursaut du compteur), E (secousse), F (cascade d'Equip Best), G (pop et sursaut) : pas reproduits.** `InventoryController` ne contient ni `Motion.Pop`, ni `Fx.shake`, ni TweenService, ni UiMotion : le grep ne trouve que le UIScale `Pulse` de l'antivol, l. 96 et 325.
- L'écran lui-même a changé depuis le prototype (10/11) :
  - archivé le 15/11 (L-182) ;
  - rendu en version neuve le 25/11 (L-380, a478), avec les onglets Items, Tools, Potions, Titles (L-741) ;
  - BoxesSection retirée (a170) ;
  - la v7 de Figma n'est pas encore dans le DEV (`docs/claude/ETAT_ACTUEL.md` l. 40).

### 3.3 Écarts prouvés
| Valeur | Proto | Jeu | Voulu ? source |
|---|---|---|---|
| Ouverture | 0,55 → 1 en 0,14 s Back (l. 25, 396-397) | 0,5 → 1,055 → 1 (`UiMotion` l. 63-71) | Oui : L-259, 19/11. Le commentaire de `UiMotion` l. 61, « inventory_proto, OpenFrom et OpenTime », est périmé |
| Fermeture | 1 → 0 en 0,09 s Quad In (l. 27, 408) | 1 → 1,04 → 0,5 (`UiMotion` l. 98-106) | Oui : L-259 |
| Contenu qui entre | titres, DisplayPill, EquipBest et cartes ; 0,08 + i × 0,035, sans plafond, 0,14 s Back (l. 380-403) | cartes à HoverOutline seulement ; 0 + i × 0,022, 8 au plus, 0,13 s Quad (`Motion` l. 543-565, 652-699) | En partie : la règle « cartes seulement » vient de `ui_feel_proto` (même jour) ; les valeurs de la vague 64 (16/11) et d'a304 (21/11) |
| Survol d'une carte : Icon | ×1,1, −5°, (0,02 ; −0,015), 0,1 s Back ; retour 0,12 (l. 31, 187-195) | ×1,12, −6°, (0,02 ; −0,03) (`UiMotion` l. 206-213 ; `Motion` l. 2504, 2513-2516) | **Incertain** : le proto dit « réduit (« ils montent trop haut ») » (l. 31) ; le tableau du même commit dit 1,12 (note l. 34) |
| Survol d'une carte : la carte | ne bouge pas | ×1,03 en 0,133 s (`Motion` l. 2540) | Oui : L-224 point 2, 17/11 |
| Survol d'une carte : ZIndex de l'Icon | 30 pendant le survol, puis 7 (l. 185, 196) | inchangé (aucun ZIndex dans `Motion.HoverCard` l. 2466-2551, sauf `liftCard` pour Hover = Grow) | Non : aucune décision trouvée. Effet en jeu (Icon cachée par sa voisine ?) : supposé |
| Survol d'une carte : AnchorPoint de l'Icon | celui de Clément (grandit vers le haut et la droite, l. 29-30) | recentré à (0,5 ; 0,5) pendant le survol (`Motion` l. 2503 ; `UiMotion` l. 160-166) | Oui : a299, Cantin, 21/11 (« grossit vers un coin ») |
| Boutons : survol, appui, relâché | 1,06 / 0,08 / Shade 0,78 ; 0,95 / 0,05 / 0,62 ; 0,2 Back (l. 28, 33) | idem (`UiMotion` l. 146-184) | Conforme (sauf si Clément a posé `Hover = Pop` ou `Press = Squash` sur ces boutons : supposé) |
| Poser : UnequipButton et DisplayedBadge | 0 → 1 en 0,28 s Back (l. 34, 133-137, 263) | apparaissent d'un coup | Non : aucune décision trouvée |
| Poser : compteur Displays | 1,22 → 1 en 0,3 s Back (l. 35, 129-132, 228) | aucun sursaut | Non : aucune décision trouvée |
| Poser : bouton | pas de saut (l. 255-266) | PlaceButton saute de 1,22 (`UiMotion` l. 197 ; `UiFeelController` l. 229-232) | Oui : `ui_feel_proto` (SUCCESS, l. 56), même jour |
| Refus : présentoirs pleins | secousse ±6 px de PlaceButton (l. 138-147, 258) | aucune secousse ; Notify « Warning » (toast + UI_Deny) du serveur (`InventoryService` l. 439) | Secousse : non (aucune décision) ; son et toast : oui (L-106 point 6) |
| Equip Best | une carte toutes les 0,08 s (l. 367-370) | rafraîchissement par l'état du serveur, d'un coup | Non : aucune décision trouvée |
| Toast | glisse de y 1,0 à 0,97 en 0,18 s Back, reste 1,6 s, s'efface en 0,25 s, vert 5cff4a (l. 36, 109-128) | `UI_Toast` de Clément : 0,6 → 1 en 0,2 s Back, 2,4 s, fondu 0,25, 3 au plus, vert 5DFF3A (`UiMotion` l. 222-235) | Oui : tableau du 10/11 (note l. 35) et L-095 point 3 (11/11, écran UI_Toast) |
| Sons | Roblox officiels par id : survol 10066936758 « choisi par Clément (2026-11-10) », clic 15675059323… (l. 41-44) | objets Sound de Clément par leur nom (UI_Hover, UI_Success…) | Probablement oui (`ui_feel_proto` du même jour lit déjà `Assets/Sounds`) ; les SoundId réels ne se vérifient pas sans Studio |
| Clic sur une carte = action de son bouton | oui (l. 276) | oui (`InventoryController` l. 61) | Conforme |

### 3.4 Verdict et adaptateur
- On garde : ouverture, fermeture, cascade, toast, sons, carte ×1,03, recentrage (décisions datées du 15/11 au 26/11).
- À corriger, ou à demander dans la même question que le §1 : les valeurs du survol de l'Icon. Il faut aussi demander si Clément veut toujours l'Icon au premier plan pendant le survol (ZIndex 30).
- À demander à Clément : les retours d'action propres à l'inventaire. On ne sait pas s'il les veut sur le nouvel écran (onglets, v7 à venir), qui n'est plus celui du prototype :
  - pop des pastilles ;
  - sursaut du compteur ;
  - secousse au refus ;
  - cascade d'Equip Best ;
  - pop d'EquippedPill.

  Proposition V0 : les ajouter avec les valeurs du prototype, derrière un interrupteur `…Dev`.
- Copie conforme : **impossible telle quelle**. Le fichier s'appuie sur :
  - CoreGui et Edit ;
  - une copie de `StarterGui.UI_Inventory` d'avant (BoxesSection, Equipment.ToolCard / BatCard, DisplayPill, qui n'existent plus dans cette forme) ;
  - des données d'exemple calculées côté client (Formulas, Mutations) ;
  - un état « exposé » décidé par le client.

  L'adaptateur devrait remplacer tout l'état par l'InventoryState du serveur et les remotes PlaceItemAuto, UnplaceItem et EquipBest. Il devrait aussi déclencher les pops à la réponse du serveur, pas au clic, et remplacer le toast maison par UI_Toast. Il ne resterait que les petites fonctions `pop`, `bump` et `shake` : les recopier à l'identique est simple, le reste non.

---

## Prouvé / supposé
- Prouvé (lignes citées des deux côtés) : tous les écarts des tableaux, sauf les lignes marquées « supposé ».
- Prouvé aussi :
  - Swap n'est appelé nulle part ;
  - l'inventaire ne fait ni pop, ni sursaut, ni secousse ;
  - UpgradesList est allumé en PROD (4af4d394), donc l'arbre n'est plus vu.
- Supposé, il faudrait lire la place :
  - les attributs `Hover` (Pop ou Grow), `Press = Squash`, `Appear` et `IconHover` posés par Clément sur les boutons et les cartes de UI_Inventory, qui changeraient les valeurs effectives ;
  - les UIScale déjà posés sur des cartes (pas de cascade) ;
  - les SoundId des objets UI_*.
- Commentaires périmés vus en passant (rien de modifié) : `UiMotion` l. 61 (« inventory_proto, OpenFrom et OpenTime ») ; `Features` l. 2643 (« Éteint en PROD » alors que `UpgradesList = true`).


# Partie A1 : feel2_proto.luau et gain_proto.luau contre le jeu (audit en lecture seule, 15/12)

Abréviations : `F2` = `tools/clement/feel2_proto.luau` ; `GP` = `tools/clement/gain_proto.luau` ; `UM` = `src/shared/Config/UiMotion.luau` ; `CF` = `src/shared/Config/ChaseFeel.luau` ; `GC` = `src/client/Controllers/GainController.luau` ; `UFC` = `src/client/Controllers/UiFeelController.luau` ; `CFC` = `src/client/Controllers/ChaseFeelController.luau` ; `FE` = `src/shared/Config/Features.luau`. Historique = `docs/Liaison-Historique.md`.

**Trace de validation des deux prototypes** : `docs/claude/notes/ui-motion-skilltree.md`, section « Étendues à tout le jeu (2026-11-10, validées par Clément sur l'inventaire et en Play) », qui cite `feel2_proto.luau` (Play) et `gain_proto.luau` (Edit) ; liaison L-094 (commit 19569c6a, Clément, 11/11 : « Clément a validé autre chose sur les prototypes (… `feel2_proto.luau`) »). Dès le 11/11, Clément a lui-même retiré une partie de gain_proto (la case qui vole) : le prototype n'est validé que dans sa version du 10/11, amendée le lendemain.

**Écarts comptés** : seulement ceux prouvés par une ligne de chaque côté. Les écarts « supposés » (valeur posée dans Studio, que ce lecteur ne voit pas) sont dans une rubrique à part.

---

## 1. gain_proto.luau : gains qui s'affichent puis volent vers le total

Vu par le joueur : souvent (tapis chaque seconde, chaque plaque encaissée, récompenses, retour hors ligne) / Verdict : **GARDER** (le prototype est dépassé par 6 décisions datées de Clément et Cantin) ; **une petite valeur à corriger** (CounterPop) ; pas de copie conforme.

### 1.1 Effets montrés et où le jeu les reproduit

| Effet du prototype | Fréquence | Code du jeu | Interrupteur |
| --- | --- | --- | --- |
| A. `BB_Gain` « +2 Speed/s » au-dessus du tapis, 5 de suite (GP:126-150, 185-188) | permanent sur le tapis | `GC` floatGain (GC:676-784) ; en PROD le tapis passe par les apparitions autour du joueur (GC:883-936, `Config/TreadmillFX.GainPops`) puis le rythme éparpillé (GC:1027-1066) | `TreadmillGainPops`, `TreadmillRhythm`, `TreadmillPopsScatter` = true (FE:593, 606, 628) |
| B. « +5 Power » au-dessus du banc (GP:189-192) | — | non reproduit : banc et stat Force retirés le 14/11 (CLAUDE.md) | sans objet |
| C. CASH PAD : « +$1.2K » au-dessus du présentoir, puis la case `CashFly.Template` vole au compteur, `CashRow` sursaute, « +$X » vert (`CounterPop`) à côté, l'argent défile (GP:94-112, 193-205) | souvent | « +$X » `BB_Gain` au-dessus du joueur (GC:1253-1264) ; case coupée (`UM` CashFly.Enabled = false, UM:291) ; voile et billets 3D d'a317 (`Config/CashFlash`) | `CollectCashFlyOff` = false en PROD, true en DEV (FE:2986-2988) |
| D. OFFLINE et REWARD : la case part du centre et vole au compteur (GP:206-207) | à chaque retour / récompense | billets (`billFly`, `Config/HeistFeel.BillFly`, HeistFeel:87-112) | `GainFlyToCounter` = true (FE:1348) |
| E. Arrivée au compteur : `CashRow` 1,15 → 1, défilement 0,6 s Cubic, `CounterPop` 0,4 → 1, 1,6 s, monte de 24 px et s'efface en 0,4 (GP:67-93) | à chaque arrivée | `GC` bump et showCounterPop (GC:1171-1250) | toujours (sans interrupteur) |

### 1.2 Valeurs identiques (prouvées)

`Row` 0,4 → 1 en 0,16 Back (GP:22, 137-138 = UM:239-241, GC:739-744) ; montée 2,2 studs en 1 s Quad Out, effacement à 55 %, décalage ± 1 stud (GP:22, 141-148 = UM:242-247, GC:696, 771-772) ; couleurs 4FD2FF, FF7A3A, 5CFF4A (GP:151-153 = UM:257-261) ; CashBump 1,15 → 1 en 0,3 Back (GP:24, 70-71 = UM:294-298) ; CounterPop 0,4 → 1 en 0,22 Back, montée 24 px, effacement 0,4, 14 px après le texte (GP:24, 82-88 = UM:301-309, GC:1212-1233) ; défilement 0,6 s Cubic Out (GP:76 = UM:134-137).

### 1.3 Écarts prouvés

| Valeur | Proto | Jeu | Voulu ? source |
| --- | --- | --- | --- |
| Gain du tapis : un « +2 Speed/s » qui monte de 2,2 studs en 1 s | GP:187, 141 | 6 apparitions par seconde autour du joueur, rayon 2 à 4 studs, vie 0,75 s, montée 1,5 (TreadmillFX:106-123), puis éparpillées par le rythme (GC:1027-1066) | **Voulu** : a480 (Clément via Cantin, 25/11, FE:590-595) ; Cantin 08/12 et 11/12 (FE:596-608, 624-630) |
| Point d'accroche | partie du tapis (GP:186) | HumanoidRootPart du joueur (GC:697) | **Voulu** : note de Clément « au-dessus du joueur » (retours-clement-poursuite-gains-boutique.md, point 3) ; feel2 accroche aussi au joueur (F2:598) |
| Gain de force au banc | GP:189-192 | absent | **Voulu** : banc retiré le 14/11 (CLAUDE.md) |
| Case qui vole de la plaque au compteur | GP:204, 94-112 | coupée (UM:289-291) | **Voulu** : Clément, 11/11 (L-091, « plus de case carrée » ; ui-motion-skilltree.md, ligne « Case qui vole » barrée) |
| Gains hors ligne et récompenses : une case du centre (0,5 ; 0,55), pop 0 → 1,1 en 0,22, attente 0,23, vol 0,4 Quad In jusqu'à × 0,3 | GP:23, 97-106 | 6 billets du centre (0,5 ; 0,5), « +$ » qui monte de 40 px en 0,43, pause 0,15, écart 0,28, vol 0,45 Quad In jusqu'à × 0,5, rebond de CashIcon 1,25 (HeistFeel:88-111) | **Voulu** : L-184 point 3 (Clément, 15/11) et L-447 (Clément, 26/11), FE:1343-1350 |
| « +$X » d'une plaque | un par démo (GP:198) | au plus un par 0,25 s, les gains entre deux s'additionnent (UM:253, GC:1142) ; en DEV et TEST, plus aucun « +$X » de plaque (GC:1260-1262) | **Voulu** : L-365 point 4 (Clément, 25/11) ; L-816 (Clément 12/12, accepté par Cantin 14/12), éteint en PROD (C2) |
| Encaissement automatique (gamepass) | — (absent du proto) | `CounterPop` posé au-dessus du nombre Cash, pas à droite (GC:1186-1209, 1254-1258) | **Voulu** : Cantin 10/12, `AutoCollectPopHud` = true (FE:2249) |
| **Durée avant l'effacement de `CounterPop`** | 1,6 s depuis l'apparition (GP:87) | 0,22 + 1,6 = 1,82 s (GC:1225) | **Non voulu** : aucune décision ; le tableau dit « 0,4 → 1 en 0,22, 1,6 s » (UM:302), lu autrement. Écart de 0,22 s, peu visible |

### 1.4 Supposé (non prouvé, demande Studio)

- Hauteur de `BB_Gain` : le proto impose `StudsOffset` = (x ; 3,2 ; 0) (GP:133) ; le jeu garde celui posé par Clément sur le modèle, et ne prend 3,2 que s'il est nul (GC:692-695). La valeur du modèle n'est pas lisible hors Studio ; la note de Clément dit « 3,4 studs au-dessus de la tête ».
- Taille de `BB_Gain` réduite à 60 % par Clément le 11/11 (ui-motion-skilltree.md, ligne FloatGain) : changement du modèle, sans écart de code.

### 1.5 Verdict

- **GARDER** : effets A à E. Ce qui diffère a été redécidé après le prototype, par Clément ou Cantin (dates ci-dessus). Recopier gain_proto ramènerait la case retirée par Clément le 11/11 et le gain du banc.
- **CORRIGER LA VALEUR** : `CounterPop` s'efface 1,6 s après son apparition (retirer `POP.Time` du délai, GC:1225). Il ne se voit plus en PROD qu'à l'arrivée d'une récompense ou des billets et à l'encaissement automatique.
- Copie conforme : sans objet. Elle serait aussi difficile : le proto tourne en Edit dans CoreGui (GP:43-52), sur des montants d'exemple (GP:185-207), avec le tag `Bench` et `CollectPad`/`DisplaySlot` de `PLOT_Shop_01` (GP:115-120, 195-196), sans données du serveur.

---

## 2. feel2_proto.luau : hors ligne, messages, barre du bas, inventaire, chrono, poursuite, zone safe

Vu par le joueur : permanent (barre du bas, boutons), souvent (messages, poursuite, chrono), rare (hors ligne, zone safe) / Verdict : **GARDER** pour l'essentiel (valeurs reprises, ou redécidées et datées) ; **CORRIGER LA VALEUR** pour RUN!, la musique de tension et une phrase du vigile ; **À DEMANDER À CLÉMENT** pour 3 points de l'écran hors ligne et des bords ; pas de copie conforme (obstacles plus bas).

### 2.1 Effets, code du jeu, interrupteur

| # | Effet du prototype | Fréquence | Code du jeu | Interrupteur |
| --- | --- | --- | --- | --- |
| F1 | Boutons : survol × 1,06 en 0,08, `Shade` 0,78, appui × 0,95 en 0,05, `Shade` 0,62, relâché 0,2 Back, sons `UI_Hover` et `UI_Click_Classic` (F2:164-191, 526-542) | permanent | `Controllers/UI/Motion` (Button), UM:145-186 | toujours |
| F2 | Carte survolée : Icon × 1,12, −6°, (0,02 ; −0,03) en 0,1 Back, retour 0,12, `HoverOutline` (F2:192-209) | permanent | Motion.HoverCard (Motion:2446+), UM:205-216 | toujours |
| F3 | Message en bas `UI_Toast` : 0,6 → 1 en 0,2 Back, 2,4 s, effacement 0,25, 3 au plus, vert 5DFF3A (F2:212-242) | souvent | `NotifyController` (NotifyController:8-13, 415-436, 594), UM:222-236 | toujours |
| F4 | Barre du bas `UI_Hotbar` : cases, touches 1 à 9, $/s, couleur de rareté assombrie de 45 %, `Equipped`, `UI_Equip`, message « X equipped! » (F2:285-353) | permanent | `HotbarController` | toujours (écran) |
| F5 | Inventaire : ouverture 0,55 → 1 en 0,14 Back, cartes 0 → 1 en 0,14 à 0,08 + i × 0,035 (14 au plus), fermeture 0,09 Quad In, onglets (F2:355-515) | souvent | Motion.Open, OpenStagger, Close, Swap (UM:62-117), `InventoryController` | `InventoryScreen` = true (FE:660) |
| F6 | Écran hors ligne : ouverture, 5 éléments en cascade, `CashIcon` qui se balance, Claim (son, `Flyer` qui vole, « +$X », message « X collected! »), ×2 en aperçu (F2:682-752) | rare (retour) | `OfflineController`, billets de `GC` | `GainFlyToCounter` = true (FE:1348) |
| F7 | Chrono `HeistTimer` : `Box` 1,12 → 1 en 0,25 Back à chaque seconde, tic `UI_Click_Tick`, dégradé rouge sous 3 s (F2:755-775) | souvent | `HudController` (HudController:188-200), UM:312-323 | `HeistNoTimer` = true (FE:1776) cache le chrono « HEIST » ; « POLICE IN » reste |
| F8 | Musique de tension `MUS_Heist` (fondu 0,6) et respiration `Heist_Breath` pendant le chrono, musique de zone coupée (F2:133-161) | souvent | `MusicController` (MusicController:32, 190), Music:43, 56-57 | `HeistNoTimer`, `StealMusic` = true |
| F9 | Départ de la poursuite : `Heist_Grab`, `Chase_Whistle` à 0,15 s, sirène `Chase_Siren` en boucle (F2:933-935) | souvent | `CFC` (CFC:299-302), CF:15-29 | toujours |
| F10 | Bulle du vigile `BB_GuardShout` (F2:841-854, 946-968) | souvent | `CFC` (CFC:250-330), CF:31-56 | toujours |
| F11 | Bords rouges `ScreenEdges` et `Vignette.Edge` qui battent, gyrophares `SirenRed`/`SirenBlue` (F2:884-908) | souvent | `UFC` (UFC:264-310, 1035-1052), UM:339-346 | toujours |
| F12 | « RUN! » (`RunBanner`) : 0 → 1,18 → 1, battement + 5 %, inclinaison, placé sous le chrono (F2:865-872, 909-918) | souvent | `UFC` (UFC:338-411) | toujours |
| F13 | Contour rouge sur le vigile `FX_ChaseHighlight` (F2:873-879) | souvent | `VfxController` (VfxController:6-9, 248, 792) | `HeistTension` = true (FE:581) → `HL_ChaseGuard` |
| F14 | Caméra + 6 en 0,3, retour en 0,4 (F2:880-882, 924) | souvent | `UFC` (UFC:413-441), UM:348-354 | réglage FOV du joueur |
| F15 | Barre de gauche et barre du bas cachées pendant la poursuite (F2:936-943) | souvent | `CFC` + `HudMask` (CFC:21-24) | toujours |
| F16 | Zone safe : flash doré, caméra + 12, bannière ESCAPED!, `FX_Escape`, `Celebrate`, message « Box secured! » (F2:1004-1073) | à chaque objet ramené | `UFC.Escape` (UFC:836-977), UM:357-385 | `SafeLineFlash`, `SecuredCardV2`, `SecuredFireworks` = true (FE:667-690) |

### 2.2 Valeurs identiques (prouvées)

F1 : 1,06 / 0,08 / 0,78 ; 0,95 / 0,05 / 0,62 ; 0,2 Back (F2:171-185 = UM:146-150, 175-185). F2 : 1,12, −6°, 0,02, −0,03, 0,1 Back, 0,12 (F2:200-206 = UM:206-214). F3 : 0,6, 0,2 Back, 2,4, 0,25, 3, 5DFF3A (F2:46, 231-237 = UM:223-233). F4 : rareté assombrie de 45 % et `Glow` à la couleur (F2:316-317 = HotbarController:52-53), `UI_Equip` (F2:339 = HotbarController:221). F7 : 1,12 → 1 en 0,25 Back, `UI_Click_Tick`, seuil 3 s (F2:768-773 = UM:313-318). F10 : `Bang` 0 → 1,35 en 0,15 Back puis 1 en 0,15, angles 14, −12, 8, −5, 0 à 0,1 + i × 0,07 ; 1re phrase à 0,6 s, une toutes les 2,4 s, bulle 0 → 1 en 0,2 Back, 1,6 s, 0 en 0,12 (F2:956-966, 846-851 = CF:33-49). F14 : + 6, 0,3, 0,4, Quad Out (F2:882, 924 = UM:349-353). F16 : caméra + 12 en 0,08 puis retour 0,45 ; bannière à 0,1 s, 0 → 1 en 0,35 Back ; `Title` −14° → −3° en 0,45 Back ; `BoxIcon` et `Subtitle` à 0,16 + i × 0,07, 0,25 Back ; 2,3 s puis 0 en 0,15 Quad In ; `Heist_SafeFlash` puis `Heist_Escape` 0,12 s après (F2:1014-1050 = UM:362-378, UFC:136-141).

### 2.3 Écarts prouvés

| # | Valeur | Proto | Jeu | Voulu ? source |
| --- | --- | --- | --- | --- |
| F1 | Survol d'une croix et d'une carte | 1,06 (F2:171) | 1,07 et 1,03 en 0,133 (UM:156-159) | **Voulu** : a286, L-224 point 2 (Clément, 21/11) |
| F1 | Son du clic | `UI_Click_Classic` (F2:188, 538) | son choisi dans les réglages, `UI_Click_<Id>` (UM:627-630) | **Voulu** : réglages (SettingsController) |
| F3 | Même message répété | nouvelle ligne (F2:219-231) | une seule ligne qui finit par « ×2 » (NotifyController:34-35) | **Voulu** : ajout du code, pas de décision de Clément contraire |
| F3 | Pendant le tuto | 3 lignes | une à la fois (NotifyController:26-32) | **Voulu** : L-135 point 2 (Clément, 14/11) |
| F4 | « <outil> equipped! » | F2:340 | supprimé (HotbarController:65-67) | **Voulu** : a477, L-378 (Clément, 25/11 : « ça sert à rien ») |
| F4 | Cases | outils du sac à dos, dans l'ordre d'arrivée (F2:264-283) | 6 cases stables rangées par le joueur et sauvegardées, objet en main par `HoldItem` (HotbarController:12-60) | **Voulu** : vague 25 (Play de Cantin, 11/11) ; a142 (Cantin, 14/11) |
| F5 | Ouverture | 0,55 → 1 en 0,14 Back (F2:497-498) | 0,5 → 1,055 en 0,17 Quad Out, puis 1 en 0,16 Quad InOut (UM:63-71) | **Voulu** : L-259 (Clément, vague 74) ; avant L-230 (Clément) |
| F5 | Fermeture | 0 en 0,09 Quad In (F2:512) | 1,04 en 0,06 puis 0,5 en 0,1 Quad In (UM:98-106) | **Voulu** : L-259 (Clément) |
| F5 | Cascade des cartes | départ 0,08, 0,035 entre deux, 14 au plus, 0,14 Back (F2:506) | départ 0, 0,022, 8 au plus, 0,13 Quad Out (UM:80-87) | **Voulu** : vague 64 (a212, Cantin) ; départ 0 validé par Cantin le 21/11 (a304, UM:78-83) |
| F5 | Changement d'onglet | les nouvelles cartes repoppent tout de suite (F2:446-450) | les cartes sortent d'abord (0,1, 0,03 entre deux) (UM:112-117) | **Voulu** : tableau validé de Clément, ligne « Changement d'onglet » (ui-motion-skilltree.md) |
| F6 | Ouverture de l'écran hors ligne | 0,55 → 1 en 0,14 Back (F2:689-691) | celle de F5 (UI_Offline dans CENTRAL, UM:47-51) | **Voulu** : L-259 (Clément) |
| F6 | **5 éléments en cascade** (`EarnedLabel`, `CashIcon`, `Amount`, `ClaimButton`, `DoubleButton`), 0,08 + i × 0,045, 0,16 Back | F2:692-699 | absent de `OfflineController` (aucune ligne) | **Non trouvé** : aucune décision. Supposé : `Appear.Blocks` s'en charge si Clément a posé des attributs `Appear` (UM:545-555) |
| F6 | **`CashIcon` qui se balance** (−4° ± 3°, 2,2 rad/s) | F2:700-702 | absent (aucun `sin` ni `Rotation` dans OfflineController) | **Non trouvé** : aucune décision |
| F6 | Après Claim | `Flyer` de `UI_Offline` : 0 → 1,15 en 0,25 Back, 1 en 0,15, vol à 0,8 s en 0,42 Quad In jusqu'à × 0,35 (F2:711-723) | `Flyer` inutilisé ; 6 billets (OfflineController:27-30, HeistFeel:87-111) | **Voulu** : L-447 (Clément, 26/11) |
| F6 | Message « $X collected! » après Claim | F2:728 | absent | **Non trouvé**, mais la note de Clément pour Ironix ne le demande pas (ui-feel2-horsligne-poursuite-barre.md, « Argent hors ligne ») : GARDER |
| F6 | Bouton ×2 | aperçu : le montant doublé saute 1,3 → 1 en 0,2, puis Claim (F2:734-741) | « Soon » (OfflineController:253-256) | **Voulu** : L-650 (Cantin et Clément, 08/12 : bouton ×10 payant, produit à créer) |
| F7 | Rouge sous 3 s | dégradé de `Box` ff5a4a → d3150f (F2:758, 768) | texte de `HeistTimer` en E8413C (UM:319) | **Voulu** : L-092 3c (Clément, 11/11) |
| F7 | Chrono « HEIST » | affiché (F2:1115-1118) | caché en PROD (FE:1768-1778) | **Voulu** : `HeistNoTimer` (Cantin) |
| F8 | **Montée de `MUS_Heist`** | 0,6 s (F2:149) | `Music.FadeTime` = 2 s, « V0 » (Music:43) ; `MUS_Heist` hors des `TensionTracks` à 0,25 s (Music:78-79) | **Non voulu** : V0 du code, aucune décision |
| F8 | **Descente de `MUS_Heist` et `Heist_Breath`** | 0,5 s (F2:122) | 2 s (Music:43) | **Non voulu** : V0 du code |
| F8 | Début de la tension | chrono affiché (F2:1119) | 1er coup sur la vitrine jusqu'à la sortie du magasin (FE:1769-1775) | **Voulu** : `HeistNoTimer` (Cantin) |
| F9 | Sifflet | 0,15 s (F2:934) | 0,5 s (CF:22) | **Voulu** : vague 24, Play de Cantin du 11/11 (commit 0974b8d8 : « un seul bloc de son ») |
| F9 | Sirène `Chase_Siren` en boucle | F2:935 | retirée (CF:23) | **Voulu** : L-117 point 5 (Clément) |
| F10 | `Bang` et `Tail` | `Bang` surgit une fois au départ et reste ; `Tail` montré ou caché sans échelle (F2:952-960, 845-852) | `Bubble`, `Tail` et `Bang` grossissent et disparaissent ensemble à chaque phrase (CFC:270-304) | **Voulu** : vague 24, Play de Cantin du 11/11 (commit 0974b8d8 : losange et « ! » laissés à l'écran) |
| F10 | `Guard_Radio` | une phrase sur deux au hasard (F2:848) | 1re, 3e, 5e phrase (CF:50, CFC:290-292) | **Voulu** : note de Clément « une fois sur deux » |
| F10 | **Phrases** | « COME HERE! » ; répétitions possibles (F2:47, 843) | « COME BACK HERE! », jamais deux fois de suite (CF:51-53) | **Non voulu** : V0 du code (« reprend la liste du prototype ») |
| F11 | Rythme des bords | 1,6 battement/s (F2:886) | 1 toutes les 1,2 s (UM:344) | **Voulu** : L-184 point 2 (Clément, 15/11) |
| F11 | **Plage de `Vignette.Edge`** | transparence 0 à 0,3 (F2:895) | 0,1 à 0,6, comme les bandes (UM:340-345, UFC:1045-1047) | **Ambigu** : le tableau validé dit « 0,1 à 0,6 » pour les bandes ET `Vignette.Edge` (ui-motion-skilltree.md, ligne « Bords rouges ») ; le proto en diffère |
| F11 | Gyrophares `SirenRed` / `SirenBlue` toutes les 0,25 s | F2:896-908 | absents | **Voulu** : bloc `Alarm` retiré par Clément, remplacé par `RunBanner` (retours-clement-poursuite-gains-boutique.md, « UI_Chase ») |
| F12 | **Retour de 1,18 à 1** | 0,12 s Quad Out (F2:871, courbe par défaut F2:62) | 0,12 s Back Out (UM:332-334 ; UFC:114, 362) : il passe sous 1 avant de revenir | **Non voulu** : aucune décision |
| F12 | **Inclinaison** | ± 1,5° à sin(14 t) : environ 2,2 allers-retours par seconde, sans lien avec les bords (F2:916) | ± 1,5° au rythme des bords, 0,83 par seconde (UFC:405-410) | **Non voulu** : V0 du code (UM:324-326 « suivent le rythme des bords ») ; L-092 3a ne donne que « ± 1,5° » |
| F12 | Place sous le chrono (+ 10 px) | F2:909-913 | position de Clément | **Voulu** : Cantin 13/11, jamais « HEIST » pendant « RUN! » (HudController:518) |
| F13 | Contour du vigile | `FX_ChaseHighlight` (F2:873) | `HL_ChaseGuard` (VfxController:9, 792) | **Voulu** : a465, L-340 (Clément, 24/11) |
| F15 | Ce qui est caché | `LeftRail` et barre du bas (F2:937-943) | tout le HUD sauf `UI_Chase` et `HeistTimer` (CFC:21-24) | **Voulu** : L-182 point 9 (Clément) |
| F16 | Flash | doré 0,05 → 1 en 0,5 (F2:1028-1031) | à la couleur de la rareté (`SafeLineFlash`), sinon 0 → 0,6 → 1 avec la tension, sinon 0,05 → 1 (UFC:843-849) | **Voulu** : L-465 (a521) ; L-340 (a465) |
| F16 | Caméra au départ du zoom | remise d'un coup au champ de vision d'avant la poursuite (F2:1007-1008, 924) | depuis le champ de vision actuel, vers la base (UFC:451-472) | **Voulu** : vague 51 (a165, « plus d'à-coup vers 70 ») |
| F16 | `Rays` qui tourne et `Glow` qui bat | F2:1074-1080 | absents | **Voulu** : retirés par Clément (ui-L092-retours.md, section 2) |
| F16 | Animation `Celebrate` | F2:1068-1071 | absente | **Voulu** : sortie du contrat, vague 52 (Contract/Animations:80, 239) |
| F16 | Carte de l'objet | — | carte ITEM SECURED en 3D (UFC:914-928) | **Voulu** : L-405 (`SecuredCardV2`) |
| F16 | Confettis et étoiles de `FX_Escape` | tous les émetteurs (F2:1058-1064) | sans Confetti ni Stars avec les feux d'artifice (UFC:969-976) | **Voulu** : L-396 a (a521) |
| F16 | Message « Box secured! Open it in your shop. » | F2:1072 | absent | **Voulu** : colis porté retiré le 15/11, on ramène un objet (CLAUDE.md, Lexique « Colis ») |

### 2.4 Supposé (non prouvé, demande Studio ou Play)

- F1, F2 : sur un bouton ou une carte où Clément a posé `Hover = Pop` / `Grow` ou `Press = Squash` (L-182, L-272), le jeu joue ces effets à la place des valeurs du proto (Motion:2467-2504, UM:593-626). Lesquels en portent : seulement dans Studio.
- F6 : la cascade des 5 éléments existe peut-être par `Appear.Blocks`, si Clément a posé des attributs `Appear` dans `UI_Offline`.
- F11 : `Vignette` existe-t-elle encore dans `UI_Chase` ? Non vérifié.

### 2.5 Verdict par effet

| Effet | Verdict |
| --- | --- |
| F1, F2, F3, F4, F5, F7, F9, F13, F14, F15, F16 | **GARDER** : conformes, ou écarts voulus et datés |
| F8 musique de tension | **CORRIGER LA VALEUR** : montée 0,6 s, descente 0,5 s pour `MUS_Heist` et `Heist_Breath` (seul écart audible de la poursuite discrète, à chaque braquage) |
| F10 phrases | **CORRIGER LA VALEUR** : « COME HERE! » comme le proto (petit ; « jamais deux fois de suite » peut rester, il ne change pas le texte) |
| F12 RUN! | **CORRIGER LA VALEUR** : retour 1,18 → 1 en Quad Out ; inclinaison ± 1,5° à 14 rad/s, indépendante du battement |
| F6 cascade et balancement de `CashIcon` | **À DEMANDER À CLÉMENT** : l'écran a été refait (×10, L-650, L-716) ; garde-t-il ces deux mouvements ? Vérifier d'abord dans Studio s'il porte des attributs `Appear` |
| F11 plage de `Vignette.Edge` | **À DEMANDER À CLÉMENT** (faible priorité) : son tableau dit 0,1 à 0,6, son proto 0 à 0,3 |

**Copie conforme : non recommandée.** Obstacles concrets :
- le proto travaille sur des copies `_PROTO_Feel2_*` de `StarterGui` (F2:81-91) et simule par touches (G, H, B : F2:1126-1149) ;
- il suit des états qui n'existent plus : colis porté et « Box secured » (F2:1097-1105), chrono HEIST (F2:1115-1123), sirène retirée (F2:935), gyrophares retirés (F2:896-908), `Celebrate` (F2:1068-1071) ;
- sa barre du bas lit les `Tool` du sac à dos (F2:264-283) alors que le jeu tient l'inventaire côté serveur (`InventoryState`, `HoldItem`) ;
- il recouvrirait une quinzaine de décisions datées de Clément et Cantin (tableau 2.3).

Un adaptateur mince devrait brancher les données du serveur (ChaseState, ItemSecured, InventoryState, OfflinePending), passer de CoreGui et des copies aux écrans du PlayerGui, et suivre le téléphone (`LeftRailTouch`) et plusieurs joueurs (bulle et contour vus par le seul poursuivi). Cela revient au code actuel. Les 3 corrections de valeur ci-dessus suffisent.

---

## 3. Synthèse

| Prototype | Écarts prouvés | Non voulus | Le plus visible | Verdict |
| --- | --- | --- | --- | --- |
| gain_proto.luau | 8 | 1 (`CounterPop` : 1,82 s au lieu de 1,6) | tapis : apparitions autour du joueur au lieu d'un « +2 Speed/s » qui monte (voulu, a480 et Cantin 08/12, 11/12) | GARDER, plus une valeur à corriger |
| feel2_proto.luau | 41 | 7 (RUN! : courbe et inclinaison ; musique : montée et descente ; phrase ; écran hors ligne : cascade et balancement) + 1 ambigu (`Vignette.Edge`) | inclinaison de RUN! (environ 2,2 par seconde dans le proto, 0,83 en jeu) | GARDER ; CORRIGER 3 valeurs (F8, F10, F12) ; 2 questions à Clément (F6, F11) |

Prouvé : chaque ligne marquée Proto/Jeu a été lue des deux côtés. Supposé : section 1.4 et 2.4 (valeurs ou attributs posés dans Studio, non lus ici).


# Partie C — prototypes de Clément, effets dans le monde (audit lecture seule, 15/12, main e8c8ac82)

Légende : « prouvé » = lu dans les deux fichiers aux lignes citées ; « supposé » = non vérifiable sans Studio (contenu réel d'un modèle d'Assets).
Interrupteurs : X = allumé partout (PROD compris) si `true` ; XDev = DEV/TEST/LAB seulement.

---

## 1. vitre_creuse_prototype.luau (L-081) — la vitre se creuse à chaque coup

Vu par le joueur : à chaque coup sur une vitrine (souvent, toute la partie braquage) / Verdict : **CORRIGER LA VALEUR** (paillettes du coup), le reste GARDER.

Trace de validation : « Prototype v3 validé par Clément le 2026-11-08 » (proto:1) ; liaison L-081 (Liaison-Historique.md:51).

1. **Effets montrés** : (a) le creux en cuvette par `FragmentAsync`, éclats arrachés ; (b) au point d'impact : éclair, paillettes, petit nuage ; (c) prédiction locale au marqueur `Impact` (frappeur sans latence), écho ignoré ; (d) étoiles de fissure masquées.
2. **Code du jeu** : `src/client/Controllers/ShatterController.luau` — creux `carveSites` 1663-1706, `carveOnce` 1835-1925, éclats `chipPiece` 1728-1764 / `launchChips` 1791-1813, effets du coup `playHitFx` 2010-2039, `emitParticles` 1151-1212, `hitFlash` 1325-1341, prédiction `LocalHit` 2079-2099 et `onHit` 2361-2379. Réglages : `src/shared/Config/Shatter.luau` (Carve 46-117, Hit 191-216, Particles 221-266 ; diffusion 50). **Aucun interrupteur** : le creux est toujours actif (aucune clé Carve/Shatter dans Features.luau).
3. **Écarts prouvés**

(a) Creux : toutes les valeurs de forme sont recopiées à l'identique (R0, RGrow, 0,8, PerHit, RMax, DepthMin…Max, 0,9, Bowl, SitesPerArea, Min/MaxSites, anneau 10–24, marge 0,3, 0,93, ×0,45 / ×1,55, coins, `touchesFrame` 0,08, voisinage 1,7 r) — proto:18-25,152-182 = Shatter.luau:52-81, ShatterController:249-250,1680-1705. Écarts :

| valeur | proto | jeu | voulu ? source |
|---|---|---|---|
| éclats « de l'autre côté » (15 %) | partent vers l'intérieur à pleine vitesse, `-outward` (proto:208) | partent vers le frappeur à ×0,25 (« tombent au pied »), `chipPiece(..., soft)` (ShatterController:1806, 1731) | V0 d'Ironix, raison écrite (Shatter.luau:82-84 : le verre n'est pas percé) ; aucune trace de Clément |
| physique des éclats | vraie physique Roblox : non ancrés, `CanCollide` true, densité 0,6 / friction 0,4 / élasticité 0,3 (proto:201-206) ; heurtent persos et autres éclats | simulation ancrée : gravité 196,2, rebond 0,3, garde 0,55 de la vitesse au sol, rotation ×0,5 au rebond, se couchent à plat (ShatterController:785-856 ; Shatter.luau:153-165 ; SPIN_KEEP:255) ; ne touchent ni persos ni éclats | V0 d'Ironix (commit 0d915f0c : « simulation ancrée de la casse ») — adaptateur coût/plusieurs joueurs ; pas de trace de Clément |
| effacement | Tween 0,5 s, Quad Out par défaut (proto:224) | linéaire sur 0,5 s (ShatterController:866-868) | non documenté, minime |
| file de coups | illimitée (proto:282-286) | 4 au plus, au-delà fusionnés (Shatter.luau:98) | V0, adaptateur coût |
| version téléphone | aucune | appareil faible ou tactile sans clavier : 5–12 points, anneau 8–12, 40 éclats max (Shatter.luau:107-114) | V0, adaptateur téléphone (règle ligne 118 l'autorise) |
| retour à la vitre pleine | instantané (proto:470, `P.reset`) | fondu 0,4 s (Shatter.luau:105) | V0 |

(b) Effets du coup :

| valeur | proto | jeu | voulu ? source |
|---|---|---|---|
| paillettes, taille | 0,38 → 0 (proto:121) | 0,35 → 0 (Shatter.luau:223, ShatterController:1174) | **non** : V0 noté « Sparkle V0 », seul le nombre (24) vient du proto |
| paillettes, vitesse | 8–18 (proto:119) | 6–16 (Shatter.luau:226-227) | non |
| paillettes, durée | 0,35–0,75 (proto:120) | 0,35–0,8 (Shatter.luau:224-225) | non |
| paillettes, ouverture | 75° (proto:118) | 70° (Shatter.luau:228) | non |
| paillettes, couleur | dégradé blanc → (170,225,255) (proto:122) | uni (235,248,255) (Shatter.luau:230) | non |
| paillettes, LightEmission | 0,7 (proto:123) | 1 (Shatter.luau:231) | non |
| paillettes, gravité | −45 (proto:124) | −196,2 × 0,3 = −58,9 (Shatter.luau:229, ShatterController:1178) | non |
| paillettes, Drag | 2 (proto:125) | aucun (ShatterController:1172-1186) | non |
| paillettes, RotSpeed | ±360 (proto:127) | ±180 (ShatterController:1170) | non |
| paillettes, transparence | opaque toute la vie (défaut) | fondu de 0,6 à 1 (ShatterController:1181-1185) | non |
| paillettes, texture de secours | `sparkles_main.dds` si FX_GlassSparkle manque (proto:46) | rien n'est émis (ShatterController:1155-1160, `fxTexture` 334-349) | non (supposé sans effet : FX_GlassSparkle livré, MOD-011) |
| nuage, rotation | aucune (proto:130-141) | 0–360°, ±180°/s (ShatterController:1169-1170) | non, minime |
| nuage : taille 1→3,2, durée 0,3–0,5, vitesse 2–6, 50°, couleur, 0,45→1, LE 0,4 | — | identiques (Shatter.luau:247-256) | conforme |
| éclair : 4 / 10 / 0,18 s / (220,240,255) / +0,15 stud | — | identiques (Shatter.luau:196-199, ShatterController:2022) | conforme |
| petits cubes de verre | aucun | 5 par coup, 11 studs/s, 0,6 s (Shatter.luau:193, 209-210 ; ShatterController:2025-2034) | ajout V0 d'Ironix (DEV-016, d'avant L-081) |
| son `Glass_Hit` (hauteur selon PV) | aucun | oui (ShatterController:2038, Shatter.luau:41, 211-213) | ajout (DEV-051, d'avant L-081) |
| tremblement du frappeur | aucun | 0,1 s, 0,08 stud (ShatterController:2072, Shatter.luau:205-207) | ajout V0 |
| coups des autres | effets toujours (proto:450-462) | effets seulement à moins de 100 studs (ShatterController:2376-2378) ; WindowHit envoyé à 100 studs (Shatter.luau:50) | adaptateur coût |

(c) Prédiction : même règle (marqueur `Impact`, au plus tard 0,3 s, écho ignoré 1,5 s) — proto:357-412,445-457 = Shatter.luau:100, 215 ; conforme.
(d) Fissures : le proto masque les étoiles (proto:316-321). Le jeu affiche désormais les groupes `Cracks_FirstHit/75/50/25` de Clément (Shatter.luau:316-321, sous `WindowHPOnGlass` = false / Dev true, Features:3251-3253) — **voulu**, décision plus récente de Clément (L-889, 13/12).

4. Aucune décision de Clément ne couvre les écarts des paillettes ; ceux de la physique et des 15 % d'éclats sont des V0 d'Ironix datés du 08/11 (commit 0d915f0c), jamais revus par Clément.
5. **Verdict** : creux GARDER (recopié valeur par valeur). Paillettes du coup **CORRIGER LA VALEUR** (10 écarts ; adaptateur : clés `Hit.Sparkle` à part, car `Particles.Sparkle` sert aussi à la casse, ShatterController:2128-2129). Physique ancrée et éclats « soft » : **À DEMANDER À CLÉMENT** (ressenti à vérifier en Play par lui ; la vraie physique coûte en réseau/CPU avec 150 éclats et 6 joueurs — obstacle réel à une copie conforme).

---

## 2. cash_flash_demo.luau (L-299) — le « jus » d'une plaque d'argent

Vu par le joueur : à chaque plaque d'argent vidée dans sa boutique (souvent) / Verdict : **GARDER** (écarts presque tous voulus et datés) ; 1 point À DEMANDER.

Trace : « Version du 2026-11-23 après le choix de Clément » (demo:13) ; L-299 (Liaison-Code-Visuel.md:754). Le demo est un aperçu en Edit de ce que le jeu faisait déjà (plaque, billets « comme VfxController », demo:7-8) plus le voile.

1. **Effets** : (a) voile vert UI_CashFlash qui se renforce le long de la tournée ; (b) son Cash_Pad ; (c) compteur qui grossit puis défile ; (d) 8 billets/pièces qui jaillissent puis volent au compteur ; (e) plaque qui s'enfonce, gerbe, Glow ; (f) « +$X ».
2. **Code** : `src/client/Controllers/GainController.luau` 1777-1990 (voile 1860-1888, pop 1893-1925, son 1930-1990), `src/shared/Config/CashFlash.luau` ; billets `src/client/Controllers/VfxController.luau` 525-535, 589-660, 706-768, `src/shared/Config/Vfx.luau` 41-78 ; plaque `src/client/Controllers/DisplayController.luau` 321-395, `Vfx.CollectPad` (Vfx.luau:80-96). Interrupteurs : `CashFlash.Enabled` = true (CashFlash.luau:30, pas dans Features) ; `PadPredict` true (Features:646) ; `CashPadPitchRamp` false / Dev true (Features:2550-2551) ; `CollectCashFlyOff` false / Dev true (Features:2986-2988).
3. **Écarts prouvés**

| valeur | demo | jeu | voulu ? source |
|---|---|---|---|
| voile : 0,45, rang/7, 0,06 Quad Out, tenue 0,18, retour 0,45 Quad In, extinction +0,05 | demo:206-225 | CashFlash.luau:42-48, GainController:1780-1781,1871-1887 | conforme |
| moment du son | à l'arrivée du 1er billet (demo:369-371) | au contact de la plaque (CashFlash.luau:67) | voulu : Cantin 24/11 (a422), repris par Clément L-365 (25/11, ligne 816 : « Déjà fait par a422 ») |
| début du son | du début du fichier | à 0,12 s (CashFlash.luau:72) | voulu : Clément L-365 point 1 (25/11) |
| hauteur du son | 1 ± 3 % (demo:370) | idem en PROD ; en DEV +6 %/plaque, 8 crans, jitter 0 (CashFlash.luau:86-91) | voulu : Clément L-794 (12/12), remplace « pas de note qui monte » du demo:13 ; éteint en PROD tant que Clément n'a pas testé |
| défilement du compteur | 0,3 s, linéaire (demo:260-268) | 0,2 s, Quad Out (CashFlash.luau:56, GainController:1782) | durée voulue (Clément L-365 point 3) ; courbe Quad Out : V0 non tracé |
| billets : nombre | 8 fixes (demo:369) | 5 + 1 par puissance de 10 au-delà de 10 $ (7 pour 1 K–10 K), 12 max (Vfx.luau:46-49, VfxController:525-535) | voulu : Clément « 5 à 12 selon le montant » (Vfx.luau:46) |
| billets : trajet | jaillit 0,2 s, attente 0,04 × i, vol 0,4–0,5 s Quad In (demo:289-319) | fontaine : 0,08 s, flotte 0,04 s en dérivant 0,3–0,5, vol 0,22 ± 0,02 s (Vfx.luau:68-77) | voulu : Clément L-365 point 2 (25/11, valeurs exactes) |
| plaque | s'enfonce 0,06 Quad Out, remonte 0,25 Back Out, Glow allumé 0,15 s (demo:352-364) | + flash blanc 0,05 / 0,3 s, Glow en fondu, élargie ×1,08 (Vfx.luau:88-95, DisplayController:321-395) | **non tracé** : a401, V0 « fiche vidéo de Cantin » (Vfx.luau:79-82), posé après le demo (commits 842fd39e/daeae32c du 23/11 au soir) |
| « +$X » | sur la plaque, aperçu seulement (demo:15) | au-dessus du joueur ; retiré en DEV seulement (CollectCashFlyOff, L-816 Clément 12/12) | voulu ; en PROD le gros « +$X » que Clément veut retirer reste (règle C2) |

4. Décisions plus récentes qui gagnent : a422 (Cantin 24/11), L-365 (Clément 25/11), L-794 et L-816 (Clément 12/12).
5. **Verdict GARDER**. À DEMANDER À CLÉMENT : le flash blanc et l'élargissement de la plaque (a401) qu'il n'a jamais validés, et la courbe Quad Out du compteur. Une copie conforme ferait revenir des réglages qu'il a lui-même changés depuis : ne pas la faire.

---

## 3. collect_motion_proto.luau (L-303/L-304) — mouvement des objets exposés

Vu par le joueur : permanent dans toutes les boutiques (flottement) ; tour + sauts à chaque plaque vidée / Verdict : **GARDER**.

Trace : « validé par Clément (« les mouvements très cool ») » (proto:2-3).

1. **Effets** : flottement ±0,3 stud, 2,6 s, décalé de 0,7 rad par place, 0,6 stud au-dessus du présentoir ; à l'encaissement, un tour en 0,7 s Quad Out et 2 sauts (0,9 puis ×0,45) ; la plaque s'enfonce 0,15 s.
2. **Code** : `ItemIdleController.FloatMotion` (ItemIdleController.luau:236-252, appliqué 440-480), `src/shared/Config/DisplayMotion.luau` ; `DisplayMotion.Enabled` = true (DisplayMotion.luau:15, pas dans Features).
3. **Écarts prouvés**

| valeur | proto | jeu | voulu ? source |
|---|---|---|---|
| 0,6 / 0,3 / 2,6 / 0,7 / 0,7 / 2 / 0,9 / 0,45, formules (sinus, Quad Out, parabole par saut) | proto:24-30, 77-87 | DisplayMotion.luau:21-34, ItemIdleController:241-250 | identiques (le code cite le proto) |
| enfoncement de la plaque | sec, 0,1 stud pendant 0,15 s (proto:89) | animé : 0,06 s Quad Out + élargi ×1,08, remontée 0,25 s Back Out, flash blanc (Vfx.luau:88-95) | non tracé (a401, V0 Cantin), même point qu'en 2 |
| distance | partout | animé jusqu'à 120 studs ; au-delà de 30 studs, replacé toutes les FarInterval s ; hors écran figé (DisplayMotion.luau:40, ItemIdle.luau:28-34) | adaptateur coût/téléphone |

4. BB_Item posé à +0,8 stud du haut de l'objet : Clément L-354 (24/11), hors proto.
5. **GARDER** (fidèle). Seul point : l'enfoncement de la plaque, à demander à Clément avec celui du point 2.

---

## 4. collect_text_preview.luau — texte au-dessus des CollectPad

Vu par le joueur : permanent, au-dessus de chaque plaque de sa boutique / Verdict : **GARDER** (conforme par nature).

Trace : aperçu du 12/11 ; `collect_text_build.luau` (même jour) dit « validé par Clément le 2026-11-12 » et construit le vrai `AmountGui` (BillboardGui 5,2 × 2,7, +2 studs, MaxDistance 70, CollectLabel, Amount, OfflineLabel) — Clément le pose lui-même dans Assets.
- Le code n'écrit que `AmountGui.Amount` (Format.money, ex. « $1.6M ») et `AmountGui.Enabled` (≥ 1 $) : DisplayService.luau:27-46, 380-381, 1997-2035 ; avec `PadClientText` = true (Features:265), c'est PadTextController (client, rayon 150 studs, PerfClient.luau:41). `CollectLabel` n'est jamais touché : conforme.
- **Attribut/élément ignoré** : `OfflineLabel` (« (Offline cash: $X) ») reste toujours caché : le code n'y écrit rien (DisplayService.luau:31-34, Contract/Models.luau:203-204), car les gains hors ligne sont versés par UI_Offline, pas par les plaques. Le build le laisse au choix du code (« s'il le veut ») : pas un écart, mais la ligne montrée dans l'aperçu n'existe pas en jeu. À signaler à Clément, sans urgence.

---

## 5. contours_preview.luau (L-305) — contours « façon BD »

Vu par le joueur : permanent, sur tout ce qui est interactif / Verdict : **GARDER** (conforme par nature).

Trace : « validé par Clément le 2026-11-23 » (proto:1).
- Le proto clone FX_Outline / FX_OutlineFocus tels quels, tous en même temps, sur hub (zones sauf classement, stands, vendeurs), portes et tapis des boutiques, objets exposés, Window des magasins, colis (proto:31-103).
- Jeu : `src/client/Controllers/OutlineController.luau` (en-tête 1-61) copie les 5 propriétés d'aspect des deux modèles de Clément (Outlines.luau:10-12, secours 83-98) ; même liste d'éléments (OutlineController:26-37). Interrupteurs : `BdOutlines` true, `BdOutlinesHub` true, `BdOutlinesRarest` true, `OutlineDecorFix` true (Features:552-568, 2658).
- Différences de comportement, toutes voulues : seulement les 60 plus proches à 60 studs (Outlines.luau:51-52, règle de L-305 point 4 validée par Clément) ; contours « toujours » du hub et de sa boutique (L-369, Clément 25/11) ; blanc sur l'élément dont l'invite est affichée (L-305) ; jamais sur le décor (L-812). Aucun écart d'aspect prouvé.

---

## 6. tapis_gold_proto.luau (Gold v3, L-459 / L-460) — effets de course du tapis Gold

Vu par le joueur : souvent (tapis Gold, palier du milieu de l'amélioration du tapis, en courant) / Verdict : **CORRIGER** (coder la lecture des attributs, L-460 point 2) ; PulseOnStep : À DEMANDER.

Trace : proto du chef VFX du 26/11 ; « `PLOT_Treadmill_Gold` = le Gold v3 validé par Clément (v1408), refait en pièces avec ses effets » (Liaison-Code-Visuel.md:908, L-459). Que les attributs du proto soient bien sur le modèle d'Assets : **supposé** (non vérifiable sans Studio).

1. **Effets** : couronne de rayons qui tourne, ruban de lumière, halo (plus fort en course), étincelles du linteau (permanents, natifs) ; **à chaque gain** : éclat à plat sous les pieds (`StepGlint`) et pièce d'or qui saute (`RunStep`), `StepEmit` = 1 ; gerbe `RunBurst` en course seulement (`RunOnly`) ; néon `GoldGlow` qui pulse à chaque gain (`PulseOnStep`, `PulseTint` 0,45, `PulseTime` 0,15 Quad Out).
2. **Code** : `src/client/Controllers/TreadmillFxController.luau` `gold()` 270-280 (RunBurst par son nom, Halo1-4, WingLight, GoldGlow) ; `Config/TreadmillFX.luau` Gold 41-46. **Aucun fichier de `src/` ne lit `RunOnly`, `RunRate`, `StepEmit`, `PulseOnStep`, `PulseTint`, `PulseTime`** (grep). L-460 (Liaison:909) demande `RunOnly`, `RunRate`, `StepEmit`, `RunBrightness`, `SpinY` : statut « À faire ». `PulseOnStep/Tint/Time` n'apparaissent dans aucune ligne de la liaison.
3. **Écarts prouvés**

| valeur | proto | jeu | voulu ? source |
|---|---|---|---|
| éclat + pièce à chaque gain | `Emit(1)` à chaque gain (proto:157, 164 ; Rate 0) | jamais émis : invisibles en jeu | **non** (L-460 à faire) |
| néon GoldGlow | flash vers le blanc de 0,45 à chaque gain, retour 0,15 s Quad Out (proto:211-213) | pulsation sinus permanente en course : 0,3 × (0,5 + 0,5 sin 3t), période 2,1 s (TreadmillFxController:277-279, 128-130 ; TreadmillFX.luau:44-45) | non : V0 d'avant le v3 |
| halo ArchHalo en course | Rate 0,5 (`RunRate`, proto:115) | reste à 0,4 | non (minime) |
| RunBurst | `RunOnly`, Rate 3,5 (proto:178-179) | allumé en course par son nom (TreadmillFxController:272) ; Rate lu du modèle | conforme |

4. Pas de décision contraire ; L-460 est la demande en attente.
5. **CORRIGER** : coder L-460 point 2 (lecture générique `StepEmit`/`RunOnly`/`RunRate`, interrupteur neuf), ce qui sert aussi aux autres tapis. `PulseOnStep` : demander à Clément s'il le veut (absent de la liaison) avant de le coder. Pas de copie conforme possible : le proto est une scène de comparaison en Edit, ses seuls « comportements » sont ces attributs.

---

## 7. fx_afk_escape_proto.luau — FX_AfkZzz et FX_Escape_v3

Vu par le joueur : Zzz rare (joueur AFK 2 min) ; Escape à chaque objet ramené en zone safe (souvent) / Verdict : Zzz **non reproduit** ; Escape v3 **À DEMANDER À CLÉMENT**.

Trace : prototypes du chef VFX (27/11), rangés dans `ServerStorage/_PROTO_VFX_2026-11-27` (journal-studio:173), « passera dans Assets/FX après le oui de Clément sur l'aperçu » (L-439, Liaison:888). Aucune trace de ce oui.

**FX_AfkZzz** : non reproduit. Aucune occurrence d'`AfkZzz`, `Snore` ni `AfkSleep` dans `src/` (seule mention : un commentaire de Config/Boosts.luau:88). L-439 « À faire » ; `Sleep` livrée (L-526, 28/11), T-380 attend « le code et l'effet rangé dans Assets/FX » (Liaison:613). Rien à comparer.

**FX_Escape_v3** (Escape v2 + 2 canons à confettis, `Duration` 2,6, `RarityColor` sur Stars, Rays et ConfettiRarity, proto:96-150) : le jeu joue `FX_Escape` (Vfx.luau:99, VfxController.Escape 399-407) avec `Confetti` et `Stars` sautés quand les feux d'artifice du monde sont allumés (`SecuredFireworks` true, Features:667 ; SecuredCard.luau:68 ; UiFeelController:969-975). Écarts prouvés si v3 était posé tel quel : (1) `VfxController.burst` ne teint aucun émetteur `RarityColor` (aucune occurrence dans VfxController) → étoiles, rayons et confettis resteraient à leur couleur posée ; (2) les noms `ConfettiRarity`/`ConfettiParty` ne sont pas dans la liste de saut → les canons tireraient en plus des feux d'artifice (L-371, Clément 25/11) ; (3) `Duration` de l'effet non lue par `burst` (non vérifié en détail).
Verdict : demander à Clément s'il veut v3, compte tenu des feux d'artifice du monde qu'il a validés le 25/11 ; s'il dit oui : adaptateur = teinte `RarityColor` (Config/Rarities) dans `burst`, et liste de saut à revoir.

---

## 8. fortune_vault_casse.luau (OBJ-019 v3, L-796) — préparation du modèle

Vu par le joueur : rare (événement Fortune Vault) / Verdict : **GARDER** (conforme par nature : le code lit tout ce que le script pose).

Posé dans le DEV v2403 le 13/12 (journal-studio:863). Attributs posés (proto:251, 278-281) et lecteurs :
- `UseDir` (Model WindowFractured) : ShatterController:262 ; `Dir` : 263, 974-995 ; `Lift` : 264, 1014 ; `Wave` : 265, 2279-2330 ; `BrokenTransparency` : 266, 939-972 ; dossier `BreaksAway` caché par le serveur : FortuneTowerService.luau:116, 574-615. Au plus 40 morceaux (Shatter.luau:340).
- Vitesses, gravité, rotation et effacement sont des V0 du code (Shatter.luau:330-346), le script n'en donne pas : rien à comparer.
- Interrupteurs : `FortuneVaultBreak` false / Dev true (Features:3399-3401) → en PROD, la Vault ne se casse pas (porte cachée seulement).
- Aucun attribut ignoré.

---

## Prouvé / supposé

- Prouvé : toutes les lignes des tableaux (valeurs lues des deux côtés) ; absence de lecteurs pour `StepEmit`, `RunOnly`, `RunRate`, `PulseOnStep`, `AfkZzz`, `Snore`, et pour `RarityColor` dans VfxController (grep sur `src/`).
- Supposé : présence des attributs du tapis Gold sur le modèle d'Assets ; contenu actuel de FX_Escape (v2) dans Assets ; ressenti des écarts de physique des éclats (à jouer par Clément).


# Partie B — prototypes de l'ouverture des colis et de l'antivol (audit en lecture seule, 15/12)

Méthode : lecture des prototypes `tools/clement/*.luau` et du code `src/` (commit e8c8ac82), liaison, historique de la liaison, skill `sas-ouverture` et `git log`. Pas de Studio ni de Play : ce qui dépend d'un asset (`FX_ShelfReveal`, `BB_ShelfOpen`, `FX_AntiTheft/Tag` tel qu'il est rangé dans chaque place) n'a pas été mesuré et reste « supposé ».

Remarque générale : la v22b (L-912, validée le 15/12) **n'a encore aucun interrupteur** dans `Features.luau` (grep « v22 » : seule la ligne 3657, Daily v22). Elle ne masque donc rien aujourd'hui. Si elle est copiée comme prévu, elle remplacera Reveal/Unbox et Reveal/Chest (cinématique de l'ouvreur), mais pas ShelfOpenController (rayons d'événement), ni l'antivol, ni les mutations sur les objets posés.

---

## 1. antitheft_proto.luau — chaînes en X et cadenas autour de l'objet posé (13/11)

**Vu par le joueur : aujourd'hui nulle part (masqué par le badge L-546) / Verdict : GARDER (remplacé)**

1. **Ce qu'il montre** : deux boucles de chaîne croisées en X sur la face avant, qui font le tour de l'objet, et un cadenas qui pend au croisement (proto:57-105). Aucune animation de fin dans le prototype. Visible sur chaque objet posé sous antivol (souvent), mais seulement si le badge est coupé.
2. **Code du jeu** : `src/client/Controllers/Unbox/AntiTheftChains.luau:332-404` (Wrap, chaînes), appelé par `UnboxController.luau:318` (Release) et `:619` (Step). Pour la chaîne, aucun interrupteur propre. Elle est **masquée** dès que `AntiTheftTag` (true en PROD, `Features.luau:1411`) ou `AntiTheftTagDev` (true, :1413) est allumé et que `FX_AntiTheft/Tag` est dans le kit (`AntiTheftChains.luau:120-131`, `:333-336`). La v22b n'y touche pas.
3. **Écarts prouvés** :

| valeur | proto | jeu | voulu ? source |
|---|---|---|---|
| boîte de l'objet | `item:GetBoundingBox()` (toutes les pièces, invisibles comprises) proto:59 | pièces visibles seulement, dans le repère du pivot `AntiTheftChains.luau:158-193, 348` | voulu (en-tête du module :14-15, pour exclure le halo et le Root) |
| animation de fin | aucune dans le proto | cadenas qui saute de 0,3 × k en 0,12 s, puis fondu en 0,25 s (:48-50, :555-580) | voulu : L-127, demande de Clément du 13/11 (commentaire :47) |
| formules (k × 1,1, marge, coins 0,35, ≥ 8 maillons pairs, cadenas à 0,6 maillon) | proto:61-101 | :353-394 | identiques |

4. **Décision plus récente** : L-546, Clément le 28/11 : « je n'aime pas les chaînes autour », puis « Antivol c'est top » sur le badge (liaison:997).
5. **Verdict** : GARDER. Le prototype n'est plus celui que Clément veut voir, et la reprise est conforme. Il a été livré et cité dans L-127 (Liaison-Historique:86) ; aucune trace d'un « validé » explicite sur les chaînes elles-mêmes. Le code de repli peut rester tant que `Link` et `Padlock` sont dans le kit.

---

## 2. antivol_tag_proto.luau — badge de magasin clipsé sur l'objet posé (28/11)

**Vu par le joueur : souvent (chaque objet posé sous antivol, toutes les boutiques) / Verdict : CORRIGER (une valeur de pose) ; animation de fin À DEMANDER À CLÉMENT**

1. **Ce qu'il montre** : le badge `Tag` (Rim, Body, Ridge, Dome, voyant rouge `Light` avec PointLight `Glow`, Pin) posé de travers en haut à droite de la face avant, collé à la surface par un rayon (proto:129-159). Les attributs de clignotement (`BlinkPeriod` 1, `BlinkFastPeriod` 0,33) sont posés mais **pas joués** dans le proto (proto:95-96). Il n'y a pas non plus d'animation de fin.
2. **Code du jeu** : `AntiTheftChains.luau:259-330` (wrapTag), `:426-432` (clignotement), `:467-503` (fin). Interrupteurs `AntiTheftTag` = true (PROD), `AntiTheftTagDev` = true (`Features.luau:1411-1413`). Pas touché par la v22b.
3. **Écarts prouvés** :

| valeur | proto | jeu | voulu ? source |
|---|---|---|---|
| **collage du dos du badge à l'objet** | le rayon touche l'objet, parce que le proto passe toutes ses pièces en `CanQuery = true` (« pour le rayon de pose du prototype seulement », proto:188), puis `z` = point touché (proto:145-153) | les pièces d'un FloorItem sont en `CanQuery = false` côté serveur (`UnboxService.luau:786-792`, appliqué à :931-933) et rien côté client ne le rallume (aucun `CanQuery = true` dans `src/client`). Le rayon d'`AntiTheftChains.luau:286-298` ne touche donc **jamais** rien, et le badge est toujours posé sur la face avant de la boîte (`z = -hz`, :277) | **non voulu**. Sur un objet dont la face avant n'est pas plate (statue, bouteille, objet en biais), le badge flotte devant l'objet au lieu d'y être clipsé |
| filtre du rayon | `{ item }` (proto:143) | pièces visibles seulement (:281-285) | voulu (n'exclut que le halo et le Root), mais sans effet tant que le point ci-dessus n'est pas corrigé |
| d, échelle, OffsetX 0,3, OffsetY 0,25, bornage au bord, Tilt 14°, signe du Tilt | proto:131-139, 156 | :268-276, 302 (valeurs de repli :59-69 = celles du proto) | conformes ; signe tiré de l'ItemUid au lieu d'être fixé à la main : adaptation nécessaire |
| clignotement | non joué (attributs seuls) | période 1 s, 0,33 s dans les 3 dernières secondes, allumé en continu dans la dernière ; voyant éteint = transparence 0,75 et Glow coupée (:70-72, :411-432) | dernière seconde et 0,75 : V0 du code. T-633 demande à Clément de juger « la lumière éteinte » (liaison:478) |
| fin (0,65 s) | absente | écrasement à 0,85 en 0,08 s, saut de 0,5 × diamètre avec demi-tour en 0,25 s, fondu en 0,32 s (:74-78) | la durée de 0,65 s et l'ordre viennent du paquet du chef 3D (liaison L-546:997, point 4) ; le découpage et la hauteur sont des V0 du code (« À juger : […] la hauteur du saut », T-633) |
| « bip » et éclat | `FxPoint` posé, rien dedans (proto:79-82) | joue les Sound et ParticleEmitter de `Body/FxPoint` s'il y en a (:435-451) | pas encore livrés (T-633) |

4. **Validation** : « Antivol c'est top » (Clément, 28/11), sur des captures **figées** en Edit (journal-studio:310 ; liaison:997). Le clignotement et la fin n'ont jamais été vus par Clément dans le prototype : T-633 est toujours ouvert.
5. **Verdict** :
   - **Pose : CORRIGER.** Pour que le badge colle vraiment, le rayon doit toucher l'objet. Deux pistes : poser la copie locale sur un double ou faire le calcul à la main sur les pièces, ou passer `CanQuery` à true en local avant la pose puis le remettre.
   - **Clignotement et fin : À DEMANDER À CLÉMENT** (T-633).
   - Une copie conforme de la pose n'apporte rien de plus : le code reprend déjà les formules du proto.

---

## 3. open_counter_antitheft_preview.luau — ouverture v6 sur le rayon, puis antivol en base (12/11)

**Vu par le joueur : rare (rayons d'événement : camion, fourgon blindé, Fortune Tower) / Verdict : GARDER, deux petites valeurs À DEMANDER**

0. **Où ce prototype vit encore** :
   - `StoreHeistService.luau:4304-4308` : un rayon de magasin PNJ normal joue `startReveal`, c'est-à-dire la cinématique Reveal/Unbox, ou Reveal/Chest en DEV (`singleBoxReveal` = `not store.Event`, :3394-3396).
   - `startOpening` (:3285-3341), qui pose les attributs lus par ShelfOpenController, n'est joué que sur les rayons d'événement (`AddEventShelf` : ArmoredVanService, FortuneTowerService). Ce prototype n'est donc vu que là.
   - L'antivol en base (étape 5) passe par le `BB_AntiTheft` de Clément, livré après le proto.
   - Validé : commit 1ea16578 « ouverture sur le rayon et antivol validés et livrés (L-112) ».
1. **Ce qu'il montre** :
   - (a) les rabats en 0,35 s ;
   - (b) la lumière blanche ;
   - (c) « ×N LUCK » vert avec le trèfle, ×1,03 par tic, le colis qui grossit et tremble ;
   - (d) l'éclatement, l'objet qui sort blanc puis à ses couleurs, `BB_Item` ;
   - (e) en base, le minuteur avec cadenas, puis « UNLOCKED! » où le cadenas s'envole.
2. **Code du jeu** :
   - `ShelfOpenController.luau` (en-tête :1-26) ;
   - `ShelfOpen/Logic.luau:18-53` ;
   - `Config/ShelfOpen.luau:57-63` ;
   - `UnboxController.luau:294-322` (étape e).
   - Aucun interrupteur (l'ancien `Features.ShelfOpen` a été retiré). Les paliers passent par `LuckTiers` (true).
3. **Écarts prouvés** :

| valeur | proto | jeu | voulu ? source |
|---|---|---|---|
| rythme des tics | un tic toutes les 0,1 s, constant (proto:249-256) | montée en 2 s au plus, tics de plus en plus serrés (`ShelfOpenState.luau:85-110`, `RiseMax` = 2 `Config/ShelfOpen.luau:63`) | voulu : L-118 point 4, Clément (« 2 s au plus, avec une accélération ») |
| attente avant la chance | 0,35 + 0,3 s (proto:228, 242) | `FlapsTime` 0,6 s (`Config/ShelfOpen.luau:57`) | V0 du code, écart de 0,05 s |
| croissance du colis | k = (chance − 1) / (chance finale − 1) : atteint toujours ×1,6 en fin de montée (proto:261-263) | k = log(chance) / log(chance max de la table) : une petite chance grossit à peine (`Logic.luau:186-198`) | V0 du code (commentaire :184-185). **Plus récent** : `sas-ouverture` SKILL:20 et :52 (15/12) : « la caisse grossit peu, au plus ≈ +25 % ». Les deux dépassent : le proto fait +60 %, le jeu jusqu'à +60 % × 1,04 |
| tremblement du colis | ±0,02 × k stud à 53 et 47 rad/s (proto:264) | absent : `setBoxScale` repose le pivot exact (`ShelfOpenController.luau:366-375`) | non trouvé ; petit |
| colis sans `FlapL`/`FlapR` | deux faux rabats taillés dans `Slab` (proto:193-206) | tout le `Lid` bascule autour de son bord arrière (`ShelfOpenController.luau:341-352`) | concorde avec la règle la plus récente : « couvercle […] comme un vrai coffre, charnière arrière » (`sas-ouverture` SKILL:52, 15/12) |
| sortie de l'objet | 0,2 → 1,15 (Back Out) en 0,35 s, puis **saut** à 1 (proto:291-297) | 0,2 → 1 (Back Out) (`ShelfOpenController.luau:845-847`, `Logic.luau:37-38`) | probable défaut du proto ; le jeu est plus propre |
| voile de l'objet après la sortie | remplissage qui passe du blanc à la couleur de rareté, transparence 0,82, et **reste** (proto:298) | le blanc s'efface jusqu'à 1 en 0,2 s, linéaire, puis est retiré (`ShelfOpenController.luau:857-864`) | non trouvé ; le halo de rareté vient d'un autre système |
| effets de l'éclatement | émetteurs écrits dans le proto (proto:144-172) | asset `FX_ShelfReveal` de Clément (`ShelfOpenController.luau:20-22`) | voulu (asset de Clément) ; non mesuré sans Studio |
| cadenas à « UNLOCKED! » | grossit à 1,4, monte de 34 px, tourne de 35° et s'efface en 0,45 s ; texte en rebond 1,35 (proto:323-326) | `LockIcon.Visible = false` d'un coup, sans rebond du texte (`UnboxController.luau:309-313`) | voulu : L-202 point 3, Clément le 15/11 (« cacher LockIcon quand tu écris UNLOCKED! ») |
| distance d'affichage du minuteur | `MaxDistance` 10, comptée depuis la caméra (proto:131) | 40 studs comptés depuis le personnage (`Config/Unbox.luau:85`, `UnboxController.luau:284-291`) | voulu : a178, Cantin le 15/11 |
| conformes | rabats 115° en 0,35 s, InnerGlow 0 → 3 en 0,25 s, Row 1,12 → 1, trèfle ±10°, Flash 9 → 0 en 0,7 s, Shaft après 0,55 s effacé en 0,6 s, voile 0,62 → 1 en 0,55 s à partir d'Épique, BB_Item à 1,6 stud, ×1,03 par tic | proto:181, 229, 241, 256-259, 152-170 | `Logic.luau:20-53`, `Config/ShelfOpen.luau:58, 118` | — |

5. **Verdict** : GARDER. Ce chemin est rare et les grands écarts sont voulus (L-118, L-202, a178). Deux points à poser à Clément :
   - la croissance, à ramener à +25 % comme la v22b ?
   - le tremblement, à remettre ?

   Une copie conforme n'a pas de sens : le proto ne fait qu'une ouverture locale en Edit, alors que le jeu doit la montrer à tous les joueurs d'après les attributs du serveur.

---

## 4. mutations_proto.luau — les 7 mutations sur les objets (13/11)

**Vu par le joueur : souvent (tout objet muté : exposé, posé, sorti, porté, révélé) / Verdict : GARDER**

1. **Ce qu'il montre** : `FX_Mutation_<Id>` sur un objet : couleurs (Shade, Saturate), matière, particules, lumière, doubles et coques (Ghosts), arc-en-ciel, et les mouvements Rainbow, Pulse et Glitch (proto:115-350).
2. **Code du jeu** : `src/client/Controllers/MutationFxController.luau`. Aucun interrupteur pour l'effet lui-même. `MutationTextureTint` = true (`Features.luau:372`) ajoute la teinte des textures. La v22b n'y touche pas : elle montre la mutation Gold dans sa scène, sur sa propre copie.
3. **Écarts prouvés** :

| valeur | proto | jeu | voulu ? source |
|---|---|---|---|
| Rainbow : HSV(t/période, 0,85, 1) × ombre, 30 images/s | proto:288-300 | :1255-1264, `Config/MutationFx.luau:19` | conforme |
| Pulse : 0,875 + 0,125 × onde ; doubles −0,08 × onde ; lumière × (1 + 0,3 × onde) | proto:306-321 | :1267-1282 | conforme |
| Glitch : tremblement toutes les 0,05 s, saut de 0,12 s, prochain saut à période × (0,5 + aléa), saut = GlitchJump × plus grand côté (× 0,4 en Y), premier saut ≤ 1,5 s | proto:326-336, 268 | :114-115, 1288-1301, 1185 | conforme |
| clignotement des doubles en ForceField pendant un saut | retiré au hasard à **chaque image** (proto:341-347) | retiré au hasard toutes les 0,05 s seulement (:1288-1296) | non trouvé ; différence d'aspect très faible |
| Saturate, Shade, arc (échelle max(H, 0,7 × L) / FitHeight, posé à −0,3 H et L/2 + 0,15 × échelle), portée de la lumière × k | proto:181-196, 238-249, 229 | :1048-1067, 1133-1138, 1116 | conforme |
| boîte de l'objet (k, taille de MutationFX) | `GetBoundingBox` (pièces invisibles comprises) proto:119 | pièces visibles (:975-981) | voulu (en-tête :36-37) |
| échelle des doubles | `ScaleTo(Scale)`, absolue (proto:160) | `ScaleTo(GetScale() × Scale)` (:1016-1017) | adaptation nécessaire : les objets de taille Big ou Huge sont déjà mis à l'échelle |
| saut du Glitch | tout le modèle bouge (proto:338-339) | seules les pièces visibles ancrées bougent ; sur un objet porté ou animé, une copie décalée prend sa place | voulu : L-131 f, Clément (« le saut reste ») ; en-tête :32-35 |
| distance | toujours joué | au-delà de 80 studs, particules, lumière, doubles et arc sont retirés ; hors de l'écran, rien n'est animé (`Config/MutationFx.luau:16`, en-tête :38-40, :43-45) | V0 de performance (a139, téléphone) ; « à faire valider par Clément » (`Config/MutationFx.luau:7`) |
| teinte des textures | absente | `TextureMode = "Tint"` (:139-159, 987) | voulu : L-512, Clément le 28/11 (« l'effet diamant, tout est bleu ») |

4. Le proto a été livré comme « modèle au code d'Ironix » (proto:1-3 ; L-127, Liaison-Historique:86). Aucune décision plus récente ne contredit ce qui est repris.
5. **Verdict** : GARDER. Ce n'est pas un recodage infidèle : les fonctions `apply()` et `update()` sont reprises formule par formule, et tous les écarts sont des adaptations nécessaires au jeu (plusieurs joueurs, objets portés, téléphone), tous écrits dans l'en-tête. Seul reste à faire valider par Clément le seuil de 80 studs.

---

## 5. colis_creuse_prototype.luau — le colis creusé à chaque coup, puis cassé comme la vitre (29/11)

**Vu par le joueur : nulle part / Verdict : GARDER l'absence (remplacé par la v22b)**

1. **Ce qu'il montre** :
   - à chaque coup, `GeometryService:FragmentAsync` creuse la face frappée : creux de 0,24 à 0,68 stud, éclats avec gravité 140 et rebond 0,35, poussière ;
   - au dernier coup, `BOX_<Rareté>_Fractured` (`Shard_NN`, 14 morceaux, 8 en version légère) remplace la caisse ; flash Neon de 0,07 s, arrêt sur image de 0,08 s, morceaux qui partent, paillettes (proto:19-41).
2. **Code du jeu** :
   - **Reproduit nulle part.** `FragmentAsync` n'apparaît que pour la vitre (`ShatterController.luau`, `GlassThrow/Hole.luau`, `ShopGlass.luau`).
   - Aucun `BOX_*_Fractured` ni `BoxFractured` dans `src/` ni dans `Contract/Models.luau`.
   - Aucun interrupteur.
3. Pas d'écart à mesurer.
4. **Décisions** :
   - L-555 (Clément, 29/11 : « je veux exactement la même chose, mais pour l'ouverture des boîtes ») est resté au statut « Pour info, modèles à venir » (liaison:1006). Les modèles `BoxFractured` n'ont jamais été annoncés au contrat.
   - Le proto se dit lui-même « référence pour Cantin, pas du code du jeu » (proto:2). Aucune trace de validation de Clément.
   - Plus récent :
     - la v5 (validée le 10/12) et la v22b (validée le 15/12) ont une autre caisse : « s'ouvre en vrai coffre, est creuse [modèle évidé, BOX-001], puis s'en va » (`sas-ouverture` SKILL:20, :52, :66) ;
     - « fumée et éclats du bois au démarrage des fragments » (SKILL:62) : la v22b porte ses propres fragments.
5. **Verdict** : ne pas porter ce prototype. La v22b fait foi. Si Clément veut encore le creux à chaque coup, c'est une question nouvelle à lui poser, mais rien ne l'indique depuis le 29/11.

---

## 6. luck_tiers_apercu.luau — paliers de chance `Assets/UI/LuckTiers` et compteur qui monte (27/11)

**Vu par le joueur : souvent (chaque ouverture avec chance > ×1 : `BB_UnboxOdds` sur les rayons, `BB_ShelfOpen` sur les rayons d'événement) / Verdict : GARDER, sauf les mouvements Shine et Pulse et le format À DEMANDER À CLÉMENT**

1. **Ce qu'il montre** : le palier choisi selon `MinLuck`, avec couleur, dégradé, contour, `TextScale`, `IconScale`, Halo et Rays ; le rebond `Pop` et l'éclat `FX_LuckTier_<BurstLevel>` à chaque palier franchi ; les mouvements Shine, Pulse et Spin ; une montée à ×1,03 par tic. Le proto se présente lui-même comme « une maquette du code de Cantin, pas le code du jeu » (proto:2-3) ; la spécification est le texte de L-442 (liaison:891).
2. **Code du jeu** :
   - `src/shared/LuckTiers.luau` (format, choix du palier) ;
   - `src/client/Controllers/ShelfOpen/LuckTierStyle.luau` (style) ;
   - appelé par `ShelfOpenController.luau:475, 1032, 1041` et `Reveal/Unbox.luau:1309, 1454, 4033`.
   - Interrupteurs `LuckTiers` = true (PROD), `LuckTiersDev` = true (`Features.luau:773-775`).
   - Reveal/Chest (v11, en DEV) et la v22b ont leur propre compteur ; la v22b « reprend nos échelles LuckTiers » (`sas-ouverture` SKILL:51).
3. **Écarts prouvés** :

| valeur | proto | jeu | voulu ? source |
|---|---|---|---|
| rebond au passage d'un palier | `Pop` → 1 en 0,35 s, Back Out (proto:116-121) | `Pop` borné entre 1/1,08 et 1,08, retour en 0,3 s en Quad Out (`LuckTierStyle.luau:337-341, 356-357` ; `Config/Unbox.luau:346-351`) | voulu : L-537, Clément le 28/11 (« des petits smooth pop ») |
| Shine | bande de transparence 0,45 qui glisse sur toute la période, Offset 0 (proto:135-144) | Offset X de −1 à 1 en 0,6 s, toutes les `MotionPeriod` s (`LuckTierStyle.luau:376-381`) | le jeu suit le texte de L-442 (« le même lecteur que MutationStyles ») ; le proto du même chef UI fait autrement. **À demander** : laquelle Clément a vue |
| Pulse | le texte grossit de 1 ± 0,06 (proto:147-148) | la transparence des contours va de 0 à 0,4, la taille ne bouge pas (:382-386) | même cas que Shine (L-442) ; **à demander** |
| Spin, rayons à 40°/s | proto:145-153 | :387-392, :41 | conforme |
| HaloGradient sur Rays | copié sur Halo **et** sur Rays (proto:81-93) | copié sur Halo seulement ; Rays n'est que montré ou caché (:304-321) | non trouvé ; petit |
| taille du billboard selon le palier | `BB.Size` × TextScale × 1,15 en largeur et × 1,5 en hauteur (proto:78) | seul le UIScale de Row grandit ; la taille du BillboardGui ne change pas (aucune affectation de `Size` dans `ShelfOpenController.luau` ni `Reveal/Unbox.luau`) | non trouvé. **Supposé** : rognage aux grands paliers si `BB_ShelfOpen` coupe ses enfants (non vérifié sans Studio) |
| format | « ×1K », « ×150 » (arrondi par défaut) ; le « .0 » est retiré (proto:47-50) | « ×1.0K », « ×151 » (arrondi au plus proche ; 999 600 → « 1.0M ») (`LuckTiers.luau:37-57`) | L-442 dit « une décimale sous 100 » sans trancher le « .0 ». **À demander** (mineur) |
| montée du compteur | ×1,03 par tic, ×1,25 au-delà de ×1 000, attente 0,09 × (1 − i/n)^1,5, trèfle ±8° en alternance (proto:192-207) | rayons d'événement : ×1,03 par tic, sans palier ×1,25, en 2 s au plus (voir section 3) ; rayons normaux : compteur v2 par arrêts (`UnboxCounterV2`, `UnboxCounterSteps`, `Features.luau:785-804`) ; trèfle sin(tic) × 10° | voulu : L-599, Clément le 02/12 (« pas continu, mais à des moments cruciaux ») ; plus récent : v22b « par paliers, jamais linéaire » (SKILL:51) |
| hauteur de l'éclat | centre de la pièce + 1,5 stud (proto:104) | haut du colis + 1 stud (`ShelfOpenController.luau:477`, `Reveal/Unbox.luau:1455`, UP = 1, :234) | non trouvé ; petit |
| lumières de l'éclat | aucune extinction (proto:106-110) | extinction en `FadeTime` (`LuckTierStyle.luau:194-201`) | voulu : texte de L-442 (« Flash éteinte en FadeTime ») |

4. **Validation** : les paliers sont livrés par le chef UI (L-442, 27/11). Le choix du palier, le format et l'éclat ont été vus en Play (« ×13.0K LUCK »). Aucun « validé » de Clément sur le proto animé lui-même : T-451 est toujours ouvert (liaison:106).
5. **Verdict** : GARDER la structure. **À DEMANDER À CLÉMENT** : les mouvements Shine et Pulse (lecture du proto ou de L-442), Rays avec ou sans dégradé, « 1K » ou « 1.0K ». Si Clément choisit le proto, ce sont des corrections de valeur dans `LuckTierStyle.Step` et `LuckTiers.format`, pas une copie conforme. La croissance du BillboardGui est à vérifier dans Studio.

---

## 7. colis_ouverture_v11, v12, v16 (une ligne chacun)

- **v11** : portée dans le jeu comme `Reveal/Chest.luau`, `Reveal/ChestPlan.luau` et `Config/RevealChest.luau`, derrière `UnboxChestV5` = **false en PROD** et `UnboxChestV5Dev` = **true** (DEV, TEST, LAB) (`Features.luau:3410-3412`, lu par `Chest.luau:200`). Elle est donc encore allumée en DEV, jusqu'à son remplacement par la v22b.
- **v12** : aucun code ne la cite (grep `v12_demo` : 0 résultat) ; jamais portée.
- **v16** : aucun code ne la cite (grep `v16_demo` : 0 résultat) ; jamais portée.

---

### Prouvé et supposé

- **Prouvé** : toutes les lignes des tableaux citent un fichier et une ligne des deux côtés. Le point le plus important est le badge de l'antivol jamais collé à l'objet (`CanQuery` = false des FloorItems).
- **Supposé, non vérifié sans Studio** :
  - le rognage de `BB_ShelfOpen` aux grands paliers ;
  - la présence de `FX_AntiTheft/Tag` dans les places DEV et PROD (la liaison le dit rangé dans la place v1652) ;
  - le contenu de `FX_ShelfReveal` comparé aux émetteurs du proto.


# Partie D : prototypes d'écrans d'UI de Clément comparés au jeu (lecture seule, 15/12)

Méthode : lecture des prototypes (`tools/clement/`), du code (`src/`), de `Config/UiMotion` jusqu'à la valeur effective (WINDOW_E = WINDOW_TAS = VIDEO_RHYTHM = true, `UiMotion.luau:20-43`), de la liaison (grep), de `sas-ui/valide.md` et de `git log`. Pas de Studio : ce qui dépend de l'état de la place est marqué « supposé ».
Interrupteurs : `X = true` = allumé en PROD ; `XDev` = DEV/TEST/LAB seulement.

---

## 1. `shop_tiers_proto.luau` : paliers des cartes de boutique (13/11)

Vu par le joueur : boutique d'armes et boutique des trails (`UI_AuraShop`), à chaque ouverture (souvent). / Verdict : **GARDER** (deux petites valeurs d'étoiles à corriger si on veut le rendu exact).

1. **Ce qu'il montre** : fond de carte par palier (Common terne → Divine), bordure, texte de rareté, visuel teinté avec ombre, décor animé : rayons qui tournent (Epic+), lueur qui bat (Rare+), étincelles (Legendary+), reflet Sheen (Mythic), arc-en-ciel (Secret), reflet Sweep (Divine), bordure arc-en-ciel qui tourne (Secret).
2. **Code** : `src/shared/ShopCardTier.luau` (Apply l. 414-447), appelé par `WeaponShopController.luau:469` et `AuraShopController.luau:413`. Fond et décor = modèles `ReplicatedStorage/Assets/UI/ShopCardBg/<Rareté>` posés par Clément (`shop_tiers_apply.luau`, mêmes valeurs que le prototype, l. 33-40) : partie statique **conforme par nature**. Aucun interrupteur (toujours allumé depuis a186). Prototype **validé par Clément** (en-tête `shop_tiers_apply.luau:2`, `ui-motion-skilltree.md:58`).
3. **Écarts prouvés** (animation : formule recopiée ; vitesses rayons 10/14/18/24, lueur ±0,12 à 2,4 rad/s, Sheen 2,1 s, Sweep 3 s, arc-en-ciel 0,36, bordure 90°/s : identiques).

| Valeur | Proto | Jeu | Voulu ? source |
| --- | --- | --- | --- |
| Taille du visuel | 0,62 (Common) → 1 (Mythic+) (`shop_tiers_proto.luau:33-40`, `:165`) | 0,92 partout (attribut `IconScale`, posé par `ui_l210_aurashop.luau:13,38-41`, lu `ShopCardTier.luau:357-365`) | **Oui** : Clément, L-210 (16/11) « tous les visuels à la même taille » |
| Trails couchés | 90° (`shop_tiers_proto.luau:50`) | 0° (`TrailIconRotation`, `ui_l210_aurashop.luau:37`, lu `AuraShopController.luau:411-415`) | **Oui** : Clément, L-210 (16/11) |
| Palier d'une carte | rang 1 à 8 = Common à Divine (`:42,209`) | rangs répartis sur 21 armes / 21 trails (`ShopCardTier.luau:118-129`, `count`) | **Oui** : Cantin 02/12 (« beaucoup trop de divines ») ; L-661 pour les trails |
| Taille des étincelles | 0,12 → 0,22 de IconArea (`shop_tiers_proto.luau:239`) | 0,18 × (0,6 → 1,1) = 0,108 → 0,198 (`shop_tiers_apply.luau:109` taille posée 0,18 ; `ShopCardTier.luau:70-71,179`) | **Non** : la formule a été rapportée à une taille posée de 0,18 au lieu de 0,2 ; étoiles 10 % plus petites |
| Phase des étincelles | i × 1,3 rad, la même sur toutes les cartes (`:171,236`) ; rotation décalée de i × 39° | décalage par carte `frac(order × 0,618)` + étoile × 0,21 période (`ShopCardTier.luau:392,418`) ; rotation décalée de × 360° | Non documenté, effet mineur (les cartes ne scintillent plus en même temps) |

Supposé : `ShopCardBg/*/IconDecor/Star*` a encore la taille 0,18 posée le 13/11 (aucun script plus récent ne la change dans le dépôt).

4. Décisions plus récentes : L-210 (16/11), Cantin 02/12, L-661. Les auras sont retirées (07/12, L-645) mais `UI_AuraShop` sert encore aux trails.
5. **GARDER**. Correction facultative : `TWINKLE_SIZE_MIN` 0,6 → 0,667 et `TWINKLE_SIZE_GAIN` 0,5 → 0,556 (`ShopCardTier.luau:70-71`) pour retrouver 0,12 → 0,22 ; à noter que L-904 et `UiMotion.AttrFx.Twinkle` (l. 873-874) ont recopié 0,6 → 1,1. Pas de copie conforme : le code lit déjà les modèles de Clément et recopie ses formules ; une copie du prototype (CoreGui, Heartbeat par carte, données en dur) serait moins bonne.

---

## 2. `settings_proto.luau` (10/11) + `ui_reglages_interrupteur_curseurs_preview.luau` et `ui_reglages_options_preview.luau` (22/11) : `UI_Settings`

Vu par le joueur : écran Réglages (rare). / Verdict : **CORRIGER LA VALEUR** (rond tenu ×1,35 et halo, demandés et jamais faits) ; le reste GARDER.

1. **Ce qu'il montre** : ouverture, rangées une à une, fermeture ; survol / appui des boutons ; curseurs MUSIC / SOUND EFFECTS (rond qui grossit tenu), interrupteur ON / OFF qui glisse ; maquettes du 22/11 : interrupteur en pilule, curseurs restylés, **rond ×1,35 + `Knob.Halo` visible pendant le glisser**, liste `RowsScroll` avec 6 nouvelles rangées (PERFORMANCE MODE, OTHERS' AURAS, CAMERA SHAKE, FOV EFFECTS, FLASHING LIGHTS, HUD SIZE).
2. **Code** : `src/client/Controllers/SettingsController.luau`, `Config/Settings.luau`, ouverture par `Controllers/UI/Motion` (`UI_Settings` dans `WINDOWS` et `CENTRAL`, `UiMotion.luau:35,50`). Interrupteurs `Settings = true`, `SettingsFix = true` (rangées du 22/11). Le style du 22/11 a été posé par Clément (`ui_reglages_interrupteur_curseurs.luau`, « style validé sur la maquette », `Knob.Halo` créé caché) : visuel **conforme par nature**.
3. **Écarts prouvés**

| Valeur | Proto | Jeu | Voulu ? source |
| --- | --- | --- | --- |
| Ouverture | 0,55 → 1 en 0,14 s Back Out (`settings_proto.luau:18,160-161`) | 0,5 → 1,055 en 0,17 s Quad Out → 1 en 0,16 s Quad InOut (`UiMotion.luau:62-72`) | **Oui** : Clément, L-259 (19/11, « réglages » cité) |
| Rangées une à une | départ 0,08 s, 0,05 s d'écart, 0 → 1 en 0,16 s Back Out (`:18,162-165`) | départ 0, 0,022 s d'écart, 0 → 1 en 0,13 s Quad Out (`UiMotion.luau:80-87`) | **Oui** : vague 64 (Cantin, a212) et a304 (Cantin 21/11) |
| Fermeture | 1 → 0 en 0,09 s Quad In (`:18,170`) | 1 → 1,04 (0,06 s) → 0,5 (0,1 s Quad In), puis éteint (`UiMotion.luau:97-107`) | **Oui** : L-259 |
| Survol de la croix | × 1,06 en 0,08 s (`:19,76`) | × 1,07 en 0,133 s (`UiMotion.luau:156-159`) | **Oui** : Clément, L-224 point 2 (a286, 21/11) |
| Rond tenu | × 1,18 (proto 10/11 `:21`) ; **× 1,35** (maquette 22/11 `ui_reglages_interrupteur_curseurs_preview.luau:183,189`) | × 1,18 (`Settings.luau:125`, `SettingsController.luau:579`) | **Non** : L-432 point (3) (Clément 26/11, « passer KnobGrab de ×1,18 à ×1,35 »), statut « À faire » |
| Halo pendant le glisser | `Knob.Halo` visible (maquette `:110-116,189`) | jamais montré (aucune ligne `Halo` dans `SettingsController.luau` ; startDrag / stopDrag l. 562-600) | **Non** : L-432 point (3) |
| Son du curseur | clic au relâché (`settings_proto.luau:122`) | rien au relâché (`SettingsController.luau:584-600`) ; `UI_SliderTick` absent de `src/` | L-432 point (2) (26/11) demande un tic par cran (0,9 → 1,15 de hauteur) : **non codé** |

Conformes : survol × 1,06 / 0,08 s / Shade 0,78, appui × 0,95 / 0,05 s / Shade 0,62, relâché 0,2 s Back (`UiMotion.luau:145-186`) ; interrupteur 0,16 s Back (`Settings.luau:132-136`) ; places ON / OFF symétriques de celles de Clément (`SettingsController.luau` en-tête l. 36-39 ; maquette `ui_reglages_options_preview.luau:58-59`) ; défauts 80 % / 100 % / ON ; `RowsScroll` gelé pendant le glisser (SettingsFix, l. 572-577).

4. Décisions plus récentes : L-259, a212, a304, a286 gagnent sur le proto du 10/11. Rien de plus récent que L-432 (26/11) sur ×1,35 et le halo.
5. **CORRIGER LA VALEUR** : `KnobGrab.To` 1,35 ; montrer `Knob.Halo` dans startDrag, le cacher dans stopDrag ; derrière un interrupteur (`SettingsV2` / `SettingsV2Dev` proposé dans L-432). Signalé à part : le tic du curseur (L-432 point 2) n'est pas codé. Pas de copie conforme (sauvegarde serveur, manette, téléphone déjà gérés par le contrôleur ; le proto n'a que l'animation).

---

## 3. `pawnshop_preview.luau` : le receleur (12/11)

Vu par le joueur : stand SELL du hub (souvent). / Verdict : **GARDER**, avec une correction : les choix qui entrent un par un.

1. **Ce qu'il montre** : réplique du vendeur qui « poppe » ; 3 choix texte blanc sans fond ; confirmation Deal / No way ; survol × 1,06 et jaune, appui × 0,95, relâché 0,2 s ; Success × 1,22 à la vente ; choix qui entrent un par un à chaque affichage.
2. **Code** : `src/client/Controllers/PawnShopController.luau`, `Config/Pawn.luau`. Pas d'interrupteur propre. `UI_PawnShop` est l'écran de Clément (il a refusé qu'on y touche, L-569, 29/11) : visuel **conforme par nature**. Maquette « en attente de validation » (`ui-pawnshop.md:7`) : pas de trace de validation du prototype lui-même.
3. **Écarts prouvés**

| Valeur | Proto | Jeu | Voulu ? source |
| --- | --- | --- | --- |
| Fenêtre | pas de flou ni de voile ; « Nevermind » : Dialog 1 → 0 en 0,09 s (`pawnshop_preview.luau:162`) | `UI_PawnShop` dans `WINDOWS`/`CENTRAL` (`UiMotion.luau:33,48`) : flou 10, voile `UI_Veil`, HUD caché ; Open/Close de L-259 (`PawnShopController.luau:427,673`) | **Oui** : L-259 (19/11, « prêteur » cité) |
| Choix un par un | à chaque affichage (3 choix ↔ Deal/No way) : 0 → 1 en 0,14 s Back, départ 0,08 s + 0,035 s (`:111-117`) | au changement : `Visible` posé d'un coup (`PawnShopController.luau:308`), aucun pop ; à l'ouverture, `OpenStagger` ne vise que `Rows`, `Tree`, `Body`, `DailyPage` ou des cartes `HoverOutline` (`UiMotion.luau:90`) | **Non** : `ui-pawnshop.md:37` « les choix arrivent un par un (T.27) » |
| Couleur au survol | jaune d'un coup (`:84-85`) | fondu de 0,08 s (`PawnShopController.luau:138,636-642`) | non documenté, minime |

Conformes : `fff36b` au survol, `9aa3b5` grisé (`Pawn.luau:44-45`), pop de la réplique 0,6 → 1 en 0,2 s Back (`UiMotion.Toast`, `PawnShopController.luau:137,234`), Success 1,22 / 0,28 s, survol × 1,06 / appui × 0,95 / relâché 0,2 s, chaque vente confirmée (`ConfirmFrom = "Common"`, Clément L-117). Supposé : à l'ouverture, les choix n'entrent pas un par un, sauf si Clément a posé un attribut `Appear` sur `Choices` (vérifiable seulement dans Studio).

4. Décision plus récente : L-259. Aucune contre le « un par un ».
5. **GARDER** + **CORRIGER** : rejouer l'entrée en cascade des choix visibles à chaque `render()` qui change de mode (par exemple `Motion` / `OpenStagger` sur `Choices`). Copie conforme inutile (le proto simule l'offre ; le jeu a serveur, touches 1-2-3, manette).

---

## 4. `shop_ref_proto.luau` : boutique d'auras d'après une vidéo (13/11)

Vu par le joueur : aucune boutique ne l'utilise ; auras retirées (07/12, L-645). / Verdict : **GARDER** (valeurs remplacées par des décisions plus récentes) ; **À DEMANDER À CLÉMENT** pour le seul point jamais tranché, le défilement lissé.

1. **Ce qu'il montre** : ouverture 0,5 → 1 en 0,10 s Quad Out en montant de 0,2 × la hauteur ; fermeture 1 → 0,7 en 0,11 s Quad In ; boutons × 1,12 (0,10 s, 10 % plus sombre), appui × 0,88 (0,04 s), relâché 0,07 s ; cartes immobiles au survol ; défilement à la molette 26 % d'une case, rattrapage par moitié toutes les 33 ms ; fonds animés (voir section 1). Noté « prototype validé par Clément » (`ui-motion-skilltree.md:58-67`, noms `ShopOpen`, `ShopClose`, `ShopHover`, `ShopPress`, `ShopScroll`).
2. **Code** : aucun. `ShopOpen`, `ShopClose`, `ShopHover`, `ShopPress`, `ShopScroll` n'existent nulle part dans `src/` ; aucune de ces mesures ne sert à la boutique d'armes ou Robux dans `Config/UiMotion`.
3. **Écarts prouvés** (boutique d'armes et trails aujourd'hui)

| Valeur | Proto (`shop_ref_proto.luau:38-45`) | Jeu | Voulu ? source |
| --- | --- | --- | --- |
| Ouverture | 0,5 → 1 en 0,10 s Quad Out, montée de 0,2 × H | 0,5 → 1,055 → 1 (0,17 + 0,16 s), sans montée (`UiMotion.luau:62-72`) | **Oui** : L-259 (19/11, boutiques citées) |
| Fermeture | 1 → 0,7 en 0,11 s Quad In | 1 → 1,04 → 0,5 (`UiMotion.luau:97-107`) | **Oui** : L-259 |
| Survol bouton | × 1,12 en 0,10 s, retour 0,08 s | × 1,06 en 0,08 s (`UiMotion.luau:146-147`) ; × 1,10 en 0,067 s si `Hover = "Pop"` (`:593-595`) | **Oui** : L-182 (Clément 15/11) puis tableau L-091 |
| Appui | × 0,88 en 0,04 s, relâché 0,07 s | × 0,95 en 0,05 s, relâché 0,2 s Back (`:174-186`) ; × 0,75 si `Press = "Squash"` (`:618-626`) | **Oui** : L-182 |
| Carte survolée | rien ne bouge | Icon × 1,12 −6° (`HoverCard`, `:205-217`), carte × 1,03 (`:158`) | **Oui** : Clément L-224 point 2 (21/11) |
| Défilement molette | 26 % d'une case, rattrapage ÷ 2 / 33 ms | défilement natif de Roblox (aucun code de molette dans les contrôleurs de boutique) | **Pas de décision trouvée** |

4. L-182 (15/11) et L-259 (19/11) remplacent les mesures du 13/11 pour toutes les boutiques.
5. **GARDER** ; question : Clément veut-il encore le défilement lissé de la vidéo pour la boutique d'armes (seule boutique à liste horizontale restante) ? Pas de copie conforme : prototype d'un écran retiré.

---

## 5. `tuto_focus_casser_voler.luau` : focus du tuto (30/11)

Vu par le joueur : première minute (tuto). / Verdict : **GARDER** (prototype dépassé par le tuto v5.1 et TUT-002 v6, validés plus tard).

1. **Ce qu'il montre** : `UI_TutorialFocus` (voile 50 %, cadre blanc 2 px, main jaune), consigne en haut. Partie code demandée : allumer le voile (`Tutorial.Focus.Veil`) et faire taper la main `Pointer` toutes les 0,8 s.
2. Le script modifie StarterGui : visuel **conforme par nature** (depuis remplacé par Clément : voile 78 %, rectangle sobre, `valide.md:28`). Code : `TutorialController.luau`, `Config/Tutorial.luau` ; interrupteurs `TutorialV2 = true`, `TutorialV5 = false` / `TutorialV5Dev = true`, `TutorialV4Marks = false`.
3. **Écarts prouvés (partie code)**

| Valeur | Proto | Jeu | Voulu ? source |
| --- | --- | --- | --- |
| Voile allumé | `Focus.Veil = true` (`tuto_focus_casser_voler.luau:4-5`) | `V2.Veil = true` (`Tutorial.luau:473`), transparence de Clément ; 0,12 pendant GO TO YOUR SHOP (`:812`) | conforme ; 0,12 voulu (TUT-002 v6) |
| `Pointer` | main jaune qui tape toutes les 0,8 s (`:5,32-33`) | sur une cible du monde : cachée (`TutorialController.luau:1194-1196`) ; v5 : flèche rouge `ArrowRedImage`, rebond 6 px en 0,5 s (`Tutorial.luau:813-817`, `TutorialController.luau:1153-1174`) ; main de clic : boucle de 0,75 s (`Tutorial.luau:573-583`) | **Oui** : L-883 (guidage v4 validé), L-893 / TUT-002 v5.1-v6 (13-14/12) |
| Cadre qui respire | (paquet du 30/11) 1 → 1,06 en 0,8 s | `Breath` (`Tutorial.luau:477-478`) ; « rectangle sobre qui ne respire pas » en v5.1 (`:615`) | **Oui** : v5.1 (13/12) |

Supposé : `Pointer.ImageColor3` est resté jaune `FFD91C` (`tuto_focus_casser_voler.luau:32`) ; le code pose l'image de la flèche rouge sans changer la teinte (`TutorialController.luau:1171-1173`) : un contour blanc de la flèche paraîtrait jaune. À regarder dans Studio.

4. Décisions plus récentes : tuto v5.1 (Clément 13/12), décision de Cantin du 14/12 (« voile sombre de Clément »), TUT-002 v6.
5. **GARDER**. Prototype non à recopier (remplacé). Un seul point à vérifier dans Studio : la teinte de `Pointer`.

---

## 6. `ui_rarityveil_apercu.luau` : voile de rareté (29/11)

Vu par le joueur : à l'éclatement d'un colis Rare ou mieux, chez l'ouvreur (souvent en zone haute). / Verdict : **GARDER** (0 écart).

1. **Ce qu'il montre** : aperçu statique en Edit du dégradé `UI_RarityVeil_Edge.png` (bandes 13 % / 22 %, courbe ^1,8), couleur par défaut `#2F9BFF`, transparence 0,45.
2. **Code** : `src/client/Controllers/Reveal/RarityVeil.luau`, appelé par `Reveal/Unbox.luau:2285-2287` ; valeurs `Config/Unbox.luau:373-382` ; interrupteurs `RarityVeil = true`, `RarityVeilDev = true` (`Features.luau:779-781`). L'image est le PNG de Clément, le code ne dessine rien : **conforme par nature**.
3. **Écarts** : aucun prouvé. Transparence au plus fort 0,45 = proto (`ui_rarityveil_apercu.luau:36` / `Unbox.luau:375`) ; couleur = `Rarities` (Rare `#2F9BFF`, `Rarities.luau:114`) ; montée 0,2 s Quad Out, tenue 0,5 s, descente 0,4 s Quad In = L-567 (`RarityVeil.luau:100-114`).
4. L-592 (02/12) : seuil réglable par l'attribut `VeilFrom` (Clément).
5. **GARDER**. Supposé / à vérifier : le PNG est-il publié et posé dans `UI_RarityVeil.Veil.Image` ? Sinon le voile ne se voit jamais (`RarityVeil.luau:179`). Aucune trace de publication dans le dépôt après L-592.

---

## 7. `f2r_apercu_animations.luau` : animations des écrans F2R (15/12)

Vu par le joueur : écran Récompenses (`UI_Rewards`, renommé dans le DEV v2602) : souvent. / Verdict : **CORRIGER LA VALEUR** pour le balancement (Wiggle) ; ailleurs, c'est l'aperçu qui s'écarte du jeu (à aligner).

1. **Ce qu'il montre** : rotation `FigmaSpin` / `SpinSpeed` (rayons 18°/s, Day 7 12°/s) ; reflet `Gleam = "Loop"` (7 cartes Day, face du CLAIM) ; `Idle = "Wiggle"` (icône Day 7, pastilles « ! ») ; `UIAnim = "Twinkle"` (12 particules du Day 7). L'en-tête dit « mêmes valeurs que `Config/UiMotion.AttrFx` » : **faux pour 3 effets sur 4**.
2. **Code** : `Controllers/UI/UiAttrFx.luau` (Gleam, Wiggle, Twinkle), `Controllers/UI/FramewispFx.luau` (Spin). Interrupteurs `UiAttrFx = true`, `FramewispFx = true`, `UiTwinkle = false` / `UiTwinkleDev = true` (étoiles seulement en DEV). Attributs posés par le convertisseur de Clément (`figma2roblox/anims.json`) : les valeurs sont dans le code.
3. **Écarts prouvés**, valeur par valeur

| Effet / valeur | Proto (`f2r_apercu_animations.luau`) | Jeu | Voulu ? source |
| --- | --- | --- | --- |
| Spin | `SpinSpeed`, sinon 120°/s (`:50-55`) | idem (`FramewispFx.luau:304`, `UiMotion.luau:891`) | conforme |
| Gleam : opacité au cœur | 0,45 (`:28,78`) : en fait `ButtonSheen.Opacity` (`UiMotion.luau:933`) | 0,35 sur un Frame (`UiMotion.luau:805`, `UiAttrFx.luau:655-663`) ; Day1..7 sont des Frames (`f2r_ui015_rewards.luau:176`) | l'aperçu a pris la mauvaise valeur |
| Gleam : forme de la bande | triangle, 5 points (`:75-81`) | cosinus, 11 points (`UiAttrFx.luau:621-629`) | l'aperçu s'écarte |
| Gleam : course | Offset −1,2 → 1,2 **linéaire** en 3 s (`:82,88-89`), passage visible ≈ 1,5 s | −0,66 → 0,66 en 3 s, **Sine InOut** (`UiAttrFx.luau:250-258`), passage visible ≈ 3 s | jeu = PLAN-001 l. 129 (« 3 s de passage, courbe Sine ») ; l'aperçu s'écarte |
| Gleam : départ | index × 0,9 s (`:60`) | au hasard (`UiAttrFx.luau:711`) | mineur |
| Wiggle : forme | **3 allers-retours amortis** : 12 × (1−k) × sin(6πk) en 0,8 s (`:29,100`) | **1 aller-retour non amorti** : 12 × sin(2π·t/0,8) (`UiAttrFx.luau:341`, `UiMotion.luau:845-850`) | **Non** : fiche shop (`ui-reference-shop-tiktok-2026-11-21.md:37`, « retour amorti ») et PLAN-001 l. 130 (« balancement amorti ») |
| Wiggle : premier départ | 4 s + (index mod 4) × 0,7 s (`:94`) | 4 s + rang dans l'écran × 0,7 s (`UiAttrFx.luau:955-962,334-335`) | mineur |
| Twinkle : taille | 0,55 → 1,15 (`:119`) | 0,6 → 1,1 (`UiMotion.luau:873-874`, `UiAttrFx.luau:505`) | **Oui** : L-904 point 3 (14/12, « reprendre ShopCardTier : 0,6 à 1,1 ») ; PLAN-001 l. 134 disait 0,55 → 1,15 |
| Twinkle : rotation | aucune | 40°/s (`UiMotion.luau:876`, `UiAttrFx.luau:512`) | **Oui** : L-904 (« rotation lente 40°/s ») |
| Twinkle : décalage | index × 0,37 période (`:116`) | rang × 0,21 période (`UiMotion.luau:877`, `UiAttrFx.luau:1033`) | L-904 (« phase décalée ») ; valeur de ShopCardTier |

Transparence du Twinkle : identique quand l'étoile est posée opaque (cas des `Particle_*`, `f2r_ui015_rewards.luau`). Supposé, non prouvé : l'aperçu grossit par un `UIScale` (autour de l'AnchorPoint 0,0 ?), le jeu autour du centre (`UiAttrFx.luau:508-511`).

4. Décisions : L-904 (14/12) fixe le Twinkle du jeu ; rien ne justifie le Wiggle non amorti. L'aperçu (15/12) n'a pas été mis à jour après L-904.
5. **CORRIGER LA VALEUR** (jeu) : Wiggle amorti, 3 allers-retours en 0,8 s comme l'aperçu et `Framewisp.Wiggle.Shakes = 3` (`UiMotion.luau:893`) ; c'est aussi l'effet du marteau et des décors de la boutique Robux. **Aligner l'aperçu** sur le jeu (Gleam 0,35, cosinus, Sine ±0,66 ; Twinkle 0,6 → 1,1, 40°/s, 0,21) pour que les captures montrent le jeu. Twinkle : éteint en PROD (`UiTwinkle = false`). Pas de copie conforme : l'aperçu n'est pas un prototype validé (« Valeurs V0 à régler à l'œil », `anims.json`), et le jeu a déjà le moteur d'attributs.

---

## Synthèse

| Prototype | Écarts prouvés | Non voulus | Verdict |
| --- | --- | --- | --- |
| shop_tiers_proto | 5 | 2 (étoiles −10 %, phase) | GARDER |
| settings_proto + 2 maquettes du 22/11 | 7 | 3 (×1,35, halo, son du curseur) | CORRIGER LA VALEUR |
| pawnshop_preview | 3 | 1 (choix un par un) | GARDER + 1 correction |
| shop_ref_proto | 6 | 0 (1 point jamais tranché : molette) | GARDER + question à Clément |
| tuto_focus_casser_voler | 2 (code) | 0 (1 supposé : teinte de Pointer) | GARDER |
| ui_rarityveil_apercu | 0 | 0 (PNG publié ? à vérifier) | GARDER |
| f2r_apercu_animations | 9 | 1 dans le jeu (Wiggle) ; 5 dans l'aperçu | CORRIGER (Wiggle) + aligner l'aperçu |

Aucun de ces prototypes n'appelle de copie conforme : les écrans sont ceux de Clément (posés par lui), et le code recopie déjà les formules des prototypes validés (paliers) ou suit des décisions de Clément plus récentes (L-182, L-210, L-224, L-259, v5.1, L-904).
