# Publier le DEV en PROD depuis Studio : synthèse et recommandation (13/12/2026)

Demande de Cantin (13/12) : publier régulièrement depuis Studio, avec un contrôle automatique avant et un retour arrière fiable, sans toucher au travail de Clément. Étude en lecture seule : rien n'a été déplacé, supprimé, créé ni publié.

Détails et sources :
- `2026-12-13_atelier-inventaire.md` : ce qui peut quitter le DEV, les preuves que le jeu n'en dépend pas, les tailles.
- `2026-12-13_release-manager.md` : les 13 contrôles, l'architecture, l'estimation.
- `2026-12-13_publication-secours-essai-packages.md` : la solution de secours, Roblox, les packages et le protocole d'essai E0 à E9.

## 1. La solution recommandée pour le quotidien

**DEV propre + Atelier + contrôle automatique + « Publier sous ».**

1. **DEV propre.** Le brouillon part dans une 2e place privée de l'univers DEV, « Atelier » :
   - environ 1 024 000 objets sur 1,2 million : `MapBackups` (846 400), les 9 dossiers « _ » de ServerStorage (122 600), `Previews` (9 900), les 8 `MapBackup_*` et `_Sauvegarde_*` de `ServerStorage/Assets` (44 900), `PLOT_Treadmill_Casino_import` ;
   - `_INBOX_CLEMENT` est vidé avant chaque publication ;
   - le jeu ne lit aucun de ces dossiers (preuves dans l'inventaire, § 3) ;
   - la place DEV passerait d'environ 30 à 57 Mo (estimation) à environ 7 à 8 Mo, la taille mesurée des copies nettoyées du 11/12.
2. **Contrôle automatique.** Cantin dit « je publie ». Claude lance le Release Manager en V0, sans plugin :
   - un script local contrôle git, les bancs, les interrupteurs et les offres PROD, calculés hors Studio ;
   - Claude lit la place DEV par le MCP, en lecture seule : identité, code Studio = git (empreintes), dossiers de travail, scripts suspects, modèles indispensables ;
   - il note la version PROD en ligne (retour arrière) ;
   - il rend un rapport à 4 états : réussi, avertissement, bloquant, **impossible à vérifier** (toujours affiché).
3. **Publication.** Cantin fait « Publier sur Roblox sous… » vers la PROD depuis la session DEV.
4. **Après.** Claude vérifie que la PROD a bien reçu une nouvelle version (la destination ne peut pas se vérifier avant) et l'écrit dans `docs/claude/publications.md`. Puis on redémarre les serveurs.

**Secours**, quand le DEV n'est pas propre (travail de Clément à moitié posé dans `Map`) :
1. Save to Roblox with Notes ;
2. Window > Version History > ⋮ > Open Local Copy ;
3. nettoyage automatique de cette copie ;
4. Publish As vers la PROD ;
5. fermer sans enregistrer, car Studio bascule sur la PROD.

Le nettoyage refuse d'agir au moindre doute. Garde-fous : `InstanceFileSyncService:GetAllInstances()` vide (aucun lien Script Sync), pas de session Team Create, place qui n'est pas le DEV. Cette voie n'est pas prouvée : elle passe d'abord par l'essai E3.

## 2. Ce qu'il faut de Clément

- **Son accord pour déménager** les candidats vers l'Atelier, du plus petit au plus gros, `MapBackups` en dernier. Avec :
  - les 7 brouillons de `RBX_ANIMSAVES` liés à des rigs qui partent ;
  - `MaterialService` copié dans l'Atelier ;
  - `PLOT_Treadmill_Casino_import` déplacé entier (il contient un `PackageLink`).
- **Une habitude** : le brouillon dans l'Atelier (ou le LAB), seulement le travail fini dans `Map`. Prévenir Cantin s'il a un travail en cours au moment d'une publication.
- **Vérifier les rôles sur le Creator Hub** : il faut à Cantin « Publish experiences » (ou « Edit and publish » sur la PROD). Le simple « Edit experiences » ne permet pas « Publier sous ». Le compte de ce Studio a le rôle `Admin` (254). Le rôle `Dev` apparaît au rang 1 dans l'API, ce qui est à regarder.
- **À ne jamais déplacer** : `Workspace/Greybox` est du jeu (les 6 `ZoneGate`, 8 des 22 `NightPatrol`). Il faut aussi garder `AnimRigs`, `RBX_ANIMSAVES` et les 4 dossiers de code.

## 3. Les gestes de Cantin à chaque publication

1. Dire « je publie » à Claude, puis lire le rapport. Un rouge arrête tout. L'impossible est dit.
2. Prévenir Clément si nécessaire, puis vider `_INBOX_CLEMENT` s'il contient quelque chose.
3. Dans Studio, sur le DEV : **Fichier > Publier sur Roblox sous… > Steal a Shop > place de départ > Écraser**.
4. Dire « publié ». Claude vérifie la nouvelle version de la PROD et l'écrit au journal.
5. Creator Hub > Restart servers for updates. Claude peut le faire si une clé `universe:write` existe.

**Retour arrière** : Creator Hub > PROD > Version History > restaurer la version notée au geste 1 > publier > redémarrer les serveurs. Une restauration ne publie pas toute seule.

## 4. Limites techniques

- La destination de « Publier sous » ne se vérifie pas avant : seulement juste après, et la version de retour est notée avant.
- Le Release Manager ne fait jamais `require` du code du jeu dans le DEV, sinon il verrait les Id DEV et mettrait des rouges faux. Tout ce qui vient du code se calcule sur git.
- Le contrôle des bancs sera rouge au départ : des bancs vérifient encore « PROD coupé, DEV allumé », ce qui n'a plus cours depuis la règle DEV = PROD. Il faut les remettre à jour, ou que Cantin signe une liste d'échecs connus.
- Sans clé Open Cloud en lecture seule sur la PROD, les versions et la mise en vente des produits développeur sont « impossible ». Cantin lit alors le numéro dans Version History.
- Le plugin (V1) reste incertain : celui de « V1 candidate » n'a jamais marché chez Cantin. On commence sans plugin, par le MCP.
- Packages : un bug ouvert marque « modifiés » ceux qui ont des textures, ce qui est le cas des magasins. On commence par un seul écran d'UI, puis un seul magasin. Jamais la map entière, ni de code dans un package.
- Les animations et sons du groupe entre univers sont réparés côté Roblox depuis le 19/05/2026, mais à contrôler dans l'essai.
- La taille exacte de la place DEV n'est pas mesurée : un « Enregistrer dans un fichier » une fois suffit.
- Open Cloud et Lune restent écartés : les limites sur les unions, `SurfaceAppearance`, etc. sont toujours dans la doc.

## 5. Temps réellement gagné

- **Aujourd'hui** (11/12) : Play de contrôle, enregistrement local (1 à 3 min), réouverture dans un 2e Studio (2 à 3 min), nettoyage et comparaison par Claude (5 à 10 min), publication, redémarrage. Environ **20 à 30 min** et deux fenêtres Studio, avec le risque de publier une copie mal nettoyée.
- **Demain** : contrôle automatique (2 à 3 min, Cantin lit seulement), publication, vérification, redémarrage. Environ **5 à 8 min**, sans copie locale.
- **Gain** : environ **15 à 20 min par publication**, soit à peu près 1 h à 1 h 30 par mois avec une mise à jour par semaine et quelques correctifs. Le vrai gain est la **sûreté** : contrôles toujours faits de la même façon, version de retour toujours notée, plus de nettoyage à la main.
- **Coût de mise en place** :
  - V0 du Release Manager : 13 à 16 h de code ;
  - plugin facultatif : 8 à 11 h de plus ;
  - déménagement vers l'Atelier : 1 à 2 h côté Clément ;
  - essai E0 à E9 : environ 1 h 30 de gestes pour Cantin et Clément.
- **Rentabilité** : en temps pur, plusieurs mois. On le fait pour la fiabilité.

## 6. Ordre proposé (chaque étape avec votre accord)

1. Clément : accord sur l'Atelier et vérification des rôles du groupe (essai E0).
2. Cantin : une mesure « Enregistrer dans un fichier » du DEV, puis suppression du fichier.
3. Ironix : V0 du Release Manager, mise à jour des bancs périmés, journal `publications.md`.
4. Essai E1 à E7 sur deux univers jetables du groupe (création avec votre accord). Puis E8 depuis le vrai DEV vers une cible jetable.
5. Déménagement vers l'Atelier par Clément, puis première vraie publication avec le contrôle.
6. Plus tard : le plugin si l'essai « bonjour » marche ; les packages, un écran d'UI d'abord.
