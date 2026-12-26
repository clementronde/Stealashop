--!nocheck
-- Banc bouclierachat (L-981) : passes et bouchons dans run.sh. Attendus écrits à la main, jamais relus dans Config : 1 h = 3600 s,
-- 24 h = 86400 s, 72 h = 259200 s ; 19, 59 et 119 R$ (Clément 23/12) ; Ids de banc 9101, 9102 et 9103.
local PASS = SHIELD_PASS
local ON = PASS == "on"

DOOR = { broken = false, rebuilt = 0, fail = false }
SOURCES["stub/WindowService"] = [==[
local W = {}
function W.OnBroken(fn) table.insert(BROKEN, fn) return function() end end
function W.AddHitGate() end
function W.GetWindowId() return "porte" end
function W.IsBroken() return DOOR.broken end
function W.Rebuild()
	if DOOR.fail then
		error("panne de la porte (banc)")
	end
	DOOR.broken = false
	DOOR.rebuilt += 1
	return true
end
return W
]==]
SOURCES["stub/PvPService"] = string.gsub(SOURCES["stub/PvPService"], "return PvPService%s*$", "function PvPService.IsBeginnerProtected() return false end\nreturn PvPService\n")
SOURCES["stub/TutorialService"] = string.gsub(SOURCES["stub/TutorialService"], "return TutorialService%s*$", "function TutorialService.IsActive() return false end\nreturn TutorialService\n")
moduleScript(SERVICES, "BaseShieldService", "server/Services/BaseShieldService.luau")

SOURCES["stub/SkillTreeService"] = [==[
local S = {}
function S.GetLockBonus() return 0 end
function S.LockFor(player, seconds)
	if LOCKS.fail then
		return false, "porte introuvable"
	end
	table.insert(LOCKS, { player = player, seconds = seconds })
	return true
end
return S
]==]
LOCKS = { fail = false }
moduleScript(SERVICES, "SkillTreeService", "stub/SkillTreeService")

advance(1000)
startServer()
local DS = serverModule("DataService")
local Shield = serverModule("BaseShieldService")
local Mon = sharedModule("Config/Monetization")

local function decision(entry, limit)
	settle(entry, limit or 15)
	local d = entry.decision
	return if d == nil then "nil" else (if type(d) == "string" then d else d.Name)
end
local function untilOf(player)
	return DS.Get(player).BaseShieldUntil
end
local function left(player)
	return (untilOf(player) or 0) - serverTime()
end
local function near(a, b)
	return a ~= nil and b ~= nil and math.abs(a - b) < 0.01
end
local function pendingCount(player)
	return countKeys(DS.Get(player).PendingGrants or {})
end
local function saved(player)
	return SAVED[`Player_{player.UserId}`]
end

section(`1. offres (passe {PASS})`)
for _, row in { { "BaseShield1h", 19, 3600, 9101, 3752449877 }, { "BaseShield24h", 59, 86400, 9102, 3752449881 }, { "BaseShield72h", 119, 259200, 9103, 3752449890 } } do
	local product = Mon.ProductByKey[row[1]]
	check(product ~= nil and product.Price == row[2] and product.ShieldSeconds == row[3], `{row[1]} : {row[2]} R$, {row[3]} s`)
	check(product.Ready == ON, `{row[1]} : carte et achat {if ON then "ouverts" else "fermés"} (Ready)`)
	check(product.Id == (if PASS == "id0" then 0 elseif PASS == "depot" then row[5] else row[4]), `{row[1]} : Id {product.Id}`)
	check(Mon.Gifts.ByKey[row[1]] == nil, `{row[1]} : pas offrable en cadeau`)
	check(not string.find(string.lower(product.DisplayName .. product.Effect), "lock", 1, true) and string.find(product.DisplayName, "Shield", 1, true) ~= nil, `{row[1]} : « {product.DisplayName} », jamais « lock »`)
end

-- Lock 10 min (30 R$, Id du dépôt) : retiré de la boutique et des cadeaux seulement quand le bouclier est en vente ; un achat
-- payé, un reçu rejoué, un don à refaire et un cadeau payé sont livrés dans toutes les passes.
section(`1b. Lock 10 min (passe {PASS})`)
do
	local LOCK10 = 3747317540
	local product, gift = Mon.ProductByKey.Lock10, Mon.Gifts.ByKey.Lock10
	check(Mon.OfferHidden("Lock10") == ON, `Lock 10 min {if ON then "retiré" else "proposé comme avant"}`)
	check(product.Ready == true and product.Price == 30 and product.LockMinutes == 10 and product.Id == LOCK10, "produit inchangé : 30 R$, 10 min, livrable")
	check(gift ~= nil and gift.Id == 3747529688 and Mon.GiftProposed(gift) == not ON, `cadeau Lock 10 min {if ON then "plus proposé" else "proposé comme avant"}`)
	for _, key in { "FastOpen", "CashX2", "SpeedX2", "Cash10", "VIP", "OpenNow", "BaseShield1h", "BaseShield24h", "BaseShield72h", "Inconnue" } do
		check(Mon.OfferHidden(key) == false, `{key} : jamais retiré`)
	end
	check(Mon.GiftProposed(Mon.Gifts.ByKey.CashX2) == true, "cadeau ×2 Cash : proposé comme avant")

	local lea = join("Lea", newProfile())
	check(decision(receipt(lea, LOCK10, "L1")) == "PurchaseGranted" and #LOCKS == 1 and LOCKS[1].player == lea and LOCKS[1].seconds == 600, "reçu payé : boutique verrouillée 600 s, une fois")
	check(DS.Get(lea).Purchases.L1 ~= nil and saved(lea).Purchases.L1 ~= nil, "reçu noté et sauvegardé")
	check(decision(receipt(lea, LOCK10, "L1")) == "PurchaseGranted" and #LOCKS == 1, "reçu rejoué : accepté, pas de second verrou")
	LOCKS.fail = true
	check(decision(receipt(lea, LOCK10, "L2")) == "PurchaseGranted" and DS.Get(lea).PendingGrants.L2 ~= nil and #LOCKS == 1, "verrou refusé : don à refaire gardé")
	leave(lea)
	LOCKS.fail = false
	lea = join("Lea", nil, lea.UserId)
	advance(70)
	check(#LOCKS == 2 and LOCKS[2].player == lea and LOCKS[2].seconds == 600 and pendingCount(lea) == 0, "au retour : don refait une fois")
	local Gift = serverModule("MonetizationService").Gift
	check(Gift.problem(lea, DS.Get(lea), gift) == nil, "cadeau déjà payé : livrable")
	Gift.grant(lea, DS.Get(lea), gift)
	check(#LOCKS == 3 and LOCKS[3].seconds == 600, "cadeau déjà payé : livré")
	check(DS.Get(lea).BaseShieldUntil == nil, "Lock 10 min ne donne pas de bouclier")
end

if PASS == "coupe" then
	section("2. bouclier coupé : reçu laissé à Roblox, dette gardée, rien d'écrit")
	local ann = join("Ann", newProfile())
	DS.Get(ann).Purchases.C0 = 1
	DS.Get(ann).PendingGrants = { C0 = { ProductId = 9102, Key = "BaseShield24h", At = 1, Tries = 1 } } -- don raté avant la coupure
	check(decision(receipt(ann, 9101, "C1"), 3) == "NotProcessedYet", "reçu laissé à Roblox")
	advance(70)
	check(untilOf(ann) == nil and DS.Get(ann).BaseShieldTier == nil and DS.Get(ann).Purchases.C1 == nil, "ni temps, ni palier, ni reçu noté")
	local debt = DS.Get(ann).PendingGrants.C0
	check(debt ~= nil and debt.Tries == 1 and pendingCount(ann) == 1, "dette gardée, aucun essai perdu")
	check(shopOf(ann):GetAttribute("BaseShieldUntil") == nil and #notifies(ann, "Shield on!") == 0, "ni effet ni message")
elseif PASS == "off" then
	section("2. vente coupée, un achat déjà payé est livré quand même, une fois")
	local ann = join("Ann", newProfile())
	check(decision(receipt(ann, 9101, "X1")) == "PurchaseGranted" and left(ann) > 3590 and left(ann) <= 3600, "reçu accepté, 1 h écrite")
	check(shopOf(ann):GetAttribute("BaseShieldUntil") ~= nil and #notifies(ann, "Shield on!") == 1, "parcelle protégée, un message")
	local first = untilOf(ann) or 0
	check(saved(ann) ~= nil and saved(ann).BaseShieldUntil == first and saved(ann).Purchases.X1 ~= nil, "temps et reçu écrits ensemble")
	check(decision(receipt(ann, 9101, "X1")) == "PurchaseGranted" and untilOf(ann) == first, "reçu rejoué : rien de plus")

	section("3. dette, vente coupée, retour : temps donné une fois")
	local grantFor = Shield.GrantFor
	Shield.GrantFor = function()
		error("panne (banc)")
	end
	check(decision(receipt(ann, 9102, "X2")) == "PurchaseGranted" and near(untilOf(ann), first), "panne : reçu noté, rien donné")
	check(DS.Get(ann).PendingGrants.X2 ~= nil, "dette gardée")
	leave(ann)
	Shield.GrantFor = grantFor
	ann = join("Ann", nil, ann.UserId)
	advance(70)
	check(DS.Get(ann).BaseShieldTier == 2, "24 h : palier 2")
	check(near(untilOf(ann), first + 86400) and pendingCount(ann) == 0, "retour : 24 h données, dette réglée")
	leave(ann)
	ann = join("Ann", nil, ann.UserId)
	advance(70)
	check(near(untilOf(ann), first + 86400), "retour suivant : rien de plus")
elseif not ON then
	section("2. rien ne s'achète, rien ne s'écrit")
	local ann = join("Ann", newProfile())
	for i, productId in { 9101, 9102, 9103 } do
		check(decision(receipt(ann, productId, `X{i}`), 3) == "NotProcessedYet", `reçu {productId} : laissé à Roblox`)
	end
	local data = DS.Get(ann)
	check(data.BaseShieldUntil == nil and data.BaseShieldTrial == nil, "aucun champ de bouclier au profil")
	check(next(data.Purchases) == nil and pendingCount(ann) == 0, "aucun reçu noté")
	check(shopOf(ann):GetAttribute("BaseShieldUntil") == nil, "aucun attribut sur la parcelle")
else
	section("2. un reçu donne le temps une fois, sauvegardé avec lui")
	local ann = join("Ann", newProfile())
	DOOR.broken = true
	check(decision(receipt(ann, 9101, "A1")) == "PurchaseGranted", "reçu accepté")
	local first = untilOf(ann)
	check(first ~= nil and left(ann) > 3590 and left(ann) <= 3600, `1 h (reste {left(ann)})`)
	check(shopOf(ann):GetAttribute("BaseShieldUntil") == first and DOOR.rebuilt == 1, "parcelle protégée tout de suite, porte refaite")
	check(#notifies(ann, "Shield on! Nobody can rob your shop for 1h.") == 1, "message d'achat")
	check(saved(ann).BaseShieldUntil == first and saved(ann).Purchases.A1 ~= nil, "accepté seulement une fois le temps et le reçu écrits ensemble")
	check(decision(receipt(ann, 9101, "A1")) == "PurchaseGranted" and untilOf(ann) == first, "reçu rejoué : accepté, rien de plus")

	section("3. deux achats à la suite s'ajoutent")
	check(decision(receipt(ann, 9102, "A2")) == "PurchaseGranted" and near(untilOf(ann), first + 86400), "1 h + 24 h")
	local one, two = receipt(ann, 9101, "A3"), receipt(ann, 9103, "A4")
	check(decision(one) == "PurchaseGranted" and decision(two) == "PurchaseGranted", "deux reçus en même temps acceptés")
	check(near(untilOf(ann), first + 86400 + 3600 + 259200), "+ 1 h + 72 h")
	check(shopOf(ann):GetAttribute("BaseShieldTier") == 3 and saved(ann).BaseShieldTier == 3, "palier 3 (72 h) sur la parcelle, sauvegardé avec le temps")
	local total = untilOf(ann)

	section("4. jamais de sauvegarde du temps sans son reçu")
	local session = SESSIONS[`Player_{ann.UserId}`]
	local realSave, calls = session.Save, 0
	session.Save = function(...)
		calls += 1
		return realSave(...)
	end
	Shield.GrantFor(ann, 100)
	check(calls == 0, "GrantFor ne sauvegarde pas lui-même : c'est le reçu qui le fait")
	DS.Save(ann)
	check(calls == 1, "(contrôle : une sauvegarde se voit)")
	session.Save = realSave
	total += 100

	section("5. erreur après l'écriture du temps : donné une fois, pas à refaire")
	DOOR.broken, DOOR.fail = true, true
	check(decision(receipt(ann, 9101, "A5")) == "PurchaseGranted", "reçu accepté")
	check(near(untilOf(ann), total + 3600) and pendingCount(ann) == 0, "1 h donnée, aucune dette")
	total += 3600
	DOOR.broken, DOOR.fail = false, false
	leave(ann)
	ann = join("Ann", nil, ann.UserId)
	advance(5)
	check(near(untilOf(ann), total) and shopOf(ann):GetAttribute("BaseShieldUntil") == untilOf(ann), "autre serveur : même date de fin, pas redonnée")
	check(shopOf(ann):GetAttribute("BaseShieldTier") == 3, "autre serveur : même palier")

	section("6. erreur avant l'écriture : dette gardée, donnée une seule fois")
	local grantFor = Shield.GrantFor
	Shield.GrantFor = function()
		error("panne (banc)")
	end
	check(decision(receipt(ann, 9102, "A6")) == "PurchaseGranted" and near(untilOf(ann), total), "panne : reçu noté, temps pas encore donné")
	check(DS.Get(ann).PendingGrants.A6 ~= nil and saved(ann).PendingGrants.A6 ~= nil, "dette sauvegardée")
	Shield.GrantFor = function()
		return false, "profile not loaded"
	end
	check(decision(receipt(ann, 9101, "A7")) == "PurchaseGranted" and DS.Get(ann).PendingGrants.A7 ~= nil, "refus du service : dette aussi, jamais un achat perdu")
	leave(ann)
	Shield.GrantFor = grantFor
	ann = join("Ann", nil, ann.UserId)
	advance(70) -- premier essai d'un don à refaire : quelques secondes après l'arrivée, puis de loin en loin
	check(near(untilOf(ann), total + 86400 + 3600) and pendingCount(ann) == 0, "autre serveur : 24 h et 1 h données, dettes réglées")
	total += 90000
	check(decision(receipt(ann, 9102, "A6")) == "PurchaseGranted" and near(untilOf(ann), total), "reçu rejoué ensuite : rien de plus")
	leave(ann)
	ann = join("Ann", nil, ann.UserId)
	advance(70)
	check(near(untilOf(ann), total), "retour suivant : rien de plus")

	section("7. départ avant la confirmation")
	SAVE_FAILS = true
	local entry = receipt(ann, 9101, "A8")
	advance(1)
	check(not entry.done and near(untilOf(ann), total + 3600), "temps donné, sauvegarde pas encore confirmée : pas de réponse à Roblox")
	leave(ann)
	check(decision(entry) == "NotProcessedYet", "départ : reçu rappelé plus tard")
	SAVE_FAILS = false
	ann = join("Ann", nil, ann.UserId)
	advance(3)
	check(near(untilOf(ann), total + 3600), "autre serveur : l'heure payée est là")
	check(decision(receipt(ann, 9101, "A8")) == "PurchaseGranted" and near(untilOf(ann), total + 3600), "reçu rappelé : accepté, pas redonné")
	total += 3600

	section("8. serveur perdu avant la sauvegarde : le reçu rappelé donne le temps")
	local key = `Player_{ann.UserId}`
	local before = table.clone(SAVED[key])
	SAVE_FAILS = true
	entry = receipt(ann, 9101, "A9")
	advance(1)
	leave(ann)
	SAVED[key] = before -- rien n'a été écrit
	SAVE_FAILS = false
	ann = join("Ann", nil, ann.UserId)
	advance(3)
	check(near(untilOf(ann), total) and DS.Get(ann).Purchases.A9 == nil, "ni temps ni reçu : perdus ensemble")
	check(decision(receipt(ann, 9101, "A9")) == "PurchaseGranted" and near(untilOf(ann), total + 3600), "reçu rappelé : 1 h donnée, une fois")

	section("9. reçu et dette arrivés bouclier coupé, puis rallumé : le temps entier protège, une seule fois")
	local ben = join("Ben", newProfile())
	local realGrant = Shield.GrantFor
	Shield.GrantFor = function()
		error("panne (banc)")
	end
	check(decision(receipt(ben, 9102, "B0")) == "PurchaseGranted" and DS.Get(ben).PendingGrants.B0 ~= nil, "(dette de 24 h)")
	Shield.GrantFor = realGrant
	local isOn = Shield.IsOn
	Shield.IsOn = function()
		return false
	end
	check(decision(receipt(ben, 9101, "B1"), 3) == "NotProcessedYet", "coupé : reçu laissé à Roblox")
	advance(200)
	check(untilOf(ben) == nil and DS.Get(ben).Purchases.B1 == nil and DS.Get(ben).PendingGrants.B0 ~= nil, "200 s coupé : rien ne s'écoule, dette gardée")
	Shield.IsOn = isOn
	check(decision(receipt(ben, 9101, "B1")) == "PurchaseGranted", "rallumé : reçu rappelé, accepté")
	advance(70)
	local benUntil = untilOf(ben)
	check(left(ben) > 89900 and left(ben) <= 90000 and pendingCount(ben) == 0, `1 h et 24 h entières (reste {left(ben)} s)`)
	check(shopOf(ben):GetAttribute("BaseShieldUntil") == benUntil, "boutique protégée")
	check(decision(receipt(ben, 9101, "B1")) == "PurchaseGranted" and untilOf(ben) == benUntil, "reçu rejoué : rien de plus")
	leave(ben)
	ben = join("Ben", nil, ben.UserId)
	advance(70)
	check(untilOf(ben) == benUntil, "autre serveur : rien de plus")
end
summary(`banc bouclierachat {PASS}`)
