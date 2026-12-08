--!strict
-- SoundPass (client ; Cantin 08/12, V0 validée ; Features.SoundPass / SoundPassDev, réglages Config/Music.SoundPass ;
-- fiche docs/references/SoundDesign-Clip-2026-12-08.md) : aide de la passe son, sans état de jeu. Module d'aide
-- (sous-dossier : le Loader ne le démarre pas). Tout est trouvé par FindFirstChild, jamais attendu : un arbre sans
-- Config/Music.SoundPass ou sans Shared/LiveFeatures (faux arbre d'un banc, ancien arbre) = éteint, le son d'avant.
--
-- API (client) :
--   SoundPass.On() -> boolean     l'interrupteur, lu à chaque appel (Shared/LiveFeatures.On : rallumable sans republier)
--   SoundPass.Settings() -> any   Config/Music.SoundPass, ou nil s'il manque

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SoundPass = {}

local settings: any = nil
local looked = false

local function sharedChild(name: string): Instance?
	local shared = ReplicatedStorage:FindFirstChild("Shared")
	return if shared then shared:FindFirstChild(name) else nil
end

function SoundPass.Settings(): any
	if not looked then
		looked = true
		local ok, value = pcall(function(): any
			local config = sharedChild("Config")
			local module = if config then config:FindFirstChild("Music") else nil
			if module == nil or not module:IsA("ModuleScript") then
				return nil
			end
			local music = require(module :: any) :: any
			return if type(music) == "table" and type(music.SoundPass) == "table" then music.SoundPass else nil
		end)
		settings = if ok then value else nil
	end
	return settings
end

function SoundPass.On(): boolean
	local current = SoundPass.Settings()
	if current == nil then
		return false
	end
	local ok, value = pcall(function(): any
		local module = sharedChild("LiveFeatures")
		if module == nil or not module:IsA("ModuleScript") then
			return false
		end
		return (require(module :: any) :: any).On(current.Switch)
	end)
	return ok and value == true
end

return SoundPass
