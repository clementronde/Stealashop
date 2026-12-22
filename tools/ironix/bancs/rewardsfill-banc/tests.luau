--!nocheck
-- Banc rewardsfill (Cantin 17/12, Features.RewardsFillF2R). Passe FILL_PASS (run.sh) : « on » ou « off ». Écran F2R de
-- Clément tel que relevé dans la place DEV le 17/12 : Progress.Track (largeur 1,107692), Progress.Fill et FillGloss frères de
-- Track (hauteurs 0,411765 et 0,173529, longueur de maquette 0,386813), Marker_1 à Marker_7 (positions X et largeurs relevées).
-- Régressions attrapées : barre figée sur la maquette allumée ; hauteur de Clément écrasée ; remplissage hors des repères ;
-- interrupteur coupé qui change quand même la barre.
local ON = FILL_PASS == "on"

advance(1000)
startServer()
days(10)
local ada = join("Ada", newProfile8(), 50)
advance(1.5)
local ui = buildUi(ada)
local progress = make("Frame", { Name = "Progress", Visible = false }, ui.playPage)
local nextLabel = make("TextLabel", { Name = "NextLabel", Text = "" }, progress)
local track = make("Frame", { Name = "Track", Size = UDim2.new(1.107692, 0, 0.411765, 0) }, progress)
local fill = make("Frame", { Name = "Fill", Size = UDim2.new(0.386813, 0, 0.411765, 0) }, progress)
local gloss = make("Frame", { Name = "FillGloss", Size = UDim2.new(0.386813, 0, 0.173529, 0) }, progress)
local MARKERS = { 0.043956, 0.202198, 0.360440, 0.518681, 0.676923, 0.835165, 0.991209 } -- Position.X de Clément
for rank, x in MARKERS do
	local width = if rank == 7 then 0.065934 else 0.052747
	make("Frame", { Name = `Marker_{rank}`, Position = UDim2.new(x, 0, 0.323529, 0), Size = UDim2.new(width, 0, 0.705882, 0) }, progress)
end
startClient(ada)
advance(0.5)
click(ui.button) -- l'écran des récompenses ouvert (le code ne repeint que l'écran ouvert)
advance(0.5)

section(`barre F2R (passe {FILL_PASS})`)
days(1)
advance(2)
local function played()
	return stateOf(ada).PlaySeconds / 60
end
addPlay(ada, 7.5 * 60 - played() * 60)
advance(0.6)
if ON then
	-- 7,5 min : entre le centre du repère 1 (0,070330) et celui du repère 2 (0,228572), à 6,5 / 9 du chemin de 1 à 10 min.
	local p = played()
	local want = 0.0703295 + (0.2285715 - 0.0703295) * (p - 1) / 9
	check(near(fill.Size.X.Scale, want, 0.005), `7,5 min : remplissage {fill.Size.X.Scale} ~ {want} (minutes {p})`)
	check(fill.Size.Y.Scale == 0.411765 and gloss.Size.Y.Scale == 0.173529, "hauteurs de Clément gardées (Fill 0,411765, FillGloss 0,173529)")
	check(gloss.Size.X.Scale == fill.Size.X.Scale, "FillGloss suit Fill")
	addPlay(ada, 20 * 60 - played() * 60)
	advance(0.6)
	check(near(fill.Size.X.Scale, 0.5450535, 0.005), `20 min : au centre du repère 4 (0,545054 ; reçu {fill.Size.X.Scale})`)
	addPlay(ada, 3700)
	advance(0.6)
	for _, minutes in { 1, 10, 15, 20, 30, 45, 60 } do
		claimPlay(ada, minutes)
	end
	advance(0.6)
	check(fill.Size.X.Scale == 1.107692, `tout pris (304 min comme Cantin) : au bout de Track (reçu {fill.Size.X.Scale})`)
	check(nextLabel.Text == "ALL GIFTS UNLOCKED!", `« ALL GIFTS UNLOCKED! » ({nextLabel.Text})`)
else
	check(fill.Size.X.Scale == 0.386813 and gloss.Size.X.Scale == 0.386813, `coupé : longueur de la maquette gardée ({fill.Size.X.Scale})`)
end
summary(`scénario rewardsfill-{FILL_PASS}`)
