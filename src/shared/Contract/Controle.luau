--!strict
-- Contrôle commun en lecture seule (protocole « Du visuel au jeu », Cantin 16/12 :
-- docs/claude/protocole-livraison/PROTOCOLE.md, sections 2, 4 et 5). Il lit une racine exacte (StarterGui en Edit, ou un
-- faux arbre de banc) et les fiches de Contract/UI (UI.Fiches), avec les règles du ContractChecker pour les éléments du
-- contrat de chaque écran (Contract/Find : chaque segment parmi les descendants du précédent, un nom unique sauf UI.Twins,
-- Class, Template caché, noms réservés). Il ne demande aucun service, n'écrit rien, ne connecte rien, n'attend rien et
-- ne requiert rien : l'appelant lui passe le contrat (UI) et la règle de recherche (Find). Ni le jeu ni le ContractChecker
-- ne le chargent ; lanceur Studio et mode d'emploi : tools/ironix/contrat/.
--
-- API :
--   Controle.plan(UI, ids?) -> Plan            fiches choisies (toutes sans ids) et éléments du contrat de leurs écrans ;
--                                               Plan.Errors : fiche inconnue, écran hors contrat, règle sans
--                                               correspondance ou sans contrôle (le rapport sera INCOMPLET)
--   Controle.run(root, plan, Find, profil?) -> Report    profil « service » (défaut) ou « candidat »
--   Controle.format(report) -> string           rapport lisible (une ligne par constat)
-- Report.Status : « OK » (aucun écart sur ce qui est mesuré), « ECARTS » (au moins un écart bloquant) ou « INCOMPLET »
-- (erreur de script, règle sans correspondance, zéro cible, mesure obligatoire impossible) ; jamais OK par défaut.
-- Gravités d'une ligne : ECART (bloque le composant), A_POSER (règle d'un profil plus avancé que celui du contrôle),
-- PISTE (à regarder, ne bloque pas), INFO, NON_MESURE, INCOMPLET.

local Controle = {}

export type Line = {
	Gravity: string,
	Code: string,
	Screen: string,
	Path: string,
	Expected: string,
	Observed: string,
	Owner: string,
	Proof: string,
	Fiche: string,
}

export type Report = {
	Status: string,
	Profile: string,
	Lines: { Line },
	Checked: number, -- mesures faites
	Targets: number, -- objets réellement trouvés et mesurés
	Counts: { [string]: number },
}

type Element = { Path: string, Class: string?, Template: boolean?, Optional: boolean?, Note: string? }
type ScreenPlan = { Name: string, Class: string, Elements: { Element }, Fiche: any, Twins: any }
export type Plan = { Screens: { ScreenPlan }, Reserved: { [string]: boolean }, Errors: { string } }

type FindLike = { all: (Instance, string) -> { Instance } }

local RULE_KEYS: { [string]: boolean } = {
	Path = true, Under = true, Pattern = true, Child = true, Min = true, Class = true, Action = true,
	ForbiddenWords = true, Hidden = true, Layout = true, Distinct = true, Profile = true, Owner = true, Why = true,
}
local CHECK_KEYS = { "Class", "Action", "ForbiddenWords", "Hidden", "Layout", "Distinct" }
local PROFILES: { [string]: number } = { service = 1, candidat = 2, propose = 3 }
local GRAVITY_ORDER = { "INCOMPLET", "ECART", "A_POSER", "PISTE", "NON_MESURE", "INFO" }

-- Le chemin est-il un élément du contrat de l'écran, ou le début d'un de ses chemins ?
local function inContract(elements: { Element }, path: string): boolean
	for _, element in elements do
		if element.Path == path or string.sub(element.Path, 1, #path + 1) == path .. "." then
			return true
		end
	end
	return false
end

function Controle.plan(UI: any, ids: { string }?): Plan
	local plan: Plan = { Screens = {}, Reserved = {}, Errors = {} }
	for _, name in (UI.ReservedNames or {}) :: { string } do
		plan.Reserved[name] = true
	end
	local fiches = UI.Fiches
	if type(fiches) ~= "table" or #fiches == 0 then
		table.insert(plan.Errors, "Contract/UI : aucune fiche (UI.Fiches)")
		return plan
	end
	local wanted: { [string]: boolean }? = nil
	if ids ~= nil then
		local set: { [string]: boolean } = {}
		for _, id in ids do
			set[id] = true
		end
		wanted = set
	end
	local seen: { [string]: boolean } = {}
	for _, fiche in fiches do
		if wanted ~= nil and not wanted[fiche.Id] then
			continue
		end
		seen[fiche.Id] = true
		-- Éléments du contrat de l'écran : toutes ses entrées (comme le ContractChecker et le banc a312).
		local elements: { Element } = {}
		local class: string? = nil
		for _, screen in UI.Screens do
			if screen.Name == fiche.Screen then
				class = screen.Class
				for _, element in screen.Elements do
					table.insert(elements, element)
				end
			end
		end
		if class == nil then
			table.insert(plan.Errors, `{fiche.Id} : écran {fiche.Screen} absent de Contract/UI.Screens`)
			continue
		end
		if type(fiche.Rules) ~= "table" or #fiche.Rules == 0 then
			table.insert(plan.Errors, `{fiche.Id} : fiche sans règle`)
		end
		for index, rule in fiche.Rules or {} do
			local where = `{fiche.Id} règle {index}`
			for key in rule do
				if not RULE_KEYS[key] then
					table.insert(plan.Errors, `{where} : champ inconnu « {key} »`)
				end
			end
			if PROFILES[rule.Profile] == nil then
				table.insert(plan.Errors, `{where} : profil inconnu « {tostring(rule.Profile)} »`)
			end
			if rule.Owner ~= "Clément" and rule.Owner ~= "code" then
				table.insert(plan.Errors, `{where} : responsable inconnu « {tostring(rule.Owner)} »`)
			end
			local hasCheck = false
			for _, key in CHECK_KEYS do
				if rule[key] ~= nil then
					hasCheck = true
				end
			end
			if rule.Path == nil and rule.Under == nil then
				table.insert(plan.Errors, `{where} : ni Path ni Under`)
			elseif rule.Path ~= nil and rule.Under ~= nil then
				table.insert(plan.Errors, `{where} : Path et Under ensemble`)
			elseif rule.Under ~= nil and (type(rule.Pattern) ~= "string" or type(rule.Min) ~= "number") then
				table.insert(plan.Errors, `{where} : famille sans Pattern ou sans Min`)
			end
			local anchor: string? = rule.Path or rule.Under
			if anchor ~= nil and not inContract(elements, anchor) then
				table.insert(plan.Errors, `{where} : « {anchor} » sans correspondance dans le contrat de {fiche.Screen}`)
			end
			-- Un chemin du contrat vérifie au moins sa présence ; une famille doit porter un contrôle.
			if rule.Under ~= nil and not hasCheck and rule.Child == nil then
				table.insert(plan.Errors, `{where} : famille sans contrôle`)
			end
		end
		table.insert(plan.Screens, {
			Name = fiche.Screen,
			Class = class :: string,
			Elements = elements,
			Fiche = fiche,
			Twins = if type(UI.Twins) == "table" then UI.Twins[fiche.Screen] else nil,
		})
	end
	if wanted ~= nil then
		for id in wanted do
			if not seen[id] then
				table.insert(plan.Errors, `fiche {id} absente de Contract/UI.Fiches`)
			end
		end
	end
	return plan
end

-- Lecture protégée d'une propriété : (true, valeur) ou (false, erreur).
local function read(inst: Instance, property: string): (boolean, any)
	return pcall(function()
		return (inst :: any)[property]
	end)
end

-- Chemin complet lisible (GetFullName des vrais objets, reconstruit pour les faux).
local function fullName(inst: Instance): string
	local parts = {}
	local node: Instance? = inst
	while node ~= nil and node.Parent ~= nil do
		table.insert(parts, 1, node.Name)
		node = node.Parent
	end
	if node ~= nil then
		table.insert(parts, 1, node.Name)
	end
	return table.concat(parts, ".")
end

local function words(text: string): { [string]: boolean }
	local set: { [string]: boolean } = {}
	for word in string.gmatch(string.upper(text), "%a+") do
		set[word] = true
	end
	return set
end

-- Doublons voulus d'UI.Twins (même règle que le ContractChecker) : un exemplaire par cadre de Containers.
local function wantedTwins(twins: any, name: string, matches: { Instance }): boolean
	if twins == nil or table.find(twins.Names, name) == nil then
		return false
	end
	local used: { [string]: boolean } = {}
	for _, match in matches do
		local container: string? = nil
		for _, candidate in twins.Containers do
			if match:FindFirstAncestor(candidate) ~= nil then
				container = candidate
				break
			end
		end
		if container == nil or used[container] then
			return false
		end
		used[container] = true
	end
	return true
end

function Controle.run(root: Instance?, plan: Plan, Find: FindLike, profile: string?): Report
	local runProfile = profile or "service"
	local report: Report = { Status = "INCOMPLET", Profile = runProfile, Lines = {}, Checked = 0, Targets = 0, Counts = {} }
	local function add(gravity: string, code: string, screen: string, path: string, expected: string, observed: string, owner: string, proof: string, fiche: string)
		table.insert(report.Lines, {
			Gravity = gravity, Code = code, Screen = screen, Path = path, Expected = expected, Observed = observed,
			Owner = owner, Proof = proof, Fiche = fiche,
		})
		report.Counts[gravity] = (report.Counts[gravity] or 0) + 1
	end
	if PROFILES[runProfile] == nil or runProfile == "propose" then
		add("INCOMPLET", "PROFIL", "", "", "service ou candidat", runProfile, "code", "profil du contrôle", "")
	end
	for _, err in plan.Errors do
		add("INCOMPLET", "REGLE", "", "", "règles cohérentes avec Contract/UI", err, "code", "Controle.plan", "")
	end
	if root == nil then
		add("INCOMPLET", "RACINE", "", "", "une racine exacte (StarterGui)", "aucune", "code", "argument root", "")
	end
	if #plan.Screens == 0 then
		add("INCOMPLET", "ZERO_ECRAN", "", "", "au moins un écran à contrôler", "aucun", "code", "Controle.plan", "")
	end
	if root == nil then
		return report
	end
	local base = root :: Instance

	-- Gravité d'un défaut selon le profil de la règle et celui du contrôle.
	local function gravityOf(ruleProfile: string): string
		if ruleProfile == "propose" then
			return "PISTE"
		end
		if (PROFILES[ruleProfile] or 9) <= (PROFILES[runProfile] or 0) then
			return "ECART"
		end
		return "A_POSER"
	end

	for _, screen in plan.Screens do
		local fiche = screen.Fiche
		local ficheId: string = fiche.Id
		local name = screen.Name
		local ok: boolean, err: any = pcall(function(): ()
			-- 1. Racine de l'écran : enfant direct, unique, de la bonne classe ; aucune copie active à côté.
			local found: { Instance } = {}
			for _, child in base:GetChildren() do
				if child.Name == name then
					table.insert(found, child)
				elseif string.sub(child.Name, 1, #name + 1) == name .. "_" and child:IsA("LayerCollector") then
					report.Checked += 1
					local readOk, enabled = read(child, "Enabled")
					if not readOk then
						add("INCOMPLET", "MESURE", name, child.Name, "Enabled lisible", tostring(enabled), "code", fullName(child), ficheId)
					elseif enabled == true then
						add("ECART", "DOUBLON_ACTIF", name, child.Name, `un seul écran actif ({name})`, `{child.Name} aussi actif (Enabled = true)`, "Clément", `{fullName(child)}.Enabled = true`, ficheId)
					else
						add("PISTE", "COPIE_CHEMIN_ACTIF", name, child.Name, "candidat hors du chemin actif (protocole 4.3)", `{child.Name} dans {base.Name}, désactivé, cloné chez chaque joueur`, "Clément", `{fullName(child)}.Enabled = false`, ficheId)
					end
				end
			end
			report.Checked += 1
			if #found == 0 then
				add("ECART", "ECRAN_ABSENT", name, "", `{name} ({screen.Class}) dans {base.Name}`, "absent", "Clément", `{fullName(base)} : aucun enfant {name}`, ficheId)
				return
			elseif #found > 1 then
				add("ECART", "DOUBLON_ECRAN", name, "", `un seul {name}`, `{#found} écrans portent ce nom`, "Clément", `{fullName(base)} : {#found} × {name}`, ficheId)
			end
			local gui = found[1]
			report.Targets += 1
			if not gui:IsA(screen.Class) then
				add("ECART", "CLASSE", name, "", screen.Class, gui.ClassName, "Clément", fullName(gui), ficheId)
				return
			end

			-- 2. Éléments du contrat de l'écran : mêmes règles que ContractChecker.checkScreen.
			local resolved: { [string]: Instance } = {}
			local reported: { [string]: boolean } = {}
			local function walk(path: string, optional: boolean, owner: string, fromFiche: boolean, ruleGravity: string): Instance?
				local current: Instance = gui
				local walked = ""
				for segment in string.gmatch(path, "[^%.]+") do
					walked = if walked == "" then segment else `{walked}.{segment}`
					local matches = Find.all(current, segment)
					report.Checked += 1
					if #matches == 0 then
						if optional then
							if not fromFiche then
								add("INFO", "FACULTATIF_ABSENT", name, path, "facultatif", "absent", owner, `{fullName(current)} : aucun descendant {segment}`, ficheId)
							end
						elseif not reported[walked] then
							reported[walked] = true
							add(ruleGravity, "ABSENT", name, path, `{walked} présent`, "absent", owner, `{fullName(current)} : aucun descendant {segment}`, ficheId)
						end
						return nil
					end
					if #matches > 1 and not reported[walked .. "*"] and not wantedTwins(screen.Twins, segment, matches) then
						reported[walked .. "*"] = true
						local where = {}
						for i = 1, math.min(#matches, 3) do
							table.insert(where, fullName(matches[i]))
						end
						add(ruleGravity, "DOUBLON", name, walked, `un seul « {segment} »`, `{#matches} éléments portent ce nom`, owner, table.concat(where, " ; "), ficheId)
					end
					current = matches[1]
				end
				return current
			end
			for _, element in screen.Elements do
				local target = walk(element.Path, element.Optional == true, "Clément", false, "ECART")
				if target == nil then
					continue
				end
				report.Targets += 1
				resolved[element.Path] = target
				if element.Class and not target:IsA(element.Class) then
					add("ECART", "CLASSE", name, element.Path, element.Class, target.ClassName, "Clément", fullName(target), ficheId)
				end
				if element.Template and target:IsA("GuiObject") then
					local readOk, visible = read(target, "Visible")
					if readOk and visible == true then
						add("ECART", "TEMPLATE_VISIBLE", name, element.Path, "Visible = false (cloné par le code)", "Visible = true", "Clément", `{fullName(target)}.Visible = true`, ficheId)
					end
				end
			end
			for _, descendant in gui:GetDescendants() do
				if plan.Reserved[descendant.Name] then
					add("ECART", "NOM_RESERVE", name, descendant.Name, "nom qui n'est pas une propriété Roblox", descendant.Name, "Clément", fullName(descendant), ficheId)
				end
			end

			-- 3. Règles de la fiche.
			for _, rule in fiche.Rules do
				local gravity = gravityOf(rule.Profile)
				local owner: string = rule.Owner
				local targets: { Instance } = {}
				local label: string = rule.Path or `{rule.Under}/{rule.Pattern}{if rule.Child then "." .. rule.Child else ""}`
				if rule.Path ~= nil then
					local target = resolved[rule.Path] or walk(rule.Path, false, owner, true, gravity)
					if target then
						table.insert(targets, target)
					end
				else
					local under = walk(rule.Under, rule.Min == 0, owner, true, gravity)
					if under ~= nil then
						local members = {}
						for _, descendant in under:GetDescendants() do
							if string.match(descendant.Name, rule.Pattern) then
								table.insert(members, descendant)
							end
						end
						report.Checked += 1
						if #members < rule.Min then
							add(gravity, "FAMILLE", name, label, `au moins {rule.Min}`, `{#members}`, owner, fullName(under), ficheId)
						end
						for _, member in members do
							if rule.Child ~= nil then
								local children = Find.all(member, rule.Child)
								if #children > 1 then
									add(gravity, "DOUBLON", name, `{member.Name}.{rule.Child}`, `un seul « {rule.Child} »`, `{#children}`, owner, fullName(member), ficheId)
								end
								local first: Instance? = children[1]
								if first then
									table.insert(targets, first)
								end
							else
								table.insert(targets, member)
							end
						end
					end
				end
				for _, target in targets do
					report.Targets += 1
					local shown = fullName(target)
					if rule.Class ~= nil then
						report.Checked += 1
						if not target:IsA(rule.Class) then
							add(gravity, "CLASSE", name, label, rule.Class, target.ClassName, owner, shown, ficheId)
						end
					end
					if rule.Action then
						report.Checked += 1
						if not target:IsA("GuiButton") then
							add(gravity, "BOUTON", name, label, "un vrai bouton (TextButton ou ImageButton)", target.ClassName, owner, `{shown} est un {target.ClassName} : {rule.Why}`, ficheId)
						else
							for _, property in { "Active", "Interactable" } do
								local readOk, value = read(target, property)
								if not readOk then
									add("NON_MESURE", "MESURE", name, label, `{property} = true`, "propriété illisible ici", owner, shown, ficheId)
								elseif value == false then
									add(gravity, "BOUTON_INACTIF", name, label, `{property} = true`, `{property} = false`, owner, `{shown}.{property} = false`, ficheId)
								end
							end
						end
					end
					if rule.ForbiddenWords ~= nil then
						report.Checked += 1
						local readOk, text = read(target, "Text")
						if not readOk or type(text) ~= "string" then
							add("INCOMPLET", "MESURE", name, label, "un texte lisible (TextLabel, TextButton, TextBox)", `{target.ClassName} sans Text`, owner, shown, ficheId)
						else
							local present = words(text)
							for _, word in rule.ForbiddenWords do
								if present[word] then
									add(gravity, "ETAT_AU_REPOS", name, label, `texte de repos, sans « {word} » ({rule.Why})`, `« {text} »`, owner, `{shown}.Text = "{text}"`, ficheId)
									break
								end
							end
						end
					end
					if rule.Hidden then
						report.Checked += 1
						local readOk, visible = read(target, "Visible")
						if not readOk then
							add("INCOMPLET", "MESURE", name, label, "Visible lisible", tostring(visible), owner, shown, ficheId)
						elseif visible ~= false then
							add(gravity, "VISIBLE_AU_REPOS", name, label, `Visible = false au repos ({rule.Why})`, "Visible = true", owner, `{shown}.Visible = true`, ficheId)
						end
					end
					if rule.Layout then
						report.Checked += 1
						local hasLayout = false
						for _, child in target:GetChildren() do
							if child:IsA("UIGridStyleLayout") then
								hasLayout = true
							end
						end
						if not hasLayout then
							add(gravity, "SANS_LAYOUT", name, label, "un UIGridLayout ou UIListLayout (cartes clonées rangées)", "aucun", owner, `{shown} : aucun UIGridStyleLayout`, ficheId)
						end
					end
					if rule.Distinct ~= nil then
						report.Checked += 1
						local hasLayout = false
						for _, child in target:GetChildren() do
							if child:IsA("UIGridStyleLayout") then
								hasLayout = true
							end
						end
						if not hasLayout then
							local positions: { [string]: string } = {}
							for _, childName in rule.Distinct do
								local child: Instance? = Find.all(target, childName)[1]
								if child then
									local readOk, position = read(child, "Position")
									if not readOk then
										add("INCOMPLET", "MESURE", name, `{label}.{childName}`, "Position lisible", tostring(position), owner, fullName(child), ficheId)
									else
										local key = tostring(position)
										if positions[key] ~= nil then
											add(gravity, "SUPERPOSES", name, `{label}.{childName}`, `position distincte de {positions[key]}`, `même Position {key}`, owner, fullName(child), ficheId)
										else
											positions[key] = childName
										end
									end
								end
							end
						end
					end
				end
			end
			for _, what in fiche.NotMeasured or {} do
				add("NON_MESURE", "EDIT", name, "", what, "non mesuré en Edit", "—", `Play : {fiche.Tests}`, ficheId)
			end
		end)
		if not ok then
			add("INCOMPLET", "ERREUR_SCRIPT", name, "", "contrôle sans erreur", tostring(err), "code", "pcall", ficheId)
		end
	end

	if (report.Counts.INCOMPLET or 0) > 0 or report.Targets == 0 or report.Checked == 0 then
		if report.Targets == 0 and (report.Counts.INCOMPLET or 0) == 0 then
			add("INCOMPLET", "ZERO_CIBLE", "", "", "au moins une cible mesurée", "zéro", "code", "racine sans écran du plan", "")
		end
		report.Status = "INCOMPLET"
	elseif (report.Counts.ECART or 0) > 0 then
		report.Status = "ECARTS"
	else
		report.Status = "OK"
	end
	return report
end

function Controle.format(report: Report): string
	local out = {}
	table.insert(out, `[Contrôle] profil {report.Profile} : {report.Status} ({report.Targets} cible(s), {report.Checked} mesure(s))`)
	for _, gravity in GRAVITY_ORDER do
		for _, line in report.Lines do
			if line.Gravity == gravity then
				local where = if line.Path ~= "" then `{line.Screen}.{line.Path}` else line.Screen
				table.insert(out, `[Contrôle] {gravity} {line.Code} {line.Fiche} | {where} | attendu : {line.Expected} | observé : {line.Observed} | responsable : {line.Owner} | preuve : {line.Proof}`)
			end
		end
	end
	local counts = {}
	for _, gravity in GRAVITY_ORDER do
		table.insert(counts, `{gravity} {report.Counts[gravity] or 0}`)
	end
	table.insert(out, `[Contrôle] bilan : {report.Status} ; {table.concat(counts, ", ")}`)
	return table.concat(out, "\n")
end

return Controle
