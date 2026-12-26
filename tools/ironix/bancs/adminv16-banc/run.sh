#!/usr/bin/env bash
# Banc adminv16 (L-1055, Clément 22/12 ; Features.AdminV16 / AdminV16Dev) : le VRAI AdminController, ses modules Admin/* et le vrai
# Contract/UI, sur le faux Roblox du banc adminf2r et les deux écrans v16 tels qu'ils sont dans la place (place-v3043.txt).
#   P ordinateur, T téléphone : chaque page, chaque commande (attentes en littéraux), sélection, confirmations, recherche.
#   PA, TA : les mêmes écrans avant les pièces du 25/12 au soir (place-v3024.txt) : comme avant, Mega dans l'ancien panneau.
#   C coupé, A écran absent, I écran incomplet : le panneau d'aujourd'hui, la v16 pas touchée. R : retour d'un écran à l'autre.
#   M : mutants de PanelV16 et d'AdminController, chacun doit rougir (sauté : MUTANTS=0).
# Usage : bash run.sh [racine du dépôt]      VERBOSE=1 : lignes ok
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-$(cd "$H/../../../.." && pwd)}"
ROOT="${ROOT%/src}"
if command -v cygpath >/dev/null 2>&1; then ROOT="$(cygpath -u "$ROOT")"; fi
SPEC="$H/../../../clement/f2r_ui_admin_pret.luau"
LUAU="${LUAU:-$HOME/.rokit/bin/luau.exe}"
NAME="banc adminv16"
T="$(mktemp -d)"
trap 'rm -rf "${T:?}"' EXIT
w() { if command -v cygpath >/dev/null 2>&1; then cygpath -w "$1"; else echo "$1"; fi; }
total=0
fails=0
FILES="shared/Config/Admin.luau shared/Config/AdminAbuse.luau shared/Config/AdminAnnounce.luau shared/Config/AdminTarget.luau
shared/Config/LiveEvents.luau shared/Config/Titles.luau shared/Config/Features.luau shared/Config/DeepFreeze.luau
shared/Contract/Find.luau shared/Contract/UI.luau shared/Format.luau client/Controllers/AdminController.luau
client/Controllers/Admin/PanelV5.luau client/Controllers/Admin/PanelV6.luau client/Controllers/Admin/PanelV6b.luau
client/Controllers/Admin/PanelV7.luau client/Controllers/Admin/TargetBoosts.luau client/Controllers/Admin/PanelF2R.luau
client/Controllers/Admin/PanelV16.luau"
monter() { # $1 = sortie, $2 = src, $3 = réglages (luau), $4 = fichier de tests
	local f
	{
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
		echo "SOURCES = {}"
		for f in $FILES; do
			if [ -f "$2/$f" ]; then
				printf 'SOURCES["src/%s"] = [==========[\n' "$f"
				tr -d '\r' < "$2/$f"
				printf '\n]==========]\n'
			fi
		done
		# Panneau en service (v10, UI_Admin) : SPEC de la maquette de Clément, comme dans le banc adminf2r.
		awk '/^local SPEC = \{/{f=1} f{print} f&&/^\}$/{exit}' "$SPEC" | tr -d '\r' | sed '1s/^local SPEC = {/function SPEC_FN() return {/; $s/^}$/} end/'
		printf '%s\n' "$3"
		tr -d '\r' < "$H/../adminf2r-banc/faux.luau"
		echo 'function CHECKS() return `{checks} vérification(s), {fails} échec(s)` end'
		echo 'PLACE = [==========['; tr -d '\r' < "$H/place-v3024.txt"; echo ']==========]'
		echo 'PLACE_NEUVE = [==========['; tr -d '\r' < "$H/place-v3043.txt"; echo ']==========]'
		tr -d '\r' < "$H/ecran.luau"
		tr -d '\r' < "$H/$4"
	} > "$1"
}
partie() { # $1 = nom, $2 = réglages, $3 = tests
	local out line t f
	monter "$T/$1.luau" "$ROOT/src" "$2" "$3"
	out=$("$LUAU" "$(w "$T/$1.luau")" 2>&1)
	line=$(printf '%s\n' "$out" | grep -E "^$NAME $1 : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -25
		echo "$NAME $1 : arrêté avant la fin (erreur ci-dessus)"
		fails=$((fails + 1))
		return
	fi
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR" || true; fi
	t=$(printf '%s' "$line" | sed -E 's/.* : ([0-9]+) vérification.*/\1/')
	f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	total=$((total + t)); fails=$((fails + f))
}
partie P "" tests.v16.luau
partie T "PHONE = true" tests.v16.luau
partie PA "ANCIEN = true" tests.ancien.luau
partie TA "ANCIEN = true PHONE = true" tests.ancien.luau
partie C 'PART = "C" FEATURE_OVERRIDES = { AdminV16 = false, AdminV16Dev = false }' tests.avant.luau
partie A 'PART = "A"' tests.avant.luau
partie I 'PART = "I"' tests.avant.luau
partie R 'PART = "R"' tests.avant.luau
partie W 'PART = "W"' tests.avant.luau

# Mutants : une règle retirée dans une copie de src ; la partie nommée doit rougir (échec compté, pas un arrêt).
V16=client/Controllers/Admin/PanelV16.luau
CTRL=client/Controllers/AdminController.luau
mutant() { # $1 = nom, $2 = partie (P, T, PA ou TA), $3 = fichier, $4 = texte, $5 = remplacement
	local out n reglage="" tests=tests.v16.luau
	case "$2" in T*) reglage="PHONE = true" ;; esac
	case "$2" in ?A) reglage="$reglage ANCIEN = true"; tests=tests.ancien.luau ;; esac
	rm -rf "$T/m" && cp -r "$T/base" "$T/m"
	n=$(A="$4" B="$5" perl -0pi -e 'BEGIN { $n = 0 } s/\r\n/\n/g; $n += s/\Q$ENV{A}\E/$ENV{B}/; END { print STDERR $n }' "$T/m/$3" 2>&1)
	total=$((total + 1))
	if [ "$n" != "1" ]; then
		echo "ÉCHEC M : $1 : texte à changer introuvable"; fails=$((fails + 1)); return
	fi
	monter "$T/m.luau" "$T/m" "$reglage" "$tests"
	out=$("$LUAU" "$(w "$T/m.luau")" 2>&1)
	if printf '%s\n' "$out" | grep -q "^ÉCHEC"; then
		[ "${VERBOSE:-}" = "1" ] && echo "ok    M : $1 : $(printf '%s\n' "$out" | grep -m1 '^ÉCHEC')"
	else
		echo "ÉCHEC M : $1 : le banc ne rougit pas"; fails=$((fails + 1))
	fi
}
if [ "${MUTANTS:-1}" != "0" ]; then
	mkdir -p "$T/base"
	for f in $FILES; do mkdir -p "$T/base/$(dirname "$f")"; cp "$ROOT/src/$f" "$T/base/$f"; done
	mutant "pas de confirmation sur tous les serveurs" P "$V16" "		if here() then
			sendChoice" "		if true then
			sendChoice"
	mutant "annonce sans confirmation" T "$CTRL" "if current.v16 ~= nil then -- L-1055 : confirmation avant toute annonce" "if false then"
	mutant "portée inversée" P "$V16" 'if here() then "AdminAbuseHere" else "AdminAbuse"' 'if here() then "AdminAbuse" else "AdminAbuseHere"'
	mutant "délai du serveur ignoré" P "$V16" 'local cooldown = Admin.EventsAll.Cooldown + ALL_MARGIN' 'local cooldown = 0'
	mutant "STOP n'annule pas l'envoi" P "$V16" '	run += 1' '	run += 0'
	mutant "STOP arrête aussi ce qui ne tourne pas" T "$V16" 'if running[entry.Key] == nil then' 'if false then'
	mutant "recherche sans effet" T "$V16" 'if query == "" or' 'if true or'
	mutant "annonce sur ce serveur" PA "$V16" "			return false -- pas de choix" "			return true -- pas de choix"
	mutant "habillage du choix figé" P "$V16" 'local on = look.button:GetAttribute("Selected") == true' 'local on = false'
	mutant "nom d'exemple laissé" T "$V16" 'entry.label.Text = string.gsub' 'local _ = string.gsub'
	mutant "choix pas récrit" P "$CTRL" '		choiceId = id
		writeChoice()' '		choiceId = id'
	mutant "aperçu d'annonce figé" T "$CTRL" 'PanelV16.PaintPreview(current.v5, box.Text)' 'local _ = box'
	mutant "marge des listes en Scale" P "$V16" '	fitListPadding(gui)' '	local _ = fitListPadding'
	mutant "cartes d'événement sans couleur" P "$V16" 'paintCard(copy, EVENT_LOOKS[entries[index].Key] or PLAIN)' 'local _ = index'
	mutant "zones sans couleur" T "$CTRL" 'PanelV16.PaintZones(zones.copies)' 'local _ = zones'
	mutant "colis sans rareté" P "$CTRL" 'if kind.list == "Boxes" then
				return id' 'if false then
				return id'
	mutant "MEGA refermé par l'annonce tardive" PA "$CTRL" 'if screen ~= nil and screen.gui == child then' 'if false then'
	mutant "MEGA garde la v16" PA "$CTRL" '		showMega()
	end
	setStatus' '	end
	setStatus'
	mutant "sections de Player ensemble" P "$V16" '(not state.single or name == state.sub)' 'true'
	mutant "bouton d'annonce figé" P "$V16" 'setMenuText(Find.path(section, "SendAllButton")' 'local _ = (Find.path(section, "SendAllButton")'
	mutant "portée de l'annonce pas envoyée" T "$CTRL" 'if here then
				net.Client.AdminAnnounce' 'if false then
				net.Client.AdminAnnounce'
	mutant "Mega pas écrit sur le menu" T "$V16" 'if megaOpen then megaButton else' 'if false then megaButton else'
	mutant "Mega reste ouvert" P "$V16" 'section.Visible = child.Name == MEGA_BUTTON' 'section.Visible = section.Visible or child.Name == MEGA_BUTTON'
	mutant "titres pas redemandés, ordinateur" P "$V16" '	PanelV16.Reset(ctx)
	askShownTitles(ctx)' '	PanelV16.Reset(ctx)'
	mutant "titres pas redemandés, téléphone" T "$V16" 'askWeekly(ctx, drawer)' 'local _ = drawer'
	mutant "recherche sans @pseudo" P "$V16" 'n@{player.Name}' 'n{player.Name}'
	mutant "titres touchés : volet fermé" T "$V16" 'if touch and not onWeekly and' 'if touch and'
	# Douze points du 26/12
	mutant "choix gardé après l'envoi" P "$V16" '		table.clear(state.selected) -- sinon' '		local _ = 0 -- sinon'
	mutant "Night et Day ensemble" P "$V16" 'state.selected[`Event:{other}`] = nil' 'local _ = other'
	mutant "cartes refusées montrées" T "$CTRL" 'v5ctx.eventShown = eventShown' 'v5ctx.eventShown = function() return true end'
	mutant "cartes refusées sur tous les serveurs montrées" P "$CTRL" 'return listed and table.find(Admin.OnlineEvents, id) ~= nil' 'return listed'
	mutant "carte de GIVE qui donne" P "$CTRL" 'v5On() and current.v16 == nil then' 'v5On() then'
	mutant "STOP ALL sans camion ni fourgon" P "$V16" 'for _, id in { "Truck", "Van", "Fortune" } do' 'for _, id in {} :: { string } do'
	mutant "STOP ALL oublie le camion annoncé" T "$V16" 'coming ~= nil and Workspace:GetAttribute(coming) ~= nil' 'false'
	mutant "nuit pas en cours" T "$V16" 'running[`Event:{NIGHT}`] = night' 'local _ = night'
	mutant "STOP de la nuit sans effet" P "$CTRL" 'send("StartEvent", nil, "Day")' 'local _ = event'
	mutant "prochain colis jamais annulé" P "$CTRL" 'if wanted == nextBox and' 'if false and'
	mutant "prochain colis annulé après usage" P "$CTRL" 'localPlayer:GetAttribute(Admin.NextBoxAttribute) == true' 'true'
	mutant "SELECT ALL coche les événements" P "$V16" 'entry.Kind ~= "Event" and allowed(entry)' 'allowed(entry)'
	mutant "puissance oubliée" T "$V16" 'value = power,' 'value = 2,'
fi
echo "$NAME : $total vérification(s), $fails échec(s)"
[ "$fails" -eq 0 ]
