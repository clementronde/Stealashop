--!strict
-- renommer_pawnshop_sell.luau (Clément, 14/12 : « Renommer le pawn shop en sell »).
-- Remplace le TEXTE affiché « PAWN SHOP » par « SELL » dans la map, l'UI et les billboards.
-- Aucun nom d'instance ne change : le tag PawnShop, UI_PawnShop, ENV_Hub_PawnStall restent (contrat).
-- Le texte posé par le code (Config/Hub.Labels.PawnShop) est la part de Cantin : liaison L-515.
-- DRY_RUN = true : liste seulement. Sauvegarde des anciens textes dans
-- ServerStorage/MapBackups/2026-12-14_PawnShop_Sell (un StringValue par texte). Aucun script laissé.

local DRY_RUN = true
local NEW_TEXT = "SELL"

assert(game.PlaceId == 131580149465482, "place DEV seulement")

local roots = {
	workspace:FindFirstChild("Map"),
	game:GetService("StarterGui"),
	game:GetService("ReplicatedStorage"):FindFirstChild("Assets"),
}

local found = {}
for _, root in roots do
	if root then
		for _, d in root:GetDescendants() do
			if (d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox")) then
				local t = d.Text
				if t:upper():gsub("%s+", " "):find("PAWN SHOP", 1, true) then
					table.insert(found, d)
				end
			end
		end
	end
end

local out = { (DRY_RUN and "DRY_RUN" or "ÉCRIT") .. " : " .. #found .. " texte(s)" }
local backup: Folder? = nil
if not DRY_RUN and #found > 0 then
	local SS = game:GetService("ServerStorage")
	local mb = SS:FindFirstChild("MapBackups") or Instance.new("Folder")
	mb.Name = "MapBackups"
	mb.Parent = SS
	local f = mb:FindFirstChild("2026-12-14_PawnShop_Sell") or Instance.new("Folder")
	f.Name = "2026-12-14_PawnShop_Sell"
	f.Parent = mb
	backup = f
end

for i, d in found do
	local old = d.Text
	local new = (old:gsub("[Pp][Aa][Ww][Nn]%s+[Ss][Hh][Oo][Pp]", NEW_TEXT))
	table.insert(out, d:GetFullName() .. " : « " .. old .. " » → « " .. new .. " »")
	if not DRY_RUN then
		local v = Instance.new("StringValue")
		v.Name = string.format("%02d", i)
		v.Value = d:GetFullName() .. "\n" .. old
		v.Parent = backup
		d.Text = new
	end
end

return table.concat(out, "\n")
