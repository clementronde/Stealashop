# Lot menage-2212 : interrupteurs morts, POTION RAIN, Réserve (22/12)

Base : `e163f6cf`, égale à `integration-2212` au lancement. Code : `303c2423`.

**Ce que le joueur verra** : rien de nouveau. Un admin ne peut plus annoncer « POTION RAIN » alors qu'aucune potion n'existe.
**Valeurs V0** : aucune. **Chez Clément** : rien. **À juger par un humain** : rien. **Risque joueur** : très faible (un événement admin en moins).

| Point | Statut | Résultat |
| --- | --- | --- |
| 1. `NightRefillSpread` | Vérifié auto, correctif à poser par le chef | Sans effet tant que `NightFreezeFix` est allumé |
| 2. `RobuxShopPreview` | **Pas touché : l'ancien chemin est vivant** | C'est l'écran montré quand on coupe les achats sans republier |
| 3. POTION RAIN | Codé, Vérifié auto | Suit `Features.Potions` |
| 4. Six interrupteurs sans ligne | Fait dans la Réserve, section G | Une raison introuvable : `AdminAllowedExact` |
| 5. `UnboxSilhouettesPrevZone`, `UnboxAisleCamera` | Noté dans la Réserve, section C | Rien de retiré |

## À poser par le chef

1. **`StoreHeistService.luau` et `Features.luau`, ensemble, après la fusion des correctifs du vol** : textes ci-dessous. Le script `tools/ironix/bancs/menage2212-banc/correctif-refillspread.pl` fait les cinq remplacements de `StoreHeistService` (entrée vers sortie standard) et s'arrête sans rien écrire si un texte a bougé.
2. **Lanceur des bancs**, à la fin de `BANCS=(` : `"menage2212:$REPO/tools/ironix/bancs/menage2212-banc/run.sh:$REPO" # 22/12 (Cantin)`
3. **Au même moment que 1** : retirer de la Réserve la ligne « Rayons remplis en 0,75 s » ; retirer du banc `a595` (hors dépôt) les contrôles D13 et D15b, et de `sansv1cand-banc/reference.tsv` les deux lignes `NightRefillSpread`. Sans cela, `a595` rougira. La partie « nuit » de `menage2212` se met seule en « SAUTÉ ».

### Correctif de `src/server/Services/StoreHeistService.luau`

Bloc 1, à supprimer :
```
--   - Features.NightRefillSpread / NightRefillSpreadDev : à la tombée de la nuit (RefillAll étalé), les magasins sont
--     remplis sur A595.RefillSpreadTime s au lieu d'un par image : environ 7 000 instances retirées et créées sur une
--     quarantaine d'images au lieu d'une douzaine (pire image du jeu, L-563 point 2).
```
Bloc 2, avant :
```
-- Motion (Shared/ClientMotion ou nil),
-- RefillSpread, et RefillSpreadTime (V0 proposé : moins que Config/Unbox.NightBoxGroupDelay, 1 s, pour garder une seule
-- annonce des colis de nuit).
StoreHeistService.A595 = (function(): { Motion: any, RefillSpread: boolean, RefillSpreadTime: number }
```
après :
```
-- Motion (Shared/ClientMotion ou nil).
StoreHeistService.A595 = (function(): { Motion: any }
```
Bloc 3, à supprimer :
```
		RefillSpread = f.NightRefillSpread == true or (f.NightRefillSpreadDev == true and isDev),
		RefillSpreadTime = 0.75,
```
Bloc 4, fin de ligne à supprimer (commentaire de `RefillAll`) :
```
 a595 (NightRefillSpread) : étalés sur A595.RefillSpreadTime s.
```
Bloc 5, avant :
```
		-- a595 (NightRefillSpread) : magasins étalés sur A595.RefillSpreadTime s (au moins une image entre deux).
		local gap = if StoreHeistService.A595.RefillSpread and #list > 1 then StoreHeistService.A595.RefillSpreadTime / (#list - 1) else 0
		-- T-506 : n° i à (i − ½) cases de window / n ; l'annonce de nuit tenue jusqu'à la fin (noteNightBoxes).
		local offset = 0
```
après :
```
		-- T-506 : n° i à (i − ½) cases de window / n ; l'annonce de nuit tenue jusqu'à la fin (noteNightBoxes).
		local gap, offset = 0, 0
```

### Correctif de `src/shared/Config/Features.luau`, deux lignes à supprimer
```
	NightRefillSpread = false, -- tombée de la nuit : rayons remplis sur 0,75 s au lieu d'un magasin par image (StoreHeistService)
	NightRefillSpreadDev = false, -- 02/12 : coupé au DEV aussi ; avec lui, l'annonce de l'aube ne voit pas le colis Secret du banc a522 (à reprendre)
```
`isDev` reste utile à `ShutterClientMotion`, dans la même fonction : ne pas le retirer.

## Preuves

**1. `NightRefillSpread`.** Vrai `StoreHeistService`, 12 magasins des zones 1 à 6. Le banc relève l'image où chaque magasin se remplit, les raretés posées, l'annonce tenue, les sorties et les envois aux clients, puis compare les relevés ligne à ligne.
- `NightFreezeFix` allumé : interrupteur coupé et allumé donnent le même relevé, sur 6 nuits de 2 min, leurs 6 aubes et une aube forcée à 1 s.
- Code retiré : même relevé qu'aujourd'hui, `NightFreezeFix` allumé ou coupé.
- **Limite** : avec `NightFreezeFix` coupé (il peut se couper à chaud), l'interrupteur allumé étalerait bien les rayons sur 0,75 s. Le retirer supprime cette possibilité, éteinte partout dans le fichier. Une clé `Feature_NightRefillSpread` au Creator Hub ne se voit pas d'ici.
- Mutant attrapé : `NightFreezeFix` n'écrase plus le délai.
- Réglage du banc, le même partout : ordre des magasins fixé par leur nom, sinon il est tiré au sort à chaque lancement.

**2. `RobuxShopPreview`.** Vrais `HudController` et `RobuxShopController`, 2 969 propriétés d'écran relevées.
- Boutique allumée : écran identique avec et sans.
- `RobuxShop` coupé : avec, le bouton SHOP reste et la boutique s'ouvre avec « Soon » ; sans, le bouton disparaît et l'écran ne s'ouvre plus.
- Ce second cas peut arriver : la clé `Feature_RobuxShop = false` du Creator Hub coupe les achats au prochain serveur, sans republier (`Shared/LiveFeatures`, en-tête). L'audit ne regardait que la valeur du fichier. Je conseille de garder l'interrupteur. `HudController` le lit aussi, et il est au lot perf-client.

**3. POTION RAIN.** `Config/LiveEvents` ne pose le format et sa pastille que si `Config/Potions.On`. La liste du panel, `AdminService`, `EventService` et l'envoi à tous les serveurs lisent cette table : aucun autre fichier à changer. Vrais `AdminService`, `EventService` et `AdminLists` :
- potions coupées : absent de la liste ; envoyé quand même, il est refusé en ligne et dans Studio, sans rien annoncer ; les autres événements marchent ;
- potions allumées : de retour à sa place, lancé avec le délai × 0,2, arrêté ;
- mutant attrapé (8 échecs). Comme les potions elles-mêmes, il revient au prochain serveur, pas à chaud.

Banc `menage2212` : 76 vérifications, 0 échec. Typecheck : 28 / 1 avant et après, aucune différence (dossier isolé `scratchpad/menage-2212`).

**Bancs voisins** (lanceur, `303c2423`, `.lancements-bancs/20261222-211632-303c2423`) : 30 joués, 24 SUCCES, 6 ECHEC_JEU, **aucun nouvel échec**.
- Rouges : `adminprod` (8), `adminjournal` (4), `evdecisions` (3), `boutiquev26` (7), `l617` (2), `oddsfix` (12). Rejoués sur le `src` de la base (`20261222-213348-303c2423`) : mêmes lignes ÉCHEC, une par une. Leur cause n'a pas été cherchée.
- Nuit : `nuitgel`, `a229`, `a595`, `murnuit`, `nuitmaison`, `nuitnettoie`, `tutonight`, `nightroutes` verts.
- Boutique Robux : `boutique1612` vert ; `boutiquev26`, `l617`, `oddsfix` rouges avant comme après.
- Événements et admin : `a162`, `a245`, `admineventguards`, `adminabuse`, `admin1612`, `adminf2r`, `adminv5`, `adminv6`, `colline`, `fileannonces`, `l851`, `pillsf2r`, `pastilles`, `luckp3`, `potions1012` verts.


## À savoir

- **Dossier partagé abîmé par ma faute** : j'ai fait mes premiers typechecks dans `scratchpad/A`, `B` et `tc`, et effacé `B`, alors qu'un autre agent s'en servait. Son typecheck est à refaire sur des copies neuves. Les résultats ci-dessus viennent de mon dossier à moi.
- `AdminAllowedExact` : éteint à sa création (`99393b04`, règle C2). Aucune raison écrite de le laisser éteint depuis. Les 4 commandes visées sont déjà dans la liste blanche : l'allumer ne changerait rien aujourd'hui. À trancher par Cantin.
- Les 86 fonctions « citées nulle part » ne sont pas touchées ; liste dans `agents/essaim-2212/interrupteurs.md`, tableau 2.
