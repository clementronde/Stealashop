--!nocheck
---------------------------------------------------------------- caisseraccords (Clément 18/12, L-966)
local ON = CR_PASS == "on"
-- Billboard de Clément : chaque case reçoit son Tooltip caché (ItemName, Income), comme BB_ExclusiveShowcase du DEV.
local SC = addShowcase()
assert(SC ~= nil, "caisseraccords : pas d'ExclusiveShowcaseController dans cet arbre")
for n = 1, 6 do
	local odd = SC.template.Root.Odds:FindFirstChild(`Odd_{n}`)
	local tip = make("Frame", { Name = "Tooltip", Visible = false }, odd)
	make("TextLabel", { Name = "ItemName", Text = "" }, tip)
	make("TextLabel", { Name = "Income", Text = "" }, tip)
end
P1:SetAttribute("PaidRandomItems", "allowed")
MARKET.info[3744400517] = { PriceInRobux = 99 }
MARKET.info[3744400534] = { PriceInRobux = 249 }
startClient()
local Showcase = clientModule("ExclusiveShowcaseController")
advance(0.5)
local bb = showcaseBillboard()

local function odd(n)
	return bb.Root.Odds:FindFirstChild(`Odd_{n}`)
end
local function tip(n)
	return odd(n).Tooltip
end
local function openTips()
	local out = {}
	for n = 1, 6 do
		if tip(n).Visible == true then
			table.insert(out, n)
		end
	end
	return out
end
local function listOf(t)
	return table.concat(t, ",")
end
local function touch(cell)
	local input = { UserInputType = Enum.UserInputType.Touch }
	cell.InputBegan:Fire(input)
	FAKE_UIS.InputBegan:Fire(input)
	flush()
	advance(0.05)
end
local function touchElsewhere()
	FAKE_UIS.InputBegan:Fire({ UserInputType = Enum.UserInputType.Touch })
	flush()
	advance(0.05)
end
local function noPurchase(label)
	check(#MARKET.prompts == 0, `{label} : aucune fenêtre d'achat ({#MARKET.prompts})`)
	check(Showcase.GetState().Prompts == 0 and Showcase.GetState().ShopOpens == 0, `{label} : ni achat ni boutique ouverte`)
end

section(`A mise en place ({CR_PASS})`)
check(REPO_TOOLTIP.ShowcaseTooltip == "true" and REPO_TOOLTIP.ShowcaseTooltipDev == "true", `dépôt : ShowcaseTooltip et …Dev à true ({REPO_TOOLTIP.ShowcaseTooltip}, {REPO_TOOLTIP.ShowcaseTooltipDev})`)
check(bb ~= nil, "billboard de la caisse montré")
check(#openTips() == 0, "aucun Tooltip ouvert au repos")

section(`B souris : survol ({CR_PASS})`)
FAKE_UIS._last = "Enum.UserInputType.MouseMovement"
odd(2).MouseEnter:Fire()
flush()
if ON then
	check(listOf(openTips()) == "2", `survol de la case 2 : son Tooltip seul ({listOf(openTips())})`)
	odd(4).MouseEnter:Fire()
	flush()
	check(listOf(openTips()) == "4", `survol de la case 4 : un seul à la fois ({listOf(openTips())})`)
	odd(2).MouseLeave:Fire()
	flush()
	check(listOf(openTips()) == "4", `sortie d'une case non ouverte : l'ouverte reste ({listOf(openTips())})`)
	odd(4).MouseLeave:Fire()
	flush()
	check(#openTips() == 0, `sortie du survol : caché ({listOf(openTips())})`)
else
	check(#openTips() == 0, `coupé : le survol n'ouvre rien ({listOf(openTips())})`)
end
noPurchase("survol")

section(`C téléphone : toucher ({CR_PASS})`)
FAKE_UIS._last = "Enum.UserInputType.Touch"
touch(odd(3))
if ON then
	check(listOf(openTips()) == "3", `toucher de la case 3 : son Tooltip ({listOf(openTips())})`)
	odd(3).MouseLeave:Fire() -- au doigt, Roblox émet aussi MouseLeave : le Tooltip reste
	flush()
	check(listOf(openTips()) == "3", `MouseLeave au doigt : le Tooltip reste ({listOf(openTips())})`)
	touch(odd(5))
	check(listOf(openTips()) == "5", `toucher de la case 5 : seul celui-là ({listOf(openTips())})`)
	touchElsewhere()
	check(#openTips() == 0, `toucher ailleurs : caché ({listOf(openTips())})`)
	touch(odd(1))
	check(listOf(openTips()) == "1", "une case retouchée après fermeture : rouverte")
	touchElsewhere()
else
	check(#openTips() == 0, `coupé : le toucher n'ouvre rien ({listOf(openTips())})`)
end
noPurchase("toucher")

section(`D achat intact ({CR_PASS})`)
local button = bb:FindFirstChild("BuyButton", true)
check(button ~= nil, "BuyButton présent")
touch(odd(2))
click(button)
advance(0.3)
local opened = #MARKET.prompts + (Showcase.GetState().ShopOpens or 0)
check(opened >= 1, `le clic sur BuyButton agit toujours comme avant ({#MARKET.prompts} fenêtre(s), {Showcase.GetState().ShopOpens} boutique(s))`)
check(not logHas("ERREUR"), "aucune erreur")
summary(`banc caisseraccords {CR_PASS}`)
