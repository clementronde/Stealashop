# Tests humains réduits au strict nécessaire (Cantin, 17/12 tard, décision permanente)

**Règle de référence unique pour les tests humains.** Elle remplace les anciennes règles de création, de maintien et
d'expiration des fiches humaines (fiche par changement, paquets de 10, retrait après 7 jours en PROD, maintien des anciennes
fiches). La partie « Tests et sortie » de `CLAUDE.md` (priorité, P0 / P1 / P2, preuve la moins coûteuse, parcours) reste en
vigueur et renvoie ici pour la liste des tests.

## 1. Remise à zéro (faite le 17/12 tard)

Toutes les anciennes fiches (à jouer, en attente, bloquées, en Réserve) ont été reprises. Celles qui ne présentaient pas de
risque critique et ne relevaient pas d'une catégorie obligatoire ont quitté la liste active : leur contenu est archivé tel quel
dans `docs/Liaison-Historique.md` (« Tests retirés le 17/12 »), **sans être marquées validées**. Les bancs, preuves techniques,
anomalies connues et demandes de correction encore pertinentes sont gardés (`docs/claude/chantier-tests/anomalies-connues.md`).
Les validations artistiques de Clément restent, dans une sous-liste à part, tant qu'il n'a pas donné son accord pour les retirer.

## 2. Les seules catégories de tests humains obligatoires

- **Achats et monétisation** : gamepasses, Developer Products, achats Robux, cadeaux payants, offres et Starter Pack,
  publicités récompensées, attribution des avantages achetés, conservation des achats existants, tout changement pouvant
  affecter un achat.
- **Récompenses** : quotidiennes, temps de jeu, roue, codes et cadeaux, quêtes et Index, événements ; attribution unique,
  correcte et persistante.
- **Sauvegardes et données** : perte ou corruption de progression, migrations de profils, reconnexion, conservation des objets et
  de l'argent, anciens profils.
- **Transactions et économie critique** : duplication ou disparition d'objets, vols entre joueurs, transferts de propriété, gains
  anormaux ou illimités, renaissance et conséquences irréversibles.
- **Sécurité et fonctionnement indispensable** : permissions admin, accès non autorisés, blocage du chargement ou du tuto, boucle
  principale impossible, plantages et performances majeures, toute anomalie qui empêche durablement de jouer ou cause une perte
  importante.

Pour chaque catégorie : le plus de preuves automatiques pertinentes (bancs), et une validation humaine ciblée seulement pour les
parcours critiques et les intégrations que les bancs ne démontrent pas assez. Une priorité critique se justifie toujours par sa
conséquence concrète pour le joueur.

## 3. Organisation permanente

- **Aucune fiche humaine systématique** pour une modification ordinaire. Couleurs, animations, sons, positions, ajustements
  mineurs de gameplay, corrections visuelles et changements secondaires : vérifiés par banc quand c'est pertinent, sinon observés
  naturellement pendant les parties.
- **Avis artistique ou ressenti** : Claude le demande directement à Cantin (ou à Clément pour le rendu) dans la conversation, sans
  créer d'obligation permanente dans la liste.
- **Une nouvelle fiche** n'entre dans « Tests à faire » que si elle relève d'une catégorie obligatoire et que son risque n'est pas
  démontré par un banc ; une seule fiche par parcours critique (doublons regroupés). Format : Préparer · Faire · Observer ·
  Problème si · Déjà vérifié auto · Durée, avec une phrase de justification (conséquence pour le joueur).
- **Passé** : la ligne est retirée et poussée dans le même tour ; **raté** : gardée avec ce qui coince. Jamais « validé
  humainement » par déduction ; validation automatique, validation humaine et report restent distincts.
- **Publication** : une fonctionnalité secondaire peut sortir avec un risque résiduel raisonnable quand aucun problème critique
  n'est identifié et que les contrôles proportionnés sont satisfaisants. Le retrait d'une fiche n'autorise jamais seul une
  publication ; une fonction ne reste pas non plus coupée au seul motif qu'une ancienne fiche n'a jamais été jouée. PROD
  toujours avec l'accord de Cantin.

## 4. Précisions reprises de CLAUDE.md (17/12)

- Avant chaque parcours, Claude vérifie que le DEV publié contient les fonctions à tester ; sinon il le dit et demande la publication.
- Profils débutants sur un compte secondaire, jamais de reset du profil principal. Claude ne demande jamais de recompter, de chronométrer ni de refaire ce qu'un banc démontre.
- Circonstances rares : commandes admin existantes, `ForceNextUnbox`, `/bubble` (prochaine bulle du tapis), crochets `…Test` ; forcer seulement l'entrée du tirage, le reste est le vrai code ; Studio ou DEV, admins seulement, jamais en PROD. Pas de grand menu TESTS (branche du pilote abandonné gardée, non fusionnée).
