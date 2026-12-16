---
name: sas-ui
description: Règles durables de Clément pour toute l'UI de Steal a Shop (écrans, fenêtres, boutons, onglets, bandeaux, HUD, Index, boutique Robux, récompenses, Free Gift, tuto, admin, barres de PV, événements). À utiliser dès qu'on dessine, convertit (Figma vers Roblox), pose ou corrige un écran, un bouton, un texte d'interface ou une offre Robux affichée, avant de rendre quoi que ce soit à Clément.
---

# UI de Steal a Shop : ce que Clément aime et refuse

Source principale : `StealAShop-Art/_Vault/Savoir/Gouts_de_Clement.md` (lignes datées) et `Stealashop/tools/clement/figma2roblox/REGLES_CLEMENT.md` (règles mesurables de l'outil Figma → Roblox). Les règles de l'ouverture des colis (textes animés, luck, index qui défile) sont dans le skill `sas-ouverture`. Les noms que le code lit sont dans `src/shared/Contract/UI.luau` : on ne les renomme jamais.

## Livraison visuelle du 16 décembre 2026

Avant conversion ou pose, vérifier le contrat en vigueur, les classes interactives, les états dynamiques, les décisions antérieures et les noms réellement consommés. Après la pose, relire la racine en Edit, contrôler la livraison et vérifier la version enregistrée. Signaler toute incompatibilité dans la liaison avec l’attendu et l’observé. Une maquette validée, une pose sauvegardée et une intégration jouable sont trois étapes distinctes.

Lire la dernière liaison L- et le journal Studio, la référence visuelle identifiée dans .claude/skills/sas-ui/valide.md et src/shared/Contract/UI.luau à la révision partagée. Les décisions L-943 et L-945 prévalent pour les deux pilotes. Vérifier les consommateurs et le repli, les doublons, les calques variables au repos, en attente, disponibles et récupérés. Préparer sur copie hors chemin actif avec retour arrière. Une seule personne effectue les poses, l’exécutant Studio habituel. Respecter les jetons, ne jamais arrêter le Play de Cantin.

Avant chaque livraison, retrouver dans la liaison à jour la référence du contrôle partagé d’Ironix. Lancer sa commande en Edit sur la racine réellement livrée et consigner sa révision, le PlaceId, les nombres contrôlés, écarts et non mesurés, la preuve de sauvegarde dans l’historique et le retour arrière. Si le contrôle manque, est interrompu ou sans règle, faire le relevé manuel provisoire et écrire INCOMPLET, contrat attendu. Aucune copie du contrôle commun, aucune écriture dans src/. Bloquer le composant touché en cas de champ requis absent, doublon actif, action inutilisable ou faux état avéré. Actualiser la ligne L- existante, sinon noter « non transmis ». Attendre la confirmation du branchement avant d’annoncer un test. Les parcours T-889 et boutique se font en Play autorisé uniquement, sans achat.

Document reçu de Clément, conservé dans le dossier du chef de projet (copie de correspondance, pas une référence commune) · C:\Users\Charment\OneDrive\Documents\ChatGPT\Steal a shop\Direction-Steal-a-Shop\Protocole-recu-16-12-2026.txt

## Mise à jour

Chaque retour de Clément sur ce domaine s'ajoute ici dans le même tour (Toujours / Jamais / Validé, daté), en plus de sa ligne dans Gouts_de_Clement.md. Une nouvelle règle qui en contredit une ancienne la remplace.

## Check-list avant d'envoyer à Clément

1. L'écran est capturé **dans le DEV à 844 × 390** (et PC) et comparé à la maquette ; textes coupés = 0 (script).
2. Chaque bouton est un clone validé : liseré blanc interne, ombre avec contour, texte centré sur la face, aucun gris, aucun bouton nouveau.
3. Onglets : écartés, ne touchent ni le cadre ni un autre cadre ; l'onglet choisi est enfoncé, sans contour jaune ni blanc ; les autres en relief non grisés.
4. Bandeau de titre cloné, croix plus petite que son bandeau (marge haut/bas), aucune bordure manquante.
5. Fenêtre dans le gabarit (≤ 75 % × 80 % téléphone, ≤ 1000 px PC), rien qui dépasse (zoom ×3 de chaque élément).
6. Une seule taille de police par rôle, texte de rareté à sa couleur, 11 px minimum ; l'objet est le plus grand élément de sa case.
7. Aucune flèche, aucun billet, aucune icône redessinés : PNG de Figma et vraies icônes ; aucune image de pack de temps.
8. J'ai relu toutes les demandes précédentes de Clément sur cet écran (vault + fiche) et rien ne revient.
9. Je n'ai changé que ce qui était demandé (avant/après montré) ; aucun design validé n'a bougé.
10. Pas de promotion, pas de Robux affiché sur les bulles, « Buy xN » et % à cheval comme validé ; achat impossible = alerte rouge après clic.
11. Mon avis (et celui de ChatGPT) est écrit, mais je ne dis pas « validé » : un sujet à la fois.
12. Ce que je n'ai pas vérifié (Play, téléphone réel) est dit dans le message.
- Avant d'envoyer un écran converti : **chaque bouton (prix, cadeau, CLAIM, onglets, croix comprise si Figma l'a) a son liseré blanc intérieur** (`rim_recipe`) ; oublié sur la boutique v26 le 15/12, Clément l'a vu tout de suite. Le liseré est un relief **à l'intérieur** de la face : il ne remplace jamais le contour noir extérieur ni le rebord sombre du bas (15/12). Il est fort **en bas** de la face et s'efface vers le haut (« contour blanc vers le bas », 15/12). Opacité modérée : côté fort à 60 % environ (transparence 0,40), jamais un blanc plein (« moins d'opacité », 15/12). Pas de bouton cadeau sur une offre qui ne s'offre pas (Server Luck).
- **Livraison fidèle (15/12, rapport L-919)** : on envoie à Cantin le script exact validé (commit, empreinte, version DEV vNNNN) et la capture du DEV comparée à la validée ; jamais « posé » sans cette preuve ; Ironix branche, il ne refait pas (`docs/claude/fidelite-prototypes/`).

## Références

- **Boutons validés** : `_Vault/UI/Boutons_valides.md` (recette, couleurs, ids Figma, images au nom du groupe). On y regarde : quel bouton cloner, les 5 couleurs validées (vert, bleu, rose-rouge, jaune or, violet Robux), le contour et le liseré.
- **Règles de l'outil** : `tools/clement/figma2roblox/REGLES_CLEMENT.md` (à relire avant tout rendu) ; contrôle final `figma2roblox/f2r_check_studio.luau`.
- **Barres de PV** : `_Vault/UI/Barres_style_PV.md`, exemple `References/Analyses_Jeux/BreakStealEgg_B_frames/b_oeuf_coups_30ips.jpg` ; capture validée `Captures/2026-12-13_UI022_v4/`.
- **Textes animés** : `_Vault/UI/Textes_animes_ouverture.md` (style de texte de l'ouverture, repris pour tout texte qui pop).
- **Figma « Steal a Shop — UI »** (pages Actuel, Actuals, Old, Videos) : boutique v9 `1168:4549`, cartes de boost `Actuals → Boutique`, Daily v22 `1085:4549`, Playtime v23 `1103:4549`, alerte de vol B `1143:4549`, pastilles d'events `1165:4549` (téléphone) et `1159:4589` (PC), admin v7 `1047:4549`, onglet enfoncé `1162:4572` (valeurs `1156:4549`), carte pub du tapis `1297:4549`.
- **Captures validées** : `Captures/2026-12-13_UI015_v9/` (récompenses), `Captures/2026-12-13_TUT002/planche_tut002_v4.png` et `Captures/2026-12-13_TUT002_v5/planche_TUT002_v5.png` (tuto), `Captures/2026-12-14_Tailles_ecran_v3/avant_apres_v3.jpg` (téléphone).
- **Références envoyées par Clément** : `References/UI/Snipe_for_Animals_2026-12-13/` (bandeau d'achat, barre de vitesse), `References/UI/Index/benchmark_index_animaux_clement_2026-12-14.png` et `benchmark_index_compagnie_clement_2026-12-14.webp` (Index), `References/UI/Pub_recompensee/reference_oeuf_espace_2x_vitesse_pub_1m35.png` (carte pub), `References/UI/Recompenses_reference_Clement/free_reward_like_favori_groupe_reference_13-12.webp` (Free Gift, jamais donnée à un générateur), `Videos/Benchmarks/2026-12-13_boutique_VIP_reference/vip_carte_reference.webp` (carte VIP), `Boutique_Robux_exemples_Clement_2026-12-15` (18 boutiques), `References/Jeux/Panneau_Ameliorations_2026-12-01/` (arbre d'améliorations).
- **Icônes d'argent et de vitesse** : les images de la boutique (Figma, page Actuals → Boutique) ; liasse plate validée `Icons/Manquantes_2026-12-13/_reference_billets_Clement_13-12.png`.

## Toujours

### Méthode
- **Il juge en vrai, dans le jeu** (13/12) : un écran n'est « fait » qu'après une capture dans le DEV à 844 × 390 comparée côte à côte à la maquette validée, jusqu'à « pixel perfect » ; on ne valide plus sur une maquette seule. Un écran validé se pose dans le DEV dans l'heure, sans attendre un gros lot (13/12).
- **Dire « dans le jeu » = Cantin n'a qu'à connecter, jamais refaire** (14/12).
- **Partir de ce qui existe** : cloner la fenêtre ou le bandeau validé, ne changer que ce qui est demandé (10/12 Index, 13/12 boutique v8.3 « une catastrophe », 15/12). Un correctif de logique ne change jamais un design validé.
- **Copier une référence = mesurer** : proportions en % d'écran, tailles relatives, position d'un texte par rapport au bord ; jamais de mémoire (15/12, « tu n'as pas vraiment regardé les images »). Pour la carte pub du tapis : copie au pixel de la carte de référence, seule l'icône change, textes en anglais (15/12).
- **Benchmark de plusieurs jeux Roblox montré avant de refaire un écran** (28/11) ; il juge « quand ça bouge » : mesurer apparition, scroll, survol, fermeture dans les vidéos de référence et montrer en mouvement (26/11).
- **Relire sa maquette contre toutes ses demandes sur cet écran** (vault + fiche), point par point, avant de la montrer ; ce qu'il a déjà dit ne revient jamais (13/12). Une critique ChatGPT ne doit pas re-changer ce que Clément a déjà corrigé et vu (13/12). L'avis de ChatGPT arrive avec chaque validation, mais seul Clément valide.
- **Un sujet à la fois** : un écran montré, validé, posé dans le DEV, puis envoyé à Cantin dans la liaison (13/12). « Dès que quelque chose est prêt, tu me le montres, je ne dois pas te demander » (14/12). Tout remontrer d'une repasse : « on n'a validé aucun UI » (14/12).
- **Toujours la vraie icône et le vrai asset** dans une maquette (trèfle `FX_Clover_Single`, vrai objet 3D, vraie caisse BOX_Z3, icônes ICON_), jamais un dessin provisoire ni « {PRICE} » (13/12).
- **Contrôle automatique avant envoi** : textes coupés = 0 (TextFits à 844 × 390, 844 × 421, 1920 × 1022), zoom ×3 de chaque élément (écarts, centrage, contours coupés), croix et boutons dans leur cadre aux 3-4 tailles (13-15/12).
- **Une récompense se montre vraiment** (15/12, Index) : image de ce que le joueur gagne et sa valeur exacte lue dans Config, jamais un simple mot ni une valeur inventée.

### Boutons et onglets
- **Une seule recette de bouton** façon Throw a Seed (17/11) : on clone un bouton validé (Shop vert, Index bleu, Upgrades rose-rouge, Display jaune or, violet Robux depuis le 28/11, verts de prix de la boutique), coins ≈ 6 %, contour noir, ombre avec son contour (11/12, 12/12 : le rebord garde son contour noir). Hold, Sell, Equip Best : boutons validés (28/11).
- **Texte centré sur la face du bouton, sans compter l'ombre** (13/12, redit deux fois) ; un titre se centre verticalement dans son cadre, un texte à côté d'une icône s'aligne sur elle (13/12).
- **Contour interne blanc (liseré) sur TOUS les boutons et onglets**, aussi les non choisis, recopié de la construction existante (14/12) ; contours noirs à l'épaisseur relative de ceux des boutons du HUD (14/12).
- **Tout ce qui est choisi = enfoncé « Moyen »** (onglets ET boutons de choix : titres, durées, filtres, THIS / ALL SERVERS) : ombre interne, face assombrie, descendue, plus d'ombre basse ; les autres restent en relief, sans voile ni grisé (14/12). Valeurs exactes dans REGLES_CLEMENT.md § « Onglet choisi ».
- **Pas assez d'argent : jamais de bouton grisé** ; le bouton reste normal et une alerte rouge apparaît après le clic (14/12, remplace « NEED $X » en rouge du 28/11).
- **Un refus = bouton rouge** (rose d'Upgrades validé) (26/11) ; pas de soleil sur les boutons verts d'achat (26/11).
- **Motif en croisillons discret** : variante C (opacité ½, carreaux ½) sur tous les boutons concernés (14/12).
- **Texte de rareté dans la couleur de sa rareté** (14/12). Une bordure complète sur chaque fenêtre et sur le haut du bandeau de titre (14/12).
- **Cadres et bandeaux rectangulaires** (coins presque droits), jamais arrondis, sauf la barre de chargement en pilule (13/12).
- **Onglets écartés** : jamais collés entre eux, jamais touchant le cadre de la fenêtre, jamais au-dessus d'un autre cadre ; chaque onglet avec son contour complet (13/12 « 3e fois », 14/12, 15/12 : rail à gauche sur une colonne). Rail d'onglets : une couleur par onglet, jamais deux voisins pareils (14/12).

### Fenêtres, titres, croix
- **Un seul bandeau de titre, cloné d'une fenêtre validée** (UI_Rewards / TRAIL SHOP / admin) : même police, hauteur, croix, largeur ; jamais redessiné (13/12). Titre à 0,55 du bandeau, centré ; le bandeau est collé à la frame du dessous et plus large qu'elle des deux côtés (15/12).
- **Croix** : jamais toute la hauteur du bandeau, réduite par le centre (≈ 0,62-0,72 du bandeau), à l'intérieur, centrée verticalement, 44 px de haut au moins pour le toucher ; une seule croix par fenêtre (13/12, 14/12, 15/12).
- **Tailles de fenêtre** (14/12, « Oui, réduis ») : ≤ 75 % de la largeur et ≤ 80 % de la hauteur au téléphone, ≤ 1000 px en PC, sous la barre Roblox, proportions verrouillées. Pour gagner de la place : réduire l'image ou les marges, jamais retirer un contenu validé (sous-titre, raretés, puce) (14/12).
- **Un panneau ouvert cache tous les autres UI, HUD compris** ; une fenêtre à la fois (26/11) ; sortir de la zone de la roue ou des récompenses ferme l'écran (12/12).
- **Alertes et bandeaux** (vol, Unlocked, ruban d'event) : en haut au centre, presque collés au bord, petits ; Unlocked agrandi de 25 % sur PC (14-15/12). Le bandeau d'achat descend du haut, reste 7 s, remonte (13/12).
- **Rien ne sort de son cadre** : bouton, icône, texte, contour de jour courant, rayons (sunburst dans la case, jamais par-dessus le contour) (13/12, 15/12). Un masque Figma coupe ses enfants.
- **Écarts égaux entre étages empilés** (carte VIP) mesurés à l'image, bas du bouton sans l'ombre (14/12).
- **L'objet est l'élément le plus important d'une case** (boutique, Index, alerte) : réduire textes et marges avant l'objet (15/12).
- **Textes** : une seule taille de police par rôle dans un écran (28/11) ; titres en Luckiest Guy, tout le reste en Montserrat Black, boutons compris (01/12) ; contours de texte à jointure ronde (13/12) ; 11 px minimum, aucun débordement, téléphone d'abord (07/11, 15/12) ; lignes de progression toutes à la même taille (14/12).
- **Barres (PV, progression, chargement du tapis)** : coins droits, fond bleu nuit, bord sombre fin, remplissage vert lime plus clair en haut, « x/y PV » blanc à contour sombre au milieu (13/12) ; barre de chargement en pilule avec le voleur au bout et le policier derrière (13/12, validée).
- **Barre de PV de la vitre** : sur la vitre à hauteur de frappe, de plus en plus nette en s'approchant (45 % loin, 70 % moyen, 100 % au contact, cachée au-delà de 20 studs), au-dessus du nom des joueurs, premier coup en 4 temps ; version v4 partout, boutiques des joueurs comprises (13/12).

### Écrans validés à garder comme modèles

Le détail écran par écran (boutique, récompenses, Index, admin, odds, améliorations, bandeaux, tuto…) est dans `valide.md` : le lire avant de toucher un de ces écrans.

## Jamais

- **Jamais un bouton inventé** : « Tu ne dois plus jamais m'inventer des boutons sans que je te le demande » (25/11). Un bouton n'existe que s'il fait une action ; pas de bouton qui répète un texte (NOT FOUND), pas de CLAIMED en plus de la coche (12/12, 14/12).
- **Jamais redessiner un visuel** : flèche, chevrons, particules, piles de billets, icônes = le PNG de Figma ou l'asset validé ; s'il manque, le demander à Clément (14/12). « Tu vas essayer d'imiter la flèche, on a dit que tu faisais plus jamais ça. »
- **Jamais changer un design, une couleur ou un contour validé** en changeant une logique : « pourquoi tu changes de couleur ? » (27/11), « pourquoi t'as changé, il était bien avant » (13/12). Une demande sur un écran ne change que ce qui est demandé, avant/après montré (10/12, Index).
- **Jamais de contour jaune ni blanc pour la sélection** (11/12 redit le 12/12, 14/12 : « ça fonctionne pas le contour jaune »).
- **Jamais « IA »** : arrondi partout (« fait très IA », 17/11), boutons différents d'un écran à l'autre, rond noir à bords arrondis pour un temps, rond vert avec coche (« catastrophique », 13/12), main jaune façon émoji (13/12), grand bandeau rouge plat en dégradé (14/12), carré à point blanc pour une étoile. Le gris à cadenas pour un prix trop cher (28/11).
- **Jamais une carte, un bouton ou un texte coupé ou à moitié visible** (« des boutons sont crop, vérifie avant de m'envoyer », 15/11 ; « certains textes sont crop », 14/12).
- **Jamais de fond de studs ni de fond blanc** derrière un objet ou un écran : fond transparent avec un noir peu opaque (25/11) ; notre fond noir avec de beaux contrastes (30/11) ; les studs seulement en faible opacité (12 %) sur la carte pub (15/12).
- **Jamais plusieurs tailles de police** dans un écran ; jamais un gros « + » d'achat (« une catastrophe », 28/11), le « + » reste petit comme celui du compteur de vitesse.
- **Jamais « Training »** côté joueur (07/12) ; jamais de bouton « View all tiers » ni de vue des paliers (08/12) ; jamais « aura » (retirées, 13/12), jamais de SKIP dans les tutos (13/12).
- **Jamais de « fausse » entrée** (porte, « OPEN 24/7 ») : voir `sas-modeles-map`.
- **Jamais de timer ou de chiffre superflu** : « un panneau dit une seule chose » (12/12) ; pas de pastilles numérotées ni de badge de zone ; l'alerte de vol sans temps ; jamais le maximum d'une chance (« ×3.40 LUCK », jamais « / ×5.00 », 10/12).
- **Jamais d'image de pack de temps** (badges 10 MIN / 1H / 3H) à la place des images propres (14/12) ; jamais un ID de Decal dans un ImageLabel.
- **Jamais un élément qui dépasse** : bouton de prix hors de son cadre violet, croix plus haute que son bandeau (15/12), onglet par-dessus un autre cadre (13/12), bandeau de titre plus étroit que la frame (15/12).
- **Jamais « Pawn shop » visible** : tout texte joueur dit SELL (14/12) ; les noms du contrat ne changent pas.
- **Jamais de promotion ni de prix barré** dans la boutique (15/12) ; jamais le nombre de Robux sur une bulle de vitesse (13/12).
- **Jamais valider sur capture de maquette seule** ; jamais dire « fait » sans capture dans le DEV à 844 × 390 (13/12).
- **Jamais de refonte d'un écran aimé** : l'Index refait en 3 colonnes avec rubans de mutation fut refusé (« il était beaucoup mieux avant, même sur téléphone », 10/12) ; le prêteur sur gages habillé sans demande (27/11).
- **Jamais de Highlight ni de forme Neon qui imite un halo** dans une UI ou une scène (13/12) ; les animations d'UI passent par des attributs lus par le code, aucun script dans l'UI.
- **Jamais deux lignes de texte qui se touchent après le passage dans Studio** (15/12, Playtime) : Studio monte tout texte à 13 px réels au moins ; prévoir les lignes à 17 px et espacées comme le Daily v16, et contrôler la capture du DEV au zoom ×3, pas seulement le rendu de l'outil.
- **Jamais d'onglets de zones dans l'Index** (15/12) : on fait défiler la liste pour passer d'une zone à l'autre.

## Validé

L'historique des versions validées (date, version, chemin) est dans `valide.md`, à côté de ce fichier : le lire avant de reprendre un écran déjà validé.
