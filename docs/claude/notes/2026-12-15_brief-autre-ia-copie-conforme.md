# Brief pour une autre IA : reprendre les prototypes de l'artiste « à l'identique » dans un jeu Roblox

Écrit le 15/12/2026 pour Cantin, qui le donne tel quel à une autre IA. Ce document se suffit à lui-même. Les chiffres viennent du dépôt du jeu au 15/12.

---

## 1. Ce qu'on te demande

Nous venons de changer notre façon de passer des prototypes visuels de l'artiste au jeu. Nous voulons ton avis critique **avant** de l'appliquer partout :

1. Trouve les **problèmes auxquels nous n'avons pas pensé** dans la nouvelle règle (§ 6), techniques ou d'organisation.
2. Dis si la règle est la bonne, ou s'il existe mieux.
3. Propose comment l'artiste pourrait **livrer ses prototypes** pour que la reprise soit la plus simple et la plus fidèle possible.
4. Dis comment **vérifier** que le jeu montre exactement ce que l'artiste a validé.

Format attendu au § 9. Sépare clairement ce que tu sais (doc Roblox officielle, avec lien) de ce que tu supposes.

---

## 2. Le jeu et l'équipe

- **Steal a Shop** : jeu Roblox (6 joueurs par serveur, jeu de type « Steal a … » mêlé de braquage). On casse la vitrine d'un magasin, on ouvre un colis sur place, on s'enfuit avec l'objet devant un vigile, on l'expose dans sa boutique pour gagner de l'argent par seconde.
- **Cantin** décide (état du jeu, valeurs, publication) et joue les tests.
- **Clément** est l'artiste. Il fait les modèles 3D, la map, toute l'interface, toutes les animations, les icônes et les effets. Il travaille avec son propre assistant Claude, qui écrit pour lui des scripts Luau exécutés dans Roblox Studio.
- **Ironix** est le développeur. Son assistant Claude (le « chef code », auteur de ce document) écrit le code du jeu en Luau strict, avec un serveur autoritaire : le client demande, le serveur décide de l'argent, des raretés et des chances.
- Trois places Roblox : **DEV** (travail), **TEST** (testeurs), **PROD** (le vrai jeu). Toute fonction nouvelle passe derrière un interrupteur, allumé d'abord dans le DEV seulement. En PROD, ce qui touche l'argent, les achats ou les sauvegardes ne s'allume qu'après un test humain réussi.
- Le code vit dans un dépôt git (`src/`), relié à Studio par **Script Sync**. Les modèles et l'interface vivent dans la place Studio, sous la responsabilité de Clément. Règles de séparation : Clément ne touche jamais `src/`, l'assistant du développeur ne change aucun visuel, et aucun script n'est laissé dans l'interface ni dans un modèle.

---

## 3. Ce que Clément livre (exactement)

Il y a cinq sortes de livraisons. Le dossier `tools/clement/` du dépôt contient **468 scripts** écrits par l'assistant de Clément.

1. **Modèles, map, animations, sons** : posés par lui dans la place DEV, rangés et nommés selon un contrat de noms (§ 4). Le code les retrouve par tags et par noms. Pas de problème de fidélité : le jeu montre l'objet qu'il a posé.
2. **Écrans d'interface** : il dessine une maquette (dans Figma ou en image), puis un script « constructeur » (13 fichiers `f2r_ui_*_pret.luau`) bâtit le ScreenGui dans Studio, avec les bons noms d'éléments, désactivé. Quand il valide l'écran en jeu, il le renomme à la place de l'ancien. Le code remplit et anime ces écrans par leurs noms.
3. **Prototypes et démos (le cœur du problème)** : 36 scripts (`*_demo.luau`, `*_proto.luau`, `*_apercu.luau`, `*_preview.luau`). Chacun est un script **lancé à la main dans la barre de commande de Studio, en mode Edit (sans lancer le jeu)**. Il construit une scène temporaire (un dossier `_PROTO_*` dans Workspace, un écran dans `CoreGui`) et joue l'effet avec des **données d'exemple** :
   - `gain_proto.luau` : un panneau de 5 boutons (TREADMILL, CASH PAD, OFFLINE…) ; chaque bouton montre un « +$1.2K » qui surgit au-dessus d'un présentoir, puis une case qui vole jusqu'à l'argent du HUD, qui sursaute. Montants d'exemple.
   - `colis_ouverture_v22_demo.luau` (1 712 lignes, sa dernière version validée de l'ouverture d'un colis) : rythme, caméra, caisse qui blanchit, compteur de chance (« LUCK ») avec « PERFECT » à chaque appui réussi, index des objets qui défile, « 1 IN N » qui roule, titre de poids, mutations, neuf sons choisis, fondus. Il se lance par `_G.VFX015_DEMO("Or")` avec trois cas figés (« Commun », « Or », « Grosse ») et des appuis simulés. Il vérifie qu'il tourne dans la place DEV en mode Edit, écrit dans `CoreGui` et vise un magasin écrit en dur (la Supérette de la zone 1). Il lit déjà nos vrais réglages (`Config/Rarities`, `Config/Items`, les modules de poids et de chances), et son en-tête dit : « en production, le serveur fait le tirage ».
   - D'autres : sensation de poursuite (`feel2_proto`), animations de toute l'interface (`ui_feel_proto`), mouvement des objets exposés (`collect_motion_proto`), flash de l'argent (`cash_flash_demo`), chaînes de l'antivol (`antitheft_proto`), effets des mutations (`mutations_proto`), vitrine qui éclate (`vitre_creuse_prototype`), inventaire, arbre d'améliorations, cartes de boutique, réglages…
4. **Films** : il enregistre ses démos (mp4) comme référence du rendu voulu.
5. **Planches et valeurs** : images de référence avec couleurs écrites dessus (exemple du 15/12 : une couleur par bulle payante, avec l'arc-en-ciel décrit point par point).

Il a aussi des **règles de goût** écrites, par domaine (interface, ouverture, modèles, animation…), qu'il tient lui-même.

---

## 4. Ce que nous faisions jusqu'ici (côté code)

- **Contrat de noms** : un dossier `src/shared/Contract/` liste les tags, attributs, noms d'écrans et noms d'éléments que le code lit. Un vérificateur (ContractChecker) signale en rouge, à chaque lancement du jeu, un nom obligatoire absent.
- **Pour un prototype, nous le RECODIONS.** Le développeur lisait la démo, en recopiait les **valeurs** (durées, courbes, tailles, couleurs) dans nos fichiers de réglages (`Config/ChaseFeel`, `Config/UiMotion`…), puis écrivait **son propre code** qui joue l'effet sur les vrais écrans et les vrais objets, avec les vraies données du serveur. Le commentaire du code cite souvent le prototype (« valeurs reprises de `feel2_proto.luau` »). **15 prototypes au moins** ont été traités ainsi, dont plusieurs vus en permanence par chaque joueur (animations de l'interface, gains qui volent, flash de l'argent, objets exposés, sensation de poursuite).
- **Replis construits par le code** : quand un élément de Clément manque, le code construit souvent un remplaçant gris ou doré (exemple : une bulle de vitesse « de repli » dessinée en code). C'est pratique pour avancer, mais c'est encore du visuel inventé côté code.
- **Nos tests automatiques (« bancs »)**, hors de Roblox, sur une fausse API, vérifient **notre** code : noms trouvés, valeurs, comportement. Ils ne vérifient **pas** que l'écran ressemble à la démo de Clément.
- Nous découpons le travail entre plusieurs agents IA, chacun dans sa copie du dépôt. Un agent qui ne voit que la démo et son brief interprète.

**Pourquoi nous recodions** (raisons réelles, pas des excuses) : les démos jouent des données fausses alors que le serveur doit décider ; elles utilisent ce qui n'existe qu'en Studio (`CoreGui`, mode Edit, positions en dur) ; une démo suppose un seul joueur et un PC rapide ; et nos règles séparent strictement « Clément fait le visuel » et « le code est à Ironix ». Il y avait aussi un réflexe de développeur : réécrire « proprement » plutôt que reprendre.

---

## 5. Le problème constaté

- À chaque reprise, Cantin et Clément voient **« une grosse différence »** entre la démo validée et le jeu. Le 13/12, un audit de Clément en jeu a relevé une série d'écarts entre ses maquettes validées et le jeu (timings, tailles, effets absents ou différents).
- L'ouverture des colis en est à sa **quatrième démo** (v11, v12, v16, puis v22b). Les formules de la v11 avaient été recopiées dans notre code ; le rendu en jeu n'a jamais été jugé identique.
- Chaque écart coûte un aller-retour : Clément joue, filme, écrit la liaison, le développeur corrige, Clément rejoue.
- Le recodage multiplie les sources de vérité : la démo, nos réglages, notre code et les replis, qui dérivent séparément quand Clément fait évoluer sa démo.

---

## 6. La nouvelle règle (décidée par Cantin le 15/12)

**Un prototype visuel validé par Clément est recopié tel quel dans le jeu (« copie conforme »), jamais recodé.**

- Son fichier est copié dans `src/` comme module client.
- Seul un **adaptateur mince** le modifie, et chaque ligne changée porte un commentaire `-- ADAPT <numéro de demande> : <raison>`. Liste fermée de ce qu'il a le droit de changer :
  1. l'écran passe de `CoreGui` (interdit en jeu) à l'interface du joueur (`PlayerGui`) ;
  2. la scène se pose là où l'action a lieu (le magasin du joueur), pas à un endroit écrit en dur ;
  3. les cas figés sont remplacés par les vraies données envoyées par le serveur ;
  4. les entrées simulées sont remplacées par les vraies (ici, les réussites d'un mini-jeu de crochetage) ;
  5. on retire ce qui ne sert qu'à Studio (contrôle « DEV en Edit », mode d'essai, mesures de films, dossiers `_PROTO_`) ;
  6. les `require` pointent vers les modules du jeu.
- Tout le reste (valeurs, durées, sons, couleurs, caméra, ordre) reste **identique au caractère près**.
- Un **banc** compare son fichier et le nôtre ligne à ligne : toute différence hors des blocs `ADAPT` le fait échouer.
- Quand Clément change sa démo, on recopie son fichier et on remet l'adaptateur.
- Comme toute fonction neuve : derrière un interrupteur, d'abord dans le DEV ; quand il est coupé, l'ancien comportement reste exactement le même.

Premier cas en cours : la cinématique d'ouverture des colis v22b. En parallèle, un audit compare les 36 prototypes au code du jeu et classe chacun : garder, corriger une valeur, passer en copie conforme, ou demander à Clément.

---

## 7. Les limites que nous voyons déjà

- **Données** : une démo affiche ce qu'elle veut ; en jeu, la chance, le tirage et le poids viennent du serveur, et le client ne doit rien décider (sinon : triche).
- **Studio seulement** : `CoreGui`, le mode Edit, `_G`, `CaptureService`, des chemins en dur dans la map.
- **Téléphone** : un prototype peut créer beaucoup d'instances ou travailler à chaque image ; invisible sur le PC de Clément, ruineux sur un téléphone.
- **Plusieurs joueurs** : deux ouvertures en même temps, un joueur qui meurt ou se reconnecte pendant l'effet, un autre joueur qui regarde la scène.
- **Cohabitation** : le module recopié doit partager la caméra, le HUD et les sons avec le reste du jeu (d'autres contrôleurs bougent aussi la caméra ou cachent le HUD).
- **Code inconnu** : le fichier de Clément devient du code de production que le développeur n'a pas écrit (style, typage strict `--!strict`, erreurs non gérées, fuites d'objets, connexions jamais coupées).
- **Fidélité réelle** : même avec le même code, le rendu peut différer à cause du contexte (éclairage du vrai magasin, personnage, réseau, taille d'écran).

---

## 8. Questions précises

1. Quels risques avons-nous oubliés (sécurité, performances, réseau, `StreamingEnabled`, préchargement des sons et des images, `ResetOnSpawn`, « animations réduites », accessibilité, mémoire) ?
2. La « copie conforme + adaptateur » est-elle la bonne granularité ? Vaut-il mieux que **Clément écrive directement ses prototypes comme des modules jouables en jeu** (par exemple une fonction `Play(données)` avec un fournisseur de données d'exemple à part, sans `CoreGui` ni chemins en dur), pour qu'il n'y ait plus d'adaptateur du tout ? Si oui, quel gabarit lui donner ?
3. Comment vérifier automatiquement que le jeu montre la même chose que la démo : comparaison d'images capturées aux mêmes instants, enregistrement des propriétés (positions, tailles, transparences, sons joués) au cours du temps, autre chose ?
4. Qui « possède » le fichier recopié ? Clément ne touche pas `src/`, et le développeur ne doit pas modifier son visuel. Comment organiser les mises à jour sans conflit (copie automatique depuis `tools/clement/` vers `src/`, banc de comparaison, revue) ?
5. Faut-il repasser en copie conforme les 15 prototypes déjà recodés, ou seulement ceux où un écart est visible ? Selon quel critère ?
6. Les replis visuels construits par le code (quand un élément manque) : faut-il les supprimer, ou les garder comme filet de sécurité invisible en temps normal ?

---

## 9. Format de ta réponse

- **Problèmes oubliés**, classés du plus grave au moins grave, chacun avec la conséquence concrète et la parade.
- **Ton avis sur la règle** du § 6 : à garder, à changer (et comment), ou à remplacer.
- **Gabarit proposé pour les prototypes de Clément** (structure du fichier, ce qu'il doit contenir et ne pas contenir), avec un court exemple en Luau.
- **Méthode de vérification** de la fidélité, réaliste pour une petite équipe.
- Pour chaque affirmation sur Roblox : lien vers la doc officielle, ou « supposé ».

---

## 10. Résultat de l'audit (rendu le 15/12 au soir, après l'écriture des § 1 à 9)

Rapport complet dans le dépôt : `docs/claude/notes/2026-12-15_audit-copie-conforme.md` (35 prototypes, écarts prouvés avec fichier:ligne des deux côtés).

- **La plupart des écarts sont voulus et datés** : après chaque prototype, Clément ou Cantin ont redécidé des valeurs dans la liaison. Recopier aujourd'hui un ancien prototype **défairait ces décisions**. Aucun ancien prototype ne justifie une copie conforme ; seule la nouvelle ouverture v22b en fait l'objet.
- La « grosse différence » vue en jeu vient surtout de trois choses :
  1. **des effets jamais branchés** : l'animation de changement d'onglet (`Motion.Swap`, écrite mais jamais appelée depuis le 11/11), l'éclat et la pièce du tapis doré, le halo du curseur des réglages, les retours d'action de l'inventaire ;
  2. **des valeurs mal reprises** : l'inclinaison de « RUN! » (environ 0,83 aller-retour par seconde au lieu de 2,2), la montée de la musique de tension (2 s au lieu de 0,6), les paillettes de la vitrine (10 valeurs), un balancement d'écran ;
  3. **un bug** : le badge antivol flotte devant la boîte au lieu de coller à l'objet.
- Décompte : 10 « à corriger », 2 « à demander à Clément » (plus des questions secondaires sur 9 autres), 14 « à garder », 9 sans objet (aperçus, modèles posés par lui, anciennes ouvertures).

Question supplémentaire pour toi : la règle du § 6 doit-elle préciser qu'elle s'applique **au dernier prototype validé**, et qu'une décision écrite plus récente (dans notre liaison) l'emporte sur le prototype ? Comment tenir à jour, pour chaque prototype, la liste des décisions qui l'ont modifié, pour que personne ne recopie une version périmée ?
