-- Banc mobileperf (Cantin 18/12, Features.MobilePerfLite) : vrai Shared/PerfLite (assemblé avant ce fichier, FEATURES posé
-- par run.sh depuis la copie de Config/Features). Attentes en littéraux (repère caméra, tanH = tanV = 1 : 90°).
local total, failed = 0, 0
local function check(ok: boolean, text: string)
	total += 1
	if not ok then
		failed += 1
		print("ÉCHEC " .. text)
	end
end
local on = PerfLite.On()
check(on == EXPECT_ON, `On() = {on}, attendu {EXPECT_ON}`)
local function hidden(x, y, depth, r)
	return PerfLite.Hidden(on, x, y, depth, r, 1, 1)
end
-- Dans le champ : jamais sauté (allumé comme coupé).
check(hidden(0, 0, 50, 8) == false, "droit devant : animé")
check(hidden(55, 0, 50, 8) == false, "bord droit, rayon qui déborde dans le champ (55 < 50 + 8·1,414) : animé")
check(hidden(0, -40, 50, 8) == false, "en bas du champ : animé")
check(hidden(0, 0, -5, 8) == false, "derrière mais la sphère touche la caméra : animé")
-- Hors du champ : sauté seulement allumé ; coupé = comme avant (toujours animé).
check(hidden(0, 0, -50, 8) == EXPECT_ON, "derrière la caméra : en pause si allumé")
check(hidden(100, 0, 50, 8) == EXPECT_ON, "à droite hors champ : en pause si allumé")
check(hidden(0, 70, 50, 8) == EXPECT_ON, "au-dessus hors champ : en pause si allumé")
-- Reprise : la même sphère revenue devant est animée à l'appel suivant.
check(hidden(0, 0, -50, 8) == EXPECT_ON and hidden(0, 0, 50, 8) == false, "retour dans le champ : reprise immédiate")
print(`{total} vérification(s), {failed} échec(s)`)
