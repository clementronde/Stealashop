-- Banc tutoarrows : voir run.sh. SOURCES[chemin] = texte (sans \r), VERBOSE : posés par run.sh.
local checks, fails = 0, 0
local function check(cond: any, label: string)
	checks += 1
	if cond then
		if VERBOSE then print("ok    " .. label) end
	else
		fails += 1
		print("ÉCHEC " .. label)
	end
end
local function has(name: string, needle: string): boolean
	return string.find(SOURCES[name], needle, 1, true) ~= nil
end

-- Interrupteurs dans Config/Features : éteint en PROD, allumé en DEV.
local F = "shared/Config/Features.luau"
check(has(F, "\tTutorialArrowsCleanup = false,"), "Features : TutorialArrowsCleanup false (PROD)")
check(has(F, "\tTutorialArrowsCleanupDev = true,"), "Features : TutorialArrowsCleanupDev true (DEV)")

-- Vrai module sur faux arbre.
local function load(features: any, isDev: boolean): any
	local config = {}
	function config:FindFirstChild(name: string): any
		if name == "ProductIds" then return { IsDev = isDev } end
		return nil
	end
	config.Features = features
	local root = { Config = config }
	local script = { Parent = root }
	local fakeRequire = function(m: any): any
		if m == config.Features then return features end
		return m
	end
	local chunk = assert(loadstring("local script, require = ...\n" .. SOURCES["shared/TutorialArrows.luau"], "TutorialArrows"))
	-- require(script.Parent.Config.Features) rend Features ; require(ProductIds) rend sa table
	return (chunk :: any)(script, fakeRequire)
end

local off = load({ TutorialArrowsCleanup = false, TutorialArrowsCleanupDev = true }, false)
check(off.Enabled() == false, "PROD, interrupteurs éteints : nettoyage éteint")
local dev = load({ TutorialArrowsCleanup = false, TutorialArrowsCleanupDev = true }, true)
check(dev.Enabled() == true, "DEV : nettoyage allumé")
local devOff = load({ TutorialArrowsCleanup = false, TutorialArrowsCleanupDev = false }, true)
check(devOff.Enabled() == false, "DEV, Dev coupé : éteint")
local all = load({ TutorialArrowsCleanup = true, TutorialArrowsCleanupDev = false }, false)
check(all.Enabled() == true, "TutorialArrowsCleanup partout : allumé en PROD")

-- Active : tuto en cours seulement avec un TutorialStep > 0.
check(dev.Active(nil) == false, "attribut absent (jamais de tuto) : pas de tuto en cours")
check(dev.Active(0) == false, "TutorialStep 0 (tuto fini) : pas de tuto en cours")
check(dev.Active(3) == true, "TutorialStep 3 : tuto en cours")
check(dev.Active(13) == true, "TutorialStep 13 (fin, message) : tuto en cours")
check(dev.Active("x") == false, "attribut d'un autre type : pas de tuto")

-- Branchement : tuto fini + nettoyage allumé => aucune flèche ; sinon comme avant (condition lue dans les sources).
local T = "client/Controllers/TutorialController.luau"
check(has(T, 'require(Shared:WaitForChild("TutorialArrows"))'), "TutorialController lit Shared/TutorialArrows")
check(has(T, 'GetAttribute("TutorialStep") == 0'), "TutorialController : tuto fini = TutorialStep 0")
check(has(T, "if tutorialOver() then\n\t\tif arrow then\n\t\t\tarrow.folder:Destroy()"), "updateArrow : flèche, repère détruits à la fin du tuto")
check(has(T, "and not covered() and not tutorialOver()"), "updateTargetHighlight : plus de contour à la fin du tuto")
local N = "client/Controllers/TensionController.luau"
check(has(N, 'require(Shared:WaitForChild("TutorialArrows"))'), "TensionController lit Shared/TutorialArrows")
check(has(N, 'TutorialArrows.Enabled() and not TutorialArrows.Active(localPlayer:GetAttribute("TutorialStep"))'), "TensionController : pas de chevrons hors tuto")
check(has(N, "carrying = false"), "TensionController : carrying coupé donc clearChevrons")

-- Tableau de décision (réplique de la condition de TensionController) : (nettoyage, TutorialStep) -> chevrons posés.
local function chevrons(mod: any, step: any): boolean
	local carrying = true
	if carrying and mod.Enabled() and not mod.Active(step) then carrying = false end
	return carrying
end
check(chevrons(dev, 0) == false, "DEV, tuto fini, objet porté : aucun chevron")
check(chevrons(dev, nil) == false, "DEV, profil sans tuto, objet porté : aucun chevron")
check(chevrons(dev, 12) == true, "DEV, pendant le tuto, objet porté : chevrons comme avant")
check(chevrons(off, 0) == true, "PROD éteint, tuto fini : chevrons comme avant")

print(`banc tutoarrows : {checks} vérification(s), {fails} échec(s)`)
