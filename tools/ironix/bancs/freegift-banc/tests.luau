--!nocheck
-- Banc freegift (Cantin, 12/12 ; Features.GroupGiftClaim) : vrais GroupGiftService, RewardService, DataService, Shared/OpenLuck
-- et ChanceDetails sur le harnais du banc j2j7. Scénarios : claim, auto, off (voir run.sh).
-- « Quelle régression passerait encore au vert ? » couvert ici : cadeau donné sans être membre, ou sur une appartenance
-- gardée en mémoire au lieu d'une relecture au CLAIM ; groupe illisible pris pour « membre » ; cadeau donné deux fois
-- (deuxième CLAIM, reconnexion, ancien don automatique déjà reçu) ; colis donné en plus (ou don automatique encore actif) ;
-- chance ×2 additionnée au lieu de multipliée, oubliée par Combine ou par ChanceDetails ; temps perdu à la reconnexion ou
-- décompté hors ligne ; chance jamais finie ; valeur abîmée du profil non bornée ; interrupteur coupé qui ne revient pas
-- exactement au don automatique d'avant ; GroupJoinGift coupé qui donne quand même.

if SOURCES["server/Services/GroupGiftService.luau"] == nil then
	print(`scénario freegift-{SCENARIO} : SAUTÉ, GroupGiftService absent : 0 vérification(s), 0 échec(s)`)
	return
end

REPUBLISHED = {}
SOURCES["stub/PlayerTitleService"] = [==[
local PlayerTitleService = {}
function PlayerTitleService.Republish(player)
	table.insert(REPUBLISHED, player)
end
return PlayerTitleService
]==]
moduleScript(SERVICES, "PlayerTitleService", "stub/PlayerTitleService")
moduleScript(SERVICES, "GroupGiftService", "server/Services/GroupGiftService.luau")

advance(1000)
startServer()
days(10)
local Features = sharedModule("Config/Features")
local OpenLuck = sharedModule("OpenLuck")
local ChanceDetails = sharedModule("ChanceDetails")
local GIFT = Rewards.GroupGift
local CLAIM = GIFT.Claim
local MSG = CLAIM.Messages

local function freshProfile(ref)
	local data = newProfile8()
	data.Tutorial = { Step = 13, Done = true }
	data.Lifetime = { Heists = 0, Steals = 0, Defenses = 0, PlaySeconds = 0 }
	data.BestHeistZone = ref
	return data
end
local function wait(seconds)
	advance(seconds, 0.5)
end
local function claim(p)
	advance(1.05) -- ClaimGroupGift : 1 appel par seconde au plus (Net)
	fireAs(p, "ClaimGroupGift")
	flush()
	advance(0.1)
end
local function serverNow()
	return Workspace:GetServerTimeNow()
end
local function luckLeft(p)
	local endsAt = p:GetAttribute(OpenLuck.GiftEndsAtAttribute)
	return if type(endsAt) == "number" then endsAt - serverNow() else 0
end
local function near(a, b, tolerance)
	return type(a) == "number" and math.abs(a - b) <= (tolerance or 2)
end

section("config")
check(Features.GroupGiftClaimDev == true, "GroupGiftClaimDev allumé (jeu DEV)")
check(CLAIM.Factor == 2 and CLAIM.Seconds == 1800, "cadeau : ×2 pendant 30 min (Cantin 12/12)")
check(CLAIM.RewardText == "×2 LUCK · 30 MIN", "RewardLabel V0")
check(OpenLuck.GiftAttribute == "GiftLuck" and OpenLuck.GiftEndsAtAttribute == "GiftLuckEndsAt", "attributs GiftLuck / GiftLuckEndsAt")
check(DataService.NewData().GroupGiftLuckLeft == 0 and DataService.NewData().GroupGift == false, "gabarit : GroupGift false, GroupGiftLuckLeft 0")

section("formule : la part Gift multiplie tout")
do
	local parts = { Table = 4, Event = 1.5, Server = 2, Skill = 1.2, Personal = 3 }
	local base = OpenLuck.Combine(parts)
	local withGift = table.clone(parts)
	withGift.Gift = 2
	check(near(OpenLuck.Combine(withGift), base * 2, 1e-9), `Combine × 2 avec Gift = 2 ({base} → {OpenLuck.Combine(withGift)}, additif = {tostring(OpenLuck.Additive)})`)
	local bad = table.clone(parts)
	bad.Gift = 0 / 0
	check(OpenLuck.Combine(bad) == base, "Gift illisible (NaN) : ×1")
	bad.Gift = 0.5
	check(OpenLuck.Combine(bad) == base, "Gift sous ×1 : ×1")
	check(OpenLuck.Bought({ Server = 2, Skill = 1.2, Personal = 3 }) == OpenLuck.Bought({ Server = 2, Skill = 1.2, Personal = 3, Gift = 2 }), "Bought ne compte pas Gift (table du ×N inchangée)")
	if OpenLuck.Additive then
		-- ×3 Luck et ×2 Server s'additionnent (×5), le cadeau multiplie : ×10 (pas ×7).
		check(OpenLuck.Combine({ Table = 1, Server = 2, Personal = 3, Gift = 2 }) == 10, "additif : (×3 + ×2) × 2 = ×10, pas ×7")
	end
end


if SCENARIO == "claim" then
	section("pas membre : CLAIM refusé")
	do
		local calls = GROUP_CALLS
		local p = join("Visiteur", freshProfile(2), 3001)
		local keys = itemKeys(p)
		check(p:GetAttribute(CLAIM.ClaimedAttribute) == false, "chargé : GroupGiftClaimed = false")
		wait(GIFT.FirstDelay + 1)
		check(GROUP_CALLS == calls + 1 and p:GetAttribute(CLAIM.MemberAttribute) == false, "lecture pour la page : GroupGiftMember = false")
		check(#notifies(p, GIFT.Messages.Invite) == 0, "pas d'invitation automatique (« Like the game… »)")
		claim(p)
		check(GROUP_CALLS == calls + 2, "CLAIM : groupe relu tout de suite")
		check(#notifies(p, MSG.NotMember) == 1, "CLAIM : message « join the group first »")
		check(dataOf(p).GroupGift ~= true and p:GetAttribute(OpenLuck.GiftAttribute) == nil and OpenLuck.GiftFactorOf(p) == 1, "rien noté, pas de chance")
		section("membre en jeu : CLAIM accepté tout de suite, une seule fois")
		GROUP_MEMBERS[3001] = true -- rejoint le groupe ; la lecture de la page (RecheckSeconds) n'a pas encore eu lieu
		claim(p)
		check(GROUP_CALLS == calls + 3, "relu au CLAIM (pas l'ancienne réponse)")
		check(dataOf(p).GroupGift == true and p:GetAttribute(CLAIM.ClaimedAttribute) == true, "GroupGift = true, GroupGiftClaimed = true")
		check(p:GetAttribute(OpenLuck.GiftAttribute) == 2 and near(luckLeft(p), 1800), `chance ×2 pour 1800 s (reste {luckLeft(p)})`)
		check(near(dataOf(p).GroupGiftLuckLeft, 1800), "reste dans le profil")
		check(OpenLuck.GiftFactorOf(p) == 2, "OpenLuck.GiftFactorOf = 2")
		check(ChanceDetails.PartsOf(p).Gift == 2, "ChanceDetails.PartsOf : Gift = 2 (chances affichées)")
		check(#notifies(p, MSG.Claimed) == 1, "message de remerciement")
		check(#giftsSince(p, keys) == 0, "aucun colis donné (le cadeau est la chance)")
		claim(p)
		check(#notifies(p, MSG.Already) == 1 and GROUP_CALLS == calls + 3, "2e CLAIM : « already claimed », groupe pas relu")
		check(near(luckLeft(p), 1800 - 1.15, 2), "2e CLAIM : la chance ne repart pas")
		section("décompte en ligne, gardé à la reconnexion")
		wait(600)
		check(near(dataOf(p).GroupGiftLuckLeft, 1200, 3), `600 s de jeu : reste ~1200 s (profil : {dataOf(p).GroupGiftLuckLeft})`)
		leave(p)
		advance(2)
		check(p:GetAttribute(OpenLuck.GiftAttribute) == nil or p.Parent == nil, "parti")
		advance(3600) -- hors ligne : rien ne décompte
		p = join("Visiteur", nil, 3001)
		advance(1)
		check(dataOf(p).GroupGift == true and p:GetAttribute(CLAIM.ClaimedAttribute) == true, "reconnexion : cadeau toujours pris")
		check(near(luckLeft(p), 1200, 4) and p:GetAttribute(OpenLuck.GiftAttribute) == 2, `reconnexion après 1 h hors ligne : reste ~1200 s ({luckLeft(p)})`)
		claim(p)
		check(#notifies(p, MSG.Already) >= 1 and near(luckLeft(p), 1200, 6), "reconnexion : pas de 2e cadeau")
		wait(1210)
		check(p:GetAttribute(OpenLuck.GiftAttribute) == nil and p:GetAttribute(OpenLuck.GiftEndsAtAttribute) == nil, "fin : attributs retirés")
		check(OpenLuck.GiftFactorOf(p) == 1 and dataOf(p).GroupGiftLuckLeft == 0, "fin : ×1, reste 0")
		local before = GROUP_CALLS
		wait(GIFT.RecheckSeconds * 2)
		check(GROUP_CALLS == before and #giftsSince(p, keys) == 0, "pris : plus de lecture du groupe, jamais de colis")
		leave(p)
		advance(2)
		p = join("Visiteur", nil, 3001)
		advance(1)
		check(p:GetAttribute(OpenLuck.GiftAttribute) == nil and dataOf(p).GroupGift == true, "reconnexion après la fin : pas de chance, cadeau pris")
		leave(p)
	end

	section("ancien don automatique déjà reçu")
	do
		GROUP_MEMBERS[3002] = true
		local data = freshProfile(1)
		data.GroupGift = true -- colis reçu le 11/12 par le don automatique
		data.GroupGiftLuckLeft = nil -- profil d'avant le champ
		local calls = GROUP_CALLS
		local p = join("Ancien", data, 3002)
		local keys = itemKeys(p)
		check(p:GetAttribute(CLAIM.ClaimedAttribute) == true, "GroupGiftClaimed = true (ClaimedPill)")
		claim(p)
		check(#notifies(p, MSG.Already) == 1 and p:GetAttribute(OpenLuck.GiftAttribute) == nil, "CLAIM : déjà pris, pas de chance")
		wait(GIFT.FirstDelay + GIFT.RecheckSeconds + 1)
		check(GROUP_CALLS == calls and #giftsSince(p, keys) == 0, "groupe jamais lu, rien donné")
		leave(p)
	end

	section("membre dès l'arrivée, pas de don sans CLAIM")
	do
		GROUP_MEMBERS[3003] = true
		local p = join("Membre", freshProfile(3), 3003)
		local keys = itemKeys(p)
		wait(GIFT.FirstDelay + GIFT.RecheckSeconds * 2 + 1)
		check(p:GetAttribute(CLAIM.MemberAttribute) == true, "GroupGiftMember = true (CLAIM actif)")
		check(dataOf(p).GroupGift ~= true and #giftsSince(p, keys) == 0 and p:GetAttribute(OpenLuck.GiftAttribute) == nil, "rien donné sans CLAIM")
		GROUP_MEMBERS[3003] = nil -- a quitté le groupe entre-temps : le CLAIM relit
		claim(p)
		check(dataOf(p).GroupGift ~= true and #notifies(p, MSG.NotMember) == 1 and p:GetAttribute(CLAIM.MemberAttribute) == false, "quitté le groupe : refusé (pas l'ancienne réponse)")
		leave(p)
	end

	section("groupe illisible, tuto pas fini")
	do
		GROUP_MEMBERS[3004] = "fail"
		local p = join("Panne", freshProfile(1), 3004)
		advance(1)
		local calls = GROUP_CALLS
		fireAs(p, "ClaimGroupGift")
		flush()
		wait(GIFT.RetrySeconds * GIFT.ReadTries + 1)
		check(GROUP_CALLS == calls + GIFT.ReadTries, `GetGroupsAsync essayé ReadTries fois ({GROUP_CALLS - calls})`)
		check(#notifies(p, MSG.Unreadable) == 1 and dataOf(p).GroupGift ~= true and p:GetAttribute(OpenLuck.GiftAttribute) == nil, "illisible : message, rien noté (pas pris pour membre)")
		GROUP_MEMBERS[3004] = true
		claim(p)
		check(dataOf(p).GroupGift == true and p:GetAttribute(OpenLuck.GiftAttribute) == 2, "lisible ensuite : cadeau pris")
		leave(p)

		GROUP_MEMBERS[3005] = true
		local data = freshProfile(1)
		data.Tutorial = { Step = 3, Done = false }
		local q = join("Tuto", data, 3005)
		advance(1)
		local before = GROUP_CALLS
		claim(q)
		check(#notifies(q, MSG.TutorialFirst) == 1 and GROUP_CALLS == before and dataOf(q).GroupGift ~= true, "tuto pas fini : refusé, groupe pas lu")
		dataOf(q).Tutorial.Done = true
		claim(q)
		check(dataOf(q).GroupGift == true, "tuto fini : pris")
		leave(q)
	end

	section("valeur abîmée du profil")
	do
		local data = freshProfile(1)
		data.GroupGift = true
		data.GroupGiftLuckLeft = 1e9
		local p = join("Abime", data, 3006)
		advance(1)
		check(near(luckLeft(p), 1800, 3), `reste borné à 1800 s ({luckLeft(p)})`)
		leave(p)
		local data2 = freshProfile(1)
		data2.GroupGift = true
		data2.GroupGiftLuckLeft = 0 / 0
		local q = join("Nan", data2, 3007)
		advance(1)
		check(q:GetAttribute(OpenLuck.GiftAttribute) == nil and dataOf(q).GroupGiftLuckLeft == 0, "NaN : aucune chance, remis à 0")
		leave(q)
	end
elseif SCENARIO == "cache" then
	-- Audit 13/12 (X2, Features.GroupGiftClaimCache) : un CLAIM refusé garde sa réponse 10 s ; sinon une lecture par clic.
	-- Attentes en littéraux : 1 lecture pour 3 clics, puis 1 de plus après 10 s, puis le cadeau donné une fois.
	section("CLAIM refusé répété : une seule lecture du groupe")
	do
		local p = join("Cache", freshProfile(2), 3301)
		local keys = itemKeys(p)
		wait(GIFT.FirstDelay + 1) -- lecture de la page faite
		local calls = GROUP_CALLS
		claim(p)
		claim(p)
		claim(p)
		check(GROUP_CALLS == calls + 1, `3 CLAIM refusés de suite : 1 seule lecture ({GROUP_CALLS - calls})`)
		check(#notifies(p, MSG.NotMember) == 3, "le joueur reçoit le même message à chaque clic")
		check(dataOf(p).GroupGift ~= true and #giftsSince(p, keys) == 0, "rien donné, rien noté")
		wait(10)
		claim(p)
		check(GROUP_CALLS == calls + 2, `après 10 s : le groupe est relu ({GROUP_CALLS - calls})`)
		GROUP_MEMBERS[3301] = true
		wait(10)
		claim(p)
		check(GROUP_CALLS == calls + 3 and dataOf(p).GroupGift == true and OpenLuck.GiftFactorOf(p) == 2, "devenu membre : relu, cadeau donné")
		claim(p)
		check(#notifies(p, MSG.Already) == 1 and GROUP_CALLS == calls + 3, "2e CLAIM : déjà pris, pas de lecture")
		leave(p)
	end
elseif SCENARIO == "auto" then
	section("GroupGiftClaim coupé : don automatique d'avant")
	do
		GROUP_MEMBERS[3101] = true
		local p = join("Auto", freshProfile(4), 3101)
		local keys = itemKeys(p)
		wait(GIFT.FirstDelay + 1)
		local got = giftsSince(p, keys)
		check(#got == 1 and got[1].entry.Zone == 4, "colis de la meilleure zone donné tout seul")
		check(dataOf(p).GroupGift == true and #notifies(p, GIFT.Messages.Thanks) == 1, "GroupGift = true, message d'avant")
		check(p:GetAttribute(OpenLuck.GiftAttribute) == nil and p:GetAttribute(CLAIM.ClaimedAttribute) == nil, "pas de chance, pas d'attribut du CLAIM")
		check(ReplicatedStorage.Remotes:FindFirstChild("ClaimGroupGift") ~= nil, "remote déclaré (Net) mais pas branché")
		fireAs(p, "ClaimGroupGift")
		flush()
		advance(1)
		check(#notifies(p, MSG.Already) == 0 and #notifies(p, MSG.Claimed) == 0, "CLAIM sans effet")
		leave(p)
		local q = join("AutoNon", freshProfile(1), 3102)
		wait(GIFT.FirstDelay + 1)
		check(#notifies(q, GIFT.Messages.Invite) == 1, "pas membre : invitation d'avant")
		leave(q)
	end
else
	section("GroupJoinGift coupé : rien")
	do
		GROUP_MEMBERS[3201] = true
		local calls = GROUP_CALLS
		local p = join("Coupe", freshProfile(1), 3201)
		local keys = itemKeys(p)
		wait(GIFT.FirstDelay + GIFT.RecheckSeconds + 1)
		fireAs(p, "ClaimGroupGift")
		flush()
		advance(1)
		check(GROUP_CALLS == calls and #giftsSince(p, keys) == 0 and dataOf(p).GroupGift ~= true, "groupe jamais lu, rien donné ni noté")
		check(p:GetAttribute(OpenLuck.GiftAttribute) == nil and p:GetAttribute(CLAIM.ClaimedAttribute) == nil and #notifies(p, MSG.Claimed) == 0 and #notifies(p, GIFT.Messages.Invite) == 0, "aucun attribut ; aucun message du cadeau")
		leave(p)
	end
end

summary(`scénario freegift-{SCENARIO}`)
