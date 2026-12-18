-- Exploration (rayons) : famille K(beta, cap) contre la règle publiée (StockOdds), rayon seul (contenu = ancien sans boost).
local function shelfMean(zone, boxes)
	return mean(build2(zone, boxes, shared(REF), EFFECTS))
end
local function boxesK(zone, fS, beta, cap)
	local odds = ShelfBoxes.ZoneOdds[zone]
	local total, out = 0, {}
	for _, r in RAR do
		local w = odds[r.Id] or 0
		if w > 0 then
			w *= fS ^ (beta * math.min(r.Order - LOW[zone], cap))
			table.insert(out, { id = r.Id, order = r.Order, q = w })
			total += w
		end
	end
	for _, b in out do
		b.q /= total
	end
	return out
end
for _, zone in ZONES do
	local base = shelfMean(zone, zoneBoxes(zone, 1))
	local line = "zone " .. zone .. " PROD :"
	for _, fS in { 2, 4, 8 } do
		local bx = zoneBoxes(zone, fS)
		line ..= string.format(" x%d %.2f (basse %.0f %%, haute %.4f %%)", fS, shelfMean(zone, bx) / base, bx[1].q * 100, bx[#bx].q * 100)
	end
	print(line)
	for _, cand in { { 1.1, 2 }, { 1.1, 1.5 }, { 1.2, 1.5 }, { 1.05, 2 } } do
		local l = string.format("   K(%.2f, %.1f) :", cand[1], cand[2])
		for _, fS in { 2, 4, 8 } do
			local bx = boxesK(zone, fS, cand[1], cand[2])
			l ..= string.format(" x%d %.2f (basse %.0f %%, haute %.4f %%)", fS, shelfMean(zone, bx) / base, bx[1].q * 100, bx[#bx].q * 100)
		end
		print(l)
	end
end
end
