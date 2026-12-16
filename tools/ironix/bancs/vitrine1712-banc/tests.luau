--!nocheck
---------------------------------------------------------------- vitrine1712 (Cantin 17/12, L-935 point 33)
-- Caisse exclusive du hub (addShowcase d'a208) + écran v2 d'a208 (sauf passe noshop) + HUD d'a39. Section Crate placée à
-- 700 px du haut de List (Featured à 300) : une boutique ouverte « en haut » (CanvasPosition.Y = 0) ne passe pas pour
-- une ouverture sur la caisse. Attentes en littéraux : lot ×3 = Product 3744400534 (Id PROD de Config/Monetization).
local PASS = V1712_PASS
local ON = PASS ~= "off"
local NOSHOP = PASS == "noshop"
local LOT3 = "Product:3744400534"

buildHud(PLAYER_GUI)
local V2 = if NOSHOP then nil else buildRobuxShopV2(PLAYER_GUI)
P1:SetAttribute("PaidRandomItems", "allowed")
MARKET.info[3744400517] = { PriceInRobux = 99 }
MARKET.info[3744400534] = { PriceInRobux = 249 }
local SC = addShowcase()
assert(SC ~= nil, "vitrine1712 : pas d'ExclusiveShowcaseController dans cet arbre")
if V2 then
	V2_OFFSETS.Crate = 700
	layoutV2(V2)
end
startClient()
local Showcase = clientModule("ExclusiveShowcaseController")
advance(0.5)
local bb = showcaseBillboard()
local list = if V2 then v2El(V2, "List") else nil

local function lastPrompt()
	local p = MARKET.prompts[#MARKET.prompts]
	return if p then `{p.kind}:{p.id}` else "aucune"
end
local function shopOpen()
	return V2 ~= nil and V2.Enabled == true
end
local function canvasY()
	return if list then list.CanvasPosition.Y else -1
end
local function resetList()
	if list then
		list.CanvasPosition = Vector2.new(0, 0)
		layoutV2(V2)
	end
end

section(`P0 mise en place ({PASS})`)
check(SWITCH_PRESENT == true, "interrupteur ShowcaseOpensShop présent dans Features")
check(bb ~= nil and bb.Adornee == SC.labelPoint, "billboard de la caisse montré (caisse permise)")
check(not shopOpen(), "boutique fermée au départ")
check(#MARKET.prompts == 0, `aucune fenêtre d'achat au départ ({#MARKET.prompts})`)

section(`P1 marcher sur PromptPart ({PASS})`)
resetList()
moveTo(SHOWCASE_PROMPT + Vector3.new(0, 3, 0))
advance(0.5)
advance(1.5)
if V2 then
	layoutV2(V2)
end
if ON and not NOSHOP then
	check(shopOpen(), `boutique ouverte ({tostring(V2.Enabled)})`)
	check(canvasY() == 700, `boutique défilée sur Crate (CanvasPosition.Y = {canvasY()})`)
	check(#MARKET.prompts == 0, `aucune fenêtre d'achat ({#MARKET.prompts})`)
	check(Showcase.GetState().ShopOpens == 1, `état : {Showcase.GetState().ShopOpens} ouverture(s) de la boutique`)
else
	check(not shopOpen(), "boutique fermée")
	check(#MARKET.prompts == 1 and lastPrompt() == LOT3, `fenêtre d'achat du lot ×3 : {#MARKET.prompts}, {lastPrompt()}`)
	check((Showcase.GetState().ShopOpens or 0) == 0, `aucune ouverture de la boutique ({Showcase.GetState().ShopOpens})`)
end
advance(2)
local held = #MARKET.prompts
check(held == (if ON and not NOSHOP then 0 else 1), `rester dessus : rien de plus ({held} fenêtre(s))`)

section(`P2 clic sur le BuyButton du billboard ({PASS})`)
if V2 and shopOpen() then
	click(v2El(V2, "CloseButton"))
	advance(1.2)
end
check(not shopOpen(), "boutique fermée avant le clic")
moveTo(FAR_SPOT)
advance(0.5)
resetList()
local before = #MARKET.prompts
click(bb:FindFirstChild("BuyButton", true))
advance(1.5)
if V2 then
	layoutV2(V2)
end
if ON and not NOSHOP then
	check(shopOpen(), `clic : boutique ouverte ({tostring(V2.Enabled)})`)
	check(canvasY() == 700, `clic : boutique défilée sur Crate (CanvasPosition.Y = {canvasY()})`)
	check(#MARKET.prompts == before, `clic : aucune fenêtre d'achat ({#MARKET.prompts - before})`)
	check(Showcase.GetState().ShopOpens == 2, `état : {Showcase.GetState().ShopOpens} ouverture(s) de la boutique`)
	section("P3 achat du lot ×3 dans la boutique ouverte par la caisse")
	click(v2El(V2, "Crate.BuyRow.BuyButton2"))
	advance(0.2)
	check(#MARKET.prompts == before + 1 and lastPrompt() == LOT3, `lot ×3 : {#MARKET.prompts - before} fenêtre(s), {lastPrompt()}`)
	check(Showcase.GetState().Prompts == 0, `aucune fenêtre ouverte par la caisse elle-même ({Showcase.GetState().Prompts})`)
else
	check(not shopOpen(), "clic : boutique fermée")
	check(#MARKET.prompts == before + 1 and lastPrompt() == LOT3, `clic : fenêtre d'achat du lot ×3 : {#MARKET.prompts - before}, {lastPrompt()}`)
	check(Showcase.GetState().Prompts == 2, `état : {Showcase.GetState().Prompts} fenêtres ouvertes par la caisse`)
end
if NOSHOP then
	local said = logCount("[ExclusiveShowcase] boutique Robux pas branchée : fenêtre d'achat directe du lot", "WARN", "client")
	check(said == 1, `repli : une seule ligne dans la sortie ({said})`)
end
summary(`vitrine1712 {PASS}`)
