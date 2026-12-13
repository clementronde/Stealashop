# Critique ChatGPT des 5 maquettes d'UI de la nuit (13/12/2026)

Agent DA et benchmarks. Une seule conversation ChatGPT (Work, GPT-6.3 Astra, réflexion Moyen), 5 envois, un par planche : https://chatgpt.com/c/6b1de711-a2bc-83ed-8df0-95eeda7a7d44

Méthode : contexte du jeu et mission en anglais dans un `.txt` joint (p1 à p5), avec la planche. Les planches Admin et Boîte aux lettres montraient des pseudos : j'ai envoyé des copies où les noms sont masqués (fichiers temporaires, pas dans le dépôt). Aucune image d'un autre jeu envoyée.

Réserve : ChatGPT note toujours large (7,5 à 8/10 ici ; il avait noté 9,2 à une ouverture que Clément a jugée « une catastrophe »). Ses notes ne valent rien. Ses sources sont des wikis de fans et des pages BIG Games, non vérifiées par moi (confiance 2). Sert à trouver des écarts, pas à valider.

Règles de Clément utilisées pour trier : coins presque droits ; boutons validés seulement ; pas de fond blanc ni de contour blanc sur l'onglet choisi ; vraies icônes (jamais d'émoji ni de dessin provisoire) ; pas de textes ni de flèches en plus (« un panneau dit une seule chose », 12/12) ; pas de pastilles numérotées ; texte d'événement sans fond ; écrans validés le 13/12 (Admin v5, Boîte aux lettres, Événements v4) : on ne les change pas sans raison forte.

---

## 1. Récompenses v4 (UI-015)

**Ce qui marche (ChatGPT, d'accord)** : le gros Giant Diamond donne une raison de rester 60 min ; 6 petites cartes + 1 grande = bonne hiérarchie ; vert = à prendre, cartes sombres = déjà prises ; la vraie Golden Graphics Card rend le cadeau concret.

**Corrections retenues, classées**
1. **Cadeau gratuit : le groupe est l'action principale, like et favori sont des invitations.** Les trois cartes ont le même poids, le joueur croit les trois obligatoires pour une seule récompense (risque de départ immédiat). Règle de Clément du 12/12 : le groupe seul débloque. On joue sur la taille et la couleur de JOIN, sans étiquette « OPTIONAL » (pas de texte en plus). De plus, LIKED! et FAVORITED! avec coche ne se vérifient pas : à ne pas présenter comme des preuves.
2. **Cibles tactiles.** Les boutons CLAIM font environ 17 px de haut sur la maquette 844×390, bouton de fermeture et icônes Daily / Playtime / Free Gift serrés. La règle du projet est 44 px minimum sur téléphone. À mesurer sur la vraie échelle Roblox, mais à retoucher.
3. **Ce qui est prêt passe avant l'attente.** Quand une carte est prenable, « NEXT GIFT IN 4:12 » est le texte le plus visible. Remplacer ce texte (pas en ajouter un) par « 1 GIFT READY » en vert, sans émoji.
4. **Agrandir d'environ 50 % les petites illustrations de récompense** et alléger les cartes (jalon, objet, valeur ; le compte à rebours seulement sur la prochaine carte et sur le diamant). Cohérent avec « 1 heure = montrer l'objet ».
5. **Un seul point rouge « ! » par onglet** (deux points rouges côte à côte = fatigue d'alerte). Clément a déjà demandé de redessiner le point d'exclamation.

**Écartées**
- Fond blanc, « contour blanc et fond clair sur l'onglet choisi » : écarté (plus jamais de contour blanc sur l'onglet choisi, 12/12).
- « Déplacer NEXT UPDATE hors de la fenêtre » : écarté, le compte à rebours de la mise à jour est voulu (UI-017).
- « Message de persistance en bas de la fenêtre » : écarté (pas de texte en plus).
- « Agrandir la fenêtre à 600×340 » : à ne pas faire d'office, la fenêtre suit sa règle de taille fixe sur téléphone ; on règle la taille des boutons, pas celle de la fenêtre.
- Gros bouton CLAIM ALL en bas : proposition seulement, à valider (nouveau bouton ; Clément demande des boutons validés).
- Émoji cadeau : écarté (vraies icônes).

**Risque téléphone (ChatGPT)** : fausse obligation des 3 actions sociales ; petits CLAIM et croix ; textes de 9 à 12 px avec gros contours ; alertes multiples.

---

## 2. Index v2 (IDX-001)

**Ce qui marche** : grille 4×2 lisible ; deux progrès (23/83 et 5/13) ; trois états clairs (à prendre, pris, silhouette) ; anneau doré sur la zone choisie ; CLAIM ALL avec compteur ; animation de claim (+$ et +vitesse).

**Les 4 remarques de Clément, avis de ChatGPT**
- **Zone 2 avec un canard et un ballon** : ChatGPT confirme que ça casse le thème même en provisoire. Retenu : mettre les vrais objets pirates de `Config/Items`, jamais de jouets en maquette.
- **Icônes des onglets** : confirmé, ballon / éclair / diamant ne disent pas la zone. Retenu : une icône par zone qui montre le thème. **Proposition de ma part** : réutiliser les colis de zone `BOX_Z1` à `BOX_Z6` déjà validés (vraies icônes, déjà dans le jeu).
- **Les « · »** : ChatGPT dit de les garder. **Écarté pour lui, retenu pour Clément** : on les retire (Clément a aussi demandé « sans le point » sur le ruban d'événements). « MINI MART / MINI MART · KIOSK » répète le nom : un seul sous-titre, sans point.
- **« ZONE PRIZE +WRENCH »** : confirmé, on dirait un bouton désactivé. Retenu : la vraie icône de la clé à molette, grande, avec un état verrouillé tant que la zone n'est pas finie et un état prenable ensuite ; un libellé court au plus (pas de phrase en plus).

**Corrections retenues, classées**
1. Prix de zone lisible (voir ci-dessus) : c'est la raison de finir une zone.
2. Icônes d'onglets de zone qui disent le thème, objets pirates réels.
3. **Chiffres de CLAIM ALL cohérents.** Vue D : 4 cartes à prendre sur la page 2/2 mais « CLAIM ALL (5) ». Décider : le total est celui de la zone (les 2 pages), et vérifier les nombres de la maquette.
4. **Silhouettes plus grandes** (de 50 %) sur les cartes verrouillées : la zone 2 ressemble à un écran désactivé (6 cartes noires identiques).
5. **Vitesse permanente plus visible** : l'icône de chaussure et « +94 » sont minuscules ; la vitesse est ce qui motive le plus. Agrandir l'icône et les montants, garder l'animation de la vue C. Pas de phrase d'explication dans l'en-tête.
6. Septième onglet (parchemin ?) sans identité : lui donner une vraie icône.

**Écartées**
- « DISCOVER ITEMS FOR CASH & PERMANENT SPEED » en en-tête : écarté (pas de texte en plus).
- Pastilles numérotées sur les onglets de zone : écarté (« revois les numéros sur les UI », 12/12).
- Fond clair de couleur de rareté derrière les silhouettes : écarté (fond noir) ; révéler la rareté avant la découverte : proposition à trancher, pas à poser d'office.
- « NOT FOUND YET » remplacé par un indice écrit : proposition seulement (texte en plus).
- Garder les « · » : écarté (voir plus haut).

**Risque téléphone** : montants de 5 chiffres petits ; zones mostly silhouettes ; motivation de la vitesse non dite ; croix rouges en double avec CLAIM ALL.

---

## 3. Panneau Admin v5 (UI-019) — validé par Clément le 13/12

**Ce qui marche** : bandeau rouge qui distingue l'outil ; plusieurs multiplicateurs lancés d'un coup ; événements indépendants avec temps ; stats lisibles (valeur, champ, GIVE) ; annonces façon chat.

**Corrections retenues, classées**
1. **Éviter l'action globale par erreur.** « ALL SERVERS » est collé à « LAUNCH EVENT » et déjà sélectionné par défaut sur la maquette. Par défaut « THIS SERVER », et une confirmation qui répète la configuration avant un lancement global. Sécurité d'abord : une erreur touche toute l'économie en PROD. (Nouvel élément, donc à annoncer à Clément.)
2. **Remplacer « Ready. » par un retour utile** (« x2 LUCK STARTED », « $1.5M GIVEN »), bouton grisé après l'envoi. Remplace une ligne existante, n'ajoute rien. Appui technique : la diffusion entre serveurs de Roblox (MessagingService) est « au mieux » : un « envoyé » ne prouve pas que tous les serveurs l'ont reçu (source Roblox, à confirmer par Cantin).
3. **Sondage : voter sans le chat.** `!vote A` dans le chat exclut les joueurs sans chat (vérification d'âge de Roblox) et oblige à taper en jeu sur téléphone. Proposition : A à D cliquables pendant la durée du sondage. C'est un point réel, mais c'est un nouvel écran : **proposition à valider** par Clément.
4. **RESET collé à TITLES** et visuellement banal : l'isoler et demander une confirmation. Ne change pas les couleurs validées.
5. **Tester tous les champs avec le clavier ouvert en paysage** (montants, sondage). À faire en test, pas à redessiner.

**Écartées**
- Renommer GO / ON / STOP en TRIGGER / START / STOP : écarté, Clément a validé ce vocabulaire (« événements cumulables, GO, ON, STOP »).
- Onglets inactifs en bleu marine et onglet choisi en bleu vif, « vert réservé aux actions » : écarté (boutons validés seulement).
- Dégradé foncé derrière les annonces : écarté (Clément veut du texte blanc sans fond).
- Regrouper la navigation en LIVE / PLAYERS / DANGER : écarté (restructure un écran validé ; l'isolement de RESET suffit).
- Les annonces de 7 s trop courtes : à ne pas changer (durée voulue).

**Risque téléphone** : touches voisines qui changent l'économie ; clavier qui cache les champs ; texte blanc sur décor clair ; vote impossible sans chat.

---

## 4. Boîte aux lettres UI-020 — jugée « top » par Clément le 13/12

**Ce qui marche** : formulaire direct (2 types, un message, un bouton) ; compteur de 300 signes ; cohérent avec le reste ; SEND grisé quand le champ est vide.

**Corrections retenues, classées**
1. **BUG et IDEA : l'état choisi doit se lire.** Vue 1 : IDEA (vert foncé) ressemble à un bouton désactivé ; vue 2 : les deux semblent actifs. Utiliser le signe de choix déjà validé dans l'Index (anneau doré), jamais un contour blanc.
2. **Zone de texte plus haute** (environ 66 px aujourd'hui) et clavier : tester en paysage avec le clavier Roblox ouvert, garder le brouillon si on ferme.
3. **Confirmation d'envoi plus visible** : la phrase verte « THANKS! » est petite sous un champ vide. Agrandir la phrase et l'état vert, sans ajouter de bouton DONE ni SEND ANOTHER (pas de boutons en plus).
4. **Texte d'aide qui dépend du type** (BUG : « What happened? », IDEA : « What should we add? ») : remplace le texte d'aide actuel, n'ajoute rien. Version de jeu, appareil et zone joints automatiquement : **à transmettre à Cantin** (côté code, rien à dessiner).

**Écartées**
- Refaire la plaque de boutique autour de l'emblème, l'éclairer, des emblèmes à débloquer : **écarté**. Clément a décidé le 13/12 de **retirer la plaque entièrement** (nom, revenu et vie de la porte sont déjà dans le billboard). À signaler : la vue « après » de la planche montre encore un emblème sur la plaque, ce qui contredit cette décision.
- Marqueur « YOUR SHOP » : hors sujet de cet écran.
- Icônes de bug et d'ampoule : seulement si de vraies icônes existent ; pas de dessin provisoire.
- Boutons DONE / SEND ANOTHER / TRY AGAIN : écartés (textes et boutons en plus).

**Risque téléphone** : clavier qui cache le message ; brouillon perdu à la fermeture ; IDEA pris pour désactivé ; confirmation ratée.

---

## 5. Événements v4 (UI-016) — validé par Clément le 13/12 (« good »)

**Ce qui marche** : trois temps (ruban, pastille, bulle) ; centre de l'écran libre pendant les courses ; vraie icône du trèfle ; ×2 toujours visible ; bulle sombre cohérente avec le jeu.

**Corrections retenues, classées**
1. **Plusieurs boosts à la fois.** Le panneau Admin lance déjà Luck, Cash et Speed ensemble ; la maquette ne montre qu'une pastille. Dessiner la rangée de 2 à 3 pastilles (vraies icônes, ×2 / ×3 en bas à droite de chacune) qui s'étend vers la gauche, avec un seul ruban pour un lancement groupé. Clément l'a demandé (« pareil pour luck et cash »).
2. **Pastille trop près du bouton de saut sur téléphone.** Sur la vue téléphone, le trèfle est juste au-dessus du bouton de saut : un saut raté ouvre la bulle en pleine course. Monter la pastille de 30 à 40 px (échelle 844×390), garder un écart d'environ 20 px.
3. **Temps restant sous la pastille : à trancher avec Clément.** Le 12/12 il avait écrit « l'icône en bas avec le temps restant dessous ». La v3 puis la v4 ont mis le temps seulement dans la bulle, et il a validé la v4. ChatGPT trouve que le temps caché fait gaspiller le boost. Je ne le pose pas : proposition à lui soumettre.
4. **Bulle : lire d'abord l'effet (« ×2 LUCK »), puis le nom de l'événement.** Les petites lignes sont petites sur téléphone. Fermeture au toucher ailleurs ou après environ 4 s, une seule bulle à la fois (comportement, pas visuel).
5. **Entrée du ruban** : petite animation d'apparition, puis le ruban rétrécit vers la pastille ; un son court (à passer à l'agent son, SON-008). Proposition d'animation, le visuel validé ne change pas.

**Écartées**
- Fond sombre translucide, étincelles dorées et nouveau texte « DOUBLE LUCK! » sur le ruban : écarté (Clément veut un ruban sans fond, texte de la couleur de l'événement ; v4 validée).
- Ruban de 3,5 à 4 s au lieu de 10 s : écarté (10 s validé).
- Émoji trèfle, émoji argent et chaussure : écarté (« toujours la vraie icône »).
- Compte à rebours qui devient jaune puis pulse sous 30 s : proposition seulement (dépend de la décision 3).

**Risque téléphone** : tap raté près du saut ; boost gaspillé faute de voir le temps ; texte vert sur décor vert (v4 : contour noir épais, à contrôler sur le vrai décor) ; plusieurs boosts qui collent aux commandes.

---

## Où ChatGPT s'est trompé

- Il propose plusieurs fois des changements d'un écran déjà validé par Clément (vocabulaire GO / STOP, couleurs des onglets, fond des annonces, durée du ruban, plaque de boutique). Tous écartés.
- Il garde les « · » alors que Clément les refuse.
- Il aime les emojis et les textes d'aide : contraire à « vraies icônes » et « pas de textes en plus ».
- Ses comparaisons nomment Pet Simulator 99, Bee Swarm, Steal a Brainrot, Fisch, Grow a Garden : plausibles, mais je n'ai pas ouvert les pages.

---
---

# Passe 2 (13/12/2026) : Admin v6, alerte et police, barres PV, bandeau d'achat, Récompenses v5, Index v3

Agent DA et benchmarks. Même conversation que la passe 1 (https://chatgpt.com/c/6b1de711-a2bc-83ed-8df0-95eeda7a7d44), GPT-6.3 Astra, réflexion Moyen, 5 envois, un par planche, dans le même ordre que la demande. Contexte du jeu redonné à chaque envoi (`.txt` joint avec la planche). Copies temporaires avec noms masqués pour l'Admin (pseudos et collègues), l'alerte (pseudo d'exemple) et les Récompenses (nom du groupe). Aucune image d'un autre jeu envoyée. Zone de saisie vidée, onglet fermé.

Réserve : cette fois il ne donne plus de note sur 10, mais il « approuve » presque tout et cite des wikis de fans non vérifiés par moi (confiance 2). Il avoue lui-même ne pas avoir pu vérifier les panneaux privés de Steal a Brainrot et de Grow a Garden. Les minutages et les tailles en px sont des valeurs de départ, pas des mesures.

Règles de Clément utilisées pour trier (lignes du 12 et du 13/12) : une seule recette de barre, vert lime, coins droits (UI-022) ; pas de texte ni de bouton en plus (« un panneau dit une seule chose ») ; boutons validés seulement ; plus de contour blanc sur l'onglet choisi, l'anneau doré de l'Index est le signe de choix ; pas de « · » ; sons : pas de note qui monte (sauf les billets), pas de couches ; écrans validés le 13/12 (Admin v5, boîte aux lettres, événements v4, barre de PV) ; Free Gift : le groupe seul débloque.

## P2-1. Panneau Admin v6 (UI-019)

**Ce qui marche** : préréglages qui remplissent les lignes sans lancer ; fiche joueur avant la modération ; journal, bans temporaires, UNBAN ; interrupteurs lisibles ; compte à rebours de redémarrage.

**Corrections retenues, classées**
1. **Confirmation avant tout ce qui est global ou destructif** (redémarrer tous les serveurs, bannir, lancer un boost « ALL SERVERS », interrupteur global, reset). Il propose une fenêtre unique réutilisable (annuler bleu, confirmer rouge, boutons validés) et « THIS SERVER » par défaut. Même demande qu'en passe 1 : c'est une **proposition** à valider par Clément (nouvel élément).
2. **Éloigner les boutons dangereux, grossir les cibles.** RESTART ALL sous JOIN, KICK et BAN 7 DAYS à environ 5 px, FOREVER dans la rangée des durées, flèches de la caméra trop petites. Écart d'au moins 12 px entre KICK et BAN, FOREVER à part, flèches de la caméra à 48 px. Ne change ni couleur ni vocabulaire.
3. **Texte secondaire de 13 à 14 px minimum sur téléphone** (MAIL, LOG, CODES, SWITCHES tournent autour de 9 à 11 px) avec un contour plus fin sur les petites lignes, et un **résultat utile à la place de « Ready. »** (déjà retenu en passe 1).
4. Lignes en plus, plus faibles : étiquette BUG / IDEA sur chaque message de la boîte aux lettres (la donnée existe dans le formulaire) ; « SAT 16:00 » du compte à rebours à distinguer de la date enregistrée du 18/12 (incohérence réelle de la planche).

**Écartées**
- Menu en 4 catégories (PLAYERS / LIVE / COMMUNITY / SYSTEM), onglets bleu #294761 et bordure dorée : écarté. Restructure un écran validé, déjà refusé en passe 1 ; couleurs d'onglets validées.
- Retirer « ROBUX SPENT » de la fiche joueur : écarté (Clément a retenu la fiche joueur, « tout est top »).
- Barre d'état avec boutons RESTORE / STOP / UNBAN : boutons en plus, proposition seulement.
- Bande « cible » de 48 px sur MODERATE : nouvel élément, proposition seulement.
- Renommer les interrupteurs (AdminAbuseThemes) : seulement si Clément veut ; ce sont les noms de `Config/Features`.

**Risque téléphone** : mauvais ban à un pouce ; redémarrage global par erreur ; changement d'économie non voulu ; texte trop petit pour la boîte aux lettres et le journal.

## P2-2. Alerte de braquage et bloc de police (UI-021)

**Réponses aux deux questions**
- **L'alerte pousse-t-elle à défendre ?** Pas assez. Le plus gros texte est le nom du voleur, l'ordre « HIT THEM! » est la plus petite ligne. Elle attire l'attention, elle ne dit pas quoi faire d'abord.
- **Le tic crée-t-il assez de tension ?** Le tic visuel est assez fort (jaune 1,18 puis rouge 1,30). Ce qui manque : le son, et un moment net à 0 (début de la poursuite).

**Ce qui marche** : voile rouge sur les bords sans masquer le centre ; flèche ; bloc lisible avec le chiffre gros ; passage orange puis rouge à 3 s ; courbe avec dépassement.

**Corrections retenues, classées**
1. **Hiérarchie du bandeau : l'action d'abord.** Ordre « défends » (HIT THEM!) plus gros que le nom du voleur, qui devient la ligne secondaire. On réordonne les mêmes textes, on n'en ajoute pas.
2. **Deux alertes en même temps : les mettre côte à côte** en haut (bloc de police à gauche du bandeau, un seul groupe centré, environ 68 px du haut en 844 × 390), au lieu de l'empiler. Aujourd'hui le bandeau descend jusqu'à environ 245 px, en travers de la vue pendant la fuite. Garder les deux tiers bas de l'écran libres.
3. **Compte à rebours sans ambiguïté et fin nette.** « POLICE 9 » peut se lire « 9 policiers » : ajouter le « s » au chiffre (9s) sans autre mot. À 0, un dernier coup (impact court) et la sirène de la poursuite, sans phrase. Aussi : la courbe de la planche se stabilise vers 0,35 s alors que le brief dit 0,25 s : à aligner.
4. Flèche plus grande (environ 56 px, jaune, contour sombre) qui suit le voleur ; une flèche au-dessus de sa tête reste une idée à valider (le code surligne déjà le voleur).
5. Voile : fort 0,15 s, puis 18 % avec pulsation lente, bord de 45 à 55 px au plus.

**Écartées**
- « DEFEND YOUR SHOP! », « RUN BACK! », « POLICE ARE CHASING YOU! » : écartés (textes en plus ; Clément : « le bloc tic et pas le texte »).
- Tic de plus en plus aigu (vitesse ×1,08) et deuxième tic une demi-seconde après (6 dB plus bas) : écarté. Note qui monte et sons en couches, deux refus de Clément. Le son va à l'agent son (SON-008) avec ces règles ; seule idée gardée : un seul tic par seconde, plus marqué dans les 3 dernières.
- Trois couleurs d'ambre à rouge : à garder comme aujourd'hui (jaune puis rouge), pas de troisième étage.
- Sirène à deux notes qui se répète après 3 s : au son d'en décider avec ses règles (pas d'aigu, pas de couches).

**Risque téléphone** : se sentir impuissant (on ne sait pas où courir) ; vue masquée en pleine fuite ; confusion entre l'alarme de la boutique et le tic de la police (deux rouges) ; trajet de retour plus long que le vol depuis la zone la plus éloignée (à tester avec Cantin).

## P2-3. Barres au style barre de PV (UI-022)

**Ce qui marche** : coins droits, une seule recette ; dégradé lime plus clair en haut ; texte centré sur toute la barre ; flash blanc de la part perdue ; plus de tenons sur le fourgon.

**Corrections retenues, classées**
1. **Lisibilité sur téléphone.** Les barres de la colonne téléphone sont petites ; le contour noir épais mange la hauteur des chiffres. Cibles proposées en 844 × 390 : vitre et porte environ 170 × 26 px, texte 16 px ; antivol 150 × 24 ; chargement 280 × 26 ; rebirth 220 × 28 ; fourgon 200 × 32. Texte à 60 à 65 % de la hauteur, contour de 1,5 à 2 px. Tailles des billboards inchangées (règle de la fiche UI-022) : à lire comme une cible à mesurer, pas à appliquer d'office.
2. **Rebirth : « x / y » en argent** au lieu de 50 % (comme la règle « x/y PV » de Clément). Aussi « /10 HP » partout pour les portes.
3. **Coups rapprochés : fusionner les traînées blanches et ne faire trembler que le conteneur** (le chiffre reste fixe) ; marges intérieures identiques sur toutes les barres (la rangée 2 a des marges plus larges). Pas de changement visuel de la recette.

**À trancher avec Clément (ne pas poser d'office)**
- **Couleurs selon les PV restants** (vert, jaune, rouge-orange à 25 %). C'est la correction que ChatGPT juge la plus utile. Mais la règle du 13/12 est « remplissage vert lime » pour toutes les barres, l'exemple de Clément (2/10 PV) reste vert. Proposition à lui soumettre, pas retenue.

**Écartées**
- Barre d'antivol en bleu : écarté (une seule recette verte).
- Flash de 45 ms et tremblement de ±2 px : écarté, la planche du 30/11 garde 0,2 s et 3 px.
- Impulsion ×1,06 à 25 % de PV : proposition liée à la décision de couleur.

**Risque téléphone** : chiffres illisibles sur un décor qui bouge ; vitre presque cassée encore verte ; antivol pris pour des PV ; tremblement qui brouille le chiffre.

## P2-4. Bandeau « tu peux acheter » (UI-018)

**Ce qui marche** : proche de Snipe for Animals et de Throw a Seed (carte en haut, ruban de couleur, prix, BUY vert, croix) ; rubans bleu, orange, rose qui séparent trail, arme, zone ; entrée de 0,25 s ; ouvre la boutique sur le bon article ; absent pendant une poursuite ou une ouverture.

**Corrections retenues, classées**
1. **Règles de fréquence** (comportement, à donner à Cantin) : jamais deux bandeaux de suite à moins de 30 s ; la croix coupe cet article pour la session ; une boutique ouverte sans achat le coupe 5 min ; jamais d'empilement ; si plusieurs articles sont prenables, la zone passe avant l'arme, puis le trail. Valeurs de départ, pas des mesures de jeux.
2. **Priorité avec les autres alertes du haut de l'écran.** Un vol sur la boutique ou le bloc de police retire le bandeau tout de suite ; 2 s d'attente après une poursuite ou une ouverture ; pas pendant qu'on porte un objet volé, qu'on défend sa boutique, ou qu'une autre fenêtre est ouverte.
3. **Sécurité des doigts sur téléphone.** Croix environ 46 px, BUY 48 px de haut, 8 px entre les deux ; pas de touche prise pendant les 0,25 s d'entrée ; carte un peu moins haute (le bas arrive vers 180 px d'après la planche).

**À trancher** : l'icône de chaussure sur la carte « NEXT ZONE » (Pirate Port) fait croire à un gain de vitesse ; remplacer par le colis de la zone (`BOX_Z2`, vraie icône) est une proposition. Le prix de la zone est une vitesse (L-820), la chaussure est peut-être voulue.

**Écartées**
- Rubans renommés « TRAIL AVAILABLE! », « UPGRADE AVAILABLE! » : écarté (titres validés, pas de texte à changer).
- Durées de 4, 5 et 6 s selon la catégorie, fondu à la sortie : écarté ; une seule durée de 6 s mesurée sur Snipe. Si on simplifie, ChatGPT dit 5 s : à noter, pas à poser.
- Ligne de bénéfice sous le nom : écarté (texte en plus).
- Son de découverte de 0,12 s : à passer à l'agent son seulement.

**Risque téléphone** : fatigue de notifications (on économise pour un gros achat) ; tap de la croix raté ; carte qui gêne la vue ; barre orange qui laisse croire que l'offre disparaît pour toujours ; icône de chaussure trompeuse.

## P2-5. Récompenses v5 et Index v3 (contrôle après corrections)

### A. Récompenses v5
**Bien corrigé (selon lui, d'accord)** : le groupe domine la fenêtre Free Gift ; plus de coches de preuve sur LIKE et FAVORITE ; « GIFT READY! » passe avant l'attente ; CLAIM à environ 44 px au lieu de 17 ; le diamant reste l'élément fort.
**Manque encore ou régression** : un CLAIM plus grand serre l'illustration de la carte « Zone box ».

**Corrections retenues, classées**
1. **JOIN en vert lime validé, LIKE et FAVORITE restent bleu ciel.** Les trois boutons ont le même bleu : un enfant croit les trois obligatoires. Pas d'étiquette « OPTIONAL » (texte en plus).
2. **Barre de progression : remplissage proportionnel entre deux jalons**, au style barre de PV (UI-022). La barre paraît remplie à environ 41 % alors qu'on est à environ 26 % de l'heure (si les jalons sont espacés de façon égale, le dire en les alignant sur le temps réel).
3. **Cibles et onglet choisi.** Croix à 46 px, onglets de droite à 50 px, anneau doré de l'Index sur l'onglet choisi (le signe de choix déjà validé, jamais de contour blanc), points rouges seulement quand quelque chose est prenable. Contrôler aussi la **largeur** : ChatGPT calcule environ 500 px ; la règle de fenêtre sur téléphone du projet est 580 px.

**Écartées** : étiquette OPTIONAL ; remplacer « NEXT UPDATE IN 2d 04h » (voulu, UI-017) ; messages « RESETS IN… » (texte en plus) ; bouton CLAIM ALL à la place de la phrase du bas (bouton en plus, à valider) ; carte entière cliquable (comportement, bien, à noter pour Cantin).

### B. Index v3
**Bien corrigé** : zone 2 avec ses vrais objets pirates ; prix de zone lisible (vraie icône, cadenas, condition) ; silhouettes plus grandes ; animation de claim avec deux gains ; anneau doré.
**Manque encore** : vitesse permanente encore minuscule (chaussure et « +94 ») ; cartes inconnues sans indice ; portée de CLAIM ALL floue ; icônes de zone encore proches une fois assombries.

**Corrections retenues, classées**
1. **Le prix de zone est plus petit qu'un seul objet** : 4,7 K$ pour finir la zone, alors qu'une carte donne 25 K$ et 13,3 K de vitesse. Si ces chiffres sont vrais, la zone complète récompense moins qu'un objet. **À faire vérifier par Cantin dans `Config`** ; si ce sont des valeurs de maquette, les remplacer par les vraies. Agrandir aussi l'icône du prix (environ 36 à 42 px).
2. **Vitesse permanente plus visible** : agrandir la chaussure et le montant, même couleur de vitesse partout (carte, claim, compteur). Pas de phrase d'en-tête « CASH + PERMANENT SPEED » (écartée).
3. **CLAIM ALL : un périmètre clair et un seul effet.** « CLAIM ALL (3) » sur la zone 1 et « (2) » sur la zone 2 laissent croire à une action de zone alors que le mot dit « tout ». Choisir : total de toutes les zones ou compteur par zone, puis **une seule animation de gain cumulé** au lieu de trois qui se chevauchent. Retirer le point rouge collé au bouton (le compte suffit).
4. Icônes d'onglets assombries trop proches : éclaircir les onglets non choisis (environ 75 à 80 %) sans toucher à l'anneau doré.

**Écartées** : « · » à rétablir (il l'a redit ; Clément les refuse) ; indice écrit sous les cartes inconnues : proposition, rareté révélée seulement si Clément le veut ; « CASH + PERMANENT SPEED » ; remplacer « NOT FOUND YET ».

**Risque téléphone** : Récompenses : fausse obligation des trois actions, progression pas claire, petites cibles, trop de minuteurs ; Index : récompense de zone décevante, vitesse permanente ignorée, noms longs, CLAIM manqués.

## Où ChatGPT s'est trompé (passe 2)
- Il propose encore de restructurer l'Admin (menu en 4 catégories, nouvelles couleurs d'onglets), déjà refusé en passe 1.
- Il remet des textes en plus (DEFEND YOUR SHOP!, RUN BACK!, OPTIONAL, POLICE ARE CHASING YOU!, CASH + PERMANENT SPEED) et rétablit les « · ».
- Pour le son de la police, il propose une note qui monte et deux tics en couches : contraire aux goûts de Clément.
- Il veut des barres rouges et jaunes selon les PV et bleue pour l'antivol : contraire à la règle « vert lime » du 13/12.
- Son « 41 % » de la barre des Récompenses et ses tailles en px sont calculés sur des planches réduites : à mesurer avant d'agir.

---
---

# Passe 3 (13/12/2026) : améliorations v2, boutique Robux v8, Fortune Vault cassée, boutique de joueur sans plaque

Agent DA et benchmarks. Même conversation que les passes 1 et 2 (https://chatgpt.com/c/6b1de711-a2bc-83ed-8df0-95eeda7a7d44), GPT-6.3 Astra, réflexion Moyen, compte Work, 4 envois, un par planche, dans l'ordre de la demande. Contexte du jeu redonné à chaque envoi (`.txt` joint). Images envoyées : planche d'états UPG-001 + vue téléphone Defense ; planche v7/v8 + 2 vues téléphone (VIP, Speed) ; les 4 rendus Blender de la Fortune Vault ; la planche avant/après de la plaque, **copie avec le pseudo masqué** (« PLAYER », fichier temporaire hors dépôt). Aucune image d'un autre jeu. Zone de saisie vidée, onglet fermé.

Réserve : plus de note sur 10, mais il approuve beaucoup et cite des wikis de fans, BIG Games et la doc Roblox, non vérifiés par moi (confiance 2). Il dit lui-même ne pas pouvoir vérifier l'interface de Steal a Brainrot. Ses distances, tailles en px et minutages sont des valeurs de départ, pas des mesures. Sur la Fortune Vault il juge des rendus fixes : la casse animée reste à voir en jeu.

Règles de Clément utilisées pour trier (12 et 13/12) : une seule recette de barre, coins droits ; boutons validés seulement ; pas de texte ni de bouton en plus ; pas de « · » ; plus de contour blanc sur l'onglet choisi, anneau doré de l'Index = signe de choix ; plaque des boutiques retirée entièrement (13/12) ; Quick Unlock et Carry Speed refusés ; boutique Robux v7 validée ; sons sans note qui monte et sans couches ; VFX sans formes de halo (13/12) ; décor : briques à tenons et ombrage en L, or terne dans le décor ; échelle de prix validée (L-807) ; Fortune Vault « se casse pour montrer les caisses au sol » (12/12).

## P3-1. Améliorations v2 (UPG-001)

**Ce qui marche (d'accord)** : liste plate de 3 onglets bien adaptée au téléphone (les 4 lignes Defense tiennent sans défilement) ; « valeur actuelle puis suivante » lisible d'un coup ; cases de niveau au style barre de PV ; 4 états distincts, MAX propre ; gros bouton de prix à portée du pouce.

**Corrections retenues, classées**
1. **Niveaux plus lisibles sur téléphone.** Cases d'environ 21 × 9 px, « LV 2/5 » autour de 11 à 12 px. Cible : cases 22 × 11 px avec 3 px d'écart, « LV » à 13-14 px, contour fin (1 à 1,5 px) sur les petits textes, trame en pointillé atténuée d'environ 30 % derrière les chiffres. Même recette de barre, rien de nouveau.
2. **États « trop cher » et « fermé » trop sombres.** Le voile noir de 50 % rend « 7,7 M » et la condition de déblocage difficiles à lire. Cible : voile de 32 à 38 %, prix à 85-90 % de blanc, condition de déblocage opaque. On garde les mêmes textes (« OPENS AFTER DOOR HP LV 1 »).
3. **Solde d'argent visible dans l'en-tête** (zone vide entre le titre et la croix, environ 160 × 36 px, icône d'argent existante). Pourquoi c'est vrai chez nous : la règle « un panneau ouvert cache le HUD » masque le compteur, et le joueur compare 3 prix sans voir son solde. **Proposition à valider** (nouvel élément).
4. **Noms flous** : ADRENALINE (30 % de quoi ?), BOX LUCK, OFFLINE TIME, et QUICK GRAB 1 s vers 0,9 s lu comme une baisse par un enfant. À ne pas renommer d'office : demander à Cantin ce que font vraiment ces capacités. À noter : QUICK GRAB et BAT STUN sont des propositions de la planche, pas des capacités validées.
5. **Retour d'achat** (cases qui se remplissent, valeur qui gonfle, quelques étincelles lime, un son court) et **verrou anti-double-tap** pendant la réponse du serveur : comportement pour Cantin ; pas de fenêtre de confirmation. Point rouge d'onglet seulement quand une capacité devient prenable.

**Écartées**
- Bordure dorée sur une ligne « recommandée » : écarté. L'anneau doré est le signe de choix de l'Index, on ne le réutilise pas pour autre chose. Une recommandation (prérequis d'abord) reste une idée à trancher, sans la poser.
- Info-bulles de deux lignes, « NEED $2.3M MORE » au toucher, « NEEDS DOOR HP LV 1 » en jaune pâle : écartés (textes en plus ou changés ; couleur nouvelle).
- Renommer ADRENALINE en ESCAPE SPEED, BOX LUCK en CRATE LUCK, etc. : seulement après réponse de Cantin.

**Risque téléphone (ChatGPT)** : dépense regrettée faute de voir son solde ; bénéfice flou ; condition de déblocage illisible ; double achat sur réponse lente ; point rouge qui ne veut plus rien dire.

## P3-2. Boutique Robux v8

**Ce qui marche** : v8 plus organisée ; VIP bien identifiable (couronne, titre doré, fond violet) ; paliers 3 colonnes, 2 colonnes, pleine largeur pour les packs d'argent ; boutons cadeau violet et prix lime bien distincts ; prix lisibles sur les deux vues téléphone. **Régression vue par lui et que je confirme sur la planche** : les petits packs de v8 ont l'illustration coupée sur le bord gauche, alors que v7 les centrait.

**Réponses aux deux questions**
- **La carte VIP donne-t-elle envie ?** Visuellement oui. Faiblesses : les 4 avantages sont de petites pastilles (11 à 12 px sur téléphone) sous une grande illustration, avec un grand vide violet entre la couronne et le titre. Incohérence de valeur à signaler à Clément (ne pas poser) : VIP à 249 R$ donne +10 % de revenu, alors que 2X CASH à 299 R$ le double.
- **L'ordre des sections maximise-t-il les ventes sans agressivité ?** Il propose : Gamepasses, Starter Pack, Cash, Speed, Boosts, puis Exclusive Crate en dernier (l'aléatoire d'abord serait trop de pression pour des 9-14 ans). **Écarté** : la v7, avec la caisse exclusive en tête, est validée, et la caisse exclusive est une demande de Clément du 12/12. À ne pas reclasser sans lui.

**Corrections retenues, classées**
1. **Cotes de la caisse exclusive lisibles.** Il cite la règle de Roblox sur les objets aléatoires payants (cotes affichées avant l'achat, y compris quand une chance payante les modifie). **À faire vérifier par Cantin dans la doc Roblox avant la PROD** (source : create.roblox.com/docs/production/monetization/paid-random-items ; je ne l'ai pas ouverte). Sur la planche, les pourcentages de la caisse font environ 11 px : texte à 14 px au moins, icônes de 44 px. Pas de bouton « VIEW ODDS » en plus : agrandir ce qui existe.
2. **Dire ce que contient un pack.** « +21,6 K / 3 HOURS OF SPEED / +91 % MORE » ne dit pas si c'est une vitesse permanente, un boost temporaire ou un entraînement équivalent. Et « +199 % MORE » se lit comme un bonus en plus. Remplacer les mots existants (pas d'ajout) après avoir lu `Config` : probablement un montant de vitesse permanent (demande de Clément du 12/12). **Boosts de chance verrouillés** : « REQUIRES ×2 » cache un coût cumulé (149 puis 548 puis 1 547 R$ si l'achat est séquentiel) ; à vérifier avec Cantin si le verrou exige un boost actif ou un achat.
3. **Écart cadeau / achat de 4 px sur téléphone** : 8 à 10 px pour ne pas offrir par erreur. **Petits packs** : remettre l'illustration entière et centrée comme v7. **Pastilles VIP** : 14-15 px au moins, en 2 × 2 si besoin (mêmes 4 avantages, mêmes icônes).
4. **Hauteur et défilement.** Liste de v8 environ 40 % plus haute que v7 ; titres de section de 65 px à environ 45 px, écarts de 12 à 16 px. Entête vert qui commence à environ 20 px de haut, dans la zone des boutons Roblox : à mesurer sur la vraie fenêtre (la croix est à droite, donc sans doute sans gêne).
5. Starter Pack : le compte à rebours doit être vrai et ne jamais repartir (règle Roblox sur l'urgence factice) ; comportement pour Cantin.

**Écartées**
- Réordonner les sections (voir plus haut), raccourcis de navigation « PASSES · CASH · SPEED · BOOSTS » (boutons en plus, avec des « · » que Clément refuse), bouton VIEW ODDS (bouton en plus), mots « ACTIVE », « INCOME », « PERMANENT » ajoutés partout (textes en plus, sauf dans la correction 2).
- Emblème doré de boutique comme avantage VIP : écarté, la plaque et son emblème sont retirés (13/12). Autre cosmétique pour le VIP : idée pour plus tard.
- Retirer les pourcentages pour les enfants : option à tester, pas à poser.
- Prix : il juge l'échelle cohérente avec les hits (VIP à 499 R$ dans Steal a Brainrot, d'après un wiki de fans) ; échelle validée par Clément (L-807), rien à changer.

**Risque téléphone** : achat mal compris (vitesse permanente ou temporaire) ; coût cumulé des boosts ; cadeau envoyé par erreur ; trop de défilement pour atteindre un pack à 19 R$ ; pastilles VIP trop petites.

## P3-3. Fortune Vault qui se casse

**Réponses aux questions de Clément**
- **La casse est-elle assez spectaculaire ?** Pas encore, sur ces rendus fixes. Il y a assez de destruction, mais la composition cache le trésor : la roue dorée tombée (vue de dos, elle ressemble à un disque plein) et un grand panneau d'acier en diagonale se placent devant l'ouverture. Ordre voulu : « quelque chose d'énorme vient de casser », puis « il y a une fortune dedans », puis « je peux y courir ».
- **Voit-on bien les caisses ?** Les caisses des étagères oui (rose, orange, rouge, la boîte beige). **Celles du sol non** : petites, pâles, cachées par les débris en vue de face ; en vue de dessus le sol paraît vide, et l'objet pâle ressemble à un lingot décoratif. Le mur doré du fond paraît plus précieux que les caisses à prendre. Je confirme sur les rendus.

**Ce qui marche** : roue dorée immense qui dit « coffre-fort » ; contraste entre l'acier froid dehors et l'intérieur chaud ; échelle à côté du perso R15 qui fait « événement » ; façade qui se brise en pièces plutôt que de disparaître.

**Corrections retenues, classées**
1. **Dégager l'ouverture au centre** : passage libre d'au moins 8 studs, grosses pièces envoyées vers les côtés, roue qui tombe de profil sur le côté (rayons visibles), collisions des débris décoratifs coupées tout de suite. **Faces noires** sur certaines pièces cassées (rectangles qui ressemblent à une matière manquante) : acier sombre ou cassure ombrée à la place. Contrôle sur la planche : elles sont bien noires, à retoucher.
2. **Caisses au sol plus grosses et plus lisibles** : environ 2,2 à 2,6 studs de large, 1,6 à 2 de haut, placées 2 à 3 studs derrière la porte, en arc ou en triangle décalé, légèrement tournées (8 à 15°), couleurs de rareté saturées. Or vif réservé à l'objet à prendre, mur du fond en or terne (#A78639), acier gris-bleu, sol bleu nuit. Estimation de lisibilité sur téléphone : environ 45 px de large à 15 studs, 22 px à 30, 17 px à 40. Léger flottement de 0,12 à 0,18 stud pour les caisses à prendre seulement.
3. **Casse en trois temps** : annonce (fissures de lumière chaude, 2 ou 3 éclats), impact (la porte part, lumière de l'intérieur qui monte), révélation (poussière qui retombe, caisses qui se posent, quelques étincelles aux couleurs de rareté), le tout en 1,5 s au plus, un peu de poussière (ParticleEmitter). Secousse de caméra de 0,10 à 0,16 stud pour ceux qui sont près, nulle de loin : **proposition à valider**, pas posée.
4. **Façade intacte plus reconnaissable** : le bâtiment dit « sécurité » plus que « fortune » (toit plat, murs gris vides). Il propose toit central surélevé, deux piliers d'angle, retrait de l'acier autour de la porte, côtés en 3 panneaux. **À retoucher selon la règle map** : le rendu est en blocs lisses, sans tenons ni ombrage en L ; la règle du 29/11 demande des briques à tenons partout. Le reste : propositions de forme, à montrer à Clément avant de toucher.
5. **Lisible de loin** : un contraste net entre façade fermée grise et intérieur chaud ouvert ; gros fragments qui passent sur la silhouette du toit ; débris générés en local, à densité réduite avec la distance (téléphone).

**Écartées**
- « Petit son de trésor de trois notes qui montent » et « impact métallique avec une couche grave » : écartés (note qui monte et sons en couches, deux refus de Clément). Le son va à l'agent son avec ses règles.
- Balayage de lumière autour de la roue toutes les 4 à 6 s, « lueur » en général : écarté (règle du 13/12, pas de halo ; si on le veut, une vraie lumière, à décider).
- Emblème sculpté (trois lingots) à la place de la plaque dorée : idée de forme seulement ; plaque et emblème de boutique ont été retirés des boutiques de joueur, ce n'est pas la même chose, mais à ne pas poser sans Clément.
- Flash de FOV de 2 à 3° : proposition seulement.

**Risque téléphone** : récompense cachée au moment exact où l'on l'attend ; caméra bouchée par la roue et les panneaux de près ; paiement décevant (peu de petits objets pâles) ; mur doré pris pour la récompense ; débris qui coûtent du temps de calcul à 6 joueurs ; coffre pris de loin pour un bâtiment inaccessible.

## P3-4. Boutique de joueur sans plaque

**Ce qui marche** : retirer la plaque supprime le doublon avec le billboard ; le billboard dit l'essentiel en un seul endroit ; la bande bleue est une grande surface qui se repère de loin ; le $/s lime ressort sur le fond bleu nuit ; la place libre laisse les objets exposés faire le spectacle.

**Réponses aux questions**
- **« Ma boutique », d'un coup d'œil ?** Comme boutique oui, comme la mienne seulement à moitié : il faut lire le pseudo. Surtout en fuite. Comme les 6 boutiques partagent la même architecture, tout dépend d'une couleur de façade différente par joueur.
- **Billboard lisible sur téléphone ?** Pseudo oui, revenu un peu petit, **vie de la porte (10-11 px, texte bleu à gros contour) limite**. Il estime la marge à environ 5 px sous la barre Roblox de 58 px, trop juste quand la caméra bouge.
- **La bande bleue vide fait-elle inachevée ?** Un peu, surtout sur PC (environ 42 % de la hauteur du bâtiment).

**Corrections retenues, classées**
1. **Une couleur de façade par propriétaire.** Retirer la plaque rend les 6 boutiques plus difficiles à distinguer si la bande est bleue partout. À contrôler : les parcelles ont-elles déjà 6 couleurs ? Si oui, c'est réglé ; sinon, c'est la correction la plus utile. 6 teintes proposées : bleu, rose, orange, violet, menthe, jaune (valeurs de départ). Les mêmes sur le tapis intérieur et les accents.
2. **Billboard** : porte à 13-14 px (aujourd'hui 10-11), $/s à 15 px, contour fin de 1 à 1,5 px sur le texte secondaire, pseudo long coupé par « … » au lieu de réduire la police ; marge de 12 à 16 px sous la barre Roblox (billboard vers Y = 72 à 76 px sur 844 × 390). Même couleurs de santé que les barres (UI-022). **À arbitrer** : la règle « vert lime pour toutes les barres » du 13/12 ; ici c'est un texte, pas une barre, donc cyan clair gardé.
3. **Bande bleue : un relief sans écriture** : section plus sombre, en retrait de 0,15 à 0,25 stud, briques à tenons et ombrage en L, 75 à 80 % de la largeur, vitre jamais gênée. Pas de nom ni de logo. À montrer à Clément avant de toucher la façade.
4. Billboard en 3 états selon la distance (complet de près, pseudo et revenu seuls au milieu, rien de loin) : **proposition** à tester, nouvelle logique.
5. Ne pas masquer le billboard avec les alertes du haut (police, vol, annonces) : repli des infos secondaires quand elles se chevauchent.

**Écartées**
- « YOUR SHOP » à la place du pseudo sur son propre billboard (en jaune #FFE34D) et flèche 3D au-dessus de la boutique quand on porte un objet : **propositions à valider**. Le marqueur « YOUR SHOP » a déjà été classé hors sujet en passe 1, et il s'ajoute à la repose guidée du L-826 (repère au sol et invite). Ne pas poser d'office.
- Fond du billboard #101321 à 94 % : valeurs de départ, ne change pas les couleurs validées.
- Reprendre un emblème ou une plaque : écarté (décision du 13/12).

**Risque téléphone** : retourner à la mauvaise boutique pendant une poursuite ; vie de la porte illisible ; 6 billboards sombres qui se chevauchent ; alertes du haut qui cachent le billboard ; façades toutes pareilles.

## Où ChatGPT s'est trompé (passe 3)
- Il reclasse la boutique Robux (caisse exclusive en dernier), alors que la v7 est validée et que la caisse exclusive est une demande de Clément.
- Il remet des textes et des boutons en plus (NEEDS DOOR HP LV 1, NEED $2.3M MORE, VIEW ODDS, raccourcis « PASSES · CASH · SPEED · BOOSTS », YOUR SHOP).
- Il réutilise le signe de choix doré (ligne recommandée) pour autre chose.
- Pour le son de la Vault : trois notes qui montent et une couche grave, contraires aux goûts de Clément.
- Il propose un emblème doré de boutique pour le VIP, alors que plaque et emblème sont retirés.
- Il regarde des rendus fixes : « pas assez spectaculaire » ne vaut pas verdict sur la casse animée.
