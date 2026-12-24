---------------------------------------------------------------- luckpaliers, partie serveur (L-1035)
-- Vrai MonetizationService sur le faux Roblox de catalogue950 (préambule : pre.serveur.luau), interrupteurs du fichier.
--   dev   jeu DEV, Ids du DEV : achat d'un palier confirmé par Roblox, retour, caisse payante achetée avec ×4 puis ×64 ; essai
--         gratuit du ×64 puis sa fin ; achat pendant une panne de Roblox ;
--   prod  jeu PROD : paliers à l'Id 0 : rien demandé, rien vendu, rien donné, aucune erreur.
local DEV = LP_PASS == "dev"
local LUCK = { DoubleLuck = 2130140397, LuckTier4 = 2129664133, LuckTier8 = 2132982867, LuckTier16 = 2133316304, LuckTier32 = 2133000655, LuckTier64 = 2133250349 }
local TIERS = { "LuckTier4", "LuckTier8", "LuckTier16", "LuckTier32", "LuckTier64" }
local LuckP3 = sharedModule("LuckP3")
local function luck(player) -- Luck d'un colis de rayon, comme startReveal
	return LuckP3.Boosts(OpenLuck.P3Parts(player))
end
-- GetPassOwnershipAsync de Roblox : Owned = acheté (MARKET.owns), Active seul = essai en cours (TRIAL), erreur = panne (DOWN).
local TRIAL, DOWN = {}, {}
local ownsBefore = MarketplaceStub.UserOwnsGamePassAsync
function MarketplaceStub.UserOwnsGamePassAsync(self, userId, passId)
	return ownsBefore(self, userId, passId) or (TRIAL[userId] ~= nil and TRIAL[userId][passId] == true) -- vrai pendant un essai, comme Roblox
end
function MarketplaceStub.GetPassOwnershipAsync(_self, player, passId)
	taskLib.wait(0.1)
	if DOWN[player.UserId] then
		error("HTTP 500", 0)
	end
	local list, trial = MARKET.owns[player.UserId], TRIAL[player.UserId]
	local owned = list ~= nil and list[passId] == true
	return { Owned = owned, Active = owned or (trial ~= nil and trial[passId] == true) }
end
local function kept(player, key) -- possession gardée dans le profil : true, « Unsure » (doute) ou nil
	local passes = dataOf(player).Monetization.Passes
	return if passes then passes[key] else nil
end
check(sharedModule("Config/ProductIds").IsDev == DEV, `jeu {if DEV then "DEV" else "PROD"}`)
if DEV then
	section("achat des paliers, un par un")
	MARKET.owns[301] = { [LUCK.DoubleLuck] = true }
	local ana = join("Ana", newProfile8(), 301)
	advance(3)
	check(luck(ana) == 2, `Ana, ×2 Luck : colis ×{luck(ana)}`)
	for index, key in TIERS do
		local factor = 2 ^ (index + 1)
		-- Signal d'achat sans possession chez Roblox (client tricheur) : rien.
		finishPassPurchase(ana, LUCK[key], true)
		advance(8)
		check(MS.HasPass(ana, key) == false and luck(ana) == factor / 2, `{key}, signal sans possession confirmée : refusé (×{luck(ana)})`)
		MARKET.owns[301][LUCK[key]] = true
		finishPassPurchase(ana, LUCK[key], true)
		advance(3)
		check(ana:GetAttribute("Pass" .. key) == true and luck(ana) == factor, `{key} acheté : colis ×{luck(ana)}, le plus haut seul`)
		check(kept(ana, key) == true and ana:GetAttribute("PassTrial" .. key) == nil, `{key} : achat confirmé par Roblox, gardé dans le profil ({tostring(kept(ana, key))})`)
		check(count(ana, `×{factor} Luck unlocked!`) == 1, `message « ×{factor} Luck unlocked! » une fois`)
	end
	leave(ana)
	advance(2)
	local back = join("Ana", newProfile8(), 301)
	advance(3)
	check(luck(back) == 64, `retour : ×{luck(back)}`)
	back:SetAttribute("PaidRandomItems", "restricted")
	check(luck(back) == 1, "compte restreint : ×1")
	back:SetAttribute("PaidRandomItems", "allowed")

	section("caisse payante : ×4 et ×64 comptent en entier")
	MARKET.owns[312] = { [LUCK.LuckTier4] = true }
	local cam = join("Cam", newProfile8(), 312)
	advance(3)
	local function crates(player, tag, packs) -- objets de caisse reçus par CES achats
		local before = {}
		for uid in dataOf(player).Items do
			before[uid] = true
		end
		local granted = 0
		for index = 1, packs do
			local entry = receipt(player, 3744400495, `{tag}-{index}`)
			settle(entry, 10)
			granted += if tostring(entry.decision) == tostring(GRANTED) or (type(entry.decision) == "table" and entry.decision.Name == "PurchaseGranted") then 1 else 0
		end
		check(granted == packs, `{tag} : {granted} reçus ×10 accordés sur {packs}`)
		local seen, n = {}, 0
		for uid, entry in dataOf(player).Items do
			if not before[uid] and type(entry) == "table" and type(entry.Id) == "string" and string.find(entry.Id, "^Exclusive_") then
				seen[entry.Id] = (seen[entry.Id] or 0) + 1
				n += 1
			end
		end
		return seen, n
	end
	local function share(label, seen, n, want)
		local ok, got = true, {}
		for id, percent in want do
			local p = percent / 100
			local part = (seen[id] or 0) / n
			ok = ok and (if percent == 0 then part == 0 else math.abs(part - p) <= 4 * math.sqrt(p * (1 - p) / n))
			table.insert(got, string.format("%s %.1f", string.gsub(id, "Exclusive_", ""), 100 * part))
		end
		check(ok, `{label}, {n} objets : {table.concat(got, ", ")}`)
	end
	local seen, n = crates(cam, "LP4", 60)
	share("×4", seen, n, { Exclusive_DiscoBall = 0, Exclusive_GoldenGramophone = 40, Exclusive_CrystalSkull = 40, Exclusive_NeonJukebox = 16, Exclusive_GoldenPlanet = 4 })
	seen, n = crates(back, "LP64", 60)
	share("×64", seen, n, { Exclusive_DiscoBall = 0, Exclusive_GoldenGramophone = 0, Exclusive_CrystalSkull = 0, Exclusive_NeonJukebox = 36, Exclusive_GoldenPlanet = 64 })

	section("essai gratuit du ×64, puis sa fin")
	MARKET.owns[313] = { [LUCK.DoubleLuck] = true }
	local dan = join("Dan", newProfile8(), 313)
	advance(3)
	TRIAL[313] = { [LUCK.LuckTier64] = true }
	finishPassPurchase(dan, LUCK.LuckTier64, true)
	advance(3)
	check(luck(dan) == 64 and dan:GetAttribute("PassTrialLuckTier64") == true, `essai : colis ×{luck(dan)}, marqué comme un essai`)
	check(kept(dan, "LuckTier64") == nil and kept(dan, "DoubleLuck") == true, "essai : jamais gardé dans le profil, la ×2 payée si")
	seen, n = crates(dan, "ESSAI", 20)
	share("pendant l'essai", seen, n, { Exclusive_DiscoBall = 0, Exclusive_GoldenGramophone = 0, Exclusive_CrystalSkull = 0, Exclusive_NeonJukebox = 36, Exclusive_GoldenPlanet = 64 })
	TRIAL[313] = nil -- fin de l'essai : Roblox n'envoie aucun signal, le serveur relit (60 s, puis 10 s)
	advance(90, 0.5)
	check(dan:GetAttribute("PassLuckTier64") == nil and dan:GetAttribute("PassTrialLuckTier64") == nil and luck(dan) == 2, `essai fini : PassLuckTier64 retiré, colis ×{luck(dan)}`)
	seen, n = crates(dan, "APRES", 60)
	share("essai fini, de nouveau ×2", seen, n, { Exclusive_DiscoBall = 20, Exclusive_GoldenGramophone = 50, Exclusive_CrystalSkull = 20, Exclusive_NeonJukebox = 8, Exclusive_GoldenPlanet = 2 })

	section("achat pendant une panne de Roblox")
	MARKET.owns[314] = { [LUCK.DoubleLuck] = true }
	local eva = join("Eva", newProfile8(), 314)
	advance(3)
	DOWN[314] = true
	MARKET.owns[314][LUCK.LuckTier4] = true
	finishPassPurchase(eva, LUCK.LuckTier4, true)
	advance(1)
	check(luck(eva) == 4, `panne : l'acheteur a son ×4 tout de suite (×{luck(eva)})`)
	advance(90, 0.5)
	check(luck(eva) == 4 and kept(eva, "LuckTier4") == "Unsure" and eva:GetAttribute("PassTrialLuckTier4") == nil, `panne qui dure : ×{luck(eva)}, noté comme un doute ({tostring(kept(eva, "LuckTier4"))}), pas un essai`)
	DOWN[314] = nil
	advance(90, 0.5)
	check(luck(eva) == 4 and kept(eva, "LuckTier4") == true and count(eva, "×4 Luck unlocked!") == 1, `Roblox répond : achat confirmé ({tostring(kept(eva, "LuckTier4"))}), un seul message`)
else
	section("paliers pas créés en PROD")
	MARKET.owns[303] = { [0] = true, [2130518376] = true }
	for _, id in LUCK do
		MARKET.owns[303][id] = true -- Ids du DEV : inconnus de ce jeu
	end
	local zed = join("Zed", newProfile8(), 303)
	advance(3)
	check(luck(zed) == 2 and MS.HasPass(zed, "DoubleLuck"), `×2 Luck PROD : ×{luck(zed)}`)
	finishPassPurchase(zed, 0, true)
	for _, id in LUCK do
		finishPassPurchase(zed, id, true)
	end
	advance(5)
	for _, key in TIERS do
		check(Mon.PassByKey[key].Id == 0 and Mon.PassByKey[key].Ready == false and MS.HasPass(zed, key) == false and zed:GetAttribute("Pass" .. key) == nil, `{key} : Id 0, pas en vente, jamais donné`)
	end
	check(luck(zed) == 2, `toujours ×{luck(zed)}`)
	local asked = {}
	for _, call in MARKET.ownsCalls do
		asked[call.passId] = true
	end
	check(asked[0] == nil and asked[LUCK.LuckTier4] == nil and asked[2130518376] == true, "possession demandée pour la ×2 PROD, jamais pour l'Id 0")
end
check(#MARKET.prompts == 0, "aucune fenêtre d'achat ouverte par le serveur")
check(not logHas("ERREUR"), "aucune erreur")
summary(`luckpaliers serveur {LP_PASS}`)
