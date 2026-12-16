--!nocheck
-- Banc controle1612 : Contract/Controle (contrôle commun en lecture seule) sur de faux arbres, avec les vraies fiches de
-- Contract/UI (UI.Fiches) et un mini contrat écrit à la main (indépendant du contrat du jeu). Attentes en littéraux.
-- Cas positifs (bonne pose : OK) et négatifs, dont les défauts réels du 16/12 : trois Frame à la place des boutons d'achat
-- de l'Exclusive Crate (L-943), « READY! » dans Preview_3.RewardName au repos (L-945), doublon d'écran actif
-- (UI_X et UI_X_F2R), élément obligatoire absent ; cas INCOMPLET (racine absente, zéro cible, fiche inconnue, règle sans
-- correspondance ou au champ inconnu, mesure impossible, erreur de script, profil inconnu). Un contrôle indépendant (lecture
-- directe des noms en dur, sans Find ni Controle) confirme que chaque faux arbre porte bien le défaut, ou ne le porte pas.
local CHECKS, FAILS = 0, 0
local function check(ok, label)
	CHECKS += 1
	if ok then
		if VERBOSE then
			print("  ok  " .. label)
		end
	else
		FAILS += 1
		print("  ÉCHEC  " .. label)
	end
end
local function section(t)
	print("--- " .. t)
end
local function load(src, label)
	local fn, err = loadstring(src, "=" .. label)
	assert(fn, err)
	return fn()
end
local Find = load(FIND_SRC, "Find")
local UI = load(UI_SRC, "UI")
local Controle = load(CONTROLE_SRC, "Controle")

---------------------------------------------------------------- outils
local function count(report, gravity, code)
	local n = 0
	for _, line in report.Lines do
		if line.Gravity == gravity and (code == nil or line.Code == code) then
			n += 1
		end
	end
	return n
end
local function lineOf(report, gravity, code)
	for _, line in report.Lines do
		if line.Gravity == gravity and line.Code == code then
			return line
		end
	end
	return nil
end
local function summaryOf(report)
	local parts = {}
	for _, line in report.Lines do
		if line.Gravity ~= "INFO" and line.Gravity ~= "NON_MESURE" then
			table.insert(parts, `{line.Gravity}:{line.Code}:{line.Path}`)
		end
	end
	return `{report.Status} [{table.concat(parts, " ; ")}]`
end
-- Contrôle indépendant : recherche récursive d'un nom en dur, sans Find ni Controle.
local function deep(node, name)
	for _, child in node._children do
		if child.Name == name then
			return child
		end
		local found = deep(child, name)
		if found then
			return found
		end
	end
	return nil
end
local function chain(root, ...)
	local node = root
	for _, name in { ... } do
		node = node and deep(node, name)
	end
	return node
end

---------------------------------------------------------------- bonne pose, construite depuis les chemins du contrat
local CLASS_OF = {
	GuiButton = "TextButton", GuiObject = "Frame", ScrollingFrame = "ScrollingFrame", TextLabel = "TextLabel",
	ImageLabel = "ImageLabel", ViewportFrame = "ViewportFrame", UIGradient = "UIGradient", TextBox = "TextBox", UIScale = "UIScale",
}
local function ensure(gui, element, byPath)
	local current = gui
	local segments = string.split(element.Path, ".")
	local walked = ""
	for _, segment in segments do
		walked = if walked == "" then segment else `{walked}.{segment}`
		local matches = Find.all(current, segment)
		if #matches == 0 then
			local spec = byPath[walked] or {}
			local class = if spec.Class then CLASS_OF[spec.Class]
				elseif string.sub(segment, -6) == "Button" then "TextButton"
				else "TextLabel"
			assert(class, `classe inconnue {tostring(spec.Class)}`)
			current = new(class, segment, current, if spec.Template then { Visible = false } else nil)
		else
			current = matches[1]
		end
	end
	return current
end
local function screenElements(name)
	local list = {}
	for _, screen in UI.Screens do
		if screen.Name == name then
			for _, element in screen.Elements do
				table.insert(list, element)
			end
		end
	end
	table.sort(list, function(a, b)
		return #a.Path > #b.Path
	end)
	return list
end
local TITLES = { "5 MIN", "10 MIN", "15 MIN", "20 MIN", "30 MIN", "45 MIN", "1 HOUR" }
local function goodTree()
	local starter = new("Folder", "StarterGui")
	-- UI_Rewards (v16 de Clément) : cases d'exemple Preview_1 à 7 au texte de repos, contours Today_Preview cachés.
	local rewards = new("ScreenGui", "UI_Rewards", starter)
	local elements = screenElements("UI_Rewards")
	local byPath = {}
	for _, element in elements do
		byPath[element.Path] = element
	end
	for _, element in elements do
		ensure(rewards, element, byPath)
	end
	local list = Find.path(rewards, "PlaytimePage.List")
	for n = 1, 7 do
		local p = new("Frame", `Preview_{n}`, list)
		new("TextLabel", "RewardName", p, { Text = TITLES[n] })
		new("TextLabel", "F2R_Shadow_RewardName", p, { Text = TITLES[n] })
		new("TextLabel", "Timer", p, { Text = "4:12", Visible = false })
		new("Frame", "Claimed", p, { Visible = false })
		new("Frame", `Today_Preview_{n}`, list, { Visible = false })
	end
	Find.path(rewards, "PlaytimePage.List.Template.RewardName").Text = "Gift at 5 min"
	for day = 1, 7 do
		Find.path(rewards, `DailyPage.Streak.Day{day}.Claimed`).Visible = false
	end
	-- UI_RobuxShop_v2 (v26) : cases Odd_n dans Odds (posées d'abord), grilles rangées, trois boutons d'achat distincts.
	local shop = new("ScreenGui", "UI_RobuxShop_v2", starter)
	local crate = new("Frame", "Crate", shop)
	local odds = new("Frame", "Odds", crate)
	for n = 1, 6 do
		new("Frame", `Odd_{n}`, odds)
	end
	elements = screenElements("UI_RobuxShop_v2")
	byPath = {}
	for _, element in elements do
		byPath[element.Path] = element
	end
	for _, element in elements do
		ensure(shop, element, byPath)
	end
	for n = 1, 3 do
		Find.path(shop, `Crate.BuyRow.BuyButton{n}`).Position = `\{{n * 0.3}, 0}, \{0, 0}`
	end
	for _, path in { "GamepassesSection.Grid", "BoostsSection.Grid", "CashSection.Grid", "SpeedSection.Grid" } do
		new("UIGridLayout", "UIGridLayout", Find.path(shop, path))
	end
	local shopList = Find.path(shop, "List")
	for _, name in { "GridLarge", "GridWide" } do
		new("UIGridLayout", "UIGridLayout", new("Frame", name, shopList))
	end
	return starter
end
local PLAN = Controle.plan(UI, { "L-945", "L-943" })
local function run(starter, profile)
	return Controle.run(starter, PLAN, Find, profile)
end

---------------------------------------------------------------- P : bonne pose
section("P : bonne pose des deux pilotes")
check(#PLAN.Errors == 0, `plan des deux fiches sans erreur ({table.concat(PLAN.Errors, " ; ")})`)
check(#PLAN.Screens == 2 and PLAN.Screens[1].Name == "UI_Rewards" and PLAN.Screens[2].Name == "UI_RobuxShop_v2", "plan : UI_Rewards puis UI_RobuxShop_v2")
local good = goodTree()
local r = run(good)
check(r.Status == "OK", `bonne pose : {summaryOf(r)}`)
check(count(r, "ECART") == 0 and count(r, "INCOMPLET") == 0 and count(r, "A_POSER") == 0 and count(r, "PISTE") == 0, "bonne pose : 0 écart, 0 incomplet, 0 à poser, 0 piste")
check(count(r, "NON_MESURE", "EDIT") == 8, `bonne pose : 8 points « non mesuré » des fiches (4 + 4) : {count(r, "NON_MESURE", "EDIT")}`)
check(r.Targets > 100 and r.Checked > r.Targets, `bonne pose : cibles et mesures comptées ({r.Targets}, {r.Checked})`)
local rc = run(good, "candidat")
check(rc.Status == "OK", `bonne pose, profil candidat : {summaryOf(rc)}`)
check(string.find(Controle.format(r), "[Contrôle] bilan : OK", 1, true) ~= nil, "rapport : ligne de bilan OK")
-- Indépendant : la bonne pose a bien trois boutons et un repos sans READY.
check(chain(good, "UI_RobuxShop_v2", "BuyRow", "BuyButton1").ClassName == "TextButton", "indépendant : BuyButton1 est un TextButton")
check(chain(good, "UI_Rewards", "Preview_3", "RewardName").Text == "15 MIN", "indépendant : Preview_3.RewardName = 15 MIN")

---------------------------------------------------------------- N : défauts historiques et autres écarts
section("N1 : trois Frame à la place des boutons d'achat (L-943, DEV du 16/12)")
local t = goodTree()
for n = 1, 3 do
	local old = chain(t, "UI_RobuxShop_v2", "BuyRow", `BuyButton{n}`)
	local frame = new("Frame", `BuyButton{n}`, old.Parent, { Position = old.Position })
	for _, child in old:GetChildren() do
		child:SetParent(frame)
	end
	old:Destroy()
end
check(chain(t, "UI_RobuxShop_v2", "BuyRow", "BuyButton1").ClassName == "Frame" and chain(t, "UI_RobuxShop_v2", "BuyRow", "BuyButton3").ClassName == "Frame", "indépendant : BuyButton1 et 3 sont des Frame")
r = run(t)
check(r.Status == "ECARTS", `trois Frame : {summaryOf(r)}`)
check(count(r, "ECART", "CLASSE") == 3 and count(r, "ECART", "BOUTON") == 3, `3 CLASSE (contrat) et 3 BOUTON (fiche) : {count(r, "ECART", "CLASSE")}, {count(r, "ECART", "BOUTON")}`)
local l = lineOf(r, "ECART", "BOUTON")
check(l and l.Owner == "Clément" and l.Path == "Crate.BuyRow.BuyButton1" and l.Observed == "Frame" and l.Fiche == "L-943", `ligne BOUTON : chemin, observé, responsable, fiche ({l and `{l.Path} {l.Observed} {l.Owner} {l.Fiche}`})`)
check(l and string.find(l.Proof, "StarterGui.UI_RobuxShop_v2.Crate.BuyRow.BuyButton1", 1, true) ~= nil, `preuve : chemin complet ({l and l.Proof})`)
check(count(r, "ECART") == 6, `seulement ces 6 écarts ({count(r, "ECART")})`)

section("N2 : « READY! » dans Preview_3.RewardName au repos (L-945)")
t = goodTree()
chain(t, "UI_Rewards", "Preview_3", "RewardName").Text = "READY!"
check(chain(t, "UI_Rewards", "Preview_3", "RewardName").Text == "READY!", "indépendant : Preview_3.RewardName = READY!")
r = run(t)
check(r.Status == "ECARTS" and count(r, "ECART") == 1 and count(r, "ECART", "ETAT_AU_REPOS") == 1, `READY! : {summaryOf(r)}`)
l = lineOf(r, "ECART", "ETAT_AU_REPOS")
check(l and string.find(l.Proof, 'Preview_3.RewardName.Text = "READY!"', 1, true) ~= nil and l.Owner == "Clément" and l.Fiche == "L-945", `preuve READY : {l and l.Proof}`)
for _, text in { "GIFT READY!", "Claimed", "ready" } do
	t = goodTree()
	chain(t, "UI_Rewards", "Preview_5", "RewardName").Text = text
	r = run(t)
	check(count(r, "ECART", "ETAT_AU_REPOS") == 1, `« {text} » dans Preview_5 : un écart ({summaryOf(r)})`)
end
t = goodTree()
chain(t, "UI_Rewards", "Preview_5", "RewardName").Text = "ALREADY 30 MIN" -- « ALREADY » n'est pas le mot READY
r = run(t)
check(r.Status == "OK", `« ALREADY 30 MIN » : pas un état ({summaryOf(r)})`)
t = goodTree()
new("TextLabel", "Decor", chain(t, "UI_Rewards", "Preview_3"), { Text = "READY!" }) -- texte décoratif, jamais lu par le code
r = run(t)
check(r.Status == "OK", `« READY! » dans un texte décoratif (Decor) : pas un écart ({summaryOf(r)})`)
t = goodTree()
chain(t, "UI_Rewards", "Template", "RewardName").Text = "READY!"
r = run(t)
check(r.Status == "OK" and count(r, "A_POSER", "ETAT_AU_REPOS") == 1, `READY! dans Template (règle candidat) : à poser, pas bloquant ({summaryOf(r)})`)
r = run(t, "candidat")
check(r.Status == "ECARTS" and count(r, "ECART", "ETAT_AU_REPOS") == 1, `idem en profil candidat : écart ({summaryOf(r)})`)

section("N3 : doublon d'écran (UI_X et UI_X_F2R actifs)")
t = goodTree()
local copy = new("ScreenGui", "UI_Rewards_F2R", t, { Enabled = true })
chain(t, "UI_Rewards").Enabled = true
check(deep(t, "UI_Rewards_F2R").Enabled == true and deep(t, "UI_Rewards").Enabled == true, "indépendant : les deux écrans sont actifs")
r = run(t)
check(r.Status == "ECARTS" and count(r, "ECART", "DOUBLON_ACTIF") == 1 and count(r, "ECART") == 1, `doublon actif : {summaryOf(r)}`)
copy.Enabled = false
r = run(t)
check(r.Status == "OK" and count(r, "PISTE", "COPIE_CHEMIN_ACTIF") == 1, `copie désactivée dans StarterGui : piste, pas bloquant ({summaryOf(r)})`)
t = goodTree()
new("ScreenGui", "UI_Rewards", t)
r = run(t)
check(count(r, "ECART", "DOUBLON_ECRAN") == 1, `deux UI_Rewards : {summaryOf(r)}`)

section("N4 : élément obligatoire absent")
t = goodTree()
chain(t, "UI_Rewards", "Template", "Timer"):Destroy()
check(chain(t, "UI_Rewards", "List", "Template", "Timer") == nil, "indépendant : Template.Timer absent")
r = run(t)
check(r.Status == "ECARTS" and count(r, "ECART", "ABSENT") == 1 and count(r, "ECART") == 1, `Timer absent, une seule ligne : {summaryOf(r)}`)
l = lineOf(r, "ECART", "ABSENT")
check(l and l.Path == "PlaytimePage.List.Template.Timer" and l.Owner == "Clément", `ligne ABSENT : {l and l.Path}`)
t = goodTree()
deep(t, "UI_RobuxShop_v2"):FindFirstChild("Crate"):Destroy()
r = run(t)
check(r.Status == "ECARTS" and count(r, "ECART", "ABSENT") == 1 and count(r, "ECART") == 1, `Crate absente (facultative au contrat, exigée par la fiche) : une ligne ({summaryOf(r)})`)
t = goodTree()
chain(t, "UI_Rewards", "Tabs", "DailyTab"):Destroy()
r = run(t)
check(r.Status == "ECARTS" and count(r, "ECART", "ABSENT") >= 1, `Tabs.DailyTab absent (contrat) : {summaryOf(r)}`)

section("N5 à N9 : cartes, positions, modèle, doublons, boutons inactifs, noms réservés")
t = goodTree()
chain(t, "UI_RobuxShop_v2", "GamepassesSection", "Grid", "UIGridLayout"):Destroy()
chain(t, "UI_RobuxShop_v2", "GridLarge", "UIGridLayout"):Destroy()
r = run(t)
check(count(r, "ECART", "SANS_LAYOUT") == 2 and count(r, "ECART") == 2, `deux grilles sans layout : {summaryOf(r)}`)
t = goodTree()
for n = 1, 3 do
	chain(t, "UI_RobuxShop_v2", "BuyRow", `BuyButton{n}`).Position = "{0, 0}, {0, 0}"
end
r = run(t)
check(count(r, "ECART", "SUPERPOSES") == 2, `trois boutons à la même position : 2 superposés ({summaryOf(r)})`)
new("UIListLayout", "UIListLayout", chain(t, "UI_RobuxShop_v2", "BuyRow"))
r = run(t)
check(r.Status == "OK", `mêmes positions mais BuyRow rangé par un UIListLayout : OK ({summaryOf(r)})`)
t = goodTree()
chain(t, "UI_Rewards", "List", "Template").Visible = true
r = run(t)
check(count(r, "ECART", "TEMPLATE_VISIBLE") == 1 and count(r, "ECART") == 1, `Template visible : {summaryOf(r)}`)
t = goodTree()
new("TextLabel", "RewardName", chain(t, "UI_Rewards", "List", "Template"), { Text = "Gift" })
r = run(t)
check(count(r, "ECART", "DOUBLON") == 1, `deux RewardName dans Template : {summaryOf(r)}`)
t = goodTree()
chain(t, "UI_RobuxShop_v2", "BuyRow", "BuyButton2").Active = false
chain(t, "UI_RobuxShop_v2", "BuyRow", "BuyButton3").Interactable = false
r = run(t)
check(count(r, "ECART", "BOUTON_INACTIF") == 2 and count(r, "ECART") == 2, `BuyButton2 Active faux, BuyButton3 Interactable faux : {summaryOf(r)}`)
t = goodTree()
new("TextLabel", "Text", chain(t, "UI_RobuxShop_v2", "Crate"))
r = run(t)
check(count(r, "ECART", "NOM_RESERVE") == 1, `élément nommé Text : {summaryOf(r)}`)

section("N10 et N11 : profils (candidat, proposé)")
t = goodTree()
local claim = chain(t, "UI_Rewards", "List", "Template", "ClaimButton")
local claimFrame = new("Frame", "ClaimButton", claim.Parent)
claim:Destroy()
r = run(t)
check(r.Status == "OK" and count(r, "A_POSER", "BOUTON") == 1, `ClaimButton en Frame (accepté par le code aujourd'hui) : à poser ({summaryOf(r)})`)
r = run(t, "candidat")
check(r.Status == "ECARTS" and count(r, "ECART", "BOUTON") == 1, `profil candidat : écart ({summaryOf(r)})`)
t = goodTree()
chain(t, "UI_Rewards", "Today_Preview_3").Visible = true
chain(t, "UI_Rewards", "Streak", "Day3", "Claimed").Visible = true
r = run(t)
check(r.Status == "OK" and count(r, "A_POSER", "VISIBLE_AU_REPOS") == 1 and count(r, "PISTE", "VISIBLE_AU_REPOS") == 1, `Today_Preview_3 et Day3.Claimed visibles : à poser et piste ({summaryOf(r)})`)
_ = claimFrame

---------------------------------------------------------------- I : INCOMPLET, jamais un succès
section("I : INCOMPLET")
r = Controle.run(nil, PLAN, Find)
check(r.Status == "INCOMPLET" and count(r, "INCOMPLET", "RACINE") == 1, `racine absente : {summaryOf(r)}`)
r = run(new("Folder", "StarterGui"))
check(r.Status == "INCOMPLET" and count(r, "ECART", "ECRAN_ABSENT") == 2 and count(r, "INCOMPLET", "ZERO_CIBLE") == 1, `racine sans écran : zéro cible ({summaryOf(r)})`)
local p = Controle.plan(UI, { "L-999" })
r = Controle.run(good, p, Find)
check(r.Status == "INCOMPLET" and #p.Screens == 0, `fiche inconnue : {summaryOf(r)}`)
r = Controle.run(good, PLAN, Find, "propose")
check(r.Status == "INCOMPLET" and count(r, "INCOMPLET", "PROFIL") == 1, `profil « propose » refusé : {summaryOf(r)}`)
r = Controle.run(good, PLAN, Find, "tout")
check(r.Status == "INCOMPLET", `profil inconnu : {summaryOf(r)}`)

-- Mini contrat écrit à la main (indépendant du contrat du jeu).
local function mini(rules)
	return {
		ReservedNames = { "Text" },
		Screens = { { Name = "UI_X", Class = "ScreenGui", Elements = { { Path = "Buy", Class = "GuiButton" }, { Path = "Status" } } } },
		Fiches = { { Id = "L-1", Screen = "UI_X", Tests = "T-1", Rules = rules, NotMeasured = { "clic" } } },
	}
end
local function miniTree(buyClass, statusClass, statusText)
	local starter = new("Folder", "StarterGui")
	local x = new("ScreenGui", "UI_X", starter)
	new(buyClass, "Buy", x)
	new(statusClass, "Status", x, if statusText then { Text = statusText } else nil)
	return starter
end
local OKRULES = {
	{ Path = "Buy", Action = true, Profile = "service", Owner = "Clément", Why = "achat" },
	{ Path = "Status", ForbiddenWords = { "READY" }, Profile = "service", Owner = "Clément", Why = "état" },
}
p = Controle.plan(mini(OKRULES))
r = Controle.run(miniTree("ImageButton", "TextLabel", ""), p, Find)
check(#p.Errors == 0 and r.Status == "OK" and r.Targets == 5 and count(r, "NON_MESURE", "EDIT") == 1, `mini, bonne pose : {summaryOf(r)} ({r.Targets} cibles)`)
r = Controle.run(miniTree("Frame", "TextLabel", "READY!"), p, Find)
check(r.Status == "ECARTS" and count(r, "ECART", "CLASSE") == 1 and count(r, "ECART", "BOUTON") == 1 and count(r, "ECART", "ETAT_AU_REPOS") == 1, `mini, Frame et READY! : {summaryOf(r)}`)
local twin = miniTree("TextButton", "TextLabel", "")
new("ScreenGui", "UI_X_F2R", twin, { Enabled = true })
r = Controle.run(twin, p, Find)
check(r.Status == "ECARTS" and count(r, "ECART", "DOUBLON_ACTIF") == 1, `mini, UI_X et UI_X_F2R actifs : {summaryOf(r)}`)
r = Controle.run(miniTree("TextButton", "Frame"), p, Find)
check(r.Status == "INCOMPLET" and count(r, "INCOMPLET", "MESURE") == 1, `mini, texte à mesurer sur un Frame : mesure impossible ({summaryOf(r)})`)
p = Controle.plan(mini({ { Path = "Buy", Action = true, Couleur = 1, Profile = "service", Owner = "Clément", Why = "x" } }))
check(#p.Errors == 1 and string.find(p.Errors[1], "champ inconnu", 1, true) ~= nil, `mini, champ inconnu : {table.concat(p.Errors, " ; ")}`)
check(Controle.run(miniTree("TextButton", "TextLabel", ""), p, Find).Status == "INCOMPLET", "mini, champ inconnu : INCOMPLET")
p = Controle.plan(mini({ { Path = "Nope", Hidden = true, Profile = "service", Owner = "Clément", Why = "x" } }))
check(#p.Errors == 1 and string.find(p.Errors[1], "sans correspondance", 1, true) ~= nil, `mini, règle sans correspondance : {table.concat(p.Errors, " ; ")}`)
check(Controle.run(miniTree("TextButton", "TextLabel", ""), p, Find).Status == "INCOMPLET", "mini, règle sans correspondance : INCOMPLET")
p = Controle.plan(mini({ { Under = "Buy", Pattern = "[", Min = 0, Hidden = true, Profile = "service", Owner = "Clément", Why = "x" } }))
local broken = miniTree("TextButton", "TextLabel", "")
new("Frame", "Inside", deep(broken, "Buy"))
r = Controle.run(broken, p, Find)
check(r.Status == "INCOMPLET" and count(r, "INCOMPLET", "ERREUR_SCRIPT") == 1, `mini, erreur de script (motif cassé) : {summaryOf(r)}`)
p = Controle.plan(mini({ { Path = "Buy", Profile = "partout", Owner = "Clément", Why = "x" } }))
check(#p.Errors == 1 and string.find(p.Errors[1], "profil inconnu", 1, true) ~= nil, `mini, profil de règle inconnu : {table.concat(p.Errors, " ; ")}`)
p = Controle.plan({ ReservedNames = {}, Screens = {}, Fiches = {} })
check(#p.Errors == 1 and Controle.run(good, p, Find).Status == "INCOMPLET", "contrat sans fiche : INCOMPLET")
-- Le contrôle ne modifie rien : la bonne pose relue est identique (textes, classes, Visible) après tous les passages.
local before = {}
for _, d in good:GetDescendants() do
	table.insert(before, `{d.Name}|{d.ClassName}|{tostring(d.Visible)}|{tostring(d.Text)}|{tostring(d.Enabled)}`)
end
run(good)
run(good, "candidat")
local same = true
for i, d in good:GetDescendants() do
	if before[i] ~= `{d.Name}|{d.ClassName}|{tostring(d.Visible)}|{tostring(d.Text)}|{tostring(d.Enabled)}` then
		same = false
	end
end
check(same, "lecture seule : l'arbre est inchangé après le contrôle")

section("lanceur Studio : l'extrait de Contract/UI embarqué donne le même plan que le contrat complet")
check(EXTRAIT_SRC ~= nil, "extrait du lanceur fourni par run.sh")
if EXTRAIT_SRC ~= nil then
	local extrait = load(EXTRAIT_SRC, "extrait")
	local pe = Controle.plan(extrait)
	local pf = Controle.plan(UI)
	local same = #pe.Errors == 0 and #pe.Screens == #pf.Screens
	for i, s in pf.Screens do
		local e = pe.Screens[i]
		same = same and e ~= nil and e.Name == s.Name and #e.Elements == #s.Elements and e.Fiche.Id == s.Fiche.Id and #e.Fiche.Rules == #s.Fiche.Rules
	end
	check(same, `extrait : mêmes écrans, éléments et règles ({#pe.Screens} écran(s), {#pe.Errors} erreur(s))`)
	local re, rf = Controle.run(good, pe, Find), Controle.run(good, pf, Find)
	check(re.Status == "OK" and re.Targets == rf.Targets and re.Checked == rf.Checked, `extrait sur la bonne pose : {re.Status}, {re.Targets}/{rf.Targets} cibles`)
	local bad = goodTree()
	chain(bad, "UI_Rewards", "Preview_3", "RewardName").Text = "READY!"
	check(Controle.run(bad, pe, Find).Status == "ECARTS", "extrait : READY! au repos trouvé aussi")
end

print(`banc controle1612 : {CHECKS} vérification(s), {FAILS} échec(s)`)
