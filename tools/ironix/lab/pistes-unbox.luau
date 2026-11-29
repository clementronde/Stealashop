--!nocheck
-- pistes-unbox (29/11, branche pistes-prise) : contrôle dans un Play du LAB, CÔTÉ CLIENT (barre de commande en contexte
-- client, ou execute_luau sur le client du Play). Simule 3 ouvertures de colis de suite avec le vrai module
-- Reveal/Unbox (pas de serveur, rien n'est gagné ni sauvegardé : scène locale seule), puis fait réapparaître le perso et
-- en simule une 4e. Pendant chaque ouverture, il relève les pistes Unbox_* qui jouent sur l'Animator du perso
-- (GetPlayingAnimationTracks à chaque image) et la mémoire du tag Animation.
-- Attendu avec le correctif : une seule piste par animation Unbox_* distincte et par Animator (les 3 colis rejouent
-- les mêmes pistes) ; après la réapparition, de nouvelles pistes (une par animation) sur le nouvel Animator, aucune des
-- anciennes. Sans le correctif : une piste neuve par action (« pistes » ≈ « actions »).
-- Ce script ne laisse rien dans la place (dossier _PistesFX local, détruit à la fin).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
assert(player, "à lancer côté client (Players.LocalPlayer absent)")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local UnboxPlan = require(Shared:WaitForChild("UnboxPlan"))
local Items = require(Shared:WaitForChild("Config"):WaitForChild("Items"))
local unboxModule = player:WaitForChild("PlayerScripts"):WaitForChild("Client"):WaitForChild("Controllers"):WaitForChild("Reveal"):WaitForChild("Unbox")
local Unbox = require(unboxModule)

local COLIS = 3
-- Un objet Légendaire (7 actions par colis, Config/Unbox.ActionsByRarity) ; à défaut, le premier objet.
local item = Items.List[1]
for _, def in Items.List do
	if def.Rarity == "Legendary" then
		item = def
		break
	end
end

local function memoryKb(): number
	local ok, mb = pcall(function()
		return Stats:GetMemoryUsageMbForTag(Enum.DeveloperMemoryTag.Animation)
	end)
	return if ok then mb * 1024 else 0
end

local function animatorOf(character: Model?): Animator?
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	return humanoid and humanoid:FindFirstChildOfClass("Animator")
end

local seed = 0
local function pick(n: number): number
	seed += 1
	return 1 + (seed * 7) % n
end

-- Une ouverture simulée ; `seen` : piste → nom (toutes les pistes Unbox_* vues sur `animator`).
local function openOne(label: string, animator: Animator, seen: { [AnimationTrack]: string }): number
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	assert(root, "perso sans HumanoidRootPart")
	local look = Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z).Unit
	local spot = root.Position + look * 6 - Vector3.new(0, 2.5, 0)
	local folder = Workspace:FindFirstChild("_PistesFX") or Instance.new("Folder")
	folder.Name = "_PistesFX"
	folder.Parent = Workspace
	local text = UnboxPlan.draw(item.Rarity, pick)
	local plan = UnboxPlan.parse(text)
	assert(plan, `plan illisible : {text}`)
	local ok, state = pcall(Unbox.Begin, {
		Id = "Pistes_" .. label,
		Opener = true,
		Player = player,
		Store = nil,
		SlotFrame = CFrame.lookAt(spot, spot - look),
		AisleHint = -look,
		ShelfBox = nil,
		Rarity = item.Rarity,
		SizeClass = "Small",
		ItemId = item.Id,
		ItemScale = 1,
		ItemFinalScale = nil,
		Plan = plan,
		Scale = nil,
		LowEnd = false,
		Folder = folder,
		Hide = function(part: BasePart)
			part.LocalTransparencyModifier = 1
		end,
		ItemTop = function(): number
			return spot.Y + 2
		end,
	})
	assert(ok, `Unbox.Begin : {state}`)
	local started = os.clock()
	local actions = 0
	local lastIndex = 0
	while os.clock() - started < 45 do
		local dt = RunService.RenderStepped:Wait()
		local event = Unbox.Step(state, dt)
		local info = Unbox.GetState(state)
		if info.Index and info.Index > lastIndex then
			lastIndex = info.Index
			actions += 1
		end
		for _, track in animator:GetPlayingAnimationTracks() do
			local animation = track.Animation
			if animation and string.sub(animation.Name, 1, 6) == "Unbox_" and seen[track] == nil then
				seen[track] = animation.Name
			end
		end
		if event == "Reveal" then
			Unbox.OnReveal(state)
		elseif event == "Done" then
			break
		end
	end
	Unbox.Release(state)
	Unbox.Destroy(state)
	return actions
end

local function summary(title: string, seen: { [AnimationTrack]: string }, actions: number)
	local perName: { [string]: number } = {}
	local tracks, names = 0, 0
	for _, name in seen do
		tracks += 1
		if perName[name] == nil then
			names += 1
		end
		perName[name] = (perName[name] or 0) + 1
	end
	local parts = {}
	for name, n in perName do
		table.insert(parts, `{name}×{n}`)
	end
	table.sort(parts)
	local verdict = if tracks == names then "OK (une piste par animation)" else "ÉCHEC (pistes rechargées)"
	print(`[pistes-unbox] {title} : {actions} actions, {names} animations distinctes, {tracks} pistes vues — {verdict}`)
	print(`[pistes-unbox]   {table.concat(parts, ", ")}`)
	return tracks == names
end

-- 1) Trois colis de suite sur le même Animator.
local animator1 = animatorOf(player.Character)
assert(animator1, "perso sans Animator")
local seen1: { [AnimationTrack]: string } = {}
local actions1 = 0
local mem0 = memoryKb()
for k = 1, COLIS do
	local before = memoryKb()
	local done = openOne(tostring(k), animator1, seen1)
	actions1 += done
	print(string.format("[pistes-unbox] colis %d : %d actions, mémoire Animation %+.1f Ko", k, done, memoryKb() - before))
	task.wait(0.5)
end
local ok1 = summary(`{COLIS} colis, même Animator`, seen1, actions1)
print(string.format("[pistes-unbox] mémoire Animation sur les %d colis : %+.1f Ko", COLIS, memoryKb() - mem0))

-- 2) Réapparition (le perso meurt côté client ; sinon, Reset à la main), puis un 4e colis.
local oldCharacter = player.Character
local humanoid = oldCharacter and oldCharacter:FindFirstChildOfClass("Humanoid")
if humanoid then
	humanoid.Health = 0
	humanoid:ChangeState(Enum.HumanoidStateType.Dead)
end
print("[pistes-unbox] réapparition demandée (si rien dans 20 s : Échap > Reset)")
local waited = os.clock()
while (player.Character == oldCharacter or player.Character == nil) and os.clock() - waited < 30 do
	task.wait(0.2)
end
assert(player.Character ~= oldCharacter and player.Character ~= nil, "pas de nouveau perso après 30 s")
local character2 = player.Character
local animator2: Animator? = nil
for _ = 1, 50 do
	animator2 = animatorOf(character2)
	if animator2 and character2:FindFirstChild("HumanoidRootPart") then
		break
	end
	task.wait(0.1)
end
assert(animator2 and animator2 ~= animator1, "pas de nouvel Animator")
task.wait(1)
local seen2: { [AnimationTrack]: string } = {}
local actions2 = openOne("4", animator2, seen2)
local ok2 = summary("4e colis, nouvel Animator", seen2, actions2)
local reused = 0
for track in seen2 do
	if seen1[track] ~= nil then
		reused += 1
	end
end
print(`[pistes-unbox] pistes de l'ancien Animator rejouées : {reused} (attendu 0)`)
local fx = Workspace:FindFirstChild("_PistesFX")
if fx then
	fx:Destroy()
end
print(`[pistes-unbox] RÉSULTAT : {if ok1 and ok2 and reused == 0 then "OK" else "ÉCHEC"}`)
