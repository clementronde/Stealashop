# REVENGE avec plusieurs voleurs (accepté par Clément le 25/12)

Aujourd'hui (origin/main 524b500a) : RevengeService garde déjà une fiche par vol (theftId) et chaque offre a son prix. Rien à changer côté serveur.
TheftScreensController montre les offres l'une après l'autre, 12 s chacune, la plus forte en $/s d'abord. À la place :

1. Montrer jusqu'à 3 offres ensemble, triées par $/s : la première dans le panneau actuel, les deux autres dans la bande. Une 4e attend qu'une place se libère.
2. Écran : Clément ajoute `UI_Revenge/Panel/Others` avec `Row_2` et `Row_3`. Dans chaque ligne : `ThiefName`, `ItemName`, `ItemRate`, `ItemIcon`, `GetBackButton.PriceText`, `Hit_GetBack` (74 × 46). À ajouter au contrat, facultatif : sans la bande, le jeu fait comme aujourd'hui.
   1 offre : Others caché. 2 offres : Row_2 seule, sur toute la largeur. 3 offres : les deux, moitié chacune, `ItemName` caché.
3. Un bouton = son theftId. RevengeBuy(theftId) de cette ligne, jamais celui de la première.
4. Une demande à la fois (le serveur répond Busy) : pendant la fenêtre d'achat, les autres boutons sont éteints. « ONE MOMENT... » sur la ligne touchée.
5. Display, Inventory, Limit ou Expired : la ligne part, la suivante passe en grand. Cancelled ou Retry : la ligne reste.
6. Même voleur, deux vols : après la première copie, le serveur refuse l'autre (une par jour entre deux joueurs). Retirer aussi son autre ligne tout de suite, pour ne pas proposer un achat qui sera refusé.
7. La croix ferme les trois. Un nouveau vol pendant l'affichage : il s'ajoute, mais jamais pendant qu'un achat est ouvert, et les lignes ne changent pas de place sous le doigt (attendre 1 s sans toucher).
8. Durée : 12 s pour une offre. Pour 2 ou 3 : 18 s (accepté par Clément).

## À savoir en branchant la bande (ajouté le 25/12)
1. Chercher les noms des lignes à partir de `Row_2` ou `Row_3`, jamais de `Panel` : `ThiefName`, `ItemIcon` et les autres existent aussi dans le grand panneau.
2. Bande allumée : ajouter sa hauteur dans `above()`, sinon elle dépasse en haut de l'écran.
3. `TopSpace` ne mesure que `Panel` : compter aussi la bande.
4. Deux voleurs : `Row_2.Size` = (1, 0, 1, 0), son `ItemName` et l'ombre montrés, `Row_3` caché.
