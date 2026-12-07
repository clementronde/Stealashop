--!nocheck
-- Objets pirates (OBJ-006) : contrôle de l'idle, à lancer par l'exécutant Studio en EDIT (sans Play) APRÈS
-- objets_pirates_assembler.luau. Pour chaque ITM_<ItemId> de Workspace/_INBOX_CLEMENT/ITM_pirate : charge l'animation
-- publiée (AnimationClipProvider, RegisterKeyframeSequence, PreloadAsync, puis Animator:LoadAnimation), vérifie que la pose du haut porte le nom du MeshPart,
-- joue l'idle par Animator:StepAnimations à 8 instants de la boucle et mesure Transform des os : Base doit rester immobile,
-- Body et Top doivent bouger. Ne modifie rien dans le jeu (les modèles du dossier ITM_pirate gardent leur pose finale :
-- les poses sont remises à zéro à la fin). Rend un texte, une ligne par objet ; OK = Base fixe + haut qui bouge.
local KSP = game:GetService("KeyframeSequenceProvider")
local ACP = game:GetService("AnimationClipProvider")   -- OBJ-007 : GetKeyframeSequenceAsync rend une séquence vide dans le DEV
local ContentProvider = game:GetService("ContentProvider")
local folder = workspace:FindFirstChild("_INBOX_CLEMENT") and workspace._INBOX_CLEMENT:FindFirstChild("ITM_pirate")
if not folder then return "Pas de dossier _INBOX_CLEMENT/ITM_pirate : lancer d'abord l'assembleur." end
local out = {}
local function angle(cf: CFrame): number
	local _, ang = cf:ToAxisAngle()
	return math.deg(math.abs(ang))
end
for _, model in folder:GetChildren() do
	if not model:IsA("Model") then continue end
	local mp = model:FindFirstChildWhichIsA("MeshPart")
	local ac = model:FindFirstChildOfClass("AnimationController")
	local anim = model:FindFirstChild("Animations") and model.Animations:FindFirstChild("Boucle")
	if not (mp and ac and anim) then table.insert(out, model.Name .. " : MeshPart, AnimationController ou Boucle absent") continue end
	local base = mp:FindFirstChild("Base")
	local body = base and base:FindFirstChild("Body")
	local top = body and body:FindFirstChild("Top")
	if not top then table.insert(out, model.Name .. " : KO, os absents") continue end
	-- l'animation publiée : pose du haut = nom du MeshPart
	local info = ""
	local temp = Instance.new("Animation")
	local ok, kfs = pcall(function() return ACP:GetAnimationClipAsync(anim.AnimationId) end)
	if ok and kfs and kfs:IsA("KeyframeSequence") and #kfs:GetKeyframes() > 0 then
		local frames = kfs:GetKeyframes()
		local p1 = frames[1] and frames[1]:GetPoses()[1]
		info = (" (%d clés, %.2f s, boucle %s, pose du haut « %s » %s)"):format(#frames, frames[#frames].Time, tostring(kfs.Loop),
			p1 and p1.Name or "?", (p1 and p1.Name == mp.Name) and "= MeshPart" or "≠ MeshPart : os immobiles !")
		temp.AnimationId = KSP:RegisterKeyframeSequence(kfs)
		kfs:Destroy()
		pcall(function() ContentProvider:PreloadAsync({ temp }) end)
	else
		info = " (GetAnimationClipAsync a échoué ou séquence vide : " .. tostring(kfs) .. ")"
		temp.AnimationId = anim.AnimationId
	end
	local animator = ac:FindFirstChildOfClass("Animator")
	local ok2, track = pcall(function() return animator:LoadAnimation(temp) end)
	if not ok2 or not track then table.insert(out, model.Name .. " : LoadAnimation a échoué" .. info) continue end
	track.Looped = true
	track:Play(0)
	local maxBase, maxBody, maxTop = 0, 0, 0
	for i = 1, 8 do
		track.TimePosition = (i - 1) * 0.3
		animator:StepAnimations(0.0001)
		maxBase = math.max(maxBase, base.Transform.Position.Magnitude, angle(base.Transform))
		maxBody = math.max(maxBody, body.Transform.Position.Magnitude, angle(body.Transform))
		maxTop = math.max(maxTop, top.Transform.Position.Magnitude, angle(top.Transform))
	end
	track:Stop(0)
	animator:StepAnimations(0.0001)
	local verdict = (maxBase < 0.01 and (maxBody > 0.01 or maxTop > 0.01)) and "OK" or "À REGARDER"
	table.insert(out, ("%s : %s, Base %.3f, Body %.3f, Top %.3f (studs ou degrés, max sur 8 instants)%s"):format(model.Name, verdict, maxBase, maxBody, maxTop, info))
end
return table.concat(out, "\n")
