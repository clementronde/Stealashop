# Audit des funnels d'analytics (09/12/2026, lecture seule)

Sources : `Config/Funnels.luau`, `Services/FunnelService.luau`, `Config/Tutorial.luau` (FunnelSteps) + `TutorialService.luau`, `Config/Telemetry.luau`, `TelemetryService.luau`. Interrupteurs : `Features.Analytics = true` et `Telemetry.Enabled = true` (donc rien d'éteint côté mesure).
Appels directs : 4 seulement (FunnelService:127, TelemetryService:319 et :421, TutorialService:1180). Aucun LogProgressionEvent.
Total : **7 funnels, 43 étapes** (limite Roblox 10 funnels). Légende : OK / FRAGILE (derrière `…Dev`, éteint en PROD avant le lot 1) / MORT.

## 1. Onboarding (LogOnboardingFunnelStepEvent, Tutorial.FunnelSteps:472, TutorialService logFunnel:1169) : 14 étapes
1 Arrivée sur sa parcelle (:1742/:2066) OK · 2 Premier coup vitrine (:1844) OK · 3 Vitrine cassée (:1856) OK · 4 Premier colis volé (:1871) OK, mais le colis s'ouvre maintenant sur place : le nom est faux · 5 Zone safe avec le colis (:1899/:1907/:2037) OK · 6 « Colis posé sur un établi » (:1908) FRAGILE : l'établi n'existe plus, étape 6 déclenchée avec la 5 au même endroit · 7 Premier objet révélé (:2029) FRAGILE : sens flou depuis l'ouverture sur place (déclenchée à l'antivol fini) · 8 Premier objet exposé (:2041) OK · 9 Premier encaissement (:1923) OK · 10 Premier outil acheté (:2044) OK · 11 à 13 Bot (:1242, :1245, :1673) et 14 Bot semé (:1249) : OK mais seulement pendant le tuto, avec bot.
Problèmes : l'ordre des numéros n'est pas celui du jeu (14 part avant 13) ; 5 peut être loggée de 3 endroits et 5+6 d'un coup (même appel) : sans doublon grâce à `logged[]`. Pas de trou. Tuto v3 (`Features.TutorialV3Dev`, ventouse, étape 9 du tuto sautée) : à tester, un joueur v3 peut sauter 6 ou 7. L'étape 10 « outil » dépend de l'arme qui coûte aujourd'hui plus cher (auras fusionnées) : OK mais plus rare.

## 2. FirstSteps (Funnels.luau:47-54, mode Once, nouveaux profils) : 8 étapes
1 Arrive (onProfileLoaded) OK · 2 Loaded (remote client) OK · 3 Treadmill (relevé attribut TrainingMachine) OK · 4 Window (WindowService.OnBroken, Kind NPC) OK · 5 Steal (CarryService.OnCarryStarted, NPCItem) OK, à revérifier avec l'ouverture sur place (le colis ouvert doit bien créer un portage NPCItem) · 6 Display OK · 7 CashOut OK · 8 Upgrade (ShopService.OnPurchase genre Upgrade) OK.
Doublon de fond : FirstSteps recoupe l'onboarding (arrivée, vitrine, vol, exposé, encaissement) : deux funnels pour le même parcours, mais l'un est tuto-seulement et l'autre profil neuf.

## 3. Progression (Funnels.luau:63-69, Once, tous profils) : 7 étapes
Zone1 à Zone6 (relevé de ZonesReached, posé par TelemetryService) OK : numéros 1 à 6 conservés avec les nouvelles zones, mais les NOMS (« Zone 3 atteinte ») ne disent plus quelle zone (Kiosque, navires pirates, village de Noël…). Rebirth1 (relevé Rebirths ≥ 1) OK, Features.Rebirth = true en PROD. Un ancien profil renvoie tout d'un coup à sa 1re session : OK, voulu.

## 4. RobuxShop (Funnels.luau:77-80, Session) : 4 étapes
Open (UI_RobuxShop ou UI_RobuxShop_v2, Screens) OK · View (défilement) OK · Buy (clic BuyButton) OK · Bought (MarketplaceService) OK. **FRAGILE** : `Features.RobuxShop = false` en PROD (seulement l'aperçu) : ouverture possible, achat impossible ; en DEV/TEST `PurchasesDisabled` coupe aussi les achats : Bought ne sera jamais vu avant le lot 1. Vérifier que les clés View/Buy existent dans la v2 (noms de boutons/liste de la v2 non relus ici). Caisse Robux (`RobuxCrate = false`) : absente.

## 5. WeaponShop (:88-90) : 3 étapes
Open, Buy (client), Bought (genre Tool) : OK. Pas d'étape « Vu » : écart avec RobuxShop.

## 6. AuraShop (:98-100) : 3 étapes, MORT
Auras retirées le 07/12 (`AurasRemovedDev = true`, `AurasRemoved = false` en PROD). Open/Buy restent possibles (onglet Trails), mais « Bought » de genre Aura est refusé en DEV ; ne reste que Trail. En PROD avant lot 1 les auras existent encore. À renommer/supprimer : on ne garde que les trails, déjà gérés par ce funnel, qui devrait devenir « Cosmetics ». Économie : genres `Aura` encore dans Telemetry.Economy (Sink), mort en DEV.

## 7. PlayerTheft (:108-111, Session par boutique) : 4 étapes
Enter (relevé GetIntruders) OK · Grab (OnTheftStarted) OK · Exit (porteur hors Bounds) OK · Deposit (OnTheftEnded, Stolen) OK. Risque de double session si le voleur sort et rentre pendant une prise (visit réutilisée, une seule session). Pas de funnel pour le vol raté (événement TheftFail seulement). Dépend de `PvPService` : OK. Door Breaker (`DoorBreakerDev`) : n'est pas mesuré ; l'entrée en boutique passe par la porte.

## Économie et événements custom (TelemetryService)
Économie : Income, Offline, Tool, Upgrade, Aura (MORT), Trail, Fence, DailyReward, PlaytimeReward, WeeklyReward, IndexReward, Code, Robux, Defense, Rebirth, QuestReward, WheelReward, TutorialGift, HeistBonus, SkillRefund. Pas de genre pour le Door Breaker, le coût d'une défense Door Breaker passe par `Defense` (SkillTreeService:447) : OK. Marge : 10 monnaies max (1 utilisée), 20 types de transaction (Shop, Gameplay, TimedReward, IAP, Onboarding, Code : OK).
Événements (17 sur 100) : PvPTheftSuccess/Fail, BatBoxKnockdown, GuardCatch, RewardClaimed, DefenseBought, PotionPicked, AdminCommand, RemoteRefused, DuplicateItem, ZoneReached, Rebirth, LiveEventStart/End, ItemRainPickup/Banked, QuestClaimed, WheelSpin, WindowBroken, HighRarityOpened, ItemSold, LoadingTime, PurchasePending, PurchaseHeld, RetryAfterCatch (FRAGILE : `RetryAfterCatchDev`), HeistSecured (FRAGILE : `HeistSecuredEventDev`). GuardCatch décrit « colis rattrapé » : toujours valable. PotionPicked : à vérifier (potions encore dans le jeu ?).

## Ce qui manque pour les systèmes actuels
- Braquage complet en un seul funnel : vitrine cassée, colis ouvert (aucun événement « colis ouvert sur place », seul HighRarityOpened pour Légendaire+), objet pris, déposé chez soi (HeistSecured existe mais éteint en PROD, sans lien au profil). FirstSteps ne couvre que la 1re fois.
- Poursuite : ni « semée » ni « attrapée » dans un funnel (GuardCatch seul ; aucun événement d'évasion). Impossible de calculer un taux de réussite.
- Bulles du tapis : aucune mesure (BubbleService sans télémétrie).
- 1er vol entre joueurs : PlayerTheft existe mais n'est pas « une fois par profil ».
- 1er achat Robux : étape Bought de la session de boutique, pas de marque par profil ni de lien avec la boutique v2 / starter pack.
- 1re renaissance : Rebirth1 existe (OK). Le niveau suivant n'est pas dans un funnel.
- Arbre de compétences V2 : seul l'achat de défense est mesuré ; pas de premier achat de compétence ni de refus.
- Zones : pas de nom de zone dans l'étape ; pas de mort/retour par zone.

## Funnels V1 proposés (4, aucun code)
1. **Onboarding** (onboarding natif, 9 étapes, une fois) : Arrivée parcelle, Premier coup vitrine, Vitrine cassée, Colis ouvert, Objet pris, Objet en zone safe, Objet exposé, Premier encaissement, Premier outil acheté.
2. **Braquage** (FunnelStep récurrent par braquage, 8 étapes) : Magasin approché, Vitrine cassée, Colis ouvert, Objet pris, Poursuite lancée, Poursuite semée ou Attrapé (une étape de sortie), Zone safe atteinte, Objet exposé.
3. **Progression** (une fois par profil, 10 étapes) : Zone 1 à Zone 6 (noms réels des zones), Premier achat arbre, Première bulle ×N, Première renaissance, Renaissance 2.
4. **Monétisation et PvP** (2 sessions) ou funnel unique « Social » : RobuxShop v2 (Ouverte, Offre regardée, Achat lancé, Achat réussi) et PlayerTheft (Entrée, Objet pris, Sorti, Déposé, Défense déclenchée). Les boutiques d'armes et de trails passent en événements custom (AuraShop supprimé).
Prérequis avant de coder : fixer les noms de zones, geler l'ouverture sur place, choisir où loguer la sortie de poursuite, et décider quels interrupteurs `…Dev` seront allumés en PROD au lot 1.
