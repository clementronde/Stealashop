# Tâches des agents (organisation du 05/12)

Une mission = un fichier `docs/claude/taches/<ID>.md`. Le Chef de projet l'écrit, puis lance l'agent du domaine avec un brief court qui pointe vers ce fichier. L'agent n'écrit son résultat que là. Rien ne passe par des messages : aucun accusé de réception.

**ID** : préfixe du domaine + numéro à 3 chiffres, jamais réutilisé. `OBJ` objets et modèles, `MAP` map et zones, `ANIM` animations, `BOX` colis et ouverture, `VFX` effets, `SON` sons et musiques, `UI` écrans, `MKT` marketing et réseaux.

**Statuts** :
- `TODO` : écrite par le Chef, pas commencée.
- `IN_PROGRESS` : l'agent l'a prise (il change le statut en commençant).
- `READY_FOR_REVIEW` : livrée ; le Chef relit, puis montre à Clément si c'est visuel.
- `APPROVED` : Clément a validé ce qu'il voit (seul le Chef écrit ce statut).
- `DONE` : poussé par le Chef, liaison et tests numérotés. Le fichier passe alors dans `docs/claude/taches/fini/`.
- `BLOCKED` : avec la raison et ce qu'il faut pour repartir (accord, réponse de Cantin, jeton).

**Champs, dans cet ordre** :
```
# <ID> — <titre court>
- **Statut** : TODO
- **Owner** : <agent> (et l'exécutant Studio s'il faut agir dans Studio)
- **Priorité** : P0 (débloque Cantin ou le jeu), P1 (zone en cours, colis), P2 (le reste)
- **Studio requis** : non, ou oui + quelle place (DEV ou LAB), Edit ou Play, quel jeton
- **Liens** : lignes L- et T-, tâches dont elle dépend
## Objectif        une ou deux phrases : ce qui est vrai quand c'est fini
## Contexte à lire 2 à 4 fichiers au plus, avec leur chemin
## Livrables       fichiers, modèles, planches, texte de liaison sans numéro
## Critères de validation   vérifiables : noms, tailles, triangles, ContractChecker, goûts de Clément
## Résultat        rempli par l'agent : fait, chemins, chiffres, écarts, blocage
## Tests           texte de test sans numéro, pour la section « Tests à faire » de la liaison
```

**Règles** :
- Une tâche, un agent à la fois ; 3 tâches au plus en cours en même temps, sur le sujet du moment.
- Le texte de liaison et de test s'écrit **sans numéro** : le Chef donne les L- et T- en poussant.
- Un agent ne pousse jamais, ne touche jamais `src/` ni `.claude/`, ne lance pas de sous-agent, ne parle à personne d'autre que le Chef, par un rendu de 300 mots au plus.
- Meshy, téléchargements, Play et publication : seulement si la tâche dit que Clément a donné son accord.
- Studio : seul l'exécutant Studio (ou une session temporaire de gros lot) agit, avec le jeton de la ligne 5 de `docs/claude/journal-studio.md`.
