-- Plugin local de Studio « V1 candidate » (Cantin, 10/12 : « je retiens jamais la commande »).
-- Un bouton « V1 candidate » dans l'onglet Plugins de Studio, barre « Steal a Shop ».
--   Bouton enfoncé (surligné) : les prochains Play de cette place jouent le profil V1 candidate.
--   Bouton relâché : le DEV habituel.
-- Il ne fait que ce que fait la commande de Config/LaunchMode :
--   game.ServerScriptService:SetAttribute("LaunchProfile", "V1Candidate")   (ou nil pour revenir)
-- Rien n'est ajouté à la place (aucun script), seulement cet attribut. Il ne vaut que dans le jeu DEV
-- (Config/LaunchMode.Games) : ailleurs le serveur ignore l'attribut et le dit dans la sortie.
-- Installation : tools/ironix/plugin-studio/installer.ps1 (copie ce fichier dans %LOCALAPPDATA%\Roblox\Plugins).
-- Désinstallation : supprimer V1Candidate.lua de ce dossier, puis rouvrir Studio.

local RunService = game:GetService("RunService")
if not RunService:IsEdit() then
	return -- pas de bouton pendant un Play : le profil se choisit avant
end

local ServerScriptService = game:GetService("ServerScriptService")
local ChangeHistoryService = game:GetService("ChangeHistoryService")

local ATTRIBUTE = "LaunchProfile"
local PROFILE = "V1Candidate"

local toolbar = plugin:CreateToolbar("Steal a Shop")
local button = toolbar:CreateButton(
	"V1Candidate",
	"Allume ou éteint le profil V1 candidate pour les prochains Play (jeu DEV seulement). Surligné = V1 candidate.",
	"",
	"V1 candidate"
)
button.ClickableWhenViewportHidden = true

local function isOn(): boolean
	return ServerScriptService:GetAttribute(ATTRIBUTE) == PROFILE
end

local function refresh()
	button:SetActive(isOn())
end

button.Click:Connect(function()
	local recording = ChangeHistoryService:TryBeginRecording("V1 candidate")
	if isOn() then
		ServerScriptService:SetAttribute(ATTRIBUTE, nil)
		print("[V1Candidate] Profil éteint : les prochains Play jouent le DEV habituel.")
	else
		ServerScriptService:SetAttribute(ATTRIBUTE, PROFILE)
		print("[V1Candidate] Profil allumé : les prochains Play jouent la V1 candidate (DEV moins tes exclusions).")
	end
	if recording then
		ChangeHistoryService:FinishRecording(recording, Enum.FinishRecordingOperation.Commit)
	end
	refresh()
end)

ServerScriptService:GetAttributeChangedSignal(ATTRIBUTE):Connect(refresh)
refresh()
