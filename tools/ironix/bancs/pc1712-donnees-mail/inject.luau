-- pc1712-donnees-mail (T-878, Cantin 17/12 tard) : boîte aux lettres anonymisée, vue de l'admin (MAIL du panneau F2R).
-- Messages écrits sans uid (FeedbackService, RtbfKeysFix : banc rtbf partie F) : l'expéditeur affiché est « Anonymous » ;
-- un message d'avant le correctif (avec uid) garde son pseudo ; un appui sur un jour d'avant demande ce jour et la liste
-- reçue remplace la précédente. Attentes en littéraux.
DECODE.pc1712a = { Days = { "2026-12-14", "2026-12-15" }, Day = "2026-12-15", Count = 2, Entries = {
	{ t = 1000, zone = 1, text = "Message without author", kind = "bug" },
	{ uid = 2, t = 1100, zone = 2, text = "Old message with author", kind = "idea" },
} }
NET.Client.AdminPanelData:Fire("Mail", "pc1712a")
local mailRows = copies(find(gui, "MailList"))
check("T878 M1 : deux messages du jour", #mailRows == 2, #mailRows)
local anonRow, namedRow = nil, nil
for _, row in mailRows do
	local text = find(row, "MessageText") and find(row, "MessageText").Text or ""
	if string.find(text, "Message without author", 1, true) then
		anonRow = row
	elseif string.find(text, "Old message with author", 1, true) then
		namedRow = row
	end
end
check("T878 M2 : message sans uid : expéditeur « Anonymous »", anonRow ~= nil and find(anonRow, "SenderName").Text == "Anonymous", anonRow and find(anonRow, "SenderName").Text)
check("T878 M3 : texte gardé avec son genre « [BUG] »", anonRow ~= nil and find(anonRow, "MessageText").Text == "[BUG] Message without author", anonRow and find(anonRow, "MessageText").Text)
check("T878 M4 : message avec uid : pas « Anonymous »", namedRow ~= nil and find(namedRow, "SenderName").Text ~= "Anonymous", namedRow and find(namedRow, "SenderName").Text)
local mailDays = copies(find(gui, "DayList"))
check("T878 M5 : deux jours proposés", #mailDays == 2, #mailDays)
click(find(mailDays[1], "DayButton"))
check("T878 M6 : appui sur le jour d'avant : 2026-12-14 demandé au serveur", PANEL[#PANEL].tab == "Mail" and PANEL[#PANEL].a == "2026-12-14", PANEL[#PANEL].a)
DECODE.pc1712b = { Days = { "2026-12-14", "2026-12-15" }, Day = "2026-12-14", Count = 1, Entries = {
	{ t = 900, zone = 3, text = "Older day message" },
} }
NET.Client.AdminPanelData:Fire("Mail", "pc1712b")
mailRows = copies(find(gui, "MailList"))
check("T878 M7 : la liste change : un seul message, celui du 14", #mailRows == 1 and find(mailRows[1], "MessageText").Text == "Older day message",
	mailRows[1] and find(mailRows[1], "MessageText").Text)
check("T878 M8 : expéditeur « Anonymous » sur le jour d'avant", mailRows[1] ~= nil and find(mailRows[1], "SenderName").Text == "Anonymous")
local count = find(gui, "MailSection.CountLabel")
check("T878 M9 : compteur « 1 message » du jour choisi", count ~= nil and string.find(count.Text, "1 message", 1, true) == 1 and string.find(count.Text, "1 messages", 1, true) == nil, count and count.Text)
