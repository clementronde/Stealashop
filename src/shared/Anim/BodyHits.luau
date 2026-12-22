--!strict
-- BodyHits (Cantin 22/12, L-988, règle de Clément : docs/claude/notes/2026-12-22_coups_corps_entier.md) : coups corps entier à
-- l'arrêt, haut du corps en mouvement, et joie sur le coup qui casse la vitre. Côté client, joueur local seulement ; branché
-- par HitController. Interrupteur Features.FullBodyHits / FullBodyHitsDev, lu à chaque appel. Noms par arme :
-- Config/Tools (HitAnimationsFull, FinishAnimation) ; réglages : Config/AnimFeel.BodyHits. Une arme dont une seule des
-- animations *_Full manque garde sa série d'avant, sans rien changer. L-998 : une arme `FullHits` joue `<Nom>_Full` pour chacun
-- de ses HitAnimations, un par un : celui dont le *_Full manque se joue en haut du corps, même à l'arrêt.
--
-- La joie : seulement chez le joueur dont le coup casse la vitre, sur ce coup-là, une fois (confirmation : `breaker` de
-- WindowBroken, jamais WindowHit).
--   1. au clic, coup qui doit casser (WindowController.WouldBreak) : *_Finish (le coup PUIS la joie), sinon coup normal ;
--   2. à son marqueur CheerStart : ce joueur a cassé cette vitre ? la joie continue ; sinon, ou pas encore : arrêt en fondu ;
--   3. un coup normal a cassé (PV mal connus) : *_Finish à partir de CheerStart, perso à l'arrêt seulement, sans coup de plus ;
--   4. pendant *_Finish avant CheerStart, puis pendant la joie : aucun nouveau coup (Blocks).
-- Perso qui se met à marcher : pendant un *_Full ou avant CheerStart, la version haut du corps prend la suite au même moment du
-- geste (les pieds ne glissent pas), sans joie ; pendant la joie, elle s'arrête en fondu.
--
--   BodyHits.on() -> boolean
--   BodyHits.names(def, moving, has) -> { string }?   série de l'arme `def` ; nil : pas de version corps entier, comme avant
--   BodyHits.alike(series, last) -> string?           le nom de `series` qui est le même coup que `last` (jamais deux fois de suite)
--   BodyHits.finish(def, has) -> string?              le *_Finish de l'arme, s'il est livré (et sa série aussi)
--   BodyHits.new(env) -> Session
--     session:Launch(name, windowId?) -> track?       joue un coup ; `windowId` : c'est un *_Finish sur cette vitre
--     session:Struck(windowId, tool, character)       un coup part au serveur sur cette vitre
--     session:Broken(windowId, mine)                  vitre cassée ; `mine` : par le joueur local
--     session:Blocks() -> boolean                     aucun nouveau coup pour l'instant
--     session:Stop(fade)                              capture : tout s'arrête

local Shared = script.Parent.Parent
local ConfigFolder = Shared:WaitForChild("Config")
local AnimFeel = require(ConfigFolder:WaitForChild("AnimFeel"))
local Features = require(ConfigFolder:WaitForChild("Features")) :: any

local Settings = AnimFeel.BodyHits
local CHEER_START = "CheerStart" -- marqueur, et image clé du même nom, de Clément

local FULL = "_Full"

export type ToolDef = {
	HitAnimations: { string },
	HitAnimationsFull: { string }?,
	FinishAnimation: string?,
	FullHits: boolean?,
}

export type Env = {
	Play: (name: string) -> AnimationTrack?,
	PlayAt: (name: string, at: (track: AnimationTrack) -> number, fade: number) -> AnimationTrack?,
	Stop: (name: string, fade: number) -> (),
	Swap: (from: string, to: string, shift: number, fade: number) -> (),
	Moving: () -> boolean,
	-- Le *_Finish à jouer pour cet outil si la joie est possible maintenant (en main, vivant, à l'arrêt, pas attrapé), sinon nil.
	CheerName: (tool: Tool, character: Model) -> string?,
	-- Abandonne le coup en attente sur cette vitre ; false : un coup est en route sur une autre cible.
	CancelPending: (windowId: string) -> boolean,
	Step: (callback: () -> ()) -> () -> (), -- appelle `callback` à chaque image ; rend l'arrêt
}

type Active = {
	name: string,
	track: AnimationTrack,
	phase: string, -- "Full", "Hit" (*_Finish avant CheerStart), "Cheer", "Ghost" (passé au haut du corps : son marqueur Impact seul sert)
	windowId: string?,
	mine: boolean,
	at: number,
	off: { () -> () },
}

type Strike = { windowId: string, tool: Tool, character: Model, at: number }

type Fields = { env: Env, active: Active?, upper: string?, strike: Strike? }

local BodyHits = {}
local Session = {}
Session.__index = Session
export type Session = typeof(setmetatable({} :: Fields, Session))

local isDev = (function(): boolean
	local module = ConfigFolder:FindFirstChild("ProductIds")
	if module == nil or not module:IsA("ModuleScript") then
		return false
	end
	local ok, result = pcall(require, module :: any)
	return ok and type(result) == "table" and (result :: any).IsDev == true
end)()

function BodyHits.on(): boolean
	return Features.FullBodyHits == true or (Features.FullBodyHitsDev == true and isDev)
end

-- La version haut du corps d'un coup corps entier ; nil : ce n'en est pas un.
local function upperOf(name: string): string?
	return Settings.Upper[name] or string.match(name, `^(.+){FULL}$`)
end

function BodyHits.names(def: ToolDef, moving: boolean, has: (string) -> boolean): { string }?
	if def.FullHits and BodyHits.on() then
		local series: { string } = {}
		for _, name in def.HitAnimations do
			table.insert(series, if not moving and has(name .. FULL) then name .. FULL else name)
		end
		return series
	end
	local full = def.HitAnimationsFull
	if full == nil or #full == 0 or not BodyHits.on() then
		return nil
	end
	local upper: { string } = {}
	for _, name in full do
		if not has(name) then
			return nil
		end
		table.insert(upper, upperOf(name) or name)
	end
	return if moving then upper else full
end

function BodyHits.alike(series: { string }, last: string?): string?
	if last == nil then
		return nil
	end
	local same = upperOf(last) or last
	for _, name in series do
		if (upperOf(name) or name) == same then
			return name
		end
	end
	return nil
end

function BodyHits.finish(def: ToolDef, has: (string) -> boolean): string?
	local name = def.FinishAnimation
	return if name and BodyHits.names(def, false, has) ~= nil and has(name) then name else nil
end

function BodyHits.new(env: Env): Session
	return setmetatable({ env = env, active = nil, upper = nil, strike = nil } :: Fields, Session)
end

local function clear(self: Session)
	local active = self.active
	self.active = nil
	if active then
		for _, off in active.off do
			off()
		end
	end
end

-- Moment de la décision : la joie continue si le serveur a confirmé la casse, sinon la piste s'arrête.
local function decide(self: Session, active: Active)
	if self.active ~= active then
		return
	end
	if active.phase == "Hit" and active.mine then
		active.phase = "Cheer"
	elseif active.phase == "Hit" or active.phase == "Ghost" then
		clear(self)
		self.env.Stop(active.name, Settings.NoCheerFade)
	end
end

local function step(self: Session, active: Active)
	if self.active ~= active then
		return
	end
	if not active.track.IsPlaying or os.clock() - active.at > Settings.MaxSeconds then
		clear(self) -- finie, ou jamais chargée : ne bloque plus rien
		return
	end
	if active.phase == "Hit" and os.clock() - active.at > Settings.DecideMaxWait then
		decide(self, active) -- marqueur CheerStart jamais venu
		return
	end
	if active.phase == "Ghost" or not self.env.Moving() then
		return
	end
	if active.phase == "Cheer" then
		clear(self)
		self.env.Stop(active.name, Settings.CheerFade)
		return
	end
	local upper = upperOf(active.name)
	if upper then
		self.upper = upper
		self.env.Swap(active.name, upper, if active.phase == "Hit" then Settings.FinishShift else 0, Settings.SwapFade)
	end
	active.phase = "Ghost"
end

local function follow(self: Session, name: string, track: AnimationTrack, phase: string, windowId: string?): Active
	local active: Active = {
		name = name,
		track = track,
		phase = phase,
		windowId = windowId,
		mine = false,
		at = os.clock(),
		off = {},
	}
	self.active = active
	table.insert(active.off, self.env.Step(function()
		step(self, active)
	end))
	return active
end

function Session.Launch(self: Session, name: string, windowId: string?): AnimationTrack?
	local before = self.active
	local upper = self.upper
	clear(self)
	self.upper = nil
	if before and before.name ~= name then
		self.env.Stop(before.name, Settings.SwapFade)
	end
	if upper and upper ~= name then
		self.env.Stop(upper, Settings.SwapFade)
	end
	local track = self.env.Play(name)
	if track == nil then
		return nil
	end
	if windowId then
		self.strike = nil -- la joie se décide à CheerStart, jamais après
		local active = follow(self, name, track, "Hit", windowId)
		local ok, signal = pcall(function()
			return track:GetMarkerReachedSignal(CHEER_START)
		end)
		if ok and signal then
			local connection = signal:Connect(function()
				decide(self, active)
			end)
			table.insert(active.off, function()
				connection:Disconnect()
			end)
		end
	elseif upperOf(name) then
		follow(self, name, track, "Full", nil)
	end
	return track
end

function Session.Struck(self: Session, windowId: string, tool: Tool, character: Model)
	local active = self.active
	if active and active.windowId ~= nil then
		return -- le coup du *_Finish : sa joie se décide à CheerStart
	end
	self.strike = { windowId = windowId, tool = tool, character = character, at = os.clock() }
end

function Session.Broken(self: Session, windowId: string, mine: boolean)
	local active = self.active
	if active and active.windowId == windowId then
		active.mine = mine
		return
	end
	local strike = self.strike
	if strike == nil or strike.windowId ~= windowId then
		return
	end
	self.strike = nil
	if not mine or self:Blocks() or os.clock() - strike.at > Settings.StrikeMemory or not BodyHits.on() then
		return
	end
	local name = self.env.CheerName(strike.tool, strike.character)
	if name == nil or not self.env.CancelPending(windowId) then
		return
	end
	-- Le coup normal en cours laisse la place à la joie, dans le même fondu.
	local upper = self.upper
	clear(self)
	self.upper = nil
	if active then
		self.env.Stop(active.name, Settings.CheerFade)
	end
	if upper then
		self.env.Stop(upper, Settings.CheerFade)
	end
	local track = self.env.PlayAt(name, function(found: AnimationTrack): number
		local ok, at = pcall(function(): number
			return found:GetTimeOfKeyframe(CHEER_START)
		end)
		return if ok and type(at) == "number" and at > 0 then at else Settings.CheerStart
	end, Settings.CheerFade)
	if track then
		follow(self, name, track, "Cheer", windowId)
	end
end

function Session.Blocks(self: Session): boolean
	local active = self.active
	return active ~= nil and (active.phase == "Hit" or active.phase == "Cheer") and active.track.IsPlaying
end

function Session.Stop(self: Session, fade: number)
	local active = self.active
	local upper = self.upper
	clear(self)
	self.upper = nil
	self.strike = nil
	if active then
		self.env.Stop(active.name, fade)
	end
	if upper then
		self.env.Stop(upper, fade)
	end
end

return BodyHits
