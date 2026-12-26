--!strict
-- MonetizationService (DEV-100) : boutique Robux, gamepasses et produits développeur (Partie 2,
-- sections 3.1 et 4 ; Partie 1, sections 7.1, 9.5 et 9.6 ; offres, prix et valeurs :
-- Config/Monetization ; écran : RobuxShopController, côté client). MAJ 1, derrière
-- Features.RobuxShop : à false (jusqu'à la MAJ 1), ce service ne branche rien (ni accroche, ni attribut,
-- ni bonus Premium) et l'écrit une fois dans la sortie.
-- a485 (25/11, risque Robux d'a442) : ProcessReceipt est TOUJOURS branché au démarrage, boutique et caisse coupées
-- comprises (Features.RobuxShop, RobuxCrate, RobuxCrateDev, ou un Feature_* de ConfigService). Boutique coupée, un reçu
-- qui n'est pas un lot de la caisse allumée répond NotProcessedYet avec une ligne dans la sortie : Roblox le garde et le
-- rappelle, il sera livré sur un serveur où la boutique est allumée. Avant, un serveur démarré boutique coupée et caisse
-- pas prête ne branchait rien : un reçu en attente venu d'un autre serveur n'avait personne pour le traiter. Pas
-- d'interrupteur : c'est le filet des interrupteurs Robux eux-mêmes ; il ne livre rien de plus (réponses NotProcessedYet).
--
-- Offre active : Features.RobuxShop, Id ≠ 0 (créée sur le Creator Hub au nom du groupe du studio) et
-- Ready (effet codé). Un Id à 0 désactive l'offre sans erreur.
--
-- Produits développeur (MarketplaceService.ProcessReceipt, 9.6), achats idempotents :
--   - produit inconnu de Config/Monetization, ou pas codé (Ready = false) : NotProcessedYet, avec un
--     avertissement (on ne garde pas des Robux pour un effet qui n'existe pas) ;
--   - joueur absent du serveur, ou profil pas chargé au bout de Receipts.ProfileWait s : NotProcessedYet
--     (Roblox rappelle le reçu plus tard, au retour du joueur) ;
--   - PurchaseId déjà dans Purchases du profil : rien n'est redonné ;
--   - sinon l'achat est donné, puis le PurchaseId noté dans Purchases (= os.time()), dans la même
--     exécution, sans yield. Une erreur pendant le don : le PurchaseId est noté quand même (jamais deux fois le
--     même don), avec un don à refaire dans PendingGrants du profil ({ ProductId, Key, At, Tries = 1 }), sauvegardé
--     avec lui ; le joueur lit MESSAGES.PurchasePending, la télémétrie reçoit PurchasePending (Stage Failed) ;
--     audit du 13/12 (Features.GrantEffectLast / GrantEffectLastDev) : pack d'argent, pack de départ et Server Luck font
--     leur effet qui ne se refait pas (argent, tranche de chance) en dernier pas qui peut lever une erreur ; ce qui suit
--     (boost, télémétrie, publication, annonce) est protégé : une erreur là ne fait jamais redonner le don en entier ;
--   - dons à refaire (29/11) : redonnés Receipts.PendingFirstDelay s après le chargement du profil, puis toutes les
--     Receipts.PendingRetry s tant que le joueur est là (retryPending) ; un don réussi retire son entrée dans la même
--     exécution, sans yield, puis demande une sauvegarde. Produit pas vendu sur ce serveur ou cannotGrant : essai
--     remis, pas compté. Au plus Receipts.PendingMaxTries essais ratés : au-delà, l'entrée reste (jamais retirée sans
--     don), un avertissement « à compenser à la main » à chaque chargement. Un don réussi du premier coup ne passe
--     par rien de tout ça (aucun interrupteur : le chemin normal ne change pas) ;
--   - dans ces deux derniers cas, PurchaseGranted seulement quand la sauvegarde contient le
--     PurchaseId (DataService.SaveAsync, Profile.LastSavedData : la façon de faire de ProfileStore) ;
--     profil fermé avant (joueur parti) : NotProcessedYet, et le reçu rappelé au retour trouvera le
--     PurchaseId dans la sauvegarde de fin de session.
--   Purchases garde au plus Receipts.History (V0 : 500) achats : les plus anciens partent.
--
-- Gamepasses : possession lue à l'arrivée (UserOwnsGamePassAsync, dans un pcall : PassCheck.Attempts
-- essais espacés de PassCheck.RetryDelay s, puis un essai toutes les PassCheck.SlowRetry s tant que
-- Roblox ne répond pas) et à la fin d'un achat (PromptGamePassPurchaseFinished, wasPurchased = true : donné
-- seulement si UserOwnsGamePassAsync le confirme, a274 / H1 ; le signal seul ne donne rien, sauf dans Studio, place du DEV : TestBuy).
-- Tant que Roblox n'a pas répondu, la possession vue à la dernière session compte
-- (Monetization.Passes du profil, mis à jour à chaque réponse) : les objets des présentoirs bonus ne
-- retournent pas dans l'inventaire pendant les premières secondes. Un gamepass remboursé s'arrête à la
-- réponse suivante de Roblox ; un gamepass acheté pendant la session n'est jamais retiré.
--
-- Effets codés, par les points d'accroche des services (chacun garde l'accroche d'avant) :
--   ×2 Argent          DisplayService.GetIncomeMultiplier × 2
--   ×2 → ×16 Argent    L-807 (Features.CashTiers / CashTiersDev, Monetization.CashTiers) : ×2 Cash, puis CashTier4 à 16 ;
--                      même accroche, le plus haut palier possédé seul (Monetization.CashMultiplier), boost ×2 argent par-dessus
--   Offre VIP          L-804 (Features.VIPPass / VIPPassDev, Monetization.VIP) : +10 % de revenus (GetIncomeBonus, additionné
--                      à Premium) ; CurtainBonus s de plus au verrou (SkillTreeService.GetLockBonus) ; titre VIP
--                      (PlayerTitleService.Republish à chaque réponse de Roblox, Equip « VIP » à l'achat sans titre montré) ;
--                      tag [VIP] du chat côté client (VipChatTagController, attribut PassVIP)
--   Packs de Speed     L-807 (Features.SpeedPacks / SpeedPacksDev ; MonetizationService.SpeedPacks) : Speed10 à Speed480,
--                      SpeedMinutes minutes du tapis du joueur (Monetization.SpeedPackAmount), StatsService.AddSpeed
--   ×2 Entraînement    TrainingService.GetGainMultiplier × 2 (tapis et banc)
--   ×2 Vitesse         a319 (L-303) : même accroche, × 2 de plus (× 4 avec ×2 Entraînement) ; à la place du boost de
--                      10 min SpeedBoost de Config/Boosts, jamais vendu (aucun reçu, aucun temps de boost à garder)
--   ×4 Entraînement    a485 (L-351 question 2, Features.TrainingX4 / TrainingX4Dev, Monetization.TrainingLadder) : ×2
--                      Training devient ×4 Training, et l'accroche prend le plus fort de ×2 Speed et ×4 Training
--                      (Monetization.TrainingMultiplier) ; coupé : les deux ×2 se multiplient, comme avant
--   ×2 → ×64           L-547 (Features.TrainingTiers / TrainingTiersDev, Monetization.TrainingTiers) : échelle ×2 Speed,
--   Entraînement       ×4 Training, puis TrainingTier8 à 64 ; même accroche, le plus haut palier possédé seul
--                      (Monetization.TrainingMultiplier). Aucun refus d'achat : un palier acheté hors jeu compte aussi
--   +4 présentoirs    a485 (Features.ExtraStandsGate / ExtraStandsGateDev, Monetization.ExtraStands) : attribut
--   (vente)            ExtraStandsReady du Player = true quand ses présentoirs bonus DisplaySlot_21 à 20 + Stands sont
--                      utilisables (DisplayService.ExtraStandsOpen : posés dans la parcelle, ou dans le Floor_2 une fois
--                      l'étage ACHETÉ, Cantin le 25/11 ; un étage seulement posé ne suffit pas) ; la carte est cachée
--                      sans lui (sauf gamepass possédé) et la fenêtre d'achat est ouverte par le serveur (remote
--                      PromptExtraStands), qui la refuse dans ce cas. Roblox vend aussi un gamepass hors de cette
--                      fenêtre (site, client tricheur) : possédé avant l'étage, ses présentoirs s'ouvrent avec l'étage
--   Encaissement auto  DisplayService.HasAutoCollect : la caisse se vide chaque seconde, où que soit
--                      le joueur
--   Ouverture rapide   vague 52 (a170) : plus de colis posé (a158) ; Fast Open ne raccourcit plus que
--                      l'antivol d'un objet posé au sol (voir vague 31 plus bas)
--   +4 présentoirs     DisplayService.GetExtraSlots = 4 : DisplaySlot_21 à _24, au-delà du maximum de
--                      20, s'ils sont posés dans la boutique (Clément)
--   Roblox Premium     +10 % de revenus (Player.MembershipType, relu chaque seconde) :
--                      DisplayService.GetIncomeBonus + 0,1, additionné aux autres bonus en pour cent
--                      (zones complètes de l'index, IndexService)
--   Packs d'argent     Minutes des revenus actuels, ceux du HUD, bonus compris (6 packs, de 10 min à
--                      12 h, vague 63), au moins CashPacks.MinPerMinute $ par minute (Monetization.CashPackAmount)
--   Ouvrir maintenant  un produit par palier de prix (Monetization.OpenNowTier, que l'écran choisit
--                      selon l'attente du colis qui attend le plus ; a485 : 2 paliers en vente, les paliers 3 et 4
--                      coupés restent livrés s'il en arrive un reçu, RetiredTiers) ; le reçu retire jusqu'à Skip s à
--                      ce colis. Aucun colis en attente : les secondes payées vont dans
--                      Monetization.OpenNowCredit du profil, retirées des prochains colis posés
--                      a520 (L-410, Features.OpenNowOnLocked / OpenNowOnLockedDev) : E (OpenBox) sur son objet posé
--                      encore sous antivol ouvre ici la fenêtre d'achat du palier de CET objet
--                      (UnboxService.OfferSkip, Monetization.LockedSkipTier) ; le reçu de ce palier retire alors
--                      le temps à cet objet s'il attend encore (sinon à celui qui attend le plus, comme avant)
--   Vague 31 (L-112 ; décision de Cantin du 2026-11-12) : les deux mêmes achats valent pour
--                      l'antivol d'un objet posé au sol, par le même chemin : UnboxService.GetWaiting et
--                      SkipWait le comptent comme un colis en attente (Ouvrir maintenant, crédit, Fast Open à
--                      l'achat) ; Fast Open multiplie aussi UnboxService.GetAntiTheftDelay par DelayFactor
--   Pack de départ     offre unique de la 1re heure de jeu (Lifetime.PlaySeconds + la session) : boost
--                      ×2 argent 1 h (Boosts.Cash, compté seulement en jeu ; un 2e boost prolonge),
--                      Marteau (équipé s'il est plus fort que l'outil équipé), 50 000 $ ;
--                      Monetization.StarterPack = true. Racheté malgré tout (fenêtre d'achat ouverte
--                      sans l'écran) : il est redonné, avec un avertissement (le joueur a payé)
--                      Correctifs du 14/12 (Features.StarterPackToolCheck / StarterPackToolCheckDev) : l'outil absent du
--                      profil après le don lève une erreur avant l'argent : tout le pack passe en don à refaire
--   Chance du serveur  vague 72 (a247, L-216 point 8) : ServerLuck2, 4 et 8 : une tranche (facteur, durée) en
--                      file pour tout le serveur, annoncée à tous (Notify ServerLuck.AnnounceKind, nom de
--                      l'acheteur) ; seule la tranche au plus fort facteur tourne (la plus ancienne à égalité),
--                      les autres attendent ; attributs du Workspace ServerLuck, ServerLuckEndsAt, ServerLuckBy,
--                      lus par StoreHeistService (chance des colis) et le client. File perdue si le serveur s'arrête ;
--                      09/12 (Features.ServerLuckKeep / ServerLuckKeepDev, Shared/ServerLuckKeep, « Chance du serveur
--                      gardée à l'arrêt » plus bas) : allumé, le temps pas joué est rendu à chaque acheteur et repris
--                      à son prochain chargement de profil
--                      L-731 (Features.ServerLuckStairs / ServerLuckStairsDev, Shared/ServerLuckStairs) : ×4 et ×8 en
--                      escalier ; leur fenêtre d'achat est ouverte ici (remote PromptServerLuck) seulement si ×2 (pour
--                      le ×4) ou ×4 (pour le ×8) au moins tourne sur le serveur, sinon refus et message ; un reçu payé est
--                      toujours livré, même si le palier a fini entre-temps
--                      Audit du 13/12 (Features.ServerLuckPolicyServer / ServerLuckPolicyServerDev) : cette fenêtre n'est
--                      ouverte que si la règle des objets payants au hasard du compte, lue par le serveur, dit « allowed »
--   Server Cash,       L-950 (Features.RobuxCatalogL950 / RobuxCatalogL950Dev, Monetization.ServerBoosts) : ServerCash2, 4, 8
--   Server Speed       et ServerSpeed2, 4, 8 : même file, mêmes attributs par famille, même escalier, même reprise à l'arrêt
--                      que la chance du serveur (MonetizationService.ServerBoost) ; revenus ou gains du tapis de tous × facteur
--   ×2 Luck permanent  L-950 : gamepass DoubleLuck, attribut PassDoubleLuck lu par Shared/OpenLuck.PassFactorOf (chance
--                      personnelle ×2, multipliée avec la dose Luck3) ; ×32 et ×64 Cash : suite de l'échelle Cash
--   ×2 → ×64 Luck      L-1035 (Features.LuckLadder / LuckLadderDev, Monetization.LuckTiers) : DoubleLuck, puis LuckTier4 à 64 ; le
--                      plus haut palier possédé seul, sans plafond, caisse exclusive comprise (OpenLuck.PassFactorOf) ; rien ici
--   Arme ou trail      L-440 (Features.CosmeticRobuxBuy / CosmeticRobuxBuyDev, Monetization.ItemRobux ; boutons
--   en Robux           RobuxBuyButton de UI_WeaponShop et UI_AuraShop, Shared/ItemRobuxButton) : un produit par objet,
--                      vendu interrupteur allumé, boutique coupée comprise ; le reçu donne l'objet comme un achat en
--                      argent du jeu (arme équipée si plus forte, trail ajouté), sans débit (ITEM_ROBUX.grant). Même chemin
--                      idempotent que les autres produits (PurchaseId, PendingGrants). Objet déjà possédé : rien en
--                      double, reçu NotProcessedYet (V0 : on ne garde pas des Robux pour rien). Crochet de test Studio :
--                      MonetizationTest « <joueur> WeaponCrowbar » (clé de l'offre), même Id à 0
--   Bulle payante      12/12 (Features.BubblesPaid / BubblesPaidDev, Monetization.BubblesPaid, Config/Bubbles.Paid) : un
--   du tapis           produit par bulle (Bubble10, 20, 50, 100 en V0), fenêtre ouverte par BubbleService ; le reçu note le
--                      boost dans PaidBubbleBoosts du profil, appliqué à la prochaine seconde de tapis (MonetizationService
--                      .PaidBubbles, BubbleService.PaidGranted) ; livré même interrupteur coupé
--   Sleeping Guards    13/12 (Features.SleepGuardsBoost / SleepGuardsBoostDev ; Config/Boosts.SleepGuards, Ready) : vigiles de
--                      jour, de nuit et policiers du serveur endormis Duration s (Guard/Sleep), annonce à tous ; sans
--                      recharge, un rachat remet la fin à Duration s d'ici (MonetizationService.SleepGuards)
--   Invisible          L-832 (Features.InvisibleBoost / InvisibleBoostDev ; Config/Boosts.Invisible, Live et Ready = Live et Id ≠ 0) :
--                      l'acheteur invisible pour les autres joueurs et les vigiles Duration s, sauf objet tenu ou porté
--                      (InvisibleService, attribut InvisibleEndsAt du Player ; rendu : InvisibleController ; vigiles :
--                      Guard/Invisible) ; carte de l'onglet Boosts seulement (Cantin 14/12) ; sans recharge, un rachat remet la
--                      fin à Duration s d'ici (MonetizationService.Invisible). Crochet de test Studio : MonetizationTest
--                      « <joueur> Invisible », même Id à 0 et boutique coupée
--   Boutique du 14/12  L-886 (Features.VipAndX2Boosts / VipAndX2BoostsDev, Monetization.X2Boosts) : VIP à +15 % de revenus
--                      (Monetization.VIP.IncomeBonus) et ×(1 + VIP.SpeedBonus) sur les gains du tapis, sans CurtainBonus ;
--                      produits CashX2 et SpeedX2 (MonetizationService.X2) : 30 min pour le joueur seul, un rachat ajoute
--                      30 min ; fin (os.time()) dans le profil (Boosts.CashX2Until, SpeedX2Until, comptée même hors ligne)
--                      et en attribut du Player (même nom) ; ×2 sur les revenus (GetIncomeMultiplier, part temporaire comme
--                      le boost ×2 argent, multiplié avec lui) ou sur les gains du tapis. Effet gardé interrupteur coupé
--                      L-901 (Features.LockOffersL901 / LockOffersL901Dev) : produit Lock10 (MonetizationService.Lock10) :
--                      SkillTreeService.LockFor(player, secondes) verrouille sa boutique ; sans LockFor, sans parcelle ou
--                      verrou coupé (Features.ShopLock) : reçu laissé à Roblox (NotProcessedYet). Features.LongLockFactor
--                      (verrou ×2 du gamepass FastOpen, SkillTreeService) avec LockOffersL901 : FastOpen n'a plus son effet
--                      Quick Lock (antivol × DelayFactor, SkipWait à l'achat) : remplacé, pas cumulé ; un seul des deux ou
--                      coupés : comme avant
--   Pub du tapis       15/12 (L-911, Features.TreadmillAd / TreadmillAdDev, Monetization.TreadmillAd) : produit AdSpeedX2, reçu
--                      d'une pub récompensée (ProductPurchaseChannel.AdReward) ; enregistré seulement si AdRewardService.Live()
--                      (boutique coupée comprise) ; le don (MonetizationService.AdReward) appelle AdRewardService.Grant : ×2 sur
--                      les gains du tapis 30 s, en mémoire ; même chemin idempotent (une récompense par PurchaseId)
--   +1 LEVEL du tapis  L-467 partie 1 (Features.TreadmillLevelRobux / TreadmillLevelRobuxDev, Monetization.LevelSkip) : 5 paliers
--                      (un produit chacun) choisis par le serveur selon le niveau du tapis (remote PromptLevelSkip, sans
--                      argument) ; le reçu monte le tapis d'un niveau (ShopService.GrantTreadmillLevel, même suite que l'achat
--                      en $) ; niveau max ou palier trop bas pas proposé par le serveur : NotProcessedYet (MonetizationService
--                      .LevelSkip) ; une fenêtre à la fois par joueur (LevelSkip.OfferSeconds au plus). Crochet de test
--                      Studio : MonetizationTest « <joueur> LevelSkip2 », même Id à 0
--   ×2 hors ligne      Cantin 17/12 (Features.OfflineX2 / OfflineX2Dev, Monetization.OfflineDouble, 49 R$) : fenêtre d'achat
--                      ouverte par OfflineController (DoubleButton d'UI_Offline) ; le reçu verse Offline.PaidMultiplier × les
--                      gains hors ligne en attente (OfflineService.ClaimPaid) ; rien en attente : NotProcessedYet, rien donné
--                      ni noté (MonetizationService.OfflineDouble.problem) ; reçus livrés même interrupteur coupé
--   Cadeaux           Cantin 18/12 (Features.RobuxGift / RobuxGiftDev, Monetization.Gifts ; GiftService) : un produit développeur
--                      « cadeau » par offre offrable (Sale.gift). Son reçu ne passe pas par processSale : MonetizationService.Gift
--                      .receipt (posé par GiftService) le range d'abord dans la DataStore des cadeaux du destinataire, puis note
--                      le PurchaseId chez l'acheteur ; le destinataire le reçoit par MonetizationService.Gift.grant (le don de
--                      l'offre, comme un reçu) ou .grantPass. Gamepass offert : Monetization.GiftedPasses[clé] = true dans SON
--                      profil, pour toujours ; hasPass le lit avant toute réponse de Roblox (un « pas possédé » de
--                      UserOwnsGamePassAsync ne le retire jamais) : attribut Pass<Clé>, accroches et cache le voient tous
-- M global des revenus (7.1) : (1 + Premium + les autres bonus en %) × ×2 Argent × boost ×2 argent.
-- V0 : les bonus en % s'additionnent entre eux (DisplayService.GetIncomeBonus : Premium ici, l'index
-- dans IndexService ; amis, groupe et VIP viendront de la même façon), les ×2 se multiplient
-- (DisplayService.GetIncomeMultiplier).
-- Télémétrie : l'argent acheté (packs, pack de départ) part en économie « Robux »
-- (TelemetryService.LogEconomy, SKU = clé du produit).
--
-- Pas codés, juste listés (Ready = false : ni affichés ni vendus) :
--   (VIP               L-804 : codé, plus haut dans « Offre VIP » ; vendu avec Features.VIPPass / VIPPassDev)
--   Gants hydrauliques outil exclusif, puissance = 1,5 × le meilleur outil acheté, jamais plus que l'Angle Grinder
--                      (a485, L-351 question 4 : avant 2,5 × ; PowerFactor, PowerCap) : attend son modèle TOOL_ et sa
--                      règle de puissance dans ToolService
--   (Vengeance         L-1002 : téléport remplacé par la copie d'un objet volé, RevengeService et Monetization.Revenge)
--   Rideau instantané  rideau de sa boutique sans attendre la recharge : MAJ 2 (DefenseService)
--   Chance ×3          raretés boostées 15 min : cotes affichées, et offre cachée si
--                      PolicyService:GetPolicyInfoForPlayerAsync dit ArePaidRandomItemsRestricted
--   (Bouclier 30 min   a485, L-351 question 5 : retiré pour de bon, jamais créé, à ne jamais créer)
--
-- Attributs du Player, lus par l'écran (heures serveur = Workspace:GetServerTimeNow()) :
--   Pass<Clé>          true si le gamepass est possédé (PassDoubleCash…), absent sinon
--   PassKnown<Clé>     a319 : true dès que Roblox a répondu pour ce gamepass (ou achat de la session), absent avant ;
--                      le bouton du HUD qui le vend (Pass.HudButton) reste caché tant qu'il manque
--   StarterPackEndsAt  fin de l'offre du pack de départ ; absent : pas proposée (achetée, 1re heure passée)
--   StarterPackAutoOpen  L-467 (Features.StarterPackAuto) : true quand le pack de départ doit s'ouvrir seul (une fois par
--                      profil : StarterAuto) ; absent sinon. Lu par StarterPackOfferController
--   CashBoostEndsAt    fin du boost ×2 argent en cours ; absent : pas de boost
--   CashX2Until        14/12 (L-886) : fin (os.time()) du produit ×2 Cash ; absent ou passé : inactif (pastilles, L-875)
--   SpeedX2Until       14/12 (L-886) : fin (os.time()) du produit ×2 Speed ; absent ou passé : inactif
--   OpenNowReadyAt     heure où le colis qui attend le plus sera prêt ; absent : aucun colis en attente
-- Le serveur ne lit jamais ces attributs : il passe par HasPass et le profil.
--
-- API (côté serveur) :
--   MonetizationService.IsEnabled() -> boolean           Features.RobuxShop
--   MonetizationService.HasPass(player, key) -> boolean  gamepass possédé (clé de Config/Monetization)
--   MonetizationService.GetIncomeMultiplier(player) -> number
--       Part de la boutique Robux dans le M global (Premium, ×2 Argent, boost) ; boutique coupée : le
--       boost seul.
--   MonetizationService.GetTemporaryIncomeMultiplier(player) -> number
--       Part temporaire de ce M global : le boost ×2 argent s'il est en cours, sinon 1. Pour les gains
--       hors ligne (DEV-102, OfflineService), qui ne comptent pas les boosts.
--   MonetizationService.AddCashBoost(player, seconds) -> boolean
--       Boost ×2 argent : prolonge celui en cours de `seconds` (pour les récompenses, DEV-101) ; false
--       si le profil n'est pas chargé ou la durée invalide. Sans yield.
--   MonetizationService.GetHeldReceipts(player) -> { [PurchaseId]: trace }   01/12 : reçus gardés pour restriction
--   MonetizationService.PaidRandomPolicy(player) -> "allowed" | "restricted" | "unavailable"
--       01/12 (L-583) : règle Roblox des objets payants au hasard pour ce joueur, lue par le SERVEUR (voir « Objets
--       payants au hasard » plus bas). Yield au 1er appel d'un joueur ; ensuite gardée pour la session, sans yield.
--   MonetizationService.StartGiftReveal(player, itemId, startRarity?, chance?, effect?, boxZone?) -> boolean
--       a517 : boxZone = zone écrite « ZONE N » sur le colis (UnboxService.GiveZoneBoxItem, TagZone), sinon nil
--   MonetizationService.StartWheelReveal(player, itemId, startRarity?, chance?, effect?, boxZone?, show?) -> boolean
--       Cantin 29/11 (WheelStoreReveal) : la même pour le colis de la roue, show = GiftShow (luck du compteur, zone de
--       l'échelle) ; show nil : exactement StartGiftReveal
--       a309 (Cantin, 22/11) : la scène d'ouverture de la caisse exclusive (Crate.Reveal, mêmes règles) pour un
--       colis offert déjà donné (paliers de temps de jeu, RewardService) ; true si elle est lancée. Sans yield.
--       Cantin 06/12 (Features.WeightAllBoxes) : dernier argument facultatif `weight` des deux = poids tiré de l'objet
--       (UnboxService, ZoneBoxGift.Weight), montré par la carte avec sa taille ; nil : 10 kg, comme avant.
--
-- Boutique coupée (Features.RobuxShop = false) : ni reçu livré (a485 : ProcessReceipt branché, NotProcessedYet), ni
-- gamepass, ni bonus Premium, ni pack de départ, ni Ouvrir maintenant, ni crochet de test. Seul le boost ×2 argent reste
-- branché (DEV-101, les
-- récompenses quotidiennes et de temps de jeu le donnent, Partie 2, 3.3) : temps restant gardé dans
-- Boosts.Cash, compté seulement en jeu, attribut CashBoostEndsAt, ×2 dans DisplayService.GetIncomeMultiplier.
-- 29/11 : son suivi (Heartbeat) n'est branché que pendant un boost en cours (« Suivi des boosts, à la demande »).
--
-- Crochet de test, STUDIO SEULEMENT (Ids encore à 0 : aucun achat réel possible) :
-- workspace:SetAttribute("MonetizationTest", "<joueur> <Clé>") (barre de commande serveur ; joueur =
-- nom ou UserId). Une clé de gamepass le donne pour la session, comme un achat ; une clé de produit
-- (OpenNow1 et OpenNow2 pour un palier d'Ouvrir maintenant en vente) passe par le même don qu'un reçu, avec un
-- faux PurchaseId « STUDIO-<GUID du Play>-n » (a297 : unique d'un Play à l'autre, le profil DEV garde ses
-- Purchases). Hors de Studio, l'attribut n'est pas écouté.
-- a285 (21/11) : Crate1, Crate3 et Crate10 pour un lot de la caisse exclusive, avec Features.RobuxCrate, même
-- quand la boutique est coupée (seules ces clés sont alors acceptées).
--
-- Caisse exclusive (a285, L-247, L-252) : un produit par lot (Monetization.Crate.Packs, x1, x3, x10), vendu avec
-- Crate.Ready et Features.RobuxCrate. Le reçu fait Count tirages selon Crate.Odds parmi Crate.Items (objets
-- Exclusive_* de Config/Items, hors colis et hors index) ; chaque objet entre dans l'inventaire (Items du profil,
-- même au-delà de sa place : Crate.IgnoreInventoryMax) et un message le nomme. Même chemin idempotent que les
-- autres produits (PurchaseId noté avec le don, sauvegarde attendue).
-- a294 (21/11, Cantin) : vendue quand Monetization.Crate.Live et Ready (Features.RobuxCrate partout, ou RobuxCrateDev
-- dans le jeu DEV), même boutique coupée : ProcessReceipt est alors branché pour les seuls lots de la caisse (tout
-- autre reçu : NotProcessedYet ; a485 : ProcessReceipt branché dans tous les cas). Ouverture (Crate.Reveal, V0 de Cantin) : après le don, RevealStarted à tous avec un
-- plan tiré ici (Shared/UnboxPlan : nombre de coups de la rareté tirée, cote finale = 100 / sa chance), pour l'objet le
-- plus rare du lot, colis posé devant l'acheteur (ShopId Crate.Reveal.ShopId : aucun magasin) ; acheteur immobilisé
-- (StatsService, clé CrateReveal) et protégé (attribut RevealProtected) jusqu'à son RevealDone, sa mort, son départ
-- ou le plafond UnboxPlan.serverMaxSeconds, puis RevealEnded à tous. Hors zone safe (Crate.Reveal.SafeZoneOnly), ou
-- pendant une autre cinématique : objets donnés sans ouverture.
-- a297 (21/11) : avec une ouverture, les messages « you got … » partent à sa fin (avec RevealEnded, quelle qu'en soit la
-- cause ; joueur parti : aucun), sans celui de l'objet montré ; sans ouverture, tous tout de suite. Le don ne bouge pas.

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local HttpService = game:GetService("HttpService")

local Shared = ReplicatedStorage.Shared
local Features = require(Shared.Config.Features)
local Items = require(Shared.Config.Items)
local Monetization = require(Shared.Config.Monetization)
local Rarities = require(Shared.Config.Rarities)
local Tools = require(Shared.Config.Tools)
local Format = require(Shared.Format)
local Net = require(Shared.Net.Net)
local Announce = require(Shared.Announce) -- a254 (L-240 point 3)
local OpenLuck = require(Shared.OpenLuck) -- a489 : interrupteur du modèle R2 (OpenLuck.V2), qui lit la dose Luck3
local ShelfOpen = require(Shared.Config.ShelfOpen) -- a489 : dose Luck3 (ShelfOpen.LuckV2)
local ProfileTypes = require(Shared.Types.Profile)

local DataService = require(script.Parent.DataService)
local DisplayService = require(script.Parent.DisplayService)
local ShopService = require(script.Parent.ShopService)
local TelemetryService = require(script.Parent.TelemetryService)
local ToolService = require(script.Parent.ToolService)
local TrainingService = require(script.Parent.TrainingService)
local UnboxService = require(script.Parent.UnboxService)

type Data = ProfileTypes.Data
type MonetizationData = ProfileTypes.Monetization
type Pass = Monetization.Pass
type Product = Monetization.Product
type Tier = Monetization.OpenNowTier
type CratePack = Monetization.CratePack

-- Un produit développeur en vente : le produit, et son palier pour Ouvrir maintenant ; a285 : le lot de la
-- caisse exclusive (product = CRATE_PRODUCT).
-- L-440 : item = l'arme ou le trail vendu en Robux (product : produit propre à l'offre, ITEM_ROBUX.product).
-- 12/12 (BubblesPaid) : bubble = la bulle payante du tapis achetée (product : produit propre, MonetizationService.PaidBubbles).
-- 15/12 (L-911) : ad = la récompense de la pub du tapis (product : MonetizationService.AdReward.productOf).
-- L-467 partie 1 : levelTier = numéro du palier « +1 LEVEL » du tapis acheté (product : MonetizationService.LevelSkip.productOf).
-- Cantin 17/12 : offline = le ×2 des gains hors ligne (product : MonetizationService.OfflineDouble.productOf).
-- Cantin 18/12 (cadeaux) : gift = l'offre offerte par ce produit cadeau (product : gift.Product ; reçu : MonetizationService.Gift).
-- L-817, L-905 : context = une offre proposée selon l'endroit (product : context.Product ; don : MonetizationService.ContextOffers).
-- L-1002 : revenge = le palier de la copie d'un objet volé (product : revenge.Product ; don : MonetizationService.Revenge).
type Sale = { product: Product, tier: Tier?, pack: CratePack?, item: Monetization.ItemRobuxOffer?, bubble: Monetization.BubbleOffer?, ad: boolean?, levelTier: number?, offline: boolean?, gift: Monetization.GiftOffer?, revenge: Monetization.RevengeOffer?, context: Monetization.ContextOffer? }

-- 22/12 (Trials) : Trial = essai gratuit ; Unsure = Roblox le dit possédé mais n'a pas dit s'il est acheté. count : l'achat,
-- s'il est prouvé plus tard, compte au classement (fait ou commencé dans cette séance). nones : réponses « plus rien » de suite.
type TrialEntry = { kind: "Trial" | "Unsure", count: boolean, nones: number }

-- Ce que ce service sait d'un joueur présent.
type State = {
	known: { [string]: boolean }, -- [clé] = true : Roblox a répondu (ou achat pendant la session)
	owned: { [string]: boolean }, -- [clé] = true : possédé, d'après cette réponse
	bought: { [string]: boolean }, -- [clé] = true : acheté pendant la session (jamais retiré)
	sessionStart: number?, -- os.time() du chargement du profil
	boostUntil: number?, -- os.clock() de fin du boost ×2 argent
	boostEndsAt: number?, -- heure serveur de fin du boost (attribut CashBoostEndsAt)
	starterEndsAt: number?, -- heure serveur de fin de l'offre (attribut StarterPackEndsAt)
	starterAutoAt: number?, -- L-467 : os.clock() où le pack de départ s'ouvrira seul (StarterAuto) ; nil : pas encore prévu
	starterFreeAt: number?, -- 22/12 : os.clock() où le tuto a été vu fini (StarterAuto)
	starterCashAt: number?, -- 22/12 : os.clock() où un encaissement de la séance a été vu
	starterReturning: boolean?, -- 22/12 : tuto déjà fini au premier relevé de la séance
	trial: { [string]: TrialEntry }?, -- 22/12 : [clé] : effet donné sans achat prouvé (Trials)
	trialAt: number?, -- 22/12 : os.clock() de la prochaine relecture des essais
	trialBusy: number?, -- 22/12 : os.clock() du début de la relecture en cours
	starterAutoDone: boolean?, -- L-467 : plus rien à prévoir dans cette séance (ouvert, déjà montré, offre finie)
	pendingAt: number?, -- 29/11 : os.clock() du prochain essai des dons à refaire (PendingGrants) ; nil avant le profil
	pendingLoad: boolean?, -- 29/11 : true jusqu'au 1er essai après le chargement du profil
	tested: { [string]: boolean }?, -- 26/12 : [clé] : gamepass donné par un achat d'essai dans Studio, jamais gardé (TestBuy)
}

type PendingGrant = ProfileTypes.PendingGrant

local IS_STUDIO = RunService:IsStudio()

-- Attributs du Player (voir l'en-tête ; mêmes noms dans RobuxShopController).
local PASS_ATTRIBUTE_PREFIX = "Pass"
local PASS_KNOWN_PREFIX = "PassKnown" -- a319 : réponse de Roblox reçue (HudMenuController)
local STARTER_ATTRIBUTE = "StarterPackEndsAt"
local BOOST_ATTRIBUTE = "CashBoostEndsAt"
local OPEN_NOW_ATTRIBUTE = "OpenNowReadyAt"
-- Attribut du Workspace du crochet de test (Studio seulement).
local TEST_ATTRIBUTE = "MonetizationTest"
-- V0 proposé, absent du doc : cadence (s) du suivi des boosts, de l'offre et des attributs.
local TICK = 1

-- Messages lus par le joueur (Notify « Info »), en anglais (L-036). V0 proposés, absents du doc.
local MESSAGES = {
	PassUnlocked = "%s unlocked!",
	FastOpen = "Quick Lock: anti-theft 2× shorter!", -- a485 (L-351 question 3) : avant « Fast Open: … »
	CashPack = "+%s added to your cash!",
	-- Vague 53 : plus de colis en base, ces textes parlent aussi de l'antivol d'un objet (V0, anglais).
	OpenNowReady = "Your item is UNLOCKED!",
	OpenNowShorter = "Your item's anti-theft is %s shorter!",
	OpenNowCredit = "No item is waiting: Open Now will speed up your next anti-theft.",
	OpenNowCreditUsed = "Open Now: your new item's anti-theft is %s shorter!",
	-- Vague 31 (L-112, Cantin 2026-11-12) : les mêmes achats sur l'antivol d'un objet posé au sol.
	OpenNowUnlocked = "Anti-theft removed: your item is UNLOCKED!",
	OpenNowShorterItem = "Your item's anti-theft is %s shorter!",
	OpenNowCreditUsedItem = "Open Now: your new item's anti-theft is %s shorter!",
	StarterPack = "Starter Pack: +%s, a Hammer and ×2 Cash for 1 hour!",
	-- a285 (21/11) : un message par objet sorti de la caisse exclusive (rareté, nom). V0 proposé, absent du doc.
	-- a485 (L-415) : le nom de la caisse vient de Monetization.Crate.DisplayName (V0 « Exclusive Crate », une seule valeur).
	-- Texte d'origine, gardé pour la détection d'a412 par les lanceurs de bancs : CrateItem = "Exclusive Crate: you got %s %s %s!"
	CrateItem = Monetization.Crate.DisplayName .. ": you got %s %s %s!", -- a412 : article, rareté (DisplayName), objet
	-- a485 (L-351, Cantin le 25/11) : achat de +4 Displays refusé tant que l'étage de la boutique n'est pas acheté. V0.
	ExtraStandsFloor = "Buy your shop's 2nd floor first!",
	-- a489 : dose de chance personnelle Luck3 donnée (facteur, minutes). V0 proposé, absent du doc.
	-- Luck P3 additive (18/12, Monetization.LuckP3Texts) : la dose ne change pas les colis du rayon, seulement leur contenu.
	PersonalLuck = if (Monetization :: any).LuckP3Texts == true then "×%s Luck for %s min: better items! Luck bonuses add up." else "×%s Luck for %s min: rarer boxes!",
	-- 29/11 (don raté) : achat payé dont le don a échoué, gardé dans PendingGrants et redonné plus tard. V0 proposé.
	PurchasePending = "Your purchase will be delivered shortly.",
	-- 01/12 (L-583) : V0 proposés. Reçu d'un objet payant au hasard tant que la règle du compte n'a pas pu être lue.
	PaidRandomRetry = "We couldn't check your account yet. Your purchase is on hold, try again in a moment.",
	-- 01/12 (L-583) : V0 proposé. Reçu payé, restriction du compte confirmée : rien donné ; %s = code d'aide (heldCode).
	-- 01/12 (Cantin) : V1, aide par le groupe Roblox du jeu ; le joueur garde son code et ne rachète rien.
	PaidRandomHeld = "This item isn't available on your account, so it wasn't delivered. Don't buy it again: keep your support code %s and ask for help in our Roblox group.",
	-- L-440 : arme ou trail acheté en Robux (mêmes textes que l'achat en argent du jeu, ShopService). V0.
	ItemBought = "%s bought!",
	ItemBoughtEquipped = "%s bought and equipped!",
}

-- a489 (décision de Cantin, a479) : dose de chance personnelle du produit Luck3 (Config/ShelfOpen.LuckV2). Don seulement
-- avec le modèle de chance R2 (OpenLuck.V2 : Features.LuckModelV2, ou LuckModelV2Dev dans le jeu DEV), qui seul la lit ;
-- coupé, un reçu Luck3 répond NotProcessedYet (rien noté). Attributs du Player PersonalLuck (facteur) et PersonalLuckEndsAt
-- (heure serveur de fin), écrits par ce service seul ; fin gardée dans le profil (Boosts.PersonalLuckEndsAt, heure serveur) :
-- la dose continue de passer hors ligne et revient au retour tant qu'elle n'est pas finie. 2e achat pendant une dose : la
-- fin repart de maintenant + PersonalMinutes, le facteur ne se cumule pas (V0).
local PERSONAL_LUCK_KEY = "Luck3"
local LUCK_V2 = ShelfOpen.LuckV2

local MonetizationService = {}
-- Après les services dont il remplace les accroches (100) ; avant TutorialService (200) et
-- TelemetryService (210).
MonetizationService.Priority = 150
-- 08/12 (Features.SilentFailFix ; sur la table du module, plafond de 200 registres) : Shared/SilentFailFix s'il est là ;
-- absent : coupé. Lu par verifyPurchase (gamepass pas encore vu juste après l'achat).
MonetizationService.SilentFix = (function(): any
	local ok, result = pcall(function(): any
		return require(Shared.SilentFailFix)
	end)
	return if ok and type(result) == "table" then result else nil
end)()

local enabled = false
local states: { [Player]: State } = {}
local passesById: { [number]: Pass } = {}
local salesById: { [number]: Sale } = {}
local testCount = 0
-- a297 (21/11) : un GUID par Play pour le faux PurchaseId du crochet de test (« STUDIO-<GUID>-n ») : le profil DEV garde
-- ses Purchases d'un Play à l'autre, un compteur seul retombait sur un ancien reçu (déjà donné, rien de plus).
local testSession: string? = nil

-- a285 (21/11) : la caisse exclusive, vendue comme un produit (un Id par lot, Monetization.Crate.Packs). En vente
-- seulement si son don est codé (Crate.Ready) et Features.RobuxCrate. a294 : et Crate.Live (DEV : RobuxCrateDev).
local CRATE = Monetization.Crate
local CRATE_PRODUCT: Product = {
	Key = "Crate",
	Tab = "Offers",
	Order = 0,
	DisplayName = CRATE.DisplayName, -- a485 (L-415) : V0 « Exclusive Crate », réglé dans Monetization.Crate
	Effect = "",
	Icon = "",
	Price = CRATE.UnitPrice,
	Id = 0, -- inutilisé : un Id par lot
	Ready = CRATE.Ready == true and CRATE.Live == true, -- a294 : don codé et caisse allumée dans ce jeu
}
local crateRandom = Random.new()
-- Vague 72 (a247) : file des tranches de chance du serveur (voir Monetization.ServerLuck).
-- 09/12 (ServerLuckKeep) : userId = UserId de l'acheteur (à qui le reste est rendu à l'arrêt du serveur).
type LuckSlice = { multiplier: number, remaining: number, by: string, userId: number? }
local luckQueue: { LuckSlice } = {}
-- 09/12 (Features.ServerLuckKeep ; sur la table du module, plafond de 200 registres) : Shared/ServerLuckKeep s'il est
-- là ; absent : coupé. État et fonctions de la reprise dans luckKeep (« Chance du serveur gardée à l'arrêt », plus bas).
MonetizationService.LuckKeep = (function(): any
	local ok, result = pcall(function(): any
		return require(Shared.ServerLuckKeep)
	end)
	return if ok and type(result) == "table" then result else nil
end)()
-- L-731 (Features.ServerLuckStairs ; sur la table du module, plafond de 200 registres) : Shared/ServerLuckStairs s'il est
-- là ; absent (bancs à liste de modules fixe) : aucune règle, comme avant.
MonetizationService.LuckStairs = (function(): any
	local ok, result = pcall(function(): any
		return require(Shared.ServerLuckStairs)
	end)
	return if ok and type(result) == "table" then result else nil
end)()
-- 11/12 (Features.PromiseFixes ; sur la table du module, plafond de 200 registres) : Shared/PromiseFixes s'il est là ;
-- absent (bancs à liste de modules fixe) : coupé. Lu par processSale (reçu pas livrable, RobuxDelivered) et retryPending.
MonetizationService.Promise = (function(): any
	local ok, result = pcall(function(): any
		return require(Shared.PromiseFixes)
	end)
	return if ok and type(result) == "table" then result else nil
end)()
-- Cantin 18/12 (L-975, Features.WeeklyRobuxBoard ; sur la table du module, plafond de 200 registres) : classement « TOP ROBUX
-- WEEK ». `source` = la vente livrée (lot de la caisse, palier, sinon le produit) ou le gamepass acheté : son prix de
-- Config/Monetization va à WeeklyLeaderboardService.AddRobux (jamais une valeur du reçu ni du client). Récompense d'une pub :
-- rien (aucune vente). Appelé une fois par achat livré, sans yield ; service absent ou en erreur : rien (l'achat n'en dépend pas).
function MonetizationService.WeeklyRobux(player: Player, source: any)
	if type(source) ~= "table" or source.ad then
		return
	end
	local priced: any = if source.product == nil then source elseif source.pack ~= nil then source.pack elseif source.tier ~= nil then source.tier else source.product
	local price = if type(priced) == "table" then priced.Price else nil
	if type(price) ~= "number" then
		return
	end
	local ok, problem = pcall(function()
		local module = script.Parent:FindFirstChild("WeeklyLeaderboardService")
		if module ~= nil then
			(require :: any)(module).AddRobux(player, price)
		end
	end)
	if not ok then
		warn(`[MonetizationService] classement TOP ROBUX WEEK : {problem}`)
	end
end
-- L-804 (Features.VIPPass, Monetization.VIP ; sur la table du module, plafond de 200 registres) : offre VIP. Services
-- voisins cherchés au premier besoin, sans require croisé au chargement (absents d'un banc : rien) : PlayerTitleService
-- (titre VIP) et SkillTreeService (verrou). Fonctions plus bas (« Offre VIP »).
MonetizationService.VIP = { modules = {} :: { [string]: any } }
function MonetizationService.VIP.service(name: string): any
	local modules = MonetizationService.VIP.modules
	if modules[name] == nil then
		local ok, result = pcall(function(): any
			local module = script.Parent:FindFirstChild(name)
			return if module ~= nil then (require :: any)(module) else nil
		end)
		modules[name] = if ok and type(result) == "table" then result else false
	end
	return if modules[name] then modules[name] else nil
end
-- Titres du joueur republiés (le titre VIP suit le gamepass), offre VIP allumée seulement. Sans yield.
function MonetizationService.VIP.republish(player: Player)
	local titles = if Monetization.VIP.Live then MonetizationService.VIP.service("PlayerTitleService") else nil
	if titles and type(titles.Republish) == "function" then
		local ok, err = pcall(titles.Republish, player)
		if not ok then
			warn(`[MonetizationService] titres de {player.Name} (VIP) : {err}`)
		end
	end
end
-- Audit du 13/12 (achats ; agents/audit-1312/achats-rapport.md) : interrupteurs de l'audit (Features.ServerLuckPolicyServer…),
-- lus par Shared/LiveFeatures.On au moment de l'action ; module absent (banc à liste de modules fixe) : tous coupés, comme
-- avant. Sur la table du module (plafond de 200 registres).
MonetizationService.Audit = {
	live = (function(): any
		local ok, result = pcall(function(): any
			return require(Shared.LiveFeatures)
		end)
		return if ok and type(result) == "table" then result else nil
	end)(),
}
function MonetizationService.Audit.on(name: string): boolean
	local live = MonetizationService.Audit.live
	return live ~= nil and live.On(name) == true
end
-- 14/12 (L-901) : FastOpen est-il Long Lock maintenant (Features.LongLockFactor et LockOffersL901 allumés) ? Sinon Quick Lock.
-- Cantin 20/12 (Features.GrantedPasses) : gamepasses offerts par le studio (Config/GrantedPasses, par UserId), possédés comme
-- s'ils étaient achetés ; module absent ou interrupteur coupé : rien, comme avant. Sur la table du module (plafond des registres).
MonetizationService.Granted = (function(): any
	local ok, result = pcall(function(): any
		return (require :: any)(Shared.Config:FindFirstChild("GrantedPasses"))
	end)
	return if ok and type(result) == "table" then result else {}
end)()
function MonetizationService.IsGranted(player: Player, key: string): boolean
	if not MonetizationService.Audit.on("GrantedPasses") then
		return false
	end
	local entry = MonetizationService.Granted[player.UserId]
	return type(entry) == "table" and entry[key] == true
end
function MonetizationService.Audit.longLock(): boolean
	return MonetizationService.Audit.on("LongLockFactor") and MonetizationService.Audit.on("LockOffersL901")
end
-- Cantin 26/12 (« les achats dans le team test », Features.TeamTestPurchases) : achat d'essai dans Studio. En essai d'équipe, Roblox
-- n'appelle jamais ProcessReceipt et dit toute fenêtre d'achat fermée sans achat : rien n'est donné. Ici, la demande d'achat ne passe
-- pas par Roblox : le serveur la vérifie et la livre par le chemin du vrai reçu (processReceipt) ou du gamepass (acquirePass).
--   allowed() : le serveur est dans Studio ET dans la place du DEV ; faux partout ailleurs (PROD, TEST, LAB, DEV publié).
--   Aucune trace d'un vrai achat : le reçu « STUDIO-ESSAI-… » n'est jamais noté dans le profil, ni dette, ni classement TOP ROBUX WEEK, ni
--   RobuxDelivered ; gamepass pour la séance seulement (State.tested). Ce qui est donné (argent, objets, temps) reste dans le profil DEV.
--   V0 : le pack de départ d'essai se donne comme le vrai : Monetization.StarterPack = true et son arme restent dans le profil DEV.
MonetizationService.TestBuy = {
	PlaceId = 131580149465482, -- place « Steal a Shop DEV »
	Prefix = "STUDIO-ESSAI-",
	Attribute = "TestPurchases", -- sur le Workspace : le client demande au serveur au lieu d'ouvrir la fenêtre de Roblox
	count = 0,
}
function MonetizationService.TestBuy.allowed(): boolean
	local ok, here = pcall(function(): any
		return (require :: any)(Shared.Config.GameEnv).IsDev == true and (game :: any).PlaceId == MonetizationService.TestBuy.PlaceId
	end)
	return IS_STUDIO and ok and here == true
end
function MonetizationService.TestBuy.on(): boolean
	return enabled and MonetizationService.TestBuy.allowed() and MonetizationService.Audit.on("TeamTestPurchases")
end
function MonetizationService.TestBuy.is(purchaseId: string): boolean
	return string.sub(purchaseId, 1, #MonetizationService.TestBuy.Prefix) == MonetizationService.TestBuy.Prefix
end
-- Avant d'ouvrir une fenêtre d'achat de Roblox : vrai = achat d'essai lancé à la place, ne rien ouvrir. Livré au tour suivant : ce que
-- l'appelant note juste après (palier proposé, objet visé) est déjà là, comme pour un vrai reçu. Sans yield.
function MonetizationService.TestBuy.prompt(player: Player, id: number, isPass: boolean): boolean
	if not MonetizationService.TestBuy.on() then
		return false
	end
	task.defer(MonetizationService.TestBuy.run, player, id, isPass, true)
	return true
end
-- L'attribut du Workspace suit l'interrupteur, à chaud compris : coupé, les clients rouvrent la fenêtre de Roblox.
function MonetizationService.TestBuy.publish()
	Workspace:SetAttribute(MonetizationService.TestBuy.Attribute, if MonetizationService.TestBuy.on() then true else nil)
end
-- Features.GrantEffectLast : un pas fait après l'effet définitif d'un don (boost, télémétrie, publication, annonce) ; une
-- erreur n'est qu'un avertissement : le don est fait et noté, il ne passe pas en PendingGrants (jamais redonné en entier).
function MonetizationService.Audit.after(what: string, fn: (...any) -> ...any, ...: any): (boolean, any)
	local ok, result = pcall(fn, ...)
	if not ok then
		warn(`[MonetizationService] {what} en erreur après le don ({result}) : don fait, pas refait`)
	end
	return ok, result
end
-- Décisions de Cantin du 13/12 (docs/claude/notes/2026-12-13_decisions-cantin.md), sur la table du module (plafond de 200
-- registres). n° 13 (Features.PaidEffectKept, lu une fois au démarrage dans Init, comme Features.RobuxShop) : boutique coupée,
-- passKept = vrai : un gamepass possédé garde son effet (possession lue à l'arrivée, attributs Pass<Key>, accroches des
-- services) ; rien n'est vendu (ni carte, ni fenêtre d'achat, ni fin d'achat écoutée). Coupé : boutique coupée = aucun
-- gamepass, comme avant. Les interrupteurs d'une offre (CashTiers, TrainingTiers, VIPPass) : Config/Monetization.
MonetizationService.Decisions = { passKept = false }
-- Cantin 18/12 (cadeaux, Features.RobuxGift) : ce que GiftService lit et pose ici (fonctions plus bas, « Cadeaux »).
-- receipt : traitement du reçu d'un produit cadeau, posé par GiftService.Init ; nil (service absent) : reçu laissé à Roblox.
MonetizationService.Gift = {
	receipt = nil :: ((player: Player, offer: Monetization.GiftOffer, productId: number, purchaseId: string, spent: number?) -> Enum.ProductPurchaseDecision)?,
}
-- L-1002 (Features.Revenge) : raison de ne pas livrer et don de la copie d'un objet volé, posés par RevengeService.Init ; nil
-- (service absent) : reçu laissé à Roblox. Chemin idempotent commun (PurchaseId, PendingGrants).
MonetizationService.Revenge = {
	problem = nil :: ((player: Player, data: any, offer: Monetization.RevengeOffer) -> string?)?,
	grant = nil :: ((player: Player, data: any, offer: Monetization.RevengeOffer) -> string)?,
	refresh = nil :: any, -- (player) : inventaire remis à jour après un don (refreshInventory)
}
local luckKeep: any = { closed = false, store = nil, storeTried = false, warned = false }
local luckClock: number? = nil -- os.clock() du dernier décompte ; nil file vide
-- 29/11 (boucle à la demande) : branche le suivi des boosts s'il ne tourne pas (voir « Suivi des boosts », plus bas).
-- Appelé au départ d'un boost ×2 argent, d'une chance personnelle ou du serveur et au chargement d'un profil qui en a un.
local startBoostLoop: () -> () = function() end

------------------------------------------------------------------------------
-- Outils
------------------------------------------------------------------------------

local function log(message: string)
	if IS_STUDIO then
		print(`[MonetizationService] {message}`)
	end
end

local function notify(player: Player, message: string)
	local ok, err = pcall(function()
		Net.Server.Notify:Fire(player, message, "Info")
	end)
	if not ok then
		warn(`[MonetizationService] Notify vers {player.Name} : {err}`)
	end
end

local function serverNow(): number
	return Workspace:GetServerTimeNow()
end

-- « 1:00 », « 7:30 » : une durée d'attente, comme le minuteur des colis.
local function duration(seconds: number): string
	local whole = math.max(0, math.ceil(seconds))
	return string.format("%d:%02d", whole // 60, whole % 60)
end

local function setAttribute(player: Player, name: string, value: any)
	if player.Parent == Players and player:GetAttribute(name) ~= value then
		player:SetAttribute(name, value)
	end
end

-- a489 : attributs de la dose Luck3 (nil, nil : aucune dose).
local function publishPersonalLuck(player: Player, factor: number?, endsAt: number?)
	setAttribute(player, LUCK_V2.PersonalAttribute, factor)
	setAttribute(player, LUCK_V2.PersonalEndsAtAttribute, endsAt)
end

-- Tables v3 du profil (DataService) ; nil si le profil est absent ou abîmé.
local function monetizationOf(data: Data?): MonetizationData?
	local value = if data then (data :: any).Monetization else nil
	return if type(value) == "table" then value else nil
end

local function boostsOf(data: Data?): ProfileTypes.Boosts?
	local value = if data then (data :: any).Boosts else nil
	return if type(value) == "table" then value else nil
end

local function finite(value: any): number
	return if type(value) == "number" and value == value and math.abs(value) < math.huge then value else 0
end

------------------------------------------------------------------------------
-- Gamepasses
------------------------------------------------------------------------------

local function hasPass(player: Player, key: string): boolean
	if not enabled and not MonetizationService.Decisions.passKept then
		return false
	end
	-- Cantin 18/12 (cadeaux) : gamepass offert par un autre joueur, noté pour toujours dans le profil (GiftedPasses) : possédé,
	-- quoi que Roblox réponde (il ne connaît pas ce cadeau : UserOwnsGamePassAsync dit « pas possédé »).
	local monetization = monetizationOf(DataService.Get(player))
	local gifted = if monetization then (monetization :: any).GiftedPasses else nil
	if type(gifted) == "table" and gifted[key] == true then
		return true
	end
	if MonetizationService.IsGranted(player, key) then
		return true
	end
	local state = states[player]
	if state and state.known[key] then
		return state.owned[key] == true
	end
	-- Roblox n'a pas encore répondu : la possession vue à la dernière session, sûre (true) ou dans le doute (« Unsure », C43).
	local cache = if monetization then (monetization :: any).Passes else nil
	return type(cache) == "table" and (cache[key] == true or cache[key] == "Unsure")
end

local function passValue(key: string, field: "Multiplier" | "DelayFactor" | "Stands", default: number): number
	local pass = Monetization.PassByKey[key]
	local value = if pass then (pass :: any)[field] else nil
	return if type(value) == "number" then value else default
end

-- Essais gratuits des gamepasses (Cantin 22/12, Features.PassTrials ; doc Roblox « Passes > Free trials », lue le 22/12). Pendant un
-- essai, UserOwnsGamePassAsync répond true et PromptGamePassPurchaseFinished part comme pour un achat ; à sa fin, aucun signal.
-- GetPassOwnershipAsync dit la vérité : Owned = acheté, Active = accès en ce moment. Un essai donne donc l'effet, mais :
-- ni cache du profil, ni WeeklyRobux, ni « acheté pendant la session » ; relu toutes les Recheck s : fini, l'effet est retiré ;
-- acheté pendant l'essai, il devient un achat (compté une fois). Son bonus d'argent est temporaire comme un boost : hors des
-- gains hors ligne (GetTemporaryIncomeMultiplier). Dans le doute (panne, réponse vide : Unsure), l'effet est donné, le cache du
-- profil garde ce doute (C43 : Passes[clé] = "Unsure", jamais à la place d'un true), pour que l'acheteur revenu pendant une autre
-- panne garde son gamepass ; la première réponse de Roblox le remplace (acheté : true ; essai, pas possédé : rien).
-- On relit jusqu'à « Owned » ; retiré seulement après deux réponses « plus rien » de suite
-- (doute : UserOwnsGamePassAsync doit le dire aussi), jamais sur une panne. Attribut PassTrial<Clé> : essai certain, la boutique laisse acheter. Coupé :
-- possédé, comme avant. Aucun reçu n'est touché.
MonetizationService.Trials = { Recheck = 60, Confirm = 10, BusyMax = 300 } -- V0 : 60 s, comme PassCheck.SlowRetry ; 10 s avant la 2e réponse vide ; une relecture bloquée est reprise après 300 s
function MonetizationService.Trials.entry(state: State?, key: string): TrialEntry?
	local trial = if state then state.trial else nil
	return if trial then trial[key] else nil
end
function MonetizationService.Trials.on(state: State?, key: string): boolean
	return MonetizationService.Trials.entry(state, key) ~= nil
end

-- L'effet ne tient qu'à un essai certain : un gamepass offert par un joueur (GiftedPasses, inconnu de Roblox) reste à lui, et
-- dans le doute il compte en entier (packs, gains hors ligne, cadeau refusé) : peut-être un acheteur.
function MonetizationService.Trials.only(player: Player, key: string): boolean
	local entry = MonetizationService.Trials.entry(states[player], key)
	if entry == nil or entry.kind ~= "Trial" then
		return false
	end
	local monetization: any = monetizationOf(DataService.Get(player))
	local gifted = if monetization then monetization.GiftedPasses else nil
	return not (type(gifted) == "table" and gifted[key] == true)
end

-- C43 : l'effet ne tient qu'à un doute gardé par une séance d'avant : Roblox n'a encore rien dit dans celle-ci. Ni un achat prouvé
-- (un achat fait maintenant compte au classement), ni un cadeau.
function MonetizationService.Trials.noted(player: Player, key: string): boolean
	local state = states[player]
	local monetization: any = monetizationOf(DataService.Get(player))
	if state == nil or state.known[key] or monetization == nil or MonetizationService.IsGranted(player, key) then
		return false
	end
	local gifted = monetization.GiftedPasses
	return type(monetization.Passes) == "table" and monetization.Passes[key] == "Unsure" and not (type(gifted) == "table" and gifted[key] == true)
end

-- Acheté (« Owned »), en essai (« Trial »), « None » : ni l'un ni l'autre ; « Unsure » : pas de réponse après PassCheck.Attempts
-- essais. Coupé : « Owned », comme avant. Yield.
function MonetizationService.Trials.read(player: Player, pass: Pass): "Owned" | "Trial" | "None" | "Unsure"
	if not MonetizationService.Audit.on("PassTrials") then
		return "Owned"
	end
	for attempt = 1, Monetization.PassCheck.Attempts do
		local ok, info = pcall(function(): any
			return (MarketplaceService :: any):GetPassOwnershipAsync(player, pass.Id)
		end)
		if ok and type(info) == "table" then
			return if info.Owned == true then "Owned" elseif info.Active == true then "Trial" else "None"
		end
		if player.Parent ~= Players then
			break
		elseif attempt == Monetization.PassCheck.Attempts then
			warn(`[MonetizationService] {player.Name} : essai ou achat du gamepass {pass.Key} ? Roblox ne répond pas ({info}) : effet donné, relu dans {MonetizationService.Trials.Recheck} s`)
		else
			task.wait(Monetization.PassCheck.RetryDelay)
		end
	end
	return "Unsure"
end

-- À noter avant setOwned. Un essai déjà vu le reste pendant une panne, sauf nouvelle fin d'achat (Trials.start). Sans yield.
function MonetizationService.Trials.note(state: State, key: string, trial: boolean, count: boolean)
	local list = state.trial or {}
	local before = list[key]
	list[key] = {
		kind = if trial or (before ~= nil and before.kind == "Trial") then "Trial" else "Unsure",
		count = trial or count or (before ~= nil and before.count),
		nones = 0,
	}
	state.trial = list
	if state.trialAt == nil then
		state.trialAt = os.clock() + MonetizationService.Trials.Recheck
	end
end
function MonetizationService.Trials.clear(state: State, key: string)
	local list = state.trial
	if list ~= nil then
		list[key] = nil
		if next(list) == nil then
			state.trial = nil
			state.trialAt = nil
		end
	end
end

-- Garde la possession dans le profil (cache de la prochaine arrivée). « Unsure » (C43) : un doute, qui n'efface pas un achat sûr.
local function writeCache(player: Player, key: string, owned: boolean | "Unsure")
	local monetization = monetizationOf(DataService.Get(player))
	if monetization == nil then
		return
	end
	local raw = monetization :: any
	if type(raw.Passes) ~= "table" then
		raw.Passes = {}
	end
	if owned ~= "Unsure" or raw.Passes[key] ~= true then
		raw.Passes[key] = if owned then owned else nil
	end
end

-- 22/12 : writeCache d'une réponse de Roblox : un essai n'est jamais gardé, un doute l'est comme un doute (C43).
function MonetizationService.Trials.cache(player: Player, state: State, key: string)
	if state.tested ~= nil and state.tested[key] then
		return -- 26/12 : achat d'essai (TestBuy) : le profil garde ce qu'il disait
	end
	local entry = MonetizationService.Trials.entry(state, key)
	if state.owned[key] == true and entry ~= nil and entry.kind == "Unsure" then
		writeCache(player, key, "Unsure")
	else
		writeCache(player, key, state.owned[key] == true and entry == nil)
	end
end

local function publishPass(player: Player, key: string)
	setAttribute(player, PASS_ATTRIBUTE_PREFIX .. key, if hasPass(player, key) then true else nil)
	setAttribute(player, "PassTrial" .. key, if MonetizationService.Trials.only(player, key) then true else nil)
end

-- Note la réponse de Roblox (ou un achat) pour `pass`.
local function setOwned(player: Player, pass: Pass, owned: boolean, why: string)
	local state = states[player]
	if state == nil or (not owned and state.bought[pass.Key]) then
		return -- acheté pendant la session : une réponse plus ancienne ne le retire pas
	end
	local before = hasPass(player, pass.Key)
	state.known[pass.Key] = true
	state.owned[pass.Key] = owned
	MonetizationService.Trials.cache(player, state, pass.Key) -- 22/12 : un essai n'est pas sauvegardé
	publishPass(player, pass.Key)
	setAttribute(player, PASS_KNOWN_PREFIX .. pass.Key, true)
	if pass.Key == "VIP" then
		MonetizationService.VIP.republish(player) -- L-804 : titre VIP donné ou retiré avec le gamepass
	end
	if before ~= owned then
		log(`{player.Name} : gamepass {pass.Key} {if owned then "possédé" else "pas possédé"} ({why})`)
	end
end

-- Lit la possession de chaque gamepass créé (Id ≠ 0), avec nouvel essai (voir l'en-tête). Yield.
local function checkPasses(player: Player)
	if player.UserId <= 0 then
		log(`{player.Name} : joueur de test local de Studio (UserId {player.UserId}) : gamepasses pas lus`)
		return
	end
	local pending: { Pass } = {}
	for _, pass in Monetization.Passes do
		if pass.Id ~= 0 then
			table.insert(pending, pass)
		end
	end
	local check = Monetization.PassCheck
	local attempt = 0
	while #pending > 0 and player.Parent == Players do
		attempt += 1
		for index = #pending, 1, -1 do
			local pass = pending[index]
			local ok, owns = pcall(function(): boolean
				return MarketplaceService:UserOwnsGamePassAsync(player.UserId, pass.Id)
			end)
			if player.Parent ~= Players then
				return
			end
			if ok then
				table.remove(pending, index)
				local current = states[player]
				if owns == true and current ~= nil and not current.bought[pass.Key] and MonetizationService.Audit.on("PassTrials") and not MonetizationService.IsGranted(player, pass.Key) then
					MonetizationService.Trials.note(current, pass.Key, false, false) -- 22/12 : acheté ou en essai ? l'effet d'abord, relu juste après
				end
				setOwned(player, pass, owns == true or MonetizationService.IsGranted(player, pass.Key), "réponse de Roblox à l'arrivée")
			end
		end
		task.spawn(MonetizationService.Trials.recheck, player)
		if #pending > 0 then
			if attempt == check.Attempts then
				local names: { string } = {}
				for _, pass in pending do
					table.insert(names, pass.Key)
				end
				warn(
					`[MonetizationService] {player.Name} : Roblox ne répond pas pour {table.concat(names, ", ")} : possession de la dernière session gardée, nouvel essai toutes les {check.SlowRetry} s`
				)
			end
			task.wait(if attempt < check.Attempts then check.RetryDelay else check.SlowRetry)
		end
	end
end

------------------------------------------------------------------------------
-- Revenus, boost et offre du pack de départ
------------------------------------------------------------------------------

local function boostActive(player: Player): boolean
	local state = states[player]
	local untilClock = if state then state.boostUntil else nil
	return untilClock ~= nil and untilClock > os.clock()
end

-- Bonus en pour cent de la boutique Robux (fraction) : Roblox Premium. Additionné aux autres bonus en %
-- (DisplayService.GetIncomeBonus), pas multiplié.
-- L-804 (Features.VIPPass) : + Monetization.VIP.IncomeBonus avec le gamepass VIP, additionné à Premium (même chemin).
local function incomeBonus(player: Player): number
	local bonus = 0
	if enabled and player.MembershipType == Enum.MembershipType.Premium then
		bonus += Monetization.Premium.IncomeBonus
	end
	if Monetization.VIP.Live and hasPass(player, "VIP") then
		bonus += Monetization.VIP.IncomeBonus
	end
	return bonus
end

-- Multiplicateurs de la boutique Robux : ×2 Argent, boost ×2 argent (DisplayService.GetIncomeMultiplier).
-- Boutique coupée : hasPass répond toujours non, seul le boost compte (DEV-101).
-- L-807 (Features.CashTiers) : le plus haut palier possédé de l'échelle ×2 → ×16 Cash (Monetization.CashMultiplier) ; coupé :
-- ×2 Cash seul, comme avant. Le boost ×2 argent se multiplie toujours par-dessus (règle d'avant gardée).
local function incomeMultiplier(player: Player): number
	local multiplier = Monetization.CashMultiplier(function(key: string): boolean
		return hasPass(player, key)
	end)
	if boostActive(player) then
		multiplier *= Monetization.CashBoost.Multiplier
	end
	-- L-950 : × Server Cash qui tourne sur ce serveur (pour tous ; 1 sans), multiplié avec les boosts du joueur (V0).
	return multiplier * MonetizationService.X2.factor(player, "Cash") * MonetizationService.ServerBoost.factor("Cash") -- 14/12 (L-886) : ×2 Cash 30 min ; 1 sans
end

-- Prolonge le boost ×2 argent de `seconds` : état, profil (Boosts.Cash) et attribut. Sans yield.
local function addBoost(player: Player, seconds: number): boolean
	local state = states[player]
	local boosts = boostsOf(DataService.Get(player))
	if state == nil or boosts == nil or finite(seconds) <= 0 then
		return false
	end
	local now = os.clock()
	local from = state.boostUntil
	state.boostUntil = (if from and from > now then from else now) + seconds
	local left = (state.boostUntil :: number) - now
	boosts.Cash = left
	state.boostEndsAt = serverNow() + left
	setAttribute(player, BOOST_ATTRIBUTE, state.boostEndsAt)
	startBoostLoop()
	return true
end

local function playSeconds(data: Data, state: State): number
	local lifetime = (data :: any).Lifetime
	local before = if type(lifetime) == "table" then finite(lifetime.PlaySeconds) else 0
	local started = state.sessionStart
	return before + (if started then math.max(0, os.time() - started) else 0)
end

-- Secondes restantes de l'offre du pack de départ (0 : pas proposée).
local function starterLeft(data: Data, state: State): number
	local monetization = monetizationOf(data)
	if monetization == nil or monetization.StarterPack == true then
		return 0
	end
	return math.max(0, Monetization.StarterPack.Window - playSeconds(data, state))
end

local function clearStarterOffer(player: Player, state: State)
	state.starterEndsAt = nil
	setAttribute(player, STARTER_ATTRIBUTE, nil)
end

-- Colis qui attend le plus : uid du colis posé au sol (L-089) et heure serveur où il sera prêt.
local function longestWait(player: Player): (string?, number?)
	local bench: string?, latest: number? = nil, nil
	for boxUid, readyAt in UnboxService.GetWaiting(player) do
		if latest == nil or readyAt > latest or (readyAt == latest and boxUid < (bench :: string)) then
			bench, latest = boxUid, readyAt
		end
	end
	return bench, latest
end

-- a485 (brief L-351 point 5, Monetization.ExtraStands ; Cantin le 25/11) : les présentoirs bonus du gamepass +4 Displays
-- (DisplaySlot_21 à 20 + Stands) sont-ils utilisables ? Posés dans la parcelle, ou dans son Floor_2 une fois l'étage
-- acheté (DisplayService.ExtraStandsOpen ; un étage seulement posé ne suffit pas).
local function extraStandsReady(player: Player): boolean
	local stands = passValue("ExtraStands", "Stands", 0)
	if stands <= 0 then
		return false
	end
	-- :: any : absent d'un DisplayService de banc → false
	local ok, open = pcall((DisplayService :: any).ExtraStandsOpen, player, stands)
	return ok and open == true
end

-- a485 (L-351, Cantin le 25/11) : remote PromptExtraStands, la carte +4 Displays demande la fenêtre d'achat (Gate
-- allumé). Ouverte ici seulement si le gamepass est en vente, pas encore possédé et ses présentoirs utilisables
-- (extraStandsReady) ; sinon refus (message si c'est l'étage), jamais sur la foi du client.
local function onPromptExtraStands(player: Player)
	local pass = Monetization.PassByKey.ExtraStands
	if not enabled or pass == nil or not pass.Ready or pass.Id == 0 or hasPass(player, pass.Key) then
		return
	end
	if not extraStandsReady(player) then
		log(`{player.Name} : +4 Displays refusé (présentoirs bonus pas utilisables : étage pas acheté)`)
		notify(player, MESSAGES.ExtraStandsFloor)
		return
	end
	local ok, err = pcall(function()
		if not MonetizationService.TestBuy.prompt(player, pass.Id, true) then
			MarketplaceService:PromptGamePassPurchase(player, pass.Id)
		end
	end)
	if not ok then
		warn(`[MonetizationService] fenêtre d'achat de +4 Displays pour {player.Name} : {err}`)
	end
end

-- L-467 (6 ; Cantin 15/12 tard ; Features.StarterPackAuto / StarterPackAutoDev, lus à chaque tour) : le pack de départ
-- s'ouvre seul une fois par profil. Le serveur décide : fin du tuto vue (Tutorial.Done et attribut TutorialStep à 0 ; absent
-- pour qui l'a passé ou fini avant cette séance, donc dès l'arrivée), offre encore proposée (starterEndsAt : pas achetée,
-- 1re heure pas écoulée, boutique ouverte) et jamais montrée (Monetization.StarterAutoShown) : l'ouverture est prévue
-- AutoOffer.StarterDelay s plus tard ; à l'heure, si l'offre court encore, StarterAutoShown = true (profil) et l'attribut
-- StarterPackAutoOpen est posé ; le client (StarterPackOfferController) ouvre l'écran à son tour. Parti avant l'heure :
-- rien d'écrit, prévu de nouveau à la prochaine arrivée. TutorialService.OnStepChanged n'est pas touché (télémétrie).
-- Coupé : rien prévu, rien écrit, aucun attribut.
MonetizationService.StarterAuto = {
	Attribute = "StarterPackAutoOpen",
	delay = (function(): number?
		local module = Shared:FindFirstChild("AutoOffer")
		if module == nil or not module:IsA("ModuleScript") then
			return nil
		end
		local ok, result = pcall(require, module :: any)
		local value = if ok and type(result) == "table" then (result :: any).StarterDelay else nil
		return if type(value) == "number" then value else nil
	end)(),
}
-- Cantin 22/12 (Features.StarterPackAfterCash) : os.clock() de l'ouverture d'après la règle commune (AutoOffer.StarterDueAt) :
-- StarterAfterCash s après le premier encaissement de la séance (attribut CashCollected), jamais avant la fin du tuto.
function MonetizationService.StarterAuto.dueAt(player: Player, state: State, free: boolean): number?
	local module = Shared:FindFirstChild("AutoOffer")
	local offers: any = if module and module:IsA("ModuleScript") then (require :: any)(module) else nil
	if offers == nil then
		return nil
	end
	local now = os.clock()
	if state.starterReturning == nil then
		state.starterReturning = free
	end
	if free and state.starterFreeAt == nil then
		state.starterFreeAt = now
	end
	if state.starterCashAt == nil and finite(player:GetAttribute("CashCollected")) > 0 then
		state.starterCashAt = now
	end
	return offers.StarterDueAt(state.starterCashAt, state.starterFreeAt, state.starterReturning)
end

-- Cantin 22/12 au soir (Features.StarterPackAfterGift) : l'offre attend-elle que l'objet offert du tuto (Tutorial.V5.Gift) soit
-- exposé ? Vu sur un présentoir une fois : noté dans Tutorial.Gifts.EndGiftShown, acquis même s'il est retiré, vendu ou volé.
-- N'attend jamais un joueur qui ne peut pas l'exposer (la règle d'avant) : cadeau du premier encaissement éteint
-- (TutorialGiftEarly), jamais reçu (Gifts.EndGift absent : profil d'avant, tuto passé), ou plus aucun dans son profil.
function MonetizationService.StarterAuto.waitsGift(data: Data): boolean
	local ok, gift = pcall(function(): any
		return (require :: any)(Shared.Config:FindFirstChild("Tutorial")).V5.Gift
	end)
	local tutorial = (data :: any).Tutorial
	local gifts: any = if type(tutorial) == "table" then tutorial.Gifts else nil
	if not ok or type(gift) ~= "table" or gift.Early ~= true or type(gifts) ~= "table" or gifts.EndGift ~= true or gifts.EndGiftShown == true then
		return false
	end
	local items: any = data.Items
	for _, uid in data.Display :: any do
		local item = items[uid]
		if type(item) == "table" and item.Id == gift.ItemId then
			gifts.EndGiftShown = true
			return false
		end
	end
	for _, item in items do
		if type(item) == "table" and item.Id == gift.ItemId then
			return true
		end
	end
	return false
end

function MonetizationService.StarterAuto.tick(player: Player, state: State, data: Data)
	local delay = MonetizationService.StarterAuto.delay
	if state.starterAutoDone or state.starterEndsAt == nil or delay == nil or not MonetizationService.Audit.on("StarterPackAuto") then
		return
	end
	local monetization = monetizationOf(data)
	if monetization == nil or monetization.StarterAutoShown == true then
		state.starterAutoDone = true
		return
	end
	local waits = MonetizationService.Audit.on("StarterPackAfterGift") and MonetizationService.StarterAuto.waitsGift(data)
	local at = state.starterAutoAt
	local tutorial = (data :: any).Tutorial
	local step = player:GetAttribute("TutorialStep")
	local free = type(tutorial) == "table" and tutorial.Done == true and (step == nil or step == 0)
	if MonetizationService.Audit.on("StarterPackAfterCash") then -- Cantin 22/12
		at = MonetizationService.StarterAuto.dueAt(player, state, free)
		if at == nil then
			return
		end
	end
	if at == nil then
		if free then
			state.starterAutoAt = os.clock() + delay
			log(`{player.Name} : pack de départ ouvert seul dans {duration(delay)} (L-467)`)
		end
		return
	end
	if os.clock() < at or waits then
		return
	end
	state.starterAutoDone = true
	monetization.StarterAutoShown = true
	setAttribute(player, MonetizationService.StarterAuto.Attribute, true)
	log(`{player.Name} : pack de départ ouvert seul (L-467), une fois pour ce profil`)
end

-- Une fois par seconde : boost (profil et attribut), fin de l'offre, colis qui attend le plus.
local function tickPlayer(player: Player, state: State)
	local data = DataService.Get(player)
	if data == nil then
		return
	end
	local untilClock = state.boostUntil
	if untilClock then
		local left = math.max(0, untilClock - os.clock())
		local boosts = boostsOf(data)
		if boosts then
			boosts.Cash = left
		end
		if left <= 0 then
			state.boostUntil = nil
			state.boostEndsAt = nil
			setAttribute(player, BOOST_ATTRIBUTE, nil)
			log(`{player.Name} : boost ×2 argent fini`)
		end
	end
	-- a489 : dose Luck3 finie : attributs retirés (OpenLuck l'ignore déjà) et fin effacée du profil.
	local luckEndsAt = player:GetAttribute(LUCK_V2.PersonalEndsAtAttribute)
	if type(luckEndsAt) == "number" and luckEndsAt <= serverNow() then
		publishPersonalLuck(player, nil, nil)
		local boosts = boostsOf(data)
		if boosts and finite(boosts.PersonalLuckEndsAt) <= serverNow() then
			boosts.PersonalLuckEndsAt = nil
		end
		log(`{player.Name} : chance personnelle finie`)
	end
	if not enabled then
		return -- boutique coupée : le boost seul (voir l'en-tête)
	end
	local endsAt = state.starterEndsAt
	if endsAt and (serverNow() >= endsAt or starterLeft(data, state) <= 0) then
		clearStarterOffer(player, state)
	end
	if state.trial ~= nil and os.clock() >= (state.trialAt or 0) then -- 22/12 : essais en cours relus
		state.trialAt = os.clock() + MonetizationService.Trials.Recheck
		task.spawn(MonetizationService.Trials.recheck, player)
	end
	MonetizationService.StarterAuto.tick(player, state, data) -- L-467 : pack de départ ouvert seul
	local _, latest = longestWait(player)
	setAttribute(player, OPEN_NOW_ATTRIBUTE, latest)
	if Monetization.ExtraStands.Gate then -- a485 : carte +4 Displays montrée seulement avec ses présentoirs utilisables
		setAttribute(player, Monetization.ExtraStands.Attribute, if extraStandsReady(player) then true else nil)
	end
end

------------------------------------------------------------------------------
-- Dons des produits (reçus)
------------------------------------------------------------------------------

-- a285 (21/11) : caisse exclusive --------------------------------------------------------------------

-- Ce qui empêche de tirer la caisse (Config mal réglée), ou nil.
local function crateProblem(): string?
	if #CRATE.Items == 0 or #CRATE.Items ~= #CRATE.Odds then
		return `caisse exclusive mal réglée ({#CRATE.Items} objet(s) pour {#CRATE.Odds} chance(s))`
	end
	local total = 0
	for index, id in CRATE.Items do
		if Items.ById[id] == nil then
			return `objet {id} de la caisse exclusive inconnu de Config/Items`
		end
		local odds = finite(CRATE.Odds[index])
		if odds < 0 then
			return `chance négative pour {id}`
		end
		total += odds
	end
	if total <= 0 then
		return "caisse exclusive sans chance"
	end
	return nil
end

-- Un tirage de la caisse : un ItemId, chacun avec sa chance (Odds, en %, total quelconque).
-- Cantin 18/12 (Features.CrateLuck) : `luckOdds` = les poids de chaque case à la chance de l'acheteur
-- (Shared/ChanceDetails.CrateWeights, les nombres affichés) ; nil (coupé) : Crate.Odds, comme avant.
local function drawCrate(luckOdds: { number }?): string
	local source: { number } = luckOdds or CRATE.Odds
	local total = 0
	for index in CRATE.Items do
		total += math.max(finite(source[index]), 0)
	end
	local roll = crateRandom:NextNumber() * total
	for index, id in CRATE.Items do
		local odds = math.max(finite(source[index]), 0)
		if roll < odds then
			return id
		end
		roll -= odds
	end
	return CRATE.Items[#CRATE.Items] -- arrondi des nombres à virgule
end

-- a285 : barre d'inventaire remise à jour tout de suite après la caisse, si InventoryService est là (chargé au
-- premier don, comme DisplayService le fait : pas de require croisé au chargement ; sans lui, sa boucle suit).
type InventoryApi = { Refresh: (player: Player) -> () }
local inventoryApi: InventoryApi? = nil
local inventoryTried = false
local function refreshInventory(player: Player)
	if not inventoryTried then
		inventoryTried = true
		local inventoryModule = script.Parent:FindFirstChild("InventoryService")
		if inventoryModule and inventoryModule:IsA("ModuleScript") then
			local ok, result = pcall(require, inventoryModule)
			if ok and type(result) == "table" then
				inventoryApi = result :: any
			end
		end
	end
	local api = inventoryApi
	if api then
		local ok, err = pcall(api.Refresh :: any, player) -- :: any : comme DisplayService (ancien solveur et pcall)
		if not ok then
			warn(`[MonetizationService] {player.Name} : inventaire pas rafraîchi après la caisse ({err})`)
		end
	end
end

MonetizationService.Revenge.refresh = refreshInventory -- L-1002

-- a294 (21/11, V0 de Cantin) : ouverture de la caisse (Crate.Reveal ; voir l'en-tête) ---------------------------

-- a297 : pending = objets du lot sans l'objet montré, dont les messages partent à la fin de l'ouverture (avec RevealEnded) ;
-- got = la liste du don (pour savoir, après une erreur, si l'ouverture a bien démarré).
type CrateReveal = {
	id: string,
	player: Player,
	ended: boolean,
	died: RBXScriptConnection?,
	pending: { string },
	got: { string },
	of: string, -- a309 : « de la caisse » ou « du colis offert » (sortie)
	-- Cantin 14/12 (Features.CrateEachReveal) : ouverture n° `at` d'un lot joué caisse par caisse (got et poids du don) ;
	-- nil : une ouverture seule, comme avant.
	chain: { got: { string }, weights: { [number]: number }?, at: number }?,
}
-- Cantin 29/11 (WheelStoreReveal) : ce que l'ouverture du colis de la roue montre en plus (visuel seulement) : Luck = base
-- du compteur « ×N LUCK » (luck achetée de l'ouvreur), ScaleZone = zone de l'objet tiré (RevealStarted.scaleZone).
export type GiftShow = { Luck: number?, ScaleZone: number? }
local crateReveals: { [string]: CrateReveal } = {} -- [RevealId]
local crateRevealOf: { [Player]: CrateReveal } = {}
local crateRevealCount = 0
local CRATE_SPEED_KEY = "CrateReveal" -- clé de StatsService.SetSpeedModifier (StoreHeistService : « Reveal »)
-- Shared/ShelfOpenState.ProtectedAttribute, lu sans require comme GuardService et BatService (vigiles figés, ni batte ni
-- capture pour lui).
local PROTECTED_ATTRIBUTE = "RevealProtected"

-- Module chargé à la première ouverture (pas de require croisé au chargement ; absent d'un arbre de banc : nil).
local lazyModules: { [string]: any } = {}
local function lazy(key: string, parent: Instance?, name: string): any
	if lazyModules[key] == nil then
		local module = if parent then parent:FindFirstChild(name) else nil
		local loaded: any = false
		if module and module:IsA("ModuleScript") then
			local ok, result = pcall(require, module)
			if ok and type(result) == "table" then
				loaded = result
			end
		end
		lazyModules[key] = loaded
	end
	local value = lazyModules[key]
	return if value == false then nil else value
end

local function fireRevealRemote(name: string, ...: any)
	local ok, err = pcall(function(...: any)
		(Net.Server :: any)[name]:FireAll(...)
	end, ...)
	if not ok then
		warn(`[MonetizationService] Net.Server.{name}:FireAll : {err}`)
	end
end

-- a512 (L-444 c) : $/s de l'objet ouvert (caisse ou colis offert) tel que la boutique le comptera, calculé ici comme
-- StoreHeistService.revealIncome (Formulas.ItemIncome × Mutations.IncomeMultiplier, arrondi Formulas.RoundIncome) et
-- envoyé avec RevealStarted ; le client le montre tel quel (BB_Reveal.Income). nil si illisible : le calcul du client.
local function revealIncomeOf(itemId: string, effect: string?, weight: number?): number?
	local formulas = lazy("Formulas", Shared.Config, "Formulas")
	local mutations = lazy("Mutations", Shared.Config, "Mutations")
	if formulas == nil or mutations == nil then
		return nil
	end
	local ok, value = pcall(function(): any
		local mutation = if type(effect) == "string" and effect ~= "" then { Effect = effect } else nil
		return formulas.RoundIncome(formulas.ItemIncome(itemId) * mutations.IncomeMultiplier(mutation, weight))
	end)
	if ok and type(value) == "number" and value == value and value >= 0 and value < math.huge then
		return value
	end
	return nil
end

local function setRevealHold(player: Player, on: boolean)
	pcall(function()
		player:SetAttribute(PROTECTED_ATTRIBUTE, if on then true else nil)
	end)
	local stats = lazy("StatsService", script.Parent, "StatsService")
	if stats and type(stats.SetSpeedModifier) == "function" then
		local ok, err = pcall(stats.SetSpeedModifier, player, CRATE_SPEED_KEY, if on then 0 else nil)
		if not ok then
			warn(`[MonetizationService] StatsService.SetSpeedModifier({player.Name}, {CRATE_SPEED_KEY}) : {err}`)
		end
	end
end

-- a297 : un message « you got … » par objet de `ids`, seulement si le joueur est encore là.
local function notifyCrateItems(player: Player, ids: { string })
	if player.Parent ~= Players then
		return
	end
	for _, id in ids do
		local def = Items.ById[id]
		local rarity = if def then Rarities.ById[def.Rarity] else nil
		notify(player, string.format(MESSAGES.CrateItem, if rarity and string.find(rarity.DisplayName, "^[AEIOU]") then "an" else "a", if rarity then rarity.DisplayName else "?", if def then def.DisplayName else id))
	end
end

local function finishCrateReveal(reveal: CrateReveal, why: string)
	if reveal.ended then
		return
	end
	reveal.ended = true
	crateReveals[reveal.id] = nil
	if crateRevealOf[reveal.player] == reveal then
		crateRevealOf[reveal.player] = nil
	end
	local died = reveal.died
	if died then
		died:Disconnect()
	end
	setRevealHold(reveal.player, false)
	fireRevealRemote("RevealEnded", reveal.id)
	-- a297 : les messages des objets non montrés, au même moment (joueur parti : aucun, voir notifyCrateItems).
	local pending = reveal.pending
	reveal.pending = {}
	notifyCrateItems(reveal.player, pending)
	log(`{reveal.player.Name} : ouverture {reveal.id} {reveal.of} finie ({why}), {#pending} message(s)`)
	-- Cantin 14/12 (Features.CrateEachReveal) : lot joué caisse par caisse : la suivante à la fin normale de celle-ci
	-- (RevealDone ou plafond de temps) ; interrompu (mort, nouvelle caisse) : les objets restants ont leur message ; joueur
	-- parti : rien (PlayerRemoving retire la chaîne avant, comme les messages d'a297).
	local chain = reveal.chain
	if chain and chain.at < #chain.got then
		if why == "RevealDone" or why == "plafond de temps" then
			local player = reveal.player
			task.defer(function()
				local ok, err = pcall(MonetizationService.CrateChain.start, player, chain.got, chain.weights, chain.at + 1)
				if not ok then
					warn(`[MonetizationService] {player.Name} : caisse suivante du lot impossible ({err})`)
					notifyCrateItems(player, table.move(chain.got, chain.at + 1, #chain.got, 1, {}))
				end
			end)
		else
			notifyCrateItems(reveal.player, table.move(chain.got, chain.at + 1, #chain.got, 1, {}))
		end
	end
end

-- L'objet joué d'un lot : le plus rare (le premier à rareté égale) ; et sa case (index dans Crate.Items).
local function crateRevealPick(got: { string }): (string?, number?)
	local best: string? = nil
	local bestOrder = -1
	for _, id in got do
		local def = Items.ById[id]
		local rarity = if def then Rarities.ById[def.Rarity] else nil
		local order = if rarity then rarity.Order else 0
		if order > bestOrder then
			best, bestOrder = id, order
		end
	end
	return best, if best then table.find(CRATE.Items, best) else nil
end

-- Cote finale « 1 IN N » de la case `index` : 1 / sa chance (Odds sur leur total), arrondie comme celle d'un colis.
local function crateOdds(index: number): number?
	local total = 0
	for slot in CRATE.Items do
		total += math.max(finite(CRATE.Odds[slot]), 0)
	end
	local odds = math.max(finite(CRATE.Odds[index]), 0)
	if total <= 0 or odds <= 0 then
		return nil
	end
	local formulas = lazy("Formulas", Shared.Config, "Formulas")
	if formulas and type(formulas.UnboxOdds) == "function" then
		return (formulas.UnboxOdds :: any)(odds / total)
	end
	return math.max(math.floor(total / odds + 0.5), 1)
end

-- Ouverture de l'objet `itemId` devant `player` (règles de Crate.Reveal) : `got` = les objets du don (messages des
-- autres à la fin, a297), `startRarity` = rareté montrée sur le colis au départ, `odds` = cote finale « 1 IN N » (nil :
-- tirée dans la plage de la rareté), `effect` = l'effet de l'objet (mutation), `kind` = « Crate » (la caisse) ou « Gift »
-- (a309 : colis offert), début du RevealId. Rend la raison pour laquelle rien n'est joué, ou nil quand elle est lancée.
local function startReveal(
	player: Player,
	got: { string },
	itemId: string,
	startRarity: string?,
	odds: number?,
	effect: string?,
	kind: string, -- "Crate" ou "Gift"
	boxZone: number?, -- a517 : étiquette « ZONE N » du colis offert (RevealStarted.boxZone), nil : aucune
	show: GiftShow?, -- Cantin 29/11 (WheelStoreReveal) : luck et échelle de zone du colis de la roue ; nil : comme avant
	given: number? -- Cantin 06/12 (Features.WeightAllBoxes) : poids tiré de l'objet (kg) ; nil : sans poids, 10 kg montrés comme avant
): string?
	local config = CRATE.Reveal
	if config.Enabled ~= true then
		return "ouverture coupée"
	end
	if player.Parent ~= Players then
		return "joueur parti"
	end
	local def = Items.ById[itemId]
	if def == nil then
		return "objet inconnu"
	end
	local why: string? = nil
	local character = player.Character
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	if humanoid == nil or humanoid.Health <= 0 then
		why = "personnage absent ou mort"
	elseif player:GetAttribute(PROTECTED_ATTRIBUTE) == true and crateRevealOf[player] == nil then
		why = "autre cinématique en cours"
	elseif config.SafeZoneOnly == true then
		local safeZone = lazy("SafeZone", Shared, "SafeZone")
		if safeZone == nil or not safeZone.ContainsPlayer(player) then
			why = "hors zone safe"
		end
	end
	local plans = lazy("UnboxPlan", Shared, "UnboxPlan")
	if why == nil and plans == nil then
		why = "Shared/UnboxPlan absent"
	end
	local plan: string? = nil
	local maxSeconds = 0
	if why == nil then
		local start = startRarity or config.StartRarity
		-- a462 (L-356 Q4, Features.UnboxBoxClimb / UnboxBoxClimbDev) : la caisse monte d'une rareté à chaque action, de
		-- sa rareté de départ à celle de l'objet tiré, aux actions juste avant le coup final (UnboxPlan.draw, everyAction) ;
		-- coupé (ou colis offert) : aucune amélioration, comme avant.
		local upgrades = 0
		local climb = kind == "Crate" and plans.boxClimbs() == true
		if climb then
			local from = Rarities.ById[start]
			local to = Rarities.ById[def.Rarity]
			upgrades = if from and to then math.max(to.Order - from.Order, 0) else 0
		end
		-- Cantin 29/11 (WheelStoreReveal, colis de la roue) : le compteur « ×N LUCK » comme un colis de rayon
		-- (StoreHeistService.startReveal) : la base `show.Luck` (luck achetée de l'ouvreur) avec UnboxLuckClimb, plus les
		-- gains des coups avec UnboxHitLuck, tirés APRÈS l'objet (déjà donné) : visuels seulement, rien d'autre ne change.
		local planLuck: number? = nil
		local hits: { string }? = nil
		local base = if show then show.Luck else nil
		if type(base) == "number" and base >= 1 and base < 1e6 then
			-- Protégé : un Shared/UnboxPlan sans ces fonctions (faux arbre de banc) laisse le plan sans luck, comme avant.
			local okLuck, err = pcall(function()
				if plans.hitLuck() == true then
					hits = plans.hitsDraw(function(): number
						return crateRandom:NextNumber()
					end)
					planLuck = plans.planLuck(base)
				elseif plans.luckClimbs() == true then
					planLuck = base
				end
			end)
			if not okLuck then
				hits, planLuck = nil, nil
				warn(`[MonetizationService] luck du colis de la roue impossible ({err}) : plan sans luck`)
			end
		end
		plan = plans.draw(def.Rarity, function(n: number): number
			return 1 + math.floor(crateRandom:NextNumber() * n)
		end, start, upgrades, odds, climb, planLuck, hits)
		local parsed = plans.parse(plan)
		if parsed == nil then
			why = "plan impossible"
		else
			maxSeconds = plans.serverMaxSeconds(def.Rarity, "Small", #parsed.Steps)
		end
	end
	if why then
		log(`{player.Name} : {if kind == "Crate" then "caisse" else "colis offert"} sans ouverture ({why}) : {itemId}`)
		return why
	end
	local previous = crateRevealOf[player]
	if previous then
		finishCrateReveal(previous, if kind == "Crate" then "nouvelle caisse" else "nouveau colis offert")
	end
	-- Bug de Cantin du 28/11 (Features.RevealSpotOutside / RevealSpotOutsideDev) : le colis sort devant le perso ;
	-- réclamé dans le gros cadeau (RewardsZone) ou face à un mur, le perso va d'abord sur un sol libre dehors.
	local spot = lazy("RevealSpot", script.Parent:FindFirstChild("Reveal"), "Spot")
	if spot and type(spot.Prepare) == "function" then
		local okSpot, err = pcall(spot.Prepare, player)
		if not okSpot then
			warn(`[MonetizationService] Reveal/Spot.Prepare({player.Name}) : {err}`)
		end
	end
	local weightModule = lazy("ItemWeight", Shared, "ItemWeight")
	-- Cantin 06/12 (Features.WeightAllBoxes) : le poids tiré de l'objet (`given`) ; sans lui, 10 kg, comme avant.
	local weight = if weightModule then weightModule.Effective(given, nil) else 10
	local scale = if weightModule then weightModule.ScaleFor(weight) else 1
	crateRevealCount += 1
	-- a297 : l'objet montré n'a pas de message (une seule occurrence retirée : un doublon du lot garde le sien).
	local pending = table.clone(got)
	local shownAt = table.find(pending, itemId)
	if shownAt then
		table.remove(pending, shownAt)
	end
	local reveal: CrateReveal = {
		id = `{kind}{crateRevealCount}`,
		player = player,
		ended = false,
		died = nil,
		pending = pending,
		got = got,
		of = if kind == "Crate" then "de la caisse" else "du colis offert",
		chain = nil,
	}
	crateReveals[reveal.id] = reveal
	crateRevealOf[player] = reveal
	setRevealHold(player, true)
	if humanoid then
		reveal.died = humanoid.Died:Connect(function()
			finishCrateReveal(reveal, "mort")
		end)
		-- L'outil de l'action va dans la main droite (comme pour un colis de rayon).
		pcall(function()
			(humanoid :: Humanoid):UnequipTools()
		end)
	end
	-- Cantin 29/11 (WheelStoreReveal) : zone de l'objet de la roue (RevealStarted.scaleZone), luck et cote affichées à
	-- l'échelle de cette zone (Shared/ZoneLuckScale) ; absente : l'envoi d'avant, à l'identique.
	local scaleZone = if show then show.ScaleZone else nil
	if scaleZone ~= nil then
		fireRevealRemote("RevealStarted", player, config.ShopId, config.SlotName, itemId, def.Rarity, string.sub(effect or "", 1, 32), math.clamp(weight, 0, 1_000_000), math.clamp(scale, 0, 100), "Small", reveal.id, plan, revealIncomeOf(itemId, effect, weight), boxZone, scaleZone)
	else
		fireRevealRemote(
			"RevealStarted",
			player,
			config.ShopId,
			config.SlotName,
			itemId,
			def.Rarity,
			string.sub(effect or "", 1, 32),
			math.clamp(weight, 0, 1_000_000),
			math.clamp(scale, 0, 100),
			"Small",
			reveal.id,
			plan,
			revealIncomeOf(itemId, effect, weight), -- a512 : revenu du serveur, comme le colis du rayon (a493)
			boxZone -- a517
		)
	end
	task.delay(maxSeconds, function()
		finishCrateReveal(reveal, "plafond de temps")
	end)
	log(`{player.Name} : ouverture {reveal.id} : {itemId} ({def.Rarity}), plan {plan}, {maxSeconds} s au plus`)
	return nil
end

-- L'ouverture d'un lot de la caisse : l'objet le plus rare, sa cote dans la caisse, la rareté de départ de Crate.Reveal.
-- Cantin 06/12 (Features.WeightAllBoxes) : `weights` = poids tiré de chaque objet de `got`, par rang (vide ou absent : coupé).
local function startCrateReveal(player: Player, got: { string }, weights: { [number]: number }?): string?
	local config = CRATE.Reveal
	if config.Enabled ~= true then
		return "ouverture coupée"
	end
	if player.Parent ~= Players then
		return "joueur parti"
	end
	-- Cantin 14/12 (Features.CrateEachReveal, lu à chaque don) : un lot de plusieurs caisses joue une ouverture par caisse,
	-- dans l'ordre du don, sans message des autres objets (MonetizationService.CrateChain).
	if #got > 1 and MonetizationService.Audit.on("CrateEachReveal") then
		return MonetizationService.CrateChain.start(player, got, weights, 1)
	end
	local itemId, index = crateRevealPick(got)
	if itemId == nil or index == nil or Items.ById[itemId] == nil then
		return "aucun objet de la caisse"
	end
	-- L'objet joué est le premier de cette sorte dans le lot (crateRevealPick) : son poids.
	local shownAt = table.find(got, itemId)
	local shown: number? = if shownAt and weights then weights[shownAt] else nil
	return startReveal(player, got, itemId, config.StartRarity, crateOdds(index), nil, "Crate", nil, nil, shown)
end

-- Cantin 14/12 (Features.CrateEachReveal ; sur la table du module : plafond de 200 registres) : ouverture n° `at` d'un lot
-- `got` (poids `weights` par rang), l'objet de cette caisse seul (aucun message d'un autre objet), la cote de sa case ;
-- marquée du lot (reveal.got = le lot : grantCrate sait qu'elle a démarré ; reveal.chain : finishCrateReveal lance la
-- suivante). Impossible : la raison ; à partir de la 2e, les objets restants ont alors leur message (la 1re : grantCrate
-- les envoie tous, comme avant).
MonetizationService.CrateChain = {}
function MonetizationService.CrateChain.start(player: Player, got: { string }, weights: { [number]: number }?, at: number): string?
	local itemId = got[at]
	local index = if itemId then table.find(CRATE.Items, itemId) else nil
	local why: string?
	if itemId == nil or index == nil or Items.ById[itemId] == nil then
		why = "objet de la caisse inconnu"
	else
		local id: string = itemId
		why = startReveal(player, { id }, id, CRATE.Reveal.StartRarity, crateOdds(index), nil, "Crate", nil, nil, if weights then weights[at] else nil)
	end
	if why ~= nil then
		if at > 1 then
			notifyCrateItems(player, table.move(got, at, #got, 1, {}))
		end
		local reason = why :: string
		return reason
	end
	local reveal = crateRevealOf[player]
	if reveal then
		reveal.got = got
		reveal.chain = { got = got, weights = weights, at = at }
		log(`{player.Name} : caisse {at} sur {#got} du lot ({itemId})`)
	end
	return nil
end

-- RevealDone(revealId) de l'acheteur : la fin de son ouverture (celles des colis de rayon : StoreHeistService).
local function onCrateRevealDone(player: Player, revealId: any)
	local reveal = if type(revealId) == "string" then crateReveals[revealId] else nil
	if reveal and reveal.player == player then
		finishCrateReveal(reveal, "RevealDone")
	end
end

local function newItemUid(list: { [string]: any }): string
	local uid = HttpService:GenerateGUID(false)
	while list[uid] ~= nil do
		uid = HttpService:GenerateGUID(false)
	end
	return uid
end

-- Count tirages, un objet par tirage dans l'inventaire (sans mutation ni zone ; poids rempli au chargement par
-- DataService, comme un objet ancien). Sans yield. Au-delà de la place de l'inventaire : donnés quand même (le
-- joueur a payé, Crate.IgnoreInventoryMax ; la ligne « donné » de processSale liste les objets).
-- Cantin 06/12 (Features.WeightAllBoxes / WeightAllBoxesDev ; Prize/Weigh) : chaque objet reçoit un poids tiré comme
-- celui d'un colis de rayon, à chance ×CRATE_WEIGHT_LUCK, avec la taille de ce poids (Mutation.Size), après tous les
-- tirages des objets (les objets tirés ne changent pas) ; l'ouverture montre le poids de l'objet joué. Coupé, ou
-- Prize/Weigh absent : rien n'est tiré, les objets restent sans poids ni mutation, exactement comme avant.
-- V0 proposé (06/12, absent du doc) : ×1, comme les objets offerts (UnboxService.GiveItem).
local CRATE_WEIGHT_LUCK = 1
local function grantCrate(player: Player, data: Data, pack: CratePack): string
	local items = (data :: any).Items :: { [string]: any }
	local now = os.time()
	local got: { string } = {}
	-- Cantin 18/12 (Features.CrateLuck, lu à chaque don) : la caisse tire avec la chance actuelle de l'acheteur, par les mêmes
	-- fonctions que l'affichage (Shared/ChanceDetails : PartsOf, CrateLuck, CrateWeights). Coupé, module absent ou en erreur :
	-- Crate.Odds, comme avant.
	local luckOdds: { number }? = nil
	local crateLuck = 1
	local chance = lazy("ChanceDetails", Shared, "ChanceDetails")
	if chance and type(chance.CrateLuckOn) == "function" and (chance.CrateLuckOn :: any)() then
		local luck: any = nil
		local ok, odds = pcall(function(): any
			luck = chance.CrateLuck(chance.PartsOf(player))
			return chance.CrateWeights(luck)
		end)
		if ok and type(luck) == "number" and type(odds) == "table" and #odds == #CRATE.Items then
			crateLuck, luckOdds = luck, odds
		else
			warn(`[MonetizationService] {player.Name} : chance de la caisse illisible ({odds}), chances de base`)
		end
	end
	for _ = 1, pack.Count do
		table.insert(got, drawCrate(luckOdds))
	end
	local weigh = lazy("Weigh", script.Parent:FindFirstChild("Prize"), "Weigh")
	local weights: { [number]: number } = {}
	local keptOdds = lazy("KeptOdds", Shared, "KeptOdds") -- Cantin 21/12 (Features.ItemKeepsOdds) : la cote que l'ouverture montre
	for index, id in got do
		local weight: number?, mutation: any = nil, nil
		if weigh and type(weigh.Forgotten) == "function" then
			local def = Items.ById[id]
			local ok, kg, sized = pcall(weigh.Forgotten, crateRandom, CRATE_WEIGHT_LUCK, def ~= nil and (def :: any).TutorialOnly == true, nil)
			if ok then
				weight, mutation = kg, sized
			else
				warn(`[MonetizationService] {player.Name} : poids de l'objet de la caisse impossible ({kg}), objet sans poids`)
			end
		end
		items[newItemUid(items)] = { Id = id, Source = "NPC", At = now, Mutation = mutation, Weight = weight, Odds = if keptOdds then keptOdds.Shown(crateOdds(table.find(CRATE.Items, id) or 0)) else nil }
		if weight ~= nil then
			weights[index] = weight
		end
	end
	refreshInventory(player)
	-- a294 : l'ouverture, après le don (hors de son exécution sans yield ; une erreur n'enlève rien au don).
	-- a297 : avec une ouverture, les messages attendent sa fin (finishCrateReveal), sans celui de l'objet montré ; sans
	-- ouverture (hors zone safe, coupée, erreur), tous les messages tout de suite.
	task.defer(function()
		local ok, result = pcall(startCrateReveal, player, got, weights)
		if not ok then
			warn(`[MonetizationService] {player.Name} : ouverture de la caisse impossible ({result}), objets donnés quand même`)
		end
		local current = crateRevealOf[player]
		local started = current ~= nil and current.got == got
		if not started then
			notifyCrateItems(player, got)
		end
		MonetizationService.Card.crate(player, got, weights) -- L-1050 point 6
	end)
	return `caisse ×{pack.Count} : {table.concat(got, ", ")}{if crateLuck > 1 then ` (chance ×{crateLuck})` else ""}`
end

-- L-440 (Features.CosmeticRobuxBuy, Monetization.ItemRobux) : armes et trails en Robux. Une seule table (plafond de 200
-- registres du module) : products = produit propre à chaque offre (clé = offer.Key, utilisée par les ventes, les dons à
-- refaire et la sortie) ; fonctions posées ici (problem, cosmetics) et après giveTool (grant).
local ITEM_ROBUX: any = { products = {}, cosmeticsModule = nil, serviceModule = nil }

-- Config/Cosmetics et CosmeticService, cherchés au premier besoin (bancs à liste de modules fixe : absents = rien).
function ITEM_ROBUX.optional(key: string, parent: Instance, name: string): any
	if ITEM_ROBUX[key] == nil then
		local ok, result = pcall(function(): any
			local module = parent:FindFirstChild(name)
			return if module ~= nil then (require :: any)(module) else nil
		end)
		ITEM_ROBUX[key] = if ok and type(result) == "table" then result else false
	end
	return if ITEM_ROBUX[key] ~= false then ITEM_ROBUX[key] else nil
end
function ITEM_ROBUX.cosmetics(): any
	return ITEM_ROBUX.optional("cosmeticsModule", Shared.Config, "Cosmetics")
end
function ITEM_ROBUX.service(): any
	return ITEM_ROBUX.optional("serviceModule", script.Parent, "CosmeticService")
end

-- Nom affiché de l'objet de l'offre dans ce jeu, ou nil (arme ou trail absent de la liste de ce jeu : WeaponsV2 ou
-- Trails21 coupé, trail retiré).
function ITEM_ROBUX.name(offer: Monetization.ItemRobuxOffer): string?
	if offer.Kind == "Weapon" then
		local tool = Tools.ById[offer.ItemId]
		return if tool ~= nil and offer.ItemId ~= Tools.DefaultId then tool.DisplayName else nil
	end
	local cosmetics = ITEM_ROBUX.cosmetics()
	local def = if cosmetics ~= nil then cosmetics.ById[offer.ItemId] else nil
	return if def ~= nil and def.Kind == "Trail" and not def.Retired then def.DisplayName else nil
end

-- Produit propre à une offre (Sale.product), gardé : Ready = don codé et interrupteur allumé dans ce jeu.
function ITEM_ROBUX.product(offer: Monetization.ItemRobuxOffer): Product
	local product = ITEM_ROBUX.products[offer.Key]
	if product == nil then
		product = {
			Key = offer.Key :: any,
			Tab = "Offers",
			Order = 0,
			DisplayName = ITEM_ROBUX.name(offer) or offer.ItemId,
			Effect = "",
			Icon = "",
			Price = offer.Price,
			Id = offer.Id,
			Ready = offer.Ready == true and Monetization.ItemRobux.Live == true,
		}
		ITEM_ROBUX.products[offer.Key] = product
	end
	return product
end

-- Possède-t-il déjà l'objet de l'offre ? (nil : impossible à savoir, service absent)
function ITEM_ROBUX.owns(player: Player, offer: Monetization.ItemRobuxOffer): boolean?
	if offer.Kind == "Weapon" then
		return ToolService.Owns(player, offer.ItemId)
	end
	local service = ITEM_ROBUX.service()
	if service == nil then
		return nil
	end
	local ok, owns = pcall(service.Owns, player, offer.ItemId)
	return if ok then owns == true else nil
end

-- Raison de ne pas donner l'objet de l'offre maintenant (reçu laissé à Roblox, NotProcessedYet), ou nil. Objet déjà
-- possédé : jamais donné deux fois, et le reçu n'est pas accepté (on ne garde pas des Robux pour rien, comme une offre pas
-- codée ; L-440, V0 à confirmer par Cantin).
function ITEM_ROBUX.problem(player: Player, offer: Monetization.ItemRobuxOffer): string?
	if ITEM_ROBUX.name(offer) == nil then
		return `{offer.ItemId} absent de la liste de ce jeu`
	end
	if offer.Kind == "Trail" and ITEM_ROBUX.service() == nil then
		return "CosmeticService absent"
	end
	local owns = ITEM_ROBUX.owns(player, offer)
	if owns == nil then
		return `possession de {offer.ItemId} illisible`
	elseif owns then
		return `{offer.ItemId} déjà possédé : rien en double`
	end
	return nil
end

-- 12/12 (décision de Cantin, demande de Clément ; Features.BubblesPaid / BubblesPaidDev, Config/Monetization.BubblesPaid,
-- Config/Bubbles.Paid) : bulles du tapis payantes dès ×10. Un produit par bulle (Bubble<N>) ; la fenêtre d'achat est
-- ouverte par BubbleService (clic sur la bulle, contrôlé par le serveur). Le reçu, par le chemin idempotent commun
-- (PurchaseId, PendingGrants), note le boost dans le profil (PaidBubbleBoosts, { Multiplier, At }), dans la même exécution
-- que le PurchaseId, puis prévient BubbleService (PaidGranted), qui l'applique à la prochaine seconde de tapis. Reçus
-- livrés même interrupteur coupé ou bulle disparue (rien n'est perdu après un paiement). Sur la table du module (plafond
-- de 200 registres). Crochet de test Studio : MonetizationTest « <joueur> Bubble50 », même Id à 0, interrupteur allumé.
MonetizationService.PaidBubbles = {
	Field = "PaidBubbleBoosts",
	products = {} :: { [string]: Product },
	bubbles = nil :: any, -- Config/Bubbles (lu au premier besoin)
	service = nil :: any, -- BubbleService (cherché au premier besoin ; absent d'un banc : le boost attend dans le profil)
	-- V0 (anglais, L-036) : %d = multiplicateur.
	TextNow = "×%d Speed bubble: go go go!",
	TextSaved = "×%d Speed bubble saved: it starts on your next treadmill run!",
}

-- Multiplicateur du produit `key` : celui de Config/Bubbles.Paid, sinon celui du nom (« Bubble<N> » : un reçu d'une bulle
-- retirée de la liste entre-temps est quand même livré) ; nil si illisible.
function MonetizationService.PaidBubbles.multiplier(key: string): number?
	local self = MonetizationService.PaidBubbles
	if self.bubbles == nil then
		local ok, result = pcall(function(): any
			return require(Shared.Config.Bubbles) :: any
		end)
		self.bubbles = if ok and type(result) == "table" then result else false
	end
	local value: any = nil
	if self.bubbles then
		for _, paid in self.bubbles.Paid do
			if paid.ProductKey == key then
				value = paid.Multiplier
			end
		end
	end
	if value == nil then
		value = tonumber(string.match(key, "^Bubble(%d+)$"))
	end
	return if type(value) == "number" and value >= 1 and value <= 1000 and value == math.floor(value) then value else nil
end

-- Produit propre à une offre (Sale.product), gardé. Ready = toujours (don codé ; vendu seulement si Id ≠ 0).
function MonetizationService.PaidBubbles.product(offer: Monetization.BubbleOffer): Product
	local self = MonetizationService.PaidBubbles
	local product = self.products[offer.Key]
	if product == nil then
		local multiplier = self.multiplier(offer.Key)
		local made: any = {
			Key = offer.Key :: any,
			Tab = "Boosts",
			Order = 0,
			DisplayName = `×{multiplier or "?"} Speed Bubble`,
			Effect = "",
			Icon = "",
			Price = offer.Price,
			Id = offer.Id,
			Ready = true,
		}
		product = made
		self.products[offer.Key] = made
	end
	return product :: Product
end

-- Raison de ne pas livrer maintenant (reçu laissé à Roblox, NotProcessedYet), ou nil.
function MonetizationService.PaidBubbles.problem(data: Data, offer: Monetization.BubbleOffer): string?
	if MonetizationService.PaidBubbles.multiplier(offer.Key) == nil then
		return `multiplicateur de {offer.Key} illisible`
	end
	local list = (data :: any)[MonetizationService.PaidBubbles.Field]
	if list ~= nil and type(list) ~= "table" then
		return `{MonetizationService.PaidBubbles.Field} du profil illisible`
	end
	return nil
end

-- Le don : le boost noté dans le profil (avant tout appel qui pourrait échouer), puis BubbleService prévenu (pcall : son
-- erreur ne défait rien, le boost reste noté et sera appliqué par sa boucle). Sans yield.
function MonetizationService.PaidBubbles.grant(player: Player, data: Data, offer: Monetization.BubbleOffer): string
	local self = MonetizationService.PaidBubbles
	local multiplier = self.multiplier(offer.Key) :: number
	local profile: any = data
	if type(profile[self.Field]) ~= "table" then
		profile[self.Field] = {}
	end
	table.insert(profile[self.Field], { Multiplier = multiplier, At = os.time() })
	local waiting = #profile[self.Field]
	local training = TrainingService.IsTraining(player)
	if self.service == nil then
		local ok, result = pcall(function(): any
			local module = script.Parent:FindFirstChild("BubbleService")
			return if module ~= nil then (require :: any)(module) else nil
		end)
		self.service = if ok and type(result) == "table" then result else false
	end
	if self.service then
		local ok, err = pcall(self.service.PaidGranted, player, multiplier)
		if not ok then
			warn(`[MonetizationService] BubbleService.PaidGranted : {err} (boost gardé dans le profil)`)
		end
	end
	notify(player, string.format(if training then self.TextNow else self.TextSaved, multiplier))
	return `boost ×{multiplier} noté ({waiting} en attente avant application), {if training then "joueur sur le tapis" else "gardé pour la prochaine séance"}`
end

-- L-807 (Features.SpeedPacks / SpeedPacksDev, Monetization.SpeedPacks ; ECO-001 section 4) : packs de Speed, produits
-- Speed10 à Speed480 (SpeedMinutes). Le reçu, par le chemin idempotent commun (PurchaseId, PendingGrants), donne
-- Monetization.SpeedPackAmount(gain, SpeedMinutes) de Speed (StatsService.AddSpeed), gain = celui d'une seconde de tapis
-- du joueur au moment du reçu : Formulas.TreadmillGain(niveau du tapis) × gamepasses Speed (Monetization.TrainingMultiplier),
-- sans bulle, événement ni admin abuse (V0 d'ECO-001). L'attribut Monetization.SpeedPacks.GainAttribute du Player suit ce
-- gain chaque seconde (tickPlayer), pour le montant des cartes. Sur la table du module (plafond de 200 registres).
-- Audit du 13/12 (Features.SpeedPackMessageFix / SpeedPackMessageFixDev) : le message montre ce montant × le trail (Speed
-- affichée), comme la carte ; coupé : le montant brut.
MonetizationService.SpeedPacks = {
	Text = "+%s Speed added!", -- V0 (anglais, L-036) : montant
}

-- Gain de Speed d'une seconde de tapis (base des packs), ou nil (profil ou Config/Formulas illisible).
function MonetizationService.SpeedPacks.gain(player: Player): number?
	local data = DataService.Get(player)
	local upgrades = if data then (data :: any).Upgrades else nil
	local level = if type(upgrades) == "table" then upgrades.Treadmill else nil
	local formulas = lazy("Formulas", Shared.Config, "Formulas")
	if type(level) ~= "number" or level ~= level or formulas == nil or type(formulas.TreadmillGain) ~= "function" then
		return nil
	end
	local multiplier = Monetization.TrainingMultiplier(function(key: string): boolean
		return hasPass(player, key) and not MonetizationService.Trials.only(player, key) -- 22/12 : pas la part d'un essai (Speed gardée)
	end)
	local base: any = (formulas.TreadmillGain :: any)(level)
	if type(base) ~= "number" then
		return nil
	end
	local value: number = base * multiplier
	return if value == value and value > 0 and value < math.huge then value else nil
end

-- Raison de ne pas livrer maintenant (reçu laissé à Roblox, NotProcessedYet), ou nil.
function MonetizationService.SpeedPacks.problem(player: Player, product: Product): string?
	local gain = MonetizationService.SpeedPacks.gain(player)
	if gain == nil then
		return "gain du tapis illisible (profil Upgrades.Treadmill ou Config/Formulas)"
	end
	if Monetization.SpeedPackAmount(gain, product.SpeedMinutes :: number) <= 0 then
		return `pack {product.Key} mal réglé (SpeedMinutes)`
	end
	local stats = lazy("StatsService", script.Parent, "StatsService")
	if stats == nil or type(stats.AddSpeed) ~= "function" then
		return "StatsService absent"
	end
	return nil
end

-- Le don : la Speed ajoutée au profil (erreur si refusée : don à refaire, PendingGrants). Sans yield.
function MonetizationService.SpeedPacks.grant(player: Player, product: Product): string
	local gain = MonetizationService.SpeedPacks.gain(player) :: number
	local amount = Monetization.SpeedPackAmount(gain, product.SpeedMinutes :: number)
	local stats = lazy("StatsService", script.Parent, "StatsService")
	if MonetizationService.Audit.on("SpeedPackMessageFix") then
		-- Audit du 13/12 (M1) : le message montre la Speed affichée (× trail, comme la carte : SpeedPackGain × TrailMultiplier,
		-- même repli à 1 que StatsService) ; texte prêt avant le don ; la Speed donnée ne change pas.
		local ok, trail = pcall(stats.GetTrailMultiplier, player)
		local factor = if ok and type(trail) == "number" and trail == trail and trail > 0 and trail < math.huge then trail else 1
		local text = string.format(MonetizationService.SpeedPacks.Text, Format.short(amount * factor))
		if stats.AddSpeed(player, amount) == nil then
			error(`StatsService.AddSpeed({amount}) refusé`)
		end
		notify(player, text)
		return `+{amount} Speed ({product.SpeedMinutes} min à {gain}/s)`
	end
	if stats.AddSpeed(player, amount) == nil then
		error(`StatsService.AddSpeed({amount}) refusé`)
	end
	notify(player, string.format(MonetizationService.SpeedPacks.Text, Format.short(amount)))
	return `+{amount} Speed ({product.SpeedMinutes} min à {gain}/s)`
end

-- Attribut du gain (cartes de la boutique), écrit seulement quand il change ; appelé chaque seconde par le suivi (boostStep),
-- boutique allumée et interrupteur allumé.
function MonetizationService.SpeedPacks.publish(player: Player)
	setAttribute(player, Monetization.SpeedPacks.GainAttribute, MonetizationService.SpeedPacks.gain(player))
end

-- Cantin 13/12 (Features.SleepGuardsBoost / SleepGuardsBoostDev, lus au chargement de Config/Boosts : Ready) : boost Robux
-- « Sleeping Guards 60s » (Config/Boosts, clé SleepGuards ; carte Monetization.ShopBoosts et bouton SleepButton du HUD, même
-- produit). Le reçu, par le chemin idempotent commun (PurchaseId, PendingGrants), endort vigiles et policiers du serveur
-- (Guard/Sleep.Start) et l'annonce à tous, à chaque achat. Aucune recharge (Cantin 13/12) : un rachat, même pendant le
-- sommeil, est livré et remet la fin à 60 s d'ici (pas de cumul). Vendu boutique allumée seulement (le bouton et la carte ne
-- s'achètent pas sans elle). Sur la table du module (plafond de 200 registres).
MonetizationService.SleepGuards = {
	Key = "SleepGuards",
	product = nil :: Product?,
	sleep = nil :: any, -- Guard/Sleep (cherché au premier besoin ; absent d'un banc : reçu pas livrable)
	wakeSeq = 0, -- Cantin 17/12 (SleepWakeAnnounce) : numéro du dernier achat ; seul le dernier annonce le réveil
}

-- L'entrée de Config/Boosts et son produit (Sale.product), gardé ; nil sans l'entrée.
function MonetizationService.SleepGuards.productOf(): Product?
	local self = MonetizationService.SleepGuards
	if self.product == nil then
		for _, shopBoost in Monetization.ShopBoosts do
			local boost = shopBoost.Boost
			if shopBoost.Key == self.Key then
				local made: any = {
					Key = self.Key,
					Tab = "Boosts",
					Order = shopBoost.Order,
					DisplayName = shopBoost.DisplayName,
					Effect = shopBoost.Effect,
					Icon = shopBoost.Icon,
					Price = boost.Price,
					Id = boost.Id,
					Ready = boost.Ready == true,
					Boost = boost,
				}
				self.product = made
			end
		end
	end
	return self.product
end

function MonetizationService.SleepGuards.module(): any
	local self = MonetizationService.SleepGuards
	if self.sleep == nil then
		local ok, result = pcall(function(): any
			return (require :: any)((script.Parent :: any).Guard.Sleep)
		end)
		self.sleep = if ok and type(result) == "table" then result else false
	end
	return if self.sleep then self.sleep else nil
end

-- Raison de ne pas livrer maintenant (reçu laissé à Roblox, NotProcessedYet), ou nil.
function MonetizationService.SleepGuards.problem(): string?
	local sleep = MonetizationService.SleepGuards.module()
	if sleep == nil or sleep.Config == nil then
		return "Guard/Sleep absent"
	end
	if not sleep.Bound() then
		-- Relecture du 13/12 : GuardService.Start n'a pas lié Guard/Sleep (planté avant) : l'effet ne serait que partiel.
		return "Guard/Sleep pas lié à GuardService (GuardService.Start)"
	end
	return nil -- Cantin 13/12 : aucune recharge, un rachat est toujours livré
end

-- Le don : vigiles endormis (erreur si refusé : don à refaire, PendingGrants), puis l'annonce à tous. Sans yield.
function MonetizationService.SleepGuards.grant(player: Player, product: Product): string
	local sleep = MonetizationService.SleepGuards.module()
	local ok, detail = sleep.Start()
	if not ok then
		error(`Guard/Sleep.Start refusé ({detail})`)
	end
	local boost: any = (product :: any).Boost
	local template = if boost and type(boost.Announce) == "string" then boost.Announce else "%s put the guards to sleep!"
	local message = string.format(template, player.DisplayName)
	local sent, err = pcall(function()
		Announce.send(message, nil, product.Icon, message)
	end)
	if not sent then
		warn(`[MonetizationService] annonce de Sleeping Guards : {err}`)
	end
	-- Cantin 17/12 (Features.SleepWakeAnnounce / …Dev, lu à l'achat) : à la fin du sommeil, une annonce à tous
	-- (Config/Boosts WakeAnnounce), dans la même file que celle de l'achat. Un rachat repousse le réveil : seul le dernier
	-- achat l'annonce, une seule fois, et seulement si les vigiles dorment encore plus (Guard/Sleep.Asleep). Coupé : rien.
	if MonetizationService.Audit.on("SleepWakeAnnounce") then
		local state = MonetizationService.SleepGuards
		state.wakeSeq += 1
		local seq = state.wakeSeq
		local duration = if boost and type(boost.Duration) == "number" then boost.Duration else 60
		local wake = if boost and type(boost.WakeAnnounce) == "string" then boost.WakeAnnounce else "The guards woke up!"
		task.delay(duration + 0.1, function()
			if state.wakeSeq ~= seq or sleep.Asleep() then
				return
			end
			local ok, failure = pcall(function()
				Announce.send(wake, nil, product.Icon, wake)
			end)
			if not ok then
				warn(`[MonetizationService] annonce du réveil des vigiles : {failure}`)
			end
		end)
	end
	return `{detail}, par {player.Name}`
end

-- L-832 (décision de Cantin, 13/12 ; Features.InvisibleBoost / InvisibleBoostDev, lus au chargement de Config/Boosts : Live,
-- Ready) : boost Robux « Invisible » (Config/Boosts, clé Invisible). Cantin 14/12 : acheté par la carte « Invisible 2min » de
-- l'onglet Boosts (Monetization.ShopBoosts, seulement Ready), aucun bouton à l'écran. Le reçu, par le chemin idempotent
-- commun (PurchaseId, PendingGrants), rend l'acheteur invisible pour les autres joueurs et les vigiles tant qu'il ne tient
-- rien (InvisibleService.Grant : attribut de fin sur le Player ; Guard/Invisible). Aucune recharge : un rachat est livré et
-- remet la fin à Duration s d'ici. Vendu boutique allumée et produit créé (Ready) ; crochet de test Studio avec Live, même
-- boutique coupée et Id à 0. Sur la table du module (plafond de 200 registres).
MonetizationService.Invisible = {
	Key = "Invisible",
	product = nil :: Product?,
	service = nil :: any, -- InvisibleService (cherché au premier besoin ; absent d'un banc : reçu pas livrable)
}

-- L'entrée de Config/Boosts et son produit (Sale.product), gardé ; nil sans l'entrée.
function MonetizationService.Invisible.productOf(): Product?
	local self = MonetizationService.Invisible
	if self.product == nil then
		local boosts: any = require(Shared.Config.Boosts) -- ici : pas un local de plus en tête (plafond de 200 registres)
		for _, boost in boosts.List do
			if boost.Key == self.Key then
				local made: any = {
					Key = self.Key,
					Tab = "Boosts",
					DisplayName = boost.DisplayName,
					Effect = boost.Effect,
					Icon = boost.Icon,
					Price = boost.Price,
					Id = boost.Id,
					Ready = boost.Ready == true,
					Live = boost.Live == true,
					Boost = boost,
				}
				self.product = made
			end
		end
	end
	return self.product
end

-- Interrupteur allumé dans ce jeu (Live), produit créé ou non : crochet de test Studio.
function MonetizationService.Invisible.live(): boolean
	local product: any = MonetizationService.Invisible.productOf()
	return product ~= nil and product.Live == true
end

function MonetizationService.Invisible.module(): any
	local self = MonetizationService.Invisible
	if self.service == nil then
		local ok, result = pcall(function(): any
			return (require :: any)((script.Parent :: any).InvisibleService)
		end)
		self.service = if ok and type(result) == "table" then result else false
	end
	return if self.service then self.service else nil
end

-- Raison de ne pas livrer maintenant (reçu laissé à Roblox, NotProcessedYet), ou nil.
function MonetizationService.Invisible.problem(player: Player): string?
	local service = MonetizationService.Invisible.module()
	if service == nil or service.Config == nil then
		return "InvisibleService absent"
	end
	if service.Config.Live ~= true then
		return "Invisible coupé (Features.InvisibleBoost, InvisibleBoostDev en DEV)"
	end
	if player.Parent ~= Players then
		return "joueur absent"
	end
	return nil -- Cantin 13/12 : aucune recharge, un rachat est toujours livré
end

-- Le don : invisible Duration s (erreur si refusé : don à refaire, PendingGrants). Sans yield.
function MonetizationService.Invisible.grant(player: Player): string
	local ok, detail = MonetizationService.Invisible.module().Grant(player)
	if not ok then
		error(`InvisibleService.Grant refusé ({detail})`)
	end
	return detail
end

-- 14/12 (L-886, Clément ; Features.VipAndX2Boosts / VipAndX2BoostsDev : vente, Ready) : produits ×2 Cash et ×2 Speed
-- (Product.X2, Monetization.X2Boosts), pour le joueur seul. Le reçu, par le chemin idempotent commun (PurchaseId,
-- PendingGrants), ajoute Minutes au temps qui reste (fin = la plus tardive de maintenant et de la fin du profil, + Minutes) :
-- fin en os.time() dans le profil (Boosts[Attribute], comptée même hors ligne), écrite en dernier pas qui peut lever une
-- erreur, puis l'attribut du Player du même nom. L'effet ne regarde que le profil (un boost payé reste actif interrupteur
-- coupé) ; sans boost, facteur 1 : rien ne change. Sur la table du module (plafond de 200 registres).
MonetizationService.X2 = {}

-- Fin (os.time()) du boost `kind` (« Cash » ou « Speed ») gardée dans `data`, 0 sans.
function MonetizationService.X2.endsAt(data: Data?, kind: string): number
	local boosts = boostsOf(data)
	local spec = (Monetization.X2Boosts :: any)[kind]
	return if boosts and type(spec) == "table" then finite((boosts :: any)[spec.Attribute]) else 0
end

-- Facteur du boost `kind` du joueur maintenant : Multiplier pendant le boost, 1 sinon. Sans yield.
function MonetizationService.X2.factor(player: Player, kind: string): number
	if MonetizationService.X2.endsAt(DataService.Get(player), kind) > os.time() then
		return Monetization.X2Boosts.Multiplier
	end
	return 1
end

-- Raison de ne pas livrer maintenant (reçu laissé à Roblox, NotProcessedYet), ou nil.
function MonetizationService.X2.problem(data: Data, product: Product): string?
	local spec = (Monetization.X2Boosts :: any)[product.X2 or ""]
	if type(spec) ~= "table" or finite(Monetization.X2Boosts.Minutes) <= 0 then
		return `boost {product.Key} mal réglé (Monetization.X2Boosts)`
	end
	if boostsOf(data) == nil then
		return "profil sans Boosts"
	end
	return nil
end

-- Le don : fin du profil d'abord (dernier pas qui peut lever une erreur), puis l'attribut et le message. Sans yield.
function MonetizationService.X2.grant(player: Player, data: Data, product: Product): string
	local x2 = Monetization.X2Boosts
	local kind: string = product.X2 or ""
	local spec = (x2 :: any)[kind]
	local now = os.time()
	local before = MonetizationService.X2.endsAt(data, kind)
	local endsAt = math.max(now, before) + x2.Minutes * 60
	local text = string.format(x2.Text, kind, math.ceil((endsAt - now) / 60))
	local boosts: any = boostsOf(data)
	boosts[spec.Attribute] = endsAt
	setAttribute(player, spec.Attribute, endsAt)
	notify(player, text)
	return `×{x2.Multiplier} {kind} jusqu'à {endsAt}{if before > now then ` (boost en cours : + {x2.Minutes} min)` else ""}`
end

-- Chargement du profil : boost encore en cours, attribut remis ; fini, fin effacée du profil (rien coupé : aucune fin).
function MonetizationService.X2.publish(player: Player, data: Data)
	local boosts: any = boostsOf(data)
	for _, kind in { "Cash", "Speed" } do
		local spec = (Monetization.X2Boosts :: any)[kind]
		local endsAt = MonetizationService.X2.endsAt(data, kind)
		if endsAt > os.time() then
			setAttribute(player, spec.Attribute, endsAt)
			log(`{player.Name} : ×2 {kind} encore {duration(endsAt - os.time())}`)
		elseif boosts and boosts[spec.Attribute] ~= nil then
			boosts[spec.Attribute] = nil
		end
	end
end

-- L-950 (Cantin 17/12 tard ; Features.RobuxCatalogL950 / RobuxCatalogL950Dev : vente, Ready) : Server Cash et Server Speed
-- (Product.Server, ServerFactor, ServerMinutes ; Monetization.ServerBoosts), même logique que la chance du serveur plus bas :
-- une file de tranches (facteur, durée) par famille, pour tout le serveur ; seule la tranche au plus fort facteur tourne (la
-- plus ancienne à égalité), les autres attendent sans perdre de temps ; attributs du Workspace de la famille (facteur, fin,
-- acheteur, plus fort facteur en attente) lus par le client (pastilles, cartes) ; annonce à tous (Shared/Announce.serverBoost,
-- file du haut) ; achat en escalier par le même remote PromptServerLuck (Shared/ServerLuckStairs, par clé d'offre) ; temps
-- pas joué rendu à l'acheteur à l'arrêt du serveur et repris à son prochain chargement (Shared/ServerLuckKeep, DataStore
-- propre à la famille : Features.ServerLuckKeep). Le reçu passe par le chemin idempotent commun (PurchaseId, PendingGrants) ;
-- la tranche mise en file est le dernier pas qui peut lever une erreur ; publication, suivi et annonce après, protégés.
-- Effets (accroches plus bas) : Cash = incomeMultiplier de chaque joueur × facteur (part temporaire : ni hors ligne, ni packs
-- d'argent) ; Speed = TrainingService.GetGainMultiplier de chaque joueur × facteur. Sans tranche : facteur 1, rien ne change.
-- Une tranche payée tourne jusqu'au bout, interrupteur coupé compris. Sur la table du module (plafond de 200 registres).
MonetizationService.ServerBoost = {
	queues = { Cash = {}, Speed = {} } :: { [string]: { LuckSlice } },
	clocks = {} :: { [string]: number? }, -- [famille] = os.clock() du dernier décompte ; absent : file vide
	stores = {} :: { [string]: any }, -- [famille] = DataStore des crédits (false : ouverture ratée, un seul essai par serveur)
	closed = false,
}

-- Réglages de la famille `kind` (« Cash », « Speed »), ou nil.
function MonetizationService.ServerBoost.spec(kind: any): any
	local all: any = Monetization.ServerBoosts
	local spec = if type(kind) == "string" and table.find(all.Kinds, kind) ~= nil then all[kind] else nil
	return if type(spec) == "table" then spec else nil
end

-- Tranche qui tourne : le plus fort facteur, la plus ancienne à égalité.
function MonetizationService.ServerBoost.active(kind: string): number?
	local queue = MonetizationService.ServerBoost.queues[kind]
	local best: number? = nil
	if queue == nil then
		return nil
	end
	for index, slice in queue do
		if best == nil or slice.multiplier > queue[best].multiplier then
			best = index
		end
	end
	return best
end

-- Décompte le temps écoulé sur la tranche qui tourne (puis la suivante, si elle finit).
function MonetizationService.ServerBoost.advance(kind: string)
	local boost = MonetizationService.ServerBoost
	local queue = boost.queues[kind]
	if queue == nil then
		return
	end
	local now = os.clock()
	local clock = boost.clocks[kind]
	local elapsed = if clock then now - clock else 0
	boost.clocks[kind] = if #queue > 0 then now else nil
	local ended = false
	while elapsed > 0 do
		local index = boost.active(kind)
		if index == nil then
			break
		end
		local slice = queue[index]
		local used = math.min(elapsed, slice.remaining)
		slice.remaining -= used
		elapsed -= used
		if slice.remaining <= 1e-6 then
			table.remove(queue, index)
			ended = true
			log(`Server {kind} ×{slice.multiplier} de {slice.by} fini ({#queue} tranche(s) en attente)`)
		end
	end
	if #queue == 0 then
		boost.clocks[kind] = nil
	end
	-- Une tranche finie ici (le décompte est aussi fait par la lecture du facteur et par l'escalier, pas seulement par le
	-- suivi des boosts) : attributs remis à jour tout de suite, sinon une file vidée hors du suivi garderait les siens.
	if ended then
		MonetizationService.Audit.after(`publication du Server {kind}`, boost.publish, kind)
	end
end

-- Facteur qui tourne maintenant (file décomptée), nil sans tranche.
function MonetizationService.ServerBoost.running(kind: string): number?
	local boost = MonetizationService.ServerBoost
	boost.advance(kind)
	local index = boost.active(kind)
	return if index then boost.queues[kind][index].multiplier else nil
end

-- Facteur de l'effet pour tous les joueurs maintenant : celui de la tranche qui tourne, 1 sans. Sans yield.
function MonetizationService.ServerBoost.factor(kind: string): number
	local running = MonetizationService.ServerBoost.running(kind)
	return if running and running > 1 and running < math.huge then running else 1
end

-- Attributs du Workspace de la famille ; la fin n'est réécrite que si elle bouge de plus d'1/2 s.
function MonetizationService.ServerBoost.publish(kind: string)
	local boost = MonetizationService.ServerBoost
	local spec = boost.spec(kind)
	if spec == nil then
		return
	end
	local queue = boost.queues[kind]
	local index = boost.active(kind)
	local slice = if index then queue[index] else nil
	if slice == nil then
		Workspace:SetAttribute(spec.Attribute, nil)
		Workspace:SetAttribute(spec.EndsAtAttribute, nil)
		Workspace:SetAttribute(spec.ByAttribute, nil)
		Workspace:SetAttribute(spec.QueuedMaxAttribute, nil)
		return
	end
	local left = 0
	local queuedMax: number? = nil
	for _, other in queue do
		if other.multiplier == slice.multiplier then
			left += other.remaining
		elseif queuedMax == nil or other.multiplier > queuedMax then
			queuedMax = other.multiplier
		end
	end
	Workspace:SetAttribute(spec.QueuedMaxAttribute, queuedMax)
	local endsAt = serverNow() + left
	local shown = Workspace:GetAttribute(spec.EndsAtAttribute)
	if Workspace:GetAttribute(spec.Attribute) ~= slice.multiplier or type(shown) ~= "number" or math.abs(shown - endsAt) > 0.5 then
		Workspace:SetAttribute(spec.EndsAtAttribute, endsAt)
	end
	Workspace:SetAttribute(spec.Attribute, slice.multiplier)
	Workspace:SetAttribute(spec.ByAttribute, slice.by)
end

-- Une file au moins tourne (suivi des boosts à garder branché).
function MonetizationService.ServerBoost.busy(): boolean
	return next(MonetizationService.ServerBoost.clocks) ~= nil
end

-- Tour du suivi des boosts : décompte et attributs de chaque file qui tourne.
function MonetizationService.ServerBoost.step()
	local boost = MonetizationService.ServerBoost
	for _, kind in Monetization.ServerBoosts.Kinds do
		if boost.clocks[kind] ~= nil then
			boost.advance(kind)
			boost.publish(kind)
		end
	end
end

-- Escalier (Features.ServerLuckStairs, Monetization.ServerLuck.Stairs.Needs par clé) : facteur qui manque pour acheter
-- l'offre `key` d'après la file de sa famille sur ce serveur, ou nil (achat permis, autre offre, interrupteur coupé).
function MonetizationService.ServerBoost.stairsMissing(key: string): number?
	local stairs = MonetizationService.LuckStairs
	local product = Monetization.ProductByKey[key]
	local kind = if product then product.Server else nil
	if stairs == nil or kind == nil then
		return nil
	end
	return stairs.Missing(key, MonetizationService.ServerBoost.running(kind))
end

-- Raison de ne pas livrer maintenant (reçu laissé à Roblox, NotProcessedYet), ou nil.
function MonetizationService.ServerBoost.problem(product: Product): string?
	if MonetizationService.ServerBoost.spec(product.Server) == nil then
		return `boost du serveur {product.Key} mal réglé (Monetization.ServerBoosts)`
	end
	if finite(product.ServerFactor) <= 1 or finite(product.ServerMinutes) <= 0 then
		return `boost du serveur {product.Key} mal réglé (ServerFactor > 1, ServerMinutes > 0)`
	end
	return nil
end

-- Le don : message prêt avant ; la tranche en file est le dernier pas qui peut lever une erreur ; publication, suivi et
-- annonce après, protégés (une erreur ne fait jamais redonner la tranche). Un reçu payé est toujours livré, même si le palier
-- de l'escalier a fini entre la fenêtre d'achat et le paiement. Sans yield.
function MonetizationService.ServerBoost.grant(player: Player, product: Product): string
	local boost = MonetizationService.ServerBoost
	local kind = (product.Server :: any) :: string
	local spec = boost.spec(kind)
	local multiplier = product.ServerFactor :: number
	local minutes = product.ServerMinutes :: number
	local late = boost.stairsMissing(product.Key)
	if late then
		log(`{player.Name} : {product.Key} payé alors que ×{late} ne tourne plus (escalier) : livré quand même`)
	end
	local running = boost.running(kind)
	local label, length = `×{multiplier}`, `{minutes} min`
	local queued = if running and running > multiplier then running else nil
	local messages = Monetization.ServerBoosts.Messages
	local message = string.format(if queued then messages.Queued else messages.Started, player.DisplayName, label, spec.Word, length)
	table.insert(boost.queues[kind], { multiplier = multiplier, remaining = minutes * 60, by = player.DisplayName, userId = player.UserId })
	boost.clocks[kind] = boost.clocks[kind] or os.clock()
	local after = MonetizationService.Audit.after
	after(`publication du Server {kind}`, boost.publish, kind)
	after(`suivi du Server {kind}`, startBoostLoop)
	after(`annonce du Server {kind}`, Announce.serverBoost, player, spec.Word, spec.Color, multiplier, minutes, queued, product.Icon, message, spec.Line)
	return `Server {kind} {label} {length}{if queued then ` en attente derrière ×{queued}` else ""} ({#boost.queues[kind]} tranche(s))`
end

-- La famille `kind` est-elle vendue dans ce jeu (un produit créé au moins) ? Sinon aucun crédit ne peut exister : rien n'est lu.
function MonetizationService.ServerBoost.sold(kind: string): boolean
	for _, product in Monetization.Products do
		if product.Server == kind and product.Id ~= 0 then
			return true
		end
	end
	return false
end

-- DataStore des crédits de la famille (Shared/ServerLuckKeep), ouverte au premier besoin, un seul essai par serveur.
function MonetizationService.ServerBoost.storeOf(kind: string): any
	local boost = MonetizationService.ServerBoost
	if boost.stores[kind] == nil then
		local spec = boost.spec(kind)
		local ok, result = pcall(function(): any
			return (game:GetService("DataStoreService") :: any):GetDataStore(spec.StoreName .. DataService.GetDataSuffix())
		end)
		boost.stores[kind] = if ok and result ~= nil then result else false
		if not ok then
			log(`Server {kind} gardé : DataStore pas ouverte ({result}) : rien n'est gardé ni repris sur ce serveur`)
		end
	end
	local store = boost.stores[kind]
	return if store == false then nil else store
end

-- « ×8 600 s, ×2 1800 s » : crédits pour la sortie.
function MonetizationService.ServerBoost.describe(credits: { any }): string
	local parts = {}
	for _, credit in credits do
		table.insert(parts, `×{credit.F} {math.floor(credit.S + 0.5)} s`)
	end
	return table.concat(parts, ", ")
end

-- BindToClose (comme la chance du serveur, Features.ServerLuckKeep) : le temps pas joué de chaque tranche est rendu à son
-- acheteur, présent ou parti. Yield (au plus ServerLuck.Keep.CloseBudget s). Coupé : rien (la file est perdue, comme avant).
function MonetizationService.ServerBoost.close()
	local boost = MonetizationService.ServerBoost
	local keep = MonetizationService.LuckKeep
	if keep == nil or boost.closed or not keep.On() then
		return
	end
	boost.closed = true
	local pending = 0
	for _, kind in Monetization.ServerBoosts.Kinds do
		boost.advance(kind)
		local credits = keep.Credits(boost.queues[kind])
		local store = if next(credits) ~= nil then boost.storeOf(kind) else nil
		for userId, list in credits do
			if store == nil then
				warn(`[MonetizationService] arrêt : Server {kind} de {userId} PERDU (DataStore pas ouverte) : {boost.describe(list)}, à compenser à la main`)
				continue
			end
			pending += 1
			task.spawn(function()
				local ok, err = keep.Give(store, userId, list)
				pending -= 1
				if ok then
					log(`arrêt : Server {kind} rendu à {userId} : {boost.describe(list)}`)
				else
					warn(`[MonetizationService] arrêt : Server {kind} de {userId} PAS RENDU ({err}) : {boost.describe(list)}, à compenser à la main`)
				end
			end)
		end
	end
	local deadline = os.clock() + Monetization.ServerLuck.Keep.CloseBudget
	while pending > 0 and os.clock() < deadline do
		task.wait()
	end
	if pending > 0 then
		warn(`[MonetizationService] arrêt : {pending} crédit(s) de Server Cash / Speed pas confirmé(s) en {Monetization.ServerLuck.Keep.CloseBudget} s`)
	end
end

-- Profil chargé : reprend les crédits du joueur (lus et effacés en une écriture), remis en file et annoncés. Yield.
-- Seulement pour une famille vendue dans ce jeu (interrupteur allumé, un produit créé) : sinon aucune lecture.
function MonetizationService.ServerBoost.resume(player: Player)
	local boost = MonetizationService.ServerBoost
	local keep = MonetizationService.LuckKeep
	if keep == nil or not enabled or Monetization.ServerBoosts.Live ~= true or not keep.On() then
		return
	end
	for _, kind in Monetization.ServerBoosts.Kinds do
		local store = if boost.sold(kind) then boost.storeOf(kind) else nil
		if store == nil then
			continue
		end
		local spec = boost.spec(kind)
		local ok, credits, err = keep.Take(store, player.UserId)
		if not ok then
			warn(`[MonetizationService] {player.Name} : Server {kind} gardé pas lu ({err}) : il reste gardé pour le prochain chargement`)
			continue
		end
		if #credits == 0 then
			continue
		end
		if boost.closed then
			-- Serveur déjà en arrêt (sa file est déjà rendue) : les crédits repartent tels quels.
			local given, giveErr = keep.Give(store, player.UserId, credits)
			if not given then
				warn(`[MonetizationService] {player.Name} : Server {kind} PAS RENDU à l'arrêt ({giveErr}) : {boost.describe(credits)}, à compenser à la main`)
			end
			continue
		end
		for _, credit in credits do
			local running = boost.running(kind)
			table.insert(boost.queues[kind], { multiplier = credit.F, remaining = credit.S, by = player.DisplayName, userId = player.UserId })
			boost.clocks[kind] = boost.clocks[kind] or os.clock()
			local after = MonetizationService.Audit.after
			after(`publication du Server {kind}`, boost.publish, kind)
			local minutes = keep.Minutes(credit.S)
			local plain = string.format(Monetization.ServerBoosts.Messages.Resumed, player.DisplayName, `×{credit.F}`, spec.Word, `{minutes} min`)
			local label = string.format('<font color="#%s">×%d %s</font>', spec.Color, credit.F, spec.Word)
			local detail = if running and running > credit.F then `Starts after the current ×{running} · {minutes} min` else `{spec.Line} · {minutes} min`
			after(`annonce de la reprise du Server {kind}`, Announce.send, `{player.DisplayName}'s {label} resumed!`, detail, "", plain)
		end
		startBoostLoop()
		log(`{player.Name} : Server {kind} repris : {boost.describe(credits)} ({#boost.queues[kind]} tranche(s))`)
	end
end

-- 14/12 (L-901, Clément : « Lock 10 min dans la base = 30 R$ » ; Features.LockOffersL901 / LockOffersL901Dev : vente, Ready) :
-- produit Lock10 (Product.LockMinutes). Le reçu, par le chemin idempotent commun, demande à SkillTreeService.LockFor(player,
-- secondes) -> (boolean, string?) de verrouiller la boutique du joueur (contrat à ajouter dans SkillTreeService, propriétaire
-- du verrou). Sans LockFor, verrou coupé dans ce jeu (Features.ShopLock) ou sans parcelle : reçu laissé à Roblox
-- (NotProcessedYet), rien noté ; LockFor qui refuse : erreur, don à refaire (PendingGrants). Sur la table du module.
MonetizationService.Lock10 = {}

function MonetizationService.Lock10.problem(player: Player, product: Product): string?
	if finite(product.LockMinutes) <= 0 then
		return `{product.Key} mal réglé (LockMinutes)`
	end
	if (Features :: any).ShopLock == false then
		return "verrou de la boutique coupé dans ce jeu (Features.ShopLock)"
	end
	local skillTree = MonetizationService.VIP.service("SkillTreeService")
	if skillTree == nil or type(skillTree.LockFor) ~= "function" then
		return "SkillTreeService.LockFor absent (verrou payé pas encore branché)"
	end
	local plots = lazy("PlotService", script.Parent, "PlotService")
	local hasPlot = false
	if player.Parent == Players and plots ~= nil then
		local ok, plot = pcall(function(): any
			return plots.GetPlot(player)
		end)
		hasPlot = ok and plot ~= nil
	end
	if not hasPlot then
		return "joueur sans boutique"
	end
	return nil
end

-- Le don : la boutique verrouillée LockMinutes min (erreur si refusé : don à refaire, PendingGrants). Sans yield.
function MonetizationService.Lock10.grant(player: Player, product: Product): string
	local minutes = product.LockMinutes :: number
	local ok, detail = MonetizationService.VIP.service("SkillTreeService").LockFor(player, minutes * 60)
	if ok ~= true then
		error(`SkillTreeService.LockFor refusé ({tostring(detail)})`)
	end
	notify(player, string.format(Monetization.Lock10.Text, minutes))
	return `boutique verrouillée {minutes} min ({tostring(detail)})`
end

-- 15/12 (L-911, Clément ; Features.TreadmillAd / TreadmillAdDev, Monetization.TreadmillAd) : récompense de la pub du tapis.
-- Produit AdSpeedX2 enregistré (buildSales, boutique coupée comprise) seulement quand AdRewardService.Live() : interrupteur
-- allumé dans ce jeu, Id ≠ 0, achats pas coupés ; sinon son reçu répond NotProcessedYet (produit absent), comme avant. Le
-- reçu (ProductPurchaseChannel.AdReward, ou un achat en Robux du même produit) passe par le chemin idempotent commun
-- (PurchaseId, PendingGrants) : une récompense par reçu, donnée par AdRewardService.Grant (boost en mémoire, sans yield ;
-- refus : erreur, don à refaire). Sur la table du module (plafond de 200 registres).
MonetizationService.AdReward = { product = nil :: Product? }

-- Le produit de la récompense (Sale.product), fait une fois.
function MonetizationService.AdReward.productOf(): Product
	local self = MonetizationService.AdReward
	if self.product == nil then
		local ad = Monetization.TreadmillAd
		local made: any = {
			Key = ad.Key,
			Tab = "Boosts",
			Order = 0,
			DisplayName = "×2 Treadmill (ad)",
			Effect = "",
			Icon = "",
			Price = 0,
			Id = ad.Id,
			Ready = true,
		}
		self.product = made
	end
	return self.product :: Product
end

-- Proposée sur ce serveur (AdRewardService.Live) ; false sans AdRewardService (banc).
function MonetizationService.AdReward.live(): boolean
	local service = MonetizationService.VIP.service("AdRewardService")
	local ok, result = pcall(function(): any
		return service.Live()
	end)
	return ok and result == true
end

-- Raison de ne pas livrer maintenant (reçu laissé à Roblox, NotProcessedYet), ou nil.
function MonetizationService.AdReward.problem(player: Player): string?
	local service = MonetizationService.VIP.service("AdRewardService")
	if service == nil or type(service.Grant) ~= "function" then
		return "AdRewardService absent"
	end
	if player.Parent ~= Players then
		return "joueur absent"
	end
	return nil
end

-- Le don : le boost de la pub (erreur si refusé : don à refaire, PendingGrants). Sans yield.
function MonetizationService.AdReward.grant(player: Player): string
	local ok, detail = MonetizationService.VIP.service("AdRewardService").Grant(player)
	if ok ~= true then
		error(`AdRewardService.Grant refusé ({tostring(detail)})`)
	end
	return detail
end

-- L-467 partie 1 (Cantin 15/12 tard ; Features.TreadmillLevelRobux / TreadmillLevelRobuxDev, Config/Monetization.LevelSkip) :
-- « +1 LEVEL » du tapis en Robux, 5 paliers (un produit par palier). Le clic sur le bouton du panneau (UpgradeController)
-- envoie PromptLevelSkip sans argument ; le serveur (prompt) choisit le palier selon le niveau du tapis du profil
-- (Monetization.LevelSkipOffer : interrupteur, achats permis, produit créé), hors tuto (TutorialNoPaidOffers) et sous le niveau
-- max (ShopService.TreadmillLevel), ouvre la fenêtre d'achat et retient ce palier pour le joueur (offered). Relecture du
-- 15/12 (R1, R2) : UNE fenêtre « +1 LEVEL » ouverte à la fois par joueur ; elle est libérée par PromptProductPurchaseFinished
-- sans achat, par la livraison du reçu de son palier, au départ du joueur, ou au bout de Monetization.LevelSkip.OfferSeconds
-- (V0 120 s) ; pendant ce temps, un 2e clic n'ouvre rien. Le reçu, par le chemin idempotent commun (PurchaseId,
-- PendingGrants), monte le tapis d'un niveau par ShopService.GrantTreadmillLevel (même suite que l'achat en $). Reçu pas
-- livrable (NotProcessedYet, rien donné ni noté, comme une arme déjà possédée) : niveau max (problem ; le serveur n'y ouvre
-- aucune fenêtre), ou reçu tout neuf d'un palier moins cher que celui du niveau du tapis hors de la fenêtre en cours du
-- serveur (refuse : fenêtre ouverte hors du jeu, ou expirée). Le cas honnête « tapis monté en $ pendant la fenêtre » est livré
-- tant que la fenêtre vit. Un palier payé plus cher que celui du niveau est livré. Reçus livrés même interrupteur coupé (rien
-- n'est perdu après un paiement). Sur la table du module (plafond de 200 registres).
MonetizationService.LevelSkip = {
	products = {} :: { [number]: Product },
	-- fenêtre en cours ouverte par le serveur : palier, Id du produit, os.clock() d'ouverture
	offered = {} :: { [Player]: { tier: number, id: number, at: number } },
}

-- La fenêtre en cours du joueur, ou nil (aucune, ou expirée : alors oubliée).
function MonetizationService.LevelSkip.window(player: Player): { tier: number, id: number, at: number }?
	local self = MonetizationService.LevelSkip
	local offer = self.offered[player]
	if offer ~= nil and os.clock() - offer.at > Monetization.LevelSkip.OfferSeconds then
		self.offered[player] = nil
		return nil
	end
	return offer
end

-- PromptProductPurchaseFinished : fenêtre fermée sans achat, libérée (un achat la garde jusqu'à son reçu).
function MonetizationService.LevelSkip.finished(userId: number, productId: number, purchased: boolean)
	if purchased then
		return
	end
	local player = Players:GetPlayerByUserId(userId)
	local offer = if player then MonetizationService.LevelSkip.offered[player] else nil
	if player and offer and offer.id == productId then
		MonetizationService.LevelSkip.offered[player] = nil
	end
end

-- Le produit d'un palier (Sale.product), fait une fois : Price et Id du palier, toujours Ready (don codé).
function MonetizationService.LevelSkip.productOf(index: number): Product
	local self = MonetizationService.LevelSkip
	local product = self.products[index]
	if product == nil then
		local tier = Monetization.LevelSkip.Tiers[index]
		local made: any = {
			Key = Monetization.LevelSkip.Key,
			Tab = "Offers",
			Order = 0,
			DisplayName = "+1 Level",
			Effect = "",
			Icon = "",
			Price = tier.Price,
			Id = tier.Id,
			Ready = true,
		}
		self.products[index] = made
		product = made
	end
	return product :: Product
end

-- Remote PromptLevelSkip (aucun argument). Rien de donné ici : le reçu le fait.
function MonetizationService.LevelSkip.prompt(player: Player)
	if not Monetization.LevelSkipOn() or Monetization.TutorialNoPaidOffers(player) then
		return
	end
	local level, raisable = ShopService.TreadmillLevel(player)
	if level == nil or not raisable then
		return
	end
	local index, tier = Monetization.LevelSkipOffer(level)
	if index == nil or tier == nil then
		return
	end
	if MonetizationService.LevelSkip.window(player) ~= nil then
		log(`{player.Name} : +1 LEVEL : une fenêtre est déjà ouverte, rien de plus`)
		return
	end
	local ok, err = pcall(function()
		if not MonetizationService.TestBuy.prompt(player, tier.Id, false) then
			MarketplaceService:PromptProductPurchase(player, tier.Id)
		end
	end)
	if not ok then
		warn(`[MonetizationService] fenêtre d'achat +1 LEVEL pour {player.Name} : {err}`)
		return
	end
	MonetizationService.LevelSkip.offered[player] = { tier = index, id = tier.Id, at = os.clock() }
	log(`{player.Name} : +1 LEVEL du tapis (niveau {level}) : palier {index}, {tier.Price} R$ proposé`)
end

-- Raison de ne pas livrer maintenant (reçu laissé à Roblox, NotProcessedYet ; aussi pour un don à refaire), ou nil.
function MonetizationService.LevelSkip.problem(player: Player): string?
	local level, raisable = ShopService.TreadmillLevel(player)
	if level == nil then
		return "profil pas chargé"
	elseif not raisable then
		return `tapis au niveau max ({level}) : rien en plus`
	end
	return nil
end

-- Reçu TOUT NEUF seulement (jamais un don à refaire déjà noté) : palier payé moins cher que celui du niveau du tapis, et pas
-- celui de la fenêtre en cours du serveur (achat lancé hors du jeu, fenêtre expirée ou d'une autre séance) : raison du
-- refus, ou nil.
function MonetizationService.LevelSkip.refuse(player: Player, sale: Sale): string?
	local paid = sale.levelTier :: number
	local level = ShopService.TreadmillLevel(player)
	local current = if level ~= nil then Monetization.LevelSkipTierFor(level) else nil
	local offer = MonetizationService.LevelSkip.window(player)
	if current == nil or paid >= current or (offer ~= nil and offer.tier == paid) then
		return nil
	end
	return `palier {paid} payé pour un tapis au palier {current}, hors de la fenêtre en cours du serveur`
end

-- Le don : le tapis + 1 niveau (erreur si refusé : don à refaire, PendingGrants). Sans yield.
function MonetizationService.LevelSkip.grant(player: Player, sale: Sale): string
	local newLevel, reason = ShopService.GrantTreadmillLevel(player)
	if newLevel == nil then
		error(`ShopService.GrantTreadmillLevel refusé ({tostring(reason)})`)
	end
	local offer = MonetizationService.LevelSkip.offered[player]
	if offer ~= nil and offer.tier == sale.levelTier then
		MonetizationService.LevelSkip.offered[player] = nil -- fenêtre servie, libérée
	end
	return `tapis niveau {newLevel} (palier {sale.levelTier})`
end

-- Cantin 17/12 (« Fais le x2 à 49 Robux » ; Features.OfflineX2 / OfflineX2Dev, Config/Monetization.OfflineDouble) : ×2 des
-- gains hors ligne. La fenêtre d'achat est ouverte par le client (OfflineController, DoubleButton) ; ici, seulement le reçu,
-- par le chemin idempotent commun (PurchaseId, PendingGrants) : OfflineService.ClaimPaid verse Offline.PaidMultiplier × les
-- gains en attente et les remet à 0. Reçu sans rien en attente (Claim parti avant, autre séance) : NotProcessedYet, rien
-- donné ni noté (problem) : Roblox le rappelle plus tard et il sert sur les gains en attente suivants ; jamais deux fois, jamais
-- un paiement accepté sans rien. Reçus livrés même interrupteur coupé (rien n'est perdu après un paiement). OfflineService
-- est cherché au premier besoin (il requiert ce module). Sur la table du module (plafond de 200 registres).
MonetizationService.OfflineDouble = { product = nil :: Product? }

-- Le produit (Sale.product), fait une fois : Price et Id de Config/Monetization.OfflineDouble, toujours Ready (don codé).
function MonetizationService.OfflineDouble.productOf(): Product
	local self = MonetizationService.OfflineDouble
	if self.product == nil then
		local offer = Monetization.OfflineDouble
		local made: any = {
			Key = offer.Key,
			Tab = "Offers",
			Order = 0,
			DisplayName = "Offline Cash x2",
			Effect = "",
			Icon = "",
			Price = offer.Price,
			Id = offer.Id,
			Ready = true,
		}
		self.product = made
	end
	return self.product :: Product
end

-- Raison de ne pas livrer maintenant (reçu laissé à Roblox, NotProcessedYet ; aussi pour un don à refaire), ou nil.
function MonetizationService.OfflineDouble.problem(player: Player): string?
	local service = MonetizationService.VIP.service("OfflineService")
	if service == nil or type(service.PaidProblem) ~= "function" or type(service.ClaimPaid) ~= "function" then
		return "OfflineService absent"
	end
	if player.Parent ~= Players then
		return "joueur absent"
	end
	return (service :: any).PaidProblem(player) -- :: any : le nouveau solveur garde le type affiné par type()
end

-- Le don : les gains en attente × Offline.PaidMultiplier (erreur si refusé : don à refaire, PendingGrants). Sans yield.
function MonetizationService.OfflineDouble.grant(player: Player): string
	local paid = MonetizationService.VIP.service("OfflineService").ClaimPaid(player)
	return `{Format.money(paid)} de gains hors ligne versés`
end

-- L-981 (Cantin 22/12 ; Features.BaseShieldShop) : bouclier de base (Product.ShieldSeconds), même chemin que Lock10. Le temps
-- s'écrit dans le profil (BaseShieldService.GrantFor, sans sauvegarde à lui) dans la même exécution que le PurchaseId : ils
-- partent dans la même sauvegarde. Vente coupée : un achat payé est livré quand même (deliverable) ; Ready ne décide que de la
-- carte et de la fenêtre d'achat. Bouclier coupé ou service absent : reçu laissé à Roblox, don à refaire gardé (problem), pour
-- que le temps payé ne s'écoule pas sans protéger.
MonetizationService.BaseShield = {}

-- Le reçu ou le don à refaire de ce produit se livre-t-il ? Tous : produit en vente (Ready) ; bouclier : dès que son Id existe.
function MonetizationService.BaseShield.deliverable(product: Product): boolean
	return product.Ready or (product.ShieldSeconds ~= nil and product.Id ~= 0)
end

function MonetizationService.BaseShield.problem(product: Product): string?
	if finite(product.ShieldSeconds) <= 0 then
		return `{product.Key} mal réglé (ShieldSeconds)`
	end
	local shield = MonetizationService.VIP.service("BaseShieldService")
	if shield == nil or type(shield.GrantFor) ~= "function" then
		return "BaseShieldService absent"
	end
	return if shield.IsOn() then nil else "bouclier de base coupé dans ce jeu (Features.BaseShield)"
end

function MonetizationService.BaseShield.grant(player: Player, product: Product): string
	local ok, detail = MonetizationService.VIP.service("BaseShieldService").GrantFor(player, product.ShieldSeconds :: number)
	if ok ~= true then
		error(`BaseShieldService.GrantFor refusé ({tostring(detail)})`)
	end
	return `bouclier de base prolongé de {product.ShieldSeconds} s`
end

-- L-817, L-905 (Features.ContextOffers) : offres proposées selon l'endroit (Config/ContextOffers), même chemin que le bouclier. Le
-- don écrit au profil (ContextOfferService.GrantFor, sans sauvegarde à lui) dans la même exécution que le PurchaseId. Vente
-- coupée : livré quand même. Effet coupé, offre mal réglée ou service absent : reçu laissé à Roblox, don à refaire gardé. Lock
-- 30 min : aussi les refus de Lock 10 min (verrou coupé, joueur sans boutique).
MonetizationService.ContextOffers = {}

function MonetizationService.ContextOffers.problem(player: Player, offer: Monetization.ContextOffer): string?
	local service = MonetizationService.VIP.service("ContextOfferService")
	if service == nil or type(service.GrantFor) ~= "function" then
		return "ContextOfferService absent"
	elseif not service.IsOn() then
		return "offres selon l'endroit coupées dans ce jeu (Features.ContextOffers)"
	elseif offer.Product.LockMinutes ~= nil then
		return MonetizationService.Lock10.problem(player, offer.Product)
	end
	return if finite(offer.Uses) >= 1 then nil else `{offer.Key} mal réglé (Uses)`
end

function MonetizationService.ContextOffers.grant(player: Player, offer: Monetization.ContextOffer): string
	local ok, detail = MonetizationService.VIP.service("ContextOfferService").GrantFor(player, offer)
	if ok ~= true then
		error(`ContextOfferService.GrantFor refusé ({tostring(detail)})`)
	end
	return tostring(detail)
end

-- Raison pour laquelle le profil ne peut pas recevoir ce produit maintenant (rien n'est alors noté),
-- ou nil.
local function cannotGrant(player: Player, data: Data, sale: Sale): string?
	local key = sale.product.Key
	if sale.offline then
		return MonetizationService.OfflineDouble.problem(player) -- Cantin 17/12 : ×2 des gains hors ligne
	end
	if sale.revenge ~= nil then -- L-1002 : copie d'un objet volé
		local problem = MonetizationService.Revenge.problem
		return if problem ~= nil then problem(player, data, sale.revenge) else "RevengeService absent"
	end
	if sale.context ~= nil then
		return MonetizationService.ContextOffers.problem(player, sale.context) -- L-817, L-905 : offre selon l'endroit
	end
	if sale.levelTier ~= nil then
		return MonetizationService.LevelSkip.problem(player) -- L-467 partie 1 : +1 LEVEL du tapis
	end
	if sale.ad then
		return MonetizationService.AdReward.problem(player) -- 15/12 (L-911) : récompense de la pub du tapis
	end
	if sale.item ~= nil then
		return ITEM_ROBUX.problem(player, sale.item)
	end
	if sale.bubble ~= nil then
		return MonetizationService.PaidBubbles.problem(data, sale.bubble) -- 12/12 : bulle payante du tapis
	end
	if key == "StarterPack" then
		if monetizationOf(data) == nil or boostsOf(data) == nil then
			return "profil sans Monetization ou Boosts"
		end
		if Tools.ById[Monetization.StarterPack.Tool] == nil then
			return `outil {Monetization.StarterPack.Tool} inconnu de Config/Tools`
		end
	elseif key == "OpenNow" then
		if sale.tier == nil then
			return "palier d'Ouvrir maintenant inconnu"
		end
		if monetizationOf(data) == nil then
			return "profil sans Monetization"
		end
	elseif key == "Crate" then
		local pack = sale.pack
		if pack == nil or type(pack.Count) ~= "number" or pack.Count < 1 or pack.Count ~= math.floor(pack.Count) then
			return "lot de la caisse exclusive inconnu"
		end
		if type((data :: any).Items) ~= "table" then
			return "profil sans Items"
		end
		local problem = crateProblem()
		if problem then
			return problem
		end
		if not CRATE.IgnoreInventoryMax and not DisplayService.HasInventoryRoom(player) then
			return "inventaire plein"
		end
	elseif key == PERSONAL_LUCK_KEY then
		if not OpenLuck.V2 then
			return "dose de chance personnelle coupée (Features.LuckModelV2, LuckModelV2Dev en DEV)"
		end
		if boostsOf(data) == nil then
			return "profil sans Boosts"
		end
		if finite(LUCK_V2.PersonalFactor) < 1 or finite(LUCK_V2.PersonalMinutes) <= 0 then
			return "dose mal réglée (ShelfOpen.LuckV2 : PersonalFactor ≥ 1, PersonalMinutes > 0)"
		end
	elseif sale.product.Luck ~= nil then
		local minutes = finite(sale.product.LuckMinutes)
		if finite(sale.product.Luck) < 1 or minutes <= 0 then
			return "chance du serveur mal réglée (Luck ≥ 1, LuckMinutes > 0)"
		end
	elseif sale.product.SpeedMinutes ~= nil then
		return MonetizationService.SpeedPacks.problem(player, sale.product) -- L-807 : pack de Speed
	elseif key == MonetizationService.SleepGuards.Key then
		return MonetizationService.SleepGuards.problem() -- 13/12 : Sleeping Guards (recharge du serveur)
	elseif key == MonetizationService.Invisible.Key then
		return MonetizationService.Invisible.problem(player) -- L-832 : Invisible
	elseif sale.product.X2 ~= nil then
		return MonetizationService.X2.problem(data, sale.product) -- 14/12 (L-886) : ×2 Cash, ×2 Speed
	elseif sale.product.LockMinutes ~= nil then
		return MonetizationService.Lock10.problem(player, sale.product) -- 14/12 (L-901) : Lock 10 min
	elseif sale.product.ShieldSeconds ~= nil then
		return MonetizationService.BaseShield.problem(sale.product) -- L-981 : bouclier de base
	elseif sale.product.Server ~= nil then
		return MonetizationService.ServerBoost.problem(sale.product) -- L-950 : Server Cash, Server Speed
	elseif sale.product.Minutes == nil then
		return `pas de don codé pour {key}`
	end
	return nil
end

-- Vague 72 (a247) : chance du serveur ------------------------------------------------------------------

-- Tranche qui tourne : le plus fort facteur, la plus ancienne à égalité.
local function activeLuck(): number?
	local best: number? = nil
	for index, slice in luckQueue do
		if best == nil or slice.multiplier > luckQueue[best].multiplier then
			best = index
		end
	end
	return best
end

-- Décompte le temps écoulé sur la tranche qui tourne (puis la suivante, si elle finit).
local function advanceLuck()
	local now = os.clock()
	local elapsed = if luckClock then now - luckClock else 0
	luckClock = if #luckQueue > 0 then now else nil
	while elapsed > 0 do
		local index = activeLuck()
		if index == nil then
			break
		end
		local slice = luckQueue[index]
		local used = math.min(elapsed, slice.remaining)
		slice.remaining -= used
		elapsed -= used
		if slice.remaining <= 1e-6 then
			table.remove(luckQueue, index)
			log(`chance du serveur ×{slice.multiplier} de {slice.by} finie ({#luckQueue} tranche(s) en attente)`)
		end
	end
	if #luckQueue == 0 then
		luckClock = nil
	end
end

-- Attributs du Workspace (Monetization.ServerLuck) ; la fin n'est réécrite que si elle bouge de plus d'1/2 s.
local function publishLuck()
	local config = Monetization.ServerLuck
	local index = activeLuck()
	local slice = if index then luckQueue[index] else nil
	if slice == nil then
		Workspace:SetAttribute(config.Attribute, nil)
		Workspace:SetAttribute(config.EndsAtAttribute, nil)
		Workspace:SetAttribute(config.ByAttribute, nil)
		Workspace:SetAttribute(config.QueuedMaxAttribute, nil)
		return
	end
	local left = 0
	local queuedMax: number? = nil -- 01/12 (L-583) : plus fort facteur en attente derrière celui qui tourne
	for _, other in luckQueue do
		if other.multiplier == slice.multiplier then
			left += other.remaining
		elseif queuedMax == nil or other.multiplier > queuedMax then
			queuedMax = other.multiplier
		end
	end
	Workspace:SetAttribute(config.QueuedMaxAttribute, queuedMax)
	local endsAt = serverNow() + left
	local shown = Workspace:GetAttribute(config.EndsAtAttribute)
	if Workspace:GetAttribute(config.Attribute) ~= slice.multiplier or type(shown) ~= "number" or math.abs(shown - endsAt) > 0.5 then
		Workspace:SetAttribute(config.EndsAtAttribute, endsAt)
	end
	Workspace:SetAttribute(config.Attribute, slice.multiplier)
	Workspace:SetAttribute(config.ByAttribute, slice.by)
end

-- L-731 (Features.ServerLuckStairs) : facteur qui manque pour acheter l'offre `key` d'après la file de ce serveur (tranche
-- qui tourne, décomptée maintenant), ou nil (achat permis, autre offre, interrupteur coupé ou module absent).
local function stairsMissing(key: string): number?
	local stairs = MonetizationService.LuckStairs
	if stairs == nil then
		return nil
	end
	advanceLuck()
	local index = activeLuck()
	return stairs.Missing(key, if index then luckQueue[index].multiplier else nil)
end

-- L-731 : remote PromptServerLuck, la carte ×4 ou ×8 demande la fenêtre d'achat (interrupteur allumé côté client). Ouverte
-- ici seulement si le palier tourne sur le serveur (stairsMissing) ; sinon refus et message, jamais sur la foi du client.
-- Interrupteur coupé (à chaud) : ouverte sans règle (le clic du joueur aboutit).
local function onPromptServerLuck(player: Player, key: any)
	local product = if type(key) == "string" then Monetization.ProductByKey[key] else nil
	-- L-950 : Server Cash et Server Speed passent par le même remote, avec la file de leur famille (MonetizationService.ServerBoost).
	if not enabled or product == nil or (product.Luck == nil and product.Server == nil) or not product.Ready or Monetization.ServerOfferHidden(product.Key) then -- L-984 : offres de serveur retirées
		return
	end
	local missing = if product.Server ~= nil then MonetizationService.ServerBoost.stairsMissing(product.Key) else stairsMissing(product.Key)
	if missing then
		log(`{player.Name} : {product.Key} refusé (escalier L-731 : ×{missing} doit tourner sur le serveur)`)
		notify(player, if product.Server ~= nil
			then string.format(Monetization.ServerBoosts.Refused, missing, product.Server)
			else string.format(Monetization.ServerLuck.Stairs.Refused, missing))
		return
	end
	if product.Id == 0 then
		return
	end
	-- Audit du 13/12 (I2, Features.ServerLuckPolicyServer) : objet payant au hasard, la règle Roblox du compte lue par le
	-- serveur avant de proposer l'achat (yield au 1er appel du joueur seulement) ; autre chose que « allowed » : aucune
	-- fenêtre (le client montre déjà la raison sur la carte).
	if product.Luck ~= nil and MonetizationService.Audit.on("ServerLuckPolicyServer") then -- L-950 : pas pour Cash ni Speed (aucun hasard)
		local verdict = MonetizationService.PaidRandomPolicy(player)
		if verdict ~= "allowed" or player.Parent ~= Players then
			log(`{player.Name} : {product.Key} refusé (objets payants au hasard : {verdict}), aucune fenêtre d'achat`)
			return
		end
	end
	local ok, err = pcall(function()
		if not MonetizationService.TestBuy.prompt(player, product.Id, false) then
			MarketplaceService:PromptProductPurchase(player, product.Id)
		end
	end)
	if not ok then
		warn(`[MonetizationService] fenêtre d'achat de {product.Key} pour {player.Name} : {err}`)
	end
end

local function grantServerLuck(player: Player, product: Product): string
	local config = Monetization.ServerLuck
	local multiplier = product.Luck :: number
	local minutes = product.LuckMinutes :: number
	-- L-731 : la règle ne vaut qu'à l'ouverture de la fenêtre d'achat ; un reçu déjà payé est toujours livré (palier fini
	-- entre la fenêtre et le paiement, ou achat ouvert hors de la boutique) : on ne prend jamais de Robux pour rien.
	local late = stairsMissing(product.Key)
	if late then
		log(`{player.Name} : {product.Key} payé alors que ×{late} ne tourne plus (escalier L-731) : livré quand même`)
	end
	advanceLuck()
	local index = activeLuck()
	local running = if index then luckQueue[index].multiplier else nil
	if MonetizationService.Audit.on("GrantEffectLast") then
		-- Audit du 13/12 (I1) : message prêt avant ; la tranche en file est le dernier pas qui peut lever une erreur ;
		-- publication, suivi et annonce après, protégés (une erreur ne fait jamais redonner la chance).
		local label, length = `×{multiplier}`, `{minutes} min`
		local queued = if running and running > multiplier then running else nil
		local message = if queued
			then string.format(config.Messages.Queued, player.DisplayName, label, length, `×{queued}`)
			else string.format(config.Messages.Started, player.DisplayName, label, length)
		table.insert(luckQueue, { multiplier = multiplier, remaining = minutes * 60, by = player.DisplayName, userId = player.UserId })
		luckClock = luckClock or os.clock()
		local after = MonetizationService.Audit.after
		after("publication de la chance du serveur", publishLuck)
		after("suivi de la chance du serveur", startBoostLoop)
		after("annonce de la chance du serveur", Announce.serverLuck, player, multiplier, minutes, queued, product.Icon, message)
		return `chance du serveur {label} {length}{if queued then ` en attente derrière ×{queued}` else ""} ({#luckQueue} tranche(s))`
	end
	table.insert(luckQueue, { multiplier = multiplier, remaining = minutes * 60, by = player.DisplayName, userId = player.UserId })
	luckClock = luckClock or os.clock()
	publishLuck()
	startBoostLoop()
	local label, length = `×{multiplier}`, `{minutes} min`
	local message = if running and running > multiplier
		then string.format(config.Messages.Queued, player.DisplayName, label, length, `×{running}`)
		else string.format(config.Messages.Started, player.DisplayName, label, length)
	local queued = if running and running > multiplier then running else nil
	Announce.serverLuck(player, multiplier, minutes, queued, product.Icon, message) -- a254 : UI_Announce (Notify si coupé)
	return `chance du serveur {label} {length}{if running and running > multiplier then ` en attente derrière ×{running}` else ""} ({#luckQueue} tranche(s))`
end

-- Chance du serveur gardée à l'arrêt (09/12, décision de Cantin ; Features.ServerLuckKeep / ServerLuckKeepDev, lus à
-- chaque arrêt et chargement ; Shared/ServerLuckKeep ; réglages Monetization.ServerLuck.Keep) -------------------------
-- Arrêt (BindToClose, en parallèle de celui de ProfileStore : aucun profil touché, rien n'attend avant lui) : le temps
-- pas joué de chaque tranche (reste de celle qui tourne, tranches en file) est rendu à son acheteur, présent ou parti,
-- dans la DataStore Keep.StoreName, au plus Keep.CloseBudget s. La file continue de tourner jusqu'au bout (les dernières
-- secondes ne sont pas retirées du crédit). Arrivée (profil chargé) : les crédits du joueur sont lus et effacés en une
-- seule écriture (UpdateAsync), puis remis en file et annoncés à tous (« … LUCK resumed »). La file reste au serveur
-- quand l'acheteur part (elle a été donnée à tout le serveur) : seule la fermeture la rend. Coupé : rien de tout ça.
-- Limites : plantage sans BindToClose (file perdue) ; reçu de Server Luck donné après le début de l'arrêt (pas rendu).

-- « ×8 600 s, ×2 1800 s » : crédits pour la sortie.
luckKeep.describe = function(credits: { any }): string
	local parts = {}
	for _, credit in credits do
		table.insert(parts, `×{credit.F} {math.floor(credit.S + 0.5)} s`)
	end
	return table.concat(parts, ", ")
end

-- DataStore des crédits, ouverte au premier besoin (un seul essai par serveur ; sans elle, rien n'est lu ni écrit).
luckKeep.storeOf = function(): any
	if luckKeep.store == nil and not luckKeep.storeTried then
		luckKeep.storeTried = true
		local ok, result = pcall(function(): any
			local name = Monetization.ServerLuck.Keep.StoreName .. DataService.GetDataSuffix()
			return (game:GetService("DataStoreService") :: any):GetDataStore(name)
		end)
		if ok then
			luckKeep.store = result
		else
			log(`Server Luck gardée : DataStore pas ouverte ({result}) : rien n'est gardé ni repris sur ce serveur`)
		end
	end
	return luckKeep.store
end

-- BindToClose : rend le temps pas joué à chaque acheteur. Yield (au plus Keep.CloseBudget s).
luckKeep.close = function()
	local keep = MonetizationService.LuckKeep
	if keep == nil or luckKeep.closed or not keep.On() then
		return
	end
	luckKeep.closed = true -- avant le décompte : une reprise qui finirait après rend ses crédits elle-même
	advanceLuck()
	local credits = keep.Credits(luckQueue)
	if next(credits) == nil then
		return
	end
	local store = luckKeep.storeOf()
	local pending = 0
	for userId, list in credits do
		if store == nil then
			warn(`[MonetizationService] arrêt : Server Luck de {userId} PERDUE (DataStore pas ouverte) : {luckKeep.describe(list)}, à compenser à la main`)
			continue
		end
		pending += 1
		task.spawn(function()
			local ok, err = keep.Give(store, userId, list)
			pending -= 1
			if ok then
				log(`arrêt : Server Luck rendue à {userId} : {luckKeep.describe(list)}`)
			else
				warn(`[MonetizationService] arrêt : Server Luck de {userId} PAS RENDUE ({err}) : {luckKeep.describe(list)}, à compenser à la main`)
			end
		end)
	end
	local deadline = os.clock() + Monetization.ServerLuck.Keep.CloseBudget
	while pending > 0 and os.clock() < deadline do
		task.wait()
	end
	if pending > 0 then
		warn(`[MonetizationService] arrêt : {pending} crédit(s) de Server Luck pas confirmé(s) en {Monetization.ServerLuck.Keep.CloseBudget} s`)
	end
end

-- Profil chargé : reprend les crédits du joueur (lus et effacés en une écriture), remis en file. Yield.
luckKeep.resume = function(player: Player)
	local keep = MonetizationService.LuckKeep
	if keep == nil or not enabled or Monetization.ServerLuck.Enabled ~= true or not keep.On() then
		return
	end
	local store = luckKeep.storeOf()
	if store == nil then
		return
	end
	local ok, credits, err = keep.Take(store, player.UserId)
	if not ok then
		warn(`[MonetizationService] {player.Name} : Server Luck gardée pas lue ({err}) : elle reste gardée pour le prochain chargement`)
		return
	end
	if #credits == 0 then
		return
	end
	if luckKeep.closed then
		-- Serveur déjà en arrêt (sa file est déjà rendue) : les crédits repartent tels quels.
		local given, giveErr = keep.Give(store, player.UserId, credits)
		if not given then
			warn(`[MonetizationService] {player.Name} : Server Luck PAS RENDUE à l'arrêt ({giveErr}) : {luckKeep.describe(credits)}, à compenser à la main`)
		end
		return
	end
	for _, credit in credits do
		advanceLuck()
		local index = activeLuck()
		local running = if index then luckQueue[index].multiplier else nil
		table.insert(luckQueue, { multiplier = credit.F, remaining = credit.S, by = player.DisplayName, userId = player.UserId })
		luckClock = luckClock or os.clock()
		publishLuck()
		local icon: string? = nil
		for _, product in Monetization.Products do
			if product.Luck == credit.F then
				icon = product.Icon
				break
			end
		end
		keep.Announce(player, credit, running, icon)
	end
	startBoostLoop()
	log(`{player.Name} : Server Luck reprise : {luckKeep.describe(credits)} ({#luckQueue} tranche(s))`)
end

-- a489 : dose Luck3 : fin = maintenant + PersonalMinutes (un 2e achat la fait repartir, sans cumul du facteur). Sans yield.
-- Décision n° 3 de Cantin (13/12, Features.Luck3Stack, lu à chaque don) : un rachat pendant une dose AJOUTE PersonalMinutes
-- au temps qui reste (fin = la plus tardive de maintenant et de la fin du profil, + PersonalMinutes) ; facteur toujours
-- ×PersonalFactor, sans plafond (Config/ShelfOpen.LuckV2 n'en a pas). La fin du profil est écrite en dernier pas qui peut
-- lever une erreur : un don refait (PendingGrants) repart de la fin d'avant, jamais 2 × 30 min pour un achat. Coupé : avant.
local function grantPersonalLuck(player: Player, data: Data): string
	local boosts = boostsOf(data) :: ProfileTypes.Boosts
	local factor, minutes = LUCK_V2.PersonalFactor, LUCK_V2.PersonalMinutes
	local now = serverNow()
	local before = finite(boosts.PersonalLuckEndsAt) - now
	if MonetizationService.Audit.on("Luck3Stack") then
		local stacked = math.max(now, now + before) + minutes * 60
		publishPersonalLuck(player, factor, stacked)
		startBoostLoop()
		boosts.PersonalLuckEndsAt = stacked
		notify(player, string.format(MESSAGES.PersonalLuck, tostring(factor), tostring(minutes)))
		return `chance personnelle ×{factor} {minutes} min{if before > 0 then ` (dose en cours, {duration(before)} restantes : + {minutes} min, fin dans {duration(stacked - now)})` else ""}`
	end
	local endsAt = now + minutes * 60
	boosts.PersonalLuckEndsAt = endsAt
	publishPersonalLuck(player, factor, endsAt)
	startBoostLoop()
	notify(player, string.format(MESSAGES.PersonalLuck, tostring(factor), tostring(minutes)))
	return `chance personnelle ×{factor} {minutes} min{if before > 0 then ` (dose en cours, {duration(before)} restantes : repart à {minutes} min)` else ""}`
end

-- Donne l'outil et l'équipe s'il est plus fort que l'outil équipé (même règle que la boutique d'armes).
local function giveTool(player: Player, toolId: string): string
	if not ToolService.Grant(player, toolId) then
		return `{toolId} refusé par ToolService`
	end
	local tool = Tools.ById[toolId]
	local equippedId = ToolService.GetEquippedId(player)
	local equipped = if equippedId
		then Tools.PowerSource(equippedId, function(id: string): boolean -- L-1043 : l'arme de nuit vaut la meilleure possédée
			return ToolService.Owns(player, id)
		end)
		else nil
	-- L-645 (Features.AurasRemoved) : puissances en jeu (Config/AuraMerge, compensées quand les auras sont retirées ;
	-- l'arme vendue en Robux a la même puissance que celle de la boutique) ; sans le module, celles de Config/Tools.
	local okMerge, AuraMerge = pcall(function(): any
		local merge = Shared.Config:FindFirstChild("AuraMerge")
		return if merge ~= nil then (require :: any)(merge) else nil
	end)
	local function powerOf(def: Tools.Tool): number
		return if okMerge and type(AuraMerge) == "table" then (AuraMerge :: any).ToolPower(def) else def.Power
	end
	local equip = tool ~= nil and (equipped == nil or powerOf(tool) > powerOf(equipped))
	if equip then
		ToolService.Equip(player, toolId)
	end
	ShopService.RefreshPlayer(player)
	return if equip then `{toolId} donné et équipé` else `{toolId} donné`
end

-- L-440 : le don d'une arme ou d'un trail acheté en Robux, exactement comme l'achat en argent du jeu (ShopService) mais
-- sans débit : l'arme est équipée si elle est plus forte que l'arme équipée (giveTool), le trail ajouté sans être
-- équipé (CosmeticService.Grant). Un refus lève une erreur : le don passe en PendingGrants (processSale), jamais perdu.
-- Sans yield.
function ITEM_ROBUX.grant(player: Player, offer: Monetization.ItemRobuxOffer): string
	local name = ITEM_ROBUX.name(offer) or offer.ItemId
	if offer.Kind == "Weapon" then
		local detail = giveTool(player, offer.ItemId)
		if not ToolService.Owns(player, offer.ItemId) then
			error(detail)
		end
		local equipped = ToolService.GetEquippedId(player) == offer.ItemId
		notify(player, string.format(if equipped then MESSAGES.ItemBoughtEquipped else MESSAGES.ItemBought, name))
		return detail
	end
	local service = ITEM_ROBUX.service()
	if service == nil or service.Grant(player, offer.ItemId) ~= true then
		error(`CosmeticService.Grant({offer.ItemId}) refusé`)
	end
	notify(player, string.format(MESSAGES.ItemBought, name))
	return `trail {offer.ItemId} donné`
end

-- L-999 (22/12, Features.PurchasedCard) : ce que voit l'acheteur une fois le pack donné, rien d'autre. Achat : la carte
-- UI_Obtained (remote PurchaseShown : pack, montant donné, et le message pour un client sans la carte) ; cadeau reçu,
-- interrupteur coupé ou envoi en erreur : le message, comme avant. Ne lève jamais d'erreur (l'argent est déjà donné).
function MonetizationService.CashPackShown(player: Player, product: Product, amount: number, message: string, bought: boolean)
	if bought and MonetizationService.Audit.on("PurchasedCard") then
		local ok, err = pcall(function()
			Net.Server.PurchaseShown:Fire(player, product.Key, amount, message)
		end)
		if ok then
			return
		end
		warn(`[MonetizationService] PurchaseShown vers {player.Name} : {err}`)
	end
	notify(player, message)
end

-- L-1050 point 6 (Clément et Cantin, 25/12 : un écran pour tout ce qui s'achète ; Features.Screens2512, avec PurchasedCard) : la carte
-- UI_Obtained pour chaque achat Robux, chez celui qui l'a payé (remote PurchaseShown ; PurchasedCardController choisit les textes d'après
-- la clé). Seulement l'affichage, après le don réussi et noté : rien n'est donné, lu dans le reçu ni sauvegardé ici, et une erreur
-- n'est qu'un avertissement. Appelée une fois par don : jamais pour un reçu déjà donné, un cadeau, une pub, ni un gamepass relu à
-- l'arrivée. Pas de carte : pack d'argent (CashPackShown), Open Now (son ouverture suffit).
MonetizationService.Card = {}

function MonetizationService.Card.send(player: Player, key: string, amount: number)
	if player.Parent ~= Players or not (MonetizationService.Audit.on("PurchasedCard") and MonetizationService.Audit.on("Screens2512")) then
		return
	end
	local ok, err = pcall(function()
		Net.Server.PurchaseShown:Fire(player, key, math.max(finite(amount), 0), "")
	end)
	if not ok then
		warn(`[MonetizationService] carte de {key} vers {player.Name} : {err}`)
	end
end

-- Le nombre montré par la carte d'un produit : argent du pack de départ, Speed gagnée (celle qui s'affiche, × trail), secondes de
-- protection qui restent (bouclier ou verrou, temps déjà en cours compris) ; 0 : aucun.
function MonetizationService.Card.amount(player: Player, product: Product): number
	if product.Key == "StarterPack" then
		return Monetization.StarterPack.Cash
	elseif product.SpeedMinutes ~= nil then
		local stats = lazy("StatsService", script.Parent, "StatsService")
		return Monetization.SpeedPackAmount(MonetizationService.SpeedPacks.gain(player) :: number, product.SpeedMinutes) * finite(stats.GetTrailMultiplier(player))
	elseif product.ShieldSeconds ~= nil then
		return MonetizationService.VIP.service("BaseShieldService").TimeLeft(player)
	elseif product.LockMinutes ~= nil then
		local plot = lazy("PlotService", script.Parent, "PlotService").GetPlot(player)
		local lock = lazy("SkillTree", Shared.Config, "SkillTree").Lock
		return finite(plot:GetAttribute(lock.UntilAttribute)) - serverNow()
	end
	return 0
end

-- Une vente livrée (processSale, retryPending), juste après avoir été notée.
function MonetizationService.Card.sold(player: Player, sale: Sale)
	local product = sale.product
	if sale.ad or sale.gift ~= nil or sale.pack ~= nil or sale.tier ~= nil or product.Minutes ~= nil then
		return -- caisse : Card.crate
	end
	local ok, amount = pcall(MonetizationService.Card.amount :: any, player, product)
	if not ok then
		warn(`[MonetizationService] carte de {product.Key}, nombre illisible : {amount}`)
	end
	MonetizationService.Card.send(player, product.Key, if ok then amount else 0)
end

-- Un lot de la caisse : l'objet le plus rare et son revenu, une fois l'ouverture lancée ou sautée (hors zone safe). Le client la
-- garde jusqu'à la fin des ouvertures : elle ne dévoile rien.
function MonetizationService.Card.crate(player: Player, got: { string }, weights: { [number]: number })
	local itemId = crateRevealPick(got)
	if itemId then
		MonetizationService.Card.send(player, itemId, revealIncomeOf(itemId, nil, weights[table.find(got, itemId) or 0]) or 0)
	end
end

local function grantCashPack(player: Player, product: Product, bought: boolean): string
	-- Revenu actuel, tous les bonus compris (les % de Premium et de l'index, puis les ×2), comme le HUD.
	-- Décision n° 4 (Features.RewardIncomeNoTemp) : sans les multiplicateurs temporaires (GetRewardTemporary ; 1 coupé).
	local income = DisplayService.GetIncome(player) * DisplayService.GetGlobalMultiplier(player) / MonetizationService.GetRewardTemporary(player)
	local minutes = product.Minutes :: number
	local amount = Monetization.CashPackAmount(income, minutes)
	if MonetizationService.Audit.on("GrantEffectLast") then
		-- Audit du 13/12 (I1) : textes prêts avant ; l'argent est le dernier pas qui peut lever une erreur ; la télémétrie
		-- après, protégée (une erreur ne fait jamais redonner le pack).
		local shown, perSecond = Format.money(amount), Format.money(income)
		if DataService.AddCash(player, amount) == nil then
			error(`DataService.AddCash({amount}) refusé`)
		end
		MonetizationService.Audit.after("télémétrie du pack d'argent", TelemetryService.LogEconomy, player, "Robux", amount, product.Key)
		MonetizationService.CashPackShown(player, product, amount, string.format(MESSAGES.CashPack, shown), bought)
		return `{shown} ({minutes} min à {perSecond}/s)`
	end
	if DataService.AddCash(player, amount) == nil then
		error(`DataService.AddCash({amount}) refusé`)
	end
	TelemetryService.LogEconomy(player, "Robux", amount, product.Key)
	MonetizationService.CashPackShown(player, product, amount, string.format(MESSAGES.CashPack, Format.money(amount)), bought)
	return `{Format.money(amount)} ({minutes} min à {Format.money(income)}/s)`
end

-- Vague 31 (L-112) : `uid` est-il un objet sous antivol posé au sol (UnboxService.GetFloorItem) ?
local function isFloorItem(player: Player, uid: string): boolean
	-- pcall : GetFloorItem absent d'un UnboxService de banc → false.
	local ok, item = pcall((UnboxService :: any).GetFloorItem, player, uid)
	return ok and item ~= nil
end

-- a520 (L-410) : objet visé par la dernière fenêtre d'Open Now ouverte par E (offerLockedSkip), par Id du palier proposé ;
-- servi une fois par le reçu de ce même palier, oublié au départ du joueur (rien n'est sauvegardé).
local skipTargets: { [Player]: { [number]: string } } = {}

-- a520 (L-410) : UnboxService.OfferSkip. Le serveur choisit le palier d'après l'attente réelle de l'objet
-- (Monetization.LockedSkipTier) et ouvre la fenêtre d'achat ; rien n'est donné ici (le reçu, idempotent, le fait).
local function offerLockedSkip(player: Player, itemUid: string, remaining: number): boolean
	if not enabled or UnboxService.GetWaiting(player)[itemUid] == nil then
		return false
	end
	-- Cantin 18/12 (Features.OpenNowPriceSync) : jamais plus cher que l'étiquette ; coupé : LockedSkipTier, comme avant.
	local tier = Monetization.LockedSkipTierOffered(remaining, player)
	if tier == nil then
		return false
	end
	local ok, err = pcall(function()
		if not MonetizationService.TestBuy.prompt(player, tier.Id, false) then
			MarketplaceService:PromptProductPurchase(player, tier.Id)
		end
	end)
	if not ok then
		warn(`[MonetizationService] fenêtre d'Open Now pour {player.Name} : {err}`)
		return false
	end
	local targets = skipTargets[player] or {}
	targets[tier.Id] = itemUid
	skipTargets[player] = targets
	log(`{player.Name} : E sur l'objet {itemUid} sous antivol ({duration(remaining)} restantes) : Open Now {tier.Price} R$ proposé`)
	return true
end

local function grantOpenNow(player: Player, data: Data, tier: Tier): string
	local bench = longestWait(player)
	-- a520 (L-410) : reçu du palier proposé par E : le temps va à l'objet visé. 26/12 : volé ou ouvert entre-temps, tout le temps payé
	-- est gardé (crédit plus bas), jamais dépensé sur un autre objet.
	local targets = skipTargets[player]
	local target = if targets then targets[tier.Id] else nil
	if targets and target then
		targets[tier.Id] = nil
		bench = if UnboxService.GetWaiting(player)[target] ~= nil then target else nil
	end
	if bench then
		-- Objet visé inconnu (reçu arrivé sur un autre serveur) : ce que l'objet qui attend le plus n'a pas utilisé est gardé aussi.
		local spare = if target then 0 else tier.Skip - math.max((UnboxService.GetWaiting(player)[bench] or 0) - serverNow(), 0)
		local isItem = isFloorItem(player, bench) -- vague 31 : l'antivol d'un objet au sol, même chemin
		local left = UnboxService.SkipWait(player, bench, tier.Skip)
		if left then
			if spare >= 1 then
				local kept = monetizationOf(data) :: MonetizationData
				kept.OpenNowCredit = finite(kept.OpenNowCredit) + spare
			end
			if left <= 0 then
				notify(player, if isItem then MESSAGES.OpenNowUnlocked else MESSAGES.OpenNowReady)
			else
				notify(player, string.format(if isItem then MESSAGES.OpenNowShorterItem else MESSAGES.OpenNowShorter, duration(tier.Skip)))
			end
			return `{if isItem then "objet" else "colis"} {bench} : {if left <= 0 then "prêt" else `reste {duration(left)}`}`
		end
	end
	local monetization = monetizationOf(data) :: MonetizationData
	monetization.OpenNowCredit = finite(monetization.OpenNowCredit) + tier.Skip
	notify(player, MESSAGES.OpenNowCredit)
	return `aucun colis en attente : {tier.Skip} s gardées pour les prochains (crédit {monetization.OpenNowCredit} s)`
end

local function grantStarterPack(player: Player, data: Data): string
	local pack = Monetization.StarterPack
	local monetization = monetizationOf(data) :: MonetizationData
	local again = monetization.StarterPack == true
	monetization.StarterPack = true
	local state = states[player]
	if state then
		clearStarterOffer(player, state)
	end
	if MonetizationService.Audit.on("GrantEffectLast") then
		-- Audit du 13/12 (I1) : l'outil d'abord (le redonner ne double rien : ToolService.Grant et Equip), puis l'argent,
		-- dernier pas qui peut lever une erreur ; boost et télémétrie après, protégés (une erreur ne fait jamais redonner le
		-- pack). Le joueur reçoit la même chose qu'avant.
		local shown = Format.money(pack.Cash)
		local toolText = giveTool(player, pack.Tool)
		-- Correctifs du 14/12 (Features.StarterPackToolCheck, lu à chaque don) : l'outil doit être dans le profil avant
		-- l'argent, comme une arme achetée en Robux (ITEM_ROBUX.grant) ; refusé, tout le pack passe en don à refaire
		-- (rien de ce qui ne se refait pas n'est encore donné). Coupé : un outil refusé laisse le pack livré sans lui.
		if MonetizationService.Audit.on("StarterPackToolCheck") and not ToolService.Owns(player, pack.Tool) then
			error(`{pack.Tool} pas donné ({toolText}) : pack de départ à refaire`)
		end
		if DataService.AddCash(player, pack.Cash) == nil then
			error(`DataService.AddCash({pack.Cash}) refusé`)
		end
		local after = MonetizationService.Audit.after
		local boostOk, boosted = after("boost du pack de départ", addBoost, player, pack.BoostSeconds)
		after("télémétrie du pack de départ", TelemetryService.LogEconomy, player, "Robux", pack.Cash, "StarterPack")
		notify(player, string.format(MESSAGES.StarterPack, shown))
		if again then
			warn(`[MonetizationService] {player.Name} : pack de départ acheté une 2e fois (fenêtre d'achat ouverte sans l'écran) : redonné, il a payé`)
		end
		return `{shown}, {toolText}, boost {if boostOk and boosted == true then "prolongé" else "refusé"}`
	end
	if DataService.AddCash(player, pack.Cash) == nil then
		error(`DataService.AddCash({pack.Cash}) refusé`)
	end
	TelemetryService.LogEconomy(player, "Robux", pack.Cash, "StarterPack")
	local toolText = giveTool(player, pack.Tool)
	local boosted = addBoost(player, pack.BoostSeconds)
	notify(player, string.format(MESSAGES.StarterPack, Format.money(pack.Cash)))
	if again then
		warn(`[MonetizationService] {player.Name} : pack de départ acheté une 2e fois (fenêtre d'achat ouverte sans l'écran) : redonné, il a payé`)
	end
	return `{Format.money(pack.Cash)}, {toolText}, boost {if boosted then "prolongé" else "refusé"}`
end

-- Le don lui-même (sans yield). Renvoie le détail pour la sortie.
local function grant(player: Player, data: Data, sale: Sale): string
	local key = sale.product.Key
	if sale.offline then
		return MonetizationService.OfflineDouble.grant(player) -- Cantin 17/12 : ×2 des gains hors ligne
	elseif sale.revenge ~= nil then
		return (MonetizationService.Revenge.grant :: any)(player, data, sale.revenge) -- L-1002 : copie d'un objet volé
	elseif sale.context ~= nil then
		return MonetizationService.ContextOffers.grant(player, sale.context) -- L-817, L-905 : offre selon l'endroit
	elseif sale.levelTier ~= nil then
		return MonetizationService.LevelSkip.grant(player, sale) -- L-467 partie 1 : +1 LEVEL du tapis
	elseif sale.ad then
		return MonetizationService.AdReward.grant(player) -- 15/12 (L-911) : récompense de la pub du tapis
	elseif sale.item ~= nil then
		return ITEM_ROBUX.grant(player, sale.item) -- L-440 : arme ou trail acheté en Robux
	elseif sale.bubble ~= nil then
		return MonetizationService.PaidBubbles.grant(player, data, sale.bubble) -- 12/12 : bulle payante du tapis
	elseif key == "StarterPack" then
		return grantStarterPack(player, data)
	elseif key == "OpenNow" then
		return grantOpenNow(player, data, sale.tier :: Tier)
	elseif key == "Crate" then
		return grantCrate(player, data, sale.pack :: CratePack)
	elseif key == PERSONAL_LUCK_KEY then
		return grantPersonalLuck(player, data)
	elseif sale.product.Luck ~= nil then
		return grantServerLuck(player, sale.product)
	elseif sale.product.SpeedMinutes ~= nil then
		return MonetizationService.SpeedPacks.grant(player, sale.product) -- L-807 : pack de Speed
	elseif key == MonetizationService.SleepGuards.Key then
		return MonetizationService.SleepGuards.grant(player, sale.product) -- 13/12 : Sleeping Guards
	elseif key == MonetizationService.Invisible.Key then
		return MonetizationService.Invisible.grant(player) -- L-832 : Invisible
	elseif sale.product.X2 ~= nil then
		return MonetizationService.X2.grant(player, data, sale.product) -- 14/12 (L-886) : ×2 Cash, ×2 Speed
	elseif sale.product.LockMinutes ~= nil then
		return MonetizationService.Lock10.grant(player, sale.product) -- 14/12 (L-901) : Lock 10 min
	elseif sale.product.ShieldSeconds ~= nil then
		return MonetizationService.BaseShield.grant(player, sale.product) -- L-981 : bouclier de base
	elseif sale.product.Server ~= nil then
		return MonetizationService.ServerBoost.grant(player, sale.product) -- L-950 : Server Cash, Server Speed
	end
	return grantCashPack(player, sale.product, sale.gift == nil)
end

-- Garde au plus Receipts.History achats dans Purchases : les plus anciens partent (jamais `keep`).
local function prune(purchases: { [string]: any }, keep: string)
	type Entry = { id: string, at: number }
	local list: { Entry } = {}
	for id, at in purchases do
		if id ~= keep then
			table.insert(list, { id = id, at = finite(at) })
		end
	end
	local excess = #list + 1 - Monetization.Receipts.History
	if excess <= 0 then
		return
	end
	table.sort(list, function(a: Entry, b: Entry): boolean
		if a.at ~= b.at then
			return a.at < b.at
		end
		return a.id < b.id
	end)
	for index = 1, math.min(excess, #list) do
		purchases[list[index].id] = nil
	end
end

-- 29/11 (don raté) : dons à refaire du profil (PendingGrants), créés vides s'ils manquent ou sont abîmés.
local function pendingOf(data: Data): { [string]: PendingGrant }
	local profile: any = data
	if type(profile.PendingGrants) ~= "table" then
		profile.PendingGrants = {}
	end
	return profile.PendingGrants
end

-- 29/11 : télémétrie d'un don à refaire (jamais d'erreur : le don n'en dépend pas).
local function logPending(player: Player, key: string, stage: string, tries: number)
	local ok, err = pcall(TelemetryService.LogEvent, player, "PurchasePending", { `Product - {key}`, `Stage - {stage}` }, tries)
	if not ok then
		warn(`[MonetizationService] télémétrie PurchasePending : {err}`)
	end
end

-- Objets payants au hasard (01/12, L-583 ; Cantin : « vérifie ArePaidRandomItemsRestricted côté serveur avant de
-- proposer l'achat concerné et avant de consommer un tour ou un ticket payant ») ---------------------------------------
-- Règle Roblox (create.roblox.com/docs/production/monetization/paid-random-items) : PolicyService
-- :GetPolicyInfoForPlayerAsync(player).ArePaidRandomItemsRestricted, lu ici par le serveur. Réponse claire gardée pour
-- la session (« allowed » ou « restricted ») et publiée dans l'attribut du Player PaidRandomItems, que le client lit
-- avant de proposer un achat (RobuxShopController : cartes de chance) ; erreur ou réponse inattendue : « unavailable »,
-- rien de gardé ni publié, relu au prochain besoin (et POLICY_RETRIES fois au départ du joueur).
-- Concernés (isPaidRandom) : les lots de la caisse exclusive, la dose Luck3 et les tranches de Server Luck (l'achat du
-- boost par ce joueur) ; les tours de roue achetés (WheelService, au moment de les jouer). Un reçu concerné tout neuf
-- n'est donné qu'avec « allowed » : « restricted » ou « unavailable » répondent NotProcessedYet (rien donné, rien noté,
-- Roblox rappelle le reçu plus tard : nouvel essai). Un reçu déjà noté (Purchases ou PendingGrants) n'est jamais bloqué.
-- Deux cas distincts dans le suivi (sortie, télémétrie PurchaseHeld, profil) :
--   règle temporairement illisible (« unavailable ») : avertissement « règle illisible », Stage PolicyUnreadable,
--     message d'attente ; rien dans le profil (Roblox rappelle le reçu, il passera quand la règle sera lue) ;
--   reçu payé, restriction confirmée (« restricted ») : avertissement « RESTRICTION CONFIRMÉE » avec le PurchaseId et le
--     code d'aide, Stage Restricted, message au joueur avec le code, et une trace dans le profil : HeldReceipts[PurchaseId]
--     = { ProductId, Key, Code, First, Last, Seen } (au plus HELD_MAX, les plus anciennes partent). La trace part quand le
--     reçu est enfin donné (restriction levée). Procédure de prise en charge : passation, risque 12.
-- Server Luck achetée par un autre joueur (Cantin, 01/12) : un compte restreint ou dont la règle est encore inconnue garde
-- les chances gratuites (OpenLuck.ServerLuckFor, lu au tirage et à l'affichage).
local POLICY_ATTRIBUTE = "PaidRandomItems"
local POLICY_RETRIES = 3 -- V0 proposé (01/12) : relectures au départ du joueur après une erreur
local POLICY_RETRY_SECONDS = 20 -- V0 proposé (01/12)
local policies: { [Player]: string } = {}

local function paidRandomPolicy(player: Player): string
	local known = policies[player]
	if known ~= nil then
		return known
	end
	local ok, info = pcall(function(): any
		return (game:GetService("PolicyService") :: any):GetPolicyInfoForPlayerAsync(player)
	end)
	if ok and type(info) == "table" and type(info.ArePaidRandomItemsRestricted) == "boolean" then
		local verdict = if info.ArePaidRandomItemsRestricted then "restricted" else "allowed"
		if player.Parent == Players then
			policies[player] = verdict
			player:SetAttribute(POLICY_ATTRIBUTE, verdict)
		end
		return verdict
	end
	log(`{player.Name} : PolicyService pas lu ({if ok then "réponse inattendue" else tostring(info)}) : objets payants au hasard en attente`)
	return "unavailable"
end

-- Lecture au départ du joueur, pour que le client sache tout de suite s'il peut proposer ces achats. Yield.
local function primePolicy(player: Player)
	for attempt = 0, POLICY_RETRIES do
		if attempt > 0 then
			task.wait(POLICY_RETRY_SECONDS)
		end
		if player.Parent ~= Players or policies[player] ~= nil then
			return
		end
		if paidRandomPolicy(player) ~= "unavailable" then
			return
		end
	end
end

local HELD_MAX = 20 -- V0 proposé (01/12) : traces HeldReceipts gardées au plus par profil

-- Code d'aide d'un reçu : ses 8 derniers caractères alphanumériques, en majuscules (le PurchaseId entier reste la clé).
local function heldCode(purchaseId: string): string
	local stripped = string.gsub(purchaseId, "[^%w]", "")
	local clean = string.upper(stripped)
	return if #clean > 8 then string.sub(clean, -8) else clean
end

-- HeldReceipts du profil, créé vide s'il manque ou est abîmé.
local function heldOf(data: Data): { [string]: any }
	local profile: any = data
	if type(profile.HeldReceipts) ~= "table" then
		profile.HeldReceipts = {}
	end
	return profile.HeldReceipts
end

-- Télémétrie d'un reçu gardé en attente (jamais d'erreur).
local function logHeld(player: Player, key: string, stage: string, seen: number)
	local ok, err = pcall(TelemetryService.LogEvent, player, "PurchaseHeld", { `Product - {key}`, `Stage - {stage}` }, seen)
	if not ok then
		warn(`[MonetizationService] télémétrie PurchaseHeld : {err}`)
	end
end

-- Reçu payé, restriction confirmée : trace dans le profil (sans yield), puis sortie, télémétrie et message.
local function holdRestricted(player: Player, data: Data, sale: Sale, productId: number, purchaseId: string)
	local held = heldOf(data)
	local now = os.time()
	local entry = held[purchaseId]
	if type(entry) ~= "table" then
		entry = { ProductId = productId, Key = sale.product.Key, Code = heldCode(purchaseId), First = now, Last = now, Seen = 0 }
		held[purchaseId] = entry
	end
	entry.Seen = finite(entry.Seen) + 1
	entry.Last = now
	type HeldAt = { id: string, at: number }
	local list: { HeldAt } = {}
	for id, other in held do
		table.insert(list, { id = id, at = if type(other) == "table" then finite(other.Last) else 0 })
	end
	if #list > HELD_MAX then
		table.sort(list, function(a: HeldAt, b: HeldAt): boolean
			if a.at ~= b.at then
				return a.at < b.at
			end
			return a.id < b.id
		end)
		for index = 1, #list - HELD_MAX do
			if list[index].id ~= purchaseId then
				held[list[index].id] = nil
			end
		end
	end
	warn(`[MonetizationService] {player.Name} ({player.UserId}) : reçu {purchaseId} ({sale.product.Key}) PAYÉ, RESTRICTION CONFIRMÉE (objets payants au hasard) : rien donné, NotProcessedYet ; trace HeldReceipts, code d'aide {entry.Code}, vu {entry.Seen} fois`)
	logHeld(player, sale.product.Key, "Restricted", entry.Seen)
	if player.Parent == Players then
		notify(player, string.format(MESSAGES.PaidRandomHeld, entry.Code))
	end
end

local function isPaidRandom(sale: Sale): boolean
	local key = sale.product.Key
	return key == "Crate" or key == PERSONAL_LUCK_KEY or sale.product.Luck ~= nil
end

-- Un achat de `sale` (produit `productId`) par `player` (profil chargé), identifié par `purchaseId` : idempotent (voir
-- l'en-tête). Yield (attente de la sauvegarde ; 01/12 : lecture de la règle des objets payants au hasard).
-- 11/12 (Features.PromiseFixes) : `spent` = CurrencySpent du reçu (RobuxDelivered ; nil : prix de Config/Monetization).
local function processSale(player: Player, data: Data, sale: Sale, productId: number, purchaseId: string, spent: number?): Enum.ProductPurchaseDecision
	local purchases = (data :: any).Purchases
	if type(purchases) ~= "table" then
		warn(`[MonetizationService] {player.Name} : Purchases illisible dans le profil, reçu {purchaseId} pas traité`)
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	local key = sale.product.Key
	local pending = pendingOf(data)
	local real = not MonetizationService.TestBuy.is(purchaseId) -- 26/12 : achat d'essai (TestBuy) : rien de noté, aucune vente comptée
	-- 01/12 (L-583) : objet payant au hasard tout neuf : la règle du compte d'abord (yield possible, avant le don d'un
	-- seul tenant ; le reçu est relu ensuite).
	if real and isPaidRandom(sale) and purchases[purchaseId] == nil and pending[purchaseId] == nil then
		local verdict = paidRandomPolicy(player)
		if verdict == "restricted" then
			holdRestricted(player, data, sale, productId, purchaseId)
			return Enum.ProductPurchaseDecision.NotProcessedYet
		elseif verdict ~= "allowed" then
			warn(`[MonetizationService] {player.Name} ({player.UserId}) : reçu {purchaseId} ({key}) en attente, règle illisible (temporaire) : rien donné, NotProcessedYet, rappelé plus tard`)
			logHeld(player, key, "PolicyUnreadable", 1)
			if player.Parent == Players then
				notify(player, MESSAGES.PaidRandomRetry)
			end
			return Enum.ProductPurchaseDecision.NotProcessedYet
		end
		if player.Parent ~= Players then
			return Enum.ProductPurchaseDecision.NotProcessedYet
		end
		local held = (data :: any).HeldReceipts
		if type(held) == "table" and held[purchaseId] ~= nil then
			log(`{player.Name} : reçu {purchaseId} ({key}) gardé pour restriction, maintenant permis : trace HeldReceipts retirée, don`)
			held[purchaseId] = nil
		end
	end
	if purchases[purchaseId] == nil and pending[purchaseId] == nil then
		-- L-467 partie 1 : reçu tout neuf d'un palier « +1 LEVEL » trop bas pour le tapis (LevelSkip.refuse).
		local problem = cannotGrant(player, data, sale)
			or (if sale.levelTier ~= nil then MonetizationService.LevelSkip.refuse(player, sale) else nil)
		local promise = MonetizationService.Promise
		local promiseOn = promise ~= nil and promise.On()
		if problem and promiseOn and real then
			-- 11/12 (Features.PromiseFixes) : même règle d'argent (rien donné, rien noté, reçu laissé à Roblox : jamais deux
			-- fois, jamais un paiement accepté sans rien), mais le joueur est prévenu et l'événement PurchaseHeld part.
			warn(`[MonetizationService] {key} pas donné ({problem}) : reçu laissé à Roblox (NotProcessedYet), joueur prévenu`)
			promise.Event(TelemetryService, player, "PurchaseHeld", { `Product - {key}`, "Stage - CannotGrant" }, 1)
			if player.Parent == Players then
				local owned = sale.item ~= nil and ITEM_ROBUX.owns(player, sale.item) == true
				local text = if owned then promise.Messages.PurchaseOwned else promise.Messages.PurchaseOnHold
				notify(player, string.format(text, sale.product.DisplayName))
			end
			return Enum.ProductPurchaseDecision.NotProcessedYet
		elseif problem then
			warn(`[MonetizationService] {player.Name} : {key} pas donné ({problem}), reçu {purchaseId} laissé pour plus tard`)
			return Enum.ProductPurchaseDecision.NotProcessedYet
		end
		-- D'un seul tenant, sans yield : le don (ou le don à refaire) et le PurchaseId sont sauvegardés ensemble.
		local ok, detail = pcall(grant, player, data, sale)
		if real then
			purchases[purchaseId] = os.time()
			prune(purchases, purchaseId)
		end
		if ok then
			log(`{player.Name} : {key} donné, reçu {purchaseId} : {detail}`)
			if real then
				MonetizationService.WeeklyRobux(player, sale) -- L-975 : une fois par PurchaseId (noté ci-dessus, même exécution)
			end
			MonetizationService.Card.sold(player, sale) -- L-1050 point 6 : l'écran de l'achat
			if promiseOn and not sale.ad and real then
				-- 11/12 (Features.PromiseFixes) : livraison réussie, une fois par reçu (un reçu rappelé est « déjà donné »).
				-- 15/12 (L-911) : pas pour la récompense d'une pub (aucune vente : pas de RobuxDelivered à 0 R$).
				local price = if type(spent) == "number" then spent else promise.Price(sale)
				promise.Event(TelemetryService, player, "RobuxDelivered", { `Product - {key}`, `Price - {price}` }, price)
			end
		elseif not real then
			warn(`[MonetizationService] achat d'essai : don de {key} en erreur ({detail}) : rien n'a été payé, pas refait`)
		elseif promiseOn then
			-- 29/11 : le joueur a payé : la dette reste dans le profil (Roblox ne rappellera plus le reçu accepté).
			-- 11/12 (Features.PromiseFixes) : avertissement sans nom de joueur ni reçu (une ligne par défaut).
			pending[purchaseId] = { ProductId = productId, Key = key, At = os.time(), Tries = 1 }
			warn(`[MonetizationService] don de {key} en erreur ({detail}) : reçu noté, don à refaire gardé dans PendingGrants (essai 1/{Monetization.Receipts.PendingMaxTries})`)
			notify(player, MESSAGES.PurchasePending)
			logPending(player, key, "Failed", 1)
		else
			-- 29/11 : le joueur a payé : la dette reste dans le profil (Roblox ne rappellera plus le reçu accepté).
			pending[purchaseId] = { ProductId = productId, Key = key, At = os.time(), Tries = 1 }
			warn(`[MonetizationService] {player.Name} : don de {key} en erreur ({detail}) ; reçu {purchaseId} noté, don à refaire gardé dans PendingGrants (essai 1/{Monetization.Receipts.PendingMaxTries})`)
			notify(player, MESSAGES.PurchasePending)
			logPending(player, key, "Failed", 1)
		end
		if not real then
			return if ok then Enum.ProductPurchaseDecision.PurchaseGranted else Enum.ProductPurchaseDecision.NotProcessedYet
		end
	elseif pending[purchaseId] ~= nil then
		log(`{player.Name} : reçu {purchaseId} ({key}) déjà noté, don à refaire en attente (PendingGrants), rien de plus`)
	else
		log(`{player.Name} : reçu {purchaseId} ({key}) déjà donné, rien de plus`)
	end
	local saved = DataService.SaveAsync(player, function(last: any): boolean
		local list = last.Purchases
		return type(list) == "table" and list[purchaseId] ~= nil
	end)
	if saved then
		return Enum.ProductPurchaseDecision.PurchaseGranted
	end
	log(`{player.Name} : reçu {purchaseId} pas encore sauvegardé (profil fermé) : NotProcessedYet, rappelé au retour`)
	return Enum.ProductPurchaseDecision.NotProcessedYet
end

local function handleReceipt(receipt: { [string]: any }): Enum.ProductPurchaseDecision
	if Monetization.PurchasesDisabled then
		-- a500 (26/11, Cantin) : jeu TEST, achats coupés (Config/ProductIds.PurchasesDisabled, tous les Ids à 0) : aucun reçu
		-- accordé ; refusé proprement (NotProcessedYet : Roblox le garde, rien n'est livré ni perdu).
		warn(`[MonetizationService] reçu {tostring(receipt.PurchaseId)} : jeu TEST, achats coupés : pas traité (NotProcessedYet)`)
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	local productId, purchaseId, userId = receipt.ProductId, receipt.PurchaseId, receipt.PlayerId
	if type(productId) ~= "number" or type(purchaseId) ~= "string" or purchaseId == "" or type(userId) ~= "number" then
		warn(`[MonetizationService] reçu mal formé (ProductId {tostring(productId)}, PurchaseId {tostring(purchaseId)})`)
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	local sale = salesById[productId]
	if sale == nil then
		if not enabled then
			-- a485 : boutique coupée sur ce serveur (seuls les lots de la caisse allumée y sont vendus) : le reçu est gardé
			-- par Roblox et livré plus tard, sur un serveur où la boutique est allumée.
			warn(`[MonetizationService] reçu {purchaseId} : produit {productId}, boutique coupée sur ce serveur (Features.RobuxShop = false) : gardé pour plus tard (NotProcessedYet)`)
			return Enum.ProductPurchaseDecision.NotProcessedYet
		end
		warn(`[MonetizationService] reçu {purchaseId} : produit {productId} absent de Config/Monetization, pas traité`)
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	if not MonetizationService.BaseShield.deliverable(sale.product) then
		warn(`[MonetizationService] reçu {purchaseId} : {sale.product.Key} pas encore codé, pas traité`)
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	local player = Players:GetPlayerByUserId(userId)
	if player == nil then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	local data = DataService.WaitFor(player, Monetization.Receipts.ProfileWait)
	if data == nil or player.Parent ~= Players then
		log(`{player.Name} : reçu {purchaseId} ({sale.product.Key}) : profil pas chargé, NotProcessedYet`)
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	local spent = receipt.CurrencySpent -- 11/12 (Features.PromiseFixes) : RobuxDelivered
	local gift = sale.gift
	if gift ~= nil then
		-- Cantin 18/12 (cadeaux) : le don va à un autre joueur, par GiftService (voir « Cadeaux »).
		local handler = MonetizationService.Gift.receipt
		if handler == nil then
			warn(`[MonetizationService] reçu {purchaseId} : cadeau {sale.product.Key} sans GiftService : pas traité (NotProcessedYet)`)
			return Enum.ProductPurchaseDecision.NotProcessedYet
		end
		return handler(player, gift, productId, purchaseId, if type(spent) == "number" then spent else nil)
	end
	return processSale(player, data, sale, productId, purchaseId, if type(spent) == "number" then spent else nil)
end

-- 29/11 (don raté) : redonne les dons à refaire du profil de `player` (voir l'en-tête), chacun une seule fois avec
-- succès : le don et le retrait de son entrée dans la même exécution, sans yield. `onLoad` : 1er passage après le
-- chargement du profil (avertit aussi des entrées au plafond). Sans yield.
local function retryPending(player: Player, onLoad: boolean)
	local data = DataService.Get(player)
	if data == nil or player.Parent ~= Players then
		return
	end
	local pending = (data :: any).PendingGrants
	if type(pending) ~= "table" or next(pending) == nil then
		return
	end
	local maxTries = Monetization.Receipts.PendingMaxTries
	local delivered = 0
	for purchaseId, entry in pending :: { [string]: any } do
		if type(entry) ~= "table" then
			if onLoad then
				warn(`[MonetizationService] {player.Name} : don à refaire {purchaseId} illisible ({tostring(entry)}), gardé : à compenser à la main`)
			end
			continue
		end
		local tries = finite(entry.Tries)
		local key = tostring(entry.Key)
		if tries >= maxTries then
			if onLoad then
				warn(`[MonetizationService] {player.Name} : don de {key} (reçu {purchaseId}) toujours en erreur après {tries} essais, gardé dans PendingGrants : à compenser à la main`)
			end
			continue
		end
		local sale = if type(entry.ProductId) == "number" then salesById[entry.ProductId] else nil
		if sale == nil or not MonetizationService.BaseShield.deliverable(sale.product) then
			log(`{player.Name} : don à refaire {key} (reçu {purchaseId}) : produit pas vendu sur ce serveur, gardé pour plus tard`)
			continue
		end
		local problem = cannotGrant(player, data, sale)
		if problem then
			log(`{player.Name} : don à refaire {key} (reçu {purchaseId}) : pas possible maintenant ({problem}), gardé pour plus tard`)
			continue
		end
		local ok, detail = pcall(grant, player, data, sale)
		if ok then
			pending[purchaseId] = nil
			delivered += 1
			print(`[MonetizationService] {player.Name} : don à refaire de {key} (reçu {purchaseId}) donné au {tries + 1}e essai : {detail}`)
			logPending(player, key, "Delivered", tries)
			MonetizationService.WeeklyRobux(player, sale) -- L-975 : don refait, entrée retirée ci-dessus (une seule fois)
			MonetizationService.Card.sold(player, sale) -- L-1050 point 6
			local promise = MonetizationService.Promise
			if promise ~= nil and promise.On() and not sale.ad then
				-- 11/12 (Features.PromiseFixes) : livraison réussie (entrée retirée ci-dessus : une seule fois).
				-- 15/12 (L-911) : pas pour la récompense d'une pub (aucune vente).
				local price = promise.Price(sale)
				promise.Event(TelemetryService, player, "RobuxDelivered", { `Product - {key}`, `Price - {price}` }, price)
			end
		else
			tries += 1
			entry.Tries = tries
			if tries >= maxTries then
				warn(`[MonetizationService] {player.Name} : don de {key} (reçu {purchaseId}) en erreur ({detail}), plafond de {maxTries} essais atteint : gardé dans PendingGrants, à compenser à la main`)
				logPending(player, key, "Capped", tries)
			else
				warn(`[MonetizationService] {player.Name} : don à refaire de {key} (reçu {purchaseId}) encore en erreur ({detail}), essai {tries}/{maxTries}`)
			end
		end
	end
	if delivered > 0 then
		DataService.Save(player)
	end
end

local function processReceipt(receipt: { [string]: any }): Enum.ProductPurchaseDecision
	local ok, decision = pcall(handleReceipt, receipt)
	if ok then
		return decision
	end
	warn(`[MonetizationService] ProcessReceipt : {decision}`)
	return Enum.ProductPurchaseDecision.NotProcessedYet
end

------------------------------------------------------------------------------
-- Événements
------------------------------------------------------------------------------

-- Effets à l'achat d'un gamepass pendant la session.
local function onPassAcquired(player: Player, pass: Pass)
	notify(player, string.format(MESSAGES.PassUnlocked, pass.DisplayName))
	-- L-804 (Features.VIPPass) : titre VIP mis tout de suite à l'achat s'il ne montre aucun titre (son choix est gardé sinon).
	local titles = if pass.Key == "VIP" and Monetization.VIP.Live then MonetizationService.VIP.service("PlayerTitleService") else nil
	if titles and type(titles.Equip) == "function" and player:GetAttribute("PlayerTitle") == nil then
		local ok, err = pcall(titles.Equip, player, Monetization.VIP.TitleId)
		if not ok then
			warn(`[MonetizationService] titre VIP de {player.Name} : {err}`)
		end
	end
	-- 14/12 (L-901, Features.LongLockFactor et LockOffersL901, lus à l'achat) : FastOpen est Long Lock (verrou ×2,
	-- SkillTreeService) : plus d'antivol raccourci, ni ici ni dans GetAntiTheftDelay (effet remplacé, pas cumulé). Un seul des
	-- deux allumé : Quick Lock, comme avant (la carte dit alors « Quick Lock »).
	if pass.Key == "FastOpen" and not MonetizationService.Audit.longLock() then
		local factor = passValue("FastOpen", "DelayFactor", 1)
		local now = serverNow()
		local count = 0
		for bench, readyAt in UnboxService.GetWaiting(player) do
			local remaining = readyAt - now
			if remaining > 0 and UnboxService.SkipWait(player, bench, remaining * (1 - factor)) ~= nil then
				count += 1
			end
		end
		if count > 0 then
			notify(player, MESSAGES.FastOpen)
		end
	end
end

local function acquirePass(player: Player, pass: Pass, why: string)
	local state = states[player]
	if state == nil then
		return
	end
	local had = hasPass(player, pass.Key)
	state.bought[pass.Key] = true
	MonetizationService.Trials.clear(state, pass.Key) -- 22/12 : acheté, ce n'est plus un essai
	setOwned(player, pass, true, why)
	if not had then
		onPassAcquired(player, pass)
	end
end

-- 26/12 : un gamepass acheté pour essayer dans Studio : tous ses effets, pour la séance seulement (rien dans le profil ni au classement).
function MonetizationService.TestBuy.pass(player: Player, pass: Pass)
	local state = states[player]
	if state == nil or (hasPass(player, pass.Key) and not MonetizationService.Trials.on(state, pass.Key)) then
		return -- déjà à lui
	end
	local tested = state.tested or {}
	tested[pass.Key] = true
	state.tested = tested
	acquirePass(player, pass, "achat d'essai dans Studio")
	MonetizationService.Card.send(player, pass.Key, 0) -- L-1050 point 6
end

-- 26/12 : remote TestPurchase : le client demande, comme en ouvrant une fenêtre de Roblox. Ce que le serveur propose lui-même (+4
-- Displays, offres de serveur, +1 LEVEL) repasse par son invite normale, avec tous ses refus ; une offre retirée ou pas en vente, et une
-- bulle payante (proposée par BubbleService seulement), ne se donnent pas. Yield.
function MonetizationService.TestBuy.ask(player: Player, id: any, isPass: any)
	local self = MonetizationService.TestBuy
	if not self.on() then
		return
	end
	local sale = if isPass == true or type(id) ~= "number" then nil else salesById[id]
	if sale == nil then
		local pass = if isPass == true then passesById[id] else nil
		if pass ~= nil and pass.Key == "ExtraStands" and Monetization.ExtraStands.Gate then
			onPromptExtraStands(player)
			return
		end
	elseif sale.product.Luck ~= nil or sale.product.Server ~= nil then
		onPromptServerLuck(player, sale.product.Key)
		return
	elseif sale.levelTier ~= nil then
		MonetizationService.LevelSkip.prompt(player)
		return
	else
		local tiers: any = sale.product.Tiers
		local retired = sale.tier ~= nil and (tiers == nil or table.find(tiers, sale.tier) == nil)
		if retired or sale.bubble ~= nil or not sale.product.Ready or Monetization.OfferHidden(sale.product.Key) then
			log(`{player.Name} : achat d'essai de {sale.product.Key} refusé : pas proposé maintenant`)
			return
		end
	end
	self.run(player, id, isPass)
end

-- 26/12 : livre un achat d'essai (TestBuy.prompt, TestBuy.ask).
-- Cadeau, offre selon l'endroit, pub : refusés, leur service doit d'abord avoir proposé l'achat ; copie d'un objet volé : seulement
-- quand RevengeService la propose (`proposed`, TestBuy.prompt). Yield.
function MonetizationService.TestBuy.run(player: Player, id: any, isPass: any, proposed: boolean?)
	local self = MonetizationService.TestBuy
	if not self.on() or type(id) ~= "number" or player.Parent ~= Players then
		return
	end
	local pass = if isPass == true then passesById[id] else nil
	local sale = if isPass == true then nil else salesById[id]
	if pass == nil and (sale == nil or sale.gift ~= nil or (sale.revenge ~= nil and proposed ~= true) or sale.context ~= nil or sale.ad) then
		warn(`[MonetizationService] achat d'essai : {if isPass == true then "gamepass" else "produit"} {id} pas en vente ici, rien donné`)
		return
	end
	-- Avant le reçu : un compte restreint ne laisse aucune trace d'un achat payé et bloqué (HeldReceipts).
	if (pass ~= nil and Monetization.IsLuckPass(pass.Key)) or (sale ~= nil and isPaidRandom(sale)) then
		local verdict = MonetizationService.PaidRandomPolicy(player)
		if verdict ~= "allowed" or player.Parent ~= Players then
			log(`{player.Name} : achat d'essai refusé (objets payants au hasard : {verdict})`)
			return
		end
	end
	if pass ~= nil then
		if pass.Ready then
			self.pass(player, pass)
		end
		return
	end
	self.count += 1
	local purchaseId = `{self.Prefix}{HttpService:GenerateGUID(false)}-{self.count}`
	local decision = processReceipt({ PlayerId = player.UserId, ProductId = id, PurchaseId = purchaseId, CurrencySpent = 0 })
	if decision ~= Enum.ProductPurchaseDecision.PurchaseGranted then
		MonetizationService.LevelSkip.finished(player.UserId, id, false) -- +1 LEVEL pas livré : son bouton redevient libre tout de suite
	end
	print(`[MonetizationService] achat d'essai (Studio, aucun Robux) : {(sale :: Sale).product.Key} pour {player.Name} : {decision.Name}`)
end

-- 22/12 : fin de la fenêtre de Roblox sans achat prouvé (essai, panne ou réponse vide) : l'effet tout de suite ; gardé seulement
-- comme un doute (C43), jamais un essai certain.
function MonetizationService.Trials.start(player: Player, pass: Pass, trial: boolean)
	local state = states[player]
	if state == nil or state.bought[pass.Key] then
		return
	end
	local had = hasPass(player, pass.Key)
	if had and not MonetizationService.Trials.on(state, pass.Key) and not MonetizationService.Trials.noted(player, pass.Key) then
		return -- déjà à lui (acheté, offert par un joueur ou par le studio) : rien à donner ni à compter
	end
	-- Un doute né à l'arrivée (count = false) le reste : Roblox le disait déjà à lui, un signal de fin d'achat ne le fait pas recompter.
	local entry = MonetizationService.Trials.entry(state, pass.Key)
	if entry ~= nil and not trial then
		entry.kind = "Unsure" -- C43 : fin d'achat pendant un essai certain : peut-être un achat, un doute jusqu'à la réponse de Roblox
	end
	MonetizationService.Trials.note(state, pass.Key, trial, entry == nil or entry.count)
	setOwned(player, pass, true, if trial then "essai gratuit" else "pas encore confirmé acheté par Roblox")
	if not had then
		onPassAcquired(player, pass)
	end
end

-- Achat prouvé (« Owned ») : possédé, et compté une fois au classement s'il date de cette séance.
function MonetizationService.Trials.bought(player: Player, pass: Pass, why: string)
	local entry = MonetizationService.Trials.entry(states[player], pass.Key)
	local counted = if entry ~= nil then entry.count else not hasPass(player, pass.Key) or MonetizationService.Trials.noted(player, pass.Key) -- L-975 : un gamepass déjà possédé n'est jamais recompté
	acquirePass(player, pass, why)
	if counted then
		MonetizationService.WeeklyRobux(player, pass)
	end
end

-- 22/12 : relit ce qui n'est pas prouvé acheté (Trials.Recheck). Réglé entre-temps (achat) : pas repris. Yield.
function MonetizationService.Trials.recheck(player: Player)
	local state = states[player]
	local busy = if state then state.trialBusy else nil
	if state == nil or state.trial == nil or (busy ~= nil and os.clock() - busy < MonetizationService.Trials.BusyMax) or not MonetizationService.Audit.on("PassTrials") then
		return
	end
	local started = os.clock()
	state.trialBusy = started
	local ok, err = pcall(function(): any
		MonetizationService.Trials.recheckAll(player, state)
		return nil
	end)
	if state.trialBusy == started then
		state.trialBusy = nil
	end
	if not ok then
		warn(`[MonetizationService] {player.Name} : relecture des essais arrêtée : {err}`)
	end
end
function MonetizationService.Trials.recheckAll(player: Player, state: State)
	local keys: { string } = {}
	for key in state.trial :: { [string]: TrialEntry } do
		table.insert(keys, key)
	end
	for _, key in keys do
		local pass = Monetization.PassByKey[key]
		local kind = MonetizationService.Trials.read(player, pass)
		local before = MonetizationService.Trials.entry(state, key)
		local gone = kind == "None"
		if gone and before ~= nil and before.kind == "Unsure" then -- doute : peut-être un acheteur, les deux lectures doivent le dire
			local ok, owns = pcall(function(): boolean
				return MarketplaceService:UserOwnsGamePassAsync(player.UserId, pass.Id)
			end)
			gone = ok and owns == false
		end
		local entry = MonetizationService.Trials.entry(state, key)
		if states[player] ~= state or entry == nil then
			continue
		end
		if kind == "Owned" then
			MonetizationService.Trials.bought(player, pass, "acheté, confirmé par Roblox")
		elseif kind == "Trial" then
			MonetizationService.Trials.note(state, key, true, true)
			MonetizationService.Trials.cache(player, state, key)
			publishPass(player, key)
		elseif not gone then
			entry.nones = 0
		elseif entry.nones == 0 then
			entry.nones = 1
			state.trialAt = math.min(state.trialAt or math.huge, os.clock() + MonetizationService.Trials.Confirm)
		else
			MonetizationService.Trials.clear(state, key)
			if state.bought[key] then
				writeCache(player, key, false) -- C43 : offert pendant le doute : setOwned ne retire plus rien, la note part ici
			end
			setOwned(player, pass, false, "essai gratuit fini")
		end
	end
end

-- Pour FunnelService : la fin d'achat de ce gamepass est-elle un achat prouvé ? (un essai commencé n'en est pas un) Yield.
function MonetizationService.Trials.isBought(player: Player, passId: number): boolean
	local pass = passesById[passId]
	return pass == nil or MonetizationService.Trials.read(player, pass) == "Owned"
end

-- Cadeaux (Cantin 18/12, Features.RobuxGift ; GiftService) -------------------------------------------------------------------
-- Ce que GiftService demande pour le DESTINATAIRE d'un cadeau payé par un autre joueur. Rien ici ne note de PurchaseId ni
-- ne lit de reçu : l'idempotence (une seule fois par PurchaseId) est tenue par GiftService. Tout est sans yield.

-- Garde au plus Receipts.History achats dans Purchases de l'acheteur d'un cadeau, comme après un achat ordinaire.
function MonetizationService.Gift.prunePurchases(purchases: { [string]: any }, keep: string)
	prune(purchases, keep)
end

-- Le destinataire a-t-il déjà ce gamepass (acheté, offert ou vu possédé), ou un palier plus haut qui le rend inutile ?
function MonetizationService.Gift.covered(player: Player, key: string): boolean
	return MonetizationService.Gift.coveredBy(player, key) ~= nil
end

-- La clé du gamepass que le destinataire possède et qui rend `key` inutile (lui-même ou un palier plus haut), ou nil.
function MonetizationService.Gift.coveredBy(player: Player, key: string): string?
	return Monetization.GiftCoveredBy(key, function(other: string): boolean
		return hasPass(player, other) and not MonetizationService.Trials.only(player, other) -- 22/12 : un essai n'empêche pas un cadeau
	end)
end

-- Raison de ne pas donner maintenant l'offre `offer` à `player` (profil `data`), ou nil. Gamepass : profil sans Monetization ou
-- joueur pas encore suivi ; produit : la même que pour un reçu du produit normal (cannotGrant).
function MonetizationService.Gift.problem(player: Player, data: Data, offer: Monetization.GiftOffer): string?
	if offer.Kind == "Pass" then
		if Monetization.PassByKey[offer.Key] == nil then
			return `gamepass {offer.Key} inconnu de Config/Monetization`
		end
		if monetizationOf(data) == nil or states[player] == nil then
			return "profil sans Monetization ou joueur pas encore suivi"
		end
		return nil
	end
	local product = Monetization.ProductByKey[offer.Key]
	if product == nil or not product.Ready then
		return `produit {offer.Key} inconnu ou pas codé`
	end
	return cannotGrant(player, data, { product = product })
end

-- Donne l'offre `offer` à `player` : le gamepass pour toujours (GiftedPasses de son profil, puis la même suite qu'un achat :
-- possession, attribut, effets à l'acquisition), ou le don du produit normal (grant). Renvoie le détail ; lève une erreur si
-- le don échoue (GiftService le garde et le refait). À n'appeler qu'après Gift.problem == nil.
function MonetizationService.Gift.grant(player: Player, data: Data, offer: Monetization.GiftOffer): string
	if offer.Kind == "Pass" then
		local pass = Monetization.PassByKey[offer.Key]
		local monetization = monetizationOf(data)
		local state = states[player]
		if pass == nil or monetization == nil or state == nil then
			error(`gamepass {offer.Key} : profil ou suivi absent`)
		end
		local raw = monetization :: any
		if type(raw.GiftedPasses) ~= "table" then
			raw.GiftedPasses = {}
		end
		local had = hasPass(player, pass.Key)
		raw.GiftedPasses[pass.Key] = true -- d'abord : le cadeau est acquis, même si un effet de l'acquisition lève une erreur
		state.bought[pass.Key] = true
		setOwned(player, pass, true, "offert par un joueur")
		if not had then
			MonetizationService.Audit.after(`effets du gamepass offert {pass.Key}`, onPassAcquired, player, pass)
		end
		return `gamepass {pass.Key} offert, gardé dans le profil`
	end
	local product = Monetization.ProductByKey[offer.Key]
	if product == nil then
		error(`produit {offer.Key} inconnu`)
	end
	return grant(player, data, { product = product, gift = offer }) -- L-999 : gift = reçu en cadeau (message, pas la carte d'achat)
end

-- a274 (audit a272, H1) : PromptGamePassPurchaseFinished peut être déclenché par un client tricheur sans payer.
-- Le pass n'est donné que si Roblox confirme la possession (UserOwnsGamePassAsync, PassCheck.Attempts essais
-- espacés de PassCheck.RetryDelay s) ; sans réponse vraie, rien n'est donné ni écrit dans le cache du profil (la
-- vérification de l'arrivée suivante le donnera s'il a vraiment été acheté). Yield.
local verifying: { [Player]: { [number]: boolean } } = {}

local function verifyPurchase(player: Player, pass: Pass)
	local mine = verifying[player]
	if mine == nil then
		mine = {}
		verifying[player] = mine
	end
	if mine[pass.Id] then
		return -- une vérification est déjà en cours pour ce pass
	end
	mine[pass.Id] = true
	local check = Monetization.PassCheck
	for attempt = 1, check.Attempts do
		local ok, owns = pcall(function(): boolean
			return MarketplaceService:UserOwnsGamePassAsync(player.UserId, pass.Id)
		end)
		if player.Parent ~= Players then
			break
		end
		if not (ok and owns == true) and (ok or attempt == check.Attempts) and MonetizationService.TestBuy.allowed() then
			-- 25/12 : fenêtre de Roblox dans Studio (gratuite) : le gamepass n'y est jamais dit possédé, la fin d'achat suffit. 26/12 :
			-- dans Studio seulement (un joueur du DEV publié pouvait déclencher ce signal sans payer).
			MonetizationService.TestBuy.pass(player, pass)
			break
		end
		-- 08/12 (Features.SilentFailFix) : « pas possédé » juste après l'achat (réponse de Roblox peut-être en retard) :
		-- nouvel essai, comme une erreur ; coupé : la réponse arrête la vérification, comme avant.
		local fix = MonetizationService.SilentFix
		local retryFalse = ok and owns ~= true and fix ~= nil and fix.On()
		if ok and not retryFalse then
			if owns == true then
				if MonetizationService.Audit.on("PassTrials") then -- 22/12 : l'effet d'abord, puis acheté ou en essai ?
					MonetizationService.Trials.start(player, pass, false)
				end
				local kind = MonetizationService.Trials.read(player, pass)
				if player.Parent ~= Players then
					break
				end
				if kind == "Owned" then
					MonetizationService.Trials.bought(player, pass, "acheté, confirmé par Roblox")
					MonetizationService.Card.send(player, pass.Key, 0) -- L-1050 point 6
				elseif kind == "Trial" then
					MonetizationService.Trials.start(player, pass, true)
				end
			else
				warn(`[MonetizationService] {player.Name} : fin d'achat du gamepass {pass.Key} sans possession confirmée par Roblox : rien donné`)
			end
			break
		end
		if attempt == check.Attempts then
			warn(if retryFalse
				then `[MonetizationService] {player.Name} : gamepass {pass.Key} toujours pas possédé après {attempt} essais : rien donné (donné à la prochaine arrivée s'il est possédé)`
				else `[MonetizationService] {player.Name} : Roblox ne répond pas pour le gamepass {pass.Key} acheté : donné à la prochaine arrivée s'il est possédé`)
		else
			task.wait(check.RetryDelay)
		end
	end
	mine[pass.Id] = nil
	if next(mine) == nil and verifying[player] == mine then
		verifying[player] = nil
	end
end

local function onGamePassPurchaseFinished(player: Player, passId: number, wasPurchased: boolean)
	local pass = passesById[passId]
	if not wasPurchased or pass == nil or states[player] == nil then
		return
	end
	task.spawn(verifyPurchase, player, pass)
end

local function onPlayerAdded(player: Player)
	if states[player] then
		return
	end
	states[player] = { known = {}, owned = {}, bought = {}, sessionStart = nil, boostUntil = nil, boostEndsAt = nil, starterEndsAt = nil, pendingAt = nil, pendingLoad = nil }
	if enabled or MonetizationService.Decisions.passKept then -- décision n° 13 : possession lue boutique coupée aussi
		task.spawn(checkPasses, player)
	end
	task.spawn(primePolicy, player) -- 01/12 (L-583) : règle des objets payants au hasard (attribut PaidRandomItems)
end

local function onProfileLoaded(player: Player)
	if states[player] == nil then
		onPlayerAdded(player)
	end
	local state = states[player]
	local data = DataService.Get(player)
	if state == nil or data == nil then
		return
	end
	state.sessionStart = os.time()
	-- 29/11 (don raté) : dons à refaire essayés PendingFirstDelay s après le chargement (boutique posée), puis toutes les
	-- PendingRetry s (pendingStep, plus bas).
	state.pendingAt = os.clock() + Monetization.Receipts.PendingFirstDelay
	state.pendingLoad = true
	-- Réponses de Roblox arrivées avant le profil : elles l'emportent sur le cache.
	for key in state.known do
		MonetizationService.Trials.cache(player, state, key)
	end
	if enabled or MonetizationService.Decisions.passKept then -- décision n° 13 : effets du client (HUD) boutique coupée aussi
		for _, pass in Monetization.Passes do
			publishPass(player, pass.Key)
		end
	end
	local boosts = boostsOf(data)
	local saved = if boosts then finite(boosts.Cash) else 0
	if saved > 0 then
		state.boostUntil = os.clock() + saved
		state.boostEndsAt = serverNow() + saved
		setAttribute(player, BOOST_ATTRIBUTE, state.boostEndsAt)
		startBoostLoop()
	end
	-- a489 : dose Luck3 encore en cours (heure serveur) : attributs remis ; finie ou modèle R2 coupé : rien.
	local luckEndsAt = if boosts then finite(boosts.PersonalLuckEndsAt) else 0
	if OpenLuck.V2 and luckEndsAt > serverNow() then
		publishPersonalLuck(player, LUCK_V2.PersonalFactor, luckEndsAt)
		startBoostLoop()
		log(`{player.Name} : chance personnelle ×{LUCK_V2.PersonalFactor} encore {duration(luckEndsAt - serverNow())}`)
	end
	MonetizationService.X2.publish(player, data) -- 14/12 (L-886) : ×2 Cash, ×2 Speed encore en cours : attributs remis
	local left = if enabled then starterLeft(data, state) else 0
	if left > 0 then
		state.starterEndsAt = serverNow() + left
		setAttribute(player, STARTER_ATTRIBUTE, state.starterEndsAt)
	end
	if saved > 0 or left > 0 then
		log(`{player.Name} : boost ×2 argent {duration(saved)}, pack de départ {if left > 0 then `proposé encore {duration(left)}` else "pas proposé"}`)
	end
	task.spawn(luckKeep.resume, player) -- 09/12 (ServerLuckKeep) : Server Luck rendue par un serveur arrêté ; coupé : rien
	task.spawn(MonetizationService.ServerBoost.resume, player) -- L-950 : de même Server Cash et Server Speed ; pas vendus : rien
end

-- Départ : dernier moment pour écrire le temps de boost restant.
local function onProfileReleasing(player: Player)
	local state = states[player]
	local boosts = boostsOf(DataService.Get(player))
	local untilClock = if state then state.boostUntil else nil
	if boosts and untilClock then
		boosts.Cash = math.max(0, untilClock - os.clock())
	end
end

-- Un colis vient d'être posé : le crédit d'« Ouvrir maintenant » raccourcit son attente.
local function onBoxPlaced(player: Player, boxUid: string, _box: any)
	local monetization = monetizationOf(DataService.Get(player))
	local credit = if monetization then finite(monetization.OpenNowCredit) else 0
	if monetization == nil or credit <= 0 then
		return
	end
	local readyAt = UnboxService.GetWaiting(player)[boxUid]
	local skip = if readyAt then math.min(credit, readyAt - serverNow()) else 0
	if skip <= 0 or UnboxService.SkipWait(player, boxUid, skip) == nil then
		return
	end
	monetization.OpenNowCredit = credit - skip
	local message = if isFloorItem(player, boxUid) then MESSAGES.OpenNowCreditUsedItem else MESSAGES.OpenNowCreditUsed
	notify(player, string.format(message, duration(skip)))
	log(`{player.Name} : crédit d'Ouvrir maintenant : {duration(skip)} retirées au colis {boxUid}, reste {monetization.OpenNowCredit} s`)
end

------------------------------------------------------------------------------
-- Crochet de test (Studio seulement)
------------------------------------------------------------------------------

local function findPlayer(who: string): Player?
	local userId = tonumber(who)
	for _, player in Players:GetPlayers() do
		if player.Name == who or (userId ~= nil and player.UserId == userId) then
			return player
		end
	end
	return nil
end

local function onTestAttribute()
	local value = Workspace:GetAttribute(TEST_ATTRIBUTE)
	if value == nil then
		return
	end
	Workspace:SetAttribute(TEST_ATTRIBUTE, nil)
	local who, key = string.match(tostring(value), "^%s*(%S+)%s+(%S+)%s*$")
	local player = if who then findPlayer(who) else nil
	if player == nil or key == nil then
		warn(`[MonetizationService] test : « {tostring(value)} » : attendu « <joueur> <Clé> » avec un joueur présent`)
		return
	end
	local crateDigits: string? = string.match(key, `^{CRATE.KeyPrefix}(%d+)$`)
	local crateCount = if crateDigits then tonumber(crateDigits) else nil
	local personalLuckTest = key == PERSONAL_LUCK_KEY and OpenLuck.V2 -- a489 : dose Luck3 (pas en vente) testable en Studio
	-- L-440 : une arme ou un trail en Robux (clé Weapon<Id> ou Trail<Id>), interrupteur allumé dans ce jeu, même Id à 0.
	local itemOffer: Monetization.ItemRobuxOffer? = nil
	if Monetization.ItemRobux.Live then
		for _, offer in Monetization.ItemRobux.Offers do
			if offer.Key == key and ITEM_ROBUX.name(offer) ~= nil then
				itemOffer = offer
			end
		end
	end
	-- 12/12 (BubblesPaid) : une bulle payante (clé Bubble<N>), interrupteur allumé dans ce jeu, même Id à 0.
	local bubbleOffer: Monetization.BubbleOffer? = if Monetization.BubblesPaid.Live then Monetization.BubblesPaid.ByKey[key] else nil
	-- L-832 : Invisible testable interrupteur allumé (Live), boutique coupée comprise (comme Luck3), même Id à 0.
	local invisibleLive = key == MonetizationService.Invisible.Key and MonetizationService.Invisible.live()
	if not enabled and crateCount == nil and not personalLuckTest and itemOffer == nil and bubbleOffer == nil and not invisibleLive then
		warn(`[MonetizationService] test : boutique coupée (Features.RobuxShop = false) : seule la caisse exclusive se teste (Crate1, Crate3, Crate10)`)
		return
	end
	local pass = Monetization.PassByKey[key]
	if pass then
		acquirePass(player, pass, "test Studio")
		print(`[MonetizationService] test : gamepass {key} donné à {player.Name} pour la session`)
		return
	end
	local sale: Sale? = nil
	local tierIndex = tonumber(string.match(key, "^OpenNow(%d)$"))
	-- L-467 partie 1 : un palier « +1 LEVEL » (LevelSkip1 à 5), même Id à 0.
	local levelDigits: string? = string.match(key, `^{Monetization.LevelSkip.Key}(%d)$`)
	local levelIndex = if levelDigits then tonumber(levelDigits) else nil
	if levelIndex and Monetization.LevelSkip.Tiers[levelIndex] then
		sale = { product = MonetizationService.LevelSkip.productOf(levelIndex), tier = nil, levelTier = levelIndex }
	elseif itemOffer then
		sale = { product = ITEM_ROBUX.product(itemOffer), tier = nil, item = itemOffer }
	elseif bubbleOffer then
		sale = { product = MonetizationService.PaidBubbles.product(bubbleOffer), tier = nil, bubble = bubbleOffer }
	elseif crateCount then
		-- a285 : un lot de la caisse exclusive (Crate1, Crate3, Crate10), même don qu'un reçu.
		for _, pack in CRATE.Packs do
			if pack.Count == crateCount then
				sale = { product = CRATE_PRODUCT, tier = nil, pack = pack }
			end
		end
	elseif tierIndex then
		local openNow = Monetization.ProductByKey.OpenNow
		local tier = if openNow.Tiers then openNow.Tiers[tierIndex] else nil -- a485 : paliers en vente seulement
		if tier then
			sale = { product = openNow, tier = tier }
		end
	else
		-- 14/12 : Sleeping Guards n'est pas dans ProductByKey (carte de l'onglet Boosts) : son produit, comme au reçu.
		local product = Monetization.ProductByKey[key]
			or (if key == MonetizationService.SleepGuards.Key then MonetizationService.SleepGuards.productOf() else nil)
			or (if key == MonetizationService.Invisible.Key then MonetizationService.Invisible.productOf() else nil) -- L-832
		if product and product.Tiers == nil then
			sale = { product = product, tier = nil }
		end
	end
	if sale == nil or not (sale.product.Ready or personalLuckTest or invisibleLive) then
		warn(`[MonetizationService] test : « {key} » n'est ni un gamepass ni un produit codé (OpenNow1 et OpenNow2 pour Ouvrir maintenant ; Crate1, Crate3, Crate10 avec Monetization.Crate.Live : Features.RobuxCrate, ou RobuxCrateDev dans le jeu DEV)`)
		return
	end
	local data = DataService.Get(player)
	if data == nil then
		warn(`[MonetizationService] test : profil de {player.Name} pas chargé`)
		return
	end
	testCount += 1
	if testSession == nil then
		testSession = HttpService:GenerateGUID(false) -- a297 : tiré au premier essai de ce Play
	end
	local purchaseId = `STUDIO-{testSession}-{testCount}`
	local testSale = sale :: Sale
	-- 29/11 : Id du produit, pour un don à refaire (PendingGrants) ; 0 si l'offre n'est pas créée (jamais redonné ici).
	local testProductId = if testSale.pack then testSale.pack.Id elseif testSale.tier then testSale.tier.Id else testSale.product.Id
	task.spawn(function()
		local decision = processSale(player, data, testSale, testProductId, purchaseId)
		print(`[MonetizationService] test : {key} pour {player.Name} (reçu {purchaseId}) → {decision.Name}`)
	end)
end

------------------------------------------------------------------------------
-- API
------------------------------------------------------------------------------

function MonetizationService.IsEnabled(): boolean
	return enabled
end

function MonetizationService.HasPass(player: Player, key: string): boolean
	return hasPass(player, key)
end

-- a506 : le gamepass `key` pour la session, comme le crochet de test (acquirePass : possession notée, cache du profil,
-- effets) ; jamais MarketplaceService, ni reçu, ni PurchaseId. Pour AdminService (GiveGamepass en ligne sur DEV et
-- TEST, qui décide qui y a droit). false : boutique coupée, clé inconnue ou joueur pas encore suivi.
function MonetizationService.AdminGrantPass(player: Player, key: string): boolean
	local pass = Monetization.PassByKey[key]
	if not enabled or pass == nil or states[player] == nil then
		return false
	end
	acquirePass(player, pass, "admin DEV/TEST")
	print(`[MonetizationService] admin : gamepass {key} donné à {player.Name} pour la session`)
	return true
end

function MonetizationService.GetIncomeMultiplier(player: Player): number
	return (1 + incomeBonus(player)) * incomeMultiplier(player)
end

-- 22/12 : ce que les essais en cours ajoutent au revenu du joueur (×N Cash, bonus VIP) ; 1 sans essai.
function MonetizationService.Trials.cash(player: Player): number
	local state = states[player]
	if state == nil or state.trial == nil then
		return 1
	end
	local function owns(key: string): boolean
		return hasPass(player, key)
	end
	local factor = Monetization.CashMultiplier(owns)
		/ Monetization.CashMultiplier(function(key: string): boolean
			return owns(key) and not MonetizationService.Trials.only(player, key)
		end)
	if Monetization.VIP.Live and MonetizationService.Trials.only(player, "VIP") then
		local bonus = DisplayService.GetIncomeBonus(player) -- tous les bonus en %, VIP compris
		factor *= (1 + bonus) / (1 + bonus - Monetization.VIP.IncomeBonus)
	end
	return factor
end

function MonetizationService.GetTemporaryIncomeMultiplier(player: Player): number
	-- 14/12 (L-886) : ×2 Cash 30 min, temporaire comme le boost ×2 argent (ni hors ligne, ni packs d'argent) ; 1 sans.
	-- L-950 : Server Cash, temporaire lui aussi (1 sans).
	-- 22/12 : × la part d'un essai gratuit de ×N Cash (1 sans essai).
	local x2 = MonetizationService.X2.factor(player, "Cash") * MonetizationService.ServerBoost.factor("Cash") * MonetizationService.Trials.cash(player)
	if boostActive(player) then
		return Monetization.CashBoost.Multiplier * x2
	end
	return x2
end

-- Décision n° 4 de Cantin (13/12, Features.RewardIncomeNoTemp, lu à chaque appel ; audit économie E3) : la part temporaire à
-- retirer du revenu (DisplayService.GetIncome × GetGlobalMultiplier) des gains en « minutes de revenus » : récompenses
-- (RewardService.cashAmount), roue et quêtes (Prize/Grant.CashAmount), packs d'argent Robux (grantCashPack). C'est
-- MonetizationService.GetTemporaryIncomeMultiplier lu sur la table du module, accroches comprises (boost ×2 argent, potion
-- Money, événement live dont le ×2 du samedi, admin abuse : EventService.Factor), la même base que le hors ligne
-- (OfflineService.GetIncome) ; les permanents (×N Cash, VIP, Premium, amis) restent. 1 coupé, ou pour une valeur illisible
-- (erreur, ≤ 0, infinie) : le revenu divisé par 1 ne change pas d'un bit, comme avant. Sans yield.
function MonetizationService.GetRewardTemporary(player: Player): number
	if not MonetizationService.Audit.on("RewardIncomeNoTemp") then
		return 1
	end
	local ok, value = pcall(MonetizationService.GetTemporaryIncomeMultiplier, player)
	return if ok and type(value) == "number" and value > 0 and value < math.huge then value else 1
end

-- Décision n° 4 : attribut Monetization.RewardIncomeAttribute du joueur (profil chargé) = le revenu par seconde de ces gains,
-- lu par les écrans (RewardsController, RobuxShopController) à la place d'Income pour écrire le montant qui sera versé ;
-- `on` faux (interrupteur coupé) : retiré, les écrans lisent Income comme avant. Chaque seconde (pendingStep). Sans yield.
function MonetizationService.Decisions.publishRewardIncome(player: Player, on: boolean)
	local value: number? = nil
	if on and DataService.Get(player) ~= nil then
		value = finite(DisplayService.GetIncome(player)) * finite(DisplayService.GetGlobalMultiplier(player)) / MonetizationService.GetRewardTemporary(player)
	end
	setAttribute(player, Monetization.RewardIncomeAttribute, value)
end

function MonetizationService.AddCashBoost(player: Player, seconds: number): boolean
	return addBoost(player, seconds) -- boutique coupée comprise (DEV-101, voir l'en-tête)
end

-- a309 (Cantin, 22/11) : ouverture d'un colis offert (paliers de temps de jeu, RewardService), objet déjà donné. Mêmes
-- règles que la caisse exclusive (Crate.Reveal : coupée, zone safe seulement, autre cinématique, personnage mort ;
-- boutique coupée comprise) ; colis montré en `startRarity`, cote finale 1 / `chance` (pour cent, Formulas.UnboxOdds).
-- true si l'ouverture est lancée (l'objet montré n'a alors pas de message), false sinon (rien n'est joué). Sans yield.
-- Cantin 29/11 (WheelStoreReveal) : `show` (colis de la roue, StartWheelReveal) = { Luck = base du compteur « ×N LUCK »,
-- ScaleZone = zone de l'échelle d'affichage } ; nil : comme avant.
local function giftReveal(player: Player, itemId: string, startRarity: string?, chance: number?, effect: string?, boxZone: number?, show: GiftShow?, weight: number?): boolean
	local odds: number? = nil
	local formulas = lazy("Formulas", Shared.Config, "Formulas")
	local value = finite(chance)
	if formulas and type(formulas.UnboxOdds) == "function" and value > 0 then
		odds = (formulas.UnboxOdds :: any)(math.min(value / 100, 1))
	end
	local ok, why = pcall(startReveal, player, { itemId }, itemId, startRarity, odds, effect, "Gift", boxZone, show, weight)
	if not ok then
		warn(`[MonetizationService] {player.Name} : ouverture du colis offert impossible ({why}), objet donné quand même`)
		return false
	end
	return why == nil
end

-- 01/12 (L-583) : voir « Objets payants au hasard ». Yield au 1er appel d'un joueur.
function MonetizationService.PaidRandomPolicy(player: Player): string
	return paidRandomPolicy(player)
end

-- 01/12 (L-583) : reçus payés gardés pour restriction confirmée (copie de HeldReceipts, [PurchaseId] = trace), pour
-- l'aide au joueur (panneau admin, barre de commande) ; {} sans profil. Sans yield.
function MonetizationService.GetHeldReceipts(player: Player): { [string]: any }
	local data = DataService.Get(player)
	local held = if data then (data :: any).HeldReceipts else nil
	local out = {}
	if type(held) == "table" then
		for id, entry in held do
			out[id] = if type(entry) == "table" then table.clone(entry) else entry
		end
	end
	return out
end

-- 01/12 (Features.GiftStoreReveal) : `show` facultatif, comme StartWheelReveal (RewardService : échelle de la zone du colis).
function MonetizationService.StartGiftReveal(player: Player, itemId: string, startRarity: string?, chance: number?, effect: string?, boxZone: number?, show: GiftShow?, weight: number?): boolean
	return giftReveal(player, itemId, startRarity, chance, effect, boxZone, show, weight)
end

-- Cantin 29/11 (WheelStoreReveal) : le colis gagné à la roue (WheelService), comme StartGiftReveal, avec `show`.
function MonetizationService.StartWheelReveal(player: Player, itemId: string, startRarity: string?, chance: number?, effect: string?, boxZone: number?, show: GiftShow?, weight: number?): boolean
	return giftReveal(player, itemId, startRarity, chance, effect, boxZone, show, weight)
end

------------------------------------------------------------------------------
-- Démarrage
------------------------------------------------------------------------------

-- Offres créées (Id ≠ 0) : gamepasses et produits par Id Roblox. Un Id en double est ignoré. a294 : crateOnly =
-- les seuls lots de la caisse exclusive (boutique coupée, caisse allumée : Monetization.Crate.Live).
local function buildSales(crateOnly: boolean?): (number, number)
	local passes, products = 0, 0
	for _, pass in (if crateOnly then {} else Monetization.Passes) :: { Pass } do
		if pass.Id ~= 0 then
			if passesById[pass.Id] then
				warn(`[MonetizationService] gamepass {pass.Id} en double dans Config/Monetization ({passesById[pass.Id].Key} et {pass.Key}) : {pass.Key} ignoré`)
			else
				passesById[pass.Id] = pass
				passes += 1
			end
		end
	end
	local function add(id: number, sale: Sale)
		if id == 0 then
			return
		end
		if salesById[id] then
			warn(`[MonetizationService] produit {id} en double dans Config/Monetization ({salesById[id].product.Key} et {sale.product.Key}) : le 2e ignoré`)
			return
		end
		salesById[id] = sale
		products += 1
	end
	for _, product in (if crateOnly then {} else Monetization.Products) :: { any } do
		local tiers = product.Tiers
		if tiers then
			for _, tier in tiers do
				add(tier.Id, { product = product, tier = tier })
			end
			-- a485 : paliers coupés (RetiredTiers) : plus jamais proposés, mais leurs reçus en attente sont livrés.
			for _, tier in product.RetiredTiers or {} do
				add(tier.Id, { product = product, tier = tier })
			end
		else
			add(product.Id, { product = product, tier = nil })
		end
	end
	-- a285 : un produit par lot de la caisse exclusive (vendu seulement avec CRATE_PRODUCT.Ready).
	for _, pack in CRATE.Packs do
		add(pack.Id, { product = CRATE_PRODUCT, tier = nil, pack = pack })
	end
	-- L-440 : armes et trails en Robux, avec l'interrupteur de ce jeu (Monetization.ItemRobux.Live), boutique coupée
	-- comprise (leurs boutons sont dans les boutiques d'armes et de trails) ; un objet absent de ce jeu n'est pas vendu.
	if Monetization.ItemRobux.Live then
		for _, offer in Monetization.ItemRobux.Offers do
			if ITEM_ROBUX.name(offer) ~= nil then
				add(offer.Id, { product = ITEM_ROBUX.product(offer), tier = nil, item = offer })
			end
		end
	end
	-- 12/12 (BubblesPaid) : bulles payantes du tapis, boutique coupée comprise et même interrupteur coupé : un reçu payé est
	-- toujours livré (l'interrupteur ne décide que de l'apparition des bulles, BubbleService).
	for _, offer in Monetization.BubblesPaid.Offers do
		add(offer.Id, { product = MonetizationService.PaidBubbles.product(offer), tier = nil, bubble = offer })
	end
	-- 13/12 (Features.SleepGuardsBoost) : Sleeping Guards (Config/Boosts), boutique allumée et interrupteur allumé (Ready) ;
	-- coupé : pas en vente ici, son reçu répond NotProcessedYet (produit absent), comme avant.
	local sleepProduct = if crateOnly then nil else MonetizationService.SleepGuards.productOf()
	if sleepProduct and sleepProduct.Ready then
		add(sleepProduct.Id, { product = sleepProduct, tier = nil })
	end
	-- L-832 (Features.InvisibleBoost) : Invisible (Config/Boosts), boutique allumée, interrupteur allumé et produit créé
	-- (Ready) ; sinon pas en vente ici, son reçu répond NotProcessedYet (produit absent).
	local invisibleProduct = if crateOnly then nil else MonetizationService.Invisible.productOf()
	if invisibleProduct and invisibleProduct.Ready then
		add(invisibleProduct.Id, { product = invisibleProduct, tier = nil })
	end
	-- L-467 partie 1 : « +1 LEVEL » du tapis, un produit par palier créé (Id ≠ 0), boutique allumée, interrupteur coupé compris
	-- (un reçu payé est toujours livré ; l'interrupteur ne décide que du bouton et de la fenêtre d'achat).
	if not crateOnly then
		for index, tier in Monetization.LevelSkip.Tiers do
			add(tier.Id, { product = MonetizationService.LevelSkip.productOf(index), tier = nil, levelTier = index })
		end
		-- Cantin 17/12 : ×2 des gains hors ligne, produit créé (Id ≠ 0), boutique allumée, interrupteur coupé compris (un reçu
		-- payé est toujours livré ; l'interrupteur ne décide que du bouton et de la fenêtre d'achat, côté client).
		local offlineProduct = MonetizationService.OfflineDouble.productOf()
		add(offlineProduct.Id, { product = offlineProduct, tier = nil, offline = true })
		-- Cantin 18/12 (cadeaux) : un produit cadeau par offre offrable créé (Id ≠ 0), boutique allumée, interrupteur coupé
		-- compris (un cadeau payé est toujours livré ; l'interrupteur ne décide que des boutons et de la fenêtre d'achat).
		for _, offer in Monetization.Gifts.Offers do
			add(offer.Id, { product = offer.Product, tier = nil, gift = offer })
		end
		-- L-1002 : copie d'un objet volé, un produit par palier créé (Id ≠ 0), boutique allumée, interrupteur coupé compris (un
		-- reçu payé est toujours livré ; l'interrupteur ne décide que de l'offre et de la fenêtre d'achat).
		for _, offer in Monetization.Revenge.Offers do
			add(offer.Id, { product = offer.Product, tier = nil, revenge = offer })
		end
		-- L-817, L-905 : offres selon l'endroit, produits créés (Id ≠ 0), vente coupée comprise (un reçu payé est livré).
		for _, offer in Monetization.ContextOffers do
			add(offer.Id, { product = offer.Product, tier = nil, context = offer })
		end
	end
	-- 15/12 (L-911, Features.TreadmillAd) : récompense de la pub du tapis, boutique coupée comprise, seulement si AdRewardService
	-- la propose sur ce serveur (Live) ; sinon pas enregistrée : son reçu répond NotProcessedYet (produit absent), comme avant.
	if MonetizationService.AdReward.live() then
		local adProduct = MonetizationService.AdReward.productOf()
		add(adProduct.Id, { product = adProduct, tier = nil, ad = true })
	end
	return passes, products
end

-- Accroches des services (voir l'en-tête) : chacune garde et rappelle celle d'avant.
local function installHooks()
	local baseBonus = DisplayService.GetIncomeBonus
	DisplayService.GetIncomeBonus = function(player: Player): number
		return baseBonus(player) + incomeBonus(player)
	end
	local baseIncome = DisplayService.GetIncomeMultiplier
	DisplayService.GetIncomeMultiplier = function(player: Player): number
		return baseIncome(player) * incomeMultiplier(player)
	end
	-- L-804 (Features.VIPPass) : gamepass VIP, CurtainBonus secondes de plus au verrou de la boutique (SkillTreeService ;
	-- absent d'un banc : rien). Le verrou lui-même reste soumis à Features.ShopLock (SkillTree.LockOn).
	local skillTree = MonetizationService.VIP.service("SkillTreeService")
	if skillTree and type(skillTree.GetLockBonus) == "function" then
		local baseLock: (Player) -> any = skillTree.GetLockBonus
		skillTree.GetLockBonus = function(player: Player): number
			local vip = Monetization.PassByKey.VIP
			local extra = if Monetization.VIP.Live and vip and hasPass(player, "VIP") then finite(vip.CurtainBonus) else 0
			return finite(baseLock(player)) + extra
		end
	end
	local baseExtra = DisplayService.GetExtraSlots
	DisplayService.GetExtraSlots = function(player: Player): number
		local extra = if hasPass(player, "ExtraStands") then passValue("ExtraStands", "Stands", 0) else 0
		return baseExtra(player) + extra
	end
	local baseAuto = DisplayService.HasAutoCollect
	DisplayService.HasAutoCollect = function(player: Player): boolean
		return hasPass(player, "AutoCollect") or baseAuto(player)
	end
	local baseGain = TrainingService.GetGainMultiplier
	TrainingService.GetGainMultiplier = function(player: Player, kind: any): number
		-- a319 (L-303) : ×2 Speed, permanent, multiplié avec ×2 Training (comme le boost SpeedBoost qu'il remplace).
		-- a485 (L-351 question 2) : avec Monetization.TrainingLadder (Features.TrainingX4), ×4 Training et le plus fort
		-- des deux seulement ; le calcul est celui du HUD (Monetization.TrainingMultiplier).
		local multiplier = Monetization.TrainingMultiplier(function(key: string): boolean
			return hasPass(player, key)
		end)
		-- 14/12 (L-886, Features.VipAndX2Boosts) : VIP ×(1 + SpeedBonus) (nil coupé) et ×2 Speed 30 min (1 sans).
		local vipSpeed = Monetization.VIP.SpeedBonus
		if vipSpeed and Monetization.VIP.Live and hasPass(player, "VIP") then
			multiplier *= 1 + finite(vipSpeed)
		end
		-- L-950 : × Server Speed qui tourne sur ce serveur (pour tous ; 1 sans).
		return baseGain(player, kind) * multiplier * MonetizationService.X2.factor(player, "Speed") * MonetizationService.ServerBoost.factor("Speed")
	end
	-- Vague 31 (L-112, Cantin 2026-11-12) : Fast Open raccourcit l'antivol d'un objet posé au sol. Vague 52 (a170) :
	-- son seul effet (l'accroche UnboxService.GetOpenDelay des colis posés, inerte depuis a158, est retirée).
	local baseAntiTheft = UnboxService.GetAntiTheftDelay
	if (baseAntiTheft :: any) ~= nil then -- absent d'un UnboxService de banc
		UnboxService.GetAntiTheftDelay = function(player: Player, itemId: string): number
			-- 14/12 (L-901, Features.LongLockFactor et LockOffersL901, lus à chaque appel) : Long Lock remplace Quick Lock :
			-- antivol normal. Un seul des deux : Quick Lock, comme avant.
			local quickLock = hasPass(player, "FastOpen") and not MonetizationService.Audit.longLock()
			local factor = if quickLock then passValue("FastOpen", "DelayFactor", 1) else 1
			return baseAntiTheft(player, itemId) * factor
		end
	end
	-- a520 (L-410) : E sur son objet sous antivol propose Open Now (offerLockedSkip) ; sinon l'offre d'avant (refus).
	local baseOfferSkip = UnboxService.OfferSkip
	if (baseOfferSkip :: any) ~= nil then -- absent d'un UnboxService de banc
		UnboxService.OfferSkip = function(player: Player, itemUid: string, remaining: number): boolean
			if offerLockedSkip(player, itemUid, remaining) then
				return true
			end
			return baseOfferSkip(player, itemUid, remaining) == true
		end
	end
end

------------------------------------------------------------------------------
-- Suivi des boosts, à la demande (29/11)
------------------------------------------------------------------------------

-- Règle de sortie : une fonction éteinte ne fait ni minuteur ni écriture de profil. Boutique coupée, le suivi (boost ×2
-- argent des récompenses, gardé exprès (DEV-101), chance personnelle, chance du serveur) n'est branché que pendant un
-- boost en cours (startBoostLoop) et se débranche au tour où plus rien ne tourne. Boutique allumée : toujours branché
-- (offre du pack de départ, Ouvrir maintenant, +4 Displays). Mêmes tours de TICK s qu'avant, donc mêmes fins.
local boostConnection: RBXScriptConnection? = nil
local boostElapsed = 0

local function boostsRunning(): boolean
	if enabled or luckClock ~= nil or MonetizationService.ServerBoost.busy() then -- L-950 : Server Cash, Server Speed
		return true
	end
	for player, state in states do
		if state.boostUntil ~= nil or type(player:GetAttribute(LUCK_V2.PersonalEndsAtAttribute)) == "number" then
			return true
		end
	end
	return false
end

local function boostStep(dt: number)
	boostElapsed += dt
	if boostElapsed < TICK then
		return
	end
	boostElapsed = 0
	if luckClock ~= nil then -- vague 72 : chance du serveur en cours
		local ok, err = pcall(function()
			advanceLuck()
			publishLuck()
		end)
		if not ok then
			warn(`[MonetizationService] chance du serveur : {err}`)
		end
	end
	if MonetizationService.ServerBoost.busy() then -- L-950 : Server Cash, Server Speed en cours
		local ok, err = pcall(MonetizationService.ServerBoost.step :: any) -- :: any : comme tickPlayer plus bas (ancien solveur)
		if not ok then
			warn(`[MonetizationService] Server Cash / Speed : {err}`)
		end
	end
	for player, state in states do
		local ok, err = pcall(tickPlayer :: any, player, state) -- :: any : sans lui, l'ancien solveur croit que pcall ne renvoie qu'une valeur
		if not ok then
			warn(`[MonetizationService] suivi de {player.Name} : {err}`)
		end
		if enabled and Monetization.SpeedPacks.Live and DataService.Get(player) ~= nil then -- L-807 : gain des packs de Speed
			local speedOk, speedErr = pcall(MonetizationService.SpeedPacks.publish :: any, player)
			if not speedOk then
				warn(`[MonetizationService] gain des packs de Speed de {player.Name} : {speedErr}`)
			end
		end
	end
	local connection = boostConnection
	if connection and not boostsRunning() then
		connection:Disconnect()
		boostConnection = nil
		log("suivi des boosts débranché : plus aucun boost en cours")
	end
end

startBoostLoop = function()
	if boostConnection == nil then
		boostElapsed = 0
		boostConnection = RunService.Heartbeat:Connect(boostStep)
	end
end

-- 29/11 (don raté) : dons à refaire (PendingGrants), boutique coupée comprise (lots de la caisse). Toujours branché,
-- règles inchangées (sorti de la boucle du suivi des boosts, qui ne tourne plus qu'à la demande).
local pendingElapsed = 0

local function pendingStep(dt: number)
	pendingElapsed += dt
	if pendingElapsed < TICK then
		return
	end
	pendingElapsed = 0
	local rewardIncome = MonetizationService.Audit.on("RewardIncomeNoTemp") -- décision n° 4 : attribut des écrans
	for player, state in states do
		local incomeOk, incomeErr = pcall(MonetizationService.Decisions.publishRewardIncome :: any, player, rewardIncome)
		if not incomeOk then
			warn(`[MonetizationService] revenu des gains en minutes de {player.Name} : {incomeErr}`)
		end
		local pendingAt = state.pendingAt
		if pendingAt and os.clock() >= pendingAt then
			local onLoad = state.pendingLoad == true
			state.pendingAt = os.clock() + Monetization.Receipts.PendingRetry
			state.pendingLoad = nil
			local pendingOk, pendingErr = pcall(retryPending :: any, player, onLoad)
			if not pendingOk then
				warn(`[MonetizationService] dons à refaire de {player.Name} : {pendingErr}`)
			end
		end
	end
end

function MonetizationService.Init()
	enabled = Features.RobuxShop == true
	-- Décision n° 13 (Features.PaidEffectKept) : boutique coupée, les gamepasses possédés gardent leurs effets (mêmes
	-- accroches que boutique allumée ; le bonus Premium reste lié à la boutique, comme avant) ; rien n'est vendu.
	MonetizationService.Decisions.passKept = not enabled and MonetizationService.Audit.on("PaidEffectKept")
	if enabled or MonetizationService.Decisions.passKept then
		installHooks()
	else
		-- Boutique coupée : seul le boost ×2 argent des récompenses reste (DEV-101, voir l'en-tête).
		local baseIncome = DisplayService.GetIncomeMultiplier
		DisplayService.GetIncomeMultiplier = function(player: Player): number
			return baseIncome(player) * incomeMultiplier(player)
		end
	end
	Players.PlayerAdded:Connect(onPlayerAdded)
	Players.PlayerRemoving:Connect(function(player: Player)
		-- Après DataService (OnProfileReleasing a déjà écrit le boost) : l'état part au tour suivant.
		task.defer(function()
			states[player] = nil
		end)
		skipTargets[player] = nil -- a520 : un reçu plus tard (autre serveur) va à l'objet qui attend le plus
		MonetizationService.LevelSkip.offered[player] = nil -- L-467 partie 1
		policies[player] = nil -- 01/12 (L-583) : relue au prochain serveur
		local reveal = crateRevealOf[player] -- a294 : son ouverture de caisse en cours, finie (RevealEnded pour les autres)
		if reveal then
			reveal.pending = {} -- a297 : joueur parti, aucun message (Parent vaut encore Players pendant PlayerRemoving)
			reveal.chain = nil -- Cantin 14/12 (CrateEachReveal) : ni caisse suivante, ni message des objets restants (déjà sauvegardés)
			finishCrateReveal(reveal, "joueur parti")
		end
	end)
	-- a294 : RevealDone de l'acheteur d'une caisse (Net garde plusieurs gestionnaires : celui de StoreHeistService reste).
	local revealOk, revealErr = pcall(function()
		(Net.Server :: any).RevealDone:Connect(onCrateRevealDone)
	end)
	if not revealOk then
		warn(`[MonetizationService] Net.Server.RevealDone : {revealErr}`)
	end
	for _, player in Players:GetPlayers() do
		onPlayerAdded(player)
	end
	DataService.OnProfileLoaded(onProfileLoaded)
	DataService.OnProfileReleasing(onProfileReleasing)
	if enabled then
		-- Vague 31 : le crédit d'« Ouvrir maintenant » raccourcit l'antivol d'un objet posé au sol (vague 52 : plus
		-- l'attente d'un colis posé, UnboxService.OnBoxPlaced inerte depuis a158 n'est plus écouté).
		-- pcall : OnItemPlaced absent d'un UnboxService de banc → rien.
		pcall((UnboxService :: any).OnItemPlaced, function(player: Player, itemUid: string, _itemId: string)
			onBoxPlaced(player, itemUid, nil)
		end)
	end

	-- 29/11 (boucle à la demande) : boutique allumée, le suivi tourne toujours ; coupée, seulement pendant un boost
	-- (startBoostLoop, déjà appelé ici si un profil chargé plus haut en a un). Les dons à refaire ont leur boucle.
	if enabled then
		startBoostLoop()
	end
	RunService.Heartbeat:Connect(pendingStep)
	-- 09/12 (ServerLuckKeep) : toujours branché, ne fait rien interrupteur coupé (lu à l'arrêt). pcall : faux Roblox.
	pcall(function()
		game:BindToClose(function()
			-- L-950 : Server Cash et Server Speed rendus en parallèle de la Server Luck (même règle, même budget compté depuis
			-- le même instant) ; rien à rendre : sa tâche finit tout de suite, rien n'attend de plus.
			local boostsDone = false
			task.spawn(function()
				local ok, err = pcall(MonetizationService.ServerBoost.close :: any) -- :: any : ancien solveur (pcall à 2 valeurs)
				boostsDone = true
				if not ok then
					warn(`[MonetizationService] arrêt : Server Cash / Speed : {err}`)
				end
			end)
			luckKeep.close()
			while not boostsDone do
				task.wait()
			end
		end)
	end)

	if not enabled then
		if MonetizationService.Decisions.passKept then
			print("[MonetizationService] Features.RobuxShop = false : boutique Robux coupée, rien n'est vendu ; gamepasses déjà possédés gardés (Features.PaidEffectKept, décision n° 13) et boost ×2 argent des récompenses")
		else
			print("[MonetizationService] Features.RobuxShop = false : boutique Robux coupée (ni gamepass, ni bonus de revenus) ; seul le boost ×2 argent des récompenses reste")
		end
		-- a294 : caisse allumée (Monetization.Crate.Live : jeu DEV avec Features.RobuxCrateDev, ou Features.RobuxCrate)
		-- et boutique coupée : ses seuls lots sont vendus (reçus idempotents comme les autres).
		-- a485 (risque Robux d'a442) : ProcessReceipt branché dans tous les cas, caisse coupée comprise : tout autre reçu
		-- répond NotProcessedYet (gardé par Roblox, livré sur un serveur où la boutique est allumée), jamais perdu.
		local _, crateProducts = buildSales(true)
		MarketplaceService.ProcessReceipt = processReceipt
		if CRATE_PRODUCT.Ready then
			print(`[MonetizationService] caisse exclusive allumée sans la boutique : {crateProducts} lot(s) en vente (Ids à 0 = « Soon »)`)
		end
		print("[MonetizationService] ProcessReceipt branché boutique coupée : les reçus hors caisse sont gardés pour plus tard (NotProcessedYet)")
		if IS_STUDIO and (CRATE_PRODUCT.Ready or OpenLuck.V2 or Monetization.ItemRobux.Live or Monetization.BubblesPaid.Live or MonetizationService.Invisible.live()) then
			-- a285 : la caisse exclusive se teste en Studio sans la boutique (aucun achat réel, aucun reçu).
			-- a489 : la dose Luck3 aussi, avec le modèle R2 (OpenLuck.V2).
			Workspace:GetAttributeChangedSignal(TEST_ATTRIBUTE):Connect(onTestAttribute)
			if CRATE_PRODUCT.Ready then
				print("[MonetizationService] Studio : caisse exclusive testable (MonetizationTest « <joueur> Crate1|Crate3|Crate10 »)")
			end
			if OpenLuck.V2 then
				print("[MonetizationService] Studio : dose Luck3 testable (MonetizationTest « <joueur> Luck3 »)")
			end
		end
		return
	end
	local passes, products = buildSales()
	MarketplaceService.ProcessReceipt = processReceipt
	MarketplaceService.PromptGamePassPurchaseFinished:Connect(onGamePassPurchaseFinished)
	if Monetization.ExtraStands.Gate then -- a485 (L-351) : achat de +4 Displays ouvert par le serveur
		local promptOk, promptErr = pcall(function()
			(Net.Server :: any).PromptExtraStands:Connect(onPromptExtraStands)
		end)
		if not promptOk then
			warn(`[MonetizationService] Net.Server.PromptExtraStands : {promptErr}`)
		end
	end
	-- L-731 : toujours branché, boutique allumée (l'interrupteur ServerLuckStairs se lit à chaque demande, à chaud).
	local stairsOk, stairsErr = pcall(function()
		(Net.Server :: any).PromptServerLuck:Connect(onPromptServerLuck)
	end)
	if not stairsOk then
		warn(`[MonetizationService] Net.Server.PromptServerLuck : {stairsErr}`)
	end
	-- L-467 partie 1 : toujours branché, boutique allumée (Features.TreadmillLevelRobux lu à chaque demande, à chaud).
	local levelOk, levelErr = pcall(function()
		(Net.Server :: any).PromptLevelSkip:Connect(MonetizationService.LevelSkip.prompt)
	end)
	if not levelOk then
		warn(`[MonetizationService] Net.Server.PromptLevelSkip : {levelErr}`)
	end
	MarketplaceService.PromptProductPurchaseFinished:Connect(MonetizationService.LevelSkip.finished) -- R1 : fenêtre fermée
	-- 26/12 (Features.TeamTestPurchases) : achats d'essai dans Studio. La ligne dit pourquoi, allumés ou non (jeu DEV seulement).
	if MonetizationService.TestBuy.allowed() then
		local testOk, testErr = pcall(function()
			(Net.Server :: any).TestPurchase:Connect(MonetizationService.TestBuy.ask)
			MonetizationService.TestBuy.publish()
			MonetizationService.Audit.live.OnChanged(MonetizationService.TestBuy.publish)
		end)
		if not testOk then
			warn(`[MonetizationService] Net.Server.TestPurchase : {testErr}`)
		end
	end
	if (require :: any)(Shared.Config.ProductIds).IsDev then
		local placeOk, place = pcall(function(): any
			return `place {(game :: any).PlaceId}, serveur « {(game :: any).JobId} »`
		end)
		print(`[MonetizationService] achats d'essai {if MonetizationService.TestBuy.on() then "ALLUMÉS (aucun Robux)" else "coupés"} : Studio = {tostring(IS_STUDIO)}, {if placeOk then place else "place inconnue"}`)
	end
	if IS_STUDIO then
		Workspace:GetAttributeChangedSignal(TEST_ATTRIBUTE):Connect(onTestAttribute)
	end
	local sold = if passes + products == 0 then "aucune offre créée (Ids à 0 dans Config/Monetization) : rien n'est vendu" else `{passes} gamepass(es) et {products} produit(s) en vente`
	print(`[MonetizationService] boutique Robux branchée : {sold}`)
end

return MonetizationService
