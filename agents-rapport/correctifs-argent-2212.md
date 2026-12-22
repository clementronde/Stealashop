# Correctifs argent (A6, A7, A8, receleur, cadeaux), 22/12

Base `8f79323e`, branche `worktree-agent-ac4437721789bdae9`, rien poussé, ni Studio ni Play. Point de départ :
`C:\StealAShop\agents\essaim-2212\bugs-argent.md`.

Interrupteur unique `MoneyFixes2212` : false / true (`Config/Features.luau:5217`). Argent et sauvegardes : essai de Cantin avant la PROD.
Aucune valeur de récompense ni de prix changée, aucun champ ni version de profil ajouté.

## Ce que le joueur verra

- **Classement de la semaine** : ce qu'il gagne dans les deux dernières minutes compte. **Les récompenses arrivent 5 à 7 minutes après
  lundi 0 h UTC, au lieu de 2 au plus.** S'il part avant, elles l'attendent à sa prochaine connexion, comme aujourd'hui.
- **Récompense de semaine en erreur** : un message en anglais lui donne son rang et lui dit à qui demander. Jamais redonnée seule.
- **Receleur, « tout vendre »** : si un objet ou un prix a changé depuis l'offre, rien n'est vendu ; la phrase existante « Hold on,
  that's not what you showed me. » s'affiche et la nouvelle offre arrive. Le clic suivant vend.
- Quêtes, temps de jeu, cadeaux : rien de visible.

## Résultat par défaut

| Défaut | Reproduit (avant) | Après, allumé | Où |
| --- | --- | --- | --- |
| A6, dernières secondes perdues | 5 vols faits, 2 écrits | 5 écrits, une seule écriture en plus | `WeeklyLeaderboardService.luau:240`, `:547`, `:876` |
| A6, deux serveurs, deux classements | Bob, premier avec 10 vols, reçoit le rang 2 | Bob 1er, Ann 2e | `:802` |
| A6 bis, trouvé en route : écriture à cheval sur minuit | une valeur de la semaine neuve (0 ou 1) écrase la semaine finie (20) | jamais envoyée | `:497` |
| A6 ter, trouvé en route : serveur en retard | compteurs de la semaine neuve remis à zéro | gardés | `:283` |
| A7, « rien donné » | récompense notée, perdue | attend, donnée une fois au passage suivant | `:718` |
| A7, don en erreur | jamais redonnée, joueur pas prévenu | jamais redonnée, joueur prévenu une fois | `:718` |
| A8, quêtes | liste retirée, quête réclamable de nouveau | liste et réclamation gardées | `QuestService.luau:142` |
| A8, temps de jeu | palier de 1 min redonné | gardé | `RewardService.luau:309` |
| Receleur | objet arrivé après l'offre vendu | refusé, puis vendu une fois la nouvelle offre confirmée | `PawnShopService.luau:552` |
| Cadeaux entre joueurs | `claiming` bloqué : cadeau suivant jamais lu | lu et donné | `GiftService.luau:471` |
| Cadeaux, trouvé en route | une erreur arrête la relecture pour **tous** les joueurs du serveur | les autres continuent | `GiftService.luau:824` |
| Quête « gagner de l'argent » | oui, mesuré : 7 200 au lieu de 14 400 | **pas corrigé**, voir plus bas | |

**A6, comment** : à minuit, chaque serveur garde les valeurs finales de ses joueurs, les écrit (seulement celles qui ont changé), réessaie
toutes les 15 s et abandonne à 240 s. Le classement fini n'est lu qu'à 300 s, quand plus aucun serveur n'y écrit. Budget
DataStore respecté comme avant (`budgetOk`). À la fermeture d'un serveur, rien n'attend : même tâche de fond qu'au départ d'un joueur.

**A8, borne** : jour enregistré à « demain » au plus, gardé ; au-delà ou illisible, nouveau tirage comme avant.

**Quête « gagner de l'argent », laissée telle quelle.** Le cas : un joueur a acheté le ×2 hors du jeu et le profil ne le connaît pas
encore. Dès la session suivante, le profil le connaît et l'objectif est juste. Corriger demanderait de retarder le tirage pour tout
le monde (écran de quêtes vide et progression perdue les premières secondes). Ce n'est pas simple, et l'écart est en faveur du joueur.

## V0

- Techniques, en tête de `WeeklyLeaderboardService` : écriture finale jusqu'à 240 s, lecture à 300 s, nouvel essai toutes les 15 s.
- Texte : `Weekly leaderboard (%s): #%d! Something went wrong with your reward. If it's missing, ask for help in our Roblox group.`

## Limites connues

- Deux serveurs donnent le même classement tant que leurs horloges diffèrent de moins de 60 s environ (marge entre 240 et 300 s).
- Serveur qui plante net juste après minuit, ou DataStore en panne plus de 4 min : les dernières valeurs sont perdues, comme avant.
- Receleur : revenir au stand sans avoir vendu, avec le **même nombre** d'objets mais d'autres objets, donne un refus de trop avant de
  vendre. Cause : le client ne renvoie que le nombre, le serveur ne sait pas laquelle des deux offres il a lue.

## Lignes à poser par le chef

1. Lanceur (`run-all-bancs.finale.sh`, fin de `BANCS=(`) :
   `"correctifsargent:$REPO/tools/ironix/bancs/correctifsargent-banc/run.sh:$REPO" # 22/12 (MoneyFixes2212) : A6, A7, A8, receleur, cadeaux ; on et off`
   `"correctifsargentmut:$REPO/tools/ironix/bancs/correctifsargent-banc/mutants.sh:$REPO" # 22/12 : 18 mutants, chacun doit rougir`
2. Facultatif, supprime le refus de trop du receleur : ajouter le prix montré à `PawnSellAll` (`Net/Definitions`, `PawnShopController.luau`
   `waiting.price`, `onSellAll`). Pas fait : hors de mes fichiers.

Clément : rien à livrer.

## Risque pour le joueur, et essai de Cantin

Risque : récompense de semaine en double ou absente, vente refusée à tort. Seul un humain peut juger si le refus du receleur se comprend.
Une fiche proposée, 3 min, DEV publié, deux objets non exposés dans l'inventaire :
- **Faire** : au receleur, « tout vendre », confirmer. Puis reprendre deux objets et recommencer en changeant d'objet en main entre les deux.
- **Observer** : vendu au premier clic les deux fois, argent versé une fois. **Problème si** « Hold on… » alors que rien n'a changé.
- La fin de semaine ne se joue pas à la main : couverte par le banc, plusieurs serveurs et horloges décalées.

## Vérifié automatiquement

- **Banc neuf** `tools/ironix/bancs/correctifsargent-banc/run.sh` : 185 vérifications, 0 échec. Vrais services ; deux passes, allumé et coupé (coupé : chaque
  défaut d'avant est attendu tel quel). Sur le `src` de la base, la passe allumée donne 34 échecs (17 et 17).
- **Zéro double don** vérifié sur : rejeu, « rien donné », erreur avant et après la création de l'objet, départ, changement de serveur.
- **Mutants** (`mutants.sh`) : 18 défauts posés un par un, 18 attrapés. `depart` survivait d'abord : le scénario ne fermait pas vraiment le serveur,
  il a été corrigé.
- **Typecheck A/B** : 28 / 1 des deux côtés, aucune différence, 0 require inconnu.
- **Bancs voisins** : 19 lancés, interrupteur coupé. 12 verts ; 6 rouges (`j2j7`, `a53`, `a266`, `a208`, `promesses`, `a485`), rejoués sur
  `8f79323e` : mêmes lignes d'échec, donc aucun nouvel échec ; `cadeau` avait dépassé le délai de 600 s, rejoué seul avec plus de temps :
  988 vérifications, 0 échec.
- **Voisins, interrupteur allumé** (copie, état du DEV) : 10 lancés, 10 verts (`robuxweek`, `streakdef`, `a314`, `caisse5`, `questretry`,
  `recompenses1412`, `playtime7`, `rewardsready`, `a409`, `a430`). `a409` et `a430` ne chargent pas `LiveFeatures` : chez eux
  l'interrupteur reste coupé, ils ne prouvent rien de plus. `cadeau`, partie serveur, allumé :
  525 vérifications, 0 échec.

Statut : Codé · Vérifié auto · validation humaine à faire.
