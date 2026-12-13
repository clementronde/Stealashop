# Rapport du 13/12 au soir — Pourquoi la PROD n'est pas le DEV, pourquoi le DEV n'est pas les maquettes, et notre organisation

Écrit par le Chef de projet (Claude de Clément) après le test de Clément du 13/12 (plan : `docs/claude/taches/PLAN-001.md`). À faire analyser par ChatGPT, puis à discuter avec Clément et Cantin.

## 1. Ce que Clément constate

- La version PROD ne ressemble pas à la version DEV.
- La version DEV ne ressemble pas aux maquettes Figma validées (boutique Robux, Temps de jeu, Daily, améliorations…).
- Des demandes envoyées depuis des jours ne sont visibles nulle part pour lui.

## 2. Pourquoi la PROD n'est pas le DEV (faits vérifiés)

1. **C'est voulu, en partie** : décision C2 de Cantin (24/11) : en PROD, seul ce qui a passé un test humain est allumé ; le reste est codé et éteint par un interrupteur de `Config/Features` (variante `…Dev` allumée dans le DEV).
2. **Le stock est énorme** : au 13/12, **96 interrupteurs** sont allumés dans le DEV et éteints en PROD, et la liste « Tests à faire » compte **526 tests**. Tant qu'un test n'est pas passé, la fonction reste éteinte en PROD.
3. **Une seule personne publie et allume** (Cantin), sans rythme fixe : la PROD n'a que ce qu'il y a publié.
4. **Personne ne voit la liste** « fait dans le DEV, éteint en PROD » : Clément teste la PROD et croit que rien n'est fait.

## 3. Pourquoi le DEV n'est pas les maquettes (audit en Play du 13/12, AUD-002)

1. **Des écrans validés n'étaient jamais posés** dans le DEV (améliorations, boutique v8) : la liaison les donnait « à poser » sans que quelqu'un le fasse.
2. **La maquette est faite hors du moteur** (Figma), puis **reconstruite à la main** par un script Luau écrit par un agent : chaque reconstruction approxime (tailles de texte automatiques au lieu de tailles fixes, dégradé or au lieu de rose, marges, contours).
3. **Le code change l'écran en jeu** : contours ajoutés par les effets (`FramewispFx`), textes et visibilités écrits par les contrôleurs, cases allumées selon l'état ; la maquette n'en sait rien.
4. **On validait sur la maquette**, sans capture du vrai jeu à la taille du téléphone. Corrigé depuis le 13/12 : un écran n'est fait qu'après capture dans le jeu, comparée à la maquette.

## 4. Notre organisation aujourd'hui

- **Personnes** : Clément (direction, visuels, UI, carte, animations ; travaille avec un Chef de projet Claude et des agents Claude par domaine) ; Cantin (Ironix : **seul développeur**, tout le code serveur et client, intégration, publication) ; des testeurs.
- **Jeux** : PROD (le vrai), DEV (travail de Cantin, où nous posons aussi l'UI et la carte), LAB (atelier de Clément), TEST (testeurs).
- **Partage du travail** : Clément possède l'UI (`StarterGui`), la carte, les modèles ; Cantin possède le code (`src/`, synchronisé par Script Sync). Le code retrouve l'UI par des noms convenus (contrat).
- **Communication** : un seul document de liaison en Markdown (plus de 500 Ko, plus de 900 demandes `L-NNN`), une liste unique de 526 tests, un doc de suivi partagé pour les décisions, des fiches de tâche par écran (`docs/claude/taches/`).
- **Chaîne d'un écran** : maquette Figma → validation par Clément → script de pose écrit par un agent → pose dans le DEV par l'agent exécutant → ligne de liaison pour Cantin → code de Cantin → test humain → allumage en PROD → publication par Cantin.

## 5. Points faibles

1. **Goulot d'un seul développeur** : tout ce qui touche au code (et à la PROD) attend Cantin.
2. **Trop d'étapes à la main entre la maquette et le jeu**, chacune pouvant dériver ; pas de contrôle automatique de la ressemblance.
3. **Une file de demandes dans un énorme fichier texte** : difficile de savoir ce qui est fait, testé, allumé, publié.
4. **526 tests en attente** : la règle « testé avant d'allumer » est bonne, mais le stock bloque tout.
5. **Pas de rythme de sortie** (un jour fixe où l'on teste, allume et publie).
6. **Validation sur maquette** au lieu du jeu réel (corrigé le 13/12).

## 6. Comment font des studios plus gros (connaissance générale, à vérifier par ChatGPT)

- Un **système d'UI dans le moteur** : des composants réutilisables (bouton, carte, bandeau, fenêtre) construits une fois dans le moteur ; les écrans sont assemblés à partir d'eux, pas redessinés.
- **Designers dans le moteur** ou avec un **exportateur** Figma → moteur ; une **revue de l'écran dans le jeu** avant de dire « fini ».
- **Tickets** avec critères d'acceptation et capture du jeu (Jira, Linear, GitHub Issues), pas un seul document.
- **QA** (testeurs) et un **environnement de pré-production** identique à la PROD ; **train de sortie** (une sortie par semaine, liste de contrôle).
- **Interrupteurs** avec un propriétaire et une date de fin ; on en garde peu à la fois.
- **Tests visuels automatiques** (captures comparées à une référence).

## 7. Propositions (à discuter)

1. **Outil Figma → Roblox** : lire la maquette Figma (positions, tailles, couleurs, dégradés, contours, polices, images, noms des calques = noms du contrat) et générer l'écran Roblox directement, au lieu d'un script écrit à la main. Prototype lancé sur le Daily.
2. **Contrat des propriétés** : pour chaque écran, la liste de ce que le code a le droit de changer (texte, visibilité) et de ce qu'il ne touche jamais (couleurs, contours, tailles).
3. **Sortie du samedi** : chaque semaine, une séance de test groupée Clément + Cantin, on allume en PROD ce qui passe, Cantin publie ; on fait le ménage des 526 tests (retirer les inutiles, regrouper).
4. **Un tableau « DEV seulement »** : la liste des interrupteurs allumés dans le DEV et éteints en PROD, avec leur test ; Clément sait ce qui l'attend.
5. **Demandes en tickets** (une fiche ou un ticket par demande, avec son état : demandé, codé, testé, allumé, publié) au lieu d'un seul fichier géant.
6. **Plus de capacité de code** : que des agents Claude écrivent du code sous la revue de Cantin (branche + relecture), au moins pour le branchement de l'UI, pour soulager le seul développeur.
