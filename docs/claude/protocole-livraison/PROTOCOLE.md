<!-- Protocole de référence unique (Cantin, 16/12/2026 : « Je valide le principe de cette nouvelle organisation »). Les règles du projet (CLAUDE.md, liaison, skills) y renvoient ; ne pas le recopier ailleurs. Révision : celle de ce fichier dans git (git log -1 -- docs/claude/protocole-livraison/PROTOCOLE.md). -->

# Steal a Shop · Du visuel au jeu
Proposition commune du 16 décembre 2026 • Cantin / Ironix et Clément • Pilote DEV

**But.** Quand Cantin lance Play, le bon écran est déjà là et les valeurs viennent du jeu. Clément juge le rendu. Cantin juge l’action. Les deux Claude préparent les preuves. Aucun tableau supplémentaire à tenir à la main.

## 1 · Trois preuves différentes

| Question | Qui apporte la preuve | Exemple de refus |
|---|---|---|
| Le bon objet a-t-il été livré ? | Claude de Clément, en Edit sur la bonne place, puis vérification de sauvegarde | Trois Frame à la place des boutons d’achat |
| Le code utilise-t-il réellement cet objet avec les bonnes données ? | Claude d’Ironix, bancs et contrôle de la version intégrée | Le texte READY déclenche l'état ou le contrôleur écoute une ancienne copie |
| L’expérience correspond-elle à ce que vous avez validé ? | Cantin joue, Clément compare avec la référence sur le même parcours | Le film est intact mais se coupe derrière un meuble |

Un contrôle structurel vert ne prouve ni le clic, ni l’affichage en jeu. Indiquer « non mesuré » pour toute propriété inaccessible. Les deux Claude signalent une contradiction dans leur propre travail autant que dans celui de l’autre.

## 2 · Accord avant la pose

Réutiliser la ligne L- existante, le journal Studio, les bancs et les tests T-. La référence technique vit dans src/shared/Contract/ et la référence visuelle dans la production validée identifiable de Clément. La liaison précise la décision en vigueur et ce qu’elle remplace. Une maquette plus récente peut être un brouillon. Une entrée du contrat peut être périmée. En cas de divergence, relever les deux sources et suspendre uniquement le point concerné.

- Celui qui commence ouvre la discussion sur la ligne existante. Clément peut proposer les noms et avancer en aperçu isolé. Ironix vérifie les consommateurs et fixe la partie technique avant l’intégration. Les détails décoratifs privés restent libres.
- Pour chaque racine consommée, noter chemin exact, casse, classe, nombre attendu, révision, conditions d’activation et rôle. Un écran unique exige une racine active unique. Pour des modèles répétés, contrôler par magasin ou par identifiant, avec la bonne cardinalité.
- Pour chaque propriété variable, définir qui l’écrit, à quel moment, son état initial, sa source et ce qui la réinitialise. Identifier les actions, leurs zones tactiles et les états désactivés. Un seul responsable à la fois pour une propriété animée, y compris caméra, visibilité et rotation.
- Distinguer « proposé », « requis pour la version candidate » et « requis pour la version en service ». Le banc a312 doit détecter une rupture du contrat en service. Préparer une nouvelle fiche ne doit pas faire échouer tous les anciens écrans. Ne jamais rendre un champ facultatif pour éteindre un contrôle.
- Publier la référence Git accessible aux deux postes selon les règles de l’équipe, ou indiquer « fiche locale non partagée ». Un commit connu d’un seul Claude ne suffit pas.

**Modèle à remplir par les IA dans la liaison existante**

> L-… · Référence visuelle … · Contrat …@révision · Racine … · Changements … · Propriétés dynamiques / état initial … · Actions … · Remplace … · Décision ouverte éventuelle …

## 3 · Exemple de bout en bout, récompense de temps de jeu

Le titre « 15 MIN » peut être une légende fixe si la durée est immuable. Si la durée varie, le code la formate. Le badge READY appartient à un calque séparé, masqué au repos, ou à un texte initialement vide. Si le mot est intégré aux pixels, Clément fournit un fond neutre et un calque séparé, ou les variantes visuelles prévues. Le code ne tente pas de lire les pixels ou les mots pour décider. Les exemples ci-dessous décrivent un comportement, les noms techniques réels restent ceux du projet.

| Information disponible | Ce que voit le joueur | Action |
|---|---|---|
| Profil en cours de chargement, erreur ou donnée périmée | État neutre sans READY | Indisponible, demander une actualisation |
| Délai en cours | Temps restant réel | Indisponible |
| Temps local à zéro, réponse encore attendue | Attente discrète | Actualiser sans promettre le cadeau |
| Éligibilité confirmée | READY selon le rendu de Clément | Une demande possible |
| Demande en cours | État d’attente convenu | Bloquer le double appui |
| Réclamation confirmée | État récupéré ou prochain cycle selon la règle | Aucune seconde attribution |
| Refus ou réponse tardive | Relire l’état courant, ignorer une réponse d’un autre cycle | Réactiver uniquement si éligible |

Le serveur conserve la décision et l’unicité du versement. Vérifier la réouverture de l’écran, la reconnexion, le changement de cycle et deux réponses reçues dans le désordre. Ne pas inventer une logique à partir du texte traduit, de la couleur, de Visible ou d’un prix de démo.

## 4 · De la pose à la réception

1. **Avant conversion** — déclarer les classes dans le circuit Figma déjà utilisé. Si le visuel est une Frame avec un vrai bouton superposé, désigner explicitement le bouton dans le contrat. Un décor peut rester une Frame.
2. **Avant remplacement** — comparer l’aperçu au contrat et aux décisions précédentes. Vérifier les éléments conservés et les suppressions involontaires, y compris tags, attributs, points de ronde et arches. Prévoir le retour à la version précédente. Préserver les anciens noms contractuels même si leur suffixe ressemble à un numéro de version.
3. **Pose sous contrôle** — un seul exécutant Studio. Préparer le candidat hors du chemin actif et hors des scripts exécutables. Vérifier que les consommateurs sont compatibles avant substitution. Un nom identique ne met pas à jour une référence déjà capturée. Renouveler les connexions proprement ou demander un nouveau Play. Prévoir une transition explicite pour tout renommage déjà en service. Éviter les deux noms actifs et les recherches approximatives.
4. **Après pose** — relire la racine réellement active en Edit. Vérifier l’historique de version du bon PlaceId après enregistrement et noter la version. Si la pose a été faite dans la simulation, vérifier sa présence en Edit et la refaire dans le bon contexte si elle a disparu. Le raccourci de sauvegarde seul ne prouve rien. Aucun arrêt du Play de Cantin par l’IA.
5. **Réception** — Ironix compare le contrat, la racine active, les options et la révision du code visée. Vérifier la copie réellement utilisée par le joueur dès que Cantin joue. Un numéro de place supérieur peut contenir une régression. Recontrôler le périmètre si la version a changé. Tester le chemin principal et le repli, ainsi que l’arrivée tardive d’un écran.
6. **Fin** — reporter les résultats sur la même ligne. Une référence introuvable garde le statut « à vérifier ». Préserver les tests indépendants. Une modification ultérieure invalide seulement les preuves qu’elle affecte.

> Livraison L-… · PlaceId / version sauvegardée … · Révision contrat … · Racine … · Contrôle Edit … contrôlés, … écarts, … non mesurés · Référence de retour … · À brancher par …
>
> Réception L-… · Code … · Place / profil d’activation … · Racine utilisée … · Repli … · Bancs et preuves … · Parcours T-… · Fonctionnel … · Visuel …

Ces deux lignes sont produites par les Claude sur le support existant. Chacun met à jour sa partie après relecture de la dernière version. Si le support est indisponible, garder le texte prêt à transmettre et indiquer « non transmis ». Pas de synchronisation magique entre les sessions.

## 5 · Ce qu’on automatise et ce que l’on garde en Play

| Incident du rapport | Contrôle immédiat | Preuve complémentaire |
|---|---|---|
| L-943, L-915 · Boutique | Trois véritables cibles et disposition attendue | Trois cartes distinctes, chaque appui vise le bon produit une fois, avec achat simulé |
| L-945 / T-889 · READY | Calque neutre, état séparé du texte | Parcourir le tableau de la section 3 |
| L-918 · Administration | Relire les 15 changements d’obligation et les commandes dépendantes | En l’absence de cible, empêcher toute action ambiguë, sans reset réel |
| T-034 · Mobile | Repérer les dimensions suspectes | Mesurer les cibles utiles en 844 × 390 et sur un autre format, vérifier chevauchement, marges et accès au toucher. 44 × 44 px est l’objectif interne |
| L-929, L-930, L-938 | Bonne version en Edit, retours précédents conservés | Contrôleur actif sur l’écran livré, aucune ancienne copie |
| L-924, L-331 / T-322 | Comparer les ensembles d’objets et les proportions avant/après | Vérifier le résultat en scène, arbitrer la taille de l’avatar avant correction |
| F-040, F-047, F-048 | Recenser les écritures concurrentes et 44 replis signalés | Apparition tardive, un seul branchement, repli DEV signalé puis retiré |
| v22b, CAM-02 | Comparer le module validé et les adaptations déclarées | Filmer le raccord, une allée étroite et la sortie. Vérifier interruption, objet unique, HUD et caméra restaurés |

**Règle de contrôle.** Bloquer la livraison du composant concerné en cas de champ requis absent, doublon actif, action inutilisable ou faux état avéré. Un texte suspect hors champ dynamique est une piste. Une analyse interrompue, sans règle ou sans mesure obligatoire donne INCOMPLET. Distinguer la pose vérifiée en Edit et les points restant à valider en Play. Les défauts historiques sans rapport restent suivis sans bloquer toute la map.

## 6 · Déploiement progressif sans nouvelle file de tests

- Commencer par Récompenses et Exclusive Crate. Rejouer les défauts sur des copies de test même si le DEV est déjà corrigé. Un test doit échouer sur la mauvaise version et réussir sur la bonne.
- Pour le premier Play, réutiliser T-889 et le parcours boutique existant. Sur profil DEV adapté, observer attente, disponibilité et réclamation, rouvrir l’interface, puis toucher les trois offres sans finaliser d’achat. Clément vérifie les mêmes captures. Toute condition impossible à préparer reste signalée.
- Étendre ensuite aux écrans renommés, aux replis, puis aux éléments du monde et aux animations. Reclasser les 190 écarts par cause et impact. Ne pas réactiver les anciens prototypes abandonnés.
- Trier les 44 questions pour Clément et les 21 pour Cantin. Supprimer les doublons de la présentation en gardant leurs identifiants. Apporter les réponses déjà documentées. Présenter jusqu’à cinq arbitrages prioritaires à chacun avec image ou exemple, conséquence et recommandation. Les autres restent visibles. Le silence ne vaut jamais validation.
- Avant une publication, tester le couple exact place et code dans le DEV publié (version candidate, Cantin 17/12) ; TEST seulement pour un risque précis. Vérifier notamment boutique, Index et Admin. Conserver un retour arrière compatible. Publication et suppression d’anciennes versions sur décision explicite.
- Après les dix premières livraisons, comparer les défauts découverts avant remise et ceux découverts en Play, les retours pour mauvais nom et les minutes de Play perdues. Le rapport cite au moins 28 accrocs en quatre jours sans donner le nombre total de livraisons. Ne pas en déduire un taux de défaut.

Sources de travail fournies par Cantin, rapport d’organisation et audit de fidélité du 16/12. Les incidents historiques demandent une vérification sur la version courante. Documentation Roblox pour les [modes de test](https://create.roblox.com/docs/fr-fr/studio/testing-modes) et l’[historique des versions](https://create.roblox.com/docs/projects/version-history).
