# L-1002, première moitié : copie d'un objet volé, côté serveur (22/12)

Statut : Codé, Vérifié auto. Pas joué, éteint partout. Base : `dad05bb7`.

## Ce qui existe

- `server/Services/RevengeService.luau` (neuf) : offre au vol, demande, attente de la sauvegarde, fenêtre d'achat, don. Son en-tête décrit le déroulé et les limites.
- `PvPService` : champ `PvPService.AfterSteal(thief, victim, entry)`, appelé une fois dans `deposit`, sous `pcall`, après l'entrée de l'objet chez le voleur et avant les sauvegardes et `ItemSecured`. Jamais pour le bot ni pour un objet rendu.
- `MonetizationService` : `Sale.revenge`, table `MonetizationService.Revenge` (`problem`, `grant`, `refresh`), une branche dans `cannotGrant`, une dans `grant`, une boucle dans `buildSales`. Le reçu suit le chemin commun (`PurchaseId`, `PendingGrants`, sauvegarde avant `PurchaseGranted`).
- `Config/Monetization` : `Revenge` (paliers, durées, messages), `RevengeOn()`, `RevengeOfferFor(rareté)`. `Config/ProductIds.Dev` : `Revenge1`, `Revenge2`, `Revenge3` à 0. `Types/Profile`, `Net/Definitions`, `Config/Features` (bloc en fin de table).
- Hors de la liste du brief : aucun fichier de `src/`.

**L'ancienne entrée `Revenge` de `Monetization.Products` reste**, avec un nouveau nom, un nouveau texte et `Ready = false` : elle n'est ni montrée ni vendue. Les bancs des reçus a38, a39 et leurs dérivés y posent un Id pour prouver qu'un produit pas prêt n'est pas livré, et s'arrêtent si elle manque. Ces bancs vivent dans les notes partagées, je n'y ai pas touché. À retirer le jour où ils changent.

## Contrat des remotes pour le lot des écrans

| Remote | Sens | Arguments | Quand |
|---|---|---|---|
| `RevengeOffer` | vers la victime | `theftId`, `thiefUserId`, `thiefName` (DisplayName), `itemId`, `income` ($/s, mutation et poids compris), `price` (Robux), `weight` ou nil, `effect` (Id de `Config/Mutations`) ou nil | au dépôt, donc avant la fin de `TheftAlert`. Pas reçu : aucune offre |
| `RevengeBuy` | vers le serveur | `theftId` | clic sur `Hit_GetBack`, 1 par seconde au plus |
| `RevengeState` | vers la victime | `theftId`, `state` | suite de l'offre, ci-dessous |
| `StealWin` | vers le voleur | `victimUserId`, `victimName`, `itemId`, `income` | au dépôt d'un vol à un vrai joueur, juste avant l'`ItemSecured` du même objet |

| `state` | Sens | Écran |
|---|---|---|
| `Opened` | fenêtre d'achat ouverte | attendre |
| `Cancelled` | fermée sans achat | l'offre se redemande |
| `Busy`, `Retry` | pas possible maintenant (achat en cours, sauvegarde en panne) | l'offre se redemande |
| `Limit`, `Expired` | copie du jour déjà prise, ou vol trop ancien | retirer l'offre |
| `Display`, `Inventory` | copie livrée, et où | fermer ; peut arriver sans `RevengeOffer` avant, chez un joueur revenu |

- Entre le clic et `Opened`, le serveur sauvegarde la fiche : une à deux secondes, 15 au plus. Le bouton doit montrer une attente.
- `Busy`, `Retry`, `Limit`, `Expired`, `Display` et `Inventory` envoient aussi un message (`Notify`, en anglais, V0). `Opened` et `Cancelled` : aucun.
- L'écran règle seul son moment (1 s après `UI_TheftAlert`, tuto, poursuite, 12 s) et l'ordre (le plus fort `income` d'abord). Le serveur accepte une demande jusqu'à 10 min après le vol.
- `StealWin` est à part d'`ItemSecured`, que le lot L-999 modifie. Clément proposait d'y ajouter la victime : possible après la fusion, en retirant ce remote.
- Quand `Revenge` s'allumera, le message `Robbed` de `PvPService` devra disparaître si l'écran le remplace. Pas fait ici.

## Les cas demandés

| Cas | Réponse |
|---|---|
| Reçu après le départ, sur un autre serveur, serveur arrêté brutalement | la fiche est sauvegardée avant l'ouverture de la fenêtre, avec de quoi livrer même après la fin de la demande |
| Inventaire et présentoirs pleins | livré dans l'inventaire, au-delà du plafond, comme la caisse |
| Autre vol entre l'offre et le reçu | la fiche demandée est marquée `Asked` ; une autre fiche ne la remplace jamais |
| Deux fenêtres ouvertes | une seule demande à la fois, la seconde reçoit `Busy` |
| Reçu en retard, fenêtre dite fermée | livre la dernière fenêtre que le serveur a ouverte pour ce prix |
| Limite du jour | vérifiée au vol, au clic et au reçu, dans les deux sens, joueur parti compris |
| Fenêtre ouverte par un client modifié, sans demande acceptée | rien de donné ni noté, reçu laissé à Roblox |
| Interrupteur coupé après un paiement | copie livrée |

Avec un client normal, un paiement n'est jamais refusé par la limite. Un client modifié peut payer deux copies le même jour entre les deux mêmes joueurs (faux signal de fermeture, puis fenêtre rouverte). La seconde attend alors chez Roblox et se livre un autre jour.

## Corrections de la relecture à fond (commit dc8fc61a)

Chaque point a d'abord été reproduit : le banc complété donne 18 échecs sur e3a3968f, 0 après.

| Point | Correction |
|---|---|
| 1. Limite contournable | `problem` vérifie la limite pour toute fiche, `Asked` comprise. Le jour compté est celui de la livraison |
| 2. Arrêt brutal | `Seen` et `Windows` sont écrits avec `Asked`, avant la sauvegarde. `makeRoom` garde ces fiches |
| 3. Signal de fermeture absent | la demande est libérée 10 min après, sur le même serveur, et `Seen` reste |
| 4. Offre abandonnée sur `Busy` | seul `Limit` arrête l'offre |
| 4. Fiches montrées sans échéance | gardées 30 jours, 30 au plus. Au plafond, plus d'offre, et aucune fiche n'est effacée |
| 4. Commentaire de `Features` | la valeur est fixée au démarrage du serveur, pas relue à chaque vol |

Trouvés en corrigeant :
- **Le même vol payé deux fois** (fenêtre dite fermée puis redemandée) : le second reçu n'avait plus de fiche. `Windows` compte les fenêtres, la fiche reste tant qu'un paiement est possible.
- **Serveur perdu avant la sauvegarde du don**, puis retour sur ce même serveur : sa mémoire ne bloque plus le reçu.

**Deux demandes se contredisent.** Un reçu ne dit pas quand il a été payé. Borner une fiche montrée à 10 min perdrait un reçu en retard. J'ai gardé le reçu : un client modifié peut payer une fiche montrée pendant 30 jours, au prix normal, dans la limite du jour et de 3 fenêtres par vol.

## Corrections de la seconde relecture (7bb429c8)

- **Copies sans fin pour un vol** : reproduit au banc (8 fenêtres dites fermées, 8 ouvertes). `Monetization.Revenge.MaxWindows = 3` (V0) : au-delà, le clic répond `Expired`, avant tout paiement. Un vol donne donc 3 copies au plus, une par jour, chacune payée.
- **Âge d'un reçu** : aucun reçu n'est refusé pour son âge. Une fenêtre permise et payée est livrée tant que la fiche existe, soit 30 jours au moins ; au banc, la troisième copie arrive 10 jours plus tard. Une fiche de plus de 30 jours part au vol suivant subi par le joueur. Un reçu encore en attente à ce moment-là ne serait plus livrable : il faudrait que la limite du jour l'ait bloqué à chaque rappel pendant 30 jours.
- **Limite entre deux serveurs, connue, pas corrigée** : Ann ouvre puis ferme une fenêtre, Bob achète, Ann paie la sienne sur un serveur où Bob n'est pas. Les deux copies sont livrées le même jour. Coût : 2 copies au plus par paire et par jour au lieu d'une, chacune payée plein prix ; le profil de chaque acheteur le borne toujours à une.
- **Renaissance** : `RebirthService` n'est pas changé. Sans `RebirthKeepAll`, il garde les 3 objets qui rapportent le plus et efface les autres, caisse exclusive comprise : il n'a aucune règle pour un objet payé. Une copie `Paid` suit donc le même sort. Avec `RebirthKeepAll`, seul l'objet demandé part. `Rebirth`, `RebirthKeepAll` et sa variante Dev sont à `false` dans `Features`.
- **`prodreset`** : un objet ordinaire `Paid` est gardé par la remise à zéro et par la restauration, celui parti depuis ne revient pas en double. Deux mutants retirent `or item.Paid == true`, un par cas.
- **À savoir sur `AdminService`** : `item.Paid` n'est lu que si l'objet est encore au catalogue (`def ~= nil`). Une copie payée d'un objet retiré du catalogue serait effacée par une remise à zéro. Pas corrigé, fichier hors de mon périmètre : `return (type(item) == "table" and item.Paid == true) or (def ~= nil and (def :: any).Exclusive == true)`.

## Profil

`Monetization.Revenge`, facultatif, sans changement de version, créé au premier vol avec offre :
- `Thefts[id] = { Thief, At, Tier, Item = { Id, Zone, Mutation, Weight, Odds }, Asked?, Seen?, Windows? }`. Au plus 10 jamais demandées et 30 déjà montrées.
- `Pairs[UserId de l'autre] = jour UTC` : seulement le jour en cours, nettoyé à chaque achat.
- `Items[uid].Paid = true` sur une copie achetée, pour la remise à zéro d'un admin. Perdu si l'objet est volé.

Un champ abîmé est remis à neuf. Une fiche illisible est retirée.

## Lignes à poser hors de mes fichiers

La ligne d'`AdminService` et les types de `Profile` sont posés par le chef dans `integration-2212`.

**`AdminService.keepPurchases`** : la remise à zéro et la copie rendue effacent aujourd'hui une copie payée. Dans `exclusive(item)`, remplacer la dernière ligne :

```lua
		return def ~= nil and ((def :: any).Exclusive == true or item.Paid == true) -- L-1002 : copie d'un objet volé, payée
```

Les deux boucles qui suivent la gardent alors comme un objet de la caisse exclusive. L'ancienne remise à zéro (`pendingReset`, plus bas) n'écrit que `Purchases` et `Monetization` : elle efface tous les objets, exclusifs compris. Je n'y propose rien.

**`Types/Profile`** : `Windows: number?` dans `RevengeTheft` (« fenêtres d'achat ouvertes pour ce vol, moins les copies livrées »), `Paid: boolean?` dans le type d'un objet, et « au plus 10 jamais demandées, 30 montrées » au lieu de « au plus Monetization.Revenge.MaxThefts ».

**`Config/Monetization`** : au-dessus de `RevengeOn`, « lus à chaque appel » devient « valeur fixée au démarrage du serveur ». `MaxThefts` ne borne plus que les fiches jamais demandées.

## Produits à créer (au nom du groupe, PROD et DEV)

| Clé | Nom | Prix | Raretés |
|---|---|---|---|
| `Revenge1` | Stolen Item Copy (Common to Rare) | 19 R$ | Commun, Peu commun, Rare |
| `Revenge2` | Stolen Item Copy (Epic, Legendary) | 49 R$ | Épique, Légendaire |
| `Revenge3` | Stolen Item Copy (Mythic and above) | 99 R$ | Mythique, Secret, Divin |

Ensuite : les Ids PROD dans `RevengeOffers` (`Config/Monetization`), les Ids DEV dans `ProductIds.Dev`, `REVENGE_READY = true`, puis `RevengeDev = true` pour le test.

## V0 prises sans Cantin

- 10 min pour demander une copie après le vol ; jour UTC, compté à la livraison ; 15 s d'attente de sauvegarde.
- Une demande sans suite bloque les suivantes 10 min sur le même serveur, 2 min au retour sur un autre.
- Une fiche montrée se garde 30 jours, 30 au plus par profil.
- La copie n'a pas d'antivol. Un objet volé sous antivol donne aussi droit à une copie.
- Une copie achetée, volée à son tour, peut être rachetée (dans la limite du jour).
- Le nom des produits et les six messages en anglais.
- Le Robux dépensé compte au classement TOP ROBUX WEEK, comme tout achat.

## Bancs

| Quoi | Où | Résultat |
|---|---|---|
| `revenge2212` | dc8fc61a | 212 vérifications, 0 échec |
| `revenge2212`, banc complété | e3a3968f | 18 échecs : les points de la relecture |
| Seconde relecture : `revenge2212`, mutants, `prodreset` | 7bb429c8 | `Validation : OUI` : 216 vérifications, 41 mutants sur 41 rouges, 193 vérifications, 0 échec. Typecheck 28 / 1, comme avant |
| Mutants | dc8fc61a | 40 sur 40 rouges, au moins un par correctif |
| Typecheck, base puis dc8fc61a | | 28 / 1 des deux côtés, 0 require inconnu |
| Voisins (49) | e3a3968f, puis les rouges sur dad05bb7 | 26 verts, 22 rouges identiques à la base, cadeau hors délai (vert sur la base, puis vert sur dc8fc61a) |
| a39, a436, stowsave, cadeau | dc8fc61a | verts, « Validation : OUI » pour l'arbre du commit (avec les deux bancs revenge2212) |

Les voisins n'ont pas tous été rejoués sur dc8fc61a : ce commit ne change que `RevengeService`, le commentaire de `Features` et le banc. Aucun journal des voisins ne cite `RevengeService`.

**Les 22 rouges sont anciens** : mêmes lignes d'échec, mot pour mot, sur dad05bb7 et e3a3968f. a29, a31, a32, a38, a53, a154, a158, a208, a254, a285, a319, a412, a485, a584, catalogue950, l440, l467level, longlock, pc1712donneesachats, profils, tenuinfos, volsave.

| Rouge demandé | Verdict | Cause |
|---|---|---|
| a412 (1) | ancien | lue dans le code : il cherche `drawCrate(): string`, signature changée le 18/12 (cd0d6836) |
| a38 (4), a319 (5) | ancien | probable : essai de gamepass du 22/12 (`GetPassOwnershipAsync`, e99d73f3), absent du faux Roblox |
| a584 (3) | ancien | probable : règles de chance du 18/12, attentes pas mises à jour |
| a32 (12) | ancien | probable : contour rouge vu par la victime seule, le banc attend celui du serveur |

Lancer le banc neuf : il n'est pas inscrit au lanceur, qui est hors du dépôt. Lignes à ajouter :

```
"revenge2212:$REPO/tools/ironix/bancs/revenge2212-banc/run.sh:$REPO"
"revenge2212mut:$REPO/tools/ironix/bancs/revenge2212-banc/mutants.sh:$REPO"
```

## Ce qu'un banc ne démontre pas

- Le vrai délai entre le clic et la fenêtre (vraie DataStore), et l'ordre réel de `PromptProductPurchaseFinished` et du reçu.
- Un reçu en retard (ou un don refait) qui passe pendant qu'une autre fenêtre du même prix est ouverte livre l'objet de cette fenêtre ; le reçu suivant livre l'autre. Aucune copie n'est perdue.
- La limite du jour entre deux serveurs (plus haut) : aucun des deux ne voit l'autre.
- Le moment où Roblox rappelle un reçu laissé en attente.

## Test humain (à deux comptes, DEV, produits créés, `RevengeDev = true`, écrans branchés)

- **Préparer** : deux comptes sur le DEV. A expose un objet Épique avec mutation, B est dans le couloir.
- **Faire** : 1. B vole l'objet et le dépose chez lui. 2. A clique GET IT BACK et paie. 3. B vole un autre objet à A. 4. A vole un objet à B. 5. Lendemain ou autre paire : A paie, puis quitte tout de suite et revient.
- **Observer** : la copie de A a la même mutation et le même poids, B garde le sien. Étapes 3 et 4 : aucune offre. Étape 5 : la copie est là au retour.
- **Problème si** : Robux débités sans objet, objet différent, deux copies, offre encore proposée le même jour entre A et B.
- **Déjà vérifié auto** : prix, copie exacte, reçu rappelé, inventaire plein, limite, demandes falsifiées.
- **Durée** : 10 min.

## À faire par le chef

- Ligne `Revenge`, `StealWin` dans `docs/claude/RESERVE-prochaines-MAJ.md` : pas ajoutée, fichier hors de mon périmètre.
- Les lignes proposées plus haut (`AdminService` avant d'allumer).
