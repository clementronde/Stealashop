# Steal a Shop · Kit de transmission

1. Lire le rapport dans le fichier Markdown à la racine de l'archive.
2. Utiliser Fiche-v22b.md comme trame pour la liaison. Aucune valeur d'ouverture réelle n'est prescrite dans ce kit.
3. Depuis le répertoire prototype, lancer les commandes suivantes avec la CLI Luau et son analyseur.

~~~sh
luau-analyze Reveal.luau Scenario.luau Tests.luau
luau Tests.luau
luau Scenario.luau
~~~

Validé avec Luau 0.750 en dehors de Studio. Le résultat attendu est 23 contrôles et aucune erreur de typage. La sortie de Scenario est textuelle. Aucun asset, son ou script d'origine du jeu n'est inclus.

**Reveal.luau** montre comment garder l'état privé à chaque session et séparer les sorties continues des événements ponctuels. Son enveloppe d'opacité et ses durées n'ont aucune valeur artistique pour la v22b. Le public visé est l'équipe qui écrira la prochaine démo.

**Scenario.luau** et **Tests.luau** sont des outils hors ligne. Leur require relatif correspond au dossier local. Ils ne doivent pas entrer dans le jeu. Pour un branchement en DEV, l'équipe fournira une vraie vue et une horloge par phase. L'opacité conceptuelle de la vue est comprise entre 0 et 1. Une propriété qui attend une transparence reçoit 1 moins l'opacité. La fonction accent représente un événement sans ressource sonore dans ce test. Chaque vue agit sur ses propres instances, jamais sur celles d'une autre session.

L'hôte doit protéger le démarrage, l'appel à step et la fermeture. En cas d'erreur, couper les rappels, fermer une seule fois et libérer les ressources de l'hôte même si la vue échoue. Le kit ne contient ni adaptateur Studio, ni tirage, ni sauvegarde, ni mécanisme réseau. Le serveur du jeu reste responsable de ces décisions.
