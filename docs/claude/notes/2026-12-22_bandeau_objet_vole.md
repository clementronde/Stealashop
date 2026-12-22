# L-999 : bandeau des objets volés et carte PURCHASED

Validé par Clément le 22/12 (« validé, pose-le »). Images de référence : `StealAShop-Art/A_VOIR_AU_REVEIL_2026-12-22/_pas_encore/obtention_objet/planche_v4.jpg` et `bandeau_entree_sortie.mp4`.

## Ce qui est posé dans le DEV v2839 (rien ne change en jeu tant que le code ne branche pas)
- `UI_Escape.SecuredBanner` : neuf, `Visible = false`.
- `UI_Obtained` : écran neuf, `Enabled = false`.
- `Card`, `Banner`, `Veil`, `SecuredFx` ne sont pas touchés.
- Les deux noms neufs sont à ajouter à `Contract/UI` (facultatifs).

## Noms du bandeau
`SecuredBanner` : `StyleCommon`, `StyleUncommon`, `StyleRare`, `StyleEpic`, `StyleLegendary`, `StyleMythic`, `StyleSecret` (ImageLabel), `Glow` (ImageLabel), `ItemIcon` (ImageLabel), `Title`, `ItemName`, `TagPlate`, `Rarity`, `GainIcon`, `Income`.

## Ce qui remplace quoi (objet volé dans un magasin PNJ, remote `ItemSecured`)
- `SecuredBanner` remplace `Card` et `Banner`. Cacher `Card`, `Banner` et `Veil`.
- Ne plus jouer `SecuredCard.Play` sur `UI_Escape.Card`, ni la pluie `SecuredFx`. `BigAnnounce` ne change pas.
- Le flash à la couleur de la rareté, les sons et le champ de vision ne changent pas.

## Remplir
- `ItemIcon.Image` : icône de l'objet.
- `ItemName.Text` : `DisplayName`. Pas de `RarityFx` dessus : il reste blanc (sinon illisible sur le fond de sa couleur).
- `Rarity.Text` : `DisplayNameUpper`, avec `RarityFx.Apply` comme aujourd'hui.
- `Income.Text` : `+{Format.money(revenu serveur)}/s`.
- Un seul `Style<Rareté>` visible (`Divine` : aucun objet ; prendre `StyleSecret`).
- `Glow` : visible pour Legendary, Mythic, Secret seulement. Rotation continue : 16 s par tour (Legendary), 12 s (Mythic, Secret).

## Animation : 2 s en tout (t = 0 au flash)
| t (s) | Quoi |
|---|---|
| 0 | flash actuel |
| 0,10 à 0,35 | le bandeau arrive de 90 px au-dessus (0,23 de la hauteur d'écran), échelle 0,8 vers 1, Back Out |
| 0,30 à 0,52 | `ItemIcon` : échelle 1, 1,16, 1 (Back Out à la montée, retour sans rebond) |
| jusqu'à 1,80 | il reste |
| 1,80 à 2,00 | il remonte de la même hauteur, Quad In, puis l'écran s'éteint |

`Config/UiMotion.SafeFlash` : `Hold` 2,3 vers 1,8 ; `OutTime` 0,15 vers 0,2. Un nouveau vol pendant l'affichage remplace le bandeau, comme aujourd'hui.

Pas de « NEW! » ni de poids sur le bandeau (éléments absents).

## Vol entre joueurs
Il aura son propre écran (pas encore dessiné). `ItemSecured` part aussi de `PvPService` : il faudra pouvoir distinguer les deux. D'ici là, le bandeau sert aux deux.

## Carte PURCHASED (`UI_Obtained`)
- Noms : `Dim`, `Card.Case`, `Card.Icon`, `Card.Title`, `Card.Tag`, `Card.ItemName`, `Card.GainIcon`, `Card.Gain`, `Card.OkButton`.
- Quand : le serveur a confirmé l'achat Robux d'un pack d'argent. Elle remplace la ligne de `UI_Toast`. Les autres achats et les cadeaux : pas décidé, ne rien changer.
- `Tag` = `CASH PACK` ; `ItemName` = nom du pack ; `Gain` = `+$X` (montant donné par le serveur) ; `Icon` = l'image du pack dans la boutique.
- `GainIcon` se place à gauche du texte de `Gain` (selon `TextBounds`).
- Fermer par `OkButton` ou un toucher sur `Dim`. Une seule à la fois ; pas pendant une poursuite ou un vol (elle attend). Le reste de l'UI est caché tant qu'elle est ouverte.
