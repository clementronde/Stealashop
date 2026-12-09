--!strict
-- MAP-009, cinquieme passe, suite (Chef de projet, 2026-12-09) : apres le script 17, les rochers restaient gris-bleu
-- lavande, car l'eclairage de la place (Lighting.Ambient violet) teinte tout gris neutre. On passe a un gris chaud
-- (R > G > B), qui reste gris pierre sous cet eclairage. Rien d'autre ne change (formes, places, nombre).
-- Rejouable : garde DEV par PlaceId, attribut MAP009_Z2_ROCHERS_GRIS contre un second passage, ChangeHistoryService.
-- Lance en Edit par l'executant Studio. Aucun Script, aucun Highlight.

local ChangeHistoryService = game:GetService("ChangeHistoryService")

local DEV_PLACE_ID = 131580149465482
local PILOT_NAME = "_PROTO_ZONE2_PIRATE_V6"
local FLAG = "MAP009_Z2_ROCHERS_CHAUDS"
local FOLDERS = { "Decor_Plage", "Decor_Plage_V2", "Decor_Plage_V3" }

-- tons du script 17 -> gris chauds
local REMAP = {
	{ from = Color3.fromHex("5F656C"), to = Color3.fromHex("6E665C") }, -- facettes du bas
	{ from = Color3.fromHex("80868D"), to = Color3.fromHex("8F877B") }, -- flancs
	{ from = Color3.fromHex("A1A6AB"), to = Color3.fromHex("ADA597") }, -- dessus
}

local function same(a: Color3, b: Color3): boolean
	return math.abs(a.R - b.R) < 0.006 and math.abs(a.G - b.G) < 0.006 and math.abs(a.B - b.B) < 0.006
end

assert(game.PlaceId == DEV_PLACE_ID, "[MAP009 18] pas le DEV : rien fait")
local pilot = workspace:FindFirstChild(PILOT_NAME)
assert(pilot, "[MAP009 18] pilote " .. PILOT_NAME .. " absent : rien fait")
if pilot:GetAttribute(FLAG) then
	print("[MAP009 18] deja passe : rien fait")
	return
end

local recording = ChangeHistoryService:TryBeginRecording("MAP009_18_rochers_chauds")
local counts = { 0, 0, 0 }
for _, folderName in FOLDERS do
	local folder = pilot:FindFirstChild(folderName, true)
	if folder then
		for _, inst in folder:GetDescendants() do
			if inst:IsA("BasePart") then
				for i, pair in REMAP do
					if same(inst.Color, pair.from) then
						inst.Color = pair.to
						counts[i] += 1
						break
					end
				end
			end
		end
	end
end
pilot:SetAttribute(FLAG, true)
if recording then
	ChangeHistoryService:FinishRecording(recording, Enum.FinishRecordingOperation.Commit)
end
print(("[MAP009 18] rochers recolores : bas %d, flancs %d, dessus %d (total %d)"):format(
	counts[1], counts[2], counts[3], counts[1] + counts[2] + counts[3]))
