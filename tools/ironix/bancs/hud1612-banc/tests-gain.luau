-- Banc hud1612, partie gain (L-935 points 10 et 15). Collé après le banc a422 (contact) : P1, Display, Offline, Gain, cash, step,
-- check, summary, ASSETS. GAIN_PASS = "on" ou "off" (HudFixes1612 et ...Dev) ; GAIN_VARIANT = "bill" (billets, GainFlyToCounter), "fly" (case qui vole, CashFly.Enabled) ou "plain" (ni l'un ni l'autre : le « +$X » du joueur).
local ON = GAIN_PASS == "on"
local pad = Vector3.new(10, 1, 5)
local function collectRemote(slot, amount)
	local c = P1:GetAttribute("Cash")
	local cc = P1:GetAttribute("CashCollected")
	P1:SetAttribute("Cash", c + amount)
	P1:SetAttribute("CashCollected", cc + amount)
	Display.Fire(amount, slot, pad)
end
local function peak(seconds, field)
	local best = 0
	local t = 0
	while t < seconds do
		step(1 / 30)
		t += 1 / 30
		best = math.max(best, Gain.GetActive()[field])
	end
	return best
end
local function billboards()
	local list = {}
	for _, gui in PLAYER_GUI:GetChildren() do
		if gui:IsA("BillboardGui") then
			table.insert(list, gui)
		end
	end
	return list
end

print(`\n== hud1612 gain ({GAIN_PASS}, {GAIN_VARIANT}) : réclamation hors ligne`)
step(1)
check(Gain.GetActive().Gains == 0 and Gain.GetActive().Flyers == 0, "H0 rien à l'écran au départ")
-- Une première hausse sans effet (la valeur d'avant n'est connue qu'après elle), puis la vraie.
P1:SetAttribute("Cash", P1:GetAttribute("Cash") + 1)
step(1)
Offline.open = true
local c0 = P1:GetAttribute("Cash")
P1:SetAttribute("Cash", c0 + 5000)
P1:SetAttribute("CashCollected", P1:GetAttribute("CashCollected") + 5000)
local gains, flyers, early = 0, 0, 0
local function popsOnScreen() -- « +$X » posés dans l'écran du HUD (clones visibles de GainPop ou CounterPop)
	local n = 0
	for _, d in hud:GetDescendants() do
		if d:IsA("TextLabel") and (d.Name == "GainPop" or d.Name == "CounterPop") and d.Visible then
			n += 1
		end
	end
	return n
end
do
	local t = 0
	while t < 2 do
		step(1 / 30)
		t += 1 / 30
		if t <= 0.2 then
			early = math.max(early, popsOnScreen())
		end
		gains = math.max(gains, Gain.GetActive().Gains)
		flyers = math.max(flyers, Gain.GetActive().Flyers)
	end
end
Offline.open = false
local before = if GAIN_VARIANT == "bill" then early elseif GAIN_VARIANT == "fly" then flyers else gains
local what = if GAIN_VARIANT == "bill" then "« +$X » qui monte au centre" elseif GAIN_VARIANT == "fly" then "case qui vole" else "« +$X » du joueur"
if ON then
	check(before == 0, `H1 allumé : ni {what}, ni gros « +$X » ({before} ; gains {gains}, cases {flyers})`)
else
	check(before >= 1, `H1 coupé : {what}, comme avant ({before})`)
end
step(3)
check(cash.Text == "$5.1K", `H3 le compteur a reçu l'argent dans les deux cas ({cash.Text})`)
check(Gain.GetActive().Gains == 0 and Gain.GetActive().Flyers == 0, "H4 rien ne reste à l'écran")

print(`\n== hud1612 gain ({GAIN_PASS}) : plaque ramassée`)
if GAIN_VARIANT == "plain" then -- la plaque se juge une fois (ni billets ni case qui vole)
	collectRemote(1, 1000)
	step(1 / 30)
	step(0.3)
	local list = billboards()
	local anchored, onPlayer = nil, nil
	for _, gui in list do
		local a = gui.Adornee
		if a ~= nil and a.Name == "PadPopAnchor" then
			anchored = gui
		elseif a ~= nil then
			onPlayer = gui
		end
	end
	local template = ASSETS:FindFirstChild("UI"):FindFirstChild("BB_Gain")
	if ON then
		check(anchored ~= nil and onPlayer == nil, `P1 allumé : un « +$X » sur la plaque, aucun au-dessus du joueur ({#list})`)
		check(anchored ~= nil and anchored.Adornee.CFrame.Position == pad, "P2 allumé : posé exactement sur la position de la plaque")
		check(anchored ~= nil and math.abs(anchored.Size.X.Scale - template.Size.X.Scale * 0.6) < 1e-6 and math.abs(anchored.Size.X.Offset - template.Size.X.Offset * 0.6) < 1e-6, "P3 allumé : 60 % de la taille de BB_Gain (V0)")
		local anchor = anchored and anchored.Adornee
		step(6)
		check(anchor ~= nil and anchor.Parent == nil, "P4 allumé : la pièce d'ancrage est détruite après 5 s")
		check(Gain.GetActive().Gains == 0, "P5 allumé : le « +$X » est parti")
	else
		check(anchored == nil and onPlayer ~= nil, `P1 coupé : « +$X » au-dessus du joueur, comme avant ({#list})`)
		step(3)
	end
	check(cash.Text == "$6.1K", `P6 le compteur est à jour ({cash.Text})`)
end

summary()
