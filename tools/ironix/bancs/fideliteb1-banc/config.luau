-- Banc fideliteb1, partie « config » : interrupteurs du lot B1 (Config/Features) et clic de la construction « Lego » (F-087,
-- L-384 : Shop_BuildClick choisi par Clément, repli UI_Click). Config/ShopBuild et Features chargés sur DeepFreeze ;
-- ShopBuildController lu en texte (le choix du son à chaque pièce).
local checks, fails = 0, 0
local function check(ok, label)
	checks += 1
	if ok then
		if VERBOSE then
			print("ok    " .. label)
		end
	else
		fails += 1
		print("ÉCHEC " .. label)
	end
end
local DeepFreeze = assert(loadstring(FREEZE_SOURCE, "DeepFreeze"))()
local function configOf(source, name)
	local fn = assert(loadstring(source, name))
	setfenv(fn, setmetatable({
		script = { Parent = { DeepFreeze = DeepFreeze } },
		require = function(m)
			return m
		end,
		game = nil,
	}, { __index = _G }))
	return fn()
end
local Features = configOf(FEAT_SOURCE, "Features")
for _, name in { "CameraShakeOwner", "AnimFreezeFactor", "ShatterSubstep", "ShopBuildClickSound" } do
	check(Features[name] == false and Features[name .. "Dev"] == true, `Features : {name} éteint en PROD (C2), {name}Dev allumé`)
end
local ok, ShopBuild = pcall(configOf, SHOPBUILD_SOURCE, "ShopBuild")
check(ok and ShopBuild.PopSound == "UI_Click", "ShopBuild.PopSound reste UI_Click (coupé, et repli)")
local okClick, click = pcall(function()
	return ShopBuild.BuildClickSound
end)
check(ok and okClick and click == "Shop_BuildClick", "ShopBuild.BuildClickSound = Shop_BuildClick (L-384)")
local c = BUILD_SOURCE
check(c:find('live.On("ShopBuildClickSound")', 1, true) ~= nil, "ShopBuildController : interrupteur ShopBuildClickSound lu par LiveFeatures (rallumable sans republier)")
check(
	c:find("local template = if buildClickOn() then MarkerSounds.find(ShopBuild.BuildClickSound) else nil", 1, true) ~= nil
		and c:find("template = template or MarkerSounds.find(ShopBuild.PopSound)", 1, true) ~= nil,
	"chaque pièce : Shop_BuildClick allumé, UI_Click coupé ou si le son manque"
)
print(`banc fideliteb1 config : {checks} vérification(s), {fails} échec(s)`)
