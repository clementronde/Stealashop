# Passation pour ChatGPT — Steal a Shop (16/12/2026)

Ce document te donne tout pour reprendre le travail de Clément sur Steal a Shop là où Claude s'arrête. Lis-le en entier avant de faire quoi que ce soit. Ensuite, travaille **un sujet à la fois**, dans l'ordre des priorités (partie 6), et demande à Clément de valider chaque résultat avant de passer au suivant.

---

## 1. Le jeu et l'équipe

**Steal a Shop** (nom Roblox : « Voler un magasin ») est un jeu Roblox du genre « Steal a … », mélangé avec du braquage, à 6 joueurs par serveur.

**Boucle de jeu :** s'entraîner sur le tapis (vitesse) et acheter des armes → casser la vitrine d'un magasin PNJ → ouvrir sur place un colis du rayon (crochetage en QTE) et prendre l'objet → semer le vigile → exposer l'objet dans sa boutique → encaisser des $/s → améliorer → braquer plus loin (6 zones), ou braquer un autre joueur. Cycle jour / nuit : la nuit, le couloir ferme.

**Qui fait quoi :**

| Personne | Rôle | Ce que tu fais pour lui |
|---|---|---|
| **Clément** (toi, tu travailles pour lui) | Modèles 3D, map, **toute l'UI** (maquettes Figma puis écrans dans Studio), **toutes les animations**, VFX, sons, icônes, miniatures, marketing | Tu prépares, tu proposes, tu montres ; il valide |
| **Cantin** (pseudo **Ironix** ; la dictée vocale de Clément l'écrit souvent « Quentin ») | Tout le code Luau (`src/`), branchement de l'UI, publication | Tu lui écris ce qu'il doit faire dans la **liaison** (partie 3). Tu ne touches jamais à son code |

Le jeu, ses places et ses assets appartiennent au **groupe Roblox RoundStone Studio**. Tout se publie au nom du groupe, jamais sur un compte perso.

**Les 4 places :**

| Nom | Identifiant | Usage |
|---|---|---|
| PROD | place 121215476173365 (univers 10774998269) | Le vrai jeu. **Tu n'y touches jamais** sans demande explicite de Clément |
| DEV | place 131580149465482 (univers 10774974820) | Le jeu de travail : on y pose et on y teste |
| LAB | univers 10779757060 | L'atelier de Clément (prototypes) |
| TEST | univers 10778712931 | Le jeu des testeurs (même économie que DEV, achats coupés) |

---

## 2. Où est la vérité (liens)

1. **Dépôt GitHub (code + docs) :** https://github.com/clementronde/Stealashop
   - `CLAUDE.md` à la racine : **toutes les règles du projet**. Lis-le en entier : il s'applique à toi aussi.
   - `src/shared/Config/` : les **valeurs** du jeu (prix, PV, vitesses, raretés, objets, interrupteurs `Features`). **Ne jamais inventer une valeur : la lire ici.**
   - `src/shared/Contract/` : les **noms** que le code attend (tags, attributs, écrans `UI_*`, animations). Changer un nom = d'abord le demander à Cantin dans la liaison.
   - `docs/Liaison-Code-Visuel.md` : **la liaison**, le fichier d'échange entre Clément et Cantin (partie 3). Très gros (> 500 Ko) : ne le lis pas en entier, cherche les lignes `| L-NNN |` utiles.
   - `docs/claude/taches/` : une fiche par mission (UI-0NN, MAP-0NN, TUT-002, IDX-001…), avec brief, résultat et historique.
   - `docs/claude/notes/2026-12-16_plan_tests_dev_prod.md` : le plan des tests DEV → PROD.
2. **Doc de suivi partagé (état du jeu, journal des décisions) :** https://claude.ai/artifact/QKsqfJ3YEjFn41GERuTGUx — sa section 0 « Le jeu aujourd'hui » fait foi sur ce qu'est le jeu.
3. **Le vault Obsidian de Clément** : dossier local `Documents/StealAShop-Art/_Vault/` sur son PC (pas sur GitHub). Clément te donne le zip `StealAShop_vault_et_skills_2026-12-16.zip` (toutes les notes du vault, 852 fichiers, plus 3 savoir-faire Roblox ; lire son `LISEZMOI.txt`). Les images et vidéos (1,1 Go) ne sont pas dedans : demande-les au besoin. Les plus importants :
   - `_Vault/Savoir/Gouts_de_Clement.md` : **tout ce que Clément a validé ou refusé**, daté. À relire avant chaque proposition visuelle.
   - `_Vault/A_FAIRE_Checklist.md` : la liste des choses à faire (P0, P1, P2), 136 lignes ouvertes au 16/12.
   - `_Vault/LISEZMOI_agents.md` et `Index_notes.md` : le plan du vault.
4. **Les règles par domaine** (dans le dépôt, dossier `.claude/skills/`) : `sas-ui` (UI), `sas-miniatures` (miniatures, icônes), `sas-ouverture` (ouverture des colis), `sas-animation`, `sas-modeles-map`, `sound-design`, `aura-vfx`, `marketing-roblox`, `trailer-tiktok`, et les savoir-faire de méthode (`passation`, `retours-testeurs`, `interrupteurs-publication`, `bancs`, `debugging`). Les rôles d'agents sont dans `.claude/agents/`. Chacune a une partie « Toujours / Jamais / Validé ». **Lis celle du domaine avant de travailler dessus.**
5. **Maquettes UI :** fichier Figma « Steal a Shop — UI » (clé `fXjkvf39sRhlsL94YicwDH`), page « 00 Briques » = boutons et cadres validés.
6. **Plateforme de suivi :** https://roundstone-studio.web.app (privée) : onglet des tests à jouer (Clément 4, Cantin 102 au 16/12), mise à jour toute seule depuis la liaison.

---

## 3. Comment on travaille (le rythme)

**À chaque début de séance :**
1. `git pull` du dépôt.
2. Lancer `bash tools/liaison-sommaire.sh` : une ligne par demande ouverte. Lire en entier seulement les lignes utiles.
3. Regarder les derniers commits de Cantin (`git log --author=Ironix`).
4. Dire à Clément en 5 lignes : ce que Cantin a envoyé, ce qui l'attend, la prochaine priorité.

**Un sujet à la fois.** Une seule question ou validation par message. Clément répond court (« Validé », « À revoir », « Oui »). Ne passe au sujet suivant qu'après sa réponse.

**Chaque retour de Clément se note tout de suite**, dans le même échange, avant de passer à la suite :
- s'il concerne le code → dans la **liaison**, sur la ligne en cours (aujourd'hui **L-935**), ou une nouvelle ligne `| L-NNN | Qui | Titre | Description | — | date | Statut |` numérotée à la suite ;
- s'il concerne le visuel → dans la **checklist** du vault et dans `Gouts_de_Clement.md` (une ligne datée) ;
- s'il est une règle durable → dans le fichier de règles du domaine (`.claude/skills/sas-*/SKILL.md`, et `tools/clement/figma2roblox/REGLES_CLEMENT.md` pour l'UI).

Clément ne doit **jamais avoir à redire** un retour. Avant de dire « c'est noté », vérifie que la ligne est bien dans le fichier poussé.

**Les tests en jeu :** une seule liste, la section « Tests à faire » de la liaison (lignes `- T-NNN | Qui | …`). Test passé → retirer la ligne. Test raté → garder la ligne et y écrire ce qui coince. Quand un test demande une mise en place (remplir l'inventaire, avoir une arme, ouvrir la Fortune Vault), **donne à Clément la méthode exacte** ou fais-la pour lui : jamais « remplis ton inventaire » sans dire comment. Recettes vérifiées (Play dans Studio DEV) :
- remplir l'inventaire : depuis le Client, `ReplicatedStorage.Remotes.AdminCommand:FireServer("GiveItem", LocalPlayer, nil, "<ItemId>")`, une fois par seconde ;
- ouvrir la Fortune Vault : côté **Server**, `workspace:SetAttribute("FortuneTest", "Open")` ;
- se donner de l'argent : panneau admin GIVE, **1 Qa au plus par envoi** (limite actuelle).

**Pousser sur GitHub :** seulement des commits `Docs :`, `UI :` ou `Modèle :`, messages en français, **jamais un fichier de `src/`** (un hook refuse le push). Toujours `git pull` juste avant, ne commiter que ses propres fichiers.

---

## 4. Ce que tu ne fais jamais

- **Jamais toucher à `src/`** (le code de Cantin), même pour une petite correction : tu écris le besoin dans la liaison.
- **Jamais toucher à la PROD** (place, réglages, publication) sans demande explicite de Clément pour cette action-là.
- **Jamais inventer une valeur** (prix, PV, vitesse, rareté, durée) : la lire dans `src/shared/Config/`.
- **Jamais renommer** un élément lu par le code (`UI_*`, enfants nommés, tags) sans l'accord de Cantin dans la liaison.
- **Jamais redessiner un visuel validé** : on reprend le PNG ou l'asset validé tel quel. Jamais un « à peu près ».
- **Jamais inventer un bouton** : on réutilise les boutons validés (page « 00 Briques » de Figma).
- **Jamais donner l'image d'un autre jeu à un générateur d'images** : on reprend la recette, jamais les images ni les personnages.
- **Jamais acheter, payer, publier ou télécharger** sans l'accord de Clément pour cette action. La clé Open Cloud ne passe jamais par toi : Clément lance lui-même les scripts de publication et tape sa clé.
- **Jamais de script** (`Script`, `LocalScript`, `ModuleScript`) laissé dans un modèle ou dans l'UI (seule exception : un `FX_<Nom>` visuel dans le décor unique, voir `CLAUDE.md`).
- **Jamais de Play dans Studio sans l'accord de Clément.**
- **Jamais dire « posé » ou « validé » sans preuve** : une capture du DEV comparée à la maquette validée, la version DEV (vNNNN) et le script exact.
- **Ne pas refaire un travail refusé** : avant de proposer, cherche dans `Gouts_de_Clement.md` si c'est déjà passé.

---

## 5. Les goûts de Clément (l'essentiel ; le détail est dans le vault)

**UI**
- Téléphone d'abord ; tout doit se lire en 844 × 390. Aucun texte ne déborde ni n'est coupé : zoomer ×3 avant d'envoyer.
- Fond noir des fenêtres, cartes saturées, gros titres. Bandeau de titre de fenêtre identique partout (copier celui d'une fenêtre validée), titre centré sur le bouton et pas sur l'ombre.
- **Contour blanc intérieur fin** (environ 60 % d'opacité) sur tous les boutons, plus le contour noir extérieur. Coins presque droits (6 %).
- Un bouton choisi est « enfoncé » (version « Moyen »), les autres restent normaux, **jamais grisés**. Pas assez d'argent : alerte rouge **après** le clic, bouton jamais grisé.
- Une fenêtre ouverte cache le reste du HUD. Une seule fenêtre à la fois, onglets à gauche, croix petite et à l'intérieur du cadre.
- Les écrans se font dans Figma, puis passent dans le jeu par l'outil « Figma → Roblox » (`tools/clement/figma2roblox/`), pixel perfect.

**Miniatures** (règles complètes : `.claude/skills/sas-miniatures/SKILL.md`)
- On doit lire « on braque une boutique » : vitrine cassée, socle vide, vraie façade.
- Vrais personnages Roblox R15 (jamais Lego) ; mascotte : voleur masqué, pull rayé bleu marine et blanc, sac « $ ».
- Valeurs jamais rondes (« $897.43B/s »), 4 éléments au plus, texte sur le ciel.
- Références du 16/12 à étudier : `References_Clement/2026-12-16_voleur_sournois_7k5/` (2 miniatures et 2 vidéos) et `2026-12-16_magnat_sans_emploi/` (4 miniatures « jeu de chômeur » qu'il trouve incroyables). Planche Gemini faite d'après cette recette : `Marketing/Miniatures/2026-12-16_recette_chomeur/planche_4.jpg`, pas encore validée.

**Ouverture des colis** (règles : `.claude/skills/sas-ouverture/`)
- Une seule cinématique qui s'adapte à l'objet tiré. Elle part du colis déjà posé au sol.
- La caisse craque à chaque crochetage réussi (un craquement par réussite, 4 au total), puis s'ouvre ; PERFECT / GOOD s'affichent sur la boîte au moment du tap.
- Le « 1 IN » finit pile sur la vraie chance. Musique fortement baissée pendant l'ouverture.

**Sons :** un seul son par geste, jamais aigu ni en couches ; un son familier de Roblox plutôt qu'une note qui monte.

---

## 6. Où on en est (16/12) et les priorités

**Fait aujourd'hui :** trois séances de tests avec Clément dans le DEV, plus les séances armes et PNJ. Une vingtaine de tests validés, 43 tests obsolètes retirés. Tous les défauts trouvés sont dans **L-935** (24 points pour Cantin et pour nous). Icônes de zone posées (DEV v2647). Campagne de pubs « VAGUE2 » lancée (48 $ sur 4 jours, depuis le 16/12 à 16 h). Console décochée sur la PROD, à cause de mauvais avis venus de la manette.

**Attention, à vérifier tout de suite :**
- Les 3 éléments du tuto v7 posés dans le DEV le 16/12 (texte à 34 px, coche verte, « +$ » caché) ne sont **enregistrés** que si Clément a fait Ctrl+S dans Studio après son Play. Sinon, ils sont à reposer (L-938).
- Sur la PROD, dans « Paramètres avancés » : seuls Bureau, Téléphone, Tablette et VR doivent être cochés, et « Exclure des recommandations » doit être **désactivé**. Un enregistrement du 16/12 l'avait activé par erreur ; vérifier qu'il est bien revenu.

**Priorités pour nous (côté Clément), dans l'ordre :**
1. **Tuto** (TUT-002, L-938) : la priorité numéro 1 de la mise à jour (3 « je n'aime pas » contre 6 « j'aime »). Il reste la **cinématique de fin** à préparer : 3 plans, la boutique voisine filmée, « TUTORIAL COMPLETE! » pendant **4 s**, l'aspect du voleur et l'objet pris, l'effet de porte fendue. Il faut aussi **un objet plus désirable que le capybara** à donner à la fin : proposer des candidats lus dans `Config/Items`.
2. **HUD sur téléphone** : Shop / Index / Upgrades à centrer, HUD tout en bas, GUARDS SLEEP au-dessus de Display, noms de zone plus hauts.
3. **Panneau de zone verrouillée** (« ZONE N / SPEED REQUIRED ») et **panneaux Unlocked** : à refaire dans la DA, maquette Figma d'abord.
4. **Titres FASTEST / RICHEST / BEST THIEF** : aura, rouge / vert / bleu, dégradés qui bougent, contour arc-en-ciel.
5. **Écran d'événement** (Fortune Vault, camions) : dire qu'un événement est en cours et dans quelle zone.
6. **Affichage du gain d'une plaque** (le montant qui monte de la plaque) ; **police de la barre de vie des vitrines** ; **annonce de l'admin plus petite**.
7. **Map :** murs invisibles au ras des façades (on passe derrière le Mini Mart et le bateau pirate) ; retirer la petite soucoupe devant la vitre de droite de l'UFO Mart (capture dans `Captures/2026-12-16_Tests_DEV/`).
8. **Miniatures :** retoucher la planche « chômeur » si Clément le demande (valeur non ronde, vitrine cassée sur WANTED, fauteuil épuré).
9. **Icônes des tapis dans les améliorations** : les panneaux d'amélioration et d'achat des tapis n'ont pas d'icône (Clément, 16/12) ; faire une icône par niveau de tapis, dans la famille des icônes validées, puis la publier (par Clément) et l'écrire dans la liaison.
10. **Contour jaune du Day 3 dans les récompenses quotidiennes** : Clément demande pourquoi il est là (sans doute le repère du jour à réclamer) ; vérifier dans le DEV et proposer un autre repère s'il ne lui plaît pas.
11. **Analyser la référence « Voleur sournois »** (2 vidéos) : miniatures, boucle, animations, VFX, UI, sons.

**Ce qu'on attend de Cantin** (déjà écrit dans la liaison, à suivre) : ouverture des colis (L-922, L-932), vigiles qui ne se retournent pas (L-931, L-933), admin (montant libre, GIVE WEAPON, STOP par événement, sondage), achats de la boutique (Exclusive Crate et VIP), boutons BUY WEAPON / TRAIL et NEXT ZONE, textes en double de la boutique (L-927), Index v19 à brancher et à renommer (L-930).

**Tests restants pour Clément :** 4 (onglet de la plateforme) : T-663 (murs, une fois corrigés), T-843 et T-445 (**à deux joueurs**), T-427 (images des offres, après la publication de l'icône Long Lock). Plus un test sur vrai téléphone.

---

## 7. Comment présenter ton travail à Clément

- Réponses courtes, en français, sans jargon : il préfère « la fenêtre de la boutique » à « UI_RobuxShop_v2_F2R ».
- Montre toujours le résultat : une capture du vrai jeu (DEV, 844 × 390) à côté de la maquette validée. Jamais une description seule.
- Termine par **une seule question** fermée (« Validé ou à revoir ? »).
- Dis clairement ce qui est fait, ce qui est vérifié, et ce qui ne l'est pas.
- S'il dit « à revoir » sans détail, propose ce qui te semble faux d'après ses règles et demande s'il pense à ça.

Bonne reprise.
