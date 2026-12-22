# Grande annonce (L-1008 point 4 b), 22/12

Statut : Codé · Vérifié auto. Aucun Play, rien changé dans Studio, rien poussé. Commit de code : dd347d10 (base 5539d340).

## Écran lu dans le DEV (Edit, lecture seule)
`StarterGui.UI_Announce.BigAnnounce` (refait le 22/12, sauvegarde `MapBackups/2026-12-22_UI_annonces_v2`) :
- nom du joueur : `Message` (TextLabel, texte posé « Charment got a ») ; objet : `ItemName` ;
- fond doré : `RarityBack` (ImageLabel, image blanche à dégradé gris, contour transparent, `ImageColor3` = #FFC21A) ;
- `Plate.Art` : plaque bleu nuit sous les textes, non teintée ;
- aucun `UIGradient` ni `UIStroke` sur le fond : le dégradé est dans l'image, seule la teinte change.

## Ce qui est codé (`AnnounceController`, `Features.BigAnnounceRarity` true / true)
- Carte avec `RarityBack` : `Message` = « <joueur> GOT » ; `RarityBack` à la couleur `Config/Rarities` de l'objet, rendue après l'annonce.
- Secret : l'arc-en-ciel défile (`Config/SecuredCard.RainbowPeriod`, 2 s), comme les rayons de la carte.
- Objet sans rareté connue : le doré de l'écran. Sans `RarityBack`, coupé, ou bandeau `Banner` : comme avant.
- La rareté arrivait déjà au client (`itemId`) : ni serveur ni remote touchés.

## V0 à confirmer
- « GOT » : le code écrivait déjà « Bob got a ». Lu comme « Bob GOT » (majuscules, sans article), l'objet étant sur sa ligne. La maquette de Clément n'est pas sur ce poste.
- Secret animé plutôt que rouge fixe #FF3B3B (presque le rouge du Mythic #FF3B5C).

## Lisibilité (contraste calculé, pas vu à l'écran)
- `Message`, `ItemName`, `Income` sont sur la plaque bleu nuit : le fond ne les touche pas. `ItemName` à la couleur de la rareté : 3,8 (Epic) à 9,3 (Legendary), comportement d'avant.
- À signaler à Clément : `RarityTag` (« MYTHIC! », « LUCKY! », « JACKPOT! ») est blanc, contour transparent, posé sur le fond teinté : Uncommon 1,9, Common 2,2, Rare 3,2, Mythic 3,8, Secret 1,9 à 4, Epic 4,3, Legendary 1,8 (déjà le cas sur son doré). Les cas faibles sous Mythic n'arrivent qu'avec « LUCKY! » ou « JACKPOT! ». DA non touchée.

## Vérifications
- Banc neuf `grandeannonce-banc` : 161 vérifications, 0 échec (passes on, prod, coupe ; ancienne carte dans chacune ; mutants vus).
- `bancs.sh` : fileannonces, adminannounce, adminannoncecoupe, a521, fidelitelotH verts ; a254, a475, adminannonce rouges à l'identique sur la base 5539d340 (rien de nouveau). Dossiers `.lancements-bancs/20261222-223001-dd347d10` et `20261222-223600-5539d340`.
- Typecheck A/B : 28 / 1 des deux côtés, aucune différence.

## Pour le chef
- Contrat (`Contract/UI.luau`, écran UI_Announce), ligne à ajouter : `{ Path = "BigAnnounce.RarityBack", Class = "ImageLabel", Optional = true, Note = "fond teinté à la rareté, L-1008" },`
- Lanceur (non touché), ligne à ajouter : `"grandeannonce:$REPO/tools/ironix/bancs/grandeannonce-banc/run.sh:$REPO" # L-1008 : grande annonce, GOT et fond à la rareté`
