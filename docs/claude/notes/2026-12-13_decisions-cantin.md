# Décisions à prendre par Cantin (audit du 13/12)

Une ligne par décision, avec ma proposition par défaut (V0). Réponds par numéro : « 1 ok, 3 non : … ». Une V0 que tu valides part en code derrière un interrupteur (DEV d'abord, PROD après ton test). Détail de chaque point : `docs/claude/notes/2026-12-13_audit-general.md`.

## A. Jeu et économie

| N° | Décision | V0 proposée | Effet |
| --- | --- | --- | --- |
| 1 | Zone des cadeaux (roue, quêtes, codes) : aujourd'hui la meilleure zone des objets possédés, donc les cadeaux font monter les cadeaux | Prendre la plus haute zone **braquée** (ta règle du 02/12 : « un cadeau ne fait jamais monter ») | Cadeaux moins généreux pour ceux qui en ont profité ; plus de Secret garanti sans braquer |
| 2 | Chances des boosts de luck (×3 Luck, Server Luck) cachées en PROD (`LuckOddsHidden`, ta décision du 11/12) | Les afficher, après correction de la vue des chances (elle compte mal l'admin abuse) | Conformité à la règle Roblox des objets payants au hasard |
| 3 | ×3 Luck racheté pendant une dose : repart à 30 min, le reste est perdu | Cumuler : le rachat ajoute 30 min au temps restant | Plus d'achat qui fait perdre du temps payé |
| 4 | Gains en « minutes de revenus » (récompenses, roue, quêtes, packs d'argent) : comptent les multiplicateurs temporaires (jusqu'à ×400 en admin abuse) | Les exclure, comme le hors-ligne et le classement | Gains stables, plus d'explosion pendant un admin abuse |
| 5 | Secrets de zone 6 dans les colis du camion et du fourgon en zones 1 à 5 (3 % au lieu de 0,005 %) | Limiter aux raretés de la zone du véhicule, comme les rayons | Camion moins généreux |
| 6 | Records « Most money/s » déjà gonflés par l'ancien calcul | Les garder ; seul le calcul est corrigé pour la suite | Rien d'effacé |
| 7 | Joueur en tuto : protégé contre la batte, même quand il vole ou entre chez quelqu'un | Le propriétaire peut le frapper quand il se défend (voleur, intrus) ; le reste de la protection du tuto ne change pas | Plus de vol indéfendable par un compte neuf |
| 8 | Bulle gratuite prise pendant un ×100 payé : relance le ×100 (5 crédits au lieu de 3) | La bulle gratuite attend la fin du boost payé | Le payé donne exactement ce qui est vendu |
| 9 | Boutons Night et Day de l'admin en ligne : toujours refusés (« Day/night cycle is off. ») | Les retirer de l'admin en ligne | Plus de bouton qui ne marche pas |
| 10 | Événements LUCK ×3 (rush) et POTION RAIN : lançables en PROD, mais sans effet (luck des rayons changée en vague 62, potions retirées) | Les retirer de la liste des événements lançables | Plus de bannière qui promet un effet absent |
| 11 | Texte « The armored van waits for daylight. » affiché même de jour (moins de 150 s avant l'alerte) | « The armored van comes back after the night. » | Texte juste |
| 12 | Nuit de 15 s en PROD (tout le couloir renvoyé chez soi, puis nuit raccourcie car couloir vide) | La garder | Rien ne change |
| 13 | Couper `CashTiers`, `VIPPass`, `TrainingTiers` ou `RobuxShop` retire un effet déjà payé | Un effet acheté reste actif même si la vente est coupée (on sépare vendre et donner) | Plus d'achat payé perdu si on éteint une vente |

## B. Différences DEV / PROD : 28 fonctions allumées dans le DEV seulement

Pour chacune : **allumer en PROD** (après ton test, ligne T- de la liaison) ou **ranger dans la Réserve** (`docs/claude/RESERVE-prochaines-MAJ.md`). V0 : tout reste au DEV jusqu'à ton test ; rien n'est rangé sans ton mot.

| Groupe | Fonctions | Tests |
| --- | --- | --- |
| Correctifs de bugs (à allumer dès ton test rapide) | `NightWallClientSync` (portail de nuit), `ArmoredVanSpawnFix` (fourgon annoncé), `OutlineDecorFix`, `TreadmillGainSoundOff` (son du tapis, L-809), `GuardBlindDuringUnbox`, `GuardStoreSpeedMatch`, `BatGlassHint` | T-759, T-768, T-774, T-777, T- du portail et du fourgon (à écrire) |
| Tuto | `TutorialSafe`, `TutorialNoPaidOffers`, `TutorialTrainCheer`, `TutorialSmashHint`, `TutorialPlaceGuide` | T-776 à T-779 |
| Achats | `SleepGuardsBoost` (puis mise en vente du produit PROD) | T- à écrire |
| Boutique du joueur et défense | `ShopAttackerMark`, `ShopDefenseFling`, `LockBrokenDoor`, `LockNoCooldown`, `LockTimeLeft`, `UpgradesList` | T-763, T-764, T-769 |
| Admin | `AdminAbuseThemes`, `AdminTargetBoosts` | T-765, T-766 |
| Confort et UI | `LeaderboardTop100`, `TrailShopOneTab`, `PlaytimeFixedItem`, `PlaytimePolish`, `RevealOnCrate`, `CashPadPitchRamp` | T-769, T-770, T- d'avant |
| Analytics | `QuitAnalytics` | aucun test humain : à allumer sur ton accord |

## C. La règle de sortie C2

Aujourd'hui, 296 fonctions sont allumées en PROD pour environ 500 tests T- encore ouverts : la règle « en PROD seulement ce qui a passé un test humain » n'est plus tenue dans les faits.

| N° | Décision | V0 proposée |
| --- | --- | --- |
| 14 | Que faire de la règle C2 | La garder pour ce qui est risqué (argent, achats, sauvegardes, première minute du joueur) ; pour le reste, banc vert + ton accord suffisent |
| 15 | Les ~500 lignes T- ouvertes | Un agent les trie : déjà jouées ou obsolètes (fonction retirée, comportement changé) → retirées ; les autres regroupées en une liste courte de tests par lot |
