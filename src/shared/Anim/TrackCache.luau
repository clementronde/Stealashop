--!strict
-- TrackCache (perf phase 2, Cantin 18/12) : une piste par Animator et par animation, chargée une seule fois puis rejouée.
-- Chaque LoadAnimation garde ≈ 3,8 Ko qu'un Destroy ne rend pas (mesuré au LAB le 29/11, note de Reveal/Unbox), et un
-- Animator refuse au-delà de 256 pistes : un objet exposé qui repasse près de la caméra, une caisse ou un cadeau ne
-- rechargent donc plus leur animation. Même règle que AnimPlayer et le cache de Reveal/Unbox :
--   - un AnimationId remplacé (mise à jour de Clément, contrat 2.4) recharge la piste ;
--   - un Animator qui quitte le jeu (objet détruit ou remplacé, personnage réapparu) libère ses pistes (Stop + Destroy) ;
--     une piste d'un ancien Animator ne rejoue jamais.
-- Interrupteur Features.AnimTrackCache / AnimTrackCacheDev, lu à chaque appel ; coupé : un LoadAnimation à chaque appel,
-- exactement comme avant. Le code appelant garde ses réglages (Looped, Priority, Play, Stop) : seule la piste est partagée.
--
-- API (client) :
--   TrackCache.Enabled() -> boolean
--   TrackCache.Load(animator, animation) -> AnimationTrack?   (nil si le chargement échoue)
--   TrackCache.Release(animator)                              libère tout de suite les pistes d'un Animator
--   TrackCache.Count(animator) -> number                      pistes gardées (pour les bancs)

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config")
local Features = require(Config:WaitForChild("Features")) :: any

-- Config/ProductIds chargé s'il est là ; sans lui, IsDev faux (PROD), comme ItemLoopController.
local isDev = (function(): boolean
	local module = Config:FindFirstChild("ProductIds")
	if module ~= nil then
		local ok, result = pcall(require, module :: any)
		if ok and type(result) == "table" then
			return (result :: any).IsDev == true
		end
	end
	return false
end)()

type Entry = { id: string, track: AnimationTrack }

local caches: { [Animator]: { [Animation]: Entry } } = {}
local watchers: { [Animator]: { RBXScriptConnection } } = {}

local TrackCache = {}

function TrackCache.Enabled(): boolean
	return Features.AnimTrackCache == true or (Features.AnimTrackCacheDev == true and isDev)
end

local function drop(track: AnimationTrack)
	pcall(function()
		track:Stop(0)
		track:Destroy()
	end)
end

function TrackCache.Release(animator: Animator)
	local tracks = caches[animator]
	local links = watchers[animator]
	caches[animator] = nil
	watchers[animator] = nil
	if links then
		for _, link in links do
			link:Disconnect()
		end
	end
	if tracks then
		for _, entry in tracks do
			drop(entry.track)
		end
	end
end

local function loadNew(animator: Animator, animation: Animation): AnimationTrack?
	local ok, loaded = pcall(function(): AnimationTrack
		return animator:LoadAnimation(animation)
	end)
	return if ok then loaded else nil
end

function TrackCache.Load(animator: Animator, animation: Animation): AnimationTrack?
	if not TrackCache.Enabled() then
		return loadNew(animator, animation)
	end
	local tracks = caches[animator]
	if tracks == nil then
		local created: { [Animation]: Entry } = {}
		tracks = created
		caches[animator] = created
		watchers[animator] = {
			animator.Destroying:Connect(function()
				TrackCache.Release(animator)
			end),
			animator.AncestryChanged:Connect(function()
				if not animator:IsDescendantOf(game) then
					TrackCache.Release(animator)
				end
			end),
		}
	end
	local list: { [Animation]: Entry } = tracks :: any
	local cached = list[animation]
	if cached and cached.id == animation.AnimationId then
		return cached.track
	end
	if cached then
		list[animation] = nil
		drop(cached.track)
	end
	local track = loadNew(animator, animation)
	if track then
		list[animation] = { id = animation.AnimationId, track = track }
	end
	return track
end

function TrackCache.Count(animator: Animator): number
	local count = 0
	local tracks = caches[animator]
	if tracks == nil then
		return 0
	end
	for _ in tracks do
		count += 1
	end
	return count
end

return TrackCache
