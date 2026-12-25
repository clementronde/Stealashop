#!/usr/bin/env bash
# Banc adminv16 (L-1055, Clément 22/12 ; Features.AdminV16 / AdminV16Dev) : le VRAI AdminController, ses modules Admin/* et le vrai
# Contract/UI, sur le faux Roblox du banc adminf2r et les deux écrans v16 tels qu'ils sont dans la place (place-v3024.txt).
#   P ordinateur, T téléphone : chaque page, chaque commande (attentes en littéraux), sélection, confirmations, recherche.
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
partie C 'PART = "C" FEATURE_OVERRIDES = { AdminV16 = false, AdminV16Dev = false }' tests.avant.luau
partie A 'PART = "A"' tests.avant.luau
partie I 'PART = "I"' tests.avant.luau
partie R 'PART = "R"' tests.avant.luau

# Mutants : une règle retirée dans une copie de src ; la partie nommée doit rougir (échec compté, pas un arrêt).
V16=client/Controllers/Admin/PanelV16.luau
CTRL=client/Controllers/AdminController.luau
mutant() { # $1 = nom, $2 = partie (P ou T), $3 = fichier, $4 = texte, $5 = remplacement
	local out n reglage=""
	[ "$2" = "T" ] && reglage="PHONE = true"
	rm -rf "$T/m" && cp -r "$T/base" "$T/m"
	n=$(A="$4" B="$5" perl -0pi -e 'BEGIN { $n = 0 } s/\r\n/\n/g; $n += s/\Q$ENV{A}\E/$ENV{B}/; END { print STDERR $n }' "$T/m/$3" 2>&1)
	total=$((total + 1))
	if [ "$n" != "1" ]; then
		echo "ÉCHEC M : $1 : texte à changer introuvable"; fails=$((fails + 1)); return
	fi
	monter "$T/m.luau" "$T/m" "$reglage" tests.v16.luau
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
			sendAll" "		if true then
			sendAll"
	mutant "annonce sans confirmation" T "$CTRL" "if current.v16 ~= nil then -- L-1055 : confirmation avant toute annonce" "if false then"
	mutant "portée inversée" P "$V16" 'if here() then "AdminAbuseHere" else "AdminAbuse"' 'if here() then "AdminAbuse" else "AdminAbuseHere"'
	mutant "délai du serveur ignoré" P "$V16" 'local cooldown = Admin.EventsAll.Cooldown + ALL_MARGIN' 'local cooldown = 0'
	mutant "STOP n'annule pas l'envoi" P "$V16" '	run += 1' '	run += 0'
	mutant "STOP arrête aussi ce qui ne tourne pas" T "$V16" 'if running[entry.Key] == nil then' 'if false then'
	mutant "recherche sans effet" T "$V16" 'if query == "" or' 'if true or'
	mutant "annonce sur ce serveur" P "$V16" "			return false -- pas de choix" "			return true -- pas de choix"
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
	mutant "MEGA refermé par l'annonce tardive" P "$CTRL" 'if screen ~= nil and screen.gui == child then' 'if false then'
	mutant "MEGA garde la v16" P "$CTRL" '		showMega()
	end
	setStatus' '	end
	setStatus'
	mutant "puissance oubliée" T "$V16" 'value = power,' 'value = 2,'
fi
echo "$NAME : $total vérification(s), $fails échec(s)"
[ "$fails" -eq 0 ]
