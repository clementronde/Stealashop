--!nocheck
-- Relevé de place pour le contrôle UI-11 (F-041, chantier de fidélité du 16/12 ; docs/claude/chantier-fidelite/PROCEDURE-PROD.md).
-- Usage : MCP Studio execute_luau (ou barre de commande), mode Edit, sur la place À PUBLIER (copie locale nettoyée du DEV,
-- ou la place TEST) ; coller ce fichier tel quel. Lecture seule : ne crée, ne déplace et ne modifie rien.
-- Sortie (print, préfixe « [ReleveUI11] ») : coller les lignes sans le préfixe dans un fichier texte, puis
--   bash tools/ironix/bancs/publication-paires-banc/verifier.sh --place <fichier> [--cles <clés Configs>]
-- Lignes produites :
--   StarterGui/<écran>                  chaque ScreenGui de StarterGui (tous les noms, pas seulement UI_*)
--   ReplicatedStorage/Assets/UI/<BB_*>  chaque billboard modèle
--   <chemin>                            chaque descendant d'un écran dont le nom est dans MARQUEURS (« X* » = préfixe X)
--   <chemin>@<Attr>=<valeur>            chaque descendant (ou écran) qui porte un attribut de MARQUEURS_ATTRIBUTS
--   Workspace/…/Window/FX_WindowGlints  chaque reflet de vitre (VFX-010)
--   FAIT/CouloirCourt | FAIT/CouloirLong | FAIT/CouloirInconnu
--       vitres Window des modèles tagués NPCStore toutes à |z| < 92 (map courte L-873 : 64,5 ; map longue : 120,4)
-- Un nom ajouté à paires.tsv doit l'être ici aussi (le banc publication-paires le vérifie).

local MARQUEURS = {
	"Template_Cash", "VipFeatured", -- boutique v26
	"ItemPanel", "ZoneSection", "Template", -- Index F2R (Cards/Template)
	"Today_Preview_*", "Today_Day*", "ClaimedBadge", -- récompenses v22 / v23
	"ItemRate", -- alerte de vol v4
}
local MARQUEURS_ATTRIBUTS = { "F2R", "PoliceStackY" }
local SEUIL_COULOIR_Z = 92

local CollectionService = game:GetService("CollectionService")
local sortie = {}
local function ligne(s: string)
	table.insert(sortie, "[ReleveUI11] " .. s)
end
local function chemin(o: Instance, racine: Instance, prefixe: string): string
	local morceaux = {}
	local courant = o
	while courant and courant ~= racine do
		table.insert(morceaux, 1, courant.Name)
		courant = courant.Parent
	end
	return prefixe .. "/" .. table.concat(morceaux, "/")
end
local function marque(nom: string): boolean
	for _, m in MARQUEURS do
		if string.sub(m, -1) == "*" then
			if string.sub(nom, 1, #m - 1) == string.sub(m, 1, -2) then
				return true
			end
		elseif nom == m then
			return true
		end
	end
	return false
end
local function attributs(o: Instance, p: string)
	for _, a in MARQUEURS_ATTRIBUTS do
		local v = o:GetAttribute(a)
		if v ~= nil then
			ligne(`{p}@{a}={tostring(v)}`)
		end
	end
end

local StarterGui = game:GetService("StarterGui")
for _, ecran in StarterGui:GetChildren() do
	if ecran:IsA("LayerCollector") then
		local p = "StarterGui/" .. ecran.Name
		ligne(p)
		attributs(ecran, p)
		for _, d in ecran:GetDescendants() do
			local dp = chemin(d, StarterGui, "StarterGui")
			if marque(d.Name) then
				ligne(dp)
			end
			attributs(d, dp)
		end
	end
end

local ui = game:GetService("ReplicatedStorage"):FindFirstChild("Assets")
ui = ui and ui:FindFirstChild("UI")
if ui then
	for _, bb in ui:GetChildren() do
		if string.sub(bb.Name, 1, 3) == "BB_" then
			ligne("ReplicatedStorage/Assets/UI/" .. bb.Name)
		end
	end
end

local reflets = 0
for _, d in workspace:GetDescendants() do
	if d.Name == "FX_WindowGlints" and d.Parent and d.Parent.Name == "Window" then
		reflets += 1
		ligne(chemin(d, workspace, "Workspace"))
	end
end

local vitres, courtes = 0, 0
for _, magasin in CollectionService:GetTagged("NPCStore") do
	local w = magasin:FindFirstChild("Window", true)
	if w and w:IsA("BasePart") then
		vitres += 1
		if math.abs(w.Position.Z) < SEUIL_COULOIR_Z then
			courtes += 1
		end
	end
end
if vitres == 0 then
	ligne("FAIT/CouloirInconnu")
elseif courtes == vitres then
	ligne("FAIT/CouloirCourt")
else
	ligne("FAIT/CouloirLong")
end

print(table.concat(sortie, "\n"))
print(`[ReleveUI11-fin] {#sortie} ligne(s) ; {reflets} reflet(s) ; {vitres} vitre(s) NPCStore dont {courtes} à |z| < {SEUIL_COULOIR_Z}`)
