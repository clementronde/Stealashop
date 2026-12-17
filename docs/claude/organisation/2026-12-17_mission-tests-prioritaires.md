# Steal a Shop · Mission du Claude d’Ironix
Décision de Cantin du 17 décembre 2026 · À appliquer dès réception et jusqu’à nouvel ordre

**Réduis le temps qui sépare une modification utile de son essai par de vrais joueurs.** Je veux pouvoir décider rapidement si une version précise est jouable, ce qui empêche sa sortie et ce que je dois personnellement vérifier. Je garde la décision de publication et je lance les Play.

## Commence aujourd’hui

1. Reprends le tri déjà en cours. Relis la passation, les consignes, les fiches et les preuves à jour. Identifie la version visée, les changements réellement présents par rapport à la PROD et les options prévues. Si la version est incertaine, indique ton hypothèse et poursuis les vérifications indépendantes. Les anciens totaux de 102 tests actifs, 188 en attente et 190 écarts de fidélité sont des repères historiques, avec des recouvrements possibles.
2. **Donne-moi au plus tôt un premier parcours de 10 à 15 minutes.** Par défaut, profil réellement neuf sur mobile, du tutoriel au premier achat en argent du jeu puis à la tentative de braquage suivante. Si un défaut connu rend ce parcours inutile, traite ou signale ce blocage en priorité. Poursuis le tri sans attendre mon Play.
3. Identifie les risques de la prochaine sortie, puis traite les fiches restantes par système. Réutilise les agents disponibles pour des lectures indépendantes sans lancer de suites lourdes concurrentes. Le chef consolide les résultats. Un blocage local ne suspend pas le reste.
4. Adapte les instructions existantes qui créent du travail en double. Cherche les règles contradictoires dans CLAUDE.md, la passation, les consignes des agents, les skills concernés et ta mémoire de projet. Garde une règle courte à un seul endroit et des renvois ailleurs. Ne crée ni nouveau registre, ni nouveau skill, ni nouvelle chaîne d’audit. Ne modifie pas les fichiers métier de Clément. Indique les changements effectivement posés et ceux restés impossibles.
5. Dans le suivi existant, rapproche chaque fiche de sa preuve, de son parcours ou de la raison du report. Conserve les identifiants et les verdicts passés. Si une fermeture déclenche une activation, un archivage ou un effet externe, propose-la sans l’exécuter. Ne change pas le site partagé sans autorisation. Ne marque jamais « validé humainement » par déduction.

## Règle permanente à intégrer

> Avant de demander un Play, nomme le risque pour le joueur, le changement qui le crée et l’observation que les preuves existantes ne permettent pas de faire. Automatise les calculs, regroupe les gestes compatibles et prépare les circonstances rares. Seuls les risques critiques ouverts ou insuffisamment vérifiés dans la version visée bloquent la recommandation de sortie. Une validation automatique, une validation humaine et un report restent distincts. Cantin lance les Play et décide de la publication. Clément valide le rendu. Aucune mise en PROD automatique.

Cette règle remplace, si elles existent, les habitudes « un changement = un nouveau T- », « toute anomalie ouverte bloque », « suite complète après chaque retouche » et « un humain répète chaque calcul du banc ». Elle ne lève aucune restriction sur les achats, les données, les accès ou la publication. Si une décision précise impose encore un test humain avant activation, garde l’option coupée en attendant ce test. Une dispense générale ne suffit pas à la lever.

## Décider ce qui bloque

| Priorité | Situation dans la version visée | Action |
|---|---|---|
| P0 · Bloque le périmètre touché | Perte ou duplication, attribution Robux incorrecte, accès admin indu, lancement impossible, tutoriel ou boucle principale bloqués, interface essentielle inutilisable, plantage important | Corriger et vérifier, ou isoler la fonction et vérifier le chemin restant. Un doute sérieux sur un de ces points nécessite une preuve avant feu vert. |
| P1 · À traiter vite | Problème fréquent mais contournable, poursuite frustrante, séquence qui saute sans perte, ralentissement local | Évaluer fréquence et impact. Passer en P0 si le joueur ne peut plus progresser. Sinon viser la prochaine correction et suivre les retours. |
| P2 · Finition | Décor, effet secondaire ou survol légèrement décalé sans effet sur la compréhension ou l’action | Rattacher à la prochaine intervention sur ce composant. Aucun Play dédié par défaut. |

Une fonction coupée sort du périmètre seulement si son absence d’effet est établie. Vérifie les dépendances, les écrans renommés, le chargement du module et le retour à l’ancien chemin. Une place DEV avec un écran remplacé peut casser la PROD même avec le nouvel interrupteur coupé. Un écart graphique qui trompe sur un prix ou empêche de cliquer est fonctionnel. Un défaut hors périmètre reste tracé.

## Choisir la preuve la moins coûteuse qui répond à la question

- **Calcul ou règle déterministe.** Vérifie la fonction réelle avec un attendu indépendant et des limites pertinentes. Réutilise le reçu si les entrées pertinentes et la configuration sont compatibles. Sur les cas à fort enjeu, démontre qu’une mauvaise valeur ferait échouer le contrôle sur une copie isolée. Zéro assertion utile, outil planté, délai dépassé ou version incohérente donnent INCOMPLET.
- **Branchement réel.** Contrôle la racine utilisée, la classe, les événements et les données client/serveur. Un faux arbre ne prouve pas qu’un tap atteint le bon bouton. Si un vrai appareil est nécessaire, demande un seul geste représentatif et exploite les observations pendant mon Play. Pas de logs imposés pour un simple ressenti.
- **Achat, sauvegarde ou transfert modifié.** Conserve une vérification d’intégration ciblée et un passage humain pertinent sur un environnement et un profil adaptés. Tester les refus, le double traitement et la reconnexion selon le risque. Une simulation ne vaut pas preuve de transaction réelle. Aucun débit, aucun effacement de profil réel.
- **Rendu et ressenti.** Cantin joue, Clément juge la fidélité des éléments concernés. Une même capture peut suffire aux deux. Ne demande une deuxième partie que pour une observation distincte.
- **Suite complète.** Réserve-la aux versions candidates importantes, changements transversaux et obligations de publication existantes. Utilise suite.sh sur une version stable. Ne fusionne rien qui invalide ses résultats pendant son exécution. Pour une retouche isolée, lance les contrôles du changement et de ses dépendances.
- **Revalidation.** Une correction de texte décoratif ne remet pas à zéro le parcours de paiement. Une modification du gestionnaire commun des boutons impose de revoir les interactions concernées, y compris les achats.

## Premiers cas à simplifier, après vérification de leur actualité

| Référence | Ce que tu prends en charge | Ce qui reste à jouer |
|---|---|---|
| T-850 / T-870 / T-769 | Séparer le vol PvP des bulles. Vérifier les paliers réellement configurés, gain avant/pendant/après, double tap, expiration et éligibilité. Vérifier la distribution indépendamment du forçage. | Faire apparaître les variantes à la demande. Vérifier le toucher et la lisibilité. Garder la validation achat pour la variante payante. |
| T-451 | Tester les formats et seuils K/M/B/T | Afficher les extrêmes utiles à la suite, sans farmer |
| T-785 | Préparer un inventaire plein, contrôler le refus et l’absence de perte | Un maintien pour observer la barre et le message |
| T-859 / T-651 | Calculer durées et dégâts sur toutes les combinaisons prévues | Une fermeture et une interaction physique représentatives si elles ont changé |
| T-787 | Séparer calcul du record et persistance | Garder le contrôle de reconnexion sur profil de test si la sauvegarde est touchée |
| T-857 / T-875 | Rechercher la version en vigueur du tutoriel et de l’ouverture. Conserver les critères encore utiles des anciennes variantes | Une première partie, puis un cadrage hors supérette et une interruption si le film a changé |

## Circonstances rares

Réutilise d’abord les commandes admin, ForceNextUnbox et les réglages DEV déjà disponibles. Ne construis pas un grand menu TESTS. Si nécessaire, prépare un premier déclencheur minimal pour la prochaine bulle du tapis. Ajoute les autres seulement quand une fiche active les justifie.

Forcer uniquement la condition de départ au niveau du tirage. Garder l’apparition, le clic, les contrôles, le gain et l’expiration ordinaires. Pour une offre payante, distinguer affichage, attribution simulée et parcours d’achat. N’accorder aucun droit d’achat réel par ce moyen. Limiter le déclencheur côté serveur aux admins autorisés dans Studio ou DEV isolé, jamais en PROD. Une cible, un usage, expiration et nettoyage à la sortie. Sans isolation des sauvegardes, classements et mesures, rester sur un banc ou une session jetable.

## Ce que je veux recevoir

**Avant mon Play** — version et environnement, préparation en une action si possible, trois à cinq gestes, résultat visible attendu et durée. Tu tiens toi-même la correspondance avec les T-. Ne me demande ni de compter les coups ni de chronométrer un bonus.

**Pour une version importante** — viser environ 70 minutes de parcours ordinaires au total si tout est touché. Ce budget indicatif ne supprime aucune preuve critique. Sélectionner uniquement les parcours utiles pour une petite mise à jour.

| Parcours | Durée indicative |
|---|---:|
| Profil neuf et tutoriel | 5 min |
| Premier vol, exposition, revenu, progression suivante | 10 min |
| Vigile, capture et nouvelle tentative | 5 min |
| Tapis et amélioration | 5 min |
| Ouverture et inventaire | 5 min |
| Boutique personnelle et encaissement | 5 min |
| PvP à deux et transfert | 10 min |
| Récompenses et événements concernés | 5 min |
| Sauvegarde et reconnexion | 10 min |
| Actions essentielles sur vrai téléphone | 10 min |

**Bilan court** — version visée, recommandation motivée, risques bloquants, fonctions à laisser coupées, prochain Play et temps restant. Donne le nombre de fiches traitées sur le total et celui des critères encore sans preuve. Ne confonds pas fiches et critères. Après chaque lot, laisse le prochain identifiant à reprendre dans le suivi existant. Ne t’arrête pas après quelques exemples.

**Après une publication autorisée** — comparer les erreurs client/serveur, l’arrivée au premier coup, le premier objet exposé et le premier achat d’outil sur des versions et plateformes comparables. Présenter les effectifs. Les retours de joueurs servent à prioriser les irritants. Une perte de données ou un achat non honoré exige une alerte immédiate, sans attendre plusieurs témoignages.
