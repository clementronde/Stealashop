--!strict
-- Reveal/GrowPlan (client, L-706 ; VFX-005, essai 4 du LAB validé par Clément le 10/12 ; Features.UnboxRevealGrow /
-- UnboxRevealGrowDev ; valeurs : Config/Unbox.RevealVfx ; détail : docs/claude/vfx/revelation-VFX-005.md). Calculs purs
-- de la révélation « façon œuf », sans service ni instance (un banc les lit tels quels) ; Reveal/RevealGrow les joue.
-- Rien n'est décidé ici : le poids final est celui du serveur (RevealStarted), seul le chemin pour y arriver est montré.
--
--   build(cfg, weight, window) -> Plan?   étapes entre Grow (0) et Top (window s) ; nil sans poids (> 0).
--     - N étapes = window / StepGap (arrondi en dessous), entre 1 et Steps, réparties également : étape i à (i − 1) ×
--       window / N (la dernière un écart avant Top, comme l'essai 4 : 7 étapes de 0,87 s pour 6,1 s) ;
--     - le compteur part de min(StartWeight, poids) et vise, à l'étape i, le poids à i / N du chemin en logarithme ;
--       chaque rafale dure StepBurst s, en courbe en S sur le logarithme ; la dernière finit sur le poids exact ;
--     - paliers (Milestones : 100, puis 1 000) franchis par la rafale de l'étape i (i ≥ 2) : la rafale d'avant finit
--       sur 99 (999) Hold s avant l'étape i, le compteur y bute, puis au temps de l'étape i le chiffre rond claque
--       (bam), reste Show s, et la rafale reprend jusqu'à la cible de l'étape. Franchi dès l'étape 1 : la cible de
--       l'étape 1 devient 99 (999) et le bam passe à l'étape 2. Une seule étape, ou deux paliers sur la même : pas de
--       pause (la montée les traverse) ;
--     - Flash : étapes impaires (1re, 3e, 5e…) et chaque bam (FX_Unbox_WeightFlash ; sinon FX_Unbox_WeightStep) ;
--     - Side : SideColumnsAfter s après le bam de 1 000 kg, sinon après l'étape SideColumnsStep (nil s'il n'y en a pas) ;
--     - Accent : LastAccent.After s après la dernière étape.
--   events(plan) -> { Event }             effets de la révélation dans l'ordre (At, Kind, Step).
--   value(plan, t) -> number               kg montrés t s après Grow (le chiffre rond pendant un bam).
--   pose(cfg, plan, t) -> (rx, ry, vib, freeze)
--     rx : largeur (le ressort : 1 / (1 + écart), écrasement au palier), ry : hauteur (écrasée juste avant un bam),
--     vib : vibration (fraction de la hauteur de l'écran, sinus piloté par le temps pendant que le compteur bute),
--     freeze : vrai pendant le gel de la pose au bam (l'appelant garde la taille de l'objet de ce moment).
--   textScale(cfg, plan, t) -> number      ressort de la ligne du poids et gonflement au changement de couleur.
--   halo(cfg, plan, t) -> number           opacité au centre du halo or (0 avant la 1re étape).
--   colorIndex(cfg, kg) -> number          ligne de WeightColors pour ce poids.
--   rhythm(cfg, moment) -> number          rythme de FX_Unbox_Ambient (AmbientRhythm), 0 si inconnu.
--   window(cfg, sizeClass, base) -> number L-759 : durée de Grow à Top : GrowWindow[classe] s'il dépasse base, sinon base.

local GrowPlan = {}

export type Milestone = {
	At: number,
	Hold: number,
	Hz: number,
	Amp: number,
	Crush: number,
	CrushY: number,
	CrushX: number,
	Freeze: number,
	Show: number,
}

export type Step = {
	Index: number,
	At: number, -- s après Grow
	From: number, -- kg au début de la rafale (le chiffre rond après un bam)
	To: number, -- kg à la fin de la rafale
	BurstAt: number, -- début de la rafale (At, ou At + Show après un bam)
	BurstTime: number,
	Flash: boolean,
	Milestone: Milestone?, -- bam de cette étape
}

export type Plan = {
	Start: number, -- kg montrés au Reveal
	Final: number, -- kg du serveur
	Window: number,
	Gap: number,
	Steps: { Step },
	Colors: { { At: number, Index: number } }, -- changements de couleur de la ligne, dans l'ordre
	Side: number?,
	Accent: number?,
}

export type Event = { At: number, Kind: string, Step: number }

local function finite(x: any): boolean
	return type(x) == "number" and x == x and x > -math.huge and x < math.huge
end

local function logLerp(a: number, b: number, e: number): number
	if e <= 0 then
		return a
	elseif e >= 1 then
		return b
	end
	local la, lb = math.log(math.max(a, 1e-3)), math.log(math.max(b, 1e-3))
	return math.exp(la + (lb - la) * e)
end

local function sCurve(u: number): number
	u = math.clamp(u, 0, 1)
	return (1 - math.cos(math.pi * u)) / 2
end

-- Courbe { { t, v } } lue en t : linéaire entre deux clés (cosinus après la première si `cosine`).
local function curve(points: { { number } }, t: number, cosine: boolean?): number
	local first = points[1]
	if first == nil then
		return 0
	end
	if t <= first[1] then
		return first[2]
	end
	for i = 1, #points - 1 do
		local a, b = points[i], points[i + 1]
		if t <= b[1] then
			local span = b[1] - a[1]
			local x = if span > 0 then (t - a[1]) / span else 1
			if cosine and i > 1 then
				x = (1 - math.cos(x * math.pi)) / 2
			end
			return a[2] + (b[2] - a[2]) * x
		end
	end
	return points[#points][2]
end
GrowPlan.curve = curve

function GrowPlan.colorIndex(cfg: any, kg: number): number
	local index = 1
	for i, row in cfg.WeightColors do
		if kg >= row.From then
			index = i
		end
	end
	return index
end

function GrowPlan.rhythm(cfg: any, moment: string): number
	local value = cfg.AmbientRhythm[moment]
	return if finite(value) then math.max(value, 0) else 0
end

-- L-759 : sans animation Grow<Classe>, la fenêtre de repli (base) est trop courte pour les étapes ; GrowWindow (par classe,
-- Small à défaut) la remplace quand il est plus long. Réglage absent ou illisible : base.
function GrowPlan.window(cfg: any, sizeClass: string, base: number): number
	local list = cfg.GrowWindow
	local wanted = if type(list) == "table" then list[sizeClass] or list.Small else nil
	if finite(wanted) and wanted > 0 and (not finite(base) or wanted > base) then
		return wanted
	end
	return base
end

-- Instant où la rafale de `step` passe `kg` (nil si elle ne le passe pas).
local function crossing(step: Step, kg: number): number?
	if step.Milestone and step.Milestone.At == kg then
		return step.At
	end
	if not (step.From < kg and kg <= step.To) then
		return nil
	end
	local la, lb = math.log(math.max(step.From, 1e-3)), math.log(math.max(step.To, 1e-3))
	if lb <= la then
		return step.BurstAt
	end
	local e = (math.log(kg) - la) / (lb - la)
	local u = math.acos(math.clamp(1 - 2 * e, -1, 1)) / math.pi
	return step.BurstAt + u * step.BurstTime
end

function GrowPlan.build(cfg: any, weight: number, window: number): Plan?
	if not finite(weight) or weight <= 0 then
		return nil
	end
	local span = if finite(window) and window > 0 then window else 0
	local maxSteps = math.max(math.floor(cfg.Steps), 1)
	local count = math.clamp(math.floor(span / math.max(cfg.StepGap, 1e-3)), 1, maxSteps)
	local gap = span / count
	local start = math.min(math.max(cfg.StartWeight, 1e-3), weight)
	-- Cibles en logarithme : v[0] = départ, v[count] = poids du serveur.
	local v: { [number]: number } = { [0] = start }
	for i = 1, count do
		v[i] = if i == count then weight else logLerp(start, weight, i / count)
	end
	local bams: { [number]: Milestone } = {}
	if count >= 2 then
		local list = table.clone(cfg.Milestones)
		table.sort(list, function(a: any, b: any): boolean
			return a.At < b.At
		end)
		for _, m in list do
			local round: number = m.At
			local at: number? = nil
			for i = 1, count do
				if v[i - 1] < round and round <= v[i] then
					at = i
					break
				end
			end
			if at == 1 then
				-- Franchi dès la 1re étape : elle finit sur le chiffre d'avant, le bam passe à l'étape 2.
				if v[0] < round - 1 and bams[2] == nil then
					v[1] = round - 1
					at = 2
				else
					at = nil
				end
			end
			if at ~= nil and bams[at] == nil then
				local before = at - 1
				local from = if bams[before] then bams[before].At else v[before - 1]
				if from < round - 1 then
					v[before] = round - 1
					bams[at] = m :: Milestone
				end
			end
		end
	end
	local steps: { Step } = {}
	for i = 1, count do
		local at = (i - 1) * gap
		local bam = bams[i]
		local burstAt = at + (if bam then bam.Show else 0)
		local nextBam = bams[i + 1]
		local burstTime = cfg.StepBurst
		if nextBam then
			-- La rafale finit sur 99 (999) Hold s avant le bam suivant (essai 4 : plus longue qu'une rafale ordinaire).
			burstTime = math.max(i * gap - nextBam.Hold - burstAt, 0.05)
		end
		table.insert(steps, {
			Index = i,
			At = at,
			From = if bam then bam.At else v[i - 1],
			To = v[i],
			BurstAt = burstAt,
			BurstTime = burstTime,
			Flash = i % 2 == 1 or bam ~= nil,
			Milestone = bam,
		})
	end
	local plan: Plan = {
		Start = start,
		Final = weight,
		Window = span,
		Gap = gap,
		Steps = steps,
		Colors = {},
		Side = nil,
		Accent = nil,
	}
	-- Changements de couleur de la ligne du poids, dans l'ordre (le gonflement part de là).
	local shown = GrowPlan.colorIndex(cfg, start)
	for index = shown + 1, #cfg.WeightColors do
		local from: number = cfg.WeightColors[index].From
		for _, step in steps do
			local when = crossing(step, from)
			if when then
				table.insert(plan.Colors, { At = when, Index = index })
				break
			end
		end
	end
	table.sort(plan.Colors, function(a: { At: number, Index: number }, b: { At: number, Index: number }): boolean
		return a.At < b.At
	end)
	for _, step in steps do
		if step.Milestone and step.Milestone.At >= 1000 then
			plan.Side = step.At + cfg.SideColumnsAfter
		end
	end
	if plan.Side == nil and steps[cfg.SideColumnsStep] then
		plan.Side = steps[cfg.SideColumnsStep].At + cfg.SideColumnsAfter
	end
	plan.Accent = steps[#steps].At + cfg.LastAccent.After
	return plan
end

function GrowPlan.events(plan: Plan): { Event }
	local list: { Event } = {}
	for _, step in plan.Steps do
		table.insert(list, { At = step.At, Kind = if step.Flash then "Flash" else "Step", Step = step.Index })
		if step.Milestone then
			table.insert(list, { At = step.At, Kind = "Milestone", Step = step.Index })
		end
	end
	if plan.Side then
		table.insert(list, { At = plan.Side, Kind = "Side", Step = 0 })
	end
	if plan.Accent then
		table.insert(list, { At = plan.Accent, Kind = "Accent", Step = #plan.Steps })
	end
	-- Stable : à temps égal, l'ordre d'insertion (étape, puis son bam).
	for i = 2, #list do
		local j = i
		while j > 1 and list[j - 1].At > list[j].At do
			list[j - 1], list[j] = list[j], list[j - 1]
			j -= 1
		end
	end
	return list
end

-- Dernière étape commencée à t (nil avant la 1re).
local function current(plan: Plan, t: number): Step?
	local found: Step? = nil
	for _, step in plan.Steps do
		if t >= step.At then
			found = step
		end
	end
	return found
end

function GrowPlan.value(plan: Plan, t: number): number
	local step = current(plan, t)
	if step == nil then
		return plan.Start
	end
	if t < step.BurstAt and step.Milestone then
		return step.Milestone.At
	end
	local u = if step.BurstTime > 0 then (t - step.BurstAt) / step.BurstTime else 1
	if u >= 1 then
		return step.To
	end
	return logLerp(step.From, step.To, sCurve(u))
end

function GrowPlan.pose(cfg: any, plan: Plan, t: number): (number, number, number, boolean)
	local rx, ry, vib, freeze = 1, 1, 0, false
	local step = current(plan, t)
	if step then
		local gel = if step.Milestone then step.Milestone.Freeze else 0
		local u = math.max(0, t - step.At - gel)
		local spring = cfg.Spring
		if u <= spring[#spring][1] then
			rx = 1 / (1 + curve(spring, u))
		end
	end
	for _, s in plan.Steps do
		local m = s.Milestone
		if m then
			local bam = s.At
			local hold = bam - m.Hold
			local crush = bam - m.Crush
			if t >= hold and t < crush then
				local u = (t - hold) / math.max(crush - hold, 1e-3)
				local k = 0.5 + 0.5 * u * u
				vib = k * m.Amp * math.sin(2 * math.pi * m.Hz * (t - hold))
			elseif t >= crush and t < bam then
				local k = math.clamp((t - crush) / math.max(m.Crush * 0.5, 1e-3), 0, 1)
				local e = 1 - (1 - k) ^ 2
				rx *= 1 + m.CrushX * e
				ry = 1 - m.CrushY * e
			elseif t >= bam and t < bam + m.Freeze then
				rx *= 1 + m.CrushX
				ry = 1 - m.CrushY
				freeze = true
			end
		end
	end
	return rx, ry, vib, freeze
end

function GrowPlan.textScale(cfg: any, plan: Plan, t: number): number
	local step = current(plan, t)
	if step == nil then
		return 1
	end
	local pulse = 0
	local skipAttack = false
	for _, change in plan.Colors do
		local d = t - change.At
		if change.At >= step.At and change.At <= step.At + cfg.PulseOverSpring then
			skipAttack = true
		end
		if d >= 0 and d < cfg.PulseTime then
			local amount: number = cfg.WeightColors[change.Index].Pulse
			pulse = math.max(pulse, amount * (1 - d / cfg.PulseTime) ^ 2)
		end
	end
	local u = t - step.At
	local keys = cfg.WeightSpring
	local spring = 1
	if u < keys[#keys][1] and not (skipAttack and u < cfg.PulseOverSpring) then
		spring = curve(keys, u, true)
	end
	return spring * (1 + pulse)
end

function GrowPlan.halo(cfg: any, plan: Plan, t: number): number
	if t < 0 or #plan.Steps == 0 then
		return 0
	end
	local h = cfg.Halo
	local o = h.Base
	for _, step in plan.Steps do
		local d = t - step.At
		if d >= 0 and d < h.PulseTime then
			o = math.max(o, h.Base + h.Pulse * (1 - d / h.PulseTime))
		end
	end
	local fade = if h.FadeIn > 0 then math.clamp(t / h.FadeIn, 0, 1) else 1
	return math.clamp(o * fade, 0, h.Max)
end

return GrowPlan
