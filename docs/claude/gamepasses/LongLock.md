# LONG LOCK (clé `FastOpen`, ex-Quick Lock) : fiche gamepass

Statut : **icône A (sablier) choisie par Clément le 14/12** ; prix à confirmer. Avant : **proposition, à valider par Clément** (13/12 au soir, pour le 14/12). Décision de Clément du 13/12 : « le quick lock se transforme en long lock, il soit 2 fois plus long le lock plutôt que 2 fois plus court » (PLAN-001 E1, liaison L-901). Rien n'est créé ni changé sur Roblox, rien n'est touché dans `src/`.

## À lire avant de coder : `DelayFactor = 2` ne fait pas Long Lock

`DelayFactor` multiplie l'**antivol des objets posés au sol** (`UnboxService.GetAntiTheftDelay`, accroche dans `MonetizationService`). Pendant l'antivol, l'objet est **volable** et ne peut pas aller sur un présentoir. Avec 2 au lieu de 0,5, l'objet resterait volable 2 fois plus longtemps : le joueur paierait un malus, et la carte mentirait. Long Lock doit allonger le **verrou de la boutique** (bouton Lock à sa porte, `SkillTreeService` dans `onLockShop`), comme le fait déjà le `CurtainBonus` du VIP.

## Fiche

| Champ | Contenu |
| --- | --- |
| Clé et nom | `FastOpen`, inchangée (attribut `PassFastOpen`, Id DEV 2098265079, PROD 2099039016, jamais supprimé ni recréé). Nom : **Long Lock** |
| Effet exact | Le verrou de la boutique dure **2 fois plus longtemps** (×2 : chiffre de Clément). Valeurs de `Config/SkillTree` : sans amélioration, 30 s (`Lock.BaseDuration`) deviennent 60 s. Amélioration Lock de l'arbre (45 et 60 s) : 90 et 120 s. Liste Upgrades (`Features.UpgradesList` : 60, 90, 120, 150 s) : 120, 180, 240 et 300 s. **V0 proposée** avec le VIP (+10 s, `CurtainBonus`) : le ×2 vient en dernier, soit (30 + 10) × 2 = 80 s, pour que « twice as long » reste vrai. **V0 proposée** aussi : le trou après le verrou (`LOCK_GAP`, 30 s, que Clément veut à 0 en E2) n'est pas doublé. L'effet Quick Lock (antivol × 0,5) disparaît : l'antivol reprend sa durée normale (`ShelfOpen.AntiTheft`). |
| Où il existe | Seulement là où le verrou de la boutique est allumé (`Features.ShopLock`). Cantin l'a coupé en PROD et dans la V1 candidate le 11/12 (ECO-001, section 1) : là, la carte est cachée et le pass n'est pas vendu, sinon il promettrait un effet absent du jeu. |
| Équilibre | Avantage défensif dans le vol entre joueurs : pendant le verrou, la porte ignore tous les coups. Aucun effet sur les revenus par rareté ni sur les renaissances. Ce n'est pas une immunité (refusée le 24/11 : Shield30, Forever Lock) : le verrou reste manuel, il se relance à sa porte, il finit, et un joueur absent perd sa protection (E2). Les voleurs ont 5 autres boutiques. **Point à trancher** : au niveau Lock 4 de la liste Upgrades, on a jusqu'à 300 s où l'on peut braquer les autres sans pouvoir être braqué (question 4). |
| Prix proposé | **99 R$, inchangé** (Config, et Creator Hub DEV et PROD : relu le 13/12 par l'API publique, 0 vente). Benchmark (relevés du 21/11, du 24/11 et d'ECO-001, section 2) : la protection de la base se vend cher dans le genre (Steal a Wild Horse : « Forever Lock » 499, VIP « +60s gate lock » ; Steal a Brainrot : verrou gratuit de 60 s, +10 s VIP). Un ×2 sur un verrou manuel est un pass d'appel, au prix d'Auto Collect. Proposition seulement : Clément et Cantin décident. |
| Description | Page Roblox : `Your shop lock lasts twice as long.` Carte de la boutique (champ `Effect`, court comme les autres) : `Shop lock lasts 2× longer` |
| Icône | `UI_Icon_GP_LongLock`, un **nouveau** Decal dans `Assets/Icons`. `UI_Icon_GP_FastOpen` garde l'image de Quick Lock : la carte la montre tant que Long Lock est coupé, en PROD par exemple. Deux variantes de la famille du 26/11 : même sceau 2FA8F0, même cadenas de Clément (22_Icon_Lock), « ×2 » à contour arrondi (règle du 13/12). **A** : cadenas + sablier presque plein (le temps qui reste) + ×2, à la place du chronomètre et des traits de vitesse. **B** : la serrure devient un cadran aux trois quarts plein, + ×2. Lisibles à 64 px. Tout tient dans la découpe ronde de Roblox (rayon max 246 px sur 248). |
| Place dans la boutique | Onglet Gamepasses, même rang (`Order = 6`, entre Auto Collect et +4 Displays), carte 2FA8F0, sans `Featured` ni « BEST VALUE ». |

Fichiers :
- icônes : `docs/claude/gamepasses/icones/longlock_2026-12-14/UI_Icon_GP_LongLock_A.png` et `_B.png` ;
- recette : `_src/build_longlock.py`, qui reprend la recette du 26/11 et le chiffre d'ICO-001 ;
- planche (512, 128, 64 px, à côté de Quick Lock, ×2 Cash et Auto Collect, puis sur la carte bleue et en pixels agrandis) : `StealAShop-Art/Captures/2026-12-14_LongLock/planche_long_lock.png`.

## Pour Ironix (texte prêt pour la liaison)

**Long Lock (PLAN-001 E1, L-901).** Quick Lock devient Long Lock : le verrou de la boutique dure 2 fois plus longtemps (Clément, 13/12). La clé `FastOpen` et les Id ne changent pas.
1. **Ne pas** passer `DelayFactor` à 2 : il multiplie l'antivol des objets posés, pendant lequel l'objet est volable. Ce serait un malus payé.
2. Mettre un interrupteur `Features.LongLock` / `LongLockDev` (règle C2).
   - Allumé : `DisplayName = "Long Lock"`, `Effect = "Shop lock lasts 2× longer"`, `Icon = "UI_Icon_GP_LongLock"`, un nouveau champ `LockFactor = 2` (type `Pass` et `passValue` à compléter), plus de `DelayFactor`. `Ready` seulement si le verrou existe dans ce jeu (`Features.ShopLock ~= false`, comme `VIP_EFFECT`) ; sinon la carte est cachée et le reçu refusé.
   - Coupé : Quick Lock exactement comme aujourd'hui.
3. Dans `SkillTreeService`, ajouter une accroche `GetLockFactor(player)` : 1 par défaut, et `LockFactor` quand MonetizationService voit FastOpen avec LongLock allumé. Dans `onLockShop`, durée = (Curtain ou `BaseDuration`, + bonus VIP) × facteur ; V0 : ×2 en dernier, trou après le verrou non doublé. `LockDone` affiche déjà la vraie durée.
4. Dans `MonetizationService`, LongLock allumé : retirer pour FastOpen l'accroche `GetAntiTheftDelay` et le `SkipWait` de `onPassAcquired`. `MESSAGES.FastOpen` ne sert plus.
5. À regarder : la tuile Lock montre ses durées sans le pass (« 60s »… dans `Labels`). V0 : laissée telle quelle.
6. Tests (Cantin) :
   - sans pass : 30 s ; avec le pass : 60 s ;
   - Lock niveau 4 de la liste Upgrades : 300 s ;
   - VIP + pass : 80 s ;
   - `ShopLock` coupé : carte cachée, reçu refusé ;
   - LongLock coupé : Quick Lock comme avant.
7. Creator Hub (Clément) : en DEV quand c'est codé dans le DEV ; en PROD seulement quand LongLock et ShopLock y sont allumés. 0 vente en DEV comme en PROD (API publique, 13/12) : aucun acheteur ne perd l'effet de Quick Lock.

## Publication, par Clément, après son choix (rien n'a été lancé)

Clé API du groupe RoundStone Studio, demandée au lancement, jamais affichée ni enregistrée.
1. Icône (Decal du groupe, API Assets en lecture et écriture), A ou B :
   `pwsh -File C:\Users\Charment\Documents\Stealashop\tools\clement\publier_icone_longlock.ps1 -Variante A`
   L'ID est noté dans `longlock_ids.csv`, puis le script écrit `poser_icone_longlock.luau` à côté des PNG. Ce fichier se colle dans la barre de commande de Studio, en Edit, sur le DEV ou le LAB : `DRY_RUN = true`, puis `false`. Ensuite `save_place` et une ligne dans le journal de Studio.
2. Creator Hub, pour le nom, la description et l'image du gamepass, avec la clé `game-pass:write` :
   - voir sans rien envoyer : `... -Variante A -CreatorHub DEV -Essai` ;
   - poser en DEV : `... -Variante A -CreatorHub DEV` ;
   - PROD, seulement le jour où Long Lock y est allumé : `-CreatorHub PROD` (il faut taper `OUI PROD`).
   Le prix et la mise en vente ne bougent pas.

## Questions

1. ~~Clément : variante A (sablier) ou B (cadran) ?~~ **A**, choisie le 14/12.
2. Clément et Cantin : on garde 99 R$ ?
3. Cantin : avec le VIP, (durée + 10) × 2 (V0) ou durée × 2 + 10 ?
4. Clément et Cantin : le verrou s'arrête-t-il quand son propriétaire frappe la porte d'un autre joueur ? Ce garde-fou est déjà proposé pour LOCK 30 MIN (ECO-001, section 5). V0 : non, comme aujourd'hui.
5. Cantin : tant que le verrou est coupé en PROD, la PROD garde Quick Lock (V0, grâce à l'interrupteur), ou retire le pass de la vente ?

## Vérifié, supposé, pas fait

- **Vérifié** :
  - code lu : `Config/Monetization` l. 280, `MonetizationService` l. 2369 et 2836, `UnboxService` l. 40 à 61, `SkillTreeService` l. 565 à 620, `Config/SkillTree` l. 289 à 298, 643 à 688 et 789 à 798 ;
  - FastOpen sur l'API publique (13/12) : « Quick Lock », 99 R$, 0 vente, en DEV comme en PROD ;
  - doc Open Cloud du PATCH game-passes (champs `name`, `description`, `imageFile`), relue le 13/12 ;
  - icônes : 512 × 512 RGBA, coins transparents, rayon max 246,1 px ;
  - lecture à 64 px sur la planche.
- **Supposé** : l'état de `Features.ShopLock` en PROD est celui de la note d'ECO-001, que je n'ai pas relue dans un profil PROD.
- **Pas fait** :
  - l'avis de ChatGPT (pas d'accès dans cette session) ;
  - un nouveau benchmark dans le navigateur : j'ai repris les relevés du 21/11, du 24/11 et d'ECO-001 ;
  - le skill `roblox-monetization-compliance`, absent ici ;
  - le script de publication : vérifié par l'analyseur de PowerShell seulement, jamais lancé.
