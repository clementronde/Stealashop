--!nocheck
-- Banc invisible (L-832, décision de Cantin du 13/12 : boost Robux « Invisible ») : vrais MonetizationService, DataService,
-- InvisibleService, InvisibleController, Config/Boosts et Config/Monetization sur le faux Roblox d'a53 (comme sleepguards).
-- Le jeu du banc n'est pas DEV : Ids de PROD. Passe INV_PASS (run.sh) :
--   « on »  Features.InvisibleBoost = true, Id de PROD posé par run.sh à 990832 (produit fictif : Ready vrai, reçus réels) ;
--   « id0 » interrupteur allumé, Id à 0 (produit pas créé, l'état du fichier) : Ready faux, rien vendu, crochet de test Studio ;
--   « off » interrupteur coupé (Id 990832 posé aussi) : Ready et Live faux, reçu refusé, aucun effet, client inerte.
-- InvisibleBoostDev reste true : il ne doit pas compter hors du jeu DEV.
-- Attendus en littéraux (79 R$, 120 s, 0,5, 0,99…), jamais recalculés par le code testé. Revue pr-test-analyzer : chaque
-- contrôle dit la régression qu'il attrape.
local PASS = INV_PASS
local ID = if PASS == "id0" then 0 else 990832
local SLEEP_ID = 3744353548
moduleScript(folder(SERVICES, "Guard"), "Sleep", "server/Services/Guard/Sleep.luau")
moduleScript(SERVICES, "InvisibleService", "server/Services/InvisibleService.luau")
local viewerModule = moduleScript(CONTROLLERS, "InvisibleController", "client/Controllers/InvisibleController.luau")
-- Une 2e copie du contrôleur, pour le client de l'acheteur (le joueur local est lu au chargement du module).
local selfModule = moduleScript(folder(CONTROLLERS, "Copie"), "InvisibleController", "client/Controllers/InvisibleController.luau")
advance(1000)
startServer()
local MS = serverModule("MonetizationService")
local Boosts = sharedModule("Config/Boosts")
local Features = sharedModule("Config/Features")
local Invisible = serverModule("InvisibleService")

local function decision(entry)
	settle(entry, 10)
	local d = entry.decision
	return if type(d) == "table" or type(d) == "userdata" then d.Name else tostring(d)
end
local function savedWith(purchaseId)
	for _, data in SAVED do
		if type(data.Purchases) == "table" and data.Purchases[purchaseId] ~= nil then
			return data
		end
	end
	return nil
end
local function near(a, b, eps)
	return type(a) == "number" and math.abs(a - b) < (eps or 0.5)
end
local function studioKeys(player)
	local n = 0
	for id in dataOf(player).Purchases do
		if string.sub(id, 1, 7) == "STUDIO-" then
			n += 1
		end
	end
	return n
end

---------------------------------------------------------------- 0. Config
-- Régressions attrapées : Ready qui ne suit pas l'interrupteur ou vendu avec un Id à 0 ; la variante Dev qui allume la
-- PROD ; prix, durée, bouton ou règle d'affichage changés ; une recharge ; Sleeping Guards touché.
section(`0 Config (passe {PASS})`)
local entry, sleep = nil, nil
for _, b in Boosts.List do
	if b.Key == "Invisible" then
		entry = b
	elseif b.Key == "SleepGuards" then
		sleep = b
	end
end
check(entry ~= nil and entry.Id == ID and entry.Price == 79 and entry.Duration == 120, `Invisible : Id {ID}, 79 R$, 120 s`)
-- Cantin 14/12 : aucun bouton à l'écran, allumé comme coupé (HudMenuController ne montre que OnTreadmill et InCorridor ;
-- contrôlé aussi par la passe statique).
check(entry ~= nil and entry.ShowWhen == "Never" and entry.MinZone == nil, "aucun bouton du HUD : ShowWhen = Never")
local Mon = sharedModule("Config/Monetization")
local card, sleepCard = nil, nil
for _, sb in Mon.ShopBoosts do
	if sb.Key == "Invisible" then
		card = sb
	elseif sb.Key == "SleepGuards" then
		sleepCard = sb
	end
end
if PASS == "on" then
	check(card ~= nil and card.DisplayName == "Invisible 2min" and card.Icon == "UI_Icon_Invisible" and card.Order == 2.5
		and card.Boost == entry and card.Boost.Id == ID and card.Boost.Price == 79,
		"carte « Invisible 2min » dans l'onglet Boosts (même produit, 79 R$, après Sleeping Guards)")
else
	check(card == nil, `pas prêt (passe {PASS}) : aucune carte Invisible dans l'onglet Boosts`)
end
check(sleepCard ~= nil and sleepCard.DisplayName == "Sleeping Guards 60s" and sleepCard.Order == 2, "carte Sleeping Guards intacte")
check(entry ~= nil and (entry.Cooldown == nil or entry.Cooldown == 0) and entry.CooldownAttribute == nil, "aucune recharge")
check(entry ~= nil and entry.EndsAtAttribute == "InvisibleEndsAt" and entry.Icon == "UI_Icon_Invisible", "InvisibleEndsAt, UI_Icon_Invisible")
check(entry ~= nil and entry.StartText == "You're invisible!" and entry.EndText == "You're visible again!", "textes de Clément")
check(entry ~= nil and entry.Live == (PASS ~= "off"), `Live = {tostring(PASS ~= "off")} (InvisibleBoost ; InvisibleBoostDev ignoré hors DEV)`)
check(entry ~= nil and entry.Ready == (PASS == "on"), `Ready = {tostring(PASS == "on")} (allumé ET Id ≠ 0)`)
check(Features.InvisibleBoostDev == false and Features.InvisibleBoost == (PASS ~= "off"), "interrupteurs posés (14/12 : Réserve, InvisibleBoostDev à false)")
-- BoostButtonReadyOnly (PROD, true dans le fichier) est remis à false par coupe.sh (état de main d'avant la sortie) : la
-- variante Dev, que coupe.sh ne touche pas, dit la même règle (un bouton pas prêt reste caché).
check(Features.BoostButtonReadyOnlyDev == true, "BoostButtonReadyOnlyDev vrai : un bouton pas prêt (Ready faux) reste caché")
check(sleep ~= nil and sleep.Id == SLEEP_ID and sleep.Price == 79 and sleep.Duration == 60 and sleep.EndsAtAttribute == "GuardsSleepEndsAt",
	"Sleeping Guards intact (3744353548, 79 R$, 60 s, GuardsSleepEndsAt)")
-- xtrue (13/12, 4af4d394) : SleepGuardsBoost = true en PROD (décision de Cantin) ; le banc ne le touche pas : Sleeping Guards
-- garde la valeur du fichier, Invisible n y change rien (copie : tests.luau.avant-xtrue).
check(sleep ~= nil and sleep.Ready == true, "Sleeping Guards : Ready vrai (SleepGuardsBoost allumé en PROD, valeur du fichier), inchangé")

local ann = join("Ann", newProfile8(), 81)
local bob = join("Bob", newProfile8(), 82)
advance(3)

-- Personnage d'Ann garni comme en jeu : visage, étiquette BB_PlayerTag, particules (trail), lumière.
local annChar = ann.Character
local head = annChar:FindFirstChild("Head")
head.CastShadow = true
local root = annChar:FindFirstChild("HumanoidRootPart")
root.CastShadow = true
local face = make("Decal", { Name = "face", LocalTransparencyModifier = 0 }, head)
local tag = make("BillboardGui", { Name = "BB_PlayerTag" }, head)
local fx = make("ParticleEmitter", { Name = "TrailFx", Enabled = true }, root)
local light = make("PointLight", { Name = "Glow", Brightness = 2 }, root)
local jumpSound = make("Sound", { Name = "Jumping", Volume = 0.65 }, root)
local humanoid = annChar:FindFirstChildOfClass("Humanoid")
humanoid.DisplayDistanceType = "Enum.HumanoidDisplayDistanceType.Viewer"
-- Billboard du PlayerGui de Bob posé sur la tête d'Ann (marque de poursuite, bulle…) : caché avec elle.
local chaseMark = make("BillboardGui", { Name = "ChaseMark", Adornee = head }, bob:FindFirstChildOfClass("PlayerGui"))

-- Faux HideOthersController (cinématique d'ouverture du joueur local : elle cache aussi les autres), Active = INV_CINEMA.
SOURCES["stub/HideOthersInv"] = "return { GetState = function() return { Active = INV_CINEMA == true } end }"
moduleScript(CONTROLLERS, "HideOthersController", "stub/HideOthersInv")
-- Client de Bob (les autres joueurs) ; client d'Ann (soi). Passe id0 : le client d'Ann seul (sa propre transparence se
-- lit sans le client de Bob, qui écrit les mêmes pièces dans ce faux DataModel partagé).
Players.LocalPlayer = bob
local Viewer = requireModule(viewerModule, "client")
if PASS ~= "id0" then
	Viewer.Start()
end
Players.LocalPlayer = ann
local SelfView = requireModule(selfModule, "client")
SelfView.Start()
Players.LocalPlayer = bob
local function step()
	Viewer.Step()
	SelfView.Step()
end
local function annShown()
	return head.LocalTransparencyModifier == 0 and head.CastShadow == true and face.LocalTransparencyModifier == 0
		and tag.Enabled == true and fx.Transparency == nil and light.Brightness == 2 and jumpSound.Volume == 0.65
		and chaseMark.Enabled == true and humanoid.DisplayDistanceType == "Enum.HumanoidDisplayDistanceType.Viewer"
end
local function annHidden(level)
	return head.LocalTransparencyModifier == level and root.LocalTransparencyModifier == level and head.CastShadow == false
		and face.LocalTransparencyModifier == 1 and tag.Enabled == false and type(fx.Transparency) == "table"
		and fx.Transparency.Start == 1 and fx.Enabled == true and light.Brightness == 0 and jumpSound.Volume == 0
		and chaseMark.Enabled == false and humanoid.DisplayDistanceType == "Enum.HumanoidDisplayDistanceType.None"
end

if PASS == "on" then
	check(Viewer.GetState().Enabled == true and SelfView.GetState().Enabled == true, "contrôleur branché (allumé)")
	step()
	check(annShown() and Viewer.GetState().Cloaked == 0, "avant l'achat : Ann visible chez Bob")

	---------------------------------------------------------------- 1. achat
	-- Régressions attrapées : reçu accepté sans effet ; effet sans reçu noté (payé deux fois) ; fin absente ou fausse ;
	-- l'attribut sur le mauvais joueur ; les vigiles endormis par erreur ; argent donné.
	section("1 achat")
	local cash0 = dataOf(ann).Cash
	local t1 = Workspace:GetServerTimeNow()
	local r1 = decision(receipt(ann, ID, "INV-1"))
	check(r1 == "PurchaseGranted", `reçu INV-1 : PurchaseGranted ({r1})`)
	check(savedWith("INV-1") ~= nil, "PurchaseId INV-1 sauvegardé")
	local endsAt = ann:GetAttribute("InvisibleEndsAt")
	check(near(endsAt, t1 + 120), `attribut de fin posé par le serveur : +120 s ({tostring(endsAt and endsAt - t1)})`)
	check(bob:GetAttribute("InvisibleEndsAt") == nil, "rien sur Bob")
	check(Workspace:GetAttribute("GuardsSleepEndsAt") == nil, "les vigiles ne dorment pas (Sleeping Guards non déclenché)")
	check(dataOf(ann).Cash == cash0, "aucun argent donné")

	---------------------------------------------------------------- 2. reçu rejoué
	-- Régression attrapée : un rappel du même reçu redonne (fin repoussée).
	section("2 reçu rejoué")
	advance(10)
	local r1b = decision(receipt(ann, ID, "INV-1"))
	check(r1b == "PurchaseGranted", `même PurchaseId rappelé : PurchaseGranted ({r1b})`)
	check(ann:GetAttribute("InvisibleEndsAt") == endsAt, "deux reçus = une seule durée : fin inchangée")

	---------------------------------------------------------------- 3. vu par Bob
	-- Régressions attrapées : avatar, nom, titre, trail ou lumière encore visibles ; ombre portée ; un contour de jeu
	-- éteint ; caché alors qu'il tient un objet ; pas recaché en le lâchant ; une pièce ajoutée pendant laissée visible ;
	-- montré par un autre code sans être recaché.
	section("3 vu par Bob")
	step()
	check(annHidden(1), "Ann cachée chez Bob : pièces 1, sans ombre, visage, BB_PlayerTag, trail, lumière, nom")
	check(Viewer.GetState().Cloaked == 1 and Viewer.GetState().Self == false, "Bob : 1 joueur caché, lui-même pas caché")
	ann:SetAttribute("HeldItem", "uid-1")
	step()
	check(annShown() and Viewer.GetState().Cloaked == 0, "objet en main (HeldItem) : Ann visible, tout rendu")
	ann:SetAttribute("HeldItem", nil)
	step()
	check(annHidden(1), "objet rangé : Ann recachée")
	ann:SetAttribute("Carrying", "Rare")
	step()
	check(annShown(), "objet porté (Carrying) : Ann visible")
	ann:SetAttribute("Carrying", nil)
	step()
	check(annHidden(1), "portage fini : Ann recachée")
	local mark = make("Highlight", { Name = "ShopMarkHighlight" }, annChar)
	step()
	check(annHidden(0.99) and mark.Enabled == true, "contour rouge d'attaquant : pièces à 0,99, Highlight allumé, le reste caché")
	mark:Destroy()
	step()
	check(annHidden(1), "contour retiré : pièces à 1")
	local tool = make("Tool", { Name = "Bat" }, nil)
	local handle = make("Part", { Name = "Handle", CastShadow = true }, tool)
	tool.Parent = annChar
	check(handle.LocalTransparencyModifier == 1 and handle.CastShadow == false, "outil sorti pendant : caché tout de suite")
	head.LocalTransparencyModifier = 0 -- un autre code la remet (fin d'une ouverture de colis, HideOthersController)
	step()
	check(head.LocalTransparencyModifier == 1, "montrée par un autre code : recachée au passage suivant")
	-- Relecture du 14/12 : pendant la cinématique d'ouverture de Bob (HideOthersController cache aussi Ann), Ann qui prend
	-- un objet n'est pas rendue (ce serait défaire ce que la cinématique a caché) ; elle l'est à la fin de la cinématique.
	INV_CINEMA = true
	ann:SetAttribute("HeldItem", "uid-2")
	step()
	check(annHidden(1), "cinématique de Bob en cours : Ann qui prend un objet reste cachée (rien défait)")
	INV_CINEMA = false
	step()
	check(annShown(), "fin de la cinématique : Ann (objet en main) rendue")
	ann:SetAttribute("HeldItem", nil)
	step()
	check(annHidden(1), "objet rangé : recachée")

	---------------------------------------------------------------- 4. vu par Ann elle-même
	-- Régressions attrapées : l'acheteur se cache entièrement à lui-même (ou pas du tout) ; texte absent ou faux ; pas de
	-- compte à rebours.
	section("4 vu par Ann")
	local annState = SelfView.GetState()
	check(annState.Self == true and annState.Cloaked == 0, "Ann : elle-même en transparence, aucun autre caché")
	-- Chez Ann, ses pièces sont aussi écrites par le client de Bob (même faux DataModel) : on lit le texte et l'état.
	check(type(annState.Text) == "string" and string.find(annState.Text, "You're invisible! 1:", 1, true) == 1,
		`texte « You're invisible! » et compte à rebours ({tostring(annState.Text)})`)
	check(Viewer.GetState().Text == nil, "Bob : aucun texte")

	---------------------------------------------------------------- 5. rachat pendant l'invisibilité
	-- Régressions attrapées : rachat refusé (recharge revenue : payé sans effet) ; durées cumulées (90 + 120 = 210) ; fin pas
	-- remise ; ancienne fin qui retire l'attribut du rachat.
	section("5 rachat à 90 s restantes")
	advance(20) -- 30 s après INV-1
	local t2 = Workspace:GetServerTimeNow()
	local r2 = decision(receipt(ann, ID, "INV-2"))
	check(r2 == "PurchaseGranted" and savedWith("INV-2") ~= nil, `rachat INV-2 : PurchaseGranted, sauvegardé ({r2})`)
	local endsAt2 = ann:GetAttribute("InvisibleEndsAt")
	check(near(endsAt2, t2 + 120), `fin remise à +120 s du rachat ({tostring(endsAt2 and endsAt2 - t2)} ; pas 210)`)
	check(near(endsAt2, t1 + 150), `soit 150 s après le 1er achat ({tostring(endsAt2 and endsAt2 - t1)})`)
	advance(95) -- 125 s après INV-1 : la 1re fin est passée
	step()
	check(ann:GetAttribute("InvisibleEndsAt") == endsAt2, "la 1re fin ne retire pas l'attribut du rachat")
	check(annHidden(1), "toujours cachée 125 s après le 1er achat")

	---------------------------------------------------------------- 6. fin
	-- Régressions attrapées : jamais de fin ; rien rendu à la fin ; « You're visible again! » absent ou qui reste.
	section("6 fin")
	advance(26) -- 151 s après INV-1, 121 s après INV-2
	step()
	check(ann:GetAttribute("InvisibleEndsAt") == nil, "fin : attribut retiré par le serveur")
	check(annShown() and handle.LocalTransparencyModifier == 0 and handle.CastShadow == true, "fin : Ann visible chez Bob, tout rendu")
	check(SelfView.GetState().Self == false and SelfView.GetState().Text == "You're visible again!", `fin : « You're visible again! » ({tostring(SelfView.GetState().Text)})`)
	advance(4)
	step()
	check(SelfView.GetState().Text == nil, "texte retiré quelques secondes après")
	local r3 = decision(receipt(ann, ID, "INV-3"))
	check(r3 == "PurchaseGranted" and near(ann:GetAttribute("InvisibleEndsAt"), Workspace:GetServerTimeNow() + 120), "nouvel achat après la fin : 120 s de nouveau")
elseif PASS == "id0" then
	---------------------------------------------------------------- 1. Id à 0
	-- Régressions attrapées : vendu sans produit créé ; crochet de test Studio inutilisable avant la création du produit ;
	-- deux essais qui cumulent.
	section("1 Id à 0 : rien vendu, crochet de test")
	check(SelfView.GetState().Enabled == true, "contrôleur branché (interrupteur allumé)")
	local r0 = decision(receipt(ann, 990832, "INV-X"))
	check(r0 == "NotProcessedYet" and ann:GetAttribute("InvisibleEndsAt") == nil, `produit pas créé : aucun reçu livré ({r0})`)
	local t1 = Workspace:GetServerTimeNow()
	Workspace:SetAttribute("MonetizationTest", "Ann Invisible")
	advance(2)
	check(near(ann:GetAttribute("InvisibleEndsAt"), t1 + 120, 2.5), "MonetizationTest « Ann Invisible » : invisible 120 s, même Id à 0")
	check(studioKeys(ann) == 1, "reçu de test noté (STUDIO-…)")
	---------------------------------------------------------------- 2. vu par Ann elle-même (client d'Ann seul)
	-- Régressions attrapées : l'acheteur entièrement caché à lui-même (1) ou pas du tout (0) ; transparence qui reste après
	-- avoir pris un objet ; la 1re personne (caméra à 1) écrasée.
	section("2 vu par Ann (transparence pour soi)")
	SelfView.Step()
	check(head.LocalTransparencyModifier == 0.5 and root.LocalTransparencyModifier == 0.5 and face.LocalTransparencyModifier == 0.5,
		`Ann se voit à 0,5 (tête {head.LocalTransparencyModifier}, visage {face.LocalTransparencyModifier})`)
	check(tag.Enabled == true and head.CastShadow == true, "son étiquette et son ombre restent pour elle")
	root.LocalTransparencyModifier = 1 -- caméra à la 1re personne
	SelfView.Step()
	check(root.LocalTransparencyModifier == 1, "1re personne (caméra à 1) : laissée à 1")
	root.LocalTransparencyModifier = 0.5
	ann:SetAttribute("HeldItem", "uid-1")
	SelfView.Step()
	check(head.LocalTransparencyModifier == 0 and face.LocalTransparencyModifier == 0 and SelfView.GetState().Self == false,
		"objet en main : Ann se voit opaque (visible des autres)")
	ann:SetAttribute("HeldItem", nil)
	SelfView.Step()
	check(head.LocalTransparencyModifier == 0.5, "objet rangé : de nouveau 0,5")
	check(Viewer.GetState().Enabled == false, "(client de Bob pas démarré dans cette passe)")
	advance(30)
	local t2 = Workspace:GetServerTimeNow()
	Workspace:SetAttribute("MonetizationTest", "Ann Invisible")
	advance(2)
	check(near(ann:GetAttribute("InvisibleEndsAt"), t2 + 120, 2.5), "2e essai : fin remise à +120 s (pas de cumul)")
else
	---------------------------------------------------------------- 1. coupé
	-- Régressions attrapées : vendu coupé ; effet coupé (attribut, joueur caché) ; client branché coupé ; crochet de test
	-- qui passe outre.
	section("1 coupé")
	check(Viewer.GetState().Enabled == false and SelfView.GetState().Enabled == false, "coupé : contrôleur pas branché")
	local r1 = decision(receipt(ann, ID, "INV-1"))
	check(r1 == "NotProcessedYet", `coupé : reçu laissé à Roblox ({r1})`)
	check(savedWith("INV-1") == nil and dataOf(ann).Purchases["INV-1"] == nil, "coupé : rien noté")
	check(ann:GetAttribute("InvisibleEndsAt") == nil, "coupé : aucun attribut")
	local ok = Invisible.Grant(ann)
	check(ok == false and ann:GetAttribute("InvisibleEndsAt") == nil, "coupé : InvisibleService.Grant refuse")
	Workspace:SetAttribute("MonetizationTest", "Ann Invisible")
	advance(2)
	check(ann:GetAttribute("InvisibleEndsAt") == nil and studioKeys(ann) == 0, "coupé : crochet de test refusé")
	ann:SetAttribute("InvisibleEndsAt", Workspace:GetServerTimeNow() + 60) -- même avec l'attribut posé à la main
	step()
	advance(1)
	check(annShown() and Viewer.GetState().Cloaked == 0, "coupé : rien de caché chez Bob, même attribut posé")
	check(SelfView.GetState().Text == nil and head.LocalTransparencyModifier == 0, "coupé : ni texte ni transparence chez Ann")
end

summary(`banc invisible ({PASS})`)
