# Un joueur peut-il perdre quelque chose ? (lot sauvegarde, 22/12)

**Non, dans tous les cas que le jeu peut produire et que le banc a joués** : un joueur de la PROD qui arrive avec un vieux profil
(premier format, 24/11, PROD du 20/12) garde argent, vitesse, objets, armes, auras, traînées, gamepasses, cadeaux, reçus et dons en
attente. Le profil vide n'a jamais écrasé le vrai pendant une panne du magasin de données.

Quatre nuances, toutes déjà dans le code de la PROD du 20/12 (rien de neuf dans la prochaine version) :

1. La chance restante du Free Gift passe à 0 (voulu par Cantin le 18/12, `GroupGiftService.luau:323`).
2. Un serveur qui **plante** sans arrêt propre fait revenir à la dernière sauvegarde automatique : 5 minutes au plus
   (`ProfileStore.luau:184`). Un achat Robux n'est pas touché : il est écrit avant d'être accepté.
3. Même recul si le joueur rejoint un autre serveur alors que le premier est toujours ouvert ET que la messagerie de Roblox est en
   panne : l'achat non écrit et son argent reviennent ensemble.
4. Deux défauts prouvés, **que le jeu ne provoque pas** (il faudrait un profil abîmé à la main ou par un bug futur) : plus bas.

Statut : `Codé` · `Vérifié auto`. Banc `ancienprofil-banc` : 2 414 vérifications, 0 échec (PROD 1 213, DEV 1 188, 13 mutants attrapés). Base `fa2a3c9f`, rien poussé, `src/` intact.

## En tête (règle 10)

- **Ce que le joueur verra** : rien, le lot ne change pas le jeu. Pas d'interrupteur, donc pas de passe « coupée » ; typecheck sans
  objet (aucune ligne de `src/`).
- **V0** : aucune.
- **Ligne à poser par le chef** : dans le lanceur `run-all-bancs.finale.sh` (hors dépôt), avec les autres bancs :
  `"ancienprofil:$REPO/tools/ironix/bancs/ancienprofil-banc/run.sh:$REPO"`. Durée : environ 6 min (mutants compris) sur la machine chargée ;
  `MUTANTS=0` pour les deux passes seulement.
- **Ce qui manque chez Clément** : rien.
- **Risque pour le joueur** : aucun ajouté. Celui de la prochaine sortie, côté vieux profils : faible.
- **Ce que seul un humain peut juger** : rien sur la conversion. Le banc ne remplace pas le vrai Roblox (limites plus bas) ; la règle C2
  (passage humain avant d'allumer ce qui touche les sauvegardes) reste à la main de Cantin.

## Ce que joue le banc

Vrais `ProfileStore`, `DataService` et une quarantaine de services, sur un faux Roblox à plusieurs serveurs (`monde.luau`). Attendus
écrits à la main, comparés champ par champ, un champ en trop compte comme un écart.

| Partie | Contenu |
| --- | --- |
| formats | 3 formats : chargement, 5 min de jeu, sauvegarde, second chargement |
| deploiement | vrai code du 20/12 (`47120c77`), puis aujourd'hui, retour sur un vieux serveur, puis aujourd'hui : les champs neufs survivent |
| contenus | objet, arme, aura, traînée et champs inconnus gardés ; gamepass (Roblox en panne, oui, non, offert) ; 407 objets ; 1e300 $ ; chaque champ absent |
| types | chaque champ remplacé par un texte, un nombre ou une table vide : le reste est intact |
| pannes | magasin en panne au chargement (erreur avant ou après écriture), départ et arrêt pendant la panne, écritures ratées, deux serveurs, arrêt à 6 joueurs avec magasin lent, coupure avant et après l'écriture, profil d'une version suivante |
| recus | reçu déjà traité, deux appels ensemble, rappel sur un autre serveur, plantage avant l'écriture, panne, `PendingGrants` (5 cas), 501e reçu |

Le second serveur prend la main en 10 s au plus avec la messagerie, 60 s au plus sans. Les reçus et les gamepasses ne se jouent que
dans la passe PROD (les Ids du DEV sont autres, le code est le même).

**Mutants** : 13, tous attrapés sur la vérification nommée : champ perdu, objet inconnu effacé, colis perdu, colis en double, économie et
catalogue convertis deux fois, don à refaire en double, reçu pas noté, reçu accepté sans écriture, profil vide par-dessus le vrai, verrou
ignoré, verrou gardé, plaques perdues à l'arrêt.

## Défauts trouvés

**1. `Lifetime` abîmé : le verrou n'est pas rendu au départ.** Gravité faible (P2).
- Reproduction : profil dont `Lifetime` vaut `"abc"` ou `7`, entrer, partir. `DataService.luau:1055` lève une erreur, `releaseProfile` s'arrête
  avant `EndSession`.
- Effet : la session reste ouverte ; le serveur suivant doit reprendre le profil. Le joueur recharge quand même, objets intacts (joué).
- Correctif : mettre ce calcul sous `pcall`, pour que `EndSession` parte toujours :
  ```lua
  if started and profile:IsActive() then
  	local ok, err = pcall(function()
  		profile.Data.Lifetime.PlaySeconds += math.max(0, os.time() - started)
  	end)
  	if not ok then
  		warn(`[DataService] temps de jeu de {player.Name} pas compté : {err}`)
  	end
  end
  ```

**2. Enveloppe ProfileStore abîmée (`MetaData` absent) : remplacée en silence par un profil neuf.** Gravité : perte totale, mais aucun chemin
connu n'y mène (ProfileStore écrit toujours l'enveloppe entière).
- Reproduction : retirer `MetaData` de l'enveloppe, entrer, partir. Voir `ProfileStore.luau:597`.
- Correctif : au moins une alerte dans `DataService`, `ProfileStore.OnOverwrite:Connect(…)` avec un `warn` et une ligne de télémétrie (le signal
  existe, personne ne l'écoute). Roblox garde les anciennes versions d'une clé, la récupération se ferait par là, vite.

Le banc vérifie ces deux défauts tels qu'ils sont (`DEFAUTS`, `tests.luau`) : une fois corrigés, la ligne rougit, passer sa valeur à `false`.

**3. Autres champs de mauvais type : rien n'est perdu, mais des services tombent en erreur.** Vu dans un essai à part, pas vérifié par le banc
final. Le plus gênant : `Upgrades` égal à un nombre arrête la boucle de `RayonService` (`RayonService.luau:212`) pour tout le serveur. Correctif
possible, pour tous d'un coup : après `Reconcile`, remettre à la valeur du gabarit un champ dont le type diffère, avec la valeur d'origine
gardée à part et un avertissement. À ne faire que si Cantin le veut : le jeu n'écrit jamais ces valeurs.

## Vérifié, supposé, pas couvert

- **Vérifié** : ce que liste le tableau, sur des profils fabriqués. Aucune donnée réelle ni aucun vrai DataStore n'a été touché.
- **Supposé** : le faux magasin se comporte comme celui de Roblox (erreur avant ou après écriture, délai, refus des infinis) ; les profils fabriqués
  ressemblent aux vrais. Ils viennent de l'historique de `Types/Profile`, pas de vrais joueurs.
- **Pas couvert** :
  - objet volé entre deux joueurs juste avant un plantage : les deux profils ne s'écrivent pas au même moment, l'objet peut donc
    disparaître ou se doubler (lecture du code, pas joué ; seuls les cadeaux forcent une sauvegarde, `GiftService.luau:433` et `:742`) ;
  - quotas réels de Roblox, taille maximale d'une clé ;
  - affichage côté client, qui ne touche pas la sauvegarde.
