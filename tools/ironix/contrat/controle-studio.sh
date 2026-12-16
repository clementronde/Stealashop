#!/usr/bin/env bash
# Lanceur Studio du contrôle commun (protocole « Du visuel au jeu », Cantin 16/12 ; docs/claude/protocole-livraison/PROTOCOLE.md).
# Produit UNE commande Luau autonome, à coller telle quelle dans le MCP Roblox Studio `execute_luau` avec
# datamodel_type = "Edit" (ou dans la barre de commande de Studio, en Edit). Elle embarque Contract/Find, Contract/Controle et
# l'extrait de Contract/UI utile (fiches choisies, entrées de leurs écrans, ReservedNames, Twins ; extrait calculé ici par
# luau.exe en chargeant le vrai Contract/UI) de la révision choisie : le résultat ne dépend pas de la copie du contrat
# synchronisée dans la place, qui est seulement comparée (ligne « contrat de la place »).
# Lecture seule : aucune écriture, aucune connexion, aucun Play, aucun enregistrement. En Play (Cantin joue) ou sur une autre
# place que celle attendue : rapport INCOMPLET, rien n'est mesuré.
#   bash tools/ironix/contrat/controle-studio.sh [--profil service|candidat] [--fiches L-945,L-943] [--place <PlaceId>] [--rev <commit>] > commande.luau
#     --profil  service (défaut) : seules les règles « service » bloquent ; candidat : « candidat » aussi
#     --fiches  ids des fiches de Contract/UI (défaut : toutes)
#     --place   PlaceId attendu (défaut : DEV 131580149465482)
#     --rev     révision git du contrat à embarquer (défaut : fichiers du dossier de travail, révision HEAD notée « +local »
#               s'ils diffèrent de HEAD)
# Sortie de la commande (retour d'execute_luau et sortie de Studio) : lignes « [Contrôle] … », une par constat (gravité, code,
# fiche | chemin | attendu | observé | responsable | preuve), puis le bilan OK / ECARTS / INCOMPLET.
set -eu
here="$(cd "$(dirname "$0")" && pwd)"
repo="$(cd "$here/../../.." && pwd)"
profil="service"; fiches=""; place="131580149465482"; rev=""
while [ $# -gt 0 ]; do
	case "$1" in
		--profil) profil="$2"; shift 2 ;;
		--fiches) fiches="$2"; shift 2 ;;
		--place) place="$2"; shift 2 ;;
		--rev) rev="$2"; shift 2 ;;
		*) echo "controle-studio.sh : argument inconnu $1" >&2; exit 2 ;;
	esac
done
case "$profil" in service|candidat) ;; *) echo "controle-studio.sh : profil service ou candidat" >&2; exit 2 ;; esac
src() { # src <fichier sous src/shared/Contract> : contenu de la révision demandée, sans CR
	if [ -n "$rev" ]; then git -C "$repo" show "$rev:src/shared/Contract/$1"; else cat "$repo/src/shared/Contract/$1"; fi | tr -d '\r'
}
if [ -n "$rev" ]; then
	label="$(git -C "$repo" rev-parse --short "$rev")"
else
	label="$(git -C "$repo" rev-parse --short HEAD)"
	git -C "$repo" diff --quiet HEAD -- src/shared/Contract || label="$label+local"
	[ -z "$(git -C "$repo" ls-files --others --exclude-standard -- src/shared/Contract)" ] || label="${label%+local}+local"
fi
liste="nil"
if [ -n "$fiches" ]; then liste="{ \"$(echo "$fiches" | sed 's/,/", "/g')\" }"; fi
wrap() { # wrap <nom> <fichier> : module en fonction locale (export type → type, --!strict retiré)
	echo "local $1 = (function()"
	src "$2" | sed -e 's/^export type /type /' -e '/^--!strict/d' -e '/^[[:space:]]*--/d' -e '/^[[:space:]]*$/d'
	echo "end)()"
}
cat <<EOF
-- Contrôle commun en lecture seule (protocole « Du visuel au jeu »), contrat $label, profil $profil.
-- Généré par tools/ironix/contrat/controle-studio.sh : à coller dans execute_luau (datamodel_type = "Edit"). N'écrit rien.
local REVISION = "$label"
local PROFIL = "$profil"
local FICHES = $liste
local PLACE_ATTENDUE = $place
EOF
wrap Find Find.luau
wrap Controle Controle.luau
# Extrait de Contract/UI, sérialisé en table Luau (clés triées).
luau="${LUAU:-$HOME/.rokit/bin/luau.exe}"
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
{
	printf 'local UI_SRC = [==========[\n%s\n]==========]\n' "$(src UI.luau)"
	printf 'local WANTED = %s\n' "$liste"
	cat <<'LUA'
local UI = assert(loadstring(UI_SRC, "=Contract/UI"))()
local function ser(v, indent)
	local t = type(v)
	if t == "string" then
		return string.format("%q", v)
	elseif t == "number" or t == "boolean" then
		return tostring(v)
	end
	assert(t == "table", "valeur non sérialisable : " .. t)
	local keys = {}
	for k in v do
		table.insert(keys, k)
	end
	table.sort(keys, function(a, b)
		if type(a) == type(b) then
			return a < b
		end
		return type(a) == "number"
	end)
	local parts = {}
	for _, k in keys do
		local key = if type(k) == "number" then "" else `[{string.format("%q", k)}] = `
		table.insert(parts, key .. ser(v[k], indent))
	end
	return "{" .. table.concat(parts, ",") .. "}"
end
-- Seuls les champs lus par Contract/Controle (la fiche complète reste dans Contract/UI).
local fiches, screens, names = {}, {}, {}
for _, fiche in UI.Fiches do
	if WANTED == nil or table.find(WANTED, fiche.Id) then
		table.insert(fiches, { Id = fiche.Id, Screen = fiche.Screen, Tests = fiche.Tests, Rules = fiche.Rules, NotMeasured = fiche.NotMeasured })
		names[fiche.Screen] = true
	end
end
for _, screen in UI.Screens do
	if names[screen.Name] then
		local elements = {}
		for _, e in screen.Elements do
			table.insert(elements, { Path = e.Path, Class = e.Class, Template = e.Template, Optional = e.Optional })
		end
		table.insert(screens, { Name = screen.Name, Class = screen.Class, Optional = screen.Optional, Elements = elements })
	end
end
local twins = {}
for name in names do
	twins[name] = UI.Twins[name]
end
print("local UI = " .. ser({ ReservedNames = UI.ReservedNames, Twins = twins, Screens = screens, Fiches = fiches }, ""))
LUA
} > "$tmp/extrait.luau"
"$luau" "$(cygpath -w "$tmp/extrait.luau")" > "$tmp/extrait.out" 2>&1 || { cat "$tmp/extrait.out" >&2; echo "controle-studio.sh : extrait de Contract/UI en échec" >&2; exit 1; }
grep -q "^local UI = {" "$tmp/extrait.out" || { cat "$tmp/extrait.out" >&2; echo "controle-studio.sh : extrait de Contract/UI vide" >&2; exit 1; }
tr -d '\r' < "$tmp/extrait.out"
cat <<'EOF'
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local out = {}
local function say(text: string)
	table.insert(out, text)
end
say(`[Contrôle] place {game.PlaceId} (attendue {PLACE_ATTENDUE}), version ouverte {game.PlaceVersion} ; contrat {REVISION} ; profil {PROFIL}`)
say("[Contrôle] NON_MESURE version enregistrée de la place : l'historique des versions ne se lit pas d'ici (à relever dans Studio, Historique des versions)")
-- Copie du contrat synchronisée dans la place (lecture de Source, jamais exécutée) : seulement comparée.
local placed = ReplicatedStorage:FindFirstChild("Shared")
placed = placed and placed:FindFirstChild("Contract")
placed = placed and placed:FindFirstChild("UI")
local okSource, source = pcall(function()
	return (placed :: any).Source
end)
if placed == nil then
	say("[Contrôle] INFO contrat de la place : ReplicatedStorage.Shared.Contract.UI absent")
elseif not okSource then
	say("[Contrôle] NON_MESURE contrat de la place : Source illisible ici")
else
	say(`[Contrôle] INFO contrat de la place : {if string.find(source, "UI.Fiches", 1, true) then "porte des fiches" else "sans fiches (synchro antérieure à ce contrôle)"}`)
end
local status: string
if RunService:IsRunning() then
	say("[Contrôle] INCOMPLET MODE | attendu : Edit | observé : Play en cours | rien n'est mesuré (ne jamais arrêter le Play de Cantin)")
	status = "INCOMPLET"
elseif game.PlaceId ~= PLACE_ATTENDUE then
	say(`[Contrôle] INCOMPLET PLACE | attendu : {PLACE_ATTENDUE} | observé : {game.PlaceId} | rien n'est mesuré`)
	status = "INCOMPLET"
else
	local ok, result = pcall(function()
		local plan = Controle.plan(UI, FICHES)
		return Controle.run(StarterGui, plan, Find, PROFIL)
	end)
	if not ok then
		say(`[Contrôle] INCOMPLET ERREUR_SCRIPT | {tostring(result)}`)
		status = "INCOMPLET"
	else
		say(Controle.format(result))
		status = result.Status
	end
end
say(`[Contrôle] FIN {status}`)
local text = table.concat(out, "\n")
print(text)
return text
EOF
