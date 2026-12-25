--!strict
-- PanelV6b (L-856, Clément ; L-892 point 8 « OK V0 » ; maquette UI-019 v7 ; client) : onglets POLLS et titres de la semaine du
-- panneau admin, branchés par Admin/PanelV6 (mêmes règles : onglet montré seulement si le serveur l'a mis dans l'attribut
-- Config/Admin.PanelV6.TabsAttribute ; repli gris aux mêmes noms si la section manque, outils de PanelV6). Le client n'envoie que
-- du texte tapé et des Id : AdminPollService et AdminTitlesService revalident tout.
--
--   - POLLS (PollsSection, onglet PollsTab ; Features.AdminPollsTab) : PollQuestionBox, AnswerBox1 à AnswerBox4 (3 et 4
--     facultatives), PollDurationList.Template (une copie par durée de Config/Admin.PanelV6.Polls.Durations ; texte dans
--     EntryName ou Label ; la choisie a Selected ; 30 s par défaut), LaunchPollButton (remote AdminPoll), EndPollButton
--     (facultatif : END NOW, remote AdminPanel « Poll », « end »), PollStatus (facultatif) et PollResultList.Template (facultatif :
--     EntryName, BarFill (largeur = part des votes), PercentLabel), remplis par l'état PollState du serveur.
--     Lot D du 16/12 (L-935 point 19, Features.AdminFixes1612 / …Dev) : PollLive reste montré pendant les ResultSeconds s du
--     résultat (statut « ENDED · N votes · new poll in X s », END NOW caché), statut relu chaque seconde, état redemandé 2 s
--     après LAUNCH. Coupé : comme avant.
--   - Titres de la semaine (WeeklyList, dans TitlesSection de la v7 ou TargetBoostSection de la v5 ; Features.AdminTitlesTab) :
--     WeeklyList.Template par titre : EntryName (FASTEST…), HolderLabel (pseudo du n° 1), ValueLabel, Avatar (facultatif, tête),
--     AwardButton (AWARD : remote AdminPanel « Titles », Id ; caché quand le titre est déjà donné cette semaine). Demandé à
--     chaque appui sur l'onglet de la section qui contient WeeklyList. Sans WeeklyList : section grise WeeklyTitlesSection.
--
-- API (Admin/PanelV6) :
--   PanelV6b.BindPoll(ctx, tools) ; PanelV6b.BindTitles(ctx, tools) -> string?   page de l'onglet (nil : pas d'onglet à lui)
--   PanelV6b.Receive(tab, data) ; PanelV6b.ReceiveState(json)
--   PanelV6b.Share(counts, index) -> number    part (0 à 1) d'une réponse, pour BarFill (bancs)

local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Find = require(Shared:WaitForChild("Contract"):WaitForChild("Find"))
local Admin = require(Shared:WaitForChild("Config"):WaitForChild("Admin")) :: any

local PanelV6b = {}

local POLLS = Admin.PanelV6.Polls
local POLL_SECTION = "PollsSection"
local WEEKLY_SECTION = "WeeklyTitlesSection" -- repli gris seulement (aucun nom de Clément pour une section à part)

local net: any = nil
local function remotes(): any
	if net == nil then
		local ok, result = pcall(function(): any
			return (require :: any)(Shared:WaitForChild("Net"):WaitForChild("Net"))
		end)
		net = if ok and type(result) == "table" then result else false
	end
	return if net then net.Client else nil
end

-- Lot D du 16/12 (L-935 point 19, Features.AdminFixes1612 / …Dev), lu à chaque appel ; sans les modules : coupé.
local function fixesOn(): boolean
	local ok, on = pcall(function(): boolean
		local config = Shared:WaitForChild("Config")
		local flags = (require :: any)(config:WaitForChild("Features"))
		if flags.AdminFixes1612 == true then
			return true
		end
		local ids = config:FindFirstChild("ProductIds")
		return flags.AdminFixes1612Dev == true and ids ~= nil and (require :: any)(ids).IsDev == true
	end)
	return ok and on == true
end

function PanelV6b.Share(counts: { number }, index: number): number
	local total = 0
	for _, count in counts do
		total += count
	end
	if total <= 0 then
		return 0
	end
	return (counts[index] or 0) / total
end

------------------------------------------------------------------------------
-- POLLS
------------------------------------------------------------------------------

local pollState = { ctx = nil :: any, tools = nil :: any, seconds = POLLS.Durations[1], data = nil :: any, connected = false, ticking = false }

local function boxText(root: Instance, name: string): string
	local box = Find.path(root, name)
	return if box and box:IsA("TextBox") then box.Text else ""
end

local function durationLabel(seconds: number): string
	return if seconds < 60 then `{seconds} S` else `{seconds // 60} MIN`
end

local function paintPoll()
	local ctx, tools = pollState.ctx, pollState.tools
	if ctx == nil or tools == nil then
		return
	end
	local root = Find.path(ctx.gui, POLL_SECTION)
	if root == nil then
		return
	end
	local data = pollState.data
	local answers: { string } = if data and type(data.Answers) == "table" then data.Answers else {}
	local counts: { number } = if data and type(data.Counts) == "table" then data.Counts else {}
	local rows: { { index: number, text: string } } = {}
	for index, answer in answers do
		table.insert(rows, { index = index, text = tostring(answer) })
	end
	tools.render(Find.path(root, "PollResultList.Template"), rows, function(copy: Instance, row: { index: number, text: string })
		local index = row.index
		local share = PanelV6b.Share(counts, index)
		tools.setText(copy, "EntryName", row.text)
		tools.setText(copy, "PercentLabel", `{math.floor(share * 100 + 0.5)}% · {counts[index] or 0}`)
		local bar = Find.path(copy, "BarFill")
		if bar and bar:IsA("GuiObject") then
			bar.Size = UDim2.new(share, 0, bar.Size.Y.Scale, bar.Size.Y.Offset)
		end
	end)
	local status = "No poll running."
	local live = false
	local endText = "End poll"
	local fixes = fixesOn()
	local ended = false
	if data and type(data.Id) == "string" and data.Id ~= "" then
		local total = if type(data.Total) == "number" then data.Total else 0
		if data.Ended == true and fixes then
			-- Lot D (L-935 point 19) : le résultat reste montré aux joueurs ResultSeconds s ; le panneau le dit (avant : rien,
			-- et LAUNCH répondait « A poll is running » sans rien montrer).
			ended = true
			local left = math.max(0, math.ceil((tonumber(data.EndsAt) or 0) + POLLS.ResultSeconds - Workspace:GetServerTimeNow()))
			status = `ENDED<font color="#FFFFFF"> · {total} vote{if total == 1 then "" else "s"} · new poll in {left} s</font>`
			if ctx.f2r ~= true then
				status = `Poll ended · {total} vote{if total == 1 then "" else "s"} · new poll in {left} s`
			end
		elseif data.Ended == true then
			status = `Poll ended · {total} vote{if total == 1 then "" else "s"}`
		else
			live = true
			local left = math.max(0, math.ceil((tonumber(data.EndsAt) or 0) - Workspace:GetServerTimeNow()))
			status = `Poll running · {left} s left · {total} vote{if total == 1 then "" else "s"}`
			endText = `End poll ({left // 60}:{string.format("%02d", left % 60)})`
			if ctx.f2r == true then
				-- L-918 (v10, RichText) : « RUNNING » en vert, le reste en blanc
				status = `RUNNING<font color="#FFFFFF"> · {total} votes · {left // 60}:{string.format("%02d", left % 60)} left</font>`
			end
		end
	end
	tools.setText(root, "PollStatus", status)
	if ctx.v16 ~= nil and ctx.v16.phone then
		tools.setText(root, "EndPollButton.Label", endText) -- L-1055 : téléphone, pas de PollStatus : le temps est sur le bouton
	end
	-- L-918 (maquette F2R v10) : PollLive (résultats, PollStatus, END POLL), posé par-dessus le formulaire, montré pendant un sondage.
	local panel = Find.path(root, "PollLive")
	if panel and panel:IsA("GuiObject") then
		panel.Visible = live or ended
	end
	if fixes then
		local stop = Find.path(root, "EndPollButton")
		if stop and stop:IsA("GuiObject") then
			stop.Visible = not ended -- END NOW : seulement pendant les votes (le serveur refuse après)
		end
		if (live or ended) and not pollState.ticking then
			-- Minuteur du statut : une fois par seconde, seulement tant qu'un sondage est montré.
			pollState.ticking = true
			task.spawn(function()
				while true do
					task.wait(1)
					local current = pollState.data
					if current == nil or type(current.Id) ~= "string" or current.Id == "" then
						break
					end
					paintPoll()
				end
				pollState.ticking = false
			end)
		end
	end
end

function PanelV6b.ReceiveState(json: string)
	if json == "" then
		pollState.data = nil
	else
		local ok, data = pcall(function(): any
			return HttpService:JSONDecode(json)
		end)
		if not ok or type(data) ~= "table" then
			return
		end
		pollState.data = data
	end
	paintPoll()
end

function PanelV6b.BindPoll(ctx: any, tools: any)
	local root = tools.section(ctx, POLL_SECTION, "POLL · a question and 2 to 4 answers", 1013, function(frame: Instance, place: (GuiObject) -> ())
		for _, name in { "PollQuestionBox", "AnswerBox1", "AnswerBox2", "AnswerBox3", "AnswerBox4" } do
			local box = Instance.new("TextBox")
			box.Name = name
			box.Size = UDim2.new(1, 0, 0, 36)
			box.Text = ""
			box.PlaceholderText = if name == "PollQuestionBox" then "Question" else `Answer {string.sub(name, -1)}`
			box.ClearTextOnFocus = false
			box.TextScaled = true
			place(box)
		end
		place(tools.grayList("PollDurationList", { { "EntryName" :: any, 1, "TextButton" } }))
		place(tools.grayButtons(ctx, "PollButtons", { { "LaunchPollButton", "LAUNCH POLL" }, { "EndPollButton", "END NOW" } }))
		place(tools.grayList("PollResultList", { { "EntryName" :: any, 0.5 }, { "PercentLabel" :: any, 0.5 } }))
		local status = tools.grayLabel("PollStatus", "", 1, 0)
		status.Size = UDim2.new(1, 0, 0, 28)
		place(status)
	end)
	if root == nil then
		return
	end
	pollState.ctx = ctx
	pollState.tools = tools
	pcall(ctx.buildTab, ctx.gui, POLL_SECTION, "PollsTab", "POLLS")
	for _, name in { "PollQuestionBox", "AnswerBox1", "AnswerBox2", "AnswerBox3", "AnswerBox4" } do
		local box = Find.path(root :: Instance, name)
		if box and box:IsA("TextBox") then
			-- longueurs de Config/Admin (le serveur les revérifie)
			local max = if name == "PollQuestionBox" then POLLS.QuestionMax else POLLS.AnswerMax
			ctx.connect(box:GetPropertyChangedSignal("Text"):Connect(function()
				if utf8.len(box.Text) ~= nil and (utf8.len(box.Text) :: number) > max then
					local stop = utf8.offset(box.Text, max + 1)
					if stop then
						box.Text = string.sub(box.Text, 1, stop - 1)
					end
				end
			end))
		end
	end
	local durations = Find.path(root :: Instance, "PollDurationList.Template")
	local function paintDurations()
		local holder = if durations then durations.Parent else nil
		if holder == nil then
			return
		end
		for _, child in holder:GetChildren() do
			if child:GetAttribute("V6Copy") == true then
				tools.mark(child, child:GetAttribute("Seconds") == pollState.seconds)
			end
		end
	end
	tools.render(durations, POLLS.Durations, function(copy: Instance, seconds: number)
		copy:SetAttribute("Seconds", seconds)
		if Find.path(copy, "EntryName") then
			tools.setText(copy, "EntryName", durationLabel(seconds))
		elseif Find.path(copy, "Label") then
			tools.setText(copy, "Label", durationLabel(seconds))
		elseif copy:IsA("TextButton") then
			copy.Text = durationLabel(seconds)
		end
		local button = if copy:IsA("GuiButton") then copy else Find.path(copy, "EntryName")
		if button and button:IsA("GuiButton") then
			ctx.connect(ctx.activated(button):Connect(function()
				pollState.seconds = seconds
				paintDurations()
			end))
		end
	end)
	paintDurations()
	local launch = Find.path(root :: Instance, "LaunchPollButton")
	if launch and launch:IsA("GuiButton") then
		ctx.connect(ctx.activated(launch):Connect(function()
			local client = remotes()
			local remote = if client then client.AdminPoll else nil
			if remote == nil then
				ctx.setStatus("Admin remote unavailable.")
				return
			end
			local question = boxText(root :: Instance, "PollQuestionBox")
			local answers: { string } = {}
			for index = 1, POLLS.MaxAnswers do
				table.insert(answers, boxText(root :: Instance, `AnswerBox{index}`))
			end
			if question == "" or answers[1] == "" or answers[2] == "" then
				ctx.setStatus(POLLS.Messages.Bad)
				return
			end
			remote:Fire(pollState.seconds, question, answers[1], answers[2], answers[3], answers[4])
			if fixesOn() then
				-- Lot D (L-935 point 19) : état relu après le filtre du serveur (lancé, ou sondage déjà en cours : PollLive et END NOW)
				task.delay(2, function()
					ctx.query("Poll")
				end)
			end
		end))
	end
	local stop = Find.path(root :: Instance, "EndPollButton")
	if stop and stop:IsA("GuiButton") then
		ctx.connect(ctx.activated(stop):Connect(function()
			ctx.query("Poll", "end")
		end))
	end
	if not pollState.connected then
		local client = remotes()
		local remote = if client then client.PollState else nil
		if remote ~= nil then
			pollState.connected = true
			remote:Connect(PanelV6b.ReceiveState)
		end
	end
	tools.onTab(ctx, POLL_SECTION, function()
		ctx.query("Poll")
	end)
	paintPoll()
end

------------------------------------------------------------------------------
-- Titres de la semaine
------------------------------------------------------------------------------

local titleState = { ctx = nil :: any, tools = nil :: any, list = nil :: Instance? }

local function paintTitles(entries: { any })
	local ctx, tools, list = titleState.ctx, titleState.tools, titleState.list
	if ctx == nil or tools == nil or list == nil then
		return
	end
	tools.render(Find.path(list, "Template"), entries, function(copy: Instance, entry: any)
		local userId = if type(entry.UserId) == "number" then entry.UserId else 0
		local awardedTo = if type(entry.AwardedTo) == "number" then entry.AwardedTo else 0
		tools.setText(copy, "EntryName", tostring(entry.Label))
		tools.setText(copy, "HolderLabel", if userId > 0 then tostring(userId) else "—")
		tools.setText(copy, "ValueLabel", if awardedTo > 0 then `{tostring(entry.Value)} · awarded` else tostring(entry.Value))
		if userId > 0 then
			tools.nameOf(userId, function(name: string)
				tools.setText(copy, "HolderLabel", name)
			end)
			local avatar = Find.path(copy, "Avatar")
			if avatar and avatar:IsA("ImageLabel") then
				tools.headOf(userId, function(image: string)
					(avatar :: ImageLabel).Image = image
				end)
			end
		end
		local award = Find.path(copy, "AwardButton")
		if award and award:IsA("GuiButton") then
			award.Visible = userId > 0 and awardedTo == 0
			ctx.connect(ctx.activated(award):Connect(function()
				ctx.query("Titles", tostring(entry.Id), tostring(userId))
			end))
		end
	end)
end

-- Section (nom) qui contient `object` : le premier ancêtre dont le nom finit par « Section ».
local function sectionOf(object: Instance): string?
	local current = object.Parent
	while current ~= nil do
		if string.match(current.Name, "Section$") then
			return current.Name
		end
		current = current.Parent
	end
	return nil
end

function PanelV6b.BindTitles(ctx: any, tools: any): string?
	local list = Find.path(ctx.gui, "WeeklyList")
	local page: string? = nil
	if list == nil then
		local root = tools.section(ctx, WEEKLY_SECTION, "WEEKLY TITLES · reset every Monday", 1014, function(_frame: Instance, place: (GuiObject) -> ())
			place(tools.grayList("WeeklyList", { { "EntryName" :: any, 0.25 }, { "HolderLabel" :: any, 0.3 }, { "ValueLabel" :: any, 0.25 }, { "AwardButton" :: any, 0.2, "TextButton" } }))
		end)
		if root == nil then
			return nil
		end
		pcall(ctx.buildTab, ctx.gui, WEEKLY_SECTION, "WeeklyTitlesTab", "WEEKLY")
		list = Find.path(root :: Instance, "WeeklyList")
		page = WEEKLY_SECTION
	end
	if list == nil then
		return nil
	end
	titleState.ctx = ctx
	titleState.tools = tools
	titleState.list = list
	local holder = page or sectionOf(list :: Instance)
	if holder ~= nil then
		tools.onTab(ctx, holder, function()
			ctx.query("Titles")
		end)
	end
	if ctx.v16 ~= nil then
		ctx.v16.askWeekly = function() -- L-1055 : Admin/PanelV16 redemande à l'ouverture de Titles ou de PlayerMenu
			ctx.query("Titles")
		end
	end
	ctx.query("Titles")
	return page
end

-- WeeklyList montrée ou cachée (onglet permis par le serveur), quand elle est dans une section de Clément.
function PanelV6b.ShowTitles(on: boolean)
	local list = titleState.list
	if list ~= nil and list:IsA("GuiObject") then
		list.Visible = on
	end
end

function PanelV6b.Receive(tab: string, data: any)
	if tab == "Poll" then
		pollState.data = if type(data.Id) == "string" and data.Id ~= "" then data else nil
		paintPoll()
	elseif tab == "Titles" and type(data.Entries) == "table" then
		paintTitles(data.Entries)
	end
end

return PanelV6b
