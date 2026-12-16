--!nocheck
---------------------------------------------------------------- lotl1612 (chantier de fidélité du 16/12, lot L, F-048)
-- Attentes en littéraux : textes des lignes (préfixe « [Contrat] Replis · »), noms du contrat (UI_Feedback, UI_Lockpick,
-- Dial.Needle, Dial.Zone, PressButton, BB_HeldIncome, BB_AntiTheft), remotes SendFeedback et LockpickPress.
local ON = LOTL_ON
local PREFIX = "[Contrat] Replis · "
local function replis(kind)
	return logCount(PREFIX, kind, nil)
end
local function children(root, name)
	local out = {}
	for _, child in root:GetChildren() do
		if child.Name == name then
			table.insert(out, child)
		end
	end
	return out
end
local function fires(name)
	local n = 0
	for _, e in NET_FIRES do
		if e.name == name then
			n += 1
		end
	end
	return n
end

---------------------------------------------------------------- module seul
section(`module FallbackSignal ({LOTL_PASS})`)
local Signal = sharedModule("FallbackSignal")
check(type(Signal) == "table" and type(Signal.Report) == "function", "Shared/FallbackSignal chargé")
check(Signal.On() == ON, `On() = {tostring(ON)}`)
clearLog()
Signal.Report("Essai", "écran absent", "PlayerGui.UI_Essai")
Signal.Report("Essai", "écran absent", "PlayerGui.UI_Essai")
Signal.Report("Essai", "autre cause", "PlayerGui.UI_Essai")
flush()
if ON then
	check(logCount("[Contrat] Replis · Essai : écran absent (PlayerGui.UI_Essai)", "WARN", "client") == 1, "trois Report du même repli : une seule ligne, cause et chemin")
	check(replis(nil) == 1, `une seule ligne en tout ({replis(nil)})`)
	check(Signal.Shown().Essai == "PlayerGui.UI_Essai", "Shown : le repli et son chemin")
else
	check(replis(nil) == 0, `coupé : aucune ligne ({replis(nil)})`)
	check(next(Signal.Shown()) == nil, "coupé : Shown vide")
end
clearLog()
Signal.Withdraw("Essai", "PlayerGui.UI_Essai")
Signal.Withdraw("Essai", "PlayerGui.UI_Essai")
Signal.Withdraw("Jamais", "PlayerGui.UI_Jamais")
flush()
if ON then
	check(logCount("[Contrat] Replis · Essai : PlayerGui.UI_Essai de Clément arrivé", "PRINT", "client") == 1, "retrait dit une fois")
	check(replis(nil) == 1, `un repli jamais signalé ne se retire pas ({replis(nil)})`)
	check(Signal.Shown().Essai == nil, "Shown : repli retiré")
else
	check(replis(nil) == 0, "coupé : aucun retrait dit")
end

---------------------------------------------------------------- Feedback (F-047) et Lockpick : démarrage
CONTROLLERS_UI = CONTROLLERS:FindFirstChild("UI")
moduleScript(CONTROLLERS_UI, "HudMask", "client/Controllers/UI/HudMask.luau")
moduleScript(CONTROLLERS, "FeedbackController", "client/Controllers/FeedbackController.luau")
moduleScript(CONTROLLERS, "LockpickController", "client/Controllers/LockpickController.luau")
buildHud(PLAYER_GUI)
clearLog()
startClient()
local Feedback = clientModule("FeedbackController")

section(`Feedback : écran absent au Start, puis arrivé ({LOTL_PASS})`)
local first = children(PLAYER_GUI, "UI_Feedback")
check(#first == 1 and first[1].DisplayOrder == 50, `au Start : le repli gris (DisplayOrder 50) ({#first})`)
local feedbackFallback = first[1]
if ON then
	check(logCount("[Contrat] Replis · Feedback : écran absent au démarrage (PlayerGui.UI_Feedback)", "WARN", "client") == 1, "écran absent : un signal, cause et chemin")
else
	check(logCount(PREFIX, nil, nil) == 0, "coupé : aucun signal")
end
clearLog()
local mine = make("ScreenGui", { Name = "UI_Feedback", Enabled = false, DisplayOrder = 0 })
local window = make("Frame", { Name = "Window" }, mine)
local box = make("TextBox", { Name = "MessageBox", Text = "" }, window)
local send = make("TextButton", { Name = "SendButton", Text = "" }, window)
make("TextButton", { Name = "CloseButton", Text = "" }, window)
make("TextLabel", { Name = "CharCount", Text = "0/300" }, window)
make("TextLabel", { Name = "Status", Text = "" }, window)
mine.Parent = PLAYER_GUI
flush()
local after = children(PLAYER_GUI, "UI_Feedback")
-- FeedbackWaitScreen (lot D) allumé dans les deux passes : le repli est remplacé ; seul le retrait dit change.
check(#after == 1 and after[1] == mine and feedbackFallback.Parent == nil, `repli détruit, l'écran de Clément seul ({#after})`)
if ON then
	check(logCount("[Contrat] Replis · Feedback : PlayerGui.UI_Feedback de Clément arrivé", "PRINT", "client") == 1, "retrait dit une fois")
	check(logCount("[Contrat] Replis · Feedback : écran absent", "WARN", nil) == 0, "aucun nouveau signal")
else
	check(logCount(PREFIX, nil, nil) == 0, "coupé : rien dans la sortie")
end
Feedback.Open()
flush()
check(mine.Enabled == true, "Open : l'écran de Clément s'ouvre")
box.Text = "Bonjour, un essai de message assez long"
flush()
table.clear(NET_FIRES)
click(send)
flush()
check(fires("SendFeedback") == 1, `un seul envoi par appui (un seul branchement) ({fires("SendFeedback")})`)

section(`Lockpick : écran absent, puis celui de Clément arrivé après le repli ({LOTL_PASS})`)
check(type(NET_HANDLERS.LockpickRound) == "function", "LockpickRound écouté")
clearLog()
local function step(n)
	NET_HANDLERS.LockpickRound("Step", n, 3, serverTime(), 2, 0, 20, serverTime() + 5, "")
	flush()
end
local function finish()
	NET_HANDLERS.LockpickRound("Fail", 1, 3, serverTime(), 2, 0, 20, serverTime(), "")
	flush()
	advance(1.5) -- Config/Lockpick.ResultHold = 1,2 s
	flush()
end
step(1)
step(2)
local gray = children(PLAYER_GUI, "UI_Lockpick")
check(#gray == 1 and gray[1]:GetAttribute("CodeFallback") == true, `écran absent : la version grise du code ({#gray})`)
local grayScreen = gray[1]
check(grayScreen and grayScreen.Enabled == true, "version grise ouverte")
if ON then
	check(logCount("[Contrat] Replis · Lockpick : écran absent (PlayerGui.UI_Lockpick)", "WARN", "client") == 1, "deux tests : un seul signal")
else
	check(logCount(PREFIX, nil, nil) == 0, "coupé : aucun signal")
end
finish()
check(grayScreen.Enabled == false, "fin de partie : roue fermée")
clearLog()
-- Écran de Clément complet arrivé ensuite (même nom que la version grise).
local clement = make("ScreenGui", { Name = "UI_Lockpick", Enabled = false })
local dial = make("Frame", { Name = "Dial" }, clement)
make("ImageLabel", { Name = "Needle" }, dial)
make("ImageLabel", { Name = "Zone" }, dial)
local press = make("TextButton", { Name = "PressButton", Text = "" }, clement)
clement.Parent = PLAYER_GUI
flush()
step(1)
table.clear(NET_FIRES)
click(press)
flush()
if ON then
	check(grayScreen.Parent == nil, "version grise retirée")
	check(clement.Enabled == true, "l'écran de Clément est branché et ouvert")
	check(#children(PLAYER_GUI, "UI_Lockpick") == 1, "un seul UI_Lockpick dans le PlayerGui")
	check(fires("LockpickPress") == 1, `appui sur SON bouton : un seul envoi ({fires("LockpickPress")})`)
	check(logCount("[Contrat] Replis · Lockpick : PlayerGui.UI_Lockpick de Clément arrivé", "PRINT", "client") == 1, "retrait dit une fois")
	check(logCount(PREFIX, "WARN", nil) == 0, "écran présent : aucun signal")
	finish()
	clearLog()
	step(1)
	finish()
	check(logCount(PREFIX, nil, nil) == 0, "partie suivante sur l'écran de Clément : rien dans la sortie")
else
	-- Défaut d'avant (constaté) : la version grise, arrivée la première sous le même nom, reste branchée.
	check(grayScreen.Parent == PLAYER_GUI and grayScreen.Enabled == true, "coupé : la version grise reste branchée, comme avant")
	check(clement.Enabled == false and fires("LockpickPress") == 0, "coupé : l'écran de Clément n'est pas branché, comme avant")
	check(logCount(PREFIX, nil, nil) == 0, "coupé : rien dans la sortie")
	finish()
end

---------------------------------------------------------------- ContractChecker
section(`ContractChecker : ligne des replis ({LOTL_PASS})`)
-- Place de Studio : UI_Lockpick incomplet (sans PressButton), UI_Feedback d'une autre classe, BB_HeldIncome posé,
-- BB_AntiTheft absent.
local lockpick = make("ScreenGui", { Name = "UI_Lockpick" }, StarterGui)
local lockDial = make("Frame", { Name = "Dial" }, lockpick)
make("ImageLabel", { Name = "Needle" }, lockDial)
make("ImageLabel", { Name = "Zone" }, lockDial)
make("Frame", { Name = "UI_Feedback" }, StarterGui)
local uiFolder = ASSETS:FindFirstChild("UI") or folder(ASSETS, "UI")
make("BillboardGui", { Name = "BB_HeldIncome" }, uiFolder)
local Checker = requireModule(CHECKER_MODULE, "server")
clearLog()
Checker.Start()
flush()
local function server(pattern, kind)
	return logCount(pattern, kind, "server")
end
if ON then
	check(server("Replis · ", nil) > 0, "des lignes « Replis » dans le rapport")
	check(server("UI_Lockpick présent mais incomplet (PressButton manquant) : LockpickController le remplace en entier par son repli gris (F-048)", "WARN") == 1, "écran incomplet : une ligne problème, élément manquant nommé")
	check(server("UI_Feedback est un Frame, attendu ScreenGui : FeedbackController le remplace par son repli gris (F-048)", "WARN") == 1, "autre classe : une ligne problème")
	check(server("Replis · BB_AntiTheft absent de ReplicatedStorage.Assets.UI : UnboxController affichera son repli gris (F-048)", "WARN") == 1, "billboard absent : un avertissement")
	check(server("Replis · BB_HeldIncome", nil) == 0, "billboard présent : rien à dire")
	check(server("Replis · ChanceDetails", nil) == 0 and server("Replis · UI_ChanceDetails", nil) == 0, "repli pas encore branché (Later) : rien au rapport")
else
	check(server("Replis · ", nil) == 0, `coupé : aucune ligne « Replis » ({server("Replis · ", nil)})`)
end
check(server("[Contrat] Contrat :", nil) == 1, "le rapport finit par sa ligne de total")

summary(`lotl1612 {LOTL_PASS}`)
