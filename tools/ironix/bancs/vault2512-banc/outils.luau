--!nocheck
-- Banc vault2512, après rue.luau de camion2312 : le coffre en jeu, son âge, ses pièces, l'or ; remise à zéro.
FT = serverModule("FortuneTowerService")
EX = Vector3.new(1, 0, 0)
WARNED = 0 -- avertissements du client, comptés avant chaque effacement du journal
local clear = clearLog
function clearLog() WARNED += logCount("", "WARN", "client") clear() end
function coffre() return CollectionService:GetTagged("FortuneVault")[1] end
-- Le coffre tel que le serveur l'a annoncé : lu aussi quand le banc retire son tag.
function vaultAge()
	local model = Workspace:FindFirstChild("FortuneVault")
	return if model then Workspace:GetServerTimeNow() - model:GetAttribute("SpawnedAt") else nil
end
function spawnVault() -- commande admin : une vitrine
	local ok, message = FT.Force("Spawn")
	flush()
	return ok, message
end
function vaultTo(at) -- une vitrine, `at` s après son arrivée
	spawnVault()
	advance(1.2)
	assert(vaultAge(), "pas de coffre")
	if at > vaultAge() then advance(at - vaultAge()) end
end
-- Écart au plus entre les pièces du coffre et leur place posée par le serveur.
function offPlace(model)
	local worst = 0
	for _, source in VAULT_ASSET:GetDescendants() do
		if source:IsA("BasePart") then
			local want = VAULT_FRAME * source.CFrame
			local part = model:FindFirstChild(source.Name, true)
			worst = math.max(worst, (part.Position - want.Position).Magnitude, (part.CFrame.LookVector - want.LookVector).Magnitude, (part.CFrame.UpVector - want.UpVector).Magnitude)
		end
	end
	return worst
end
function dossiers() -- dossiers du module dans le monde
	local out = {}
	for _, child in Workspace:GetChildren() do if child.Name == "FortuneVaultArrivee" then table.insert(out, child) end end
	return out
end
function gold() -- pièces d'or : en tout, sorties (au-dessus du sol)
	local all, out = 0, 0
	for _, dossier in dossiers() do
		for _, part in dossier:GetChildren() do
			if part.Name == "Or" then all += 1 if part.Position.Y > -1 then out += 1 end end
		end
	end
	return all, out
end
function heard(name)
	local n = 0
	for _, s in SOUNDS do if s.name == name then n += 1 end end
	return n
end
function bar() -- la barre de PV du coffre
	for _, gui in ALICE:FindFirstChildOfClass("PlayerGui"):GetChildren() do if string.find(gui.Name, "FortuneVault", 1, true) then return gui end end
	return nil
end
function attrs() return Workspace:GetAttribute("VaultPosition"), Workspace:GetAttribute("VaultZone"), Workspace:GetAttribute("VaultSpawnedAt") end
function noAttrs() local a, b, c = attrs() return a == nil and b == nil and c == nil end
function safeOf(player) return player:GetAttribute("TruckSceneSafe") == true end
function last() return Controller.GetState().Last end
function done() return #serverCalls("TruckSceneDone") end
function clean() -- entre deux cas : aucun coffre, joueur neuf
	RENDER = true
	HIDE_VAULT = false
	FT.Stop()
	if Workspace:FindFirstChild("FortuneVault") then advance(61, 0.1) end -- ouvert : son butin reste 60 s
	INPUT.PreferredInput = nil
	ALICE:SetAttribute("UltraPerfMode", nil)
	BOB:SetAttribute("Carrying", nil)
	moveTo(BOB, Vector3.new(-30, 3, 10))
	reset()
	table.clear(EMITS)
end
if VITE then -- mutants : le premier rouge arrête le scénario
	local slow = check
	function check(ok, label) slow(ok, label) if not ok then error("ÉCHEC " .. label, 0) end end
end
