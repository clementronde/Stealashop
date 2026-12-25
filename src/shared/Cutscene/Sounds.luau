--!strict
-- Cutscene/Sounds (client ; L-1057, Clément 25/12, Features.MomentSounds) : les sons des scènes « home run » et « police », pour ce joueur
-- seul (2D). Module d'aide de Controllers/Cutscene/Scene, qui donne l'heure ; rien ici ne change l'image. Un son pas posé : rien.
--   - Heures de Data, celles des marqueurs de Clément ; le film court y est ramené par Plan.AnimFrom, les mêmes heures lui vont donc.
--     HomeRun_Launch à l'Impact · HomeRun_Flight du départ à l'étoile (frappeur) ou à la chute (éjecté) · HomeRun_Star à l'étincelle
--     HomeRun_Glass, HomeRun_Wall quand le corps passe la vitre ou le mur · HomeRun_Crash quand il touche le sol chez lui
--     HomeRun_Catch quand le policier l'attrape · Police_Cage quand la porte de la cage se ferme
--   - Le vrai coup de batte de ce film (BatController) se tait si HomeRun_Launch est posé : un seul son pour un seul coup.
--   - Stop : le vol s'arrête toujours ; scène interrompue, tous ses sons.
--
-- API :
--   Sounds.new(scene, roots) -> Track            roots : les vraies racines du frappeur et de la personne frappée
--   Track.Step(time, pass?, glass?)              time : heure de Data ; pass : heure du mur ou de la vitre (film court) ; glass : c'est une vitre
--   Track.Glass() · Track.Door(degrees) · Track.Stop(whole)

local Shared = script.Parent.Parent
local SharedConfig = Shared:WaitForChild("Config")
local Bat = require(SharedConfig:WaitForChild("Bat")) :: any
local Config = require(SharedConfig:WaitForChild("Cutscene"))

local moments: any = (function(): any
	local module = Shared:FindFirstChild("MomentSounds")
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end)()

-- s, heures de Data : marqueurs Impact et Release (HomeRunHitter), Land (HomeRunCrash, parti à 7,933), Grab (PoliceCatchScene).
local IMPACT, RELEASE, CRASH, GRAB = 2.85, 3.317, 8.266, 0.95
local OPEN, CLOSED = 45, 10 -- degrés : la porte de la cage était ouverte ; elle est fermée
local LAUNCH, FLIGHT = "HomeRun_Launch", "HomeRun_Flight"

export type Track = {
	Step: (time: number, pass: number?, glass: boolean?) -> (),
	Glass: () -> (),
	Door: (degrees: number) -> (),
	Stop: (whole: boolean) -> (),
}

local Sounds = {}

function Sounds.new(scene: string, roots: { Instance }): Track
	local heard: { [string]: boolean } = {}
	local playing: { [string]: Sound } = {}
	local links: { RBXScriptConnection } = {}
	local opened = false

	local function once(name: string)
		if moments and not heard[name] then
			heard[name] = true
			playing[name] = moments.Play(name)
		end
	end
	local function silence(name: string)
		local sound: Sound? = playing[name]
		playing[name] = nil
		if sound then
			sound:Destroy()
		end
	end
	local function hush(child: Instance)
		if child:IsA("Sound") and (child.Name == Bat.HitSound or child.Name == Bat.SafeHit.Sound) then
			child:Destroy()
		end
	end
	local function launch()
		if heard[LAUNCH] or moments == nil then
			return
		end
		if moments.Has(LAUNCH) then
			for _, root in roots do
				for _, child in root:GetChildren() do
					hush(child)
				end
				table.insert(links, root.ChildAdded:Connect(hush)) -- la réponse du serveur peut arriver après la première image
			end
		end
		once(LAUNCH)
	end

	local Track = {}

	function Track.Glass()
		once("HomeRun_Glass")
	end

	function Track.Step(time: number, pass: number?, glass: boolean?)
		if scene == "Police" then
			if time >= GRAB then
				once("HomeRun_Catch")
			end
			return
		end
		local landing = if scene == "HomeRunHitter" then Config.SparkAt else CRASH
		if time >= IMPACT then
			launch()
		end
		if time >= RELEASE and time < landing then
			once(FLIGHT)
		end
		if pass and time >= pass then
			once(if glass then "HomeRun_Glass" else "HomeRun_Wall")
		end
		if time >= landing then
			silence(FLIGHT)
			once(if scene == "HomeRunHitter" then "HomeRun_Star" else "HomeRun_Crash")
		end
	end

	function Track.Door(degrees: number)
		local angle = math.abs(degrees)
		if angle >= OPEN then
			opened = true
		elseif opened and angle <= CLOSED then
			once("Police_Cage")
		end
	end

	function Track.Stop(whole: boolean)
		for _, link in links do
			link:Disconnect()
		end
		table.clear(links)
		if whole then
			for name in table.clone(playing) do
				silence(name)
			end
		else
			silence(FLIGHT)
		end
	end

	return Track
end

return Sounds
