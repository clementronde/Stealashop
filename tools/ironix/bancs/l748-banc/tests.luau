--!nocheck
-- L-748 : scénarios (voir run.sh). SOURCES est posé par run.sh.
local checks, fails = 0, 0
local function check(ok, what)
	checks += 1
	if not ok then
		fails += 1
		print("ÉCHEC : " .. what)
	elseif VERBOSE then
		print("ok : " .. what)
	end
end
-- Faux Color3 (Rarities) : valeurs factices.
Color3 = setmetatable({}, { __index = function() return function() return {} end end })
local DEV_GAME = 10774974820 -- GameId du jeu DEV (ProductIds.IsDev)

-- Faux arbre script/require sur les sources de shared ; `edit(path, src)` retouche une source avant chargement.
local function world(gameId, edit)
	local fakeGame = { GameId = gameId, PlaceId = 0, PrivateServerOwnerId = 0 }
	function fakeGame:GetService(_name)
		return setmetatable({}, { __index = function() return function() return false end end })
	end
	local nodes = {}
	local function node(path)
		if nodes[path] then return nodes[path] end
		local n = { __path = path, __kids = {} }
		n.Name = string.match(path, "([^/]+)$") or path
		nodes[path] = n
		local parentPath = string.match(path, "^(.*)/[^/]+$")
		if parentPath then
			local p = node(parentPath)
			n.Parent = p
			p.__kids[n.Name] = n
		end
		function n:FindFirstChild(child) return self.__kids[child] end
		function n:WaitForChild(child) return assert(self.__kids[child], "WaitForChild " .. child) end
		function n:GetChildren() local l = {} for _, k in self.__kids do table.insert(l, k) end return l end
		function n:IsA(class) return class == "ModuleScript" or class == "Instance" end
		function n:GetAttribute() return nil end
		function n:GetFullName() return self.__path end
		setmetatable(n, { __index = function(self, k) return rawget(self, "__kids")[k] end })
		return n
	end
	for path in SOURCES do node((string.gsub(path, "%.luau$", ""))) end
	local cache = {}
	local function req(n)
		local path = n.__path
		if cache[path] ~= nil then return cache[path] end
		local src = assert(SOURCES[path .. ".luau"], "source absente : " .. path)
		if edit then src = edit(path, src) end
		local fn = assert(loadstring(src, "=" .. path))
		local env = setmetatable({ script = n, game = fakeGame }, { __index = getfenv(0) })
		env.require = req
		setfenv(fn, env)
		cache[path] = fn()
		return cache[path]
	end
	return req(node("shared").Config.Items), req(node("shared").Config.Features)
end

-- Retouche des lignes « Clé = valeur » de Config/Features (chacune doit être trouvée une fois).
local function features(subs)
	return function(path, src)
		if path == "shared/Config/Features" then
			for _, p in subs do
				local out, n = string.gsub(src, p[1], p[2])
				assert(n == 1, p[1] .. " introuvable")
				src = out
			end
		end
		return src
	end
end

local XMAS = { "Z3_Smartphone", "Z5_PistoletLaser", "Z5_RobotDore", "Z5_EtoileTombee", "Z5_RoverSpatial", "Z5_CombinaisonDoree", "Z5_EpeePlasma", "Z5_Fusee", "Z5_SoucoupeVolante", "Z5_AlienEnBocal", "Z5_PlaneteAnneaux", "Z5_TrouNoir" }
local PREHISTO = { "Z4_FeuDeCamp", "Z4_TRex", "Z6_Amphore", "Z6_FoudreDeZeus" }

local function has(Items, ids, wanted, label)
	for _, id in ids do
		check((Items.OtherAssets[`ITM_{id}`] == true) == wanted, `{label} : ITM_{id} {if wanted then "toléré" else "pas toléré"}`)
	end
end

local ALL_ON, F1 = world(DEV_GAME)
check(F1.ItemsChristmasSpaceDev == true and F1.ItemsPrehistoGreeceDev == true, "Features : zones à thème allumées en DEV")
-- Allumés : les objets des zones à thème sont au catalogue actif, jamais « de l'autre catalogue ».
for _, id in XMAS do
	if id ~= "Z3_Smartphone" then check(ALL_ON.ById[id] ~= nil, `allumé : {id} au catalogue`) end
end
has(ALL_ON, { "Z5_PistoletLaser", "Z5_SoucoupeVolante", "Z5_Meteorite", "Z4_TRex", "Z6_Amphore" }, false, "DEV allumé")

local XM_OFF = world(DEV_GAME, features({ { "ItemsChristmasSpaceDev = true", "ItemsChristmasSpaceDev = false" } }))
for _, id in XMAS do
	if id ~= "Z3_Smartphone" then
		check(XM_OFF.ById[id] == nil or id == "Z5_Meteorite", `Noël et Espace coupés : {id} hors catalogue`)
		check(XM_OFF.OtherAssets[`ITM_{id}`] == true, `Noël et Espace coupés : ITM_{id} toléré`)
	end
end
has(XM_OFF, { "Z4_TRex", "Z6_Amphore" }, false, "Noël et Espace coupés (Préhisto et Grèce allumés)")

local PG_OFF = world(DEV_GAME, features({ { "ItemsPrehistoGreeceDev = true", "ItemsPrehistoGreeceDev = false" } }))
has(PG_OFF, PREHISTO, true, "Préhistoire et Grèce coupées")
has(PG_OFF, { "Z5_PistoletLaser" }, false, "Préhistoire et Grèce coupées (Espace allumé)")

local PROD = world(0)
has(PROD, { "Z5_PistoletLaser", "Z5_SoucoupeVolante", "Z5_TrouNoir" }, true, "PROD (v2)")
has(PROD, PREHISTO, true, "PROD (v2)")
local PROD_V3 = world(0, features({ { "ItemsV3 = false", "ItemsV3 = true" } }))
has(PROD_V3, { "Z5_PistoletLaser", "Z5_SoucoupeVolante", "Z5_TrouNoir" }, true, "PROD, v3 seule")
has(PROD_V3, PREHISTO, true, "PROD, v3 seule")
-- Un objet inventé n'est jamais toléré.
check(ALL_ON.OtherAssets.ITM_Z5_Inconnu == nil and PROD.OtherAssets.ITM_Z5_Inconnu == nil, "objet inconnu : jamais toléré")

print(`banc l748 : {checks} vérification(s), {fails} échec(s)`)
