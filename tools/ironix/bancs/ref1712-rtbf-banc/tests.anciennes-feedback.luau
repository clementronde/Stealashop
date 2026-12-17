-- Banc ref1712-rtbf, partie « anciennes clés, boîte aux lettres » (lot REF-1712, D5). Lu APRÈS l'en-tête du test F du banc
-- rtbf (faux Roblox, vrai FeedbackService, fresh(), player(), env.store), jusqu'à son contrôle de Config/Features exclu.
-- Données de la PROD d'avant (clés de jour de Feedback_v1 écrites avec un uid) déjà là quand l'interrupteur s'allume :
--   A1 le message du jour s'ajoute à la clé du jour d'avant, sans uid ; les entrées d'avant restent telles quelles (uid compris),
--      Lost et Trimmed gardés ; la clé de la veille n'est ni relue pour écrire ni réécrite ; une seule écriture ;
--   A2 Latest relit les deux (la nouvelle, puis l'ancienne) ;
--   A3 coupé : comme avant (uid écrit), mêmes anciennes entrées gardées.
-- Attentes en littéraux.
local TODAY, YESTERDAY = "2026-12-11", "2026-12-10"
local function old()
	return {
		[TODAY] = { Entries = { { t = now - 50, uid = 101, v = 2100, zone = 2, job = "old-job", text = "Old entry with uid" } }, Lost = 2, Trimmed = 1 },
		[YESTERDAY] = { Entries = { { t = now - 3600, uid = 102, v = 2100, zone = 1, job = "old-job", text = "Yesterday entry" } }, Lost = 0, Trimmed = 0 },
	}
end
local function same(a, b)
	return a ~= nil and b ~= nil and a.t == b.t and a.uid == b.uid and a.v == b.v and a.zone == b.zone and a.job == b.job and a.text == b.text
end

for _, rtbf in { true, false } do
	local tag = if rtbf then "allumé" else "coupé"
	local service = fresh(rtbf)
	env.store = old()
	local before = old()
	check(service.Submit(player(501), "New message after the switch") == "Sent", `A {tag} : message envoyé`)
	service.FlushLog()
	local day = env.store[TODAY]
	check(env.updateCalls == 1, `A1 {tag} : une seule écriture (la clé du jour), {env.updateCalls}`)
	check(day ~= nil and #day.Entries == 2 and same(day.Entries[1], before[TODAY].Entries[1]), `A1 {tag} : l'entrée d'avant gardée telle quelle, uid 101 compris`)
	check(day ~= nil and day.Lost == 2 and day.Trimmed == 1, `A1 {tag} : Lost et Trimmed d'avant gardés`)
	local new = day and day.Entries[2]
	if rtbf then
		check(new ~= nil and new.uid == nil and new.text == "New message after the switch", "A1 allumé : nouvelle entrée sans uid")
	else
		check(new ~= nil and new.uid == 501, "A3 coupé : nouvelle entrée avec uid, comme avant")
	end
	check(same(env.store[YESTERDAY].Entries[1], before[YESTERDAY].Entries[1]) and #env.store[YESTERDAY].Entries == 1, `A1 {tag} : clé de la veille intacte`)
	local keys = {}
	for key in env.store do
		table.insert(keys, key)
	end
	table.sort(keys)
	check(table.concat(keys, ",") == "2026-12-10,2026-12-11", `A1 {tag} : aucune autre clé écrite ({table.concat(keys, ",")})`)
	local latest = service.Latest(10)
	local texts = {}
	for _, e in latest do
		table.insert(texts, e.text)
	end
	check(table.find(texts, "Old entry with uid") ~= nil and table.find(texts, "Yesterday entry") ~= nil and table.find(texts, "New message after the switch") ~= nil,
		`A2 {tag} : Latest relit l'ancienne et la nouvelle ({table.concat(texts, " | ")})`)
end

print(`banc ref1712-rtbf anciennes-feedback : {checks} vérification(s), {fails} échec(s)`)
