# Correctifs argent (A6, A7, A8, receleur, cadeaux), 22/12

Base `8f79323e`, branche `worktree-agent-ac4437721789bdae9`, rien poussé, ni Studio ni Play. Point de départ :
`C:\StealAShop\agents\essaim-2212\bugs-argent.md`.

Interrupteur unique `MoneyFixes2212` : false / true (`Config/Features.luau:5418`). Argent et sauvegardes : essai de Cantin avant la PROD.
Aucune valeur de récompense ni de prix changée, version du profil inchangée. Un champ facultatif neuf : `WeeklyBoard.Failed`, créé seulement
quand une récompense de semaine est refusée pour de bon.

## Consigne de publication

**Jamais le dimanche soir. Tous les serveurs doivent être remplacés avant lundi 0 h UTC.** Un ancien serveur lit le classement dès
minuit, avant que les nouveaux aient écrit leurs dernières valeurs : les deux donneraient des rangs différents (banc A6.10 : deux
premiers). Personne n'est récompensé deux fois, même dans ce cas. Même règle pour allumer ou couper `MoneyFixes2212` à chaud.

## Ce que le joueur verra

- **Classement de la semaine** : ce qu'il gagne dans les deux dernières minutes compte. **Les récompenses arrivent 5 à 7 minutes après
  lundi 0 h UTC, au lieu de 2 au plus.** S'il part avant, elles l'attendent à sa prochaine connexion, comme aujourd'hui.
- **Récompense de semaine en erreur** : si rien n'a été créé, elle attend et arrive au prochain essai, sans message. Si un objet a pu
  être créé, ou si le refus est permanent, un message en anglais lui donne son rang et lui dit à qui demander.
- **Receleur, « tout vendre »** : si un objet ou un prix a changé depuis l'offre, rien n'est vendu ; la phrase existante « Hold on,
  that's not what you showed me. » s'affiche et la nouvelle offre arrive. Revenir au stand avec d'autres objets vend du premier coup.
- Quêtes, temps de jeu, cadeaux : rien de visible.

## Résultat par défaut

| Défaut | Reproduit (avant) | Après, allumé | Où |
| --- | --- | --- | --- |
| A6, dernières secondes perdues | 5 vols faits, 2 écrits | 5 écrits, une seule écriture en plus | `WeeklyLeaderboardService` : `keepFinal`, `writeFinal`, `Step` |
| A6, deux serveurs, deux classements | Bob, premier avec 10 vols, reçoit le rang 2 | Bob 1er, Ann 2e | `readEnded` |
| A6 bis, trouvé en route : écriture à cheval sur minuit | une valeur de la semaine neuve (0 ou 1) écrase la semaine finie (20) | jamais envoyée | `writeWeek` |
| A6 ter, trouvé en route : serveur en retard | compteurs de la semaine neuve remis à zéro | gardés | `boardOf` |
| A7, « rien donné » | récompense notée, perdue | attend, donnée une fois au passage suivant | `settle` |
| A7, don en erreur, profil changé | jamais redonnée, joueur pas prévenu | jamais redonnée, joueur prévenu une fois | `settle` |
| A7, don en erreur, profil inchangé | perdue | attend, donnée une fois | `settle` |
| A7, refus permanent | perdue en silence | gardée dans `WeeklyBoard.Failed`, joueur prévenu, semaines suivantes données | `settle` |
| A6, écriture du départ ratée | 9 vols au profil, 2 au classement | 9, écrits à l'arrivée sur un autre serveur | `boardOf` |
| A8, quêtes | liste retirée, quête réclamable de nouveau | liste et réclamation gardées | `QuestService` : `sameDay` |
| A8, temps de jeu | palier de 1 min redonné | gardé | `RewardService` : `rollover` |
| Receleur | objet arrivé après l'offre vendu | refusé, puis vendu une fois la nouvelle offre confirmée | `PawnShopService` : `offerChanged` |
| Cadeaux entre joueurs | `claiming` bloqué : cadeau suivant jamais lu | lu et donné | `GiftService` : `claim` |
| Cadeaux, trouvé en route | une erreur arrête la relecture pour **tous** les joueurs du serveur | les autres continuent | `GiftService` : `Start` |
| Cadeaux, un seul en erreur | bloque les autres cadeaux du joueur | lui seul reste gardé dans `GiftInbox` ; les autres sont donnés, sauvegardés, retirés de la DataStore | `deliver` |
| Quête « gagner de l'argent » | oui, mesuré : 7 200 au lieu de 14 400 | **pas corrigé**, voir plus bas | |

**A6, comment** : à minuit, chaque serveur garde les valeurs finales de ses joueurs, les écrit (seulement celles qui ont changé), réessaie
toutes les 15 s et abandonne à 240 s. Le classement fini n'est lu qu'à 300 s, quand plus aucun serveur n'y écrit. Budget
DataStore respecté comme avant (`budgetOk`). À la fermeture d'un serveur, rien n'attend : même tâche de fond qu'au départ d'un joueur.

**A8, borne** : jour enregistré à « demain » au plus, gardé ; au-delà ou illisible, nouveau tirage comme avant.

**Quête « gagner de l'argent », laissée telle quelle.** Le cas : un joueur a acheté le ×2 hors du jeu et le profil ne le connaît pas
encore. Dès la session suivante, le profil le connaît et l'objectif est juste. Corriger demanderait de retarder le tirage pour tout
le monde (écran de quêtes vide et progression perdue les premières secondes). Ce n'est pas simple, et l'écart est en faveur du joueur.

## Relecture profonde : ce qui a changé

1. **Arrivée d'un joueur** : ses valeurs de la semaine finie sont gardées et écrites (jusqu'à 240 s), comme pour un joueur présent.
2. **Don en erreur** : empreinte du profil (`SilentFailFix.Mark`) avant et après. Inchangée : la semaine attend. Changée : noté, jamais deux
   fois. **L'attente d'A7.2 change** : « erreur avant l'objet » attendait « jamais redonné, joueur prévenu » ; elle attend maintenant
   « donné une fois, sans message ».
3. **Cadeaux** : `pcall` par cadeau.
4. **Refus permanent** : `Invalid`, tout de suite. J'y ajoute un don raté 5 fois dans la session **alors qu'une autre semaine attend** : sans
   cela, le point 2 aurait bloqué toutes les semaines suivantes sur une erreur qui ne passe jamais. Seule en attente, une récompense
   n'est jamais abandonnée. Lisible par un admin : `WeeklyBoard.Failed = { { Stat, Week, Rank, Reason, At } }` dans le profil, plus
   une ligne de journal avec le nom et l'identifiant du joueur. Aucune commande admin ne la redonne : à compenser à la main.
5. **Receleur** : `PawnOffer` porte un numéro facultatif, `PawnSellAll` le renvoie (entier de 1 à 1e9, 2 appels par seconde comme avant).
   Le numéro ne change que si les objets ou les prix changent. Client sans numéro : règle précédente. Coupé : aucun numéro envoyé.

## V0

- Techniques, en tête de `WeeklyLeaderboardService` : écriture finale jusqu'à 240 s, lecture à 300 s, nouvel essai toutes les 15 s ;
  5 essais ratés avant de laisser passer les semaines suivantes.
- Texte : `Weekly leaderboard (%s): #%d! Something went wrong with your reward. If it's missing, ask for help in our Roblox group.`

## Limites connues

- Deux serveurs donnent le même classement tant que leurs horloges diffèrent de moins de 60 s environ (marge entre 240 et 300 s).
- Serveur qui plante net juste après minuit, ou DataStore en panne plus de 4 min : les dernières valeurs sont perdues, comme avant.
- Joueur dont l'écriture du départ a raté et qui ne revient que plus de 4 min après minuit, ou sur un serveur privé : ses dernières
  valeurs ne comptent pas.

## Lignes à poser par le chef

1. Lanceur (`run-all-bancs.finale.sh`, fin de `BANCS=(`) :
   `"correctifsargent:$REPO/tools/ironix/bancs/correctifsargent-banc/run.sh:$REPO" # 22/12 (MoneyFixes2212) : A6, A7, A8, receleur, cadeaux ; on et off`
   `"correctifsargentmut:$REPO/tools/ironix/bancs/correctifsargent-banc/mutants.sh:$REPO" # 22/12 : 32 mutants, chacun doit rougir`
2. `Types/Profile.luau`, type `WeeklyBoard`, facultatif : `Failed: { { Stat: string, Week: number, Rank: number, Reason: string, At: number } }?`
   (le service lit la table sans type, rien ne casse sans cette ligne).

Clément : rien à livrer.

## Risque pour le joueur, et essai de Cantin

Risque : récompense de semaine en double ou absente, vente refusée à tort. Seul un humain peut juger si le refus du receleur se comprend.
Une fiche proposée, 3 min, DEV publié, deux objets non exposés dans l'inventaire :
- **Faire** : au receleur, « tout vendre », confirmer. Puis reprendre deux objets et recommencer en changeant d'objet en main entre les deux.
- **Observer** : vendu au premier clic les deux fois, argent versé une fois. **Problème si** « Hold on… » alors que rien n'a changé.
- La fin de semaine ne se joue pas à la main : couverte par le banc, plusieurs serveurs et horloges décalées.

## Vérifié automatiquement

- **Banc** `tools/ironix/bancs/correctifsargent-banc/run.sh` : 277 vérifications, 0 échec. Vrais services et vrai `PawnShopController`,
  allumé et coupé (coupé : chaque défaut d'avant est attendu tel quel). Première version du banc sur le `src` de `8f79323e` : 34 échecs.
- **Ajouts de la relecture** : écriture du départ ratée (A6.8), serveur en avance de 50 s et écriture à 235 s (A6.9), serveur allumé avec
  serveur coupé (A6.10), égalités (A6.11), refus permanent (A7.4), journal par joueur (A7.5), don en erreur sans objet (A7.2 bis), cadeau
  isolé, numéro d'offre côté serveur et côté client.
- **Zéro double don** : rejeu, « rien donné », erreur avant et après l'objet, départ, changement de serveur, serveur allumé et serveur coupé.
- **Mutants** (`mutants.sh`) : 32 posés, 32 attrapés, dont `marge` (`FINAL_READ_SECONDS = 241`).
- **Typecheck A/B** contre `integration-2212` : 28 / 1 des deux côtés, aucune différence, 0 require inconnu.
- **Voisins, commit `21143376`, coupé** : 10 sur 10 verts (`a95`, `a470`, `robuxweek`, `streakdef`, `a409`, `a430`, `a314`, `caisse5`,
  `questretry`, `giftvan`), plus `cadeau` (partie serveur), 525 vérifications, 0 échec.
- **Voisins, allumé** (copie, état du DEV) : 8 sur 8 verts (les mêmes sans `a409` ni `a430`, qui ne chargent pas `LiveFeatures`), plus `cadeau`
  (partie serveur), 525 vérifications, 0 échec.
- **Avant la relecture** (`001a02e8`) : `j2j7`, `a53`, `a266`, `a208`, `promesses` et `a485` rouges avec les mêmes lignes d'échec que la base.
  Pas rejoués depuis la relecture.

Statut : Codé · Vérifié auto · validation humaine à faire.
