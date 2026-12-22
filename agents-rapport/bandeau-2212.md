# Bandeau des objets ramenés d'un magasin et carte d'achat (L-999, 22/12)

Base `cb3909f3`, branche `worktree-agent-a6d972aa45baef31f`, rien poussé, ni Studio ni Play. Référence :
`docs/claude/notes/2026-12-22_bandeau_objet_vole.md`.

Interrupteurs : `SecuredBanner` true / true ; `PurchasedCard` false / true (écran d'achat, DEV seul jusqu'au test joué).

## Fait

1. **Origine de l'objet, dite par le serveur** : `ItemSecured` a un 5e argument facultatif `from`, `"Store"` (`UnboxService`) ou
   `"Player"` (`PvPService`, bot compris). Absent : l'écran d'aujourd'hui.
2. **Bandeau** (`Escape/SecuredBanner.luau`, neuf ; appelé par `UiFeelController`) : cache `Card`, `Banner`, `Veil`, `SecuredFx`,
   remplit et joue `UI_Escape.SecuredBanner`, puis remet chaque valeur de Clément. Flash, sons, champ de vision, `BigAnnounce`,
   musique et découverte d'Index : code inchangé.
3. **Carte d'achat** (`PurchasedCardController.luau`, neuf ; remote neuf `PurchaseShown`) : une à la fois, dans l'ordre. Elle attend
   la fin d'un vol, d'une visite de magasin, d'une poursuite, d'une ouverture, d'une capture ou de l'écran d'arrivée ; si l'un
   commence pendant l'affichage, elle se range puis revient. `OkButton`, toucher sur `Dim`, ButtonB.
4. **Achat** : `grantCashPack` donne l'argent comme avant ; seul l'affichage passe par `MonetizationService.CashPackShown`. Un envoi
   en erreur retombe sur le message, sans jamais refaire le don. Cadeau reçu : le message.

Fichier touché hors de la liste : `Config/Gamepad.luau` (une ligne, `Popups.UI_Obtained`, pour ButtonB). `AnnounceController`,
`CatchSceneController` et `MusicController` : rien à changer.

## Écarts avec la note, et V0

| Sujet | Choix | Raison |
| --- | --- | --- |
| Vol entre joueurs | garde la carte | réponse de la liaison, qui l'emporte sur la note |
| `UiMotion.SafeFlash` 2,3 / 0,15 | inchangé ; 1,8 / 0,2 dans `UiMotion.SecuredBanner` | sinon la carte des objets de joueurs raccourcit aussi |
| Saut de `ItemIcon` | Quad Out, deux moitiés de 0,11 s | la note donne les échelles, pas la courbe |
| Ouverture et fermeture de la carte | animation commune des fenêtres (`Motion`), sans son | la note n'en donne pas |
| Objet sans icône | `ItemIcon` caché | jamais l'image d'exemple |
| `GainIcon` du bandeau | pas déplacé | la note ne le demande que pour la carte |
| `GainIcon` de la carte | écart relu sur la maquette, sinon 0,15 de sa largeur | aucune valeur dans la note |
| Sous la carte | `UI_Toast`, `UI_Notify`, `UI_Tutorial` cachés, `UI_TheftAlert` gardé | on doit voir qu'on se fait voler |
| Don refait plus tard (achat dont le don avait échoué) | la carte | c'est un achat, l'argent vient d'arriver |

## Vérifié automatiquement

- **Banc neuf** `tools/ironix/bancs/bandeau2212-banc/run.sh` : 214 vérifications, 0 échec. Parties `ecran`, `ecranoff`, `trace`,
  `carte`, `serveur`, `serveuroff`, `origine`. `trace` compare toutes les propriétés de `UI_Escape` sur 240 images : interrupteur coupé et
  objet volé à un joueur sont identiques à `cb3909f3` ; témoin : le bandeau, lui, diffère.
- **Mutants** (`mutants.sh`) : 45 défauts posés un par un, un par règle au moins : 45 rouges.
- **Typecheck A/B** : 28 / 1 des deux côtés, aucune erreur neuve, 0 require inconnu.
- **Bancs voisins** : 55 lancés sur l'arbre `src` du commit, les rouges rejoués sur `cb3909f3`.
  - 40 sans échec, dont tuto du soir, `achats1312`, `robuxcrate`, `manette1812`, `cadeau` (988) et `cadeaumut` (16). Ces deux-là avaient
    dépassé le délai de 600 s, machine saturée : relancés avec un délai plus long.
  - 13 rouges avec les mêmes échecs que la base : `a158`, `a192`, `a465`, `a535`, `boutiquev26`, `catalogue950`, `l816`, `l885`, `lotl1612`,
    `oddsfix`, `tutogift`, `tutov4`, `tutov7`.
  - 2 rouges de plus par décision (5e argument d'`ItemSecured`) : `a502` (vert avant) et `a154` (contrôle I0a ; son I0b était déjà rouge sur
    la base, sa liste de remotes n'est plus à jour). Correctifs plus bas.

Limites : le faux Roblox calcule les tailles sans police ni `UIScale` (place exacte de `GainIcon` à voir en jeu) ; le Divin est joué avec
un faux objet, il n'y en a aucun au catalogue.

## À faire par le chef

1. Lanceur, ligne à ajouter : `"bandeau2212:$REPO/tools/ironix/bancs/bandeau2212-banc/run.sh:$REPO"`.
2. `a502` et `a154` (bancs hors dépôt) : attentes changées par décision, le 5e argument. Je ne les ai pas modifiés. Correctifs à
   ajouter après ceux d'a521 :

```perl
# a502 (essayé sur cette branche : 39 vérifications, 0 échec)
s/a\.Optional == true and #def\.Args == 4,/a.Optional == true and #def.Args == 5 and def.Args[5].Name == "from" and def.Args[5].Optional == true,/;
s/V\(def\.Args, "ITM_X", 1, 2, true, 3\) ~= nil, "Validate : un 5e argument refusé[^"]*"/V(def.Args, "ITM_X", 1, 2, true, "Store", 3) ~= nil, "Validate : un 6e argument refusé (L-999 : from)"/;
s/s\.n == 4 and s\[3\] == entry\.Weight,/s.n == 5 and s[3] == entry.Weight and s[5] == "Store",/;
# a154 (essayé : I0a repasse au vert ; I0b reste rouge, voir plus haut ; y admettre aussi PurchaseShown)
s/#def\.Args == 4 and def\.Args\[3\]/#def.Args == 5 and def.Args[5].Name == "from" and def.Args[5].Optional == true and def.Args[3]/;
```

## À confirmer par Clément

- La courbe du saut de l'icône, et l'ouverture de la carte (animation commune, sans son).
- Rien à poser : `SecuredBanner` et `UI_Obtained` sont annoncés dans le DEV v2839 (je n'ai pas ouvert Studio pour le relire).
