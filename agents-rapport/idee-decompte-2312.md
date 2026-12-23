# Idée 8 : compte à rebours de fête (Nouvel An), éteint partout

Base 20759540. Rien poussé, rien écrit dans Studio, aucun Play. Interrupteur `CelebrationCountdown` : false / false (Cantin n'a pas encore choisi cette idée).

## Mode d'emploi pour Cantin

1. Dire oui au nom et au titre (V0 : « HAPPY NEW YEAR! », titre « MIDNIGHT CREW »), puis passer `CelebrationCountdown` à `true` et publier avant le 31.
2. **Sans admin** : Creator Hub > le jeu > Configs, clé texte `Countdown_UnixTimes` = `1798758000,1798779600,1798790400` (minuit du 1er janvier 2027 à Paris, New York, Los Angeles), à publier 2 min au moins avant.
3. **À la main** : panneau admin, événement « NEW YEAR COUNTDOWN », ALL SERVERS. Cliquer dans les 5 min avant l'heure ronde : le décompte vise l'heure pile. Sinon il dure 60 s (pratique pour essayer).
4. STOP annule le décompte : ni feux ni titre. Un clic de trop est refusé, le décompte ne part qu'une fois.
5. Après la fête, laisser l'interrupteur allumé : éteint, le titre gagné n'est plus montré (le profil le garde).

## Ce que voit le joueur

- 60 s avant : pastille et chrono d'événement, annonce « NEW YEAR IN 1:00 », puis à 30 s et 10 s, puis « 5... » à « 1... ».
- À zéro : « HAPPY NEW YEAR! », 6 salves de feux en 25 s, pluie d'objets de 5 min (rien ne tombe la nuit), titre gardé.
- Titre : aux joueurs présents à zéro, une seule fois même sur trois passages, sans argent. Montré tout de suite à qui n'en montre aucun ; sinon le titre choisi reste.

## Fichiers

- Neufs : `src/server/Services/CountdownService.luau`, `src/shared/Config/Countdown.luau`, `tools/ironix/bancs/decompte-banc/`.
- `Config/LiveEvents` : format et pastille, seulement interrupteur allumé. `Weekly`, `Schedule` et `NextWeeklyStart` pas touchés.
- `Config/Titles` : titre `NewYear` en fin de liste, seulement interrupteur allumé. `Config/Features` : le bloc de fin.
- Accroches :
  - `EventService` : fonction `LaunchDuration(format)`, lue par `Launch` à la place de `format.Duration` (même valeur sans le décompte) ;
  - `PlayerTitleService` : `savedTitles` accepte un titre `Event`, et une petite fonction `eventTitles` fait que REMOVE TITLE et RESET « Titles » laissent le titre de fête.
- `ItemRainService` et `CelebrationService` pas touchés. Feux : le remote `Fireworks` existant.
- Sauvegarde : aucun champ nouveau, le titre va dans `TitlesGranted` (déjà utilisé par GIVE TITLE). Un profil n'est écrit que s'il gagne le titre.

## À savoir

- **Autre événement en cours** : il n'est pas arrêté. Décompte, feux et titre ont lieu quand même, sans pastille ni pluie, et STOP arrête alors l'autre événement, pas le décompte.
- **Rendez-vous du samedi à la même minute** : il part à zéro et prend la place de la pluie.
- **Les feux partent de la zone safe** (points `FireworksPoint`, deux au plus) : un joueur au fond du couloir peut ne pas les voir.
- **Le titre dépend aussi de `PlayerTitles` et d'`AdminTitlesTab`** (allumé en PROD) pour être montré.
- **Une autre fête** : changer `Party`, `Wish` et `TitleId` dans `Config/Countdown`, et ajouter une ligne à `Titles` sans retirer l'ancienne.
- Un serveur qui démarre après zéro ne rejoue rien ; un serveur qui démarre pendant rejoint le décompte.

## Pour Clément (facultatif, rien n'est branché)

- Style du titre : `BB_PlayerTag/TitleStyles/NewYear` (attribut `Label` pour changer le texte). Sans lui, le texte simple s'affiche.
- Écran `UI_Countdown` : `Root.Title` (« NEW YEAR »), `Root.Seconds` (« 10 »), `Root.Wish` (« HAPPY NEW YEAR! »). Il demanderait un petit contrôleur à écrire après sa livraison.

## Vérifications

**Vérifié automatiquement**, sur le commit 4c921555 (le rapport est le seul fichier ajouté ensuite) :

- Banc neuf `decompte`, lancé directement (pas encore dans le lanceur, donc sans reçu) : 96 vérifications, 0 échec. Allumé 70, coupé 9, 17 mutants tous rouges : clic en double, clic en retard, présents à zéro, départ, profil chargé après zéro, titre une seule fois, titre choisi gardé, titre gardé après REMOVE TITLE, refus de GIVE TITLE, STOP, pas de redémarrage seul, heure exacte, heure réglée, durée de la pluie, nuit, autre événement, interrupteur coupé.
- Typecheck A/B : 28 / 1 des deux côtés, aucune différence.
- Bancs voisins : 17 verts sur 19 (a167, a188, a245, l741, l797, l804, adminabuse, admin1412, adminv6b, adminv6bcoupe, colline, l851, pastilles, pillsf2r, l791, menage2212, rubanachats).
- Les deux rouges sont anciens, avec la même erreur dans des lancements d'avant ce lot : a475 (`StatsService` ligne 458, vu sur dd347d10 et 5539d340) et evdecisions (V1 à V3, vue des chances, vu sur a9ae3f26 et 303c2423).

**Pas vérifié** :

- Le rendu : enchaînement des annonces dans la file du haut, visibilité des feux, signe de la pastille.
- Une clé Configs de type texte dans le Creator Hub. Si seul un nombre est accepté, le code le lit aussi, mais une seule heure à la fois.
- L'envoi réel à tous les serveurs : c'est la commande ALL SERVERS existante, pas rejouée ici.

## À faire par le chef

- Inscrire le banc dans le lanceur (fichier partagé hors dépôt, pas touché) : `"decompte:$REPO/tools/ironix/bancs/decompte-banc/run.sh:$REPO"`.
- Ligne de Réserve : `CelebrationCountdown` false / false, attend le choix de Cantin (nom, titre), périmé après le 31/12 sauf autre fête.
- Fiche de test à prévoir si l'idée est choisie : le titre est une écriture de profil. Un essai dans le DEV, 2 min : lancer, attendre zéro, quitter, revenir, titre toujours là.
