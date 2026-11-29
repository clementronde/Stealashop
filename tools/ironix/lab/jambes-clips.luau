--!nocheck
-- LAB (capture-jambes, 29/11) : la règle des jambes du ContractChecker sur les vraies animations de Clément, sans lire tout
-- le rapport du vérificateur. CarryIdle, CarryRun et HoldItem (UpperBodyOnly au contrat 2.4) : chaque Pose d'une jambe de
-- poids > 0 est listée. Grab n'entre pas dans la règle (Clément juge d'abord le mouvement) : elle est montrée pour info.
-- Lecture seule (aucun objet créé ni changé). execute_luau en Play côté serveur (ou en Edit) ; lignes « [LAB jambes] ».

local AnimationClipProvider = game:GetService("AnimationClipProvider")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animations = require(ReplicatedStorage.Shared.Contract.Animations)
local LEGS = { "LeftUpperLeg", "LeftLowerLeg", "LeftFoot", "RightUpperLeg", "RightLowerLeg", "RightFoot" }

local folder = ReplicatedStorage
for _, name in Animations.PlayerFolder do
	folder = folder and folder:FindFirstChild(name)
end
if folder == nil then
	warn(`[LAB jambes] ReplicatedStorage.{table.concat(Animations.PlayerFolder, ".")} absent`)
	return
end

local names = {}
for _, spec in Animations.Player do
	if spec.UpperBodyOnly == true then
		table.insert(names, spec.Name)
	end
end
table.insert(names, "Grab") -- pour info, hors règle

for _, name in names do
	local animation = folder:FindFirstChild(name)
	if animation == nil or not animation:IsA("Animation") then
		print(`[LAB jambes] {name} : pas d'objet Animation`)
		continue
	end
	local ok, clip = pcall(function()
		return AnimationClipProvider:GetAnimationClipAsync(animation.AnimationId)
	end)
	if not ok then
		print(`[LAB jambes] {name} ({animation.AnimationId}) : illisible ({tostring(clip)}) : non vérifié`)
	elseif not clip:IsA("KeyframeSequence") then
		print(`[LAB jambes] {name} ({animation.AnimationId}) : {clip.ClassName}, en courbes : non vérifié`)
	else
		local keyed = {}
		for _, pose in clip:GetDescendants() do
			if pose:IsA("Pose") and pose.Weight > 0 then
				keyed[pose.Name] = (keyed[pose.Name] or 0) + 1
			end
		end
		local legs = {}
		for _, joint in LEGS do
			if keyed[joint] then
				table.insert(legs, `{joint} ({keyed[joint]} image(s) clé)`)
			end
		end
		local verdict = if #legs == 0 then "aucune clé sur les jambes"
			elseif name == "Grab" then `clés sur {table.concat(legs, ", ")} (hors règle)`
			else `ROUGE : clés sur {table.concat(legs, ", ")}`
		print(`[LAB jambes] {name} ({animation.AnimationId}, clip {clip.Name}, {#clip:GetChildren()} image(s) clé) : {verdict}`)
	end
end
