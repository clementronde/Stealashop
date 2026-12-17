-- L-953 • Lancement manuel côté client, uniquement dans un Play Studio autorisé.
-- Déposer les quatre ModuleScripts frères dans un dossier de démonstration isolé.
-- local prise = require(dossier.Demo).play(2, idsParNom)
-- 1 tonneau, 2 Kraken 500 kg, 3 Kraken 10 000 kg. Annulation par prise.close().
-- Aucun lancement au require. Les modèles et les sons sont préchargés avant le chronomètre.
local active = false
local function play(number, sounds)
	local run = game:GetService("RunService")
	assert(run:IsStudio() and run:IsClient() and run:IsRunning(), "V29 : démonstration réservée au client Studio en Play")
	assert(not active, "V29 : une prise utilise déjà la caméra")
	active = true
	local closed, session = false, nil
	local undo, links, masked = {}, {}, {}
	local function restore(fn)
		local ok, err = pcall(fn)
		if not ok then warn("V29 : restauration incomplète", err) end
	end
	local function close()
		if closed then return end
		closed = true
		for _, link in links do restore(function() link:Disconnect() end) end
		if session then restore(session.close) end
		for i = #undo, 1, -1 do restore(undo[i]) end
		table.clear(links)
		table.clear(undo)
		table.clear(masked)
		session = nil
		active = false
	end
	local function mute(obj, key, value)
		if masked[obj] == nil then
			masked[obj] = true
			local old = obj[key]
			table.insert(undo, function()
				if obj.Parent then obj[key] = old end
			end)
		end
		if obj[key] ~= value then obj[key] = value end
	end

	local function start()
		local player = game.Players.LocalPlayer
		local data = require(script.Parent.Donnees)
		local render = require(script.Parent.Rendu)
		local hud = require(player.PlayerScripts.Client.Controllers.UI.HudMask)
		local view, result, folder = data.prepare(number, sounds)
		-- Le préchargement peut céder la main. Aucun masque ni changement de caméra avant son retour.
		table.insert(links, player.CharacterRemoving:Connect(close))
		table.insert(links, script.Destroying:Connect(close))
		table.insert(links, view.gui.Destroying:Connect(close))
		local assets = {result.ShelfBox}
		for _, entry in result.Index do table.insert(assets, entry.Model) end
		local scratch = Instance.new("Folder")
		table.insert(undo, function() scratch:Destroy() end)
		for _, id in view.sounds do
			if id and id ~= "" then
				local sound = Instance.new("Sound")
				sound.Parent = scratch
				sound.SoundId = if tostring(id):match("^%d+$") then "rbxassetid://"..tostring(id) else id
				table.insert(assets, sound)
			end
		end
		game:GetService("ContentProvider"):PreloadAsync(assets, function(id, status)
			if status ~= Enum.AssetFetchStatus.Success then warn("V29 : ressource non chargée", id, status) end
		end)
		assert(not closed and workspace.CurrentCamera == view.camera, "V29 : scène interrompue pendant le préchargement")
		scratch:Destroy()
		table.remove(undo)
		local key = "DemoV29_L953"
		table.insert(undo, function() hud.Pop(key) end)
		hud.Push(key, {KeepScreens={}})
		local hidden = {}
		local function disable(v)
			table.insert(hidden, v)
			mute(v, "Enabled", false)
		end
		for _, v in folder:GetDescendants() do
			if v:IsA("Decal") and v.Name == "FX_WindowGlints" then mute(v,"Transparency",1) end
		end
		for _, base in {view.gui, workspace} do
			for _, v in base:GetDescendants() do
				if v:IsA("Beam") and v.Name:find("GuardLightCone") and v.Enabled then disable(v) end
				if v:IsA("Humanoid") and base == workspace and v.Parent then
					for _, part in v.Parent:GetDescendants() do
						if part:IsA("BasePart") then mute(part,"LocalTransparencyModifier",1) end
					end
				end
				if v:IsA("BillboardGui") or v:IsA("SurfaceGui") then disable(v) end
			end
		end
		for _, v in game.SoundService:GetDescendants() do
			if v:IsA("Sound") and v.Name:match("^MUS_") then mute(v,"Volume",0) end
		end
		local cones = workspace:FindFirstChild("GuardLightCones")
		local function frame(elapsed)
			if workspace.CurrentCamera ~= view.camera then return true end
			if cones then
				for _, v in cones:GetDescendants() do
					if v:IsA("BasePart") then mute(v,"LocalTransparencyModifier",1) end
				end
			end
			for _, v in hidden do if v.Parent and v.Enabled then v.Enabled = false end end
			return session.step(elapsed)
		end
		session = render.play(view, result, false)
		local duration = session.duration
		local handle = {close=close, duration=duration, isClosed=function() return closed end}
		if math.abs(duration - data.cases[number].Duration) > .001 then
			warn("V29 : durée différente de la référence", number, duration)
		end
		local epoch = os.clock()
		if frame(0) then close() return handle end
		table.insert(links, run.RenderStepped:Connect(function()
			if closed then return end
			local ok, done = xpcall(frame, debug.traceback, os.clock()-epoch)
			if not ok or done then close() end
			if not ok then warn("V29 : lecture interrompue", done) end
		end))
		return handle
	end
	local ok, handle = xpcall(start,debug.traceback)
	if not ok then close() error(handle,0) end
	return handle
end

return table.freeze({play=play})
