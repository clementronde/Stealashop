-- Attentes écrites à la main d'après la note de Clément (docs/claude/notes/2026-12-22_arrivee_casse_chargement.md), les marqueurs
-- de l'animation publiée et le film ; positions de caméra calculées à part (placer() du film refait en Python), en littéraux.
local checks, fails = 0, 0
local function check(cond, label, detail)
	checks += 1
	if not cond then
		fails += 1
		print("ÉCHEC " .. label .. (if detail ~= nil then " (" .. tostring(detail) .. ")" else ""))
	elseif VERBOSE then
		print("ok    " .. label)
	end
end
local function near(a, b, tolerance) return type(a) == "number" and math.abs(a - b) <= (tolerance or 0.01) end
local function close3(v, x, y, z, tolerance) return near(v.X, x, tolerance) and near(v.Y, y, tolerance) and near(v.Z, z, tolerance) end
local function str3(v) return string.format("%.3f, %.3f, %.3f", v.X, v.Y, v.Z) end

-- Avance jusqu'au début de la séquence (caméra prise) ; rend l'heure, nil si elle n'a pas commencé avant `limit`.
local function untilStart(w, limit)
	while NOW < limit do
		advance(FRAME)
		if w.camera.CameraType == "CameraType.Scriptable" then return NOW end
	end
	return nil
end
-- Avance jusqu'au milieu du demi-tour : champ 55, celui du film à l'image 99.
local function untilMiddle(w)
	while w.camera.FieldOfView < 55 and #w.done == 0 do advance(FRAME) end
	return NOW
end
local function at(t) if t > NOW then advance(t - NOW) end end
local function shard(w, name) return w.shardsOf:FindFirstChild(name) end
local function screenOf(w) return w.playerGui:FindFirstChild("UI_Loading") end
local function centre(g) return g.Position.X.Scale + 0.02, g.Position.Y.Scale + 0.05 end
local function fired(w, name)
	local n, t = 0, nil
	for _, f in w.fired do if f.name == name then n, t = n + 1, f.t end end
	return n, t
end
local function copyIn(w) return w.Workspace:FindFirstChild("LoadingBreakCopy") end

-- Le joueur est dans le jeu : une seule fois LoadingDone, contrôles, HUD, caméra et vrai personnage rendus, rien qui traîne.
local function delivered(w, label, noCamera)
	check(#w.done == 1 and w.done[1].v == true, label .. " : LoadingDone une seule fois", #w.done)
	local last = w.controls[#w.controls]
	check(last ~= nil and last.on == true, label .. " : contrôles rendus")
	check(w.camera.CameraType == "CameraType.Custom", label .. " : caméra de jeu", w.camera.CameraType)
	check(near(w.camera.FieldOfView, 70), label .. " : champ 70", w.camera.FieldOfView)
	check(#w.mask == 0 or w.mask[#w.mask].on == false, label .. " : HUD rendu")
	check(next(w.binds) == nil, label .. " : plus rien à chaque image")
	check(copyIn(w) == nil, label .. " : copie retirée")
	check(screenOf(w) == nil, label .. " : écran parti")
	local c = w.player.Character
	if c then
		local visible = c.Head.LocalTransparencyModifier == 0 and c.Head.face.LocalTransparencyModifier == 0 and c.LowerTorso.LocalTransparencyModifier == 0
		check(visible and c.Head.BB_Name.Enabled and c.Head.Trail.Enabled, label .. " : vrai personnage visible")
	end
	check(ERRORS == 0, label .. " : aucune erreur", ERRORS)
end

-- 1. Première visite, téléphone 844 × 390 ------------------------------------------------------------------------
do
	local w = launch({ seen = false })
	w.shardsOf = nil
	at(2.95)
	check(w.camera.CameraType == "CameraType.Custom", "avant 90 % : pas de casse")
	check(w.playerGui.UI_Loading.Root.SkipButton.Visible == false, "avant : SKIP caché (moins de 5 s)")
	check(w.playerGui.UI_Loading.Root:FindFirstChild("Shards") == nil, "avant : vitre hors de l'écran")
	local t0 = untilStart(w, 6)
	-- 100 assets (99 images et l'animation) par lots de 20 : 0,7 + 0,06 par lot ; 0,94 au 4e lot, fini à 3 s.
	check(t0 ~= nil and t0 >= 3 and t0 <= 3.2, "la casse part à 90 %", t0)
	local root = screenOf(w).Root
	w.shardsOf = root.Shards
	check(root.SkipButton.Visible, "SKIP visible dès le début, avant 5 s")
	check(root.Hero.Visible and root.BackgroundTransparency == 0 and not root.Shards.Visible, "début : écran encore entier")
	check(#w.done == 0, "début : LoadingDone pas encore")
	check(w.mask[1] and w.mask[1].on and w.mask[1].key == "LoadingBreak" and w.mask[1].kept == 0, "HUD caché par HudMask")
	-- Caméra : personnage à (100 ; 3 ; 50) tourné vers -Z ; centre 1,6 derrière lui (z = 51,6) ; 16,348 devant, 2,883 à droite.
	check(close3(w.camera.CFrame.Position, 102.8826, 3.2, 35.2522), "caméra de face, 10 degrés sur le côté", str3(w.camera.CFrame.Position))
	check(near(w.camera.FieldOfView, 40), "champ 40 au départ")
	check(close3(w.camera.Focus.Position, 100, 2.9, 51.6), "vise le joueur à mi-hauteur", str3(w.camera.Focus.Position))
	-- La zone est demandée devant et derrière (16,6 et 12,5 studs), en plus de celle du chargement.
	local front, back = false, false
	for _, s in w.streams do
		front = front or close3(s.pos, 100, 3, 33.4) and s.t < t0
		back = back or close3(s.pos, 100, 3, 62.5) and s.t < t0
	end
	check(front and back, "zone demandée devant et derrière avant de commencer")
	-- La copie : l'avatar tel quel, et rien d'autre ; locale, sans collision.
	local copy = copyIn(w)
	check(copy ~= nil and copy:FindFirstChild("Shirt") and copy:FindFirstChild("Hair") and copy.Head:FindFirstChild("face"), "copie : vêtements, accessoires, visage")
	check(copy:FindFirstChild("Animate") == nil and copy:FindFirstChild("Bat") == nil and copy:FindFirstChild("CarriedItem") == nil and copy.Head:FindFirstChild("BB_Name") == nil and copy.Head:FindFirstChild("Trail") == nil, "copie : ni animation de marche, ni outil, ni objet porté, ni panneau, ni traînée")
	check(copy.Head:FindFirstChild("Cheveux") == nil, "copie : aucun script, même dans une pièce")
	check(#copy._tags == 0, "copie : aucun tag")
	check(copy.HumanoidRootPart.Anchored and not copy.LowerTorso.Anchored and not copy.Head.CanCollide and not copy.Head.CanQuery and not copy.Head.CanTouch, "copie : seule la racine est ancrée, aucune collision")
	check(copy.Humanoid.DisplayDistanceType == "HumanoidDisplayDistanceType.None" and copy.Humanoid.HealthDisplayType == "HumanoidHealthDisplayType.AlwaysOff" and copy.Humanoid.EvaluateStateMachine == false, "copie : ni nom ni barre de vie")
	check(w.character.Archivable == false, "vrai personnage : Archivable remis")
	local c = w.character
	check(c.Head.LocalTransparencyModifier == 1 and c.Head.face.LocalTransparencyModifier == 1 and not c.Head.BB_Name.Enabled and not c.Head.Trail.Enabled, "vrai personnage caché")
	check(c.Head.Transparency == 0, "vrai personnage : seulement chez lui (Transparency pas touchée)")
	c.Head.LocalTransparencyModifier = 0 -- le script de caméra de Roblox la réécrit
	advance(FRAME)
	check(c.Head.LocalTransparencyModifier == 1, "vrai personnage : recaché si Roblox le montre")

	at(t0 + 0.35)
	check(not w.track.IsPlaying, "animation pas encore lancée à 0,35 s")
	at(t0 + 0.45)
	check(w.track.IsPlaying and w.track.Speed == 1.25, "animation lancée à 0,4 s, vitesse 1,25")
	-- Marqueurs : 0,8 ; 1,6 ; 2,1 ; 2,333 ; 2,5 ; 2,733 ; 2,9 ; 3,167 s d'animation, divisés par 1,25, plus 0,4 s.
	at(t0 + 1.0)
	check(root.Hero.Visible and #w.moments == 0, "pas de casse avant le premier coup")
	at(t0 + 1.12)
	check(root.Shards.Visible and not root.Hero.Visible and not root.Cracks.Visible and root.BackgroundTransparency == 1, "1er coup : vitre à la place de l'illustration, le jeu derrière")
	check(root.Logo.ImageTransparency == 0 and root.Tip.TextTransparency == 0, "1er coup : logo et astuce encore là")
	check(not root.Cracks.Crack_1.Visible, "Crack_1 jamais affichée")
	check(shard(w, "Shard_01").Edge.Visible and not shard(w, "Shard_06").Edge.Visible, "1er coup : fissures de rang 1 seulement")
	check(select(2, centre(shard(w, "Shard_01"))) > 0.451 and near(select(2, centre(shard(w, "Shard_02"))), 0.55, 1e-6), "1er coup : ses morceaux tombent, pas ceux du 2e")
	at(t0 + 1.75)
	check(shard(w, "Shard_06").Edge.Visible, "2e coup : fissures de rang 2")
	check(select(2, centre(shard(w, "Shard_02"))) > 0.551 and near(select(2, centre(shard(w, "Shard_04"))), 0.15, 1e-6), "2e coup : ses morceaux tombent, pas les derniers")
	check(near(select(2, centre(shard(w, "Shard_72"))), 0.6, 1e-6), "2e coup : le morceau à saisir tient encore")
	-- Main à l'écran, projection faite ici ; morceau collé dessus. Cadre : de 0,63 - 0,63 × 2,4 = -0,882, large de 2,4.
	local function onHand(name, x, y, z)
		local p = w.camera:WorldToViewportPoint(Vector3.new(x, y, z))
		local gx, gy = centre(shard(w, name))
		return near(-0.882 + gx * 2.4, p.X / 844, 0.004) and near(gy, p.Y / 390, 0.004)
	end
	local function hands()
		return copy.LeftHand.Position, copy.RightHand.Position
	end
	at(t0 + 2.22)
	local l, r = hands()
	check(onHand("Shard_72", l.X, l.Y, l.Z), "1er morceau dans la main gauche")
	check(near(shard(w, "Shard_43").Position.X.Scale, 0.52, 1e-6) and near(shard(w, "Shard_61").Position.X.Scale, 0.5, 1e-6), "1re prise : les deux autres morceaux restent en place")
	at(t0 + 2.32)
	check(select(2, centre(shard(w, "Shard_72"))) > 0 and shard(w, "Shard_72").Rotation ~= 0, "1er morceau lâché au 1er Release")
	at(t0 + 2.54)
	l, r = hands()
	check(onHand("Shard_43", r.X, r.Y, r.Z), "2e morceau dans la main droite")
	at(t0 + 2.88)
	l, r = hands()
	check(onHand("Shard_61", (l.X + r.X) / 2, (l.Y + r.Y) / 2, (l.Z + r.Z) / 2), "3e morceau entre les deux mains")
	at(t0 + 3.1)
	check(near(select(2, centre(shard(w, "Shard_04"))), 0.15, 1e-6), "derniers morceaux encore en place avant 3,2 s")
	at(t0 + 3.3)
	check(select(2, centre(shard(w, "Shard_04"))) > 0.151 and select(2, centre(shard(w, "Shard_05"))) > 0.251, "derniers morceaux : tombent vers 3,2 s")
	check(root.Logo.ImageTransparency == 1 and root.Tip.TextTransparency == 1 and root.Bar.Percent.TextTransparency == 1, "barre, astuce et logo partent avec eux")
	check(root.SkipButton.BackgroundTransparency == 0 and root.SkipButton.Label.TextTransparency == 0, "SKIP reste jusqu'au bout")
	check(shard(w, "Shard_04").ImageTransparency == 0, "les morceaux tombent, ils ne s'effacent pas")
	check(close3(w.camera.CFrame.Position, 102.8826, 3.2, 35.2522), "caméra immobile jusqu'au demi-tour")
	-- Demi-tour : 3,36 à 4,56 s (images 84 à 114 du film). Milieu : 13,681 à droite, 1,197 derrière, 2,35 au-dessus, champ 55.
	local middle = untilMiddle(w)
	check(near(middle - t0, 3.96, 0.08), "milieu du demi-tour vers 3,96 s", middle - t0)
	check(close3(w.camera.CFrame.Position, 113.6807, 5.35, 52.7969, 0.7), "milieu du demi-tour, à droite du joueur", str3(w.camera.CFrame.Position))
	at(t0 + 4.45)
	check(#w.done == 0, "LoadingDone attend la fin du demi-tour")
	check(w.track.IsPlaying and w.track.Speed == 0, "dernière pose tenue")
	local _, loadedAt = fired(w, "LoadingFinished")
	at(t0 + 4.75)
	check(#w.done == 1 and near(w.done[1].t, t0 + 4.56, 0.08), "le joueur a la main environ 4,6 s après 90 %", w.done[1] and w.done[1].t - t0)
	check(w.done[1].camera == "CameraType.Custom" and w.done[1].masked == false, "LoadingDone après la caméra et le HUD")
	-- Fin : 12,5 derrière, 4,5 au-dessus du centre.
	check(close3(w.camera.CFrame.Position, 100, 7.5, 64.12, 0.05), "caméra posée derrière lui", str3(w.camera.CFrame.Position))
	check(close3(c.HumanoidRootPart.Position, 100, 3, 51.62, 0.03), "vrai personnage là où la copie s'est arrêtée", str3(c.HumanoidRootPart.Position))
	at(t0 + 8)
	delivered(w, "première visite")
	local seen = fired(w, "LoadingBreakSeen")
	check(seen == 1, "« déjà vue » envoyée une fois", seen)
	local shields, shieldAt = fired(w, "LoadingFinished")
	-- Chargé à 100 % à 3,5 s ; le signal ne part jamais avant 4 s de jeu.
	check(shields == 1 and near(shieldAt, 4, 0.1), "protection de la boutique levée à 100 %, pas à la fin du film", shieldAt)
	local expected = { { "Impact", 1, 1.04 }, { "Impact", 2, 1.68 }, { "Grab", 1, 2.08 }, { "Release", 1, 2.267 }, { "Grab", 2, 2.4 }, { "Release", 2, 2.587 }, { "Grab", 3, 2.72 }, { "Release", 3, 2.933 }, { "Drop", 1, 3.2 }, { "Turn", 1, 3.36 }, { "Done", 1, 4.56 } }
	local same = #w.moments == #expected
	for i, e in expected do
		local m = w.moments[i]
		same = same and m ~= nil and m.name == e[1] and m.rank == e[2] and near(m.t - t0, e[3], 0.06)
	end
	check(same, "ordre, rang et heure des coups, des prises et de la fin", #w.moments)
end

-- 2. Autres écrans : le poing arrive sur Impact (33,84 % de la largeur, 49,23 % de la hauteur) ---------------------------
for _, case in {
	{ "téléphone 844 × 390", 844, 390, 0 }, { "iPad 1366 × 1024", 1366, 1024, 5.364 }, { "iPad 1024 × 768", 1024, 768, 5.369 }, { "PC 1920 × 1080", 1920, 1080, 2.471 },
} do
	local label, vx, vy, yaw = case[1], case[2], case[3], case[4]
	local w = launch({ seen = false, viewport = Vector2.new(vx, vy) })
	local t0 = untilStart(w, 6) or 0
	-- Point de la vitre (3,7 studs devant le joueur) sous Impact sur le téléphone : calculé à part, en coordonnées du monde.
	local look = w.camera.CFrame.LookVector
	local heading = math.deg(math.atan2(look.X, look.Z)) -- 0 : vers +Z
	-- Sans correction, la caméra vise le centre depuis 10 degrés à droite : -10. Vers la gauche = cap plus grand.
	check(near(heading, -10 + yaw, 0.02), label .. " : visée décalée", heading)
	local a = math.rad(-10 + 14.284) -- cap du poing depuis la caméra : 14,284 degrés à gauche de la visée du téléphone
	local p = w.camera:WorldToViewportPoint(w.camera.CFrame.Position + Vector3.new(math.sin(a) * 12, 0, math.cos(a) * 12))
	check(near(p.X / vx, 0.3384, 0.001), label .. " : poing sur Impact en largeur", p.X / vx)
	check(close3(w.camera.CFrame.Position, 102.8826, 3.2, 35.2522), label .. " : même place de caméra")
	untilMiddle(w)
	check(close3(w.camera.CFrame.Position, 113.6807, 5.35, 52.7969, 0.7), label .. " : milieu du demi-tour", str3(w.camera.CFrame.Position))
	at(t0 + 4.9)
	local back = w.camera.CFrame.LookVector
	check(close3(w.camera.CFrame.Position, 100, 7.5, 64.12, 0.05) and near(back.X, 0, 1e-3) and back.Z < -0.9, label .. " : fin droit derrière lui")
	at(t0 + 8)
	delivered(w, label)
end

-- 3. Visites suivantes (Clément 26/12) : la même casse, à chaque visite -------------------------------------------------
do
	local w = launch({ seen = true })
	local t0 = untilStart(w, 6)
	check(t0 ~= nil and t0 >= 3 and t0 <= 3.2, "retour : la casse part à 90 %", t0)
	local root = screenOf(w).Root
	check(copyIn(w) ~= nil and w.character.Head.LocalTransparencyModifier == 1 and root:FindFirstChild("Shards") ~= nil and root.SkipButton.Visible, "retour : copie, vitre et SKIP")
	at((t0 or 0) + 1.12)
	check(root.Shards.Visible and not root.Hero.Visible, "retour : l'écran se casse au 1er coup")
	at((t0 or 0) + 8)
	delivered(w, "retour")
	check(#w.moments == 11 and close3(w.camera.CFrame.Position, 100, 7.5, 64.12, 0.05), "retour : séquence entière, caméra derrière lui", #w.moments)
	check(fired(w, "LoadingBreakSeen") == 0, "retour : rien à réécrire")
end

-- 3 bis. Avatar pas prêt : seulement le demi-tour, à 100 %, sur le vrai personnage ------------------------------------------
do
	local w = launch({ seen = true, noShards = true }) -- impossible dès le début : le demi-tour attend 100 %
	at(3.4)
	check(w.camera.CameraType == "CameraType.Custom", "demi-tour seul : rien à 90 %")
	local t0 = untilStart(w, 6)
	check(t0 ~= nil and near(t0, 3.78, 0.12), "demi-tour seul : part à 100 %, barre pleine", t0)
	local root = screenOf(w).Root
	check(copyIn(w) == nil and w.character.Head.LocalTransparencyModifier == 0 and root:FindFirstChild("Shards") == nil, "demi-tour seul : ni copie ni vitre, vrai personnage visible")
	check(close3(w.camera.CFrame.Position, 102.8826, 3.2, 33.6522), "demi-tour seul : de face, autour de lui", str3(w.camera.CFrame.Position))
	check(root.BackgroundTransparency == 1 and root.SkipButton.Visible and root.SkipButton.BackgroundTransparency == 0, "demi-tour seul : l'écran s'efface, SKIP reste")
	at(t0 + 1.1)
	check(#w.done == 0, "demi-tour seul : pas la main avant la fin")
	at(t0 + 1.3)
	check(#w.done == 1 and near(w.done[1].t - t0, 1.2, 0.05), "demi-tour seul : la main après 1,2 s")
	check(close3(w.camera.CFrame.Position, 100, 7.5, 62.5, 0.05), "demi-tour seul : caméra derrière lui")
	check(close3(w.character.HumanoidRootPart.Position, 100, 3, 50, 1e-6), "demi-tour seul : personnage pas déplacé")
	at(t0 + 5)
	delivered(w, "demi-tour seul")
	check(fired(w, "LoadingBreakSeen") == 0, "demi-tour seul : rien à réécrire")
end

-- 4. SKIP à chaque instant ------------------------------------------------------------------------------------------
for _, case in { { false, 0.05 }, { false, 0.7 }, { false, 1.2 }, { false, 2.2 }, { false, 2.5 }, { false, 2.85 }, { false, 3.25 }, { false, 3.9 }, { false, 4.5 }, { true, 0.05 }, { true, 2.2 }, { true, 3.9 }, { true, 0.05, true }, { true, 0.6, true }, { true, 1.15, true }, { false, 0.6, true } } do
	local seen, after, turn = case[1], case[2], case[3]
	local label = `SKIP {if turn then "demi-tour seul" else "casse"}, {if seen then "retour" else "première visite"}, à {after} s`
	local w = launch({ seen = seen, noShards = turn })
	local t0 = untilStart(w, 6) or 0
	at(t0 + after)
	local skip = screenOf(w).Root.SkipButton
	check(skip.Visible and skip.Active, label .. " : bouton actif")
	skip.Activated:Fire()
	check(#w.done == 1 and w.controls[#w.controls].on and w.camera.CameraType == "CameraType.Custom" and w.mask[#w.mask].on == false, label .. " : la main tout de suite")
	local z = w.character.HumanoidRootPart.Position.Z
	check(z >= 50 and z <= 51.65 and close3(w.camera.CFrame.Position, 100, 7.5, z + 12.5, 0.01), label .. " : caméra derrière lui", str3(w.camera.CFrame.Position))
	check(w.tweens[#w.tweens].time == 0.2, label .. " : fondu de 0,2 s")
	advance(0.25)
	check(screenOf(w) == nil, label .. " : écran parti 0,2 s après")
	advance(12)
	delivered(w, label)
	check(fired(w, "LoadingBreakSeen") == (if seen or turn then 0 else 1), label .. " : casse comptée comme vue")
end
do -- SKIP avant la séquence : l'entrée d'aujourd'hui, et la casse reste à voir
	local w = launch({ seen = false, assets = 400 }) -- 20 lots : 90 % à 8 s
	at(5.1)
	local skip = screenOf(w).Root.SkipButton
	check(skip.Visible, "SKIP avant 90 % : visible à 5 s")
	skip.Activated:Fire()
	check(#w.done == 1 and w.tweens[#w.tweens].time == 0.4, "SKIP avant 90 % : fermeture d'aujourd'hui")
	advance(20)
	delivered(w, "SKIP avant 90 %")
	check(fired(w, "LoadingBreakSeen") == 0, "SKIP avant 90 % : pas comptée comme vue")
end

-- 4 bis. SKIP à la manette (Cantin 23/12, Features.GamepadSupport) : choisi dès qu'il se montre, rendu à la fermeture ----------
for _, case in { { "manette", { seen = false, input = "Gamepad" }, true }, { "souris", { seen = false }, false }, { "doigt", { seen = false, input = "Touch" }, false }, { "manette, coupé", { seen = false, input = "Gamepad", noPad = true }, false } } do
	local w = launch(case[2])
	local gui = w.services.GuiService
	check(gui.SelectedObject == nil, `SKIP, {case[1]} : rien de choisi avant qu'il se montre`)
	at((untilStart(w, 6) or 0) + 0.05)
	local skip = screenOf(w).Root.SkipButton
	check(skip.Visible and (gui.SelectedObject == skip) == case[3], `SKIP, {case[1]} : {if case[3] then "choisi" else "pas choisi"}`)
	skip.Activated:Fire()
	check(gui.SelectedObject == nil and #w.done == 1, `SKIP, {case[1]} : sélection rendue, entrée dans le jeu`)
end

-- 5. Pas prêt : pas de casse, le demi-tour seul, au plus 2,5 s après 90 % (3 s) + la barre ------------------------------------
for _, seen in { false, true } do
	for _, case in {
		{ "avatar jamais chargé", { appearance = false } }, { "vitre absente", { noShards = true } }, { "point Impact absent", { noImpact = true } },
		{ "animation absente", { noAnimation = true } }, { "animation sans identifiant", { animationId = "rbxassetid://0" } }, { "animation qui ne se charge pas", { animationStuck = true } },
		{ "image en échec", { imageFails = true } }, { "zone jamais arrivée", { streamStuck = true } }, { "vue de face murée", { boxes = { { At = Vector3.new(100, 5, 40), Size = Vector3.new(30, 10, 1) } } } },
		{ "personnage au-dessus du vide", { floorShift = 500 } },
	} do
		local label, opts = `{case[1]}, {if seen then "retour" else "première visite"}`, table.clone(case[2])
		opts.seen = seen
		local w = launch(opts)
		local t0 = untilStart(w, 7)
		check(t0 ~= nil and t0 <= 5.7, label .. " : demi-tour, à temps", t0)
		local root = screenOf(w).Root
		check(copyIn(w) == nil and root:FindFirstChild("Shards") == nil and w.character.Head.LocalTransparencyModifier == 0, label .. " : ni copie ni vitre")
		check(root.SkipButton.Visible, label .. " : SKIP")
		at((t0 or 0) + 1.3)
		check(#w.done == 1 and near(w.done[1].t - (t0 or 0), 1.2, 0.05), label .. " : la main après 1,2 s", w.done[1] and w.done[1].t)
		check(near(w.character.HumanoidRootPart.Position.Z, 50, 1e-6), label .. " : personnage pas déplacé")
		advance(12)
		delivered(w, label)
		check(fired(w, "LoadingBreakSeen") == 0, label .. " : la casse reste à voir")
	end
end
-- 5 bis. Ni casse ni demi-tour : l'entrée d'aujourd'hui.
for _, case in {
	{ "animations réduites, première visite", { reduced = true } }, { "animations réduites, retour", { reduced = true, seen = true } },
	{ "serveur sans réponse", { seen = "absent" } }, { "module en erreur", { brokenModule = true } }, { "LiveFeatures absent", { noLive = true } },
} do
	local label, opts = case[1], case[2]
	if opts.seen == nil then opts.seen = false elseif opts.seen == "absent" then opts.seen = nil end
	local w = launch(opts)
	check(untilStart(w, 7) == nil, label .. " : pas de séquence")
	check(#w.done == 1 and w.done[1].t <= 5.7, label .. " : dans le jeu à temps", w.done[1] and w.done[1].t)
	check(near(w.character.HumanoidRootPart.Position.Z, 50, 1e-6), label .. " : personnage pas déplacé")
	check(#w.tweens > 0 and w.tweens[#w.tweens].time == 0.4, label .. " : fondu simple d'aujourd'hui")
	advance(12)
	delivered(w, label)
	check(fired(w, "LoadingBreakSeen") == 0, label .. " : la casse reste à voir")
end
do -- rayons en erreur : la casse, puis le demi-tour, échouent ; on entre quand même
	local w = launch({ seen = false, rayError = true })
	advance(7)
	check(#w.done == 1 and w.done[1].t <= 5.7 and near(w.character.HumanoidRootPart.Position.Z, 50, 1e-6), "rayons en erreur : dans le jeu à temps", w.done[1] and w.done[1].t)
	advance(12)
	delivered(w, "rayons en erreur")
end
do -- avatar qui arrive juste après 90 % : la casse part encore
	local w = launch({ seen = false, appearance = 4 })
	local t0 = untilStart(w, 7)
	check(t0 ~= nil and t0 > 4.45 and t0 < 4.9 and copyIn(w) ~= nil, "avatar chargé 1 s après 90 % : casse quand même", t0)
	at((t0 or 0) + 8)
	delivered(w, "avatar tardif")
	w = launch({ seen = false, serverOnly = true })
	check(untilStart(w, 7) ~= nil and copyIn(w) ~= nil, "avatar complet connu du serveur seulement : la casse joue")
	advance(8)
	delivered(w, "avatar connu du serveur")
end
do -- modules facultatifs absents : la casse joue
	for _, name in { "noHudMask", "noWall" } do
		local w = launch({ seen = false, [name] = true })
		check(untilStart(w, 6) ~= nil and copyIn(w) ~= nil, name .. " : la casse joue")
		advance(8)
		delivered(w, name)
	end
	local w = launch({ seen = false, maskError = true })
	check(untilStart(w, 6) ~= nil and copyIn(w) ~= nil, "HudMask en erreur : la casse joue")
	advance(8)
	check(#w.done == 1 and w.camera.CameraType == "CameraType.Custom", "HudMask en erreur : dans le jeu")
end
do -- vitre de boutique (transparence 0,55) devant lui : ne gêne pas
	local w = launch({ seen = false, boxes = { { At = Vector3.new(100, 5, 38), Size = Vector3.new(30, 10, 0.2), Transparency = 0.55 } } })
	check(untilStart(w, 6) ~= nil and copyIn(w) ~= nil, "derrière la vitre de sa boutique : la casse joue")
	advance(8)
	delivered(w, "derrière une vitre")
end

-- 6. Pannes pendant la séquence : le joueur est rendu ----------------------------------------------------------------
local function breakdown(label, opts, after, act, within, intact)
	opts.seen = if opts.seen == nil then false else opts.seen
	local w = launch(opts)
	local t0 = untilStart(w, 7) or 0
	at(t0 + after)
	act(w)
	advance(within)
	check(#w.done == 1, label .. " : dans le jeu", #w.done)
	advance(15)
	paused = false
	delivered(w, label)
	return w
end
local function respawn(w)
	local new = buildCharacter(w, Vector3.new(0, 3, 0))
	w.character:Destroy()
	new.Parent = w.Workspace
	rawset(w.player, "Character", new)
end
for _, after in { 0.2, 1.3, 2.2, 3.8 } do
	breakdown(`réapparition à {after} s`, {}, after, respawn, 0.05)
	breakdown(`mort à {after} s`, {}, after, function(w) w.character.Humanoid.Health = 0 end, 0.05)
	local w = breakdown(`déplacé par le serveur à {after} s`, {}, after, function(w) w.character:PivotTo(CFrame.new(140, 3, 50)) end, 0.05)
	check(close3(w.character.HumanoidRootPart.Position, 140, 3, 50, 1e-6), `déplacé par le serveur à {after} s : laissé où le serveur l'a mis`)
	breakdown(`erreur de la séquence à {after} s`, {}, after, function(w) w.sphereError = true end, 0.05)
	breakdown(`images arrêtées (onglet réduit) à {after} s`, {}, after, function() paused = true end, 9.1)
	breakdown(`jeu suspendu 60 s à {after} s`, {}, after, function() NOW += 60 end, 0.1)
end
breakdown("réapparition pendant le demi-tour seul", { seen = true, noShards = true }, 0.5, respawn, 0.05)
breakdown("erreur pendant le demi-tour seul", { seen = true, noShards = true }, 0.5, function(w) w.sphereError = true end, 0.05)
breakdown("personnage retiré", {}, 1.5, function(w)
	w.character:Destroy()
	rawset(w.player, "Character", nil)
end, 0.05)
breakdown("replacement en erreur", {}, 1, function(w) rawset(w.character, "OnPivot", function() error("PivotTo") end) end, 4)
breakdown("animation sans aucun marqueur", { noMarkers = true }, 1, function() end, 4.5)
do -- images arrêtées : la limite de temps est celle de LoadingScreen, 9 s au plus
	local w = launch({ seen = false })
	local t0 = untilStart(w, 6) or 0
	paused = true
	at(t0 + 8.8)
	check(#w.done == 0, "onglet réduit : pas avant la limite")
	at(t0 + 9.1)
	check(#w.done == 1, "onglet réduit : la limite de temps donne la main")
	paused = false
end

-- 7. Arrivée du vrai personnage : place libre, sur le sol ------------------------------------------------------------------
do
	local function endPlace(label, opts, z)
		opts.seen = false
		local w = launch(opts)
		local t0 = untilStart(w, 6) or 0
		at(t0 + 8)
		check(t0 > 0 and near(w.character.HumanoidRootPart.Position.Z, z, 0.03), label, w.character.HumanoidRootPart.Position.Z)
		delivered(w, label)
	end
	endPlace("caisse derrière lui : il reste où il est", { boxes = { { At = Vector3.new(100, 1.5, 53), Size = Vector3.new(3, 3, 2) } } }, 50)
	-- Sol de z = -149 à z = 51 : plus rien à 51,6.
	endPlace("vide derrière lui : il reste où il est", { floorShift = -99, floorDepth = 200 }, 50)
	endPlace("place libre : il recule", {}, 51.62)
end
do -- un poteau sur le trajet de la caméra : elle passe devant, sans jamais le traverser
	local w = launch({ seen = true, noShards = true, boxes = { { At = Vector3.new(109, 5, 48), Size = Vector3.new(2, 12, 8) } } })
	local t0 = untilStart(w, 6) or 0
	local behind, beside = false, false -- le poteau va de x = 108 à 110, z = 44 à 52, le joueur est à x = 100, z = 50
	advance(1.2, function()
		local p = w.camera.CFrame.Position
		if p.Z > 48 and p.Z < 51 then
			beside = true
			behind = behind or p.X > 108
		end
	end)
	check(t0 > 0 and beside and not behind, "obstacle sur le demi-tour : la caméra passe devant")
	advance(5)
	delivered(w, "obstacle sur le demi-tour")
end

-- 8. Chargement : la casse n'attend pas la fin des assets, et rien ne dépasse 60 s (secours de LoadingGate) ---------------------
do
	local w = launch({ seen = false, stuckAfter = 4 }) -- le 5e lot ne finit jamais : 94 %
	local t0 = untilStart(w, 7) or 0
	at(t0 + 4.8)
	check(t0 > 0 and #w.done == 1, "assets bloqués à 94 % : la casse finit et on entre")
	advance(50)
	delivered(w, "assets bloqués")
	check(fired(w, "LoadingFinished") == 1, "assets bloqués : protection levée à la fin, une fois")
	local w2 = launch({ seen = false, noProfile = true })
	check(untilStart(w2, 44.9) == nil and #w2.done == 0, "profil jamais chargé : on attend, comme aujourd'hui")
	at(46)
	check(#w2.done == 1, "profil jamais chargé : entrée à 45 s, comme aujourd'hui")
	delivered(w2, "profil jamais chargé")
end

-- 9. Interrupteur coupé : l'écran d'aujourd'hui ---------------------------------------------------------------------------
do
	local w = launch({ seen = false, off = true })
	check(untilStart(w, 6) == nil, "coupé : caméra jamais prise")
	-- 100 % à 3,5 s, plus 0,25 s de barre.
	check(#w.done == 1 and near(w.done[1].t, 3.75, 0.12), "coupé : fermeture à 100 %, barre pleine", w.done[1] and w.done[1].t)
	check(w.tweens[#w.tweens].time == 0.4 and #w.mask == 0 and w.module == nil, "coupé : fondu de 0,4 s, ni masque ni module")
	advance(5)
	delivered(w, "coupé")
	check(fired(w, "LoadingBreakSeen") == 0, "coupé : aucun envoi")
	local images = false
	for _, p in w.preloads do
		for _, inst in p.list do
			images = images or inst.Name == "Shards"
			for _, d in inst:GetDescendants() do images = images or d.Name == "Shard_01" end
		end
	end
	check(not images, "coupé : images de la vitre pas préchargées")
	local w2 = launch({ seen = false, old = true })
	check(untilStart(w2, 21) == nil and #w2.done == 1, "ancien déroulé (LoadingReal coupé) : pas d'arrivée")
end

-- 10. Serveur : vrai ArrivalService sur un faux DataService ; vrai gabarit et vraie complétion de ProfileStore --------------------
do
	local function server(on)
		local s = { profiles = {}, on = on }
		local modules = {
			LiveFeatures = { On = function(name) return name == "LoadingBreak" and s.on end },
			Net = { Server = { LoadingBreakSeen = { Connect = function(_, fn) s.seen = fn end } } },
			DataService = { Get = function(p) return s.profiles[p] end, OnProfileLoaded = function(fn) s.loaded = fn end },
		}
		local shared = { LiveFeatures = "LiveFeatures", Net = { Net = "Net" } }
		local fn = assert(loadstring(SOURCES["server/Services/ArrivalService.luau"], "ArrivalService"))
		setfenv(fn, setmetatable({
			game = { GetService = function() return { Shared = shared } end },
			script = { Parent = { DataService = "DataService" } },
			require = function(name) return modules[name] end,
		}, { __index = getfenv(1) }))
		fn().Init()
		return s
	end
	local dressed = true
	local function player()
		local p = node("Player", "Alice", nil, { HasAppearanceLoaded = function() return dressed end, CharacterAppearanceLoaded = { Once = function(self, fn) self.fn = fn end } })
		return p
	end
	local s, p, writes = server(true), player(), 0
	local data = { Cash = 1234 }
	s.profiles[p] = data
	s.loaded(p)
	check(p:GetAttribute("LoadingBreakSeen") == false and data.LoadingBreakSeen == nil, "ancien profil : attribut false, profil pas réécrit")
	rawset(p, "OnAttribute", function() writes += 1 end)
	s.seen(p)
	check(data.LoadingBreakSeen == true and data.Cash == 1234 and p:GetAttribute("LoadingBreakSeen") == true, "casse vue : champ écrit, le reste intact")
	s.seen(p)
	s.seen(p)
	check(writes == 1, "écrit une seule fois", writes)
	local p2 = player()
	s.profiles[p2] = data
	s.loaded(p2)
	check(p2:GetAttribute("LoadingBreakSeen") == true, "retour : attribut true")
	local p3 = player()
	s.seen(p3)
	s.loaded(p3)
	check(p3:GetAttribute("LoadingBreakSeen") == nil, "profil pas chargé : rien")
	check(p:GetAttribute("LoadingBreakAvatar") == true and p2:GetAttribute("LoadingBreakAvatar") == true and p3:GetAttribute("LoadingBreakAvatar") == nil, "avatar complet : annoncé à chaque visite, profil chargé seulement")
	dressed = false
	local p5 = player()
	s.profiles[p5] = {}
	s.loaded(p5)
	check(p5:GetAttribute("LoadingBreakAvatar") == nil, "avatar pas complet : pas annoncé")
	p5.CharacterAppearanceLoaded.fn()
	check(p5:GetAttribute("LoadingBreakAvatar") == true, "avatar complété ensuite : annoncé")
	local off, p4, data4 = server(false), player(), {}
	off.profiles[p4] = data4
	off.loaded(p4)
	off.seen(p4)
	check(p4:GetAttribute("LoadingBreakSeen") == nil and data4.LoadingBreakSeen == nil, "coupé : ni attribut ni écriture")

	local store = SOURCES["server/Packages/ProfileStore.luau"]
	local copy = string.match(store, "(local function DeepCopyTable.-\nend\n)")
	local reconcile = string.match(store, "(local function ReconcileTable.-\nend\n)")
	local fill = assert(loadstring(copy .. reconcile .. "return ReconcileTable"))()
	check(string.find(SOURCES["server/Services/DataService.luau"], "\n\tLoadingBreakSeen = false,\n}\n", 1, true) ~= nil, "gabarit : LoadingBreakSeen = false")
	local old = { Version = 8, Cash = 5e9, Items = { a = { ItemId = "X" } } }
	fill(old, { Version = 0, Cash = 0, Items = {}, LoadingBreakSeen = false })
	check(old.Cash == 5e9 and old.Version == 8 and old.Items.a.ItemId == "X" and old.LoadingBreakSeen == false, "ancien profil complété, rien de perdu")
	local mine = { LoadingBreakSeen = true }
	fill(mine, { LoadingBreakSeen = false })
	check(mine.LoadingBreakSeen == true, "« déjà vue » gardée d'une session à l'autre")
end

-- 11. Noms des deux côtés, interrupteur -------------------------------------------------------------------------------------
do
	local function has(file, text) return string.find(SOURCES[file], text, 1, true) ~= nil end
	check(has("shared/Config/Features.luau", "\n\tLoadingBreak = false,\n\tLoadingBreakDev = true,\n"), "interrupteur : coupé en PROD, allumé au DEV")
	check(has("shared/Net/Definitions.luau", '\t\tName = "LoadingBreakSeen",\n\t\tDirection = "ClientToServer",\n\t\tReliable = true,\n\t\tArgs = {},\n\t\tRatePerSecond = 1,'), "remote LoadingBreakSeen : sans argument, 1 par seconde")
	check(has("shared/Contract/Animations.luau", '{ Name = "LoadingBreak", Loop = false, Priority = "Action"'), "contrat : animation LoadingBreak")
	check(has("shared/Contract/UI.luau", 'Path = "Root.Shards", Class = "Frame", Optional = true'), "contrat : Root.Shards facultatif")
end

print(`banc arrivee2212 : {checks} vérification(s), {fails} échec(s)`)
