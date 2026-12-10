--[[ Retire du DEV les deux Highlight livrés sous les noms FX_Unbox_Silhouette et FX_Unbox_Overexpose (chef VFX, 10/12).
Le code ne pose que des modèles (Reveal/Unbox, spawnFx : un effet qui n'est pas un PVInstance est ignoré) : ces deux
Highlight n'ont jamais été posés en jeu. Le noir des silhouettes, le blanc de la dernière et le nuage sont faits par le
code (blacken, FX_Unbox_Puff). Décision du Chef de projet : on ne crée pas d'effet à leur place, la liaison demande à
Ironix de retirer ces deux noms du contrat (UnboxFx.Expected) ou de les passer en facultatifs.

Cible : le jeu DEV, en Edit, avec le jeton de Studio (barre de commande ou execute_luau).
DRY_RUN = true (par défaut) : rien ne bouge, le script dit ce qu'il ferait. Mettre false pour ranger.
Il ne range que ces deux objets, enfants directs de ReplicatedStorage/Assets/FX, et seulement si ce sont des Highlight
sans enfant ; ils vont dans ServerStorage/MapBackups/2026-12-10_FX_Unbox_Highlights. Rien d'autre n'est touché.
Rejouable : un objet déjà rangé est seulement compté.
]]

local DRY_RUN = true

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local DEV_PLACE = 131580149465482
assert(game.PlaceId == DEV_PLACE, "à lancer dans le jeu DEV seulement")

local NOMS = { "FX_Unbox_Silhouette", "FX_Unbox_Overexpose" }
local SAUVEGARDE = "2026-12-10_FX_Unbox_Highlights"

local assets = ReplicatedStorage:FindFirstChild("Assets")
local dossierFX = assets and assets:FindFirstChild("FX")
assert(dossierFX, "ReplicatedStorage/Assets/FX absent")
local backups = ServerStorage:FindFirstChild("MapBackups")
local sauvegarde = backups and backups:FindFirstChild(SAUVEGARDE)

local ranges, dejaRanges, laisses, absents = 0, 0, {}, 0
local lignes = {}

for _, nom in NOMS do
	local cible = dossierFX:FindFirstChild(nom)
	local dejaLa = sauvegarde and sauvegarde:FindFirstChild(nom)
	-- un homonyme plus bas dans Assets/FX : signalé, jamais touché
	for _, d in dossierFX:GetDescendants() do
		if d.Name == nom and d.Parent ~= dossierFX then
			table.insert(lignes, ("homonyme laissé en place : %s (%s)"):format(d:GetFullName(), d.ClassName))
		end
	end
	if cible == nil then
		if dejaLa then
			dejaRanges += 1
			table.insert(lignes, nom .. " : déjà rangé dans MapBackups/" .. SAUVEGARDE)
		else
			absents += 1
			table.insert(lignes, nom .. " : absent de Assets/FX, rien à faire")
		end
	elseif not cible:IsA("Highlight") or #cible:GetChildren() > 0 then
		table.insert(laisses, nom)
		table.insert(lignes, ("%s laissé en place : %s avec %d enfant(s), pas un Highlight vide"):format(
			nom, cible.ClassName, #cible:GetChildren()))
	elseif dejaLa then
		table.insert(laisses, nom)
		table.insert(lignes, nom .. " laissé en place : une copie existe déjà dans la sauvegarde, à regarder à la main")
	else
		ranges += 1
		if DRY_RUN then
			table.insert(lignes, nom .. " : serait rangé (Highlight sans enfant)")
		else
			if not backups then
				backups = Instance.new("Folder")
				backups.Name = "MapBackups"
				backups.Parent = ServerStorage
			end
			if not sauvegarde then
				sauvegarde = Instance.new("Folder")
				sauvegarde.Name = SAUVEGARDE
				sauvegarde.Parent = backups
			end
			cible.Parent = sauvegarde
			table.insert(lignes, nom .. " : rangé dans MapBackups/" .. SAUVEGARDE)
		end
	end
end

return ("%s%d rangé(s), %d déjà rangé(s), %d laissé(s), %d absent(s)%s\n%s"):format(
	DRY_RUN and "DRY_RUN (rien n'a bougé) : " or "",
	ranges, dejaRanges, #laisses, absents,
	#laisses > 0 and (" ; à regarder : " .. table.concat(laisses, ", ")) or "",
	table.concat(lignes, "\n"))
