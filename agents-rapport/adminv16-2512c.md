# L-1055, panneau admin v16 (25/12)

Statut : `Codé`, `Vérifié auto` sur un écran refait d'après la fiche. Reste à confronter aux deux vrais écrans du DEV.

## À lire d'abord : le script de pose manque
`tools/clement/ui_admin_v16_2026-12-22.luau` n'est ni dans le dépôt, ni dans aucune branche locale ou distante. Conséquences :
- le faux écran du banc vient de la fiche `docs/claude/notes/2026-12-25_admin_v16.md` ; ce qu'elle ne nomme pas (CashBox, CloseButton, − / + de la base, titres, boutons du RESET, sortes de GIVE…) prend le nom de la v10. **Le banc ne prouve donc pas que les vrais écrans portent ces noms** ;
- couleur par événement, zone et rareté : **pas codée**, aucune valeur à reprendre. Icône : celle de Config quand elle existe (LUCK, CASH, SPEED, LUCK ×3, ADMIN ABUSE), vide sinon (celle du modèle serait fausse).

Sécurité : si un nom indispensable manque, le panneau d'aujourd'hui s'ouvre et la console (F9) écrit `[Admin] UI_Admin_V16 incomplet, panneau d'avant : <noms>`. Le ContractChecker les liste aussi, en orange.

## Fait
- `Admin/PanelV16.luau` (neuf), branché par `AdminController` ; `AdminV16 = false`, `AdminV16Dev = true`, lu à chaque ouverture.
- Écran selon `HudDevice.Kind()` : `Phone` → `UI_Admin_V16_Phone` ; tablette, console, ordinateur → `UI_Admin_V16`.
- `Contract/UI.luau` : les deux écrans, facultatifs ; `UI.AdminV16Needed` = la liste qui décide « complet ».
- `PanelV6` : jour du courrier écrit dans `DayButton.Label` (v16 seulement).
- Serveur : aucun changement.

## Preuve
`bash tools/ironix/bancs/adminv16-banc/run.sh` → `banc adminv16 : 294 vérification(s), 0 échec(s)` (ordinateur, téléphone, coupé, écran absent, incomplet, passage d'un écran à l'autre, 8 mutants qui rougissent). Typecheck : 28 / 1, rien de neuf.
Pas passé par le lanceur : le banc n'y est pas inscrit. Ligne :
`"adminv16:$REPO/tools/ironix/bancs/adminv16-banc/run.sh:$REPO" # 25/12 (L-1055) : panneau admin v16 (AdminV16)`
Le banc réutilise `adminf2r-banc/faux.luau`.

Bancs voisins, pas lancés : adminf2r adminv5 adminv6 adminv6coupe adminv6b adminv6bcoupe admin1412 admin1612 admin1612coupe admin-cible adminabuse adminannounce adminannonce adminannoncecoupe adminprod adminonglets l791 l797 l880 prodreset prodresetcoupe petitsecrans pc1712donneesmail publicationpaires controle1612 a126 a167 a227 a245 a290 a312 a316 a317 a459b a470.

## V0 prises
- EventList : thèmes, puis boosts, puis événements. Les thèmes partent d'abord : la puissance choisie l'emporte sur celle du thème.
- Durée commune : boosts et thèmes. Un événement (Truck, SALE NIGHT…) garde sa durée : le panneau d'aujourd'hui n'en envoie pas. Puissance : boosts seulement.
- Sur tous les serveurs, le serveur impose 10 s entre deux événements : ils partent un par un, 10,5 s d'écart, avec le compte à rebours dans la ligne d'état. STOP annule la suite.
- Deux événements live choisis ensemble : le serveur refuse le second ; la ligne d'état garde le refus (« 2 of 3 done · … »).
- STOP n'arrête que ce qui tourne ici, sans confirmation. STOP d'un boost ou d'un thème vaut pour tous les serveurs, comme aujourd'hui.
- La sélection reste après LAUNCH. ActionLabel : SELECT / SELECTED.
- Annonce : confirmée aussi sur THIS SERVER.
- Téléphone : la sorte choisie s'écrit sur `KindMenuButton` ; choisir une sorte ou un joueur ferme le volet.

## Pas fait
- Point 4 (confirmer au-dessus de `GiveCaps`) : le serveur n'a aucun argument de confirmation, le refus reste. Hors PROD, l'argent n'a déjà plus cette borne ; la vitesse la garde.
- Écrans jamais masqués (`Config/HeistFeel.NeverMask`, interdit dans ce lot) : ajouter `"UI_Admin_V16", "UI_Admin_V16_Phone"`. Sans ça, la v16 est cachée pendant une poursuite ou une ouverture de colis, pas le panneau d'aujourd'hui.

## Ce que l'admin perd avec la v16 (à dessiner par Clément)
- MEGA LUCK, MEGA LOCK, MEGA FORCE, CLEAR BOOSTS : pas de `TargetBoostSection` ; onglet Mega caché. Il revient seul si la section est posée dans `GiveSection`.
- Titres de la semaine et AWARD (`WeeklyList`).
- Téléphone, selon la fiche : résultats du sondage et compteur de messages.
- `ClearAnnounceButton`, s'il n'est pas dans l'écran : copie de `SendAllButton` posée par le code, comme aujourd'hui.

## Risque et essai
P2 : outil d'admin, coupé en PROD, droits inchangés. Aucune fiche de test.
À essayer au DEV, une fois sur ordinateur et une fois sur téléphone : ouvrir le panneau ; si c'est l'ancien, copier la ligne `[Admin] … incomplet` de F9. Sinon choisir trois événements, LAUNCH, STOP, puis une annonce, NO puis YES.
