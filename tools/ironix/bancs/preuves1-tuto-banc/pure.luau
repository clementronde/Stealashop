--!nocheck
-- Banc preuves1-tuto, partie pure (lot PREUVES-1, 17/12). SOURCES[chemin] = texte (sans \r), VERBOSE, P1_PASS ("coupee" ou
-- "candidate") et PROMPT_SITES (relevé des appels Prompt*Purchase de toute la copie, par fichier) : posés par run.sh.
-- La copie de src est la vue PROD (preuves1-commun/passe.sh : chaque XDev = X) ; candidate = les 84 X de candidate/1712 à true.
-- Attentes écrites à la main (littéraux). Chaque vérification nomme son T- et son critère.
local CAND = P1_PASS == "candidate"
local checks, fails = 0, 0
local function check(cond: any, label: string)
	checks += 1
	if cond then
		if VERBOSE then
			print("ok    " .. label)
		end
	else
		fails += 1
		print("ÉCHEC " .. label)
	end
end
local function has(name: string, needle: string): boolean
	local text = SOURCES[name]
	return text ~= nil and string.find(text, needle, 1, true) ~= nil
end
-- Occurrences dans le code, commentaires « -- … » retirés (fin de ligne comprise).
local function count(name: string, needle: string): number
	local text, n, at = string.gsub(SOURCES[name] or "", "%-%-[^\n]*", ""), 0, 1
	while true do
		local s, e = string.find(text, needle, at, true)
		if s == nil then
			return n
		end
		n += 1
		at = e + 1
	end
end
local function matches(name: string, pattern: string): boolean
	return string.find(SOURCES[name] or "", pattern) ~= nil
end
-- Texte d'une fonction : de `start` (inclus) jusqu'au premier « \nend\n » qui suit `body`.
local function extract(name: string, start: string, body: string): string?
	local text = SOURCES[name] or ""
	local s = string.find(text, start, 1, true)
	local b = if s then string.find(text, body, s, true) else nil
	local e = if b then string.find(text, "\nend\n", b, true) else nil
	return if s and e then string.sub(text, s, e + 4) else nil
end


---------------------------------------------------------------- faux Roblox minimal (Config/Tutorial et ses voisins)
local function anyCtor(kind: string)
	return setmetatable({}, {
		__index = function(_, key)
			if key == "zero" or key == "one" then
				return { kind = kind }
			end
			return function(...)
				return { kind = kind, args = { ... } }
			end
		end,
	})
end
local function vector(x, y, z)
	return { X = x or 0, Y = y or 0, Z = z or 0 }
end
Vector3 = { new = vector, zero = vector(0, 0, 0) }
Vector2 = { new = function(x, y)
	return { X = x, Y = y }
end, zero = { X = 0, Y = 0 } }
Color3 = anyCtor("Color3")
UDim2 = anyCtor("UDim2")
UDim = anyCtor("UDim")
CFrame = anyCtor("CFrame")
ColorSequence = anyCtor("ColorSequence")
NumberSequence = anyCtor("NumberSequence")
NumberRange = anyCtor("NumberRange")
ColorSequenceKeypoint = anyCtor("ColorSequenceKeypoint")
NumberSequenceKeypoint = anyCtor("NumberSequenceKeypoint")
TweenInfo = anyCtor("TweenInfo")
BrickColor = anyCtor("BrickColor")
local function enumProxy(path: string): any
	return setmetatable({}, {
		__index = function(_, key)
			return enumProxy(path .. "." .. tostring(key))
		end,
		__tostring = function()
			return path
		end,
	})
end
Enum = enumProxy("Enum")

local NodeMethods = {}
local NodeMT = {}
NodeMT.__index = function(self, key)
	local method = NodeMethods[key]
	if method then
		return method
	end
	return rawget(self, "_children")[key]
end
local function node(name: string, parent: any, className: string, source: string?): any
	local self = setmetatable({ Name = name, Parent = parent, ClassName = className, Source = source, _children = {}, _order = {} }, NodeMT)
	if parent then
		parent._children[name] = self
		table.insert(parent._order, self)
	end
	return self
end
function NodeMethods.GetChildren(self)
	return table.clone(self._order)
end
function NodeMethods.FindFirstChild(self, name: string)
	return self._children[name]
end
function NodeMethods.WaitForChild(self, name: string)
	return self._children[name] or error(`WaitForChild : {name} absent sous {self.Name}`)
end
function NodeMethods.IsA(self, className: string)
	return self.ClassName == className or className == "Instance"
end
function NodeMethods.GetAttribute()
	return nil
end

local tree = node("game", nil, "DataModel")
local replicated = node("ReplicatedStorage", tree, "ReplicatedStorage")
local sharedRoot = node("Shared", replicated, "Folder")
for path, source in SOURCES do
	if string.sub(path, 1, 7) == "shared/" then
		local parts = string.split(path, "/")
		local current = sharedRoot
		for i = 2, #parts - 1 do
			current = current:FindFirstChild(parts[i]) or node(parts[i], current, "Folder")
		end
		node(string.gsub(parts[#parts], "%.luau$", ""), current, "ModuleScript", source)
	end
end
local fakeGame = { GetService = function(_, name)
	return node(name, tree, name)
end }
local cache = {}
local function fakeRequire(m: any): any
	if type(m) ~= "table" or rawget(m, "Source") == nil then
		error("require : pas un module du faux arbre")
	end
	if cache[m] ~= nil then
		return cache[m]
	end
	local chunk = assert(loadstring("local script, require, game = ...\n" .. m.Source, m.Name))
	local result = chunk(m, fakeRequire, fakeGame)
	cache[m] = result
	return result
end

-- Vector2 et UDim2 avec opérations (pointBuy de TutorialController).
local V2MT = {}
local function v2(x: number, y: number): any
	return setmetatable({ X = x, Y = y }, V2MT)
end
local function asV2(a: any): any
	return if type(a) == "number" then v2(a, a) else a
end
V2MT.__add = function(a, b) a, b = asV2(a), asV2(b) return v2(a.X + b.X, a.Y + b.Y) end
V2MT.__sub = function(a, b) a, b = asV2(a), asV2(b) return v2(a.X - b.X, a.Y - b.Y) end
V2MT.__mul = function(a, b) a, b = asV2(a), asV2(b) return v2(a.X * b.X, a.Y * b.Y) end
V2MT.__div = function(a, b) a, b = asV2(a), asV2(b) return v2(a.X / b.X, a.Y / b.Y) end
local V2 = { new = v2, zero = v2(0, 0) }
local U2 = { fromOffset = function(x, y) return { OffsetX = x, OffsetY = y } end, fromScale = function(x, y) return { ScaleX = x, ScaleY = y } end }

local Config = sharedRoot:FindFirstChild("Config")
local Features = fakeRequire(Config:FindFirstChild("Features"))
local Tutorial = fakeRequire(Config:FindFirstChild("Tutorial"))
local okV4, V4 = pcall(fakeRequire, sharedRoot:FindFirstChild("TutorialV4"))
check(okV4 and type(V4) == "table", `Shared/TutorialV4 se charge ({if okV4 then "ok" else tostring(V4)})`)
local okM, Monetization = pcall(fakeRequire, Config:FindFirstChild("Monetization"))
check(okM and type(Monetization) == "table", `Config/Monetization se charge ({if okM then "ok" else tostring(Monetization)})`)
local okF, Format = pcall(fakeRequire, sharedRoot:FindFirstChild("Format"))
check(okF and type(Format) == "table", `Shared/Format se charge ({if okF then "ok" else tostring(Format)})`)
if not (okV4 and okM and okF) then
	print(`banc preuves1-tuto (pur) : {checks} vérification(s), {fails} échec(s)`)
	return
end
-- Lecteur PROD des interrupteurs (Shared/LiveFeatures.On sans surcharge, IsDev faux) : X, ou XDev quand IsDev (jamais ici).
local function on(name: string): boolean
	return Features[name] == true
end

---------------------------------------------------------------- 0. la passe (preuves1-commun/passe.sh)
local CHAIN = { "TutorialV4", "TutorialV5", "TutorialV5Fix", "TutorialV7", "TutorialNoPaidOffers", "TutorialTrainCheer", "TutorialSafe", "TutorialDefendAllowed", "TutorialPlaceGuide" }
do
	local ok, bad = true, ""
	for _, name in CHAIN do
		if Features[name] ~= CAND or Features[name .. "Dev"] ~= CAND then
			ok = false
			bad ..= ` {name}={tostring(Features[name])}/{tostring(Features[name .. "Dev"])}`
		end
	end
	check(ok, `passe {P1_PASS} : chaîne du tuto v7 et ses voisins à {tostring(CAND)} (X et XDev, vue PROD){bad}`)
	-- 23/12 : TutorialSmashHint et TutorialStoreClosedSkip allumés partout depuis le 17/12 (f0cd3ef2) ; TutorialV4Marks toujours éteint.
	check(Features.TutorialSmashHint == CAND and Features.TutorialStoreClosedSkip == CAND and Features.TutorialV4Marks == false, `passe {P1_PASS} : TutorialSmashHint et TutorialStoreClosedSkip à {tostring(CAND)}, TutorialV4Marks éteint`)
	check(Features.TutorialV3 == true and Features.TutorialV2 == true and Features.WeaponsV2 == true and Features.RobuxShop == true and Features.OpenNowOnLocked == true, "passe : socle PROD d'aujourd'hui (TutorialV2, V3, WeaponsV2, RobuxShop, OpenNowOnLocked à true)")
end

---------------------------------------------------------------- T-776 (1) aucune fenêtre d'achat ne s'ouvre seule pendant le tuto
-- Preuve par relevé : chaque appel Prompt*Purchase de toute la copie (relevé de run.sh, hors commentaires) est connu et relu ;
-- chacun part d'un clic, d'un appui ou d'un remote envoyé par un clic, sauf la vitrine de la caisse exclusive (entrée dans la
-- zone), gardée par TutorialNoPaidOffers. Un appel neuf ou déplacé fait rougir le relevé (à relire avant de le déclarer).
do
	local expected = {
		["client/Controllers/ExclusiveShowcaseController.luau"] = 1,
		["client/Controllers/HelpInviteController.luau"] = 1, -- 22/12 (e99d73f3) : offre ×2 Speed, au clic
		["client/Controllers/HudMenuController.luau"] = 2,
		["client/Controllers/OfflineController.luau"] = 1,
		["client/Controllers/RobuxShopController.luau"] = 3,
		["client/Controllers/StarterPackOfferController.luau"] = 1,
		["server/Services/BubbleService.luau"] = 1,
		["server/Services/ContextOfferService.luau"] = 1, -- 23/12 (L-817, L-905, DEV) : au clic, OfferFor refuse pendant le tuto (TutorialNoPaidOffers)
		["server/Services/GiftService.luau"] = 1, -- 18/12 : cadeau Robux (RobuxGift), au clic d'une ligne
		["server/Services/MonetizationService.luau"] = 4,
		["server/Services/RevengeService.luau"] = 1, -- 22/12 (L-1002, éteint) : copie d'un objet volé, sur le remote RevengeBuy
		["shared/ItemRobuxButton.luau"] = 1,
	}
	local ok, bad = true, ""
	for file, n in expected do
		if PROMPT_SITES[file] ~= n then
			ok = false
			bad ..= ` {file}={tostring(PROMPT_SITES[file])} (attendu {n})`
		end
	end
	for file, n in PROMPT_SITES do
		if expected[file] == nil then
			ok = false
			bad ..= ` NEUF {file}={n}`
		end
	end
	check(ok, `T-776 (1) relevé : exactement 18 appels Prompt*Purchase dans 12 fichiers, tous relus{bad}`)
end
local ES = "client/Controllers/ExclusiveShowcaseController.luau"
local HM = "client/Controllers/HudMenuController.luau"
local OC = "client/Controllers/OfflineController.luau"
local RS = "client/Controllers/RobuxShopController.luau"
local TT = "client/Controllers/TreadmillTierButtonController.luau"
local SP = "client/Controllers/StarterPackOfferController.luau"
local IR = "shared/ItemRobuxButton.luau"
local BC = "client/Controllers/BubbleController.luau"
local BS = "server/Services/BubbleService.luau"
local MS = "server/Services/MonetizationService.luau"
local UC = "client/Controllers/UpgradeController.luau"
local US = "server/Services/UnboxService.luau"
-- Vitrine de la caisse : buy() par use(), use() par le clic du billboard et par l'entrée dans la zone, gardée pendant le tuto.
check(count(ES, "buy()") == 3 and count(ES, "use()") == 3, `T-776 (1) vitrine : buy() appelé seulement par use() (3 = déf. + 2, lu {count(ES, "buy()")}) ; use() : déf., appui, entrée (lu {count(ES, "use()")})`)
check(has(ES, "clicked(button :: GuiButton):Connect(use)") and matches(ES, "kind == Enum%.UserInputType%.MouseButton1 or kind == Enum%.UserInputType%.Touch then%s+use%(%)"), "T-776 (1) vitrine : use() au clic ou au toucher du bouton du billboard")
check(matches(ES, "if entered and not prime and not Monetization%.TutorialNoPaidOffers%(localPlayer%) then%s+use%(%)"), "T-776 (1) vitrine : l'entrée dans la zone n'ouvre rien pendant le tuto (TutorialNoPaidOffers)")
-- HUD : boosts et gamepass au clic du bouton ; achat du palier du tapis par onPass.
check(count(HM, "onBoost(") == 2 and matches(HM, "connect%(clicked%(button%), function%(%)%s+onBoost%(boost%)"), "T-776 (1) HUD : onBoost seulement au clic de son bouton")
check(count(HM, "onPass(") == 2 and matches(HM, "connect%(clicked%(button%), function%(%)%s+onPass%(pass%)"), "T-776 (1) HUD : onPass seulement au clic de son bouton")
check(count(HM, "BuyOffer(") == 1 and count(TT, "api.buy(key)") == 2 and matches(TT, "clicked%(pick%):Connect%(function%(%)"), "T-776 (1) palier du tapis : BuyOffer depuis onPass, api.buy au clic de Pick")
-- Hors ligne : ×2 au clic de DoubleButton.
check(count(OC, "onDouble") == 2 and has(OC, "Motion.Activated(doubleButton):Connect(onDouble)"), "T-776 (1) hors ligne : onDouble seulement au clic de DoubleButton")
-- Boutique Robux : buy(card) au clic d'une carte (onClick), buyTier par l'API des paliers (clics ci-dessus).
check(count(RS, "buy(card)") == 5 and select(2, string.gsub(SOURCES[RS], "onClick%([%w%.]+, function%(%)%s+buy%(card%)", "")) == 3 and matches(RS, "onClick%(card%.buy, function%(%)%s+if fixesOn%(%) then%s+buy%(card%)"), "T-776 (1) boutique Robux : 4 des 5 appels buy(card) sont dans un onClick")
-- 5e appel et buy({…}) (attente changée exprès, Cantin 24/12, CashShortOffer) : RobuxShopController.BuyOffer, appelé une seule fois,
-- au clic d'un BuyButton des petites boutiques Cash et Speed (UI/PackShop, L-1039, 25/12), jamais montrées pendant le tuto
-- (Shared/CashShort.Blocked, banc argentmanque ; OfferGate.Busy, banc offresmoment).
do
	local PS = "client/Controllers/UI/PackShop.luau"
	check(count(RS, "function RobuxShopController.BuyOffer(") == 1 and count(RS, "buy({") == 1 and matches(RS, "function RobuxShopController%.BuyOffer%(.-buy%(card%).-buy%({ offer = offer.-\nend"), "T-776 (1) boutique Robux : le 5e appel est celui de BuyOffer")
	check(count(PS, "BuyOffer(") == 1 and count("client/Controllers/CashShortController.luau", "BuyOffer(") == 0 and matches(PS, "Motion%.Activated%(buy%):Connect%(function%(%)%s+local open = current%s+if open == nil or open%.layout%.frame ~= frame then%s+return[^\n]*%s+end%s+closeNow%(%)%s+local shop = robuxShop%(%)%s+if shop ~= nil then%s+shop%.BuyOffer%("), "T-776 (1) petites boutiques Cash et Speed : BuyOffer seulement au clic de BuyButton")
end
check(count(RS, "buyTier") == 2 and has(RS, "buy = buyTier,"), "T-776 (1) boutique Robux : buyTier seulement par l'API des paliers")
-- Starter Pack : achat au clic de BuyButton ; l'ouverture automatique de l'offre bloquée pendant le tuto.
check(count(SP, "buy()") == 1 and has(SP, "click(buyButton, buy)"), "T-776 (1) Starter Pack : fenêtre d'achat au clic de BuyButton seulement")
check(matches(SP, 'local step = localPlayer:GetAttribute%("TutorialStep"%)%s+if type%(step%) == "number" and step > 0 then%s+return true'), "T-776 (1) Starter Pack : l'offre ne s'ouvre jamais seule pendant le tuto (TutorialStep > 0)")
-- Objets Robux (armes, trails) : Prompt au clic de RobuxBuyButton.
check(count("client/Controllers/WeaponShopController.luau", "helper.Prompt(") == 1 and count("client/Controllers/AuraShopController.luau", "helper.Prompt(") == 1 and has("client/Controllers/WeaponShopController.luau", "Motion.Activated(robuxButton :: GuiButton):Connect(function()") and has("client/Controllers/AuraShopController.luau", "onClick(robuxButton, function()"), "T-776 (1) objets Robux : ItemRobuxButton.Prompt au clic seulement")
-- 23/12 : offre ×2 Speed après une capture (Cantin 22/12) : fenêtre au clic de son bouton, pour le palier affiché (L-977 point 7, 24/12) ; la carte ne s'ouvre jamais au tuto (OfferGate.Busy).
local HI = "client/Controllers/HelpInviteController.luau"
check(matches(HI, "clicked%(speed :: GuiButton%):Connect%(function%(%)%s+local pass = shownPass%s+hide%(%)%s+if sellable%(pass%) then%s+local ok, err = pcall%(function%(%)%s+game:GetService%(\"MarketplaceService\"%):PromptGamePassPurchase"), "T-776 (1) offre ×2 Speed : fenêtre d'achat au clic de son bouton seulement")
check(matches("client/Controllers/UI/OfferGate.luau", 'local step = player:GetAttribute%("TutorialStep"%)%s+if type%(step%) == "number" and step > 0 then%s+return true'), "T-776 (1) offre ×2 Speed : jamais montrée pendant le tuto (OfferGate, TutorialStep > 0)")
-- Cadeau Robux : fenêtre par le remote GiftPrompt, envoyé au clic d'une ligne de UI_GiftPicker.
check(count("server/Services/GiftService.luau", "onGiftPrompt") == 2 and has("server/Services/GiftService.luau", "GiftPrompt:Connect(onGiftPrompt)") and count("client/Controllers/GiftController.luau", "GiftPrompt:Fire") == 1 and count("client/Controllers/GiftController.luau", "send(key, ") == 1, "T-776 (1) cadeau Robux : seulement sur le remote GiftPrompt, envoyé à un seul endroit (clic d'une ligne)")
-- Copie d'un objet volé (L-1002, éteinte ; écrans pas encore branchés) : fenêtre seulement sur le remote RevengeBuy.
check(count("server/Services/RevengeService.luau", "onBuy") == 2 and has("server/Services/RevengeService.luau", "RevengeBuy:Connect(onBuy)"), "T-776 (1) copie d'un objet volé : seulement sur le remote RevengeBuy")
-- Bulles du tapis : Claim seulement par le remote ClaimBubble, envoyé au clic de la bulle ; refusée au tuto (banc l821).
check(count(BS, "BubbleService.Claim(") == 2 and count(BC, "ClaimBubble:Fire") == 2 and matches(BC, "button%.Activated:Connect%(function%(%)%s+claim%(view%)"), "T-776 (1) bulles : Claim par ClaimBubble, au clic de la bulle")
-- Serveur : fenêtres sur demande du client (remotes envoyés par un clic), Open Now par E sur son objet sous antivol.
check(has(MS, "PromptExtraStands:Connect(onPromptExtraStands)") and has(MS, "PromptServerLuck:Connect(onPromptServerLuck)") and has(MS, "PromptLevelSkip:Connect(MonetizationService.LevelSkip.prompt)"), "T-776 (1) serveur : ExtraStands, ServerLuck, LevelSkip seulement sur remote")
check(count(RS, "PromptServerLuck:Fire") == 2 and count(RS, "PromptExtraStands:Fire") == 1 and count(UC, "PromptLevelSkip:Fire") == 1, "T-776 (1) clients : ces remotes partent de buy(card) (boutique Robux) et de onLevelSkip (clic du panneau)")
check(has(MS, "if not Monetization.LevelSkipOn() or Monetization.TutorialNoPaidOffers(player) then") and has(UC, "if m.TutorialNoPaidOffers(localPlayer) then"), "T-776 (1) +1 LEVEL : refusé au tuto côté serveur et caché côté client")
check(has(US, "pcall(UnboxService.OfferSkip, player, itemUid, unlockAt - serverNow())"), "T-776 (1) Open Now : seulement par OpenBox (E) sur son objet sous antivol")
-- Le comportement des gardes (vrais modules, interrupteurs de la passe) :
check(Monetization.TutorialNoPaidOffersAt(3) == CAND and Monetization.TutorialNoPaidOffersAt(6) == CAND, `T-776 (1) TutorialNoPaidOffers aux étapes 3 et 6 : {tostring(CAND)} (passe {P1_PASS})`)
check(Monetization.TutorialNoPaidOffersAt(0) == false and Monetization.TutorialNoPaidOffersAt(nil) == false, "T-776 (1) TutorialNoPaidOffers : jamais hors tuto (étape 0 ou absente)")
check(Tutorial.AntiTheftDelay == 5 and Monetization.OpenNow.MinRemaining == 10, "T-776 (1) antivol de l'objet du tuto 5 s, Open Now proposé au-delà de 10 s")
check(Monetization.LockedSkipTier(5) == nil and Monetization.LockedSkipTier(4.9) == nil, "T-776 (1) E sur l'objet du tuto sous antivol (5 s) : aucune fenêtre Open Now")

---------------------------------------------------------------- T-776 (2) « +X Speed! » à la fin du tapis, X = gain réel
local GC = "client/Controllers/GainController.luau"
do
	local text = extract(GC, "GainController._cheerBase = -1", "function GainController._onTutorialStep()")
	check(text ~= nil, "T-776 (2) GainController._onTutorialStep extrait")
	check(has(GC, 'localPlayer:GetAttributeChangedSignal("TutorialStep"):Connect(GainController._onTutorialStep)') and has(GC, "GainController._onTutorialStep() -- L-821"), "T-776 (2) branché sur TutorialStep (et à l'arrivée)")
	if text then
		local attrs = {}
		local player = { GetAttribute = function(_, k) return attrs[k] end }
		local floats, pulses = {}, 0
		local GCt = {}
		local live = { On = function(name) return on(name) end }
		local chunk = assert(loadstring("local GainController, localPlayer, LiveFeatures, floatGain, pulseSpeed, SPEED, Format = ...\n" .. text, "cheer"))
		chunk(GCt, player, live, function(kind, amount, _, label, _) table.insert(floats, { kind = kind, amount = amount, label = label }) end, function() pulses += 1 end, "Speed", Format)
		local function setStep(s, speed)
			attrs.TutorialStep = s
			attrs.Speed = speed
			GCt._onTutorialStep()
		end
		-- tapis : entrée à 120 de Speed, sortie à 170 (gain réel 50)
		setStep(6, 120)
		attrs.Speed = 145
		setStep(6, 170) -- un changement d'attribut pendant l'étape ne déplace pas la base
		setStep(7, 170)
		if CAND then
			check(#floats == 1 and floats[1].amount == 50 and floats[1].label == "+50 Speed!" and floats[1].kind == "Speed" and pulses == 1, `T-776 (2) candidate : étape 6 → 7, « +50 Speed! » (gain réel 170 − 120), une fois ({#floats} : {floats[1] and floats[1].label or "-"})`)
		else
			check(#floats == 0 and pulses == 0, `T-776 (2) coupée (TutorialTrainCheer éteint en PROD) : rien ({#floats})`)
		end
		floats = {}
		setStep(6, 200)
		setStep(0, 260) -- tuto sauté ou fini sans l'étape 7
		check(#floats == 0, "T-776 (2) étape 6 → 0 : rien")
		setStep(6, 300)
		setStep(7, 300)
		check(#floats == 0, "T-776 (2) aucun gain pendant le tapis : rien")
		setStep(7, 300)
		check(#floats == 0, "T-776 (2) étape 7 sans étape 6 : rien")
	end
end

---------------------------------------------------------------- T-857 (1) après la casse : GO TO THE BOX, jamais GO INSIDE ni GO IN THE SHOP
local function R(t: { [string]: any }): any
	t.input = t.input or "Keyboard"
	t.reach = t.reach or 8
	t.v5 = V4.On(Features, false, "TutorialV5")
	t.v7 = t.v5 and V4.On(Features, false, "TutorialV7")
	return V4.Resolve(t)
end
if CAND then
	check(V4.On(Features, false, "TutorialV4") and V4.On(Features, false, "TutorialV5") and V4.On(Features, false, "TutorialV7"), "T-857 (1) candidate : tuto v4, v5 et v7 allumés en PROD")
	local g = R({ step = 3 })
	check(g.Key == "GoToBox" and g.Text == "OPEN THE BOX" and V4.Moves(g.Key), `T-857 (1) étape 3 sans indice (le serveur v5 après la casse) : consigne GoToBox, texte v7 « OPEN THE BOX » (GO TO THE BOX fusionné, L-934) ({g.Key}, {g.Text})`)
	check(Tutorial.V5.World.GoToBox.Tag == "ShelfBox" and Tutorial.V5.World.OpenBox.Tag == "ShelfBox", "T-857 (1) rectangle de GoToBox et OpenBox sur le colis (tag ShelfBox)")
	local bad = ""
	for _, ctx in {
		{ step = 3 }, { step = 3, promptShown = "OpenBox", promptKey = "E", promptAction = "Open" }, { step = 3, hint = "WaitReveal" },
		{ step = 3, hint = "GrabItem", promptShown = "TakeShelf" }, { step = 3, hint = "GuardLight" }, { step = 3, hint = "FindOpenStore" },
		{ step = 3, hint = "WaitWindow" }, { step = 10, hint = "SecondBox" }, { step = 10, hint = "StealAnother" }, { step = 4, carrying = true },
	} do
		local got = R(ctx)
		if got.Text == "GO INSIDE" or got.Text == "GO IN THE SHOP" or got.Key == "GoInside" then
			bad ..= ` {tostring(ctx.hint)}@{ctx.step}→{got.Text}`
		end
	end
	check(bad == "", `T-857 (1) aucune consigne GO INSIDE / GO IN THE SHOP pour les indices que le serveur v5 peut envoyer à l'étape 3 et au second vol{bad}`)
else
	check(not V4.On(Features, false, "TutorialV4"), "T-857 (1) coupée : tuto v4 éteint en PROD, consignes de TutorialV4 jamais lues (tuto v3 : partie simulation)")
end
-- « GO IN THE SHOP » (HeistHint de la poursuite) caché pendant le tuto v5 : fonction extraite, interrupteurs de la passe.
local CC = "client/Controllers/ChaseController.luau"
do
	local text = extract(CC, "local function tutorialHintOff(): boolean", "local function tutorialHintOff(): boolean")
	check(text ~= nil and has(CC, 'local TUTORIAL_V5_SWITCH = "TutorialV5"'), "T-857 (1) ChaseController.tutorialHintOff extrait, sur TutorialV5")
	check(matches(CC, "if tutorialHintOff%(%) then") or matches(CC, "not tutorialHintOff%(%)") or matches(CC, "and tutorialHintOff%(%)"), "T-857 (1) tutorialHintOff lu par l'affichage de HeistHint")
	if text then
		local attrs = {}
		local chunk = assert(loadstring("local localPlayer, TUTORIAL_STEP_ATTRIBUTE, TUTORIAL_V5_SWITCH, loadSafeHide, liveFeatures = ...\n" .. text .. "\nreturn tutorialHintOff", "hint"))
		local fn = chunk({ GetAttribute = function(_, k) return attrs[k] end }, "TutorialStep", "TutorialV5", function() end, { On = function(n) return on(n) end })
		attrs.TutorialStep = 3
		check(fn() == CAND, `T-857 (1) GO IN THE SHOP au tuto (étape 3) : caché = {tostring(CAND)} (passe {P1_PASS})`)
		attrs.TutorialStep = 0
		check(fn() == false, "T-857 (1) GO IN THE SHOP hors tuto : jamais caché")
	end
end

---------------------------------------------------------------- T-857 (2) flèche rouge sur BUY ; rectangle sur la case de l'arme
local TC = "client/Controllers/TutorialController.luau"
local VC = "client/Controllers/TutorialV4Controller.luau"
check(Tutorial.V3.FocusTargets[7].Screen == "UI_WeaponShop" and Tutorial.V3.FocusTargets[7].CardSuffix == "_Plunger" and Tutorial.V3.FocusTargets[7].Button == "BuyButton", "T-857 (2) étape 7 : carte *_Plunger de UI_WeaponShop, bouton BuyButton")
check(has(TC, "local spec = (if Tutorial.V3On() then Tutorial.V3.FocusTargets[state.step] else nil) or FOCUS.Targets[state.step]") and has(TC, "v5State.buyButton = button :: GuiObject"), "T-857 (2) TutorialController vise le BuyButton de cette carte")
check(has(TC, "if v5On() and buy ~= nil and buy.Parent ~= nil and shownOnScreen(buy) then") and has(TC, "pointBuy(pointer, focus, buy, screen)"), "T-857 (2) flèche Pointer sur BUY dès la carte montrée (tuto v5)")
if CAND then
	local g = R({ step = 7, cash = 120, toolPrice = 110, toolName = "PLUNGER", shopOpen = true })
	check(g.Gui == "Buy", `T-857 (2) boutique d'outils ouverte : consigne sur l'élément d'écran Buy ({tostring(g.Key)}, {tostring(g.Gui)})`)
	local text = extract(TC, "local function pointBuy(", "local function pointBuy(")
	check(text ~= nil, "T-857 (2) pointBuy extrait")
	if text then
		local chunk = assert(loadstring("local Tutorial, fixOn, offsetIn, V4, Vector2, UDim2, os = ...\n" .. text .. "\nreturn pointBuy", "pointBuy"))
		local point = chunk(Tutorial, function() return on("TutorialV5Fix") end, function() return v2(0, 0) end, V4, V2, U2, { clock = function() return 0 end })
		check(Tutorial.V5.PointerGap == 6 and Tutorial.V5.PointerBob == 6, "T-857 (2) écart 6 px, rebond 6 px (à l'instant 0 : 3 px)")
		local pointer = { AbsoluteSize = v2(40, 40), AnchorPoint = v2(0.5, 0.5), IsA = function() return false end }
		-- Place au-dessus : flèche au-dessus du bouton, pointe en bas (rotation 180), centre (450 ; 320 − 20 − 6 − 20 − 3 = 271).
		point(pointer, { AbsolutePosition = v2(390, 290) }, { AbsolutePosition = v2(400, 300), AbsoluteSize = v2(100, 40) }, { AbsolutePosition = v2(0, 0) })
		check(pointer.Rotation == 180 and pointer.Position.OffsetX == 60 and pointer.Position.OffsetY == -19, `T-857 (2) flèche au-dessus de BUY, pointe en bas (Position {tostring(pointer.Position.OffsetX)}, {tostring(pointer.Position.OffsetY)} ; rotation {tostring(pointer.Rotation)})`)
		-- Bouton en haut de l'écran : à gauche, pointe à droite (rotation 90), centre (450 − 50 − 6 − 20 − 3 = 371 ; 30).
		point(pointer, { AbsolutePosition = v2(390, 0) }, { AbsolutePosition = v2(400, 10), AbsoluteSize = v2(100, 40) }, { AbsolutePosition = v2(0, 0) })
		check(pointer.Rotation == 90 and pointer.Position.OffsetX == -19 and pointer.Position.OffsetY == 30, `T-857 (2) sans place au-dessus : à gauche, pointe à droite (Position {tostring(pointer.Position.OffsetX)}, {tostring(pointer.Position.OffsetY)} ; rotation {tostring(pointer.Rotation)})`)
	end
	-- BREAK WINDOWS FASTER (rectangle sur la case de la ventouse) : remplacé dans le v7 (L-934 point 7) par STEAL ANOTHER ITEM.
	local g2 = R({ step = 10, hint = "BreakFaster" })
	check(g2.Key ~= "BreakFaster" and g2.Text ~= "BREAK WINDOWS FASTER", `T-857 (2) v7 : plus de BREAK WINDOWS FASTER (consigne {tostring(g2.Key)}, « {tostring(g2.Text)} ») : la case de la ventouse n'est plus visée`)
	check(has(VC, 'if result.Gui == "Tool" and v5 and hint == "BreakFaster" then'), "T-857 (2) v5 sans v7 : la case de l'arme achetée (boughtSlot) reste le repli d'avant")
else
	check(not V4.On(Features, false, "TutorialV5"), "T-857 (2) coupée : tuto v5 éteint en PROD, ni flèche BUY ni case de l'arme du v5 (comportement d'avant)")
end

---------------------------------------------------------------- T-778 sans objet dans la chaîne v4+ (l'anneau en mode pose reste)
local GD = "client/Controllers/TutorialGuideController.luau"
check(has(GD, 'return Logic.On(Features, isDev, "TutorialSmashHint") and not Logic.On(Features, isDev, "TutorialV4")'), "T-778 « SMASH! » jamais avec TutorialV4 (smashOn)")
check(has(GD, 'local v4 = Logic.On(Features, isDev, "TutorialV4")') and has(GD, "updateInvite(wanted and not v4, plot)"), "T-778 grosse invite « Put it down to unlock it! » jamais avec TutorialV4")
if CAND then
	check(on("TutorialV4") and on("TutorialPlaceGuide"), "T-778 candidate : TutorialV4 allumé (SMASH et grosse invite jamais montrés, même TutorialSmashHint allumé), anneau de pose (TutorialPlaceGuide) allumé")
else
	check(not on("TutorialPlaceGuide") and not on("TutorialSmashHint"), "T-778 coupée : anneau, invite et SMASH éteints en PROD")
end

print(`banc preuves1-tuto (pur) : {checks} vérification(s), {fails} échec(s)`)
