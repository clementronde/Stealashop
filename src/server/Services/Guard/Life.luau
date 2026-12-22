--!strict
-- Guard/Life (serveur, 22/12, L-987, note docs/claude/notes/2026-12-22_vigile_sifflote.md) : module d'aide de GuardService
-- (sous-dossier : le Loader ne le démarre pas). Interrupteur Features.GuardLife / GuardLifeDev (Shared/LiveFeatures, lu à
-- chaque pas). Dit aux clients ce que fait un vigile de jour ; GuardLifeController le montre (animations, notes, sifflet,
-- chaise). Lecture seule : ni vitesse, ni détection, ni chrono, ni état du vigile n'est touché ici.
--
-- Attributs du modèle, écrits seulement quand ils changent :
--   GuardLife       "Walk" (ronde, en marche), "Pause" (ronde, arrêté à un point), "Notice" (il vient de remarquer
--                   quelqu'un), "Sleep" (Sleeping Guards, endormi pendant sa ronde), "Chase" (départ en poursuite) ;
--                   absent : rien à montrer (trot, inspection, retour, capture…)
--   GuardLifeAt     heure serveur du début de cet état (joueur arrivé en cours)
--   GuardLifeUntil  heure serveur de fin de la pause ou du sommeil (un rachat du boost la repousse) ; absent sinon
--   GuardLifeStore  nom du magasin du vigile (vitre cassée ou non, joueur dans le même magasin)
-- GuardLife est écrit en dernier : un client qui voit l'état voit déjà ses heures.
-- Un état n'est posé que si son animation est dans le modèle (NEEDS) : sans la livraison de Clément, aucun attribut.
--
-- API : Life.Tick(guard, now, notice?, inspection?, sleep?)   GuardService.step, vigile de jour, après son pas

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local LiveFeatures = require((ReplicatedStorage :: any).Shared.LiveFeatures) :: any

local SWITCH = "GuardLife"
local STATE = "GuardLife"
local AT = "GuardLifeAt"
local UNTIL = "GuardLifeUntil"
local STORE = "GuardLifeStore"
local NEEDS: { [string]: { string } } = {
	Walk = { "GuardStrollIdle" },
	Pause = { "GuardStrollIdle" },
	Notice = { "GuardHuh" },
	Sleep = { "GuardDoze" },
	Chase = { "WhistleRun", "WhistleGiant" },
}

local Life = {}

local function has(model: Model, state: string): boolean
	local folder = model:FindFirstChild("Animations")
	for _, name in NEEDS[state] do
		if folder ~= nil and folder:FindFirstChild(name) ~= nil then
			return true
		end
	end
	return false
end

local function busy(rec: any): boolean
	return rec ~= nil and rec.phase ~= nil and rec.phase ~= "Idle"
end

-- État à montrer et, pour la pause et le sommeil, son heure serveur de fin.
local function read(guard: any, now: number, notice: any, inspection: any, sleep: any): (string?, number?)
	if guard.state == "Chase" then
		return "Chase", nil
	elseif guard.state ~= "Patrol" then
		return nil, nil
	end
	if sleep ~= nil and sleep.Blocks(guard) then
		local untilAt = if sleep.Config then Workspace:GetAttribute(sleep.Config.EndsAtAttribute) else nil
		return "Sleep", if type(untilAt) == "number" then untilAt else nil
	end
	if busy(notice) then
		return if notice.phase == "Notice" then "Notice" else nil, nil
	elseif busy(inspection) then
		return nil, nil
	elseif guard.pauseUntil > now then
		return "Pause", Workspace:GetServerTimeNow() + (guard.pauseUntil - now)
	end
	return "Walk", nil
end

function Life.Tick(guard: any, now: number, notice: any, inspection: any, sleep: any)
	local model: Model = guard.model
	local state: string?, untilAt: number? = nil, nil
	if LiveFeatures.On(SWITCH) then
		state, untilAt = read(guard, now, notice, inspection, sleep)
		if state ~= nil and not has(model, state) then
			state, untilAt = nil, nil
		end
	end
	local before = model:GetAttribute(STATE)
	if state == before then
		-- Même état : seule la fin du sommeil peut bouger (rachat du boost).
		if state == "Sleep" and model:GetAttribute(UNTIL) ~= untilAt then
			model:SetAttribute(UNTIL, untilAt)
		end
		return
	end
	model:SetAttribute(STORE, if state ~= nil and guard.store then guard.store.Name else nil)
	model:SetAttribute(AT, if state ~= nil then Workspace:GetServerTimeNow() else nil)
	model:SetAttribute(UNTIL, untilAt)
	model:SetAttribute(STATE, state)
end

return Life
