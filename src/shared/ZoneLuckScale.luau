--!strict
-- ZoneLuckScale (L-441, L-538 ; Cantin 28/11, variante B de docs/claude/notes/proposition-luck-zones.md) : échelle
-- d'AFFICHAGE de la luck (« ×N LUCK ») et de la cote (« 1 IN N ») de l'ouverture d'un colis de rayon de magasin PNJ, par
-- zone ; réglages : Config/ShelfOpen.ZoneDisplay. Purement visuel : le tirage, les vrais nombres des journaux et de la
-- télémétrie et Formulas.UnboxOdds ne changent pas. Sans Roblox (module pur, commun au serveur et au client).
--   luck(zone, s, bought)  L = s × bought, la vraie luck totale (s = la chance tirée avec les gains des coups, SANS la
--                          luck achetée ; bought = Server Luck, ×3 Luck, arbre) ; affiché : bas × (haut / bas)^u ×
--                          max(L / LuckRef, 1), u = ln(L) / ln(LuckRef) borné à [0, 1]. 01/12 (Cantin : « plus le
--                          multiplicateur de chance derrière est grand, plus le nombre doit être grand ») : fonction de L
--                          seule, strictement croissante dès L ≥ 1 et continue en LuckRef ; avant, la luck achetée
--                          multipliait à part (×8 acheté montrait ×8, ×6 tiré montrait ×9,4) et la chance tirée plafonnait à
--                          LuckRef (×80 montrait comme ×40). Au-delà de LuckRef (achats, événement), le haut de la zone
--                          est dépassé en proportion ;
--   odds(zone, n)          bas × (haut / bas)^v, v = ln(n) / ln(OddsRef) borné à [0, 1] ; n = la vraie cote du plan ;
--   ease(t)                1 − (1 − t)^Ease : montée rapide puis lente (Ease = 2 : 0,44 à 25 %, 0,75 à 50 %) ;
--   rise(zone, kind, final, t)  valeur montrée à la part t de l'ouverture : bas × (final / bas)^ease(t), de bas à final ;
--                          pour la luck, bas = 1 (Cantin 29/11 : le premier multiplicateur vu est toujours ×1) ;
--   progress(value, from, to, linear)  part de la montée faite (0 à 1) d'une valeur réelle entre from et to.
-- Toutes croissantes : un meilleur tirage ou un objet plus rare donne toujours un plus grand nombre ; le bas d'une zone
-- est le haut de la précédente (aucune valeur d'une zone sous une valeur de la zone d'en dessous).
-- Interrupteur Features.ZoneLuckScale (partout) ou ZoneLuckScaleDev (jeu DEV seulement, Config/ProductIds.IsDev) ;
-- coupé, module ou réglages absents : on() = false, l'affichage d'avant. En variante B, le plus grand nombre affiché
-- vaut 1T (10^12) × la vraie luck ÷ LuckRef au-delà de LuckRef : sous 2^53 tant que L < 360 000 ; jamais réutilisé dans
-- un calcul.

local ZoneLuckScale = {}

export type Kind = "Luck" | "Odds"

local function config(): any
	local ok, value = pcall(function(): any
		local Config = script.Parent:WaitForChild("Config")
		local module = Config:FindFirstChild("ShelfOpen")
		return if module then (require(module :: any) :: any).ZoneDisplay else nil
	end)
	return if ok and type(value) == "table" then value else nil
end

local DISPLAY: any = config()

local function featureOn(name: string): boolean
	local ok, on = pcall(function(): boolean
		local Config = script.Parent:WaitForChild("Config")
		local Features = require(Config:WaitForChild("Features")) :: any
		if Features[name] == true then
			return true
		end
		if Features[name .. "Dev"] ~= true then
			return false
		end
		local ProductIds = require(Config:WaitForChild("ProductIds")) :: any
		return ProductIds.IsDev == true
	end)
	return ok and on == true
end

function ZoneLuckScale.on(): boolean
	return DISPLAY ~= nil and featureOn("ZoneLuckScale")
end

local function finite(value: any): number?
	if type(value) == "number" and value == value and value > -math.huge and value < math.huge then
		return value
	end
	return nil
end

local function boundsOf(kind: Kind, zone: number): (number, number)
	local list = if DISPLAY then (if kind == "Luck" then DISPLAY.LuckBounds else DISPLAY.OddsBounds) else nil
	local pair = if type(list) == "table" then list[zone] else nil
	local lo = if type(pair) == "table" then finite(pair[1]) else nil
	local hi = if type(pair) == "table" then finite(pair[2]) else nil
	local low = math.max(lo or 1, 1)
	return low, math.max(hi or low, low)
end

-- Zone lisible (entier de 1 au nombre de plages de LuckBounds), sinon nil.
function ZoneLuckScale.zone(value: any): number?
	local z = finite(value)
	local count = if DISPLAY and type(DISPLAY.LuckBounds) == "table" then #DISPLAY.LuckBounds else 0
	if z == nil or z ~= math.floor(z) or z < 1 or z > count then
		return nil
	end
	return z
end

local function position(value: number, ref: any): number
	local r = finite(ref)
	if r == nil or r <= 1 then
		return 1
	end
	local v = finite(value) or 1
	return math.clamp(math.log(math.max(v, 1)) / math.log(r), 0, 1)
end

function ZoneLuckScale.luck(zone: number, s: number, bought: number?): number
	local lo, hi = boundsOf("Luck", zone)
	local total = math.max(finite(s) or 1, 0) * math.max(finite(bought) or 1, 1)
	local ref = if DISPLAY then finite(DISPLAY.LuckRef) else nil
	local beyond = if ref ~= nil and ref > 1 then math.max(total / ref, 1) else 1
	return lo * (hi / lo) ^ position(total, ref) * beyond
end

function ZoneLuckScale.odds(zone: number, n: number): number
	local lo, hi = boundsOf("Odds", zone)
	return lo * (hi / lo) ^ position(n, if DISPLAY then DISPLAY.OddsRef else nil)
end

function ZoneLuckScale.ease(t: number): number
	local power = if DISPLAY then finite(DISPLAY.Ease) else nil
	local x = math.clamp(finite(t) or 0, 0, 1)
	return 1 - (1 - x) ^ math.max(power or 1, 0.01)
end

-- Cantin 29/11 (bug « on rentre dans une boutique et on voit tout de suite ×100 ») : la luck montrée part toujours de ×1
-- au début de l'ouverture, puis monte jusqu'à la valeur de la zone ; la cote garde son départ au bas de la zone.
function ZoneLuckScale.rise(zone: number, kind: Kind, final: number, t: number): number
	local lo = if kind == "Luck" then 1 else boundsOf(kind, zone)
	local top = math.max(finite(final) or lo, lo)
	return lo * (top / lo) ^ ZoneLuckScale.ease(t)
end

-- Part (0 à 1) de la montée faite par `value`, de `from` à `to` : en écart (linear : gains des coups, qui s'ajoutent à
-- la base) ou en rapport (montées géométriques) ; `to` ≤ `from` : 1 (rien à monter).
function ZoneLuckScale.progress(value: number, from: number, to: number, linear: boolean?): number
	local v, a, b = finite(value), finite(from), finite(to)
	if v == nil or a == nil or b == nil or a <= 0 or b <= a * (1 + 1e-9) then
		return 1
	end
	local f = if linear == true then (v - a) / (b - a) else math.log(math.max(v, 1e-12) / a) / math.log(b / a)
	return if f == f then math.clamp(f, 0, 1) else 0
end

return ZoneLuckScale
