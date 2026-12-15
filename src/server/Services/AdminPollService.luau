--!strict
-- AdminPollService (L-856, Clément ; L-892 point 8 « OK V0 » ; Features.AdminPollsTab / AdminPollsTabDev) : le sondage d'un admin,
-- onglet POLLS du panneau admin (maquette UI-019 v7) et écran des joueurs UI_Poll. Réglages : Config/Admin.PanelV6.Polls.
-- V0 : sur CE serveur seulement (la maquette n'a pas de choix THIS / ALL), un sondage à la fois, votes gardés en mémoire.
--
-- Lancer (remote AdminPoll(seconds, question, answer1, answer2, answer3?, answer4?), Net a contrôlé forme et débit) :
--   1. appelant pas admin de Config/Admin.UserIds (en Studio : tout le monde, Admin.StudioEveryone ; jamais par le rang du
--      groupe) : ignoré, une ligne dans la sortie au plus par minute et par joueur ;
--   2. interrupteur coupé (ou panneau v5 coupé, Features.AdminPanelV5) : refusé ; durée hors de Polls.Durations : refusée ;
--   3. question et réponses nettoyées (Clean : contrôles en espaces, balises < > et caractères invisibles ou d'inversion de sens
--      retirés, espaces du bord ôtés), de 1 à
--      QuestionMax / AnswerMax caractères ; réponses vides ignorées ; MinAnswers à MaxAnswers réponses, sinon refusé ;
--   4. un sondage en cours (votes ou résultat affiché) : refusé (END NOW d'abord) ;
--   5. chaque texte passe OBLIGATOIREMENT par le filtre de Roblox (TextService:FilterStringAsync(texte, admin, PublicChat) puis
--      GetNonChatStringForBroadcastAsync) ; filtre en erreur = refus, rien n'est montré ;
--   6. sondage créé : état envoyé à tous les joueurs (remote PollState, JSON), journal (AdminService.Note, onglet LOG), réponse
--      AdminResult(« Poll », ok, message) à l'admin. Fin automatique au bout de la durée. Chaque refus d'un admin (points 2 à 5)
--      va aussi au journal.
-- Voter (remote PollVote(pollId, choice), ouvert à tout joueur) : sondage en cours de cet Id, avant sa fin, choix parmi ses
-- réponses, un seul vote par joueur et par sondage (définitif) ; sinon ignoré. L'état part au votant tout de suite (Mine) et aux
-- autres au plus toutes les StateGap s.
-- Finir (End, bouton END NOW : remote AdminPanel, onglet « Poll », a = « end », AdminPanelService) ou au bout de la durée : état
-- final (Ended) à tous, montré ResultSeconds s, puis PollState("") (écran fermé). Un joueur qui arrive reçoit l'état en cours.
-- Coupé : remotes ignorés, rien n'est montré ; un sondage en cours finit comme prévu.
--
-- API (serveur, bancs) :
--   AdminPollService.IsOn() -> boolean
--   AdminPollService.Clean(value, max) -> string?
--   AdminPollService.Launch(admin, seconds, question, answers) -> (ok, message)
--   AdminPollService.End(admin) -> (ok, message)
--   AdminPollService.Vote(player, pollId, choice) -> (ok, raison?)
--   AdminPollService.State(forUserId?) -> table?        état envoyé (nil : aucun sondage)

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local Admin = require(Shared.Config.Admin)
local Features = require(Shared.Config.Features)
local Net = require(Shared.Net.Net)

local AdminService = require(script.Parent.AdminService)

local POLLS = Admin.PanelV6.Polls
local MESSAGES = POLLS.Messages
local IS_STUDIO = RunService:IsStudio()
local DENY_SECONDS = 60

type Poll = {
	Id: string,
	Question: string,
	Answers: { string },
	Counts: { number },
	Votes: { [number]: number },
	EndsAt: number,
	Ended: boolean,
	By: number,
}

local AdminPollService = {}

local poll: Poll? = nil
local serial = 0
local filtering: { [number]: boolean } = {}
local deniedAt: { [number]: number } = {}
local statePending = false

-- Config/ProductIds (IsDev, pour la variante …Dev), cherché au premier appel ; absent (bancs) : nil.
local productIds: any = nil
local productIdsRead = false
local function isDev(): boolean
	if not productIdsRead then
		productIdsRead = true
		local ok, result = pcall(function(): any
			local module = Shared.Config:FindFirstChild("ProductIds")
			return if module ~= nil then (require :: any)(module) else nil
		end)
		productIds = if ok and type(result) == "table" then result else nil
	end
	return productIds ~= nil and productIds.IsDev == true
end

-- Interrupteur de l'onglet, et panneau v5 allumé (comme l'onglet « Poll » d'AdminPanelService).
function AdminPollService.IsOn(): boolean
	local features = Features :: any
	local panel = features.AdminPanelV5 == true or (features.AdminPanelV5Dev == true and isDev())
	return panel and (features.AdminPollsTab == true or (features.AdminPollsTabDev == true and isDev()))
end

local function listed(player: Player): boolean
	if IS_STUDIO and Admin.StudioEveryone then
		return true
	end
	return table.find(Admin.UserIds, player.UserId) ~= nil
end

local function now(): number
	return Workspace:GetServerTimeNow()
end

local function reply(admin: Player, ok: boolean, message: string)
	pcall(function()
		Net.Server.AdminResult:Fire(admin, "Poll", ok, string.sub(message, 1, 200))
	end)
end

local function denied(player: Player, what: string)
	local at = os.clock()
	local last = deniedAt[player.UserId]
	if last == nil or at - last >= DENY_SECONDS then
		deniedAt[player.UserId] = at
		warn(`[AdminPollService] refusé : {player.Name} ({player.UserId}) n'est pas admin de la liste ({what})`)
	end
end

-- Texte nettoyé : caractères de contrôle en espaces, balises < > retirées, espaces du bord ôtés ; de 1 à `max` caractères
-- UTF-8, sinon nil.
function AdminPollService.Clean(value: any, max: number): string?
	if type(value) ~= "string" or utf8.len(value) == nil then
		return nil
	end
	local text = string.gsub(value, "%c", " ")
	text = string.gsub(text, "[<>]", "")
	-- caractères invisibles et d'inversion de sens (U+200B à U+200F, U+202A à U+202E, U+2066 à U+2069) retirés
	text = string.gsub(text, "\226\128[\139-\143\170-\174]", "")
	text = string.gsub(text, "\226\129[\166-\169]", "")
	text = string.match(text, "^%s*(.-)%s*$") or ""
	local length = utf8.len(text)
	if length == nil or length < 1 or length > max then
		return nil
	end
	return text
end

-- Filtre de Roblox (yield) ; nil si le filtre est en erreur.
local function filter(text: string, userId: number): string?
	local ok, result = pcall(function(): string
		local filtered = game:GetService("TextService"):FilterStringAsync(text, userId, Enum.TextFilterContext.PublicChat)
		return filtered:GetNonChatStringForBroadcastAsync()
	end)
	if ok and type(result) == "string" then
		return result
	end
	warn(`[AdminPollService] filtre en erreur : {result}`)
	return nil
end

function AdminPollService.State(forUserId: number?): any
	local current = poll
	if current == nil then
		return nil
	end
	local total = 0
	for _, count in current.Counts do
		total += count
	end
	return {
		Id = current.Id,
		Question = current.Question,
		Answers = table.clone(current.Answers),
		Counts = table.clone(current.Counts),
		Total = total,
		EndsAt = current.EndsAt,
		Ended = current.Ended,
		Mine = if forUserId ~= nil then current.Votes[forUserId] or 0 else 0,
	}
end

local function sendTo(player: Player)
	local state = AdminPollService.State(player.UserId)
	local json = ""
	if state ~= nil then
		local ok, encoded = pcall(function(): string
			return HttpService:JSONEncode(state)
		end)
		if not ok then
			return
		end
		json = encoded
	end
	pcall(function()
		Net.Server.PollState:Fire(player, json)
	end)
end

local function broadcast()
	for _, player in Players:GetPlayers() do
		sendTo(player)
	end
end

-- État aux joueurs au plus toutes les StateGap s pendant les votes.
local function scheduleState()
	if statePending then
		return
	end
	statePending = true
	task.delay(POLLS.StateGap, function()
		statePending = false
		broadcast()
	end)
end

local function finish(current: Poll)
	if current.Ended then
		return
	end
	current.Ended = true
	current.EndsAt = math.min(current.EndsAt, now())
	broadcast()
	local total = 0
	for _, count in current.Counts do
		total += count
	end
	print(`[AdminPollService] sondage {current.Id} fini : {total} vote(s)`)
	task.delay(POLLS.ResultSeconds, function()
		if poll == current then
			poll = nil
			broadcast()
		end
	end)
end

function AdminPollService.Launch(admin: Player, seconds: any, question: any, answers: { any }): (boolean, string)
	if not listed(admin) then
		denied(admin, "AdminPoll")
		return false, "Not an admin."
	end
	-- Refus d'un admin : réponse et journal (onglet LOG).
	local function refuse(message: string): (boolean, string)
		AdminService.Note(admin, "Poll", if type(seconds) == "number" then `{seconds} s` else "", false, message)
		reply(admin, false, message)
		return false, message
	end
	if not AdminPollService.IsOn() then
		return refuse(Admin.PanelV6.Messages.Off)
	end
	if type(seconds) ~= "number" or table.find(POLLS.Durations, seconds) == nil then
		return refuse(MESSAGES.BadDuration)
	end
	local cleanQuestion = AdminPollService.Clean(question, POLLS.QuestionMax)
	local cleanAnswers: { string } = {}
	local bad = cleanQuestion == nil or type(answers) ~= "table"
	if not bad then
		for index = 1, POLLS.MaxAnswers do
			local raw = answers[index]
			if raw ~= nil and raw ~= "" then
				local clean = AdminPollService.Clean(raw, POLLS.AnswerMax)
				if clean == nil then
					bad = true
				else
					table.insert(cleanAnswers, clean)
				end
			end
		end
		if #answers > POLLS.MaxAnswers or #cleanAnswers < POLLS.MinAnswers then
			bad = true
		end
	end
	if bad then
		return refuse(MESSAGES.Bad)
	end
	if poll ~= nil then
		return refuse(MESSAGES.Running)
	end
	local userId = admin.UserId
	if filtering[userId] then
		return refuse(Admin.PanelV6.Messages.Wait)
	end
	filtering[userId] = true
	local texts: { string } = { cleanQuestion :: string }
	for _, answer in cleanAnswers do
		table.insert(texts, answer)
	end
	local shown: { string } = {}
	for _, text in texts do
		local filtered = filter(text, userId)
		if filtered == nil then
			filtering[userId] = nil
			return refuse(MESSAGES.Filter)
		end
		table.insert(shown, filtered)
	end
	filtering[userId] = nil
	-- Après le filtre (yield) : tout revérifié.
	if not AdminPollService.IsOn() then
		return refuse(Admin.PanelV6.Messages.Off)
	end
	if poll ~= nil then
		return refuse(MESSAGES.Running)
	end
	serial += 1
	local counts: { number } = {}
	for _ = 2, #shown do
		table.insert(counts, 0)
	end
	local current: Poll = {
		Id = `{string.sub(game.JobId, 1, 8)}-{serial}`,
		Question = shown[1],
		Answers = { table.unpack(shown, 2) },
		Counts = counts,
		Votes = {},
		EndsAt = now() + seconds,
		Ended = false,
		By = userId,
	}
	poll = current
	broadcast()
	task.delay(seconds, function()
		if poll == current then
			finish(current)
		end
	end)
	local message = string.format(MESSAGES.Launched, seconds)
	AdminService.Note(admin, "Poll", `{seconds} s, {#current.Answers} answers: {current.Question}`, true, message)
	reply(admin, true, message)
	return true, message
end

function AdminPollService.End(admin: Player): (boolean, string)
	if not listed(admin) then
		denied(admin, "Poll end")
		return false, "Not an admin."
	end
	if not AdminPollService.IsOn() then
		return false, Admin.PanelV6.Messages.Off
	end
	local current = poll
	if current == nil or current.Ended then
		return false, MESSAGES.NoPoll
	end
	finish(current)
	AdminService.Note(admin, "PollEnd", current.Id, true, MESSAGES.Ended)
	return true, MESSAGES.Ended
end

function AdminPollService.Vote(player: Player, pollId: any, choice: any): (boolean, string?)
	if not AdminPollService.IsOn() then
		return false, "Off"
	end
	local current = poll
	if current == nil or current.Ended or current.Id ~= pollId or now() >= current.EndsAt then
		return false, "NoPoll"
	end
	if type(choice) ~= "number" or math.floor(choice) ~= choice or choice < 1 or choice > #current.Answers then
		return false, "BadChoice"
	end
	if current.Votes[player.UserId] ~= nil then
		return false, "Voted"
	end
	current.Votes[player.UserId] = choice
	current.Counts[choice] += 1
	sendTo(player)
	scheduleState()
	return true, nil
end

function AdminPollService.Init()
	local server = Net.Server :: any
	if server.AdminPoll ~= nil then
		server.AdminPoll:Connect(function(player: Player, seconds: number, question: string, a1: string, a2: string, a3: string?, a4: string?)
			AdminPollService.Launch(player, seconds, question, { a1, a2, a3 or "", a4 or "" })
		end)
	end
	if server.PollVote ~= nil then
		server.PollVote:Connect(function(player: Player, pollId: string, choice: number)
			AdminPollService.Vote(player, pollId, choice)
		end)
	end
	Players.PlayerAdded:Connect(function(player: Player)
		if poll ~= nil then
			sendTo(player)
		end
	end)
	Players.PlayerRemoving:Connect(function(player: Player)
		deniedAt[player.UserId] = nil
		filtering[player.UserId] = nil
	end)
end

return AdminPollService
